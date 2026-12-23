-- oink.industries
-- lua source: addons/scp_radio/lua/scp_radio/sh_config.lua
--[[-------------------------------------------------------------------------
	SCP Radio - Configuration
	Les canaux et les jobs autorisés se règlent EN JEU (SWEP "Configurateur radio"
	ou commande console scpr_config). Ce fichier ne contient que les réglages généraux.
---------------------------------------------------------------------------]]
SCPR = SCPR or {}

SCPR.Config = {
	WeaponClass = "weapon_scpradio", -- obligatoire dans l'inventaire pour TX/RX + HUD

	-- Défauts des binds (modifiables par joueur : Q → Options → Radio)
	KeyMic     = KEY_P, -- micro radio ON/OFF
	KeyMute    = KEY_M, -- écoute radio ON/OFF
	KeyChannel = KEY_J, -- canal suivant

	DefaultMic = false, -- micro radio actif à l'apparition ?
	JammerRadius = 6000, -- rayon du brouilleur en unités Source (environ 150 m)
	JammerInterval = 0.25, -- intervalle de calcul du brouillage en secondes

	SoundOn      = "npc/metropolice/vo/on1.wav",  -- début de transmission
	SoundOff     = "npc/metropolice/vo/off1.wav", -- fin de transmission
	SoundToggle  = "buttons/lightswitch2.wav",
	SoundChannel = "buttons/button16.wav",

	HUD = true,

	-- Privilege SAM: SCPR_Admin (categorie SCP via addon sam_scp_permissions)
	IsAdmin = function(ply)
		if not IsValid(ply) then return false end
		if CAMI and CAMI.PlayerHasAccess then
			return CAMI.PlayerHasAccess(ply, "SCPR_Admin", nil, nil, { Fallback = "superadmin" })
		end
		return ply:IsSuperAdmin()
	end,

	-- Canaux créés au premier lancement (modifiables ensuite en jeu)
	DefaultChannels = {
		{ id = 1, name = "Général",       color = { 200, 200, 200 }, all = true,  jobs = {} },
		{ id = 2, name = "Sécurité",      color = { 50, 130, 255 },  all = false, jobs = {} },
		{ id = 3, name = "Scientifique",  color = { 50, 220, 90 },   all = false, jobs = {} },
		{ id = 4, name = "Commandement",  color = { 220, 55, 55 },   all = false, jobs = {} },
	},
}

