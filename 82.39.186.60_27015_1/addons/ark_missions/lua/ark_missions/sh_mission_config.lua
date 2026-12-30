-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/sh_mission_config.lua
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

ARK_MISSIONS = ARK_MISSIONS or {}
ARK_MISSIONS.Config = ARK_MISSIONS.Config or {}

-- Lors d'un re-include (lua_refresh), ARK_MISSIONS.Config conserve le garde
-- client (__newindex, posé en fin de fichier au chargement précédent). On le
-- retire le temps de (re)définir les missions — sinon TOUTE nouvelle mission
-- ajoutée serait bloquée côté client (clé absente => __newindex). Le garde est
-- ré-appliqué en fin de fichier.
if CLIENT then setmetatable(ARK_MISSIONS.Config, nil) end

ARK_MISSIONS.BOARD_RESET_INTERVAL = 1200
ARK_MISSIONS.COOLDOWN_TIME = ARK_MISSIONS.BOARD_RESET_INTERVAL

ARK_MISSIONS.DEFAULT_MISSION_TIME_LIMIT_SEC = ARK_MISSIONS.BOARD_RESET_INTERVAL
ARK_MISSIONS.MAX_ACTIVE_MISSIONS = 1

ARK_MISSIONS.MISSION_BOARD_COMPLETE_DISTANCE = 420

ARK_MISSIONS.KAGE_CHEST_NAME_BY_FACTION = {
    ["Konoha"] = "Coffre Bureau Kage",
    ["Kiri"] = "Coffre Kiri",
}

ARK_MISSIONS.KAGE_CHEST_MISSION_RYO_PERCENT = 0.2

--- Les matériaux de l'ANCIENNE Forge, tels qu'ils dorment encore dans les sacs.
--- On les garde : un joueur qui en a doit pouvoir valider avec.
ARK_MISSIONS.RAW_FORGE_ITEM_IDS_HISTORIQUES = {
    "ark_ressource_bois",
    "ark_ressource_corde",
    "ark_ressource_cuivre",
    "ark_ressource_fer",
    "ark_ressource_or",
    "ark_ressource_pierre",
    "ark_ressource_plastique",
}

--- Ce que la VALIDATION compte dans le sac F4.
---
--- ELLE SE DERIVE DE LA LISTE DE PROGRESSION, elle ne se recopie pas. Les deux
--- listes étaient écrites à la main et avaient dérivé : la progression comptait
--- `branche`, `fibre_vegetale` et `seve_brute`, la validation ne les cherchait
--- pas dans le sac. Le joueur lisait « Objectif atteint », revenait au tableau,
--- et le tableau refusait — sans rien lui expliquer, puisque de son point de vue
--- il avait fait le travail.
---
--- Deux listes pour une même question finissent toujours par diverger. On n'en
--- garde qu'une, et l'autre se calcule.
ARK_MISSIONS.RAW_FORGE_ITEM_IDS = {}

local function ConstruireListeValidation()
    local vus, out = {}, {}

    -- Ce que la récolte crédite réellement, traduit dans l'espace du sac.
    if ARK_CRAFT and ARK_CRAFT.ResVersF4 then
        for _, res in ipairs(ARK_MISSIONS.RAW_HARVEST_RES_IDS or {}) do
            local f4 = ARK_CRAFT.ResVersF4(res)
            if f4 and not vus[f4] then vus[f4] = true out[#out + 1] = f4 end
        end
    end

    -- Plus l'ancienne Forge, pour ne pas invalider ce qui est déjà dans un sac.
    for _, id in ipairs(ARK_MISSIONS.RAW_FORGE_ITEM_IDS_HISTORIQUES) do
        if not vus[id] then vus[id] = true out[#out + 1] = id end
    end

    ARK_MISSIONS.RAW_FORGE_ITEM_IDS = out
    return #out
end

ARK_MISSIONS.ConstruireListeValidation = ConstruireListeValidation
-- PAS D'APPEL ICI : `RAW_HARVEST_RES_IDS` est déclarée plus bas dans ce même
-- fichier. Construire maintenant ne verrait qu'une liste vide — et le défaut
-- serait exactement celui qu'on répare, en silence.

--- Les mêmes matériaux, dans le NOUVEAU système de récolte.
---
--- LA MISSION NE CHANGE PAS DE SENS, elle change de source. Elle demandait
--- trois matériaux bruts arrachés à la carte ; elle demande toujours ça, mais
--- la nouvelle récolte crédite un compteur au lieu de poser un objet au sol —
--- et le ramassage d'objet ne se déclenche donc plus jamais.
---
--- LES DEUX LISTES COEXISTENT LE TEMPS DE LA TRANSITION. L'ancienne s'éteindra
--- avec les anciens gisements ; ce fichier est le seul endroit où l'on aura à
--- la retirer.
---
--- ON NE MET ICI QUE CE QUE LE MONDE PRODUIT. La correspondance de MIGRATION
--- des anciennes possessions et la liste de ce qui se RÉCOLTE sont deux choses
--- différentes : `corde_vegetale` remplace bien l'ancienne corde dans un
--- inventaire, mais elle se FABRIQUE (deux fibres tressées et une sève) — aucun
--- gisement n'en donne. La mettre ici, c'est écrire une ligne qui ne se
--- déclenchera jamais.
---
--- Vérifié contre `ark_recolte/sh_recolte_res.lua` :
---   gisements  fer, cuivre, etain, argent, titane, charbon, pierre, obsidienne,
---              cristal, ambre, spores_brutes, eclat_nocturne, branche,
---              seve_brute, fibre_vegetale, herbe_medicinale, fleur_de_celerite,
---              fleur_nocturne, eau_pure
---   dépouilles corne, fibre_vegetale, os, venin
---
--- Correspondance retenue, palier BRUT et RÉCOLTABLE uniquement :
---   pierre    → pierre           (gisement)
---   bois      → branche          (gisement)
---   corde     → fibre_vegetale   (gisement ET dépouille d'araignée)
---   fer       → fer              (gisement)
---   cuivre    → cuivre           (gisement)
---   plastique → seve_brute       (gisement)
---
--- L'OR N'A PAS DE GISEMENT. L'ancienne famille « or » n'a donc aucun
--- équivalent récoltable : les métaux précieux du nouveau monde sont `argent`
--- et `titane`. Les ajouter élargirait la mission au-delà de ce qu'elle
--- demandait ; c'est un choix de jeu, pas une déduction, et il reste à trancher.
ARK_MISSIONS.RAW_HARVEST_RES_IDS = {
    "branche",
    "cuivre",
    "fer",
    "fibre_vegetale",
    "pierre",
    "seve_brute",
}

-- MAINTENANT que la liste de progression existe, la liste de validation peut
-- s'en déduire.
ARK_MISSIONS.ConstruireListeValidation()

-- `ark_craft` passe avant `ark_missions` dans l'ordre alphabétique, mais on ne
-- PARIE pas dessus : si la correspondance n'était pas encore là, la liste se
-- refait une fois le monde en place.
hook.Add("InitPostEntity", "ARK_Missions_ListeValidation", function()
    ARK_MISSIONS.ConstruireListeValidation()
end)

ARK_MISSIONS.MISSION_PVP_FACTION_ELITE = "pvp_faction_elite"

ARK_MISSIONS.ObjectiveType = {
    FIND = "find",
    COLLECT = "collect",
    KILL = "kill",
    INTERACT = "interact",
    DELIVER = "deliver",
    TIME = "time",
    ETAPE = "etape",   -- une etape d'une mission de terrain (progress.etape)
}

ARK_MISSIONS.Config["recuperation_materiaux_forge"] = {
    id = "recuperation_materiaux_forge",
    mission_kind = "recuperation_forge",
    name = "Récupération de ressources",
    description = "Ramassez 3 matériaux bruts de forge sur la carte (bois, pierre, minerais, plastique, corde, or brut, etc.).\n\nRevenez au tableau des missions pour valider. Au moment de la validation, 3 unités sont prélevées dans votre sac et déposées automatiquement dans le coffre du Kage de votre village (ex. Konoha : « Coffre Bureau Kage », Kiri : « Coffre Kiri »). Comme pour toutes les missions avec une prime en Ryō, un bonus village (voir KAGE_CHEST_MISSION_RYO_PERCENT) est ajouté au même coffre, sans diminuer votre récompense.\n\nVous recevez la totalité des Ryō et de l’XP indiqués pour la mission.",
    icon = "ark_missions/mission_resources.png",
    difficulty = "Facile",

    time_est = "20 min",

    complete_at_board_only = true,
    consume_raw_forge_qty = 3,
    deposit_raw_forge_to_kage_chest = true,

    objectives = {
        {
            type = ARK_MISSIONS.ObjectiveType.COLLECT,
            description = "Ramasser 3 matériaux bruts de forge",
            item = "raw_forge",
            required = 3
        }
    },

    rewards = {
        money = 1000,
        xp = 240
    },

    validate = function(ply, progress)
        if not IsValid(ply) or not ply.ark_char_id then return false end
        if not ArkInventory then return false end
        if (progress.raw_forge_count or 0) < 3 then return false end
        local total = 0
        for _, itemId in ipairs(ARK_MISSIONS.RAW_FORGE_ITEM_IDS or {}) do
            total = total + (ArkInventory.CountItem(ply.ark_char_id, itemId) or 0)
        end
        return total >= 3
    end
}

ARK_MISSIONS.Config["pvp_faction_elite"] = {
    id = "pvp_faction_elite",
    mission_kind = "pvp_faction_elite",
    name = "Proie de la guerre (PvP)",
    description = "Disponible à partir du grade Kakunin (Kakunin, Tokubetsu Jonin, Jonin, etc.).\n\nÉliminez un joueur dont la faction est différente de la vôtre au moment où vous avez pris la mission (Konoha, Kiri, Suna, Nukenin, etc.).\n\nLa cible doit être de grade égal ou supérieur au vôtre. Validez au tableau des missions pour recevoir les récompenses.\n\nComme toute mission avec une prime en Ryō, un bonus est crédité au coffre Kage du village (ratio global), en plus de votre prime personnelle.",
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Difficile",
    grade_req = "kakunin",
    time_est = "20 min",

    complete_at_board_only = true,

    objectives = {
        {
            type = ARK_MISSIONS.ObjectiveType.KILL,
            description = "Éliminer 1 joueur d'une autre faction (que celle à la prise de quête), grade ≥ au vôtre",
            target = "pvp_rival",
            required = 1
        }
    },

    rewards = {
        money = 5000,
        xp = 1200
    },

    validate = function(ply, progress)
        return progress.pvp_kill_valid == true
    end
}

ARK_MISSIONS.Config["recuperation_materiaux_forge_2"] = {
    id = "recuperation_materiaux_forge_2",
    mission_kind = "recuperation_forge",
    name = "Récupération de ressources",
    description = ARK_MISSIONS.Config["recuperation_materiaux_forge"].description,
    icon = "ark_missions/mission_resources.png",
    difficulty = "Facile",
    time_est = "20 min",
    complete_at_board_only = true,
    consume_raw_forge_qty = 3,
    deposit_raw_forge_to_kage_chest = true,
    objectives = ARK_MISSIONS.Config["recuperation_materiaux_forge"].objectives,
    rewards = ARK_MISSIONS.Config["recuperation_materiaux_forge"].rewards,
    validate = ARK_MISSIONS.Config["recuperation_materiaux_forge"].validate
}

ARK_MISSIONS.Config["recuperation_materiaux_forge_3"] = {
    id = "recuperation_materiaux_forge_3",
    mission_kind = "recuperation_forge",
    name = "Récupération de ressources",
    description = ARK_MISSIONS.Config["recuperation_materiaux_forge"].description,
    icon = "ark_missions/mission_resources.png",
    difficulty = "Facile",
    time_est = "20 min",
    complete_at_board_only = true,
    consume_raw_forge_qty = 3,
    deposit_raw_forge_to_kage_chest = true,
    objectives = ARK_MISSIONS.Config["recuperation_materiaux_forge"].objectives,
    rewards = ARK_MISSIONS.Config["recuperation_materiaux_forge"].rewards,
    validate = ARK_MISSIONS.Config["recuperation_materiaux_forge"].validate
}

ARK_MISSIONS.Config["pvp_faction_elite_2"] = {
    id = "pvp_faction_elite_2",
    mission_kind = "pvp_faction_elite",
    name = "Proie de la guerre (PvP)",
    description = ARK_MISSIONS.Config["pvp_faction_elite"].description,
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Difficile",
    grade_req = "kakunin",
    time_est = "20 min",
    complete_at_board_only = true,
    objectives = ARK_MISSIONS.Config["pvp_faction_elite"].objectives,
    rewards = ARK_MISSIONS.Config["pvp_faction_elite"].rewards,
    validate = ARK_MISSIONS.Config["pvp_faction_elite"].validate
}

ARK_MISSIONS.Config["pvp_faction_elite_3"] = {
    id = "pvp_faction_elite_3",
    mission_kind = "pvp_faction_elite",
    name = "Proie de la guerre (PvP)",
    description = ARK_MISSIONS.Config["pvp_faction_elite"].description,
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Difficile",
    grade_req = "kakunin",
    time_est = "20 min",
    complete_at_board_only = true,
    objectives = ARK_MISSIONS.Config["pvp_faction_elite"].objectives,
    rewards = ARK_MISSIONS.Config["pvp_faction_elite"].rewards,
    validate = ARK_MISSIONS.Config["pvp_faction_elite"].validate
}

local CAPTURE_TERRITOIRE_DESC = [[Prenez cette mission au tableau, puis participez à la capture d'un drapeau : vous devez être dans la zone de capture (même rayon que les récompenses de drapeau) au moment où votre faction s'empare du point.

La mission se valide automatiquement pour vous à la capture — pas besoin de retourner au panneau. Les Ryō / XP du tableau s'ajoutent aux gains habituels du drapeau.]]

local function capture_territoire_objectives()
    return {
        {
            type = ARK_MISSIONS.ObjectiveType.KILL,
            description = "Être présent dans la zone lors de la capture d'un drapeau par votre faction",
            target = "territory_flag",
            required = 1
        }
    }
end

local function capture_territoire_rewards()
    return { money = 900, xp = 220 }
end

local function capture_territoire_validate(ply, progress)
    return progress.flag_territory_captured == true
end

ARK_MISSIONS.Config["capture_territoire_1"] = {
    id = "capture_territoire_1",
    mission_kind = "capture_territoire",
    name = "Capture de Territoire",
    description = CAPTURE_TERRITOIRE_DESC,
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Moyen",
    time_est = "Variable",
    complete_at_board_only = false,
    objectives = capture_territoire_objectives(),
    rewards = capture_territoire_rewards(),
    validate = capture_territoire_validate
}

ARK_MISSIONS.Config["capture_territoire_2"] = {
    id = "capture_territoire_2",
    mission_kind = "capture_territoire",
    name = "Capture de Territoire",
    description = CAPTURE_TERRITOIRE_DESC,
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Moyen",
    time_est = "Variable",
    complete_at_board_only = false,
    objectives = capture_territoire_objectives(),
    rewards = capture_territoire_rewards(),
    validate = capture_territoire_validate
}

ARK_MISSIONS.Config["capture_territoire_3"] = {
    id = "capture_territoire_3",
    mission_kind = "capture_territoire",
    name = "Capture de Territoire",
    description = CAPTURE_TERRITOIRE_DESC,
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Moyen",
    time_est = "Variable",
    complete_at_board_only = false,
    objectives = capture_territoire_objectives(),
    rewards = capture_territoire_rewards(),
    validate = capture_territoire_validate
}

-- ── Missions génériques à compteur ("counter") ──────────────────────────────
-- Une mission "counter" écoute UN hook serveur et incrémente un compteur jusqu'à
-- un objectif. Tout est piloté par la config : pour en ajouter une, il suffit de
-- déclarer une entrée ici (aucun code serveur supplémentaire). Le HUD lit
-- automatiquement progress[<item>_count] ; la validation au tableau et les
-- récompenses passent par le flux générique (validate + rewards).
--
-- p = { id, name, description, icon, difficulty?, grade_req?, time_est?,
--       item, target, hook, match(missionPly, ...)->add, money, xp,
--       objective_desc, chat_progress?, chat_done? }
local function MakeCounterMission(p)
    local field = p.item .. "_count"
    return {
        id           = p.id,
        mission_kind = "counter",
        -- Cle du panel d'equilibrage : `mission_<balance_key>_money/xp/target`.
        -- Le type (« counter ») est le meme pour les trois missions compteur, il
        -- ne peut pas servir de cle : c'est pour ca que leurs reglages au panel
        -- ne s'appliquaient jamais.
        balance_key  = p.balance_key or (tostring(p.id):gsub("_%d+$", "")),
        name         = p.name,
        description  = p.description,
        icon         = p.icon,
        difficulty   = p.difficulty or "Facile",
        grade_req    = p.grade_req,
        time_est     = p.time_est or "20 min",
        complete_at_board_only = true,
        counter = {
            field         = field,
            target        = p.target,
            hook          = p.hook,
            match         = p.match,
            -- Second écouteur facultatif, le temps qu'un ancien système soit
            -- remplacé. Les deux passent par la même fonction de progression.
            hook2         = p.hook2,
            match2        = p.match2,
            chat_progress = p.chat_progress,
            chat_done     = p.chat_done,
        },
        objectives = {
            {
                type = ARK_MISSIONS.ObjectiveType.COLLECT,
                description = p.objective_desc or p.name,
                item = p.item,
                required = p.target,
            },
        },
        rewards = { money = p.money, xp = p.xp },
        validate = function(_, progress)
            return (tonumber(progress and progress[field]) or 0) >= p.target
        end,
    }
end

-- Forgeron : forger N objets à la forge.
ARK_MISSIONS.Config["forge_craft_1"] = MakeCounterMission({
    id = "forge_craft_1",
    name = "Commande de la forge",
    description = "Forgez 3 objets à la forge (équipements, ressources améliorées, armes...).\n\nChaque objet réussi à la forge compte. Revenez au tableau des missions pour valider et toucher vos récompenses.",
    icon = "ark_missions/mission_resources.png",
    difficulty = "Facile",
    item = "forge_craft", target = 3,
    -- ── L'ANCIENNE FORGE ────────────────────────────────────────────────────
    hook = "ARK_ForgeCraftSuccess",
    match = function(missionPly, craftPly, recipeKey, recipeName, ok)
        return (craftPly == missionPly and ok == true) and 1 or 0
    end,

    -- ── LA NOUVELLE ─────────────────────────────────────────────────────────
    --
    --  `ARK_Craft_Confirme` n'est émis qu'APRÈS une livraison confirmée : une
    --  combinaison inconnue, un manque de ressources, un tirage perdu ou un
    --  refus technique sortent tous avant. Il n'y a donc rien à filtrer ici de
    --  ce côté-là.
    --
    --  CE QU'IL FAUT FILTRER, en revanche, c'est le POSTE : la mission demande
    --  de forger, pas de fabriquer. Un objet sorti de l'Atelier ou de
    --  l'Alchimie ne compte pas.
    hook2 = "ARK_Craft_Confirme",
    match2 = function(missionPly, info)
        if not istable(info) then return 0 end
        if info.joueur ~= missionPly then return 0 end
        if info.poste ~= "forge" then return 0 end
        return 1
    end,
    objective_desc = "Forger 3 objets à la forge",
    chat_progress = "🔨 Objet forgé (%d/%d). Validez au tableau une fois l'objectif atteint.",
    chat_done = "✅ Objectif forge atteint. Retournez au tableau des missions pour valider.",
    money = 1500, xp = 250,
})

-- Entraînement ninja : lancer N jutsus.
ARK_MISSIONS.Config["jutsu_train_1"] = MakeCounterMission({
    id = "jutsu_train_1",
    name = "Entraînement ninja",
    description = "Perfectionnez votre maîtrise : lancez 15 jutsus (toutes techniques confondues).\n\nRevenez au tableau des missions pour valider et toucher vos récompenses.",
    icon = "ark_missions/mission_resources.png",
    difficulty = "Facile",
    item = "jutsu_used", target = 15,
    hook = "ARK_JutsuUsed",
    match = function(missionPly, castPly, jutsuKey)
        if castPly ~= missionPly then return 0 end
        -- exclut le taijutsu (spammable gratuitement dans le vide) + anti-spam 1s
        if type(jutsuKey) == "string" and string.match(jutsuKey, "^tai_") then return 0 end
        if (missionPly._JutsuTrainLast or 0) + 1 > CurTime() then return 0 end
        missionPly._JutsuTrainLast = CurTime()
        return 1
    end,
    objective_desc = "Lancer 15 jutsus (hors taijutsu)",
    chat_progress = "🌀 Jutsu lancé (%d/%d).",
    chat_done = "✅ Entraînement terminé. Retournez au tableau des missions pour valider.",
    money = 1000, xp = 300,
})

-- Guerrier : infliger N dégâts à des adversaires.
ARK_MISSIONS.Config["warrior_dmg_1"] = MakeCounterMission({
    id = "warrior_dmg_1",
    name = "Soif de combat",
    description = "Infligez 1500 points de dégâts à des adversaires d'un autre village (hors escouade et terrains d'entraînement).\n\nRevenez au tableau des missions pour valider et toucher vos récompenses.",
    icon = "ark_missions/mission_wolves.png",
    difficulty = "Moyen",
    item = "pvp_damage", target = 1500,
    hook = "ARK_OnPlayerDamaged",
    match = function(missionPly, target, damage, attacker)
        if attacker ~= missionPly then return 0 end
        if not IsValid(target) or not target:IsPlayer() or target == missionPly then return 0 end
        -- UN ADVERSAIRE, PAS UN PARTENAIRE. Tout degat sur un autre joueur
        -- comptait : deux amis du meme village se frappaient a tour de role sur
        -- un terrain d'entrainement et touchaient la prime a chaque creneau.
        -- Ne comptent ni un joueur du meme village, ni un membre de l'escouade,
        -- ni un coup porte sur un terrain d'entrainement.
        local fa = string.lower(missionPly:GetNWString("CharacterFaction", ""))
        local fb = string.lower(target:GetNWString("CharacterFaction", ""))
        if fa ~= "" and fa == fb then return 0 end
        if ARK_FindPlayerSquad then
            local sa = ARK_FindPlayerSquad(missionPly)
            if sa ~= nil and sa == ARK_FindPlayerSquad(target) then return 0 end
        end
        if ARK_IsInTrainingZone and (ARK_IsInTrainingZone(missionPly:GetPos()) or ARK_IsInTrainingZone(target:GetPos())) then
            return 0
        end
        return math.max(0, math.floor(tonumber(damage) or 0))
    end,
    objective_desc = "Infliger 1500 dégâts à des ennemis",
    chat_progress = nil, -- pas de spam chat à chaque coup
    chat_done = "✅ Objectif de combat atteint. Retournez au tableau des missions pour valider.",
    money = 1800, xp = 350,
})

-- ── Missions de terrain ─────────────────────────────────────────────────────
-- Une suite d'ETAPES jouees dans le monde (moteur : sv_mission_terrain.lua ;
-- balise et suivi : cl_mission_terrain.lua). Les lieux sont choisis par le
-- serveur parmi ce qui existe deja sur la carte : tableaux, bureaux de village,
-- vendeur de ramen, gisements de recolte. Aucune coordonnee ecrite ici.
--
-- Etapes disponibles :
--   ramasser { objet, ou, recherche?, qte?, texte } : l'objet est pose au lieu
--            `ou` ; avec `recherche`, seule une zone est montree jusqu'a ce
--            qu'on y entre. `qte` : mini-jeu avant de pouvoir le prendre.
--   porter   { vers, maintien?, rayon?, qte?, texte } : l'objet sur le dos
--            jusqu'au lieu `vers`, rester dedans `maintien` secondes.
--   aller    { vers, rayon?, texte } : atteindre un lieu.
--   creature { espece, ou?, texte } : un bot (ark_mission_creature) se promene
--            dans la zone `ou` ; le retrouver, l'approcher sans l'effrayer,
--            l'apprivoiser (mini-jeu) : il monte sur les epaules (objet de
--            l'etape suivante, `vivant` : il s'echappe au lieu de tomber).
--            Le recit de la mission (cfg.recit) est tire a cette etape.
-- Lieux : tableau, bureau_village, destinataire (bureau, vendeur de ramen ou
-- repere « livraison » du village du joueur ou du pays neutre, jamais d'un
-- autre village ; loin du depart), sauvage (a cote d'un gisement, loin des
-- villages), chat_zone et chat_maison (reperes du village ou du neutre, avec
-- replis automatiques). Reperes poses en jeu par le staff : /reperes.

--- Les objets qu'une mission fait porter : modeles de l'item Workshop 10
--- (decor), legers (48 et 108 triangles).
--- Porte, l'objet est dessine sur l'os du haut du dos (ARK_MISSIONS.OS_DOS),
--- par le client (entities/ark_mission_objet/cl_init.lua). Origine des deux
--- modeles : au milieu de leur base.
---   dos_recul  : unites depuis l'os, dans le sens du corps (negatif = derriere)
---   dos_z      : unites vers le haut depuis l'os
---   dos_angle  : rotation ajoutee au cap du corps (le colis tenu debout)
---   dos_hauteur: hauteur au-dessus des pieds si le modele du porteur n'a pas
---                cet os ; c'est aussi la ou le serveur accroche l'entite
ARK_MISSIONS.OS_DOS = "ValveBiped.Bip01_Spine2"
ARK_MISSIONS.OBJETS = {
    colis = {
        nom = "Colis scellé",
        modele = "models/slayn/arkaia/arkaia_sm_cmn_int_teagiftbox_01b_2/arkaia_sm_cmn_int_teagiftbox_01b_2.mdl",
        -- 13 x 24 x 6 une fois debout, plaque contre le haut du dos
        echelle = 1.2, dos_recul = -10, dos_z = 0, dos_angle = Angle(90, 0, 0), dos_hauteur = 50,
    },
    caisse = {
        nom = "Caisse de cargaison",
        modele = "models/slayn/arkaia/arkaia_sm_cmn_obj_crate_01a_2/arkaia_sm_cmn_obj_crate_01a_2.mdl",
        -- 22 x 22 x 21 : du bas des omoplates a la nuque
        echelle = 0.85, dos_recul = -15, dos_z = -8, dos_angle = Angle(0, 0, 0), dos_hauteur = 44,
    },
    -- le chat perdu, assis sur les epaules, tourne vers l'avant. VIVANT : il
    -- ne tombe pas, il s'echappe (sv_mission_terrain, T.Echapper). Pelage =
    -- peau de l'entite (recit), sequence assise posee par le client.
    chat = {
        nom = "Chat",
        modele = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl",
        echelle = 0.48, dos_recul = -3, dos_z = 7, dos_angle = Angle(0, 0, 0), dos_hauteur = 54,
        sequence = "sit", cycle = 0.35, vivant = true, vitesse = 0.92,
    },
}

--- Les rangs, comme a la Feuille : D pour les corvees, S pour ce qui engage un
--- village. C'est l'identite d'une mission au tableau (sceau, couleur) ; le
--- seul verrou reste le grade requis (grade_req).
ARK_MISSIONS.RANGS = {
    D = { ordre = 1, nom = "Rang D", couleur = Color(118, 176, 110) },
    C = { ordre = 2, nom = "Rang C", couleur = Color(86, 152, 230) },
    B = { ordre = 3, nom = "Rang B", couleur = Color(168, 120, 222) },
    A = { ordre = 4, nom = "Rang A", couleur = Color(236, 150, 60) },
    S = { ordre = 5, nom = "Rang S", couleur = Color(226, 72, 72) },
}
local RANG_PAR_DIFFICULTE = { Facile = "D", Moyen = "C", Difficile = "B" }

function ARK_MISSIONS.RangDe(cfg)
    return (cfg and (cfg.rank or RANG_PAR_DIFFICULTE[cfg.difficulty])) or "C"
end

local function MakeTerrainMission(p)
    local objectives = {}
    for i, e in ipairs(p.etapes) do
        objectives[i] = { type = ARK_MISSIONS.ObjectiveType.ETAPE, index = i, description = e.texte }
    end
    return {
        id           = p.id,
        mission_kind = "terrain",
        balance_key  = p.balance_key,
        name         = p.name,
        description  = p.description,
        client       = p.client,
        rank         = p.rank,
        difficulty   = p.difficulty or "Moyen",
        grade_req    = p.grade_req,
        time_est     = p.time_est or "15 min",
        icon         = p.icon or "ark_missions/mission_resources.png",
        -- la derniere etape valide la mission sur place : pas de retour au tableau
        complete_at_board_only = false,
        etapes       = p.etapes,
        recit        = p.recit,        -- genre de recit tire a la prise (sv_mission_recits)
        niveau_jeu   = p.niveau_jeu,   -- difficulte des mini-jeux (1-3)
        objectives   = objectives,
        rewards      = { money = p.money, xp = p.xp },
        validate = function(_, progress)
            return istable(progress) and progress.terrain_fini == true
        end,
    }
end
ARK_MISSIONS.MakeTerrainMission = MakeTerrainMission

ARK_MISSIONS.Config["colis_urgent_1"] = MakeTerrainMission({
    id = "colis_urgent_1", balance_key = "colis_urgent",
    rank = "D", difficulty = "Facile",
    name = "Colis urgent",
    client = "Le bureau des missions",
    description = "Un colis scellé attend au pied du tableau. Il doit arriver à son destinataire avant la fin du temps imparti.\n\nPrenez-le (touche d'utilisation), portez-le sur le dos jusqu'au lieu que montre la balise, puis restez sur place le temps de la remise. Les mains prises, vous ne pouvez pas lancer de jutsu, et un coup violent vous le fait lâcher.",
    time_est = "10 min",
    etapes = {
        { type = "ramasser", objet = "colis", ou = "tableau", texte = "Prendre le colis au tableau" },
        { type = "porter", vers = "destinataire", maintien = 1.5, qte = "sceau", texte = "Livrer le colis au destinataire" },
    },
    money = 900, xp = 220,
})

ARK_MISSIONS.Config["cargaison_perdue_1"] = MakeTerrainMission({
    id = "cargaison_perdue_1", balance_key = "cargaison_perdue",
    rank = "C", difficulty = "Moyen",
    name = "Cargaison perdue",
    client = "La guilde des marchands",
    description = "Une charrette de la guilde s'est renversée loin des villages, et sa caisse la plus précieuse est restée dans la nature.\n\nLa balise vous mène à la zone de recherche ; la caisse se montre quand vous êtes tout près. Forcez sa serrure, puis rapportez-la au bureau de votre village. Chargé, vous êtes ralenti, vos mains sont prises (pas de jutsu) et un coup violent vous la fait lâcher.",
    time_est = "15 min",
    etapes = {
        { type = "ramasser", objet = "caisse", ou = "sauvage", recherche = 900, qte = "crochetage", texte = "Retrouver la cargaison et forcer la caisse" },
        { type = "porter", vers = "bureau_village", maintien = 1.5, texte = "Rapporter la caisse au bureau du village" },
    },
    money = 2200, xp = 450,
})

ARK_MISSIONS.Config["chat_perdu_1"] = MakeTerrainMission({
    id = "chat_perdu_1", balance_key = "chat_perdu",
    rank = "D", difficulty = "Facile",
    name = "Le chat perdu",
    client = "Une habitante du village",
    description = "Un chat s'est encore sauvé et quelqu'un au village se fait un sang d'encre. Chaque demande est différente : le chat, son caractère, son maître et l'endroit où il se cache changent à chaque fois.\n\nRejoignez la zone où on l'a vu et écoutez : il miaule de temps en temps. Approchez-le accroupi, sans courir ni sauter, sinon il file. Tout près, utilisez-le pour l'apprivoiser : tendez-lui la friandise sans geste brusque. Il montera alors sur vos épaules ; ramenez-le chez lui. Un chat nerveux saute des bras si vous courez trop longtemps.",
    time_est = "15 min",
    recit = "chat",
    etapes = {
        { type = "creature", espece = "chat", ou = "chat_zone", texte = "Retrouver le chat et l'apprivoiser" },
        { type = "porter", objet = "chat", vers = "chat_maison", maintien = 1.5, texte = "Ramener le chat chez lui" },
    },
    money = 1200, xp = 300,
})

function ARK_MISSIONS.IsTerrainMissionId(mission_id)
    local c = mission_id and ARK_MISSIONS.Config[mission_id]
    return c ~= nil and c.mission_kind == "terrain"
end

function ARK_MISSIONS.IsCounterMissionId(mission_id)
    local c = mission_id and ARK_MISSIONS.Config[mission_id]
    return c ~= nil and c.mission_kind == "counter"
end

function ARK_MISSIONS.IsRecuperationForgeMissionId(mission_id)
    local c = mission_id and ARK_MISSIONS.Config[mission_id]
    return c ~= nil and c.mission_kind == "recuperation_forge"
end

function ARK_MISSIONS.IsPvpFactionEliteMissionId(mission_id)
    local c = mission_id and ARK_MISSIONS.Config[mission_id]
    return c ~= nil and c.mission_kind == "pvp_faction_elite"
end

function ARK_MISSIONS.IsCaptureTerritoireMissionId(mission_id)
    local c = mission_id and ARK_MISSIONS.Config[mission_id]
    return c ~= nil and c.mission_kind == "capture_territoire"
end

function ARK_MISSIONS.GetMissionConfig(mission_id)
    return ARK_MISSIONS.Config[mission_id]
end

function ARK_MISSIONS.GetAllMissions()
    return ARK_MISSIONS.Config
end

function ARK_MISSIONS.ValidateMissionID(mission_id)
    return ARK_MISSIONS.Config[mission_id] ~= nil
end

if CLIENT then
    local mt = {
        __newindex = function(t, k, v)
            error("Tentative de modification de ARK_MISSIONS.Config côté client bloquée!")
        end
    }
    setmetatable(ARK_MISSIONS.Config, mt)
end

print("[ARK MISSIONS] Configuration chargée: " .. table.Count(ARK_MISSIONS.Config) .. " missions disponibles")

