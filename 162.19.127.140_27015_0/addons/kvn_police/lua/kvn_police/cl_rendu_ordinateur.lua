-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_rendu_ordinateur.lua











KvnPolice = KvnPolice or {}
local R = KvnPolice.Rendu or {}
KvnPolice.Rendu = R

local OR = {}
R.Ordinateur = OR

OR.Visuels = {
	Ecran = "models/imacpro/imacpro.mdl",
	Clavier = "models/keyboard/keyboard.mdl",
	Souris = "models/mouse/mouse.mdl",
}

local S = 0.7
local BASE = 74.77

local PENTE = 0.17262
local X0 = 19.6838
local VITRE = { y0 = -22.31, y1 = 23.58, z0 = 85.18, z1 = 112.22 }
local BORD = 1.871
local N_LOC = Vector(1, 0, PENTE):GetNormalized()

local function loc(y, z, dn)
	local p = Vector(-PENTE * z + X0, y, z - BASE) * S
	return p + N_LOC * (dn or 0)
end

local L_ACT = (VITRE.y1 - VITRE.y0 - 2 * BORD) * S
local Z_HAUT = VITRE.z1 - BORD / math.sqrt(1 + PENTE * PENTE)
local H_ACT = L_ACT * 9 / 16
OR.Largeur, OR.Hauteur = L_ACT, H_ACT

function R.EcranOrdinateur(ent)
	if not IsValid(ent) then return end
	local o = ent:LocalToWorld(loc(VITRE.y0 + BORD, Z_HAUT, 0.14))
	local X = ent:LocalToWorldAngles(Angle(0, 90, 0)):Forward()
	local N = (ent:LocalToWorld(N_LOC) - ent:GetPos()):GetNormalized()
	return o, X:AngleEx(N), L_ACT, H_ACT
end



local mg, mat
local function construire()
	mg = {}
	local t = {}
	local a, b = loc(VITRE.y0, VITRE.z1, 0.08), loc(VITRE.y1, VITRE.z1, 0.08)
	local c, d = loc(VITRE.y1, VITRE.z0, 0.08), loc(VITRE.y0, VITRE.z0, 0.08)
	R.Quad(t, d, c, b, a, N_LOC, { { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } }, Vector(0, 1, 0))
	mg.vitre = R.Maillage(t)
	mat = {}
	mat.vitre = R.Materiau("ordi_vitre", nil, { ["$color2"] = "[.012 .014 .016]", ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[.18 .19 .2]" })
	mat.reflet = R.Materiau("ordi_reflet", "reflet", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
	mat.logo = R.Materiau("ordi_logo", "logo", { ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 }, "UnlitGeneric")
	mat.lueur = R.MatLueur()
end



local echelles = {}
local function dessinerModele(chemin, ent, lpos, lang, echelle)
	local e = R.ModeleClient(chemin)
	if not IsValid(e) then return end
	if not echelles[chemin] then
		local m = Matrix() m:Scale(Vector(echelle, echelle, echelle))
		echelles[chemin] = m
	end
	e:EnableMatrix("RenderMultiply", echelles[chemin])
	e:SetPos(ent:LocalToWorld(lpos))
	e:SetAngles(ent:LocalToWorldAngles(lang))
	e:SetupBones()
	e:DrawModel()
end




local W, H = 1600, 900
local OR_CLAIR = Color(236, 208, 143, 230)
local function veille(session)
	local C = R.C
	surface.SetDrawColor(11, 20, 36, 255)
	surface.DrawRect(0, 0, W, H)

	surface.SetMaterial(mat.lueur)
	local respire = 0.9 + 0.1 * math.sin(RealTime() * 0.6)
	surface.SetDrawColor(30, 62, 118, 235 * respire)
	surface.DrawTexturedRect(W / 2 - 900, H * 0.4 - 600, 1800, 1200)
	surface.SetDrawColor(217, 180, 90, 46 * respire)
	surface.DrawTexturedRect(W / 2 - 420, 215 - 300, 840, 600)

	local cx, cy = W / 2, 215
	draw.NoTexture()
	surface.SetDrawColor(217, 180, 90, 255)
	R.Disque(cx, cy, 64)
	surface.SetDrawColor(15, 27, 46, 255)
	R.Disque(cx, cy, 61)
	surface.SetMaterial(mat.logo)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(cx - 54, cy - 54, 108, 108)

	draw.SimpleText(os.date("%H:%M"), R.Police("titre", 150), W / 2, 312, C.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	draw.SimpleText("Commissariat de Kaven", R.Police("fort", 30), W / 2, 486, Color(244, 247, 243, 191), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	local texte, fond, col
	if session then
		texte, fond, col = "SESSION DU COMMISSAIRE EN COURS", Color(244, 247, 243, 20), Color(244, 247, 243, 204)
	else
		texte, fond, col = "GENDARMERIE", Color(217, 180, 90, 34), OR_CLAIR
	end
	local police = R.Police("gras", 18)
	local tw = R.LargeurEspace(texte, police, 2.2)
	local pw = tw + 40
	draw.RoundedBox(20, W / 2 - pw / 2, 548, pw, 40, fond)
	R.TexteEspace(texte, police, W / 2 - tw / 2, 556, col, 2.2)
end



local KB_POS, KB_ANG = Vector(13.5, 0, 0.18), Angle(0, 90, 0)
local SOURIS_POS, SOURIS_ANG = Vector(13.5, 12, 0), Angle(0, 90, 0)

function OR.Dessiner(ent)
	if not mg then construire() end
	R.Eclairer(ent:LocalToWorld(Vector(4, 0, 14)), 1.0, 0.03)
	dessinerModele(OR.Visuels.Ecran, ent, Vector(0, 0, -BASE * S), angle_zero, S)
	dessinerModele(OR.Visuels.Clavier, ent, KB_POS, KB_ANG, 0.42)
	dessinerModele(OR.Visuels.Souris, ent, SOURIS_POS, SOURIS_ANG, 0.5)
	if mg.vitre then
		cam.PushModelMatrix(ent:GetWorldTransformMatrix())
			render.SetMaterial(mat.vitre)
			mg.vitre:Draw()
		cam.PopModelMatrix()
	end
	R.FinEclairage()

	local u = ent.GetUtilisateur and ent:GetUtilisateur()
	local enSession = IsValid(u)
	if enSession and u == LocalPlayer() and KvnPolice.Ordinateur and KvnPolice.Ordinateur.EstOuvert and KvnPolice.Ordinateur.EstOuvert() then
		return
	end
	if EyePos():DistToSqr(ent:GetPos()) > 600 * 600 then return end
	local o, a, l = R.EcranOrdinateur(ent)
	if (EyePos() - o):Dot(a:Up()) <= 0 then return end
	cam.Start3D2D(o - a:Up() * 0.02, a, l / W)
		veille(enSession)
	cam.End3D2D()
end

function OR.DessinerTranslucide(ent)
	if not mg or not mg.vitre then return end
	local u = ent.GetUtilisateur and ent:GetUtilisateur()
	if IsValid(u) and u == LocalPlayer() and KvnPolice.Ordinateur and KvnPolice.Ordinateur.EstOuvert and KvnPolice.Ordinateur.EstOuvert() then return end
	local d = (EyePos() - ent:GetPos()):GetNormalized()
	local m2 = Matrix()
	m2:SetTranslation(Vector(d:Dot(ent:GetRight()) * 0.45, 0, 0))
	mat.reflet:SetMatrix("$basetexturetransform", m2)
	mat.reflet:SetFloat("$alpha", 0.2)
	local m = ent:GetWorldTransformMatrix()
	m:Translate(N_LOC * 0.1)
	cam.PushModelMatrix(m)
		render.SetMaterial(mat.reflet)
		mg.vitre:Draw()
	cam.PopModelMatrix()
end

OR.RenderMin, OR.RenderMax = Vector(-8, -18, -1), Vector(20, 18, 28)

