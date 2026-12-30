-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/dagues/sh_dagues.lua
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

-- LES DAGUES MAUDITES (arme unique, commande boutique c5976ec2, 29/11/2026), PARTAGE. Deux dagues noires aux tranchants
-- violets, reliees par une chaine noire imprégnée d'energie maudite ; leurs symboles graves s'allument au combat.
--   M1 (Danse des chaines) : 1 tournoiement de la 1re dague, 2 la 2e en sens oppose, 3 rotation des chaines puis
--      projection des deux dagues, 4 rappel brutal des deux dagues (attire un peu ce qu'il traverse) ;
--   Capture maudite : la dague droite tournoie a cote du porteur (clic garde : il vise, fige, jusqu'au relacher) puis
--      part ; au toucher la chaine se tend, l'energie maudite enveloppe la cible et l'attire, elle arrive etourdie, ses
--      deplacements coupes. Esquivee, la dague reste plantee : clic droit ou E pour la rappeler ;
--   Execution spectrale : concentration, disparition dans la fumee, reapparition dans le dos de la cible, trois coups de
--      dague, coup de pied final ; le lanceur ne bouge pas pendant ~2 s ; echoue si la cible est perdue de vue ou si le
--      lanceur est interrompu ;
--   Malediction des deux lames (passif) : degainees, les dagues boivent le chakra de leur porteur ; plus le combat dure,
--      plus leurs symboles brillent (et plus elles frappent fort, `malediction_bonus_degats` au panel).
-- Ce fichier : ce que le serveur et les clients lisent pareil (techniques, coups, possession, gestes, panel).
-- Modele : construit pour Arkaia (Labo_GMod/dagues_lab/modele/construire_dagues.py).
ARK_DAGUES = ARK_DAGUES or {}
local DG = ARK_DAGUES

DG.CLASSE = "ark_swep_dagues_maudites"
DG.OBJET = "dagues_maudites"
DG.NOM = "Les Dagues Maudites"
DG.PREFIXE = "dagues_"
DG.MODELE = "models/slayn/arkaia/arkaia_dagues_maudites/arkaia_dague_maudite.mdl"
DG.MODELE_PAIRE = "models/slayn/arkaia/arkaia_dagues_maudites/arkaia_dagues_maudites_paire.mdl"
DG.MAT = "slayn/arkaia/arkaia_dagues_maudites/"
DG.CAP = "dagues_capture_maudite"
DG.EXE = "dagues_execution_spectrale"

function DG.Num(t, k, d) return tonumber(t and t[k]) or d end
local Num = DG.Num
function DG.Cfg() return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetConfig and ARK_SWORD_CONFIG:GetConfig(DG.CLASSE) end

-- ── les deux techniques (un niveau : arme unique) ───────────────────────────────────────────────────────────────
-- Aucun rang n'etait donne par la commande : rang S, comme les techniques des autres armes uniques (Rita).
DAGUES_TREE = DAGUES_TREE or {}
DAGUES_TREE[DG.CAP] = {
    name = "Capture maudite",
    rank = "S",
    max_level = 1,
    niveau_unique = true,
    category = "Dagues Maudites",
    icon = "ark_arts_hd/dagues_capture_maudite",
    eq_category = "sword_" .. DG.CLASSE,
    consignes = "Garder le clic droit : la dague tournoie, vous visez (immobile) ; relacher pour lancer | Esquivee : clic droit ou E pour la rappeler",
    levels = {
        [1] = {
            description = "La dague droite tournoie a cote du porteur, au bout de sa chaine, et racle le sol en eclats "
                .. "violets ; tant que la technique reste appuyee il ne bouge plus et vise, puis la lance devant lui. Au "
                .. "toucher, la chaine se tend, l'energie maudite enveloppe la cible et l'attire vers soi : elle arrive "
                .. "etourdie, ses deplacements coupes. Esquivee, la dague reste plantee : il faut la rappeler (clic droit "
                .. "ou E) pour recommencer.",
            chakra_cost = 220, cooldown = 16, damage = 260,
            -- retour de Noroi (29/11) : la dague tourne tant que le clic reste appuye (au plus vise_max), le porteur
            -- fige ; et la cible ramenee est etourdie un instant
            tournoiement = 0.45, vise_max = 3, vitesse = 2600, portee = 1300, visee_cone = 8, suivi_cone = 4,
            etreinte = 0.35, vitesse_tirage = 1700, etourdi = 1, entrave = 1.2, saignement = 4,
            rappel_auto = 15, rappel_distance = 2200, rappel_duree = 0.35,
        },
    },
}
DAGUES_TREE[DG.EXE] = {
    name = "Execution spectrale",
    rank = "S",
    max_level = 1,
    niveau_unique = true,
    category = "Dagues Maudites",
    icon = "ark_arts_hd/dagues_execution_spectrale",
    eq_category = "sword_" .. DG.CLASSE,
    consignes = "Viser la cible : immobile ~2 s ; echoue si la cible est perdue de vue ou si vous etes interrompu",
    levels = {
        [1] = {
            description = "L'energie maudite se concentre en fumee violette et noire ; le porteur y disparait, reapparait "
                .. "dans le dos de la cible, la frappe trois fois de sa dague puis la projette d'un puissant coup de pied. "
                .. "Le porteur ne peut pas bouger pendant la technique ; elle echoue si la cible est perdue de vue ou si "
                .. "le mouvement est interrompu.",
            chakra_cost = 300, cooldown = 30, portee = 900, visee_cone = 18,
            concentration = 0.75, disparition = 0.2, frappe_premiere = 0.12, frappe_intervalle = 0.2,
            delai_pied = 0.28, fin = 0.3, distance_dos = 40,
            degats_frappe = 120, degats_pied = 220, recul = 700, recul_haut = 230, etourdi_pied = 0.6,
            echec_recharge = 0.5,
        },
    },
}

function DG.Tech(cle)
    local t = DAGUES_TREE[cle]
    return (t and t.levels and t.levels[1]) or {}
end

-- duree totale ou le lanceur de l'Execution est fige (concentration -> fin), lue pareil des deux cotes
function DG.DureeExecution()
    local T = DG.Tech(DG.EXE)
    return Num(T, "concentration", 0.75) + Num(T, "disparition", 0.2) + Num(T, "frappe_premiere", 0.12)
        + 2 * Num(T, "frappe_intervalle", 0.2) + Num(T, "delai_pied", 0.28) + Num(T, "fin", 0.3)
end

-- ── a qui sont ces techniques ? a qui porte les dagues comme arme ───────────────────────────────────────────────
function DG.Possede(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWString("ArkMainItem", "") == DG.OBJET then return true end
    if SERVER then
        local inv = ply.ark_char_id and ArkInventory and ArkInventory.Get and ArkInventory.Get(ply.ark_char_id)
        if inv and inv.main == DG.OBJET then return true end
        local kit = ply.ArkEq_Kit
        if kit and kit.arme == DG.OBJET then return true end
    end
    return false
end

-- l'arme des dagues tenue (sortie) par ce joueur, ou nil. Chez un client, l'entite existe une image ou deux avant que
-- sa table d'arme (variables reseau, methodes) y soit liee : on attend ses methodes (erreur vue au banc le 29/11).
function DG.Arme(ply)
    if not IsValid(ply) then return nil end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == DG.CLASSE and w.ExecutionEnCours ~= nil and w.GetCapDebut ~= nil then return w end
    return nil
end

-- un tour de la dague qui tournoie a cote du porteur (s) : le rendu, les sons et le geste de l'atelier (boucle de
-- 0,5 s) tournent ensemble
DG.TOUR = 0.5

-- la Capture en est-elle au tournoiement (la dague tourne a cote du porteur, pas encore lancee) ?
function DG.EnVisee(w, now)
    return w:CaptureEnCours() and w:GetCapAccroche() <= 0 and w:GetCapRate() <= 0 and (now or CurTime()) < w:GetCapLance()
end

-- ── Danse des chaines : quatre coups, en secondes a la cadence de base (attackDelay 0.5 au panel) ─────────────────
-- duree du geste des dagues, instant du contact, a partir de quand le coup suivant peut partir ; portee et demi-angle
-- de la zone touchee (depuis le torse, a plat) ; `reaction` = recul classique de la cible.
DG.COUPS = {
    { nom = "Tournoiement",         duree = 0.62, contact = 0.25, suite = 0.36, portee = 220, cone = 80, reaction = "right" },
    { nom = "Contre-tournoiement",  duree = 0.62, contact = 0.25, suite = 0.36, portee = 220, cone = 80, reaction = "left" },
    { nom = "Projection",           duree = 0.80, contact = 0.38, suite = 0.48, portee = 330, cone = 16, reaction = "front" },
    { nom = "Rappel brutal",        duree = 0.78, contact = 0.30, suite = 0.62, portee = 330, cone = 20, reaction = "heavy",
      finisseur = true, attire = 240 },
}
DG.RESET = 0.9

function DG.Cadence()
    local c = DG.Cfg()
    return math.Clamp((tonumber(c and c.attackDelay) or 0.5) / 0.5, 0.5, 2)
end

-- le coup qui part maintenant, apres le coup k lance a `debut` (0 = aucun)
function DG.Prochain(k, debut, now)
    local c = DG.COUPS[k]
    if not c or k >= #DG.COUPS then return 1 end
    if now > debut + c.duree * DG.Cadence() + DG.RESET then return 1 end
    return k + 1
end

-- ── Malediction des deux lames : le niveau (0..1) est sur le porteur, lu par le rendu et les degats ─────────────────
function DG.Malediction(ply)
    return IsValid(ply) and ply:GetNW2Float("ArkDague_Mal", 0) or 0
end

-- ── gestes du porteur (montages ARK_COMBO, couche du corps ; cl_movement_anims laisse passer « arkaia_dagues_ ») ──
-- Chaque geste donne une liste de sequences : la premiere presente sur le modele gagne (verifie au banc).
-- Gestes de la faucille a chaine (chainsickle) et des enchainements kunai, choisis sur planche au banc (29/11) :
-- balayage a droite, ouverture double, enroulement puis projection, attraction, coup de pied haut, estoc kunai.
DG.GESTES = {
    [1] = { seqs = { "arkaia_m_attack_chainsickle_rightslash" }, dur = 0.62, c0 = 0.0, c1 = 0.62 },
    [2] = { seqs = { "arkaia_m_attack_chainsickle_doubleslash" }, dur = 0.62, c0 = 0.05, c1 = 0.62 },
    [3] = { seqs = { "arkaia_m_attack_chainsickle_wrapexplosion" }, dur = 0.80, c0 = 0.0, c1 = 0.75 },
    [4] = { seqs = { "arkaia_m_attack_chainsickle_attract" }, dur = 0.78, c0 = 0.45, c1 = 0.85 },
    -- Capture maudite et Execution spectrale : animations NEUVES de l'atelier d'animations (anim_extension_ahl,
    -- article 6, 29/11/2026). `repli` = l'ancien geste, joue si le modele du joueur n'a pas encore la sequence neuve.
    -- Tournoiement A COTE du corps (retour de Noroi le 29/11 : « pas en l'air mais sur le cote », l'ancien geste faisait
    -- tourner la dague au-dessus de la tete) : bras droit baisse, la dague tourne en cercle vertical. BOUCLE de 0,5 s
    -- (un tour) tant que le clic reste garde ; le clip dure plus que vise_max, le lancer le remplace. Sans la sequence
    -- neuve sur le modele : aucun geste (la garde des dagues reste), jamais l'ancien tournoiement au-dessus de la tete.
    tournoie = { seqs = { "arkaia_atelier_dagues_tournoie_cote" }, dur = 12, c0 = 0.0, c1 = 1.0, boucle = 0.5,
        repli = false },
    -- `avance` (s) : le geste part avant l'instant serveur (CapLance, tirageDebut, 1re frappe, tPied) pour que son
    -- contact tombe dessus ; le repli garde l'ancien calage (joue a l'instant serveur) sauf s'il donne le sien
    -- lancer de cote (par en dessous, depuis la hanche) : lacher de la dague a 0,2 s du geste, joue au relacher du clic
    -- et la dague part 0,2 s apres ; repli = l'ancien lancer de l'atelier (meme lacher a 0,2 s)
    lancer = { seqs = { "arkaia_atelier_dagues_lancer_cote" }, dur = 0.6, c0 = 0.0, c1 = 1.0, avance = 0.2,
        repli = { seq = "arkaia_atelier_dagues_lancer", dur = 0.6, c0 = 0.0, c1 = 1.0, avance = 0.2 } },
    -- accroche : la chaine reste tendue (fin du lancer) pendant l'etreinte ; arrachement a 0,18 s du geste, joue a
    -- tirageDebut - 0,18
    rappel = { seqs = { "arkaia_atelier_dagues_rappel" }, dur = 0.55, c0 = 0.0, c1 = 1.0, avance = 0.18,
        repli = { seq = "arkaia_m_attack_chainsickle_attract", dur = 0.5, c0 = 0.5, c1 = 0.85 } },
    -- dague plantee rappelee : arrachement tout de suite
    rappel_direct = { seqs = { "arkaia_atelier_dagues_rappel" }, dur = 0.5, c0 = 0.1, c1 = 1.0,
        repli = { seq = "arkaia_m_attack_chainsickle_attract", dur = 0.5, c0 = 0.5, c1 = 0.85 } },
    -- concentration puis vrille dans la fumee : le corps est cache a la fin de la concentration (0,75 s) ; la
    -- sequence (0,95 s, disparition a 0,9) est jouee en 0,79 s pour que la vrille finisse avant
    concentre = { seqs = { "arkaia_atelier_dagues_fumee" }, dur = 0.79, c0 = 0.0, c1 = 1.0,
        repli = { seq = "arkaia_m_recoverychakra_loop", dur = 0.95, c0 = 0.0, c1 = 1.0 } },
    -- les trois coups d'un seul tenant : contacts a 0,12 / 0,32 / 0,52 s du geste = les frappes serveur
    -- (frappe_premiere 0,12 + 2 intervalles de 0,2) ; joue a 1re frappe - 0,12. Un geste relance toutes les 0,2 s
    -- restait sous le fondu du moteur.
    frappes = { seqs = { "arkaia_atelier_dagues_frappes" }, dur = 0.78, c0 = 0.0, c1 = 1.0, avance = 0.12 },
    frappe = { seqs = { "arkaia_m_attack_ssp_t_kunai_cmb_01" }, dur = 0.2, c0 = 0.15, c1 = 0.5 },
    -- impact a 0,2 s du geste : lance 0,2 s avant le coup de pied (sv_dagues)
    pied = { seqs = { "arkaia_atelier_dagues_pied" }, dur = 0.62, c0 = 0.0, c1 = 1.0, avance = 0.2,
        repli = { seq = "arkaia_m_attack_chainsickle_rightkick", dur = 0.4, c0 = 0.22, c1 = 0.65 } },
}
function DG.Geste(k) return "arkaia_dagues_" .. tostring(k) end
ARK_COMBOS = ARK_COMBOS or {}
-- `boucle` (s) : le clip rejoue la sequence toutes les `boucle` secondes (ARK_COMBO : playDuration + repeatCycle)
local function Clip(seq, dur, c0, c1, boucle)
    local clip = { seq = seq, layer = 1, start = 0, dur = dur, cycleIn = c0, cycleOut = c1, blendIn = 0.08, cancelAt = 1 }
    if boucle then clip.playDuration, clip.repeatCycle = boucle, true end
    return { duration = dur, events = {}, clips = { clip } }
end
function DG.MonterGestes()
    for k, g in pairs(DG.GESTES) do
        ARK_COMBOS[DG.Geste(k)] = Clip(g.seqs[1], g.dur, g.c0, g.c1, g.boucle)
        local r = g.repli
        if r then ARK_COMBOS[DG.Geste(k) .. "_repli"] = Clip(r.seq, r.dur, r.c0, r.c1) end
    end
end
DG.MonterGestes()

--- le geste neuf est-il sur le modele du joueur ? (faux tant que son article 6 n'est pas a jour)
function DG.GesteNeuf(ply, k)
    local g = DG.GESTES[k]
    if not g or not ARK_ANIM_SeqID then return g ~= nil end
    return ARK_ANIM_SeqID(ply, g.seqs[1]) >= 0
end

--- avance (s) du geste sur l'instant serveur : celle du geste neuf, sinon celle du repli (0 par defaut : l'ancien
--- geste garde son calage)
function DG.Avance(ply, k)
    local g = DG.GESTES[k]
    if not g then return 0 end
    if not DG.GesteNeuf(ply, k) then return (g.repli and g.repli.avance) or 0 end
    return g.avance or 0
end

--- joue un geste (serveur) : la sequence neuve, sinon l'ancienne si elle existe ; `repli = false` : rien
function DG.JouerGeste(ply, k)
    if not (ARK_COMBO and ARK_COMBO.Play) then return end
    local g = DG.GESTES[k]
    if not g then return end
    if g.repli ~= nil and not DG.GesteNeuf(ply, k) then
        if g.repli == false then return end
        return ARK_COMBO.Play(ply, DG.Geste(k) .. "_repli")
    end
    return ARK_COMBO.Play(ply, DG.Geste(k))
end

-- ── panel d'equilibrage : libelles et curseurs des deux techniques (le passif et les coups sont dans l'entree de
-- l'arme, ARK_SWORD_CONFIG, avec eq_libelles / eq_bornes). { libelle, min, max, pas } ; nil garde celui du registre.
DG.PANEL = {
    [DG.CAP] = {
        damage = { "Degats a la prise (cible accrochee)", 0, 3000, 5 },
        tournoiement = { "Tournoiement minimum avant le lancer (sec)", 0, 3, 0.05 },
        vise_max = { "Clic garde : la dague part d'elle-meme apres (sec)", 0.5, 10, 0.1 },
        etourdi = { "Cible ramenee : etourdissement a l'arrivee (sec)", 0, 5, 0.05 },
        vitesse = { "Vitesse de la dague lancee (u/s)", 300, 8000, 50 },
        portee = { "Portee de la chaine (u)", 100, 4000, 10 },
        visee_cone = { "Aide a la visee : demi-angle (degres)", 0, 45, 1 },
        suivi_cone = { "En vol, suit la cible tant qu'elle reste dans ce demi-angle (degres ; plus large = moins esquivable)", 0, 45, 0.5 },
        etreinte = { "Etreinte maudite avant l'attraction (sec)", 0, 3, 0.05 },
        vitesse_tirage = { "Vitesse de l'attraction (u/s)", 100, 6000, 50 },
        entrave = { "Deplacements coupes a l'arrivee (sec)", 0, 10, 0.1 },
        saignement = { "Saignement : degats par seconde pendant l'entrave", 0, 500, 1 },
        rappel_auto = { "Dague plantee : rappel automatique apres (sec)", 1, 120, 1 },
        rappel_distance = { "Dague plantee : rappel automatique au-dela de (u)", 200, 10000, 50 },
        rappel_duree = { "Duree du rappel de la dague (sec)", 0.05, 3, 0.05 },
    },
    [DG.EXE] = {
        portee = { "Portee de visee (u)", 100, 4000, 10 },
        visee_cone = { "Visee : demi-angle du cone (degres)", 0, 90, 1 },
        concentration = { "Concentration avant la disparition (sec)", 0, 5, 0.05 },
        disparition = { "Temps dans la fumee (sec)", 0, 3, 0.05 },
        frappe_premiere = { "Premier coup apres la reapparition (sec)", 0, 2, 0.01 },
        frappe_intervalle = { "Intervalle des trois coups (sec)", 0.05, 2, 0.01 },
        delai_pied = { "Coup de pied apres le 3e coup (sec)", 0, 2, 0.01 },
        fin = { "Fige encore apres le coup de pied (sec)", 0, 2, 0.05 },
        distance_dos = { "Distance dans le dos de la cible (u)", 20, 200, 1 },
        degats_frappe = { "Degats de chacun des trois coups", 0, 3000, 5 },
        degats_pied = { "Degats du coup de pied", 0, 3000, 5 },
        recul = { "Coup de pied : recul", 0, 4000, 10 },
        recul_haut = { "Coup de pied : recul vers le haut", 0, 2000, 10 },
        etourdi_pied = { "Coup de pied : etourdissement (sec)", 0, 10, 0.05 },
        echec_recharge = { "Echec : part de la recharge gardee (0,5 = moitie)", 0, 1, 0.05 },
    },
}

function DG.ReglerPanel()
    local D = ARK_EQ and ARK_EQ.Definitions
    if not D then return end
    for cle, stats in pairs(DG.PANEL) do
        local nom = DAGUES_TREE[cle] and DAGUES_TREE[cle].name or cle
        for stat, r in pairs(stats) do
            local d = D[cle .. "_" .. stat .. "_lv1"]
            if d then
                if r[1] then d[3] = nom .. " Niv.1 — " .. r[1] end
                if r[2] then d[4], d[5], d[6] = r[2], r[3], r[4] end
            end
        end
    end
end

if ARK_EQ and ARK_EQ.RegisterTree then
    ARK_EQ.RegisterTree("Dagues Maudites", DAGUES_TREE, "sword_" .. DG.CLASSE)
    DG.ReglerPanel()
    ARK_EQ.ApplyOverrides()
end
if CLIENT then
    timer.Simple(0, function() hook.Run("Ark_JutsusUpdated") end)
end

-- ── possession : la porte unique du serveur (sv_combat_menu.lua) et la liste du menu (cl_combat_menu.lua) ─────────
if SERVER then
    hook.Add("ARK_TechniquePossedee", "ArkDagues", function(ply, cle)
        if DAGUES_TREE[cle] and DG.Possede(ply) then return true end
    end)
else
    hook.Add("ARK_TechniquesArmes", "ArkDagues", function(arbres) arbres.dagues_maudites = DAGUES_TREE end)
    hook.Add("ARK_TechniquesConnues", "ArkDagues", function(ply, connues)
        local a = DG.Possede(ply)
        for cle in pairs(DAGUES_TREE) do connues[cle] = a and 1 or nil end
    end)
end

-- ── le lanceur de l'Execution ne bouge pas, ni celui qui vise avec la Capture (predit des deux cotes : ArkDague_Fige
-- sur le joueur) ──────────────────────────────────────────────────────────────────────────────────────────────────
-- Le drapeau seul ne suffit pas (20/12, report #1203 : « l'utilisateur ne peut plus bouger apres l'avoir use une
-- fois ») : quand l'arme est retiree en pleine technique (mode combat coupe), son OnRemove n'a plus de porteur et le
-- drapeau restait leve jusqu'a la technique suivante. On ne fige que si la technique court vraiment, et le serveur
-- baisse un drapeau reste seul.
local function TechniqueEnCours(ply)
    local w = DG.Arme(ply)
    if not w then return false end
    local now = CurTime()
    return w:ExecutionEnCours(now) or DG.EnVisee(w, now)
end
hook.Add("SetupMove", "ArkDagues_Fige", function(ply, mv)
    if not ply:GetNW2Bool("ArkDague_Fige", false) then return end
    if not TechniqueEnCours(ply) then
        if SERVER then ply:SetNW2Bool("ArkDague_Fige", false) end
        return
    end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK, IN_SPEED))))
    local v = mv:GetVelocity()
    v.x, v.y = 0, 0
    if v.z > 0 then v.z = 0 end
    mv:SetVelocity(v)
end)

