-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_defenseur_passif.lua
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

net.Receive("ARK_Class_DefenseurArmorFull", function()
    local ply = net.ReadEntity()

    if not IsValid(ply) then return end

    ply:StopParticlesNamed("arkaia_11_insect_shield_add")

    ParticleEffectAttach("arkaia_11_insect_shield_add", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    timer.Simple(3, function()
        if IsValid(ply) then
            ply:StopParticlesNamed("arkaia_11_insect_shield_add")
        end
    end)

    surface.PlaySound("items/battery_pickup.wav")

end)

hook.Add("HUDPaint", "ARK_Defenseur_ArmorDisplay", function()
    if _G.ARK_CINEMA_ACTIVE then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local armor = ply:GetNWInt("Ark_DefenseurArmor", 0)
    local maxArmor = ply:GetNWInt("Ark_DefenseurMaxArmor", 0)

    if maxArmor <= 0 then return end

    local scrW, scrH = ScrW(), ScrH()
    local barW = 200
    local barH = 20
    local x = scrW / 2 - barW / 2
    local y = scrH - 150

    draw.RoundedBox(4, x, y, barW, barH, Color(0, 0, 0, 150))

    local armorPercent = armor / maxArmor
    draw.RoundedBox(4, x + 2, y + 2, (barW - 4) * armorPercent, barH - 4, Color(100, 150, 255, 200))

    draw.SimpleText(
        "Cuirasse: " .. armor .. " / " .. maxArmor,
        "DermaDefault",
        x + barW / 2,
        y + barH / 2,
        Color(255, 255, 255, 255),
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER
    )
end)

