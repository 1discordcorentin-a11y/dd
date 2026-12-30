-- oink.industries
-- lua source: addons/ark_frontier/lua/ark_frontier/cl_frontier.lua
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

local FADE_DURATION = ARK_FRONTIER.Config.FadeDuration
local TRANSFER_DELAY = ARK_FRONTIER.Config.TransferDelay

local isInSafeZone = false
local currentFrontierName = ""
local isTransferring = false
local transferStartTime = 0
local transferServerIP = ""
local transferMapName = ""
local fadeAlpha = 0

net.Receive("ARK_Frontier_EnterSafe", function()
    local name = net.ReadString()
    isInSafeZone = true
    currentFrontierName = name
end)

net.Receive("ARK_Frontier_LeaveSafe", function()
    isInSafeZone = false
    currentFrontierName = ""
end)

net.Receive("ARK_Frontier_Transfer", function()
    local name = net.ReadString()
    local serverIP = net.ReadString()
    local mapName = net.ReadString()

    isTransferring = true
    transferStartTime = CurTime()
    transferServerIP = serverIP
    transferMapName = mapName
    currentFrontierName = name
end)

net.Receive("ARK_Frontier_CancelTransfer", function()
    isTransferring = false
    transferStartTime = 0
    transferServerIP = ""
    transferMapName = ""
    fadeAlpha = 0
end)

local function GetMapDisplayName(mapName)
    if mapName == ARK_MAP then
        return "Arkaïa"
    end
    return mapName
end

hook.Add("HUDPaint", "ARK_Frontier_HUD", function()
    local sw, sh = ScrW(), ScrH()

    if isInSafeZone and not isTransferring and not _G.ARK_ECRAN_VIDE then
        local text = "Zone Frontière - " .. currentFrontierName
        surface.SetFont("DermaLarge")
        local tw, th = surface.GetTextSize(text)

        local barW = tw + 40
        local barH = th + 16
        local barX = (sw - barW) / 2
        local barY = 20

        draw.RoundedBox(8, barX, barY, barW, barH, Color(0, 0, 0, 180))
        draw.RoundedBox(8, barX, barY + barH - 3, barW, 3, Color(100, 180, 255, 200))

        draw.SimpleText(text, "DermaLarge", sw / 2, barY + barH / 2, Color(100, 180, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if isTransferring then
        local elapsed = CurTime() - transferStartTime
        local progress = math.Clamp(elapsed / TRANSFER_DELAY, 0, 1)

        fadeAlpha = Lerp(FrameTime() * 3, fadeAlpha, 255 * progress)
        draw.RoundedBox(0, 0, 0, sw, sh, Color(0, 0, 0, fadeAlpha))

        local destinationName = GetMapDisplayName(transferMapName)

        if progress < 0.7 then

            local mainText = "Vous vous apprêtez à voyager vers " .. destinationName .. "..."
            local subText = "Transfert en cours..."

            draw.SimpleText(mainText, "DermaLarge", sw / 2, sh / 2 - 20, Color(255, 255, 255, math.min(fadeAlpha * 2, 255)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(subText, "DermaDefault", sw / 2, sh / 2 + 30, Color(180, 180, 180, math.min(fadeAlpha * 2, 255)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local barW = 300
            local barH = 4
            local barX = (sw - barW) / 2
            local barY = sh / 2 + 60

            draw.RoundedBox(2, barX, barY, barW, barH, Color(50, 50, 50, math.min(fadeAlpha * 2, 200)))
            draw.RoundedBox(2, barX, barY, barW * progress / 0.7, barH, Color(100, 180, 255, math.min(fadeAlpha * 2, 255)))
        else

            draw.SimpleText("Connexion à " .. destinationName .. "...", "DermaLarge", sw / 2, sh / 2, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if progress >= 1 and transferServerIP ~= "" then
            local ip = transferServerIP
            transferServerIP = ""
            LocalPlayer():ConCommand("connect " .. ip)
        end
    end
end)

hook.Add("Think", "ARK_Frontier_ClientCombatBlock", function()
    if not isInSafeZone then return end

    if _G.ARK_COMBAT_MODE_ACTIVE then
        _G.ARK_COMBAT_MODE_ACTIVE = false
    end
end)

print("[ARK FRONTIER] Interface client chargée.")

