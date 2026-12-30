-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_ermite/techniques/aburame_vengeance.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN ABURAME, rang S (kakunin) : NUEE VENGERESSE (idee des joueurs, 18/11/2026 : « paralyser la personne qui
-- nous attaque, etourdie par des mouches »).
-- Shino se couvre d'une fine couche de kikaichu qui guette. Pendant la duree, quiconque le frappe (au contact comme
-- a distance, dans la portee) recoit la riposte : un jet d'insectes jaillit de Shino jusqu'a lui, le couvre et le
-- PARALYSE (etourdi), le mord et lui ronge du chakra. Un agresseur n'est paralyse qu'une fois par lancer ; les
-- ripostes sont comptees. Le coup recu passe quand meme (ce n'est pas un bouclier). La technique se detache apres le
-- geste : Shino garde la main pour ses autres techniques.
local E = ARK_ERMITE
local C = "aburame_vengeance"
local SONS = "aburame_commun"
local ANIM = "arkaia_insect_a_p0011_v00_c00_atkawake01_cut"

local veilleurs = {}         -- [ply] = { cfg, fin, ctx, reste, deja = { [agresseur] = true } }

local function SonPos(f, pos, niveau, ton)
    local chemin = E.CheminSon(SONS, f)
    sound.Play(chemin, pos, niveau or 85, ton or 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

if SERVER then

local function Riposte(cible, attaquant)
    local v = veilleurs[cible]
    if not v or CurTime() > v.fin or v.reste <= 0 then return end
    if not IsValid(attaquant) or not attaquant:IsPlayer() or attaquant == cible or not attaquant:Alive() then return end
    -- un tic de poison, de brulure, de saignement n'est pas une attaque
    if ARK_IsDoTTick and ARK_IsDoTTick() then return end
    local AB, cfg = ARK_ABURAME, v.cfg
    if not AB.Adversaire(cible, attaquant) or AB.Intouchable(attaquant) or v.deja[attaquant] then return end
    if attaquant:GetPos():DistToSqr(cible:GetPos()) > cfg.portee ^ 2 then return end
    v.deja[attaquant] = true
    v.reste = v.reste - 1
    local trajet = math.Clamp(attaquant:GetPos():Distance(cible:GetPos()) / cfg.vitesse_jet, 0.12, 0.6)
    AB.Effet(4, cible) net.WriteEntity(attaquant) net.WriteFloat(trajet) net.WriteFloat(cfg.paralysie) AB.Envoyer(cible:GetPos())
    SonPos("rafale_1.wav", cible:GetPos(), 86, 125)
    local jid, ctx = v.ctx.jid, v.ctx
    timer.Simple(trajet, function()
        if not IsValid(attaquant) or not attaquant:Alive() or not IsValid(cible) then return end
        -- l'etourdissement passe par le point commun (immunites, resistances, budget de controle)
        if ARK_CC and ARK_CC.Add then ARK_CC.Add(attaquant, "stun", C, cfg.paralysie, cible) end
        AB.Degats(cible, attaquant, cfg.degats, jid)
        AB.Ronger(cible, attaquant, cfg.chakra_ronge)
        SonPos("morsure.wav", attaquant:GetPos(), 84)
    end)
    -- plus de riposte en reserve : la couche retombe apres le dernier jet
    if v.reste <= 0 then
        timer.Simple(trajet + 0.15, function() if not ctx.fini then ctx:Fin("epuisee", false) end end)
    end
end

-- apres les degats (le coup est passe) ; au labo sans core, repli sur le moteur
hook.Add("ARK_OnPlayerDamaged", "ArkAburame_Vengeance", function(cible, _, attaquant) Riposte(cible, attaquant) end)
hook.Add("EntityTakeDamage", "ArkAburame_Vengeance", function(cible, dmg)
    if CombatDamage then return end
    if IsValid(cible) and cible:IsPlayer() then Riposte(cible, dmg:GetAttacker()) end
end)

end

E.Definir(C, {
    nom = "Nuee Vengeresse",
    systemes = {},
    duree_max = 30,
    commun = { t_eveil = 0.45, portee = 900, vitesse_jet = 2400 },
    niveaux = {
        [1] = { duration = 6, ripostes = 2, paralysie = 1.4, degats = 25, chakra_ronge = 15, chakra = 90, recharge = 40 },
        [2] = { duration = 7, ripostes = 2, paralysie = 1.6, degats = 30, chakra_ronge = 18, chakra = 90, recharge = 38 },
        [3] = { duration = 7, ripostes = 3, paralysie = 1.8, degats = 35, chakra_ronge = 21, chakra = 95, recharge = 36 },
        [4] = { duration = 8, ripostes = 3, paralysie = 2.0, degats = 40, chakra_ronge = 24, chakra = 95, recharge = 34 },
        [5] = { duration = 9, ripostes = 4, paralysie = 2.2, degats = 45, chakra_ronge = 28, chakra = 100, recharge = 32 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local AB = ARK_ABURAME
        ctx:Anim(ANIM, false, 1.7)
        ctx:Verrouiller(cfg.t_eveil)
        SonPos("essaim_1.wav", ply:GetPos(), 84, 115)
        -- la couche de kikaichu qui guette (cl_effets, op 6), et la veille
        AB.Effet(6, ply) net.WriteFloat(cfg.duration) AB.Envoyer(ply:GetPos())
        veilleurs[ply] = { cfg = cfg, fin = CurTime() + cfg.duration, ctx = ctx, reste = math.max(1, math.floor(cfg.ripostes)), deja = {} }
        -- le geste fini, il garde la main pour ses autres techniques ; la veille continue
        ctx:Apres(cfg.t_eveil, function(c) c:Detacher() end)
        ctx:Apres(cfg.duration, function(c) c:Fin("fin", false) end)
    end,

    Nettoyer = function(ctx)
        local ply = ctx.ply
        if veilleurs[ply] and veilleurs[ply].ctx == ctx then veilleurs[ply] = nil end
        if IsValid(ply) then
            ARK_ABURAME.Effet(6, ply) net.WriteFloat(0) ARK_ABURAME.Envoyer(ply:GetPos())
        end
    end,
})

