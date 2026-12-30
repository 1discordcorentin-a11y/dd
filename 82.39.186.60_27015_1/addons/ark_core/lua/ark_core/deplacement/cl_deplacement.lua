-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/deplacement/cl_deplacement.lua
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

-- Poussière de course gérée 100% côté client.
-- Avant : le serveur créait/détruisait une entité réseau info_particle_system
-- par pas, par joueur, 4x/seconde (churn d'edicts + trafic réseau + coût rendu
-- pour tous les clients). Chaque client spawne maintenant lui-même la particule
-- pour les joueurs qu'il voit : visuel identique, zéro entité réseau.

local FOOT_PARTICLE = "arkaia_mud_foot_2"
local JUMP_PARTICLE = "arkaia_sh_floorjump"
local FOOT_LIFETIME = 1
local FOOT_INTERVAL = 0.25
local JUMP_MIN_VZ   = 150   -- en dessous, ce n'est pas un decollage (marche, pente)

if PrecacheParticleSystem then
    PrecacheParticleSystem(FOOT_PARTICLE)
    PrecacheParticleSystem(JUMP_PARTICLE)
end

local function SpawnDust(ply, name)
    local pcs = CreateParticleSystem(ply, name, PATTACH_ABSORIGIN_FOLLOW, 0)
    if not pcs then return end

    -- Même durée de vie que l'ancienne entité serveur
    timer.Simple(FOOT_LIFETIME, function()
        if pcs:IsValid() then
            pcs:StopEmission(false, true)
        end
    end)
end

-- LA POUSSIERE DE SAUT AUSSI EST LOCALE. Le serveur creait a chaque APPUI sur
-- saut une entite reseau info_particle_system parentee au joueur, detruite une
-- seconde plus tard : un edict, une entree PVS par client, les hooks de
-- creation/suppression, un timer — 20 a 40 fois par seconde en guerre. Et le
-- hook KeyPress partait sur le bouton brut : un joueur stun, en charge de
-- chakra ou accroupi soulevait de la poussiere sans quitter le sol. Ici on
-- regarde le DECOLLAGE reel (au sol au passage precedent, en l'air maintenant,
-- vitesse verticale franche) : chaque client pose la particule sur les joueurs
-- qu'il voit, soi-meme compris, comme pour la course. Un saut normal reste en
-- l'air bien plus que les 0,25 s du poll, il n'est jamais rate ; le retard
-- maximal de 0,25 s est celui de la course, deja accepte.
timer.Create("ARK_FootParticles_Move_CL", FOOT_INTERVAL, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local camPos = lp:EyePos()
    local now = CurTime()

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() then
            if IsValid(ply) then ply.ARK_WasOnGroundCL = nil end
            continue
        end

        local onGround = ply:IsOnGround()
        local wasOnGround = ply.ARK_WasOnGroundCL
        ply.ARK_WasOnGroundCL = onGround

        -- Au-dela de 2000u un pouf de ~30u fait quelques pixels : pas la
        -- peine de payer le systeme de particules. De pres : identique.
        if camPos:DistToSqr(ply:GetPos()) > 4000000 then continue end

        -- Un corps cache ne souleve pas de poussiere (20/12, report #1214) : seules deux invisibilites etaient lues ;
        -- ARK_CorpsCache les connait toutes (forces speciales, taupe, brume, liquefaction, essaim, mode staff).
        if ply:GetNWBool("Ark_EclaireurSilentSteps", false)
            or (ARK_CorpsCache and ARK_CorpsCache(ply)) then
            continue
        end

        local velocity = ply:GetVelocity()

        -- Decollage : etait au sol, ne l'est plus, et monte franchement.
        if wasOnGround and not onGround and velocity.z > JUMP_MIN_VZ then
            SpawnDust(ply, JUMP_PARTICLE)
            continue
        end

        if not onGround or velocity:Length2D() <= 40 then continue end

        ply.ARK_NextFootCL = ply.ARK_NextFootCL or 0
        if now < ply.ARK_NextFootCL then continue end

        SpawnDust(ply, FOOT_PARTICLE)
        ply.ARK_NextFootCL = now + FOOT_INTERVAL
    end
end)

