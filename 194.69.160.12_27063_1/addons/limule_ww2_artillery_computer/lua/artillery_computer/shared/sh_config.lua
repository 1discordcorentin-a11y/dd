-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/shared/sh_config.lua
--[[ Calculateur d'Artillerie — configuration partagée.
     Source unique de vérité : pièces prises en charge, portées/dispersion,
     calibrage des cartes, densité de l'overlay tactique et libellés.

     Prise en charge des pièces : toute entité Gredwitch (gred_emp_*) dont
     l'EmplacementType est "Cannon" ou "Mortar" est acceptée — c'est exactement
     la condition sous laquelle le pack tire en cloche sur une cible calibrée
     (gred_emp_base/shared.lua, PreFire : CustomEyeTrace -> FireMortar). Les
     mitrailleuses ("MG") sont refusées : elles tirent tendu, la solution ne
     servirait à rien. Le catalogue ci-dessous couvre les pièces livrées par le
     pack Military Stuff 1 ; une pièce inconnue est classée à la volée d'après
     sa définition, sans rien avoir à ajouter ici.

     Miroir vers LimuleLib.Config.ArtilleryRanges pour rester compatible avec le
     pack Gredwitch (qui lit encore cette table) sans avoir à le modifier. ]]

ArtilleryComputer = ArtilleryComputer or {}
ArtilleryComputer.Config = ArtilleryComputer.Config or {}

local CFG = ArtilleryComputer.Config

-- ===========================================================================
-- 1. Portées par famille de pièce
--    Range      : portée maximale en mètres (= la solution à 45° d'élévation)
--    SpreadMult : rayon de dispersion = distance * SpreadMult (en unités source)
--    SpreadMin  : plancher de dispersion, en unités source
-- ===========================================================================
CFG.CannonRange = 300
CFG.MortarRange = 150

CFG.Kinds = {
    Cannon = { Range = CFG.CannonRange, SpreadMult = 0.03, SpreadMin = 400, Label = "CANON" },
    Mortar = { Range = CFG.MortarRange, SpreadMult = 0.03, SpreadMin = 400, Label = "MORTIER", IsMortar = true },
}

-- ===========================================================================
-- 2. Catalogue des pièces du pack (classe -> famille). Sert de repli quand la
--    définition de l'entité n'est pas encore disponible (ordre de chargement)
--    et documente ce qui est attendu sur le serveur.
-- ===========================================================================
CFG.Catalog = {
    -- Obusiers et canons (EmplacementType = "Cannon")
    ["gred_emp_kwk"]         = "Cannon",
    -- Pièces Panpito (forge-simfphys, série du 25/10 ; généré par integration_panpito.py)
    ["gred_emp_panpito_lefh18_105"] = "Cannon",
    ["gred_emp_panpito_lefh18_40_105"] = "Cannon",
    ["gred_emp_panpito_sk18_105"] = "Cannon",
    ["gred_emp_panpito_sfh18_150"] = "Cannon",
    ["gred_emp_panpito_sig33_150"] = "Cannon",
    ["gred_emp_panpito_grw34_81"] = "Mortar",
    ["gred_emp_panpito_nbw35_100"] = "Mortar",
    ["gred_emp_panpito_grw42_120"] = "Mortar",
    ["gred_emp_panpito_nbw41_150"] = "Cannon",
    ["gred_emp_panpito_nbw42_210"] = "Cannon",
    ["gred_emp_panpito_nbw42_300"] = "Cannon",
    ["gred_emp_panpito_m1897_75"] = "Cannon",
    ["gred_emp_panpito_m3a3_75"] = "Cannon",
    ["gred_emp_panpito_m2a1_105"] = "Cannon",
    ["gred_emp_panpito_m3_105"] = "Cannon",
    ["gred_emp_panpito_m1_114"] = "Cannon",
    ["gred_emp_panpito_m1_155"] = "Cannon",
    ["gred_emp_panpito_longtom_155"] = "Cannon",
    ["gred_emp_lbdh_long_tom_155"] = "Cannon",
    ["gred_emp_panpito_gpf_us_155"] = "Cannon",
    ["gred_emp_panpito_m2_60"] = "Mortar",
    ["gred_emp_panpito_m1_81"] = "Mortar",
    ["gred_emp_panpito_m2_107"] = "Mortar",
    ["gred_emp_panpito_rocketproj_50"] = "Cannon",
    -- Mortiers (EmplacementType = "Mortar")
}

-- Classes à ne jamais relier, même si leur définition ressemble à une pièce.
CFG.Exclude = {
    ["gred_emp_base"] = true,
    -- Antichars : tir direct seulement, jamais d'artillerie (05/11, voir lbdh_canons/sh_antichars.lua)
    ["gred_emp_panpito_pak36_37"] = true,
    ["gred_emp_panpito_pakt_47"] = true,
    ["gred_emp_panpito_pak38_50"] = true,
    ["gred_emp_panpito_pak40_75"] = true,
    ["gred_emp_panpito_pak9738_75"] = true,
    ["gred_emp_panpito_pak43_88"] = true,
    ["gred_emp_panpito_m3_37"] = true,
    ["gred_emp_panpito_m1_57"] = true,
    ["gred_emp_panpito_m5_m1_76"] = true,
    ["gred_emp_panpito_m5_m6_76"] = true,
    ["gred_emp_panpito_m1a1_90"] = true,
}

-- Réglages particuliers par classe (facultatif) : Range, SpreadMult, SpreadMin,
-- Kind ("Cannon"/"Mortar") et Label (badge affiché dans la console).
CFG.Overrides = {
    ["gred_emp_panpito_lefh18_105"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_lefh18_40_105"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_sk18_105"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_sfh18_150"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_sig33_150"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_nbw41_150"] = { Label = "LANCE-ROQUETTES" },
    ["gred_emp_panpito_nbw42_210"] = { Label = "LANCE-ROQUETTES" },
    ["gred_emp_panpito_nbw42_300"] = { Label = "LANCE-ROQUETTES" },
    ["gred_emp_panpito_m1897_75"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_m3a3_75"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_m2a1_105"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_m3_105"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_m1_114"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_m1_155"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_longtom_155"] = { Label = "OBUSIER" },
    ["gred_emp_lbdh_long_tom_155"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_gpf_us_155"] = { Label = "OBUSIER" },
    ["gred_emp_panpito_rocketproj_50"] = { Label = "LANCE-ROQUETTES" },
}

-- Nom affiché en tête de console (repli : le PrintName de l'entité sans son
-- préfixe [EMP], puis la classe nettoyée).
CFG.GunNames = {
    ["gred_emp_panpito_lefh18_105"] = "10,5 cm leFH 18",
    ["gred_emp_panpito_lefh18_40_105"] = "10,5 cm leFH 18/40",
    ["gred_emp_panpito_sk18_105"] = "10 cm sK 18",
    ["gred_emp_panpito_sfh18_150"] = "15 cm sFH 18",
    ["gred_emp_panpito_sig33_150"] = "15 cm sIG 33",
    ["gred_emp_panpito_grw34_81"] = "8 cm GrW 34",
    ["gred_emp_panpito_nbw35_100"] = "10 cm NbW 35",
    ["gred_emp_panpito_grw42_120"] = "12 cm GrW 42",
    ["gred_emp_panpito_nbw41_150"] = "15 cm Nebelwerfer 41",
    ["gred_emp_panpito_nbw42_210"] = "21 cm Nebelwerfer 42",
    ["gred_emp_panpito_nbw42_300"] = "30 cm Nebelwerfer 42",
    ["gred_emp_panpito_m1897_75"] = "75 mm M1897A4",
    ["gred_emp_panpito_m3a3_75"] = "75 mm Howitzer M3A3",
    ["gred_emp_panpito_m2a1_105"] = "105 mm Howitzer M2A1",
    ["gred_emp_panpito_m3_105"] = "105 mm Howitzer M3",
    ["gred_emp_panpito_m1_114"] = "4,5-inch Gun M1",
    ["gred_emp_panpito_m1_155"] = "155 mm Howitzer M1 (M114)",
    ["gred_emp_panpito_longtom_155"] = "155 mm Gun M1A1 « Long Tom »",
    ["gred_emp_lbdh_long_tom_155"] = "155 mm Gun M1A1 « Long Tom »",
    ["gred_emp_panpito_gpf_us_155"] = "155 mm Gun M1918 GPF",
    ["gred_emp_panpito_m2_60"] = "60 mm Mortar M2",
    ["gred_emp_panpito_m1_81"] = "81 mm Mortar M1",
    ["gred_emp_panpito_m2_107"] = "4,2-inch Mortar M2",
    ["gred_emp_panpito_rocketproj_50"] = "Projecteur de roquettes",
    ["gred_emp_kwk"]         = "5 cm KwK 39",
}

-- Anciens réglages conservés pour les scripts qui les lisaient encore.
CFG.MortarClasses = {}

-- ===========================================================================
-- 3. Registre des pièces reliées (classe -> config). Rempli à la demande.
-- ===========================================================================
CFG.ArtilleryRanges = CFG.ArtilleryRanges or {}
-- Rechargement a chaud : une classe passee dans CFG.Exclude ne doit pas rester reliee.
for class in pairs(CFG.Exclude) do CFG.ArtilleryRanges[class] = nil end
CFG.Rejected = {}

local MORTAR_WORDS = { "mortar", "mortier", "granatwerfer", "granatfwerfer" }

local function looksLikeMortar(class, name)
    local text = string.lower(class .. " " .. (name or ""))
    for _, word in ipairs(MORTAR_WORDS) do
        if text:find(word, 1, true) then return true end
    end
    return false
end

-- Famille d'une pièce : "Cannon", "Mortar" ou nil (non reliée).
-- `def` est la table de l'entité (scripted_ents) ou l'entité elle-même.
function CFG.Classify(class, def)
    if not isstring(class) or class:sub(1, 9) ~= "gred_emp_" then return nil end
    if CFG.Exclude[class] then return nil end

    local override = CFG.Overrides[class]
    if override and override.Kind then return override.Kind end

    local declared = istable(def) and def.EmplacementType
    if declared == "Cannon" or declared == "Mortar" then return declared end
    if declared == "MG" then return nil end

    if CFG.Catalog[class] then return CFG.Catalog[class] end
    if CFG.MortarClasses[class] then return "Mortar" end

    local name = istable(def) and isstring(def.PrintName) and def.PrintName or nil
    if looksLikeMortar(class, name) then return "Mortar" end

    return nil
end

local function cleanName(printName)
    if not isstring(printName) then return nil end
    local name = printName:gsub("^%s*%[EMP%]%s*", "")
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    return name ~= "" and name or nil
end

-- Relie une pièce et retourne sa config, ou nil si elle n'est pas concernée.
function CFG.Register(class, def)
    if CFG.ArtilleryRanges[class] then return CFG.ArtilleryRanges[class] end

    local kind = CFG.Classify(class, def)
    if not kind then
        if isstring(class) then CFG.Rejected[class] = true end
        return nil
    end

    local base = CFG.Kinds[kind] or CFG.Kinds.Cannon
    local config = {
        Kind       = kind,
        Range      = base.Range,
        SpreadMult = base.SpreadMult,
        SpreadMin  = base.SpreadMin,
        IsMortar   = base.IsMortar or nil,
        Label      = base.Label,
    }

    local override = CFG.Overrides[class]
    if override then
        for key, value in pairs(override) do
            if key ~= "Kind" then config[key] = value end
        end
    end

    if not CFG.GunNames[class] then
        local name = cleanName(istable(def) and def.PrintName)
        if name then CFG.GunNames[class] = name end
    end

    CFG.ArtilleryRanges[class] = config
    CFG.Rejected[class] = nil
    return config
end

-- Compatibilité : l'ancien point d'entrée ne reliait que les mortiers.
function CFG.RegisterMortar(class, def)
    return CFG.Register(class, def)
end

-- Relie toutes les pièces installées. Les tables `stored.t` ne portent pas
-- l'héritage : si la famille n'y figure pas, on résout la définition complète.
function CFG.RegisterInstalled()
    if not scripted_ents or not scripted_ents.GetList then return end
    for class, stored in pairs(scripted_ents.GetList()) do
        if isstring(class) and class:sub(1, 9) == "gred_emp_" and not CFG.ArtilleryRanges[class] then
            local def = istable(stored) and stored.t or nil
            if (not istable(def) or def.EmplacementType == nil) and scripted_ents.Get then
                def = scripted_ents.Get(class) or def
            end
            CFG.Register(class, def)
        end
    end
end

-- Exécuté dans les deux realms ; le miroir LimuleLib référence la même table.
-- Enveloppé : un abonné qui renverrait une valeur couperait InitPostEntity
-- pour tous les addons suivants.
local function registerQuietly() CFG.RegisterInstalled() end
hook.Add("InitPostEntity", "ArtilleryComputer.RegisterPieces", registerQuietly)
hook.Add("OnReloaded", "ArtilleryComputer.RegisterPieces", registerQuietly)
CFG.RegisterInstalled()

-- ===========================================================================
-- 4. Cartes calibrées (clé = nom de map en minuscules)
--    Material : matériau de la carte  ·  WorldMin/WorldMax : bornes monde
--    UV       : { u1, v1, u2, v2 } zone jouable dans l'image (0..1)
--    Une map absente de cette table bascule sur la grille tactique locale
--    centrée sur le canon (aucun calibrage nécessaire).
-- ===========================================================================
CFG.Maps = {
    ["rp_coutances"] = {
        Material = "artillery_computer/map.png",
        WorldMin = Vector(-13821, -14331, 0),
        WorldMax = Vector(14332, 14837, 0),
        UV       = { 54 / 785, 45 / 816, 718 / 785, 711 / 816 },
    },
}

-- ===========================================================================
-- 5. Densité de l'overlay tactique (le « nombre de lignes » sur la carte)
--    Baisser ces valeurs = carte plus lisible. 0 désactive complètement.
-- ===========================================================================
CFG.UI = {
    RangeRings     = 3,     -- nombre MAXIMUM d'anneaux de portée intermédiaires
    AzimuthRays    = 4,     -- nombre MAXIMUM de rayons d'azimut (canons 360°)
    AbaqueRows     = 12,    -- nombre MAXIMUM de lignes dans la table de tir
    ShowSector     = true,  -- secteur de tir rempli (remplace les rayons de bornage)
    ShowDispersion = true,  -- cercle de dispersion autour de la cible
    ShowGrid       = true,  -- grille de fond (uniquement en mode grille tactique)
    ShowCompass    = true,  -- repère nord discret
    ShowScaleBar   = true,  -- échelle graphique
    -- Vue aérienne de la map sous la grille (rendue en jeu, toutes maps ; seul
    -- le décor de la map y figure). Interrupteur « Vue aérienne » dans la barre
    -- de la carte, préférence du joueur : convar artillery_computer_aerial.
    Aerial         = true,        -- false = pas d'interrupteur, grille seule
    AerialStyle    = "couleur",   -- "couleur" ou "reco" (noir et blanc)
    AerialVeil     = 0.55,        -- voile couleur de fond sur la photo (0 à 1)
    AerialSpotlight = true,       -- secteur de tir redessiné presque sans voile
    AerialSectorVeil = 0.1,       -- voile restant dans le secteur éclairé
    ShowHUD        = true,  -- rappel de la solution calibrée à l'écran
    ShowMarker     = true,  -- marqueur au sol sur le point d'impact calibré
    DistanceSlider = false, -- curseur de distance (redondant : l'élévation et la table la pilotent)
    ShowSolutionLabels = false, -- valeurs de la solution SUR la carte (déjà lues dans les tuiles)
    SoftLines      = true,  -- traits à bords fondus (texture fabriquée à l'exécution) ; false = DrawLine brut
    -- 10/11 : les réglages de police (FontText, FontStrong, FontSmall, FontSmallMax, FontRegularMin) sont
    -- retirés. La console est dessinée avec les polices de LimuleLib v3 (UI.Font), à ses tailles sûres.
}

-- Touches. La console s'ouvre avec la touche liée à +zoom (« Suit Zoom », B par
-- défaut dans GMod : celle que Gredwitch utilisait pour ses modes de vue, que
-- l'addon neutralise sur les pièces reliées). OpenKey = repli si le bind est
-- introuvable. SightKey fait défiler le seul viseur de la pièce.
CFG.OpenBind = "+zoom"
CFG.OpenKey  = KEY_B
CFG.SightKey = KEY_H

-- ===========================================================================
-- Compat : le pack Gredwitch lit encore LimuleLib.Config.ArtilleryRanges.
-- ===========================================================================
LimuleLib = LimuleLib or {}
LimuleLib.Config = LimuleLib.Config or {}
LimuleLib.Config.ArtilleryRanges = CFG.ArtilleryRanges

