-- oink.industries
-- lua source: addons/ark_levels/lua/ark_levels/cl_levels_hud.lua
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

ARK_SOUND = {
    LEVEL = "ark_sound/ark_levelup.wav",
}

function ARK_PlaySound(name, volume, pitch)
    local snd = ARK_SOUND[name]
    if snd then

        surface.PlaySound(snd)
    end
end

local scaleX, scaleY
local function InitHUDScaling()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
InitHUDScaling()
hook.Add("OnScreenSizeChanged","Arkaia_LevelHUD_Scale",InitHUDScaling)

local function RSX(val) return val * scaleX end
local function RSY(val) return val * scaleY end

local matRectangle = Material("ark_levels/ark_level_rectangle.png","smooth")

local RECT_W, RECT_H = RSX(846), RSY(122)
local BAR_W, BAR_H   = RSX(466), RSY(26)

local smoothXPFrac = 0
local lerpSpeed = 5

surface.CreateFont("ArkLevel_Font", {
    font = "Poppins SemiBold",
    size = RSY(28),
    weight = 600,
    antialias = true
})

local function DrawGradientRounded(x, y, w, h, col)
    local r = h / 2
    draw.RoundedBoxEx(r, x, y, w, h, col, true, true, true, true)
end

local oldLevel = nil
local oldXP = nil

local lastXPChangeTime = 0
local hudAlpha = 0
local FADE_TIME = 1
local VISIBLE_DURATION = 5

local oldLevel = nil
hook.Add("Think", "Arkaia_LevelUpSound", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local level = ply:GetNWInt("CharacterLevel", 0)

    if oldLevel and level > oldLevel and oldLevel > 0 then
        ARK_PlaySound("LEVEL", 80, 100)
    end

    oldLevel = level
end)

