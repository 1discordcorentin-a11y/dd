-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_hooks.lua
--[[ Cycle de vie, toujours dans cet ordre :
       Limule.Loaded    : lib chargée ;
       Limule.Ready     : premier tick passé et plus aucune attente (base, config...) ;
       Limule.GameReady : InitPostEntity, et Ready déjà passé.
     Chaque handler tourne à part : s'il plante, les suivants passent quand même. ]]--

Limule.Hooks = Limule.Hooks or {}
Limule.Phase = Limule.Phase or { loaded = false, ready = false, gameReady = false }
Limule._holds = Limule._holds or {}
Limule._whenId = Limule._whenId or 0

local EVENTS = { loaded = "Limule.Loaded", ready = "Limule.Ready", gameReady = "Limule.GameReady" }

local function byId(a, b)
    return tostring(a[1]) < tostring(b[1])
end

-- hook.Run protégé, handler par handler, dans un ordre stable.
function Limule.Hooks.Run(name, ...)
    local handlers = hook.GetTable()[name]
    if not handlers then return end

    -- Copie : un handler peut en ajouter ou en retirer un autre.
    local list = {}
    for id, fn in pairs(handlers) do list[#list + 1] = { id, fn } end
    table.sort(list, byId)

    for _, h in ipairs(list) do
        local id, fn = h[1], h[2]
        if isstring(id) then
            Limule.Try("hook " .. name .. " / " .. id, fn, ...)
        elseif IsValid(id) then
            Limule.Try("hook " .. name .. " / " .. tostring(id), fn, id, ...)
        else
            hook.Remove(name, id)
        end
    end
end

--[[ Comme Run, mais renvoie la première valeur non nil donnée par un handler (dans l'ordre stable).
     Sert aux hooks qui peuvent empêcher une action, ex. Limule.NetAbuse qui renvoie true. ]]--
function Limule.Hooks.Ask(name, ...)
    local handlers = hook.GetTable()[name]
    if not handlers then return end

    local list = {}
    for id, fn in pairs(handlers) do list[#list + 1] = { id, fn } end
    table.sort(list, byId)

    for _, h in ipairs(list) do
        local id, fn = h[1], h[2]
        local ok, res
        if isstring(id) then
            ok, res = Limule.Try("hook " .. name .. " / " .. id, fn, ...)
        elseif IsValid(id) then
            ok, res = Limule.Try("hook " .. name .. " / " .. tostring(id), fn, id, ...)
        end
        if ok and res ~= nil then return res end
    end
end

local function setPhase(key)
    if Limule.Phase[key] then return end
    Limule.Phase[key] = true
    Limule.Log("limule").debug("phase %s", EVENTS[key])
    Limule.Hooks.Run(EVENTS[key])
end

local function tryGameReady()
    if Limule.Phase.ready and Limule._postEntity then setPhase("gameReady") end
end

local function tryReady()
    if not Limule.Phase.loaded or not Limule._firstTick then return end
    if next(Limule._holds) then return end
    setPhase("ready")
    tryGameReady()
end

--[[ Retarde Limule.Ready tant que `name` n'est pas relâché.
     À appeler au chargement d'un fichier, avant le premier tick. ]]--
function Limule.Hold(name)
    if Limule.Phase.ready then
        Limule.Log("limule").warn("Hold(%s) too late: Limule.Ready already fired", tostring(name))
        return
    end
    Limule._holds[name] = true
end

function Limule.Release(name)
    if not Limule._holds[name] then return end
    Limule._holds[name] = nil
    tryReady()
end

-- Ce qui retient encore Ready (pour le diagnostic).
function Limule.Holds()
    return table.GetKeys(Limule._holds)
end

-- Appelé par le loader une fois la lib chargée.
function Limule._Loaded()
    setPhase("loaded")
    timer.Simple(0, function()
        Limule._firstTick = true
        tryReady()
    end)
end

hook.Add("InitPostEntity", "Limule.GameReady", function()
    Limule._postEntity = true
    tryGameReady()
end)

local function when(key, fn)
    if Limule.Phase[key] then
        Limule.Try("when " .. EVENTS[key], fn)
        return
    end
    -- Numéro sur 6 chiffres : le tri par nom garde l'ordre d'inscription.
    Limule._whenId = Limule._whenId + 1
    hook.Add(EVENTS[key], string.format("Limule.When.%06d", Limule._whenId), fn)
end

-- Lance fn à Limule.Ready, ou tout de suite si c'est déjà passé.
function Limule.OnReady(fn) when("ready", fn) end

-- Lance fn à Limule.GameReady, ou tout de suite si c'est déjà passé.
function Limule.OnGameReady(fn) when("gameReady", fn) end

--[[ Bibliothèque de hooks du serveur : "srlion" (Hook Library de Srlion, priorités PRE_HOOK...),
     "ulib" (celle de ULX, priorités HOOK_HIGH...) ou "gmod" (celle de base, sans priorités). ]]--
function Limule.HookLib()
    if hook.Author == "Srlion" or istable(PRE_HOOK) then return "srlion" end
    if isfunction(hook.GetULibTable) then return "ulib" end
    return "gmod"
end

-- Nombre total de hooks posés (tous addons), pour Santé.
function Limule.HookCount()
    local n = 0
    for _, hooks in pairs(hook.GetTable()) do
        for _ in pairs(hooks) do n = n + 1 end
    end
    return n
end

