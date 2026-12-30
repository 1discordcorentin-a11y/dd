-- oink.industries
-- lua source: addons/[core][misc]_chat_extras/lua/autorun/client/cl_chat_extras.lua
local chat_enable_extras = CreateClientConVar("chat_enable_extras", "1", true, false)
local chat_sound = CreateClientConVar("chat_sound", "HudChat.Message", true, false)
local chat_nearby = CreateClientConVar("chat_nearby", "1", true, false)
local chat_nearby_sound = CreateClientConVar("chat_nearby_sound", "friends/message.wav", true, false)
local chat_nearby_dist = CreateClientConVar("chat_nearby_dist", "300", true, false)
local chat_nearby_flash_window = CreateClientConVar("chat_nearby_flash_window", "0", true, false)
local chat_mention_tags = CreateClientConVar(
	"chat_mention_tags",
	"",
	true,
	false,
	"Теги разделенные запятой по которым ищется текст для особого звука"
)
local chat_mention_my_nick = CreateClientConVar("chat_mention_my_nick", "1", true, false)
local chat_mention_sound = CreateClientConVar("chat_mention_sound", "friends/friend_join.wav", true, false)
local chat_mention_flash_window = CreateClientConVar("chat_mention_flash_window", "1", true, false)
local chat_missed_notifier = CreateClientConVar("chat_missed_notifier", "1", true, false)

---@class ChatExtras.Miss
---@field From { Player: Player, Nick: string }
---@field Message string
---@field Type "nearby"|"mention_tag"|"mention_me"

---@type ChatExtras.Miss[]
local missed = {}

---@param from Player
---@param msg string
---@param t "nearby"|"mention_tag"|"mention_me"
local function tryPushMissed(from, msg, t)
	if system.HasFocus() then
		return
	end

	table.insert(missed, { From = { Player = from, Nick = from:Nick() }, Message = msg, Type = t })
end

---@param chatter Player
---@param text string
hook.Add("OnPlayerChat", "ChatSound", function(_, chatter, text)
	if not chat_enable_extras:GetBool() then
		return
	end

	local lp = LocalPlayer()

	if not IsValid(lp) then
		return
	end

	local snd

	if lp == chatter then
		snd = chat_sound:GetString()
	else
		local nearby = IsValid(chatter)
			and chat_nearby:GetBool()
			and (lp:GetPos():Distance(chatter:GetPos())) < chat_nearby_dist:GetFloat()

		---@type boolean, boolean
		local mentionTag, mentionMe

		if chat_mention_my_nick:GetBool() and string.find(text, lp:Nick()) then
			mentionMe = true
		elseif chat_mention_tags:GetString() ~= "" then
			local tags = chat_mention_tags:GetString():Split(",")

			for _, tag in ipairs(tags) do
				if string.find(text, tag) then
					mentionTag = true

					break
				end
			end
		end

		if mentionMe or mentionTag then
			snd = chat_mention_sound:GetString()

			if chat_mention_flash_window:GetBool() then
				system.FlashWindow()
			end
		elseif nearby then
			snd = chat_nearby_sound:GetString()

			if chat_nearby_flash_window:GetBool() then
				system.FlashWindow()
			end
		else
			snd = chat_sound:GetString()
		end

		if mentionMe then
			tryPushMissed(chatter, text, "mention_me")
		elseif mentionTag then
			tryPushMissed(chatter, text, "mention_tag")
		elseif nearby then
			tryPushMissed(chatter, text, "nearby")
		end
	end

	EmitSound(snd, vector_origin, -1)
end, POST_HOOK)

---@param focused boolean
local function onFocusChanged(focused)
	if not focused or #missed == 0 then
		return
	end

	surface.PlaySound(string.format("garrysmod/save_load%d.wav", math.random(1, 4)))

	local msg = {
		Color(255, 0, 0),
		"\n\nПока вы отходили вы пропустили...",
	}

	for _, miss in ipairs(missed) do
		---@cast miss ChatExtras.Miss

		---@type string, Color
		local t, clr

		if miss.Type == "nearby" then
			t = "Сообщение рядом"
			clr = Color(255, 200, 90)
		elseif miss.Type == "mention_tag" then
			t = "Сообщение с тегом"
			clr = Color(100, 175, 255)
		elseif miss.Type == "mention_me" then
			t = "Упоминание вас"
			clr = Color(90, 255, 120)
		end

		table.Add(msg, {
			"\n",
			clr,
			t,
			color_white,
			" от ",
			IsValid(miss.From.Player) and miss.From.Player or miss.From.Nick .. " (вышел)",
			color_white,
			": " .. miss.Message,
		})
	end

	table.insert(msg, "\n")

	chat.AddText(unpack(msg))

	missed = {}
end

do
	local wasFocused = system.HasFocus()

	timer.Create("ChatExtras_GameFocusWatcher", 1, 0, function()
		if not chat_missed_notifier:GetBool() then
			return
		end

		local nowFocus = system.HasFocus()

		if nowFocus ~= wasFocused then
			onFocusChanged(nowFocus)
		end

		wasFocused = nowFocus
	end)
end

