-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/shared/30_config.lua
--[[ Réglages du menu.

     Deux étages :
       1. les valeurs par défaut, ci-dessous, dans LBDH.F4.Config ;
       2. Limule.Config (id lbdh_f4), qui les surcharge, les garde dans data/limule/config/lbdh_f4.json, les applique
          à chaud et les envoie à tous les joueurs. Un superadmin règle tout en jeu : limule_menu → Menu F4 LBDH.

     Mêmes clés que l'ancien menu (LimuleLib v2). Au premier démarrage, si le nouveau fichier n'existe pas encore, les
     valeurs de data/limulelib/config/lbdh_f4.json sont reprises une fois ; l'ancien fichier n'est jamais modifié, pour
     qu'un retour à l'ancien menu ne perde rien.

     Les visuels vivent dans l'addon workshop « Military Stuff » (materials/f4/). Chemins en minuscules : un serveur
     Linux distingue la casse (6Fsj.png contre 6fsj.png a déjà affiché un damier rose). ]]--

local A = Limule.GetAddon("lbdh_f4")
local F4 = LBDH.F4

local MAT = "materials/f4/"

-- === Défauts =====================================================================================================

F4.Config = F4.Config or {}
local Config = F4.Config

Config.ServerName = "La Bataille des Haies"
Config.Year = "1944"
Config.Footer = "« Currahee. »   « Auftrag. »"

Config.ShowPlayerCounts = true
Config.ShowCurrentJob = true
Config.ShowWeapons = true
-- Secondes à garder le clic sur « Prendre ce poste ». 0 = un clic suffit.
Config.TakeHoldTime = 0.6

-- Photos floutées des écrans qui ne viennent pas d'un régiment (maquette v43). Vide = le jeu flouté.
Config.CivilBackground = MAT .. "waffen_bg.jpg"
Config.StaffBackground = MAT .. "staff_bg.png"
Config.EntitiesBackground = MAT .. "armored.png"

--[[ Décor 3D derrière le personnage de la fiche. Le personnage est à l'origine, debout sur z = 0, la caméra le regarde
     depuis +X ; X négatif = derrière lui, Y positif = à droite sur l'écran. Champ étroit (40°) : à 250 unités derrière
     lui, l'écran ne montre que ±180 unités de large. Chaque pièce = { modèle, position, angles [, skin] } ; un modèle
     absent chez le joueur est simplement ignoré. ]]--
local function piece(mdl, x, y, z, yaw, skin) return { "models/" .. mdl .. ".mdl", Vector(x, y, z), Angle(0, yaw or 0, 0), skin } end
Config.Decor = {
    -- Sol : texture de terre et sa teinte.
    Sol = "nature/dirtfloor004a",
    SolTeinte = Color(118, 110, 92),
    -- Zone visible entre la liste et la fiche : à 150 u derrière le personnage, Y de -70 à +55 ; à 300 u, -95 à +80 ;
    -- à 450 u, -120 à +100 (mesuré sur les captures du 08/11). Au-delà, c'est sous un panneau.
    Commun = {
        piece("props_foliage/ah_hedge_1024_static", -600, 0, 0, 0),
        piece("props_foliage/ah_apple_tree_single001", -500, -200, 0, 40),
        piece("props_farm/ah_round_hay_bale001", -480, 105, 34, 15),
        piece("props_farm/ah_round_hay_bale001", -520, 150, 34, 70),
    },
    US = {
        piece("props_fortifications/sandbags_line1", -250, -115, 0, 15),
        piece("props_crates/supply_crate01", -130, -75, 7, 20),
        piece("props_crates/supply_crate01", -140, -97, 7, -10),
        piece("props_crates/supply_crate01", -135, -86, 21, 35),
        piece("props_fortifications/fueldrum_pallet", -240, 80, 0, 10),
    },
    Axe = {
        piece("props_trenches/sandbags_curved", -200, -95, 3, 20),
        piece("hts/ww2ns/props/ger/ger_crate_panzerfaust_box_02", -130, -70, 0, 35),
        piece("props_fortifications/hedgehog_large1", -260, 85, 4, 0),
        piece("props_fortifications/fueldrum", -170, -90, 18, 0),
    },
    Neutre = {
        piece("props_farm/wagon01", -300, 80, 45, 30),
        piece("props_fortifications/fueldrum", -120, -55, 18, 0),
    },
    -- Pièce emblème de chaque régiment : derrière le personnage, de trois quarts, floutée par la profondeur.
    Regiments = {
        ["41st Armored Infantry Regiment (2nd Armored)"] = { piece("panpito/vehicules/m3_halftrack", -420, 10, 0, -160) },
        ["67th Armored Regiment (2nd Armored)"] = { piece("gredwitch/m4a2/m4a2", -470, 10, 0, -160) },
        ["2nd Military Police Platoon"] = { piece("jeep_willy_simf/jeep_willy_cod", -330, 30, 2, 60), piece("props_carentan/roadsign_carentan", -170, 65, 39, 10) },
        ["USAAF – IX Tactical Air Command"] = { piece("panpito/vehicules/cckw_fuel", -440, 10, 0, -160), piece("props_fortifications/fueldrum_pallet", -210, 60, 0, -20) },
        ["37. Panzergrenadier-Regiment"] = { piece("panpito/vehicules/sdkfz251c", -420, 10, 0, -160) },
        ["17. Panzer-Abteilung"] = { piece("gredwitch/panzer_iv_f1/pziv_f2", -470, 10, 0, -160) },
        ["Feldgendarmerie-Kompanie 17"] = { piece("panpito/vehicules/kubelwagen", -380, 20, 0, -150), piece("props_trenches/belgiangate01", -250, -80, 0, 25) },
        ["Luftwaffe – Luftflotte 3"] = { piece("props_fortifications/flak38", -330, 10, 0, -35), piece("props_fortifications/fueldrum_pallet", -210, 60, 0, 15) },
    },
}

-- Kit d'une spécialité dans la fiche : effets personnels que tous les postes reçoivent, tus pour laisser la place à
-- ce qui distingue la spécialité.
Config.KitHidden = {
    ["weapon_ciga"] = true,
}

-- Noms des pièces absentes du catalogue de limule_kits (le catalogue passe avant ; le PrintName de l'arme en dernier).
Config.KitNames = {
    ["weapon-tel35-mine"] = "Tellermine 35",
    ["weapon-m1a1-mine"] = "Mine antichar M1A1",
    ["wep_radio_usa_ww2"] = "Radio portative",
}

Config.Blur = true
Config.Transitions = "Complètes"
Config.Sounds = true

-- Diaporama des camps : les posings du serveur défilent derrière chaque camp (Military Stuff, materials/f4/). Une
-- image introuvable est ignorée ; un camp sans aucune image garde son fond fixe.
Config.SlideDuration = 5
Config.SlideFade = 1.2
Config.SlideZoom = true
Config.SlideFreezeOnHover = false

-- Sons : déjà montés sur le serveur (lbdh/ vient de Military Stuff, limshared/ui/ de Shared LBDH). Aucun son de survol,
-- c'est lui qui rendait l'ancien menu fatigant.
Config.SoundOpen = "limshared/ui/transition_up.wav"
Config.SoundClose = "limshared/ui/transition_down.wav"
Config.SoundSelect = "limshared/ui/tap_01.wav"
Config.SoundConfirm = "limshared/ui/select.wav"
Config.SoundDenied = "limshared/ui/disabled.wav"
Config.SoundRegiment = "limshared/ui/swipe_02.wav"

-- Coupe la transmission radio d'un camp après N secondes (0 = jusqu'au bout), et son volume (0 à 1).
Config.SoundSideMaxTime = 0
Config.SoundSideVolume = 0.3

-- Multiplie les textes propres au menu (titres, cartes, fiche). 1 = taille de référence.
Config.TextScale = 1

-- Permission de l'onglet Staff : même nom que dans l'ancien menu, pour garder les rangs déjà réglés dans SAM.
Config.StaffPermission = "lbdh.f4.staff"

-- Arme du personnage de la fiche, poste par poste : { [nom exact du job] = classe, ou "aucune" }. Un poste absent
-- suit la règle automatique (client/30_weapon.lua). Réglé en jeu par la liste « Arme du personnage ».
Config.CharacterWeapons = {}

-- === Camps =======================================================================================================

Config.Sides = {
    US = {
        id = "US",
        label = "Alliés",
        title = "ALLIÉS",
        subtitle = "Western Front · 1944",
        background = MAT .. "allies.png",
        logo = MAT .. "logo_allies.png",
        sound = "lbdh/us_radio_squad.wav",
        slides = {
            MAT .. "backgrounds/us_41st.jpg",
            MAT .. "backgrounds/us_convoi.jpg",
            MAT .. "backgrounds/us_sherman.jpg",
            MAT .. "backgrounds/us_teatime.jpg",
            MAT .. "backgrounds/us_tankiste.jpg",
            MAT .. "backgrounds/us_resistants.jpg",
        },
        tint = Color(93, 106, 62),
        order = 1,
    },
    ALL = {
        id = "ALL",
        label = "Axe",
        title = "AXE",
        subtitle = "Westfront · 1944",
        background = MAT .. "axis.png",
        logo = MAT .. "logo_axis.png",
        sound = "lbdh/german_radio_squad.wav",
        slides = {
            MAT .. "backgrounds/all_marche.jpg",
            MAT .. "backgrounds/all_tiger.jpg",
            MAT .. "backgrounds/all_panzergrenadiers.jpg",
            MAT .. "backgrounds/all_pont.jpg",
            MAT .. "backgrounds/all_denmark.jpg",
        },
        tint = Color(142, 64, 52),
        order = 2,
    },
}

Config.SideOrder = { "US", "ALL" }

--[[ Régiments : purement cosmétique (nom affiché, image de carte, insigne, ordre). La LISTE des régiments est déduite
     des jobs réellement enregistrés (client/10_data.lua) : un régiment absent d'ici s'affiche quand même, avec son nom
     brut ; un régiment présent ici mais sans job ne s'affiche pas. ]]--

Config.Regiments = {
    ["41st Armored Infantry Regiment (2nd Armored)"] = {
        display = "41st Infantry Regiment",
        corps = "US Army",
        background = MAT .. "airborne_bg.png",
        logo = MAT .. "41st.png",
        order = 1,
    },
    ["67th Armored Regiment (2nd Armored)"] = {
        display = "67th Armored Regiment",
        corps = "US Army",
        background = MAT .. "armored.png",
        logo = MAT .. "67th.png",
        order = 2,
    },
    ["2nd Military Police Platoon"] = {
        display = "2nd Military Police Platoon",
        corps = "US Army",
        background = MAT .. "militarypolice.jpg",
        logo = MAT .. "mp_logo.png",
        order = 3,
    },
    -- Des P-47 du 50th Fighter Group (IX TAC) garés dans le bocage normand : photo USAAF d'époque, domaine public.
    ["USAAF – IX Tactical Air Command"] = {
        display = "IX Tactical Air Command",
        corps = "US Army Air Forces",
        background = MAT .. "usaaf.jpg",
        logo = MAT .. "logo_allies.png",
        order = 4,
    },

    ["37. Panzergrenadier-Regiment"] = {
        display = "37. Panzergrenadier-Regiment",
        corps = "Waffen-SS",
        background = MAT .. "17ss.png",
        logo = MAT .. "ss.png",
        order = 1,
    },
    ["17. Panzer-Abteilung"] = {
        display = "17. Panzer-Abteilung",
        corps = "Waffen-SS",
        background = MAT .. "panzer.png",
        logo = MAT .. "ss.png",
        order = 2,
    },
    ["Feldgendarmerie-Kompanie 17"] = {
        display = "Feldgendarmerie-Kompanie 17",
        corps = "Waffen-SS",
        background = MAT .. "feld.jpg",
        logo = MAT .. "feld_logo.png",
        order = 3,
    },
    -- Les Fallschirmjäger étaient une arme de la Luftwaffe : leur photo illustre la Luftflotte.
    ["Luftwaffe – Luftflotte 3"] = {
        display = "Luftflotte 3",
        corps = "Luftwaffe",
        background = MAT .. "fsm.png",
        logo = MAT .. "logo_axis.png",
        order = 4,
    },

    -- Régiments parachutistes retirés du serveur : si leurs jobs reviennent, leurs visuels sont prêts.
    ["506th PIR (101st Airborne)"] = {
        display = "506th Parachute Infantry Regiment",
        corps = "US Army",
        background = MAT .. "airborne.png",
        logo = MAT .. "506th.png",
        order = 5,
    },
    ["8. Fallschirmjäger Regiment"] = {
        display = "8. Fallschirmjäger-Regiment",
        corps = "Luftwaffe",
        background = MAT .. "fsm.png",
        logo = MAT .. "6fsj.png",
        order = 5,
    },
}

-- Photo des défauts AVANT que la config sauvegardée ne s'applique : une liste sauvegardée en jeu SURCHARGE ces
-- défauts champ par champ au lieu de les remplacer (sinon un régiment ajouté dans le code disparaîtrait).
local DEFAULT_REGIMENTS = {}

for regiment, info in pairs(Config.Regiments) do
    local copy = {}
    for key, value in pairs(info) do copy[key] = value end
    DEFAULT_REGIMENTS[regiment] = copy
end

-- Groupes de l'onglet Civil : les métiers d'une même catégorie DarkRP se rangent dans un groupe dépliant. Une
-- catégorie absente reste à plat dans la liste.
Config.CivilGroups = {
    ["Clergé"] = {
        title = "Clergé",
        icon = "materials/f4/grades/clerge.png",
        order = 1,
    },
}

-- Nom affiché d'une spécialité, par specialityGroup. Sans entrée, c'est le specialityTitle du job. Ne renomme rien :
-- specialityTitle sert aussi à lbdh_specialites et à la limite de props.
Config.SpecialityTitles = {
    us_medical = "Service de santé",
    us_engineer = "Génie",
    us_recon = "Reconnaissance",
    us_artillery = "Artillerie",
    us_flamethrower = "Lance-flammes",

    all_pionnier = "Pionnier",
    all_artillerie = "Artillerie",
}

--[[ Entités : QUI peut acheter une entité DarkRP, par sa commande d'achat (le champ `cmd` de DarkRP.createEntity).
       scope    = "all"       tout le monde
                  "tier"      à partir d'un tier de grade, tous régiments
                  "regiment"  tous les grades de certains régiments
                  "both"      ce tier de grade, dans ces régiments
       minTier  = tier plancher (« Sous-Officiers » = sous-officiers ET officiers)
       civil    = les métiers civils aussi, en plus du scope ]]--

Config.Entities = {
    { name = "Table stratégique", cmd = "buystrategy", price = 500, scope = "tier", minTier = F4.Tiers.NCO },
    { name = "Caisse de munitions", cmd = "ammocrate", price = 1500, scope = "tier", minTier = F4.Tiers.NCO },
    { name = "Coffre officier", cmd = "officerchest", price = 5000, scope = "tier", minTier = F4.Tiers.OFFICER },
    {
        name = "Radio de commandement", cmd = "commandradio", price = 2000, scope = "both", minTier = F4.Tiers.NCO,
        regiments = { "41st Armored Infantry Regiment (2nd Armored)", "67th Armored Regiment (2nd Armored)" },
    },
    {
        name = "Computer", cmd = "computer", price = 500, scope = "regiment",
        regiments = { "41st Armored Infantry Regiment (2nd Armored)", "67th Armored Regiment (2nd Armored)" },
    },
    -- Postes radio d'ambiance (content_pr_lbdh) : musique d'époque, dès Hommes du rang, et aux métiers civils.
    { name = "Poste radio allemand", cmd = "buyradioallemand", price = 250, scope = "tier", minTier = F4.Tiers.ENLISTED, civil = true },
    { name = "Poste radio anglais", cmd = "buyradioanglais", price = 250, scope = "tier", minTier = F4.Tiers.ENLISTED, civil = true },
    { name = "Poste radio français", cmd = "buyradiofrancais", price = 250, scope = "tier", minTier = F4.Tiers.ENLISTED, civil = true },
    -- Poste radio fixe (celui du génie) : polices militaires des deux camps, tous grades.
    {
        name = "Poste radio fixe", cmd = "buyradiofixe", price = 250, scope = "regiment",
        regiments = { "Feldgendarmerie-Kompanie 17", "2nd Military Police Platoon" },
    },
    { name = "Big book", cmd = "bigbook", price = 7500, scope = "tier", minTier = F4.Tiers.OFFICER },
    { name = "Medium book", cmd = "mediumbook", price = 3000, scope = "tier", minTier = F4.Tiers.OFFICER },
    { name = "Small book", cmd = "smallbook", price = 750, scope = "tier", minTier = F4.Tiers.NCO },
}

-- Même filet que DEFAULT_REGIMENTS, par commande d'achat.
local DEFAULT_ENTITIES = table.Copy(Config.Entities)

-- === Accès aux entités ===========================================================================================

-- Tiers concernés par un plancher : « Sous-Officiers » vise aussi les officiers.
local function tiersFrom(minTier)
    local floor = F4.TierRank(F4.NormalizeTier(minTier) or F4.Tiers.OFFICER)
    local tiers = {}

    for _, tier in ipairs(F4.TierList) do
        if F4.TierRank(tier) >= floor then table.insert(tiers, tier) end
    end

    return tiers
end

-- Traduit une entrée de config en règle lisible par F4.PlayerCanUseEntity.
function F4.BuildRule(entry)
    if not istable(entry) then return nil end

    local rule = {
        name = entry.name,
        cmd = entry.cmd,
        price = entry.price,
        failMsg = entry.failMsg,
    }

    local scope = entry.scope or "all"

    if scope == "all" then
        rule.universal = true
    elseif scope == "tier" then
        rule.allowedRankTiers = tiersFrom(entry.minTier)
    elseif scope == "regiment" then
        rule.allowedRegiments = table.Copy(entry.regiments or {})
    elseif scope == "both" then
        local tiers = tiersFrom(entry.minTier)
        rule.allowedRegimentTiers = {}

        for _, regiment in ipairs(entry.regiments or {}) do
            table.insert(rule.allowedRegimentTiers, { regiment = regiment, tiers = tiers })
        end
    end

    -- Indépendant du scope : les métiers civils s'ajoutent à la population visée.
    if entry.civil then
        rule.allowedCivil = true
    end

    return rule
end

-- Règles compilées, reconstruites à chaque application de config.
F4.Rules = F4.Rules or {}

local function rebuildRules()
    local rules = {}

    for _, entry in ipairs(Config.Entities or {}) do
        if entry.cmd and entry.cmd ~= "" then
            rules[entry.cmd] = F4.BuildRule(entry)
        end
    end

    F4.Rules = rules
end

function F4.GetRule(cmd)
    if not cmd then return nil end
    return F4.Rules[cmd]
end

function F4.GetEntityRule(cmd)
    return F4.GetRule(cmd)
end

-- === Aides d'affichage ===========================================================================================

function F4.GetRegimentInfo(regiment)
    return Config.Regiments[regiment or ""]
end

function F4.RegimentDisplayName(regiment)
    local info = F4.GetRegimentInfo(regiment)
    if info and info.display and info.display ~= "" then return info.display end
    return tostring(regiment or "")
end

function F4.GetSideInfo(side)
    return Config.Sides[side or ""]
end

function F4.GetCivilGroupInfo(category)
    return Config.CivilGroups[category or ""]
end

function F4.SpecialityTitle(groupID, fallback)
    return Config.SpecialityTitles[tostring(groupID or "")] or fallback
end

function F4.SideLabel(side)
    local info = F4.GetSideInfo(side)
    if info then return info.label end
    return tostring(side or "")
end

-- Arme réglée pour un job : classe, false pour « aucune », nil si le poste suit la règle automatique.
function F4.ConfiguredWeapon(jobName)
    local key = F4.Fold(F4.CleanJobName(jobName))
    local value = Config.CharacterWeapons[key]
    if value == nil then return nil end
    return value
end

-- === Application =================================================================================================

local function nonEmpty(v) return isstring(v) and v ~= "" end

-- Recopie les valeurs reçues dans les tables Lua. Doit MUTER Config, pas la remplacer : d'autres fichiers en gardent
-- la référence.
local function applyConfig(cfg)
    Config.ServerName = cfg.ServerName
    Config.Year = cfg.Year
    Config.Footer = cfg.Footer

    Config.ShowPlayerCounts = cfg.ShowPlayerCounts
    Config.ShowCurrentJob = cfg.ShowCurrentJob
    Config.ShowWeapons = cfg.ShowWeapons
    Config.TakeHoldTime = cfg.TakeHoldTime
    Config.TextScale = cfg.TextScale

    Config.Blur = cfg.Blur
    Config.Transitions = cfg.Transitions
    Config.Sounds = cfg.Sounds

    Config.SoundOpen = cfg.SoundOpen
    Config.SoundClose = cfg.SoundClose
    Config.SoundSelect = cfg.SoundSelect
    Config.SoundConfirm = cfg.SoundConfirm
    Config.SoundDenied = cfg.SoundDenied
    Config.SoundRegiment = cfg.SoundRegiment
    Config.SoundSideMaxTime = cfg.SoundSideMaxTime
    Config.SoundSideVolume = cfg.SoundSideVolume

    Config.SlideDuration = cfg.SlideDuration
    Config.SlideFade = cfg.SlideFade
    Config.SlideZoom = cfg.SlideZoom
    Config.SlideFreezeOnHover = cfg.SlideFreezeOnHover

    local US, ALL = Config.Sides.US, Config.Sides.ALL
    US.title, US.subtitle, US.background, US.logo, US.sound = cfg.AlliesTitle, cfg.AlliesSubtitle, cfg.AlliesBackground, cfg.AlliesLogo, cfg.AlliesSound
    ALL.title, ALL.subtitle, ALL.background, ALL.logo, ALL.sound = cfg.AxisTitle, cfg.AxisSubtitle, cfg.AxisBackground, cfg.AxisLogo, cfg.AxisSound
    -- Une liste vidée en jeu revient au fond fixe : c'est un choix, on ne la remplace pas par le défaut.
    if istable(cfg.AlliesSlides) then US.slides = cfg.AlliesSlides end
    if istable(cfg.AxisSlides) then ALL.slides = cfg.AxisSlides end

    -- Régiments : défauts du code, puis la sauvegarde champ par champ (un champ vide retombe sur le défaut).
    local regiments = {}
    for regiment, info in pairs(DEFAULT_REGIMENTS) do
        local copy = {}
        for key, value in pairs(info) do copy[key] = value end
        regiments[regiment] = copy
    end
    for _, entry in ipairs(cfg.Regiments or {}) do
        if nonEmpty(entry.regiment) then
            local merged = regiments[entry.regiment] or {}
            regiments[entry.regiment] = merged
            for _, key in ipairs({ "display", "corps", "background", "logo", "sound" }) do
                if nonEmpty(entry[key]) then merged[key] = entry[key] end
            end
            if tonumber(entry.order) then merged.order = tonumber(entry.order) end
        end
    end
    -- Toujours une table neuve remplie dans l'ancienne : les écrans gardent la référence de Config.Regiments.
    for k in pairs(Config.Regiments) do Config.Regiments[k] = nil end
    for k, v in pairs(regiments) do Config.Regiments[k] = v end

    -- Entités : défauts d'abord, sauvegarde par-dessus, indexée par commande d'achat. Une règle absente de la
    -- sauvegarde (ajoutée dans le code depuis) reste en place ; une règle créée en jeu est gardée.
    local entities, byCmd = {}, {}
    for _, entry in ipairs(DEFAULT_ENTITIES) do
        local copy = table.Copy(entry)
        table.insert(entities, copy)
        byCmd[copy.cmd] = copy
    end
    for _, entry in ipairs(cfg.Entities or {}) do
        if nonEmpty(entry.cmd) then
            local target = byCmd[entry.cmd]
            if not target then
                target = { cmd = entry.cmd }
                byCmd[entry.cmd] = target
                table.insert(entities, target)
            end
            if nonEmpty(entry.name) then target.name = entry.name end
            if entry.price ~= nil then target.price = entry.price end
            if nonEmpty(entry.scope) then target.scope = entry.scope end
            if nonEmpty(entry.minTier) then target.minTier = entry.minTier end
            if istable(entry.regiments) and #entry.regiments > 0 then target.regiments = entry.regiments end
            if entry.civil ~= nil then target.civil = entry.civil == true end
        end
    end
    Config.Entities = entities

    -- Arme du personnage : clé = nom du job ramené à sa forme de comparaison (insignes, accents, espaces).
    local weapons = {}
    for _, entry in ipairs(cfg.CharacterWeapons or {}) do
        if nonEmpty(entry.job) and nonEmpty(entry.weapon) then
            local weapon = string.Trim(entry.weapon)
            if F4.Fold(weapon) == "aucune" then weapon = false end
            weapons[F4.Fold(F4.CleanJobName(entry.job))] = weapon
        end
    end
    Config.CharacterWeapons = weapons

    rebuildRules()
    hook.Run("LBDH.F4.ConfigChanged")
end

-- === Champs du réglage en jeu ====================================================================================

local REGIMENT_ENTRY = {
    { key = "regiment", name = "Régiment (nom exact du job)", type = "string", max = 128 },
    { key = "display", name = "Nom affiché", type = "string", max = 96 },
    { key = "corps", name = "Corps d'armée", type = "string", max = 64, desc = "Sous le nom sur la carte : US Army, Luftwaffe, Waffen-SS…" },
    { key = "background", name = "Image de carte", type = "string" },
    { key = "logo", name = "Insigne", type = "string" },
    { key = "sound", name = "Son au clic", type = "string", desc = "Vide : le son commun réglé plus haut." },
    { key = "order", name = "Ordre", type = "int", default = 1, min = 1, max = 50 },
}

local SCOPES = { "all", "tier", "regiment", "both" }
local SCOPE_LABELS = { all = "Tout le monde", tier = "À partir d'un grade", regiment = "Certains régiments", both = "Ce grade dans ces régiments" }

local ENTITY_ENTRY = {
    { key = "name", name = "Nom affiché", type = "string", max = 96 },
    { key = "cmd", name = "Commande d'achat", type = "string", max = 64, desc = "Le champ cmd de DarkRP.createEntity, sans le slash. Ex : buystrategy" },
    { key = "price", name = "Prix affiché", type = "int", default = 0, min = 0, max = 1000000 },
    { key = "scope", name = "Qui peut acheter", type = "choice", default = "tier", choices = SCOPES, labels = SCOPE_LABELS },
    { key = "minTier", name = "Grade minimum", type = "choice", default = F4.Tiers.NCO, choices = { F4.Tiers.ENLISTED, F4.Tiers.NCO, F4.Tiers.OFFICER } },
    { key = "regiments", name = "Régiments concernés", type = "strlist", itemMax = 128 },
    { key = "civil", name = "Civils aussi", type = "bool", default = false, desc = "Les métiers civils peuvent acheter, en plus de ceux du choix ci-dessus." },
}

local WEAPON_ENTRY = {
    { key = "job", name = "Poste (nom du job)", type = "string", max = 128 },
    { key = "weapon", name = "Arme (classe), ou aucune", type = "string", max = 96, placeholder = "arc9_kar98k" },
}

local function defaultRegimentList()
    local list = {}
    for regiment, info in pairs(Config.Regiments) do
        table.insert(list, {
            regiment = regiment, display = info.display or "", corps = info.corps or "",
            background = info.background or "", logo = info.logo or "", sound = info.sound or "", order = info.order or 1,
        })
    end
    table.sort(list, function(a, b)
        if a.order == b.order then return a.regiment < b.regiment end
        return a.order < b.order
    end)
    return list
end

local function defaultEntityList()
    local list = {}
    for _, entry in ipairs(Config.Entities) do
        table.insert(list, {
            name = entry.name or "", cmd = entry.cmd or "", price = entry.price or 0, scope = entry.scope or "tier",
            minTier = entry.minTier or F4.Tiers.NCO, regiments = table.Copy(entry.regiments or {}), civil = entry.civil == true,
        })
    end
    return list
end

local CAT_ID, CAT_SHOW, CAT_AMB, CAT_SND = "Identité", "Affichage", "Ambiance", "Sons"
local CAT_SLIDE, CAT_US, CAT_ALL = "Diaporama", "Camp allié", "Camp de l'Axe"
local CAT_REG, CAT_ENT, CAT_CHAR = "Régiments", "Entités", "Personnage de la fiche"
local CAT_BG = "Fonds des écrans"

-- Tous les champs vont aux joueurs : le menu en a besoin pour s'afficher. Aucun n'est secret.
local function field(def)
    def.client = true
    return def
end

local FIELDS = {
    field({ key = "ServerName", name = "Nom du serveur", category = CAT_ID, type = "string", max = 64, default = Config.ServerName }),
    field({ key = "Year", name = "Millésime affiché", category = CAT_ID, type = "string", max = 16, default = Config.Year }),
    field({ key = "Footer", name = "Devise en bas d'écran", category = CAT_ID, type = "string", max = 128, default = Config.Footer }),

    field({ key = "ShowPlayerCounts", name = "Compteurs de joueurs", category = CAT_SHOW, type = "bool", default = Config.ShowPlayerCounts,
        desc = "Nombre de joueurs par camp, régiment et poste." }),
    field({ key = "ShowCurrentJob", name = "Rappeler le poste occupé", category = CAT_SHOW, type = "bool", default = Config.ShowCurrentJob,
        desc = "Pastille « Actuel » sur la ligne du poste que tu occupes." }),
    field({ key = "ShowWeapons", name = "Armement du poste", category = CAT_SHOW, type = "bool", default = Config.ShowWeapons,
        desc = "Le kit du poste dans la fiche." }),
    field({ key = "TakeHoldTime", name = "Appui long pour prendre un poste", category = CAT_SHOW, type = "float", default = Config.TakeHoldTime, min = 0, max = 2, decimals = 1,
        desc = "Secondes à garder le clic sur « Prendre ce poste ». 0 = un clic suffit." }),
    field({ key = "TextScale", name = "Taille du texte", category = CAT_SHOW, type = "float", default = Config.TextScale, min = 0.8, max = 1.6, decimals = 2,
        desc = "Multiplie les textes propres au menu. La taille de l'interface de la lib s'applique aussi." }),

    field({ key = "Blur", name = "Flou d'arrière-plan", category = CAT_AMB, type = "bool", default = Config.Blur,
        desc = "Le jeu flouté derrière le menu. À couper sur une petite machine." }),
    field({ key = "Transitions", name = "Transitions", category = CAT_AMB, type = "choice", default = Config.Transitions,
        choices = { "Complètes", "Sobres", "Aucune" } }),
    field({ key = "Sounds", name = "Sons d'interface", category = CAT_AMB, type = "bool", default = Config.Sounds }),

    field({ key = "CivilBackground", name = "Civil et Événement", category = CAT_BG, type = "string", default = Config.CivilBackground,
        desc = "Chemin sous materials/, flouté derrière l'écran. Vide = le jeu flouté." }),
    field({ key = "StaffBackground", name = "Staff", category = CAT_BG, type = "string", default = Config.StaffBackground }),
    field({ key = "EntitiesBackground", name = "Entités", category = CAT_BG, type = "string", default = Config.EntitiesBackground }),

    field({ key = "SoundOpen", name = "Ouverture du menu", category = CAT_SND, type = "string", default = Config.SoundOpen,
        desc = "Chemin sous sound/. Vide = silence. Il n'y a volontairement aucun son de survol." }),
    field({ key = "SoundClose", name = "Fermeture", category = CAT_SND, type = "string", default = Config.SoundClose }),
    field({ key = "SoundSelect", name = "Sélection d'un poste", category = CAT_SND, type = "string", default = Config.SoundSelect }),
    field({ key = "SoundConfirm", name = "Prise de poste, achat", category = CAT_SND, type = "string", default = Config.SoundConfirm }),
    field({ key = "SoundDenied", name = "Refus", category = CAT_SND, type = "string", default = Config.SoundDenied }),
    field({ key = "SoundRegiment", name = "Clic sur un régiment", category = CAT_SND, type = "string", default = Config.SoundRegiment,
        desc = "Un régiment peut avoir le sien : voir la liste Régiments." }),
    field({ key = "SoundSideMaxTime", name = "Couper la radio après (s)", category = CAT_SND, type = "float", default = Config.SoundSideMaxTime,
        min = 0, max = 8, decimals = 1, desc = "0 = laisser la transmission aller au bout." }),
    field({ key = "SoundSideVolume", name = "Volume des radios", category = CAT_SND, type = "float", default = Config.SoundSideVolume,
        min = 0.05, max = 1, decimals = 2, desc = "Les transmissions sont enregistrées fort : 0,3 les met au niveau du reste." }),

    field({ key = "SlideDuration", name = "Durée par image (s)", category = CAT_SLIDE, type = "float", default = Config.SlideDuration, min = 2, max = 30, decimals = 1 }),
    field({ key = "SlideFade", name = "Fondu (s)", category = CAT_SLIDE, type = "float", default = Config.SlideFade, min = 0, max = 4, decimals = 1,
        desc = "0 = changement sec." }),
    field({ key = "SlideZoom", name = "Zoom lent", category = CAT_SLIDE, type = "bool", default = Config.SlideZoom }),
    field({ key = "SlideFreezeOnHover", name = "Figer au survol", category = CAT_SLIDE, type = "bool", default = Config.SlideFreezeOnHover }),

    field({ key = "AlliesTitle", name = "Titre", category = CAT_US, type = "string", max = 64, default = Config.Sides.US.title }),
    field({ key = "AlliesSubtitle", name = "Sous-titre", category = CAT_US, type = "string", max = 96, default = Config.Sides.US.subtitle }),
    field({ key = "AlliesBackground", name = "Image de fond", category = CAT_US, type = "string", default = Config.Sides.US.background }),
    field({ key = "AlliesLogo", name = "Insigne", category = CAT_US, type = "string", default = Config.Sides.US.logo }),
    field({ key = "AlliesSound", name = "Son au clic", category = CAT_US, type = "string", default = Config.Sides.US.sound }),
    field({ key = "AlliesSlides", name = "Images du diaporama", category = CAT_US, type = "strlist", default = table.Copy(Config.Sides.US.slides),
        desc = "Chemins sous materials/. Vide = image de fond fixe." }),

    field({ key = "AxisTitle", name = "Titre", category = CAT_ALL, type = "string", max = 64, default = Config.Sides.ALL.title }),
    field({ key = "AxisSubtitle", name = "Sous-titre", category = CAT_ALL, type = "string", max = 96, default = Config.Sides.ALL.subtitle }),
    field({ key = "AxisBackground", name = "Image de fond", category = CAT_ALL, type = "string", default = Config.Sides.ALL.background }),
    field({ key = "AxisLogo", name = "Insigne", category = CAT_ALL, type = "string", default = Config.Sides.ALL.logo }),
    field({ key = "AxisSound", name = "Son au clic", category = CAT_ALL, type = "string", default = Config.Sides.ALL.sound }),
    field({ key = "AxisSlides", name = "Images du diaporama", category = CAT_ALL, type = "strlist", default = table.Copy(Config.Sides.ALL.slides) }),

    field({ key = "Regiments", name = "Visuels par régiment", category = CAT_REG, type = "list", maxItems = 64,
        entry = REGIMENT_ENTRY, default = defaultRegimentList() }),
    field({ key = "Entities", name = "Droits d'achat", category = CAT_ENT, type = "list", maxItems = 128,
        entry = ENTITY_ENTRY, default = defaultEntityList() }),
    field({ key = "CharacterWeapons", name = "Arme du personnage", category = CAT_CHAR, type = "list", maxItems = 200, entry = WEAPON_ENTRY,
        desc = "Poste par poste, l'arme que tient le personnage de la fiche. « aucune » le laisse au repos. Un poste absent prend "
            .. "l'arme principale la moins chère de son armurerie sans niveau requis." }),
}

--[[ Reprise unique des réglages de l'ancien menu. Seules les clés connues sont recopiées ; le reste est cité en
     console. Le nouveau fichier n'est écrit que s'il n'existe pas : l'import ne se refait jamais par-dessus un
     réglage fait en jeu. ]]--
local OLD_FILE, NEW_FILE = "limulelib/config/lbdh_f4.json", "limule/config/lbdh_f4.json"

function F4.ImportOldConfig(fields)
    if file.Exists(NEW_FILE, "DATA") or not file.Exists(OLD_FILE, "DATA") then return false end

    local raw = file.Read(OLD_FILE, "DATA")
    local old = raw and util.JSONToTable(raw)
    if not istable(old) then
        F4.Warn("Ancien réglage illisible (data/%s) : le menu part de ses valeurs par défaut.", OLD_FILE)
        return false
    end
    -- Au cas où l'ancien fichier aurait été rangé comme les nouveaux.
    if istable(old.values) and old.rev ~= nil then old = old.values end

    local known, values, taken, skipped = {}, {}, {}, {}
    for _, f in ipairs(fields) do
        known[f.key] = true
        if old[f.key] ~= nil then
            values[f.key] = old[f.key]
            taken[#taken + 1] = f.key
        end
    end
    for key in pairs(old) do
        if not known[key] then skipped[#skipped + 1] = tostring(key) end
    end
    table.sort(taken)
    table.sort(skipped)

    if not Limule.Files.WriteJSON(NEW_FILE, { rev = 1, values = values }) then
        F4.Warn("Écriture de data/%s impossible : réglages de l'ancien menu non repris.", NEW_FILE)
        return false
    end
    F4.Log("Réglages repris de l'ancien menu (data/%s, laissé tel quel) : %d champ(s) : %s", OLD_FILE, #taken,
        #taken > 0 and table.concat(taken, ", ") or "aucun")
    if #skipped > 0 then F4.Log("Ignorés, plus utilisés : %s", table.concat(skipped, ", ")) end
    return true, taken, skipped
end

if SERVER then F4.ImportOldConfig(FIELDS) end

rebuildRules()

F4.ConfigDef = A.Config({
    name = "Menu F4",
    fields = FIELDS,
    onApply = function(values) applyConfig(values) end,
})

-- Onglet Staff : déclarée auprès de l'admin mod (CAMI), un rang staff ajouté dans SAM suffit à ouvrir l'onglet.
Limule.Perm.Register(Config.StaffPermission, { min = "admin", desc = "Voir l'onglet Staff du menu F4" })

