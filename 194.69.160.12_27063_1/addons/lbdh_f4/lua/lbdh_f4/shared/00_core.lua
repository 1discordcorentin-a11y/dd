-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/shared/00_core.lua
--[[ Socle partagé : namespace, journal, lecture des jobs DarkRP, comparaison de noms.

     `Mojito.F4` reste un alias vivant de `LBDH.F4` : d'autres fichiers du serveur l'appellent encore, notamment
     darkrp_customthings/entities.lua qui interroge Mojito.F4.GetPlayerTier pour la Table stratégique. ]]--

local A = Limule.GetAddon("lbdh_f4")

LBDH = LBDH or {}
LBDH.F4 = LBDH.F4 or {}

local F4 = LBDH.F4

F4.Addon = A
F4.Version = A.version
F4.Ready = false -- passe à vrai quand le dernier fichier du réalm est chargé

Mojito = Mojito or {}
Mojito.F4 = F4

function F4.Log(msg, ...) A.log.info(msg, ...) end
function F4.Warn(msg, ...) A.log.warn(msg, ...) end

-- Exécute fn à l'abri : une erreur d'affichage ne doit jamais fermer le menu ni casser l'image en cours.
function F4.Safe(label, fn, ...)
    return Limule.Try("lbdh_f4 " .. tostring(label), fn, ...)
end

--[[ Lecture des jobs : RPExtraTeams, indexée par numéro d'équipe. Côté client, elle est complétée par le catalogue
     envoyé par le serveur (client/00_catalog.lua). ]]--

function F4.GetJobs()
    if istable(RPExtraTeams) then return RPExtraTeams end
    return {}
end

function F4.GetJob(teamID)
    return F4.GetJobs()[teamID]
end

function F4.GetJobOf(ply)
    if not IsValid(ply) then return nil end
    return F4.GetJobs()[ply:Team()]
end

-- Les jobs hors combat n'ont ni camp ni régiment : ils sont rangés par un drapeau explicite (isCivil / isStaff) ou
-- par leur catégorie DarkRP.
local CIVIL_CATEGORIES = {
    ["FFI"] = true,
    ["Job Perso"] = true,
    ["Au spawn"] = true,
    ["Citizens"] = true,
    ["Civil"] = true,
}

function F4.IsCivilJob(jobData)
    if not istable(jobData) then return false end
    if jobData.isCivil then return true end
    if jobData.isStaff then return false end
    return CIVIL_CATEGORIES[jobData.category or ""] == true
end

function F4.IsStaffJob(jobData)
    return istable(jobData) and jobData.isStaff == true
end

-- Nom de modèle utilisable : DarkRP accepte une chaîne ou une liste.
function F4.FirstModel(jobData)
    if not istable(jobData) then return "" end

    local model = jobData.model
    if istable(model) then return model[1] or "" end
    if isstring(model) then return model end
    return ""
end

--[[ Accents : comparer des noms de grade allemands (« Anwärter », « Rottenführer ») demande de ramener les accents à
     leur lettre de base. Sert aux comparaisons internes, des deux côtés du réseau. ]]--

local FOLD = {
    ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ã"] = "a", ["å"] = "a",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
    ["î"] = "i", ["ï"] = "i", ["í"] = "i", ["ì"] = "i",
    ["ô"] = "o", ["ö"] = "o", ["ó"] = "o", ["ò"] = "o", ["õ"] = "o",
    ["û"] = "u", ["ü"] = "u", ["ú"] = "u", ["ù"] = "u",
    ["ç"] = "c", ["ñ"] = "n", ["ý"] = "y", ["ÿ"] = "y", ["ß"] = "ss",
}

-- Minuscules, sans accent, espaces normalisés : forme de comparaison.
function F4.Fold(str)
    str = string.lower(tostring(str or ""))
    str = string.gsub(str, "[%z\1-\127\194-\244][\128-\191]*", function(c)
        return FOLD[c] or c
    end)
    str = string.gsub(str, "%s+", " ")
    return string.Trim(str)
end

-- Retire les insignes de camp (✪ ✠) et les espaces parasites d'un nom de job. Plusieurs jobs portent un espace final
-- dans jobs.lua : le laisser fausse aussi bien l'affichage que les comparaisons.
function F4.CleanJobName(name)
    name = tostring(name or "")
    name = string.gsub(name, "✪", "")
    name = string.gsub(name, "✠", "")
    name = string.gsub(name, "%s+", " ")
    return string.Trim(name)
end

--[[ Nom court : beaucoup de jobs portent le nom de leur régiment en suffixe (« Commissioned Officer · Armored »).
     Dans le menu, on est déjà dans l'écran du régiment : le suffixe est retiré À L'AFFICHAGE. Les jobs eux-mêmes ne
     sont pas renommés (leur `name` sert aux whitelists, aux préfixes de tchat et aux règles d'accès).
     Les suffixes de PALIER sont conservés : sans « · Niveau 45 », les paliers d'une spécialité se ressembleraient. ]]--

local SEPARATOR = " · "

function F4.ShortJobName(name)
    local clean = F4.CleanJobName(name)

    -- Rôles d'escouade : « Specialite US - Machine Gunner » -> « Machine Gunner ».
    local role = string.match(clean, "^[Ss]pecialite %a+ %- (.+)$")
        or string.match(clean, "^[Ss]pécialité %a+ %- (.+)$")
    if role and role ~= "" then clean = role end

    local cut = nil
    local search = 1

    -- On vise le DERNIER séparateur : « Unteroffizier ohne Portepee · Panzer ».
    while true do
        local start = string.find(clean, SEPARATOR, search, true)
        if not start then break end
        cut = start
        search = start + 1
    end

    if not cut then return clean end

    local suffix = string.sub(clean, cut + #SEPARATOR)
    local folded = F4.Fold(suffix)

    -- Palier de spécialité : on garde tout.
    if string.find(folded, "niveau", 1, true) then return clean end
    if string.match(folded, "^%d+$") then return clean end

    local short = string.Trim(string.sub(clean, 1, cut - 1))

    -- Un nom qui ne serait QUE le suffixe reste entier.
    if short == "" then return clean end

    return short
end

-- Gestion du menu (commandes lbdh_f4_* du serveur) : la console, ou qui a le droit de régler le menu.
function F4.CanManage(ply)
    if not IsValid(ply) then return true end
    return A.Perm.Has(ply, "config")
end

