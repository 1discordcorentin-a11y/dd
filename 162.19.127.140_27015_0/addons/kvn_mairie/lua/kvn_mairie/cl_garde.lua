-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_garde.lua








KvnMairie = KvnMairie or {}
local H = KvnMairie.HUD

local PROCHE = 250
local DUREE_ALERTE = 6
local DUREE_TIREUR = 5
local ROUGE = Color(240, 106, 90)

local function teamParCommande(cmd)
	for i, job in pairs(RPExtraTeams or {}) do
		if job.command == cmd then return i end
	end
end

local cache = { maire = nil, garde = nil, prochain = 0 }
local function equipes()
	if RealTime() < cache.prochain and cache.maire then return cache.maire, cache.garde end
	cache.prochain = RealTime() + 5
	cache.maire, cache.garde = teamParCommande("maire"), teamParCommande("garde")
	return cache.maire, cache.garde
end

local function leMaire()
	local tMaire = equipes()
	if not tMaire then return nil end
	for _, p in ipairs(team.GetPlayers(tMaire)) do
		if p:Alive() then return p end
	end
end

local function estGarde(ply)
	local _, tGarde = equipes()
	return tGarde and ply:Team() == tGarde
end



local alerte

local function recevoirAlerte(t)
	local ply = LocalPlayer()
	if not IsValid(ply) or not estGarde(ply) then return end
	local attaquant = Entity(tonumber(t.attaquant) or 0)
	alerte = { debut = RealTime(), attaquant = IsValid(attaquant) and attaquant or nil }
	surface.PlaySound("buttons/blip2.wav")
end

local function brancher()
	local R, OP = KvnMairie.Recevoir, KvnMairie.OP
	if not R or not OP then return false end
	R[OP.ALERTE_GARDE] = recevoirAlerte
	return true
end
if not brancher() then timer.Simple(0, brancher) end

hook.Add("PreDrawHalos", "KvnMairie_Tireur", function()
	if not alerte or not IsValid(alerte.attaquant) then return end
	if RealTime() - alerte.debut > DUREE_TIREUR then return end
	if not alerte.attaquant:Alive() then return end
	halo.Add({ alerte.attaquant }, ROUGE, 2, 2, 1, true, true)
end)



local function metres(u) return math.Round(u * 0.01905) end

local function repere(ply, maire)
	local S = H.S
	local tete = maire:LookupBone("ValveBiped.Bip01_Head1")
	local pos = tete and maire:GetBonePosition(tete) or (maire:GetPos() + Vector(0, 0, 64))
	pos = pos + Vector(0, 0, 16)
	local dist = ply:GetPos():Distance(maire:GetPos())
	if dist < PROCHE then return end

	local ecran = pos:ToScreen()
	local marge = S(40)
	local derriere = (pos - EyePos()):GetNormalized():Dot(EyeAngles():Forward()) < 0
	local x, y = ecran.x, ecran.y
	if derriere then x, y = ScrW() - x, ScrH() - marge end
	local horsCadre = derriere or x < marge or x > ScrW() - marge or y < marge or y > ScrH() - marge
	x = math.Clamp(x, marge, ScrW() - marge)
	y = math.Clamp(y, marge + S(30), ScrH() - marge)


	local a = horsCadre and 200 or math.Clamp(255 - (dist - PROCHE) / 30, 150, 255)
	surface.SetAlphaMultiplier(a / 255)
	local label = "Maire"
	local distance = metres(dist) .. " m"
	local l = S(10) + H.Largeur(label, "KvnMairie.Fort13") + S(6) + H.Largeur(distance, "KvnMairie.Fort13") + S(10)
	H.Boite(x - l / 2, y - S(24) - S(28), l, S(24), S(12), H.A(H.Encre, 217))
	local tx = x - l / 2 + S(10)
	tx = tx + H.Texte(label, "KvnMairie.Fort13", tx, y - S(24) - S(28) + S(4), H.Or) + S(6)
	H.Texte(distance, "KvnMairie.Fort13", tx, y - S(24) - S(28) + S(4), H.A(H.Craie, 179))
	H.Icone("c_losange", x - S(11), y - S(22), S(22), S(22))
	surface.SetAlphaMultiplier(1)
end

local function bandeauAlerte(ply, maire)
	local S = H.S
	local t = RealTime() - alerte.debut
	if t > DUREE_ALERTE then alerte = nil return end
	local clignote = 0.72 + 0.28 * math.abs(math.cos(t * math.pi))
	local entree = H.Rebond(t / 0.35)
	local alpha = math.Clamp((DUREE_ALERTE - t) / 0.4, 0, 1)
	surface.SetAlphaMultiplier(alpha * clignote)

	local texte = "LE MAIRE EST ATTAQUÉ"
	local dist = IsValid(maire) and (metres(ply:GetPos():Distance(maire:GetPos())) .. " m") or ""
	local l = S(10) + S(22) + S(10) + H.LargeurEspacee(texte, "KvnMairie.Label13", S(1.8)) + S(10) + H.Largeur(dist, "KvnMairie.Fort14") + S(16)
	local h = S(40)
	local x = math.Round(ScrW() / 2 - l / 2)

	local y = math.Round(S(150) - (1 - entree) * S(30))
	draw.RoundedBox(h / 2 + S(3), x - S(3), y - S(3), l + S(6), h + S(6) + S(4), H.Contour)
	draw.RoundedBox(h / 2, x, y, l, h, H.Alerte)


	local angle = 0
	if IsValid(maire) then
		local vers = (maire:GetPos() - ply:GetPos()):Angle().y
		angle = math.NormalizeAngle(vers - EyeAngles().y)
	end
	H.Icone("g_fleche", x + S(10), y + (h - S(22)) / 2, S(22), S(22), H.Craie, angle)
	local tx = x + S(10) + S(22) + S(10)
	H.TexteEspace(texte, "KvnMairie.Label13", tx, y + h / 2 - S(8), H.Craie, S(1.8))
	tx = tx + H.LargeurEspacee(texte, "KvnMairie.Label13", S(1.8)) + S(10)
	H.Texte(dist, "KvnMairie.Fort14", tx, y + h / 2 - S(9), H.A(H.Craie, 217))
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "KvnMairie_Garde", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not estGarde(ply) then return end
	local maire = leMaire()
	if IsValid(maire) and maire ~= ply then repere(ply, maire) end
	if alerte then bandeauAlerte(ply, maire) end
end)

