-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_notifications.lua










local FW = ForestWorks
local D = FW.D

FW.Notifications = FW.Notifications or {}
local N = FW.Notifications

N.List = N.List or {}

local KIND_GOOD, KIND_BAD = 1, 2
local GENRES = { [0] = "info", [1] = "succes", [2] = "erreur" }

local STYLES = {
	[0] = { color = D.MENTHE, icon = "ui_info" },
	[1] = { color = D.VALIDE, icon = "ui_check" },
	[2] = { color = D.CORAIL, icon = "ui_cross" },
}

local HOOK = "ForestWorks.Notifications"


local function pileKaven()
	local K = KvnNotif
	if not K or not isfunction(K.Legacy) then return nil end

	local cv = GetConVar("kvn_notifs")
	if cv and not cv:GetBool() then return nil end

	return K
end

local dessiner

function N.Add(kind, text)
	text = tostring(text or "")
	if text == "" then return end

	local K = pileKaven()

	if K then


		local colle = string.gsub(text, "(%d) (%d)", "%1\194\160%2")
		colle = string.gsub(colle, "(%d) ([%$%%])", "%1\194\160%2")

		local carte = K.Legacy(colle, kind == KIND_BAD and 1 or 0)
		if istable(carte) and kind == KIND_GOOD and carte.genre == "info" then carte.genre = GENRES[KIND_GOOD] end

		return
	end

	local now = RealTime()
	local list = N.List
	local last = list[#list]


	if last and last.text == text and last.kind == kind then
		last.expires = now + FW.Config.UI.NotifyTime

		return
	end

	list[#list + 1] = { kind = kind, text = text, born = now, expires = now + FW.Config.UI.NotifyTime }

	while #list > FW.Config.UI.MaxNotifications do table.remove(list, 1) end

	hook.Add("DrawOverlay", HOOK, dessiner)

	local sound = FW.Sound(kind == KIND_BAD and "Error" or "Notify")
	if sound then surface.PlaySound(sound) end
end

net.Receive("ForestWorks.Notify", function()
	local kind = net.ReadUInt(2)
	local text = net.ReadString()

	N.Add(kind, text)
end)


function dessiner()
	local list = N.List
	local now = RealTime()

	for index = #list, 1, -1 do
		if list[index].expires <= now then table.remove(list, index) end
	end

	if #list == 0 then
		hook.Remove("DrawOverlay", HOOK)
		return
	end

	if gui.IsGameUIVisible() then return end

	local UI = FW.UI
	local s = UI.Scale
	local width = math.min(ScrW() - s(24), s(320))
	local x, y = ScrW() - width - s(24), s(184)
	local Z = KAVEN and KAVEN.Zones

	for _, item in ipairs(list) do
		local style = STYLES[item.kind] or STYLES[0]
		local lines = UI.Wrap(item.text, "FW.Small", width - s(70), 4)
		local lineHeight = s(20)
		local height = math.max(s(56), #lines * lineHeight + s(26))
		local visible = math.Clamp(math.min((now - item.born) / 0.22, (item.expires - now) / 0.3), 0, 1)
		local e = 1 - (1 - visible) ^ 3
		local left = x + (1 - e) * s(24)

		if Z and Z.Sous then y = Z.Sous("fw_notif", x, y, width, height, Z.RANG and Z.RANG.notifs or 20, s(10)) end

		D.Fondu = e
		D.Ombre(left, y, width, height, "carte", 140)
		D.Boite(left, y, width, height, s(UI.R_CARD), D.PROFOND, 250)
		D.Filet(left, y, width, height, s(UI.R_CARD), D.MENTHE, 40)

		local badge = s(32)
		D.Boite(left + s(14), y + (height - badge) / 2, badge, badge, badge / 2, style.color, 46)
		UI.Icon(style.icon, left + s(14) + s(8), y + (height - s(16)) / 2, s(16), style.color)

		local top = y + (height - #lines * lineHeight) / 2

		for index, line in ipairs(lines) do
			UI.Text(line, "FW.Small", left + s(58), top + (index - 1) * lineHeight, UI.Color("Text"))
		end

		D.Fondu = 1
		y = y + height + s(10)
	end
end


if #N.List > 0 then hook.Add("DrawOverlay", HOOK, dessiner) else hook.Remove("DrawOverlay", HOOK) end

