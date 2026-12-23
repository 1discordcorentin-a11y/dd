-- oink.industries
-- lua source: addons/ld_hub/lua/autorun/client/cl_ld_sam_commands.lua
--[[
	CLIENT — fallback menu SAM Commands pour les modules LockDown.
	Les vrais OnExecute sont dans lua/sam/modules/sh_*.lua (serveur).
]]

local DEFS = {
	-- Intranet
	{ name = "ld_intranet_alert", aliases = { "aros_alert", "ld_alert" }, help = "Intranet : active une alerte (gravite 0-3, couleur, message)", args = {
		{ "number", { hint = "gravite 0-3", min = 0, max = 3, round = true, default = 1 } },
		{ "text", { hint = "couleur" } },
		{ "text", { hint = "message" } },
	}},
	{ name = "ld_intranet_alert_clear", aliases = { "aros_alert_clear", "ld_alert_clear" }, help = "Intranet : retire l'alerte active (retour nominal)" },
	{ name = "ld_budget_clear_cd", aliases = { "aros_budget_cd", "ld_budget_cd" }, perm = "LD_Intranet_Budget", help = "Intranet budget : reset le cooldown de changement de repartition" },
	{ name = "ld_budget_reset", aliases = { "aros_budget_reset" }, perm = "LD_Intranet_Budget", help = "Intranet budget : remet 10/35/35/20 et clear le cooldown" },

	-- Homecoming
	{ name = "ld_homecoming_status", perm = "LD_Homecoming_Admin", default = "superadmin", help = "Affiche le statut migration homecoming d'un joueur", args = {
		{ "player", { single_target = true, optional = true } },
	}},
	{ name = "ld_homecoming_force", perm = "LD_Homecoming_Admin", default = "superadmin", help = "Force le reset + ouverture du menu homecoming", args = {
		{ "player", { single_target = true, optional = true } },
	}},
	{ name = "ld_homecoming_rebuild_ranks", perm = "LD_Homecoming_Admin", default = "superadmin", help = "Reconstruit le cache des grades homecoming" },

	-- Spawnpoint
	{ name = "ld_spm", aliases = { "ld_spawnpoint" }, perm = "ld_spawnpoint_manage", default = "superadmin", help = "Ouvre le gestionnaire de points de spawn" },
	{ name = "ld_spm_reload", aliases = { "ld_spawnpoint_reload" }, perm = "ld_spawnpoint_manage", default = "superadmin", help = "Recharge les spawns depuis la base SQLite" },

	-- Chat
	{ name = "ld_chat_settings", aliases = { "ld_chat_config" }, perm = "LD_Chat_Manage", default = "superadmin", help = "Ouvre le panneau de configuration ld_chat (tags, options)" },
	{ name = "ld_chat_settitle", perm = "LD_Chat_Manage", default = "superadmin", help = "Definit le titre chat affiche d'un joueur", args = {
		{ "player", { single_target = true } },
		{ "text", { hint = "titre (vide = retirer)", optional = true, default = "" } },
	}},

	-- Divers
	{ name = "ld_sck_edit", aliases = { "ldsck" }, perm = "LD_SCK_Edit", default = "superadmin", help = "Ouvre l'editeur de pose SCK (viewmodel / worldmodel)" },
	{ name = "ld_armurerie_edit", aliases = { "ld_armurerie_editor" }, perm = "ld_armurerie_edit", default = "superadmin", help = "Ouvre l'editeur d'armureries LockDown" },
	{ name = "ld_armurerie_reload", perm = "ld_armurerie_edit", default = "superadmin", help = "Recharge la config armurerie depuis le disque" },
	{ name = "ld_armurerie_savepos", aliases = { "ld_armurerie_savespawns" }, perm = "ld_armurerie_edit", default = "superadmin", help = "Sauve les positions des casiers armurerie de la map" },
	{ name = "ld_docs_reload", perm = "LD_Docs_Edit", default = "superadmin", help = "Recharge les documents LockDown depuis SQLite" },
	{ name = "ld_afk_force", perm = "ld_afk_manage", help = "Force le statut AFK d'un joueur", args = {
		{ "player", { single_target = true } },
	}},
	{ name = "ld_afk_clear", aliases = { "ld_afk_wake" }, perm = "ld_afk_manage", help = "Retire le statut AFK d'un joueur", args = {
		{ "player", { single_target = true } },
	}},
	{ name = "ld_notify", aliases = { "ldnotify", "ld_notify_admin" }, perm = "LD_Notify_Admin", help = "Ouvre le panneau admin des notifications LockDown" },
	{ name = "ld_notify_reload", perm = "LD_Notify_Admin", help = "Recharge la config notifications depuis le disque" },
	{ name = "ld_hub", perm = "LD_Hub_AllTabs", default = "superadmin", help = "Ouvre le terminal Hub LockDown (tous onglets si droit AllTabs)" },

	-- SCP extras
	{ name = "scpkc_save", perm = "SCPKC_Admin", help = "Sauvegarde les acces keycards de la map" },
	{ name = "scpkc_load", perm = "SCPKC_Admin", help = "Charge les acces keycards depuis le fichier map" },
	{ name = "scpkc_wipe", aliases = { "scpkc_unlock_all" }, perm = "SCPKC_Admin", help = "Purge TOUS les verrous keycards de la map (irreversible)" },
}

local function register()
	local S = _G.sam
	if not (S and S.command and S.command.new) then return false end
	local command = S.command
	local function noop() end

	command.set_category("LockDown")

	local missing = false
	for i = 1, #DEFS do
		local def = DEFS[i]
		if not command.get_command(def.name) then
			missing = true
			local cmd = command.new(def.name)
				:Help(def.help)
				:DisableNotify()
			if def.perm then
				cmd:SetPermission(def.perm, def.default or "admin")
			end
			if def.aliases then
				cmd:Aliases(unpack(def.aliases))
			end
			for _, arg in ipairs(def.args or {}) do
				cmd:AddArg(arg[1], arg[2])
			end
			cmd:OnExecute(noop)
			cmd:End()
		end
	end

	if missing then
		MsgC(Color(194, 59, 59), "[LD] ", color_white, "SAM LockDown -> menu Commands (client)\n")
	end
	return true
end

local function boot()
	if register() then return end
	local n = 0
	timer.Create("LD_SAM_ClientCmds", 0.25, 120, function()
		n = n + 1
		if register() or n >= 120 then
			timer.Remove("LD_SAM_ClientCmds")
		end
	end)
end

hook.Add("InitPostEntity", "LD_SAM_ClientCmds", boot)
timer.Simple(0, boot)

do
	local function wrap()
		local S = _G.sam
		if not (S and S.menu and S.menu.open_menu) then return end
		if S.menu._ld_lockdown_wrapped then return end
		S.menu._ld_lockdown_wrapped = true
		local old = S.menu.open_menu
		S.menu.open_menu = function(...)
			register()
			return old(...)
		end
	end
	hook.Add("InitPostEntity", "LD_SAM_WrapMenu", wrap)
	timer.Simple(1, wrap)
	timer.Simple(5, wrap)
end

