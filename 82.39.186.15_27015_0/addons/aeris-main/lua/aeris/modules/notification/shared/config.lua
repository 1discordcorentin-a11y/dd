-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/notification/shared/config.lua
Aeris.Notifications = Aeris.Notifications or {}
Aeris.Notifications.Config = {
	Top = 368,
	Bottom = 540,
	Right = 40,
	Gap = 8,
	MinWidth = 220,
	MaxWidth = 420,
	TicketShift = 334,
	DefaultDuration = 4,
	MinDuration = 4,
	MaxDuration = 10,
	Volume = 0.3
}

if SERVER then
    util.AddNetworkString("Aeris.Notifications.Add")

    local meta = FindMetaTable("Player")
    function meta:Notification(text, ntype, length)
        if not IsValid(self) then return end
        ntype = ntype or 1
        length = length or 4
        net.Start("Aeris.Notifications.Add")
        net.WriteString(text)
        net.WriteUInt(ntype, 8)
        net.WriteUInt(length, 32)
        net.Send(self)
    end
end

local function DisplayNotify(msg)
	local txt = msg:ReadString()
	GAMEMODE:AddNotify(txt, msg:ReadShort(), msg:ReadLong())
end
usermessage.Hook("_Notify", DisplayNotify)

