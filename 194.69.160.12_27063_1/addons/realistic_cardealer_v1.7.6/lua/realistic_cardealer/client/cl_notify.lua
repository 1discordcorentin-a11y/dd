-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/realistic_cardealer/client/cl_notify.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

--[[ LBDH (11/11) : les messages du concessionnaire passent par les notifications de LimuleLib v3 (pilules en haut
     à droite, son et durée de la lib), dans le parc comme ailleurs. Le bandeau violet en biais d'origine et les
     bulles du parc sont retirés. Sans la lib : la notification du jeu.
     RCD.Notification garde sa signature (temps, texte) : la centaine d'appels du RCD n'a pas changé. ]]

RCD.Notify = RCD.Notify or {}

function RCD.Notification(time, msg)
    local P = RCD.Parc
    if P and P.Notifier then P.Notifier(msg, time) return end
    notification.AddLegacy(tostring(msg or ""), NOTIFY_GENERIC, time or 5)
end

-- Repli du serveur quand LimuleLib n'y est pas prête (sv_core.lua, PLAYER:RCDNotification)
net.Receive("RCD:Notification", function()
    local time = net.ReadUInt(3)
    local msg = net.ReadString()
    RCD.Notification(time, msg)
end)

