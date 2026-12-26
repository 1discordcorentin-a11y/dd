-- oink.industries
-- lua source: addons/limule/lua/limule/util/sh_scope.lua
--[[ Hooks et minuteries liés à un objet : retirés tout seuls quand l'objet n'est plus valide.
     Plus de hook Think qui tourne encore (et plante) sur un panneau fermé ou une entité supprimée.
       local s = Limule.Scope(panel)           -- toujours le même scope pour le même objet
       s:Hook("Think", function() ... end)     -- reçoit les arguments du hook (pas l'objet)
       s:Hook("Think", "anim", function() end) -- avec un nom : remplace le hook du même nom (sans en empiler)
       s:Timer(1, 0, function() ... end)       -- délai, répétitions (0 = sans fin), fonction
       s:Timer("poll", 1, 0, function() end)   -- avec un nom : remplace la minuterie du même nom
       s:OnClear(function() ... end)           -- ménage maison, lancé une fois au nettoyage
       s:Clear()                               -- tout retirer maintenant
     Objet : entité, joueur, panneau, ou table avec IsValid. Chaque appel vérifie l'objet : rien ne tourne
     après sa disparition. Les entités sont nettoyées à EntityRemoved, le reste au plus tard en 1 s. ]]--

local log = Limule.Log("scope")

local Scope = Limule.ScopeMeta or {}
Limule.ScopeMeta = Scope
Scope.__index = Scope

Limule._scopes = Limule._scopes or {}
local scopes = Limule._scopes   -- [objet] = scope (retiré au nettoyage)
-- Compteur gardé dans Limule : un rechargement du fichier (limule_dev) ne redonne jamais un id déjà pris.
Limule._scopeSeq = Limule._scopeSeq or 0

local function valid(o)
    return IsValid(o)
end

local function id()
    Limule._scopeSeq = Limule._scopeSeq + 1
    return "Limule.Scope." .. Limule._scopeSeq
end

function Limule.Scope(owner)
    local s = scopes[owner]
    if s then return s end
    local kind = isentity(owner) or (ispanel and ispanel(owner)) or (istable(owner) and isfunction(owner.IsValid))
    if not kind then
        error("Limule.Scope: entity, panel or table with IsValid expected, got " .. type(owner), 2)
    end
    if not valid(owner) then
        error("Limule.Scope: owner is already invalid", 2)
    end
    s = setmetatable({ owner = owner, id = id(), hooks = {}, timers = {}, cleanups = {} }, Scope)
    scopes[owner] = s
    return s
end

-- Scope déjà créé pour cet objet, sans en créer.
function Limule.ScopeOf(owner)
    return scopes[owner]
end

function Scope:IsValid()
    return not self.cleared and valid(self.owner)
end

function Scope:Hook(event, name, fn)
    if fn == nil then name, fn = nil, name end
    if self.cleared then return end
    if not isstring(event) or not isfunction(fn) then error("Scope:Hook: event name and function expected", 2) end
    if name ~= nil and not isstring(name) then error("Scope:Hook: name must be a string", 2) end
    -- Nommé : même id à chaque appel, hook.Add remplace l'ancien (rien ne s'empile).
    local hid = name and (self.id .. "." .. name) or id()
    local owner = self.owner
    local function wrapper(...)
        if not valid(owner) then
            self:Clear()
            return
        end
        return fn(...)
    end
    Limule.Perf.Alias(wrapper, fn)
    hook.Add(event, hid, wrapper)
    self.hooks[event .. "\0" .. hid] = { event, hid }
    return hid
end

function Scope:Timer(name, delay, reps, fn)
    if not isstring(name) then name, delay, reps, fn = nil, name, delay, reps end
    if self.cleared then return end
    if not isfunction(fn) then error("Scope:Timer: function expected", 2) end
    local tid = name and (self.id .. ".t." .. name) or id()
    local owner = self.owner
    local left = reps or 1
    timer.Create(tid, delay, left, Limule.Perf.Wrap("timer", "Scope", function()
        if not valid(owner) then
            self:Clear()
            return
        end
        if left > 0 then
            left = left - 1
            if left == 0 then self.timers[tid] = nil end
        end
        Limule.Try("Scope timer", fn)
    end, fn))
    self.timers[tid] = true
    return tid
end

function Scope:OnClear(fn)
    if self.cleared then return Limule.Try("Scope cleanup", fn) end
    self.cleanups[#self.cleanups + 1] = fn
end

function Scope:Clear()
    if self.cleared then return end
    self.cleared = true
    if scopes[self.owner] == self then scopes[self.owner] = nil end
    for _, h in pairs(self.hooks) do hook.Remove(h[1], h[2]) end
    for tid in pairs(self.timers) do timer.Remove(tid) end
    self.hooks, self.timers = {}, {}
    local cleanups = self.cleanups
    self.cleanups = {}
    for _, fn in ipairs(cleanups) do Limule.Try("Scope cleanup", fn) end
end

-- Nombre de scopes vivants (onglet Santé, tests).
function Limule.ScopeCount()
    local n = 0
    for _ in pairs(scopes) do n = n + 1 end
    return n
end

-- Entités : nettoyage immédiat. Le reste (panneaux...) : tour de ménage chaque seconde.
hook.Add("EntityRemoved", "Limule.Scope", function(ent, fullUpdate)
    if fullUpdate then return end   -- client : mise à jour complète, l'entité revient
    local s = scopes[ent]
    if s then s:Clear() end
end)

timer.Create("Limule.Scope.Sweep", 1, 0, function()
    local dead
    for owner, s in pairs(scopes) do
        if not valid(owner) then
            dead = dead or {}
            dead[#dead + 1] = s
        end
    end
    if not dead then return end
    for _, s in ipairs(dead) do s:Clear() end
    if Limule.IsDebug("scope") then log.debug("%d scope(s) cleared", #dead) end
end)

