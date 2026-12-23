-- oink.industries
-- lua source: addons/darkrpmodification/lua/autorun/client/cl_ld_addnotify_polyfill.lua
--[[---------------------------------------------------------------------------
	Polyfill précoce AddNotify (autorun client)
	Contourne l'absence de gamemodes/sandbox sur le dedicated server.
---------------------------------------------------------------------------]]

if SERVER then
	AddCSLuaFile()
	return
end

local function ensureAddNotify()
	local gm = GAMEMODE or GM
	if not gm then return false end
	if gm.AddNotify then return true end

	function gm:AddNotify(text, typ, length)
		text = tostring(text or "")
		typ = tonumber(typ) or 0
		length = tonumber(length) or 4

		if notification and notification.AddLegacy then
			local ntype = NOTIFY_GENERIC or 0
			if typ == 1 then ntype = NOTIFY_ERROR or 1
			elseif typ == 2 then ntype = NOTIFY_HINT or 3
			elseif typ == 3 then ntype = NOTIFY_UNDO or 2
			elseif typ == 4 then ntype = NOTIFY_CLEANUP or 4
			end
			notification.AddLegacy(text, ntype, length)
		else
			chat.AddText(Color(255, 80, 80), "[DarkRP] ", color_white, text)
		end
	end

	gm.IsSandboxDerived = true
	return true
end

local function safeNotifyHook(msg)
	local txt = msg:ReadString()
	local typ = msg:ReadShort()
	local len = msg:ReadLong()

	ensureAddNotify()
	local gm = GAMEMODE or GM
	if gm and gm.AddNotify then
		gm:AddNotify(txt, typ, len)
	elseif notification and notification.AddLegacy then
		notification.AddLegacy(tostring(txt), NOTIFY_GENERIC or 0, tonumber(len) or 4)
	end

	local snd = (gm and gm.Config and gm.Config.notificationSound) or "buttons/lightswitch2.wav"
	pcall(surface.PlaySound, snd)
	MsgC(Color(255, 20, 20), "[DarkRP] ", Color(200, 200, 200), tostring(txt), "\n")
end

-- Installe dès que possible et ré-hook le usermessage DarkRP
local function arm()
	ensureAddNotify()
	usermessage.Hook("_Notify", safeNotifyHook)
end

hook.Add("Initialize", "LD_EarlyAddNotify", arm)
hook.Add("InitPostEntity", "LD_EarlyAddNotify", arm)
for _, t in ipairs({ 0, 0.5, 1, 2, 5 }) do
	timer.Simple(t, arm)
end

