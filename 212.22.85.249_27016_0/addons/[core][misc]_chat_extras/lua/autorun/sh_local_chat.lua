-- oink.industries
-- lua source: addons/[core][misc]_chat_extras/lua/autorun/sh_local_chat.lua
if not CustomChat then
	return
end

if CLIENT then
	local function addChan()
		CustomChat:CreateCustomChannel(
			"local",
			"Локальный чат (чат с игроками поблизости)",
			"icon16/transmit.png"
		)
	end

	hook.Add("OnPlayerChat", "CustomChat_LocalChat", function(ply, text, teamChat, isDead)
		local msg = CustomChat.lastReceivedMessage

		if not msg then
			return
		end

		if msg.channel ~= "local" then
			return
		end

		chat.AddText(
			Color(150, 150, 150),
			":signal_strength: (Локальный чат) ",
			ply,
			Color(255, 255, 255),
			": ",
			text
		)

		return true
	end)

	if GAMEMODE then
		addChan()
	else
		hook.Add("InitPostEntity", "CustomChat_LocalChat_AddChannel", addChan)
	end
else -- SERVER
	local custom_chat_local_dist = CreateConVar("custom_chat_local_dist", "300", FCVAR_ARCHIVE)
	local custom_chat_local_check_vis = CreateConVar("custom_chat_check_vis", "1", FCVAR_ARCHIVE)

	local VIS_HULL_MINS = Vector(-4, -4, -4)
	local VIS_HULL_MAXS = Vector(4, 4, 4)

	---@param listener Player
	---@param speaker Player
	---@param chan string
	hook.Add("PlayerCanSeePlayersChat", "CustomChat_LocalChat", function(_, _, listener, speaker, chan)
		if chan ~= "local" then
			return
		end

		if speaker == listener then
			return true
		end

		local dist = listener:GetPos():Distance(speaker:GetPos())

		if dist > custom_chat_local_dist:GetFloat() then
			return false
		end

		if custom_chat_local_check_vis:GetBool() then
			local tr = util.TraceHull({
				start = speaker:GetShootPos(),
				endpos = listener:GetShootPos(),
				filter = speaker,
				mins = VIS_HULL_MINS,
				maxs = VIS_HULL_MAXS,
			})

			if tr.Entity ~= listener then
				return false
			end
		end

		return true
	end)
end

