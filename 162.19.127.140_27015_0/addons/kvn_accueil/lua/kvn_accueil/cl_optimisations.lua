-- oink.industries
-- lua source: addons/kvn_accueil/lua/kvn_accueil/cl_optimisations.lua












KvnAccueil = KvnAccueil or {}
local O = {}
KvnAccueil.Opti = O







local DOSSIER = "kvn_accueil"
local FICHIER_OFF = DOSSIER .. "/perf_off.txt"








function O.MulticoeurDuMode()
	local K = KAVEN_CORRECTIFS
	if not (K and isfunction(K.MulticoeurPermis)) then return false end
	return K.MulticoeurPermis() == true
end

function O.Desactive()
	return file.Exists(FICHIER_OFF, "DATA")
end


local function reglages(etape)
	if O.Desactive() then return end
	local K = KAVEN_CORRECTIFS
	if K and isfunction(K.ReglagesAccueil) then K.ReglagesAccueil(etape) end
end

function O.Couper()
	file.CreateDir(DOSSIER)
	file.Write(FICHIER_OFF, os.date("%d/%m/%Y %H:%M"))
	O.CouperLua()
end

function O.Remettre()
	file.Delete(FICHIER_OFF)
end





local retires = {}
local function retirer(ev, nom)
	local t = hook.GetTable()[ev]
	local f = t and t[nom]
	if not f then return false end
	retires[#retires + 1] = { ev, nom, f }
	hook.Remove(ev, nom)
	return true
end
local tickWidgets
local function couperWidgets()
	if widgets and not tickWidgets then tickWidgets = widgets.PlayerTick widgets.PlayerTick = function() end end
	retirer("PlayerTick", "TickWidgets")
	retirer("PostDrawEffects", "RenderWidgets")
end
local function remettreHooks()
	for _, r in ipairs(retires) do hook.Add(r[1], r[2], r[3]) end
	retires = {}
	if widgets and tickWidgets then widgets.PlayerTick = tickWidgets tickWidgets = nil end
end


local POST_EFFETS = {
	{ "RenderScreenspaceEffects", "RenderBloom" }, { "RenderScreenspaceEffects", "RenderToyTown" },
	{ "RenderScreenspaceEffects", "RenderSobel" }, { "RenderScreenspaceEffects", "RenderSharpen" },
	{ "RenderScreenspaceEffects", "RenderColorModify" }, { "RenderScreenspaceEffects", "RenderMaterialOverlay" },
	{ "RenderScreenspaceEffects", "RenderMotionBlur" }, { "RenderScreenspaceEffects", "RenderSunbeams" },
	{ "RenderScreenspaceEffects", "RenderTexturize" }, { "RenderScreenspaceEffects", "RenderStereoscopy" },
	{ "RenderScene", "RenderSuperDoF" }, { "RenderScene", "RenderStereoscopy" },
	{ "PostRender", "RenderFrameBlend" }, { "PreRender", "PreRenderFrameBlend" },
	{ "NeedsDepthPass", "NeedsDepthPass_Bokeh" }, { "RenderScreenspaceEffects", "RenderBokeh" },
}
local function couperPostEffets()
	local n = 0
	for _, h in ipairs(POST_EFFETS) do
		if retirer(h[1], h[2]) then n = n + 1 end
	end
	return n
end






local EXCLUS = {
	gmod_hands = true, predicted_viewmodel = true, env_skypaint = true, gmod_sky_editor = true,
}
O.Lointaines = 0
local installees = {}
local enveloppe, origine = {}, {}
local function appliquerExistantes(correspondance)
	for _, ent in ipairs(ents.GetAll()) do
		local et = ent.IsScripted and ent:IsScripted() and ent:GetTable()
		if et then
			for _, cle in ipairs({ "Draw", "DrawTranslucent" }) do
				local f = rawget(et, cle)
				if f and correspondance[f] then et[cle] = correspondance[f] end
			end
		end
	end
end
local function envelopper(t, cle, classe)
	local orig = rawget(t, cle)
	if not isfunction(orig) or installees[classe .. "|" .. cle] then return false end
	installees[classe .. "|" .. cle] = { t = t, cle = cle, orig = orig }
	local w
	w = function(self, drapeaux)
		local limite = self.kvnLimite
		if not limite then
			limite = 3500 + self:BoundingRadius() * 30
			limite = limite * limite
			self.kvnLimite = limite
		end
		if EyePos():DistToSqr(self:GetPos()) > limite then return end
		return orig(self, drapeaux)
	end
	t[cle] = w
	enveloppe[orig] = w
	origine[w] = orig
	return true
end
local function installerLointaines()
	local n = 0
	for classe, s in pairs(scripted_ents.GetList()) do
		local t = s.t
		if t and not EXCLUS[classe] and not (t.Type == "vehicle") and not (t.Base == "base_nextbot" and t.Kvn) then
			local a = envelopper(t, "Draw", classe)
			local b = envelopper(t, "DrawTranslucent", classe)
			if a or b then n = n + 1 end
		end
	end
	appliquerExistantes(enveloppe)
	O.Lointaines = n
	return n
end
local function retirerLointaines()
	for _, e in pairs(installees) do e.t[e.cle] = e.orig end
	appliquerExistantes(origine)
	installees, enveloppe, origine = {}, {}, {}
end



local nes = setmetatable({}, { __mode = "k" })
hook.Add("OnEntityCreated", "kvn_accueil_ragdolls", function(e)
	local c = IsValid(e) and e:GetClass()
	if c == "class C_ClientRagdoll" or c == "class C_PhysPropClientside" then nes[e] = CurTime() end
end)
local function nettoyer()
	if O.Desactive() then return end
	local corps = {}
	for _, p in ipairs(player.GetAll()) do
		local r = p:GetRagdollEntity()
		if IsValid(r) then corps[r] = true end
	end
	local maintenant = CurTime()
	for e, t in pairs(nes) do
		if IsValid(e) and not corps[e] and maintenant - t > 90 and not IsValid(e:GetParent()) then
			e:SetNoDraw(true)
			nes[e] = nil
		end
	end
	pcall(RunConsoleCommand, "r_cleardecals")
end
local function installerNettoyage()
	timer.Create("kvn_accueil_nettoyage", 180, 0, nettoyer)
end

function O.CouperLua()
	retirerLointaines()
	remettreHooks()
	timer.Remove("kvn_accueil_nettoyage")
end





local rt, modele
local function prechauffer(chemin)
	if not isstring(chemin) or chemin == "" or not string.EndsWith(string.lower(chemin), ".mdl") then return false end
	if not file.Exists(chemin, "GAME") then return false end


	rt = rt or GetRenderTarget("kvn_accueil_prechauffe", 64, 64)
	if not IsValid(modele) then
		modele = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
		if not IsValid(modele) then return true end
		modele:SetNoDraw(true)
	else
		modele:SetModel(chemin)
	end
	local rayon = math.max(8, modele:BoundingRadius())
	render.PushRenderTarget(rt)
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start3D(Vector(rayon * 2, 0, 0), Angle(0, 180, 0), 60, 0, 0, 64, 64, 1, rayon * 6)
	render.SuppressEngineLighting(true)
	modele:SetPos(vector_origin)
	modele:SetupBones()
	modele:DrawModel()
	render.SuppressEngineLighting(false)
	cam.End3D()
	render.PopRenderTarget()
	return true
end

local function ajouter(liste, vus, m)
	if istable(m) then
		for _, x in pairs(m) do ajouter(liste, vus, x) end
		return
	end
	if not isstring(m) then return end
	m = string.lower(string.Replace(m, "\\", "/"))
	if m == "" or vus[m] then return end
	vus[m] = true
	liste[#liste + 1] = m
end

function O.ListeTenues()
	local l, vus = {}, {}
	for _, job in pairs(RPExtraTeams or {}) do ajouter(l, vus, job.model) end
	return l
end

function O.ListeArmes()
	local l, vus = {}, {}
	local classes = {}
	for _, s in pairs(CustomShipments or {}) do
		if s.entity then classes[s.entity] = true end
		ajouter(l, vus, s.model)
	end
	for _, job in pairs(RPExtraTeams or {}) do
		for _, w in pairs(job.weapons or {}) do classes[w] = true end
	end
	local cfg = GAMEMODE and GAMEMODE.Config
	for _, w in pairs(cfg and cfg.DefaultWeapons or {}) do classes[w] = true end
	for classe in pairs(classes) do
		local w = weapons.GetStored(classe)
		if w then


			ajouter(l, vus, w.WorldModel)
		end
	end
	return l
end

function O.ListeObjets()
	local l, vus = {}, {}
	for _, e in pairs(DarkRPEntities or {}) do ajouter(l, vus, e.model) end
	for _, e in pairs(FoodItems or {}) do ajouter(l, vus, e.model) end
	for _, v in pairs(CustomVehicles or {}) do ajouter(l, vus, v.model) end
	return l
end





O.Etapes = {
	{ id = "mesure_debut", nom = "Mesure de départ", phrase = "on compte tes images par seconde avant de toucher à quoi que ce soit", mesure = true },

	{ id = "multicoeur", reglage = true, multicoeur = true, nom = "Rendu multicœur", phrase = "ton processeur partage l'image sur tous ses cœurs", duree = 1.6 },

	{ id = "animations", reglage = true, multicoeur = true, nom = "Animations en parallèle", phrase = "les squelettes des joueurs se calculent à côté de l'image", duree = 1.3 },

	{ id = "particules", reglage = true, multicoeur = true, nom = "Particules et câbles", phrase = "fumée, étincelles et câbles passent sur un autre cœur", duree = 1.1,
		debut = function() reglages("particules") end },

	{ id = "sons", reglage = true, nom = "Sons en arrière-plan", phrase = "un son pas encore chargé ne fige plus l'image", duree = 1.0,
		debut = function() reglages("sons") end },

	{ id = "sandbox", reglage = true, nom = "Restes de Sandbox", phrase = "poignées d'édition et effets inutiles en RP, débranchés", duree = 1.0,
		debut = function()
			if O.Desactive() then return end
			couperWidgets()
			couperPostEffets()
		end },

	{ id = "impacts", reglage = true, nom = "Impacts de balles", phrase = "moins de traces gardées après une fusillade", duree = 1.0,
		debut = function() reglages("impacts") end },

	{ id = "debris", reglage = true, nom = "Débris et herbe", phrase = "meubles cassés en 4 morceaux max, herbe un peu moins loin", duree = 1.0,
		debut = function() reglages("debris") end },

	{ id = "tenues", nom = "Tenues des métiers", phrase = "chargées avant de croiser quelqu'un", duree = 1.5, liste = O.ListeTenues, compte = "tenues" },
	{ id = "armes", nom = "Armes du serveur", phrase = "chargés avant ta première sortie", duree = 1.5, liste = O.ListeArmes, compte = "modèles" },




	{ id = "lointaines", reglage = true, nom = "Machines lointaines", phrase = "ce qui est à l'autre bout de la ville ne se dessine plus", duree = 1.2,
		debut = function()
			if O.Desactive() then return end
			installerLointaines()
		end },

	{ id = "nettoyage", reglage = true, nom = "Nettoyage automatique", phrase = "corps oubliés et impacts effacés toutes les 3 minutes", duree = 1.0,
		debut = function()
			if O.Desactive() then return end
			installerNettoyage()
		end },



	{ id = "memoire", nom = "Mémoire des scripts", phrase = "on vide ce que le chargement a laissé traîner", duree = 1.2,
		debut = function(etat) etat.avant = collectgarbage("count") end,
		liste = function()
			local l = {}
			for i = 1, 40 do l[i] = O.PasMemoire end
			return l
		end, compte = "passes" },

	{ id = "mesure_fin", nom = "Mesure d'arrivée", phrase = "même endroit, même vue qu'au début", mesure = true },
}

O.Prechauffer = prechauffer

function O.PasMemoire() collectgarbage("step", 256) end
function O.FinPrechauffe()
	if IsValid(modele) then modele:Remove() end
	modele = nil
end

