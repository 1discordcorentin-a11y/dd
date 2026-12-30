-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_defenseur_provocation.lua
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

net.Receive("ARK_Class_ProvocationActivate", function()
    local ply = net.ReadEntity()
    local radius = net.ReadFloat()
    local duration = net.ReadFloat()

    if not IsValid(ply) then return end

    local effectData = EffectData()
    effectData:SetOrigin(ply:GetPos() + Vector(0, 0, 50))
    effectData:SetScale(radius / 100)
    util.Effect("ThumperDust", effectData)

    timer.Create("ARK_Provocation_Wave_" .. ply:EntIndex(), 0.1, 5, function()
        if not IsValid(ply) then return end

        local ed = EffectData()
        ed:SetOrigin(ply:GetPos())
        ed:SetScale(radius)
        util.Effect("AR2Explosion", ed)
    end)
end)

