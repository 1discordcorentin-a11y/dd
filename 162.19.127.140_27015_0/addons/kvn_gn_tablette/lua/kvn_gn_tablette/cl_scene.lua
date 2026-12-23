-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_scene.lua















KvnGnTab = KvnGnTab or {}
KvnGnTab.Scene = KvnGnTab.Scene or {}
local S = KvnGnTab.Scene


if S.Fermer then pcall(S.Fermer) end
hook.Remove("PreRender", "KvnGnTab_Scene")
hook.Remove("OnScreenSizeChanged", "KvnGnTab_Scene")
hook.Remove("KvnGnTab_Fermeture", "KvnGnTab_Scene")
timer.Remove("KvnGnTab_Scene_Liste")

local C
local function calcul()
	C = C or KvnGnTab.SceneCalcul
	return C
end



S.Reglages = S.Reglages or {
	cote = 2048,
	lissage = 2,
	proximite = 2500,
	arme = true,
}
local R = S.Reglages


S.COULEURS = {
	{ 77, 163, 255 }, { 255, 159, 67 }, { 61, 220, 151 }, { 181, 140, 255 }, { 255, 107, 139 }, { 255, 209, 102 },
}

do
	local cfg = KvnGnTab.Config and KvnGnTab.Config.Colonnes
	if istable(cfg) then
		for i, c in ipairs(cfg) do
			local k = istable(c) and c.couleur
			if istable(k) and tonumber(k[1]) and tonumber(k[2]) and tonumber(k[3]) then
				S.COULEURS[i] = { math.Clamp(math.floor(k[1]), 0, 255), math.Clamp(math.floor(k[2]), 0, 255), math.Clamp(math.floor(k[3]), 0, 255) }
			end
		end
	end
end
local FOND = { 9, 14, 26 }
S.FOND = FOND



local LUT = {}
for i = 0, 255 do
	local x = i / 255
	x = x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
	LUT[i] = math.Clamp(math.Round(255 * x ^ (1 / 2.2)), 0, 255)
end
S.LUT = LUT
function S.Corrigee(r, g, b, a) return Color(LUT[r] or r, LUT[g] or g, LUT[b] or b, a or 255) end




S.E = {
	actif = false,
	zone = { x = 0, y = 0, w = 100, h = 100 },
	zx = 0, zy = 0, zw = 100, zh = 100, k = 1,
	bat = nil, fiche = nil, modele = nil, etatBat = "rien",
	etage = nil, mode = "reperage", outil = nil, colonneChoisie = nil,
	cam = nil, camV = nil, camR = nil, bornes = {},
	entrees = {}, nEntrees = 0,
	colonnes = {}, nColonnes = 0,
	persos = {}, nPersos = 0,
	directs = {}, nDirects = 0,
	sale = true, rendu = 0, rw = 0, rh = 0,
	survol = 0, dedans = false,
	geste = nil, gx = 0, gy = 0, gdx = 0, gbouge = 0, clicT = 0, clicX = 0, clicY = 0,
	interVue = nil, moi = "",
}
local E = S.E

local function evenement(nom, t)
	local P = KvnGnTab.Page
	if P and P.Evenement then P.Evenement(nom, t) end
end

local function salir() E.sale = true end
S.Salir = salir



local function nombre(v, d) v = tonumber(v) if v == nil or v ~= v then return d end return v end


local function xyz(p)
	if p == nil then return 0, 0, 0 end
	if isvector(p) then return p.x, p.y, p.z end
	return nombre(p.x or p[1], 0), nombre(p.y or p[2], 0), nombre(p.z or p[3], 0)
end
S.XYZ = xyz


local function lireFiche(fiche)
	local n = 0
	for _, e in ipairs(fiche.entrees or {}) do
		n = n + 1
		local r = E.entrees[n] or {}
		E.entrees[n] = r
		r.id, r.nom = tostring(e.id), tostring(e.nom or ("Entrée " .. tostring(e.id)))
		r.x, r.y, r.z = xyz(e.pos)
		r.cap = nombre(e.cap, 0)
		r.largeur = nombre(e.largeur, 48)
		r.genre = tostring(e.genre or "porte")
		r.etage = math.max(1, math.floor(nombre(e.etage, 1)))
		r.dehors = e.dehors ~= false
		local f = e.file
		r.fx, r.fy = f and nombre(f.dx or f[1], nil) or nil, f and nombre(f.dy or f[2], nil) or nil
		r.sx, r.sy, r.visible, r.derriere, r.col, r.rayon = 0, 0, false, false, nil, nil
	end
	E.nEntrees = n
end

local function entreeParId(id)
	if id == nil then return nil end
	id = tostring(id)
	for i = 1, E.nEntrees do
		if E.entrees[i].id == id then return E.entrees[i] end
	end
	return nil
end
S.EntreeParId = entreeParId


local function resumeFiche(fiche)
	local etages, entrees = {}, {}
	for n, e in ipairs(fiche.etages or {}) do etages[#etages + 1] = { n = n, nom = tostring(e.nom or ("Niveau " .. n)) } end
	for i = 1, E.nEntrees do
		local e = E.entrees[i]
		entrees[#entrees + 1] = { id = e.id, nom = e.nom, etage = e.etage, genre = e.genre, dehors = e.dehors }
	end
	return { bat = fiche.id, nom = fiche.nom, quartier = fiche.quartier, etages = etages, entrees = entrees }
end

local function cadrerDepart()
	calcul()
	local f = E.fiche
	if not f then return end
	local cx, cy, cz = xyz(f.centre)
	local x0, y0, z0 = xyz(f.mins)
	local x1, y1, z1 = xyz(f.maxs)
	local rayon = math.max(200, nombre(f.rayon, 600))

	local cap
	for i = 1, E.nEntrees do
		if E.entrees[i].dehors then cap = E.entrees[i].cap break end
	end
	C.Bornes(E.bornes, x0, y0, z0, x1, y1, z1, rayon, E.zw, E.zh)
	C.Cadrer(E.camV, cx, cy, cz, rayon, cap, E.zw, E.zh)
	C.CameraCopier(E.camV, E.cam)
	E.vierge = true
	salir()
end


local function niveauSol()
	local z
	for i = 1, E.nEntrees do
		local e = E.entrees[i]
		if e.dehors and (not z or e.z < z) then z = e.z end
	end
	if z then return z end
	local f = E.fiche
	if f then local _, _, z0 = xyz(f.mins) return z0 end
	return 0
end

local jeton = 0
local function ouvrirBatiment(id)
	calcul()
	jeton = jeton + 1
	local monJeton = jeton
	E.bat, E.fiche, E.modele, E.nEntrees = id, nil, nil, 0
	E.etage = nil
	local B = KvnGnTab.Bat

	if B and B.Liberer then pcall(B.Liberer, id) end
	local fiche = B and B.Par and B.Par[id] or nil
	if not fiche then
		E.etatBat = "absent"
		evenement("scene.etat", { bat = id, etat = "absent" })
		salir()
		return
	end
	E.fiche = fiche
	lireFiche(fiche)
	E.sol = niveauSol()
	cadrerDepart()
	E.etatBat = "charge"
	evenement("scene.etat", { bat = id, etat = "charge" })
	evenement("scene.pret", resumeFiche(fiche))
	if not B.Charger then
		E.etatBat = "erreur"
		evenement("scene.etat", { bat = id, etat = "erreur", message = "Plan indisponible" })
		return
	end
	local ok, err = pcall(B.Charger, id, function(modele, erreur)
		if monJeton ~= jeton then return end
		if not modele then
			E.etatBat = "erreur"
			evenement("scene.etat", { bat = id, etat = "erreur", message = tostring(erreur or "Plan indisponible") })
			return
		end
		E.modele = modele
		E.etatBat = "pret"
		evenement("scene.etat", { bat = id, etat = "pret" })
		if S.Recomposer then S.Recomposer(true) end
		salir()
	end)
	if not ok then
		E.etatBat = "erreur"
		evenement("scene.etat", { bat = id, etat = "erreur", message = "Plan indisponible" })
		ErrorNoHalt("[KvnGnTab] scène : " .. tostring(err) .. "\n")
	end
end



local function entreeListe(f, d)
	return { id = f.id, nom = f.nom, quartier = f.quartier, d = math.floor(calcul().Metres(d) + 0.5),
		etages = f.etages and #f.etages or 1, entrees = f.entrees and #f.entrees or 0 }
end

local signatureListe


local function envoyerListe(force)
	calcul()
	local B = KvnGnTab.Bat
	local ply = LocalPlayer()
	if not B or not B.Index or not IsValid(ply) then
		if force then evenement("scene.liste", { proches = {}, tous = nil, commissariat = false, pret = false }) end
		return
	end
	local pos = ply:GetPos()
	local cfg = KvnGnTab.Config and KvnGnTab.Config.Inter
	local distance = (cfg and tonumber(cfg.distanceProche)) or R.proximite
	local proches, tous = {}, nil
	local trie = {}

	local vues = {}
	if B.Proches then
		local ok, liste = pcall(B.Proches, pos, 1e9)
		if ok and istable(liste) then
			for _, t in ipairs(liste) do
				local f = istable(t) and (t.bat or t)
				if istable(f) and f.id and not vues[f.id] then
					vues[f.id] = true
					trie[#trie + 1] = { f = f, d = tonumber(t.distance) or 0 }
				end
			end
		end
	end
	for _, f in ipairs(B.Index) do
		if not vues[f.id] then
			local x0, y0 = xyz(f.mins)
			local x1, y1 = xyz(f.maxs)
			trie[#trie + 1] = { f = f, d = C.DistanceBoite(pos.x, pos.y, x0, y0, x1, y1) }
		end
	end
	table.sort(trie, function(a, b) return a.d < b.d end)
	for _, t in ipairs(trie) do
		if t.d <= distance then proches[#proches + 1] = entreeListe(t.f, t.d) end
	end
	local auPoste = B.DansCommissariat and B.DansCommissariat(pos) and true or false
	if auPoste then
		tous = {}
		for _, t in ipairs(trie) do tous[#tous + 1] = entreeListe(t.f, t.d) end
	end
	local sig = (auPoste and "1" or "0") .. #trie
	for _, p in ipairs(proches) do sig = sig .. "|" .. p.id .. ":" .. math.floor(p.d / 5) end
	if not force and sig == signatureListe then return end
	signatureListe = sig
	evenement("scene.liste", { proches = proches, tous = tous, commissariat = auPoste, pret = true })
end



local rt, rtMat
local function cible()
	if not rt then

		rt = GetRenderTargetEx("kvn_gnt_scene_a", R.cote, R.cote, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
			bit.bor(4, 8), 0, IMAGE_FORMAT_RGBA8888)
		rtMat = CreateMaterial("kvn_gnt_scene_mat_a", "UnlitGeneric", {
			["$basetexture"] = rt:GetName(), ["$nolod"] = "1", ["$ignorez"] = "1",
		})
	end
	return rt
end



local convention
local function mesurerConvention()
	if convention then return end
	local w, h = ScrW(), ScrH()
	cam.Start3D(vector_origin, angle_zero, 60, 0, 0, w, h)
	local p = Vector(100, 0, 100 * math.tan(math.rad(10))):ToScreen()
	cam.End3D()
	local fv = (h / 2 - p.y) / math.tan(math.rad(10))
	if fv <= 0 then convention = "43" return end
	local r = ((h / 2) / fv) / math.tan(math.rad(30))
	convention = math.abs(r - 0.75) <= math.abs(r - h / w) and "43" or "reel"
end

local function fovPour(vertical, w, h)
	local r = (convention == "reel") and (h / w) or 0.75
	return math.deg(2 * math.atan(math.tan(math.rad(vertical / 2)) / r))
end

local camPos, camAng = Vector(0, 0, 0), Angle(0, 0, 0)
local vA, vB = Vector(0, 0, 0), Vector(0, 0, 0)
local HAUT = Vector(0, 0, 1)
local GRILLE, GRILLE_FORTE


local function dessinerGrille()
	local f = E.fiche
	if not f then return end
	local cx, cy = xyz(f.centre)
	local rayon = math.max(200, nombre(f.rayon, 600))
	local pas = 128
	local demi = math.ceil(rayon * 2.2 / pas) * pas
	local z = (E.sol or 0) - 1
	local x0, y0 = math.floor(cx / pas) * pas - demi, math.floor(cy / pas) * pas - demi
	local x1, y1 = x0 + demi * 2, y0 + demi * 2
	render.SetColorMaterial()
	local i = 0
	for x = x0, x1, pas do
		vA:SetUnpacked(x, y0, z) vB:SetUnpacked(x, y1, z)
		render.DrawLine(vA, vB, (i % 4 == 0) and GRILLE_FORTE or GRILLE, true)
		i = i + 1
	end
	i = 0
	for y = y0, y1, pas do
		vA:SetUnpacked(x0, y, z) vB:SetUnpacked(x1, y, z)
		render.DrawLine(vA, vB, (i % 4 == 0) and GRILLE_FORTE or GRILLE, true)
		i = i + 1
	end
end


local bouchon = CreateClientConVar("kvn_gnt_scene_bouchon", "0", false, false)
local BLANC, GRIS = Color(236, 240, 246), Color(196, 204, 216)
local function dessinerBouchon()
	render.SetColorMaterial()
	local f = E.fiche
	local cx, cy, cz = 0, 0, 0
	if f then cx, cy, cz = xyz(f.centre) end
	vA:SetUnpacked(cx, cy, (E.sol or cz) + 70)
	render.DrawBox(vA, angle_zero, Vector(-220, -160, -70), Vector(220, 160, 70), BLANC)
	vA:SetUnpacked(cx, cy, (E.sol or cz) + 150)
	render.DrawBox(vA, angle_zero, Vector(-236, -176, -10), Vector(236, 176, 10), GRIS)
end

local en3D, enCible = false, false
local function passe()
	local c = E.camR
	local rw, rh = E.rw, E.rh
	render.PushRenderTarget(cible(), 0, 0, rw, rh)
	enCible = true
	render.SetScissorRect(0, 0, 0, 0, false)
	render.Clear(FOND[1], FOND[2], FOND[3], 255, true, true)
	camPos:SetUnpacked(c.px, c.py, c.pz)
	camAng:SetUnpacked(c.plongee, c.lacet, 0)
	local pres = math.max(6, c.dist * 0.04)
	cam.Start3D(camPos, camAng, fovPour(c.vfov, rw, rh), 0, 0, rw, rh, pres, c.dist * 6 + 4000)
	en3D = true
	local brume = render.GetFogMode()
	render.FogMode(MATERIAL_FOG_NONE)
	dessinerGrille()
	local m = E.modele
	if m and m.Dessiner and m.pret ~= false then
		m:Dessiner(E.etage, S.OptionsDessin)
	elseif bouchon:GetBool() then
		dessinerBouchon()
	end
	local P = S.Persos
	if P and P.Dessiner then P.Dessiner(c) end
	render.FogMode(brume or MATERIAL_FOG_LINEAR)
	cam.End3D()
	en3D = false
	render.PopRenderTarget()
	enCible = false
end


local function reparer()
	if en3D then cam.End3D() en3D = false end
	if enCible then render.PopRenderTarget() enCible = false end
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)
	render.OverrideDepthEnable(false, false)
	local P = S.Persos
	if P and P.Reparer then P.Reparer() end
end

local derniereErreur = 0
local function rendre()
	if not E.actif or E.zw < 8 or E.zh < 8 then return end
	local T = KvnGnTab.Tablette
	if T and T.Ouverte and not T.Ouverte() then return end
	calcul()
	local maintenant = RealTime()

	if not E.sale and maintenant - E.rendu < 0.5 then return end
	mesurerConvention()
	E.rw, E.rh = C.TailleRendu(E.zw, E.zh, R.cote, R.lissage)
	C.CameraCopier(E.cam, E.camR)
	C.CameraCalculer(E.camR, E.zw, E.zh)
	E.sale = false
	E.rendu = maintenant
	local ok, err = pcall(passe)
	if not ok then
		reparer()
		if maintenant - derniereErreur > 5 then
			derniereErreur = maintenant
			ErrorNoHalt("[KvnGnTab] scène : " .. tostring(err) .. "\n")
		end
	end
end



local function curseurZone()
	local mx, my = input.GetCursorPos()
	return mx - E.zx, my - E.zy
end


local function clic(mx, my, double)
	local Pl = S.Plaques
	local sid = Pl and Pl.AgentSous and Pl.AgentSous(mx, my) or nil
	if sid then evenement("scene.clic", { agent = sid }) return end
	local i = C.PlusProche(E.entrees, E.nEntrees, mx, my, 26 * E.k)
	if i > 0 then
		local e = E.entrees[i]
		evenement("scene.clic", { entree = e.id, colonne = e.col })
		return
	end
	if E.outil == "point" then
		local c = E.camR
		local ox, oy, oz, dx, dy, dz = C.Rayon(c, mx, my)
		local x, y, z
		local m = E.modele
		if m and m.Rayon then
			vA:SetUnpacked(ox, oy, oz) vB:SetUnpacked(dx, dy, dz)
			local ok, pos = pcall(m.Rayon, m, vA, vB, E.etage)
			if ok and pos then x, y, z = xyz(pos) end
		end
		if not x then
			local sol = E.sol or 0
			local f = E.fiche
			if E.etage and f and f.etages and f.etages[E.etage] then sol = nombre(f.etages[E.etage].z, sol) end
			x, y = C.RayonSol(ox, oy, oz, dx, dy, dz, sol)
			z = sol
		end
		if x then
			local cx, cy = E.cam.cx, E.cam.cy
			if E.fiche then cx, cy = xyz(E.fiche.centre) end
			evenement("scene.clic", { sol = { x = math.Round(x), y = math.Round(y), z = math.Round(z), cap = math.Round(C.CapVers(x, y, cx, cy)) } })
		end
		return
	end
	if double then cadrerDepart() end
end

local function gestes(dt)
	local mx, my = curseurZone()
	if E.geste then
		local bouton = E.geste == 1 and MOUSE_LEFT or (E.geste == 2 and MOUSE_RIGHT or MOUSE_MIDDLE)
		if input.IsMouseDown(bouton) then
			local dx, dy = mx - E.gx, my - E.gy
			if dx ~= 0 or dy ~= 0 then
				E.gbouge = E.gbouge + math.abs(dx) + math.abs(dy)
				if E.gbouge > 5 then
					E.vierge = false
					if E.geste == 1 then C.Tourner(E.camV, dx, dy, E.bornes) else C.Deplacer(E.camV, dx, dy, E.bornes) end
				end
				E.gx, E.gy = mx, my
			end
		else
			local etait = E.geste
			E.geste = nil
			if etait == 1 and E.gbouge <= 5 then
				local t = RealTime()
				local double = (t - E.clicT) < 0.32 and math.abs(mx - E.clicX) < 8 and math.abs(my - E.clicY) < 8
				E.clicT, E.clicX, E.clicY = t, mx, my
				clic(mx, my, double)
			end
		end
	end
	if C.Lisser(E.cam, E.camV, dt) then salir() end

	local s = 0
	if E.dedans and not E.geste then s = C.PlusProche(E.entrees, E.nEntrees, mx, my, 26 * E.k) end
	E.survol = s
end




local function mesurerZone()
	calcul()
	local T = KvnGnTab.Tablette
	local rx, ry, rw
	if T and T.Rect then rx, ry, rw = T.Rect() end
	if not rx or not rw or rw < 16 then

		local h = math.floor(ScrH() * 0.82)
		rw = math.floor(h * 1.5)
		rx, ry = math.floor((ScrW() - rw) / 2), math.floor((ScrH() - h) / 2)
	end
	local z = E.zone
	local zx, zy, zw, zh = C.ZoneEcran(rx, ry, rw, z.x, z.y, z.w, z.h)
	E.zx, E.zy, E.k = zx, zy, rw / C.PAGE_L
	if zw ~= E.zw or zh ~= E.zh then
		E.zw, E.zh = zw, zh
		if E.fiche then
			if E.vierge or not E.bornes.pleine then
				cadrerDepart()
			else

				local f = E.fiche
				local x0, y0, z0 = xyz(f.mins)
				local x1, y1, z1 = xyz(f.maxs)
				C.Bornes(E.bornes, x0, y0, z0, x1, y1, z1, math.max(200, nombre(f.rayon, 600)), zw, zh)
			end
		end
		salir()
	end
end

local function poserZone(a)
	local z = E.zone
	z.x, z.y = nombre(a.x, z.x), nombre(a.y, z.y)
	z.w, z.h = math.max(16, nombre(a.w, z.w)), math.max(16, nombre(a.h, z.h))
end


local function suivre(oui)
	oui = oui and true or false
	if E.suivi == oui then return end
	E.suivi = oui
	if KvnGnTab.Suivre then KvnGnTab.Suivre(oui) end
end

local function activer()
	if E.actif then return end
	E.actif = true
	E.cam = E.cam or calcul().Camera()
	E.camV = E.camV or C.Camera()
	E.camR = E.camR or C.Camera()
	hook.Add("PreRender", "KvnGnTab_Scene", function() rendre() end)
	hook.Add("OnScreenSizeChanged", "KvnGnTab_Scene", function() salir() end)

	hook.Add("KvnGnTab_Fermeture", "KvnGnTab_Scene", function() S.Fermer() end)
	if KvnGnTab.Ecouter then
		KvnGnTab.Ecouter("inter", "scene", function() if S.Recomposer then S.Recomposer() end end)
	end
	salir()
end


function S.Fermer()
	local etait = E.actif
	E.actif = false
	E.geste, E.dedans, E.survol = nil, false, 0
	hook.Remove("PreRender", "KvnGnTab_Scene")
	hook.Remove("OnScreenSizeChanged", "KvnGnTab_Scene")
	hook.Remove("KvnGnTab_Fermeture", "KvnGnTab_Scene")
	suivre(false)
	local P = S.Persos
	if P and P.Vider then P.Vider() end
end

local COMMANDES = {}


function COMMANDES.montrer(a)
	calcul()
	poserZone(a)
	local mode = (a.mode == "inter") and "inter" or "reperage"
	E.mode = mode
	activer()
	suivre(mode == "inter")
	mesurerZone()
	local bat = a.bat and tostring(a.bat) or nil
	if bat and (bat ~= E.bat or E.etatBat == "erreur") then
		ouvrirBatiment(bat)
	elseif bat and E.fiche then

		evenement("scene.pret", resumeFiche(E.fiche))
		evenement("scene.etat", { bat = bat, etat = E.etatBat })
	end
	if S.Recomposer then S.Recomposer(true) end
	salir()
end

function COMMANDES.zone(a) poserZone(a) salir() end
function COMMANDES.cacher() S.Fermer() end


function COMMANDES.etage(a)
	local n = math.floor(nombre(a.n, 0))
	local f = E.fiche
	if n < 1 or not f or not f.etages or not f.etages[n] then n = nil end
	if n ~= E.etage then
		E.etage = n

		if E.camV and f then
			local _, _, cz = xyz(f.centre)
			if n then cz = nombre(f.etages[n].z, cz) + 40 end
			E.camV.cz = cz
		end
		if S.Recomposer then S.Recomposer(true) end
		salir()
	end
end


function COMMANDES.pointeur(a)
	local t = tostring(a.t or "")
	if t == "entre" then E.dedans = true
	elseif t == "sort" then E.dedans = false
	elseif t == "bas" then
		local b = math.floor(nombre(a.b, 0))
		E.geste = (b == 0) and 1 or ((b == 2) and 2 or 3)
		E.gx, E.gy = curseurZone()
		E.gbouge = 0
		E.dedans = true
	end
end

function COMMANDES.molette(a)
	if not E.camV then return end
	calcul().Zoomer(E.camV, math.Clamp(nombre(a.d, 0), -4, 4), E.bornes)
	E.vierge = false
	salir()
end

function COMMANDES.recentrer() cadrerDepart() end


function COMMANDES.colonne(a)
	E.colonneChoisie = a.id ~= nil and nombre(a.id, nil) or nil
	salir()
end


function COMMANDES.outil(a)
	E.outil = (a.nom == "point") and "point" or nil
end


function COMMANDES.viser(a)
	if not E.camV or not E.fiche then return end
	calcul()
	local x, y, z, cap
	if a.entree ~= nil then
		local e = entreeParId(a.entree)
		if e then x, y, z, cap = e.x, e.y, e.z, e.cap end
	elseif a.colonne ~= nil then
		local id = nombre(a.colonne, -1)
		for i = 1, E.nColonnes do
			local col = E.colonnes[i]
			if col.id == id and col.ancre then
				x, y, z = col.ancre.x, col.ancre.y, col.ancre.z
				cap = col.ancre.libre and (col.ancre.cap + 180) or col.ancre.cap
			end
		end
	elseif a.sid ~= nil then
		for i = 1, E.nPersos do
			local p = E.persos[i]
			if p.sid == tostring(a.sid) then x, y, z = p.x, p.y, p.z end
		end
	end
	if not x then return end
	local v = E.camV
	v.cx, v.cy, v.cz = x, y, z + 48
	if cap then v.lacet = C.Lacet(cap + 180 + 28) end
	v.plongee = 30
	v.dist = math.Clamp(E.bornes.pleine * 0.45, E.bornes.distMin, E.bornes.distMax)
	salir()
end



function COMMANDES.liste(a)
	envoyerListe(true)
	timer.Remove("KvnGnTab_Scene_Liste")
	if a.suivi then
		timer.Create("KvnGnTab_Scene_Liste", 3, 0, function()
			local T = KvnGnTab.Tablette
			if T and T.Ouverte and not T.Ouverte() then timer.Remove("KvnGnTab_Scene_Liste") return end
			envoyerListe(false)
		end)
	end
end


function S.Commande(nom, a)
	local f = COMMANDES[tostring(nom)]
	if not f then return end
	if not istable(a) then a = {} end
	local ok, err = pcall(f, a)
	if not ok then ErrorNoHalt("[KvnGnTab] scène, commande " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
end





local function dessinerChargement(zx, zy, zw, zh)
	local B = KvnGnTab.Bat
	if not B or not B.Etat then return end
	local etat, prog = B.Etat(E.bat)
	prog = math.Clamp(tonumber(prog) or 0, 0, 1)

	local frac = (etat == "decodage") and (0.5 + prog * 0.5) or ((etat == "reception") and prog * 0.5 or ((etat == "pret") and 1 or 0))
	E.chargeVu = math.max(E.chargeBat == E.bat and E.chargeVu or 0, frac)
	E.chargeBat = E.bat
	local w, h = math.floor(220 * E.k), math.max(3, math.floor(4 * E.k))
	local x, y = math.floor(zx + zw / 2 - w / 2), math.floor(zy + zh / 2 + 40 * E.k)
	surface.SetDrawColor(LUT[44], LUT[58], LUT[88], 255)
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawRect(x, y, math.floor(w * E.chargeVu), h)
end


function S.Dessiner()
	if not E.actif then return end
	calcul()
	local T = KvnGnTab.Tablette
	if T and T.Ouverte and not T.Ouverte() then return end
	mesurerZone()
	local zx, zy, zw, zh = E.zx, E.zy, E.zw, E.zh

	if (KvnGnTab.Inter ~= E.interVue or KvnGnTab.Moi ~= E.moiVu) and S.Recomposer then
		E.moiVu = KvnGnTab.Moi
		S.Recomposer()
	end

	gestes(RealFrameTime())

	if rtMat and E.rw > 0 and E.rendu > 0 then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(rtMat)
		surface.DrawTexturedRectUV(zx, zy, zw, zh, 0, 0, E.rw / R.cote, E.rh / R.cote)
	else
		surface.SetDrawColor(LUT[FOND[1]], LUT[FOND[2]], LUT[FOND[3]], 255)
		surface.DrawRect(zx, zy, zw, zh)
	end
	if E.etatBat == "charge" then dessinerChargement(zx, zy, zw, zh) end
	local Pl = S.Plaques
	if Pl and Pl.Dessiner and E.rendu > 0 then
		local ok, err = pcall(Pl.Dessiner)
		if not ok then
			render.SetScissorRect(0, 0, 0, 0, false)
			surface.SetAlphaMultiplier(1)
		end
		if not ok and RealTime() - derniereErreur > 5 then
			derniereErreur = RealTime()
			ErrorNoHalt("[KvnGnTab] scène, plaques : " .. tostring(err) .. "\n")
		end
	end
end


function S.DessinerDessus()
	local D = KvnGnTab.Decompte
	if D and D.DessinerTablette then D.DessinerTablette() end
end

GRILLE = S.Corrigee(30, 44, 70, 255)
GRILLE_FORTE = S.Corrigee(44, 62, 96, 255)

