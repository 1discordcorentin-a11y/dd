-- oink.industries
-- lua source: addons/sam_scp_permissions/lua/sam/modules/sh_ld_scp.lua
-- LockDown SCP — module SAM (sh_ = AddCSLuaFile + include des deux cotes)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command
if not command.get_command("radio_config") then
	command.set_category("SCP")

	command.new("scpr")
		:Aliases("radio_config", "scpr_config", "ld_radio")
		:SetPermission("SCPR_Admin", "admin")
		:Help("Ouvre le configurateur radio SCP (canaux / jobs)")
		:DisallowConsole()
		:DisableNotify()
		:OnExecute(function(ply)
			if not IsValid(ply) then return end
			if SCPR and SCPR.OpenEditor then
				SCPR.OpenEditor(ply)
			else
				local fn = concommand.GetTable()["scpr_config"]
				if fn then fn(ply) end
			end
		end)
	:End()
end

if not command.get_command("scpkc") then
	command.set_category("SCP")

	command.new("scpkc")
		:Aliases("scpkc_menu", "ld_keycards")
		:SetPermission("SCPKC_Admin", "admin")
		:Help("Ouvre le menu admin des keycards SCP")
		:DisableNotify()
		:OnExecute(function(ply)
			if IsValid(ply) then
				if SCPKC and SCPKC.OpenConfigMenu then
					SCPKC.OpenConfigMenu(ply)
				else
					ply:SendLua([[RunConsoleCommand("scpkc_menu")]])
				end
			end
		end)
	:End()

	command.new("scpc_edit")
		:Aliases("scpc", "scpc_menu")
		:SetPermission("SCPC_Admin", "superadmin")
		:Help("Ouvre l'editeur d'arbre de carriere SCP")
		:DisableNotify()
		:OnExecute(function(ply)
			if not IsValid(ply) then return end
			if SCPC and SCPC.OpenMenu then
				SCPC.OpenMenu(ply, true)
			else
				ply:SendLua([[RunConsoleCommand("scpc_menu")]])
			end
		end)
	:End()

	command.new("ld_notify")
		:Aliases("ldnotify", "ld_notify_admin")
		:SetPermission("LD_Notify_Admin", "admin")
		:Help("Ouvre le panneau admin des notifications LockDown")
		:DisableNotify()
		:OnExecute(function(ply)
			if IsValid(ply) then
				ply:SendLua([[RunConsoleCommand("ld_notify_admin")]])
			end
		end)
	:End()

	-- Commande marqueur : sert surtout a exposer le droit canal Admin dans SAM
	command.new("ld_chat_admin")
		:Aliases("ldchat")
		:SetPermission("LD_Chat_Admin", "admin")
		:Help("Droit canal Admin ld_chat (attribuer via rangs SAM)")
		:DisableNotify()
		:OnExecute(function(ply)
			if IsValid(ply) then
				ply:ChatPrint("[ld_chat] Droit canal Admin actif sur votre rang.")
			end
		end)
	:End()
end

if SERVER then
	local PERMS = {"SCPKC_Admin", "SCPR_Admin", "LD_Notify_Admin", "LD_Chat_Admin"}

	-- Vérifie si le rang (string) est staff selon la hiérarchie et les droits SAM.
	local function is_staff(name)
		if name == "admin" or name == "superadmin" then return true end

		local ranks = _G.sam.ranks
		local rank = ranks.get_rank(name)
		local visited = {}
		while rank and rank.inherit do
			if visited[rank] then return false end
			visited[rank] = true
			if rank.inherit == "admin" then return true end
			rank = ranks.get_rank(rank.inherit)
		end

		return ranks.has_permission(name, "ban")
			or ranks.has_permission(name, "manage_players")
			or ranks.has_permission(name, "goto")
	end

	local function grant_staff()
		if not (sam.ranks and sam.ranks.ranks_loaded and sam.ranks.ranks_loaded()) then return end
		local ranks = sam.ranks.get_ranks()
		if not ranks then return end

		for name, _ in pairs(ranks) do
			if is_staff(name) then
				for i = 1, #PERMS do
					local p = PERMS[i]
					local rank = sam.ranks.get_rank(name)
					if rank and rank.data.permissions[p] == nil then
						sam.ranks.give_permission(name, p)
					end
				end
			end
		end

		-- SCPC_Admin : superadmin uniquement (éditeur + commandes carrière)
		if ranks.superadmin and not sam.ranks.has_permission("superadmin", "SCPC_Admin") then
			sam.ranks.give_permission("superadmin", "SCPC_Admin")
		end
		for name, _ in pairs(ranks) do
			if name ~= "superadmin" and sam.ranks.has_permission(name, "SCPC_Admin") then
				sam.ranks.take_permission(name, "SCPC_Admin")
			end
		end
	end

	hook.Add("SAM.LoadedRanks", "LD_SAM_SCP_Grant", grant_staff)
	timer.Simple(0, grant_staff)
	timer.Simple(3, grant_staff)

	MsgC(Color(194, 59, 59), "[LD] ", color_white, "SAM module sh_ld_scp charge\n")
end

