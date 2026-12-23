-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/boite/cl_boite.lua
















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local BT = E.Boite
local CM = E.Commandes
if not (BT and CM) then return end
local C = E.Config
local CB = C.Boite
local OP = BT.OP
local ETAT = BT.ETAT
local floor, min, max, Clamp, sin, cos = math.floor, math.min, math.max, math.Clamp, math.sin, math.cos


local CROCHETS = { { "PostDrawOpaqueRenderables", "KvnEnt_BoiteScene" }, { "PostDrawTranslucentRenderables", "KvnEnt_BoiteScene" },
	{ "HUDPaint", "KvnEnt_BoiteScene" } }
for _, h in ipairs(CROCHETS) do hook.Remove(h[1], h[2]) end
if BT.cl and BT.cl.Vider then BT.cl.Vider() end

BT.cl = { clients = {}, bulles = {}, modeles = {}, formes = {}, vides = {} }
local S = BT.cl
BT.Dessins = BT.Dessins or {}



local function col(t, a) return Color(t[1], t[2], t[3], a or 255) end
local K = {
	blanc = Color(255, 255, 255), creme = Color(244, 247, 243), jaune = Color(255, 209, 102), sarcelle = Color(34, 201, 190),
	corail = Color(240, 106, 90), orange = Color(255, 159, 67), ["or"] = Color(245, 195, 74), encre = Color(15, 42, 51, 235),
	encreF = Color(15, 42, 51, 150), piste = Color(244, 247, 243, 40), vert = Color(127, 232, 120), menthe = Color(127, 232, 220),
	ombre = Color(0, 0, 0, 170), verre = Color(214, 236, 246, 70), verreBord = Color(236, 248, 255, 150), glacon = Color(226, 244, 255, 150),
	mousse = Color(252, 246, 232, 245), feuille = Color(70, 176, 84, 255), neon = Color(34, 201, 190, 200), happy = Color(255, 150, 60),
}
BT.K = K

local COUL_ING = {}
for id, x in pairs(CB.ingredients) do if x.couleur then COUL_ING[id] = col(x.couleur) end end

local POLICES = {
	{ "KvnEnt.Boite.Bulle", "Kaven Texte Fort", 40 }, { "KvnEnt.Boite.BulleP", "Kaven Texte Moyen", 30 },
	{ "KvnEnt.Boite.Panneau", "Kaven Texte Fort", 64 }, { "KvnEnt.Boite.PanneauP", "Kaven Texte Moyen", 44 },
	{ "KvnEnt.Boite.Titre3D", "Kaven Titre", 80 },
}
for _, p in ipairs(POLICES) do surface.CreateFont(p[1], { font = p[2], size = p[3], weight = 400, antialias = true, extended = true }) end






local MAT_O = CreateMaterial("kvn_ent_boite_opaque", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
local MAT_T = CreateMaterial("kvn_ent_boite_verre", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1,
	["$vertexalpha"] = 1, ["$translucent"] = 1 })
BT.MAT_T = MAT_T
local PANS = 18
local LUMX, LUMY, LUMZ = -0.55, 0.35, 0.76

local function teinte(c, nx, ny, nz, lum, a)
	local d = max(0, nx * LUMX + ny * LUMY + nz * LUMZ)
	local s = 0.52 + 0.48 * d
	local reflet = (d > 0.93) and 0.3 or 0
	local f = lum or 1
	return min(255, (c[1] * s + 255 * reflet) * f), min(255, (c[2] * s + 255 * reflet) * f), min(255, (c[3] * s + 255 * reflet) * f), a or c[4] or 255
end


local function tourner(profil, couleurs, lum, alpha, fond)
	local tris = (#profil - 1) * PANS * 2 + (fond and PANS or 0)
	local m = Mesh()
	mesh.Begin(m, MATERIAL_TRIANGLES, tris)
	for i = 1, #profil - 1 do
		local a, b = profil[i], profil[i + 1]
		local c = istable(couleurs[1]) and (couleurs[i] or couleurs[#couleurs]) or couleurs
		local dr, dz = b[1] - a[1], b[2] - a[2]
		local l = math.sqrt(dr * dr + dz * dz)
		local nr, nzz = l > 0 and dz / l or 1, l > 0 and -dr / l or 0
		for s = 0, PANS - 1 do
			local t0, t1 = s / PANS * math.pi * 2, (s + 1) / PANS * math.pi * 2
			local c0, s0, c1, s1 = cos(t0), sin(t0), cos(t1), sin(t1)
			local function v(r, z, cc, ss)
				mesh.Position(Vector(r * cc, r * ss, z))
				local cr, cg, cb, ca = teinte(c, nr * cc, nr * ss, nzz, lum, alpha)
				mesh.Color(cr, cg, cb, ca)
				mesh.AdvanceVertex()
			end
			v(a[1], a[2], c0, s0) v(b[1], b[2], c0, s0) v(b[1], b[2], c1, s1)
			v(a[1], a[2], c0, s0) v(b[1], b[2], c1, s1) v(a[1], a[2], c1, s1)
		end
	end
	if fond then
		local a = profil[1]
		local c = istable(couleurs[1]) and couleurs[1] or couleurs
		for s = 0, PANS - 1 do
			local t0, t1 = s / PANS * math.pi * 2, (s + 1) / PANS * math.pi * 2
			for _, p in ipairs({ { 0, 0 }, { cos(t1), sin(t1) }, { cos(t0), sin(t0) } }) do
				mesh.Position(Vector(a[1] * p[1], a[1] * p[2], a[2]))
				local cr, cg, cb, ca = teinte(c, 0, 0, -1, lum, alpha)
				mesh.Color(cr, cg, cb, ca)
				mesh.AdvanceVertex()
			end
		end
	end
	mesh.End()
	return m
end
BT.Tourner = tourner





local FACES = { { 1, 2, 3, 4, 0, 0, -1 }, { 5, 8, 7, 6, 0, 0, 1 }, { 1, 5, 6, 2, 0, -1, 0 }, { 2, 6, 7, 3, 1, 0, 0 },
	{ 3, 7, 8, 4, 0, 1, 0 }, { 4, 8, 5, 1, -1, 0, 0 } }
local function boites(liste, lum)
	local m = Mesh()
	mesh.Begin(m, MATERIAL_TRIANGLES, #liste * 12)
	for _, b in ipairs(liste) do
		local x, y, z, dx, dy, dz, lacet, c = b[1], b[2], b[3], b[4], b[5], b[6], b[7] or 0, b[8]
		local ca, sa = cos(math.rad(lacet)), sin(math.rad(lacet))
		local P = {}
		for i, k in ipairs({ { -1, -1, -1 }, { 1, -1, -1 }, { 1, 1, -1 }, { -1, 1, -1 }, { -1, -1, 1 }, { 1, -1, 1 }, { 1, 1, 1 }, { -1, 1, 1 } }) do
			local lx, ly = k[1] * dx, k[2] * dy
			P[i] = Vector(x + lx * ca - ly * sa, y + lx * sa + ly * ca, z + k[3] * dz)
		end
		for _, f in ipairs(FACES) do
			local nx, ny = f[5] * ca - f[6] * sa, f[5] * sa + f[6] * ca
			local cr, cg, cb, cA = teinte(c, nx, ny, f[7], lum, c[4])
			for _, i in ipairs({ f[1], f[2], f[3], f[1], f[3], f[4] }) do
				mesh.Position(P[i])
				mesh.Color(cr, cg, cb, cA)
				mesh.AdvanceVertex()
			end
		end
	end
	mesh.End()
	return m
end
BT.Boites = boites


local PROFILS = {
	highball = { { 1.25, 0 }, { 1.3, 0.4 }, { 1.38, 5.9 } },
	tumbler = { { 1.5, 0 }, { 1.55, 0.5 }, { 1.68, 3.7 } },
	pinte = { { 1.45, 0 }, { 1.5, 0.4 }, { 1.78, 6.2 } },
	coupe = { { 1.4, 0 }, { 1.0, 0.12 }, { 0.2, 0.3 }, { 0.18, 2.5 }, { 0.6, 2.75 }, { 1.55, 3.5 }, { 1.95, 4.3 } },
}

local INTERIEURS = {
	highball = { 0.4, 5.6, function(z) return 1.22 + 0.014 * z end },
	tumbler = { 0.5, 3.5, function(z) return 1.42 + 0.035 * z end },
	pinte = { 0.4, 6.0, function(z) return 1.38 + 0.055 * z end },
	coupe = { 2.75, 4.15, function(z) return 0.35 + (z - 2.75) * 1.1 end },
}
BT.INTERIEURS = INTERIEURS
local BOUTEILLE = { { 1.45, 0 }, { 1.5, 0.3 }, { 1.5, 7.4 }, { 1.2, 8.6 }, { 0.62, 9.6 }, { 0.55, 11.2 }, { 0.62, 11.3 }, { 0.62, 12.1 } }
local SQUEEZE = { { 0.9, 0 }, { 0.95, 0.2 }, { 0.95, 4.6 }, { 0.5, 5.4 }, { 0.22, 6.6 } }
local SEAU = { { 2.6, 0 }, { 2.8, 0.3 }, { 3.2, 4.2 }, { 3.35, 4.4 } }
local BOL = { { 1.0, 0 }, { 1.6, 0.5 }, { 2.1, 1.8 } }
local TIREUSE = { { 0.9, 0 }, { 0.9, 15.5 }, { 0.6, 16.5 }, { 0.15, 16.8 } }



local function modele(m, groupe)
	local c = ClientsideModel(m, groupe or RENDERGROUP_OPAQUE)
	if not IsValid(c) then return nil end
	c:SetNoDraw(true)
	S.modeles[#S.modeles + 1] = c
	return c
end
BT.ModeleClient = modele



local function sequence(m, noms)
	if m.kvnNoms == noms and m.kvnSeq then return m.kvnSeq end
	if m.kvnNoms == noms and CurTime() < (m.kvnSeqT or 0) then return nil end
	m.kvnNoms = noms
	m.kvnSeq = nil
	for _, n in ipairs(noms) do
		local s = m:LookupSequence(n)
		if s and s > 0 then
			m.kvnSeq = s
			m.kvnDuree = max(0.5, m:SequenceDuration(s) or 1)
			m:ResetSequence(s)
			return s
		end
	end
	m.kvnSeqT = CurTime() + 0.5
	return nil
end
BT.Sequence = sequence

BT.ANIMS = {
	repos = { "idle_all_01", "idle_all_02", "pose_standing_02" },
	marche = { "walk_all", "walk_all_moderate" },
	fache = { "idle_all_angry", "idle_all_01" },
	leve = { "taunt_cheer", "taunt_salute", "idle_all_01" },
	rire = { "taunt_laugh", "taunt_cheer", "idle_all_01" },
	danse = { "taunt_dance", "taunt_robot", "taunt_muscle" },
	saut = { "taunt_cheer", "taunt_dance" },

	assis = { "sit", "sit_zen" },
}
local A = BT.ANIMS


local ANGV = Angle()
function BT.DessinerPnj(m, pos, lacet, noms, t0, vitesse, boucle, roulis)
	if not IsValid(m) then return false end
	local s = sequence(m, noms)
	if not s then return false end
	m:SetPos(pos)
	ANGV:SetUnpacked(0, lacet, roulis or 0)
	m:SetAngles(ANGV)
	local age = (CurTime() - (t0 or 0)) * (vitesse or 1)
	local cy = age / m.kvnDuree
	m:SetCycle(boucle == false and Clamp(cy, 0, 1) or (cy % 1))
	m:SetupBones()
	m:DrawModel()
	return true
end





local VB, AB0, V0 = Vector(), Angle(0, 0, 0), Vector(0, 0, 0)
local BASSIN_DEFAUT = Vector(-2, 0, 21)
function BT.DecalageBassin(m)
	if m.kvnBassin then return m.kvnBassin end
	if not m.kvnSeq then return nil end
	m:SetPos(V0)
	m:SetAngles(AB0)
	m:SetCycle(0)
	if m.InvalidateBoneCache then m:InvalidateBoneCache() end
	m:SetupBones()
	local os_ = m:LookupBone("ValveBiped.Bip01_Pelvis")
	local p = os_ and m:GetBonePosition(os_)

	if not p or p.z < 5 or p.z > 40 or math.abs(p.x) > 20 or math.abs(p.y) > 20 then return BASSIN_DEFAUT end
	m.kvnBassin = Vector(p.x, p.y, p.z)
	return m.kvnBassin
end

function BT.DessinerAssis(m, bassin, lacet, t0)
	if not IsValid(m) then return false end
	if not sequence(m, A.assis) then return false end
	local o = BT.DecalageBassin(m)
	if not o then return false end
	local r = math.rad(lacet or 0)
	local c, s = cos(r), sin(r)
	VB:SetUnpacked(bassin.x - (o.x * c - o.y * s), bassin.y - (o.x * s + o.y * c), bassin.z - o.z)
	return BT.DessinerPnj(m, VB, lacet, A.assis, t0, 1, true)
end



function S.Vider()
	for _, m in ipairs(S.modeles) do if IsValid(m) then m:Remove() end end
	for _, f in pairs(S.formes) do if f and f.Destroy then f:Destroy() end end
	local d = S.scene and BT.Dessins[S.scene.genre]
	if d and d.vider then d.vider() end
	S.modeles, S.formes, S.pile = {}, {}, nil
	S.clients, S.bulles, S.vides = {}, {}, {}
	S.scene, S.verre, S.verse, S.shaker, S.poste = nil, nil, nil, nil, nil
	for _, h in ipairs(CROCHETS) do hook.Remove(h[1], h[2]) end
end



local function lumiere(p)
	local l = render.GetLightColor and render.GetLightColor(p)
	if not l then return 1 end
	return Clamp(0.55 + (l.x + l.y + l.z) / 3 * 1.6, 0.55, 1.15)
end

local function forme(cle, f)
	local m = S.formes[cle]
	if m == nil then
		m = f() or false
		S.formes[cle] = m
	end
	return m
end
BT.Forme = forme

local MTX = Matrix and Matrix() or nil
local function dessinerForme(m, pos, ang, echelle, mat)
	if not m or not MTX then return end
	MTX:Identity()
	MTX:SetTranslation(pos)
	if ang then MTX:SetAngles(ang) end
	if echelle then MTX:Scale(echelle) end
	render.SetMaterial(mat or MAT_O)
	cam.PushModelMatrix(MTX)
	m:Draw()
	cam.PopModelMatrix()
end
BT.DessinerForme = dessinerForme


local function construirePoste()
	local l = BT.ObjetsPoste()
	local M = C.Modeles.boite
	local poste = {}
	for _, o in ipairs(l) do
		local x = { o = o, id = o.id, lum = lumiere(o.base + Vector(0, 0, 6)) }
		local ing = CB.ingredients[o.id]
		if o.genre == "dose" and o.id ~= "citron" and o.id ~= "tireuse" then
			local mdl = BT.ModeleOuNil(M.bouteille)
			if mdl and ing.skin then
				x.csm = modele(mdl)
				if x.csm then x.csm:SetSkin(ing.skin) end
			end
			x.couleur = ing.couleur
		elseif o.id == "tireuse" then
			local mdl = BT.ModeleOuNil(M.tireuse)
			if mdl then x.csm = modele(mdl) end
		elseif o.id == "shaker" then
			x.csm = modele(BT.Modele(M.shaker))
		elseif o.id == "glace" then
			local mdl = BT.ModeleOuNil(M.glace)
			if mdl then x.csm = modele(mdl) end
		end
		if x.csm then
			x.csm:SetPos(o.base)
			x.csm:SetAngles(Angle(0, 0, 0))
		end
		poste[o.id] = x
	end
	return poste
end

local ANG_ZERO = Angle(0, 0, 0)
local VTMP, VPOS, VTMP2 = Vector(), Vector(), Vector()
local ANGP = Angle()
local MOUSSE = { Vector(-1.6, -1.6, -0.2), Vector(1.6, 1.6, 0.35) }
local LED = { Vector(-0.3, -58, -0.4), Vector(0.3, 58, 0.4) }
local LED_POS = Vector(-10044.6, 5660, 77)
local TP = CB.lieux.bar.poste.tapis
local TAPIS_HAUT = Vector(TP.x, TP.y, TP.z + 4)
local TAPIS_FILET = Vector(TP.x, TP.y, TP.z + 3.5)


local function formeBouteille(id, lum, vide)
	local ing = CB.ingredients[id]
	local c = ing.couleur
	local liquide = vide and { 120, 130, 135, 110 } or { c[1] * 0.85, c[2] * 0.85, c[3] * 0.85, 235 }
	local etiq = vide and { 240, 106, 90, 255 } or { min(255, c[1] * 0.4 + 150), min(255, c[2] * 0.4 + 150), min(255, c[3] * 0.4 + 150), 255 }
	return forme("bouteille:" .. id .. (vide and ":vide" or "") .. ":" .. floor(lum * 20), function()
		return tourner(BOUTEILLE, { liquide, liquide, etiq, liquide, liquide, { 40, 40, 44, 255 }, { 190, 196, 204, 255 } }, lum, nil, true)
	end)
end

local function formeVerre(type_, lum)
	return forme("verre:" .. type_ .. ":" .. floor(lum * 20), function()
		return tourner(PROFILS[type_], { 214, 236, 246, 72 }, lum, 72, true)
	end)
end
BT.FormeVerre = formeVerre


local FLUTE = { { 1.35, 0 }, { 1.3, 0.15 }, { 0.2, 0.35 }, { 0.16, 3.6 }, { 0.55, 4.0 }, { 0.95, 5.6 }, { 1.05, 8.6 } }
local FLUTE_VIN = { { 0.01, 4.1 }, { 0.5, 4.15 }, { 0.86, 5.6 }, { 0.93, 7.2 }, { 0.01, 7.2 } }

function BT.DessinerFlute(pos, lum)
	dessinerForme(forme("flute_vin:" .. floor(lum * 20), function()
		return tourner(FLUTE_VIN, { 236, 206, 120, 225 }, lum, 225, true)
	end), pos, nil, nil, MAT_T)
	dessinerForme(forme("flute:" .. floor(lum * 20), function()
		return tourner(FLUTE, { 222, 238, 246, 80 }, lum, 80, true)
	end), pos, nil, nil, MAT_T)
end


local function formeLiquide(type_, niveau, c, lum)
	local I = INTERIEURS[type_]
	if not I or niveau <= 0 then return false end
	local n = Clamp(floor(niveau * 20 + 0.5), 1, 20)
	return forme(string.format("liq:%s:%d:%d:%d:%d:%d", type_, n, floor(c[1] / 8), floor(c[2] / 8), floor(c[3] / 8), floor(lum * 10)), function()
		local z0, z1, rf = I[1], I[2], I[3]
		local zt = z0 + (z1 - z0) * n / 20
		local prof = {}
		for k = 0, 4 do
			local z = z0 + (zt - z0) * k / 4
			prof[#prof + 1] = { rf(z) - 0.05, z }
		end
		prof[#prof + 1] = { 0.01, zt }
		return tourner(prof, { c[1], c[2], c[3], 215 }, lum, 215, true)
	end)
end
BT.FormeLiquide = formeLiquide


local MELANGE = { 0, 0, 0 }
local function melange(v)
	local r, g, b, tot = 0, 0, 0, 0
	for _, l in ipairs(v.lignes) do
		local ing = CB.ingredients[l.id]
		local d = (l.dose or 0) + (S.verse and S.verse.id == l.id and S.verse.encours or 0)
		if ing and ing.couleur and d > 0 then
			r, g, b, tot = r + ing.couleur[1] * d, g + ing.couleur[2] * d, b + ing.couleur[3] * d, tot + d
		end
	end
	if S.verse and tot == 0 then
		local ing = CB.ingredients[S.verse.id]
		if ing and ing.couleur then return ing.couleur, 0 end
	end
	if tot <= 0 then return nil, 0 end
	MELANGE[1], MELANGE[2], MELANGE[3] = r / tot, g / tot, b / tot
	return MELANGE, tot
end


local function plein(v)
	local t = 0
	for _, l in ipairs(v.lignes) do t = t + (l.cible or 0) end
	return max(4, t)
end

local GLACONS = { { 0.5, 0.3, 0.2 }, { -0.55, 0.25, 0.9 }, { 0.05, -0.6, 1.5 }, { 0.3, 0.45, 2.3 } }


function BT.DessinerVerre(v, pos, ang, lum, niveauForce)
	local I = INTERIEURS[v.type]
	if not I then return end
	local c, tot = melange(v)
	local niveau = niveauForce or (tot > 0 and Clamp(tot / plein(v), 0.04, 1) or 0)
	if c and niveau > 0 then dessinerForme(formeLiquide(v.type, niveau, c, lum), pos, ang, nil, MAT_T) end

	local glace, menthe = false, false
	for _, l in ipairs(v.lignes) do
		if l.id == "glace" and l.fait then glace = true end
		if l.id == "menthe" and l.fait then menthe = true end
	end

	if (glace or menthe) and not v.dansShaker then
		local cle = "garni:" .. v.type .. (glace and "g" or "") .. (menthe and "m" or "")
		dessinerForme(forme(cle, function()
			local l = {}
			if glace then
				for _, g in ipairs(GLACONS) do
					if g[3] + I[1] < I[2] - 0.4 then l[#l + 1] = { g[1], g[2], I[1] + 0.5 + g[3], 0.5, 0.5, 0.5, 20, { 226, 244, 255, 150 } } end
				end
			end
			if menthe then
				for i = 1, 3 do l[#l + 1] = { cos(i * 2.1) * 0.6, sin(i * 2.1) * 0.6, I[2] - 0.6, 0.35, 0.12, 0.05, i * 50, { 70, 176, 84, 255 } } end
			end
			return boites(l, 1)
		end), pos, ang, nil, MAT_T)
	end
	if v.type == "pinte" and niveau > 0.5 then
		render.SetColorMaterial()
		VTMP:SetUnpacked(pos.x, pos.y, pos.z + I[1] + (I[2] - I[1]) * niveau + 0.15)
		render.DrawBox(VTMP, ang or ANG_ZERO, MOUSSE[1], MOUSSE[2], K.mousse)
	end
	dessinerForme(formeVerre(v.type, lum), pos, ang, nil, MAT_T)
end



local PL = CB.lieux.bar.poste
local TAPIS = PL.tapis



local function teinter(x)
	local c = x.couleur
	if not c then return end
	if S.vides[x.id] then render.SetColorModulation(0.55, 0.57, 0.6) return end
	render.SetColorModulation(0.3 + 0.7 * c[1] / 255, 0.3 + 0.7 * c[2] / 255, 0.3 + 0.7 * c[3] / 255)
end

local function dessinerPoste(sc)
	if not S.poste then S.poste = construirePoste() end
	local now = CurTime()
	for id, x in pairs(S.poste) do
		local o = x.o
		local vs = S.verse
		local versant = vs and vs.id == id
		if versant and id ~= "tireuse" then

			local t = Clamp((now - vs.debut_local) / 0.25, 0, 1)
			local e = t * t * (3 - 2 * t)
			local cote = o.base.y >= TAPIS.y and 1 or -1
			local r = math.rad(cote * 112 * e)

			local ux, uy, uz = 0, -sin(r), cos(r)
			local bx, by, bz = TAPIS.x - ux * 12, TAPIS.y - uy * 12, TAPIS.z + 7.5 - uz * 12
			VPOS:SetUnpacked(o.base.x + (bx - o.base.x) * e, o.base.y + (by - o.base.y) * e, o.base.z + (bz - o.base.z) * e)
			local pos = VPOS
			ANGP:SetUnpacked(0, 0, cote * 112 * e)
			local ang = ANGP
			x.bouche = x.bouche or Vector()
			x.bouche:SetUnpacked(pos.x + ux * 12, pos.y + uy * 12, pos.z + uz * 12)
			if x.csm then
				x.csm:SetPos(pos)
				x.csm:SetAngles(ang)
				x.csm:SetupBones()
				teinter(x)
				x.csm:DrawModel()
				render.SetColorModulation(1, 1, 1)
			else
				local f = id == "citron" and forme("citron", function() return tourner(SQUEEZE, { 150, 200, 70, 255 }, x.lum, nil, true) end)
					or formeBouteille(id, x.lum, false)
				dessinerForme(f, pos, ang)
			end
			x.versant = e >= 0.99
		else
			x.versant = false
			if x.csm then

				if not (id == "shaker" and S.shaker and S.shaker.actif) then
					x.csm:SetPos(o.base)
					x.csm:SetAngles(ANG_ZERO)
					x.csm:SetupBones()
					teinter(x)
					x.csm:DrawModel()
					render.SetColorModulation(1, 1, 1)
				end
			elseif o.genre == "verre" then
				dessinerForme(formeVerre(id, x.lum), o.base)
				VTMP:SetUnpacked(o.base.x - 1, o.base.y, o.base.z + 0.1)
				dessinerForme(formeVerre(id, x.lum), VTMP, nil, nil, MAT_T)
			elseif id == "glace" then
				dessinerForme(forme("seau", function() return tourner(SEAU, { 168, 176, 184, 255 }, x.lum, nil, true) end), o.base)
				dessinerForme(forme("seau_glace", function()
					local l = {}
					for i = 1, 7 do l[i] = { cos(i * 0.9) * 1.6, sin(i * 0.9) * 1.6, 4.1 + (i % 2) * 0.3, 0.5, 0.5, 0.5, i * 23, { 226, 244, 255, 160 } } end
					return boites(l, x.lum)
				end), o.base, nil, nil, MAT_T)
			elseif id == "menthe" then
				dessinerForme(forme("bol", function() return tourner(BOL, { 230, 226, 214, 255 }, x.lum, nil, true) end), o.base)
				dessinerForme(forme("bol_menthe", function()
					local l = {}
					for i = 1, 6 do l[i] = { cos(i * 1.05) * 1.0, sin(i * 1.05) * 1.0, 1.7 + (i % 3) * 0.15, 0.6, 0.25, 0.05, i * 37, { 70, 176, 84, 255 } } end
					return boites(l, x.lum)
				end), o.base)
			elseif id == "citron" then
				dessinerForme(forme("citron", function() return tourner(SQUEEZE, { 150, 200, 70, 255 }, x.lum, nil, true) end), o.base)
			elseif id == "tireuse" then
				dessinerForme(forme("tireuse", function() return tourner(TIREUSE, { 200, 206, 214, 255 }, x.lum, nil, true) end), o.base)

				local tire = S.verse and S.verse.id == "tireuse"
				dessinerForme(forme(tire and "tireuse_tire" or "tireuse_bec", function()
					return boites({ { -2.45, 0, 15.5, 1.75, 0.25, 0.25, 0, { 236, 248, 255, 255 } },
						{ tire and -3.2 or -2.4, 0, 17.9, tire and 0.9 or 0.3, 0.3, 1.7, 0, { 24, 24, 28, 255 } } }, x.lum)
				end), o.base)
			elseif o.genre == "dose" then
				dessinerForme(formeBouteille(id, x.lum, S.vides[id] == true), o.base)
			end
		end
	end

	local v = S.verre
	if v then
		local lum = S.poste.tireuse and S.poste.tireuse.lum or 1
		local pos = TAPIS
		if S.verse and S.verse.id == "tireuse" then
			local b = S.poste.tireuse.o.base
			VTMP2:SetUnpacked(b.x - 2.6, b.y, b.z)
			pos = VTMP2
		end
		BT.DessinerVerre(v, pos, nil, lum, v.dansShaker and 0 or nil)
	end

	local vs = S.verse
	if vs and v then
		local x = S.poste[vs.id]
		local ing = CB.ingredients[vs.id]
		if x and ing and ing.couleur then
			vs.coul = COUL_ING[vs.id] or K.jaune
			render.SetColorMaterial()
			if vs.id == "tireuse" then
				local b = x.o.base
				vs.a = vs.a or Vector(b.x - 2.6, b.y, b.z + 15.2)
				vs.b = vs.b or Vector(b.x - 2.6, b.y, b.z + 3)
				render.DrawBeam(vs.a, vs.b, 0.35, 0, 1, vs.coul)
			elseif x.versant and x.bouche then
				render.DrawBeam(x.bouche, TAPIS_FILET, 0.28, 0, 1, vs.coul)
			end
		end
	end

	if sc.A >= 3 then
		render.SetColorMaterial()
		render.DrawBox(LED_POS, ANG_ZERO, LED[1], LED[2], K.neon)
	end
end



local VCLI, VMAIN = Vector(), Vector()


function BT.LePong(pts, t, out)
	local tot = 0
	for k = 2, #pts do tot = tot + pts[k - 1]:Distance(pts[k]) end
	local reste = Clamp(t, 0, 1) * tot
	for k = 2, #pts do
		local a, b = pts[k - 1], pts[k]
		local l = a:Distance(b)
		if reste <= l or k == #pts then
			local u = l > 0 and Clamp(reste / l, 0, 1) or 1
			out:SetUnpacked(a.x + (b.x - a.x) * u, a.y + (b.y - a.y) * u, a.z + (b.z - a.z) * u)
			return out, math.deg(math.atan2(b.y - a.y, b.x - a.x)), u
		end
		reste = reste - l
	end
	return out, 0, 1
end




local DEVANT_BAR = 50
local function trajetBar(c)
	c.trajet = c.trajet or { Vector(), Vector(), Vector() }
	local T = c.trajet
	local ent = CB.lieux.bar.porte_dedans or CB.lieux.bar.entree
	T[1]:SetUnpacked(ent.x, ent.y, ent.z)
	T[2]:SetUnpacked(c.pos.x + DEVANT_BAR, c.pos.y, c.pos.z)
	T[3]:SetUnpacked(c.pos.x, c.pos.y, c.pos.z)

	local B = CB.lieux.bar
	local so = B.porte_sortie or ent
	c.retour = c.retour or { Vector(), Vector(), Vector(), Vector() }
	c.retour[1]:Set(T[3]) c.retour[2]:Set(T[2])
	c.retour[3]:SetUnpacked(c.pos.x + (B.recul_sortie or DEVANT_BAR), c.pos.y, c.pos.z)
	c.retour[4]:SetUnpacked(so.x, so.y, so.z)
	return T
end
BT.TrajetBar = trajetBar


local function dessinerClient(c, now)
	local m = c.m
	if not IsValid(m) then return end
	local e = c.etat
	local pos, lacet = c.pos, c.lacet
	local noms, t0, boucle, vit = A.repos, c.t, true, 1
	local dep = c.depart and (now - c.depart) or -1
	local blend = 1
	if e == ETAT.ENTRE then
		local t = Clamp((now - c.t) / CB.comptoir.marche_s, 0, 1)
		local p, l = BT.LePong(trajetBar(c), t, VCLI)
		pos = p

		lacet = t < 0.94 and l or c.lacet
		noms = t < 0.97 and A.marche or A.repos

		blend = Clamp((now - c.t) / 0.6, 0, 1)
	elseif e == ETAT.SERVI then
		if dep < 0 then
			noms, boucle = (c.extra == 2 and A.leve or (c.extra == 1 and A.leve or A.repos)), c.extra == 0
			t0 = c.t
		end
	elseif e == ETAT.PARTI then
		if dep < 0 then noms, boucle = A.fache, true end
	end
	if c.reaction and now - c.reaction.t < 1.5 then noms, t0, boucle = c.reaction.noms, c.reaction.t, false end

	if dep >= 0 then
		local t = Clamp(dep / 4, 0, 1)
		if t >= 1 then return end
		trajetBar(c)
		local p, l = BT.LePong(c.retour, t, VCLI)
		pos = p
		lacet = l
		noms, boucle = A.marche, true
		if t > 0.75 then blend = 1 - (t - 0.75) / 0.25 end
	end
	if blend < 1 then render.SetBlend(blend) end
	local ok = BT.DessinerPnj(m, pos, lacet, noms, t0, vit, boucle)
	render.SetBlend(1)
	if not ok then return end

	if e == ETAT.SERVI and c.verre and dep < 4 then
		local os = m:LookupBone("ValveBiped.Bip01_R_Hand")
		local p = os and m:GetBonePosition(os)
		if p then
			VMAIN:SetUnpacked(p.x, p.y, p.z - 2)
			BT.DessinerVerre(c.verre, VMAIN, nil, 1, 0.7)
		end
	end
	c.tete = c.tete or Vector()
	c.tete:SetUnpacked(pos.x, pos.y, pos.z + 80)
	return c.tete
end



local BQ = Vector()
local BA = Angle()




local function enPause()
	local m = CM.cl and CM.cl.m
	return m ~= nil and m.etat == CM.ETAT.MORT
end
BT.EnPause = enPause


function BT.HeurePatience()
	if enPause() then
		S.gel = S.gel or CurTime()
		return S.gel
	end
	S.gel = nil
	return CurTime()
end


local function bulleCommande(c, now, choisi)
	if not c.tete then return end
	local e = c.etat
	if e ~= ETAT.ATTEND and e ~= ETAT.PRIS then return end
	local eye = EyePos()
	if eye:DistToSqr(c.tete) > 900 * 900 then return end
	local yaw = (eye - c.tete):Angle().y
	BA:SetUnpacked(0, yaw + 90, 90)
	BQ:SetUnpacked(c.tete.x, c.tete.y, c.tete.z + 6)
	local reste = Clamp((c.patience_fin - now) / max(1, c.patience_s), 0, 1)
	local cache = c.extra > 0 and now - c.t_attend > CB.comptoir.memoire_s
	local txt = c.commande
	if cache and c.extra == 1 then txt = "Cocktail de la maison" end
	cam.Start3D2D(BQ, BA, 0.05)
		surface.SetFont("KvnEnt.Boite.Bulle")
		local tw = surface.GetTextSize(txt)
		local w = max(tw, 160) + 56
		draw.RoundedBox(22, -w / 2, -46, w, 84, choisi and K.encre or K.encreF)
		if choisi then
			surface.SetDrawColor(K.jaune)
			surface.DrawOutlinedRect(-w / 2, -46, w, 84, 3)
		end
		draw.SimpleText(txt, "KvnEnt.Boite.Bulle", 0, -12, K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local bw = w - 48
		draw.RoundedBox(4, -bw / 2, 20, bw, 8, K.piste)
		draw.RoundedBox(4, -bw / 2, 20, max(8, bw * reste), 8, reste > 0.5 and K.menthe or (reste > 0.25 and K.jaune or K.corail))
	cam.End3D2D()
end



local SHAKER_ANG = Angle()
local function dessinerShaker(sc)
	local s = S.shaker
	if not (s and s.actif) then return end

	if BT.Vivant and not BT.Vivant() then return end
	local x = S.poste and S.poste.shaker
	if not (x and IsValid(x.csm)) then return end
	local ang = EyeAngles()
	local now = CurTime()

	local lacet = ang.y
	s.lacet = s.lacet or lacet
	local d = math.AngleDifference(lacet, s.lacet)
	s.lacet = s.lacet + d * min(1, FrameTime() * 10)
	local choc = max(0, 1 - (now - (s.coup_t or -9)) * 6)
	local f, r, u = ang:Forward(), ang:Right(), ang:Up()
	local p = EyePos() + f * 15 + r * (4 - Clamp(d, -15, 15) * 0.25) - u * (6 - choc * 1.2)
	SHAKER_ANG:SetUnpacked(ang.p + 15 + choc * 12, ang.y + 10, Clamp(-d * 2.2, -40, 40))
	x.csm:SetPos(p - SHAKER_ANG:Up() * 5)
	x.csm:SetAngles(SHAKER_ANG)
	cam.IgnoreZ(true)
	x.csm:SetupBones()
	x.csm:DrawModel()
	cam.IgnoreZ(false)
end



local BAR = {}
BT.Dessins.bar = BAR
local HAPPY_POS = CB.lieux.bar.comptoir + Vector(60, 0, 110)



local VPILE = Vector()
local function dessinerPile(sc)
	local R = CB.lieux.bar.reserve
	local n = math.min((sc.pile or 0) - (sc.rang == 2 and 1 or 0), #R.pile)
	if n <= 0 then return end
	S.pile = S.pile or {}
	for i = 1, n do
		local m = S.pile[i]
		if m == nil then
			m = modele(BT.Modele(C.Modeles.boite.caisse)) or false
			S.pile[i] = m

			if m then m:SetAngles(Angle(0, R.lacet + ((i % 3) - 1) * 3, 0)) end
		end
		if m then
			local o = R.pile[i]
			VPILE:SetUnpacked(R.caisse.x + o.x, R.caisse.y + o.y, R.caisse.z + o.z)
			m:SetPos(VPILE)
			m:SetupBones()
			m:DrawModel()
		end
	end
end

function BAR.monde(sc)
	local now = CurTime()
	dessinerPoste(sc)
	dessinerPile(sc)
	for _, c in pairs(S.clients) do dessinerClient(c, now) end
	if S.employe then
		local p = CB.lieux.bar.employe
		BT.DessinerPnj(S.employe, p.pos, p.lacet, A.repos, 0, 1, true)
	end

	if sc.happy then
		local dl = DynamicLight and DynamicLight(4096 + 7)
		if dl then
			dl.pos = HAPPY_POS
			dl.r, dl.g, dl.b, dl.brightness, dl.size, dl.decay, dl.dietime = 255, 140, 50, 1.4, 520, 1000, now + 0.2
		end
	end
end

function BAR.translucide(sc)
	local now = BT.HeurePatience()
	for i, c in pairs(S.clients) do bulleCommande(c, now, sc.rang == 2 and S.choisi == i or (sc.rang == 1 and true)) end
	dessinerShaker(sc)
end



local LECTEURS = {}

LECTEURS[OP.SCENE] = function()
	local genre = net.ReadUInt(3)
	local d = BT.Dessins[({ "bar", "club", "vip" })[genre] or "bar"]
	if genre == 1 then
		local sc = { genre = "bar", rang = net.ReadUInt(3), niveau = net.ReadUInt(6), n = net.ReadUInt(4), A = net.ReadUInt(3), B = net.ReadUInt(3) }
		sc.happy = net.ReadBool()
		local emp = net.ReadBool()
		sc.employe = net.ReadString()
		sc.stock_bas = net.ReadBool()
		sc.id = net.ReadUInt(16)
		sc.pile = net.ReadUInt(3)
		if S.scene and S.scene.id ~= sc.id then S.Vider() end
		S.scene = sc
		S.debut = RealTime()
		if emp then S.employe = modele(BT.Modele(C.Modeles.boite.barman)) end
	elseif d and d.scene then
		d.scene(genre)
	end
	BT.Brancher()
end

LECTEURS[OP.FIN] = function()
	net.ReadUInt(16)
	S.Vider()
end

LECTEURS[OP.CLIENT] = function()
	local i = net.ReadUInt(5)
	local etat = net.ReadUInt(4)
	local mdl = net.ReadString()
	local nom = net.ReadString()
	local femme = net.ReadBool()
	local pos = net.ReadVector()
	local lacet = net.ReadUInt(9)
	local commande = net.ReadString()
	local pf = net.ReadFloat()
	local ps = net.ReadFloat()
	local extra = net.ReadUInt(8)
	local verre = net.ReadString()
	local secoue = net.ReadBool()
	local lignes = {}
	for k = 1, net.ReadUInt(4) do lignes[k] = { id = net.ReadString(), cible = net.ReadFloat() } end
	local c = S.clients[i]
	if not c then
		c = { idx = i, t = CurTime() }
		S.clients[i] = c
	end
	if c.mdl ~= mdl and mdl ~= "" then
		c.mdl = mdl
		c.m = modele(mdl)
	end
	local avant = c.etat
	c.nom, c.femme, c.lacet, c.commande, c.patience_fin, c.patience_s, c.extra = nom, femme, lacet, commande, pf, ps, extra
	c.verreType, c.secoue, c.recette_lignes = verre, secoue, lignes
	if etat == ETAT.ENTRE then
		c.de = CB.lieux.bar.entree
		c.pos = pos
		c.t = CurTime()
	else
		c.pos = pos
	end
	if etat ~= avant then
		c.t = CurTime()
		if etat == ETAT.ATTEND and avant ~= ETAT.PRIS then c.t_attend = CurTime() end
		if etat == ETAT.SERVI then

			c.verre = (S.verre and S.verre.pour == i) and S.verre
				or { type = verre ~= "" and verre or "pinte", lignes = { { id = "tireuse", cible = 25, dose = 25, fait = true } } }
			c.depart = CurTime() + 3
			BT.Son(extra >= 1 and (femme and C.Modeles.boite.sons.merci.femme or C.Modeles.boite.sons.merci.homme) or nil, c.tete or pos)
		elseif etat == ETAT.PARTI then
			c.depart = CurTime() + 1.4
			BT.Son(femme and C.Modeles.boite.sons.parti.femme or C.Modeles.boite.sons.parti.homme, c.tete or pos)
		elseif etat == ETAT.PRIS then
			S.choisi = i
		end
		if avant == ETAT.PRIS and S.choisi == i then S.choisi = nil end
	elseif etat == ETAT.SERVI and extra == 2 then
		c.t = CurTime()
		c.depart = CurTime() + 2.4
	end
	c.etat = etat
	if etat == ETAT.SERVI and extra == 2 then c.extra = 2 end
end

LECTEURS[OP.VERRE] = function()
	if not net.ReadBool() then
		S.verre = nil
		if S.verse then S.verse = nil BT.SonBoucle(nil) end
		return
	end
	local v = { type = net.ReadString(), pour = net.ReadUInt(5), lignes = {} }
	local n = net.ReadUInt(4)
	for i = 1, n do
		v.lignes[i] = { id = net.ReadString(), cible = net.ReadFloat(), dose = net.ReadFloat(), fait = net.ReadBool(), etat = net.ReadUInt(2) }
	end
	v.secoue = net.ReadBool()
	v.dansShaker = net.ReadBool()
	v.ecarts = net.ReadUInt(4)
	local avant = S.verre

	if not avant then BT.Son(C.Modeles.boite.sons.verre_pose, TAPIS)
	elseif avant and v.ecarts > (avant.ecarts or 0) then BT.Son(C.Modeles.boite.sons.vider, TAPIS) end
	if avant then
		for i, l in ipairs(v.lignes) do
			local a = avant.lignes[i]
			if a and not a.fait and l.fait and (l.id == "glace" or l.id == "menthe") then
				BT.Son(l.id == "glace" and C.Modeles.boite.sons.glace or C.Modeles.boite.sons.menthe, TAPIS)
			end
		end
	end
	S.verre = v
	if S.verse then S.verse = nil BT.SonBoucle(nil) end
	if not v.dansShaker and S.shaker and S.shaker.actif then S.shaker = nil end
end

LECTEURS[OP.VERSE] = function()
	local vs = { id = net.ReadString(), t0 = net.ReadFloat(), debit = net.ReadFloat(), cible = net.ReadFloat(), marge = net.ReadFloat(),
		deja = net.ReadFloat(), debut_local = CurTime(), encours = 0 }
	S.verse = vs
	local ing = CB.ingredients[vs.id]
	BT.SonBoucle(ing and ing.gazeux and C.Modeles.boite.sons.gazeux or C.Modeles.boite.sons.verser)
end

LECTEURS[OP.SHAKER] = function()
	local coups, total, actif = net.ReadUInt(4), net.ReadUInt(4), net.ReadBool()
	local s = S.shaker
	if actif then
		if not s then s = { actif = true } S.shaker = s end
		if coups > (s.coups or 0) then
			s.coup_t = CurTime()
			BT.Son(coups % 2 == 0 and C.Modeles.boite.sons.shaker or C.Modeles.boite.sons.shaker2, EyePos())
		end
		s.coups, s.total = coups, total
	else
		S.shaker = nil
	end
end

LECTEURS[OP.BOUTEILLE] = function()
	S.vides = {}
	for _ = 1, net.ReadUInt(3) do S.vides[net.ReadString()] = true end
end

LECTEURS[OP.BULLE] = function()
	local b = { genre = net.ReadUInt(3), pos = net.ReadVector(), texte = net.ReadString(), montant = net.ReadUInt(32), t = RealTime() }


	if b.genre == 1 then
		if b.montant > 0 then b.ligne = "+" .. E.Somme(b.montant) end
		BT.Son(C.Modeles.boite.sons.pourboire, b.pos)
	end

	if b.genre == 4 or b.genre == 2 then
		for _, c in pairs(S.clients) do
			if c.tete and c.tete:DistToSqr(b.pos) < 60 * 60 then
				c.reaction = { t = CurTime(), noms = A.fache }
				if b.genre == 4 then BT.Son(c.femme and C.Modeles.boite.sons.grimace.femme or C.Modeles.boite.sons.grimace.homme, c.tete) end
			end
		end
	end
	S.bulles[#S.bulles + 1] = b
	while #S.bulles > 6 do table.remove(S.bulles, 1) end
end

net.Receive(BT.NET, function()
	local op = net.ReadUInt(BT.OP_BITS)
	local f = LECTEURS[op] or (BT.Lecteurs and BT.Lecteurs[op])
	if f then f() end
	if op == OP.FIN then return end
	if S.scene or (BT.Lecteurs and BT.Lecteurs[op]) then BT.Brancher() end
end)
BT.LECTEURS = LECTEURS



local function son(chemin, pos)
	if not chemin then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	if pos and sound and sound.Play then sound.Play(chemin, pos, 62, 100, 0.7) else p:EmitSound(chemin, 60, 100, 0.6) end
end
BT.Son = son

local boucle
function BT.SonBoucle(chemin)
	local p = LocalPlayer()
	if not IsValid(p) then return end
	if boucle then boucle:Stop() boucle = nil end
	if not chemin then return end
	boucle = CreateSound and CreateSound(p, chemin) or nil
	if boucle then boucle:PlayEx(0.45, 100) end
end



local H = CM.HUD



function BT.Zone(nom, x, y, w, h)
	local L = CM.cl and CM.cl.L
	if not L or not L.zones then return end
	L.boite = L.boite or {}
	local z = L.boite[nom]
	if not z then
		z = { nom = nom, 0, 0, 0, 0 }
		L.boite[nom] = z
		L.zones[#L.zones + 1] = z
	end
	z[1], z[2], z[3], z[4] = x - 6, y - 6, w + 12, h + 12
end



function BT.PlaceSousCarte()
	local L = CM.cl and CM.cl.L
	if not (L and L.carte) then return nil end
	local k = L.k
	local bas = L.carte.y + L.carte.h
	if L.nouveau and CM.cl.nouveau then bas = L.nouveau.y + L.nouveau.h end
	local y = bas + 8 * k

	local limite = L.H
	for i = 1, (L.zonesKaven or 0) do
		local z = L.zones[i]
		if z and z[1] < L.carte.x + L.carte.w and z[1] + z[3] > L.carte.x and z[2] >= y then limite = min(limite, z[2] - 10 * k) end
	end
	return L.carte.x, y, L.carte.w, limite - y, k, L
end


local function clientMontre(sc, ply)
	if S.verre then return S.clients[S.verre.pour] end
	if sc.rang == 1 then
		for _, c in pairs(S.clients) do if c.etat == ETAT.ATTEND then return c end end
		return nil
	end
	local vise = S.viseClient
	return vise or S.clients[S.choisi or 0]
end

local function ligneTexte(l, ing)
	if l.id == "glace" then return "Glace" end
	if l.id == "menthe" then return "Menthe" end
	if l.id == "tireuse" then return "Pression jusqu'au trait" end
	local s = (ing and ing.nom or l.id) .. " " .. (l.cible == floor(l.cible) and floor(l.cible) or string.gsub(string.format("%.1f", l.cible), "%.", ",")) .. " cl"
	return s
end

local RECETTE = {}
local CLE_RECETTE


local function bonDeCommande(sc, now)
	local c = clientMontre(sc, LocalPlayer())
	local x, y, w, dispo, k = BT.PlaceSousCarte()
	if not x or not c or not c.recette_lignes then return end
	local v = S.verre
	local cache = c.extra > 0 and c.t_attend and now - c.t_attend > CB.comptoir.memoire_s

	local cle = tostring(c.idx) .. (v and ("v" .. #v.lignes) or "") .. (cache and "c" or "")
	if v then for _, l in ipairs(v.lignes) do cle = cle .. (l.fait and "1" or "0") .. floor((l.dose or 0) * 10) end
		cle = cle .. (v.secoue and "s" or "") .. (S.shaker and (S.shaker.coups or 0) or "") end
	if cle ~= CLE_RECETTE then
		CLE_RECETTE = cle
		for i = #RECETTE, 1, -1 do RECETTE[i] = nil end
		local lignes = v and v.lignes or c.recette_lignes
		local vt = CB.verres[c.verreType]
		RECETTE[1] = { t = cache and "Verre : ? ? ?" or (vt and ("Verre : " .. vt.nom) or "Verre"), fait = v ~= nil, cour = not v }
		local enCours = not v
		for _, l in ipairs(lignes) do
			local ing = CB.ingredients[l.id]
			local fait = l.fait == true
			local r = { t = cache and "? ? ?" or ligneTexte(l, ing), fait = fait, coul = COUL_ING[l.id] or K.creme }
			if not fait and not enCours then r.cour, enCours = true, true end
			if (l.dose or 0) > 0 and not fait and not cache then r.t = r.t .. "  (" .. string.gsub(string.format("%.1f", l.dose), "%.", ",") .. ")" end
			RECETTE[#RECETTE + 1] = r
		end
		if c.secoue then
			local sh = S.shaker
			local r = { t = (sh and sh.actif) and ("Secouer au shaker  (" .. (sh.coups or 0) .. "/" .. (sh.total or 6) .. ")") or "Secouer au shaker",
				fait = v and v.secoue }
			if not r.fait and not enCours then r.cour, enCours = true, true end
			RECETTE[#RECETTE + 1] = r
		end
		local r = { t = "Servir " .. c.nom, fait = false }
		if not enCours then r.cour = true end
		RECETTE[#RECETTE + 1] = r

		if sc.stock_bas and sc.rang == 2 then RECETTE[#RECETTE + 1] = { t = "Stock bas : commande-le sur l'ordi", alerte = true } end
	end

	local pad = 14 * k
	local lh = 22 * k
	local hTitre = 30 * k
	local cols = 1
	local rangs = #RECETTE
	local h = pad + hTitre + rangs * lh + pad * 0.6
	if h > dispo then
		lh = max(19 * k, (dispo - pad * 1.6 - hTitre) / rangs)
		h = pad + hTitre + rangs * lh + pad * 0.6
		if h > dispo then
			cols, rangs = 2, math.ceil(#RECETTE / 2)
			lh = min(22 * k, max(17 * k, (dispo - pad * 1.6 - hTitre) / rangs))
			h = pad + hTitre + rangs * lh + pad * 0.6
		end
	end
	if h > dispo + 0.5 then return end
	H.Panneau(x, y, w, h, 1)
	local titre = (c.nom or "") .. " · " .. ((cache and c.extra == 1) and "Cocktail de la maison" or (c.commande or ""))
	if cache then titre = titre .. " · de mémoire" end
	S._titreRecette = S._titreRecette or {}
	if S._titreRecette.s ~= titre or S._titreRecette.w ~= w then
		S._titreRecette.s, S._titreRecette.w = titre, w
		S._titreRecette.t, S._titreRecette.p = H.Ajuster(titre, { H.Pol.titre, H.Pol.titre2 }, w - 2 * pad)
	end
	H.Texte(S._titreRecette.t, S._titreRecette.p, x + pad, y + pad, K.creme, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	local y0 = y + pad + hTitre
	local police = (lh >= 20 * k and cols == 1) and H.Pol.ligne or H.Pol.pied
	local cw = (w - pad) / cols
	for i, r in ipairs(RECETTE) do
		local col_ = cols == 2 and (i > rangs and 1 or 0) or 0
		local rang = cols == 2 and ((i - 1) % rangs) or (i - 1)
		local cx = x + pad + col_ * cw
		local cy = y0 + rang * lh + lh / 2
		if r.coul then
			surface.SetDrawColor(r.coul.r, r.coul.g, r.coul.b, r.fait and 110 or 255)
			surface.DrawRect(cx, cy - 4 * k, 8 * k, 8 * k)
		end
		local tc = r.alerte and H.K.orange or (r.fait and H.K.sarcelle or (r.cour and H.K.jaune or H.K.c66))
		if cols == 2 and not r.court then
			r.court = select(1, H.Ajuster(r.t, { police }, cw - 22 * k))
		end
		H.Texte(cols == 2 and r.court or r.t, police, cx + 16 * k, cy, tc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, r.fait and 0.75 or 1)
	end
	BT.Zone("recette", x, y, w, h)
end


local function jaugeDose(sc, now)
	local vs = S.verse
	if not vs or vs.cible <= 0 then return end
	local L = CM.cl and CM.cl.L
	if not L then return end
	local k = L.k
	local sc2 = TAPIS_HAUT:ToScreen()
	if not sc2.visible then return end
	vs.encours = max(0, (CurTime() - vs.t0) * vs.debit)
	local dose = vs.deja + vs.encours
	local maxi = vs.cible * 1.6
	local w, h = 16 * k, 150 * k

	if S._doseK ~= k then
		S._doseK = k
		surface.SetFont(H.Pol.prompt)
		S._doseW = surface.GetTextSize("99,9 cl")
	end
	local pw = 12 * k + w + 10 * k + S._doseW + 12 * k
	local bx, by = H.Ecarter(sc2.x + 46 * k, sc2.y - h / 2, pw, h + 26 * k, L.zones, L.W, L.H, 6 * k)
	H.Panneau(bx, by, pw, h + 26 * k, 1, true)
	local gx, gy = bx + 12 * k, by + 13 * k
	draw.RoundedBox(floor(4 * k), gx, gy, w, h, K.piste)
	local function yDe(v) return gy + h - h * Clamp(v / maxi, 0, 1) end
	local y1, y0 = yDe(vs.cible + vs.marge), yDe(vs.cible - vs.marge)
	surface.SetDrawColor(K.sarcelle.r, K.sarcelle.g, K.sarcelle.b, 120)
	surface.DrawRect(gx - 3 * k, y1, w + 6 * k, y0 - y1)
	vs.couleurJ = COUL_ING[vs.id] or K.jaune
	local yv = yDe(dose)
	surface.SetDrawColor(vs.couleurJ.r, vs.couleurJ.g, vs.couleurJ.b, 255)
	surface.DrawRect(gx + 2 * k, yv, w - 4 * k, gy + h - yv)
	surface.SetDrawColor(255, 255, 255, 230)
	surface.DrawRect(gx - 4 * k, yv - 1, w + 8 * k, 2)
	local etat = dose > vs.cible + vs.marge and K.corail or (dose >= vs.cible - vs.marge and K.sarcelle or K.creme)
	S._doseT = S._doseT or {}
	local dt = floor(dose * 10)
	if S._doseT.v ~= dt then S._doseT.v = dt S._doseT.s = string.gsub(string.format("%.1f cl", dose), "%.", ",") end
	if S._doseT.c ~= vs.cible then S._doseT.c = vs.cible S._doseT.cs = "/ " .. string.gsub(string.format("%.0f cl", vs.cible), "%.", ",") end
	H.Texte(S._doseT.s, H.Pol.prompt, gx + w + 10 * k, gy + h * 0.35, etat, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	H.Texte(S._doseT.cs, H.Pol.pied, gx + w + 10 * k, gy + h * 0.35 + 22 * k, H.K.c66, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


local CIBLES = {}
local function ciblesBar(sc)
	for i = #CIBLES, 1, -1 do CIBLES[i] = nil end
	for _, o in ipairs(BT.ObjetsPoste()) do CIBLES[#CIBLES + 1] = o end
	for _, c in pairs(S.clients) do
		if (c.etat == ETAT.ATTEND or c.etat == ETAT.PRIS) and c.pos then
			c.cible = c.cible or { client = c, rayon = 14, portee = 120 }
			c.cible.pos = c.buste or Vector()
			c.cible.pos:SetUnpacked(c.pos.x, c.pos.y, c.pos.z + 46)
			c.buste = c.cible.pos
			CIBLES[#CIBLES + 1] = c.cible
		end
	end
	return CIBLES
end

local VERBES = {
	pinte = "Prendre une pinte", highball = "Prendre un highball", tumbler = "Prendre un tumbler", coupe = "Prendre une coupe",
	glace = "Ajouter de la glace", menthe = "Ajouter la menthe", shaker = "Secouer au shaker", tireuse = "Tirer la pression (maintenir)",
}
local function verbe(o)
	if VERBES[o.id] then return VERBES[o.id] end
	local ing = CB.ingredients[o.id]
	if S.vides[o.id] then return (ing and ing.nom or o.id) .. " : vide" end
	return "Verser : " .. string.lower(ing and ing.nom or o.id) .. " (maintenir)"
end

local PROMPT = { pos = nil, verbe = "", touche = 1, tenir = 0, acquis = 0 }

function BT.PromptSur(pos, v)
	local L = CM.cl and CM.cl.L
	if not (L and L.zPrompt) then return end
	PROMPT.pos, PROMPT.verbe, PROMPT.touche = pos, v, 1
	H.Prompt(CM.cl, L, PROMPT)
end



function BT.RepereSi(pos, etiquette, rayon)
	local L = CM.cl and CM.cl.L
	local ply = LocalPlayer()
	if not (L and L.zRepere and IsValid(ply)) then return end
	local d = ply:GetPos():Distance(pos)
	if d <= (rayon or 0) then return end
	local ang = EyeAngles()
	CM.HUD.Repere(CM.cl, L, pos, etiquette, false, EyePos(), ang:Right(), ang:Up(), d)
end

local ABAT = { pos = nil, rayon = 18, portee = 110 }
function BAR.hud(sc)
	local ply = LocalPlayer()
	local now = CurTime()
	local m = CM.cl and CM.cl.m
	local etape = m and m.type == CM.TYPES.interagir and m.cibles and #m.cibles == 0
	if etape then BT.RepereSi(CB.lieux.bar.barman, "Derrière le comptoir", 150) end

	S.viseClient, S.viseCible = nil, nil
	if etape and not S.verse and not (S.shaker and S.shaker.actif) then
		local cs = ciblesBar(sc)
		local i = CM.Meilleure(ply:EyePos(), ply:GetAimVector(), cs, 6, C.Commandes.portee)
		local c = i and cs[i]
		S.viseCible = c
		if c then
			if c.client then
				S.viseClient = c.client
				local cc = c.client
				local txt = sc.rang == 2 and not S.verre and S.choisi ~= cc.idx and ("Prendre la commande de " .. cc.nom) or ("Servir " .. cc.nom)
				BT.PromptSur(c.pos, txt)
			else
				BT.PromptSur(c.pos, verbe(c))
			end
		end
	end


	local AB = CB.lieux.bar.abattant
	ABAT.pos = ABAT.pos or Vector(AB.centre.x, AB.centre.y, AB.centre.z - 8)
	if not S.viseCible and BT.ViseAbattant(ply:EyePos(), ply:GetAimVector()) then
		BT.PromptSur(ABAT.pos, BT.DerriereBar(ply:GetPos()) and "Passer dans la salle" or "Passer derrière le comptoir")
	end
	if etape then
		BT.HudRecette(sc, now)
		BT.HudDose(sc, now)
	end
end



local BCOUL = { K["or"], K.creme, K.sarcelle, K.corail }

function BT.DessinerBulle(b, L, k, now)
	local age = now - b.t
	local duree = b.genre == 2 and 2.6 or 1.5
	do
		do
			local sc = b.pos:ToScreen()
			if sc.visible then
				local a = age > duree - 0.4 and (duree - age) / 0.4 or 1
				local monte = H.Sortie(age / duree) * 46 * k
				local t1 = b.ligne or b.texte
				local police = b.genre == 1 and H.Pol.flottant or H.Pol.prompt
				local policeO = b.genre == 1 and H.Pol.flottantO or nil
				if not b.w then
					surface.SetFont(police)
					b.w = surface.GetTextSize(t1)
					if b.ligne and b.texte ~= "" then surface.SetFont(H.Pol.pied) b.w = max(b.w, (surface.GetTextSize(b.texte))) end
				end
				local hh = (b.ligne and b.texte ~= "") and 44 * k or 26 * k
				local bx, by = H.Ecarter(sc.x - b.w / 2 - 4 * k, sc.y - monte - hh - 8 * k, b.w + 8 * k, hh, L.zones, L.W, L.H, 4 * k)


				b.zone = b.zone or { nom = "bulle", 0, 0, 0, 0 }
				b.zone[1], b.zone[2], b.zone[3], b.zone[4] = bx - 2 * k, by - 2 * k, b.w + 12 * k, hh + 4 * k
				L.zones[#L.zones + 1] = b.zone
				H.TexteMonde(t1, police, policeO, bx + b.w / 2 + 4 * k, by, BCOUL[b.genre] or K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, a)
				if b.ligne and b.texte ~= "" then
					H.TexteMonde(b.texte, H.Pol.pied, nil, bx + b.w / 2 + 4 * k, by + 28 * k, K["or"], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, a)
				end
			end
		end
	end
end


local function sortirBulles(L)
	local z = L.zones
	while z[#z] and z[#z].nom == "bulle" do z[#z] = nil end
end

local function bulles()
	local L = CM.cl and CM.cl.L
	if not L then return end
	local now = RealTime()


	if CM.cl.gains and #CM.cl.gains > 0 then
		local dt = FrameTime()
		for _, b in ipairs(S.bulles) do b.t = b.t + dt end
		return
	end
	sortirBulles(L)
	for i = #S.bulles, 1, -1 do
		local b = S.bulles[i]
		if now - b.t > (b.genre == 2 and 2.6 or 1.5) then table.remove(S.bulles, i)
		else BT.DessinerBulle(b, L, L.k, now) end
	end
	sortirBulles(L)
end
BT.DessinerBulles = bulles







function BT.BoiteModele(m, centre, ang, taille)
	if not (IsValid(m) and Matrix) then return end
	if not m.kvnObb then
		local a, b = m:OBBMins(), m:OBBMaxs()
		m.kvnObb = { taille = b - a, centre = (a + b) * 0.5 }
		m.kvnEch = Vector()
		m.kvnOff = Vector()
		m.kvnMtx = Matrix()
	end
	local o = m.kvnObb
	m.kvnEch:SetUnpacked(taille.x / math.max(0.01, o.taille.x), taille.y / math.max(0.01, o.taille.y), taille.z / math.max(0.01, o.taille.z))
	m.kvnMtx:Identity()
	m.kvnMtx:Scale(m.kvnEch)
	m:EnableMatrix("RenderMultiply", m.kvnMtx)

	m.kvnOff:SetUnpacked(o.centre.x * m.kvnEch.x, o.centre.y * m.kvnEch.y, o.centre.z * m.kvnEch.z)
	m.kvnOff:Rotate(ang)
	m:SetPos(centre - m.kvnOff)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel()
end

local function cubeDe(ent, cle, matiere)
	ent.kvnDecor = ent.kvnDecor or {}
	local m = ent.kvnDecor[cle]
	if m == nil then
		m = ClientsideModel(BT.Modele(C.Modeles.boite.cube), RENDERGROUP_OPAQUE) or false
		if m then
			m:SetNoDraw(true)
			m:SetMaterial(matiere)
		end
		ent.kvnDecor[cle] = m
	end
	return m
end

local NEON_MARCHE = Color(255, 70, 160, 230)
local VD, VD2, AD = Vector(), Vector(), Angle()
local TAILLE_PLATEAU, TAILLE_PORTE = Vector(), Vector()



function BT.DessinerDecor(ent, g)
	local M = C.Modeles.boite
	local pos = ent:GetPos()
	if g == "marche" then
		local d = ent:GetDims()
		if d.x <= 0 then return end
		if not ent.kvnBornes then
			ent.kvnBornes = true
			ent:SetRenderBounds(Vector(-d.x / 2, -d.y / 2, 0), Vector(d.x / 2, d.y / 2, d.z + 2))
		end
		VD:SetUnpacked(pos.x, pos.y, pos.z + d.z / 2)
		AD:SetUnpacked(0, 0, 0)


		BT.BoiteModele(cubeDe(ent, "marche", CB.cabine.matiere or M.metal_estrade), VD, AD, d)

		render.SetColorMaterial()
		VD:SetUnpacked(pos.x - d.x / 2 - 0.3, pos.y, pos.z + d.z - 1)
		render.DrawBox(VD, AD, Vector(-0.4, -d.y / 2 + 1, -0.6), Vector(0.4, d.y / 2 - 1, 0.6), NEON_MARCHE)
		return
	end
	if g ~= "abattant" then return end
	local AB = CB.lieux.bar.abattant
	if not ent.kvnBornes then
		ent.kvnBornes = true
		ent:SetRenderBounds(Vector(-40, -40, 0), Vector(40, 40, 64))
	end
	local lx, ly = AB.x[2] - AB.x[1], AB.y[2] - AB.y[1]
	local cx = (AB.x[1] + AB.x[2]) / 2

	local age = CurTime() - ent:GetOuvert()
	local o = 0
	if age >= 0 and age < 1.4 then
		o = age < 0.25 and age / 0.25 or (age > 1.15 and (1.4 - age) / 0.25 or 1)
		o = o * o * (3 - 2 * o)
	end

	local rot = 100 * o
	TAILLE_PLATEAU:SetUnpacked(lx, ly, 1.6)
	AD:SetUnpacked(0, 0, rot)
	local c, s = math.cos(math.rad(rot)), math.sin(math.rad(rot))

	local hy, hz = AB.y[1], AB.centre.z - 0.8
	VD:SetUnpacked(cx, hy + (ly / 2) * c, hz + (ly / 2) * s)
	BT.BoiteModele(cubeDe(ent, "plateau", M.bois_comptoir), VD, AD, TAILLE_PLATEAU)

	local rp = -90 * o
	local hauteur = AB.centre.z - 3 - (pos.z + 2)
	TAILLE_PORTE:SetUnpacked(1.4, ly - 1, hauteur)
	AD:SetUnpacked(0, rp, 0)
	local c2, s2 = math.cos(math.rad(rp)), math.sin(math.rad(rp))
	local px = AB.x[2] - 2
	local demi = (ly - 1) / 2

	VD2:SetUnpacked(px - demi * s2, hy + 0.5 + demi * c2, pos.z + 2 + hauteur / 2)
	BT.BoiteModele(cubeDe(ent, "portillon", M.facade_comptoir), VD2, AD, TAILLE_PORTE)
end

function BT.RetirerDecor(ent)
	for _, m in pairs(ent.kvnDecor or {}) do if IsValid(m) then m:Remove() end end
	ent.kvnDecor = nil
end



local function dessinMonde(profondeur, ciel)
	if profondeur or ciel then return end
	local sc = S.scene
	local d = sc and BT.Dessins[sc.genre]
	if d and d.monde then d.monde(sc) end
end

local function dessinTranslucide(profondeur, ciel)
	if profondeur or ciel then return end
	local sc = S.scene
	local d = sc and BT.Dessins[sc.genre]
	if d and d.translucide then d.translucide(sc) end
end



local function vivant()
	local p = LocalPlayer()
	return IsValid(p) and p:Alive()
end
BT.Vivant = vivant

local function dessinHud()
	local sc = S.scene
	if not sc then return end
	if CM.PleinEcran and CM.PleinEcran() then return end
	if not vivant() then return end


	if enPause() then return end
	local d = BT.Dessins[sc.genre]
	if d and d.hud then d.hud(sc) end
	BT.DessinerBulles()
end

function BT.Brancher()
	if not S.scene then return end
	hook.Add("PostDrawOpaqueRenderables", "KvnEnt_BoiteScene", dessinMonde)
	hook.Add("PostDrawTranslucentRenderables", "KvnEnt_BoiteScene", dessinTranslucide)
	hook.Add("HUDPaint", "KvnEnt_BoiteScene", dessinHud)
end

BT.HudRecette, BT.HudDose = bonDeCommande, jaugeDose

