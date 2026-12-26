-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/gred_halftracks_75.lua
-- Equilibrage des deux chasseurs de chars semi-chenilles de 75 mm :
--   Sd.Kfz. 251/22  "gred_simfphys_sdkfz_251_22_custom"  (LBDH TANK PACK, Workshop 3751616924)
--   M3 GMC          "simfphys_lmrx_m3_gmc"               ([simfphys] M3 GMC - M3 PC, Workshop 2991617507)
--
-- Mesure au banc le 21/09 (srcds local, vrais obus), avant ce fichier :
--   * Le M3 GMC n'a pas d'ApplyDamage de char (le Sd.Kfz, lui, appelle simfphys.TankApplyDamage).
--     Il tombait dans l'ApplyDamage par defaut de simfphys, qui multiplie par 10 les degats
--     d'obus (DMG_BLAST) et par 2 ceux des balles : un obus de 75 du Sd.Kfz lui retirait
--     45 220 PV au lieu de 4 522. Mort au premier coup, quels que soient ses PV.
--   * Ses obus partaient a un tiers de leur vitesse (609/3 = 203 m/s dans le pack) : ils
--     tombaient avant 100 m, percaient 22 mm (aucun char) et retiraient 1 450 a 2 000 PV.
--   * Rechargement 8,5 s contre 7,67 s pour le Sd.Kfz.
--
--   * Le Sd.Kfz retirait 4 522 PV par obus perforant (PzGr 39), 2 998 en HEAT.
--
-- Demande : 2 250 PV maximum par obus pour les deux.
-- Correctif :
--   * M3 : meme gestion des degats que le Sd.Kfz (simfphys.TankApplyDamage), vitesses reelles
--     (celles du pack x3 ; ce sont les munitions du Sherman 75 du TANK PACK), meme cadence ;
--   * DamageAdd (negatif) sur chaque obus des deux qui depassait 2 250. Il s'ajoute au total
--     de l'obus AVANT la modulation par le blindage (facteur <= 1) : 2 250 est donc un maximum,
--     atteint a bout portant sur un blindage mince.
-- Les PV des deux sont forces a 4 000 dans server/gred_tank_health.lua.
--
-- MAJ de fin octobre (29/10) : remplaces par les Panpito panpito_sdkfz251d_22 et panpito_m3_gmc. Leurs fiches n'ont
-- aucun ApplyDamage (simfphys par defaut : x10 sur les explosions, mort au premier obus comme l'ancien M3) et des
-- obus a d'autres valeurs (APHE au lieu d'APCBC/AP) : meme traitement, DamageAdd CALCULES par la formule de
-- base_rocket (essais du 29/10), pas encore mesures au banc.
--
-- Partage : le client lit ReloadTime pour la jauge de rechargement. Vitesses et DamageAdd ne
-- servent qu'au serveur (gred.TankShootCannon), sans effet cote client.
-- La cadence est copiee sur le vehicule a son spawn : les M3 deja poses gardent l'ancienne.

if SERVER then AddCSLuaFile() end

local SDKFZ = "gred_simfphys_sdkfz_251_22_custom"
local M3 = "simfphys_lmrx_m3_gmc"
local M3_MODEL = "models/gordon/usa/groundforces/m3_gmc.mdl"
local SDKFZ_P = "panpito_sdkfz251d_22"
local M3_P = "panpito_m3_gmc"
-- fiches sans ApplyDamage de char : on leur pose simfphys.TankApplyDamage
local TANK_DAMAGE = { [M3] = true, [SDKFZ_P] = true, [M3_P] = true }

-- Degats "bruts" mesures au banc (a 20 m, sans DamageAdd) entre parentheses.
-- Par type d'obus : champs a imposer dans la ShellTab du pack.
local VEHICLES = {
	[SDKFZ] = {
		shells = {
			APCBC = { DamageAdd = -2272 }, -- PzGr 39   (4 522 -> 2 250)
			HEAT  = { DamageAdd = -748 },  -- Hl.Gr 38B (2 998 -> 2 250)
			HE    = { DamageAdd = -3797 }, -- Sprgr. 34 (6 047 -> 2 250 ; 0 sur un blinde, faute de perforation)
			APCR  = { DamageAdd = 1120 },  -- PzGr 40   (1 130 -> 2 250)
		},
	},
	[M3] = {
		reload = 7.67, -- = Sd.Kfz 251/22 (pack : 8,5)
		shells = {
			HE    = { MuzzleVelocity = 594, DamageAdd = -4287 }, -- (6 537 -> 2 250)
			AP    = { MuzzleVelocity = 609, DamageAdd = -317 },  -- (2 567 -> 2 250)
			APCBC = { MuzzleVelocity = 609, DamageAdd = -365 },  -- (2 615 -> 2 250)
			Smoke = { MuzzleVelocity = 259 },
		},
	},
	[SDKFZ_P] = {
		reload = 7.67, -- pack Panpito : 5,5
		shells = {
			APHE = { DamageAdd = -2266 }, -- Pzgr. 39 (~4 516, formule -> 2 250)
			HE   = { DamageAdd = -3750 }, -- Sprgr. 34 (~6 000, = ancien HE -> 2 250)
		},
	},
	[M3_P] = {
		reload = 7.67, -- pack Panpito : 5
		shells = {
			HE   = { DamageAdd = -4309 }, -- HE M48 (~6 559, formule -> 2 250)
			APHE = { DamageAdd = -2184 }, -- APC M61 (~4 434, formule -> 2 250)
		},
	},
}

local function PatchVehicle(name, cfg)
	local def = gred and gred.simfphys and gred.simfphys[name]
	if not (def and def.Seats) then return false end

	-- Les packs recopient l'ArcadeMode du tireur dans le NormalMode d'un autre siege
	-- (table.FullCopy) : on parcourt tous les sieges et les deux modes.
	for _, seat in pairs(def.Seats) do
		for _, modeName in ipairs({ "ArcadeMode", "NormalMode" }) do
			local mode = seat[modeName]
			for _, weapon in ipairs(mode and mode.Primary or {}) do
				if weapon.Type == "Cannon" and istable(weapon.ShellTypes) then
					if cfg.reload then weapon.ReloadTime = cfg.reload end
					for _, shell in ipairs(weapon.ShellTypes) do
						for k, v in pairs(cfg.shells[shell.ShellType] or {}) do
							shell[k] = v
						end
					end
				end
			end
		end
	end

	if SERVER and TANK_DAMAGE[name] then
		-- list.Get rend une copie : GetForEdit pour que les spawns suivants recoivent le handler.
		local vdef = list.GetForEdit("simfphys_vehicles")[name]
		if not (vdef and vdef.Members) then return false end
		vdef.Members.ApplyDamage = function(ent, damage, type)
			simfphys.TankApplyDamage(ent, damage, type)
		end
	end

	return true
end

-- Les fichiers des packs (lmrx_m3ht.lua, spawnlist_gred_sdkfz_251_22.lua) se chargent APRES
-- celui-ci (ordre alphabetique des autorun) : on reessaie jusqu'a ce que leurs definitions existent.
local patched = {}

-- Anciennes fiches, retirees a la MAJ de fin octobre : equilibrees si leur pack est encore la, mais on ne
-- les attend plus (les Panpito se chargent apres ce fichier, on attend bien celles-la)
local ANCIENNES = { [SDKFZ] = true, [M3] = true }

local function PatchDefinitions()
	local all = true
	for name, cfg in pairs(VEHICLES) do
		if not patched[name] then
			patched[name] = PatchVehicle(name, cfg)
			if patched[name] and SERVER then print("[lbdh_gred_patch] halftracks 75 : " .. name .. " equilibre") end
		end
		all = all and (patched[name] or ANCIENNES[name] or false)
	end
	return all
end

local function TryPatch(attempt)
	if PatchDefinitions() then return end
	if attempt < 30 then
		timer.Simple(1, function() TryPatch(attempt + 1) end)
	end
end

hook.Add("InitPostEntity", "lbdh_gred_halftracks_75", function()
	patched = {}
	TryPatch(1)
end)
TryPatch(1) -- lua refresh a chaud (InitPostEntity ne repasse pas)

if not SERVER then return end

local function IsM3(ent)
	local sl = ent.GetSpawn_List and ent:GetSpawn_List()
	if sl and TANK_DAMAGE[sl] then return true end
	local mdl = ent:GetModel()
	return mdl ~= nil and string.lower(mdl) == M3_MODEL
end

local function FixEntity(ent)
	if not (IsValid(ent) and IsM3(ent)) then return end
	ent.ApplyDamage = function(self, damage, type)
		simfphys.TankApplyDamage(self, damage, type)
	end
end

-- Filet sur l'entite : couvre un chemin de spawn qui ne relirait pas la definition, et les
-- M3 deja poses lors d'un rechargement a chaud. SpawnVehicle pose le nom et Members dans la
-- meme frame que ents.Create : au tick suivant, ils sont la.
hook.Add("OnEntityCreated", "lbdh_gred_m3_gmc_degats", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= "gmod_sent_vehicle_fphysics_base" then return end
	timer.Simple(0, function() FixEntity(ent) end)
end)

timer.Simple(1, function()
	for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
		FixEntity(ent)
	end
end)

