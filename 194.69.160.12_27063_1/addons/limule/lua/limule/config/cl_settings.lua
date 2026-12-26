-- oink.industries
-- lua source: addons/limule/lua/limule/config/cl_settings.lua
--[[ Préférences du joueur : typées, gardées sur son PC avec celles de la lib (Limule.Prefs, data/limule/prefs.json).
       A.Settings.Define("sound", { type = "bool", default = true, name = "Sons", onChange = function(new, old) end })
         -> clé <addon>.sound (jusqu'à la 3.0.3 : convar limule_<addon>_sound, reprise une fois)
       A.Settings.Get("sound")          A.Settings.Set("sound", false)
     Types : bool, int, float (min / max), string (max), choice (choices = { ... }).
       Choix : des valeurs ({ "a", "b" }), ou { value = "a", label = "Texte ou clé i18n" }, ou des valeurs + labels = { a = "..." }.
     onChange est appelé dès que la valeur change (menu, Q > Options ou Set). ]]--

Limule.Settings = Limule.Settings or {}
local S = Limule.Settings
S.List = S.List or {}  -- [addon] = { défs dans l'ordre }

local TYPES = { bool = true, int = true, float = true, string = true, choice = true }

local Prefs = Limule.Prefs
local MIGRATE = { bool = "bool", int = "number", float = "number", string = "string", choice = "string" }

--[[ Choix d'une préférence, toujours sous la même forme : { { value = v, label = "texte affiché" }, ... }.
     Utilisé par Get, la page Préférences et le menu Q. ]]--
function S.Choices(def)
    local out = {}
    for _, c in ipairs(def.choices or {}) do
        local value = istable(c) and c.value or c
        if value ~= nil then
            local label = istable(c) and c.label or def.labels and def.labels[value]
            out[#out + 1] = { value = value, label = Limule.Text(label) or tostring(value) }
        end
    end
    return out
end

-- Valeur typée et bornée : raw tel qu'enregistré (ou demandé par Set).
local function normalize(def, raw)
    local t = def.type
    if t == "bool" then
        if raw == nil then return def.default == true end
        return raw == true or raw == 1 or raw == "1"
    end
    if t == "int" or t == "float" then
        local v = tonumber(raw) or tonumber(def.default) or 0
        if def.min then v = math.max(v, def.min) end
        if def.max then v = math.min(v, def.max) end
        if t == "int" then v = math.Round(v) end
        return v
    end
    if t == "choice" then
        -- La valeur du choix (nombre compris), même si elle a été enregistrée en texte ; sinon le défaut.
        if raw ~= nil then
            for _, c in ipairs(S.Choices(def)) do
                if tostring(c.value) == tostring(raw) then return c.value end
            end
        end
        return def.default
    end
    if raw == nil then raw = def.default end
    return string.sub(tostring(raw == nil and "" or raw), 1, def.max or 255)
end

local function read(def) return normalize(def, Prefs.Get(def.pref)) end

-- onChange + hook si la valeur a changé depuis la dernière fois (menu, Q > Options ou Set).
local function notify(def)
    local old, new = def.last, read(def)
    def.last = new
    if old == new then return end
    if def.onChange then Limule.Try("setting " .. def.pref, def.onChange, new, old) end
    Limule.Hooks.Run("Limule.SettingChanged", def.addon, def.key, new, old)
end

local function find(addonId, key)
    for _, def in ipairs(S.List[addonId] or {}) do
        if def.key == key then return def end
    end
end

function S.Define(addonId, key, def)
    if not isstring(key) or not string.match(key, "^[%a_][%w_]*$") then
        error("Limule.Settings.Define(" .. addonId .. "): invalid key " .. tostring(key), 2)
    end
    if not TYPES[def.type] then error("Limule.Settings.Define(" .. addonId .. "." .. key .. "): unknown type " .. tostring(def.type), 2) end

    def.key = key
    def.addon = addonId
    def.pref = addonId .. "." .. key
    Prefs.Migrate(def.pref, "limule_" .. addonId .. "_" .. key, MIGRATE[def.type])

    local list = S.List[addonId] or {}
    S.List[addonId] = list
    local existing = find(addonId, key)
    if existing then
        for i, d in ipairs(list) do if d == existing then list[i] = def end end
    else
        list[#list + 1] = def
    end

    def.last = read(def)
    Prefs.OnChange(def.pref, "Limule.Settings", function() notify(def) end)
    return def
end

function S.Get(addonId, key)
    local def = find(addonId, key)
    if not def then return nil end
    return read(def)
end

function S.Set(addonId, key, value)
    local def = find(addonId, key)
    if not def then error("Limule.Settings.Set: unknown setting " .. addonId .. "." .. tostring(key), 2) end
    if def.type == "bool" then value = value and true or false end
    Prefs.Set(def.pref, normalize(def, value))
    notify(def)
end

function S.For(addonId)
    return {
        Define = function(key, def) return S.Define(addonId, key, def) end,
        Get = function(key) return S.Get(addonId, key) end,
        Set = function(key, value) return S.Set(addonId, key, value) end,
    }
end

