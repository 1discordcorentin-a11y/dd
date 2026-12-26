-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/lbdh_panpito_degats.lua
-- Degats des vehicules Panpito (MAJ de fin octobre), sa decision du 29/10 apres le banc du serveur de test.
--
-- Les fiches du pack Panpito n'ont aucun ApplyDamage : simfphys prend alors son gestionnaire par defaut
-- (damage.lua : x10 sur les explosions, x2 sur les balles). Mesure au banc : tout blinde Panpito mourait d'un
-- seul obus ou d'une roquette, meme d'un 37 mm explosif ; les US (sans IsArmored) mouraient en 7 balles de
-- Kar98k, les allemands (IsArmored) n'en prenaient aucune.
--
--   * BLINDES (semi-chenilles 250/251, M2/M3/M3A1 et derives, automitrailleuses, Panzerwerfer) : regle des chars
--     Gredwitch, comme l'ancien 251/22 -- simfphys.TankApplyDamage + IsArmored (gred.TankOnTakeDamage coupe
--     balles, ecrasement, feu et choc physique). Mesure : PaK 40 et Panzerschreck 1 coup, bazooka et Panzerfaust
--     1 ou 2, PaK 36 explosif 6 a 17. IsArmored passe aussi la formule de PV de Gredwitch de x0,8 a x1.
--   * TRACTEURS allemands (Sd.Kfz 6, 7, 8, 10 et leurs versions DCA / PaK), marques IsArmored par le pack alors
--     qu'ils ne sont pas blindes : traites comme les camions (sensibles aux balles et aux explosions).
--   * Le reste (voitures, camions, jeeps) garde le gestionnaire par defaut.
--
-- Fiches modifiees dans list.GetForEdit (list.Get rend une copie) avant tout spawn ; les Panpito se chargent
-- apres ce fichier (ordre alphabetique des autorun), d'ou les reessais. Filet sur l'entite pour le rechargement
-- a chaud. Les PV forces (gred_tank_health.lua) et l'equilibrage des 75 (gred_halftracks_75.lua) restent valables.

if SERVER then AddCSLuaFile() end

local BLINDES = {}
for _, n in ipairs({
	-- allemands
	"panpito_sdkfz250a_1", "panpito_sdkfz250a_3", "panpito_sdkfz250a_9",
	"panpito_sdkfz251b", "panpito_sdkfz251c", "panpito_sdkfz251c_2", "panpito_sdkfz251d_1", "panpito_sdkfz251d_1_stuka",
	"panpito_sdkfz251d_16", "panpito_sdkfz251d_17", "panpito_sdkfz251d_21", "panpito_sdkfz251d_22",
	"panpito_sdkfz222a", "panpito_sdkfz231", "panpito_panzerwerfer42",
	-- americains
	"panpito_m2_halftrack", "panpito_m3_halftrack", "panpito_m3_ambulance", "panpito_m3a1_halftrack", "panpito_m3a1_commander",
	"panpito_m3a1_scout", "panpito_m3a1_transport", "panpito_m3_gmc", "panpito_m3a1_gmc", "panpito_m13_mgmc",
	"panpito_m16_mgmc", "panpito_m15a1_cgmc", "panpito_m21_mortar_carrier", "panpito_m4a1_mortar_carrier",
	"panpito_t19_hmc", "panpito_m20",
}) do BLINDES[n] = true end

local TRACTEURS = {}
for _, n in ipairs({
	"panpito_sdkfz6_2", "panpito_sdkfz6_cargo", "panpito_sdkfz7", "panpito_sdkfz8_flak18",
	"panpito_sdkfz10", "panpito_sdkfz10_4", "panpito_sdkfz10_pak38",
}) do TRACTEURS[n] = true end

LBDH_PanpitoDegats = { Blindes = BLINDES, Tracteurs = TRACTEURS }

local function DegatsChar(ent, damage, type)
	simfphys.TankApplyDamage(ent, damage, type)
end

local faits = {}

local function Patcher()
	local vl = list.GetForEdit("simfphys_vehicles")
	local reste = 0
	for nom, tbl in pairs({ blindes = BLINDES, tracteurs = TRACTEURS }) do
		for fiche in pairs(tbl) do
			if not faits[fiche] then
				local def = vl[fiche]
				if def and def.Members then
					if nom == "blindes" then
						def.Members.IsArmored = true
						if SERVER then def.Members.ApplyDamage = DegatsChar end
					else
						def.Members.IsArmored = false
					end
					faits[fiche] = true
				else
					reste = reste + 1
				end
			end
		end
	end
	return reste == 0
end

local function Essayer(essai)
	if Patcher() then return end
	if essai < 30 then
		timer.Simple(1, function() Essayer(essai + 1) end)
	elseif SERVER then
		print("[lbdh_gred_patch] degats Panpito : fiches absentes (pack Panpito non charge ?)")
	end
end

hook.Add("InitPostEntity", "lbdh_panpito_degats", function()
	faits = {}
	Essayer(1)
end)
Essayer(1) -- rechargement a chaud

if not SERVER then return end

local function Fiche(ent)
	return ent.GetSpawn_List and ent:GetSpawn_List() or ent.VehicleName
end

local function Corriger(ent)
	if not IsValid(ent) then return end
	local fiche = Fiche(ent)
	if BLINDES[fiche] then
		ent.IsArmored = true
		ent.ApplyDamage = DegatsChar
	elseif TRACTEURS[fiche] then
		ent.IsArmored = false
	end
end

hook.Add("OnEntityCreated", "lbdh_panpito_degats", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= "gmod_sent_vehicle_fphysics_base" then return end
	timer.Simple(0, function() Corriger(ent) end)
end)

timer.Simple(1, function()
	for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do Corriger(ent) end
end)

