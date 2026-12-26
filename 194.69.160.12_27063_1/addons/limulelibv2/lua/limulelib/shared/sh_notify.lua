-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_notify.lua
--[[ LimuleLib v2 — notifications (API partagée).
     LimuleLib.Notify(ply, text, type, duration) :
       - serveur : envoie au joueur (nil = broadcast)
       - client  : affiche directement (voir client/cl_notifications). ]]

LimuleLib = LimuleLib or {}

LIMULE_NOTIFY_SUCCESS = 0
LIMULE_NOTIFY_ERROR   = 1
LIMULE_NOTIFY_INFO    = 2
LIMULE_NOTIFY_WARNING = 3
LIMULE_NOTIFY_LOADING = 4
LIMULE_NOTIFY_SAVED   = 5
LIMULE_NOTIFY_GENERIC = 6

if SERVER then
    util.AddNetworkString("LimuleLib_Notify")
end

function LimuleLib.Notify(ply, text, notifType, duration)
    if SERVER then
        net.Start("LimuleLib_Notify")
            net.WriteString(text or "")
            net.WriteUInt(notifType or LIMULE_NOTIFY_INFO, 3)
            net.WriteUInt(duration or 5, 8)
        if IsValid(ply) then net.Send(ply) else net.Broadcast() end
    else
        LimuleLib.AddNotification(text, notifType, duration)
    end
end

