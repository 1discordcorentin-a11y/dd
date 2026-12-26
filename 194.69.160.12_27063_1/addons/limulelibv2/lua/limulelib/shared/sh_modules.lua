-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_modules.lua
--[[ LimuleLib v2 — chargeur de modules.

     Un module = un dossier dans limulelib/modules/<id>/ :
       sh_module.lua                   manifeste (métadonnées + dépendances)
       sv_*.lua / cl_*.lua / sh_*.lua  code du module (réalm par préfixe)

     Le manifeste remplit la table globale MODULE :
       MODULE.Name, MODULE.Author, MODULE.Version, MODULE.Description
       MODULE.Dependencies = { "autre_id" }   (optionnel)
       MODULE.Enabled = false                 (optionnel — désactive le module)
       function MODULE:OnLoaded() end          (optionnel — appelé une fois chargé)

     Un module peut être livré/vendu comme addon séparé : il lui suffit de
     déposer son dossier dans lua/limulelib/modules/, GMod fusionne les chemins.
     Dans le code d'un module, capture la table : `local MODULE = MODULE`. ]]

LimuleLib = LimuleLib or {}
LimuleLib.Module = LimuleLib.Module or {}
LimuleLib.Modules = LimuleLib.Modules or {}                 -- id -> MODULE (chargé)
LimuleLib.DisabledModules = LimuleLib.DisabledModules or {} -- id -> true pour forcer la désactivation

local PATH = "limulelib/modules"
local log = LimuleLib.Debugger and LimuleLib.Debugger("modules") or function() end

-- API -----------------------------------------------------------------------

function LimuleLib.Module.Get(id) return LimuleLib.Modules[id] end
function LimuleLib.Module.IsLoaded(id) return LimuleLib.Modules[id] ~= nil end
function LimuleLib.Module.GetAll() return LimuleLib.Modules end

-- Interne -------------------------------------------------------------------

-- Charge récursivement le code d'un module (hors manifeste), par réalm.
local function loadCode(dir)
    local files, dirs = file.Find(dir .. "/*", "LUA")
    for _, f in ipairs(files) do
        if f ~= "sh_module.lua" and string.GetExtensionFromFilename(f) == "lua" then
            local path = dir .. "/" .. f
            -- Isolé : un fichier qui plante n'interrompt pas le chargement des suivants.
            LimuleLib.SafeCall("module:" .. path, LimuleLib.IncludeRealm, path)
        end
    end
    for _, d in ipairs(dirs) do
        loadCode(dir .. "/" .. d)
    end
end

-- Lit le manifeste et retourne la table MODULE (sans charger le code).
local function discover(id)
    MODULE = {
        ID = id,
        Name = id,
        Author = "Inconnu",
        Version = "1.0.0",
        Description = "",
        Dependencies = {},
        Enabled = true,
        Folder = PATH .. "/" .. id,
    }

    local manifest = PATH .. "/" .. id .. "/sh_module.lua"
    if file.Exists(manifest, "LUA") then
        -- Isolé : un manifeste cassé -> module découvert avec ses valeurs par défaut.
        LimuleLib.SafeCall("manifest:" .. id, LimuleLib.IncludeRealm, manifest)
    end

    local m = MODULE
    MODULE = nil
    return m
end

-- Charge tous les modules présents, en respectant activation + dépendances.
function LimuleLib.Module.LoadAll()
    local _, dirs = file.Find(PATH .. "/*", "LUA")
    if not dirs or #dirs == 0 then return end

    -- Passe 1 : découverte des manifestes (métadonnées uniquement).
    local discovered = {}
    for _, id in ipairs(dirs) do
        discovered[id] = discover(id)
    end
    -- Exposé pour le menu admin (inclut les modules désactivés/non chargés).
    LimuleLib.Module.Discovered = discovered

    -- Passe 2 : chargement dans l'ordre des dépendances.
    local done = {}

    local function tryLoad(id, stack)
        if done[id] then return true end

        local mod = discovered[id]
        if not mod then return false end

        if LimuleLib.DisabledModules[id] or mod.Enabled == false then
            log("désactivé :", id)
            return false
        end

        stack = stack or {}
        if stack[id] then
            log("dépendance circulaire :", id)
            return false
        end
        stack[id] = true

        for _, dep in ipairs(mod.Dependencies or {}) do
            if not tryLoad(dep, stack) then
                log("'" .. id .. "' ignoré : dépendance manquante '" .. dep .. "'")
                return false
            end
        end

        MODULE = mod
        LimuleLib.SafeCall("module-load:" .. id, loadCode, mod.Folder)
        if isfunction(mod.OnLoaded) then
            LimuleLib.SafeCall("module-onloaded:" .. id, mod.OnLoaded, mod)
        end
        MODULE = nil

        mod.Loaded = true
        LimuleLib.Modules[id] = mod
        done[id] = true
        log("chargé : " .. mod.Name .. " v" .. mod.Version)
        return true
    end

    for id in pairs(discovered) do
        tryLoad(id)
    end
end

-- Hot-reload (dev) : ré-inclut le code d'un module + rappelle OnLoaded, sur le réalm
-- courant (sv/sh en serveur, cl/sh en client). Le client local (jonction) relit le
-- disque. Retourne ok, err. À utiliser en dev — un module qui append dans une table
-- au chargement peut doubler ses entrées.
function LimuleLib.Module.Reload(id)
    local mod = (LimuleLib.Module.Discovered or {})[id] or LimuleLib.Modules[id]
    if not mod then return false, "module inconnu" end

    --[[ Discovered contient AUSSI les modules desactives : sans ce garde, un
         limulelib_reload chargeait un module que LoadAll avait refuse. ]]--
    if LimuleLib.DisabledModules[id] or mod.Enabled == false then
        return false, "module desactive"
    end

    MODULE = mod
    LimuleLib.SafeCall("module-reload:" .. id, loadCode, mod.Folder)
    if isfunction(mod.OnLoaded) then
        LimuleLib.SafeCall("module-reload-onloaded:" .. id, mod.OnLoaded, mod)
    end
    MODULE = nil
    return true
end

