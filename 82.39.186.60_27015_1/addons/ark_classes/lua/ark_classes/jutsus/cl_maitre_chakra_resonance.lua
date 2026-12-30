-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_maitre_chakra_resonance.lua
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

net.Receive("ARK_Class_ResonanceActivate", function()
    local caster = net.ReadEntity()
    local pos = net.ReadVector()
    local duration = net.ReadFloat()
    local radius = net.ReadFloat()

    local tempEnt = ents.CreateClientProp("models/max26/jutsu/sphere.mdl")
    if not IsValid(tempEnt) then
        -- Repli sans porteur. Le bouclier est un emetteur continu SANS duree
        -- (arkaia_hie_hie.pcf) : pose par ParticleEffect, il restait a vie chez
        -- ce client. L'outil de ark_particules coupe son emission a la fin du
        -- dome, comme le retrait de tempEnt dans la voie normale ; les
        -- particules deja nees finissent leur vie. Meme systeme, meme endroit.
        if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
            ARK_PARTICULES.PoserLocal("arkaia_chakra_bouclier_2", pos, angle_zero, duration)
        end
        return
    end

    tempEnt:SetPos(pos)
    tempEnt:SetNoDraw(true)
    tempEnt:Spawn()

    ParticleEffectAttach("arkaia_chakra_bouclier_2", PATTACH_ABSORIGIN_FOLLOW, tempEnt, 0)

    -- Son en boucle ATTACHE a l'entite (stoppable). force_field_loop1.wav est un
    -- son qui boucle : joue via sound.Play a une position monde il est
    -- INARRETABLE -> son infini. CreateSound + Stop a la fin corrige ca.
    local loopSnd = CreateSound(tempEnt, "ambient/energy/force_field_loop1.wav")
    if loopSnd then loopSnd:PlayEx(0.7, 100) end

    timer.Simple(duration, function()
        if loopSnd then loopSnd:Stop() end
        if IsValid(tempEnt) then tempEnt:Remove() end
    end)

end)

