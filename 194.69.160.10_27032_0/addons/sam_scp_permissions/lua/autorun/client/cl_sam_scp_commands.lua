-- oink.industries
-- lua source: addons/sam_scp_permissions/lua/autorun/client/cl_sam_scp_commands.lua
--[[
	CLIENT — enregistre les commandes SCP pour le menu SAM Commands.
	Critique : le client n'a souvent pas scp.lua (workshop SAM sans ce module).
]]

local PERMS = {
	{name = "scpkc", perm = "SCPKC_Admin", help = "Ouvre le menu admin des keycards SCP", aliases = {"scpkc_menu", "ld_keycards"}},
	{name = "scpr", perm = "SCPR_Admin", help = "Ouvre le configurateur radio SCP (canaux / jobs)", aliases = {"radio_config", "scpr_config", "ld_radio"}},
	{name = "scpc_edit", perm = "SCPC_Admin", help = "Ouvre l'editeur d'arbre de carriere SCP", default = "superadmin", aliases = {"scpc", "scpc_menu"}},
	{name = "ld_notify", perm = "LD_Notify_Admin", help = "Ouvre le panneau admin des notifications LockDown", aliases = {"ldnotify", "ld_notify_admin"}},
	{name = "ld_chat_admin", perm = "LD_Chat_Admin", help = "Droit canal Admin ld_chat (attribuer via rangs SAM)", aliases = {"ldchat"}},
}

-- Commandes carriere (args) — meme categorie SCP pour le menu
local PLAYER_ARG = { "player", { single_target = true } }
local CAREER = {
	{
		name = "scpc_addlevel",
		aliases = { "scpcaddlevel" },
		help = "Carriere : ajoute des niveaux de departement a un joueur",
		args = {
			PLAYER_ARG,
			{ "text", { hint = "departement (id)" } },
			{ "number", { hint = "niveaux (+/-)", round = true, min = -99, max = 99 } },
		},
	},
	{
		name = "scpc_setlevel",
		aliases = { "scpcsetlevel" },
		help = "Carriere : definit le niveau de departement d'un joueur",
		args = {
			PLAYER_ARG,
			{ "text", { hint = "departement (id)" } },
			{ "number", { hint = "niveau", round = true, min = 1, max = 100 } },
		},
	},
	{
		name = "scpc_givepoints",
		aliases = { "scpcgivepoints", "scpc_givepointsid" },
		help = "Carriere : ajoute des points (dept / all / free) a un joueur",
		args = {
			PLAYER_ARG,
			{ "text", { hint = "dept|all|free" } },
			{ "number", { hint = "points (+/-)", round = true } },
		},
	},
	{
		name = "scpc_reset",
		aliases = { "scpcreset", "scpc_resetid" },
		help = "Carriere : reinitialise toute la progression d'un joueur",
		args = {
			PLAYER_ARG,
		},
	},
	{
		name = "scpc_addlevel_id",
		aliases = { "scpcaddlevelid" },
		help = "Carriere : ajoute des niveaux via SteamID (online/offline)",
		args = {
			{ "steamid" },
			{ "text", { hint = "departement (id)" } },
			{ "number", { hint = "niveaux (+/-)", round = true, min = -99, max = 99 } },
		},
	},
	{
		name = "scpc_setlevel_id",
		aliases = { "scpcsetlevelid" },
		help = "Carriere : definit le niveau via SteamID (online/offline)",
		args = {
			{ "steamid" },
			{ "text", { hint = "departement (id)" } },
			{ "number", { hint = "niveau", round = true, min = 1, max = 100 } },
		},
	},
}

local function register()
	local S = _G.sam
	if not (S and S.command and S.command.new) then return false end

	local command = S.command

	local existing = command.get_command("scpc_addlevel") or command.get_command("scpcaddlevel")
	if existing then
		local a1 = existing.args and existing.args[1]
		if a1 and a1.name ~= "player" then
			for _, name in ipairs({
				"scpcaddlevel", "scpc_addlevel", "scpcsetlevel", "scpc_setlevel",
				"scpcgivepoints", "scpc_givepoints", "scpcreset", "scpc_reset",
			}) do
				if command.get_command(name) then command.remove_command(name) end
			end
		end
	end

	local need_radio = not command.get_command("radio_config")
	local need_basic = need_radio or not command.get_command("scpkc")
	local need_career = not (command.get_command("scpc_addlevel") or command.get_command("scpcaddlevel"))
	local need_career_id = not (command.get_command("scpc_addlevel_id") or command.get_command("scpcaddlevelid"))
	if not need_basic and not need_career and not need_career_id then return true end

	command.set_category("SCP")

	local function noop() end

	if need_basic then
		for i = 1, #PERMS do
			local def = PERMS[i]
			if not command.get_command(def.name) or (def.name == "scpr" and need_radio) then
				local cmd = command.new(def.name)
					:SetPermission(def.perm, def.default or "admin")
					:Help(def.help)
					:DisableNotify()
				if def.aliases then
					cmd:Aliases(unpack(def.aliases))
				end
				if def.name == "scpr" then cmd:DisallowConsole() end
				cmd:OnExecute(noop)
				cmd:End()
			end
		end
	end

	if need_career or need_career_id then
		for i = 1, #CAREER do
			local def = CAREER[i]
			if not command.get_command(def.name) then
				local cmd = command.new(def.name)
					:SetPermission("SCPC_Admin", "superadmin")
					:Help(def.help)
					:DisableNotify()
				if def.aliases then
					cmd:Aliases(unpack(def.aliases))
				end
				for _, arg in ipairs(def.args) do
					cmd:AddArg(arg[1], arg[2])
				end
				cmd:OnExecute(noop)
				cmd:End()
			end
		end
	end

	MsgC(Color(194, 59, 59), "[LD] ", color_white, "SAM Commands → categorie SCP (client)\n")
	return true
end

local function boot()
	if register() then return end
	local n = 0
	timer.Create("LD_SAM_SCP_ClientCmds", 0.25, 120, function()
		n = n + 1
		if register() or n >= 120 then
			timer.Remove("LD_SAM_SCP_ClientCmds")
			local S = _G.sam
			if n >= 120 and not (S and S.command and S.command.get_command("scpkc")) then
				ErrorNoHalt("[LD] SAM SCP: echec enregistrement client apres 30s\n")
			end
		end
	end)
end

boot()
hook.Add("InitPostEntity", "LD_SAM_SCP_ClientCmds", boot)
hook.Add("PostGamemodeLoaded", "LD_SAM_SCP_ClientCmds", boot)

-- Force l'enregistrement juste avant l'ouverture du menu SAM
timer.Create("LD_SAM_SCP_WrapMenu", 0.5, 60, function()
	local S = _G.sam
	if not (S and S.menu and S.menu.open_menu) then return end
	if S.menu._ld_scp_wrapped then
		timer.Remove("LD_SAM_SCP_WrapMenu")
		return
	end

	local old = S.menu.open_menu
	S.menu.open_menu = function(...)
		register()
		return old(...)
	end
	S.menu._ld_scp_wrapped = true
	timer.Remove("LD_SAM_SCP_WrapMenu")
	MsgC(Color(194, 59, 59), "[LD] ", color_white, "SAM open_menu wrappe (SCP)\n")
end)

concommand.Add("ld_sam_scp_debug", function()
	boot()
	local S = _G.sam
	local ply = LocalPlayer()
	if not (S and S.command) then
		print("[LD] sam.command nil")
		return
	end

	print("[LD] rank=" .. tostring(IsValid(ply) and ply:GetUserGroup() or "?"))
	local n = 0
	local has_perm = IsValid(ply) and ply.HasPermission or nil
	for _, cmd in ipairs(S.command.get_commands()) do
		if cmd.category == "SCP" then
			n = n + 1
			local ok = not cmd.permission or (has_perm and has_perm(ply, cmd.permission))
			print(string.format("[LD] /%s  perm=%s  HasPermission=%s",
				cmd.name, tostring(cmd.permission), tostring(ok)))
		end
	end
	print("[LD] Commandes SCP enregistrees: " .. n .. " — ferme/rouvre le menu SAM")
	if not S.command.get_command("scpcaddlevel") then
		print("[LD] scpcaddlevel manquant → relance register()")
		register()
	end
	if n == 0 then
		print("[LD] 0 commande → autorun client non execute ou sam absent")
	end
end)

