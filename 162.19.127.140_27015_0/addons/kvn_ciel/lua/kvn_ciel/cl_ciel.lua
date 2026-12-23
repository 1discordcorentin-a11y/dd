-- oink.industries
-- lua source: addons/kvn_ciel/lua/kvn_ciel/cl_ciel.lua















local K = KvnCiel
local C = K.Config
local L = K.Logique

local cvEffets = CreateClientConVar("kvn_ciel_effets", "1", true, false,
	"KAVEN : teinte du soir sur l'image (1 oui, 0 non). Le ciel et le brouillard changent quand même.", 0, 1)


if string.lower(game.GetMap() or "") ~= C.Carte then return end

local floor = math.floor

local DECOUPAGE = L.Decouper(C.Etapes)
local BROUILLARD = L.PreparerBrouillard(C.Brouillard, C.Couleurs, "brouillard")
local CIEL3D = L.PreparerBrouillard(C.Ciel3D, C.Couleurs, "horizon")
local TEINTES = L.PreparerTeintes(C.Teinte, C.Couleurs)
local D = C.Dehors
local SAUT2 = D.saut * D.saut
local SEUIL = 0.5 / 255
local PLEIN = 254.5 / 255





local COINS = {}
do
	local R = C.Rayon
	for i, face in ipairs(C.Faces) do
		local function coin(u, v)
			local x, y, z = L.Direction(face, u, v)
			return Vector(x * R, y * R, z * R)
		end
		COINS[i] = { coin(0, 0), coin(1, 0), coin(1, 1), coin(0, 1) }
	end
end

local MATS = { jour = {}, doree = {}, soir = {} }
local matieresOk = { jour = false, doree = false, soir = false }
local function chargerMatieres()
	for ciel, t in pairs(MATS) do
		local ok = true
		for i, face in ipairs(C.Faces) do
			local m = Material(C.Matieres .. ciel .. "_" .. face)
			t[i] = m
			if not m or m:IsError() then ok = false end
		end
		matieresOk[ciel] = ok
	end
end



local etat = { pret = false, raison = "en attente", mode = nil }
K.Etat = etat

local cvActif = GetConVar("kvn_ciel_actif")
local cvCiel = GetConVar("sv_skyname")
local signale = false
local function verifierEtat()
	local raison, mode
	if not (cvActif and cvActif:GetBool()) then
		raison = "coupé par le serveur (kvn_ciel_actif 0)"
	else
		local ciel = string.lower(cvCiel and cvCiel:GetString() or "")
		mode = C.CielsNatifs[ciel]
		local atmos = GetConVar("atmos_enabled")
		if not mode then
			raison = "le ciel de la carte n'est pas le ciel du jour (Halloween, event) : on s'efface"
		elseif atmos and atmos:GetInt() > 0 then
			raison = "event Atmos en cours : on s'efface"
		elseif not (matieresOk.doree and matieresOk.soir and (mode ~= "fond" or matieresOk.jour)) then
			raison = "faces du ciel absentes (materials/kaven/ciel/) : ciel de la carte"
			if not signale then
				signale = true
				MsgN("[KAVEN] Ciel : faces kaven/ciel/* introuvables, le ciel reste celui de la carte.")
			end
		end
	end
	etat.pret, etat.raison, etat.mode = raison == nil, raison or "actif", mode
end

local function purge()
	local P = KvnPurge
	return P ~= nil and isfunction(P.Actif) and P.Actif() == true
end



local enMarche = false
local cielDessine = false
local aFond, aDoree, aSoir = 0, 0, 0
local brouillard = false
local BM = { debut = 0, fin = 1, densite = 0, r = 255, g = 255, b = 255 }
local BC = { debut = 0, fin = 1, densite = 0, r = 255, g = 255, b = 255 }
local TE = { gr = 1, gg = 1, gb = 1, lr = 0, lg = 0, lb = 0 }
local phase, wj, wd, ws = 0, 1, 0, 0
local dehors, cibleDehors = 0, 0
local mesureFaite, sousVille = false, false
local teinteEnvoyee = false
local erreurDessin = false

local function ambiance(...)
	local G = KvnGraphismes
	if G and isfunction(G.Ambiance) then G.Ambiance("ciel", ...) return true end
	return false
end

local function eteindre()
	enMarche, cielDessine, brouillard, mesureFaite = false, false, false, false
	if teinteEnvoyee then
		teinteEnvoyee = false
		ambiance()
	end
end



local VERTICAL = Vector(0, 0, 1)
local DIRS_HAUT, DIRS_COTE = {}, {}
do
	local function dir(azimut, hauteur)
		local a, h = math.rad(azimut), math.rad(hauteur)
		return Vector(math.cos(a) * math.cos(h), math.sin(a) * math.cos(h), math.sin(h))
	end
	for i = 0, 3 do DIRS_HAUT[#DIRS_HAUT + 1] = dir(45 + 90 * i, D.inclinaison) end
	for i = 0, 5 do DIRS_COTE[#DIRS_COTE + 1] = dir(60 * i, 8) end
end

local TR_DEBUT, TR_FIN, POINT, dernierOeil = Vector(), Vector(), Vector(), Vector()


local function seulementLeMonde(e) return not IsValid(e) end
local TR_RES = {}
local TRACE = { start = TR_DEBUT, endpos = TR_FIN, mask = MASK_SOLID_BRUSHONLY, filter = seulementLeMonde, output = TR_RES }



local function rayon(depuis, dir, longueur)
	TR_DEBUT:Set(depuis)
	TR_FIN:Set(dir)
	TR_FIN:Mul(longueur)
	TR_FIN:Add(depuis)
	TR_RES.Fraction = nil
	local r = util.TraceLine(TRACE) or TR_RES
	if r.Fraction == nil then return nil end
	return r
end



local function mesurerDehors()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local oeil = lp:EyePos()
	sousVille = oeil.z < D.sousLaVille
	local cible = 0
	if not sousVille and util.IsSkyboxVisibleFromPoint(oeil) then
		local tr = rayon(oeil, VERTICAL, D.hauteur)
		if not tr then return end
		local v, n = tr.HitSky and 2 or 0, 2
		for i = 1, #DIRS_HAUT do
			tr = rayon(oeil, DIRS_HAUT[i], D.hauteur)
			if tr and tr.HitSky then v = v + 1 end
			n = n + 1
		end
		v = v / n
		local l = 0
		if v < 1 then
			for i = 1, #DIRS_COTE do
				tr = rayon(oeil, DIRS_COTE[i], D.lateral)
				local parcouru = tr and (tr.Fraction or 0) * D.lateral or 0
				if parcouru >= D.sortie then
					POINT:Set(DIRS_COTE[i])
					POINT:Mul(parcouru - 12)
					POINT:Add(oeil)
					local tv = rayon(POINT, VERTICAL, D.hauteur)
					if tv and tv.HitSky then l = l + 1 end
				end
			end
			l = l / #DIRS_COTE
		end
		cible = L.DehorsBrut(v, l, D.gainLateral)
	end

	if not mesureFaite or oeil:DistToSqr(dernierOeil) > SAUT2 then dehors = cible end
	mesureFaite = true
	dernierOeil:Set(oeil)
	cibleDehors = cible
end



local function image()
	if not etat.pret or purge() then
		if enMarche or teinteEnvoyee then eteindre() end
		return
	end
	local origine = GetGlobal2Float("kvn_ciel_origine", -1)
	local periode = GetGlobal2Float("kvn_ciel_periode", 0)
	if origine < 0 or periode <= 0 then
		if enMarche or teinteEnvoyee then eteindre() end
		return
	end
	if not enMarche then
		enMarche = true
		mesurerDehors()
	end

	phase = L.Phase(CurTime(), origine, periode)
	wj, wd, ws = L.Poids(phase, DECOUPAGE)

	local pj, pd, ps = wj, wd, ws
	if sousVille then pj, pd, ps = 1, 0, 0 end


	aDoree, aSoir = L.Alphas(pj, pd, ps)
	aFond = etat.mode == "fond" and 1 or 0
	if aSoir >= PLEIN then
		aDoree, aFond = 0, 0
	elseif aDoree >= PLEIN then
		aFond = 0
	end
	cielDessine = not sousVille and not erreurDessin and (aFond > 0 or aDoree > SEUIL or aSoir > SEUIL)


	brouillard = not sousVille
	if brouillard then
		L.Brouillard(pj, pd, ps, BROUILLARD, BM)
		L.Brouillard(pj, pd, ps, CIEL3D, BC)
	end


	dehors = L.Lisser(dehors, cibleDehors, RealFrameTime(), D.lissage)
	if cvEffets:GetBool() then
		L.Teinte(pj, pd, ps, dehors, TEINTES, TE)
		teinteEnvoyee = ambiance(TE.gr, TE.gg, TE.gb, TE.lr, TE.lg, TE.lb)
	elseif teinteEnvoyee then
		teinteEnvoyee = false
		ambiance()
	end
end
hook.Add("Think", "kvn_ciel", image)



local derniereVue, vueConnue = Vector(), false
hook.Add("RenderScene", "kvn_ciel", function(origine)
	if not enMarche or not origine then
		vueConnue = false
		return
	end
	if vueConnue and origine:DistToSqr(derniereVue) > SAUT2 then
		mesurerDehors()
		dehors = cibleDehors
		image()
	end
	derniereVue:Set(origine)
	vueConnue = true
end)

timer.Create("kvn_ciel_dehors", D.intervalle, 0, function()
	if enMarche then mesurerDehors() end
end)



local MATRICE = Matrix()
local BLANC = Color(255, 255, 255, 255)

local function dessinerCouche(mats, alpha)
	BLANC.a = alpha
	for i = 1, #COINS do
		local c = COINS[i]
		render.SetMaterial(mats[i])
		render.DrawQuad(c[1], c[2], c[3], c[4], BLANC)
	end
end

local function dessinerCiel()
	if aFond > 0 then dessinerCouche(MATS.jour, 255) end
	if aDoree > SEUIL then dessinerCouche(MATS.doree, floor(aDoree * 255 + 0.5)) end
	if aSoir > SEUIL then dessinerCouche(MATS.soir, floor(aSoir * 255 + 0.5)) end
end

hook.Add("PostDraw2DSkyBox", "kvn_ciel", function()
	if not cielDessine then return end
	MATRICE:SetTranslation(EyePos())
	cam.PushModelMatrix(MATRICE)
	render.OverrideDepthEnable(true, false)
	local ok, err = pcall(dessinerCiel)
	render.OverrideDepthEnable(false)
	cam.PopModelMatrix()
	if not ok then

		erreurDessin, cielDessine = true, false
		ErrorNoHalt("[KAVEN] Ciel : dessin coupé (" .. tostring(err) .. ")\n")
	end
end)



hook.Add("SetupWorldFog", "kvn_ciel", function()
	if not brouillard then return end
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(BM.debut)
	render.FogEnd(BM.fin)
	render.FogMaxDensity(BM.densite)
	render.FogColor(BM.r, BM.g, BM.b)
	return true
end)

hook.Add("SetupSkyboxFog", "kvn_ciel", function(echelle)
	if not brouillard then return end

	if not L.Nombre(echelle) or echelle <= 0 then echelle = 1 / 16 end
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(BC.debut * echelle)
	render.FogEnd(BC.fin * echelle)
	render.FogMaxDensity(BC.densite)
	render.FogColor(BC.r, BC.g, BC.b)
	return true
end)



chargerMatieres()
verifierEtat()
timer.Create("kvn_ciel_etat", 1, 0, verifierEtat)
hook.Add("InitPostEntity", "kvn_ciel", function()
	if not (matieresOk.doree and matieresOk.soir and matieresOk.jour) then chargerMatieres() end
	verifierEtat()
end)


concommand.Add("kvn_ciel_ici", function()
	local i = L.Etape(phase, DECOUPAGE)
	MsgN(string.format("[KAVEN] Ciel chez toi : %s ; phase %.4f (%s) ; poids jour %.2f, doré %.2f, soir %.2f ; " ..
		"couches fond %.2f, doré %.2f, soir %.2f ; dehors %.2f (mesure %.2f)%s ; teinte %s (gain %.3f %.3f %.3f)",
		etat.raison, phase, DECOUPAGE[i].titre, wj, wd, ws, aFond, aDoree, aSoir, dehors, cibleDehors,
		sousVille and ", sous la ville" or "", (cvEffets:GetBool() and teinteEnvoyee) and "oui" or "non",
		TE.gr, TE.gg, TE.gb))
end)

