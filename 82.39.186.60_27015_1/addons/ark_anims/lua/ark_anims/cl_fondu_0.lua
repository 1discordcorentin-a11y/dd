-- oink.industries
-- lua source: addons/ark_anims/lua/ark_anims/cl_fondu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── MOTEUR DE FONDUS DES GESTES (client) ─────────────────────────────────────
--
--  POURQUOI. Un geste (technique, coup, emote) se jouait dans UN SEUL
--  emplacement de geste. En enchainer un autre remplacait la sequence de cet
--  emplacement d'une image a l'autre : la pose du geste sortant disparaissait
--  d'un coup et le suivant repartait de sa premiere image. C'est la « coupure
--  nette » vue en jeu (mesure du banc du 21/11 : pics de saccade a chaque
--  enchainement). Le fondu de poids qui existait ne melangeait que le geste et
--  la posture de base, jamais deux gestes entre eux.
--
--  CE QUE FAIT CE MOTEUR. Un « canal » possede DEUX emplacements de geste. Le
--  geste suivant part dans l'emplacement libre pendant que le precedent
--  continue de jouer, puis s'efface : vrai fondu enchaine, la pose glisse de
--  l'un a l'autre. C'est ce que fait Solve (poids lisse sur 0,3 s, queue de
--  fin qui decroit) avec un emplacement de plus pour les enchainements.
--
--   - entree (base -> geste) : poids 0 -> 1, courbe lissee (smoothstep) ;
--   - enchainement (geste -> geste) : l'ordre des couches compte (la plus
--     haute recouvre l'autre). Le nouveau au-dessus : il monte, l'ancien reste
--     dessous a son poids puis disparait. Le nouveau en dessous : il monte vite
--     sous l'ancien, qui s'efface ensuite. Dans les deux cas la posture de base
--     ne transparait pas au milieu ;
--   - sortie d'un geste unique : la derniere image est TENUE (cycle gele) et
--     le poids redescend autour de la fin annoncee par le serveur, au lieu de
--     s'eteindre d'un coup (autokill du moteur) ou de reboucler sur la premiere
--     image (94 % de nos sequences portent le drapeau de boucle) ;
--   - arret : tous les gestes du canal s'effacent ensemble.
--
--  COUT. Une boucle Think qui ne parcourt que les joueurs ayant un geste en
--  cours (table `actifs`), zero allocation par image : les voix sont creees au
--  lancement d'un geste, pas a chaque image. Rien ne tourne quand personne ne
--  joue de geste.
--
--  Les poids sont des fonctions du TEMPS (CurTime), pas d'une accumulation par
--  image : un joueur qu'on ne dessine pas (hors champ, premiere personne)
--  retrouve le bon poids des qu'on le revoit, et le resultat est le meme a 30
--  ou a 144 images par seconde.

ARK_FONDU = ARK_FONDU or {}
local F = ARK_FONDU

local CurTime = CurTime
local FrameTime = FrameTime
local IsValid = IsValid
local pairs = pairs
local math_min = math.min
local math_max = math.max
local math_sqrt = math.sqrt

-- Killswitch de session (convar repliquee creee dans sh_anim.lua, sans archive).
local _cvFondu
function F.Actif()
    _cvFondu = _cvFondu or GetConVar("ark_anim_fondu")
    return not _cvFondu or _cvFondu:GetBool()
end

-- 09/12/2026 (FPS) : corps allégé d'ARK_Fondu_Base (PreRender, chaque joueur, chaque image). Pour un joueur (meta
-- Player), les méthodes sont prises dans les metas comme le fait le __index de player.lua (meta Player, puis Entity),
-- sans l'appel de ce __index : mêmes fonctions, mêmes arguments, même ordre, même résultat pour chaque joueur. Tous les
-- joueurs passent (tri hors champ depuis le 16/12, plus bas). Coupe-circuit ark_anim_fondu_rapide 0 (sh_anim.lua) : lectures d'avant.
local PLY_MF, ENT_MF = FindMetaTable("Player"), FindMetaTable("Entity")
local _cvRapide
local function Rapide()
    _cvRapide = _cvRapide or GetConVar("ark_anim_fondu_rapide")
    return _cvRapide ~= nil and _cvRapide:GetBool()
end

local function Lisse(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return t * t * (3 - 2 * t)
end
F.Lisse = Lisse

-- ── durees (s) ────────────────────────────────────────────────────────────
F.ENTREE_MAX  = 0.18   -- base -> geste (court : un dash ou un coup doit partir tout de suite)
F.ENTREE_MIN  = 0.06
F.ENTREE_PART = 0.25   -- part de la duree du geste
F.CHAINE_MAX  = 0.22   -- geste -> geste
F.CHAINE_MIN  = 0.10
F.SORTIE_MAX  = 0.32   -- geste unique -> base
F.SORTIE_MIN  = 0.12
F.ARRET       = 0.25   -- arret demande par le serveur
F.TENUE       = 0.985  -- cycle ou la derniere image est tenue (jamais 1 : une sequence en boucle y revient a l'image 0)

-- Tables gardees dans ARK_FONDU : le fichier est inclus par cl_anim.lua ET
-- cl_emote_gesture.lua (et relu par le rechargement a chaud) ; une seconde
-- inclusion ne doit ni perdre les gestes en cours ni laisser des canaux
-- pointer vers d'anciennes methodes.
local actifs = F.actifs or {}      -- [ply] = true tant qu'un canal a une voix sur ce joueur
F.actifs = actifs
F.canaux = F.canaux or {}

local Canal = F.CanalMT or {}
F.CanalMT = Canal
Canal.__index = Canal

--- Canal de gestes a deux emplacements (slotA, slotB). Un canal par usage :
--- les techniques (ARK_ANIM) et les emotes ont chacune le leur.
function F.Canal(nom, slotA, slotB)
    local c = F.canaux[nom]
    if not c then
        c = setmetatable({ nom = nom, etats = {} }, Canal)
        F.canaux[nom] = c
    end
    c.slots = { slotA, slotB }
    return c
end

-- poids d'une voix a l'instant `now` (fonction du temps, sans etat)
local function Poids(v, now)
    local w
    if now >= v.tb then
        w = v.w1
    elseif now <= v.ta then
        w = v.w0
    else
        w = v.w0 + (v.w1 - v.w0) * Lisse((now - v.ta) / (v.tb - v.ta))
    end
    if v.finA and now > v.finA then
        w = w * (1 - Lisse((now - v.finA) / (v.finB - v.finA)))
    end
    return w
end
F.Poids = Poids

--- Etat du canal pour ce joueur (nil si aucun geste) : { voix = {[1], [2]}, princ = index }
function Canal:Etat(ply)
    return self.etats[ply]
end

--- Emplacement de geste de la voix principale (le geste « en cours »), ou nil.
function Canal:SlotPrincipal(ply)
    local e = self.etats[ply]
    local v = e and e.princ and e.voix[e.princ]
    return v and v.slot
end

local function Couper(ply, v)
    ply:AnimSetGestureWeight(v.slot, 0)
    ply:AnimResetGestureSlot(v.slot)
end

--- Joue `seqid` sur `ply`.
--- o.boucle   : geste en boucle (pas de fin)
--- o.vitesse  : vitesse de lecture
--- o.cycle    : cycle de depart (0..1)
--- o.duree    : duree restante annoncee par le serveur (s), sinon calculee
--- o.immediat : poids plein tout de suite (joueur dormant : rien a fondre)
--- o.arret    : cycle ou la derniere image est tenue, s'il est plus tot que F.TENUE
function Canal:Jouer(ply, seqid, o)
    local now = CurTime()
    local e = self.etats[ply]
    if not e then
        e = { voix = {} }
        self.etats[ply] = e
    end

    local vitesse = o.vitesse or 1
    if vitesse <= 0 or vitesse ~= vitesse then vitesse = 1 end
    local cycle0 = o.cycle or 0
    local dureeSeq = ply:SequenceDuration(seqid) or 1
    if dureeSeq <= 0 then dureeSeq = 1 end
    local duree = o.duree
    if not duree or duree <= 0 then duree = dureeSeq * (1 - cycle0) / vitesse end

    -- voix la plus visible en ce moment : c'est d'elle qu'on part. Pas
    -- seulement la principale : le serveur envoie souvent un Arret JUSTE avant
    -- la lecture suivante (emotes, PlayOverride) ; la voix qui s'efface est
    -- alors encore pleine, et le nouveau geste doit se fondre depuis elle.
    local ancienIdx, wAncienne = nil, 0
    for k, v in pairs(e.voix) do
        local w = Poids(v, now)
        if w > wAncienne then ancienIdx, wAncienne = k, w end
    end
    local ancienne = ancienIdx and e.voix[ancienIdx]
    local enchaine = ancienne ~= nil and wAncienne > 0.02

    -- emplacement : celui que la voix la plus visible n'occupe pas
    local idx = (ancienIdx == 1) and 2 or 1
    if self.slots[1] == self.slots[2] then idx = 1 end
    local slot = self.slots[idx]

    -- une voix encore presente dans cet emplacement (3e geste pendant un
    -- fondu) est abandonnee : elle etait deja en train de s'effacer
    local occupant = e.voix[idx]
    if occupant and occupant ~= ancienne then
        e.voix[idx] = nil
    end

    local fen
    if enchaine then
        fen = math.Clamp(duree * 0.3, F.CHAINE_MIN, F.CHAINE_MAX)
    else
        fen = math.Clamp(duree * F.ENTREE_PART, F.ENTREE_MIN, F.ENTREE_MAX)
    end
    if o.immediat then fen = 0 end

    local dessus = enchaine and (slot > ancienne.slot)
    local monteeNouv = fen

    -- l'ancienne voix (et toute autre encore vivante) s'efface
    for k, v in pairs(e.voix) do
        if k ~= idx or (v == ancienne and self.slots[1] == self.slots[2]) then
            local w = Poids(v, now)
            v.finA, v.finB = nil, nil
            if v == ancienne and dessus and fen > 0 then
                -- le nouveau recouvre l'ancienne : elle garde son poids sous lui
                v.w0, v.w1, v.ta, v.tb = w, w, now, now + fen
            else
                v.w0, v.w1, v.ta, v.tb = w, 0, now, now + fen
                if v == ancienne and enchaine and fen > 0 then
                    -- le nouveau est dessous : il monte vite, l'ancienne s'efface
                    monteeNouv = fen * 0.45
                end
            end
            v.mort = now + fen
        end
    end

    if self.slots[1] == self.slots[2] and ancienne then
        e.voix[1] = nil   -- canal a un seul emplacement : la sequence est remplacee
    end

    ply:AddVCDSequenceToGestureSlot(slot, seqid, cycle0, false)
    if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(slot, vitesse) end

    local v = {
        slot = slot, seq = seqid, vitesse = vitesse, dureeSeq = dureeSeq,
        w0 = 0, w1 = 1, ta = now, tb = now + monteeNouv,
        boucle = o.boucle and true or false,
        cyc = cycle0, tenu = false, arret = o.arret and math_min(o.arret, F.TENUE) or F.TENUE,
    }
    if fen <= 0 then v.w0 = 1 end
    if not v.boucle then
        local fin = now + duree
        local sortie = math.Clamp(duree * 0.35, F.SORTIE_MIN, F.SORTIE_MAX)
        -- la sortie chevauche la fin : 60 % avant, 40 % sur la derniere image tenue
        v.finA = math_max(fin - sortie * 0.6, v.tb)
        v.finB = v.finA + sortie
        v.mort = v.finB
    end
    ply:AnimSetGestureWeight(slot, Poids(v, now))

    e.voix[idx] = v
    e.princ = idx
    actifs[ply] = true
    return v
end

--- Efface tous les gestes du canal sur ce joueur (duree en s, defaut F.ARRET).
function Canal:Arreter(ply, duree)
    local e = self.etats[ply]
    if not e then return end
    duree = duree or F.ARRET
    local now = CurTime()
    for _, v in pairs(e.voix) do
        local w = Poids(v, now)
        v.finA, v.finB = nil, nil
        v.w0, v.w1, v.ta, v.tb = w, 0, now, now + duree
        v.mort = now + duree
    end
    e.princ = nil
end

--- Coupe tout, sans fondu (joueur sorti du PVS, entite retiree).
function Canal:Vider(ply)
    local e = self.etats[ply]
    if not e then return end
    if IsValid(ply) then
        for _, v in pairs(e.voix) do Couper(ply, v) end
    end
    self.etats[ply] = nil
end

-- mise a jour d'un joueur : poids, tenue de la derniere image, fin des voix.
-- Rend false quand le canal n'a plus rien sur ce joueur.
function Canal:Maj(ply, e, now, dt)
    local reste = false
    for k, v in pairs(e.voix) do
        if v.mort and now >= v.mort then
            Couper(ply, v)
            e.voix[k] = nil
            if e.princ == k then
                e.princ = nil
                -- fin naturelle du geste en cours (pas un remplacement) : le
                -- proprietaire du canal efface son etat (cl_anim : GesteEnCours)
                if self.surFin then self.surFin(ply, v.seq) end
            end
        else
            reste = true
            if not v.boucle and not v.tenu then
                -- la derniere image est tenue AVANT que le cycle n'atteigne 1 :
                -- une sequence marquee en boucle y reviendrait a sa premiere image
                local c = ply:GetLayerCycle(v.slot) or 0
                local pas = v.vitesse * dt / v.dureeSeq
                if c >= v.arret - pas * 1.5 or c < v.cyc - 0.5 then
                    if ply.SetLayerCycle then ply:SetLayerCycle(v.slot, math_min(math_max(c, v.cyc), v.arret)) end
                    if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(v.slot, 0) end
                    v.tenu = true
                else
                    v.cyc = c
                end
            end
            ply:AnimSetGestureWeight(v.slot, Poids(v, now))
        end
    end
    return reste
end

hook.Add("Think", "ARK_Fondu_Gestes", function()
    if next(actifs) == nil then return end
    local now = CurTime()
    local dt = FrameTime()
    for ply in pairs(actifs) do
        local vivant = false
        if IsValid(ply) then
            for _, c in pairs(F.canaux) do
                local e = c.etats[ply]
                if e then
                    if c:Maj(ply, e, now, dt) then
                        vivant = true
                    else
                        c.etats[ply] = nil
                    end
                end
            end
        else
            for _, c in pairs(F.canaux) do c.etats[ply] = nil end
        end
        if not vivant then actifs[ply] = nil end
    end
end)

-- ── LISSAGE DES PARAMETRES DE DEPLACEMENT (move_x / move_y) ─────────────────
--
--  POURQUOI. Nos marches et courses (garde de combat, kenjutsu, hors combat)
--  sont des fondus a 9 directions pilotes par move_x / move_y, que le moteur
--  recalcule a CHAQUE image depuis la vitesse instantanee. Le centre de la
--  grille (vitesse nulle) EST la pose d'attente : mesure du 21/11, la marche
--  de garde a l'arret = main droite a (4,5 ; -16,3 ; 51,8), exactement la
--  garde. Or un joueur s'arrete en une ou deux images (frottement) : la
--  grille s'effondre sur son centre d'un coup, et le corps passe de la marche
--  a la garde en une image. Meme chose quand on inverse un pas chasse
--  (move_y de -1 a +1). C'etait la coupure la plus frequente du jeu.
--
--  CE QU'ON FAIT. Juste avant de dessiner un joueur, on remplace les deux
--  parametres calcules par le moteur par leur version amortie (ressort
--  critique, ~0,12 s) : l'arret et les demi-tours deviennent un mouvement.
--  Le moteur recalcule depuis la vitesse a l'image suivante ; on ne lit que
--  sa valeur fraiche, jamais la notre.
--
--  Une seule mise a jour par image et par joueur (FrameNumber) : PrePlayerDraw
--  est appele a chaque passe de rendu (reflets, ombres...). Les os deja
--  calcules dans l'image (un autre systeme a lu une position d'os avant le
--  dessin) sont invalides pour que le dessin prenne la valeur amortie.
F.POSE_LISSAGE = 0.12   -- s (temps de reponse du ressort)

local function Amortir(cur, cible, vit, temps, dt)
    -- ressort critique (forme stable a tout pas de temps)
    local omega = 2 / temps
    local x = omega * dt
    local ex = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
    local ecart = cur - cible
    local tmp = (vit + omega * ecart) * dt
    vit = (vit - omega * tmp) * ex
    return cible + (ecart + tmp) * ex, vit
end

-- ── FONDU DE LA COUCHE DE BASE (attente / marche / course / saut / garde) ────
--
--  POURQUOI. Le moteur devrait fondre seul deux sequences principales
--  (fadein/fadeout des .mdl, 0,2-0,3 s). Mesure du 21/11 : il le fait dans
--  certains cas (bascule forcee sur un joueur immobile) et PAS dans d'autres
--  (arret en garde, retombee de saut, dash : la pose change en une image), et
--  le moindre reglage des parametres de pose suffit a lui faire perdre son
--  fondu. On ne s'appuie donc plus sur lui.
--
--  CE QU'ON FAIT. Quand la sequence principale d'un joueur change, l'ANCIENNE
--  continue de jouer (meme cycle, meme vitesse) dans l'emplacement de geste le
--  plus bas (ATTACK_AND_RELOAD, ordre 0 : sous tous les autres gestes), a poids
--  plein, puis s'efface en F.BASE_FONDU secondes. La nouvelle apparait donc
--  par-dessous, comme un vrai fondu enchaine.
--
--  Deux changements tres rapproches (marche puis course 0,05 s plus tard) : si
--  le fondu en cours est encore a plus de mi-poids, on le laisse finir au lieu
--  de le relancer (sinon sa pose disparaitrait d'un coup).
--
--  Meme traitement quand la sequence ne change pas mais que son cycle est
--  remis en arriere en pleine lecture (AnimRestartMainSequence du saut dans le
--  jeu de base, SetCycle(0) d'un hook) : l'ancienne phase continue dessous.
--
--  ATTACK_AND_RELOAD est aussi l'emplacement des evenements d'arme du jeu de
--  base : un changement d'arme le remet a zero (PLAYERANIMEVENT_CANCEL_RELOAD,
--  a chaque entree/sortie du mode combat), un tir y joue son geste. Remis a
--  zero pendant notre fondu : on le repose a l'identique. Occupe par une AUTRE
--  sequence : c'est l'arme qui parle, on lui laisse la place.
--
--  CE QUI N'EST PAS UNE RELANCE (22/12/2026, staff : « les animations de
--  deplacement (course, etc.) se relancent en boucle, ce qui provoque des
--  saccades ») :
--   - un tour de boucle normal vu a faible nombre d'images : la course du jeu
--     tourne a x2, a moins de ~27 images/s le pas d'une image depasse 0,1 et
--     l'image d'avant le tour peut etre sous 0,9. La phase ATTENDUE (ancienne +
--     cadence x temps / duree) passe alors la fin du clip : c'est un tour, pas
--     une relance, on ne fond pas ;
--   - le rebouclage d'un style d'animation (cl_styles_boucle.lua ne joue que la
--     partie du clip qui boucle) : il appelle F.Reboucle avec son recul, la
--     phase gardee recule d'autant. Sans cela, l'ancienne phase continuait
--     au-dela de la fenetre, dans l'arret du clip, a chaque tour.
F.BASE_FONDU = 0.25
F.SLOT_BASE = GESTURE_SLOT_ATTACK_AND_RELOAD
F.TOUR_ATTENDU = 0.95   -- phase attendue au-dela de laquelle un retour en arriere est un tour de boucle

--- Un systeme qui fait lui-meme reboucler la sequence principale d'un joueur dit ici de combien il a recule sa phase.
function F.Reboucle(ply, recul)
    local t = ply:GetTable()
    if t and t._arkBc and recul and recul > 0 then t._arkBc = t._arkBc - recul end
end

local function FonduBase(ply, t, now, R)
    local seq, cycle
    if R then
        seq = (PLY_MF.GetSequence or ENT_MF.GetSequence)(ply)
        cycle = (PLY_MF.GetCycle or ENT_MF.GetCycle)(ply)
    else
        seq = ply:GetSequence()
        cycle = ply:GetCycle()
    end
    local ancien = t._arkBs
    local cycleAncien, vitAncien = t._arkBc, t._arkBr
    -- joueur pas dessine depuis un moment : son ancienne sequence ne veut plus
    -- rien dire, on ne fond pas depuis elle
    local dtB = t._arkBv and (now - t._arkBv) or 0
    if dtB > 0.25 then ancien = nil end
    t._arkBv = now
    t._arkBs = seq
    t._arkBc = cycle
    if R then t._arkBr = (PLY_MF.GetPlaybackRate or ENT_MF.GetPlaybackRate)(ply) else t._arkBr = ply:GetPlaybackRate() end
    local slot = F.SLOT_BASE

    local depart = false
    if ancien and ancien >= 0 then
        if ancien ~= seq then
            depart = true
        elseif cycleAncien and cycleAncien > 0.05 and cycleAncien < 0.9 and cycle < cycleAncien - 0.15 then
            -- meme sequence relancee depuis le debut, sauf un tour de boucle vu a faible nombre d'images (plus haut)
            local d = ply:SequenceDuration(seq) or 1
            if not d or d <= 0 then d = 1 end
            depart = cycleAncien + (vitAncien or 1) * dtB / d < F.TOUR_ATTENDU
        end
    end

    if depart then
        local w = t._arkBt and (1 - Lisse((now - t._arkBt) / F.BASE_FONDU)) or 0
        -- l'emplacement porte deja le geste d'un AUTRE systeme (lancer de la
        -- peche, tir d'une arme du jeu de base) : on ne l'ecrase pas
        local occ = ply:GetLayerSequence(slot)
        local autre = not t._arkBt and occ and occ > 0 and (ply:GetLayerWeight(slot) or 0) > 0.01
        if w < 0.5 and not autre then
            local d = ply:SequenceDuration(ancien) or 1
            if not d or d <= 0 then d = 1 end
            -- l'ancienne reprend UNE IMAGE plus loin que sa derniere pose
            -- (sinon elle marque un arret d'une image : pied qui accroche)
            local c0 = (cycleAncien or 0) + (vitAncien or 1) * dtB / d
            if c0 >= 1 then c0 = c0 % 1 end
            cycleAncien = c0
            ply:AddVCDSequenceToGestureSlot(slot, ancien, c0, false)
            if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(slot, vitAncien or 1) end
            ply:AnimSetGestureWeight(slot, 1)
            t._arkBt, t._arkBw = now, 1
            t._arkBo, t._arkBoc, t._arkBor = ancien, cycleAncien, vitAncien or 1
            t._arkBod = d
            return
        end
    end

    local t0 = t._arkBt
    if t0 then
        local x = (now - t0) / F.BASE_FONDU
        if x >= 1 then
            t._arkBt = nil
            if ply:GetLayerSequence(slot) == t._arkBo then
                ply:AnimSetGestureWeight(slot, 0)
                ply:AnimResetGestureSlot(slot)
            end
        else
            local occ = ply:GetLayerSequence(slot)
            local vide = occ == t._arkBo and (ply:GetLayerWeight(slot) or 0) < (t._arkBw or 0) * 0.5
            if occ ~= t._arkBo or vide then
                if not vide and occ and occ > 0 and (ply:GetLayerWeight(slot) or 0) > 0.001 then
                    t._arkBt = nil          -- une arme joue son geste ici : place
                    return
                end
                -- remis a zero par le jeu : on repose l'ancienne a sa phase
                local c = t._arkBoc + (now - t0) * t._arkBor / t._arkBod
                ply:AddVCDSequenceToGestureSlot(slot, t._arkBo, c % 1, false)
                if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(slot, t._arkBor) end
            end
            t._arkBw = 1 - Lisse(x)
            ply:AnimSetGestureWeight(slot, t._arkBw)
        end
    end
end

-- OU POSER CES REGLAGES. Pas dans PrePlayerDraw : mesure du 21/11, les os du
-- corps y sont deja calcules pour l'image (tete greffee en bonemerge, ombres),
-- couches et parametres poses la ne s'affichent pas. PreRender passe apres la
-- mise a jour d'animation du moteur (sequence et parametres de l'image) et
-- avant tout calcul d'os : c'est la seule fenetre ou l'on agit sur ce qui est
-- dessine. Liste des joueurs gardee en cache (rafraichie 2 fois par seconde) :
-- aucune table creee par image.
local FrameNumber = FrameNumber
hook.Remove("PrePlayerDraw", "ARK_Fondu_PoseDeplacement")   -- premiere version (rechargement a chaud)
local joueurs = {}
timer.Create("ARK_Fondu_Joueurs", 0.5, 0, function() joueurs = player.GetAll() end)

local function MajPose(ply, t, now, R)
    local mdl
    if R then mdl = (PLY_MF.GetModel or ENT_MF.GetModel)(ply) else mdl = ply:GetModel() end
    if t._arkPmMdl ~= mdl then
        t._arkPmMdl = mdl
        t._arkPmX = ply:LookupPoseParameter("move_x")
        t._arkPmY = ply:LookupPoseParameter("move_y")
        t._arkPx, t._arkPy = nil, nil
        if t._arkPmX and t._arkPmX >= 0 then
            t._arkPxMin, t._arkPxMax = ply:GetPoseParameterRange(t._arkPmX)
        end
        if t._arkPmY and t._arkPmY >= 0 then
            t._arkPyMin, t._arkPyMax = ply:GetPoseParameterRange(t._arkPmY)
        end
    end
    local ix, iy = t._arkPmX, t._arkPmY
    if not ix or ix < 0 or not iy or iy < 0 or not t._arkPxMin or not t._arkPyMin then return end

    -- pas de temps depuis la derniere mise a jour de CE joueur ; s'il etait
    -- dormant (hors PVS), on repart de la valeur du moteur
    local dt = t._arkPt and (now - t._arkPt) or -1
    t._arkPt = now

    -- valeur du moteur (normalisee 0..1 cote client) -> plage reelle
    local px, py
    if R then
        local G = PLY_MF.GetPoseParameter or ENT_MF.GetPoseParameter
        px = G(ply, "move_x")
        py = G(ply, "move_y")
    else
        px = ply:GetPoseParameter("move_x")
        py = ply:GetPoseParameter("move_y")
    end
    local rx = t._arkPxMin + px * (t._arkPxMax - t._arkPxMin)
    local ry = t._arkPyMin + py * (t._arkPyMax - t._arkPyMin)
    if not t._arkPx or dt <= 0 or dt > 0.25 then
        t._arkPx, t._arkPy, t._arkPvx, t._arkPvy = rx, ry, 0, 0
    else
        t._arkPx, t._arkPvx = Amortir(t._arkPx, rx, t._arkPvx or 0, F.POSE_LISSAGE, dt)
        t._arkPy, t._arkPvy = Amortir(t._arkPy, ry, t._arkPvy or 0, F.POSE_LISSAGE, dt)
    end
    if R then
        local S = PLY_MF.SetPoseParameter or ENT_MF.SetPoseParameter
        S(ply, "move_x", t._arkPx)
        S(ply, "move_y", t._arkPy)
    else
        ply:SetPoseParameter("move_x", t._arkPx)
        ply:SetPoseParameter("move_y", t._arkPy)
    end
end

-- 16/12 (FPS des villages, 3 joueurs a Kiri : 0,16 a 0,25 ms par image pour 22 a 25 joueurs proches, 5 a 9 affiches) :
-- un joueur hors du champ (cone large de 75 degres) ET a plus de 600 u n'est plus traite, une fois son fondu fini : arrete
-- au milieu, il garderait le poids de son ancienne animation. Au retour, rien a rattraper : au-dela de 0,25 s sans passage,
-- FonduBase et MajPose repartent deja de la valeur du moteur. Vue inconnue : tout le monde est traite.
-- Deja tente le 09/12 (au-dela de 3 000 u), retire le jour meme : gain trop faible. A mesurer avant de garder.
-- ark_fondu_horschamp 0 : comme avant (client, pas garde d'une session a l'autre).
local cvHors = CreateClientConVar("ark_fondu_horschamp", "1", false, false)
local PRES2, CONE = 600 * 600, 0.25
local vue = {image = -10}
-- la PREMIERE vue de l'image est celle du joueur : le zoom de la traque, dessine ensuite depuis le HUD, rappelle RenderScene
hook.Add("RenderScene", "ARK_Fondu_Vue", function(o, a)
    local n = FrameNumber()
    if vue.image == n then return end
    vue.image, vue.pos, vue.dir = n, Vector(o.x, o.y, o.z), a:Forward()
end)
local function HorsChamp(ply)
    local d = (PLY_MF.GetPos or ENT_MF.GetPos)(ply)     -- vecteur neuf : soustrait sur place
    d:Sub(vue.pos)
    local l2 = d:LengthSqr()
    return l2 > PRES2 and d:Dot(vue.dir) < CONE * math_sqrt(l2)
end

hook.Add("PreRender", "ARK_Fondu_Base", function()
    if not F.Actif() then return end
    local now = CurTime()
    local fn = FrameNumber()
    local rapide = Rapide()
    local trier = fn - vue.image <= 1 and cvHors:GetBool()
    local moi = LocalPlayer()
    local transition = F.Transition     -- freinage, demi-tour, receptions (autorun/client/cl_transitions_loco.lua)
    for i = 1, #joueurs do
        local ply = joueurs[i]
        if rapide and getmetatable(ply) == PLY_MF then
            if (PLY_MF.IsValid or ENT_MF.IsValid)(ply) and not (PLY_MF.IsDormant or ENT_MF.IsDormant)(ply)
                and (PLY_MF.Alive or ENT_MF.Alive)(ply) then
                local t = (PLY_MF.GetTable or ENT_MF.GetTable)(ply)
                if t._arkPf ~= fn and not (trier and not t._arkBt and not t._arkTr and ply ~= moi and HorsChamp(ply)) then
                    t._arkPf = fn
                    FonduBase(ply, t, now, true)
                    MajPose(ply, t, now, true)
                    if transition then transition(ply, t, now) end
                end
            end
        elseif IsValid(ply) and not ply:IsDormant() and ply:Alive() then
            local t = ply:GetTable()
            if t._arkPf ~= fn then
                t._arkPf = fn
                FonduBase(ply, t, now)
                MajPose(ply, t, now)
                if transition then transition(ply, t, now) end
            end
        end
    end
end)

-- ── CADENCE DES DEPLACEMENTS QUI N'ONT PAS DE VITESSE-SOL ────────────────────
--
--  POURQUOI. Marche et course hors combat (walk_all, run_all_01) et toute la
--  locomotion de garde (arkaia_naruto_juk_*_kaesar) n'ont AUCUNE vitesse-sol
--  dans les modeles (mesure du 21/11 : GetSequenceGroundSpeed = 0). Le jeu de
--  base calcule alors cadence = vitesse / 0, plafonnee a 2 : ces sequences
--  tournent a x2 QUELLE QUE SOIT la vitesse. A l'arret, le corps freine en
--  0,2 s mais les jambes et le buste continuent a x2 : piétinement et torsion
--  du buste juste avant la garde. (FLUIDITE.md §3.2 cite un filet
--  ARK_LocoDefaultSpeed : il n'existe plus dans le depot.)
--
--  CE QU'ON FAIT. Apres le calcul du jeu de base (on enveloppe
--  GAMEMODE:UpdateAnimation pour garder la bouche qui parle et la main a
--  l'oreille du chat), et seulement dans ce cas degenere (au sol, sequence
--  sans vitesse-sol, en mouvement) : cadence = 2 x (vitesse / vitesse de
--  marche), bornee a [0,5 ; 2], lissee. A pleine vitesse rien ne change (2) ;
--  en dessous l'animation ralentit avec le joueur.
F.CADENCE_MAX = 2
F.CADENCE_MIN = 0.5

-- 18/12 : la cadence lissee de chaque joueur vit ici (cles faibles) et plus dans sa table d'entite. Un joueur
-- immobile sans cadence a effacer sort tout de suite : meme resultat que le chemin complet, sans ses 5 appels.
local CAD = setmetatable({}, { __mode = "k" })

local function Cadence(ply, velocity, maxseqgroundspeed)
    local v = velocity:Length2D()
    if v < 1 and CAD[ply] == nil then return end
    if not F.Actif() then return end
    if maxseqgroundspeed and maxseqgroundspeed > 0 then return end
    if not ply:OnGround() or ply:WaterLevel() >= 2 or ply:InVehicle() then return end
    if v < 1 then CAD[ply] = nil return end
    -- on ne corrige que la cadence degeneree posee par le jeu de base
    local r = ply:GetPlaybackRate()
    if r < F.CADENCE_MAX - 0.001 and not CAD[ply] then return end
    local ref = ply:GetWalkSpeed()
    if not ref or ref <= 0 then return end
    local voulu = math.Clamp(F.CADENCE_MAX * v / ref, F.CADENCE_MIN, F.CADENCE_MAX)
    local cur = CAD[ply] or voulu
    cur = cur + (voulu - cur) * math_min(FrameTime() * 10, 1)
    CAD[ply] = cur
    ply:SetPlaybackRate(cur)
end

local function EnvelopperUpdateAnimation()
    local GM = GAMEMODE or GM
    if not GM or not GM.UpdateAnimation or GM._arkCadenceEnveloppe then return end
    local origine = GM.UpdateAnimation
    GM._arkCadenceEnveloppe = true
    GM.UpdateAnimation = function(self, ply, velocity, maxseqgroundspeed)
        local r = origine(self, ply, velocity, maxseqgroundspeed)
        Cadence(ply, velocity, maxseqgroundspeed)
        return r
    end
end
-- apres l'enveloppe de wOS (posee a Initialize) : la notre passe en dernier
hook.Add("InitPostEntity", "ARK_Fondu_Cadence", EnvelopperUpdateAnimation)
if GAMEMODE then timer.Simple(0, EnvelopperUpdateAnimation) end

hook.Add("EntityRemoved", "ARK_Fondu_Gestes", function(ent)
    if not actifs[ent] then return end
    actifs[ent] = nil
    for _, c in pairs(F.canaux) do c.etats[ent] = nil end
end)

