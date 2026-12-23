-- oink.industries
-- lua source: addons/scp_keycards/lua/scp_keycards/sh_config.lua
--[[-------------------------------------------------------------------------
	SCP Keycards - Configuration
---------------------------------------------------------------------------]]
SCPKC = SCPKC or {}

SCPKC.Config = {
	Model = "models/weapons/wania/w_keycard.mdl",

	UseCooldown = 3.5, -- anti re-pression (sync anim overlay ~3.5 s)
	UseSelectedOnly = false, -- false = keycard en inventaire suffit (pas besoin d'équiper)
	Droppable = false,
	-- Ramassage des cartes placees sur la carte (noms des constantes de jobs DarkRP).
	MapCards = {
		RespawnDelay = 2 * 60 * 60, -- secondes apres un ramassage reussi
		AllowedJobs = { "TEAM_CLASSED", "TEAM_CLASSEDC", "TEAM_INSU" },
		ITJobs = { "TEAM_FIM", "TEAM_UT", "TEAM_SGTFIM", "TEAM_LTNFIM", "TEAM_CHEFMTF", "TEAM_TALOS" },
		MinimumIT = { [4] = 3, [5] = 4, [6] = 4 },
	},
	-- Détection (Guth: FindInSphere HitPos + proxies client C_Base*). Rayon unique, pas de multi-sphères.
	UseDistance = 140,
	DetectRadius = 18,
	-- Overlay AUTORISATION : distance max regard (~3 m ; Source ≈ 39.37 u/m)
	HudDistance = 120,

	MaxLevel = 6,
	HackDistance = 65,
	HackTimePerLevel = 5, -- secondes * LVL du lecteur (si pas d'override)
	HackTimeByLevel = { -- override explicite (prioritaire sur HackTimePerLevel * LVL)
		[5] = 60,
	},
	HackTimePerAccred = 5, -- fallback si l'accréd n'a pas de hackTime
	HackMaxLevel = 5, -- LVL 6 (Omni-only) non hackable par défaut
	HackSound = "buttons/blip2.wav",
	HackSoundDelay = 1,

	-- Classes configurables (outil / save) — inclut portes pour les maps odd
	AvailableClasses = {
		["func_button"] = true,
		["func_rot_button"] = true,
		["func_door"] = true,
		["func_door_rotating"] = true,
		["prop_door_rotating"] = true,
		["prop_dynamic"] = true,
	},

	-- Classes filtrées pour l'usage direct (boutons)
	UseGateClasses = {
		["func_button"] = true,
		["func_rot_button"] = true,
	},

	-- Portes liées aux sorties des boutons (lien logique / HUD — pas de Lock)
	DoorClasses = {
		["func_door"] = true,
		["func_door_rotating"] = true,
		["prop_door_rotating"] = true,
		["prop_dynamic"] = true,
	},

	SoundAccepted = "buttons/button9.wav",
	SoundDenied = "buttons/button10.wav",

	Lang = {
		accepted = "Accès autorisé.",
		no_keycard = "Vous n'avez aucune keycard.",
		insufficient = "Accès refusé — clearance LVL %d requise.",
		bad_accred = "Accès refusé — accréditation requise.",
		hud_level = "LVL %d",
		hud_accreds = "Accréds: %s",
		hud_title = "%s",
		hack_start = "Piratage en cours…",
		hack_done = "Piratage réussi.",
		hack_failed = "Piratage échoué.",
		hack_too_high = "Piratage limité au LVL %d.",
		hack_blocked = "Ce bouton ne peut pas être piraté.",
		hack_noneed = "Aucune protection — pas de piratage nécessaire.",
		cfg_applied = "Configuration appliquée (LVL %d).",
		cfg_cleared = "Configuration effacée.",
		cfg_copied = "Configuration copiée.",
		cfg_saved = "%d accès enregistrés.",
		cfg_loaded = "%d accès chargés.",
		cfg_save_fail = "Échec de la sauvegarde: %s",
		cfg_load_fail = "Échec du chargement: %s",
	},

	-- Privilege SAM: SCPKC_Admin (categorie SCP via addon sam_scp_permissions)
	IsAdmin = function(ply)
		if not IsValid(ply) then return false end
		if CAMI and CAMI.PlayerHasAccess then
			return CAMI.PlayerHasAccess(ply, "SCPKC_Admin", nil, nil, { Fallback = "superadmin" })
		end
		return ply:IsSuperAdmin()
	end,
}

-- IDs historiques conserves uniquement pour les acces sauvegardes des lecteurs.
-- Accréditations annexes (hors niveaux classiques)
-- hackTime = secondes ajoutées au piratage si cette accréd est requise
SCPKC.Accreds = {
	{ id = "armement", name = "Autorisation d'armement", skin = 10, class = "weapon_scpkc_armement", hackTime = 7 },
	{ id = "directeur",   name = "Directeur",   skin = 12,  class = "weapon_scpkc_directeur",   hackTime = 8 },
	{ id = "quantum",     name = "Sécurité",     skin = 7, class = "weapon_scpkc_securite",     hackTime = 10 },
	{ id = "technicien",  name = "Opérations",  skin = 8, class = "weapon_scpkc_operations",  hackTime = 4 },
	{ id = "vip",         name = "Administration",         skin = 11, class = "weapon_scpkc_administration",         hackTime = 6 },
	{ id = "white",       name = "Recherche",  skin = 9, class = "weapon_scpkc_recherche",       hackTime = 7 },
}

SCPKC.AccredById = {}
for _, a in ipairs(SCPKC.Accreds) do
	SCPKC.AccredById[a.id] = a
end

SCPKC.NET = {
	IO = "scpkc_io",
	Notify = "scpkc_notify",
	OpenMenu = "scpkc_menu",
	Swipe = "scpkc_swipe",
}

