-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/rita/sh_rita.lua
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

-- RITA, LA HACHE DIVINE (arme unique « soleil »), PARTAGE. Rita se tient en main (comme Kubikiribocho) et porte ses
-- propres techniques : tant qu'elle est l'arme equipee du personnage, ses trois techniques solaires sont a lui (barre de
-- techniques, recharge, chakra, panel d'equilibrage) :
--   Soleil ardent      un soleil gigantesque, chasseur et inesquivable, qu'on peut aussi chevaucher (puis lacher dessous)
--   Armure solaire    resistance, et qui frappe le porteur brule, est aveugle et prend des degats ; E = invulnerable
--   Pression solaire  le poids d'un astre sur toute la zone : plaques au sol, brules, leur chakra aspire par le porteur
-- La puissance du soleil suit l'heure du jeu : pleine a midi, plus faible la nuit (ARK_JOUR_NUIT).
-- Modele : « Escanor Axe "Rhitta" » par Yelcom (Sketchfab), licence CC-BY 4.0.
ARK_RITA = ARK_RITA or {}
local RT = ARK_RITA

RT.CLASSE = "ark_swep_rita"
RT.OBJET = "rita"
RT.MODELE = "models/slayn/arkaia/arkaia_rita/arkaia_rita.mdl"
RT.PREFIXE = "rita_"

function RT.Num(t, k, d) return tonumber(t and t[k]) or d end
function RT.Cfg() return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetConfig and ARK_SWORD_CONFIG:GetConfig(RT.CLASSE) end

-- ── les techniques (un niveau : arme unique) ──────────────────────────────────────────────────────────────────
RITA_TREE = RITA_TREE or {}
local ICONES = "slayn/arkaia/arkaia_rita/"

RITA_TREE["rita_soleil_ardent"] = {
    name = "Soleil cruel",
    rank = "S",
    max_level = 1,
    niveau_unique = true,   -- arme unique : le jeu lit le niveau 1, le panel n'en propose pas d'autre
    category = "Rita",
    icon = "ark_arts_hd/rita_soleil_ardent",
    eq_category = "sword_ark_swep_rita",
    consignes = "Clic gauche : lancer le soleil sur la cible | Espace : monter dessus | En vol, E : le lacher dessous",
    levels = {
        [1] = {
            description = "Du bout du doigt, un soleil gigantesque. Il poursuit sa cible sans qu'elle puisse l'esquiver et "
                .. "explose : brulure longue, aveuglement, degats colossaux, et toute la zone y passe. On peut aussi le "
                .. "chevaucher un temps, puis le lacher sous soi pour atterrir.",
            chakra_cost = 420, cooldown = 120, damage = 900,
            degats_zone = 420, rayon_explosion = 650, rayon_soleil = 240, charge = 1.6, attente = 3.0,
            vitesse = 950, virage = 160, portee = 4000, hauteur = 280,
            brulure_duree = 24, brulure_tick = 1, brulure_degats = 18,
            brulure_duree_zone = 12, brulure_degats_zone = 10,
            aveugle_duree = 8, aveugle_duree_zone = 5,
            vol_duree = 12, vol_vitesse = 650,
            recul = 650, recul_haut = 320, cone_visee = 26,
        },
    },
}

RITA_TREE["rita_armure_solaire"] = {
    name = "Armure solaire",
    rank = "S",
    max_level = 1,
    niveau_unique = true,   -- arme unique : le jeu lit le niveau 1, le panel n'en propose pas d'autre
    category = "Rita",
    icon = "ark_arts_hd/rita_armure_solaire",
    eq_category = "sword_ark_swep_rita",
    consignes = "Pendant l'armure, E : invulnerable un instant, brulure doublee",
    levels = {
        [1] = {
            description = "Une armure de soleil : le porteur encaisse beaucoup moins, et qui le frappe s'y brule, "
                .. "aveugle, et prend des degats de technique. Pendant l'armure, E le rend invulnerable un instant "
                .. "et sa brulure redouble.",
            chakra_cost = 260, cooldown = 75, duree = 22,
            resistance_physique = 0.45, resistance_jutsu = 0.40,
            degats_retour = 60, intervalle_retour = 1.0, portee_retour = 220,
            brulure_duree = 6, brulure_tick = 1, brulure_degats = 12,
            aveugle_duree = 2.5,
            invuln_duree = 3, invuln_recharge = 20, invuln_mult_brulure = 2.0,
        },
    },
}

RITA_TREE["rita_pression_solaire"] = {
    name = "Pression solaire — le poids de l'astre",
    rank = "S",
    max_level = 1,
    niveau_unique = true,   -- arme unique : le jeu lit le niveau 1, le panel n'en propose pas d'autre
    category = "Rita",
    icon = "ark_arts_hd/rita_pression_solaire",
    eq_category = "sword_ark_swep_rita",
    levels = {
        [1] = {
            description = "Le chakra solaire envahit la zone et s'abat sur tous les adversaires comme le poids d'un "
                .. "astre : plaques au sol, immobilises, brules en continu, leur chakra aspire par le porteur. Plus "
                .. "ils resistent, plus l'astre pese.",
            chakra_cost = 320, cooldown = 90, rayon = 700, duree = 5, montee = 0.9,
            degats_par_sec = 45, resistance_mult = 1.6, drain_chakra_par_sec = 40,
            ralenti_apres = 0.4, ralenti_duree = 3, hauteur_zone = 400,
        },
    },
}

-- les valeurs d'une technique (le panel ecrit ses reglages dans l'arbre)
function RT.Tech(cle)
    local t = RITA_TREE[cle]
    return (t and t.levels and t.levels[1]) or {}
end

-- ── a qui sont ces techniques ? a qui porte Rita comme arme ──────────────────────────────────────────────────
function RT.Possede(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWString("ArkMainItem", "") == RT.OBJET then return true end
    if SERVER then
        local inv = ply.ark_char_id and ArkInventory and ArkInventory.Get and ArkInventory.Get(ply.ark_char_id)
        if inv and inv.main == RT.OBJET then return true end
        local kit = ply.ArkEq_Kit
        if kit and kit.arme == RT.OBJET then return true end
    end
    return false
end

-- ── le soleil de l'heure : 1 a midi, nuit_mult la nuit ────────────────────────────────────────────────────────
function RT.Puissance()
    local cfg = RT.Cfg() or {}
    local J = ARK_JOUR_NUIT
    if not (J and J.Heure) then return 1 end
    local h = J.Heure()
    if J.EstNuit and J.EstNuit() then return RT.Num(cfg, "nuit_mult", 0.8) end
    local proche = math.Clamp(1 - math.abs(h - 12) / 6, 0, 1)
    return 1 + RT.Num(cfg, "midi_bonus", 0.35) * proche
end

-- ── gestes (montages ARK_COMBO, couche du corps) ──────────────────────────────────────────────────────────────
local GESTES = {
    doigt = { seq = "arkaia_m_ni_atk_ninjutsu_rasengun_charge_lv2tolv3_loop", dur = 1.8, c0 = 0.0, c1 = 1.0 },
    lancer = { seq = "arkaia_m_throw_kunai_front", dur = 0.9, c0 = 0.05, c1 = 0.75 },
    armure = { seq = "arkaia_m_ni_heal_ninjutsu_d51nj1_charge_loop", dur = 1.2, c0 = 0.0, c1 = 1.0 },
    pression = { seq = "arkaia_m_ni_atk_ninjutsu_almightypush_start", dur = 1.1, c0 = 0.05, c1 = 0.7 },
    liberation = { seq = "arkaia_m_ni_atk_ninjutsu_almightypush_start", dur = 0.9, c0 = 0.05, c1 = 0.7 },
}
function RT.Geste(k) return "arkaia_rita_" .. k end
ARK_COMBOS = ARK_COMBOS or {}
for k, g in pairs(GESTES) do
    ARK_COMBOS[RT.Geste(k)] = { duration = g.dur, events = {},
        clips = { { seq = g.seq, layer = 1, start = 0, dur = g.dur, cycleIn = g.c0, cycleOut = g.c1, blendIn = 0.1, cancelAt = 1 } } }
end

-- ── panel d'equilibrage ───────────────────────────────────────────────────────────────────────────────────────
-- Libelles et curseurs propres a Rita, poses apres l'enregistrement : la regle generique (GuessRange) prenait une
-- fraction de resistance pour un multiplicateur 0-10, donnait un pas de 1 a une charge de 1,6 s ou de 45 a 900 de
-- degats, bornait a 20 s une brulure de 24 s. Les libelles disent ce que le jeu fait du chiffre (puissance du soleil,
-- part directe / de zone, riposte). { libelle, min, max, pas } ; un champ nil garde celui du registre.
RT.PANEL = {
    rita_soleil_ardent = {
        damage = { "Degats de l'impact direct (cible visee, coeur du soleil ; x puissance du soleil)", 0, 5000, 5 },
        degats_zone = { "Degats de zone autour de l'impact (moitie au bord ; x puissance du soleil)", 0, 3000, 5 },
        rayon_explosion = { nil, 50, 3000, 10 },
        rayon_soleil = { "Rayon du soleil (u) ; touche directe sous les trois quarts de ce rayon", 20, 800, 5 },
        charge = { "Duree de la charge, lanceur immobile (sec)", 0.1, 10, 0.1 },
        attente = { nil, 0, 20, 0.1 },
        vitesse = { "Vitesse du soleil lance (u/s)", nil, nil, nil },
        portee = { "Portee de visee (u)", nil, nil, nil },
        cone_visee = { "Visee : demi-angle du cone de ciblage (degres)", 0, 90, 1 },
        brulure_duree = { "Brulure de l'impact direct : duree (sec)", 0, 60, 0.5 },
        brulure_tick = { "Brulure (directe et de zone) : intervalle des tics (sec)", nil, nil, nil },
        brulure_degats = { "Brulure de l'impact direct : degats par tic", nil, nil, nil },
        aveugle_duree = { "Aveuglement de l'impact direct : duree (sec)", 0, 60, 0.5 },
        aveugle_duree_zone = { nil, 0, 60, 0.5 },
        vol_duree = { "Monture : duree du vol sur le soleil (sec)", 0, 60, 0.5 },
        vol_vitesse = { "Monture : vitesse du vol (u/s)", 100, 3000, 10 },
        recul = { "Recul de l'explosion (au centre ; -60 % au bord)", 0, 3000, 10 },
        recul_haut = { "Recul de l'explosion vers le haut", 0, 2000, 10 },
    },
    rita_armure_solaire = {
        duree = { "Duree de l'armure (sec)", nil, nil, nil },
        resistance_physique = { nil, 0, 0.9, 0.01 },
        resistance_jutsu = { nil, 0, 0.9, 0.01 },
        degats_retour = { "Riposte : degats a qui frappe le porteur (x puissance du soleil)", 0, 2000, 1 },
        portee_retour = { nil, 0, 1000, 5 },
        brulure_duree = { "Riposte : duree de la brulure (sec)", nil, nil, nil },
        brulure_tick = { "Riposte : intervalle des tics de brulure (sec)", nil, nil, nil },
        brulure_degats = { "Riposte : degats par tic de brulure", nil, nil, nil },
        aveugle_duree = { "Riposte : aveuglement (sec)", 0, 30, 0.1 },
        invuln_duree = { nil, 0, 30, 0.1 },
        invuln_recharge = { nil, 0, 120, 1 },
        invuln_mult_brulure = { "Invulnerabilite (E) : multiplicateur de la riposte (degats et brulure)", 0, 10, 0.05 },
    },
    rita_pression_solaire = {
        rayon = { "Rayon de la zone (u)", 50, 3000, 10 },
        duree = { "Duree de la pression apres la montee (sec)", nil, nil, nil },
        montee = { nil, 0, 5, 0.05 },
        degats_par_sec = { "Degats par seconde et par cible (x puissance du soleil)", 0, 1000, 1 },
        resistance_mult = { nil, 0, 5, 0.05 },
        drain_chakra_par_sec = { nil, 0, 1000, 1 },
        ralenti_apres = { "Ralentissement apres la pression : vitesse gardee (0,4 = 40 %)", 0.05, 1, 0.01 },
        ralenti_duree = { nil, 0, 30, 0.1 },
        hauteur_zone = { "Ecart de hauteur maximal pour etre pris (u)", 0, 2000, 10 },
    },
}

function RT.ReglerPanel()
    local D = ARK_EQ and ARK_EQ.Definitions
    if not D then return end
    for cle, stats in pairs(RT.PANEL) do
        local nom = RITA_TREE[cle] and RITA_TREE[cle].name or cle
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
    ARK_EQ.RegisterTree("Rita", RITA_TREE, "sword_" .. RT.CLASSE)
    RT.ReglerPanel()
    ARK_EQ.ApplyOverrides()
end
if CLIENT then
    timer.Simple(0, function() hook.Run("Ark_JutsusUpdated") end)
end

-- ── possession : la porte unique du serveur (sv_combat_menu.lua) et la liste du menu (cl_combat_menu.lua) ─────
if SERVER then
    hook.Add("ARK_TechniquePossedee", "ArkRita", function(ply, cle)
        if RITA_TREE[cle] and RT.Possede(ply) then return true end
    end)
else
    hook.Add("ARK_TechniquesArmes", "ArkRita", function(arbres) arbres.rita = RITA_TREE end)
    hook.Add("ARK_TechniquesConnues", "ArkRita", function(ply, connues)
        local a = RT.Possede(ply)
        for cle in pairs(RITA_TREE) do connues[cle] = a and 1 or nil end
    end)
end

