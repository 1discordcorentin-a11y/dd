-- oink.industries
-- lua source: addons/ld_chat/lua/sam/modules/sh_ld_chat.lua
-- SAM · ld_chat (config tags / titres / reglages)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Chat_Manage")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Chat_Manage", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_chat_settings") then
	return
end

command.set_category("LockDown")

command.new("ld_chat_settings")
	:Aliases("ld_chat_config")
	:SetPermission("LD_Chat_Manage", "superadmin")
	:Help("Ouvre le panneau de configuration ld_chat (tags, options)")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		ply:SendLua([[RunConsoleCommand("ld_chat_settings")]])
	end)
:End()

command.new("ld_chat_settitle")
	:SetPermission("LD_Chat_Manage", "superadmin")
	:AddArg("player", { single_target = true })
	:AddArg("text", { hint = "titre (vide = retirer)", optional = true, default = "" })
	:GetRestArgs()
	:Help("Definit le titre chat affiche d'un joueur")
	:OnExecute(function(ply, targets, title)
		if not SERVER then return end
		local target = targets and targets[1]
		if not IsValid(target) then
			if IsValid(ply) then ply:ChatPrint("[ld_chat] Joueur introuvable.") end
			return
		end
		title = string.sub(string.Trim(tostring(title or "")), 1, 48)
		target:SetNW2String("ld_chat_title", title)
		local sid = sql.SQLStr(target:SteamID())
		if title == "" then
			sql.Query("DELETE FROM ld_chat_players WHERE steamID=" .. sid)
		else
			local exists = sql.Query("SELECT steamID FROM ld_chat_players WHERE steamID=" .. sid)
			if exists then
				sql.Query(string.format(
					"UPDATE ld_chat_players SET title=%s WHERE steamID=%s",
					sql.SQLStr(title), sid
				))
			else
				sql.Query(string.format(
					"INSERT INTO ld_chat_players(steamID, title) VALUES(%s, %s)",
					sid, sql.SQLStr(title)
				))
			end
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a change le titre chat de {T}.", {
				A = ply, T = { target },
			})
		end
	end)
:End()

