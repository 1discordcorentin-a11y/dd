-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/entities.lua
--[[---------------------------------------------------------------------------
DarkRP custom entities
---------------------------------------------------------------------------

This file contains your custom entities.
This file should also contain entities from DarkRP that you edited.

Note: If you want to edit a default DarkRP entity, first disable it in darkrp_config/disabled_defaults.lua
    Once you've done that, copy and paste the entity to this file and edit it.

The default entities can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomEntityFields

Add entities under the following line:
---------------------------------------------------------------------------]]

--[[---------------------------------------------------------------------------
    CLASSIFICATION DE GRADE — AUTONOME
    ---------------------------------------------------------------------------
    Ce verrou d'achat interrogeait Mojito.F4.GetPlayerTier (le menu F4, addon
    mojito_f4). Piege : si cet addon n'est pas charge a temps (ordre des
    autoruns), est reste a une version anterieure, ou a rate son montage, la
    fonction est absente et le verrou se FERMAIT sur TOUT LE MONDE — plus aucun
    sous-officier ni officier ne pouvait acheter, et sans message clair. Comme
    l'entite et le menu sont deux addons separes (darkrpmodification et
    mojito_f4), ils peuvent diverger d'un deploiement a l'autre.

    On classe donc le grade ICI, en autonome, en lisant EXACTEMENT les memes
    champs que mojito_f4/lua/lbdh_f4/sh_ranks.lua : le champ `rankTier` porte par
    chaque job (jobs.lua), avec repli sur la reconnaissance du nom. Le menu F4,
    quand il est la, applique la meme regle par-dessus (sv_entities.lua) : les
    deux restent alignes, mais l'achat ne DEPEND plus du chargement du menu.

    RPExtraTeams est la table DarkRP des jobs : cote serveur (ou le customCheck
    tranche l'achat) elle est toujours prete, independamment de mojito_f4.
-----------------------------------------------------------------------------]]

local LBDH_TIER_ENLISTED = "Hommes du rang"
local LBDH_TIER_NCO      = "Sous-Officiers"
local LBDH_TIER_OFFICER  = "Officiers"

-- Formes acceptees dans le champ `rankTier`, FR comme EN (cf. sh_ranks.lua).
local LBDH_RANKTIER_ALIASES = {
    ["enlisted"] = LBDH_TIER_ENLISTED, ["enlisted man"] = LBDH_TIER_ENLISTED,
    ["rank"] = LBDH_TIER_ENLISTED, ["homme du rang"] = LBDH_TIER_ENLISTED,
    ["hommes du rang"] = LBDH_TIER_ENLISTED, ["troupe"] = LBDH_TIER_ENLISTED,

    ["nco"] = LBDH_TIER_NCO, ["sous-officier"] = LBDH_TIER_NCO,
    ["sous-officiers"] = LBDH_TIER_NCO, ["sous officier"] = LBDH_TIER_NCO,
    ["sous officiers"] = LBDH_TIER_NCO,

    ["officer"] = LBDH_TIER_OFFICER, ["officier"] = LBDH_TIER_OFFICER,
    ["officiers"] = LBDH_TIER_OFFICER,
}

-- Reconnaissance par le nom (repli quand `rankTier` manque). L'ordre compte :
-- "Unteroffizier" contient "offizier", il passe donc avant les motifs officier.
local LBDH_NAME_PATTERNS = {
    { "unteroffizier", LBDH_TIER_NCO }, { "unterofficier", LBDH_TIER_NCO },
    { "unteroffizer", LBDH_TIER_NCO }, { "junior nco", LBDH_TIER_NCO },
    { "senior nco", LBDH_TIER_NCO }, { "nco", LBDH_TIER_NCO },
    { "feldwebel", LBDH_TIER_NCO }, { "scharfuhrer", LBDH_TIER_NCO },
    { "sergeant", LBDH_TIER_NCO }, { "corporal", LBDH_TIER_NCO },

    { "commissioned officer", LBDH_TIER_OFFICER }, { "general officer", LBDH_TIER_OFFICER },
    { "offizier", LBDH_TIER_OFFICER }, { "officer", LBDH_TIER_OFFICER },
    { "officier", LBDH_TIER_OFFICER }, { "general", LBDH_TIER_OFFICER },
    { "oberst", LBDH_TIER_OFFICER }, { "colonel", LBDH_TIER_OFFICER },
    { "major", LBDH_TIER_OFFICER }, { "hauptmann", LBDH_TIER_OFFICER },
    { "leutnant", LBDH_TIER_OFFICER }, { "lieutenant", LBDH_TIER_OFFICER },
    { "captain", LBDH_TIER_OFFICER }, { "sturmfuhrer", LBDH_TIER_OFFICER },
    { "standartenfuhrer", LBDH_TIER_OFFICER },

    { "enlisted man", LBDH_TIER_ENLISTED }, { "mannschaft", LBDH_TIER_ENLISTED },
    { "mannshaft", LBDH_TIER_ENLISTED }, { "anwarter", LBDH_TIER_ENLISTED },
    { "recruit", LBDH_TIER_ENLISTED }, { "recrue", LBDH_TIER_ENLISTED },
    { "private", LBDH_TIER_ENLISTED }, { "grenadier", LBDH_TIER_ENLISTED },
    { "panzermann", LBDH_TIER_ENLISTED }, { "gefreiter", LBDH_TIER_ENLISTED },
    { "sturmmann", LBDH_TIER_ENLISTED },
}

local LBDH_ACCENTS = {
    ["à"]="a",["â"]="a",["ä"]="a",["á"]="a",["ã"]="a",["å"]="a",
    ["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",
    ["î"]="i",["ï"]="i",["í"]="i",["ì"]="i",
    ["ô"]="o",["ö"]="o",["ó"]="o",["ò"]="o",["õ"]="o",
    ["û"]="u",["ü"]="u",["ú"]="u",["ù"]="u",
    ["ç"]="c",["ñ"]="n",["ý"]="y",["ÿ"]="y",["ß"]="ss",
}

-- Minuscules, sans accent, sans insigne de camp, espaces normalises.
local function LBDH_Fold(str)
    str = string.lower(tostring(str or ""))
    str = string.gsub(str, "[%z\1-\127\194-\244][\128-\191]*", function(c) return LBDH_ACCENTS[c] or c end)
    str = string.gsub(str, "✪", "")
    str = string.gsub(str, "✠", "")
    str = string.gsub(str, "%s+", " ")
    return string.Trim(str)
end

-- Job DarkRP du joueur, sans passer par le menu F4.
local function LBDH_JobOf(ply)
    if not IsValid(ply) then return nil end
    if istable(RPExtraTeams) then return RPExtraTeams[ply:Team()] end
    return nil
end

-- Meme classement que sh_ranks.GetTierOf, en autonome. Renvoie nil si le job
-- n'est pas un grade (specialite, ou nom non reconnu sans `rankTier`).
local function LBDH_TierOf(jobData)
    if not istable(jobData) then return nil end

    local declared = jobData.rankTier
    if declared then
        local norm = LBDH_RANKTIER_ALIASES[LBDH_Fold(declared)]
        if norm then return norm end
    end

    -- Les specialites (Engineer, Artillery, MG…) ne suivent pas l'echelle de
    -- grade : elles ne doivent pas etre classees par accident sur leur nom.
    if jobData.specialityGroup or jobData.squadSpeciality then return nil end

    local folded = LBDH_Fold(jobData.name)
    for _, entry in ipairs(LBDH_NAME_PATTERNS) do
        if string.find(folded, entry[1], 1, true) then return entry[2] end
    end

    return nil
end

-- Grade POUR L'ACHAT : une spécialité (médecin, génie, artillerie…) n'a pas de
-- grade, mais reste un militaire. Sans ça, un médecin ne pouvait acheter aucune
-- entité, pas même un poste radio (choix du 22/09). Même règle que
-- F4.EntityTierOf dans mojito_f4/lua/lbdh_f4/sh_access.lua.
local function LBDH_TierAchat(jobData)
    local tier = LBDH_TierOf(jobData)
    if tier then return tier end
    if not istable(jobData) then return nil end

    if (jobData.specialityGroup or jobData.squadSpeciality)
        and (jobData.regiment or jobData.side) then
        return LBDH_TIER_ENLISTED
    end

    return nil
end

-- Metiers hors combat : memes categories que sh_core.IsCivilJob.
local LBDH_CIVIL_CATEGORIES = {
    ["FFI"] = true, ["Job Perso"] = true, ["Au spawn"] = true,
    ["Citizens"] = true, ["Civil"] = true,
}

local function LBDH_IsCivil(ply)
    local jobData = LBDH_JobOf(ply)
    if not istable(jobData) then return false end
    if jobData.isCivil then return true end
    if jobData.isStaff then return false end
    return LBDH_CIVIL_CATEGORIES[jobData.category or ""] == true
end

local function LBDH_IsSousOfficierPlus(ply)
    local tier = LBDH_TierOf(LBDH_JobOf(ply))
    return tier == LBDH_TIER_NCO or tier == LBDH_TIER_OFFICER
end

DarkRP.createEntity("Table stratégique", {
    ent = "ww2_strategy_table",
    model = "models/hourofvictory/basedeskmap1.mdl",
    price = 500,
    max = 1,
    cmd = "buystrategy",
    category = "Régiments",
    customCheck = function(ply) return LBDH_IsSousOfficierPlus(ply) end,
    CustomCheckFailMsg = "Réservé aux sous-officiers et plus de tous les régiments.",
})

-- Les trois postes radio d'ambiance (content_pr_lbdh) : militaires des le
-- grade Hommes du rang, et metiers civils. Le F4 (mojito_f4, regle
-- buyradio***) greffe la meme condition par-dessus ce customCheck : les deux
-- restent alignes si la regle est editee en jeu — mais, comme ci-dessus, on ne
-- DEPEND plus du menu pour trancher l'achat.
local function LBDH_MilitaireOuCivil(ply)
    if LBDH_TierAchat(LBDH_JobOf(ply)) ~= nil then return true end
    return LBDH_IsCivil(ply)
end

DarkRP.createEntity("Poste radio allemand", {
    ent = "radio_allemand",
    model = "models/fallout3/vintageradio01.mdl",
    price = 250,
    max = 1,
    cmd = "buyradioallemand",
    category = "Régiments",
    customCheck = LBDH_MilitaireOuCivil,
    CustomCheckFailMsg = "Réservé aux militaires et aux civils.",
})

DarkRP.createEntity("Poste radio anglais", {
    ent = "radio_anglais",
    model = "models/fallout3/vintageradio01.mdl",
    price = 250,
    max = 1,
    cmd = "buyradioanglais",
    category = "Régiments",
    customCheck = LBDH_MilitaireOuCivil,
    CustomCheckFailMsg = "Réservé aux militaires et aux civils.",
})

DarkRP.createEntity("Poste radio français", {
    ent = "radio_francaise",
    model = "models/fallout3/vintageradio01.mdl",
    price = 250,
    max = 1,
    cmd = "buyradiofrancais",
    category = "Régiments",
    customCheck = LBDH_MilitaireOuCivil,
    CustomCheckFailMsg = "Réservé aux militaires et aux civils.",
})

-- Poste radio fixe (radio_ww2_fixe_linked) : Feldgendarmerie et Military
-- Police, tous grades, un par joueur (demande du 02/10). Le génie construit
-- toujours le sien à l'outil (gred_emp_tool), sans passer par ici. Le F4
-- (règle buyradiofixe) applique les mêmes régiments par-dessus.
local LBDH_REGIMENTS_POLICE = {
    ["Feldgendarmerie-Kompanie 17"] = true,
    ["2nd Military Police Platoon"] = true,
}

local function LBDH_PoliceMilitaire(ply)
    local jobData = LBDH_JobOf(ply)
    return istable(jobData) and LBDH_REGIMENTS_POLICE[jobData.regiment or ""] == true
end

DarkRP.createEntity("Poste radio fixe", {
    ent = "ww2_radio_fixe",
    model = "models/props_supplies/german/field-radio03.mdl",
    price = 250,
    max = 1,
    cmd = "buyradiofixe",
    category = "Régiments",
    customCheck = LBDH_PoliceMilitaire,
    CustomCheckFailMsg = "Réservé à la Feldgendarmerie et à la Military Police.",
})

-- Caisse de mines (Workshop 2372811652, « ammo-case-mines ») : le génie des
-- deux camps (Pionnier / Engineer, tous paliers). Mine en main + touche E sur
-- la caisse = une mine de plus, 30 recharges par caisse (cf. lbdh_mines_patch).
local LBDH_GENIE = { ["all_pionnier"] = true, ["us_engineer"] = true }

local function LBDH_Genie(ply)
    local jobData = LBDH_JobOf(ply)
    return istable(jobData) and LBDH_GENIE[jobData.specialityGroup or ""] == true
end

DarkRP.createEntity("Caisse de mines", {
    ent = "ammo-case-mines",
    model = "models/props_crates/static_crate_48.mdl",
    price = 300,
    max = 1,
    cmd = "buycaissemines",
    category = "Régiments",
    customCheck = LBDH_Genie,
    CustomCheckFailMsg = "Réservé aux pionniers.",
})

--[[---------------------------------------------------------------------------
    CLERGÉ (addon lbdh_clerge)
    ---------------------------------------------------------------------------
    Même principe que ci-dessus : le verrou lit le grade directement dans le
    job (`clergy`, `clergyRank`, cf. jobs.lua), sans dépendre de l'addon ni du
    menu F4. Les objets achetés restent au joueur (retirés à sa déconnexion) ;
    un admin les rend permanents avec le menu C (« Paroisse : fixer ici »).
    Une tombe gravée devient permanente d'elle-même (plafond par carte).
-----------------------------------------------------------------------------]]

local function LBDH_RangClerge(ply)
    local jobData = LBDH_JobOf(ply)
    if not istable(jobData) or not jobData.clergy then return 0 end
    return tonumber(jobData.clergyRank) or 1
end

DarkRP.createEntity("Cierge", {
    ent = "ent_lbdh_cierge",
    model = "models/props_supplies/german/lantern01.mdl",
    price = 5,
    max = 10,
    cmd = "buycierge",
    category = "Clergé",
    customCheck = function(ply) return LBDH_RangClerge(ply) >= 1 end,
    CustomCheckFailMsg = "Réservé au clergé.",
})

DarkRP.createEntity("Tombe", {
    ent = "ent_lbdh_tombe",
    model = "models/props_church/headstone02.mdl",
    price = 50,
    max = 5,
    cmd = "buytombe",
    category = "Clergé",
    customCheck = function(ply) return LBDH_RangClerge(ply) >= 2 end,
    CustomCheckFailMsg = "Réservé aux prêtres.",
})

DarkRP.createEntity("Missel d'autel", {
    ent = "ent_lbdh_chaire",
    model = "models/codww2/auto/dun_belongings_book_03_opened.mdl",
    price = 100,
    max = 1,
    cmd = "buymissel",
    category = "Clergé",
    customCheck = function(ply) return LBDH_RangClerge(ply) >= 2 end,
    CustomCheckFailMsg = "Réservé aux prêtres.",
})

DarkRP.createEntity("Registre paroissial", {
    ent = "ent_lbdh_registre",
    model = "models/codww2/auto/par_office_binder_book_02.mdl",
    price = 100,
    max = 1,
    cmd = "buyregistre",
    category = "Clergé",
    customCheck = function(ply) return LBDH_RangClerge(ply) >= 3 end,
    CustomCheckFailMsg = "Réservé au curé.",
})

DarkRP.createEntity("Cloche d'église", {
    ent = "ent_lbdh_cloche",
    model = "models/props_church/sme_bell01.mdl",
    price = 300,
    max = 1,
    cmd = "buycloche",
    category = "Clergé",
    -- Vicaire et curé (21/09) : une paroisse avec deux vicaires ne doit pas
    -- attendre le curé pour avoir sa cloche. `max` reste par joueur.
    customCheck = function(ply) return LBDH_RangClerge(ply) >= 2 end,
    CustomCheckFailMsg = "Réservé aux prêtres.",
})


