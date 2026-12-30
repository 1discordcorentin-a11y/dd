-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_golem/cl_init.lua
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

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)

    local hp = self:GetNWInt("GolemHP", -1)
    if hp == -1 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local dist = ply:GetPos():DistToSqr(self:GetPos())
    if dist > 600000 then return end

    local maxHp = self:GetNWInt("GolemMaxHP", 250)

    local ang = ply:EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local pos = self:GetPos() + Vector(0, 0, 70)

    cam.Start3D2D(pos, ang, 0.1)
        local w, h = 100, 10
        local x, y = -w/2, 0

        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(x, y, w, h)

        local hpRatio = math.Clamp(hp / maxHp, 0, 1)
        surface.SetDrawColor(255 * (1 - hpRatio), 255 * hpRatio, 0, 255)
        surface.DrawRect(x + 1, y + 1, (w - 2) * hpRatio, h - 2)

        draw.SimpleText(math.Round(hp) .. " / " .. maxHp, "DermaDefaultBold", 0, y + h/2 - 1, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

