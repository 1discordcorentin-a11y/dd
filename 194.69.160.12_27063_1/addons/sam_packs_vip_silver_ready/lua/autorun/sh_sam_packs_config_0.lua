-- oink.industries
-- lua source: addons/sam_packs_vip_silver_ready/lua/autorun/sh_sam_packs_config.lua
--[[
    SAM Packs Benefits V4 - Premium Essential / Gold (+ Silver historique)
    Compatible GmodAdminSuite Job Whitelist (ex bWhitelist) 1.3.x

    - Plus de niveaux instantanes : chaque pack donne un BOOST D'XP PASSIF
      (SAM_PACKS.XPBoost), applique en continu tant que le joueur a le grade
      et coupe des qu'il le perd. Voir l'enveloppe addXP dans sv_sam_packs.lua.
    - Le salaire DarkRP est multiplie par x1.5 pour tous les packs.
    - Les whitelists des jobs sont donnees au USERGROUP (grade SAM) via GAS.
      => Tous les joueurs du grade ont la whitelist automatiquement, en continu.
]]--

SAM_PACKS = SAM_PACKS or {}

SAM_PACKS.DefaultPropLimit = 15
SAM_PACKS.SalaryMultiplier = 1.5

--==================================================================
--  BOOST D'XP PASSIF  (remplace les anciens niveaux instantanes)
--
--  Multiplicateur applique a TOUT gain d'XP (timer de jeu, achats,
--  kills...) tant que le joueur a le grade. Retire le grade => plus
--  de boost : la valeur est relue EN DIRECT a chaque gain d'XP
--  (enveloppe de Player:addXP dans sv_sam_packs.lua).
--
--  Cle = grade SAM en minuscules (ply:GetUserGroup()). On couvre les
--  noms MODERNES (essential/premium/platinum) ET HISTORIQUES
--  (premium_silver/prenium_gold), cf [[project_lbdh_premium_tiers]].
--  Plus le palier est haut, plus le boost est fort.
--==================================================================

-- Cibles pensees en "x niveau atteint", pas en x XP : la courbe de leveling
-- est cubique (level ~ racine cubique de l'XP cumulee), donc un boost x XP se
-- traduit par un boost de niveau ~= racine cubique du multiplicateur.
--   x8  XP -> x2 niveau (Essential)
--   x27 XP -> x3 niveau (Premium)
--   x64 XP -> x4 niveau (Platinum)
SAM_PACKS.XPBoost = {
    ["platinum"]       = 64,   -- Platinum : x4 le niveau du gratuit
    ["premium"]        = 27,   -- Premium (Gold) - nom moderne : x3 le niveau
    ["prenium_gold"]   = 27,   -- Premium (Gold) - grade historique
    ["essential"]      = 8,    -- Essential - nom moderne : x2 le niveau
    ["premium_silver"] = 8,    -- Essential - grade historique
}

--==================================================================
--  IMPORTANT - WhitelistJobs
--
--  Pour chaque pack tu peux lister les jobs dont le GRADE doit avoir
--  la whitelist. Tu peux ecrire :
--    - le NOM exact du job (comme dans DarkRP.createJob("...")), ou
--    - la variable TEAM_ (ex: "TEAM_US_BAR"), ou
--    - directement l'index numerique de la team.
--
--  Le pack va, pour chaque job :
--    1) ACTIVER la whitelist du job dans GAS (sinon elle ne sert a rien)
--    2) AJOUTER le grade (RankName) a la whitelist de ce job.
--
--  RankName DOIT correspondre exactement au nom du grade SAM
--  (ce que renvoie ply:GetUserGroup()), en minuscules.
--==================================================================

SAM_PACKS.Packs = {
    vip = {
        RankName = "prenium_gold",
        DisplayName = "Premium Gold",
        PropsLimit = 30,
        ChatPrefix = "[VIP]",
        ChatColor = Color(255, 205, 70),
        InfoCommands = { ["!vip"] = true, ["/vip"] = true, ["!avantagesvip"] = true },

        -- Jobs dont le grade 'prenium_gold' aura la whitelist :
        WhitelistJobs = {
            -- Specialites US (palier de base)
            "TEAM_US_SPECIALITE_MG",
            "TEAM_US_SPECIALITE_RADIOMAN",
            "TEAM_US_SPECIALITE_GRENADIER",   -- 11/10 : l'ancien Assault est retiré, le VIP garde la spécialité
            "TEAM_LBDH_US_ANTITANK_0",
            "TEAM_LBDH_US_ENGINEER_0",
            "TEAM_LBDH_US_OBSERVER",
            "TEAM_LBDH_US_MARKSMAN",
            "TEAM_LBDH_US_ARTILLERY_0",
            "TEAM_LBDH_US_FLAMETHROWER",
            -- Specialites ALL / Axis (palier de base)
            "TEAM_GER_SPECIALITE_MG",
            "TEAM_GER_SPECIALITE_FUNKER",
            "TEAM_GER_SPECIALITE_STURMTRUPPE",   -- 11/10 : idem côté Axe
            "TEAM_LBDH_ALL_PANZERJAGER_0",
            "TEAM_LBDH_ALL_PIONNIER_0",
            "TEAM_LBDH_ALL_BEOBACHTER",
            "TEAM_LBDH_ALL_SCHARFSCHUTZE",
            "TEAM_LBDH_ALL_ARTILLERIE_0",
            "TEAM_LBDH_ALL_FLAMMENWERFER",
        },

        Advantages = {
            "Boost d'XP x27 permanent (actif tant que tu as le grade)",
            "Role VIP exclusif sur Discord",
            "Acces a toutes les specialites US et ALL",
            "Acces au Dev-Blog et discussions avec l'equipe de developpement",
            "Salaire x1.5 sur tous les jobs",
            "Prefixe personnalise en jeu",
            "Limite de props augmentee : 45 props (geree par limule_propslimit)",
        }
    },

    silver = {
        RankName = "premium_silver",
        DisplayName = "Premium Silver",
        PropsLimit = 30,
        ChatPrefix = "[SILVER]",
        ChatColor = Color(190, 190, 190),
        InfoCommands = { ["!silver"] = true, ["/silver"] = true, ["!premiumsilver"] = true, ["!avantagesilver"] = true },

        -- Le Silver a les memes avantages que le Gold, MAIS cote whitelist
        -- il n'a acces qu'aux 2 specialites VIP (flamethrower + flammenwerfer).
        WhitelistJobs = {
            "TEAM_LBDH_US_FLAMETHROWER",
            "TEAM_LBDH_ALL_FLAMMENWERFER",
        },

        Advantages = {
            "Boost d'XP x8 permanent (actif tant que tu as le grade)",
            "Role exclusif sur Discord",
            "Acces aux specialites VIP : Flamethrower et Flammenwerfer",
            "Salaire x1.5 sur tous les jobs",
            "Prefixe personnalise en jeu",
            "Limite de props augmentee : 45 props (geree par limule_propslimit)",
        }
    },

    -- Premium Essential : grade SAM moderne 'essential' (assigne par la boutique
    -- Tebex). Meme palier "ESSENTIAL" que l'ancien 'premium_silver' (garde
    -- ci-dessus pour les achats historiques).
    -- ATTENTION : ce pack DOIT rester keye sur 'essential' -- le scoreboard et
    -- limule_propslimit reconnaissent deja ce grade ; c'est ici qu'il manquait,
    -- d'ou les acheteurs sans avantages ni salaire x1.5.
    essential = {
        RankName = "essential",
        DisplayName = "Premium Essential",
        PropsLimit = 45,
        ChatPrefix = "[ESSENTIAL]",
        ChatColor = Color(198, 205, 215),
        InfoCommands = { ["!essential"] = true, ["/essential"] = true, ["!avantagesessential"] = true },

        WhitelistJobs = {
            "TEAM_LBDH_US_FLAMETHROWER",
            "TEAM_LBDH_ALL_FLAMMENWERFER",
        },

        Advantages = {
            "Boost d'XP x8 permanent (actif tant que tu as le grade)",
            "Acces aux specialites : Flamethrower et Flammenwerfer",
            "Salaire x1.5 sur tous les jobs",
            "Prefixe personnalise en jeu",
            "Limite de props augmentee : 45 props (geree par limule_propslimit)",
        }
    }
}

--==================================================================
--  PREMIUM (grade SAM moderne 'premium')
--
--  La boutique Tebex donne le grade 'premium' (packs Premium 24 h et
--  Premium 1 mois), mais les avantages etaient ranges sous l'ancien nom
--  'prenium_gold' : un acheteur Premium avait le badge du TAB et le boost
--  d'XP, sans les specialites, le salaire x1.5 ni le prefixe. Meme
--  contenu que le pack historique ; seuls le grade et le prefixe changent.
--  Le pack 'vip' reste pour les grades 'prenium_gold' deja donnes.
--==================================================================

do
    local premium = table.Copy(SAM_PACKS.Packs.vip)
    premium.RankName = "premium"
    premium.DisplayName = "Premium"
    premium.ChatPrefix = "[PREMIUM]"
    premium.InfoCommands = { ["!premium"] = true, ["/premium"] = true, ["!avantagespremium"] = true }
    SAM_PACKS.Packs.premium = premium
end

--==================================================================
--  WHITELISTS SEULES (grades sans avantages de pack)
--
--  Pour un grade qui doit seulement avoir la whitelist de certains
--  jobs, sans salaire x1.5 / props / niveaux : mets-le ici et PAS
--  dans SAM_PACKS.Packs (un grade present dans Packs recoit tous les
--  avantages du pack).
--
--  Cle   = nom du grade SAM (ce que renvoie ply:GetUserGroup()), en minuscules.
--  Valeur = memes references de jobs que WhitelistJobs (nom, TEAM_ ou index).
--==================================================================

SAM_PACKS.ExtraWhitelists = {
    -- 'essential' N'EST PLUS ici : c'est desormais un PACK complet
    -- (SAM_PACKS.Packs.essential), qui applique lui-meme ses whitelists.
    -- Le remettre ici ferait un doublon inutile.
}

--==================================================================
--  STAFF : whitelist sur les spécialités de reconnaissance
--
--  Les 4 jobs recon figurent dans WhitelistJobs du pack VIP, donc leur
--  whitelist est active : sans entrée ici, un Modérateur ne peut pas
--  les prendre.
--
--  À PARTIR de Modérateur, PAS AVANT : le Helpeur en est exclu. Même
--  seuil que cfg.BaseAccessGroups de lbdh_specialites, qui laisse déjà
--  passer ces mêmes grades quand le palier de base est complet -- les
--  deux règles doivent rester alignées.
--
--  Hiérarchie lbdh_staff_ranks (noms ASCII, minuscules). La branche
--  animation n'apparaît volontairement pas.
--==================================================================

local LBDH_RECON_JOBS = {
    "TEAM_LBDH_US_OBSERVER",
    "TEAM_LBDH_US_MARKSMAN",
    "TEAM_LBDH_ALL_BEOBACHTER",
    "TEAM_LBDH_ALL_SCHARFSCHUTZE",
}

local LBDH_STAFF_FROM_MODERATEUR = {
    "moderateur",
    "administrateur",
    "super_admin",
    "admin",
    "superadmin",
    "developpeur",
}

for _, group in ipairs(LBDH_STAFF_FROM_MODERATEUR) do
    SAM_PACKS.ExtraWhitelists[group] = table.Copy(LBDH_RECON_JOBS)
end

