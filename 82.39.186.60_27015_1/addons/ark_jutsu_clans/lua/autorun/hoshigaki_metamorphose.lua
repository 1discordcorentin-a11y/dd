-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/hoshigaki_metamorphose.lua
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

AddCSLuaFile()

if SERVER then include("ark_sv_blocs/autorun/hoshigaki_metamorphose.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/hoshigaki_metamorphose.lua, plus envoyee aux joueurs

if CLIENT then
    local predatorActive = false
    local predatorDistance = 2200
    -- Seuil de PV propre a la Metamorphose : fallback client, ecrase par la valeur envoyee
    -- par le serveur (buffs.predator_health_percent, override panel compris).
    -- 1.0 = la vision du predateur montre TOUS les ennemis vivants dans la portee.
    local predatorHealthPercent = 1.0

    net.Receive("Ark_HoshigakiMetamorphose_PredatorVision", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) or ply ~= LocalPlayer() then return end
        local active = net.ReadBool()
        local dist = net.ReadFloat()
        local hpPct = net.ReadFloat()

        predatorActive = active
        -- Le message de desactivation envoie des zeros : on ne garde les reglages que sur
        -- l'activation, pour ne pas ecraser le seuil avec un 0 parasite.
        if active then
            predatorDistance = dist
            predatorHealthPercent = hpPct
        end
    end)

    -- Auras posees, suivies jusqu'a leur retrait : [joueur] = CurTime() de la pose. Le message d'arret part au PVS : un
    -- spectateur hors de vue a ce moment-la gardait l'aura. Une veille lente (1 s, rien par image, arretee quand plus
    -- aucune aura n'est posee) la retire des que la forme est finie, d'apres HoshigakiMeta_Active, diffusee a tous. Pour
    -- ne pas couper une aura posee avant l'arrivee de la variable, on attend de l'avoir vue active, ou 3 s.
    local AURAS, AURA_VUE = {}, {}
    local VEILLE = "ARK_HoshigakiMeta_AuraVeille"

    local function ArreterAura(p)
        local fx = p.HoshigakiMetaParticle
        if fx and fx:IsValid() then fx:StopEmission() end
        p.HoshigakiMetaParticle = nil
        AURAS[p], AURA_VUE[p] = nil, nil
    end

    local function Veiller()
        local t = CurTime()
        for p, pose in pairs(AURAS) do
            if not IsValid(p) then
                AURAS[p], AURA_VUE[p] = nil, nil
            elseif p:GetNWBool("HoshigakiMeta_Active", false) then
                AURA_VUE[p] = true
            elseif AURA_VUE[p] or t - pose > 3 then
                ArreterAura(p)
            end
        end
        if next(AURAS) == nil then timer.Remove(VEILLE) end
    end

    net.Receive("Ark_HoshigakiMetamorphose_Particle", function()
        local pPlayer = net.ReadEntity()
        if not IsValid(pPlayer) then return end

        local bActive = net.ReadBool()

        -- une seconde activation ne laisse plus l'ancienne aura tourner sans reference
        ArreterAura(pPlayer)
        if bActive then
            pPlayer.HoshigakiMetaParticle = CreateParticleSystem(pPlayer, "arkaia_aura_01", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
            AURAS[pPlayer] = CurTime()
            if not timer.Exists(VEILLE) then timer.Create(VEILLE, 1, 0, Veiller) end
        end
    end)

    -- Vision predateur : meme rendu que l'Instinct Sauvage (barre sans nom au-dessus de la
    -- tete). Le rendu vit dans hoshigaki_instinct_sauvage.lua ; ici on ne fait que
    -- l'appeler avec la portee ET le seuil de PV propres a la Metamorphose (les deux
    -- restent regles au panel). Si les deux techniques sont actives, la fonction partagee
    -- ne dessine chaque barre qu'une seule fois par frame.
    hook.Add("HUDPaint", "ARK_HoshigakiMeta_PredatorHUD", function()
        if not predatorActive then return end
        if not ARK_HOSHI_DrawPredatorBars then return end
        ARK_HOSHI_DrawPredatorBars(predatorDistance, predatorHealthPercent)
    end)
end

