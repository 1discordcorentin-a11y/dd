-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_kusamaru_fleurs/cl_init.lua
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

include("shared.lua")

local hp_bg = Color(20, 20, 20, 200)
local hp_bar = Color(200, 40, 40, 255)
local hp_text_col = Color(255, 255, 255, 255)

function ENT:Draw()
    self:DrawModel()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)

    local pos = self:GetPos() + Vector(0, 0, 85)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local hp = self:GetNWInt("Ark_HP", 100)
    local maxHP = self:GetNWInt("Ark_MaxHP", 100)
    local frac = math.Clamp(hp / maxHP, 0, 1)

    cam.Start3D2D(pos, ang, 0.1)

        draw.RoundedBox(0, -100, -10, 200, 20, hp_bg)

        if frac > 0 then
            draw.RoundedBox(0, -98, -8, 196 * frac, 16, hp_bar)
        end

        draw.SimpleText("Fleur Carnivore", "Default", 0, -25, hp_text_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(math.floor(hp) .. " / " .. math.floor(maxHP), "Default", 0, 0, hp_text_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

