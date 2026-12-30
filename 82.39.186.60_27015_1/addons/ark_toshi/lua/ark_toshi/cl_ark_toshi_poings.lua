-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/cl_ark_toshi_poings.lua
-- ───────────────────────────────────────────────────────────────
-- Poings du nouveau combat, côté client (21/11/2026)
--
-- Toshi : « tous doivent avoir le même fonctionnement en PvP. Quand tu frappes, tu as un petit dash vers l'avant, tu
-- n'as pas de blocage ». En mode poings (genin de base, mains nues ; Ark_Toshi.PoingsNouveau), les gestes et les dégâts
-- restent ceux du serveur (sv_melee.lua : combo de classe, ou les six coups sans classe), avec le mouvement des autres
-- styles :
--  * PRÉDICTION : le M1 part de la commande du clic (crochet KeyPress, au même tick que le serveur). Le joueur local lance
--    à cet instant le geste que le serveur va jouer (même enchaînement, mêmes durées), son élan (Ark_Toshi.ElanPoings) et
--    la fenêtre du coup ; le message d'anims du serveur le confirme (cl_anim.lua : il n'est pas rejoué). Sans
--    confirmation dans l'aller-retour (+ C.PREDICTION.attente), le coup est tenu pour refusé : geste, élan et fenêtre
--    retirés, l'enchaînement revient où il était. C.PREDICTION.actif = 0 : on attend le serveur, comme avant.
--  * ROTATION : pendant le geste, le corps affiché suit la caméra à C.ROTATION_COUP °/s au plus (Ark_Toshi.LacetCorps),
--    comme la touche du serveur (sh_melee_class_combo.lua). Pour tous les joueurs : le joueur local depuis sa prédiction,
--    les autres dès l'arrivée de leur geste (sh_movement_anims.lua, Ark_Toshi.CoupPoingsVu). Inscrit au catalogue du
--    dessin des joueurs (cl_ark_dessin_joueur.lua) : appelé seulement pendant un coup.
--  * JUKEN PARFAIT (Hyuga, 22/11, Ark_Toshi.JukenNouveau) : le combo de huit coups du serveur (sv_melee.lua) est prédit
--    pareil. Le clic qui le lance joue son geste au clic, avec l'élan du coup 1 ; chaque clic qui retient le coup suivant
--    (entre deux coups, comme chez le serveur) lui donne son élan au même tick. Copie locale du combo (PREDJ) : un coup
--    dont l'heure passe sans clic coupe le combo, comme chez le serveur. Le rythme du geste (niveau du Juken) arrive à
--    l'activation du mode (sub_juken_parfait.lua, ARK_JukenParfait_Rythme) ; sans lui, on attend le serveur.
-- Aucune variable réseau ; un seul message de plus, au seul joueur, à l'activation du Juken parfait.
-- ───────────────────────────────────────────────────────────────

local C = Ark_Toshi.Config
local K = Ark_Toshi.Combat

-- classes qui ont leur combo (sv_melee.lua, ARK_Melee_Try*GroundM1) ; les autres : coups de base (ARK_MELEE_COMBOS / DEFAUT)
local CLASSES_COMBO = {combattant = true, medecin = true, eclaireur = true, defenseur = true, maitre_chakra = true}

-- Enchaînement vu du joueur local : miroir de sv_melee.lua (Ark_MeleeComboStep, Ark_MeleeNextAttack, retour au coup 1)
-- et de la couche commune (Ark_Toshi_PoingsProchain, C.DELAI_MIN).
local PREDP = {pas = 0, id = nil, prochain = 0, prochainMin = 0, retour = nil, finPas = nil}
local CHAMPS_PREDP = {"pas", "id", "prochain", "prochainMin", "retour", "finPas"}
local attente                       -- coup prédit pas encore confirmé

-- Enchaînement joué par le serveur pour ce joueur : la chaîne, combo de classe ou non, et une clé qui l'identifie
local function Chaine(ply)
    local nw = ply:GetNWString("Ark_PlayerClass", "")
    local cl = isstring(nw) and string.lower(nw) or ""
    local cc = CLASSES_COMBO[cl] and ARK_MELEE_CLASS_COMBO and ARK_MELEE_CLASS_COMBO[cl]
    if cc and #cc > 0 then return cc, true, cl end
    return (ARK_MELEE_COMBOS and ARK_MELEE_COMBOS[nw]) or ARK_MELEE_COMBO_DEFAUT, false, "base"
end

-- Durée du geste et séquence jouée : le calcul d'ARK_ANIM:Play (sv_anim.lua), sur le même modèle
local function Geste(ply, cle, rate)
    local A = ARK_ANIM
    local seq = (A and A.ResolveSequence and A:ResolveSequence(ply, cle)) or cle
    local id = ply:LookupSequence(seq)
    if (not id or id < 0) and A and A.LookupBest then
        local rid, res = A:LookupBest(ply, seq)
        if rid and rid >= 0 then id, seq = rid, res end
    end
    local d = 1
    if id and id >= 0 then
        d = ply:SequenceDuration(id)
        if not d or d <= 0 then d = 1 end
    end
    return d / rate, seq
end

-- Le coup n de la chaîne : clé d'anim, vitesse de lecture, durée du geste, fenêtre d'attaque (Ark_AttackEnd), délai
-- avant le coup suivant (Ark_MeleeNextAttack) — les règles de sv_melee.lua, aux poings du nouveau combat
local function Coup(ply, chaine, classe, n)
    local m = Ark_Toshi.VitesseCoups("poings")
    if classe then
        local cfg = chaine[n]
        local rate = math.Clamp(m, 0.65, 2.8)
        local brut, seq = Geste(ply, cfg.anim, rate)
        local duree = cfg.animCap and math.min(brut, cfg.animCap) or brut
        return cfg.anim, rate, duree, brut, seq, duree, cfg.nextAt and cfg.nextAt / rate or duree
    end
    local cle = chaine[n]
    local duree, seq = Geste(ply, cle, m)
    local delai = 0.6 / m
    return cle, m, duree, duree, seq, math.min(duree * 0.9, delai * 0.95), delai
end

-- Ce que le client voit des refus du serveur (sv_melee.lua avant le coup, Ark_Toshi.PvP.AvantCoupPoings) ; le reste
-- attend la réponse. Les techniques qui prennent le clic (Susanoo, Juken parfait, bras de Kakuzu) : le serveur décide.
-- juken : le clic est celui du Juken parfait prédit (plus bas) : son mode ne bloque pas
local function Bloque(ply, juken)
    if Ark_Toshi.Etourdi(ply) or Ark_Toshi.Projete(ply) then return true end
    if ply:GetNWBool("IsMudrasActive", false) or ply:GetNWBool("IsChargingChakra", false) then return true end
    if ply:GetNWBool("IsNarutoRunning", false) or (ply.Ark_CorpsInerte or 0) > CurTime() then return true end
    if ply:GetNWBool("SusanooActive", false) or ply:GetNWBool("SusanooCompletActive", false)
        or ply:GetNWBool("SusanooParfaitActive", false) or ply:GetNWBool("SusanooCompletShisuiActive", false)
        or (not juken and ply:GetNWBool("Ark_JukenParfaitActive", false)) or ply:GetNWBool("Ark_KakuzuBrasActive", false) then return true end
    if ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Nuibari_Stunned", false)
        or ply:GetNWBool("Ark_BlockActions", false) or ply:GetNWBool("ArkEA_Frozen", false)
        or ply:GetNWBool("Ark_Komyoton2_ActionLock", false) or ply:GetNWBool("Hyuga_Hakke64Active", false)
        or ply:GetNWBool("Hyuga_Hakke128Active", false) or ply:GetNWBool("Hozuki_Liquefaction_Active", false)
        or ply:GetNWBool("Ark_IsChinoikeGolem", false) or ply:GetNW2Bool("ArkInv_On", false) then return true end
    local vol = ARK_KOMYO_VOL and ARK_KOMYO_VOL[ply]
    return vol ~= nil and vol.genre == 2
end

-- ── Juken parfait (Hyuga) du nouveau combat (22/11) ──────────────────────────────────────────────────────────────────
-- Copie locale du combo du serveur (sv_melee.lua, ARK_Melee_RunJukenParfaitCombo ; constantes ARK_MELEE_JUKEN) : départ
-- (t0, heure de commande du clic), rythme (inv), fin du geste, prochain coup à retenir (seg), clic retenu (tampon), et
-- l'heure avant laquelle un nouveau combo est refusé (prochain).
local PREDJ = {t0 = nil, inv = 1, fin = 0, seg = 2, tampon = false, prochain = 0, locale = nil}

local function HeureCoupJuken(i) return PREDJ.t0 + ARK_MELEE_JUKEN.coups[i] * PREDJ.inv end

-- Fin du combo local : `prochain` = heure du combo suivant ; coupé (pas de clic avant un coup, coup interrompu) : geste
-- principal et fenêtre du coup retirés, comme le serveur les retire.
local function FinJuken(ply, prochain, coupe)
    PREDJ.t0 = nil
    PREDJ.prochain = prochain
    if not coupe then return end
    if ply.Ark_AttaqueLocale ~= nil and ply.Ark_AttaqueLocale == PREDJ.locale then ply.Ark_AttaqueLocale = nil end
    local cp = ply.Ark_Toshi_CoupPoings
    if cp and cp.juken then ply.Ark_Toshi_CoupPoings = nil end
end

-- Le combo local jusqu'à l'heure t, comme les minuteries du serveur : un coup dont l'heure est passée part s'il a été
-- retenu, sinon le combo est coupé ; la fin du geste le clôt.
local function AvancerJuken(ply, t)
    if not PREDJ.t0 then return end
    local J = ARK_MELEE_JUKEN
    local n = #J.coups
    while PREDJ.seg <= n and t >= HeureCoupJuken(PREDJ.seg) do
        if not PREDJ.tampon then
            FinJuken(ply, HeureCoupJuken(PREDJ.seg) + J.repriseCoupe, true)
            return
        end
        PREDJ.tampon = false
        PREDJ.seg = PREDJ.seg + 1
    end
    if t >= PREDJ.fin then FinJuken(ply, PREDJ.fin + J.repriseFin, false) end
end

local JukenHyuga = Ark_Toshi.JukenActif

-- 24/11 : taijutsu expert : son brise-garde joue (le serveur a coupé le combo et le retient jusqu'à sa fin,
-- ARK_Melee_JukenParfait_Couper) : le joueur local ne prédit pas de coup pendant ce geste
local function BriseEnCours(ply)
    local st = ply.Ark_Toshi_Anim
    if not st or st.posture or not Ark_Toshi.JukenExpert(ply) then return false end
    local SM = K.StyleMains(ply)
    local B = (SM and SM.brise and SM.brise.seq) and SM.brise or K.CFG.BRISE_GARDE
    return st.seq == B.seq
end

-- Clic gauche (première prédiction), Juken parfait du nouveau combat. Rend la séquence du geste prédit, ou nil.
local function PredireJuken(ply, P, t)
    local J = ARK_MELEE_JUKEN
    if not J then return end
    local sansElan = (tonumber(P.elan) or 0) < 1
    AvancerJuken(ply, t)
    if BriseEnCours(ply) then return end
    if PREDJ.t0 then
        -- combo en cours : le clic retient le coup suivant (entre le coup d'avant et lui), une fois par coup, et lui donne
        -- son élan ; sa fenêtre (corps qui suit la caméra) va jusqu'au coup d'après
        local n = #J.coups
        if PREDJ.seg > n or PREDJ.tampon or t <= HeureCoupJuken(PREDJ.seg - 1) then return end
        PREDJ.tampon = true
        Ark_Toshi.DebutCoupJuken(ply, PREDJ.seg < n and HeureCoupJuken(PREDJ.seg + 1) or PREDJ.fin, t, sansElan)
        return
    end
    -- nouveau combo
    if attente or t < PREDJ.prochain then return end
    if ply:GetNWBool("Ark_JukenParfait_InCombo", false) then return end    -- combo du serveur non suivi ici : il décide
    local pb = tonumber(ply.Ark_JukenParfait_Rythme)
    if not pb then return end
    pb = math.Clamp(pb, 0.65, 2.8)
    local brut, seq = Geste(ply, J.geste, pb)
    local n = #J.coups
    local avant = {}
    for _, k in ipairs(CHAMPS_PREDP) do avant[k] = PREDP[k] end
    local prochainJ = PREDJ.prochain
    PREDJ.t0, PREDJ.inv, PREDJ.seg, PREDJ.tampon = t, 1 / pb, 2, false
    PREDJ.fin = t + math.max(brut + J.marge, J.coups[n] * PREDJ.inv + J.queue)
    local st = ARK_ANIM and ARK_ANIM.JouerLocal and ARK_ANIM.JouerLocal(ply, seq, false, pb, 0, brut)
    local locale = {anim = J.geste, fin = PREDJ.fin, t0 = t}
    ply.Ark_AttaqueLocale = locale
    PREDJ.locale = locale
    local elan = Ark_Toshi.DebutCoupJuken(ply, n >= 2 and HeureCoupJuken(2) or PREDJ.fin, t, sansElan)
    local ping = (ply.Ping and ply:Ping() or 0) / 1000
    attente = {seq = seq, t = t, limite = t + 2 * ping + (tonumber(P.attente) or 0.15), avant = avant, st = st,
               locale = locale, coup = ply.Ark_Toshi_CoupPoings, elan = elan, juken = true, prochainJ = prochainJ}
    return seq
end

-- Appelée à la commande du clic gauche (première prédiction). Rend la séquence du geste prédit, ou nil.
function Ark_Toshi.PredireCoupPoings(ply)
    local P = C.PREDICTION
    if not P or (tonumber(P.actif) or 0) < 1 then return end
    if not IsValid(ply) or ply ~= LocalPlayer() or not ply:Alive() then return end
    -- Juken parfait du nouveau combat : son combo (PredireJuken). Un coup retenu n'attend pas la réponse du départ.
    local juken = JukenHyuga(ply) and Ark_Toshi.JukenNouveau(ply)
    if attente and not juken then return end                        -- un coup prédit attend encore sa réponse
    if not Ark_Toshi.PoingsNouveau(ply) then return end
    if not ply:GetNWBool("InCombatMode", false) or ply:GetNWBool("InKenjutsu", false) then return end
    if K.Garde(ply) then return end                                 -- garde tenue : le clic ouvre la parade
    if Bloque(ply, juken) then return end
    local t = CurTime()
    if Ark_Toshi.Endurance(ply, t) < C.ENDURANCE.cout then return end
    if juken then return PredireJuken(ply, P, t) end
    if t < PREDP.prochain or t < PREDP.prochainMin then return end
    local chaine, classe, id = Chaine(ply)
    if not chaine or #chaine == 0 then return end
    if not classe and ply:GetNWBool("Ark_IsHacheActive", false) then return end     -- Hache : coup sans geste
    local avant = {}
    for _, k in ipairs(CHAMPS_PREDP) do avant[k] = PREDP[k] end
    -- retour au coup 1 : fenêtre écoulée, autre enchaînement, ou fin du dernier geste de la classe
    if PREDP.id ~= id or (PREDP.retour and t >= PREDP.retour) or (PREDP.finPas and t >= PREDP.finPas) then PREDP.pas = 0 end
    local n = PREDP.pas + 1
    if n > #chaine then n = 1 end
    local cle, rate, duree, brut, seq, fenetre, delai = Coup(ply, chaine, classe, n)
    PREDP.pas, PREDP.id = n, id
    PREDP.prochain, PREDP.prochainMin = t + delai, t + C.DELAI_MIN
    local pause = math.Clamp(tonumber(C.PAUSE_COMBO and C.PAUSE_COMBO.poings) or 0, 0, 3)
    if n == #chaine and pause > 0 then PREDP.prochain = math.max(PREDP.prochain, t + duree + pause) end
    PREDP.retour = t + (C.FENETRE_APRES_COUP and duree or 0) + C.FENETRE_COMBO
    PREDP.finPas = (classe and n == #chaine) and (t + duree) or nil
    -- le geste (couche de geste, comme le message du serveur) et la séquence principale (Ark_AttackAnim / Ark_AttackEnd,
    -- lues par sh_movement_anims.lua)
    local st = ARK_ANIM and ARK_ANIM.JouerLocal and ARK_ANIM.JouerLocal(ply, seq, false, rate, 0, brut)
    local locale = {anim = cle, fin = t + fenetre, t0 = t}
    ply.Ark_AttaqueLocale = locale
    local coup = Ark_Toshi.DebutCoupPoings(ply, duree, t)
    -- élan du départ, au même tick et avec le même calcul que le serveur (Ark_Toshi.PvP.DebutCoupPoings)
    local elan
    if (tonumber(P.elan) or 0) >= 1 then
        local v, d = Ark_Toshi.ElanPoings(ply)
        if v then elan = Ark_Toshi.Elan(ply, v, d, nil, true) end
    end
    local ping = (ply.Ping and ply:Ping() or 0) / 1000
    attente = {seq = seq, t = t, limite = t + 2 * ping + (tonumber(P.attente) or 0.15), avant = avant, st = st,
               locale = locale, coup = coup, elan = elan}
    return seq
end

-- OBJETS DE COMBAT (mode « objet », Ark_Toshi.CoupObjet) : le coup au corps-à-corps de l'objet tenu (clic droit de la
-- bulle : SWEP:HandleAttack, ark_swep_base_kenjutsu.lua) part à la commande du clic chez le joueur local, comme celui des
-- poings : son geste (K.CFG.OBJETS, `geste`, vitesse 1 : celui que le serveur joue), sa fenêtre d'attaque (durée de la
-- séquence, comme Ark_AttackEnd chez le serveur), la fenêtre du coup (corps qui suit la caméra) et l'élan
-- (Ark_Toshi.ElanObjet, le calcul du serveur au même tick). Même attente, même confirmation (Ark_Toshi.ConfirmerCoupPoings,
-- message d'anims du serveur), même refus que les poings. Appelée par HandleAttack, première prédiction, après ses refus.
function Ark_Toshi.PredireCoupObjet(ply)
    local P = C.PREDICTION
    if not P or (tonumber(P.actif) or 0) < 1 then return end
    if not IsValid(ply) or ply ~= LocalPlayer() or not ply:Alive() then return end
    if attente then return end                                      -- un coup prédit attend encore sa réponse
    local O = Ark_Toshi.ObjetTenu(ply)
    if not (O and O.geste) or K.Garde(ply) or Bloque(ply) then return end
    local t = CurTime()
    local duree, seq = Geste(ply, O.geste, 1)
    local avant = {}
    for _, k in ipairs(CHAMPS_PREDP) do avant[k] = PREDP[k] end
    local st = ARK_ANIM and ARK_ANIM.JouerLocal and ARK_ANIM.JouerLocal(ply, seq, false, 1, 0, duree)
    local locale = {anim = O.geste, fin = t + duree, t0 = t}
    ply.Ark_AttaqueLocale = locale
    local coup = Ark_Toshi.DebutCoupPoings(ply, duree, t)
    local elan
    if (tonumber(P.elan) or 0) >= 1 then
        local v, d = Ark_Toshi.ElanObjet(ply)
        if v then elan = Ark_Toshi.Elan(ply, v, d, nil, true) end
    end
    local ping = (ply.Ping and ply:Ping() or 0) / 1000
    attente = {seq = seq, t = t, limite = t + 2 * ping + (tonumber(P.attente) or 0.15), avant = avant, st = st,
               locale = locale, coup = coup, elan = elan}
    return seq
end

-- Message d'anims du serveur pour le joueur local (cl_anim.lua) : true = c'est le coup prédit, il continue sans être
-- rejoué. Un coup des poings que le client n'a pas prédit (ou un autre que le prédit) : le serveur a raison,
-- l'enchaînement le suit et son geste est joué normalement (false).
function Ark_Toshi.ConfirmerCoupPoings(ply, seq)
    local a = attente
    if a and a.seq == seq then
        attente = nil
        return true
    end
    if not Ark_Toshi.PoingsNouveau(ply) then return false end
    local chaine, classe, id = Chaine(ply)
    if not chaine then return false end
    for n = 1, #chaine do
        local cle, _, duree, _, s, fenetre, delai = Coup(ply, chaine, classe, n)
        if s == seq then
            local t = CurTime()
            attente = nil
            if a and ply.Ark_AttaqueLocale == a.locale then ply.Ark_AttaqueLocale = nil end
            PREDP.pas, PREDP.id = n, id
            PREDP.prochain, PREDP.prochainMin = t + delai, t + C.DELAI_MIN
            PREDP.retour = t + (C.FENETRE_APRES_COUP and duree or 0) + C.FENETRE_COMBO
            PREDP.finPas = (classe and n == #chaine) and (t + duree) or nil
            Ark_Toshi.DebutCoupPoings(ply, fenetre, t)
            return false
        end
    end
    return false
end

-- Coup prédit sans confirmation : refusé par le serveur. Geste coupé (s'il est toujours le sien), fenêtre et élan
-- retirés, enchaînement rendu.
local function Refuse()
    local a = attente
    attente = nil
    for _, k in ipairs(CHAMPS_PREDP) do PREDP[k] = a.avant[k] end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if a.st and ARK_ANIM and ARK_ANIM.ArreterLocal then ARK_ANIM.ArreterLocal(ply, a.st) end
    if ply.Ark_AttaqueLocale == a.locale then ply.Ark_AttaqueLocale = nil end
    if ply.Ark_Toshi_CoupPoings == a.coup then ply.Ark_Toshi_CoupPoings = nil end
    if a.elan and ply.Ark_Toshi_Mv == a.elan then ply.Ark_Toshi_Mv = nil end
    -- combo du Juken refusé : la copie locale aussi
    if a.juken and PREDJ.locale == a.locale then
        PREDJ.t0 = nil
        PREDJ.prochain = a.prochainJ
    end
end
-- retours 22/11 : coup paré (le joueur local est étourdi ou projeté pendant son coup) : le coup s'arrête chez lui aussi.
-- Coup prédit encore sans réponse : refusé tout de suite (geste, élan prédit et enchaînement rendus) ; coup confirmé :
-- sa fenêtre d'attaque (séquence principale, qui passait devant la garde cassée) et la rotation du corps tombent. Le
-- recul de la parade arrive du serveur (ark_toshi_mv) et remplace l'élan. Ne coûte rien hors d'un coup.
local function Pare(ply)
    if not (ply.Ark_AttaqueLocale or ply.Ark_Toshi_CoupPoings or attente) then return end
    if not (K.ParadeComplete and K.ParadeComplete()) then return end
    if not (Ark_Toshi.Etourdi(ply) or Ark_Toshi.Projete(ply)) then return end
    if attente then Refuse() end
    ply.Ark_AttaqueLocale = nil
    ply.Ark_Toshi_CoupPoings = nil
end
-- Combo du Juken prédit : il avance avec l'horloge (coup sans clic : coupé) ; étourdi ou projeté (coup paré), mort ou
-- mode quitté, il s'arrête comme chez le serveur. Ne coûte rien hors d'un combo.
local function SuivreJuken(ply)
    local t = CurTime()
    if not ply:Alive() or not JukenHyuga(ply) or Ark_Toshi.Etourdi(ply) or Ark_Toshi.Projete(ply) or BriseEnCours(ply) then
        FinJuken(ply, t + ARK_MELEE_JUKEN.repriseCoupe, true)
        return
    end
    AvancerJuken(ply, t)
end
hook.Add("Think", "Ark_Toshi_PoingsPrediction", function()
    if attente and CurTime() > attente.limite then Refuse() end
    local ply = LocalPlayer()
    if IsValid(ply) then
        Pare(ply)
        if PREDJ.t0 then SuivreJuken(ply) end
    end
end)

-- Le clic gauche : commande prédite (le serveur traite la même, sv_melee.lua, crochet ARK_Melee_PoingsCommande)
hook.Add("KeyPress", "Ark_Toshi_PoingsPrediction", function(ply, touche)
    if touche ~= IN_ATTACK or not IsFirstTimePredicted() then return end
    if ply ~= LocalPlayer() then return end
    Ark_Toshi.PredireCoupPoings(ply)
end)

-- état lu par le banc d'essai (et par qui veut le diagnostiquer)
Ark_Toshi.EtatPredictionPoings = function() return PREDP, attente, PREDJ end

-- ── Le corps suit la caméra pendant le coup ─────────────────────────────────────────────────────────────────────────

-- Objet de combat du nouveau système dont le geste d'attaque en cours (Ark_AttackAnim) est celui de son coup au
-- corps-à-corps (K.CFG.OBJETS, `geste`) : les gestes de ses pouvoirs (onde de la flûte, ouragan...) ne tournent pas.
local function CoupObjetVu(ply)
    if not Ark_Toshi.ObjetsNouveau(ply) then return false end
    local O = Ark_Toshi.ObjetTenu(ply)
    if not (O and O.geste) then return false end
    local S = ARK_ANIM and ARK_ANIM.Sequences
    local seq = (S and S[O.geste]) or O.geste
    return ply:GetNWString("Ark_AttackAnim", "") == seq
end

-- Un autre joueur (ou le joueur local, coup non prédit) commence un geste d'attaque : fenêtre du coup aux poings du
-- nouveau combat. Appelée une fois par coup (sh_movement_anims.lua, changement de fenêtre d'attaque).
function Ark_Toshi.CoupPoingsVu(ply, fin)
    local t = CurTime()
    local cp = ply.Ark_Toshi_CoupPoings
    if cp and t < cp.fin and t - cp.t0 < 0.5 then return end        -- déjà posée (prédiction, ou message du coup)
    if not fin or fin <= t then return end
    -- objets de combat : seulement le geste de leur coup au corps-à-corps (pas celui d'un pouvoir)
    if not (Ark_Toshi.PoingsNouveau(ply) or CoupObjetVu(ply)) then return end
    Ark_Toshi.DebutCoupPoings(ply, fin - t, t)
end

local capSauve = setmetatable({}, {__mode = "k"})
local CAP = Angle(0, 0, 0)
hook.Add("PrePlayerDraw", "Ark_Toshi_PoingsCap", function(ply)
    local cp = ply.Ark_Toshi_CoupPoings
    if not cp then return end
    local t = CurTime()
    -- 21/11 : aussi le M1 à deux lames du Kenjutsu Expert dans le nouveau combat (cl_expert_pvp.lua, même fenêtre) ;
    -- et les objets de combat (M1 classique du gunbai et du Fuma, clic droit de la bulle)
    if t >= cp.fin or not (Ark_Toshi.PoingsNouveau(ply) or Ark_Toshi.KenExpertNouveau(ply) or Ark_Toshi.ObjetsNouveau(ply)) then
        ply.Ark_Toshi_CoupPoings = nil
        return
    end
    local y = Ark_Toshi.LacetPoings(ply, t)
    if not y then return end
    local s = capSauve[ply]
    if not s then s = Angle() capSauve[ply] = s end
    s:Set(ply:GetRenderAngles())
    CAP.y = y
    ply:SetRenderAngles(CAP)
    ply.Ark_Toshi_PoingsCapPose = true
end)
hook.Add("PostPlayerDraw", "Ark_Toshi_PoingsCapFin", function(ply)
    if not ply.Ark_Toshi_PoingsCapPose then return end
    ply.Ark_Toshi_PoingsCapPose = nil
    local s = capSauve[ply]
    if s then ply:SetRenderAngles(s) end
end)

