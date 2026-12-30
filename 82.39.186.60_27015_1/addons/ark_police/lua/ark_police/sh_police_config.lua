-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/sh_police_config.lua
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

-- Config Keisatsu (police de village). Données pures, aucune logique.
-- Rien de sensible ici : positions, barèmes et rangs sont publics — le contenu
-- des dossiers, lui, ne transite QUE par net vers les officiers autorisés.

ARK_POLICE_CONFIG = ARK_POLICE_CONFIG or {}

-- Rangs internes (ordre croissant d'autorité).
ARK_POLICE_CONFIG.Ranks = {
    { key = "recrue",     label = "Recrue" },
    { key = "officier",   label = "Officier" },
    { key = "lieutenant", label = "Lieutenant" },
    { key = "chef",       label = "Chef Keisatsu" },
}
ARK_POLICE_CONFIG.RankOrder = {}
ARK_POLICE_CONFIG.RankLabel = {}
for i, r in ipairs(ARK_POLICE_CONFIG.Ranks) do
    ARK_POLICE_CONFIG.RankOrder[r.key] = i
    ARK_POLICE_CONFIG.RankLabel[r.key] = r.label
end

-- ── Capacités réglables par le Chef Keisatsu ───────────────────────────────
-- Le chef décide, dans l'onglet Accès du poste, quel rang peut faire quoi.
-- Pour ajouter un pouvoir : une entrée ici + une ligne dans DefaultPerms, le
-- reste (protocole réseau, grille de l'UI) suit tout seul.
ARK_POLICE_CONFIG.Capabilities = {
    { key = "duty",       label = "Prendre son service" },
    { key = "case_entry", label = "Verser au dossier" },
    { key = "fine",       label = "Verbaliser" },
    { key = "debt",       label = "Relancer une amende impayée" },
    { key = "custody",    label = "Placer en garde à vue" },
    { key = "case_close", label = "Classer / résoudre" },
    { key = "waive",      label = "Annuler une amende" },
    { key = "recruit",    label = "Recruter" },
    { key = "manage",     label = "Gérer les rangs" },
    { key = "access",     label = "Gérer les accès" },
    { key = "settings",   label = "Régler les délais et limites" },
    { key = "fine_scale", label = "Fixer le barème des amendes" },
}

-- Grille par défaut (un village peut la remplacer entièrement).
ARK_POLICE_CONFIG.DefaultPerms = {
    recrue = {
        duty = true, case_entry = true,
    },
    officier = {
        duty = true, case_entry = true, fine = true, debt = true, custody = true,
    },
    lieutenant = {
        duty = true, case_entry = true, fine = true, debt = true, custody = true,
        case_close = true, waive = true, recruit = true, settings = true,
    },
    chef = {
        duty = true, case_entry = true, fine = true, debt = true, custody = true,
        case_close = true, waive = true, recruit = true, manage = true, access = true,
        settings = true, fine_scale = true,
    },
}

-- Anti-verrouillage : le chef ne peut pas se retirer ces pouvoirs, sinon plus
-- personne ne peut administrer la police du village.
ARK_POLICE_CONFIG.LockedPerms = {
    chef = { manage = true, access = true },
}

-- ── Prime sur amende ────────────────────────────────────────────────────────
-- Part de l'amende encaissée qui revient à l'agent verbalisateur. Réglée par
-- village (Chef Keisatsu depuis son poste, ou bureau des Kages), bornée ici
-- pour qu'aucun chef ne puisse siphonner le coffre de son village.
ARK_POLICE_CONFIG.CommissionDefault = 0    -- %  : rien tant que le village n'a rien décidé
ARK_POLICE_CONFIG.CommissionMax     = 30   -- %  : plafond dur, jamais dépassable
ARK_POLICE_CONFIG.CommissionStep    = 5    -- %  : pas des boutons de réglage

-- ── Garde à vue d'un détenu qui se déconnecte ──────────────────────────────
-- Le temps restant est gelé pendant l'absence et repris au retour sur le même
-- personnage. Sans retour dans ce délai, la garde à vue est levée. Mémoire
-- seulement : un redémarrage du serveur l'efface.
ARK_POLICE_CONFIG.GAVGardeHeures = 3

-- ── Délais et limites réglables en jeu ──────────────────────────────────────
-- Réglés par village depuis le poste (pouvoir "settings" : lieutenant et chef
-- par défaut) ou depuis le bureau des Kages. `default` ne sert que tant que le
-- village n'a rien décidé ; min/max sont des bornes DURES appliquées serveur.
-- Ajouter une entrée ici suffit : réseau, UI et stockage suivent.
ARK_POLICE_CONFIG.Tunables = {
    {
        key = "fine_target_cd", label = "Délai avant de re-verbaliser la même personne",
        desc = "En dessous, l'agent doit attendre. À 0, un récidiviste est verbalisable immédiatement.",
        default = 90, min = 0, max = 1800, step = 15, unit = "s",
    },
    {
        key = "fine_daily_cap", label = "Amendes maximum par agent et par jour",
        desc = "Garde-fou anti-farm : au-delà, l'agent ne peut plus verbaliser jusqu'au lendemain.",
        default = 20, min = 1, max = 200, step = 5, unit = "",
    },
    {
        key = "fine_range", label = "Portée pour verbaliser",
        desc = "Distance maximale entre l'agent et la personne verbalisée.",
        default = 300, min = 50, max = 1000, step = 50, unit = "HU",
    },
    {
        key = "debt_range", label = "Portée pour relancer un impayé",
        desc = "Distance maximale pour réclamer une amende impayée sur le terrain.",
        default = 400, min = 50, max = 1500, step = 50, unit = "HU",
    },
}
ARK_POLICE_CONFIG.TunableByKey = {}
for _, t in ipairs(ARK_POLICE_CONFIG.Tunables) do
    ARK_POLICE_CONFIG.TunableByKey[t.key] = t
end

-- ── Barème d'amendes ────────────────────────────────────────────────────────
-- Le montant exact est choisi par l'officier DANS les bornes du motif — tout
-- est revalidé serveur.
--
-- Cette liste n'est plus que le barème PAR DÉFAUT, le pendant de DefaultPerms :
-- elle sert tant qu'un village n'a rien décidé. Dès que le Chef Keisatsu touche
-- à son barème, c'est celui de son village qui fait foi, motif par motif.
--
-- Les garde-fous ci-dessous sont des bornes DURES, appliquées serveur à
-- l'écriture. Même raison que CommissionMax plus haut : un chef fixe les prix,
-- il ne doit pas pouvoir imprimer des ryos — une amende encaissée reverse une
-- prime à l'agent qui l'a émise.
ARK_POLICE_CONFIG.FineAmountHardMax = 25000  -- ryos : plafond absolu d'un motif
ARK_POLICE_CONFIG.FineLabelMaxLen   = 48     -- doit tenir dans le VARCHAR(64) et dans l'UI
ARK_POLICE_CONFIG.FineMotifMax      = 24     -- motifs max par village (taille de la trame réseau)
ARK_POLICE_CONFIG.FineKeyMaxLen     = 32     -- VARCHAR(32) de la colonne `motif` des amendes

ARK_POLICE_CONFIG.FineMotifs = {
    { key = "tapage",      label = "Trouble à l'ordre public", min = 50,  max = 300 },
    { key = "outrage",     label = "Outrage à agent",          min = 50,  max = 400 },
    { key = "intrusion",   label = "Intrusion / zone interdite", min = 100, max = 500 },
    { key = "degradation", label = "Dégradation de biens",     min = 100, max = 600 },
    { key = "vol",         label = "Vol / racket",             min = 200, max = 1000 },
    { key = "agression",   label = "Agression",                min = 300, max = 1500 },
    { key = "autre",       label = "Autre (préciser au dossier)", min = 50, max = 1000 },
}
ARK_POLICE_CONFIG.FineMotifByKey = {}
for _, m in ipairs(ARK_POLICE_CONFIG.FineMotifs) do
    ARK_POLICE_CONFIG.FineMotifByKey[m.key] = m
end

-- Statuts de dossier.
ARK_POLICE_CONFIG.CaseStatus = {
    { key = "open",          label = "Ouvert" },
    { key = "investigating", label = "En enquête" },
    { key = "solved",        label = "Résolu" },
    { key = "dismissed",     label = "Classé sans suite" },
}
ARK_POLICE_CONFIG.CaseStatusLabel = {}
for _, s in ipairs(ARK_POLICE_CONFIG.CaseStatus) do
    ARK_POLICE_CONFIG.CaseStatusLabel[s.key] = s.label
end

-- Types d'éléments de dossier.
ARK_POLICE_CONFIG.EntryTypes = {
    plainte        = "Plainte",
    temoignage     = "Témoignage",
    preuve         = "Preuve",
    note           = "Note d'enquête",
    interrogatoire = "Interrogatoire",
    amende         = "Amende",
    gav            = "Garde à vue",
}

-- ── Implantations par map (postes Konoha + Kiri) ───────────────────────────
-- REPLI UNIQUEMENT : en jeu, ce sont les entités posées par le staff qui font
-- autorité (bureau ark_police_desk_<village>, greffier ark_police_npc_<village>,
-- cellules ark_police_cell_<village>, toutes permaproppables). Ces coordonnées
-- ne servent que tant qu'aucune entité n'est posée pour le village.
-- chest_vault, lui, reste TOUJOURS lu ici : c'est le coffre KEISATSU où
-- atterrissent les amendes payées.
local MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")

ARK_POLICE_CONFIG.Posts = {
    [MAP] = {
        Konoha = {
            npc     = { pos = Vector(2605.10, 3892.65, 10847.03), ang = Angle(0, -1.26, 0) },
            release = { pos = Vector(2275.05, 3200.21, 10759.28), ang = Angle(0, 3.32, 0) },
            -- AABB élargie autour des points relevés : elle DOIT contenir le
            -- greffier, les cellules et le point de sortie, sinon "prendre son
            -- service" / "placer en cellule" refusent alors qu'on est au poste.
            zone    = {
                min = Vector(2200.00, 3130.00, 10650.00),
                max = Vector(3140.00, 4100.00, 11120.00),
            },
            cells = {
                { pos = Vector(2377.58, 3430.11, 10847.03), ang = Angle(0, -2.20, 0) },
            },
            chest_vault = "ch_33068839",
        },
        -- rp_arkaia_v2 (14/11/2026) : positions du poste de Kiri retirees (Kiri refait,
        -- poste pas encore pose). Seul reste le coffre des amendes. Les entites posees
        -- (bureau, cellules) font autorite des qu'elles existent.
        Kiri = {
            chest_vault = "ch_16493725",
        },
    },
}

-- Modèle du greffier d'accueil, par village.
ARK_POLICE_CONFIG.NPCModels = {
    Konoha = "models/slayn/arkaia/arkaia_pnj_accessories/arkaia_pnj_accessories.mdl",
    Kiri   = "models/slayn/arkaia/arkaia_pnj_mask/arkaia_pnj_mask.mdl",
}
-- Repli si un village n'a pas de modèle dédié.
ARK_POLICE_CONFIG.NPCModel = "models/Humans/Group01/male_02.mdl"

-- Modèle du bureau d'enquête posable (commun aux deux villages).
ARK_POLICE_CONFIG.DeskModel = "models/slayn/arkaia/arkaia_sm_b_012_desk_01a/arkaia_sm_b_012_desk_01a.mdl"

-- Rayon (HU) autour d'un bureau posé qui compte comme « au poste » : prise de
-- service et placement en cellule.
ARK_POLICE_CONFIG.PostRadius = 900

-- Limites plaintes (anti-spam RP).
ARK_POLICE_CONFIG.Complaint = {
    cooldown       = 300,   -- secondes entre deux plaintes d'un même joueur
    max_per_day    = 5,
    max_field_len  = 220,   -- longueur max d'un champ (suspect/crime)
    max_text_len   = 700,   -- longueur max témoignage / élément de dossier
    max_ai_msgs    = 12,    -- messages max d'une conversation avec le greffier
    ai_quota_hour  = 6,     -- appels IA max / heure / joueur
}

