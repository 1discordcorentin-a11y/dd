-- oink.industries
-- lua source: addons/limule/lua/limule/core/cl_prefs.lua
--[[ Préférences du joueur, sur son PC : un seul fichier data/limule/prefs.json, plutôt qu'une convar chacune
     (la console n'en est plus remplie). Elles se règlent dans le menu (Préférences) ou dans Q > Options.
       Limule.Prefs.Get("ui.scale", 1)                    valeur, ou le défaut
       Limule.Prefs.Set("ui.scale", 1.2)                  appliqué tout de suite, enregistré peu après
       Limule.Prefs.OnChange("ui.scale", "MonId", function(new, old) end)
     Valeurs simples : nombre, texte, booléen. Clés de la lib : ui.scale, ui.theme, ui.sounds, ui.sounds_hover,
     ui.sounds_volume, notify.legacy, lang, lang_hint, experimental, devtools ; d'un addon (Limule.Settings) :
     <addon>.<clé>. Les anciennes convars (limule_ui_scale...) sont reprises une fois, au premier lancement. ]]--

Limule.Prefs = Limule.Prefs or {}
local P = Limule.Prefs
P.Listeners = P.Listeners or {} -- clé -> { id -> fn }

local DIR, PATH = "limule", "limule/prefs.json"
local log = Limule.Log("limule")

local function load()
    local raw = file.Read(PATH, "DATA")
    if not raw then
        P.Fresh = true
        return {}
    end
    local t = util.JSONToTable(raw, false, true)
    if istable(t) then return t end
    -- Fichier abîmé : gardé à côté, les préférences repartent des valeurs par défaut.
    file.Write(DIR .. "/prefs_broken.json", raw)
    log.warn("data/%s unreadable: default preferences used (old file kept as prefs_broken.json)", PATH)
    return {}
end

P.Values = P.Values or load()

local function save()
    if not file.IsDir(DIR, "DATA") then file.CreateDir(DIR) end
    file.Write(PATH, util.TableToJSON(P.Values, true))
end

-- Enregistré une demi-seconde après le dernier changement (un curseur en envoie plusieurs).
local function schedule()
    timer.Create("Limule.Prefs.Save", 0.5, 1, save)
end
hook.Add("ShutDown", "Limule.Prefs", function()
    if timer.Exists("Limule.Prefs.Save") then
        timer.Remove("Limule.Prefs.Save")
        save()
    end
end)

function P.Get(key, default)
    local v = P.Values[key]
    if v == nil then return default end
    return v
end

function P.Set(key, value)
    local old = P.Values[key]
    if old == value then return end
    P.Values[key] = value
    schedule()
    for id, fn in pairs(P.Listeners[key] or {}) do
        Limule.Try("pref " .. key .. " " .. tostring(id), fn, value, old)
    end
end

function P.OnChange(key, id, fn)
    P.Listeners[key] = P.Listeners[key] or {}
    P.Listeners[key][id] = fn
end

--[[ Reprise d'une ancienne convar (jusqu'à la 3.0.3) : seulement au premier lancement, et si la clé est vide.
     kind : "number", "bool" ou "string". La convar est recréée le temps de lire la valeur que GMod a gardée. ]]--
function P.Migrate(key, convar, kind)
    if not P.Fresh or P.Values[key] ~= nil then return end
    local cv = GetConVar(convar) or CreateClientConVar(convar, "", true, false)
    local s = cv and cv:GetString() or ""
    if s == "" then return end
    local v = s
    if kind == "number" then v = tonumber(s) end
    if kind == "bool" then v = s ~= "0" end
    if v == nil then return end
    P.Values[key] = v
    schedule()
end

-- Premier lancement : le fichier est créé même sans changement, pour ne reprendre les convars qu'une fois.
if P.Fresh then schedule() end

