-- oink.industries
-- lua source: @paradox/gamemode/librairies/utils/cl_notifs.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:ParadoxNotify(str, kind, length, ...)
if not kind or kind < 0 or kind > 4 then kind = 1 end
local uid = Paradox.UID:GetUniqueByStr("Lang", str)
hook.Run("AddNotify", uid and Paradox.L(str, ...) or str, kind, length or 4)
end

local noticeKinds = {
[NOTIFY_GENERIC] = "info",
[NOTIFY_ERROR] = "danger",
[NOTIFY_UNDO] = "info",
[NOTIFY_HINT] = "warning",
[NOTIFY_CLEANUP] = "success"
}

function GM:AddNotify(str, kind, length)
local ui = Paradox.UI

if ui and ui.Toast and ui.IsGlobalSkinEnabled and ui.IsGlobalSkinEnabled() then
ui.Toast(noticeKinds[kind], nil, str, length)

return
end

notification.AddLegacy(str, kind, length)
end

net.Receive("Paradox:Notify", function()
local str
if net.ReadBool() then
local uid, args = net.ReadUInt(12), {}
for index = 1, net.ReadUInt(8) do args[index] = net.ReadString() end
str = Paradox.L(uid, unpack(args))
else
str = net.ReadString()
end
hook.Run("AddNotify", str, net.ReadUInt(3), net.ReadFloat())
end)

