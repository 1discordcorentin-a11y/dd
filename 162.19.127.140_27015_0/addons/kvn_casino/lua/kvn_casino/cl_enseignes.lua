-- oink.industries
-- lua source: addons/kvn_casino/lua/kvn_casino/cl_enseignes.lua









local PANNEAU = { demiLargeur = 74.2, bas = 153, haut = 189, axe = 4.2, avance = 0.3 }
local ECHELLE = 0.1
local PORTEE = 1600

local W = PANNEAU.demiLargeur * 2 / ECHELLE
local H = (PANNEAU.haut - PANNEAU.bas) / ECHELLE

local FOND = Color(11, 28, 38)
local OR = Color(255, 209, 102)
local OR_VIF = Color(255, 226, 120)
local CRAIE = Color(244, 247, 243)
local LUEUR = Color(255, 200, 60, 200)

local function polices()
	surface.CreateFont("KvnCasino.Jackpot", { font = "Kaven Titre", size = 190, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnCasino.JackpotLueur", { font = "Kaven Titre", size = 190, weight = 400, antialias = true, extended = true, blursize = 14 })
	surface.CreateFont("KvnCasino.Mise", { font = "Kaven Texte Fort", size = 84, weight = 600, antialias = true, extended = true })
end
polices()
hook.Add("Kaven_PolicesRefaites", "KvnCasino_Enseignes", function() polices() end)


local function dollars(n)
	local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", "")) .. " $"
end


local faces
local function preparer()
	faces = {}
	for _, r in ipairs(KvnCasino.Rangees or {}) do
		for _, cote in ipairs({ { signe = -1, mise = r.ouest }, { signe = 1, mise = r.est } }) do
			local n = Vector(cote.signe, 0, 0)
			local ang = n:Angle()
			ang:RotateAroundAxis(ang:Up(), 90)
			ang:RotateAroundAxis(ang:Forward(), 90)
			local x = r.centre.x + cote.signe * (PANNEAU.axe + PANNEAU.avance)

			local gauche = cote.signe < 0 and PANNEAU.demiLargeur or -PANNEAU.demiLargeur
			faces[#faces + 1] = {
				pos = Vector(x, r.centre.y + gauche, r.centre.z + PANNEAU.haut),
				ang = ang, n = n,
				centre = Vector(x, r.centre.y, r.centre.z + (PANNEAU.bas + PANNEAU.haut) / 2),
				texte = "MISE " .. dollars(cote.mise),
			}
		end
	end
end

local function dessiner(f)
	cam.Start3D2D(f.pos, f.ang, ECHELLE)
		draw.RoundedBox(6, 0, 0, W, H, FOND)
		surface.SetDrawColor(OR.r, OR.g, OR.b, 255)
		for i = 0, 7 do surface.DrawOutlinedRect(18 + i, 18 + i, W - 36 - 2 * i, H - 36 - 2 * i) end
		draw.SimpleText("JACKPOT", "KvnCasino.JackpotLueur", W / 2, 150, LUEUR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("JACKPOT", "KvnCasino.Jackpot", W / 2, 150, OR_VIF, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(f.texte, "KvnCasino.Mise", W / 2, 285, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "KvnCasino_Enseignes", function(profondeur, ciel)
	if profondeur or ciel then return end
	if not (KAVEN and KAVEN.V2 and KAVEN.V2.Actif and KAVEN.V2.Actif()) then return end
	if not faces then preparer() end
	local oeil = EyePos()
	for _, f in ipairs(faces) do
		if oeil:DistToSqr(f.centre) < PORTEE * PORTEE and (oeil - f.centre):Dot(f.n) > 0 then dessiner(f) end
	end
end)

