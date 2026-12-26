-- oink.industries
-- lua source: addons/lbdh_specialites/lua/lbdh_specialites/sh_specialities.lua
--[[---------------------------------------------------------------------------
    LBDH - Maîtrise des Spécialités
    CONSTRUCTION DES SPÉCIALITÉS

    Les spécialités ne sont pas écrites à la main : elles sont DÉDUITES des jobs
    DarkRP existants. Tout job portant un champ `specialityGroup` rejoint
    automatiquement la spécialité correspondante.

    Champs de job utilisés (déjà présents dans darkrpmodification/jobs.lua) :
        specialityGroup : identifiant de la spécialité   (ex: "us_antitank")
        specialityTitle : nom affiché de la spécialité    (ex: "Anti-Tank")
        specialityStage : nom du palier                   (ex: "Vétéran")
        level           : NIVEAU DE SPÉCIALITÉ requis     (ex: 45)
        icon / color    : habillage du menu

    AJOUTER UNE SPÉCIALITÉ = créer des jobs avec un nouveau `specialityGroup`.
    Aucune modification de ce fichier n'est nécessaire.

    ATTENTION au sens de `level` : sur les jobs de spécialité il désigne le
    niveau de SPÉCIALITÉ (voir sv_compat.lua, qui neutralise le verrou du
    système de niveau général sur ces jobs). Sur tous les autres jobs, `level`
    garde son sens d'origine : niveau général.
-----------------------------------------------------------------------------]]

LBDH_SPEC = LBDH_SPEC or {}

local cfg = LBDH_SPEC.Config

LBDH_SPEC.Specialities = LBDH_SPEC.Specialities or {}  -- [specId]   = spec
LBDH_SPEC.TeamMap      = LBDH_SPEC.TeamMap      or {}  -- [teamIndex]= specId
LBDH_SPEC.JobMap       = LBDH_SPEC.JobMap       or {}  -- [command]  = specId
LBDH_SPEC.SortedIDs    = LBDH_SPEC.SortedIDs    or {}  -- ordre d'affichage stable

local built = false

-------------------------------------------------------------------------------
-- CONSTRUCTION
-------------------------------------------------------------------------------

--- Rattache un job à une spécialité, en la créant au besoin.
local function RegisterJob(teamIndex, job, specId)
    local spec = LBDH_SPEC.Specialities[specId]

    if not spec then
        spec = {
            id    = specId,
            name  = job.specialityTitle or specId,
            icon  = job.icon,
            color = job.color or Color(200, 200, 200),
            side  = job.side,   -- "US" / "ALL" : regroupement du menu
            tiers = {},
            teams = {},
        }
        LBDH_SPEC.Specialities[specId] = spec
    end

    spec.teams[teamIndex] = true
    LBDH_SPEC.TeamMap[teamIndex] = specId

    if job.command then
        LBDH_SPEC.JobMap[string.lower(job.command)] = specId
    end

    -- Les jobs partageant un même niveau requis forment un seul palier
    -- (ex : les 4 rôles du Service de Santé, tous au niveau 0).
    local level = math.max(0, math.floor(tonumber(job.level) or 0))
    local tier

    for _, t in ipairs(spec.tiers) do
        if t.level == level then
            tier = t
            break
        end
    end

    if not tier then
        tier = { level = level, jobs = {}, label = "" }
        table.insert(spec.tiers, tier)
    end

    table.insert(tier.jobs, {
        team    = teamIndex,
        command = job.command,
        name    = job.specialityStage or job.name or job.command,
    })
end

--- (Re)construit toutes les spécialités à partir de RPExtraTeams.
function LBDH_SPEC.Build()
    if not RPExtraTeams then return false end

    LBDH_SPEC.Specialities = {}
    LBDH_SPEC.TeamMap      = {}
    LBDH_SPEC.JobMap       = {}
    LBDH_SPEC.SortedIDs    = {}

    -- 1. Jobs portant un specialityGroup, hors groupes exclus.
    for teamIndex, job in pairs(RPExtraTeams) do
        local specId = job.specialityGroup

        if isstring(specId) and specId ~= "" and not (cfg.ExcludedGroups or {})[specId] then
            RegisterJob(teamIndex, job, specId)
        end
    end

    -- 2. Jobs rattachés manuellement via cfg.ExtraJobMap.
    for command, specId in pairs(cfg.ExtraJobMap or {}) do
        command = string.lower(command)

        for teamIndex, job in pairs(RPExtraTeams) do
            if job.command and string.lower(job.command) == command then
                RegisterJob(teamIndex, job, specId)
                break
            end
        end
    end

    -- 3. Finalisation : tri des paliers, surcharges, libellés, limite globale.
    for specId, spec in pairs(LBDH_SPEC.Specialities) do
        table.sort(spec.tiers, function(a, b) return a.level < b.level end)

        for _, tier in ipairs(spec.tiers) do
            table.sort(tier.jobs, function(a, b)
                return tostring(a.command) < tostring(b.command)
            end)

            local names = {}
            for _, entry in ipairs(tier.jobs) do
                table.insert(names, entry.name)
            end
            tier.label = table.concat(names, " / ")
        end

        -- Limite globale PAR DÉFAUT = `max` du job de palier 0, telle que
        -- déclarée dans jobs.lua. Les paliers supérieurs sont à max = 0 : c'est
        -- le compteur global de sv_rewards.lua qui fait autorité.
        --
        -- Cette valeur peut être surchargée en jeu (onglet Limites) : voir
        -- LBDH_SPEC.GetCap, qui est le seul point de lecture légitime.
        spec.capDefault = 0

        -- Niveau affiché seulement (cfg.DisplayOnlyGroups) : aucun palier, donc ni déblocage, ni whitelist GAS,
        -- ni limite globale. Les places restent celles de chaque job dans jobs.lua.
        if (cfg.DisplayOnlyGroups or {})[specId] then
            spec.displayOnly = true
            spec.tiers = {}
        end

        local baseTier = spec.tiers[1]
        if baseTier and baseTier.jobs[1] then
            local baseJob = RPExtraTeams[baseTier.jobs[1].team]
            spec.capDefault = math.max(0, math.floor(tonumber(baseJob and baseJob.max) or 0))
        end

        local override = (cfg.Overrides or {})[specId]
        if override then
            spec.name      = override.name or spec.name
            spec.icon      = override.icon or spec.icon
            spec.color     = override.color or spec.color
            spec.xpPerTick = override.xpPerTick
            spec.hidden    = override.hidden
        end

        if not spec.hidden then
            table.insert(LBDH_SPEC.SortedIDs, specId)
        end
    end

    -- Ordre d'affichage : camps groupés dans l'ordre de cfg.SideOrder (US puis
    -- ALL par défaut), puis alphabétique par nom. Stable entre sessions.
    local order = cfg.SideOrder or {}

    table.sort(LBDH_SPEC.SortedIDs, function(a, b)
        local sa, sb = LBDH_SPEC.Specialities[a], LBDH_SPEC.Specialities[b]
        local oa = order[sa.side or ""] or 99
        local ob = order[sb.side or ""] or 99

        if oa ~= ob then return oa < ob end
        return sa.name < sb.name
    end)

    built = true

    return true
end

--- Construit les spécialités si ce n'est pas déjà fait. Sûr à appeler partout.
function LBDH_SPEC.EnsureBuilt()
    if built then return true end
    return LBDH_SPEC.Build()
end

-- RPExtraTeams n'existe qu'une fois les jobs DarkRP chargés.
hook.Add("InitPostEntity", "LBDH_SPEC_Build", function()
    timer.Simple(1, function()
        if LBDH_SPEC.Build() then
            hook.Run("LBDH_SPEC_SpecialitiesBuilt")
        end
    end)
end)

-- Rechargement à chaud (lua_refresh / OnReloaded).
hook.Add("OnReloaded", "LBDH_SPEC_Rebuild", function()
    built = false
    timer.Simple(1, function() LBDH_SPEC.EnsureBuilt() end)
end)

-------------------------------------------------------------------------------
-- HELPERS PARTAGÉS
-------------------------------------------------------------------------------

-- Surcharges de limite réglées en jeu (onglet Limites), persistées en base et
-- synchronisées aux clients. Le `or` préserve la table lors d'un lua_refresh.
LBDH_SPEC.Limits = LBDH_SPEC.Limits or {}

--- Limite globale effective d'une spécialité, tous paliers confondus.
--- 0 = illimitée. Surcharge en jeu si définie, sinon le `max` du job de base.
--- Seul point de lecture légitime : ne pas lire spec.capDefault directement.
function LBDH_SPEC.GetCap(specId)
    local override = LBDH_SPEC.Limits[specId]
    if override then return override end

    local spec = LBDH_SPEC.Specialities[specId]
    return spec and spec.capDefault or 0
end

--- Identifiant de la spécialité du job actuel d'un joueur (ou nil).
function LBDH_SPEC.GetPlayerSpeciality(ply)
    if not IsValid(ply) then return nil end
    LBDH_SPEC.EnsureBuilt()
    return LBDH_SPEC.TeamMap[ply:Team()]
end

--- XP nécessaire pour passer du niveau `level` au niveau suivant.
--- La formule vient de cfg.XPForLevel, ses paramètres de LBDH_SPEC.Tuning
--- (réglable en jeu depuis l'onglet Progression du menu),
--- puis cfg.LowLevelBoost réduit le coût, surtout aux bas niveaux.
--- @param tuning table  Réglage à simuler (défaut : le réglage courant).
function LBDH_SPEC.XPToNext(level, tuning)
    local cost  = cfg.XPForLevel(level, tuning or LBDH_SPEC.Tuning)
    local boost = cfg.LowLevelBoost

    if boost then
        -- Lerp borne déjà la fraction entre 0 et 1.
        cost = cost * Lerp(level / boost.untilLevel, boost.first, boost.last)
    end

    return math.max(1, math.floor(cost))
end

--- XP cumulée nécessaire pour atteindre `level` depuis 0.
--- Utilisé par le menu et les commandes admin (pas dans une boucle chaude).
--- @param tuning table  Réglage à simuler (défaut : le réglage courant).
function LBDH_SPEC.TotalXPForLevel(level, tuning)
    tuning = tuning or LBDH_SPEC.Tuning

    local total = 0
    for i = 0, math.floor(level) - 1 do
        total = total + LBDH_SPEC.XPToNext(i, tuning)
    end
    return total
end

--- Heures de jeu nécessaires pour atteindre `level` dans une spécialité.
--- @param tuning table  Réglage à simuler (défaut : le réglage courant).
function LBDH_SPEC.HoursForLevel(level, tuning)
    local perHour = (3600 / cfg.XPInterval) * cfg.XPPerTick
    if perHour <= 0 then return 0 end

    return LBDH_SPEC.TotalXPForLevel(level, tuning) / perHour
end

--- Niveaux de palier réellement utilisés par les spécialités, triés.
--- Sert à l'aperçu de l'onglet Progression : inutile d'afficher le niveau 45
--- si aucun palier ne l'exige.
function LBDH_SPEC.GetTierLevels()
    LBDH_SPEC.EnsureBuilt()

    local seen, levels = {}, {}

    for _, spec in pairs(LBDH_SPEC.Specialities) do
        for _, tier in ipairs(spec.tiers) do
            if tier.level > 0 and not seen[tier.level] then
                seen[tier.level] = true
                levels[#levels + 1] = tier.level
            end
        end
    end

    table.sort(levels)
    return levels
end

--- Palier actuel (le plus haut atteint) pour un niveau donné. Peut être nil.
function LBDH_SPEC.GetCurrentTier(specId, level)
    local spec = LBDH_SPEC.Specialities[specId]
    if not spec then return nil end

    local current
    for _, tier in ipairs(spec.tiers) do
        if level >= tier.level then current = tier else break end
    end
    return current
end

--- Prochain palier non atteint. Peut être nil (tous débloqués).
function LBDH_SPEC.GetNextTier(specId, level)
    local spec = LBDH_SPEC.Specialities[specId]
    if not spec then return nil end

    for _, tier in ipairs(spec.tiers) do
        if level < tier.level then return tier end
    end
    return nil
end

--- Formate une durée en secondes -> "12h 34min".
function LBDH_SPEC.FormatTime(seconds)
    seconds = math.max(0, math.floor(seconds or 0))

    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)

    if h > 0 then return string.format("%dh %02dmin", h, m) end
    if m > 0 then return string.format("%dmin", m) end
    return string.format("%ds", seconds)
end

