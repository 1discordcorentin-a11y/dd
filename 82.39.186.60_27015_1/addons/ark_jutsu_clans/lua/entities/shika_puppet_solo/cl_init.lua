-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/shika_puppet_solo/cl_init.lua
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

surface.CreateFont("Ark_Puppet_Health", {
    font = "Inter",
    size = 32,
    weight = 800,
    antialias = true
})

function ENT:Draw()
    self:DrawModel()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)

    local owner = self:GetNWEntity("Ark_Puppet_Owner")
    if not IsValid(owner) then return end

    if LocalPlayer():GetPos():Distance(self:GetPos()) > 600 then return end

    local pos = self:GetPos() + Vector(0, 0, 80)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, ang, 0.1)
        local hp = self:Health()
        local maxHp = self:GetMaxHealth()
        if maxHp <= 0 then maxHp = 400 end
        local ratio = math.Clamp(hp / maxHp, 0, 1)

        draw.RoundedBox(4, -100, -10, 200, 20, Color(20, 20, 20, 200))

        local barWidth = 196 * ratio
        draw.RoundedBox(2, -98, -8, barWidth, 16, Color(180, 20, 20, 255))

        surface.SetDrawColor(255, 255, 255, 30)
        surface.DrawOutlinedRect(-100, -10, 200, 20, 1)

        draw.SimpleText(hp .. " / " .. maxHp, "Ark_Puppet_Health", 0, -35, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("MARIONNETTE", "Ark_Puppet_Health", 0, 25, Color(180, 20, 20, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

