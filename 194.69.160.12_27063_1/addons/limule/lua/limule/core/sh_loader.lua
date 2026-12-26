-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_loader.lua
--[[ Chargeur : ordre explicite pour la lib, Limule.Addon pour les addons.
     Chargé en premier par l'autorun, avant tout le reste du dossier core. ]]--

Limule = Limule or {}
Limule.Addons = Limule.Addons or {}
Limule.Pending = Limule.Pending or {}

local LIB_ROOT = "limule/"

-- Dossiers de la lib, dans l'ordre. Dans un dossier : sh_ (et sans préfixe), puis sv_ / cl_, par nom.
local LIB_DIRS = { "core", "util", "i18n", "i18n/lang", "net", "perm", "data", "config", "notify",
    "http", "cmd", "adapters", "dash", "ui", "ui/widgets", "ui/menu" }

local ADDON_REALMS = SERVER and { "shared", "server" } or { "shared", "client" }

local function traceback(err)
    return debug.traceback(tostring(err), 2)
end

-- Mode dev : include classique, pour le rechargement automatique de GMod quand on sauvegarde un fichier.
local cvDev = CreateConVar("limule_dev", "0", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "LimuleLib dev mode: load files with include (auto-refresh) instead of CompileString (reliable error stop)")
-- Mode dev en vigueur (celui du chargement) ; la convar peut déjà valoir autre chose, pour la prochaine map.
if Limule.DevActive == nil then Limule.DevActive = cvDev:GetBool() end

--[[ Compile un fichier Lua sans l'exécuter : la fonction, ou nil et l'erreur.
     Client : CompileFile, qui prend la version envoyée par le serveur. file.Read(..., "LUA") lirait la copie du
     disque du joueur s'il en a une (essai en jeu, nov. 2026) : ancienne version Workshop, ou fichier glissé là pour
     contourner sv_allowcslua 0. CompileFile ne rend pas le texte d'une erreur de syntaxe, il l'affiche lui-même.
     Serveur : file.Read + CompileString, pour garder le message. ]]--
function Limule._CompileLua(path)
    if CLIENT then
        local fn = CompileFile(path)
        if isfunction(fn) then return fn end
        return nil, path .. ": could not be compiled or not sent by the server (see the error above)"
    end
    local src = file.Read(path, "LUA")
    if not src then return nil, path .. ": file not found" end
    local compiled = CompileString(src, path, false)
    if isstring(compiled) then return nil, compiled end
    return compiled
end

--[[ Charge un fichier et dit s'il s'est exécuté jusqu'au bout.
     include de GMod affiche les erreurs (syntaxe comme exécution) sans les remonter : par défaut on compile
     et on exécute nous-mêmes, pour pouvoir arrêter l'addon. En mode dev, include, qui suit les modifications ;
     seule une erreur de syntaxe arrête alors l'addon. ]]--
local function safeInclude(path)
    local compiled, cErr = Limule._CompileLua(path)
    if not compiled then return false, cErr end

    if cvDev:GetBool() then
        local ok, err = xpcall(include, traceback, path)
        return ok, err
    end

    local ok, err = xpcall(compiled, traceback)
    if not ok then return false, err end
    return true
end

-- Fichiers de la lib pour ce réalm, dans l'ordre de chargement. Fait les AddCSLuaFile au passage.
local function libFiles(dir)
    local base = LIB_ROOT .. dir .. "/"
    local names = file.Find(base .. "*.lua", "LUA") or {}
    table.sort(names)

    local shared, realm = {}, {}
    for _, name in ipairs(names) do
        local path = base .. name
        local prefix = string.sub(name, 1, 3)
        if prefix == "sv_" then
            if SERVER then realm[#realm + 1] = path end
        elseif prefix == "cl_" then
            if SERVER then AddCSLuaFile(path) else realm[#realm + 1] = path end
        else
            if SERVER then AddCSLuaFile(path) end
            shared[#shared + 1] = path
        end
    end

    for _, path in ipairs(realm) do shared[#shared + 1] = path end
    return shared
end

-- Tous les .lua d'un dossier d'addon : fichiers triés, puis sous-dossiers triés.
local function tree(dir, out)
    out = out or {}
    local files, dirs = file.Find(dir .. "/*", "LUA")
    files, dirs = files or {}, dirs or {}
    table.sort(files)
    table.sort(dirs)

    for _, f in ipairs(files) do
        if string.GetExtensionFromFilename(f) == "lua" then out[#out + 1] = dir .. "/" .. f end
    end
    for _, d in ipairs(dirs) do tree(dir .. "/" .. d, out) end
    return out
end

local function bootFailed(path, err)
    Limule.BootError = path .. ": " .. tostring(err)
    ErrorNoHalt((SERVER and "[SV]" or "[CL]") .. "[LimuleLib] failed to load " .. path .. ", the library is disabled:\n"
        .. tostring(err) .. "\n")
end

function Limule.Boot()
    Limule.BootError = nil

    -- Liste complète d'abord : les AddCSLuaFile partent même si un fichier plante ensuite.
    local paths = {}
    for _, dir in ipairs(LIB_DIRS) do
        for _, path in ipairs(libFiles(dir)) do paths[#paths + 1] = path end
    end

    local loaderPath = LIB_ROOT .. "core/sh_loader.lua"  -- déjà inclus par l'autorun
    for _, path in ipairs(paths) do
        if path ~= loaderPath then
            local ok, err = safeInclude(path)
            if not ok then return bootFailed(path, err) end
        end
    end

    Limule.Booted = true
    Limule.Log("limule").info(Limule.L("limule.boot.loaded", { version = Limule.Version }))
    Limule._Loaded()

    -- Addons arrivés avant la lib.
    local pending = Limule.Pending
    Limule.Pending = {}
    for _, def in ipairs(pending) do Limule.Addon(def) end
end

--[[ Pendant le chargement des fichiers d'un addon : note les hook.Add et timer.Create appelés depuis ses fichiers
     (chemin qui contient « <root>/ »), pour les retirer s'il plante. Ceux de la lib (appelés depuis ses fichiers)
     ne sont pas notés. Un timer.Simple ne peut pas être annulé. Renvoie stop() -> hooks, timers. ]]--
local function recordHooks(root)
    local hooks, timers = {}, {}
    local addHook, createTimer = hook.Add, timer.Create
    local mark = root .. "/"
    local function fromAddon()
        local info = debug.getinfo(3, "S")
        return info and string.find(info.source or "", mark, 1, true) ~= nil
    end
    hook.Add = function(event, name, ...)
        if fromAddon() then hooks[#hooks + 1] = { event, name } end
        return addHook(event, name, ...)
    end
    timer.Create = function(name, ...)
        if fromAddon() then timers[#timers + 1] = name end
        return createTimer(name, ...)
    end
    return function()
        hook.Add, timer.Create = addHook, createTimer
        return hooks, timers
    end
end

-- Retire les hooks et minuteries posés par A.Hook / A.Timer (addon arrêté).
function Limule._DropAddonHooks(addon)
    for _, h in pairs(addon._hooks or {}) do hook.Remove(h[1], h[2]) end
    for name in pairs(addon._timers or {}) do timer.Remove(name) end
    addon._hooks, addon._timers = {}, {}
end

local function refuse(addon, state, reason, trace)
    addon.state = state
    addon.reason = reason
    Limule._DropAddonHooks(addon)
    if trace then
        ErrorNoHalt((SERVER and "[SV]" or "[CL]") .. "[" .. addon.id .. "] " .. reason .. "\n" .. tostring(trace) .. "\n")
    else
        addon.log.error(reason)
    end
    Limule.Hooks.Run("Limule.AddonFailed", addon)
    return addon
end

--[[ Dossier racine d'un addon sous lua/ : un nom (« monaddon ») ou un chemin de sous-dossiers (« monpack/radio »),
     lettres, chiffres et _ seulement, sans segment vide. ]]--
function Limule.ValidRoot(root)
    if not isstring(root) or #root > 128 then return false end
    for seg in string.gmatch(root .. "/", "([^/]*)/") do
        if not string.match(seg, "^[%w_]+$") then return false end
    end
    return true
end

local function checkDef(def)
    if not istable(def) then return "Limule.Addon expects a table" end
    if not Limule.IsValidId(def.id) then
        return "Limule.Addon: invalid id " .. tostring(def.id) .. " (lowercase letters, digits, _; 32 max)"
    end
    if def.root ~= nil and not Limule.ValidRoot(def.root) then
        return "Limule.Addon(" .. def.id .. "): invalid root " .. tostring(def.root)
    end
    if def.version ~= nil and not Limule.Semver.Parse(def.version) then
        return "Limule.Addon(" .. def.id .. "): invalid version " .. tostring(def.version)
    end
    if def.requires ~= nil and not Limule.Semver.Parse(def.requires) then
        return "Limule.Addon(" .. def.id .. "): invalid requires " .. tostring(def.requires)
    end
end

--[[ Démarre un addon : AddCSLuaFile, version minimale, puis lua/<root>/shared, server ou client.
     Appelé avant la lib (via le stub du README), il attend qu'elle soit chargée.
     Un fichier qui plante arrête l'addon : les suivants ne sont pas chargés. ]]--
function Limule.Addon(def)
    if not Limule.Booted then
        if Limule.BootError then
            ErrorNoHalt("[LimuleLib] " .. tostring(istable(def) and def.id) .. " not started: LimuleLib failed to load.\n")
            return
        end
        Limule.Pending[#Limule.Pending + 1] = def
        return
    end

    local err = checkDef(def)
    if err then
        ErrorNoHalt("[LimuleLib] " .. err .. "\n")
        return
    end

    local id, root = def.id, def.root or def.id
    local prev = Limule.Addons[id]
    if prev and prev.root ~= root then
        ErrorNoHalt("[LimuleLib] addon id \"" .. id .. "\" is already used by lua/" .. prev.root .. "/\n")
        return
    end

    local addon = {
        id = id,
        label = def.name or id,                                -- nom déclaré : texte, clé ou { clé, vars }
        name = isstring(def.name) and def.name or id,          -- nom dans la langue du réalm, fixé une fois l'addon chargé
        version = def.version or "0.0.0",
        requires = def.requires,
        desc = (isstring(def.desc) or istable(def.desc)) and def.desc or nil,  -- une phrase (texte ou clé), carte de l'addon
        author = isstring(def.author) and def.author or nil,
        icon = isstring(def.icon) and def.icon or nil,        -- icône Phosphor de la carte (ex. "flask")
        root = root,
        def = def,
        state = "loading",
        log = Limule.Log(id),
        L = Limule.I18n.For(id),
    }
    -- A.Error("link.expired") -> code "<id>.link.expired", texte dans <id>.error.link.expired
    function addon.Error(key, vars, opts)
        return Limule.Error(id .. "." .. key, vars, opts)
    end
    -- A.Config({ ... }) : config de l'addon (id = celui de l'addon si absent). À appeler dans un fichier partagé.
    function addon.Config(cfg)
        cfg.id = cfg.id or id
        return Limule.Config.Register(cfg)
    end

    --[[ Noms au nom de l'addon. A.Name("ouvrir") -> "monaddon.ouvrir" ; un nom déjà préfixé reste tel quel.
         Perm citée (perm =, to = "perm:...", Has) : nom court (sans point) = perm de l'addon, nom complet (avec un
         point) gardé tel quel, pour citer celle d'un autre (ex. "limule.admin"). ]]--
    local prefix = id .. "."
    local function own(name)
        if not isstring(name) then return name end
        return string.sub(name, 1, #prefix) == prefix and name or prefix .. name
    end
    local function permRef(name)
        if not isstring(name) or string.find(name, ".", 1, true) then return name end
        return prefix .. name
    end
    addon.Name = own

    -- A.Net : Limule.Net sans le préfixe. A.Net.Message("ouvrir", { perm = "admin", ... }), A.Net.Send("ouvrir", ply, data)...
    addon.Net = {
        Message = function(name, def)
            local d = {}
            for k, v in pairs(def or {}) do d[k] = v end
            d.perm = permRef(d.perm)
            return Limule.Net.Message(own(name), d)
        end,
        Receive = function(name, fn) return Limule.Net.Receive(own(name), fn) end,
        Send = function(name, target, data) return Limule.Net.Send(own(name), target, data) end,           -- serveur
        Broadcast = function(name, data) return Limule.Net.Broadcast(own(name), data) end,                 -- serveur
        SendToServer = function(name, data) return Limule.Net.SendToServer(own(name), data) end,           -- client
    }

    --[[ A.Hook / A.Timer : hooks et minuteries suivis par la lib, au nom de l'addon (« <id>.<nom> »).
         A.Hook("PlayerSpawn", "donner", fn)   A.Unhook("PlayerSpawn", "donner")
         A.Timer("pub", 60, 0, fn)             A.RemoveTimer("pub")
         Chaque appel est protégé (une erreur va dans Santé sans casser les autres hooks) et mesuré par
         limule_perf. Un addon arrêté après une erreur perd tous les siens d'un coup, et ils ne tournent plus. ]]--
    addon._hooks, addon._timers = addon._hooks or {}, addon._timers or {}
    local function results(ok, ...)
        if ok then return ... end
    end
    addon.Hook = function(event, name, fn)
        local full = own(name)
        local label = "hook " .. event .. " " .. full
        local entry = Limule.Perf.Entry("hook", event .. " " .. full, id)
        addon._hooks[event .. "\0" .. full] = { event, full }
        hook.Add(event, full, function(...)
            if addon.state == "failed" then return end
            return results(Limule.Try(label, Limule.Perf.Run, entry, fn, ...))
        end)
    end
    addon.Unhook = function(event, name)
        local full = own(name)
        addon._hooks[event .. "\0" .. full] = nil
        hook.Remove(event, full)
    end
    addon.Timer = function(name, delay, reps, fn)
        local full = own(name)
        local label = "timer " .. full
        local entry = Limule.Perf.Entry("timer", full, id)
        addon._timers[full] = true
        timer.Create(full, delay, reps, function()
            if addon.state == "failed" then return timer.Remove(full) end
            Limule.Try(label, Limule.Perf.Run, entry, fn)
        end)
    end
    addon.RemoveTimer = function(name)
        local full = own(name)
        addon._timers[full] = nil
        timer.Remove(full)
    end

    -- A.Perm : Limule.Perm sans le préfixe. A.Perm.Register("admin", { min = "admin" }), A.Perm.Has(ply, "admin").
    addon.Perm = {
        Register = function(name, def) return Limule.Perm.Register(own(name), def) end,
        Has = function(ply, name) return Limule.Perm.Has(ply, permRef(name)) end,
    }

    -- A.Vars : Limule.Vars sans le préfixe. A.Vars.Define("lie", { type = "bool", to = "perm:admin" }), Get / Set / OnChange.
    addon.Vars = {
        Define = function(name, def)
            local d = {}
            for k, v in pairs(def or {}) do d[k] = v end
            local p = isstring(d.to) and string.match(d.to, "^perm:(.+)$")
            if p then d.to = "perm:" .. permRef(p) end
            return Limule.Vars.Define(own(name), d)
        end,
        Get = function(ent, name, default) return Limule.Vars.Get(ent, own(name), default) end,
        Set = function(ent, name, value) return Limule.Vars.Set(ent, own(name), value) end,                -- serveur
        OnChange = function(name, hookId, fn) return Limule.Vars.OnChange(own(name), hookId, fn) end,
    }
    -- Serveur : base, données joueur et secrets au nom de l'addon ; client : préférences du joueur.
    if SERVER then
        addon.DB = Limule.DB.For(id)
        addon.PlayerData = Limule.PlayerData.For(id)
        addon.Secrets = Limule.Secrets.For(id)
        -- A.Doctor(function(d) d.Ok("...") d.Warn("...", "détail", "à faire") end) : vérifications de l'onglet Santé
        function addon.Doctor(fn) Limule.Doctor.Register(id, fn) end
        -- A.Probe("relay", { run, every, config, when, timeout, onChange }) : vérification en ligne en fond, pour Santé
        function addon.Probe(pid, spec) return Limule.Probe.Add(id, pid, spec) end
        -- A.Cmd("nom", { args, perm, cooldown, aliases, console, help, run }) : console limule <addon> <nom> + chat
        function addon.Cmd(name, spec) return Limule.Cmd.Add(id, name, spec) end
        if isfunction(def.checks) then Limule.Doctor.Register(id, def.checks) end
    else
        addon.Settings = Limule.Settings.For(id)
    end
    Limule.Addons[id] = addon

    -- Envoyés au client quoi qu'il arrive : chaque réalm décide pour lui-même.
    if SERVER then
        local total = 0
        for _, realm in ipairs({ "shared", "client" }) do
            for _, path in ipairs(tree(root .. "/" .. realm)) do
                AddCSLuaFile(path)
                total = total + 1
            end
        end
        if total == 0 and #tree(root .. "/server") == 0 then
            addon.log.warn(Limule.L("limule.addon.empty", { root = root }))
        end
    end

    if addon.requires and not Limule.Semver.AtLeast(Limule.Version, addon.requires) then
        return refuse(addon, "incompatible", Limule.L("limule.addon.too_old", {
            name = addon.name, need = addon.requires, have = Limule.Version,
        }))
    end

    local started = SysTime()
    local stopRecording = recordHooks(root)
    for _, realm in ipairs(ADDON_REALMS) do
        for _, path in ipairs(tree(root .. "/" .. realm)) do
            local ok, trace = safeInclude(path)
            if not ok then
                -- Hooks et minuteries posés par les fichiers d'avant : retirés, l'addon arrêté ne doit plus tourner.
                local hooks, timers = stopRecording()
                for _, h in ipairs(hooks) do hook.Remove(h[1], h[2]) end
                for _, name in ipairs(timers) do timer.Remove(name) end
                -- Où ça a planté (« 20_boom.lua:3 »), pour la carte du menu : premier fichier:ligne du message.
                local where, line = string.match(tostring(trace), "([^/\\%s:]+%.lua):(%d+):")
                addon.errWhere = where and (where .. ":" .. line) or nil
                return refuse(addon, "failed", Limule.L("limule.addon.failed", { name = addon.name, file = path }), trace)
            end
        end
    end
    stopRecording()

    addon.state = "loaded"
    addon.name = Limule.Text(addon.label)
    addon.loadMs = math.Round((SysTime() - started) * 1000, 1)
    addon.log.info(Limule.L("limule.addon.loaded", { name = addon.name, version = addon.version }))
    Limule.Hooks.Run("Limule.AddonLoaded", addon)
    return addon
end

function Limule.GetAddon(id)
    return Limule.Addons[id]
end

-- Liste des addons Limule et de leur état, dans la console de ce réalm (limule addons, cmd/sh_console.lua).
function Limule.PrintAddons()
    local log = Limule.Log("limule")
    log.info("LimuleLib %s%s", Limule.Version, Limule.BootError and (" (FAILED: " .. Limule.BootError .. ")") or "")

    local ids = table.GetKeys(Limule.Addons)
    table.sort(ids)
    for _, id in ipairs(ids) do
        local a = Limule.Addons[id]
        local line = string.format("  %-20s %-10s %-12s", id, a.version, a.state)
        if a.reason then line = line .. " " .. a.reason end
        if a.state == "loaded" then log.info(line) else log.warn(line) end
    end
    if #ids == 0 then log.info("  (no addon)") end
end

