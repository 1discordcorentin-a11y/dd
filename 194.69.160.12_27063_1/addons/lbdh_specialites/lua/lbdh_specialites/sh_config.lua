-- oink.industries
-- lua source: addons/lbdh_specialites/lua/lbdh_specialites/sh_config.lua
--[[---------------------------------------------------------------------------
    LBDH - Maîtrise des Spécialités
    CONFIGURATION GÉNÉRALE

    Tout ce qui est réglable se trouve ici.

    Les spécialités elles-mêmes ne sont PAS listées ici : elles sont déduites
    automatiquement des jobs DarkRP qui portent un champ `specialityGroup`
    (voir sh_specialities.lua). Pour ajouter une spécialité, il suffit donc de
    créer des jobs avec un nouveau `specialityGroup` dans jobs.lua — aucun code
    à modifier.
-----------------------------------------------------------------------------]]

LBDH_SPEC = LBDH_SPEC or {}
LBDH_SPEC.Config = LBDH_SPEC.Config or {}
local cfg = LBDH_SPEC.Config

-------------------------------------------------------------------------------
-- GAIN D'XP
-------------------------------------------------------------------------------

-- Intervalle (secondes) entre deux ticks d'XP / de temps de jeu.
cfg.XPInterval = 30

-- XP gagnée par tick (surchargeable par spécialité via cfg.Overrides).
cfg.XPPerTick = 1

-- Le joueur doit-il être vivant pour gagner de l'XP ?
cfg.RequireAlive = true

-- Niveau maximum d'une spécialité.
cfg.MaxLevel = 100

-- FORMULE D'XP : XP nécessaire pour passer du niveau `level` à `level + 1`.
--
-- ATTENTION : les temps ci-dessous sont ceux de la formule SEULE. Depuis le
-- 22/12, cfg.LowLevelBoost (plus bas) réduit en plus le coût de chaque niveau,
-- surtout au début. `lbdh_spec_curve` affiche les temps réels, réduction comprise.
--
-- Avec XPInterval = 30 et XPPerTick = 1, soit 120 XP par heure passée dans la
-- spécialité :
--
--     Niveau  1                      ->      60 XP  ~=   0h30
--     Niveau 15 (palier « Avancé »)  ->   2 475 XP  ~=  20h30
--     Niveau 45 (palier « Vétéran ») ->  17 550 XP  ~= 146 h
--     Niveau 75 (palier « Élite »)   ->  46 125 XP  ~= 384 h
--
-- Le coût d'UN niveau croît linéairement (60, 75, 90...), donc le coût CUMULÉ
-- croît au carré : les premiers niveaux restent gratifiants, l'Élite reste un
-- vrai marqueur de vétéran.
--
-- Pour ajuster, jouer sur le coefficient : `10 * level + 40` ~1,5x plus rapide,
-- `25 * level + 90` ~1,7x plus lent. La commande console `lbdh_spec_curve`
-- affiche le temps réel de chaque palier avec la formule en place.
--
-- Autres formes possibles :
--     return 100 * (level + 1)     -> 100, 200, 300...
--     return (level + 1) ^ 2 * 50  -> cumul cubique (très raide)
--     return 150                   -> coût fixe par niveau
--
-- `t` est le réglage courant (LBDH_SPEC.Tuning), editable en jeu depuis
-- l'onglet Progression du menu. Si tu remplaces cette formule par une qui
-- ignore `t`, l'onglet Progression n'aura plus aucun effet : c'est un choix
-- valide, mais il faut le savoir.
cfg.XPForLevel = function(level, t)
    return t.perLevel * level + t.base
end

-- COUP DE POUCE DES BAS NIVEAUX (22/12) : part du coût réellement demandée.
-- Elle vaut `first` au niveau 0 et remonte en ligne droite jusqu'à `last`,
-- atteint au niveau `untilLevel` et gardé ensuite : 0.40 = 60 % d'XP en moins,
-- 0.85 = 15 % en moins.
--
-- Ce réglage s'applique PAR-DESSUS la formule, donc aussi par-dessus le réglage
-- enregistré en base (onglet Progression), qui reste utilisable comme avant.
-- Mettre first = 1 et last = 1 pour revenir à la formule seule.
cfg.LowLevelBoost = {
    first      = 0.40,
    last       = 0.85,
    untilLevel = 45,
}

-- Valeurs par défaut de la formule. Elles ne servent qu'au tout premier
-- démarrage : dès qu'un réglage est enregistré depuis l'onglet Progression, il
-- est persisté en base et fait foi (y compris après un redémarrage).
cfg.Tuning = {
    base     = 60,   -- coût du niveau 0 -> 1
    perLevel = 15,   -- coût ajouté à chaque niveau suivant
}

-- Bornes acceptées par l'onglet Progression. Le serveur les applique aussi à
-- la réception : un client modifié ne peut pas sortir de ces limites.
cfg.TuningLimits = {
    base     = { 10, 600 },
    perLevel = { 0, 200 },
}

-- Réglage COURANT, partagé serveur/client. Ne pas y toucher à la main : il est
-- chargé depuis la base au démarrage et synchronisé aux clients.
-- Le `or` préserve la valeur en place lors d'un lua_refresh.
LBDH_SPEC.Tuning = LBDH_SPEC.Tuning or {
    base     = cfg.Tuning.base,
    perLevel = cfg.Tuning.perLevel,
}

-------------------------------------------------------------------------------
-- SAUVEGARDE
-------------------------------------------------------------------------------

-- Intervalle (secondes) entre deux sauvegardes automatiques des données
-- modifiées. Les données sont aussi sauvegardées à la déconnexion et à
-- l'arrêt du serveur.
cfg.SaveInterval = 300

-- NOTE SÉCURITÉ : les identifiants MySQL sont dans sv_config.lua, qui n'est
-- JAMAIS envoyé aux clients. Ne mettez aucun identifiant dans ce fichier.

-------------------------------------------------------------------------------
-- COMMANDES & PERMISSIONS
-------------------------------------------------------------------------------

-- Commandes chat ouvrant le menu (insensibles à la casse).
cfg.ChatCommands = {
    ["!specialites"] = true,
    ["/specialites"] = true,
    ["!spécialités"] = true,
    ["/spécialités"] = true,
    ["!spe"]         = true,
}

-- Permission SAM requise pour les commandes d'administration.
-- Elle s'accorde rank par rank dans le menu SAM (catégorie « LBDH »).
cfg.AdminPermission = "lbdh_specialites"

-- Rank auquel la permission est accordée par défaut à sa création.
cfg.AdminDefaultRank = "superadmin"

-- Groupes explicitement REFUSÉS, même s'ils obtiennent la permission.
--
-- Depuis lbdh_staff_ranks, la branche animation hérite de `user` (plus de
-- superadmin) : ce verrou est devenu une ceinture de sécurité, on le garde
-- pour toute la branche au cas où un héritage serait rétabli par erreur.
cfg.AdminBlockedGroups = {
    ["animateur"]             = true,
    ["animateur_junior"]      = true,
    ["animateur_senior"]      = true,
    ["responsable_animation"] = true,
}

-- NOTE : la liste des personnes autorisées à régler la courbe de progression
-- (onglet PROGRESSION) est dans sv_config.lua, et pas ici. Ce fichier-ci est
-- envoyé aux clients : y mettre des SteamID les exposerait à tous les joueurs.
-- Le client n'en a pas besoin, le serveur lui envoie juste un drapeau.

-------------------------------------------------------------------------------
-- INTÉGRATION AVEC LE SERVEUR
-------------------------------------------------------------------------------

-- Neutralise le verrou du système de NIVEAU GÉNÉRAL (darkrp_leveling_system)
-- sur les jobs de spécialité uniquement.
--
-- Sans ça, un job « ✪ Anti-Tank · Niveau 15 » resterait bloqué derrière le
-- niveau général 15, alors que le champ `level` doit désormais désigner le
-- niveau de SPÉCIALITÉ requis. Les jobs SANS specialityGroup continuent
-- normalement d'être verrouillés par le niveau général : les deux systèmes
-- n'interagissent jamais.
cfg.NeutralizeGeneralLevel = true

-- Alimente la variable réseau LBDH_SpecialityXP_<groupe> avec le NIVEAU de
-- spécialité du joueur. C'est ce que lit déjà le menu F4 (mojito_f4) pour
-- afficher et griser les jobs : le F4 devient ainsi cohérent avec le serveur
-- sans avoir à le patcher.
cfg.SyncF4NetworkVar = true

-- Verrou interne : les jobs de palier sont bloqués via `playerCanChangeTeam`
-- tant que le niveau de spécialité requis n'est pas atteint.
cfg.InternalWhitelist = true

-- Intégration whitelist EXTERNE. Appelée à chaque palier débloqué, et
-- reconciliée à chaque connexion pour les paliers déjà débloqués
-- (LBDH_SPEC.ReconcileExternalWhitelist, sv_save.lua) : idempotente, sûre à
-- rappeler plusieurs fois.
--
-- INDISPENSABLE ici, pas optionnelle : les jobs de palier (ex. us_artillery_15)
-- sont eux-memes des jobs GmodAdminSuite Job Whitelist (verrou EXTERNE,
-- independant du niveau de specialite). Sans cet appel, le verrou interne de
-- cet addon laisse passer le joueur mais GAS.JobWhitelist le bloque quand
-- meme derriere ("You are not whitelisted to this job!"), silencieusement
-- pour le joueur (juillet 2026 : "changer de profession" ne faisait rien,
-- meme niveau de specialite atteint). Les operateurs/admins passent au
-- travers via OperatorsSkipWhitelists, d'ou l'ecart admin/joueur observe.
--
-- @param ply     Player  Le joueur
-- @param tier    table   Le palier { level = ..., label = ..., jobs = { ... } }
-- @param specId  string  L'identifiant de spécialité (ex: "us_antitank")
cfg.GrantWhitelist = function(ply, tier, specId)
    if not GAS or not GAS.JobWhitelist or not GAS.JobWhitelist.AddToWhitelist then return end

    for _, entry in ipairs(tier.jobs) do
        GAS.JobWhitelist:AddToWhitelist(entry.team, GAS.JobWhitelist.LIST_TYPE_STEAMID, ply:SteamID(), ply)
    end
end

-------------------------------------------------------------------------------
-- PERSONNALISATION DES SPÉCIALITÉS
-------------------------------------------------------------------------------

-- Les spécialités sont déduites des jobs. Ce tableau permet de surcharger ce
-- qui est déduit, par identifiant de `specialityGroup`.
--
-- Champs surchargeables :
--     name      : nom affiché       (défaut : specialityTitle du job)
--     icon      : icône du menu     (défaut : champ `icon` du job)
--     color     : couleur d'accent  (défaut : couleur du job)
--     xpPerTick : XP par tick       (défaut : cfg.XPPerTick)
--     hidden    : true = masquée du menu
cfg.Overrides = {
    ["us_engineer"]      = { name = "Engineer" },
    ["us_recon"]         = { name = "Recon", xpPerTick = 0 },
    ["us_artillery"]     = { name = "Artillery" },
    ["us_flamethrower"]  = { name = "Flamethrower" },

    ["all_pionnier"]       = { name = "Pionnier" },
    ["all_recon"]          = { name = "Aufklärung", xpPerTick = 0 },
    ["all_artillerie"]     = { name = "Artillerie" },
    ["all_flammenwerfer"]  = { name = "Flammenwerfer" },
}

-- us_recon (Observer + Marksman) et all_recon (Beobachter + Scharfschütze)
-- regroupent CHACUN deux jobs parallèles sous un même `specialityGroup`, au
-- même titre que le Service de Santé (4 rôles, 1 groupe) : les deux jobs
-- ayant le même `level = 0` dans jobs.lua, ils forment un seul palier, donc
-- une seule entrée/un seul bouton dépliable côté menu F4 (mojito_f4 regroupe
-- ses boutons de job par `specialityGroup`, voir cl_frame.lua AddSpecialityGroup).
--
-- Ils n'ont volontairement ni niveau ni palier de progression : xpPerTick = 0 ci-dessus bloque
-- toute XP/level-up, mais ils restent des specialityGroup normaux, donc le
-- temps de jeu (playtime) continue d'être compté et affiché dans le menu.

-- NOTE — Assault (US) et Sturmtrupp (ALL) ne sont PAS des spécialités à
-- progression : ce sont des rôles d'ESCOUADE réservés aux parachutistes
-- (Airborn Assault, Sturmtruppe Fallschirmjäger), au même titre que Mitrailleur,
-- Radioman ou Funker. Leurs jobs n'ont donc ni `level` ni `specialityGroup` dans
-- jobs.lua, et ils n'apparaissent pas ici.

-- ORDRE D'AFFICHAGE PAR CAMP dans le menu : les spécialités sont regroupées par
-- camp (champ `side` du job), sections dans cet ordre, puis triées par nom à
-- l'intérieur de chaque section.
--
-- La clé est la valeur de `side` dans jobs.lua. Un camp absent de cette table
-- est affiché en dernier.
cfg.SideOrder = {
    ["US"]  = 1,
    ["ALL"] = 2,
}

-- Titre de section affiché au-dessus de chaque camp dans le menu.
cfg.SideLabels = {
    ["US"]  = "Forces américaines",
    ["ALL"] = "Forces allemandes",
}

-- Groupes IGNORÉS par le système : aucun XP, aucun niveau, aucun verrou, absents
-- du menu. Leurs jobs restent parfaitement jouables, ils ne progressent
-- simplement pas.
--
-- Le service de santé est ici parce que ses 4 rôles (Brancardier, Infirmier,
-- Docteur, Combat Medic) sont des rôles parallèles, pas une progression : ils
-- sont tous au niveau 0 dans jobs.lua. Les faire monter en niveau n'aurait rien
-- débloqué.
--
-- Anti-Tank et Panzerjäger n'ont pas besoin d'être listés ici : leurs jobs ont
-- perdu leur champ specialityGroup dans jobs.lua, ils ne sont donc plus des
-- spécialités du tout (ils fonctionnent comme Machine Gunner ou Radioman).
cfg.ExcludedGroups = {
}

-- Groupes à NIVEAU AFFICHÉ SEULEMENT (07/11, sa demande pour les médecins) : ils gagnent de l'XP et un niveau
-- (temps dans le job + entraînements, ex. le poste de secours de lbdh_medic_npc), visibles au menu et au F4, mais
-- SANS paliers, SANS limite globale de places et SANS whitelist accordée : l'accès à Brancardier, Infirmier et
-- Docteur reste exactement celui de jobs.lua (places, whitelist GAS). Leurs paliers sont vidés à la construction
-- (sh_specialities.lua), donc CheckTiers et la réconciliation GAS n'ont rien à accorder.
cfg.DisplayOnlyGroups = {
    ["us_medical"]  = true,
    ["all_medical"] = true,
}

-------------------------------------------------------------------------------
-- ACCÈS STAFF AU PALIER DE BASE
-------------------------------------------------------------------------------

-- Groupes ayant un accès GARANTI au palier de BASE (niveau 0) de TOUTES les
-- spécialités, même complètes : bypass de cfg.GlobalSpecialityLimit sur ce
-- seul palier. Les paliers supérieurs restent verrouillés par le niveau de
-- spécialité normalement — ce bypass ne donne aucun niveau, juste une place.
--
-- À PARTIR de Modérateur, PAS AVANT : Helpeur et Modérateur Junior n'ont pas
-- ce bypass.
--
-- Liste explicite alignée sur la hiérarchie lbdh_staff_ranks : à partir de
-- Modérateur (le Helpeur en est volontairement exclu).
cfg.BaseAccessGroups = {
    ["moderateur"]        = true,
    ["administrateur"]    = true,
    ["super_admin"]       = true,
    ["admin"]             = true,
    ["superadmin"]        = true,
    ["developpeur"]       = true,
}

-------------------------------------------------------------------------------
-- LIMITE GLOBALE PAR SPÉCIALITÉ
-------------------------------------------------------------------------------

-- Nombre maximum de joueurs simultanés dans une spécialité, TOUS PALIERS
-- CONFONDUS. Sans ça, une spécialité à 4 paliers offrirait 2 + 1 + 1 + 1 = 5
-- places au lieu des 2 voulues.
--
-- La limite est celle du job de PALIER 0 (son champ `max` dans jobs.lua) : elle
-- reste donc pilotée depuis jobs.lua, comme pour n'importe quel autre job.
-- Les jobs de palier sont eux passés à `max = 0` (illimité côté DarkRP) pour ne
-- pas limiter une seconde fois : c'est ce compteur global qui fait autorité.
--
-- Chaque specialityGroup étant déjà propre à un camp (us_recon vs
-- all_aufklarung), la limite est mécaniquement « par faction ».
--
-- 0 sur le job de base = illimité.
cfg.GlobalSpecialityLimit = true

-- Jobs supplémentaires à rattacher à une spécialité alors qu'ils ne portent
-- pas de `specialityGroup` dans jobs.lua. Clé = champ `command` du job.
cfg.ExtraJobMap = {
    -- ["specialite_us_assault"] = "us_recon",
}

-------------------------------------------------------------------------------
-- SONS & NOTIFICATIONS (client)
-------------------------------------------------------------------------------

-- Les annonces sont des pilules de LimuleLib v3, qui joue son propre son. Ces
-- deux sons ne servent plus que sans la lib (annonce dans le chat).
cfg.Sounds = {
    LevelUp = "garrysmod/save_load4.wav",         -- montée de niveau
    Tier    = "garrysmod/content_downloaded.wav", -- palier débloqué
}

-- Durée d'affichage de l'annonce d'une montée de niveau (secondes).
cfg.NotifDuration = 6

