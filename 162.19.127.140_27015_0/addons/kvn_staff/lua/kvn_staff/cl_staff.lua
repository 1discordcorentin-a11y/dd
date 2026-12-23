-- oink.industries
-- lua source: addons/kvn_staff/lua/kvn_staff/cl_staff.lua



local S = KvnStaff

local OR = Color(255, 209, 102)
local ENCRE = Color(15, 42, 51)
local CONTOUR = Color(6, 24, 30)

local ECHELLE = 0.075
local POLICE = "KvnStaff.Etiquette"
surface.CreateFont(POLICE, { font = "Kaven Titre", size = 46, weight = 400, antialias = true, extended = true })

local TEXTE = "STAFF"
local largeurTexte, hauteurTexte
local ESPACE = 5

local function mesurer()
	surface.SetFont(POLICE)
	local l = 0
	for i = 1, #TEXTE do
		local w = surface.GetTextSize(string.sub(TEXTE, i, i))
		l = l + w + (i < #TEXTE and ESPACE or 0)
	end
	local _, h = surface.GetTextSize(TEXTE)
	largeurTexte, hauteurTexte = l, h
end


local C_OMBRE = Color(CONTOUR.r, CONTOUR.g, CONTOUR.b, 160)
local C_CONTOUR = Color(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255)
local C_FOND = Color(OR.r, OR.g, OR.b, 255)

local function pastille(alpha)
	if not largeurTexte then mesurer() end
	local h = 62
	local l = largeurTexte + 52
	local x, y = -l / 2, -h
	local r = h / 2

	C_OMBRE.a, C_CONTOUR.a, C_FOND.a = 160 * alpha, 255 * alpha, 255 * alpha
	draw.RoundedBox(r, x, y + 5, l, h, C_OMBRE)
	draw.RoundedBox(r, x, y, l, h, C_CONTOUR)
	draw.RoundedBox(r - 5, x + 5, y + 5, l - 10, h - 10, C_FOND)

	surface.SetFont(POLICE)
	surface.SetTextColor(ENCRE.r, ENCRE.g, ENCRE.b, 255 * alpha)
	local tx = -largeurTexte / 2
	local ty = y + (h - hauteurTexte) / 2 + 1
	for i = 1, #TEXTE do
		local c = string.sub(TEXTE, i, i)
		surface.SetTextPos(math.Round(tx), math.Round(ty))
		surface.DrawText(c)
		tx = tx + surface.GetTextSize(c) + ESPACE
	end
end


local function haut(ply)
	local os = ply:LookupBone("ValveBiped.Bip01_Head1")
	if os then
		local p = ply:GetBonePosition(os)
		if p then p.z = p.z + S.Etiquette.hauteur return p end
	end
	local p = ply:GetPos()
	p.z = p.z + ply:OBBMaxs().z + 10
	return p
end

local ANGLE = Angle()
hook.Add("PostDrawTranslucentRenderables", "KvnStaff_Etiquette", function(profondeur, ciel)
	if ciel then return end
	local t = S.Team()
	if not t then return end
	local liste = team.GetPlayers(t)
	if #liste == 0 then return end
	local moi = LocalPlayer()
	local oeil = EyePos()
	local ang = ANGLE
	ang:SetUnpacked(0, EyeAngles().y, 0)
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	local portee = S.Etiquette.distance
	for _, ply in ipairs(liste) do



		if IsValid(ply) and ply:Alive() and not ply:GetNoDraw() and not ply:IsDormant()
				and not (ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") == true)
				and (ply ~= moi or ply:ShouldDrawLocalPlayer()) then
			local pos = haut(ply)
			local d = pos:Distance(oeil)
			if d < portee then
				local alpha = math.Clamp(1 - (d - portee * 0.6) / (portee * 0.4), 0, 1)
				cam.Start3D2D(pos, ang, ECHELLE * math.Clamp(d / 500, 1, 1.8))
					pastille(alpha)
				cam.End3D2D()
			end
		end
	end
end)

