-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_inventory_itemdetails.lua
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

-- ═══════════════════════════════════════════════════════════════════════════
-- FICHE D'OBJET — rendu UNIQUE, partagé par toutes les surfaces
-- ═══════════════════════════════════════════════════════════════════════════
--
-- Un seul endroit décrit un objet. Le panneau de détail de l'inventaire et la
-- fiche au survol des cases de coffre appellent les mêmes fonctions : un
-- libellé corrigé ici l'est partout, et il n'existe pas deux affichages qui
-- divergent au fil des ajouts.
--
-- Les libellés de statistiques, l'ordre d'affichage, le format signé et la
-- résolution des surcharges d'équilibrage viennent de cl_inventory_menu.lua
-- (ArkInventory.StatLabelFR / StatSortOrder / FormatStatValue /
-- GetEquipStatValue) : c'est déjà ce que lit la feuille de personnage, la
-- fiche montre donc exactement les mêmes chiffres que le panneau de stats.

ArkInventory = ArkInventory or {}
ArkInventory.ItemCard = ArkInventory.ItemCard or {}

local CARD = ArkInventory.ItemCard

-- Charte ARK_UI. RNDX directement : ark_ui se charge apres ark_inventory, la
-- globale ARK_UI n'existe donc pas quand ce fichier est lu. Les polices, elles,
-- sont resolues au moment du dessin.
local RNDX = include("rndx.lua")
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- 214 et non 247 : le fond doit laisser passer le flou pose dessous par
-- FlouCadre. Au-dela de ~225 le flou ne se voit plus du tout.
local COL_FOND     = Color(19, 24, 33, 214)
local COL_BORD     = Color(44, 55, 74)
local COL_TEXTE    = Color(232, 238, 246)
local COL_GRIS     = Color(146, 160, 181)
local COL_BONUS    = Color(76, 189, 118)
local COL_MALUS    = Color(226, 84, 84)
local COL_SLOT     = Color(86, 152, 230)
local COL_OR       = Color(232, 168, 72)
-- Bleu et non orange : les remarques (plafond, objet boutique, valeurs de base)
-- tombent juste sous une ligne en COL_OR — « Valeur : 4 000 ryos », les
-- intertitres — et un orange d'alerte a 4 points de l'or ne s'en distinguait pas.
local COL_ALERTE   = Color(86, 152, 230)

-- couleurs de travail : aucun Paint n'alloue (OPTIMISATION.md)
local sc1, sc2 = Color(0, 0, 0), Color(0, 0, 0)
local function Alpha(sc, col, a)
    -- Borne obligatoire : les appelants ecrivent "150 + 105 * _hov" avec un _hov
    -- issu de Lerp(FrameTime() * 14, ...), qui depasse 1 sous 14 images/seconde.
    -- Color() bornait ses arguments, l'ecriture directe du champ non.
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, math.Clamp(a, 0, 255)
    return sc
end

local RARETE_COULEUR = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
}

local RARETE_LABEL = {
    commun     = "Commun",
    rare       = "Rare",
    epique     = "Épique",
    legendaire = "Légendaire",
}

local EMPLACEMENT_LABEL = {
    arme       = "Arme",
    main       = "Main",
    kunai      = "Kunai",
    haut       = "Haut",
    bas        = "Bas",
    gants      = "Gants",
    bottes     = "Bottes",
    vetement   = "Vêtement",
    masque     = "Masque",
    chapeau    = "Chapeau",
    collier    = "Collier",
    bague      = "Bague",
    accessoire = "Accessoire",
    sac_a_dos  = "Sac à dos",
    pet        = "Familier",
    animal     = "Animal",
}

-- Libellés des contrôles pour CC_IMMUNITY, seule entrée de cfg.stats qui n'est
-- pas un nombre mais une table de drapeaux (sv_equipment_logic.lua).
local CC_LABEL = {
    stun    = "étourdissement",
    slow    = "ralentissement",
    root    = "immobilisation",
    knockup = "projection",
    silence = "silence",
    fear    = "peur",
    bleed   = "saignement",
    burn    = "brûlure",
}

-- ── Ce que chaque statistique FAIT, en clair ───────────────────────────────
--
-- Un chiffre seul n'apprend rien : « +16 Pénétration d'armure » ne laisse pas
-- deviner que les pénétrations ne se cumulent PAS entre elles, ni que la
-- résistance aux jutsus ne sert qu'en défense. Ces textes viennent de la
-- référence des équipements du 12/08/2026, chacun revérifié contre le code
-- qui applique la statistique (sv_equipment_logic.lua, sh_ark_cc.lua,
-- sv_combat_menu.lua) — pas contre la fiche produit.
local STAT_EFFET = {
    ARMOR = "Chaque point retire 1 % des dégâts physiques subis : taijutsu, kenjutsu, mêlée, projectiles.",
    -- CHAKRA_POWER alimente ResistanceLayers.jutsu.equipment : c'est une
    -- résistance, pas un gain de puissance. Le libellé « Puissance de chakra »
    -- qu'affichaient la forge et l'hôtel des ventes poussait les lanceurs de
    -- jutsu à acheter une pièce qui ne les aide pas.
    CHAKRA_POWER = "Chaque point retire 1 % des dégâts de jutsu subis. Purement DÉFENSIF : n'augmente pas tes propres techniques.",
    VITALITY = "Points de vie maximum. Aucun plafond, et efficace contre tout, y compris les dégâts qui ignorent l'armure (brûlures, poisons).",
    CHAKRA = "Réserve de chakra maximum.",
    TENACITY = "Les étourdissements, immobilisations et contrôles subis durent durée × (1 − ténacité), plancher 0,1 s. Ne réduit PAS les ralentissements.",
    SPEED = "Vitesse de déplacement, en permanence. Se cumule avec les bonus de classe et de technique.",
    MAX_WEIGHT = "Charge maximale d'inventaire. Aucun effet en combat.",

    CRIT_CHANCE = "Chance qu'un coup parte en critique. Le jet porte sur les dégâts DÉJÀ réduits par l'armure.",
    CRIT_DAMAGE_PERCENT = "Bonus de dégâts du critique. Sans bague, un critique frappe à +50 % ; avec, c'est cette valeur qui compte.",
    ARMOR_PENETRATION = "Tes coups physiques ignorent cette part de la résistance adverse. Face aux pupilles et aux passifs, seule la source la PLUS HAUTE s'applique : ça ne s'additionne pas.",
    JUTSU_PENETRATION = "Identique pour tes jutsus. Même règle du maximum, pas du cumul.",
    EXECUTION_DAMAGE = "Dégâts bonus quand la cible est à 25 % ou moins de ses PV max. Joueur contre joueur uniquement, appliqué après les résistances.",
    LIFESTEAL = "Rend ce pourcentage des dégâts réellement infligés (après armure), sur physique comme sur jutsu. Pas sur les dégâts sur la durée.",
    DAMAGE_AMP = "Amplifie tout ce que tu infliges, physique comme jutsu.",
    BLEED_AMP = "Multiplie les dégâts des saignements que tu poses.",
    SWORD_DAMAGE = "S'ajoute aux dégâts de la lame, coups d'épée uniquement. Rien sur les jutsus. Les multiplicateurs de combo s'appliquent aussi à ce bonus : un finisher le double.",

    DODGE_CHANCE = "Chance d'annuler entièrement un coup reçu. Se combine en multiplicatif avec l'esquive des pupilles : 1 − (1−a)(1−b). Sans effet sur les dégâts sur la durée.",
    DODGE_PRECISION = "Réduit l'esquive de ta cible : esquive × (1 − précision). Strictement zéro contre un adversaire sans esquive.",
    CRIT_SUPPRESS = "Réduit à la fois la chance de critique adverse ET le bonus de dégâts de ses critiques. Inutile contre un adversaire sans critique.",
    SLOW_RESIST = "Atténue la perte de vitesse des ralentissements subis, sans les supprimer. Complémentaire de la ténacité, qui elle ne touche pas les ralentissements.",
    PASSIVE_HP_REGEN = "Rendu toutes les 5 secondes, en pourcentage des PV max : monte donc avec tes pièces de vie. Inactif pendant un KO.",
    PASSIVE_CHAKRA_REGEN = "Rendu toutes les 5 secondes, en pourcentage du chakra max. S'ajoute à la recharge naturelle.",

    ALLY_HEALING = "Amplifie les soins que tu prodigues aux AUTRES. Jamais tes soins sur toi-même, ni tes régénérations passives.",
    CAST_SPEED = "Les enchaînements de mudras se jouent plus vite : temps d'incantation ÷ (1 + bonus). Sans effet sur les techniques sans incantation.",
    COOLDOWN_REDUCTION = "Réduit le temps de recharge de tous les jutsus, appliqué au moment où la recharge est posée.",
    COOLDOWN_RESET_CHANCE = "À chaque lancement, chance que la recharge ne se déclenche pas du tout : la technique repart aussitôt. Tiré indépendamment à chaque incantation.",
    CHAKRA_EFFICIENCY = "Réduit le coût en chakra de toutes les techniques : coût × (1 − bonus).",
}

local EFFET_NATURE_DMG = "Dégâts bonus avec les jutsus de cette nature."
local EFFET_NATURE_RES = "Résistance aux jutsus de cette nature. Une valeur NÉGATIVE est une faiblesse : sur un coup de cet élément, ta résistance aux jutsus est entièrement ignorée en plus des dégâts majorés."

-- Plafonds RÉELS, relevés dans le code qui les applique et non dans la doc :
-- un joueur qui achète un T4 à 60 % de réduction de recharge doit savoir que
-- 10 points partent à la poubelle.
--   sv_equipment_logic.lua L215-246 : armure, résistance jutsu, pénétrations,
--     esquive, précision, exécution, résistance critique, incantation,
--     ralentissement, efficacité du chakra, amplification, saignement, soins
--   sv_combat_menu.lua L696 : réduction de recharge
--   sh_ark_cc.lua L128    : ténacité
--   sh_equilibrage.lua L882 : recharge instantanée
local STAT_PLAFOND = {
    ARMOR = 70, CHAKRA_POWER = 70,
    ARMOR_PENETRATION = 95, JUTSU_PENETRATION = 95,
    DODGE_CHANCE = 95, DODGE_PRECISION = 95,
    EXECUTION_DAMAGE = 200, CRIT_SUPPRESS = 90,
    CAST_SPEED = 80, SLOW_RESIST = 90, CHAKRA_EFFICIENCY = 50,
    DAMAGE_AMP = 100, BLEED_AMP = 500, ALLY_HEALING = 100,
    COOLDOWN_REDUCTION = 50, TENACITY = 70, COOLDOWN_RESET_CHANCE = 10,
}

-- Statistiques dont le plafond porte sur la SOMME de toutes les pièces portées.
-- Le signaler évite le grand classique « haut de jutsu T4 + bas de jutsu T4 »,
-- où la seconde pièce n'apporte littéralement rien.
local PLAFOND_CUMULE = { ARMOR = true, CHAKRA_POWER = true }

local function EffetStat(stat)
    local t = STAT_EFFET[stat]
    if t then return t end
    if string.sub(stat, 1, 11) == "NATURE_DMG_" then return EFFET_NATURE_DMG end
    if string.sub(stat, 1, 11) == "NATURE_RES_" then return EFFET_NATURE_RES end
    return nil
end

-- Phrase de plafond, uniquement quand elle apprend quelque chose.
local function TextePlafond(stat, valeur)
    local cap = STAT_PLAFOND[stat]
    -- 08/12 : le plafond de tenacite suit le panel (cc_tenacity_cap), comme sh_ark_cc.lua et sh_stun.lua
    if stat == "TENACITY" and ARK_E then cap = tonumber(ARK_E("cc_tenacity_cap")) or cap end
    if not cap then return nil end

    local n = tonumber(valeur) or 0
    if n > cap then
        local perdu = math.Round((n - cap) * 100) / 100
        return string.format("Plafond %d %% : les %s points au-dessus ne servent à rien.", cap, tostring(perdu))
    end
    if n == cap then
        return string.format("Atteint à lui seul le plafond de %d %%%s.", cap,
            PLAFOND_CUMULE[stat] and " — inutile d'ajouter une seconde pièce de ce type" or "")
    end
    if PLAFOND_CUMULE[stat] then
        return string.format("Plafond %d %%, toutes pièces confondues.", cap)
    end
    return nil
end

-- Polices de la charte (ark_ui). Citées par leur nom : elles sont créées par
-- ark_ui, qui se charge après cet addon, et résolues au moment du dessin. Elles
-- sont déjà mises à l'échelle et déclarées extended (★ ▼ — et •), et suivies
-- au changement de résolution : plus de polices maison à recréer ici.
-- Les statistiques restent en Small : la fiche n'a que 326 px de large, et
-- Poppins 21 y faisait tronquer les libellés bien avant leur fin.
local F_TITRE = "ArkUI_H1"      -- Chinese Rocks : nom de l'objet
local F_TEXTE = "ArkUI_Small"   -- Poppins : statistiques
local F_PETIT = "ArkUI_Small"   -- Poppins : description, explications, pied

local function Echelle()
    return math.max(0.7, ScrH() / 1080)
end

local function HauteurLigne(font)
    surface.SetFont(font)
    local _, h = surface.GetTextSize("Ay")
    return h + math.floor(2 * Echelle())
end

-- Découpe au mot : une description de 120 caractères tronquée à 52 (l'ancien
-- comportement de l'infobulle HDV) perdait la moitié du texte utile.
local function Decouper(texte, font, largeurMax)
    surface.SetFont(font)
    local lignes, courante = {}, ""
    for mot in string.gmatch(texte, "%S+") do
        local essai = (courante == "") and mot or (courante .. " " .. mot)
        local w = surface.GetTextSize(essai)
        if w > largeurMax and courante ~= "" then
            lignes[#lignes + 1] = courante
            courante = mot
        else
            courante = essai
        end
    end
    if courante ~= "" then lignes[#lignes + 1] = courante end
    return lignes
end

-- Coupe au caractère, pas à l'octet : « Pénétration » compte 11 caractères
-- pour 12 octets, et une coupe brute laisserait un demi-accent illisible.
local function Tronquer(texte, font, largeurMax)
    surface.SetFont(font)
    if surface.GetTextSize(texte) <= largeurMax then return texte end

    local chars = {}
    for c in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
        chars[#chars + 1] = c
    end

    for n = #chars - 1, 1, -1 do
        local essai = table.concat(chars, "", 1, n) .. "…"
        if surface.GetTextSize(essai) <= largeurMax then return essai end
    end
    return "…"
end

local function Nombre(v)
    v = tonumber(v) or 0
    if v == math.floor(v) then return tostring(math.floor(v)) end
    local t = string.format("%.2f", v)
    t = string.gsub(t, "0+$", "")
    t = string.gsub(t, "%.$", "")
    return t
end

local function Ryos(montant)
    if ArkHDV and ArkHDV.FormatPrice then return ArkHDV.FormatPrice(montant) end
    local t = tostring(math.floor(tonumber(montant) or 0))
    local n
    while true do
        t, n = string.gsub(t, "^(-?%d+)(%d%d%d)", "%1 %2")
        if n == 0 then break end
    end
    return t
end

-- ───────────────────────────────────────────────────────────────────────────
-- Statistiques : la valeur affichée doit être celle que le serveur applique
-- ───────────────────────────────────────────────────────────────────────────
--
-- Le serveur agrège cfg.stats PUIS écrase chaque valeur par la surcharge
-- d'équilibrage equip_<id>_<stat>_lv1 (sv_equipment_logic.lua). Lire cfg.stats
-- nu ferait donc mentir la fiche dès qu'un objet a été retouché au panel.
-- Ces surcharges sont diffusées au client (ARK_EQ_SyncValues), la fiche lit
-- donc la même table que le serveur et affiche la valeur RÉELLE.
--
-- Tant que ce blob n'est pas arrivé (quelques secondes après la connexion),
-- on ne peut PAS savoir si un objet est retouché : la fiche le dit au lieu de
-- présenter des chiffres qu'elle ne peut pas garantir.
local function EquilibrageRecu()
    return ARK_EQ ~= nil and ARK_EQ.ValuesSynced == true
end

function CARD.ValeurStat(itemID, stat, base)
    if ArkInventory.GetEquipStatValue then
        return ArkInventory.GetEquipStatValue(itemID, stat, base)
    end
    if ARK_EQ and ARK_EQ.Values then
        local o = ARK_EQ.Values["equip_" .. itemID .. "_" .. stat .. "_lv1"]
        if o ~= nil then return tonumber(o) or base end
    end
    return base
end

function CARD.LibelleStat(stat)
    local table_fr = ArkInventory.StatLabelFR
    return (table_fr and table_fr[stat]) or stat
end

function CARD.FormatStat(stat, val)
    if ArkInventory.FormatStatValue then
        return ArkInventory.FormatStatValue(stat, val)
    end
    return string.format("%+g", tonumber(val) or 0)
end

local function OrdreStat(stat)
    local ordre = ArkInventory.StatSortOrder
    return (ordre and ordre[stat]) or 999
end

local function TypeObjet(itemID, cfg)
    if (ARK_IsScrollItem and ARK_IsScrollItem(itemID)) or cfg.scroll == true or cfg.scroll_jutsu then
        return "Rouleau de technique"
    end
    if cfg.equipable then return "Équipement" end
    if cfg.consommable then return "Consommable" end
    if cfg.stackable then return "Ressource" end
    return "Objet"
end

-- ───────────────────────────────────────────────────────────────────────────
-- Construction : une passe qui produit des lignes déjà mesurées
-- ───────────────────────────────────────────────────────────────────────────
--
-- Mesure et rendu partagent la même liste : la hauteur annoncée est celle qui
-- sera dessinée, sans compte de lignes tenu à la main (le défaut de l'ancienne
-- infobulle HDV, qui recomptait ses sections dans un second endroit).

local function Ligne(fiche, texte, col, font)
    font = font or F_TEXTE
    local h = HauteurLigne(font)
    fiche.rows[#fiche.rows + 1] = { k = "texte", t = texte, col = col or COL_TEXTE, font = font, h = h }
    fiche.hauteur = fiche.hauteur + h
end

-- Libellé à gauche, valeur à droite. Le libellé cède la place à la valeur :
-- « +15 % » sans son chiffre ne veut plus rien dire, un libellé raccourci reste
-- compréhensible.
local function Paire(fiche, gauche, droite, colG, colD, font)
    font = font or F_TEXTE
    local h = HauteurLigne(font)

    surface.SetFont(font)
    local largeurValeur = surface.GetTextSize(droite)
    gauche = Tronquer(gauche, font, math.max(0, fiche.largeurTexte - largeurValeur - math.floor(14 * Echelle())))

    fiche.rows[#fiche.rows + 1] = {
        k = "paire", t = gauche, t2 = droite,
        col = colG or COL_GRIS, col2 = colD or COL_TEXTE, font = font, h = h
    }
    fiche.hauteur = fiche.hauteur + h
end

local function Espace(fiche, px)
    local h = math.floor((px or 6) * Echelle())
    fiche.rows[#fiche.rows + 1] = { k = "espace", h = h }
    fiche.hauteur = fiche.hauteur + h
end

local function Trait(fiche)
    local h = math.floor(9 * Echelle())
    fiche.rows[#fiche.rows + 1] = { k = "trait", h = h }
    fiche.hauteur = fiche.hauteur + h
end

--- Construit la fiche d'un objet.
-- @param itemID identifiant ArkItemConfig
-- @param qty quantité de la pile survolée (facultatif)
-- @param largeurTexte largeur utile en pixels, sert au découpage de la description
-- @return table fiche, ou nil si l'objet est inconnu
-- Constructeurs de lignes exposés pour les blocs supplémentaires (hôtel des
-- ventes). Ils restent la SEULE façon d'ajouter du contenu : la hauteur de la
-- fiche est cumulée à la construction, écrire dans fiche.rows à la main la
-- décalerait sans que le cadre grandisse.
CARD.Ligne  = Ligne
CARD.Paire  = Paire
CARD.Espace = Espace
CARD.Trait  = Trait
CARD.Decouper = Decouper
CARD.Ryos   = Ryos
CARD.Polices  = { TITRE = F_TITRE, TEXTE = F_TEXTE, PETIT = F_PETIT }
CARD.Couleurs = {
    TEXTE = COL_TEXTE, GRIS = COL_GRIS, BONUS = COL_BONUS, MALUS = COL_MALUS,
    SLOT = COL_SLOT, OR = COL_OR, ALERTE = COL_ALERTE,
}

-- @param extras fonction(fiche, CARD) facultative, appelée en fin de fiche
function CARD.Construire(itemID, qty, largeurTexte, extras)
    if not itemID or itemID == "" then return nil end
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if not cfg then return nil end

    qty = math.max(1, math.floor(tonumber(qty) or 1))
    largeurTexte = largeurTexte or (280 * Echelle())

    local rarete = cfg.rarity or "commun"
    local couleur = RARETE_COULEUR[rarete] or COL_GRIS

    local fiche = {
        itemID = itemID,
        rows = {},
        hauteur = 0,
        couleur = couleur,
        largeurTexte = largeurTexte,
    }

    Ligne(fiche, Tronquer(cfg.name or itemID, F_TITRE, largeurTexte), couleur, F_TITRE)

    local sousTitre = (RARETE_LABEL[rarete] or rarete) .. "  •  " .. TypeObjet(itemID, cfg)
    Ligne(fiche, sousTitre, Color(couleur.r, couleur.g, couleur.b, 170), F_PETIT)

    if cfg.description and cfg.description ~= "" then
        Espace(fiche, 5)
        for _, l in ipairs(Decouper(cfg.description, F_PETIT, largeurTexte)) do
            Ligne(fiche, l, COL_GRIS, F_PETIT)
        end
    end

    -- Destination du matériau, déduite côté serveur des vraies recettes. On
    -- ne l'ajoute ni à `cfg.description` ni au registre : plusieurs systèmes
    -- régénèrent ces descriptions et finiraient par l'écraser ou la doubler.
    local utilisation = ARK_CRAFT and ARK_CRAFT.LigneUtilisations
        and ARK_CRAFT.LigneUtilisations(itemID)
    if utilisation then
        Espace(fiche, 5)
        for _, l in ipairs(Decouper(utilisation, F_PETIT, largeurTexte)) do
            Ligne(fiche, l, COL_OR, F_PETIT)
        end
    end

    if cfg.equipable then
        Espace(fiche, 5)
        Paire(fiche, "Emplacement", EMPLACEMENT_LABEL[cfg.equipable] or cfg.equipable, COL_GRIS, COL_SLOT)
    end

    -- ── Statistiques ───────────────────────────────────────────────────────
    local stats, immunites = {}, nil
    for stat, brut in pairs(cfg.stats or {}) do
        if stat == "CC_IMMUNITY" then
            if istable(brut) then
                for cc, actif in pairs(brut) do
                    if actif then
                        immunites = immunites or {}
                        immunites[#immunites + 1] = CC_LABEL[cc] or tostring(cc)
                    end
                end
            end
        elseif type(brut) == "number" then
            local valeur = tonumber(CARD.ValeurStat(itemID, stat, brut)) or brut
            if valeur ~= 0 then
                stats[#stats + 1] = { stat = stat, valeur = valeur }
            end
        end
    end

    table.sort(stats, function(a, b)
        local oa, ob = OrdreStat(a.stat), OrdreStat(b.stat)
        if oa ~= ob then return oa < ob end
        return CARD.LibelleStat(a.stat) < CARD.LibelleStat(b.stat)
    end)

    if #stats > 0 or immunites then
        Espace(fiche, 8)
        Ligne(fiche, "STATISTIQUES", Color(COL_OR.r, COL_OR.g, COL_OR.b, 140), F_PETIT)

        for _, e in ipairs(stats) do
            Paire(fiche,
                CARD.LibelleStat(e.stat),
                CARD.FormatStat(e.stat, e.valeur),
                COL_TEXTE,
                e.valeur > 0 and COL_BONUS or COL_MALUS)
        end

        if immunites then
            table.sort(immunites)
            for _, l in ipairs(Decouper("Immunité : " .. table.concat(immunites, ", "), F_PETIT, largeurTexte)) do
                Ligne(fiche, l, COL_BONUS, F_PETIT)
            end
        end

        if not EquilibrageRecu() then
            Espace(fiche, 3)
            for _, l in ipairs(Decouper("Valeurs de base — réglages d'équilibrage pas encore reçus du serveur.", F_PETIT, largeurTexte)) do
                Ligne(fiche, l, COL_ALERTE, F_PETIT)
            end
        end
    end

    -- ── Ce que ça fait ─────────────────────────────────────────────────────
    --
    -- Le bloc précédent donne les chiffres, celui-ci dit à quoi ils servent.
    -- Sans lui, rien à l'écran n'apprend qu'une pénétration ne se cumule pas,
    -- qu'une résistance aux jutsus est défensive, ou qu'un T4 à 60 % de
    -- réduction de recharge en gaspille 10.
    local expliquees = {}
    for _, e in ipairs(stats) do
        local texte = EffetStat(e.stat)
        if texte then
            expliquees[#expliquees + 1] = {
                stat = e.stat,
                texte = texte,
                plafond = TextePlafond(e.stat, e.valeur),
            }
        end
    end

    if #expliquees > 0 then
        Espace(fiche, 8)
        Ligne(fiche, "CE QUE ÇA FAIT", Color(COL_OR.r, COL_OR.g, COL_OR.b, 140), F_PETIT)

        for i, e in ipairs(expliquees) do
            if i > 1 then Espace(fiche, 4) end
            Ligne(fiche, CARD.LibelleStat(e.stat), COL_TEXTE, F_PETIT)
            for _, l in ipairs(Decouper(e.texte, F_PETIT, largeurTexte)) do
                Ligne(fiche, l, COL_GRIS, F_PETIT)
            end
            if e.plafond then
                for _, l in ipairs(Decouper(e.plafond, F_PETIT, largeurTexte)) do
                    Ligne(fiche, l, COL_ALERTE, F_PETIT)
                end
            end
        end
    end

    -- ── Encombrement et pile ───────────────────────────────────────────────
    Trait(fiche)

    local poids = tonumber(cfg.weight) or 0
    if cfg.boutique then
        -- Le serveur compte ces objets à 0 dans le calcul de charge
        -- (sv_chest_net.lua) : afficher leur poids sans le dire serait faux.
        Paire(fiche, "Poids unitaire", Nombre(poids) .. "  (non compté)", COL_GRIS, COL_GRIS, F_PETIT)
    else
        Paire(fiche, "Poids unitaire", Nombre(poids), COL_GRIS, COL_TEXTE, F_PETIT)
        if qty > 1 then
            Paire(fiche, "Poids de la pile", Nombre(poids * qty) .. "  (x" .. qty .. ")", COL_GRIS, COL_TEXTE, F_PETIT)
        end
    end

    if ArkInventoryUtils and ArkInventoryUtils.IsStackable and ArkInventoryUtils.IsStackable(itemID) then
        Paire(fiche, "Pile", "Empilable", COL_GRIS, COL_TEXTE, F_PETIT)
    else
        Paire(fiche, "Pile", "Non empilable", COL_GRIS, COL_GRIS, F_PETIT)
    end

    if cfg.price then
        Paire(fiche, "Valeur", Ryos(cfg.price) .. " ryos", COL_GRIS, COL_OR, F_PETIT)
    end

    if cfg.boutique then
        Espace(fiche, 3)
        Ligne(fiche, "Objet boutique — ni déposé en coffre, ni détruit.", COL_ALERTE, F_PETIT)
    end

    if (ARK_IsScrollItem and ARK_IsScrollItem(itemID)) or cfg.scroll == true then
        Espace(fiche, 3)
        Ligne(fiche, "Rouleau protégé — ni jeté, ni détruit.", COL_ALERTE, F_PETIT)
    end

    -- Point d'extension : l'hôtel des ventes ajoute ici le prix demandé, le
    -- vendeur et l'expiration. Une seule fiche à maintenir plutôt qu'une
    -- seconde infobulle qui diverge au fil des ajouts.
    if isfunction(extras) then
        local ok, err = pcall(extras, fiche, CARD)
        if not ok then
            ErrorNoHalt("[ArkItemCard] bloc supplementaire : " .. tostring(err) .. "\n")
        end
    end

    return fiche
end

--- Dessine une fiche déjà construite.
function CARD.Dessiner(fiche, x, y)
    if not fiche then return end
    local y2 = y
    for _, r in ipairs(fiche.rows) do
        if r.k == "texte" then
            draw.SimpleText(r.t, r.font, x, y2, r.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        elseif r.k == "paire" then
            draw.SimpleText(r.t, r.font, x, y2, r.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(r.t2, r.font, x + fiche.largeurTexte, y2, r.col2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        elseif r.k == "trait" then
            surface.SetDrawColor(COL_BORD.r, COL_BORD.g, COL_BORD.b, 255)
            surface.DrawRect(x, y2 + math.floor(r.h / 2), fiche.largeurTexte, 1)
        end
        y2 = y2 + r.h
    end
end

-- Flou d'arrière-plan limité au cadre.
--
-- Deux détails font la différence entre du verre dépoli et une bouillie :
--  · on dessine la capture d'écran en PLEIN écran à (0,0) — ici les coordonnées
--    surface sont absolues, il n'y a pas de repère de panneau à compenser ;
--  · un ciseau restreint le tracé au cadre, sinon toute la fenêtre est floutée.
local matFlou = Material("pp/blurscreen", "noclamp smooth")

-- @param x,y   origine dans le repère de DESSIN courant
-- @param sx,sy même origine, en coordonnées ÉCRAN
--
-- Les deux coïncident dans PostRenderVGUI, où l'on dessine en absolu, mais pas
-- dans le Paint d'un panneau, où l'origine est locale. Le ciseau raisonne
-- toujours en coordonnées écran ; la capture, elle, doit être posée dans le
-- repère de dessin. Confondre les deux place le flou ailleurs que sous la fiche.
local function FlouCadre(x, y, sx, sy, w, h, force)
    if not render then return end
    render.UpdateScreenEffectTexture()
    render.SetScissorRect(sx, sy, sx + w, sy + h, true)

    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(matFlou)
    for i = 1, 3 do
        matFlou:SetFloat("$blur", (force or 6) * (i / 3))
        matFlou:Recompute()
        surface.DrawTexturedRect(x - sx, y - sy, ScrW(), ScrH())
    end

    render.SetScissorRect(0, 0, 0, 0, false)
end

--- Dessine le cadre complet (fond, liseré de rareté, contenu).
-- @param ecranX,ecranY position écran du cadre ; par défaut x,y (dessin absolu)
function CARD.DessinerCadre(fiche, x, y, largeur, hauteur, ecranX, ecranY)
    if not fiche then return end
    local s = Echelle()
    local marge = math.floor(12 * s)
    local barre = math.floor(3 * s)
    local c = fiche.couleur

    FlouCadre(x, y, ecranX or x, ecranY or y, largeur, hauteur, 6)
    RNDX.Draw(S(10), x, y, largeur, hauteur, COL_FOND)
    -- liseré de rareté : coins du bas coupés, il épouse le haut du cadre
    RNDX.Draw(S(10), x, y, largeur, barre, Alpha(sc1, c, 230), RNDX.NO_BL + RNDX.NO_BR)
    RNDX.DrawOutlined(S(10), x, y, largeur, hauteur, Alpha(sc2, c, 110), 1)

    CARD.Dessiner(fiche, x + marge, y + barre + marge)
end

--- Hauteur totale du cadre pour une fiche donnée.
function CARD.HauteurCadre(fiche)
    local s = Echelle()
    return fiche.hauteur + math.floor(3 * s) + math.floor(24 * s)
end

-- Fiche courte propre aux coffres. Elle reprend directement la composition du
-- prototype web valide : parchemin du kit, grande icone, nature de l'objet,
-- nom, quantite et rappel des deux gestes. Les autres ecrans conservent la
-- fiche sombre et detaillee ci-dessus.
local COL_COFFRE_TYPE = Color(101, 85, 53)
local COL_COFFRE_NOM  = Color(36, 34, 29)
local COL_COFFRE_INFO = Color(65, 61, 50)
local COL_COFFRE_AIDE = Color(81, 75, 62)
local MAT_COFFRE_FICHE = Material("ark_inventory/coffre/slot_select.png", "smooth mips noclamp")

-- Equivalent du border-image CSS du prototype (slice 28, bord 18). Les coins
-- gardent ainsi leur forme quand le cadre source 577x286 devient une fiche
-- verticale ; etirer le PNG entier ecraserait toute sa peinture.
local function DessinerParchemin(x, y, w, h, s)
    local bord = math.floor(18 * s)
    local u, v = 28 / 577, 28 / 286
    local x2, y2 = x + w - bord, y + h - bord
    local wc, hc = w - bord * 2, h - bord * 2

    surface.SetMaterial(MAT_COFFRE_FICHE)
    surface.DrawTexturedRectUV(x, y, bord, bord, 0, 0, u, v)
    surface.DrawTexturedRectUV(x + bord, y, wc, bord, u, 0, 1 - u, v)
    surface.DrawTexturedRectUV(x2, y, bord, bord, 1 - u, 0, 1, v)
    surface.DrawTexturedRectUV(x, y + bord, bord, hc, 0, v, u, 1 - v)
    surface.DrawTexturedRectUV(x + bord, y + bord, wc, hc, u, v, 1 - u, 1 - v)
    surface.DrawTexturedRectUV(x2, y + bord, bord, hc, 1 - u, v, 1, 1 - v)
    surface.DrawTexturedRectUV(x, y2, bord, bord, 0, 1 - v, u, 1)
    surface.DrawTexturedRectUV(x + bord, y2, wc, bord, u, 1 - v, 1 - u, 1)
    surface.DrawTexturedRectUV(x2, y2, bord, bord, 1 - u, 1 - v, 1, 1)
end

function CARD.DessinerCoffre(carte, x, y, largeur, hauteur)
    if not carte then return end
    local s = Echelle()

    surface.SetDrawColor(255, 255, 255, 255)
    DessinerParchemin(x, y, largeur, hauteur, s)

    local tailleIcone = math.floor(112 * s)
    local icone = ArkInventory_GetItemIconMaterial and ArkInventory_GetItemIconMaterial(carte.itemID)
    if icone then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(icone)
        surface.DrawTexturedRect(x + math.floor((largeur - tailleIcone) * 0.5), y + math.floor(31 * s), tailleIcone, tailleIcone)
    end

    local centre = x + largeur * 0.5
    draw.SimpleText(string.upper(carte.type), "ArkChest_Small", centre, y + math.floor(158 * s),
        COL_COFFRE_TYPE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(Tronquer(carte.nom, "ArkChest_Modal", largeur - math.floor(42 * s)),
        "ArkChest_Modal", centre, y + math.floor(184 * s), COL_COFFRE_NOM, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    surface.SetDrawColor(COL_COFFRE_TYPE)
    surface.DrawRect(centre - math.floor(23 * s), y + math.floor(236 * s), math.floor(46 * s), math.max(1, math.floor(2 * s)))

    local unite = carte.qty > 1 and " unités" or " unité"
    draw.SimpleText(tostring(carte.qty) .. unite, "ArkChest_Button", centre, y + math.floor(255 * s),
        COL_COFFRE_INFO, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    local aideY = 298
    if carte.utilisation then
        draw.SimpleText(Tronquer(carte.utilisation, "ArkChest_Small", largeur - math.floor(38 * s)),
            "ArkChest_Small", centre, y + math.floor(294 * s),
            COL_COFFRE_TYPE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        aideY = 324
    end

    draw.SimpleText("Clic pour transférer la pile", "ArkChest_Text", centre, y + math.floor(aideY * s),
        COL_COFFRE_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Maj + clic pour choisir la quantité", "ArkChest_Text", centre, y + math.floor((aideY + 30) * s),
        COL_COFFRE_AIDE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- FICHE FLOTTANTE AU SURVOL
-- ═══════════════════════════════════════════════════════════════════════════
--
-- Aucun panneau VGUI : PostRenderVGUI dessine APRÈS toutes les fenêtres, la
-- fiche passe donc au-dessus du coffre sans MakePopup (qui volerait le focus
-- clavier à la barre de recherche) et sans se faire rogner par le DScrollPanel
-- qui contient les cases.

local survol = nil

--- Affiche la fiche au survol d'une case.
-- @param source panneau survolé ; la fiche disparaît d'elle-même s'il meurt
-- @param placement "centre_coffre" reserve la colonne centrale de cet ecran
function CARD.Afficher(itemID, qty, source, extras, placement)
    local s = Echelle()
    -- 400 et non 360 : les explications de mécanique passent de quatre lignes à
    -- trois, la fiche est nettement moins haute pour la même information.
    local coffre = placement == "centre_coffre"
    local largeur = math.floor((coffre and 370 or 400) * s)
    local marge = math.floor(12 * s)

    local fiche = CARD.Construire(itemID, qty, largeur - marge * 2, extras)
    if not fiche then survol = nil return end
    local cfg = ArkItemConfig[itemID]
    local utilisation = ARK_CRAFT and ARK_CRAFT.LigneUtilisations
        and ARK_CRAFT.LigneUtilisations(itemID)

    -- On CONSERVE la position et l'opacité en cours quand la fiche change
    -- d'objet : passer d'une case à sa voisine doit faire glisser la fiche, pas
    -- la faire disparaître et réapparaître. C'est toute la différence entre un
    -- panneau qui suit la main et un panneau qui clignote.
    local ancien = survol

    survol = {
        fiche = fiche,
        source = source,
        largeur = largeur,
        hauteur = CARD.HauteurCadre(fiche),
        x = ancien and ancien.x or nil,
        y = ancien and ancien.y or nil,
        alpha = ancien and ancien.alpha or 0,
        placement = placement,
        coffre = coffre and {
            itemID = itemID,
            nom = cfg.name or itemID,
            type = TypeObjet(itemID, cfg),
            qty = math.max(1, math.floor(tonumber(qty) or 1)),
            utilisation = utilisation,
        } or nil,
    }
    if coffre then survol.hauteur = math.floor((utilisation and 402 or 376) * s) end
end

function CARD.Cacher(source)
    if source and survol and survol.source ~= source then return end
    survol = nil
end

-- Suivi souple plutôt que collé au pixel du curseur.
--
-- Une fiche rivée aux coordonnées de la souris tremble à chaque micro-mouvement
-- et saute d'un bord à l'autre dès qu'elle bute sur un bord d'écran. On vise la
-- position voulue et on s'en approche d'une fraction par image : le déplacement
-- devient continu, et le rattrapage reste imperceptible.
--
-- L'amortissement est exprimé PAR SECONDE puis converti avec FrameTime, sinon
-- la fiche serait deux fois plus lente à 30 images/s qu'à 60.
local SUIVI    = 18      -- plus grand = plus collant
local APPAREIL = 9       -- vitesse du fondu d'entrée

local function Approcher(actuel, cible, vitesse)
    if not actuel then return cible end
    local t = 1 - math.exp(-vitesse * FrameTime())
    return actuel + (cible - actuel) * t
end

-- Calcul pur, aussi employe par le banc : aucune allocation par image. Les
-- quatre dernieres valeurs decrivent le cadre du coffre en coordonnees ecran.
local function PositionSurvol(placement, largeur, hauteur, sourisX, sourisY,
    ecranW, ecranH, decalage, marge, cadreX, cadreY, cadreW, cadreH)

    local x, y
    if placement == "centre_coffre" and cadreX and cadreY and cadreW and cadreH then
        x = cadreX + math.floor((cadreW - largeur) * 0.5)
        y = cadreY + math.floor((cadreH - hauteur) * 0.5)
    else
        x = sourisX + decalage
        y = sourisY + decalage
        if x + largeur > ecranW then x = sourisX - largeur - decalage end
    end

    local xMax = math.max(marge, ecranW - largeur - marge)
    local yMax = math.max(marge, ecranH - hauteur - marge)
    x = math.max(marge, math.min(x, xMax))
    y = math.max(marge, math.min(y, yMax))
    return x, y
end
CARD.PositionSurvol = PositionSurvol

hook.Add("PostRenderVGUI", "ArkItemCard_Survol", function()
    if ArkCam and ArkCam.PropreStaff then return end   -- mode propre du staff ; la fiche suit le menu ouvert, même en écran vide (F6)
    if not survol then return end
    if survol.source ~= nil and not IsValid(survol.source) then survol = nil return end
    if not vgui.CursorVisible() then survol = nil return end

    local s = Echelle()
    local decalage = math.floor(18 * s)
    local marge = math.floor(6 * s)
    local cadreX, cadreY, cadreW, cadreH
    if survol.placement == "centre_coffre" and ArkChests and IsValid(ArkChests.Frame) then
        cadreX, cadreY = ArkChests.Frame:LocalToScreen(0, 0)
        cadreW, cadreH = ArkChests.Frame:GetSize()
    end

    -- La fiche du coffre vise son espace central. Ailleurs, elle continue de
    -- suivre le curseur et bascule à gauche quand elle atteint le bord.
    local cx, cy = PositionSurvol(survol.placement, survol.largeur, survol.hauteur,
        gui.MouseX(), gui.MouseY(), ScrW(), ScrH(), decalage, marge,
        cadreX, cadreY, cadreW, cadreH)

    survol.x = Approcher(survol.x, cx, SUIVI)
    survol.y = Approcher(survol.y, cy, SUIVI)
    survol.alpha = Approcher(survol.alpha, 1, APPAREIL)

    -- Le multiplicateur global évite d'avoir à passer une opacité à chaque
    -- primitive de la fiche : tout ce qui est dessiné entre les deux appels
    -- s'estompe ensemble, textes compris.
    surface.SetAlphaMultiplier(math.Clamp(survol.alpha, 0, 1))
    if survol.placement == "centre_coffre" then
        CARD.DessinerCoffre(survol.coffre, math.floor(survol.x), math.floor(survol.y), survol.largeur, survol.hauteur)
    else
        CARD.DessinerCadre(survol.fiche, math.floor(survol.x), math.floor(survol.y), survol.largeur, survol.hauteur)
    end
    surface.SetAlphaMultiplier(1)
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- PANNEAU DE DÉTAIL DE L'INVENTAIRE
-- ═══════════════════════════════════════════════════════════════════════════
--
-- Ce panneau existait déjà mais n'affichait que le nom et la description : son
-- Paint parcourait cfg.stats avec ipairs alors que c'est une map clé → nombre,
-- il ne rendait donc jamais une seule statistique. Il consomme désormais la
-- fiche partagée — même contenu que le survol, un seul code à maintenir.

local PANEL = {}

AccessorFunc(PANEL, "itemID", "ItemID", FORCE_STRING)

function PANEL:Init()
    local s = ArkInventoryUI and ArkInventoryUI.Scale or 1
    self:SetSize(350 * s, 500 * s)
    self.fiche = nil
end

function PANEL:SetItem(itemID)
    self:SetItemID(itemID or "")

    local marge = math.floor(12 * Echelle())
    self.fiche = CARD.Construire(itemID, 1, self:GetWide() - marge * 2)

    if not self.fiche then return end

    self:SetTall(CARD.HauteurCadre(self.fiche))

    -- Le panneau est ancre en haut a une position fixe, mais sa hauteur depend
    -- de l'objet : une piece legendaire a douze statistiques passerait sous le
    -- bord de l'ecran. On le remonte au lieu de le laisser deborder.
    local parent = self:GetParent()
    if IsValid(parent) then
        local px, py = self:GetPos()
        local yMax = parent:GetTall() - self:GetTall() - math.floor(8 * Echelle())
        if py > yMax then self:SetPos(px, math.max(0, yMax)) end
    end
end

function PANEL:Paint(w, h)
    if not self.fiche then return end
    -- Origine locale pour le dessin, position écran pour le ciseau du flou.
    local sx, sy = self:LocalToScreen(0, 0)
    CARD.DessinerCadre(self.fiche, 0, 0, w, h, sx, sy)
end

vgui.Register("ArkInventoryItemDetails", PANEL, "DPanel")

