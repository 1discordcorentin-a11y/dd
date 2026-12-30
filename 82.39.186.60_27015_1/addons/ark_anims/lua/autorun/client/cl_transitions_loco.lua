-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_transitions_loco.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── TRANSITIONS DE DEPLACEMENT (client, visuel seulement) ────────────────────
--
--  POURQUOI. On passait de la course a l'attente, d'un sens a l'autre et de la chute au sol par un simple fondu entre
--  deux boucles : le corps glissait d'une pose a l'autre sans geste. Les clips existent dans nos modeles (pas,
--  freinage, demi-tour, reception, roulade) et rien ne les jouait.
--
--  CE QU'ON FAIT. Le deplacement reste decide ailleurs (sh_movement_anims.lua, styles) : ni la sequence principale, ni
--  la vitesse, ni les commandes, ni les coups ne changent. On observe la vitesse du joueur a l'affichage et on pose le
--  clip PAR-DESSUS, dans l'emplacement de geste JUMP, avec un poids qui monte puis redescend. Aucun systeme d'Arkaia n'y joue ; le jeu de
--  base y met sa petite secousse d'atterrissage (ACT_LAND, HandlePlayerLanding) : notre reception la remplace.
--   - arret de course      : un dernier pas de marche a pleine ampleur (essai 1 : un freinage accroupi a la place) ;
--   - arret de marche      : rien, le simple fondu est plus propre ;
--   - demi-tour en course  : la vue tourne de plus de 120 degres ET l'elan d'avant est casse. Regarder derriere soi en
--     continuant dans le meme sens ne declenche rien ;
--   - chute moyenne        : reception accroupie ; grande chute en pleine course : roulade.
--
--  CE QUI L'INTERDIT OU LA COUPE. Combat, kenjutsu, coup, technique, emote, accroupi, eau, monture, vehicule, saut, KO,
--  port d'un blesse, et toute sequence principale qui n'est pas la marche, la course, l'attente ou le saut du jeu (ou un
--  style choisi par le joueur). La coupure est un fondu de 0,08 s ; repartir pendant un arret le coupe aussi (0,18 s).
--  Un geste deja plein, ou une technique qui affiche un second corps, eteint le clip dans l'image meme.
--
--  COUT. Appele par la boucle d'ARK_Fondu_Base (cl_fondu.lua), qui trie deja les joueurs hors champ. Joueur immobile :
--  une lecture de vitesse et deux comparaisons. Les interdits ne sont lus que quand un clip va partir ou joue.
--
--  Comparaison : `ark_transitions 0`, `1` ou `2` (client, pas gardee d'une session a l'autre).

ARK_FONDU = ARK_FONDU or {}
local F = ARK_FONDU

local cvActif = CreateClientConVar("ark_transitions", "2", false, false,
    "2 = arret par un pas de marche, demi-tour et receptions animes (1 = arret par un freinage ; 0 = simple fondu, comme avant)")

local PLY, ENT = FindMetaTable("Player"), FindMetaTable("Entity")
local EMPLACEMENT = GESTURE_SLOT_JUMP
local math_abs = math.abs
local math_sqrt, math_atan2, math_deg, math_log = math.sqrt, math.atan2, math.deg, math.log

-- Temps en secondes DU CLIP : de = premiere image jouee, monte = duree de la montee, tient = debut de la descente,
-- fin = poids nul, force = poids le plus haut (1 par defaut ; le freinage entier s'accroupit trop pour un simple arret). `fin` reste avant la derniere image du clip, qui revient a la premiere.
local CLIPS = {
    frein     = { seq = "arkaia_base_run_end",         de = 0.05, monte = 0.16, tient = 0.30, fin = 0.64, force = 0.60 },
    -- essai 2 : pas de freinage, un vrai pas de marche. walk_all le ferait deja, mais son ampleur suit la vitesse et il
    -- s'ecrase pendant l'arret ; ce clip-ci est une marche avant a pleine ampleur ; phase : demi-cycle d'ecart avec le pied de la course.
    pas       = { seq = "arkaia_base_walk_type01_loop", de = 0.00, monte = 0.12, tient = 0.24, fin = 0.50, force = 0.85, phase = 0.5, allure = 1.25 },
    gauche    = { seq = "arkaia_base_run_turnleft180", de = 0.06, monte = 0.08, tient = 0.48, fin = 0.70 },
    -- « turight » : c'est bien le nom de la sequence dans le modele
    droite    = { seq = "arkaia_base_run_turight180",  de = 0.06, monte = 0.08, tient = 0.48, fin = 0.70 },
    reception = { seq = "arkaia_base_land",            de = 0.04, monte = 0.06, tient = 0.28, fin = 0.48 },
    roulade   = { seq = "arkaia_base_heightland",      de = 0.04, monte = 0.06, tient = 0.52, fin = 0.74 },
}
F.TRANS_CLIPS = CLIPS

-- Seuils (u/s, degres, s). Deplacement normal 200 a 300 u/s selon le grade, touche marcher 100, sprint 400 et plus.
local COURSE       = 170    -- au-dessus : il court
local MARCHE       = 70     -- au-dessus : il marche
local ARRETE       = 40     -- en dessous : arrete
local ARRET_MEMOIRE = 0.35  -- il courait il y a moins de ce temps
-- Touches lachees : la vitesse fond au seul frottement du sol, v' = -8 v (sv_friction). Changer de sens la fait chuter
-- plus de deux fois plus vite, un mur d'un coup : la pente relative dit donc l'arret voulu des son debut.
local PENTE_PAS    = 0.045  -- ecart entre deux releves de vitesse
local PENTE_MIN    = 4
local PENTE_MAX    = 13
local FREINE       = 0.85   -- part de la vitesse de course sous laquelle le freinage part
local RELEVE       = 0.12   -- pas entre deux releves du cap et de la vue
local RELEVE_MAX   = 0.60   -- un releve plus vieux ne compte plus
local TOUR_VUE     = 120
local TOUR_ELAN    = 0.35   -- part de l'ancien elan sous laquelle le demi-tour est engage
local CHUTE_MOY    = 480    -- vitesse verticale au sol : environ 190 u de chute (un saut simple n'y arrive pas)
local CHUTE_GRANDE = 750    -- environ 470 u
local COUPE        = 0.08   -- une action coupe le clip
local COUPE_MARCHE = 0.18   -- il repart ou continue de courir : rien ne presse
local TROU         = 0.30   -- pas vu depuis ce temps : on repart de rien

-- ── sequences principales permises, par modele ────────────────────────────
local BASES = {
    run_all_01 = true, run_all_02 = true, walk_all = true, idle_all_01 = true, idle_all_02 = true,
    arkaia_idle_pose_custom = true, arkaia_naruto_run = true, arkaia_07_jump = true,
    arkaia_base_doublejump = true, arkaia_base_fall_vertical_loop = true, arkaia_m_fall_vertical_loop = true,
}
local permises = {}       -- [modele][nombre de sequences][id] = bool (nombre : un modele de substitution n'empoisonne rien)
local function BasePermise(ply, t)
    local seq = ply:GetSequence()
    if t._arkStyleSeq == seq then return true end
    local m, n = ply:GetModel() or "", ply:GetSequenceCount() or 0
    local pm = permises[m]
    if not pm then pm = {} permises[m] = pm end
    local p = pm[n]
    if not p then p = {} pm[n] = p end
    local r = p[seq]
    if r == nil then
        r = BASES[string.lower(ply:GetSequenceName(seq) or "")] == true
        p[seq] = r
    end
    return r
end

-- Plusieurs moteurs (natures, Minato, Saiken, Trame, Kuchiyose, ermite, ark_combo, wOS) posent leur geste directement dans
-- un emplacement, sans passer par les canaux d'ARK_FONDU : on regarde les emplacements eux-memes.
local AUTRES = { GESTURE_SLOT_GRENADE, GESTURE_SLOT_SWIM, GESTURE_SLOT_FLINCH, GESTURE_SLOT_VCD, GESTURE_SLOT_CUSTOM }
local function GesteAilleurs(ply, t, mini)
    for i = 1, #AUTRES do
        if (ply:GetLayerWeight(AUTRES[i]) or 0) > mini and (ply:GetLayerSequence(AUTRES[i]) or 0) > 0 then return true end
    end
    -- emplacement du fondu de base : notre propre ancienne sequence n'est pas un geste
    local s = ply:GetLayerSequence(GESTURE_SLOT_ATTACK_AND_RELOAD) or 0
    return s > 0 and (ply:GetLayerWeight(GESTURE_SLOT_ATTACK_AND_RELOAD) or 0) > mini
        and not (t._arkBt and s == t._arkBo)
end

-- D'autres techniques cachent le joueur et animent un second corps a sa place (E.CorpsVisible de chaque moteur)
local MOTEURS = { "ARK_MINATO", "ARK_KUCHI", "ARK_ERMITE", "ARK_SAIKEN", "ARK_MATATABI", "ARK_DOTON", "ARK_SUITON",
    "ARK_RAITON", "ARK_MUDRAS_NV2", "ARK_BUKIJUTSU" }
local function AutreCorps(ply, t)
    local aa = t.ArkAA_Proxy
    if aa and aa.map then return true end
    for i = 1, #MOTEURS do
        local E = _G[MOTEURS[i]]
        local f = E and E.CorpsVisible
        if f and f(ply) then return true end
    end
    return false
end

--- Rien d'autre que le deplacement libre n'occupe ce corps
local function Libre(ply, t, now)
    if F.actifs and F.actifs[ply] then return false end                       -- technique ou emote (canaux de gestes)
    if t.ArkCombo or t.tATTACK_DATA or t.Ark_AttaqueLocale or t.ChakraCharging or t.Ark_PredictCharging then return false end
    if ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() >= 1 or ply:InVehicle() or ply:Crouching() then return false end
    if ply:GetNWBool("InCombatMode", false) or ply:GetNWBool("InKenjutsu", false) then return false end
    if ply:GetNWFloat("Ark_AttackEnd", 0) > now or ply:GetNWBool("IsChargingChakra", false) then return false end
    if ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("Ark_Carried", false) then return false end
    if IsValid(ply:GetNWEntity("pCarriedPlayer")) then return false end       -- porte un blesse
    return BasePermise(ply, t) and not GesteAilleurs(ply, t, 0.01) and not AutreCorps(ply, t)
end
F.TransLibre = Libre

-- ── lecture ───────────────────────────────────────────────────────────────
local function Eteindre(ply, t)
    if ply:GetLayerSequence(EMPLACEMENT) == t._arkTrSeq then
        ply:AnimSetGestureWeight(EMPLACEMENT, 0)
        ply:AnimResetGestureSlot(EMPLACEMENT)
    end
    t._arkTr = nil
end

local function Lancer(ply, t, now, nom)
    local c = CLIPS[nom]
    local seq = ARK_ANIM_SeqID and ARK_ANIM_SeqID(ply, c.seq) or ply:LookupSequence(c.seq) or -1
    if seq < 0 or not Libre(ply, t, now) then return end
    local d = ply:SequenceDuration(seq) or 0
    if d < c.fin then return end                       -- pas le clip attendu : on ne joue rien
    t._arkTrCy = c.phase and ply:GetCycle() + c.phase or 0
    ply:AddVCDSequenceToGestureSlot(EMPLACEMENT, seq, (c.de / d + t._arkTrCy) % 1, false)
    if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(EMPLACEMENT, c.allure or 1) end
    ply:AnimSetGestureWeight(EMPLACEMENT, 0)
    t._arkTr, t._arkTrNom, t._arkTrSeq, t._arkTrT, t._arkTrD, t._arkTrCoupe = c, nom, seq, now, d, nil
end

--- poids du clip a l'instant tc (s du clip)
local function PoidsClip(c, tc)
    local L = F.Lisse
    return (c.force or 1) * L((tc - c.de) / c.monte) * (1 - L((tc - c.tient) / (c.fin - c.tient)))
end
F.TransPoids = PoidsClip

local function Suivre(ply, t, now, v, auSol)
    local c, nom = t._arkTr, t._arkTrNom
    local age = now - t._arkTrT
    local tc = c.de + age
    if tc >= c.fin then return Eteindre(ply, t) end
    if ply:GetLayerSequence(EMPLACEMENT) ~= t._arkTrSeq then
        if age > 0.15 then return Eteindre(ply, t) end
        -- la secousse d'atterrissage du jeu de base est passee juste apres nous : on repose notre clip a sa phase
        ply:AddVCDSequenceToGestureSlot(EMPLACEMENT, t._arkTrSeq, (tc * (c.allure or 1) / t._arkTrD + t._arkTrCy) % 1, false)
        if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(EMPLACEMENT, c.allure or 1) end
    end
    -- un geste deja plein, ou un autre corps : on s'efface dans l'image meme, sans fondu qui le couvrirait
    if GesteAilleurs(ply, t, 0.5) or AutreCorps(ply, t) then return Eteindre(ply, t) end
    if not t._arkTrCoupe then
        local coupe = not auSol or not Libre(ply, t, now)
        if not coupe then
            local reprend
            if nom == "frein" or nom == "pas" then reprend = v > MARCHE and (t._arkTrPente or 0) < PENTE_MIN   -- il repart, ou il marche
            elseif nom == "reception" then reprend = v > MARCHE and age > 0.12
            elseif nom == "roulade" then reprend = v < ARRETE and age > 0.20           -- il s'est arrete net : pas de roulade sur place
            elseif nom == "gauche" or nom == "droite" then coupe = v < ARRETE and age > 0.25 end
        end
        if coupe or reprend then t._arkTrCoupe, t._arkTrCoupeD = now, coupe and COUPE or COUPE_MARCHE end
    end
    local w = PoidsClip(c, tc)
    if t._arkTrCoupe then
        if t._arkTrCoupeD ~= COUPE and (not auSol or not Libre(ply, t, now)) then t._arkTrCoupe, t._arkTrCoupeD = now, COUPE end
        local x = (now - t._arkTrCoupe) / t._arkTrCoupeD
        if x >= 1 then return Eteindre(ply, t) end
        w = w * (1 - x)
    end
    ply:AnimSetGestureWeight(EMPLACEMENT, w)
end

local function Oublier(t)
    t._arkTrA, t._arkTrB, t._arkTrCo, t._arkTrPt, t._arkTrPente, t._arkTrVz = nil, nil, nil, nil, nil, nil
end

local function Ecart(a, b)
    local d = (a - b) % 360
    if d > 180 then d = d - 360 end
    return d
end

--- Un passage par joueur et par image, appele par ARK_Fondu_Base
function F.Transition(ply, t, now)
    if not cvActif:GetBool() then
        if t._arkTr then Eteindre(ply, t) end
        return
    end
    local vu = t._arkTrVu
    t._arkTrVu = now
    if vu and now - vu > TROU then
        if t._arkTr then Eteindre(ply, t) end
        Oublier(t)
    end

    local vel = (PLY.GetVelocity or ENT.GetVelocity)(ply)
    local vx, vy, vz = vel.x, vel.y, vel.z
    local v = math_sqrt(vx * vx + vy * vy)
    local auSol = (PLY.OnGround or ENT.OnGround)(ply)

    -- pente relative de la vitesse, relevee toutes les 45 ms
    local pt = t._arkTrPt
    if not pt or now - pt >= PENTE_PAS then
        local pv = t._arkTrPv
        t._arkTrPente0 = t._arkTrPente                     -- deux releves de suite : un seul peut chevaucher deux gestes
        t._arkTrPente = pt and v > 1 and pv > 1 and math_log(pv / v) / (now - pt) or 0
        t._arkTrPt, t._arkTrPv = now, v
    end

    if t._arkTr then Suivre(ply, t, now, v, auSol) end

    -- en l'air : on retient la plus forte vitesse de chute, le reste attend le sol
    if not auSol then
        if vz < (t._arkTrVz or 0) then t._arkTrVz = vz end
        t._arkTrVh = v
        t._arkTrA, t._arkTrB, t._arkTrCo, t._arkTrPt = nil, nil, nil, nil
        return
    end
    local chute = t._arkTrVz
    if chute then
        t._arkTrVz = nil
        -- l'elan se lit en l'air : une grosse chute casse la vitesse a l'image du contact, puis elle revient
        if chute <= -CHUTE_MOY then
            Lancer(ply, t, now, (chute <= -CHUTE_GRANDE and (t._arkTrVh or 0) > COURSE) and "roulade" or "reception")
            return
        end
    end

    -- arret de course vers l'avant (B : dernier releve de course vers l'avant), des que les touches sont lachees
    local co, B = t._arkTrCo, t._arkTrB
    if co and B and not t._arkTr and now - co < ARRET_MEMOIRE and co - B < RELEVE * 2 and v < t._arkTrBv * FREINE then
        local pe, pe0 = t._arkTrPente or 0, t._arkTrPente0 or 0
        if pe > PENTE_MIN and pe < PENTE_MAX and pe0 > PENTE_MIN and pe0 < PENTE_MAX
            and math_abs(Ecart((PLY.EyeAngles or ENT.EyeAngles)(ply).y, t._arkTrBy)) < 25 and vx * t._arkTrBx + vy * t._arkTrBz > v * 0.7 then
            Oublier(t)
            Lancer(ply, t, now, cvActif:GetInt() == 2 and "pas" or "frein")
            return
        end
    end
    if v < ARRETE then
        if co and now - co >= ARRET_MEMOIRE then Oublier(t) end
        return
    end

    -- demi-tour : compare a un releve d'il y a 0,12 a 0,60 s, pris en pleine course
    local yaw
    local A = t._arkTrA
    if A and now - A > RELEVE_MAX then t._arkTrA, t._arkTrB, A = nil, nil, nil end
    if A and not t._arkTr then
        yaw = (PLY.EyeAngles or ENT.EyeAngles)(ply).y
        local tour = Ecart(yaw, t._arkTrAy)
        if math_abs(tour) > TOUR_VUE
            and vx * t._arkTrAx + vy * t._arkTrAz < TOUR_ELAN * t._arkTrAv then      -- elan d'avant casse
            Oublier(t)
            Lancer(ply, t, now, tour > 0 and "gauche" or "droite")
            return
        end
    end

    if v > COURSE then
        t._arkTrCo = now
        if not B or now - B >= RELEVE then
            yaw = yaw or (PLY.EyeAngles or ENT.EyeAngles)(ply).y
            -- on ne releve que la course vers l'avant : a reculons, le demi-tour n'a pas de sens
            if math_abs(Ecart(math_deg(math_atan2(vy, vx)), yaw)) < 60 then
                t._arkTrA, t._arkTrAx, t._arkTrAz, t._arkTrAv, t._arkTrAy = B, t._arkTrBx, t._arkTrBz, t._arkTrBv, t._arkTrBy
                t._arkTrB, t._arkTrBx, t._arkTrBz, t._arkTrBv, t._arkTrBy = now, vx / v, vy / v, v, yaw
                if not B then t._arkTrA, t._arkTrAx, t._arkTrAz, t._arkTrAv, t._arkTrAy = now, vx / v, vy / v, v, yaw end
            end
        end
    end
end

