-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/kill_hud/cl_kill_hud.lua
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

if SERVER then return end

local scaleX, scaleY = 1, 1

local function InitScaling()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
InitScaling()
hook.Add("OnScreenSizeChanged", "ARK_KillHUD_Scale", InitScaling)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

local matKill = Material("slayn/arkaia/arkaia_autres/ark_kill.png", "noclamp smooth")

local IMG_W = 498
local IMG_H = 57

surface.CreateFont("ARK_Kill_Name", {
    font = "Acme",
    size = 30,
    weight = 700,
    antialias = true,
})

local POS_X = 665
local POS_Y = 305

local NAME_Y = 338

local DISPLAY_DURATION = 3.0
local FADE_IN          = 0.3
local FADE_OUT         = 0.5
local SLIDE_OFFSET     = 30

local ActiveKills = {}

net.Receive("ARK_KillHUD", function()
    local victimName = net.ReadString()

    if ARK_RESSENTI then ARK_RESSENTI.CoupDeGrace() end

    table.insert(ActiveKills, {
        name      = victimName,
        startTime = CurTime(),
        endTime   = CurTime() + DISPLAY_DURATION,
        removing  = false,
    })
end)

hook.Add("HUDPaint", "ARK_DrawKillHUD", function()
    if #ActiveKills == 0 then return end

    local now = CurTime()

    for i = #ActiveKills, 1, -1 do
        local k = ActiveKills[i]
        local elapsed = now - k.startTime
        local remaining = k.endTime - now

        if remaining <= 0 and not k.removing then
            k.removing    = true
            k.removeStart = now
        end

        local alpha = 255
        local slideX = 0

        if elapsed < FADE_IN then
            local frac = elapsed / FADE_IN
            frac = frac * frac * (3 - 2 * frac)
            alpha = frac * 255
            slideX = (1 - frac) * SLIDE_OFFSET
        end

        if k.removing then
            local fadeOutElapsed = now - k.removeStart
            if fadeOutElapsed >= FADE_OUT then
                table.remove(ActiveKills, i)
                goto next_kill
            end
            local frac = 1 - (fadeOutElapsed / FADE_OUT)
            frac = frac * frac * (3 - 2 * frac)
            alpha = math.min(alpha, frac * 255)
        end

        alpha = math.Clamp(math.floor(alpha), 0, 255)
        if alpha <= 0 then goto next_kill end

        if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then
            ArkHUD.DrawKill(k, #ActiveKills-i, alpha)
            goto next_kill
        end

        local x = RSX(POS_X) + RSX(slideX)
        local y = RSY(POS_Y)

        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(matKill)
        surface.DrawTexturedRect(x, y, RSX(IMG_W), RSY(IMG_H))

        local nameX = x + RSX(IMG_W) * 0.5
        local nameY = RSY(NAME_Y)

        draw.SimpleText(k.name, "ARK_Kill_Name",
            nameX + 1, nameY + 1,
            Color(0, 0, 0, alpha * 0.8),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText(k.name, "ARK_Kill_Name",
            nameX, nameY,
            Color(255, 255, 255, alpha),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        ::next_kill::
    end
end)

print("[Arkaia Kill HUD] Client-side loaded.")

