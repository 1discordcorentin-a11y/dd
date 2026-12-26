-- oink.industries
-- lua source: addons/lbdh_job_models/lua/lbdh_job_models/sh_catalog.lua
--[[---------------------------------------------------------------------------
    LBDH — Playermodels des jobs · catalogue des tenues disponibles
    ---------------------------------------------------------------------------
    Le problème que ça règle : les fichiers `player_manager.AddValidModel` des
    addons PM se périment dès qu'on ajoute ou retire une tenue sans rééditer le
    lua. Se fier à `list.Get("PlayerOptionsModel")` afficherait donc des tenues
    mortes et cacherait les nouvelles.

    On construit le catalogue en balayant le DISQUE (searchpath "GAME", qui voit
    les .gma Workshop montés), sur une liste de dossiers racines configurable.
    Les modèles déclarés proprement et ceux déjà utilisés par un job sont
    ajoutés par-dessus, pour ne jamais perdre une tenue en cours d'usage.
-----------------------------------------------------------------------------]]

LBDH = LBDH or {}
LBDH.JobModels = LBDH.JobModels or {}

local JM = LBDH.JobModels

-- Dossiers balayés par défaut. Un dossier absent est simplement ignoré : la
-- liste peut donc couvrir des addons pas encore montés sans rien casser.
JM.DefaultRoots = {
    "models/combat",                -- US : infanterie, blindés, médic, MP, radio
    "models/formal",                -- US : tenues de cérémonie
    "models/models",                -- US : HBT, M43, pilotes · ALL : smocks camo
    "models/hts",                   -- ALL : ComradeBear pm0v3 (Waffen-SS)
    "models/ad",                    -- ALL : Luftwaffe (si le pack revient)
    "models/jacket_luftwaffe_lf",   -- ALL : veste cuir Luftwaffe
    "models/paratrooper",           -- ALL : Fallschirmjäger (si le pack revient)
    "models/civil",                 -- Civils
    "models/priest",
    "models/players",
    "models/player/group01",        -- HL2, pour les jobs Spawn / Event
}

local MAX_DEPTH = 10     -- garde-fou contre une racine trop large (models/ tout court)
local MAX_MODELS = 8000  -- garde-fou mémoire / temps de scan

local cache        -- { "models/..." = true }
local cacheOptions -- { { value =, label = }, ... } trié

--- Efface le cache : le prochain appel rebalaye le disque.
function JM.Invalidate()
    cache, cacheOptions = nil, nil
end

-- Un `c_*.mdl` est un modèle de vue (mains/arme), jamais un playermodel.
local function isPlayerModelFile(name)
    return string.sub(name, -4) == ".mdl" and string.sub(name, 1, 2) ~= "c_"
end

-- `count` est un compteur mutable partagé : table.Count() à chaque dossier
-- coûterait un parcours complet du résultat à chaque niveau de récursion.
local function scanDir(dir, depth, out, count)
    if depth > MAX_DEPTH or count.n >= MAX_MODELS then return end

    local files, dirs = file.Find(dir .. "/*", "GAME")

    for _, name in ipairs(files or {}) do
        if isPlayerModelFile(name) then
            local path = string.lower(dir .. "/" .. name)
            if not out[path] then
                out[path] = true
                count.n = count.n + 1
            end
        end
    end

    for _, sub in ipairs(dirs or {}) do
        scanDir(dir .. "/" .. sub, depth + 1, out, count)
    end
end

-- Racines : celles de la config si elle est chargée, sinon les défauts.
local function roots()
    local cfg = LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Get("jobmodels")
    local raw = cfg and cfg.Roots

    if not isstring(raw) or raw == "" then return JM.DefaultRoots end

    local list = {}
    for line in string.gmatch(raw, "[^\r\n]+") do
        local dir = string.Trim(line)
        dir = string.gsub(dir, "\\", "/")
        dir = string.gsub(dir, "/+$", "")
        if dir ~= "" and string.sub(dir, 1, 7) == "models/" then
            list[#list + 1] = string.lower(dir)
        end
    end

    return #list > 0 and list or JM.DefaultRoots
end

--- Toutes les tenues connues. Retourne une table { chemin = true }.
function JM.All()
    if cache then return cache end

    local out, count = {}, { n = 0 }

    for _, dir in ipairs(roots()) do
        scanDir(dir, 1, out, count)
    end

    -- Modèles déclarés proprement par un addon PM.
    for _, mdl in pairs(list.Get("PlayerOptionsModel") or {}) do
        if isstring(mdl) and mdl ~= "" then out[string.lower(mdl)] = true end
    end

    -- Modèles déjà posés sur un job : jamais perdus, même hors des racines.
    for _, job in pairs(RPExtraTeams or {}) do
        local m = job.model
        if isstring(m) then
            out[string.lower(m)] = true
        elseif istable(m) then
            for _, path in ipairs(m) do
                if isstring(path) and path ~= "" then out[string.lower(path)] = true end
            end
        end
    end

    cache = out
    return out
end

-- « models/combat/infantry/en/m37_s1_01.mdl » -> « combat/infantry/en », « m37_s1_01 ».
local function splitPath(path)
    local rel = string.sub(path, 8)                 -- retire "models/"
    local dir, name = string.match(rel, "^(.*)/([^/]+)$")
    if not name then return "", string.StripExtension(rel) end
    return dir, string.StripExtension(name)
end

--- Libellé lisible : « m37_s1_01 — combat/infantry/en ».
-- Le nom de fichier d'abord (c'est ce qui identifie la tenue), le dossier
-- ensuite (c'est ce qui donne le corps et le grade).
function JM.Label(path)
    local dir, name = splitPath(path)
    if dir == "" then return name end

    return name .. "  —  " .. dir
end

--- Options pour les pickers LimuleLib : { { value = chemin, label = ... }, ... }.
-- `short` et `group` servent à la fenêtre de sélection multiple : le nom seul
-- sur la ligne, le dossier comme filtre dans la colonne de gauche.
function JM.Options()
    if cacheOptions then return cacheOptions end

    local out = {}
    for path in pairs(JM.All()) do
        local dir, name = splitPath(path)
        out[#out + 1] = { value = path, label = JM.Label(path), short = name, group = dir }
    end

    -- Tri sur le chemin : les tenues d'un même corps/grade restent groupées.
    table.sort(out, function(a, b) return a.value < b.value end)

    cacheOptions = out
    return out
end

--- Liste triée des chemins (pour le sélecteur visuel).
function JM.Paths()
    local out = {}
    for path in pairs(JM.All()) do out[#out + 1] = path end
    table.sort(out)
    return out
end

-- ===== Jobs =================================================================

--- Nom -> table du job, pour tous les jobs DarkRP.
function JM.JobsByName()
    local out = {}
    for _, job in pairs(RPExtraTeams or {}) do
        if isstring(job.name) and job.name ~= "" then out[job.name] = job end
    end
    return out
end

--- Tous les jobs, triés par catégorie puis par ordre d'affichage.
-- Retourne { { name =, category =, side =, job = }, ... }.
function JM.JobList()
    local out = {}

    for _, job in pairs(RPExtraTeams or {}) do
        if isstring(job.name) and job.name ~= "" then
            out[#out + 1] = {
                name     = job.name,
                category = job.category or "Sans catégorie",
                side     = job.side,
                sort     = job.sortOrder or 0,
                job      = job,
            }
        end
    end

    table.sort(out, function(a, b)
        if a.category ~= b.category then return a.category < b.category end
        if a.sort ~= b.sort then return a.sort < b.sort end
        return a.name < b.name
    end)

    return out
end

--- Modèles actuellement posés sur un job, en liste de chemins minuscules.
function JM.JobModelsOf(job)
    local out = {}
    if not istable(job) then return out end

    local m = job.model
    if isstring(m) then
        out[1] = string.lower(m)
    elseif istable(m) then
        for _, path in ipairs(m) do
            if isstring(path) and path ~= "" then out[#out + 1] = string.lower(path) end
        end
    end

    return out
end

-- Le catalogue change quand des addons sont montés ou les jobs rechargés.
hook.Add("OnReloaded", "LBDH.JobModels.InvalidateCatalog", JM.Invalidate)
hook.Add("loadCustomDarkRPItems", "LBDH.JobModels.InvalidateCatalog", JM.Invalidate)

concommand.Add("lbdh_jobmodels_rescan", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end

    JM.Invalidate()
    local n = table.Count(JM.All())

    local msg = string.format("Catalogue de tenues rebalayé : %d modèle(s).", n)
    if IsValid(ply) and CLIENT and JM.Notifier then
        JM.Notifier(msg, "SUCCESS", 5) -- notification de LimuleLib v3, sinon le chat (cl_picker.lua)
    else
        print("[LBDH] " .. msg)
    end
end)

