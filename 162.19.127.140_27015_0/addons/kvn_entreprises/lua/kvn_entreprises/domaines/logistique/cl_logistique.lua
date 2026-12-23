-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/logistique/cl_logistique.lua











KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local LG = E.Logistique
if not LG then return end
local C = E.Config
local MOD = C.Modeles.logistique
local CL = C.Logistique
local P = CL.port
local CG = LG.Cargo
local OP, G, MJ, VEH = LG.OP, LG.GENRE, LG.MAJ, LG.VEH
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp


local CROCHETS = { { "PostDrawOpaqueRenderables", "KvnEnt_Log" }, { "PostDrawTranslucentRenderables", "KvnEnt_Log" },
	{ "CalcView", "KvnEnt_LogCabine" }, { "PreDrawViewModel", "KvnEnt_LogCabine" }, { "HUDPaint", "KvnEnt_LogAlerte" },
	{ "HUDPaint", "KvnEnt_LogCabine" }, { "CreateMove", "KvnEnt_LogCabine" }, { "HUDShouldDraw", "KvnEnt_LogCabine" } }
for _, h in ipairs(CROCHETS) do hook.Remove(h[1], h[2]) end
if LG.cl then for _, m in pairs(LG.cl.modeles or {}) do if IsValid(m) then m:Remove() end end end
LG.cl = { modeles = {}, teintes = {}, faites = setmetatable({}, { __mode = "k" }) }
local S = LG.cl



local JAUNE, SARCELLE, CORAIL, BLEU = Color(255, 209, 102), Color(34, 201, 190), Color(240, 106, 90), Color(127, 200, 240)
local ENCRE, CREME, CREME66, VERRE = Color(15, 42, 51, 235), Color(244, 247, 243), Color(244, 247, 243, 168), Color(15, 42, 51, 200)
local ROUGE_FEU, CABLE = Color(255, 40, 30, 255), Color(30, 30, 30, 255)
local SOL = { [1] = Color(255, 209, 102, 60), [2] = Color(34, 201, 190, 70), [3] = Color(127, 200, 240, 60) }
local BORD = { [1] = JAUNE, [2] = SARCELLE, [3] = BLEU }
local COUL = {}
for i, x in ipairs(LG.COULEURS) do COUL[i] = { x.c.r / 255, x.c.g / 255, x.c.b / 255 } end


local DOUX = {}
for i, c in ipairs(COUL) do DOUX[i] = { 0.45 + 0.55 * c[1], 0.45 + 0.55 * c[2], 0.45 + 0.55 * c[3] } end
local ORANGE = Color(255, 159, 67)
local BLEU_SOL = Color(60, 140, 240, 90)

local polices = false
local function creerPolices()
	if polices then return end
	polices = true
	surface.CreateFont("KvnEnt.LogT1", { font = "Kaven Titre", size = 110, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.LogT2", { font = "Kaven Texte Fort", size = 72, weight = 600, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.LogT3", { font = "Kaven Texte Moyen", size = 58, weight = 500, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.LogHUD", { font = "Kaven Texte Fort", size = 22, weight = 600, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.LogHUDp", { font = "Kaven Texte Moyen", size = 18, weight = 500, antialias = true, extended = true })
end

local MAT_LUEUR, MAT_CABLE, MAT_BLANC
local function matieres()
	if MAT_LUEUR then return end
	MAT_LUEUR = Material("sprites/light_glow02_add")
	MAT_CABLE = Material("cable/cable2")

	MAT_BLANC = Material("models/debug/debugwhite")
end




local function modele(chemin, echelle)
	local cle = chemin .. (echelle and "#" or "")
	local m = S.modeles[cle]
	if IsValid(m) then return m end
	if not E.ModeleValide(chemin) then return nil end
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	if echelle then
		local mx = Matrix()
		mx:Scale(echelle)
		m:EnableMatrix("RenderMultiply", mx)
		m.kvnEchelle, m.kvnMatrice = echelle, mx
	end
	S.modeles[cle] = m
	return m
end

local function viderModeles()
	for k, m in pairs(S.modeles) do if IsValid(m) then m:Remove() end S.modeles[k] = nil end
end

local function teinteModele(m)
	for _, x in ipairs(MOD.carton_teinte) do if x == m then return true end end
	return false
end

local function ligneVehicule(m)
	for _, genre in ipairs({ "camionnette", "camion" }) do
		for _, l in ipairs(MOD[genre]) do if l.modele == m then return l, genre == "camion" end end
	end
	return { arriere = 120, largeur = 70, plancher = 24 }, false
end

local function lisse(p) return p * p * (3 - 2 * p) end



local function lireTexte() return net.ReadString() end

local LIRE = {
	[G.VEHICULE] = function(x)
		x.modele = lireTexte()
		x.coupe = net.ReadUInt(8)
		x.teinte = { net.ReadUInt(8) / 255, net.ReadUInt(8) / 255, net.ReadUInt(8) / 255 }
		x.etat = net.ReadUInt(2)
		x.nez = net.ReadUInt(9)

		local routeNeg = net.ReadBool()
		x.T = { approche = net.ReadUInt(12), lateral = net.ReadUInt(12), recul = net.ReadUInt(12), sortie = net.ReadUInt(12) }
		local droit = net.ReadUInt(12)
		if droit > 0 then x.T.droit = droit end
		x.deuxSens = net.ReadBool() and droit == 0
		x.T.part_approche, x.T.part_virage = CL.trajet.part_approche, CL.trajet.part_virage
		x.ligne, x.camion = ligneVehicule(x.modele)
		local a = math.rad(x.nez)
		x.nezDir = Vector(math.cos(a), math.sin(a), 0)

		local r = routeNeg and -1 or 1
		x.sx, x.sy = math.sin(a) * r, -math.cos(a) * r
		x.fwd = x.ang:Right() * -1
		x.charge = 0
		x.vu = Vector()
		x.angVu = Angle()
		x.nezVu = Vector(x.nezDir.x, x.nezDir.y, 0)
	end,
	[G.PILE] = function(x)
		x.couleur = net.ReadUInt(3)
		x.hauteur = net.ReadUInt(4)
		x.modele = lireTexte()
		x.texte = lireTexte()
		x.teinter = teinteModele(x.modele)

		x.places = {}
		local mPal = LG.Modele(MOD.palette_vide)
		x.palette = mPal
		x.posPal = x.pos + Vector(0, 0, LG.Socle(mPal))
		local f, r = x.ang:Forward(), x.ang:Right()
		local dz = LG.Socle(x.modele)
		for couche = 0, max(0, x.hauteur - 2) do
			for _, o in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
				x.places[#x.places + 1] = x.pos + f * (o[1] * 17) + r * (o[2] * 20)
					+ Vector(0, 0, MOD.palette_vide_haut + couche * MOD.carton_haut + dz)
			end
		end
		x.haut = x.pos + Vector(0, 0, MOD.palette_vide_haut + x.hauteur * MOD.carton_haut + 34)

		x.hautVu = x.haut + Vector(0, 0, (x.couleur % 2) * 18)


		x.bandes = {}
		local yaw = x.ang.y
		local faces = { { f, 33.7, yaw, 79.2 }, { f * -1, 33.7, yaw + 180, 79.2 }, { r, 39.9, yaw - 90, 66.8 }, { r * -1, 39.9, yaw + 90, 66.8 } }
		for couche = 0, max(0, x.hauteur - 2) do
			local z = MOD.palette_vide_haut + couche * MOD.carton_haut + MOD.carton_haut * 0.5
			for _, fa in ipairs(faces) do
				x.bandes[#x.bandes + 1] = { pos = x.pos + fa[1] * fa[2] + Vector(0, 0, z), ang = Angle(0, fa[3] + 90, 90), w = fa[4] }
			end
		end
		x.bande = LG.COULEURS[x.couleur] and LG.COULEURS[x.couleur].c or CREME
	end,
	[G.TABLEAU] = function(x)
		x.titre = lireTexte()
		x.lignes = lireTexte()
		S.Tableau(x)

		local cote = x.ang:Right()
		x.pieds = { x.pos + cote * 48, x.pos - cote * 48 }
		x.panneau = x.pos + Vector(0, 0, 92)
	end,
	[G.ZONE] = function(x)
		x.largeur, x.longueur, x.couleur = net.ReadUInt(12), net.ReadUInt(12), net.ReadUInt(3)
	end,
	[G.TRANSPALETTE] = function(x)
		x.modele = lireTexte()
		x.palette = lireTexte()
	end,
	[G.MARQUAGE] = function(x)
		x.largeur, x.longueur, x.couleur = net.ReadUInt(12), net.ReadUInt(12), net.ReadUInt(3)
	end,
}


function S.Tableau(x)
	local l1, l2 = string.match(x.lignes or "", "^(.-)\n(.*)$")
	x.ligne1 = l1 or x.lignes or ""
	x.compteurs = {}
	for c, a, b in string.gmatch(l2 or "", "(%d+):(%d+)/(%d+)") do
		c, a, b = tonumber(c), tonumber(a), tonumber(b)
		local def = LG.COULEURS[c]
		x.compteurs[#x.compteurs + 1] = { couleur = def and def.c or CREME, texte = string.upper(def and (b > 1 and def.pluriel or def.nom) or "?"),
			valeur = a .. "/" .. b, fait = a >= b }
	end
end

local Rafraichir

local LECTEURS = {}

LECTEURS[OP.DECOR] = function()
	local d = { id = net.ReadUInt(16), mission = net.ReadUInt(3), items = {}, t = CurTime() }
	local n = net.ReadUInt(5)
	for i = 1, n do
		local x = { genre = net.ReadUInt(4), pos = net.ReadVector(), lacet = net.ReadUInt(9) }
		x.ang = Angle(0, x.lacet, 0)
		local f = LIRE[x.genre]
		if f then f(x) end
		x.t0 = CurTime()
		d.items[i] = x
	end
	S.d = d
	S.teintes = {}
	S.porte, S.tp, S.tpCouleur = 0, 0, 0
end

LECTEURS[OP.MAJ] = function()
	local genre = net.ReadUInt(4)
	local d = S.d
	if genre == MJ.VEHICULE then
		local i, etat, charge = net.ReadUInt(5), net.ReadUInt(2), net.ReadUInt(5)
		local x = d and d.items[i]
		if x and x.genre == G.VEHICULE then
			if etat ~= x.etat then
				x.t0 = CurTime()
				x.parti = nil
				if etat == VEH.PART then S.Depart(x) end
			end
			x.etat, x.charge = etat, charge
		end
	elseif genre == MJ.TABLEAU then
		local i, lignes = net.ReadUInt(5), net.ReadString()
		local x = d and d.items[i]
		if x and x.genre == G.TABLEAU then x.lignes = lignes S.Tableau(x) end
	elseif genre == MJ.ZONE then
		local i, c = net.ReadUInt(5), net.ReadUInt(3)
		local x = d and d.items[i]
		if x then x.couleur = c end
	elseif genre == MJ.TEINTES then
		local n = net.ReadUInt(6)
		for _ = 1, n do
			local oid, c = net.ReadUInt(6), net.ReadUInt(3)
			S.teintes[oid] = c
		end
	elseif genre == MJ.PORTE then
		S.porte = net.ReadUInt(3)
	elseif genre == MJ.TRANSPALETTE then
		S.tp, S.tpCouleur = net.ReadUInt(2), net.ReadUInt(3)
	elseif genre == MJ.CARISTE then
		local n = net.ReadUInt(3)
		local pts = {}
		for i = 1, n do pts[i] = net.ReadVector() end
		local pal, tp = net.ReadString(), net.ReadString()
		local coul, prise = net.ReadUInt(3), net.ReadUInt(3)
		local v, vp = net.ReadFloat(), net.ReadFloat()
		local lacet = net.ReadUInt(9)
		S.cariste = S.PreparerCariste(pts, prise, pal, tp, coul, v, vp, CurTime(), lacet)
	elseif genre == MJ.LIVREES then
		local n = net.ReadUInt(3)
		local pts = {}
		for i = 1, n do pts[i] = net.ReadVector() end
		local lacet = net.ReadUInt(9)
		local mdl = net.ReadString()
		local depart = net.ReadVector()
		local client
		if net.ReadBool() then
			client = { de = net.ReadVector(), vers = net.ReadVector(), modele = net.ReadString() }
			client.dist = client.de:Distance(client.vers)
		end
		S.livrees = { pts = pts, ang = Angle(0, lacet, 0), modele = mdl, t = CurTime(), depart = depart, client = client,
			vuPal = Vector(), vuClient = Vector() }
		Rafraichir()
	end
end

local function jouer(nom, pos, pitch, vol)
	local chemin = MOD.sons[nom]
	if chemin and pos then sound.Play(chemin, pos, 75, pitch or 100, vol or 1) end
end
S.Jouer = jouer

LECTEURS[OP.SON] = function()
	local i, pos, pitch, vol = net.ReadUInt(5), net.ReadVector(), net.ReadUInt(8), net.ReadUInt(7) / 100
	local nom = LG.SONS_NOM[i]
	jouer(nom, pos, pitch, vol)

	if nom == "pompe" then
		timer.Simple(0.2, function() jouer(nom, pos, pitch + 6, vol) end)
		timer.Simple(0.4, function() jouer(nom, pos, pitch + 12, vol) end)
	end
end



function S.Depart(x)
	local p = x.pos
	jouer("portes", p, 100, 0.9)
	if x.camion then
		timer.Simple(0.35, function() jouer("frein", p, 100, 0.8) end)
		timer.Simple(0.9, function() jouer("klaxon_pl", p, 100, 0.7) end)
	else
		timer.Simple(0.35, function() jouer("klaxon", p, 112, 0.8) end)
		timer.Simple(0.75, function() jouer("klaxon", p, 112, 0.8) end)
	end
end

LECTEURS[OP.CABINE] = function()
	local id, mode = net.ReadUInt(16), net.ReadUInt(2)
	local ply = LocalPlayer()
	if mode == CG.MODE_AUCUN then


		local k = S.k
		if not k or id == 0 or k.id == id then
			if k and k.depart_t and k.depart_t > 0 and k.fin and k.fin > CurTime() then S.kParti = k end
			S.k = nil
			S.vue = nil
			if IsValid(ply) then LG.EnCabine[ply] = nil end
		end
		LG.CrochetCabine()
		return
	end
	local k = { id = id, mode = mode, vent = net.ReadBool(), nuit = net.ReadBool(), conteneurs = {}, baies = {}, prises = {}, pont = {} }
	local n = net.ReadUInt(4)
	for i = 1, n do
		local c = { w = net.ReadUInt(2), frigo = net.ReadBool(), lieu = net.ReadUInt(2), parc = net.ReadUInt(4) }
		local b, r, t = net.ReadUInt(4), net.ReadUInt(3), net.ReadUInt(2)
		if c.lieu == 1 then c.cle = b .. ":" .. r .. ":" .. t c.b, c.r, c.t = b, r, t k.pont[c.cle] = c.w end
		k.conteneurs[i] = c
	end
	for i = 1, net.ReadUInt(3) do k.baies[i] = net.ReadUInt(4) end
	for _ = 1, net.ReadUInt(4) do
		local b, r = net.ReadUInt(4), net.ReadUInt(3)
		k.prises[b .. ":" .. r] = true
	end
	k.gite = net.ReadFloat()
	if net.ReadBool() then
		k.action = { genre = net.ReadUInt(2), k = net.ReadUInt(4), de = net.ReadVector(), vers = net.ReadVector(), t0 = net.ReadFloat(), t1 = net.ReadFloat() }
	end
	k.vent_t0 = net.ReadFloat()
	k.depart_t = net.ReadFloat()
	k.accoste_t = net.ReadFloat()
	k.parc = {}
	k.tient = nil
	for i, c in ipairs(k.conteneurs) do
		if c.lieu == 0 then k.parc[c.parc] = true end
		if c.lieu == 2 then k.tient = i end
	end
	local avant = S.k
	if avant and avant.id ~= id then


		if avant.depart_t and avant.depart_t > 0 and avant.fin and avant.fin > CurTime() then S.kParti = avant end
		avant = nil
		S.vue = nil
	end
	if S.kParti then S.kParti.cacher = true end

	k.recu = avant and avant.recu or CurTime()
	k.montre = (avant and avant.montre) or not (k.accoste_t > CurTime())
	k.fondu = avant and avant.fondu
	k.roll = avant and avant.roll or 0
	k.rollv = avant and avant.rollv or 0
	k.chariot = avant and avant.chariot or (k.action and k.action.de) or CG.Place(k.baies[1] or 4, 2, 1)
	S.k = k

	local cabine = mode == CG.MODE_CABINE or mode == CG.MODE_DEPART
	if cabine and not S.vue and IsValid(ply) then S.vue = { t0 = RealTime(), de = ply:EyePos(), angDe = ply:EyeAngles() } end
	if not cabine then S.vue = nil end
	if IsValid(ply) then LG.EnCabine[ply] = cabine and true or nil end
	LG.CrochetCabine()
end

LECTEURS[OP.ALERTE] = function()
	local genre, pos, rayon, fin = net.ReadUInt(2), net.ReadVector(), net.ReadUInt(16), net.ReadFloat()
	S.alerte = genre > 0 and { genre = genre, pos = pos, rayon = rayon, fin = fin } or nil
end

LECTEURS[OP.BRAQUE] = function()
	local debut, fin = net.ReadFloat(), net.ReadFloat()
	S.braque = fin > 0 and { debut = debut, fin = fin } or nil
end



LECTEURS[OP.CASSE] = function()
	net.ReadVector()
	net.ReadFloat()
end

LECTEURS[OP.FIN] = function()
	local id, garder = net.ReadUInt(16), net.ReadFloat()
	if S.d and S.d.id == id then
		if garder > 0 then S.d.fin = CurTime() + garder else S.d = nil end
	end
	if S.k and S.k.id == id then
		if garder > 0 and S.k.depart_t > 0 and S.k.montre then S.k.fin = CurTime() + garder
		elseif S.k.montre or S.k.quai_montre then

			S.k.cacher, S.k.fin = true, CurTime() + 60
			S.kParti, S.k, S.vue = S.k, nil, nil
		else S.k = nil S.vue = nil end
	end
	S.porte, S.tp = 0, 0



	local ply = LocalPlayer()
	if not S.vue and IsValid(ply) and LG.EnCabine[ply] then
		LG.EnCabine[ply] = nil
		LG.CrochetCabine()
	end
end





local function appliquerTeintes()
	local cm = E.Commandes and E.Commandes.cl
	if not cm then return end
	for oid, c in pairs(S.teintes) do
		local o = cm.objets[oid]
		local m = o and o.csm
		if IsValid(m) and S.faites[m] ~= c then
			S.faites[m] = c

			if c == LG.COULEUR.froid then m:SetMaterial("models/debug/debugwhite") else m:SetMaterial("") end


			m:SetColor(LG.COULEURS[c] and LG.COULEURS[c].c or color_white)
		end
	end

	local pc = cm.porteCsm
	if IsValid(pc) and S.faites[pc] ~= S.porte then
		S.faites[pc] = S.porte
		pc:SetColor(S.porte > 0 and LG.COULEURS[S.porte].c or color_white)
		pc.KvnTeinte = S.porte > 0 and COUL[S.porte] or nil
	end
end



local TMP, TMP2 = Vector(), Vector()
local BAS_N = Vector(0, 0, -1)
local ANG = Angle()

local function moduler(c, f)
	f = f or 1
	render.SetColorModulation(c[1] * f, c[2] * f, c[3] * f)
end

local pointEnVue
local BOUT = Vector()

local function boutTrajet(x, part, s)
	local px, py = LG.TrajetPose(x.pos.x, x.pos.y, x.nezDir.x, x.nezDir.y, x.sx * s, x.sy * s, part, part and 1 or 0, x.T)
	BOUT:SetUnpacked(px, py, x.pos.z + 60)
	return BOUT
end



local ATTENTE_ARRIVEE = 4
local function choisirSens(x, part, now)
	local sens = x.deuxSens and { 1, -1 } or { 1 }
	for _, s in ipairs(sens) do
		if not pointEnVue(boutTrajet(x, part, s), 160) then x.s = s x.fondu = false return true end
	end
	if not part and now - x.t0 < ATTENTE_ARRIVEE then return false end
	x.s = 1
	x.fondu = not part
	return true
end






local function dessinerVehicule(x, now)
	if x.etat == VEH.CACHE or x.parti then return end
	local m = modele(x.modele)
	if not m then return end
	local vu = x.vu
	vu:Set(x.pos)
	local alpha = 1
	local ang = x.ang
	if x.etat == VEH.ARRIVE or x.etat == VEH.PART then
		local part = x.etat == VEH.PART
		if x.sensDe ~= x.t0 then

			if not choisirSens(x, part, now) then x.attente = true return end
			if x.attente then x.t0 = now x.attente = nil end
			x.sensDe = x.t0
		end
		local p = Clamp((now - x.t0) / (part and CL.depart.duree or CL.arrivee.duree), 0, 1)
		local px, py, cap = LG.TrajetPose(x.pos.x, x.pos.y, x.nezDir.x, x.nezDir.y, x.sx * x.s, x.sy * x.s, part, p, x.T)
		vu.x, vu.y = px, py
		if x.fondu then alpha = math.min(1, p / 0.12) end
		if part and p >= 1 then

			BOUT:SetUnpacked(px, py, x.pos.z + 60)
			if not pointEnVue(BOUT, 160) or now - x.t0 > CL.depart.duree + 60 then x.parti = true return end
		end
		local r = math.rad(cap)
		x.nezVu:SetUnpacked(math.cos(r), math.sin(r), 0)
		x.angVu:SetUnpacked(0, cap - 90 + (x.ligne.lacet or 0), 0)
		ang = x.angVu

		if not part and p < 1 and (x.T.droit or p >= x.T.part_approche) and now >= (x.bip or 0) then
			x.bip = now + 0.5
			jouer("recul", vu, 100, 0.6)
		end
		if not part and p >= 1 then x.etat = VEH.GARE end
	else
		x.nezVu:SetUnpacked(x.nezDir.x, x.nezDir.y, 0)
	end
	vu.z = vu.z - (x.charge or 0) * (x.camion and 0.8 or 0.2)
	m:SetPos(vu)
	m:SetAngles(ang)
	m:SetupBones()
	render.SetBlend(alpha)
	moduler(x.teinte)
	local l = x.ligne

	if x.coupe > 0 and x.etat == VEH.GARE and alpha >= 1 then
		local avant = render.EnableClipping(true)
		render.PushCustomClipPlane(x.fwd, x.fwd:Dot(vu) - l.arriere + x.coupe)
		m:DrawModel()

		render.CullMode(MATERIAL_CULLMODE_CW)
		moduler(x.teinte, 0.32)
		m:DrawModel()
		render.CullMode(MATERIAL_CULLMODE_CCW)
		render.PopCustomClipPlane()

		if l.bas then
			moduler(x.teinte)
			render.PushCustomClipPlane(BAS_N, -(vu.z + l.bas))
			m:DrawModel()
			render.PopCustomClipPlane()
		end
		render.EnableClipping(avant)
	else
		m:DrawModel()
	end
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end

local PIED = "models/props_c17/signpole001.mdl"
local function dessinerPieds(x)
	local m = modele(PIED)
	if not m then return end
	m:SetAngles(x.ang)
	for _, p in ipairs(x.pieds) do
		m:SetPos(p)
		m:SetupBones()
		m:DrawModel()
	end
end

local function dessinerPile(x)
	local mp = modele(x.palette)
	if mp then
		mp:SetPos(x.posPal)
		mp:SetAngles(x.ang)
		mp:SetupBones()
		mp:DrawModel()
	end
	local m = modele(x.modele)
	if not m then return end
	if x.teinter then moduler(DOUX[x.couleur] or DOUX[1]) end
	m:SetAngles(x.ang)
	for _, p in ipairs(x.places) do
		m:SetPos(p)
		m:SetupBones()
		m:DrawModel()
	end
	render.SetColorModulation(1, 1, 1)
end



local function dessinerTranspalette(x)
	if S.tp == 0 then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local y = ply:EyeAngles().y
	local a = math.rad(y)
	local m = modele(x.modele)
	if not m then return end
	TMP:Set(ply:GetPos())
	TMP.x, TMP.y = TMP.x + math.cos(a) * 54 + math.sin(a) * 16, TMP.y + math.sin(a) * 54 - math.cos(a) * 16
	TMP.z = TMP.z + LG.Socle(x.modele)
	ANG:SetUnpacked(0, y - 90, 0)
	m:SetPos(TMP)
	m:SetAngles(ANG)
	m:SetupBones()
	m:DrawModel()
	if S.tp == 2 then
		local mp = modele(x.palette)
		if mp then
			TMP2:Set(TMP)
			TMP2.x, TMP2.y = TMP2.x + math.cos(a) * 6, TMP2.y + math.sin(a) * 6
			TMP2.z = ply:GetPos().z + 5 + LG.Socle(x.palette)
			ANG:SetUnpacked(0, y, 0)
			mp:SetPos(TMP2)
			mp:SetAngles(ANG)
			mp:SetupBones()
			local c = COUL[S.tpCouleur]
			local froid = S.tpCouleur == LG.COULEUR.froid
			if c and S.tpCouleur ~= LG.COULEUR.leger then moduler(c, 1) end
			if froid then matieres() render.MaterialOverride(MAT_BLANC) end
			mp:DrawModel()
			if froid then render.MaterialOverride() end
			render.SetColorModulation(1, 1, 1)
		end
	end
end






local MODELE_CARISTE = "models/player/group01/male_02.mdl"
local CAR_P, CAR_A, CAR_T = Vector(), Angle(), Vector()
local function cumul(pts)
	local c = { 0 }
	for i = 2, #pts do c[i] = c[i - 1] + pts[i - 1]:Distance(pts[i]) end
	return c
end
local function surChemin(pts, c, d, out)
	local n = #pts
	if d <= 0 then out:Set(pts[1]) return pts[1], pts[math.min(2, n)] end
	for i = 1, n - 1 do
		if d <= c[i + 1] or i == n - 1 then
			local seg = c[i + 1] - c[i]
			local u = seg > 0 and Clamp((d - c[i]) / seg, 0, 1) or 1
			local a, b = pts[i], pts[i + 1]
			out:SetUnpacked(a.x + (b.x - a.x) * u, a.y + (b.y - a.y) * u, a.z + (b.z - a.z) * u)
			return a, b
		end
	end
end

function S.PreparerCariste(pts, prise, pal, tp, coul, v, vp, t0, lacet)
	local n = #pts
	if prise < 2 or prise >= n then return nil end

	local dir = (pts[prise + 1] - pts[prise]):GetNormalized()
	local aller = {}
	for i = 1, prise - 1 do aller[i] = pts[i] end
	aller[prise] = pts[prise] - dir * 55
	local pousse = {}
	for i = prise, n do pousse[#pousse + 1] = pts[i] end
	local cp = cumul(pousse)

	local dfin = (pousse[#pousse] - pousse[#pousse - 1]):GetNormalized()
	local retour = { pousse[#pousse] - dfin * 55, pousse[#pousse - 1] }
	for i = prise - 1, 1, -1 do retour[#retour + 1] = aller[i] end
	local La = cumul(aller)

	local tA = math.max(0.3, (cumul(pts)[prise] - 55) / v)
	local x = { aller = aller, ca = La, tA = tA, pousse = pousse, cp = cp, tP = cp[#cp] / vp, retour = retour, cr = cumul(retour),
		v = v, vp = vp, t0 = t0, palette = pal, tp = tp, couleur = coul, dir = dir, lacet = lacet or 0,
		vuHomme = Vector(), vuPalette = Vector() }
	x.tR = x.cr[#x.cr] / v
	x.la = La[#La]
	x.fin = t0 + tA + x.tP + x.tR
	return x
end

local function marcheAnim(m, dist)
	local seq = m:LookupSequence("walk_all")
	if not seq or seq <= 0 then seq = m:LookupSequence("walk_all_moderate") end
	if seq and seq > 0 then
		if m:GetSequence() ~= seq then m:ResetSequence(seq) end
		m:SetPoseParameter("move_x", 1)
		m:SetPoseParameter("move_y", 0)
		local gs, du = m:GetSequenceGroundSpeed(seq) or 0, m:SequenceDuration(seq) or 1
		m:SetCycle(gs > 1 and du > 0 and (dist / (gs * du)) % 1 or 0)
	end
end





local LIV_P, LIV_A = Vector(), Angle()
local function sequenceDe(m, noms)
	for _, n in ipairs(noms) do
		local q = m:LookupSequence(n)
		if q and q > 0 then return q end
	end
end
local function dessinerLivrees(now)
	local x = S.livrees
	if not x then return end
	local t = now - x.t
	if not x.centre then
		local c = Vector()
		for _, p in ipairs(x.pts) do c:Add(p) end
		c:Mul(1 / math.max(1, #x.pts))
		c.z = c.z + 30
		x.centre = c
	end
	local duree = LG.LivreesTemps(#x.pts, x.client and x.client.dist or nil)
	local fini = not (S.d and not S.d.fin)
	if now - x.t > 120 or (fini and t > duree + 4 and not pointEnVue(x.centre, 160)) then S.livrees = nil return end
	local m = modele(x.modele)
	if m then
		for i, p in ipairs(x.pts) do
			local t0 = LG.LivreesTemps(#x.pts, nil, i)
			if t >= t0 then
				local u = Clamp((t - t0) / LG.LIVREES_PAL_S, 0, 1)

				local d1 = Clamp(u / 0.6, 0, 1)
				local d2 = Clamp((u - 0.6) / 0.4, 0, 1)
				local zx = x.depart.z + (p.z - x.depart.z) * lisse(d1)
				LIV_P:SetUnpacked(x.depart.x + (p.x - x.depart.x) * lisse(d2), x.depart.y + (p.y - x.depart.y) * lisse(d2), zx)
				m:SetPos(LIV_P)
				m:SetAngles(x.ang)
				m:SetupBones()
				m:DrawModel()
				if i == #x.pts then x.vuPal:Set(LIV_P) end
			end
		end
	end
	local c = x.client
	local h = c and c.modele ~= "" and modele(c.modele)
	if h then
		local marche = Clamp((t - 0.6) * LG.LIVREES_MARCHE, 0, c.dist)
		local u = c.dist > 0 and marche / c.dist or 1
		LIV_P:SetUnpacked(c.de.x + (c.vers.x - c.de.x) * u, c.de.y + (c.vers.y - c.de.y) * u, c.de.z + (c.vers.z - c.de.z) * u)
		local enMarche = t > 0.6 and marche < c.dist
		local yaw
		if enMarche then
			yaw = math.deg(math.atan2(c.vers.y - c.de.y, c.vers.x - c.de.x))
			marcheAnim(h, marche)
		else

			local e = LocalPlayer():GetPos()
			yaw = math.deg(math.atan2(e.y - LIV_P.y, e.x - LIV_P.x))
			local q = sequenceDe(h, E.SequencesAttente or { "idle_all_01" })
			if q and h:GetSequence() ~= q then h:ResetSequence(q) end
			if q then h:SetCycle((now * 0.2) % 1) end
		end
		LIV_A:SetUnpacked(0, yaw, 0)
		h:SetPos(LIV_P)
		h:SetAngles(LIV_A)
		h:SetupBones()
		h:DrawModel()
		x.vuClient:Set(LIV_P)
	end
end

local function dessinerCariste(now)
	local x = S.cariste
	if not x then return end
	if now > x.fin then S.cariste = nil return end
	local t = now - x.t0
	local homme = modele(MODELE_CARISTE)
	local mtp = x.tp ~= "" and modele(x.tp) or nil
	local mpal = modele(x.palette)
	local a, b, dist
	local palette = false
	if t < x.tA then

		dist = t * (x.la / x.tA)
		a, b = surChemin(x.aller, x.ca, dist, CAR_P)
		CAR_T:Set(x.pousse[1])
		palette = true
	elseif t < x.tA + x.tP then


		local dp = (t - x.tA) * x.vp
		surChemin(x.pousse, x.cp, dp, CAR_T)
		if dp >= 55 then
			surChemin(x.pousse, x.cp, dp - 55, CAR_P)
		else
			CAR_P:SetUnpacked(x.pousse[1].x - x.dir.x * (55 - dp), x.pousse[1].y - x.dir.y * (55 - dp), x.pousse[1].z)
		end
		a, b = CAR_P, CAR_T
		dist = x.la + dp
		palette = true
	else

		local dr = (t - x.tA - x.tP) * x.v
		a, b = surChemin(x.retour, x.cr, dr, CAR_P)
		dist = x.la + x.cp[#x.cp] + dr
	end
	local yaw = math.deg(math.atan2(b.y - a.y, b.x - a.x))
	x.vuHomme:Set(CAR_P)
	if homme then
		CAR_A:SetUnpacked(0, yaw, 0)
		homme:SetPos(CAR_P)
		homme:SetAngles(CAR_A)
		marcheAnim(homme, dist)
		homme:SetupBones()
		homme:DrawModel()
	end

	local r = math.rad(yaw)
	if mtp and t >= x.tA then
		if t < x.tA + x.tP then TMP:Set(CAR_T) else TMP:SetUnpacked(CAR_P.x + math.cos(r) * 40, CAR_P.y + math.sin(r) * 40, CAR_P.z) end
		TMP.z = TMP.z + LG.Socle(x.tp)
		ANG:SetUnpacked(0, yaw - 90, 0)
		mtp:SetPos(TMP)
		mtp:SetAngles(ANG)
		mtp:SetupBones()
		mtp:DrawModel()
	end
	if palette and mpal then
		TMP:Set(CAR_T)
		TMP.z = TMP.z + LG.Socle(x.palette) + (t >= x.tA and 5 or 0)
		x.vuPalette:Set(TMP)

		local u = Clamp((t - x.tA) / 0.6, 0, 1)
		ANG:SetUnpacked(0, x.lacet + math.AngleDifference(yaw, x.lacet) * lisse(u), 0)
		mpal:SetPos(TMP)
		mpal:SetAngles(ANG)
		mpal:SetupBones()
		local c = COUL[x.couleur]
		local froid = x.couleur == LG.COULEUR.froid
		if c and x.couleur ~= LG.COULEUR.leger then moduler(c, 1) end
		if froid then matieres() render.MaterialOverride(MAT_BLANC) end
		mpal:DrawModel()
		if froid then render.MaterialOverride() end
		render.SetColorModulation(1, 1, 1)
	end
end



local PORT_POS, PORT_ANG = Vector(), Angle(0, P.portique.lacet, 0)
local CH_POS, PAL_POS, CONT_POS = Vector(), Vector(), Vector()
local NAV_POS, NAV_ANG = Vector(), Angle()
local CONT_ANG = Angle()
local H = P.conteneur.haut
local ECH = P.portique.echelle
local Z_HAUT = 520


local LAC_P = math.rad(P.portique.lacet)
local PC = P.portique.cables or Vector(0, 0, 0)
local CABLES_X = (PC.x * math.cos(LAC_P) - PC.y * math.sin(LAC_P)) * ECH
local CABLES_Y = (PC.x * math.sin(LAC_P) + PC.y * math.cos(LAC_P)) * ECH
local CABLES_Z = PC.z * ECH
local ATTACHE = P.portique.attache or 40


local REPOS_Y = P.portique.pos.y
local Z_REPOS = P.portique.chariot_z * ECH + CABLES_Z - ATTACHE - 90
local REPOS_S = 6
local REPOS_C = Vector()
local CABLE_POS = Vector()

local function modeleConteneur()
	local chemin = LG.Modele(MOD.conteneur)
	if chemin == "models/props_wasteland/cargo_container01.mdl" then

		return modele(chemin, Vector(96 / 132.6, 239 / 387.5, 102 / 129.8)), 61.4 * 102 / 129.8, 90
	end
	return modele(chemin), 0, 0
end


local NAV_CAP_C, NAV_CAP_S = 1, 0



local function surPont(k, b, r, t)
	local x, y = P.baies[b], P.rangees[r]
	local z = P.pont + (t - 1) * H
	local roll = math.rad(-(k.rollVu or k.roll))
	local cr, sr = math.cos(roll), math.sin(roll)

	local y2 = y * cr - z * sr
	local z2 = y * sr + z * cr
	CONT_POS:SetUnpacked(NAV_POS.x + x * NAV_CAP_C - y2 * NAV_CAP_S, NAV_POS.y + x * NAV_CAP_S + y2 * NAV_CAP_C, NAV_POS.z + z2)
	return CONT_POS
end





local ROUTE = P.route
local DUREE_ARR = CG.DureeRoute(ROUTE.arrivee)
local DUREE_DEP = CG.DureeRoute(ROUTE.depart)
local function poseNavire(k, now)
	local x, y, cap, v = P.navire.x, P.navire.y, P.lacet, 0
	if k.depart_t and k.depart_t > 0 then

		local t = now - k.depart_t - 0.3
		if t > 0 then x, y, cap, v = CG.PoseRoute(ROUTE.depart, t) end
		k.fin_route = t >= DUREE_DEP
	elseif k.accoste_t and now < k.accoste_t then
		x, y, cap, v = CG.PoseRoute(ROUTE.arrivee, DUREE_ARR - (k.accoste_t - now))
	end

	local poses = 0
	for _ in pairs(k.pont) do poses = poses + 1 end
	local houle = v > 1 and math.sin(now * 0.8 + (k.id or 0)) * 0.45 * min(1, v / 90) or 0
	NAV_POS:SetUnpacked(x, y, P.navire.z - poses * 0.7 + houle * 3)
	NAV_ANG:SetUnpacked(0, cap, -(k.rollVu or k.roll) + houle)
	local c = math.rad(cap)
	NAV_CAP_C, NAV_CAP_S = math.cos(c), math.sin(c)
	k.vitesse = v
	return v
end




local VUE_TR = { mask = MASK_SOLID_BRUSHONLY, output = {} }
local VU_P = Vector()
local function navireEnVue(x, y, rayon)
	local eye, dir = EyePos(), EyeVector()
	local dx, dy, dz = x - eye.x, y - eye.y, P.navire.z + 300 - eye.z
	local d = math.sqrt(dx * dx + dy * dy + dz * dz)
	if d < rayon then return true end
	local cosa = (dx * dir.x + dy * dir.y + dz * dir.z) / d
	local demi = math.rad(62) + math.asin(min(1, rayon / d))
	if cosa < math.cos(min(math.pi, demi)) then return false end

	for i = -1, 1 do
		VU_P:SetUnpacked(x + NAV_CAP_C * 1400 * i, y + NAV_CAP_S * 1400 * i, P.navire.z + 380)
		VUE_TR.start, VUE_TR.endpos = eye, VU_P
		util.TraceLine(VUE_TR)
		if not VUE_TR.output.Hit then return true end
	end
	return false
end


function pointEnVue(pos, rayon)
	local eye, dir = EyePos(), EyeVector()
	local dx, dy, dz = pos.x - eye.x, pos.y - eye.y, pos.z - eye.z
	local d = math.sqrt(dx * dx + dy * dy + dz * dz)
	if d < rayon then return true end
	local cosa = (dx * dir.x + dy * dir.y + dz * dir.z) / d
	if cosa < math.cos(min(math.pi, math.rad(62) + math.asin(min(1, rayon / d)))) then return false end
	VUE_TR.start, VUE_TR.endpos = eye, pos
	util.TraceLine(VUE_TR)
	return not VUE_TR.output.Hit
end


local CIEL_O, CIEL_S = ROUTE.ciel.origine, 1 / ROUTE.ciel.echelle
local CIEL_POS, CIEL_ECH, CIEL_MX = Vector(), Vector(), Matrix()
local CIEL = false
local CLIP_N = Vector(0, 1, 0)
local function placer(m, pos, ang)
	if CIEL then
		CIEL_POS:SetUnpacked(CIEL_O.x + pos.x * CIEL_S, CIEL_O.y + pos.y * CIEL_S, CIEL_O.z + pos.z * CIEL_S)
		local e = m.kvnEchelle
		CIEL_MX:Identity()
		if e then CIEL_ECH:SetUnpacked(e.x * CIEL_S, e.y * CIEL_S, e.z * CIEL_S) else CIEL_ECH:SetUnpacked(CIEL_S, CIEL_S, CIEL_S) end
		CIEL_MX:Scale(CIEL_ECH)
		m:EnableMatrix("RenderMultiply", CIEL_MX)
		m:SetPos(CIEL_POS)
	else
		m:SetPos(pos)
	end
	m:SetAngles(ang)
	m:SetupBones()
end
local function rendre(m)
	if not CIEL then return end
	if m.kvnMatrice then m:EnableMatrix("RenderMultiply", m.kvnMatrice) else m:DisableMatrix("RenderMultiply") end
end


local function chariot(k, now)
	local a = k.action
	local cible, zPal = k.chariot, Z_HAUT
	if a and now < a.t1 + 1.2 then
		local tTravel = max(0.01, (a.t1 - a.t0) - C.Logistique.cargo.levage_s)
		local p = Clamp((now - a.t0) / tTravel, 0, 1)
		TMP:Set(a.de)
		TMP2:Set(a.vers)
		TMP2:Sub(TMP)
		TMP2:Mul(lisse(p))
		TMP:Add(TMP2)
		cible = TMP
		local zc = a.vers.z + H + 2
		if now >= a.t0 + tTravel then

			if now < a.t1 then
				zPal = Lerp(lisse((now - a.t0 - tTravel) / max(0.01, a.t1 - a.t0 - tTravel)), Z_HAUT, a.genre == 1 and zc or zc)
			else
				zPal = Lerp(lisse((now - a.t1) / 1.2), zc, Z_HAUT)
			end
		end
		if now >= a.t1 + 1.2 then k.chariot = Vector(a.vers.x, a.vers.y, a.vers.z) end
	end


	if k.depart_t and k.depart_t > 0 then
		local u = lisse(Clamp((now - k.depart_t) / REPOS_S, 0, 1))
		REPOS_C:SetUnpacked(cible.x, cible.y + (REPOS_Y - cible.y) * u, cible.z)
		cible = REPOS_C
		zPal = Lerp(u, zPal, Z_REPOS)
	end
	return cible, zPal
end

local function dessinerConteneur(m, z0, rot, pos, ang, c, blend, mod)
	CONT_ANG:SetUnpacked(ang.p, ang.y + rot, ang.r)
	TMP2:Set(pos)
	TMP2.z = TMP2.z + z0
	placer(m, TMP2, CONT_ANG)
	if blend then render.SetBlend(blend) end
	local col = mod or COUL[({ LG.COULEUR.vert, LG.COULEUR.bleu, LG.COULEUR.rouge })[c.w] or 1]

	local blanc = c.frigo and not mod
	if blanc then
		matieres()
		render.MaterialOverride(MAT_BLANC)
		render.SetColorModulation(0.95, 0.97, 1)
	else
		moduler(col, 0.9)
	end
	m:DrawModel()
	rendre(m)
	if blanc then render.MaterialOverride() end
	render.SetColorModulation(1, 1, 1)
	if blend then render.SetBlend(1) end
end

local ZERO = Angle()

local QUAI_C = Vector(P.portique.pos.x, (P.parc.y[1] + P.portique.pos.y) / 2, 400)


local function dessinerNavire(k, now, alpha)
	local nav = modele(LG.Modele(MOD.cargo))
	if nav then
		placer(nav, NAV_POS, NAV_ANG)
		if alpha < 1 then render.SetBlend(alpha) end
		nav:DrawModel()
		rendre(nav)
		render.SetBlend(1)
	end
	local mc, z0, rot = modeleConteneur()
	if not mc then return end
	local a = k.action
	for i, c in ipairs(k.conteneurs) do

		if c.lieu == 1 and c.b and (not a or a.k ~= i or now >= a.t1) then
			dessinerConteneur(mc, z0, rot, surPont(k, c.b, c.r, c.t), NAV_ANG, c, alpha < 1 and alpha or nil)
		end
	end
end


local SILLAGE_N, SILLAGE_P, SILLAGE_C = Vector(0, 0, 1), Vector(), Color(255, 255, 255, 255)
local MAT_SILLAGE
local function sillage(k)
	local v = k.vitesse or 0
	if v < 8 or not k.montre or k.disparu or NAV_POS.y < ROUTE.bord + 1700 then return end
	MAT_SILLAGE = MAT_SILLAGE or Material("effects/splashwake1")
	render.SetMaterial(MAT_SILLAGE)
	local f = min(1, v / 160) * (k.alpha or 1)
	SILLAGE_C.a = 200 * f
	local cap = math.deg(math.atan2(NAV_CAP_S, NAV_CAP_C))

	for i = 0, 2 do
		local d = 1650 + i * (180 + v * 0.9)
		SILLAGE_P:SetUnpacked(NAV_POS.x - NAV_CAP_C * d, NAV_POS.y - NAV_CAP_S * d, -95.2)
		render.DrawQuadEasy(SILLAGE_P, SILLAGE_N, 420 + i * 160, 300 + i * 120 + v * 0.6, SILLAGE_C, cap + 90)
	end
	SILLAGE_P:SetUnpacked(NAV_POS.x + NAV_CAP_C * 1560, NAV_POS.y + NAV_CAP_S * 1560, -95.2)
	render.DrawQuadEasy(SILLAGE_P, SILLAGE_N, 520, 260 + v * 0.5, SILLAGE_C, cap + 90)
end

local function dessinerCargo(k, now)

	local dt = FrameTime()
	k.rollv = (k.rollv or 0) + ((k.gite or 0) - k.roll) * 9 * dt - k.rollv * 2.6 * dt
	k.roll = k.roll + k.rollv * dt

	k.rollVu = k.roll * 1.5
	poseNavire(k, now)
	local parti = k.depart_t and k.depart_t > 0
	local alpha = 1
	if parti then

		local d = EyePos():Distance(NAV_POS)
		alpha = 1 - Clamp((d - P.brume) / (P.brume_fin - P.brume), 0, 1)

		alpha = min(alpha, Clamp((DUREE_DEP - (now - k.depart_t - 0.3)) / 12, 0, 1))
		if k.fin_route or alpha <= 0 then k.disparu = true end
	end
	if not k.montre and not k.disparu then


		if S.kParti and S.kParti ~= k and not S.kParti.disparu then
		elseif not navireEnVue(NAV_POS.x, NAV_POS.y, 1700) then k.montre = true
		elseif now - (k.recu or now) > 20 then k.montre, k.fondu = true, now end
		if k.montre and k.accoste_t and now < k.accoste_t - 6 then
			sound.Play(MOD.sons.corne, NAV_POS + Vector(0, 0, 600), 75, 105, 0.8)
		end
	end

	if k.cacher and not k.disparu and not navireEnVue(NAV_POS.x, NAV_POS.y, 1700) then k.disparu = true end
	if k.fondu then alpha = min(alpha, Clamp((now - k.fondu) / 2.5, 0, 1)) end
	k.alpha = alpha
	if k.montre and not k.disparu then

		local clip = NAV_POS.y - 1700 < ROUTE.bord
		local avant
		if clip then
			avant = render.EnableClipping(true)
			render.PushCustomClipPlane(CLIP_N, ROUTE.bord)
		end
		dessinerNavire(k, now, alpha)
		if clip then
			render.PopCustomClipPlane()
			render.EnableClipping(avant)
		end
	end



	local kp = S.kParti
	if not k.quai_montre then
		if kp and kp ~= k and not kp.quai_cache then
		elseif S.vue or not pointEnVue(QUAI_C, 1400) or now - (k.recu or now) > 20 then k.quai_montre = true end
	elseif (parti or k == kp) and not k.quai_cache and not (S.vue and k == S.k) and not pointEnVue(QUAI_C, 1400) then
		k.quai_cache = true
	end
	if not k.quai_montre or k.quai_cache then return end
	local mc, z0, rot = modeleConteneur()

	local cible, zPal = chariot(k, now)
	local a = k.action
	for i, c in ipairs(k.conteneurs) do
		local enMain = c.lieu == 2
		if a and a.k == i and now < a.t1 then enMain = a.genre ~= 1 end
		if mc and not enMain and (c.lieu == 0 or (a and a.k == i and a.genre == 1)) then
			local pp = (a and a.k == i and a.genre == 1) and a.vers or CG.Parc(c.parc)
			dessinerConteneur(mc, z0, rot, pp, ZERO, c)
		end
	end


	local port = modele(LG.Modele(MOD.portique))
	PORT_POS:SetUnpacked(cible.x, P.portique.pos.y, 0)


	local enCabine = k.mode == CG.MODE_CABINE or (k.mode == CG.MODE_DEPART and k == S.k and S.vue ~= nil)
	local voile = enCabine and 0.35 or 1
	render.SetBlend(voile)
	if port and not enCabine then
		port:SetModelScale(ECH, 0)
		port:SetPos(PORT_POS)
		port:SetAngles(PORT_ANG)
		port:SetupBones()
		port:DrawModel()
	end


	CH_POS:SetUnpacked(cible.x - CABLES_X, cible.y - CABLES_Y, P.portique.chariot_z * ECH)
	CABLE_POS:SetUnpacked(cible.x, cible.y, CH_POS.z + CABLES_Z)
	local ch = modele(LG.Modele(MOD.portique_chariot))


	if ch then

		ch:SetPos(CH_POS)
		ch:SetAngles(PORT_ANG)
		if not enCabine then
			ch:SetModelScale(ECH, 0)
			ch:SetupBones()
			ch:DrawModel()
		end
	end
	render.SetBlend(1)

	local balance = 0
	if k.vent and k.tient and (not a or now >= a.t1) then
		local amp = C.Logistique.cargo.vent_amplitude * math.exp(-max(0, now - (k.vent_t0 or now)) / C.Logistique.cargo.vent_tau)
		balance = math.sin(now * 2.4) * amp * 40
	end
	PAL_POS:SetUnpacked(cible.x, cible.y + balance, zPal)
	local pal = modele(LG.Modele(MOD.palonnier))
	if pal then

		ANG:SetUnpacked(0, P.portique.lacet, 0)
		pal:SetPos(PAL_POS)
		pal:SetAngles(ANG)
		pal:SetupBones()
		pal:DrawModel()
	end

	local tenu = k.tient
	if a and now < a.t1 and a.genre ~= 1 then tenu = a.k end
	if a and a.genre == 1 and now < a.t1 then tenu = nil end
	if mc and tenu and k.conteneurs[tenu] then
		TMP:SetUnpacked(PAL_POS.x, PAL_POS.y, PAL_POS.z - H - 1)
		dessinerConteneur(mc, z0, rot, TMP, ZERO, k.conteneurs[tenu])
	end
	k.cableA = CABLE_POS
	k.cableB = PAL_POS
end



local PLAQUE = Angle()
local function faceAuJoueur(pos)
	local eye = EyePos()
	PLAQUE:SetUnpacked(0, math.deg(math.atan2(eye.y - pos.y, eye.x - pos.x)) + 90, 90)
	return PLAQUE
end



local PLAT = Angle(0, 180, 0)
local function etiquette(pos, texte, couleur, echelle, plat)
	cam.Start3D2D(pos, plat and PLAT or faceAuJoueur(pos), echelle or 0.1)
		surface.SetFont("KvnEnt.LogT2")
		local tw = surface.GetTextSize(texte)
		local w, h = tw + 120, 104
		draw.RoundedBox(28, -w / 2, -h / 2, w, h, ENCRE)
		draw.RoundedBox(14, -w / 2 + 22, -18, 36, 36, couleur)
		draw.SimpleText(texte, "KvnEnt.LogT2", -w / 2 + 76, 0, CREME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local SOL_ANG = Angle()
local function sol(x)
	if (x.largeur or 0) == 0 or (x.couleur or 0) == 0 then return end
	local c, b = SOL[x.couleur] or SOL[1], BORD[x.couleur] or JAUNE
	TMP:Set(x.pos)
	TMP.z = TMP.z + 0.8
	SOL_ANG:SetUnpacked(0, x.lacet, 0)
	local L, W = x.longueur, x.largeur
	cam.Start3D2D(TMP, SOL_ANG, 1)
		surface.SetDrawColor(c)
		surface.DrawRect(-L / 2, -W / 2, L, W)
		surface.SetDrawColor(b)
		surface.DrawRect(-L / 2, -W / 2, L, 6)
		surface.DrawRect(-L / 2, W / 2 - 6, L, 6)
		surface.DrawRect(-L / 2, -W / 2, 6, W)
		surface.DrawRect(L / 2 - 6, -W / 2, 6, W)
	cam.End3D2D()
end


local function bandesPile(x)
	local c = x.bande
	if not (c and x.bandes) then return end
	for _, b in ipairs(x.bandes) do
		cam.Start3D2D(b.pos, b.ang, 1)
			surface.SetDrawColor(c.r, c.g, c.b, 255)
			surface.DrawRect(-b.w / 2, -4, b.w, 8)
		cam.End3D2D()
	end
end

local TAB_ANG = Angle()
local chronoCache, chronoS = "", -1
local function dessinerTableau(x)
	local eye = EyePos()
	if eye:DistToSqr(x.pos) > 2600 * 2600 then return end

	local f = x.ang:Forward()
	if (eye.x - x.pos.x) * f.x + (eye.y - x.pos.y) * f.y < 0 then return end
	TAB_ANG:SetUnpacked(0, x.lacet + 90, 90)

	local m = E.Commandes and E.Commandes.cl and E.Commandes.cl.m
	local reste = m and m.chrono and m.chrono > 0 and floor(m.chrono - CurTime()) or nil
	if reste ~= chronoS then
		chronoS = reste
		chronoCache = reste and reste >= 0 and ("Départ " .. E.Commandes.Chrono(reste)) or ""
	end
	cam.Start3D2D(x.panneau, TAB_ANG, 0.06)
		local w, h = 1700, 760
		draw.RoundedBox(40, -w / 2, -h / 2, w, h, VERRE)
		draw.RoundedBox(40, -w / 2, -h / 2, w, 14, SARCELLE)
		draw.SimpleText(x.titre or "", "KvnEnt.LogT2", -w / 2 + 70, -h / 2 + 110, CREME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(x.ligne1 or "", "KvnEnt.LogT3", -w / 2 + 70, -h / 2 + 210, CREME66, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(chronoCache, "KvnEnt.LogT2", w / 2 - 70, -h / 2 + 110, JAUNE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		for i, c in ipairs(x.compteurs or {}) do
			local cy = -h / 2 + 300 + (i - 1) * 110
			draw.RoundedBox(20, -w / 2 + 70, cy, 64, 64, c.couleur)
			draw.SimpleText(c.texte, "KvnEnt.LogT3", -w / 2 + 170, cy + 32, CREME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(c.valeur, "KvnEnt.LogT2", w / 2 - 70, cy + 32, c.fait and SARCELLE or CREME, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

local POIDS = { "10 t", "20 t", "30 t" }
local VIDE = {}


local function cables(k)
	if not (k.cableA and k.quai_montre and not k.quai_cache) then return end
	render.SetMaterial(MAT_CABLE)
	for s = -1, 1, 2 do
		TMP:Set(k.cableA)
		TMP.x = TMP.x + s * 30
		TMP2:Set(k.cableB)
		TMP2.x = TMP2.x + s * 30
		TMP2.z = TMP2.z + ATTACHE
		render.DrawBeam(TMP, TMP2, 2.5, 0, 1, CABLE)
	end
end
local function etiquettesCargo(k, now)
	if k.depart_t and k.depart_t > 0 then return end

	local amarre = k.montre and not (k.accoste_t and now < k.accoste_t)
	local plat = k.mode == CG.MODE_CABINE and S.vue ~= nil
	local mc = true

	local vise, cleVise
	if k.mode == CG.MODE_CABINE and (not k.action or now >= k.action.t1) then
		local ply = LocalPlayer()
		if IsValid(ply) then
			local ea = ply:EyeAngles()
			vise, cleVise = CG.Viser(P.camera, CG.DirCabine(ea.p, ea.y), { parc = k.parc, pont = k.pont, baies = k.baies,
				tient = k.tient ~= nil })
		end
	end
	k.vise, k.cleVise = vise, cleVise

	for cle in pairs(amarre and k.prises or VIDE) do
		local b, r = string.match(cle, "^(%d+):(%d+)$")
		local pp = surPont(k, tonumber(b), tonumber(r), 1)
		TMP:Set(pp)
		TMP.z = TMP.z + 1.5
		if not k.pont[cle .. ":1"] then
			cam.Start3D2D(TMP, NAV_ANG, 1)
				surface.SetDrawColor(BLEU_SOL)
				surface.DrawRect(-P.conteneur.long / 2, -P.conteneur.large / 2, P.conteneur.long, P.conteneur.large)
				surface.SetDrawColor(BLEU)
				surface.DrawOutlinedRect(-P.conteneur.long / 2, -P.conteneur.large / 2, P.conteneur.long, P.conteneur.large, 4)
			cam.End3D2D()
		end
		if plat then

			if not k.pont[cle .. ":1"] then
				TMP.z = TMP.z + 0.5
				etiquette(TMP, "Prise", BLEU, 0.4, true)
			end
		else
			TMP.z = TMP.z + 6.5
			etiquette(TMP, "Prise", BLEU, 0.16)
		end
	end

	for i, c in ipairs(k.conteneurs) do
		local pos
		if c.lieu == 0 then pos = CG.Parc(c.parc) elseif c.lieu == 1 and c.b then pos = surPont(k, c.b, c.r, c.t) end
		if pos and mc then
			TMP:Set(pos)
			local survol = (vise == "parc" and c.lieu == 0 and cleVise == c.parc) or (vise == "pont" and c.lieu == 1 and cleVise == c.cle)
			local coul = survol and JAUNE or (c.frigo and BLEU or CREME66)
			if plat then
				TMP.z = TMP.z + H + 2
				etiquette(TMP, c.frigo and "Frigo" or POIDS[c.w] or "?", coul, survol and 0.62 or 0.5, true)
			else
				TMP.z = TMP.z + H + 26
				etiquette(TMP, c.frigo and "Frigo" or POIDS[c.w] or "?", coul, survol and 0.22 or 0.16)
			end
		end
	end
end

local function fantome(k, now)
	if k.mode ~= CG.MODE_CABINE or not k.tient or k.vise ~= "place" then return end
	if k.accoste_t and now < k.accoste_t then return end
	local c = k.conteneurs[k.tient]
	local ok = CG.Permis({ pont = k.pont }, k.cleVise, c.w, c.frigo, k.prises)
	local b, r, t = string.match(k.cleVise, "^(%d+):(%d+):(%d+)$")
	local mc, z0, rot = modeleConteneur()
	if not mc then return end
	local pos = surPont(k, tonumber(b), tonumber(r), tonumber(t))
	dessinerConteneur(mc, z0, rot, pos, NAV_ANG, c, 0.42, ok and COUL[LG.COULEUR.vert] or COUL[LG.COULEUR.rouge])
end




local function cargoCiel(k)
	if not (k and k.montre and not k.disparu and (k.alpha or 1) > 0) then return end
	if NAV_POS.y - 1700 >= ROUTE.bord then return end
	CIEL = true
	dessinerNavire(k, CurTime(), k.alpha or 1)
	CIEL = false
end

local function opaque(_, ciel)
	if ciel then

		local now = CurTime()
		local kp, k = S.kParti, S.k
		if kp and kp.depart_t and kp.depart_t > 0 then poseNavire(kp, now) cargoCiel(kp) end
		if k and k.depart_t and k.depart_t > 0 then poseNavire(k, now) cargoCiel(k) end
		return
	end
	local now = CurTime()
	matieres()
	appliquerTeintes()
	local d = S.d
	if d and d.fin and now > d.fin then S.d = nil d = nil end

	if d and E.DecorHorsInstance and E.DecorHorsInstance("logistique") then d = nil end
	if d then
		for _, x in ipairs(d.items) do
			if x.genre == G.VEHICULE then dessinerVehicule(x, now)
			elseif x.genre == G.PILE then dessinerPile(x)
			elseif x.genre == G.TABLEAU then dessinerPieds(x)
			elseif x.genre == G.TRANSPALETTE then dessinerTranspalette(x) end
		end
	end
	if S.cariste and not (E.DecorHorsInstance and E.DecorHorsInstance("logistique")) then dessinerCariste(now) end
	if S.livrees then dessinerLivrees(now) end

	local kp = S.kParti

	if kp and ((kp.disparu and (kp.quai_cache or not kp.quai_montre)) or not (kp.fin and now < kp.fin + 60)) then S.kParti = nil kp = nil end
	if kp then dessinerCargo(kp, now) end
	local k = S.k
	if k and k.fin and (now > k.fin + 60 or (k.disparu and (k.quai_cache or not k.quai_montre))) then S.k = nil k = nil end
	if k then
		dessinerCargo(k, now)
		if k.nuit then
			local dl = DynamicLight(LocalPlayer():EntIndex() + 4096)
			if dl then
				dl.pos = P.escalier + Vector(0, -300, 600)
				dl.r, dl.g, dl.b, dl.brightness, dl.Decay, dl.Size, dl.DieTime = 255, 236, 200, 3, 1000, 2400, now + 1
			end
		end
	end
	if not (S.d or S.k or S.kParti or S.cariste or S.livrees) then timer.Simple(0, function() Rafraichir() end) end
end

local function translucide(_, ciel)
	if ciel then return end
	local now = CurTime()
	local d = S.d
	if d and E.DecorHorsInstance and E.DecorHorsInstance("logistique") then d = nil end
	if d then
		matieres()
		local eye = EyePos()
		for _, x in ipairs(d.items) do
			if x.genre == G.PILE then


				bandesPile(x)
				local dist = eye:Distance(x.haut)
				local al = Clamp((710 - dist) / 240, 0, 1)
				if al > 0 then
					surface.SetAlphaMultiplier(al)
					etiquette(x.hautVu or x.haut, x.texte, LG.COULEURS[x.couleur] and LG.COULEURS[x.couleur].c or CREME)
					surface.SetAlphaMultiplier(1)
				end
			elseif x.genre == G.TABLEAU then dessinerTableau(x)
			elseif x.genre == G.MARQUAGE or x.genre == G.ZONE then sol(x)
			elseif x.genre == G.VEHICULE and x.etat == VEH.ARRIVE then

				render.SetMaterial(MAT_LUEUR)
				local l = x.ligne
				local n = x.nezVu
				for s = -1, 1, 2 do
					local b = -l.arriere + 4
					local c = s * (l.largeur * 0.5 + 4)
					TMP:SetUnpacked(x.vu.x + n.x * b + n.y * c, x.vu.y + n.y * b - n.x * c, x.vu.z + 30)
					render.DrawSprite(TMP, 22, 22, ROUGE_FEU)
				end
			end
		end
	end

	local kp = S.kParti
	if kp then matieres() cables(kp) end
	if kp and not kp.disparu then poseNavire(kp, now) sillage(kp) end
	local k = S.k

	if k then poseNavire(k, now) if not k.disparu then sillage(k) end end
	if k then
		matieres()
		etiquettesCargo(k, now)
		fantome(k, now)
		cables(k)
	end
end



local VUE = { origin = Vector(), angles = Angle(), fov = 90, drawviewer = false }
local FIXE = Angle(P.vue.tangage, P.vue.cap, 0)
local function calcView(ply, origine, angles, fov)
	local v = S.vue
	if not v then return end
	local p = lisse(Clamp((RealTime() - v.t0) / 0.6, 0, 1))
	VUE.origin:SetUnpacked(Lerp(p, v.de.x, P.camera.x), Lerp(p, v.de.y, P.camera.y), Lerp(p, v.de.z, P.camera.z))
	if p < 1 then VUE.angles = LerpAngle(p, v.angDe or angles, FIXE) else VUE.angles:Set(FIXE) end
	VUE.fov = P.vue.fov
	return VUE
end


local function sansReticule(nom) if S.vue and nom == "CHudCrosshair" then return false end end

local function sansArme() if S.vue then return true end end


local function bornerVue(cmd)
	if not S.vue then return end
	local a = cmd:GetViewAngles()
	local p, y = LG.BornerVue(a.p, a.y)
	if p ~= a.p or math.abs(math.NormalizeAngle(y - a.y)) > 0.01 then
		a.p, a.y = p, y
		cmd:SetViewAngles(a)
	end
end




local AIDE = "Clic gauche : attraper ou poser · Clic droit : reposer · E : sortir"
local giteCache, giteDixiemes = "", -1
local accosteS, accosteCache = -1, ""
local function aideCabine()
	if not (S.vue and S.k and S.k.mode == CG.MODE_CABINE) then return end
	if E.Commandes and E.Commandes.PleinEcran and E.Commandes.PleinEcran() then return end
	local W, Hh = ScrW(), ScrH()
	local k = min(W / 1920, Hh / 1080)
	surface.SetFont("KvnEnt.LogHUDp")
	local tw = surface.GetTextSize(AIDE)
	local w, h = tw + 32 * k, 34 * k
	local x, y = (W - w) / 2, Hh - 214 * k
	draw.RoundedBox(floor(10 * k), x, y, w, h, VERRE)
	draw.SimpleText(AIDE, "KvnEnt.LogHUDp", W / 2, y + h / 2, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local reste = S.k.accoste_t and S.k.accoste_t - CurTime() or 0
	if reste > 0 then
		local sec = math.ceil(reste)
		if sec ~= accosteS then
			accosteS = sec
			accosteCache = "Le cargo accoste · " .. sec .. " s"
		end
		local nw, nh = 300 * k, 40 * k
		local nx, ny = (W - nw) / 2, y - 12 * k - nh
		draw.RoundedBox(floor(10 * k), nx, ny, nw, nh, VERRE)
		draw.SimpleText(accosteCache, "KvnEnt.LogHUDp", W / 2, ny + nh / 2, BLEU, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Curseur(W, Hh, k)
		return
	end

	local g = S.k.gite or 0
	local ga = math.abs(g)
	local d10 = floor(ga * 10 + 0.5)
	if d10 ~= giteDixiemes then
		giteDixiemes = d10
		giteCache = "Gîte " .. string.gsub(string.format("%.1f", d10 / 10), "%.", ",") .. "°"
	end
	local coul = ga < 1 and SARCELLE or (ga < 2 and JAUNE or (ga < 3 and ORANGE or CORAIL))
	local nw, nh = 300 * k, 40 * k
	local nx, ny = (W - nw) / 2, y - 12 * k - nh
	draw.RoundedBox(floor(10 * k), nx, ny, nw, nh, VERRE)
	local tx, tw2, th = nx + 16 * k, 170 * k, 14 * k
	local ty = ny + (nh - th) / 2
	draw.RoundedBox(floor(7 * k), tx, ty, tw2, th, ENCRE)
	surface.SetDrawColor(CREME66)
	surface.DrawRect(tx + tw2 / 2 - 1, ty - 4 * k, 2, th + 8 * k)
	local r = 6 * k
	local bx = tx + tw2 / 2 + Clamp(-g / 4, -1, 1) * (tw2 / 2 - r - 2 * k)
	draw.RoundedBox(floor(r), bx - r, ty + th / 2 - r, 2 * r, 2 * r, coul)
	draw.SimpleText(giteCache, "KvnEnt.LogHUDp", nx + nw - 16 * k, ny + nh / 2, coul, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	S.Curseur(W, Hh, k)
end



function S.Curseur(W, Hh, k)
	local ply = LocalPlayer()
	if not IsValid(ply) or RealTime() - S.vue.t0 < 0.6 then return end
	local ea = ply:EyeAngles()
	local V = P.vue
	local B = CG.BaseVue()
	local du = math.rad(Clamp(math.NormalizeAngle(ea.y - V.cap), -V.du, V.du))
	local dv = math.rad(Clamp(math.NormalizeAngle(ea.p), -V.dv, V.dv))
	local cx = W / 2 - math.tan(du) / (B.tanV * W / Hh) * W / 2
	local cy = Hh / 2 + math.tan(dv) / B.tanV * Hh / 2
	local cc = S.k.vise and JAUNE or CREME
	local l, e, o = 12 * k, max(2, floor(2 * k)), 5 * k
	surface.SetDrawColor(ENCRE)
	surface.DrawRect(cx - l - o - 1, cy - e / 2 - 1, l + 2, e + 2)
	surface.DrawRect(cx + o - 1, cy - e / 2 - 1, l + 2, e + 2)
	surface.DrawRect(cx - e / 2 - 1, cy - l - o - 1, e + 2, l + 2)
	surface.DrawRect(cx - e / 2 - 1, cy + o - 1, e + 2, l + 2)
	surface.SetDrawColor(cc)
	surface.DrawRect(cx - l - o, cy - e / 2, l, e)
	surface.DrawRect(cx + o, cy - e / 2, l, e)
	surface.DrawRect(cx - e / 2, cy - l - o, e, l)
	surface.DrawRect(cx - e / 2, cy + o, e, l)
end


local TXT_G, TXT_P = "Camion de livraison repéré", "Camion de livraison à protéger"
local function alertes()
	local now = CurTime()
	if S.alerte and now > S.alerte.fin then S.alerte = nil end
	if S.braque and now > S.braque.fin + 1 then S.braque = nil end
	if not (S.alerte or S.braque) then
		timer.Simple(0, function() Rafraichir() end)
		return
	end
	if E.Commandes and E.Commandes.PleinEcran and E.Commandes.PleinEcran() then return end
	local W, Hh = ScrW(), ScrH()
	local k = min(W / 1920, Hh / 1080)


	local function marqueur(pos, texte, c)
		local sc = pos:ToScreen()
		if not sc.visible then return end
		surface.SetFont("KvnEnt.LogHUD")
		local tw = surface.GetTextSize(texte)
		local w, h = tw + 32 * k, 36 * k
		local x0, x1 = max(0.30 * W, 380 * k), W - 340 * k - w
		local x = Clamp(sc.x - w / 2, x0, max(x0, x1))
		local y = Clamp(sc.y - h / 2, 176 * k, Hh - 262 * k - h)
		draw.RoundedBox(floor(10 * k), x, y, w, h, VERRE)
		draw.RoundedBox(floor(4 * k), x, y, 6 * k, h, c)
		draw.SimpleText(texte, "KvnEnt.LogHUD", x + w / 2 + 3 * k, y + h / 2, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if S.alerte and not S.braque then marqueur(S.alerte.pos, S.alerte.genre == 1 and TXT_G or TXT_P, S.alerte.genre == 1 and CORAIL or BLEU) end
	if S.braque then
		local p = Clamp((now - S.braque.debut) / max(0.1, S.braque.fin - S.braque.debut), 0, 1)
		local w, h = 320 * k, 14 * k
		local x, y = (W - w) / 2, Hh / 2 + 60 * k
		draw.RoundedBox(floor(7 * k), x, y, w, h, VERRE)
		draw.RoundedBox(floor(7 * k), x, y, w * p, h, JAUNE)
		draw.SimpleText("Forcer le hayon", "KvnEnt.LogHUD", W / 2, y - 18 * k, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end


Rafraichir = function()
	local monde = S.d ~= nil or S.k ~= nil or S.kParti ~= nil or S.cariste ~= nil or S.livrees ~= nil
	if monde then
		creerPolices()
		hook.Add("PostDrawOpaqueRenderables", "KvnEnt_Log", opaque)
		hook.Add("PostDrawTranslucentRenderables", "KvnEnt_Log", translucide)
	else
		hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_Log")
		hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_Log")
		viderModeles()
		S.teintes = {}
	end
	if S.vue then
		hook.Add("CalcView", "KvnEnt_LogCabine", calcView)
		hook.Add("PreDrawViewModel", "KvnEnt_LogCabine", sansArme)
		hook.Add("HUDPaint", "KvnEnt_LogCabine", aideCabine)
		hook.Add("CreateMove", "KvnEnt_LogCabine", bornerVue)
		hook.Add("HUDShouldDraw", "KvnEnt_LogCabine", sansReticule)
	else
		hook.Remove("HUDShouldDraw", "KvnEnt_LogCabine")
		hook.Remove("CalcView", "KvnEnt_LogCabine")
		hook.Remove("PreDrawViewModel", "KvnEnt_LogCabine")
		hook.Remove("HUDPaint", "KvnEnt_LogCabine")
		hook.Remove("CreateMove", "KvnEnt_LogCabine")
	end
	if S.alerte or S.braque then
		creerPolices()
		hook.Add("HUDPaint", "KvnEnt_LogAlerte", alertes)
	else
		hook.Remove("HUDPaint", "KvnEnt_LogAlerte")
	end
end
S.Rafraichir = function() Rafraichir() end






local SOL = C.Logistique.entrepot_sol
local solMaillages
local LAMPE_ID, LAMPE_BAS = 0x4B4C00, Vector(0, 0, 80)
local function construireSol()
	local z = SOL.z
	local lignes = Mesh()
	local n = 0
	mesh.Begin(lignes, MATERIAL_QUADS, #SOL.lignes)
	for _, l in ipairs(SOL.lignes) do
		local x0, y0, x1, y1, w, c = l[1], l[2], l[3], l[4], l[5] / 2, l[6]
		local dx, dy = x1 - x0, y1 - y0
		local len = math.sqrt(dx * dx + dy * dy)
		local nx, ny = -dy / len * w, dx / len * w


		for _, p in ipairs({ { x0 + nx, y0 + ny }, { x1 + nx, y1 + ny }, { x1 - nx, y1 - ny }, { x0 - nx, y0 - ny } }) do
			mesh.Position(Vector(p[1], p[2], z))
			mesh.Normal(Vector(0, 0, 1))
			mesh.Color(c.r, c.g, c.b, 255)
			mesh.TexCoord(0, 0, 0)
			mesh.AdvanceVertex()
		end
		n = n + 1
	end
	mesh.End()
	local hach = Mesh()
	mesh.Begin(hach, MATERIAL_QUADS, #SOL.hachures)
	for _, h in ipairs(SOL.hachures) do

		local function v(x, y)
			mesh.Position(Vector(x, y, z))
			mesh.Normal(Vector(0, 0, 1))
			mesh.Color(255, 255, 255, 255)
			mesh.TexCoord(0, (x + y) / 64, (x - y) / 64)
			mesh.AdvanceVertex()
		end
		v(h[1], h[4]) v(h[3], h[4]) v(h[3], h[2]) v(h[1], h[2])
	end
	mesh.End()
	solMaillages = {
		lignes = lignes,
		hach = hach,
		mat = CreateMaterial("kvn_log_sol_peint", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$nocull"] = 1 }),
		mat_hach = CreateMaterial("kvn_log_sol_hach", "UnlitGeneric", { ["$basetexture"] = "phoenix_storms/stripes", ["$vertexcolor"] = 1, ["$nocull"] = 1 }),
	}
end
local function dessinerSol(profondeur, ciel)
	if profondeur or ciel then return end
	if not solMaillages then construireSol() end

	render.SetColorModulation(0.78, 0.78, 0.78)
	render.SetMaterial(solMaillages.mat)
	solMaillages.lignes:Draw()
	render.SetMaterial(solMaillages.mat_hach)
	solMaillages.hach:Draw()
	render.SetColorModulation(1, 1, 1)

	local m = solMaillages.lampe
	if m == nil and E.ModeleValide(SOL.lampe) then
		m = ClientsideModel(SOL.lampe, RENDERGROUP_OPAQUE)
		if IsValid(m) then m:SetNoDraw(true) end
		solMaillages.lampe = m or false
	end
	if m then
		for _, p in ipairs(SOL.lampes) do
			m:SetPos(p)
			m:SetupBones()
			m:DrawModel()
		end
	end


	local Inst = E.Instances
	if Inst and Inst.ModuleInterieurs and Inst.ModuleInterieurs() then return end
	local now = CurTime()
	for i, p in ipairs(SOL.lampes) do
		local l = DynamicLight(LAMPE_ID + i)
		if l then
			l.pos = p - LAMPE_BAS
			l.r, l.g, l.b = 255, 236, 205
			l.brightness = 0.7
			l.decay = 0
			l.size = 560
			l.dietime = now + 0.2
		end
	end
end
local function dansEntrepot()
	local IC = E.InstanceClient
	return IC ~= nil and IC.dans == true and IC.type == "logistique"
end
S.DansEntrepot = dansEntrepot
function S.SolTick()
	if dansEntrepot() then hook.Add("PostDrawOpaqueRenderables", "KvnEnt_LogSol", dessinerSol)
	else hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_LogSol") end
end
timer.Create("KvnEnt_LogSol", 1, 0, S.SolTick)

net.Receive(LG.NET, function()
	local op = net.ReadUInt(4)
	local f = LECTEURS[op]
	if f then f() end
	Rafraichir()
end)

