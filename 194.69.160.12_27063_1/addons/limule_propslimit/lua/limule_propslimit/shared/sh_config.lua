-- oink.industries
-- lua source: addons/limule_propslimit/lua/limule_propslimit/shared/sh_config.lua
--[[----------------------------------------------------------------------------
    limule_propslimit — config partagée + résolveur de limite effective

    Enregistre une config serveur LimuleLib (onglet + éditeur dans limule_menu,
    persistée en JSON, synchronisée live aux clients). Réservé aux superadmins.

    Deux barèmes indépendants :
      - GradeLimits : limite par usergroup SAM (ply:GetUserGroup()).
      - JobLimits   : limite par job, clé = `command`, `specialityGroup` OU
                      `cat:<catégorie>` du job. Trois granularités, de la plus
                      précise à la plus large :
                        · command            = un job précis ("us_formateur") ;
                        · specialityGroup    = tous les paliers d'une spécialité
                          ("us_engineer" = paliers 0/15/45/75) ;
                        · cat:<catégorie>    = TOUS les jobs d'une catégorie F4
                          ("cat:feldgendarmerie-kompanie 17", "cat:2nd military
                          police platoon"...). La plus précise l'emporte.

    Combinaison (réglable) :
      - "Le plus élevé gagne" (défaut) : effective = max(défaut, grade, job).
        Le plus généreux gagne, `DefaultLimit` sert de plancher. Un VIP qui prend
        Engineer garde sa limite VIP ; un staff qui prend Formateur monte à 45.
      - "Le job prime"   : la limite du job écrase celle du grade quand elle existe.
      - "Le grade prime" : la limite du grade écrase celle du job quand elle existe.

    Illimité : saisir 9999 (le champ numérique de l'UI n'accepte pas le "-",
    donc pas de -1). 9999 est converti en -1 pour le moteur de limites SAM.
------------------------------------------------------------------------------]]

LimulePropsLimit = LimulePropsLimit or {}

local INF = 9999 -- sentinelle "illimité" saisie dans l'UI

-- Préfixe des clés "catégorie" dans JobLimits. Namespace dédié pour qu'une
-- catégorie ne puisse jamais entrer en collision avec un command ou un
-- specialityGroup portant le même nom.
local CAT_PREFIX = "cat:"

LimulePropsLimit.INF = INF
LimulePropsLimit.CAT_PREFIX = CAT_PREFIX
LimulePropsLimit.GradeMap = LimulePropsLimit.GradeMap or {}
LimulePropsLimit.JobMap = LimulePropsLimit.JobMap or {}

-- Modes de combinaison (les libellés SONT les valeurs stockées).
local MODE_MAX  = "Le plus élevé gagne"
local MODE_JOB  = "Le job prime"
local MODE_GRD  = "Le grade prime"

-- ============================================================================
--  Défauts de seed (éditables ensuite dans le menu)
-- ============================================================================

-- Grades : hiérarchie lbdh_staff_ranks (noms ASCII, minuscules).
local DEFAULT_GRADE_LIMITS = {
    -- Direction (superadmin = Fondateur, développeur, super admin) : illimité.
    { grade = "superadmin",            limit = INF },
    { grade = "developpeur",           limit = INF },
    { grade = "super_admin",           limit = INF },

    -- Grades premium (VIP) : 45.
    { grade = "premium",               limit = 45 },
    { grade = "prenium_gold",          limit = 45 },
    { grade = "premium_silver",        limit = 45 },
    { grade = "essential",             limit = 45 },

    -- Staff (Helpeur -> Administrateur) : 30.
    { grade = "helpeur",               limit = 30 },
    { grade = "moderateur",            limit = 30 },
    { grade = "administrateur",        limit = 30 },
    { grade = "admin",                 limit = 30 },

    -- Branche animation : de quoi monter des événements.
    { grade = "animateur_junior",      limit = 45 },
    { grade = "animateur",             limit = 60 },
    { grade = "animateur_senior",      limit = 60 },
    { grade = "responsable_animation", limit = 100 },
}

-- Jobs : table plate clé -> limite. Clé = command OU specialityGroup du job
-- (le specialityGroup couvre tous les paliers d'une spécialité d'un coup).
local DEFAULT_JOB_LIMITS = {
    ["us_engineer"]   = 24, -- specialityGroup US (tous paliers)
    ["all_pionnier"]  = 24, -- specialityGroup ALL (tous paliers)
    ["us_formateur"]  = 45, -- command (job Formateur US)
    ["all_formateur"] = 45, -- command (job Formateur ALL)
}

-- Grades de la boutique : Tebex donne « premium », mais la table des grades
-- enregistrée sur le serveur (seedée avant ce grade) ne connaît que l'ancien
-- nom « prenium_gold ». Faute d'entrée propre, on prend celle de l'alias : un
-- acheteur Premium retrouve ses 45 props sans toucher à la config enregistrée.
local GRADE_ALIAS = {
    ["premium"] = "prenium_gold",
}

local function gradeLimitFor(group)
    local gm = LimulePropsLimit.GradeMap
    local v = gm[group]
    if v == nil and GRADE_ALIAS[group] then v = gm[GRADE_ALIAS[group]] end
    return v
end

-- Normalisation d'un champ de job en clé de lookup (minuscules, trimé).
local function normKey(v)
    if v == nil then return nil end
    local s = string.lower(string.Trim(tostring(v)))
    if s == "" then return nil end
    return s
end

-- Clé stockée pour la catégorie F4 d'un job (nil si le job n'a pas de catégorie).
local function categoryKey(job)
    local cat = normKey(job and job.category)
    return cat and (CAT_PREFIX .. cat) or nil
end

-- Options du sélecteur de jobs (client) : chaque job par son nom, une entrée
-- "spécialité (tous paliers)" par specialityGroup, et une entrée "catégorie
-- (tous les jobs)" par catégorie F4 — pour couvrir d'un coup toute la
-- Feldgendarmerie, toute la MP, etc. value = clé stockée (command,
-- specialityGroup ou "cat:<catégorie>", en minuscules), label = texte affiché.
local function jobPickerOptions()
    local out, seenCmd, seenSpec, seenCat = {}, {}, {}, {}
    for _, job in pairs(RPExtraTeams or {}) do
        if istable(job) then
            local cmd = normKey(job.command)
            if cmd and not seenCmd[cmd] then
                seenCmd[cmd] = true
                out[#out + 1] = { value = cmd, label = tostring(job.name or cmd) }
            end
            local spec = normKey(job.specialityGroup)
            if spec and not seenSpec[spec] then
                seenSpec[spec] = true
                out[#out + 1] = { value = spec, label = "[Spécialité] " .. tostring(job.specialityTitle or spec) .. " (tous paliers)" }
            end
            local cat = categoryKey(job)
            if cat and not seenCat[cat] then
                seenCat[cat] = true
                out[#out + 1] = { value = cat, label = "[Catégorie] " .. tostring(job.category) .. " (tous les jobs)" }
            end
        end
    end
    table.sort(out, function(a, b) return a.label < b.label end)
    return out
end

-- ============================================================================
--  Construction des maps (lookup O(1), clés en minuscules)
-- ============================================================================

local function rebuildMaps(vals)
    vals = vals or {}

    local gm = {}
    for _, e in ipairs(vals.GradeLimits or {}) do
        local k = string.lower(string.Trim(tostring(e.grade or "")))
        if k ~= "" then gm[k] = math.Round(tonumber(e.limit) or 0) end
    end

    local jm = {}
    for k, v in pairs(vals.JobLimits or {}) do
        if isstring(k) and k ~= "" then jm[string.lower(k)] = math.Round(tonumber(v) or 0) end
    end

    LimulePropsLimit.GradeMap = gm
    LimulePropsLimit.JobMap = jm
end

-- ============================================================================
--  Résolveur : limite effective d'un joueur
--    -> nombre de props, ou -1 pour illimité (format attendu par SAM).
-- ============================================================================

-- Limite du job pour une entrée RPExtraTeams : la plus PRÉCISE l'emporte
-- (command > specialityGroup > catégorie). Renvoie limite, source ("command" /
-- "specialite" / "categorie"), ou nil si aucune des trois n'est configurée.
local function jobLimitFor(team)
    if not istable(team) then return nil, nil end
    local jm = LimulePropsLimit.JobMap

    local cmd = normKey(team.command)
    if cmd and jm[cmd] ~= nil then return jm[cmd], "command" end

    local spec = normKey(team.specialityGroup)
    if spec and jm[spec] ~= nil then return jm[spec], "specialite" end

    local cat = categoryKey(team)
    if cat and jm[cat] ~= nil then return jm[cat], "categorie" end

    return nil, nil
end

LimulePropsLimit.JobLimitFor = jobLimitFor

local function combine(g, j, def, mode)
    if mode == MODE_JOB then
        if j ~= nil then return j end
        if g ~= nil then return g end
        return def
    elseif mode == MODE_GRD then
        if g ~= nil then return g end
        if j ~= nil then return j end
        return def
    else -- MODE_MAX : le plus généreux, def = plancher.
        local best = def
        if g ~= nil then best = math.max(best, g) end
        if j ~= nil then best = math.max(best, j) end
        return best
    end
end

function LimulePropsLimit.Effective(ply)
    if not IsValid(ply) then return -1 end

    local cfg = (LimuleLib.ServerConfig and LimuleLib.ServerConfig.Get("propslimit")) or {}
    local def = math.Round(tonumber(cfg.DefaultLimit) or 12)
    local mode = cfg.Mode or MODE_MAX

    -- Grade.
    local grade = gradeLimitFor(string.lower(tostring(ply:GetUserGroup() or "")))

    -- Job : command, puis specialityGroup, puis catégorie F4.
    local jobLimit = jobLimitFor(RPExtraTeams and RPExtraTeams[ply:Team()])

    local raw = combine(grade, jobLimit, def, mode)
    if raw >= INF then return -1 end -- illimité
    return math.max(raw, 0)
end

-- Détail pour le diagnostic (sv_enforce). Renvoie une table lisible.
function LimulePropsLimit.Debug(ply)
    if not IsValid(ply) then return {} end
    local cfg = (LimuleLib.ServerConfig and LimuleLib.ServerConfig.Get("propslimit")) or {}
    local group = string.lower(tostring(ply:GetUserGroup() or ""))
    local team = RPExtraTeams and RPExtraTeams[ply:Team()]
    local jobLimit, jobSource = jobLimitFor(team)
    return {
        usergroup   = group,
        gradeLimit  = gradeLimitFor(group),
        jobCommand  = (team and normKey(team.command)) or "",
        jobSpec     = team and normKey(team.specialityGroup) or nil,
        jobCategory = team and normKey(team.category) or nil,
        jobLimit    = jobLimit,
        jobSource   = jobSource,
        default     = math.Round(tonumber(cfg.DefaultLimit) or 12),
        mode        = cfg.Mode or MODE_MAX,
        effective   = LimulePropsLimit.Effective(ply),
    }
end

-- ============================================================================
--  Enregistrement de la config serveur
-- ============================================================================

LimuleLib.ServerConfig.Register({
    id    = "propslimit",
    name  = "Limites de props",
    desc  = "Limite de props par grade et par job (source unique du serveur).",
    -- Rattaché à l'onglet "Réglages LBDH" (même group que lbdh_config).
    group = "reglages_lbdh",
    groupName = "Réglages LBDH",
    order = 2,

    onApply = function(vals) rebuildMaps(vals) end,

    fields = {
        {
            key = "DefaultLimit", name = "Limite par défaut", type = "int",
            default = 12, min = 0, max = 500,
            help = "Limite des joueurs sans grade ni job spécifique. Sert aussi de plancher en mode « Le plus élevé gagne ».",
        },
        {
            key = "Mode", name = "Priorité grade / job", type = "choice",
            choices = { MODE_MAX, MODE_JOB, MODE_GRD },
            default = MODE_MAX, width = 240,
            help = "Comment combiner la limite de grade et celle de job quand les deux existent.",
        },

        {
            key = "GradeLimits", name = "Grades", type = "list",
            default = DEFAULT_GRADE_LIMITS,
            max = 200,
            entry = {
                { key = "grade", name = "Usergroup (minuscules)", type = "string", width = 240 },
                { key = "limit", name = "Limite", type = "int", default = 12, min = 0, max = INF, width = 110 },
            },
        },
        {
            key = "JobLimits", name = "Jobs & catégories", type = "pickmap",
            default = DEFAULT_JOB_LIMITS,
            min = 0, max = INF,
            addDefault = 24,          -- limite initiale d'un job qu'on vient d'ajouter
            numLabel = "props",       -- libellé du champ numérique par ligne
            itemLabel = "entrée",     -- "X entrée(s)" dans l'en-tête
            options = jobPickerOptions,
            pickTitle = "AJOUTER UN JOB, UNE SPÉCIALITÉ OU UNE CATÉGORIE",
            help = "Le sélecteur propose trois granularités : un job précis, "
                .. "« [Spécialité] ... (tous paliers) », et « [Catégorie] ... (tous les jobs) » "
                .. "pour régler d'un coup toute une catégorie F4 (Feldgendarmerie, MP...). "
                .. "La plus précise gagne : job > spécialité > catégorie.",
        },
    },
})

-- Filet : si la config est déjà chargée au moment du Register (rare), on rebuild
-- tout de suite pour peupler les maps sans attendre un onApply de sync.
if LimuleLib.ServerConfig.Get("propslimit") then
    rebuildMaps(LimuleLib.ServerConfig.Get("propslimit"))
end

