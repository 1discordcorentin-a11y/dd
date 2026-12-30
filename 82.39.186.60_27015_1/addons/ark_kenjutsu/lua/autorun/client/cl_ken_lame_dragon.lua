-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_ken_lame_dragon.lua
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

PrecacheParticleSystem("arkaia_stun_ground_2")

net.Receive("ARK_KenDragonHit", function()
    local victim = net.ReadEntity()
    local dur    = net.ReadFloat()

    if not IsValid(victim) then return end

    local ps = CreateParticleSystem(victim, "arkaia_stun_ground_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    if not IsValid(ps) then return end

    timer.Simple(dur, function()
        if IsValid(ps) then
            pcall(function() ps:StopEmission(false, true) end)
        end
    end)
end)

