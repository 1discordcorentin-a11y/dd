-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hp/cl_ko_defeat_overlay.lua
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

local MAT_PATH = "slayn/arkaia/arkaia_autres/base_defeat_1.png"
local matDefeat

local function getMat()
    if matDefeat then return matDefeat end
    matDefeat = Material(MAT_PATH, "smooth")
    if matDefeat:IsError() then
        matDefeat = nil
    end
    return matDefeat
end

local function defeatOverlayAlpha()
    local t = CurTime()

    local k = 0.5 + 0.5 * math.sin(t * 2.2)
    return math.floor(128 + 127 * k)
end

hook.Add("DrawOverlay", "ZZZ_Arkaia_KO_DefeatOverlay", function()
    if ArkCam and ArkCam.PropreStaff then return end   -- mode propre du staff ; l'écran de KO reste visible en écran vide (F6)
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_KO", false) then return end
    -- tombé pendant le convoi : on regarde le chariot, pas l'écran de défaite
    if ARK_CONVOI and ARK_CONVOI.CameraTombe and ARK_CONVOI.CameraTombe() then return end

    local mat = getMat()
    if not mat then return end

    local w, h = ScrW(), ScrH()
    local alpha = defeatOverlayAlpha()
    local tint = alpha / 255

    surface.SetMaterial(mat)
    surface.SetDrawColor(255, math.floor(210 + 45 * tint), math.floor(205 + 50 * tint), alpha)
    surface.DrawTexturedRect(0, 0, w, h)
end)

