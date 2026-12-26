-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/lbdh_mg_vehicules.lua
-- MG des vehicules Panpito (13/12, demande d'Antonio) :
--   1) « recentrer la vue de la MG du Sd.Kfz, on ne voit rien a cause du bouclier »
--   2) « baisser les tireurs de toutes les MG de vehicules, qu'on ne voie que la tete ou les epaules »
--   3) « le bouclier de MG des Sd.Kfz ne protege pas des balles, il est en no collide »
--
-- 1) Vue. La camera du tireur est l'attache w0_vue (os w0_pitch) + FirstPersonViewPos, dans le repere de
--    l'attache (x avant, y droite, z haut). Sur le 251/1, l'oeil etait a (-14,8 ; +4 a gauche ; 92,7) : derriere
--    l'aile gauche du bouclier (haut du bouclier z 94, une fente de ~1 u au milieu). L'oeil passe AU-DESSUS du
--    bouclier (3 u), centre sur l'arme : (-9 ; 0 ; 97). L'attache tourne en site avec l'arme : vers le bas l'oeil
--    monte, vers le haut la ligne de visee remonte, le bouclier ne revient pas dans la vue.
--    Le serveur (NW SpecialCam_Firstperson) et le client (RegisterCamera) lisent la valeur : fichier partage.
--
-- 2) Tireurs. Les postes de MG debout (corps fige sur le siege, bras aux poignees, voir panpito_vehicules
--    client/lbdh_vehicules_tireur*.lua) avaient les yeux 15 a 20 u au-dessus de l'axe de site de l'arme : buste
--    entier hors de la caisse. Regle : yeux 3 u sous l'axe de site (oeil a hauteur de la hausse), donc siege
--    descendu de 16 a 20 u. Seules les tete et epaules depassent. Les bras remontent seuls vers les poignees.
--    Pas sur les vehicules ouverts (Willys, Kubelwagen MG, Ford GPA, Kfz 15, CCKW, WC52, M5 HST) : sans caisse, on
--    verrait les jambes passer sous le plancher.
--    M3 et M3A1 (22/12, « le tireur de la .50 est mal place ») : a -19 u les yeux tombaient a hauteur des poignees et les
--    mains 10 u au-dessus des epaules (avant-bras dresse devant le visage ; sur le M3, une main lachait l'arme en bout de
--    secteur). A -11 u : yeux 8 a 10 u au-dessus des poignees (il vise par-dessus la culasse), mains a hauteur d'epaule, et
--    seuls la tete, les epaules et le haut du buste depassent de l'anneau du M3A1. Les autres postes ne changent pas (meme defaut au banc).
--    Panzerwerfer 42 (24/12) : meme defaut que le M3A1 (main gauche sur la crosse devant les yeux). A -13.6 u : yeux environ
--    8 u au-dessus des poignees ; plus haut, la main droite lachait la poignee, MG levee a 50-55 deg.
--    Le siege est cree au spawn depuis la fiche (list simfphys_vehicles) : vaut pour les vehicules poses ensuite.
--
-- 3) Bouclier. Ses deux ailes sont du maillage sur l'os w0_yaw, au-dessus de la coque de collision du modele
--    (phys.smd, une seule coque convexe, z max 77,7 ; bouclier z 76,6 a 94) : rien ne les arrete. On pose une
--    entite invisible lbdh_bouclier_mg, enfant du vehicule, au pivot de l'affut : une boite orientee par aile,
--    tournee du lacet de la MG. Groupe de collision DEBRIS : les balles (MASK_SHOT) s'y arretent, les joueurs,
--    le vehicule et la physique la traversent (conduite inchangee). Voir entities/lbdh_bouclier_mg.lua.
--    Ailes relevees sur le maillage du modele (plan ajuste par aile, ecart moyen 0,5 a 1,4 u).

if SERVER then AddCSLuaFile() end

LBDH_MG = LBDH_MG or {}

----------------------------------------------------------------------------
-- 1) Vues : FirstPersonViewPos des sieges dont la vue est l'attache donnee
----------------------------------------------------------------------------
local VUES = {
	-- 251/1, 251/1 Stuka zu Fuss, 251/16 : meme affut avant (pivot 8,78 0 77,15)
	panpito_sdkfz251d_1       = { w0_vue = Vector(5.8, 4.0, 4.3) },
	panpito_sdkfz251d_1_stuka = { w0_vue = Vector(5.8, 4.0, 4.3) },
	panpito_sdkfz251d_16      = { w0_vue = Vector(5.8, 4.0, 4.3) },
	-- 251/C (bouclier plus bas, haut 91,3) ; 3 u plus haut que le calcul : au banc, MG levee de 20 deg, la vue
	-- touchait encore le haut du bouclier
	panpito_sdkfz251c         = { w0_vue = Vector(3.2, 4.0, 5.5) },
	-- 250/1 et 250/3 (haut 83,3)
	panpito_sdkfz250a_1       = { w0_vue = Vector(6.3, 4.0, 0) },
	panpito_sdkfz250a_3       = { w0_vue = Vector(6.3, 4.0, 0) },
}

----------------------------------------------------------------------------
-- 2) Tireurs descendus : [classe] = { [index de PassengerSeats] = dz }
--    (index de PassengerSeats = numero de place - 1 ; place 1 = conducteur)
----------------------------------------------------------------------------
local BAISSE = {
	panpito_m20                 = { [1] = -18.4 },
	panpito_m21_mortar_carrier  = { [2] = -18.6 },
	panpito_m2_halftrack        = { [1] = -20.0, [2] = -19.0, [3] = -19.1 },
	panpito_m3_halftrack        = { [1] = -11.0 }, -- 22/12 : etait -19.0
	panpito_m3a1_commander      = { [1] = -18.5, [2] = -19.0 },
	panpito_m3a1_halftrack      = { [1] = -11.0 }, -- 22/12 : etait -18.7
	panpito_m3a1_scout          = { [1] = -18.5, [2] = -19.0 },
	panpito_m4a1_mortar_carrier = { [1] = -18.8 },
	panpito_m8_greyhound        = { [2] = -18.3 },
	panpito_panzerwerfer42      = { [1] = -13.6 }, -- 24/12 : etait -18.6
	panpito_sdkfz250a_1         = { [1] = -19.1, [2] = -18.8 },
	panpito_sdkfz250a_3         = { [1] = -19.1 },
	panpito_sdkfz251c           = { [1] = -16.2 },
	panpito_sdkfz251c_2         = { [2] = -20.3 },
	panpito_sdkfz251d_1         = { [1] = -17.8, [2] = -18.8 },
	panpito_sdkfz251d_16        = { [1] = -17.8, [2] = -18.8, [3] = -18.8, [4] = -20.3 },
	panpito_sdkfz251d_17        = { [2] = -20.3 },
	panpito_sdkfz251d_1_stuka   = { [1] = -17.8, [2] = -19.6 },
	panpito_sdkfz251d_21        = { [2] = -20.3 },
	panpito_sdkfz251d_22        = { [2] = -18.8 },
	panpito_t19_hmc             = { [2] = -18.7 },
}

----------------------------------------------------------------------------
-- 3) Boucliers : pivot de l'os de lacet (repere vehicule) et ailes au repos, relatives au pivot.
--    c = centre, f = normale (vers l'avant), u = haut de la plaque, d = demi-epaisseur, demi-largeur, demi-hauteur
----------------------------------------------------------------------------
local AILES_251 = {
	{ c = Vector(-2.93, 6.62, 7.14), f = Vector(0.7750, 0.5535, 0.3050), u = Vector(-0.3663, 0, 0.9305), d = Vector(1.25, 8.78, 10.03) },
	{ c = Vector(-2.90, -6.62, 7.08), f = Vector(0.7749, -0.5535, 0.3052), u = Vector(-0.3665, 0, 0.9304), d = Vector(1.25, 8.78, 9.97) },
}
local AILES_251C = {
	{ c = Vector(-2.12, 6.25, 7.43), f = Vector(0.7508, 0.4211, 0.5090), u = Vector(-0.5611, 0, 0.8277), d = Vector(1.25, 7.52, 10.39) },
	{ c = Vector(-2.05, -6.36, 7.39), f = Vector(0.7511, -0.4187, 0.5104), u = Vector(-0.5620, 0, 0.8271), d = Vector(1.25, 7.54, 10.33) },
}
local AILES_250 = {
	{ c = Vector(-3.22, 6.16, 2.18), f = Vector(0.7736, 0.3590, 0.5222), u = Vector(-0.5595, 0, 0.8288), d = Vector(1.25, 7.08, 8.40) },
	{ c = Vector(-3.28, -6.16, 2.26), f = Vector(0.7739, -0.3589, 0.5218), u = Vector(-0.5591, 0, 0.8291), d = Vector(1.25, 7.08, 8.49) },
}

LBDH_MG.Boucliers = {
	panpito_sdkfz251d_1       = { pose = "w0_yaw", pivot = Vector(8.78, 0, 77.15), ailes = AILES_251 },
	panpito_sdkfz251d_1_stuka = { pose = "w0_yaw", pivot = Vector(8.78, 0, 77.15), ailes = AILES_251 },
	panpito_sdkfz251d_16      = { pose = "w0_yaw", pivot = Vector(8.78, 0, 77.15), ailes = AILES_251 },
	panpito_sdkfz251c         = { pose = "w0_yaw", pivot = Vector(9.70, 0.04, 75.44), ailes = AILES_251C },
	panpito_sdkfz250a_1       = { pose = "w0_yaw", pivot = Vector(-0.14, 0, 73.08), ailes = AILES_250 },
	panpito_sdkfz250a_3       = { pose = "w0_yaw", pivot = Vector(-0.14, 0, 73.08), ailes = AILES_250 },
}

----------------------------------------------------------------------------
-- 4) MG sur le dessus des blindes (19/12, « avec le M8 de recon on est invincible dans le vehicule ») :
--    le poste n'est pas marque Outside dans la fiche du pack chars (William / Gredwitch). Gredwitch range
--    alors le tireur, assis au-dessus de la tourelle, parmi l'equipage a l'interieur (groupe de collision
--    10) : les balles le traversent, simfphys annule ses degats, et le vehicule blinde ne transmet rien a
--    l'equipage. Banc du 19/12 : 0 balle sur 18, ni degat direct ni explosion, sur ces trois postes.
--    Outside = true : groupe « joueur », touchable comme les MG des semi-chenilles. Les autres places
--    (fermees, ou a trappe) ne changent pas. Fichier partage : le client lit aussi Outside (son, vue).
----------------------------------------------------------------------------
local DECOUVERT = {
	m8_greyhound          = { 4 }, -- M8 Greyhound : .50 de l'anneau de tourelle
	gred_simfphys_m3stuart = { 4 }, -- M3 Stuart : .30 sur la tourelle
	gred_simfphys_m5a1     = { 4 }, -- M5A1 Stuart (copie de la fiche du M3)
}
LBDH_MG.Decouvert = DECOUVERT

local function PatchDecouvert(cls, places)
	local def = gred and gred.simfphys and gred.simfphys[cls]
	if not (def and def.Seats) then return false end
	for _, i in ipairs(places) do
		local seat = def.Seats[i]
		if not istable(seat) then return false end
		for _, modeName in ipairs({ "ArcadeMode", "NormalMode" }) do
			if istable(seat[modeName]) then seat[modeName].Outside = true end
		end
	end
	return true
end

----------------------------------------------------------------------------
-- Application aux fiches (les fichiers Panpito se chargent apres celui-ci : on reessaie)
----------------------------------------------------------------------------
local function PatchVues(cls, cfg)
	local def = gred and gred.simfphys and gred.simfphys[cls]
	if not (def and def.Seats) then return false end
	-- comme gred_halftracks_75.lua : on parcourt tous les sieges et les deux modes (copies possibles)
	for _, seat in pairs(def.Seats) do
		for _, modeName in ipairs({ "ArcadeMode", "NormalMode" }) do
			local mode = seat[modeName]
			local pos = istable(mode) and mode.ViewAttachment and cfg[mode.ViewAttachment]
			if pos then mode.FirstPersonViewPos = Vector(pos) end
		end
	end
	return true
end

local function PatchSieges(cls, cfg)
	local vdef = list.GetForEdit("simfphys_vehicles")[cls]
	local seats = vdef and vdef.Members and vdef.Members.PassengerSeats
	if not istable(seats) then return false end
	for i, dz in pairs(cfg) do
		local s = seats[i]
		if istable(s) and isvector(s.pos) then
			s.lbdh_z0 = s.lbdh_z0 or s.pos.z -- hauteur d'origine gardee : un rechargement ne descend pas deux fois
			s.pos = Vector(s.pos.x, s.pos.y, s.lbdh_z0 + dz)
		end
	end
	return true
end

local faits = {}

local function Patcher()
	local tout = true
	for cls, cfg in pairs(VUES) do
		local k = "vue " .. cls
		if not faits[k] then faits[k] = PatchVues(cls, cfg) end
		tout = tout and faits[k]
	end
	for cls, places in pairs(DECOUVERT) do
		local k = "poste a decouvert " .. cls
		if not faits[k] then faits[k] = PatchDecouvert(cls, places) end
		tout = tout and faits[k]
	end
	if SERVER then
		for cls, cfg in pairs(BAISSE) do
			local k = "siege " .. cls
			if not faits[k] then faits[k] = PatchSieges(cls, cfg) end
			tout = tout and faits[k]
		end
	end
	return tout
end

local function Essayer(n)
	if Patcher() then
		if SERVER then print("[lbdh_gred_patch] MG des vehicules : vues, tireurs et boucliers en place") end
		return
	end
	if n < 30 then
		timer.Simple(1, function() Essayer(n + 1) end)
	elseif SERVER then
		for k, ok in pairs(faits) do
			if not ok then print("[lbdh_gred_patch] MG des vehicules : fiche absente, " .. k) end
		end
	end
end

hook.Add("InitPostEntity", "lbdh_mg_vehicules", function()
	faits = {}
	Essayer(1)
end)
Essayer(1) -- rechargement a chaud (InitPostEntity ne repasse pas)

if CLIENT then return end

----------------------------------------------------------------------------
-- Pose des boucliers sur les vehicules
----------------------------------------------------------------------------
local function PoserBoucliers(veh)
	if not IsValid(veh) or veh.lbdh_BoucliersMG then return end
	local cls = veh.GetSpawn_List and veh:GetSpawn_List()
	local cfg = cls and LBDH_MG.Boucliers[cls]
	if not cfg then return end
	if veh:LookupPoseParameter(cfg.pose) < 0 then return end -- modele sans affut (autre version du pack)

	local b = ents.Create("lbdh_bouclier_mg")
	if not IsValid(b) then return end
	b:SetPos(veh:LocalToWorld(cfg.pivot))
	b:SetAngles(veh:GetAngles())
	b:SetParent(veh)
	b.Pose = cfg.pose
	b:SetCle(cls)
	b:Spawn()
	b:Activate()
	veh:DeleteOnRemove(b)
	veh.lbdh_BoucliersMG = b
end
LBDH_MG.PoserBoucliers = PoserBoucliers

-- SpawnVehicle pose le nom de spawn dans la meme frame que ents.Create : au tick suivant, il est la.
hook.Add("OnEntityCreated", "lbdh_mg_boucliers", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= "gmod_sent_vehicle_fphysics_base" then return end
	timer.Simple(0, function() PoserBoucliers(ent) end)
end)

-- vehicules deja poses lors d'un rechargement a chaud
timer.Simple(1, function()
	for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
		PoserBoucliers(ent)
	end
end)

