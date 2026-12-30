-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/duration_hud/cl_duration_hud.lua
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
hook.Add("OnScreenSizeChanged", "ARK_DurationHUD_Scale", InitScaling)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

local matBehind = Material("ark_hud/ark_cd_behind.png", "noclamp smooth")
local matTop    = Material("ark_hud/ark_cd_top.png", "noclamp smooth")

local IMG_W = 484
local IMG_H = 38

surface.CreateFont("ARK_Duration_Name", {
    font = "Acme",
    size = 22,
    weight = 500,
    antialias = true,
})

surface.CreateFont("ARK_Duration_Time", {
    font = "Acme",
    size = 20,
    weight = 500,
    antialias = true,
})

surface.CreateFont("ARK_Duration_Infinite", {
    font = "Acme",
    size = 28,
    weight = 600,
    antialias = true,
})

local ActiveDurations = {}

local FADE_IN  = 0.3
local FADE_OUT = 0.5

-- Pose une barre, ou met a jour celle qui porte deja cet id.
-- Une barre encore affichee est mise a jour SUR PLACE : nom (un compteur
-- « Requin 2/3 » s'ecrit dedans), duree, couleur. La retirer pour la reposer
-- rejouait son fondu d'entree et la faisait changer de rang a chaque relance.
local function Poser(id, name, duration, r, g, b, infinite)
    for i, d in ipairs(ActiveDurations) do
        if d.id == id then
            if not d.removing then
                d.name      = name
                d.duration  = duration
                d.startTime = CurTime()
                d.endTime   = CurTime() + duration
                d.color.r, d.color.g, d.color.b = r, g, b
                d.infinite  = infinite
                return
            end
            table.remove(ActiveDurations, i)
            break
        end
    end

    table.insert(ActiveDurations, {
        id        = id,
        name      = name,
        duration  = duration,
        startTime = CurTime(),
        endTime   = CurTime() + duration,
        color     = Color(r, g, b),
        fadeIn     = CurTime(),
        removing  = false,
        infinite  = infinite,
    })
end

net.Receive("ARK_Duration_Start", function()
    local id       = net.ReadString()
    local name     = net.ReadString()
    local duration = net.ReadFloat()
    local r        = net.ReadUInt(8)
    local g        = net.ReadUInt(8)
    local b        = net.ReadUInt(8)
    local infinite = net.ReadBool()

    Poser(id, name, duration, r, g, b, infinite)
end)

net.Receive("ARK_Duration_Stop", function()
    local id = net.ReadString()
    for _, d in ipairs(ActiveDurations) do
        if d.id == id and not d.removing then
            d.removing    = true
            d.removeStart = CurTime()
            break
        end
    end
end)

local function FormatTime(seconds)
    if seconds >= 60 then
        local m = math.floor(seconds / 60)
        local s = math.floor(seconds % 60)
        return string.format("%d:%02d", m, s)
    end
    return string.format("%.1fs", seconds)
end

local function LerpColor(frac, from, to)
    return Color(
        Lerp(frac, from.r, to.r),
        Lerp(frac, from.g, to.g),
        Lerp(frac, from.b, to.b),
        Lerp(frac, from.a or 255, to.a or 255)
    )
end

-- Couleurs mutables réutilisées : 2 allocations Color par barre par frame évitées
local COL_DUR_TEXT   = Color(255, 255, 255, 255)
local COL_DUR_SHADOW = Color(0, 0, 0, 255)

hook.Add("HUDPaint", "ARK_DrawDurationHUD", function()
    if #ActiveDurations == 0 then return end

    local now = CurTime()

    local barW = RSX(IMG_W)
    local barH = RSY(IMG_H)
    local spacing = RSY(10)

    local baseX = (ScrW() - barW) / 2
    local baseY = ScrH() - RSY(250)

    local drawIndex = 0

    for i = #ActiveDurations, 1, -1 do
        local d = ActiveDurations[i]
        local remaining = d.endTime - now
        local elapsed = now - d.startTime

        if not d.infinite and remaining <= 0 and not d.removing then
            d.removing    = true
            d.removeStart = now
        end

        local alpha = 255
        local fadeInElapsed = now - d.fadeIn

        if fadeInElapsed < FADE_IN then
            alpha = (fadeInElapsed / FADE_IN) * 255
        end

        if d.removing then
            local fadeOutElapsed = now - d.removeStart
            if fadeOutElapsed >= FADE_OUT then
                table.remove(ActiveDurations, i)
                goto next_bar
            end
            alpha = math.min(alpha, (1 - fadeOutElapsed / FADE_OUT) * 255)
        end

        alpha = math.Clamp(math.floor(alpha), 0, 255)
        if alpha <= 0 then goto next_bar end

        local x = baseX
        local y = baseY - drawIndex * (barH + spacing)

        local ratio
        if d.infinite then
            ratio = 1
        else
            ratio = math.Clamp(math.max(remaining, 0) / d.duration, 0, 1)
        end

        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(matBehind)
        surface.DrawTexturedRect(x, y, barW, barH)

        local fillW = barW * ratio
        if fillW > 0 then
            surface.SetDrawColor(d.color.r, d.color.g, d.color.b, alpha)
            surface.SetMaterial(matTop)
            surface.DrawTexturedRectUV(x, y, fillW, barH, 0, 0, ratio, 1)
        end

        COL_DUR_TEXT.a   = alpha
        COL_DUR_SHADOW.a = alpha * 0.8
        local textAlpha = COL_DUR_TEXT
        local shadowAlpha = COL_DUR_SHADOW

        draw.SimpleText(d.name, "ARK_Duration_Name",
            x + RSX(12) + 1, y + barH / 2 + 1,
            shadowAlpha, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        draw.SimpleText(d.name, "ARK_Duration_Name",
            x + RSX(12), y + barH / 2,
            textAlpha, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local timeStr = d.infinite and "∞" or FormatTime(math.max(remaining, 0))
        local timeFont = d.infinite and "ARK_Duration_Infinite" or "ARK_Duration_Time"

        draw.SimpleText(timeStr, timeFont,
            x + barW - RSX(12) + 1, y + barH / 2 + 1,
            shadowAlpha, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        draw.SimpleText(timeStr, timeFont,
            x + barW - RSX(12), y + barH / 2,
            textAlpha, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        drawIndex = drawIndex + 1
        ::next_bar::
    end
end)

function ARK_StartDurationLocal(id, name, duration, color, infinite)
    local r, g, b = 255, 255, 255
    if color then r, g, b = color.r, color.g, color.b end
    Poser(id, name, duration, r, g, b, infinite == true)
end

function ARK_StopDurationLocal(id)
    for _, d in ipairs(ActiveDurations) do
        if d.id == id and not d.removing then
            d.removing    = true
            d.removeStart = CurTime()
            break
        end
    end
end

print("[Arkaïa Duration HUD] Client-side loaded.")

