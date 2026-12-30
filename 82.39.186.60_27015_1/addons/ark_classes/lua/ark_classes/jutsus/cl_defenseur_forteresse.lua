-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_defenseur_forteresse.lua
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

net.Receive("ARK_Class_ForteresseActivate", function()
    local ply = net.ReadEntity()
    local radius = net.ReadFloat()
    local duration = net.ReadFloat()

    if not IsValid(ply) then return end

    ParticleEffectAttach("arkaia_aura_shield_jugo_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    timer.Simple(0.1, function()
        if IsValid(ply) then
            ParticleEffectAttach("arkaia_advisor_psychic_shield_idle", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
        end
    end)

    timer.Create("ARK_Forteresse_Ground_" .. ply:EntIndex(), 0.5, duration * 2, function()
        if not IsValid(ply) then return end

        local ed = EffectData()
        ed:SetOrigin(ply:GetPos())
        ed:SetScale(radius / 50)
        util.Effect("ThumperDust", ed)
    end)

    ply.Ark_ForteresseParticle = true

    -- 18/12 : secours si le message de fin (envoye en SendPVS) n'arrive pas a ce client : l'aura s'arrete quand meme,
    -- comme la Frenesie et l'Expansion. Nom fixe par joueur : une relance remplace la minuterie, la fin la retire.
    if duration and duration > 0 then
        timer.Create("ARK_Forteresse_CL_Stop_" .. ply:EntIndex(), duration + 0.5, 1, function()
            if not IsValid(ply) then return end
            ply:StopParticlesNamed("arkaia_aura_shield_jugo_2")
            ply:StopParticlesNamed("arkaia_advisor_psychic_shield_idle")
            ply.Ark_ForteresseParticle = nil
        end)
    end
end)

net.Receive("ARK_Class_ForteresseEnd", function()
    local ply = net.ReadEntity()

    if not IsValid(ply) then return end

    ply:StopParticlesNamed("arkaia_aura_shield_jugo_2")
    ply:StopParticlesNamed("arkaia_advisor_psychic_shield_idle")
    ply.Ark_ForteresseParticle = nil
    timer.Remove("ARK_Forteresse_CL_Stop_" .. ply:EntIndex())

    timer.Remove("ARK_Forteresse_Ground_" .. ply:EntIndex())
end)

