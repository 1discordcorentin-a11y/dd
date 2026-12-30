-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/notifications/cl_notifications.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local ActiveNotifications = {}
local scaleX, scaleY = 1, 1

local function InitHUDScaling()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
InitHUDScaling()
hook.Add("OnScreenSizeChanged", "Ark_Notification_Scale", InitHUDScaling)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

surface.CreateFont("ArkNotification_Title", {
    font = "Poppins SemiBold",
    size = RSY(26),
    weight = 700,
    antialias = true
})

surface.CreateFont("ArkNotification_Subtitle", {
    font = "Poppins",
    size = RSY(20),
    weight = 500,
    antialias = true
})

local NOTIFICATION_CONFIG = {
    success = {
        color = Color(50, 220, 120),
        icon = "✓"
    },
    error = {
        color = Color(220, 50, 50),
        icon = "!"
    },
    info = {
        color = Color(50, 150, 220),
        icon = "i"
    }
}

net.Receive("Ark_ShowNotification", function()
    local title = net.ReadString()
    local message = net.ReadString()
    local type = net.ReadString()
    local duration = net.ReadFloat()

    table.insert(ActiveNotifications, 1, {
        title = title,
        message = message,
        type = type,
        startTime = CurTime(),
        duration = duration
    })

    if IsValid(LocalPlayer()) then
        if type == "error" then
            LocalPlayer():EmitSound("ark_sound/ark_error.wav", 75, 100)
        end
    end
end)

hook.Add("PostRenderVGUI", "Ark_DrawNotifications", function()
    -- écran vide du joueur (F6) : caché, sauf devant un menu ouvert, dont c'est la réponse
    if ArkCam and ArkCam.Propre and (ArkCam.PropreStaff or not vgui.CursorVisible()) then return end
    if not ActiveNotifications or #ActiveNotifications == 0 then return end

    -- PAS DE BANDEAU PAR-DESSUS L'ECRAN PERSONNAGE. Il occupe tout l'ecran et
    -- sa direction artistique ne supporte pas un cartouche en surimpression.
    -- Les notifications continuent d'arriver et de vieillir : elles ne sont pas
    -- dessinees, c'est tout.
    if ARK_PERSO and ARK_PERSO.Ouvert and ARK_PERSO.Ouvert() then return end

    local sw = ScrW()
    local panelW, panelH = RSX(450), RSY(90)
    local marginX = RSX(20)
    local startY = RSY(20)

    for i = #ActiveNotifications, 1, -1 do
        local notif = ActiveNotifications[i]
        local elapsed = CurTime() - notif.startTime

        if elapsed > notif.duration then
            table.remove(ActiveNotifications, i)
        else
            local config = NOTIFICATION_CONFIG[notif.type] or NOTIFICATION_CONFIG.info
            local panelX, panelY = sw - panelW - marginX, startY + (i - 1) * (panelH + RSY(10))

            draw.RoundedBox(RSY(12), panelX, panelY, panelW, panelH, Color(20, 20, 25, 245))
            local barreLateraleW = RSX(10)
            draw.RoundedBoxEx(RSY(8), panelX, panelY, barreLateraleW, panelH, config.color, true, false, true, false)
            local iconSize = RSY(35)
            local iconX = panelX + barreLateraleW + RSX(15)
            local iconY = panelY + (panelH - iconSize) / 2
            draw.RoundedBox(iconSize / 2, iconX, iconY, iconSize, iconSize, config.color)
            draw.SimpleText(config.icon, "ArkNotification_Title", iconX + iconSize / 2, iconY + iconSize / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local textX = iconX + iconSize + RSX(15)
            draw.SimpleText(string.upper(notif.title), "ArkNotification_Title", textX, panelY + RSY(25), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(notif.message, "ArkNotification_Subtitle", textX, panelY + RSY(55), Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local barH = RSY(4)
            local barW = panelW
            local barX = panelX
            local barY = panelY + panelH - barH
            local ratio = 1 - (elapsed / notif.duration)
            local fullW = barW * ratio
            draw.RoundedBoxEx(barH / 2, barX, barY, fullW, barH, config.color, false, false, true, true)
        end
    end
end)

function ARK_ShowLocalNotification(title, message, type, duration)
    table.insert(ActiveNotifications, 1, {
        title = title,
        message = message,
        type = type,
        startTime = CurTime(),
        duration = duration or 5
    })
end

-- Notification demandée DEPUIS le client.
--
-- Elle partait sur le réseau vers un récepteur serveur qui n'existe pas : le
-- relais client a été coupé pour raison de sécurité et rien ne l'a remplacé.
-- Ces notifications ne s'affichaient donc jamais.
--
-- Pire : le moindre argument non-string faisait échouer un net.WriteString au
-- milieu de l'écriture, et le message restait OUVERT pour le reste de la
-- session. Le net.Start suivant, quel qu'il soit, se faisait jeter avec
-- « A net message (Ark_ShowNotification) is already started » — c'est le
-- resync d'escouade qui le signalait toutes les 30 secondes, alors qu'il n'y
-- était pour rien.
--
-- On affiche donc en local : plus de réseau, plus rien à laisser ouvert.
--
-- SIGNATURES. Le serveur expose une fonction du MÊME NOM prenant le joueur en
-- premier. Du code écrit pour le serveur atterrit régulièrement ici — c'est
-- exactement ce qui a produit ce bug. On rattrape ce cas au lieu de casser.
function ARK_SendNotification(a, b, c, d, e)
    local title, message, kind, duration = a, b, c, d

    -- Appel à la mode serveur : ARK_SendNotification(ply, titre, message, ...)
    if isentity(a) then
        title, message, kind, duration = b, c, d, e
    end

    ARK_ShowLocalNotification(
        isstring(title)   and title   or "Notification",
        isstring(message) and message or "",
        isstring(kind)    and kind    or "info",
        tonumber(duration) or 5
    )
end

net.Receive("Ark_ClientNotification", function()
    local title = net.ReadString()
    local message = net.ReadString()
    local type = net.ReadString()
    local duration = net.ReadFloat()

    ARK_ShowLocalNotification(title, message, type, duration)
end)
print("[Arkaïa Notifications] Client-side loaded.")

