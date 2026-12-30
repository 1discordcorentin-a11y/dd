-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/sh_movement_anims.lua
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

if SERVER then AddCSLuaFile() end

-- Walk/Sprint backward computed localement au lieu de NW vars
-- (Ark_IsWalkingBackward et IsSprintingBackward retires cote serveur,
-- etaient a 5-9/s en war).
-- Discrimination : speed > walk_speed = sprint, sinon = walk.
local function _BackwardVelocityCheck(ply, velocity)
    if not ply:OnGround() then return nil end
    local vel = velocity or ply:GetVelocity()
    local speed = vel:Length2D()
    if speed < 10 then return nil end
    local fwd = ply:GetForward()
    if (vel.x * fwd.x + vel.y * fwd.y) >= -10 then return nil end
    return speed
end

local function ARK_IsSprintingBackward(ply, velocity)
    local speed = _BackwardVelocityCheck(ply, velocity)
    if not speed then return false end
    -- Sprint = vitesse > walk_speed + marge
    local walkSpeed = ply:GetWalkSpeed() or 200
    return speed > (walkSpeed + 5)
end

local function ARK_IsWalkingBackward(ply, velocity)
    if ply:GetNWBool("IsSprinting", false) then return false end
    local speed = _BackwardVelocityCheck(ply, velocity)
    if not speed then return false end
    -- Walk = vitesse <= walk_speed (sinon c'est un sprint)
    local walkSpeed = ply:GetWalkSpeed() or 200
    return speed <= (walkSpeed + 5)
end

-- ST1 : renvoyer une activite VALIDE (au lieu de ACT_INVALID/-1) reactive le
-- blend de sequences du moteur (cross-fade idle<->walk<->run, et
-- attaque<->garde<->attaque). Gate par convars (sv_anim), defaut OFF => on
-- garde -1 et le comportement actuel tant que ce n'est pas valide sur DEV.
local _locoCV, _atkCV
local function LocoAct(a)
    _locoCV = _locoCV or GetConVar("ark_loco_engine_blend")
    if _locoCV and _locoCV:GetBool() then return a end
    return -1
end
local function AtkAct(a)
    _atkCV = _atkCV or GetConVar("ark_attack_engine_blend")
    if _atkCV and _atkCV:GetBool() then return a end
    return -1
end

-- CADENCE D'ANIMATION CALEE SUR LA VITESSE REELLE — SANS VITESSE-SOL GRAVEE.
--
-- L'intention d'origine etait bonne : rate = vitesse / vitesse-sol de la
-- sequence, pour supprimer le patinage. Mais `maxseqgroundspeed` vaut ZERO sur
-- nos animations. Mesure du 22/08 sur un modele de joueur : 162 sequences sur
-- 12 899 (1,3 %) portent une vitesse-sol, et ce sont des sequences HL2
-- d'origine (menu_walk, swimming...) — AUCUNE animation Arkaia n'en a.
-- `arkaia_naruto_run` : 0. `arkaia_v3_jugo_run` : 0.
--
-- Consequence : l'ancienne fonction retombait TOUJOURS sur sa constante. La
-- cadence etait fixe quelle que soit la vitesse du joueur, et le calage n'a
-- jamais eu lieu. D'ou le patinage des que la vitesse s'ecarte de celle pour
-- laquelle la constante avait ete reglee — et Arkaia couvre une plage enorme :
-- marche, course, +300 en course chakra, plus les multiplicateurs de grade,
-- d'equipement et de transformation.
--
-- LA REFERENCE QUI MANQUAIT : `ply:GetRunSpeed()` (ou GetWalkSpeed). C'est la
-- vitesse maximale que le moteur accorde a CE joueur a cet instant, et elle
-- integre deja toutes les couches — ARK_RecalculateFinalSpeed y verse grade,
-- equipement, buffs et course chakra. A pleine vitesse le rapport vaut 1 et la
-- cadence retombe exactement sur la constante d'origine : le rendu actuel est
-- preserve. En dessous, l'animation ralentit AVEC le joueur au lieu de patiner.
--
-- LISSAGE. La vitesse instantanee tremble d'une frame a l'autre (collisions,
-- pentes, strafe, arrondi reseau). Une cadence qui suit ce tremblement fait
-- scintiller l'animation — l'inverse du but. On lisse donc la cadence par
-- joueur, avec un alpha borne a 1 pour rester correct a bas framerate.
--
-- `base` reste la constante historique de chaque etat : le reglage artistique
-- est conserve, on ne fait que le suivre en vitesse.
local function PlaybackRate(ply, velocity, maxseqgroundspeed, base, minR, maxR, refSpeed)
    local ratio
    -- 13/12/2026 : la foulee suit la taille du perso (un perso a 0,8 fait des pas 20 % plus courts : sans ca, ses
    -- pieds poses glissent) ; nil = coupe-circuit `ark_styles_anim 0` (rendu d'avant)
    local ech = ARK_STYLES_Echelle and ARK_STYLES_Echelle(ply)

    if maxseqgroundspeed and maxseqgroundspeed > 0 then
        -- Cas rare mais le plus juste : la donnee est gravee dans la sequence.
        ratio = velocity:Length2D() / (maxseqgroundspeed * (ech or 1))
        base  = 1
        -- la vitesse au sol est connue : la cadence juste passe avant le plafond (sprint a 400 u/s sur run_all_01 =
        -- 1,9 ; plafonne a 1,6, le pied pose glissait de 69 u/s, mesure au banc le 13/12)
        if ech then maxR = math.max(maxR, 2.4) end
    else
        local ref = refSpeed or ply:GetRunSpeed()
        if not ref or ref <= 0 then return base end
        ratio = velocity:Length2D() / (ref * (ech or 1))
    end

    if ratio ~= ratio then return base end   -- NaN : vitesse indefinie

    local want = math.Clamp(base * ratio, minR, maxR)

    -- Snap quand l'etat change (constante differente) : sinon on verrait la
    -- cadence de la course glisser lentement vers celle de la marche.
    local cur = ply._arkPbRate
    if cur == nil or ply._arkPbBase ~= base then
        ply._arkPbBase = base
        ply._arkPbRate = want
        return want
    end

    cur = Lerp(math.min(FrameTime() * 12, 1), cur, want)
    ply._arkPbRate = cur
    return cur
end

-- Cache LookupSequence par (model, nom). LookupSequence = scan lineaire des
-- sequences du model (200+ sur les models perso), appele jusqu'a 3-4x par
-- joueur par frame dans CalcMainActivity — #1 du profil ark_fps_profile en
-- foule (1.15 ms/frame a 33 joueurs rendus).
--
-- GATE ark_anim_seqcache (repliquee, DEFAUT 1 = cache ACTIF) : sert de
-- KILLSWITCH live sans restart — `ark_anim_seqcache 0` en console serveur
-- ramene instantanement le lookup direct historique si une anim deconne.
-- La 1ere pose du cache (25/07) avait casse l'anim idle — cause identifiee :
-- pendant la fenetre de chargement d'un modele cote client, LookupSequence
-- peut repondre un id POSITIF mais FAUX (modele placeholder) ; il etait alors
-- cache pour la cle (model, nom) et empoisonnait TOUS les porteurs du modele
-- pour la session. D'ou l'ecriture VERIFIEE ci-dessous : on ne cache un id
-- que si GetSequenceName(id) == nom demande ; sinon on retourne l'id du jour
-- SANS le cacher (re-essaye naturellement, zero changement de comportement).
-- Les rates (-1) restent en table {t=echeance} re-testee apres 5s.
-- PAS DE FCVAR_ARCHIVE — et c'est le coeur du probleme corrige ici.
--
-- Cette convar est nee le 25/07 avec un defaut a 0 (A/B live), et ARCHIVEE. Le
-- defaut est passe a 1 ensuite, mais une valeur ARCHIVEE ecrase le nouveau
-- defaut : le serveur rechargeait son 0 a chaque demarrage. Le cache etait donc
-- ETEINT en production depuis un mois, en silence, pendant que le code affichait
-- « DEFAUT 1 = cache ACTIF ».
--
-- Mesure du 21/08 en guerre (54 joueurs) : 952 LookupSequence par seconde
-- passaient par le chemin killswitch de SeqID — un balayage lineaire des
-- sequences du modele, avec comparaison de chaines, pour chaque joueur et
-- chaque tick. Environ 1,5 ms par frame de fil principal, donc autant de ping
-- pour tout le monde (le ping suit la charge du fil, pas le reseau).
--
-- Un KILLSWITCH doit etre un secours TEMPORAIRE, pas un reglage persistant :
-- s'il est baisse pendant un incident, il doit se relever au redemarrage
-- suivant, pas rester baisse un mois sans que personne ne le voie. Sans
-- FCVAR_ARCHIVE, le defaut 1 gagne toujours au boot et `ark_anim_seqcache 0`
-- reste disponible en console pour la session en cours.
local cvSeqCache = CreateConVar("ark_anim_seqcache", "1",
    FCVAR_REPLICATED,
    "1 = cache des LookupSequence d'anims (0 = killswitch de session, lookup direct historique)")

-- Etat annonce au demarrage : un cache eteint ne doit plus JAMAIS etre
-- invisible. Si cette ligne dit 0, c'est qu'un `ark_anim_seqcache 0` traine
-- dans un cfg du serveur — c'est la seule facon qu'il reste eteint desormais.
if SERVER then
    hook.Add("InitPostEntity", "ARK_AnimSeqCache_Announce", function()
        timer.Simple(10, function()
            local on = cvSeqCache:GetBool()
            print(string.format("[ARK ANIM] cache de sequences : %s (ark_anim_seqcache %d)%s",
                on and "ACTIF" or "ETEINT", on and 1 or 0,
                on and "" or "  <-- ANORMAL : cherchez un 'ark_anim_seqcache 0' dans vos cfg"))
        end)
    end)
end

-- LA CLÉ DU CACHE, C'EST LE MODÈLE RÉELLEMENT CHARGÉ — PAS SEULEMENT SON NOM.
--
-- Rallumé le 22/08 au matin, le cache a fait jouer de MAUVAISES animations (une
-- autre séquence à la place de celle attendue), et `ark_anim_seqcache 0`
-- ramenait la normale. La vérification par nom, plus bas, ne suffisait pas,
-- pour deux raisons — toutes deux côté CLIENT, pendant la fenêtre de chargement
-- d'un modèle :
--
--   1. `GetModel()` rend déjà le chemin du VRAI modèle alors que les séquences
--      viennent encore du modèle de substitution (error.mdl). Si celui-ci a une
--      séquence du MÊME NOM que celle demandée — « idle », « walk » existent
--      partout — la vérification l'accepte, et l'id du placeholder est mémorisé
--      sous la clé du vrai modèle. Sur lui, ce numéro désigne une AUTRE
--      animation : pour toute la session, chez tous ceux qui portent ce modèle.
--   2. Un `-1` obtenu pendant cette même fenêtre était mémorisé 5 s : repli
--      visible à chaque changement de tenue ou transformation.
--
-- Le nom du modèle ne dit pas ce qui est chargé ; son NOMBRE DE SÉQUENCES, si.
-- Un placeholder en a une poignée ; un modèle de joueur Arkaïa en a 12 899
-- (mesuré le 22/08 — la bibliothèque d'animations partagée par toutes les
-- tenues, et la raison pour laquelle un LookupSequence raté coûte si cher).
-- Avec ce nombre dans la clé, le placeholder et le vrai modèle ne partagent
-- jamais une entrée : ce qui est appris sur l'un ne s'applique pas à l'autre.
-- Et tant qu'aucun modèle n'est chargé (chemin vide, zéro séquence), on ne
-- mémorise rien — ni succès ni échec — exactement comme avant le cache.
--
-- Côté serveur le nombre ne varie jamais pour un modèle donné : clé stable,
-- comportement inchangé.
--
-- 06/12/2026 : la clé (modèle, nombre) est rangée en deux niveaux,
-- SeqCache[modele][nombre], au lieu de la chaîne `modele .. "#" .. nombre`
-- construite et hachée à chaque appel (plusieurs fois par joueur et par image).
-- Même couple, même entrée. (SeqID sert aussi à des entités qui ne sont pas des
-- joueurs, cf. ark_combo : les méthodes restent appelées par `:`.)
local SeqCache = {}
local function SeqID(ply, name)
    if not cvSeqCache:GetBool() then
        return ply:LookupSequence(name) or -1
    end

    local m = ply:GetModel()
    local n = ply:GetSequenceCount()
    if not m or m == "" or not n or n <= 0 then
        return ply:LookupSequence(name) or -1
    end

    local bm = SeqCache[m]
    if not bm then bm = {} SeqCache[m] = bm end
    local mc = bm[n]
    if not mc then mc = {} bm[n] = mc end
    local id = mc[name]
    if id == nil then
        id = ply:LookupSequence(name) or -1
        if id >= 0 then
            -- ecriture VERIFIEE (anti-empoisonnement, cf. bloc ci-dessus).
            -- Compare en minuscules : LookupSequence est case-insensitive,
            -- un id de placeholder donnerait un nom TOTALEMENT different.
            if string.lower(ply:GetSequenceName(id) or "") == string.lower(name) then
                mc[name] = id
            end
        else
            mc[name] = { t = CurTime() + 5 }
            id = -1
        end
    elseif istable(id) then
        if CurTime() >= id.t then
            local fresh = ply:LookupSequence(name) or -1
            if fresh >= 0 then
                if string.lower(ply:GetSequenceName(fresh) or "") == string.lower(name) then
                    mc[name] = fresh
                end
                return fresh
            end
            id.t = CurTime() + 5
        end
        id = -1
    end
    return id
end

-- EXPOSE AUX AUTRES SYSTEMES D'ANIMATION. Le wrapper wOS de la posture de
-- combat (ark_wos/.../sh_holdtypes.lua) faisait son propre LookupSequence par
-- nom, par joueur du PVS et par frame, sans passer par ce cache : la
-- population exacte que le cache visait le contournait depuis le 28/08, hors de
-- portee des profileurs (ils n'enveloppent que hook.GetTable(), jamais
-- GAMEMODE.CalcMainActivity). UN seul cache, UN seul killswitch
-- (ark_anim_seqcache), une seule cle anti-empoisonnement : pas de copie.
ARK_ANIM_SeqID = SeqID

local ANGLE_ZERO = Angle(0, 0, 0)

-- ── Active Set des etats RARES (mesure prod 02/08 : ~9% du CPU serveur
-- partait dans ce hook, dont ~7 lectures NW par joueur par frame/tick pour
-- des flags a ZERO joueur sur 6 des 7). Un scan 5Hz par realm maintient une
-- table par joueur ; le chemin chaud ne fait plus que des lookups Lua, et
-- ZERO travail quand aucun etat rare n'est actif (le cas ~permanent).
-- Latence d'activation <=200ms (KO/armure/vol : imperceptible sur l'anim).
-- IsChargingChakra reste en lecture directe (couple a la prediction client).
-- Killswitch live : ark_anim_rarescan 0 = lectures directes historiques.
-- PAS DE FCVAR_ARCHIVE, meme raison que ark_anim_seqcache juste au-dessus : une
-- valeur archivee ecrase le defaut du code, et un killswitch baisse pendant un
-- incident resterait baisse indefiniment sans que personne ne le voie. Le
-- seqcache est reste eteint UN MOIS en production pour exactement ca.
-- `ark_anim_rarescan 0` reste disponible en console pour la session en cours.
local cvRareScan = CreateConVar("ark_anim_rarescan", "1",
    FCVAR_REPLICATED,
    "1 = scan 5Hz des etats d'anim rares (0 = killswitch de session, lectures NW directes)")

local rareScanOn = cvRareScan:GetBool()
-- Ce rappel ne marche que cote serveur : cote client il ne se declenche pas
-- quand le serveur change une convar repliquee (banc 05/12/2026). Le scan 5 Hz
-- ci-dessous relit donc la convar a chaque passage, dans les deux realms.
cvars.AddChangeCallback("ark_anim_rarescan", function(_, _, v)
    rareScanOn = tonumber(v) == 1
end, "ARK_MovementAnims")

-- Sorties rapides des crochets UpdateAnimation (09/12/2026, voir plus bas). Meme regles que ark_anim_rarescan :
-- repliquee, jamais archivee, relue par le scan 5 Hz dans les deux realms. 0 = le chemin d'avant, mot pour mot.
local cvSorties = CreateConVar("ark_anim_sorties_rapides", "1",
    FCVAR_REPLICATED,
    "1 = crochets UpdateAnimation : sortie rapide quand ils n'ont rien a faire (0 = chemin d'avant)")
local sortiesOn = cvSorties:GetBool()
-- Sorties rapides lues par les metas (09/12/2026, voir TableDe plus bas). Memes regles. 0 = lectures d'avant.
local cvSortiesMetas = CreateConVar("ark_anim_sorties_metas", "1",
    FCVAR_REPLICATED,
    "1 = sorties rapides des crochets UpdateAnimation sans le __index de player.lua, meme resultat (0 = lectures d'avant)")
local metasOn = cvSortiesMetas:GetBool()
-- Cascade CalcMainActivity allegee (09/12/2026, voir le crochet plus bas). Memes regles : repliquee, jamais archivee,
-- relue par le scan 5 Hz dans les deux realms. 0 = les lectures et les tests d'avant.
local cvCascade = CreateConVar("ark_anim_cascade_rapide", "1",
    FCVAR_REPLICATED,
    "1 = cascade CalcMainActivity allegee, meme animation (0 = lectures d'avant)")
local cascadeOn = cvCascade:GetBool()

local RARE_FLAGS = {
    "Ark_KO", "KibutsujiArmureActive", "Ark_IsFlyingSakin",
    "MugenFlightActive", "Ark_Bakuton_ControllingSpider",
    "Ark_IsHacheActive", "ArkChastiefol_Monte", "Ark_ContrainteInfinie",
}
local RareSet = {}   -- [ply] = { [flag] = true, sht = seqName }
local AnyRare = false

-- ── LE DOUBLE SAUT SE RELACHE AUSSI CHEZ LE CLIENT ────────────────────────
--
--  `Ark_DoubleJumping` voyage en PVS : son passage a false, pose par le
--  serveur a l'atterrissage, est un evenement PONCTUEL. Un client qui le rate
--  garde true, et TOUS les sauts suivants de ce joueur affichaient la
--  pirouette figee sur sa derniere image, jusqu'au double saut suivant.
--
--  Regle DOSSIER_DEV/04 §1 : un drapeau de rendu doit pouvoir se relacher sur
--  une preuve LOCALE. Chaque client retient donc l'instant ou IL a vu le
--  drapeau passer a vrai, et cesse d'en tenir compte de lui-meme :
--    - des qu'il revoit le joueur AU SOL apres le decollage ;
--    - ou DJ_DUREE_MAX secondes apres, quoi qu'il arrive.
--  Un nouveau passage a vrai le rearme. L'effet NRP_DoubleJumpEffect aussi
--  (cl_jump_client.lua) : chez le client qui a rate le false, le drapeau est
--  deja a vrai, aucun front ne se verrait au double saut suivant.
--
--  Un double saut normal n'y voit rien : en l'air il tient sous ces deux
--  bornes, et au sol le drapeau n'est lu par aucun lecteur d'anim. Le serveur
--  garde la valeur brute : il est autoritaire et la relache lui-meme.
--
--  Les fronts sont aussi suivis par le scan 5 Hz juste en dessous : un lecteur
--  d'anim qui sort tot (attaque, course chakra...) peut rater toute la fenetre
--  a false entre deux sauts (>= 1 s de recharge au sol), le scan la voit.
--  Zero allocation : trois champs scalaires par joueur.
local DJ_DUREE_MAX = 5      -- s : large, couvre un double saut lance d'un toit
local DJ_DECOLLAGE = 0.25   -- s : le drapeau peut arriver avant le decollage (double appui au sol)

-- ── UN DOUBLE SAUT, UN NUMERO (18/11/2026) ─────────────────────────────────
--
--  Toshi : « elle tourne une fois, apres elle est figee jusqu'a toucher le
--  sol ». Chaque double saut vu par ce client (ou par le serveur) recoit un
--  numero (_arkDjN) et son heure de depart (_arkDjT0), et la phase du salto
--  repart a zero. Il en nait un :
--    - au front montant de Ark_DoubleJumping ;
--    - chez le joueur LOCAL, a l'appui predit (cl_jump_client.lua,
--      Ark_PredictDoubleJumpT0). Le front du drapeau, qui arrive un
--      aller-retour plus tard, est alors le MEME double saut : avant, il
--      remettait la phase a zero et le salto repartait de sa premiere image
--      ~0,1 s apres son depart.
--  Le corps du proxy d'ark_toshi et les sauts du Kenjutsu classique, qui
--  cachent ou remplacent cette cascade, lisent le meme double saut par
--  ARK_ANIM_DoubleSaut (plus bas).
local DJ_MEME_APPUI = 1     -- s : le front du drapeau suit l'appui predit de moins que ca

local function NouveauDoubleSaut(ply, t0)
    ply._arkDjN     = (ply._arkDjN or 0) + 1
    ply._arkDjT0    = t0
    ply._arkDjPhase = nil   -- le salto repart de sa premiere image (voir ARK_DoubleJumpSpeed)
end

local function DjSuivre(ply, brut, now)
    if not brut then
        ply._arkDjVu = nil
    elseif not ply._arkDjVu then
        -- front montant vu par CE client : on (re)arme
        ply._arkDjVu     = true
        ply._arkDjDepuis = now
        ply._arkDjLache  = nil
        if not (CLIENT and ply.Ark_PredictDoubleJumping
            and now - (ply.Ark_PredictDoubleJumpT0 or -1000) < DJ_MEME_APPUI and ply == LocalPlayer()) then
            NouveauDoubleSaut(ply, now)
        end
    end
end

-- Joueur local : le salto predit a l'appui (cl_jump_client.lua). Il se relache
-- au sol apres le decollage, ou au bout de DJ_DUREE_MAX, sur preuve locale.
-- La cascade le relachait seule, et trop bas : une posture au sol qui repond
-- avant elle (garde, sabre) ou le corps du proxy qui cache le vrai modele (la
-- cascade ne tourne plus) le laissaient vrai, et le saut SIMPLE suivant
-- rejouait le salto.
local function DjPredit(ply, now)
    if not ply.Ark_PredictDoubleJumping then return false end
    local t0 = ply.Ark_PredictDoubleJumpT0
    if not t0 then t0 = now ply.Ark_PredictDoubleJumpT0 = now end
    if now - t0 > DJ_DUREE_MAX or (now - t0 > DJ_DECOLLAGE and ply:OnGround()) then
        ply.Ark_PredictDoubleJumping = false
        ply.Ark_PredictDoubleJumpAnim = nil
        ply.Ark_PredictDoubleJumpEnd = nil
        ply.Ark_PredictDoubleJumpReverse = nil
        return false
    end
    if ply._arkDjPredT0 ~= t0 then
        ply._arkDjPredT0 = t0
        NouveauDoubleSaut(ply, t0)
    end
    return true
end

local function DoubleSautActif(ply, now)
    local brut = ply:GetNWBool("Ark_DoubleJumping", false)
    DjSuivre(ply, brut, now)
    if SERVER then return brut end
    if not brut or ply._arkDjLache then return false end
    local depuis = ply._arkDjDepuis or now
    -- Ark_LastGroundTime est pose par CalcMainActivity a chaque frame au sol
    if now - depuis > DJ_DUREE_MAX
        or (ply.Ark_LastGroundTime or 0) > depuis + DJ_DECOLLAGE then
        ply._arkDjLache = true
        return false
    end
    return true
end

-- ── APRES LE SALTO, LA CHUTE EN BOUCLE (retours de Toshi, 16/11/2026) ─────
--
--  Le salto du double saut etait TENU sur sa derniere image jusqu'au sol. Or
--  cette image, c'est le corps ramasse en boule : plus la chute etait longue
--  (saut haut, toit), plus on voyait la boule figee. Commun a tous les joueurs,
--  nouveau combat ou pas (toshi_actif 0 compris) : c'est la cascade ci-dessous.
--
--  Le salto ne change pas (meme sequence, meme vitesse x1,5). Il repart
--  seulement de sa premiere image : changer de sequence ne remet pas la phase
--  a zero, et un double saut lance tard dans le saut demarrait a 70 % du salto.
--  Une fois joue (phase 2, posee par ARK_DoubleJumpSpeed), la cascade rend la
--  chute en boucle jusqu'a l'atterrissage, puis la reception habituelle. Le
--  fondu de 0,2 s est celui du moteur au changement de sequence (fadein des
--  chutes : 0,2 s, lu dans les .mdl).
--
--  La chute existe sur tous les modeles : male, femelle et zombie incluent
--  anim_base.mdl, qui monte les slots cancer ET cyber. Ordre :
--    1. la cle du catalogue ark_double_saut_chute (arkaia_m_fall_vertical_loop,
--       slot cancer, la meme que la table DOUBLE_SAUT d'ark_toshi) ;
--    2. arkaia_base_fall_vertical_loop (slot cyber, meme animation) ;
--    3. rien : la cascade descend au saut normal (ark_jump), puis au moteur.
--  Rien d'alloue : l'id trouve est garde sur le joueur, par modele charge.
--  Pas de nouvelle variable reseau : Ark_DoubleJumping et DoubleSautActif.
local DJ_CHUTE_CLE    = "ark_double_saut_chute"
local DJ_CHUTE_REPLI  = "arkaia_base_fall_vertical_loop"
local DJ_SALTO_VITESSE = 1.5    -- salto plus rapide (inchange)

local function ChuteDoubleSaut(ply)
    local m, n = ply:GetModel(), ply:GetSequenceCount()
    local id = ply._arkDjChuteId
    if id and ply._arkDjChuteM == m and ply._arkDjChuteN == n then return id end
    local nom = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, DJ_CHUTE_CLE))
        or "arkaia_m_fall_vertical_loop"
    id = SeqID(ply, nom)
    if id < 0 then id = SeqID(ply, DJ_CHUTE_REPLI) end
    if id < 0 then return -1 end                 -- rien a garder : on reessaie a la prochaine image
    ply._arkDjChuteId, ply._arkDjChuteM, ply._arkDjChuteN = id, m, n
    return id
end

-- ── LE DOUBLE SAUT, POUR CE QUI AFFICHE AUTRE CHOSE QUE LA CASCADE (18/11) ─
--
--  Le corps du proxy d'ark_toshi (une lame, taijutsu expert) et les sauts du
--  Kenjutsu classique (lame du classique, Kenjutsu Expert) passent devant la
--  cascade : le double saut ne s'y voyait pas. Le taijutsu expert tenait la
--  derniere image de son saut (arkaia_taiexpert_jmp0) jusqu'au sol ; les lames
--  gardaient leur boucle en l'air, sans salto.
--
--  Rend, pendant un double saut, en l'air : sa phase (1 = le salto, 2 = salto
--  joue), son numero (un nouveau double saut = un nouveau numero), la duree du
--  salto (s, x1,5 compris) et son sens (vrai = a l'envers, en marche arriere).
--  Rien au sol ni hors double saut. La phase 2 vient de la cascade quand elle
--  anime le vrai modele, sinon de l'heure de depart (le vrai modele cache par
--  le proxy n'est plus anime). Au sol, la phase est oubliee : un systeme qui
--  pose sa propre anim au sol n'en laisse pas trainer une pour le saut suivant.
--  Rien d'alloue : des champs du joueur, une duree lue une fois par double saut.
local DJ_SALTO_DEFAUT = 1.4     -- s : M_DoubleJump, 43 images a 30 i/s (slots cancer et cyber)

-- duree jouee du salto de ce double saut (s, x1,5 compris), lue une fois par double saut
local function DureeSalto(ply, predit)
    if ply._arkDjSaltoN ~= ply._arkDjN or not ply._arkDjSaltoD then
        local nom = (predit and ply.Ark_PredictDoubleJumpAnim)
            or ply:GetNWString("Ark_DoubleJumpAnim", "arkaia_base_doublejump")
        local id = SeqID(ply, nom)
        local d = id >= 0 and ply:SequenceDuration(id) or 0
        ply._arkDjSaltoN = ply._arkDjN
        ply._arkDjSaltoD = (d > 0 and d or DJ_SALTO_DEFAUT) / DJ_SALTO_VITESSE
    end
    return ply._arkDjSaltoD
end

function ARK_ANIM_DoubleSaut(ply, now)
    if not IsValid(ply) then return end
    now = now or CurTime()
    local predit = CLIENT and ply == LocalPlayer() and DjPredit(ply, now)
    if ply:OnGround() then ply._arkDjPhase = nil return end
    if not (DoubleSautActif(ply, now) or predit) and ply._arkDjPhase ~= 2 then return end
    local d = DureeSalto(ply, predit)
    local inverse = (predit and ply.Ark_PredictDoubleJumpReverse)
        or ply:GetNWBool("Ark_DoubleJumpReverse", false)
    local phase = (ply._arkDjPhase == 2 or now - (ply._arkDjT0 or now) >= d) and 2 or 1
    return phase, ply._arkDjN or 0, d, inverse == true
end

timer.Create("ARK_MovementAnims_RareScan", 0.2, 0, function()
    rareScanOn = cvRareScan:GetBool()   -- coupe-circuit relu (rappel muet cote client)
    sortiesOn = cvSorties:GetBool()
    metasOn = cvSortiesMetas:GetBool()
    cascadeOn = cvCascade:GetBool()
    local any = false
    local newSet = {}
    for _, p in ipairs(player.GetAll()) do
        -- fronts du double saut, meme quand aucun lecteur d'anim ne tourne
        if CLIENT then DjSuivre(p, p:GetNWBool("Ark_DoubleJumping", false), CurTime()) end
        local entry
        for i = 1, #RARE_FLAGS do
            local f = RARE_FLAGS[i]
            if p:GetNWBool(f, false) then
                entry = entry or {}
                entry[f] = true
            end
        end
        -- Course de Glace (Hyoton) : une ECHEANCE, relue par frame contre
        -- CurTime() dans RareGlisse — elle s'arrete a l'heure, sans attendre
        -- le scan suivant.
        local glisse = p:GetNWFloat("Hyoton_GlisseFin", 0)
        if glisse > CurTime() then
            entry = entry or {}
            entry.glisse = glisse
        end
        local sht = p:GetNWString("Ark_ShtingSeq", "")
        if sht ~= "" then
            entry = entry or {}
            entry.sht = sht
        end

        -- LE LIT D'HOPITAL, RATTRAPE PAR L'ENTITE ET NON PAR LA CHAINE.
        --
        -- `Ark_ShtingSeq` voyage en PVS : un client qui n'etait pas dans la
        -- bulle a l'instant ou le patient s'est couche ne recoit JAMAIS la
        -- chaine. Chez lui, `CalcMainActivity` tombe en cascade jusqu'a la
        -- branche « pas au sol » et rend l'animation de CHUTE — corps vertical,
        -- fige au-dessus du matelas. C'est aleatoire par spectateur, et c'est
        -- exactement le symptome remonte en jeu.
        --
        -- Le lit, lui, est une entite : tout client qui la voit recoit ses
        -- NWVars natives, sans fenetre a rater. On lit donc la pose SUR LE LIT,
        -- et le client la retrouve seul (regle OPTIMISATION.md §6 : un etat que
        -- le client verrouille doit pouvoir se re-evaluer sans reseau).
        local bed = p:GetNWEntity("ArkMed_BedEnt", NULL)
        if IsValid(bed) then
            local couche = bed:GetNWString("ArkMed_LieSeq", "")
            if couche ~= "" then
                entry = entry or {}
                entry.couche = couche
            end
        end
        if entry then
            newSet[p] = entry
            any = true
        end
    end
    -- swap atomique : pas de purge a gerer, les joueurs partis disparaissent
    RareSet, AnyRare = newSet, any
end)

-- Posture de combat, par CLASSE.
--
-- La posture de combat n'est plus decidee ici : elle est portee par l'arme
-- tenue et resolue par le moteur d'animation (voir les postures de combat).

-- 22/12/2026 (joueurs, relance des MJ ; Slayn : « elle s'appelle juste bras croisé met la stp ») : sur le nuage
-- Sakin, le joueur se tient bras croises (boucle de l'emote « Bras croises », celle du style n°1). La pose de vol ne
-- reste que pour un modele qui n'a pas l'emote. Le drapeau Ark_IsFlyingSakin (diffuse a tous) la pose et la retire :
-- descente, nuage disparu, mort (sakin_nuage.lua le remet a faux). Boucle et cadence : ARK_SakinBrasCroises plus bas.
local SAKIN_POSES = { "arkaia_act_bras_croise_idle", "arkaia_sumnj02_customman_ride_fly_loop" }

local function RareBool(ply, flag)
    if rareScanOn then
        if not AnyRare then return false end
        local e = RareSet[ply]
        return e ~= nil and e[flag] == true
    end
    return ply:GetNWBool(flag, false)
end

local function RareSht(ply)
    if rareScanOn then
        if not AnyRare then return "" end
        local e = RareSet[ply]
        return (e and e.sht) or ""
    end
    return ply:GetNWString("Ark_ShtingSeq", "")
end

--- Le joueur file-t-il en Course de Glace ?
local function RareGlisse(ply, now)
    if rareScanOn then
        if not AnyRare then return false end
        local e = RareSet[ply]
        return e ~= nil and e.glisse ~= nil and e.glisse > now
    end
    return ply:GetNWFloat("Hyoton_GlisseFin", 0) > now
end

--- La pose couchee lue SUR LE LIT, pas sur le joueur.
local function RareCouche(ply)
    if rareScanOn then
        if not AnyRare then return "" end
        local e = RareSet[ply]
        return (e and e.couche) or ""
    end

    local bed = ply:GetNWEntity("ArkMed_BedEnt", NULL)
    return IsValid(bed) and bed:GetNWString("ArkMed_LieSeq", "") or ""
end

-- 06/12/2026 (CPU du serveur, FPS du client) : ce hook tourne pour chaque joueur, a chaque tick et a chaque image.
-- Chaque `ply.X` et chaque `ply:GetNW...` y passaient par le __index Lua de player.lua (meta Player, meta Entity,
-- puis la table de l'entite). On fait les memes pas une fois par appel : la table du joueur (t, la meme table vivante,
-- lue et ecrite comme avant) et les lecteurs reseau pris comme __index les trouve (meta Player d'abord : ARK_NV y pose
-- les siens, puis meta Entity). Meme valeur partout.
local PLY_M, ENT_M = FindMetaTable("Player"), FindMetaTable("Entity")

-- CASCADE ALLEGEE (09/12/2026, FPS du client en foule : CalcMainActivity est le premier crochet Lua du profil, 0,52 ms
-- par image a 32 joueurs). Meme reponse et memes ecritures, moins d'appels par joueur et par image :
--  * un joueur absent du scan 5 Hz (le cas presque permanent) saute d'un coup les douze lecteurs Rare*, qui auraient
--    tous rendu « rien » (meme regle qu'eux : scan actif, et aucun etat rare pour ce joueur) ;
--  * sequences deja apprises, double saut, sol, accroupi : methodes prises dans les metas et champs du joueur lus dans
--    sa table, sans le __index de player.lua ; plus d'ecriture de nil sur nil a chaque image (_arkDjVu) ;
--  * deux lectures reseau (course chakra, sprint) faites apres le test qui les rendait inutiles.
-- Coupe-circuit ark_anim_cascade_rapide 0 : les lectures et les tests d'avant.

-- Sequence d'un JOUEUR : l'entree deja apprise du cache, lue sans le __index ; tout autre cas (cache coupe, modele pas
-- encore charge, nom jamais vu, rate en attente) repasse par SeqID, mot pour mot.
local function SeqJ(ply, name)
    if cascadeOn and cvSeqCache:GetBool() then
        local m = (PLY_M.GetModel or ENT_M.GetModel)(ply)
        local n = (PLY_M.GetSequenceCount or ENT_M.GetSequenceCount)(ply)
        if m and m ~= "" and n and n > 0 then
            local bm = SeqCache[m]
            local mc = bm and bm[n]
            local id = mc and mc[name]
            if type(id) == "number" then return id end
        end
    end
    return SeqID(ply, name)
end

-- DoubleSautActif, champs lus et ecrits dans la table du joueur (t). Le front montant passe par DjSuivre, comme avant.
local function DoubleSautActifT(ply, t, now)
    local brut = (PLY_M.GetNWBool or ENT_M.GetNWBool)(ply, "Ark_DoubleJumping", false)
    if not brut then
        if t._arkDjVu ~= nil then t._arkDjVu = nil end
        if SERVER then return brut end
        return false
    end
    if not t._arkDjVu then DjSuivre(ply, brut, now) end
    if SERVER then return brut end
    if t._arkDjLache then return false end
    local depuis = t._arkDjDepuis or now
    if now - depuis > DJ_DUREE_MAX
        or (t.Ark_LastGroundTime or 0) > depuis + DJ_DECOLLAGE then
        t._arkDjLache = true
        return false
    end
    return true
end

hook.Add("CalcMainActivity", "ARK_MovementAnimations", function(ply, velocity)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    -- CurTime hoiste : il etait appele ~6x par joueur et par frame/tick dans
    -- ce hook (le #1 du CPU serveur, appele par joueur du PVS x frame).
    local now = CurTime()

    -- faux : aucun lecteur Rare* ne peut rien rendre pour ce joueur (voir CASCADE ALLEGEE)
    local rare = not (cascadeOn and rareScanOn) or (AnyRare and RareSet[ply] ~= nil)
    local shtSeq = rare and RareSht(ply) or ""
    if shtSeq ~= "" then
        local sqs = SeqJ(ply, shtSeq)
        if sqs >= 0 then
            return -1, sqs
        end
    end

    -- Repli du lit d'hopital : la chaine n'est pas arrivee (PVS rate), ou la
    -- sequence n'existe pas sur CE modele. Dans les deux cas le patient est
    -- couche, et il ne doit surtout pas retomber sur l'animation de chute.
    local couche = rare and RareCouche(ply) or ""
    if couche ~= "" then
        local sqc = SeqJ(ply, couche)
        if sqc < 0 then
            -- Dernier recours : la pose « au sol » du KO existe sur tous les
            -- modeles du serveur. Couche de travers vaut mieux que debout en
            -- l'air au-dessus du lit.
            sqc = SeqJ(ply, ARK_ANIM and ARK_ANIM.Sequences
                and ARK_ANIM.Sequences["ark_ko_loop"] or "arkaia_m_beaten_bellydown_large_loop")
        end
        if sqc >= 0 then
            return -1, sqc
        end
    end

    if rare and RareBool(ply, "Ark_KO") then
        local koSeqName = (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_ko_loop"]) or "arkaia_m_beaten_bellydown_large_loop"
        local koSeq = SeqJ(ply, koSeqName)
        if koSeq >= 0 then
            return -1, koSeq
        end
    end

    if rare and RareBool(ply, "KibutsujiArmureActive") then
        local nm = ply:GetNWString("KibutsujiArmureSeq", "")
        if nm ~= "" then
            local sq = SeqJ(ply, nm)
            if sq >= 0 then return -1, sq end
        end
        return -1, ply:GetSequence()
    end

    local t = ENT_M.GetTable(ply) or ply
    local GetNWBool = PLY_M.GetNWBool or ENT_M.GetNWBool
    local GetNWFloat = PLY_M.GetNWFloat or ENT_M.GetNWFloat
    local GetNWString = PLY_M.GetNWString or ENT_M.GetNWString

    local onGround = (PLY_M.OnGround or ENT_M.OnGround)(ply)
    local isMoving = velocity:Length2D() > 10

    if isMoving then
        t.Ark_LastMovingTime = now
    end

    local lastMoving = t.Ark_LastMovingTime
    local wasMovingRecently = lastMoving and (now - lastMoving) < 0.3
    local effectivelyMoving = isMoving or wasMovingRecently

    if onGround then
        t.Ark_LastGroundTime = now
        -- 18/11 : la fin du double saut se lit ICI, avant les postures qui
        -- repondent plus bas (garde, sabre, classique) : sinon sa phase et le
        -- salto predit survivaient a l'atterrissage (voir DjPredit)
        t._arkDjPhase = nil
    end
    local isLocalPlayer = CLIENT and ply == LocalPlayer()
    local djPredit = isLocalPlayer and DjPredit(ply, now)

    if rare and RareBool(ply, "Ark_IsFlyingSakin") then
        for i = 1, #SAKIN_POSES do
            local seq = SeqJ(ply, SAKIN_POSES[i])
            if seq >= 0 then return -1, seq end
        end
    end

    -- debout sur la Chastiefol qui vole (kenjutsu/chastiefol) : sans cette sortie, le vol tombait sur la pose de saut
    -- immobile, il se tient bras croises (ARK_CHASTIEFOL.PostureMonte rend alors une liste de postures, la premiere
    -- presente sur le modele gagne)
    if rare and RareBool(ply, "ArkChastiefol_Monte") then
        local CHF = ARK_CHASTIEFOL
        local p = CHF and CHF.PostureMonte and CHF.PostureMonte(ply, velocity)
        if istable(p) then
            for i = 1, #p do
                local seq = SeqJ(ply, p[i])
                if seq >= 0 then return -1, seq end
            end
            p = CHF.POSTURE_MONTE
        end
        local seq = SeqJ(ply, p or "arkaia_sumnj02_customman_ride_fly_loop")
        if seq >= 0 then return -1, seq end
    end

    if rare and RareBool(ply, "MugenFlightActive") then
        local seq = SeqJ(ply, "ninjutsu_heal_aerial_d43nj4")
        if seq >= 0 then return -1, seq end
    end

    if rare and RareBool(ply, "Ark_Bakuton_ControllingSpider") then
        local seq = SeqJ(ply, "m_ni_atk_ninjutsu_d81nj1_loop")
        if seq >= 0 then return -1, seq end
    end

    if GetNWBool(ply, "IsChargingChakra", false) or t.Ark_PredictCharging then
        if onGround then
            local seq = SeqJ(ply, "arkaia_m_recoverychakra_loop")
            if seq >= 0 then return -1, seq end
        else
            local seq = SeqJ(ply, "arkaia_m_aerial_recoverychakra_loop")
            if seq >= 0 then return -1, seq end
        end
    end

    -- Lectures NW dedupliquees pour toute la suite (avant : Ark_AttackAnim
    -- relu jusqu'a 4x, Ark_AttackEnd 3x, InCombatMode 3x par joueur/frame).
    -- Le FLOAT est teste EN PREMIER : un joueur qui n'attaque pas (le cas de
    -- la quasi-totalite des joueurs a chaque frame) ne paie plus la lecture
    -- de string. attackAnim reste lu paresseusement pour la branche combo
    -- aerien, qui le consulte hors fenetre d'attaque.
    local attackEnd   = GetNWFloat(ply, "Ark_AttackEnd", 0)
    local attackAnim  = nil
    local isAttacking = false
    -- coup predit du joueur local (poings du nouveau combat, cl_ark_toshi_poings.lua) : prioritaire sur les variables
    -- reseau tant qu'il court ; nil pour tous les autres joueurs (un champ lu, rien de plus)
    local predit = CLIENT and t.Ark_AttaqueLocale
    if predit then
        if predit.fin > now then attackEnd, attackAnim = predit.fin, predit.anim else t.Ark_AttaqueLocale = nil end
    end
    if attackEnd > now then
        attackAnim  = attackAnim or GetNWString(ply, "Ark_AttackAnim", "")
        isAttacking = attackAnim ~= ""
    end

    if rare and RareBool(ply, "Ark_IsHacheActive") then
        if not isAttacking and onGround then
            local seqName = effectivelyMoving and "arkaia_v3_jugo_run" or "arkaia_v3_jugoidle"
            local seq = SeqJ(ply, seqName)
            if seq >= 0 then return -1, seq end
        end
    end

    if isAttacking then
        local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, attackAnim)) or attackAnim
        local seq = SeqJ(ply, seqName)
        if seq >= 0 then
            return AtkAct(ACT_MP_STAND_IDLE), seq
        end
    end

    -- Contrainte Infinie (technique perso Inuzuka, 04/12/2026) : toute la forme se tient, marche, court et saute en
    -- bete (animations de Nezuko, choisies par la technique), comme la hache de Jugo ci-dessus
    if rare and RareBool(ply, "Ark_ContrainteInfinie") and ARK_CONTRAINTE and ARK_CONTRAINTE.Locomotion then
        local seq = ARK_CONTRAINTE.Locomotion(ply, velocity, onGround)
        if seq then return -1, seq end
    end

    -- Atelier d'animations (29/11/2026) : tout geste ARK_COMBO nomme « arkaia_atelier_... » (animations neuves de
    -- l'atelier, jouees par une technique ou une arme) passe devant la garde et la locomotion, comme la Chastiefol.
    -- (une seule lecture de ply.ArkCombo pour les trois sorties qui suivent : rien ne la change entre elles)
    -- Nom lu avec garde (06/12/2026) : un ArkCombo sans `name` texte levait une erreur Lua a chaque image et a chaque
    -- tick ; il se lit desormais comme « pas de geste nomme », et la cascade continue.
    local combo = t.ArkCombo
    local nomCombo = combo and combo.name
    if type(nomCombo) ~= "string" then nomCombo = nil end
    do
        if nomCombo and nomCombo:find("arkaia_atelier_", 1, true) == 1 then return end
    end

    -- Technique du kenjutsu classique en cours (kenjutsu_01 a 05, coup special) :
    -- son clip passe aussi devant le combat ark_toshi (16/11/2026).
    if ARK_KEN_CLASSIC then
        if nomCombo and nomCombo:find("arkaia_ken_classic_",1,true)==1 then return end
    end

    -- Chastiefol (23/11/2026) : la lance ne se tient pas en main, le porteur la commande du geste (clips ARK_COMBO
    -- « arkaia_chastiefol_ »). Sans cette sortie, la garde du kenjutsu plus bas passait devant le geste : aucun bras
    -- ne bougeait quand la lance frappait. Meme sortie pour les gestes des Dagues Maudites (« arkaia_dagues_ », 29/11)
    -- et pour l'eveil du Mode Ermite Singe (« arkaia_singe_ », 29/11 : sans elle, le corps ne s'accroupissait pas).
    do
        if nomCombo and (nomCombo:find("arkaia_chastiefol_", 1, true) == 1 or nomCombo:find("arkaia_dagues_", 1, true) == 1
            or nomCombo:find("arkaia_singe_", 1, true) == 1 or nomCombo:find("arkaia_kusarigama_", 1, true) == 1) then return end
    end

    -- Combat ark_toshi, course rapide (16/11/2026) : au-dela de toshi_course_rapide,
    -- l'animation de la course de chakra du serveur remplace nos foulees etirees.
    if Ark_Toshi and Ark_Toshi.CourseRapide and Ark_Toshi.Actif and Ark_Toshi.Actif() and Ark_Toshi.CourseRapide(ply) then
        local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, "ark_runchakra"))
            or (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_runchakra"]) or "arkaia_naruto_run"
        local seq = SeqJ(ply, seqName)
        if seq >= 0 then return ACT_MP_RUN, seq end
    end

    -- Combat ark_toshi (kenjutsu a une lame, taijutsu expert) : meme rang que le
    -- classique, et la meme reponse quel que soit l'ordre des hooks.
    if Ark_Toshi and Ark_Toshi.ActiviteVoulue then
        local act, seq = Ark_Toshi.ActiviteVoulue(ply, velocity, cascadeOn)
        if seq then return act, seq end
    end

    if ARK_KEN_CLASSIC then
        local st=t.ArkCombo
        local sn=st and st.name
        if type(sn)=="string" and sn:find("arkaia_ken_classic_",1,true)==1 then return end
        local act,seq=ARK_KEN_CLASSIC.Locomotion(ply,velocity)
        if seq then return act,seq end
    end

    if not onGround and GetNWFloat(ply, "Ark_AerialComboChainEnd", 0) > now then
        attackAnim = attackAnim or GetNWString(ply, "Ark_AttackAnim", "")
        if attackAnim ~= "" and string.find(attackAnim, "m_attack_aerial_a_bangles_cmb_", 1, true) then
            local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, attackAnim)) or attackAnim
            local seq = SeqJ(ply, seqName)
            if seq >= 0 then
                return -1, seq
            end
        end
    end

    if t.ChakraCharging then
        local seq = SeqJ(ply, "arkaia_m_chakrajump_charge_loop")
        if seq >= 0 then return -1, seq end
    end

    -- Anim course chakra : exige un mouvement REEL (isMoving), pas la fenetre
    -- de grace 0.3s (effectivelyMoving). Sinon, si IsNarutoRunning reste
    -- brievement colle a true apres un arret, l'anim de course jouait alors
    -- que le perso est immobile ("course chakra qui s'active toute seule").
    -- COURSE DE GLACE : le lanceur file au ras du sol gele, buste penche,
    -- longues foulees (la boucle de dash). Seulement au sol et en mouvement ;
    -- a l'arret, en saut ou pendant une technique, tout le reste reprend.
    if isMoving and onGround and rare and RareGlisse(ply, now) then
        local nom = (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_hyoton_glisse"])
            or "arkaia_kb_mha3_co041_dashloop"
        local seq = SeqJ(ply, nom)
        if seq >= 0 then return -1, seq end
    end

    if isMoving and GetNWBool(ply, "IsNarutoRunning", false) then
        local seq = SeqJ(ply, "arkaia_naruto_run")
        if seq >= 0 then
            return -1, seq
        end
    end

    -- la prediction du joueur local se relache a l'atterrissage, plus haut (DjPredit, appele avant les postures)

    -- ── LE VOL ─────────────────────────────────────────────────────────────
    --
    --  DEUX GARDES QUI MANQUAIENT. On ne saute ni en noclip, ni dans l'eau :
    --  le staff qui vole et le joueur qui nage restaient l'un comme l'autre
    --  fiches dans la pose de saut, bras ecartes, jusqu'a retoucher le sol.
    local enVol = (not onGround)
        and ply:GetMoveType() ~= MOVETYPE_NOCLIP
        and ply:WaterLevel() == 0

    -- fenetre d'anim = double saut actif ET en l'air -> tient jusqu'au sol
    -- (drapeau reseau relache localement : voir DoubleSautActif)
    local inDjAnimWindow
    if cascadeOn then inDjAnimWindow = DoubleSautActifT(ply, t, now) else inDjAnimWindow = DoubleSautActif(ply, now) end
    inDjAnimWindow = inDjAnimWindow or djPredit

    -- 18/11 : salto joue (phase 2), toujours en l'air : la chute tient jusqu'au
    -- sol, meme si le drapeau s'est relache entre-temps (DJ_DUREE_MAX, chute de
    -- plus de 5 s depuis un toit). Avant, le saut normal reprenait a la phase de
    -- la chute et se figeait sur sa derniere image. Phase oubliee au sol (plus haut).
    if enVol and (inDjAnimWindow or t._arkDjPhase == 2) then
        if t._arkDjPhase == 2 then
            -- salto joue : la chute en boucle (sinon, le saut normal juste dessous)
            local chute = ChuteDoubleSaut(ply)
            if chute >= 0 then
                return -1, chute
            end
        else
            local djAnim = (djPredit and t.Ark_PredictDoubleJumpAnim)
                or GetNWString(ply, "Ark_DoubleJumpAnim", "arkaia_base_doublejump")
            local seq = SeqJ(ply, djAnim)
            if seq >= 0 then
                return -1, seq
            end
        end
    end

    -- Une seule sequence pour tout le vol, du decollage au sol.
    -- (Le repli qui suivait pointait sur un nom d'avant le renommage : plus
    --  aucune sequence du set ne le porte, la ligne ne pouvait plus aboutir.)
    if enVol then
        local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, "ark_jump")) or "arkaia_07_jump"
        local seq = SeqJ(ply, seqName)
        if seq >= 0 then
            return -1, seq
        end
    end

    local inCombat    = GetNWBool(ply, "InCombatMode", false)

    -- (Il y avait ici un forcage du sprint hors combat sur une sequence unique.
    --  Le nom pointait sur un intitule d'avant le renommage : plus aucune
    --  sequence ne le portait, la branche ne pouvait plus rien rendre. Et la
    --  reveiller serait une regression — cette sequence-la n'a qu'un seul
    --  fondu, donc aucun pas de cote : on courrait droit devant en se
    --  deplacant lateralement. Le sprint hors combat appartient au moteur.)

    local inKenjutsu = GetNWBool(ply, "InKenjutsu", false)

    -- KUNAI DE TELEPORTATION AU SPRINT : la course de base du serveur, pas la
    -- marche de garde des lames (retour du 29/10/2026).
    if inKenjutsu and GetNWBool(ply, "IsSprinting", false) then
        local w = ply:GetActiveWeapon()
        if IsValid(w) and w.ArkMinatoArme then inKenjutsu = false end
    end

    if inKenjutsu and onGround then

        local wep = ply:GetActiveWeapon()

        -- UNE SEULE COPIE DU COUP, POUR LES LAMES QUI LE DEMANDENT.
        --
        --  Un coup d'epee est joue DEUX FOIS : `ARK_ANIM:Play` le pose en
        --  calque de geste (message reseau direct, immediat), et la ligne
        --  ci-dessous le repose en sequence principale, d'apres `Ark_AttackAnim`.
        --
        --  Or cette variable passe par ARK_NV, qui envoie PAR LOTS — dix
        --  variables reseau par tick au plus. Le calque arrive donc tout de
        --  suite, la sequence principale un a plusieurs ticks plus tard, et les
        --  deux copies du meme geste tournent dephasees : le haut du corps est
        --  en avance sur le bas. Plus il y a de monde, plus la file s'allonge,
        --  et plus le decalage grandit — c'est en combat que ca se voit le pire.
        --
        --  Une lame qui pose `ArkAnimSolo` renonce a la seconde copie : le
        --  calque de geste joue seul, avec son fondu d'entree, son cross-fade
        --  entre deux coups enchaines et son extinction de fin. Les autres
        --  epees gardent exactement le comportement d'avant.
        if isAttacking and not (IsValid(wep) and wep.ArkAnimSolo) then
            local seq = SeqJ(ply, attackAnim)
            if seq >= 0 then
                return AtkAct(ACT_MP_STAND_IDLE), seq
            end
        end

        -- LA POSTURE PEUT APPARTENIR A L'ARME.
        --
        --  Elle etait ecrite en dur ici : les vingt-huit epees du jeu avaient
        --  donc la meme garde et la meme marche, et en changer une changeait
        --  celle de tout le monde. Une lame peut desormais declarer les
        --  siennes dans `ARK_SWORD_CONFIG` (bloc `anims`) ; celles qui n'en
        --  declarent pas gardent EXACTEMENT ces deux-la.
        --
        --  On lit deux champs poses sur l'arme a son Initialize, pas la table
        --  de configuration : ce chemin tourne a chaque frame et pour chaque
        --  joueur (OPTIMISATION.md §2). Deux lectures de champ, aucune
        --  allocation, aucun appel de fonction.
        local seqName
        if effectivelyMoving then
            seqName = (IsValid(wep) and wep.ArkStanceWalk) or "arkaia_naruto_combatant_walk"
        else
            seqName = (IsValid(wep) and wep.ArkStanceIdle) or "arkaia_m_bigsword_idle_loop"
        end

        local seq = SeqJ(ply, seqName)
        if seq >= 0 then
            return LocoAct(effectivelyMoving and ACT_MP_RUN or ACT_MP_STAND_IDLE), seq
        end
    end

    if inCombat and onGround then

        if isAttacking then

            local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, attackAnim)) or attackAnim
            local seq = SeqJ(ply, seqName)
            if seq >= 0 then
                return AtkAct(ACT_MP_STAND_IDLE), seq
            end
        end

        -- ── LA POSTURE APPARTIENT AU MOTEUR D'ANIMATION ────────────────────
        --
        --  Debout, on ne decide plus rien ici. La posture de combat est portee
        --  par l'arme tenue (les poings, ou la lame), et le moteur y choisit
        --  l'attente, la marche, la course ou le sprint selon l'etat du joueur
        --  — puis fond de l'une a l'autre SANS remettre la phase a zero.
        --
        --  C'est ce qui manquait. En decidant ici, on renvoyait une ACTIVITE
        --  differente entre l'arret et le mouvement, et le passage de l'un a
        --  l'autre repartait du debut de l'animation : la transition entre la
        --  garde et le premier pas etait cassante, et rien dans cette cascade
        --  ne pouvait la reparer.
        --
        --  Reste ici ce que le moteur ne sait pas faire : l'accroupi, qu'aucune
        --  posture ne decrit, et la garde imposee par une aura.
        if (PLY_M.Crouching or ENT_M.Crouching)(ply) then
            local seq = SeqJ(ply, "arkaia_naruto_juk_a_crouch_idle")
            if seq >= 0 then
                return LocoAct(ACT_MP_CROUCH_IDLE), seq
            end
        elseif not effectivelyMoving then
            local override = ARK_ANIM and ARK_ANIM.GetOverride
                and ARK_ANIM:GetOverride(ply, "ark_combatant")
            if override then
                local seq = SeqJ(ply, override)
                if seq >= 0 then
                    return LocoAct(ACT_MP_STAND_IDLE), seq
                end
            end
        end
    end

    if not effectivelyMoving and onGround and not inCombat and not inKenjutsu and not (PLY_M.Crouching or ENT_M.Crouching)(ply) then
        -- posture d'attente choisie par le joueur (sh_styles_anim.lua) ; absente du modele = celle du jeu
        local style = ARK_STYLES_Attente and ARK_STYLES_Attente(ply)
        local seq = style and SeqJ(ply, style) or -1
        if seq < 0 then seq = SeqJ(ply, "arkaia_idle_pose_custom") end
        if seq >= 0 then
            return LocoAct(ACT_MP_STAND_IDLE), seq
        end
    end

end)

-- SORTIES RAPIDES (09/12/2026, FPS du client en foule, CPU du serveur). Les crochets UpdateAnimation ci-dessous
-- tournent pour chaque joueur anime, a chaque image chez le client et a chaque tick sur le serveur. Presque toujours
-- ils sortent sans rien faire ; mais avant de le savoir, chacun payait ses trois gardes (DrivesAnimation du kenjutsu
-- classique, IsValid, armure Kibutsuji) puis un ou deux appels moteur, et certains reecrivaient nil sur nil a travers
-- le __newindex de l'entite. Chacun commence desormais par SA sortie la plus probable, prise seulement quand le chemin
-- d'avant ne ferait rien non plus, quoi que disent ses gardes (elles ne font que sortir) : meme retour, memes effets.
-- Les champs se lisent dans la table du joueur (meme valeur que ply.X, sans le __index de player.lua).
-- Coupe-circuit : ark_anim_sorties_rapides 0.
-- 09/12/2026 (suite) : pour un joueur (meta Player), les sorties rapides prennent aussi IsValid, OnGround, GetNWBool et
-- GetNWFloat dans les metas, comme le __index de player.lua (meta Player d'abord, ou ARK_NV pose ses lecteurs, puis
-- Entity), sans l'appel de ce __index : memes fonctions, memes arguments, meme ordre, meme sortie. Tout autre objet garde
-- la ligne d'avant. Coupe-circuit : ark_anim_sorties_metas 0.
local function TableDe(ply) return ENT_M.GetTable(ply) or ply end

hook.Add("UpdateAnimation", "ARK_DoubleJumpSpeed", function(ply, velocity, maxseqgroundspeed)
    -- au sol et deja remis a zero : le chemin d'avant n'ecrirait que nil sur nil
    if sortiesOn then
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and (PLY_M.OnGround or ENT_M.OnGround)(ply)
                and TableDe(ply)._arkDjPhase == nil then return end
        elseif IsValid(ply) and ply:OnGround() and TableDe(ply)._arkDjPhase == nil then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end
    if ply:OnGround() then
        ply._arkDjPhase = nil
        return
    end

    local now = CurTime()
    local isLocalPlayer = CLIENT and ply == LocalPlayer()
    local predit = isLocalPlayer and DjPredit(ply, now)
    local inDj = DoubleSautActif(ply, now) or predit
    -- salto joue, encore en l'air : la chute continue jusqu'au sol (voir la cascade)
    if not inDj and ply._arkDjPhase ~= 2 then
        ply._arkDjPhase = nil
        return
    end

    -- phase 2 : la chute en boucle (ChuteDoubleSaut), a sa cadence. Elle boucle
    -- d'elle-meme (drapeau looping du .mdl) : plus rien n'est fige en l'air.
    if ply._arkDjPhase == 2 then
        ply:SetPlaybackRate(1)
        return true
    end

    local rev = ply:GetNWBool("Ark_DoubleJumpReverse", false)
        or (predit and ply.Ark_PredictDoubleJumpReverse)

    -- phase 1 : le salto, joue UNE fois depuis sa premiere image (a l'envers
    -- depuis la derniere en marche arriere), puis la chute prend le relais
    if not ply._arkDjPhase then
        ply._arkDjPhase = 1
        ply:SetCycle(rev and 1 or 0)
        ply._arkDjCycle = nil
    end
    -- 18/11 : le salto BOUCLE (drapeau du .mdl). Sous ~55 images/s, un pas
    -- d'image depasse la fenetre des 2 % : le cycle repassait par sa fin sans
    -- y etre vu, et le salto tournait une deuxieme fois. On regarde donc ou
    -- l'image EN COURS va l'amener (un pas = FrameTime / duree jouee) : si elle
    -- passe la fin, elle s'arrete sur la derniere image, et la chute prend la
    -- suivante. Un cycle revenu en arriere (pas d'image mal estime) compte aussi.
    local c = ply:GetCycle()
    local prec = ply._arkDjCycle
    ply._arkDjCycle = c
    local pas = FrameTime() / DureeSalto(ply, predit)
    if rev then
        if c - pas <= 0.001 or (prec and c > prec + 0.5) then
            ply._arkDjPhase = 2
            ply:SetCycle(0)
            ply:SetPlaybackRate(0)
        else
            ply:SetPlaybackRate(-DJ_SALTO_VITESSE)   -- salto plus rapide (reverse)
        end
    else
        if c + pas >= 0.999 or (prec and c < prec - 0.5) then
            ply._arkDjPhase = 2
            ply:SetCycle(0.999)
            ply:SetPlaybackRate(0)
        else
            ply:SetPlaybackRate(DJ_SALTO_VITESSE)    -- salto plus rapide
        end
    end
    return true
end)

-- ── LE SAUT : SA VRAIE CADENCE, ET SA PREMIERE IMAGE ──────────────────────
--
--  DEUX DEFAUTS SUR LA MEME ANIMATION, et personne ne la tenait.
--
--  1. LA CADENCE. Faute de hook, c'est le gamemode qui la pose : il divise la
--     vitesse du joueur par la vitesse au sol de la sequence. Or une animation
--     de saut n'avance pas au sol — cette vitesse vaut zero, la division part a
--     l'infini, et le resultat est plafonne a 2. Le saut se jouait donc a DEUX
--     FOIS sa vitesse. Et au-dela de 1000 u/s de chute, l'autre branche du
--     gamemode le passait a 0.1 : au ralenti. Jamais a sa vitesse.
--
--  2. LA PHASE. Changer de sequence ne remet pas la phase du corps a zero : on
--     decollait au milieu de l'animation, a 70 % si on sautait en pleine
--     foulee. Et comme elle NE BOUCLE PAS (drapeaux 0x0), il ne restait qu'un
--     eclat d'animation avant le gel sur la derniere image.
--
--  Le double saut a son propre traitement juste au-dessus : on ne le touche pas.
hook.Add("UpdateAnimation", "ARK_SautCadence", function(ply, velocity, maxseqgroundspeed)
    -- au sol et deja remis a zero (sortie rapide, voir ARK_DoubleJumpSpeed)
    if sortiesOn then
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and (PLY_M.OnGround or ENT_M.OnGround)(ply)
                and TableDe(ply).Ark_Saut_Rembobine == nil then return end
        elseif IsValid(ply) and ply:OnGround() and TableDe(ply).Ark_Saut_Rembobine == nil then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end

    if ply:OnGround() then
        ply.Ark_Saut_Rembobine = nil
        return
    end

    if ply:GetMoveType() == MOVETYPE_NOCLIP or ply:WaterLevel() > 0 then return end

    local isLocalPlayer = CLIENT and ply == LocalPlayer()
    if DoubleSautActif(ply, CurTime()) or ply._arkDjPhase == 2
        or (isLocalPlayer and DjPredit(ply, CurTime())) then
        return
    end

    -- Le garde qui rend tout le reste sur : si le corps n'est pas REELLEMENT
    -- pose sur la sequence de saut (attaque aerienne, technique, autre pose),
    -- on ne touche a rien. L'ordre des hooks UpdateAnimation n'est pas garanti,
    -- donc on ne se repose sur aucun autre pour sortir avant nous.
    local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, "ark_jump"))
        or "arkaia_07_jump"
    local seq = SeqID(ply, seqName)
    if seq < 0 or ply:GetSequence() ~= seq then return end

    if not ply.Ark_Saut_Rembobine then
        ply.Ark_Saut_Rembobine = true
        ply:SetCycle(0)
    end

    ply:SetPlaybackRate(1)
    return true
end)

-- Course de Glace : la cadence des foulees suit la vitesse reelle.
hook.Add("UpdateAnimation", "ARK_HyotonGlisseCadence", function(ply, velocity, maxseqgroundspeed)
    -- pas de Course de Glace : rien a faire, au sol ou pas (sortie rapide)
    if sortiesOn then
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and not RareGlisse(ply, CurTime()) then return end
        elseif IsValid(ply) and not RareGlisse(ply, CurTime()) then return end
    end
    if not IsValid(ply) or not ply:OnGround() then return end
    if not RareGlisse(ply, CurTime()) then return end
    if velocity:Length2D() <= 10 then return end
    ply:SetPlaybackRate(PlaybackRate(ply, velocity, maxseqgroundspeed, 1.0, 0.6, 1.8))
end)

-- Nuage Sakin, bras croises (voir SAKIN_POSES) : l'emote n'a pas le drapeau de boucle. Elle est relancee a sa fin
-- (client : seule la partie qui boucle, comme les styles, et le fondu de la couche de base en est prevenu), a cadence
-- 1 : sans vitesse au sol, le jeu de base la jouait x2 des que le nuage avance. La bouche (voix) suit toujours.
hook.Add("UpdateAnimation", "ARK_SakinBrasCroises", function(ply, velocity, maxseqgroundspeed)
    if not RareBool(ply, "Ark_IsFlyingSakin") then return end
    local seq = ply:GetSequence()
    if seq < 0 or seq ~= SeqJ(ply, SAKIN_POSES[1]) then return end
    local S = ARK_STYLES
    if CLIENT and S and S.TenirBoucle then S.TenirBoucle(ply, seq, true)
    elseif ply:GetCycle() >= 0.99 then ply:SetCycle(0) end
    ply:SetPlaybackRate(1)
    if CLIENT then
        local GM = GAMEMODE
        if GM and GM.GrabEarAnimation then GM:GrabEarAnimation(ply) end
        if GM and GM.MouthMoveAnimation then GM:MouthMoveAnimation(ply) end
    end
    return true
end)

hook.Add("UpdateAnimation", "ARK_NarutoRunSpeed", function(ply, velocity, maxseqgroundspeed)
    -- ni course chakra ni buste encore incline : le chemin d'avant ne faisait que remplir le cache de l'os (sortie rapide)
    if sortiesOn then
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and not TableDe(ply)._narutoRunLeaning
                and not (PLY_M.GetNWBool or ENT_M.GetNWBool)(ply, "IsNarutoRunning", false) then return end
        elseif IsValid(ply) and not TableDe(ply)._narutoRunLeaning
            and not ply:GetNWBool("IsNarutoRunning", false) then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end

    -- Index du bone Spine2 cache par (joueur, model) : LookupBone = scan
    -- string->bone, il tournait chaque frame par coureur chakra. Sentinelle
    -- false quand le model n'a pas ce bone.
    local curModel = ply:GetModel()
    if ply._arkSpineBone == nil or ply._arkSpineBoneModel ~= curModel then
        ply._arkSpineBoneModel = curModel
        ply._arkSpineBone = ply:LookupBone("ValveBiped.Bip01_Spine2") or false
    end
    local spine = ply._arkSpineBone

    if not ply:GetNWBool("IsNarutoRunning", false) then

        if ply._narutoRunLeaning then
            -- Remise a zero dans les DEUX realms : le serveur doit effacer la
            -- manipulation qu'il repliquait avant ce correctif, sinon un buste
            -- resterait incline pour tout le monde apres la course.
            if spine then
                ply:ManipulateBoneAngles(spine, ANGLE_ZERO)
            end
            ply._narutoRunLeaning = false
            ply._narutoLeanCurrent = 0
        end
        return
    end

    local onGround = ply:OnGround()
    local wasOnGroundRecently = ply.Ark_LastGroundTime and (CurTime() - ply.Ark_LastGroundTime) < 0.15
    if not onGround and not wasOnGroundRecently then return end

    -- Course chakra : c'est ici que le patinage se voyait le plus, parce que
    -- c'est l'etat le plus rapide du jeu (+300 de base, plus les multiplicateurs)
    -- et que la cadence etait figee a 1.2 pour toutes les vitesses. La borne
    -- haute est large : un joueur tres buffe doit pouvoir depasser 1.2.
    ply:SetPlaybackRate(PlaybackRate(ply, velocity, maxseqgroundspeed, 1.2, 0.7, 2.2))

    -- L'INCLINAISON DU BUSTE SE CALCULE CHEZ CHAQUE CLIENT, PAS SUR LE SERVEUR.
    --
    -- Elle est purement visuelle. Le serveur la calculait puis la posait avec
    -- `ManipulateBoneAngles`, qui se replique — et QUATRE quantifications
    -- s'empilaient sur le chemin. C'est ce qui donnait un buste s'inclinant par
    -- MARCHES en strafe ou en tournant la camera :
    --
    --   1. le client n'envoie son angle que 10 fois par seconde au plus, et
    --      seulement s'il a bouge de 0,03 (cl_naruto_run.lua) ;
    --   2. le serveur re-filtre a 12,5 Hz et ne propageait le NWFloat que pour
    --      un changement de plus de 0,1 — soit 2 degres d'un coup
    --      (sv_naruto_run.lua, seuil abaisse a 0,03 en meme temps que ceci) ;
    --   3. le lissage tournait au tick serveur : 25 paliers par seconde ;
    --   4. le resultat repartait en reseau, fige entre deux instantanes.
    --
    -- Cote client, le meme calcul tourne a la frequence d'AFFICHAGE (souvent
    -- 5 a 6 fois le tick) et chacun lisse pour soi : les paliers deviennent un
    -- glissement, y compris sur les autres joueurs.
    --
    -- Cout : ZERO octet de reseau en plus — l'angle voyageait deja en NWFloat —
    -- et une manipulation d'os en moins par coureur et par tick sur le serveur.
    if CLIENT and spine then
        local turnAmount = ply:GetNWFloat("NarutoRunTurnAngle", 0)
        local leanAngle = turnAmount * 20
        ply._narutoLeanCurrent = ply._narutoLeanCurrent or 0
        -- Alpha borne a 1 : a 5 images/s, FrameTime*6 vaut 1,2 et l'inclinaison
        -- depassait sa cible avant de revenir — un tremblement a bas framerate.
        ply._narutoLeanCurrent = Lerp(math.min(FrameTime() * 6, 1), ply._narutoLeanCurrent, leanAngle)
        -- Angle persistant par joueur : zero alloc par frame.
        local a = ply._arkLeanAng
        if not a then a = Angle(0, 0, 0) ply._arkLeanAng = a end
        a.r = ply._narutoLeanCurrent
        ply:ManipulateBoneAngles(spine, a)
        ply._narutoRunLeaning = true
    end

    return true
end)

hook.Add("UpdateAnimation", "ARK_SprintNormalSpeed", function(ply, velocity, maxseqgroundspeed)
    if sortiesOn then   -- sortie rapide
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and not (PLY_M.GetNWBool or ENT_M.GetNWBool)(ply, "IsSprinting", false) then return end
        elseif IsValid(ply) and not ply:GetNWBool("IsSprinting", false) then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end
    if not ply:OnGround() then return end

    local isSprinting = ply:GetNWBool("IsSprinting", false)
    if not isSprinting then return end
    if ply:GetNWBool("InCombatMode", false) then return end
    if ply:GetNWBool("IsNarutoRunning", false) then return end

    local isMoving = velocity:Length2D() > 10
    if not isMoving then return end

    -- sprint d'un style choisi par le joueur : sa cadence suit sa vitesse au sol (sh_styles_anim.lua)
    if ARK_STYLES_Cadence and ARK_STYLES_Cadence(ply, velocity) then return true end

    -- Reference = course : a pleine vitesse le rapport vaut 1 et la cadence
    -- retombe sur 1.1, exactement le rendu d'avant.
    ply:SetPlaybackRate(PlaybackRate(ply, velocity, maxseqgroundspeed, 1.1, 0.6, 1.6))

    return true
end)

hook.Add("UpdateAnimation", "ARK_SprintBackwardSpeed", function(ply, velocity, maxseqgroundspeed)
    -- immobile ou en combat : rien a faire (sortie rapide)
    if sortiesOn then
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and ((velocity and velocity:Length2D() <= 10)
                or (PLY_M.GetNWBool or ENT_M.GetNWBool)(ply, "InCombatMode", false)) then return end
        elseif IsValid(ply) and ((velocity and velocity:Length2D() <= 10)
            or ply:GetNWBool("InCombatMode", false)) then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end
    if not ply:OnGround() then return end

    if ply:GetNWBool("InCombatMode", false) then return end
    if ply:GetNWBool("IsNarutoRunning", false) then return end

    local isMoving = velocity:Length2D() > 10
    if not isMoving then return end

    if not ARK_IsSprintingBackward(ply, velocity) then return end
    if ARK_STYLES_Cadence and ARK_STYLES_Cadence(ply, velocity) then return true end

    ply:SetPlaybackRate(PlaybackRate(ply, velocity, maxseqgroundspeed, 1.3, 0.6, 1.7))

    return true
end)

hook.Add("UpdateAnimation", "ARK_WalkBackwardSpeed", function(ply, velocity, maxseqgroundspeed)
    -- immobile ou en combat : rien a faire (sortie rapide)
    if sortiesOn then
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and ((velocity and velocity:Length2D() <= 10)
                or (PLY_M.GetNWBool or ENT_M.GetNWBool)(ply, "InCombatMode", false)) then return end
        elseif IsValid(ply) and ((velocity and velocity:Length2D() <= 10)
            or ply:GetNWBool("InCombatMode", false)) then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end
    if not ply:OnGround() then return end

    if ply:GetNWBool("InCombatMode", false) then return end
    if ply:GetNWBool("IsSprinting", false) then return end
    if ply:GetNWBool("IsNarutoRunning", false) then return end

    local isMoving = velocity:Length2D() > 10
    if not isMoving then return end

    if not ARK_IsWalkingBackward(ply, velocity) then return end
    if ARK_STYLES_Cadence and ARK_STYLES_Cadence(ply, velocity) then return true end

    -- Marche arriere : la reference est la MARCHE, pas la course. Sinon le
    -- rapport serait toujours bien en dessous de 1 et l'animation ramperait.
    ply:SetPlaybackRate(PlaybackRate(ply, velocity, maxseqgroundspeed, 1.5, 0.6, 1.8, ply:GetWalkSpeed()))
    return true
end)

hook.Add("UpdateAnimation", "ARK_ChakraChargeSpeed", function(ply, velocity, maxseqgroundspeed)
    if sortiesOn then   -- sortie rapide
        if metasOn and getmetatable(ply) == PLY_M then
            if (PLY_M.IsValid or ENT_M.IsValid)(ply) and not (PLY_M.GetNWBool or ENT_M.GetNWBool)(ply, "IsChargingChakra", false)
                and not TableDe(ply).Ark_PredictCharging then return end
        elseif IsValid(ply) and not ply:GetNWBool("IsChargingChakra", false)
            and not TableDe(ply).Ark_PredictCharging then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end
    if not ply:GetNWBool("IsChargingChakra", false) and not ply.Ark_PredictCharging then return end

    ply:SetPlaybackRate(1.0)
    return true
end)

-- (déplacement en combat = animation par défaut du moteur, comme hors combat —
-- plus de forçage de pose params ni de move anim de stance dédiée.)

local ARK_STUDIO_LOOPING = 32768

hook.Add("UpdateAnimation", "ARK_MeleeAttackSpeed", function(ply, velocity, maxseqgroundspeed)
    -- pas de coup en cours et rien a remettre a zero : le chemin d'avant n'ecrirait que nil sur nil (sortie rapide).
    -- Le flottant d'abord : la chaine du geste n'est lue que pendant un coup.
    local mjA = sortiesOn and metasOn and getmetatable(ply) == PLY_M
    if sortiesOn and (mjA and (PLY_M.IsValid or ENT_M.IsValid)(ply) or not mjA and IsValid(ply)) then
        local t = TableDe(ply)
        local predit = CLIENT and t.Ark_AttaqueLocale
        if not (predit and predit.fin > CurTime())
            and (mjA and (PLY_M.GetNWFloat or ENT_M.GetNWFloat)(ply, "Ark_AttackEnd", 0) or not mjA and ply:GetNWFloat("Ark_AttackEnd", 0)) <= CurTime()
            and t.Ark_MeleeAtk_LastEnd == nil and t.Ark_MeleeAtk_CycleLast == nil
            and t.Ark_MeleeAtk_OneshotHold == nil and t.Ark_MeleeAtk_Rembobine == nil then return end
    end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.DrivesAnimation and ARK_KEN_CLASSIC.DrivesAnimation(ply) then return end
    if not IsValid(ply) then return end
    if RareBool(ply, "KibutsujiArmureActive") then return end
    local attackAnim = ply:GetNWString("Ark_AttackAnim", "")
    local attackEnd = ply:GetNWFloat("Ark_AttackEnd", 0)
    -- coup predit du joueur local (poings du nouveau combat) : le meme que CalcMainActivity, tant qu'il court
    local predit = CLIENT and ply.Ark_AttaqueLocale
    if predit and predit.fin > CurTime() then attackAnim, attackEnd = predit.anim, predit.fin end

    if attackAnim == "" or attackEnd <= CurTime() then
        ply.Ark_MeleeAtk_LastEnd = nil
        ply.Ark_MeleeAtk_CycleLast = nil
        ply.Ark_MeleeAtk_OneshotHold = nil
        ply.Ark_MeleeAtk_Rembobine = nil
        return
    end

    -- Cle d'invalidation = (attackEnd, model). Le model doit en faire partie :
    -- un swap de model en pleine attaque laissait un seqid perime.
    local curModel = ply:GetModel()
    if ply.Ark_MeleeAtk_LastEnd ~= attackEnd or ply.Ark_MeleeAtk_Model ~= curModel then
        -- un autre joueur qui frappe aux poings du nouveau combat : son corps suivra la camera pendant le geste
        -- (cl_ark_toshi_poings.lua) ; une fois par coup, pas a chaque image
        if CLIENT and Ark_Toshi and Ark_Toshi.CoupPoingsVu then Ark_Toshi.CoupPoingsVu(ply, attackEnd) end
        ply.Ark_MeleeAtk_LastEnd = attackEnd
        ply.Ark_MeleeAtk_Model = curModel
        ply.Ark_MeleeAtk_CycleLast = nil
        ply.Ark_MeleeAtk_OneshotHold = nil
        ply.Ark_MeleeAtk_Rembobine = nil

        -- seqid + flag looping constants pour toute la fenetre d'attaque :
        -- resolus une seule fois ici au lieu de LookupSequence +
        -- GetSequenceFlags a chaque frame (meme pattern que cl_anim.lua:101).
        -- IMPORTANT : resolution override-AWARE (ResolveSequence), identique
        -- a CalcMainActivity. Sinon, quand un override remappe la cle (ex:
        -- aura Sanbi sur ark_melee_left/right), le seqid cache divergeait de
        -- la sequence reellement jouee => le guard ligne ~468 sortait tot et
        -- le freeze-hold de derniere frame ne se declenchait jamais.
        local seqName = (ARK_ANIM and ARK_ANIM.ResolveSequence and ARK_ANIM:ResolveSequence(ply, attackAnim))
            or (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences[attackAnim])
            or attackAnim
        local sid = ply:LookupSequence(seqName)
        ply.Ark_MeleeAtk_SeqId = sid
        -- combo du Juken parfait (un seul geste de huit coups, accelere par le niveau) : nom de sa sequence, sinon nil
        ply.Ark_MeleeAtk_Juken = ARK_MELEE_JUKEN and attackAnim == ARK_MELEE_JUKEN.geste and seqName or nil
        ply.Ark_MeleeAtk_Vitesse = nil
        local lp = false
        if sid >= 0 and ply.GetSequenceFlags then
            local f = ply:GetSequenceFlags(sid)
            if f then lp = bit.band(f, ARK_STUDIO_LOOPING) ~= 0 end
        end
        ply.Ark_MeleeAtk_Looping = lp
    end

    if not ply:OnGround() and string.find(attackAnim, "m_attack_aerial_a_bangles_cmb_", 1, true) then
        ply:SetPlaybackRate(1.3)
    else
        -- Juken parfait : la copie de la sequence principale avance a la vitesse du geste (m1_playback_mult) ; a la vitesse
        -- 1, elle etait en retard sur lui et ressortait, plus lente, des qu'il s'effacait a la fin du combo
        local juken = CLIENT and ply.Ark_MeleeAtk_Juken
        if juken and ARK_ANIM and ARK_ANIM.VitesseGeste then
            ply.Ark_MeleeAtk_Vitesse = ARK_ANIM.VitesseGeste(ply, juken) or ply.Ark_MeleeAtk_Vitesse
        end
        ply:SetPlaybackRate(juken and ply.Ark_MeleeAtk_Vitesse or 1.0)
    end

    local seqid = ply.Ark_MeleeAtk_SeqId or -1
    if seqid < 0 or ply:GetSequence() ~= seqid then
        return true
    end

    -- ── CHAQUE COUP REPART DE SA PREMIERE IMAGE ────────────────────────────
    --
    --  Le corps ne remet pas sa phase a zero quand la sequence change : il
    --  garde celle d'avant. Or le coup precedent finissait GELE sur sa
    --  derniere image (le freeze-hold ci-dessous, phase 0.999). Le coup
    --  suivant reprenait donc a 99 % de lui-meme — c'est-a-dire immobile —
    --  pendant que la couche de geste, elle, le jouait bien depuis le debut.
    --  Deux fois la meme animation, dephasees, melangees sur un seul
    --  squelette : c'est exactement ce qu'on voyait en martelant le clic.
    --
    --  Une seule remise a zero par coup. Pas a chaque frame : ce serait
    --  l'animation entiere qui resterait bloquee sur son image d'ouverture.
    if not ply.Ark_MeleeAtk_Rembobine then
        ply.Ark_MeleeAtk_Rembobine = true
        ply:SetCycle(0)
        ply.Ark_MeleeAtk_CycleLast = nil
    end

    if not ply.Ark_MeleeAtk_OneshotHold then
        local c = ply:GetCycle()
        local last = ply.Ark_MeleeAtk_CycleLast
        ply.Ark_MeleeAtk_CycleLast = c

        local looping = ply.Ark_MeleeAtk_Looping or false

        if looping then
            if last ~= nil and c < last - 0.02 and last > 0.2 then
                ply.Ark_MeleeAtk_OneshotHold = true
            end
        elseif c >= 0.97 then
            ply.Ark_MeleeAtk_OneshotHold = true
        end
    end

    if ply.Ark_MeleeAtk_OneshotHold then
        ply:SetPlaybackRate(0)
        local c = ply:GetCycle()
        if c < 0.85 then
            ply:SetCycle(0.999)
        end
    end

    return true
end)

local KIBUTSUJI_ARMURE_LOOP_SEQS = {
    ["merzsusanoodebout_idle"] = true,
    ["merzsusanooidle"] = true,
}

hook.Add("UpdateAnimation", "ARK_KibutsujiArmurePlaybackLock", function(ply, velocity, maxseqgroundspeed)
    if not IsValid(ply) then return end
    if not RareBool(ply, "KibutsujiArmureActive") then return end

    local nm = ply:GetNWString("KibutsujiArmureSeq", "")
    if nm == "" or KIBUTSUJI_ARMURE_LOOP_SEQS[nm] then
        ply:SetPlaybackRate(1)
        return
    end

    local want = SeqID(ply, nm)
    if want < 0 or ply:GetSequence() ~= want then
        ply:SetPlaybackRate(1)
        return
    end

    if ply:GetCycle() >= 0.985 then
        ply:SetPlaybackRate(0)
        ply:SetCycle(0.999)
    else
        ply:SetPlaybackRate(1)
    end
end)

