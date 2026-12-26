-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/sam_nayte_ban.lua
timer.Simple(10, function()
	local cooldownTime = 60

	-- Cooldown 60s anti-spam ban/kick : les grades staff qui peuvent ban/kick,
	-- SAUF la direction (superadmin/Fondateur, developpeur, super_admin).
	local cooldownGroups = {
		["helpeur"]        = true,
		["moderateur"]     = true,
		["administrateur"] = true,
		["admin"]          = true,
	}

	local protectedSteamID = {
		["STEAM_0:1:155823388"] = true, -- Ryunino 
		["STEAM_0:1:701342240"] = true, -- Rami
		["STEAM_0:1:431487245"] = true, -- Panpito 
	}

	local sam, command, language = sam, sam.command, sam.language

	command.new("kick")
		:SetPermission("kick", "admin")
		:AddArg("player", {single_target = true})
		:AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})
		:GetRestArgs()
		:Help("kick_help")
		:OnExecute(function(ply, targets, reason)
			if cooldownGroups[string.lower(ply:GetUserGroup() or "")] and ply.M_nLastKick then
				if ply.M_nLastKick > os.time() then
					sam.player.send_message(ply, "Tu dois attendre avant de ré utiliser la commande ban ou kick.")
					return
				end
			end

			ply.M_nLastKick = os.time() + cooldownTime

			local target = targets[1]
			target:Kick(reason)

			sam.player.send_message(nil, "kick", {
				A = ply, T = target:Name(), V = reason
			})
		end)
	:End()

	command.new("ban")
		:SetPermission("ban", "admin")
		:AddArg("player", {single_target = true})
		:AddArg("length", {optional = true, default = 0})
		:AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})
		:GetRestArgs()
		:Help("ban_help")
		:OnExecute(function(ply, targets, length, reason)
			if cooldownGroups[string.lower(ply:GetUserGroup() or "")] and ply.M_nLastKick then
				if ply.M_nLastKick > os.time() then
					sam.player.send_message(ply, "Tu dois attendre avant de ré utiliser la commande ban ou kick.")
					return
				end
			end

			if ply:GetBanLimit() ~= 0 then
				if length == 0 then
					length = ply:GetBanLimit()
				else
					length = math.Clamp(length, 1, ply:GetBanLimit())
				end
			end

			local target = targets[1]

			if protectedSteamID[target:SteamID()] then
				ply:sam_ban(0, "А essayer de ban un steamid protégé (" .. target:SteamID() .. ")" , "Console")
				return
			end

			ply.M_nLastKick = os.time() + cooldownTime

			target:sam_ban(length, reason, ply:SteamID())

			sam.player.send_message(nil, "ban", {
				A = ply, T = target:Name(), V = sam.format_length(length), V_2 = reason
			})
		end)
	:End()

	command.new("banid")
		:SetPermission("banid", "admin")
		:AddArg("steamid")
		:AddArg("length", {optional = true, default = 0})
		:AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})
		:GetRestArgs()
		:Help("banid_help")
		:OnExecute(function(ply, promise, length, reason)
			if cooldownGroups[string.lower(ply:GetUserGroup() or "")] and ply.M_nLastKick then
				if ply.M_nLastKick > os.time() then
					sam.player.send_message(ply, "Tu dois attendre avant de ré utiliser la commande ban ou kick.")
					return
				end
			end

			local a_steamid, a_name, a_ban_limit = ply:SteamID(), ply:Name(), ply:GetBanLimit()

			promise:done(function(data)
				local steamid, target = data[1], data[2]

				if a_ban_limit ~= 0 then
					if length == 0 then
						length = a_ban_limit
					else
						length = math.Clamp(length, 1, a_ban_limit)
					end
				end

				if protectedSteamID[steamid] then
					ply:sam_ban(0, "А essayer de ban un steamid protégé (" .. steamid .. ")" , "Console")
					return
				end

				ply.M_nLastKick = os.time() + cooldownTime

				if target then
					target:sam_ban(length, reason, a_steamid)

					sam.player.send_message(nil, "ban", {
						A = a_name, T = target:Name(), V = sam.format_length(length), V_2 = reason
					})
				else
					sam.player.ban_id(steamid, length, reason, a_steamid)

					sam.player.send_message(nil, "banid", {
						A = a_name, T = steamid, V = sam.format_length(length), V_2 = reason
					})
				end
			end)
		end)
	:End()
end)
