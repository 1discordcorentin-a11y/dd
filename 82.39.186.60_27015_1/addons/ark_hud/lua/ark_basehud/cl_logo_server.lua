-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_logo_server.lua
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

local REF_W, REF_H = 2560, 1440
local uiScale = 1
local function InitScaling()
    uiScale = math.min(ScrW() / REF_W, ScrH() / REF_H)
end
InitScaling()
hook.Add("OnScreenSizeChanged", "ArkLogo_Scale", InitScaling)

local function RS(v) return v * uiScale end

local LOGO_CONFIG = {
    MARGIN_RIGHT = 35,
    Y = 15,
    WIDTH = 210,
    HEIGHT = 114,
    OPACITY = 180,
}

local LogoMat = Material("slayn/arkaia/arkaia_autres/ark_logo.png", "smooth")

hook.Add("HUDPaint", "Arkaia_ServerLogo", function()
    if _G.ARK_CINEMA_ACTIVE then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or ply:GetNWBool("Ark_PalourdeInvisible", false) then return end

    local w = RS(LOGO_CONFIG.WIDTH)
    local h = RS(LOGO_CONFIG.HEIGHT)
    local x = ScrW() - w - RS(LOGO_CONFIG.MARGIN_RIGHT)
    local y = RS(LOGO_CONFIG.Y)

    surface.SetDrawColor(255, 255, 255, LOGO_CONFIG.OPACITY)
    surface.SetMaterial(LogoMat)
    surface.DrawTexturedRect(x, y, w, h)

    -- Date et heure de Paris à gauche du logo (sh_hud_heure.lua, 08/12/2026).
    if ArkHUD and ArkHUD.DessinerHeure then ArkHUD.DessinerHeure(x, y, w, h) end
end)

print("[ARK - HUD] Logo serveur chargé")

