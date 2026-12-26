-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/sh_poses.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · gestes liturgiques (partagé)
    ---------------------------------------------------------------------------
    Le serveur pose trois variables réseau sur le joueur (nom du geste, début,
    cible éventuelle) ; chaque machine anime le joueur elle-même. Rien ne
    circule image par image.

    Joueur à l'arrêt : vraie séquence `lbdh_clerge_<geste>`, jouée par le
    moteur à la place de l'animation de base (fondu du moteur, os du serveur
    compris). Elle est compilée dans Military Stuff 1
    (models/player/wiltos/anim_extension_mod13.mdl), que m_anm.mdl inclut dans
    tous les playermodels.

    En marche, ou si la séquence manque (contenu pas à jour, modèle sans
    m_anm) : pose des bras calculée par-dessus l'animation du jeu
    (cl_poses.lua), et `accroupi` s'agenouille avec l'animation accroupie.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge

L.Poses = {
    signe     = { duree = 2.6 },                  -- signe de croix
    benir     = { duree = 2.8 },                  -- main levée qui trace la croix
    onction   = { duree = 5.0, accroupi = true }, -- auprès d'un mourant
    elevation = { duree = 6.0 },                  -- consécration : les bras levés
    orans     = { duree = 3.4 },                  -- « Dominus vobiscum » : bras ouverts
    prier     = { duree = 6.0 },                  -- mains jointes (durée réglable)
    incliner  = { duree = 2.8 },                  -- s'incliner sous la bénédiction
    recueil   = { duree = 7.0, accroupi = true }, -- devant une tombe
    allumer   = { duree = 2.2 },                  -- la main vers la mèche d'un cierge
    graver    = { duree = 3.2, accroupi = true }, -- à genoux, la main contre la pierre
    ecrire    = { duree = 3.0 },                  -- penché sur le registre
}

-- Geste en cours : nom, secondes écoulées, durée, définition.
function L.PoseActive(ply)
    if not IsValid(ply) then return nil end
    local nom = ply:GetNW2String("lbdh_pose", "")
    if nom == "" then return nil end
    local def = L.Poses[nom]
    if not def then return nil end

    local duree = ply:GetNW2Float("lbdh_pose_d", 0)
    if duree <= 0 then duree = def.duree end
    local t = CurTime() - ply:GetNW2Float("lbdh_pose_t", 0)
    if t < 0 or t > duree then return nil end
    return nom, t, duree, def
end

--[[---------------------------------------------------------------------------
    SÉQUENCES
-----------------------------------------------------------------------------]]

-- Par modèle : { [geste] = { seq, durée } }, ou { [geste] = { -1, date du prochain essai } }.
-- Un modèle pas encore chargé répond -1 : on réessaie plus tard au lieu de figer l'absence.
local cacheSeq = {}

function L.SequencePose(ply, nom)
    local mdl = ply:GetModel() or ""
    local parModele = cacheSeq[mdl]
    if not parModele then
        parModele = {}
        cacheSeq[mdl] = parModele
    end
    local c = parModele[nom]
    if c and (c[1] >= 0 or CurTime() < c[2]) then
        return c[1], c[2]
    end
    local seq = ply:LookupSequence("lbdh_clerge_" .. nom) or -1
    if seq >= 0 then
        c = { seq, ply:SequenceDuration(seq) }
    else
        c = { -1, CurTime() + 5 }
    end
    parModele[nom] = c
    return c[1], c[2]
end

-- Instant dans une séquence de `D` secondes pour un geste de `d` secondes :
-- plus court, on accélère ; plus long, le début et la fin gardent leur
-- vitesse et le milieu tient.
function L.InstantSequence(t, d, D)
    if d <= D then return t * D / d end
    local m = D * 0.5
    if t < m then return t end
    if t > d - m then return D - (d - t) end
    return m
end

-- Aucun `return` hors d'un geste en cours : ne pas couper les autres abonnés.
hook.Add("CalcMainActivity", "LBDH_Clerge_Poses", function(ply, vitesse)
    local avant = ply.LBDH_PoseSeq
    ply.LBDH_PoseSeq = nil

    local nom, t, d, def = L.PoseActive(ply)
    if not nom or not ply:OnGround() or ply:InVehicle() then return end
    local immobile = vitesse:Length2DSqr() <= 400

    local seq, D = L.SequencePose(ply, nom)
    if seq >= 0 then
        if not immobile or D <= 0 or (ply:Crouching() and not def.accroupi) then return end
        local cycle = math.Clamp(L.InstantSequence(t, d, D) / D, 0, 0.999)
        ply.LBDH_PoseSeq, ply.LBDH_PoseCycle = seq, cycle
        if avant ~= seq then ply.LBDH_PoseSeqDebut = CurTime() end
        if ply:GetSequence() == seq then ply:SetCycle(cycle) end
        return ACT_MP_STAND_IDLE, seq
    end

    -- Repli sans séquence : l'animation accroupie du jeu, seulement à l'arrêt.
    if def.accroupi and immobile then return ACT_MP_CROUCH_IDLE, -1 end
end)

-- Le cycle suit l'horloge du geste (joueur entré dans le champ en retard,
-- arrêt au milieu du geste) au lieu de repartir de zéro.
hook.Add("UpdateAnimation", "LBDH_Clerge_Poses", function(ply)
    local seq = ply.LBDH_PoseSeq
    if seq and ply:GetSequence() == seq then ply:SetCycle(ply.LBDH_PoseCycle) end
end)

