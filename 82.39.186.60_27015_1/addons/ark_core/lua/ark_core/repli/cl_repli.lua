-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/repli/cl_repli.lua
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

surface.CreateFont("ArkRepliTimer", {
    font = "Chakra Petch",
    size = 34,
    weight = 800,
    antialias = true,
})

local matRepli = Material("ark_hudv2/repli.png", "smooth noclamp")
local retreatData = nil

local FADE_DURATION = 0.5

net.Receive("SendFactionRetreat", function()
    local commanderName = net.ReadString()

    retreatData = {
        commander = commanderName,
        startTime = os.time(),
        endTime = os.time() + 60,
        fadeStart = CurTime(),
        fadeEnd = CurTime() + 60,
    }

    surface.PlaySound("slayn/arkaia/arkaia_sfx/repli.mp3")
end)

hook.Add("HUDPaint", "ARK_DrawRetreatHUD", function()
    if not retreatData then return end

    if os.time() >= retreatData.endTime then
        retreatData = nil
        return
    end

    local elapsed = os.time() - retreatData.startTime
    local timeStr = string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60)

    local now = CurTime()
    local fadeIn = math.Clamp((now - retreatData.fadeStart) / FADE_DURATION, 0, 1)
    local fadeOut = math.Clamp((retreatData.fadeEnd - now) / FADE_DURATION, 0, 1)
    local alpha = math.min(fadeIn, fadeOut) * 255

    local iW = 480
    local iH = 160
    local iX = ScrW() - iW - 15
    local iY = 180

    surface.SetDrawColor(255, 255, 255, alpha)
    surface.SetMaterial(matRepli)
    surface.DrawTexturedRect(iX, iY, iW, iH)

    draw.SimpleText(
        timeStr,
        "ArkRepliTimer",
        iX + iW * 0.62,
        iY + iH * 0.605,
        Color(255, 255, 255, alpha),
        TEXT_ALIGN_LEFT,
        TEXT_ALIGN_CENTER
    )
end)

