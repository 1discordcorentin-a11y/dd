-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/blackscreen/cl_blackscreen.lua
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

local function CreateFonts()
    surface.CreateFont("ARK_BlackScreen_Text", {
        font      = "Acme",
        size      = math.floor(ScrH() * 0.045),
        weight    = 600,
        antialias = true,
    })
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_BlackScreen_Fonts", CreateFonts)

local FADE = 0.6
local active    = false
local text      = ""
local startTime = 0
local endTime   = 0

local function IsActive()
    return active and CurTime() < endTime
end

net.Receive("ARK_BlackScreen_Start", function()
    local duration = net.ReadFloat()
    text      = net.ReadString()
    active    = true
    startTime = CurTime()
    endTime   = CurTime() + duration
end)

net.Receive("ARK_BlackScreen_Stop", function()
    active = false
end)

hook.Add("HUDShouldDraw", "ARK_BlackScreen_HideHUD", function()
    if IsActive() then return false end
end)
hook.Add("HUDDrawTargetID", "ARK_BlackScreen_HideTargetID", function()
    if IsActive() then return false end
end)

local function WrapText(str, font, maxW)
    surface.SetFont(font)
    local lines, line = {}, ""
    for _, word in ipairs(string.Explode(" ", str)) do
        local test = (line == "") and word or (line .. " " .. word)
        local w = surface.GetTextSize(test)
        if w > maxW and line ~= "" then
            lines[#lines + 1] = line
            line = word
        else
            line = test
        end
    end
    if line ~= "" then lines[#lines + 1] = line end
    return lines
end

hook.Add("PostDrawHUD", "ARK_BlackScreen_Draw", function()
    if not active then return end

    local now = CurTime()
    if now >= endTime then
        active = false
        return
    end

    local alpha = 255
    local sinceStart = now - startTime
    local untilEnd   = endTime - now
    if sinceStart < FADE then
        alpha = math.Clamp(sinceStart / FADE, 0, 1) * 255
    elseif untilEnd < FADE then
        alpha = math.Clamp(untilEnd / FADE, 0, 1) * 255
    end

    local w, h = ScrW(), ScrH()

    surface.SetDrawColor(0, 0, 0, alpha)
    surface.DrawRect(0, 0, w, h)

    if text ~= "" then
        local font = "ARK_BlackScreen_Text"
        surface.SetFont(font)
        local _, lineH = surface.GetTextSize("Ay")
        local lines = WrapText(text, font, w * 0.8)

        local totalH = lineH * #lines
        local y = h / 2 - totalH / 2 + lineH / 2

        for _, line in ipairs(lines) do
            draw.SimpleText(line, font, w / 2 + 2, y + 2, Color(0, 0, 0, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(line, font, w / 2, y, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            y = y + lineH
        end
    end
end)

