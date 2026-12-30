-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_maitre_chakra_coque.lua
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

net.Receive("ARK_Class_CoqueActivate", function()
    local ply = net.ReadEntity()
    local duration = net.ReadFloat()
    if not IsValid(ply) then return end

    ply:EmitSound("ambient/energy/weld2.wav", 65, 120, 0.5)

end)

net.Receive("ARK_Class_CoqueImpact", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    ParticleEffectAttach("arkaia_chakra_absorption_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    ply:EmitSound("slayn/arkaia/arkaia_physics_glass/glass_impact_bullet1.wav", 75, 150, 0.4)
end)

net.Receive("ARK_Class_CoqueEnd", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    ply:EmitSound("slayn/arkaia/arkaia_physics_glass/glass_sheet_break1.wav", 60, 100, 0.5)
end)

