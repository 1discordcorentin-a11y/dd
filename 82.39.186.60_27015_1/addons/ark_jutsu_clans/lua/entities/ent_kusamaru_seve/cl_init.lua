-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_kusamaru_seve/cl_init.lua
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

local LastPlantFX = 0

net.Receive("Kusamaru_HealFX", function()
    local plant = net.ReadEntity()
    local target = net.ReadEntity()

    if IsValid(plant) and CurTime() - LastPlantFX > 0.5 then
        local fx = CreateParticleSystem(plant, "arkaia_heal_player_add_1", PATTACH_ABSORIGIN_FOLLOW, 0)
        if IsValid(fx) then
            fx:StartEmission()
            timer.Simple(1.5, function() if IsValid(fx) then fx:StopEmission() end end)
        end
        LastPlantFX = CurTime()
    end

    if IsValid(target) then
        local fx = CreateParticleSystem(target, "arkaia_heal_2", PATTACH_ABSORIGIN_FOLLOW, 0)
        if IsValid(fx) then
            fx:StartEmission()

            timer.Simple(2, function()
                if IsValid(fx) then
                    fx:StopEmission()
                end
            end)
        end
    end
end)

function ENT:Draw()
    self:DrawModel()
end

