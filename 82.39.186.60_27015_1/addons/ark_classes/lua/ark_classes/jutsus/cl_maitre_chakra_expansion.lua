-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_maitre_chakra_expansion.lua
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

net.Receive("ARK_Class_ExpansionActivate", function()
    local ply = net.ReadEntity()
    local duration = net.ReadFloat()
    local bonus = net.ReadInt(32)

    if not IsValid(ply) then return end

    ParticleEffectAttach("arkaia_chakra_player_add_5", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    ply:EmitSound("ambient/levels/citadel/citadel_ambient_loop1.wav", 75, 150, 0.5)

    ply.Ark_ExpansionActive = true
    ply.Ark_ExpansionEndTime = CurTime() + duration

    -- Backstop : citadel_ambient_loop1.wav BOUCLE -> stop garanti a la fin de la
    -- duree meme si le net End (PVS) n'arrive jamais au client.
    timer.Create("ARK_Expansion_CL_Stop_" .. ply:EntIndex(), duration, 1, function()
        if IsValid(ply) then
            ply:StopSound("ambient/levels/citadel/citadel_ambient_loop1.wav")
            ply:StopParticlesNamed("arkaia_chakra_player_add_5")
        end
    end)
end)

net.Receive("ARK_Class_ExpansionEnd", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    ply.Ark_ExpansionActive = false
    ply.Ark_ExpansionEndTime = nil

    timer.Remove("ARK_Expansion_CL_Stop_" .. ply:EntIndex())
    ply:StopSound("ambient/levels/citadel/citadel_ambient_loop1.wav")
    ply:StopParticlesNamed("arkaia_chakra_player_add_5")
    ply:EmitSound("buttons/combine_button7.wav", 60, 80, 0.4)
end)

