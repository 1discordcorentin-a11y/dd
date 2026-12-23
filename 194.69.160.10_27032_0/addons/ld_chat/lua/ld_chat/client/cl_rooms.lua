-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_rooms.lua
-- LD Chat · client PM rooms / tabs state
LD_Chat = LD_Chat or {}

local NET = LD_Chat.NET
local UI = _G.LDUI

LD_Chat.Rooms = LD_Chat.Rooms or {} -- [id] = { id, creator, players, unread, label, accent }
LD_Chat.ActiveChannel = LD_Chat.ActiveChannel or "general"

-- Preset swatches (picker) + default accent if none synced yet
LD_Chat.RoomPalette = {
	Color(196, 168, 140), -- gold
	Color(59, 111, 160),  -- blue
	Color(63, 158, 110),  -- green
	Color(212, 160, 23),  -- amber
	Color(63, 168, 160),  -- teal
	Color(210, 110, 36),  -- orange
	Color(160, 100, 180), -- violet
	Color(176, 176, 184), -- silver
	Color(160, 36, 42),   -- crimson
	Color(90, 140, 200),  -- sky
	Color(194, 59, 59),   -- red
	Color(236, 234, 230), -- light
}

local function defaultAccent(id)
	local pal = LD_Chat.RoomPalette
	return pal[((tonumber(id) or 1) - 1) % #pal + 1]
end

function LD_Chat.SetRoomAccent(id, r, g, b)
	id = tonumber(id)
	if not id then return end
	local room = LD_Chat.Rooms[id] or { id = id, players = {}, unread = 0, label = "Groupe #" .. id }
	LD_Chat.Rooms[id] = room
	r = math.Clamp(math.floor(tonumber(r) or 196), 0, 255)
	g = math.Clamp(math.floor(tonumber(g) or 168), 0, 255)
	b = math.Clamp(math.floor(tonumber(b) or 140), 0, 255)
	room.colorR, room.colorG, room.colorB = r, g, b
	room.accent = Color(r, g, b)
	return room.accent
end

function LD_Chat.GetRoomAccent(id)
	id = tonumber(id) or 1
	local room = LD_Chat.Rooms[id]
	if room and room.accent then return room.accent end
	if room and room.colorR then
		room.accent = Color(room.colorR, room.colorG or 168, room.colorB or 140)
		return room.accent
	end
	local col = defaultAccent(id)
	if room then room.accent = col end
	return col
end

function LD_Chat.RoomChannel(id)
	return "pm:" .. tostring(id)
end

function LD_Chat.ParseRoomId(channel)
	local id = string.match(channel or "", "^pm:(%d+)$")
	return id and tonumber(id) or nil
end

function LD_Chat.GetRoom(id)
	return LD_Chat.Rooms[tonumber(id)]
end

function LD_Chat.GetRoomTagLabel(id)
	local room = LD_Chat.GetRoom(id)
	local label = room and room.label or ("Groupe #" .. tostring(id))
	label = string.Trim(tostring(label or ""))
	if label == "" then label = "Groupe #" .. tostring(id) end
	if #label > 18 then
		label = string.sub(label, 1, 17) .. "…"
	end
	return "[" .. label .. "]"
end

function LD_Chat.SetActiveChannel(channel)
	if channel == "dept" and not LD_Chat.GetDepartmentCategory(LocalPlayer()) then channel = "general" end
	LD_Chat.ActiveChannel = channel or "general"
	local rid = LD_Chat.ParseRoomId(channel)
	if rid and LD_Chat.Rooms[rid] then
		LD_Chat.Rooms[rid].unread = 0
	end
	hook.Run("LD_Chat_ChannelChanged", LD_Chat.ActiveChannel)
end

function LD_Chat.CreatePM()
	if LD_Chat.ServerCfg and LD_Chat.ServerCfg.EnablePM == false then
		if UI and UI.Toast then UI.Toast("PM desactives", "warn", 2) end
		return
	end
	net.Start(NET.PM_CREATE)
	net.SendToServer()
end

function LD_Chat.InviteToPM(roomId, target)
	if not IsValid(target) then return end
	net.Start(NET.PM_INVITE)
	net.WriteUInt(roomId, 16)
	net.WriteEntity(target)
	net.SendToServer()
end

function LD_Chat.JoinPM(roomId)
	net.Start(NET.PM_JOIN)
	net.WriteUInt(roomId, 16)
	net.SendToServer()
end

function LD_Chat.LeavePM(roomId)
	net.Start(NET.PM_LEAVE)
	net.WriteUInt(roomId, 16)
	net.SendToServer()
end

function LD_Chat.KickFromPM(roomId, target)
	net.Start(NET.PM_KICK)
	net.WriteUInt(roomId, 16)
	net.WriteEntity(target)
	net.SendToServer()
end

function LD_Chat.RenamePM(roomId, label)
	label = string.Trim(tostring(label or ""))
	if label == "" then return end
	net.Start(NET.PM_RENAME)
	net.WriteUInt(roomId, 16)
	net.WriteString(string.sub(label, 1, 24))
	net.SendToServer()
end

function LD_Chat.SetPMColor(roomId, r, g, b)
	roomId = tonumber(roomId)
	if not roomId then return end
	LD_Chat.SetRoomAccent(roomId, r, g, b)
	net.Start(NET.PM_COLOR)
	net.WriteUInt(roomId, 16)
	net.WriteUInt(math.Clamp(math.floor(tonumber(r) or 0), 0, 255), 8)
	net.WriteUInt(math.Clamp(math.floor(tonumber(g) or 0), 0, 255), 8)
	net.WriteUInt(math.Clamp(math.floor(tonumber(b) or 0), 0, 255), 8)
	net.SendToServer()
end

function LD_Chat.SendPM(roomId, text, kind, replyTo)
	net.Start(NET.PM_MSG)
	net.WriteUInt(roomId, 16)
	net.WriteString(kind or "chat")
	net.WriteString(text or "")
	net.WriteString(replyTo or "")
	net.SendToServer()
end

local function ensureRoom(id)
	id = tonumber(id)
	LD_Chat.Rooms[id] = LD_Chat.Rooms[id] or {
		id = id,
		creator = NULL,
		players = {},
		unread = 0,
		label = "Groupe #" .. id,
	}
	local room = LD_Chat.Rooms[id]
	if not room.accent then
		if room.colorR then
			room.accent = Color(room.colorR, room.colorG or 168, room.colorB or 140)
		else
			room.accent = defaultAccent(id)
		end
	end
	LD_Chat.ByChannel[LD_Chat.RoomChannel(id)] = LD_Chat.ByChannel[LD_Chat.RoomChannel(id)] or {}
	return room
end

net.Receive(NET.PM_NOTIFY, function()
	local id = net.ReadUInt(16)
	local action = net.ReadString()
	local extra = net.ReadString()

	if action == "create" or action == "join" then
		local room = ensureRoom(id)
		if not room.label or room.label == "" then
			room.label = "Groupe #" .. id
		end
		LD_Chat.SetActiveChannel(LD_Chat.RoomChannel(id))
		hook.Run("LD_Chat_RoomsChanged")
		if action == "create" then
			timer.Simple(0.05, function()
				if LD_Chat.OpenInvitePopover then
					LD_Chat.OpenInvitePopover(id)
				else
					LD_Chat.OpenInviteMenu(id)
				end
				if UI and UI.Toast then UI.Toast("Choisis qui inviter dans le groupe", "info", 3) end
			end)
		end
	elseif action == "rename" then
		local room = ensureRoom(id)
		if extra ~= "" then room.label = extra end
		hook.Run("LD_Chat_RoomsChanged")
	elseif action == "color" then
		local room = ensureRoom(id)
		local r, g, b = string.match(extra or "", "^(%d+),(%d+),(%d+)$")
		if r then
			LD_Chat.SetRoomAccent(id, r, g, b)
		end
		hook.Run("LD_Chat_RoomsChanged")
	elseif action == "leave_self" or action == "kicked" then
		LD_Chat.Rooms[id] = nil
		if LD_Chat.ActiveChannel == LD_Chat.RoomChannel(id) then
			LD_Chat.SetActiveChannel("general")
		end
		hook.Run("LD_Chat_RoomsChanged")
		if action == "kicked" and UI and UI.Toast then
			UI.Toast("Expulse de la salle PM", "warn", 3)
		end
	elseif action == "joined" or action == "left" or action == "kicked_other" then
		hook.Run("LD_Chat_RoomsChanged")
		if LD_Chat.PushMessage then
			LD_Chat.PushMessage({
				id = LD_Chat.NewMessageId(),
				channel = LD_Chat.RoomChannel(id),
				authorEnt = NULL,
				authorName = "SYSTEM",
				authorSteam = "",
				usergroup = "",
				title = "",
				text = (extra ~= "" and (extra .. " ") or "") .. action,
				replyTo = "",
				replyPreview = "",
				stamp = os.time(),
				kind = "system",
				teamChat = false,
			})
		end
	end
end)

net.Receive(NET.PM_ROSTER, function()
	local id = net.ReadUInt(16)
	local creator = net.ReadEntity()
	local label = net.ReadString()
	local cr = net.ReadUInt(8)
	local cg = net.ReadUInt(8)
	local cb = net.ReadUInt(8)
	local count = net.ReadUInt(8)
	local players = {}
	for _ = 1, count do
		players[#players + 1] = net.ReadEntity()
	end
	local room = ensureRoom(id)
	room.creator = creator
	room.players = players
	LD_Chat.SetRoomAccent(id, cr, cg, cb)
	if label ~= "" then
		room.label = label
	elseif not room.label or room.label == "" then
		room.label = "Groupe #" .. id
	end
	hook.Run("LD_Chat_RoomsChanged")
end)

net.Receive(NET.PM_INVITE, function()
	local id = net.ReadUInt(16)
	local from = net.ReadEntity()
	local name = IsValid(from) and from:Nick() or "?"

	if UI and UI.Confirm then
		local dummy = vgui.GetWorldPanel()
		UI.Confirm(dummy, "Invitation PM", name .. " vous invite dans une salle privee.", function()
			LD_Chat.JoinPM(id)
		end, nil, "Rejoindre")
	else
		Derma_Query(
			name .. " vous invite dans une salle privee.",
			"Invitation PM",
			"Rejoindre", function() LD_Chat.JoinPM(id) end,
			"Refuser", function() end
		)
	end
end)

-- Mark unread when message arrives on inactive PM channel
hook.Add("LD_Chat_Message", "LD_Chat_PMUnread", function(msg)
	local rid = LD_Chat.ParseRoomId(msg.channel)
	if not rid then return end
	local room = ensureRoom(rid)
	if LD_Chat.ActiveChannel ~= msg.channel and not (LD_Chat.IsOpen and LD_Chat.IsOpen()) then
		room.unread = (room.unread or 0) + 1
		hook.Run("LD_Chat_RoomsChanged")
	elseif LD_Chat.ActiveChannel ~= msg.channel then
		room.unread = (room.unread or 0) + 1
		hook.Run("LD_Chat_RoomsChanged")
	end
end)

function LD_Chat.OpenInviteMenu(roomId)
	if LD_Chat.OpenInvitePopover then
		LD_Chat.OpenInvitePopover(roomId)
		return
	end
	-- fallback si shell pas charge
	local menu = DermaMenu()
	for _, ply in ipairs(player.GetHumans()) do
		if ply ~= LocalPlayer() then
			menu:AddOption(ply:Nick(), function()
				LD_Chat.InviteToPM(roomId, ply)
			end)
		end
	end
	menu:Open()
end

function LD_Chat.OpenRoomMenu(roomId)
	-- deprecated: actions groupe via barre d'outils LDUI
	LD_Chat.OpenInviteMenu(roomId)
end

