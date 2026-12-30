-- oink.industries
-- lua source: addons/ark_flag_capture/lua/autorun/client/cl_flag_ouverture.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE BANDEAU « CAPTURE DE DRAPEAU » (Slayn, 11/11/2026).
--
-- Après un démarrage du serveur, les captures attendent (sv_flag_ouverture.lua). Un petit
-- verre teinté de vert, en haut à droite de la boussole, compte à rebours ; il disparaît à
-- l'ouverture après un court « ouvertes ». Il ne décide de rien : le serveur refuse lui-même les
-- captures.

if not CLIENT then return end

local RNDX = include("rndx.lua")

local function S(v) return math.max(1, math.floor(v * ScrH() / 1080 + 0.5)) end

local C_VERRE = Color(22, 46, 36, 150)
local C_LIGNE = Color(120, 235, 170, 70)
local C_TITRE = Color(196, 236, 214, 230)
local C_TEMPS = Color(140, 244, 184)
local scratch = Color(0, 0, 0)

local OUVERTES_VU = 5   -- secondes d'affichage de « ouvertes »

local fin = 0
timer.Create("ARK_FlagOuverture_Lire", 1, 0, function()
    fin = GetGlobalFloat("ARK_FlagOuverture", 0)
end)

local resteSrc, resteTxt = -1, ""

local function Alpha(c, a)
    scratch.r, scratch.g, scratch.b, scratch.a = c.r, c.g, c.b, c.a * a
    return scratch
end

hook.Add("HUDPaint", "ARK_FlagOuverture", function()
    if fin <= 0 then return end
    local reste = fin - CurTime()
    if reste <= -OUVERTES_VU then return end
    if IsValid(_G.ARK_CharacterSelectMenu) then return end

    local a = 1
    if reste <= 0 then a = math.Clamp((OUVERTES_VU + reste) / 1, 0, 1) end

    -- À DROITE DE LA BOUSSOLE (11/11/2026) : centré en haut, le bandeau passait sous la barre
    -- d'orientation (cl_orientation_bar.lua : 30 % de la largeur, centrée, de 20 à 50 px du haut).
    -- Il se place juste à sa droite, centré sur sa hauteur, là où l'écran est vide.
    local w, h = S(290), S(38)
    local x = math.floor(ScrW() * 0.65) + S(20)
    local y = math.floor(35 - h / 2)

    if a > 0.6 then RNDX.DrawBlur(x, y, w, h, nil, S(12), S(12), S(12), S(12)) end
    RNDX.Draw(S(12), x, y, w, h, Alpha(C_VERRE, a))
    RNDX.DrawOutlined(S(12), x, y, w, h, Alpha(C_LIGNE, a), 1)

    local cy = y + h / 2
    if reste <= 0 then
        draw.SimpleText("CAPTURES OUVERTES", "ArkUI_BodyB", x + w / 2, cy, Alpha(C_TEMPS, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    local s = math.floor(reste)
    if s ~= resteSrc then
        resteSrc = s
        resteTxt = s >= 3600 and ("%d:%02d:%02d"):format(math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
            or ("%02d:%02d"):format(math.floor(s / 60), s % 60)
    end
    draw.SimpleText("CAPTURE DE DRAPEAU", "ArkUI_Tiny", x + S(16), cy, C_TITRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(resteTxt, "ArkUI_BodyB", x + w - S(16), cy, C_TEMPS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)

