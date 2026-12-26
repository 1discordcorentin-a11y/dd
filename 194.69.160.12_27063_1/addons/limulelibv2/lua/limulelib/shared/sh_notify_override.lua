-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_notify_override.lua
--[[ LimuleLib v2 — écrase les notifications par défaut vers le système LimuleLib.
     Côté client on remplace `notification.AddLegacy` : ça capte les notifs GMod
     ET l'affichage DarkRP (DarkRP.notify passe par AddLegacy à l'arrivée). C'est
     donc par joueur, activable via le réglage "Interface" (LimuleLib.SetNotifyOverride).
     Le mapping type est lu à l'appel (pas de souci d'ordre de chargement). ]]

LimuleLib = LimuleLib or {}

if not CLIENT then return end

local function mapType(t)
    if t == NOTIFY_ERROR then return LIMULE_NOTIFY_ERROR end
    if t == NOTIFY_UNDO or t == NOTIFY_CLEANUP then return LIMULE_NOTIFY_GENERIC end
    return LIMULE_NOTIFY_INFO -- GENERIC, HINT, défaut
end

local original -- notification.AddLegacy d'origine (sauvegardée avant remplacement)

-- Active (true) l'override des notifs par défaut, ou le restaure (false).
function LimuleLib.SetNotifyOverride(on)
    if not notification then return end
    if on then
        original = original or notification.AddLegacy
        notification.AddLegacy = function(text, notifType, length)
            LimuleLib.AddNotification(tostring(text), mapType(notifType), length or 5)
        end
    elseif original then
        notification.AddLegacy = original
    end
end

-- Actif par défaut ; le réglage client (onglet Interface) applique la valeur
-- sauvegardée au chargement et pilote ensuite.
hook.Add("InitPostEntity", "LimuleLib.NotifyOverride", function()
    if LimuleLib.NotifyOverrideApplied then return end
    LimuleLib.SetNotifyOverride(true)
end)

