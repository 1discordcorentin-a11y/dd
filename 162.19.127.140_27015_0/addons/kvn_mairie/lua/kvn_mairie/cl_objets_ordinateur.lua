-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_ordinateur.lua










local O = KvnMairie.Objets
local C = O.C
local V = KvnMairie.Modeles.Visuels

local OR = {}
O.Ordinateur = OR

local S = 0.7
local BASE = 74.77

local PENTE = 0.17262
local X0 = 19.6838
local VITRE = { y0 = -22.31, y1 = 23.58, z0 = 85.18, z1 = 112.22 }
local BORD = 1.871
local N_LOC = Vector(1, 0, PENTE):GetNormalized()
local BAS_LOC = Vector(PENTE, 0, -1):GetNormalized()

local function loc(y, z, dn)
	local p = Vector(-PENTE * z + X0, y, z - BASE) * S
	return p + N_LOC * (dn or 0)
end


local L_ACT = (VITRE.y1 - VITRE.y0 - 2 * BORD) * S
local Z_HAUT = VITRE.z1 - BORD / math.sqrt(1 + PENTE * PENTE)
local H_ACT = L_ACT * 9 / 16
OR.Largeur, OR.Hauteur = L_ACT, H_ACT

function KvnMairie.EcranOrdinateur(ent)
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
	O.Quad(t, d, c, b, a, N_LOC, { { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } }, Vector(0, 1, 0))
	mg.vitre = O.Maillage(t)
	mat = {}
	mat.vitre = O.Materiau("ordi_vitre", nil, { ["$color2"] = "[.012 .014 .016]", ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[.18 .19 .2]" })
	mat.reflet = O.Materiau("ordi_reflet", "reflet", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
	mat.logo = O.Materiau("ordi_logo", "logo", { ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 }, "UnlitGeneric")
	mat.lueur = O.Materiau("ordi_lueur", "lueur", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
end



local echelles = {}
local function dessinerModele(chemin, ent, lpos, lang, echelle)
	local e = O.ModeleClient(chemin)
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
local function veille(ent, session)
	surface.SetDrawColor(10, 31, 38, 255)
	surface.DrawRect(0, 0, W, H)

	surface.SetMaterial(mat.lueur)
	local respire = 0.9 + 0.1 * math.sin(RealTime() * 0.6)
	surface.SetDrawColor(24, 70, 84, 255 * respire)
	surface.DrawTexturedRect(W / 2 - 900, H * 0.4 - 600, 1800, 1200)

	local cx, cy = W / 2, 215
	draw.NoTexture()
	surface.SetDrawColor(C.sarcelle)
	O.Disque(cx, cy, 64)
	surface.SetDrawColor(15, 42, 51, 255)
	O.Disque(cx, cy, 60)
	surface.SetMaterial(mat.logo)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(cx - 54, cy - 54, 108, 108)

	O.Texte(os.date("%H:%M"), O.Police("titre", 150), W / 2, 312, C.craie, TEXT_ALIGN_CENTER)
	O.Texte("Mairie de Kaven", O.Police("fort", 30), W / 2, 486, Color(244, 247, 243, 191), TEXT_ALIGN_CENTER)

	local regime = KvnMairie.Etat and KvnMairie.Etat.regime or 0
	local texte, fond, col
	if session then
		texte, fond, col = "SESSION DU MAIRE EN COURS", Color(244, 247, 243, 20), Color(244, 247, 243, 204)
	elseif regime == 1 then
		texte, fond, col = "DÉMOCRATIE", Color(34, 201, 190, 41), C.menthe
	elseif regime == 2 then
		texte, fond, col = "DICTATURE", Color(240, 106, 90, 46), C.rouge
	else
		texte, fond, col = "MAIRIE VACANTE", Color(255, 209, 102, 41), C.or_
	end
	local police = O.Police("gras", 18)
	surface.SetFont(police)
	local tw = 0
	for ch in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do tw = tw + surface.GetTextSize(ch) + 2.2 end
	tw = tw - 2.2
	local pw = tw + 40
	draw.RoundedBox(20, W / 2 - pw / 2, 548, pw, 40, fond)
	O.TexteEspace(texte, police, W / 2 - tw / 2, 556, col, 2.2)
end


function O.Disque(cx, cy, r, seg)
	seg = seg or 48
	local p = {}
	for i = 0, seg - 1 do
		local a = i / seg * math.pi * 2
		p[#p + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
	surface.DrawPoly(p)
end



local KB_POS, KB_ANG = Vector(13.5, 0, 0.18), Angle(0, 90, 0)
local SOURIS_POS, SOURIS_ANG = Vector(13.5, 12, 0), Angle(0, 90, 0)

function OR.Dessiner(ent)
	if not mg then construire() end
	O.Eclairer(ent:LocalToWorld(Vector(4, 0, 14)), 1.0, 0.03)
	dessinerModele(V.Ecran, ent, Vector(0, 0, -BASE * S), angle_zero, S)
	dessinerModele(V.Clavier, ent, KB_POS, KB_ANG, 0.42)
	dessinerModele(V.Souris, ent, SOURIS_POS, SOURIS_ANG, 0.5)
	cam.PushModelMatrix(ent:GetWorldTransformMatrix())
		render.SetMaterial(mat.vitre)
		mg.vitre:Draw()
	cam.PopModelMatrix()
	O.FinEclairage()

	local u = ent.GetUtilisateur and ent:GetUtilisateur()
	local enSession = IsValid(u)
	if enSession and u == LocalPlayer() then return end
	if EyePos():DistToSqr(ent:GetPos()) > 600 * 600 then return end
	local o, a, l = KvnMairie.EcranOrdinateur(ent)
	if (EyePos() - o):Dot(a:Up()) <= 0 then return end
	cam.Start3D2D(o - a:Up() * 0.02, a, l / W)
		veille(ent, enSession)
	cam.End3D2D()
end

function OR.DessinerTranslucide(ent)
	if not mg then return end
	local u = ent.GetUtilisateur and ent:GetUtilisateur()
	if IsValid(u) and u == LocalPlayer() then return end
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

