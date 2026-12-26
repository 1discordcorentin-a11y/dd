-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/gred_rechargement_chars.lua
-- Rechargement des canons : meme duree entre chaque char allemand et son equivalent americain.
--
-- Demande du 22/09 : des joueurs allemands se plaignaient de recharger plus lentement.
-- Mesure dans le LBDH TANK PACK (Workshop 3751616924), champ ReloadTime du canon :
--
--   Stuart 3,7   / Panzer 38(t) 4,3     -> allemand plus lent
--   M8 Greyhound 3,7 / Puma 9,6         -> allemand 2,6x plus lent (le pack a recopie la
--                                          valeur du Tigre sur le Puma)
--   Sherman 75 6,5   / Panzer IV D 4,3  -> americain plus lent
--   M18 Black Cat 7,93 / StuG III 7,2   -> americain plus lent
--   M18 Hellcat 7,93 / Panzer IV F2 4,3 -> americain plus lent
--   Sherman 76 6,5   / Panther 9,6      -> allemand plus lent
--   Tigre 9,6 : pas d'equivalent unique (il affronte deux chars), laisse tel quel.
--
-- 03/10 : retour des joueurs, "le Panzer IV H recharge beaucoup plus lentement que le
-- Sherman 76" (8,3 contre 6,5) -> le Pz IV H passe a 6,5, comme le Sherman 76 et le Panther.
-- Le Pz III Ausf. J1 a remplace le Pz IV D face au Sherman 75 (26/09) : 4,8 -> 4,3, comme lui.
--
-- Choix retenu : dans chaque paire, les deux chars prennent le temps du plus rapide des deux,
-- pour que personne ne recharge plus lentement qu'avant.
--
-- Gredwitch lit ReloadTime au spawn du vehicule (gred_sv_simfphys_functions.lua : NextShot =
-- CurTime() + ReloadTime * gred_sv_simfphys_reload_speed_multiplier) : les chars deja poses
-- gardent l'ancienne cadence jusqu'a un nouveau spawn.
--
-- Partage : le client lit aussi ReloadTime pour la jauge de rechargement, il doit donc recevoir
-- le meme reglage que le serveur. Voir gred_halftracks_75.lua, meme mecanique.

if SERVER then AddCSLuaFile() end

-- nom de spawn -> nouvelle duree en secondes (entre parentheses : la valeur du pack)
local RELOAD = {
	gred_simfphys_panzer38 = 3.7, -- (4,3)   = M3 Stuart
	sdkfz_234 = 3.7, -- (9,6)   = M8 Greyhound
	gred_simfphys_m4a2_75 = 4.3, -- (6,5)   = Panzer IV Ausf. D
	gred_simfphys_m18_blackcat = 7.2, -- (7,93)  = StuG III Ausf. G
	gred_simfphys_m18_hellcat = 4.3, -- (7,93)  = Panzer IV Ausf. F2
	gred_simfphys_pantherg = 6.5, -- (9,6)   = Sherman 76
	gred_simfphys_pzkpfw_iv_h_custom = 6.5, -- (8,3)   = Sherman 76
	gred_simfphys_panzeriiij1 = 4.3, -- (4,8)   = Sherman 75
}

local function PatchVehicle(name, reload)
	local def = gred and gred.simfphys and gred.simfphys[name]
	if not (def and def.Seats) then return false end

	-- Les packs recopient l'ArcadeMode du tireur dans le NormalMode d'un autre siege
	-- (table.FullCopy) : on parcourt tous les sieges et les deux modes.
	for _, seat in pairs(def.Seats) do
		for _, modeName in ipairs({ "ArcadeMode", "NormalMode" }) do
			local mode = seat[modeName]
			for _, weapon in ipairs(mode and mode.Primary or {}) do
				if weapon.Type == "Cannon" then
					weapon.ReloadTime = reload
				end
			end
		end
	end

	return true
end

-- Les fichiers du pack se chargent APRES celui-ci (ordre alphabetique des autorun) :
-- on reessaie jusqu'a ce que leurs definitions existent.
local patched = {}

local function PatchDefinitions()
	local all = true
	for name, reload in pairs(RELOAD) do
		if not patched[name] then
			patched[name] = PatchVehicle(name, reload)
			if patched[name] and SERVER then
				print("[lbdh_gred_patch] rechargement : " .. name .. " -> " .. reload .. " s")
			end
		end
		all = all and patched[name]
	end
	return all
end

local function TryPatch(attempt)
	if PatchDefinitions() then return end
	if attempt < 30 then
		timer.Simple(1, function() TryPatch(attempt + 1) end)
	end
end

hook.Add("InitPostEntity", "lbdh_gred_rechargement_chars", function()
	patched = {}
	TryPatch(1)
end)
TryPatch(1) -- lua refresh a chaud (InitPostEntity ne repasse pas)

