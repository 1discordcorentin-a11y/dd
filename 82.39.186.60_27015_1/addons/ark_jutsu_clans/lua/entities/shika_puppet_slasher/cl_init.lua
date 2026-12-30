-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/shika_puppet_slasher/cl_init.lua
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

surface.CreateFont("Ark_Puppet_Title", {
    font = "Roboto",
    size = 48,
    weight = 800,
    antialias = true
})

surface.CreateFont("Ark_Puppet_Detail", {
    font = "Roboto",
    size = 32,
    weight = 600,
    antialias = true
})

function ENT:Draw()
    self:DrawModel()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ply:GetPos():DistToSqr(self:GetPos()) > (800 * 800) then return end

    local pos = self:GetPos() + Vector(0, 0, 85)
    local ang = ply:EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, ang, 0.05)

        local hp = self:Health()
        local maxHp = self:GetMaxHealth()
        if maxHp <= 0 then maxHp = 600 end
        local ratio = math.Clamp(hp / maxHp, 0, 1)

        surface.SetDrawColor(20, 20, 20, 200)
        surface.DrawRect(-150, -10, 300, 20)

        local barW = 296 * ratio
        surface.SetDrawColor(180, 40, 20, 255)
        surface.DrawRect(-148, -8, barW, 16)

        draw.SimpleText("SLASHER PUPPET", "Ark_Puppet_Title", 0, -50, Color(220, 220, 220, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(math.ceil(hp) .. " / " .. math.ceil(maxHp), "Ark_Puppet_Detail", 0, 0, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    cam.End3D2D()
end

