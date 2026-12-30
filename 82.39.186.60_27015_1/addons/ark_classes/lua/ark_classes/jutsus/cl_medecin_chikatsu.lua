-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_medecin_chikatsu.lua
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

net.Receive("ARK_Class_BloodRevivalActivate", function()
    local healer = net.ReadEntity()
    local target = net.ReadEntity()

    if not IsValid(healer) or not IsValid(target) then return end

    timer.Simple(0.05, function()
        if not IsValid(healer) then return end

        local leftHandID = healer:LookupAttachment("anim_attachment_LH")
        if leftHandID and leftHandID > 0 then
            ParticleEffectAttach("arkaia_heal_hand_start_2", PATTACH_POINT_FOLLOW, healer, leftHandID)
        end

        local rightHandID = healer:LookupAttachment("anim_attachment_RH")
        if rightHandID and rightHandID > 0 then
            ParticleEffectAttach("arkaia_heal_hand_start_2", PATTACH_POINT_FOLLOW, healer, rightHandID)
        end

        timer.Simple(3, function()
            if IsValid(healer) then
                healer:StopParticlesNamed("arkaia_heal_hand_start_2")
            end
        end)
    end)

    timer.Simple(0.5, function()
        if not IsValid(target) then return end

        ParticleEffectAttach("arkaia_aura_healsenju_add_4", PATTACH_ABSORIGIN_FOLLOW, target, 0)

        timer.Simple(2, function()
            if IsValid(target) then
                target:StopParticlesNamed("arkaia_aura_healsenju_add_4")
            end
        end)
    end)

    -- Le soignant et la cible sonnent tous les deux ; si c'est la meme personne,
    -- l'anti-pilonnage du helper n'en laisse passer qu'un.
    if ARK_PlayHealSound then
        ARK_PlayHealSound(target, 80, nil, 1)
        ARK_PlayHealSound(healer, 80, nil, 0.85)
    end
end)

concommand.Add("+ark_blood_revival", function()
    net.Start("ARK_Class_UseChikatsuSaisei")
    net.SendToServer()
end)

concommand.Add("-ark_blood_revival", function()

end)

