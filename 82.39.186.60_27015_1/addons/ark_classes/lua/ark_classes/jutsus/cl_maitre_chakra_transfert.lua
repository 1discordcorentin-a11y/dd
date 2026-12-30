-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_maitre_chakra_transfert.lua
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

net.Receive("ARK_Class_TransfertActivate", function()
    local caster = net.ReadEntity()
    local target = net.ReadEntity()
    local amount = net.ReadInt(32)

    if not IsValid(target) then return end

    ParticleEffectAttach("arkaia_boost_chakra_2", PATTACH_ABSORIGIN_FOLLOW, target, 0)

    target:EmitSound("ambient/levels/citadel/zapper_warmup_loop1.wav", 65, 150, 0.4)
    timer.Simple(0.8, function() if IsValid(target) then target:StopSound("ambient/levels/citadel/zapper_warmup_loop1.wav") end end)

    if IsValid(caster) and caster ~= target then

        caster:EmitSound("ambient/energy/white_noise_lp.wav", 60, 200, 0.3)
        timer.Simple(0.5, function() if IsValid(caster) then caster:StopSound("ambient/energy/white_noise_lp.wav") end end)
    end
end)

