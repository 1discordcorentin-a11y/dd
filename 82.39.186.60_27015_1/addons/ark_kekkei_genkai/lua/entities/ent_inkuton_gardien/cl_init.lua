-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_inkuton_gardien/cl_init.lua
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

function ENT:Draw()
    self:DrawModel()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)

    local pos = self:GetPos() + Vector(0, 0, 110)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local hp = self:GetGuardianCurrentHP() or 0
    local maxHP = self:GetGuardianMaxHP() or 1000
    local hpPercent = math.Clamp(hp / maxHP, 0, 1)

    cam.Start3D2D(pos, ang, 0.1)
        local barWidth = 400
        local barHeight = 40

        draw.RoundedBox(0, -barWidth/2, -barHeight/2, barWidth, barHeight, Color(0, 0, 0, 255))

        surface.SetDrawColor(230, 230, 220, 255)
        surface.DrawOutlinedRect(-barWidth/2, -barHeight/2, barWidth, barHeight, 2)

        draw.RoundedBox(0, -barWidth/2 + 4, -barHeight/2 + 4, (barWidth - 8) * hpPercent, barHeight - 8, Color(230, 230, 220, 255))

        local textColor = hpPercent > 0.5 and Color(0, 0, 0, 255) or Color(230, 230, 220, 255)
        draw.SimpleText(hp .. " / " .. maxHP, "DermaDefaultBold", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("INKUTON : GARDIEN", "DermaDefault", 0, -40, Color(230, 230, 220, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

