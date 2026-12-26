-- oink.industries
-- lua source: addons/limule/lua/limule/config/sh_config.lua
--[[ Config serveur éditable, déclarée dans un fichier PARTAGÉ (l'éditeur a besoin du schéma).
       local cfg = A.Config({
           name = "Discord Suite",
           perm = "limdiscord.config",          -- défaut "<addon>.config", déclarée toute seule (superadmin)
           bind = LimDiscord.Config,            -- valeurs recopiées dans cette table à chaque application
           fields = {
               { key = "ClientID", type = "string", max = 32, client = true, pattern = "^%d*$" },
               { key = "ClientSecret", type = "string", secret = true },
               { key = "Points", type = "int", default = 450, min = 0, max = 100000, validate = fn },
           },
           onApply = function(values, changed) end,   -- serveur et client (le client ne voit que ses champs)
       })
       Limule.Config.Get("limdiscord", "Points")
     Par défaut un champ reste sur le serveur ; client = true l'envoie à tous les joueurs.
     secret = true : stocké dans Limule.Secrets, jamais envoyé, l'éditeur ne voit que « défini » ou « vide ».
     name, desc, category, placeholder, labels : texte, clé de traduction ou { clé, vars }, traduits à
     l'affichage dans la langue de chacun (Limule.Text) ; ne pas appeler L() au chargement.
     Types : int float bool string text choice rank list strlist map levelmap pickmap custom.
     rank : un rang du serveur, choisi dans la liste de l'admin mod (Limule.Perm.Groups) ; un rang que la liste ne
     connaît pas encore (admin mod pas chargé, rang créé plus tard) reste accepté s'il a un nom valable. Aussi dans
     les colonnes d'une list. ]]--

Limule.Config = Limule.Config or {}
local C = Limule.Config
C.List = C.List or {}

local TYPES = {
    int = true, float = true, bool = true, string = true, text = true, choice = true,
    list = true, strlist = true, map = true, levelmap = true, pickmap = true, custom = true,
}
local CONTAINER = { list = true, strlist = true, map = true, levelmap = true, pickmap = true }

local function copy(v)
    if istable(v) then return table.Copy(v) end
    return v
end

local function defaultOf(f)
    if f.default ~= nil then return copy(f.default) end
    if CONTAINER[f.type] then return {} end
    if f.type == "bool" then return false end
    if f.type == "int" or f.type == "float" then return 0 end
    if f.type == "string" or f.type == "text" then return "" end
    return nil
end

local function clampNumber(v, f, int)
    v = tonumber(v)
    if v == nil or v ~= v then v = tonumber(f.default) or 0 end
    if f.min then v = math.max(v, f.min) end
    if f.max then v = math.min(v, f.max) end
    if int then v = math.Round(v) end
    return v
end

local function cleanString(v, max, keepNewlines)
    v = tostring(v)
    return Limule.String.Sanitize(v, { max = max, newlines = keepNewlines })
end

local function allowedChoices(f)
    if f.choices then return f.choices end
    if f.options then
        local ok, opts = pcall(f.options)
        if ok and istable(opts) then
            local out = {}
            for _, o in ipairs(opts) do out[#out + 1] = istable(o) and o.value or o end
            return out
        end
    end
end

local sanitizeValue

-- Une entrée de list : chaque sous-champ passe par son propre schéma.
local function sanitizeEntry(f, entry)
    local e = {}
    for _, sub in ipairs(f.entry or {}) do e[sub.key] = sanitizeValue(sub, entry[sub.key]) end
    return e
end

-- Liste de chaînes non vides, chacune bornée.
local function stringList(list, maxItems, itemMax)
    local out = {}
    for _, s in ipairs(list) do
        if #out >= maxItems then break end
        if isstring(s) and s ~= "" then out[#out + 1] = cleanString(s, itemMax) end
    end
    return out
end

-- Contenu d'une entrée de levelmap : { classe = niveau }, ou l'ancien format liste de classes.
local function levelInner(f, sub)
    local inner = {}
    for class, lvl in pairs(sub) do
        local cls, level
        if isstring(class) and class ~= "" then
            cls, level = class, tonumber(lvl) or 0
        elseif isnumber(class) and isstring(lvl) and lvl ~= "" then
            cls, level = lvl, 0
        end
        if cls then
            if f.levelMin then level = math.max(level, f.levelMin) end
            if f.levelMax then level = math.min(level, f.levelMax) end
            inner[cleanString(cls, 128)] = math.Round(level)
        end
    end
    return inner
end

-- Table clé (chaîne) -> valeur, bornée à maxItems ; convert(v) renvoie nil pour écarter l'entrée.
local function keyedMap(v, maxItems, convert)
    local out, n = {}, 0
    if not istable(v) then return out end
    for k, item in pairs(v) do
        if n >= maxItems then break end
        if isstring(k) and k ~= "" then
            local converted = convert(item)
            if converted ~= nil then
                out[cleanString(k, 128)] = converted
                n = n + 1
            end
        end
    end
    return out
end

-- Convertit et borne une valeur selon son champ. Jamais d'erreur : ce qui ne va pas prend le défaut.
function sanitizeValue(f, v)
    if v == nil then return defaultOf(f) end
    local t = f.type

    if t == "bool" then
        return v == true or v == 1 or v == "1" or v == "true"
    elseif t == "int" or t == "float" then
        return clampNumber(v, f, t == "int")
    elseif t == "string" then
        return cleanString(v, f.max or 255, false)
    elseif t == "text" then
        return cleanString(v, f.max or 8192, true)
    elseif t == "choice" then
        local allowed = allowedChoices(f)
        if allowed and table.HasValue(allowed, v) then return v end
        if f.rank and Limule.Perm.IsGroupName(v) then return v end
        return defaultOf(f)
    elseif t == "list" then
        local out = {}
        if not istable(v) then return out end
        for _, entry in ipairs(v) do
            if #out >= (f.maxItems or 500) then break end
            if istable(entry) then out[#out + 1] = sanitizeEntry(f, entry) end
        end
        return out
    elseif t == "strlist" then
        if not istable(v) then return {} end
        return stringList(v, f.maxItems or 1000, f.itemMax or 255)
    elseif t == "map" then
        return keyedMap(v, f.maxItems or 500, function(list)
            if istable(list) then return stringList(list, 1000, 255) end
        end)
    elseif t == "levelmap" then
        return keyedMap(v, f.maxItems or 500, function(sub)
            if istable(sub) then return levelInner(f, sub) end
        end)
    elseif t == "pickmap" then
        return keyedMap(v, f.maxItems or 500, function(num) return clampNumber(num, f, true) end)
    end
    return nil  -- custom : pas de valeur
end

C._sanitizeValue = sanitizeValue

-- Toutes les valeurs d'une config, complétées par les défauts. only(f) filtre les champs gardés.
function C._sanitize(def, incoming, only)
    incoming = incoming or {}
    local out = {}
    for _, f in ipairs(def.fields) do
        if f.type ~= "custom" and (not only or only(f)) then
            out[f.key] = sanitizeValue(f, incoming[f.key])
        end
    end
    return out
end

local function isClient(f) return f.client == true and not f.secret end
C._isClient = isClient

-- Recopie dans la table bind et lance onApply.
function C._apply(def, changed)
    if def.bind then
        for k, v in pairs(def._values) do def.bind[k] = v end
    end
    if def.onApply then Limule.Try("config " .. def.id .. " onApply", def.onApply, def._values, changed or {}) end
    Limule.Hooks.Run("Limule.ConfigApplied", def.id, changed or {})
end

-- rank -> choice dont les options sont les rangs du serveur (lus à chaque affichage).
local function rankOptions() return Limule.Perm.Groups() end
local function normalizeRanks(fields)
    for _, f in ipairs(fields) do
        if istable(f) and f.type == "rank" then
            f.type, f.rank = "choice", true
            f.options = f.options or rankOptions
            if f.default == nil then f.default = "user" end
        end
        if istable(f) and istable(f.entry) then normalizeRanks(f.entry) end
    end
end

local function checkFields(id, fields)
    local seen = {}
    for i, f in ipairs(fields) do
        if not isstring(f.key) or not string.match(f.key, "^[%a_][%w_]*$") then
            error("Limule.Config(" .. id .. "): field #" .. i .. " needs a key (letters, digits, _)", 3)
        end
        if seen[f.key] then error("Limule.Config(" .. id .. "): duplicate field " .. f.key, 3) end
        seen[f.key] = true
        if not TYPES[f.type] then error("Limule.Config(" .. id .. "): field " .. f.key .. " has unknown type " .. tostring(f.type), 3) end
        if f.secret and f.type ~= "string" and f.type ~= "text" then
            error("Limule.Config(" .. id .. "): secret field " .. f.key .. " must be string or text", 3)
        end
        if f.secret and f.client then error("Limule.Config(" .. id .. "): field " .. f.key .. " cannot be secret and client", 3) end
    end
    return seen
end

function C.Register(def)
    if not istable(def) or not Limule.IsValidId(def.id) then
        error("Limule.Config.Register: invalid id " .. tostring(def and def.id), 2)
    end
    def.fields = def.fields or {}
    normalizeRanks(def.fields)
    def.byKey = {}
    checkFields(def.id, def.fields)
    for _, f in ipairs(def.fields) do def.byKey[f.key] = f end
    def.name = def.name or def.id
    def.perm = def.perm or (def.id .. ".config")

    Limule.Perm.Register(def.perm, { min = "superadmin", desc = "Edit the config " .. Limule.Text(def.name, "en") })
    C.List[def.id] = def
    C._Load(def)  -- serveur : fichier + secrets ; client : défauts des champs client
    return def
end

function C.Get(id, key)
    local def = C.List[id]
    if not def then return nil end
    if key == nil then return def._values end
    return def._values[key]
end

-- === Réseau ===================================================================
-- Les valeurs (tables imbriquées) voyagent en JSON compressé. Un message net fait 64 Ko au plus : tous les
-- blocs d'un même message tiennent ensemble dans C.MAX_BLOB (60 000 octets compressés). Au-delà, la config passe
-- par le stream (net/sh_stream.lua), jusqu'à C.MAX_STREAM octets de JSON. Plus gros encore : la lib le dit
-- (éditeur, console, Santé) au lieu de laisser l'éditeur attendre.

local N = Limule.Net
C.MAX_BLOB = 60000
C.MAX_STREAM = 4000000 -- octets de JSON (4 000 Ko)
local MAX_BLOB = C.MAX_BLOB

-- Bloc prêt à écrire (JSON compressé) ; #C._pack(t) = sa taille sur le réseau, à 2 octets près.
function C._pack(tbl)
    return util.Compress(util.TableToJSON(tbl or {}) or "{}") or ""
end

-- Taille de plusieurs blocs pour un même message (en-tête de 2 octets par bloc compris).
function C._packSize(raws)
    local n = 0
    for _, raw in ipairs(raws) do n = n + #raw + 2 end
    return n
end

-- « 61 » pour 60 001 octets : arrondi au Ko supérieur, pour les messages.
function C._kb(bytes)
    return math.ceil((bytes or 0) / 1000)
end

function C._writeRaw(raw)
    if #raw > MAX_BLOB then error("config payload too big (" .. #raw .. " bytes compressed)", 2) end
    net.WriteUInt(#raw, 16)
    net.WriteData(raw, #raw)
end

function C._writeBlob(tbl)
    C._writeRaw(C._pack(tbl))
end

function C._readBlob()
    local len = net.ReadUInt(16)
    if len > MAX_BLOB then return nil end
    local raw = len > 0 and net.ReadData(len) or ""
    -- Plafond donné à Decompress : 60 Ko piégés ne se déplient pas en centaines de Mo avant le contrôle.
    local json = raw ~= "" and util.Decompress(raw, MAX_BLOB * 20) or nil
    if not json or #json > MAX_BLOB * 20 then return nil end
    return util.JSONToTable(json, false, true) -- clés des champs map gardées en chaînes
end

-- Réponse à l'ouverture de l'éditeur (limule.config.full), avant les blocs.
-- OPEN_STREAM : la config arrive par limule.config.full_big (taille en octets juste après).
C.OPEN_OK, C.OPEN_DENIED, C.OPEN_TOO_BIG, C.OPEN_STREAM = 0, 1, 2, 3

-- Un éditeur peut-il envoyer une sauvegarde par le stream ? Il doit pouvoir modifier au moins une config
-- (contrôlé avant de réserver la mémoire ; la config visée est revérifiée à l'arrivée).
local function canEditAny(ply)
    for _, def in pairs(C.List) do
        if Limule.Perm.Has(ply, def.perm) then return true end
    end
    return false
end

-- Valeurs des champs client : tout à l'arrivée, puis seulement ce qui change.
N.Message("limule.config.values", { dir = "toClient" })
-- L'éditeur demande une config complète (perm vérifiée par le serveur, config par config).
N.Message("limule.config.open", { dir = "toServer", rate = 5, public = true, schema = { id = "str(64)" } })
N.Message("limule.config.full", { dir = "toClient" })
-- Sauvegarde : champs modifiés + empreintes des valeurs vues à l'ouverture + champs forcés après un conflit.
-- Sans perm réseau (elle dépend de la config) : le handler la vérifie avant de lire. 65 000 : un message client fait 64 Ko au plus.
N.Message("limule.config.save", { dir = "toServer", rate = 2, maxBytes = 65000, public = true })
N.Message("limule.config.result", { dir = "toClient" })
-- Prévient les éditeurs ouverts qu'une config a changé.
N.Message("limule.config.changed", { dir = "toClient", schema = { id = "str(64)", rev = "u32", by = "str(64)" } })
-- Les mêmes, en JSON par le stream, quand une config ne tient pas dans un message.
N.Message("limule.config.values_big", { dir = "toClient", stream = true, maxBytes = C.MAX_STREAM })
N.Message("limule.config.full_big", { dir = "toClient", stream = true, maxBytes = C.MAX_STREAM })
N.Message("limule.config.save_big", { dir = "toServer", stream = true, maxBytes = C.MAX_STREAM, rate = 1, public = true, allow = canEditAny })
N.Message("limule.config.result_big", { dir = "toClient", stream = true, maxBytes = C.MAX_STREAM })

-- Champs visibles côté client (pour l'éditeur et la diffusion).
function C.ClientFields(def)
    local out = {}
    for _, f in ipairs(def.fields) do
        if isClient(f) then out[#out + 1] = f.key end
    end
    return out
end

