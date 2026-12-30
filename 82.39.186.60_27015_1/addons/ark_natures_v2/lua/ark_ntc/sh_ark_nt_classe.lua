-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_classe.lua
-- ───────────────────────────────────────────────────────────────
-- Classes à la manière du moteur d'origine (BaseClass / ClassLib) : c'est
-- avec elles que sont écrits Skill, BaseSkill, Passif et les jutsus.
--   Classe.Inherit(nom[, drapeaux])      sous-classe
--   Classe(...)                          instance (Constructor)
--   Classe.ClassSubscribe(ev, fn)        événement de classe (Spawn, Destroy, ValueChange)
--   Classe.Subscribe(ev, fn) / inst:Subscribe(ev, fn)
--   Classe.SubscribeRemote(ev, fn)       message distant (client <-> serveur)
--   inst:CallRemote(ev, ...)             envoi d'un message distant
-- Les entités (persos, hitbox, blueprints…) utilisent la même mécanique.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local CL = ARK_NTC.ClassLib or {}
ARK_NTC.ClassLib = CL

CL.FL = {ServerAuthority = 1, Replicated = 2, SingleNetwork = 4}

local unpack = unpack or table.unpack

local registre = CL.Registre or {}
CL.Registre = registre
local instances = CL.Instances or {}
CL.Instances = instances
-- identifiants : entités du moteur = EntIndex (< 8192), acteurs créés par le
-- serveur = 1 000 000 et plus, instances de classes (skills, passifs) = 5 000 000 et plus
CL.ProchainId = CL.ProchainId or 5000000

local function Retirer(liste, fn)
    for i = #liste, 1, -1 do
        if liste[i] == fn then table.remove(liste, i) end
    end
end

-- Appelle fn(...) en journalisant une erreur sans l'interrompre (comme les
-- callbacks du moteur : une erreur de script ne casse pas l'appelant)
function CL.Appeler(fn, ...)
    local args, n = {...}, select("#", ...)
    local ok, err = xpcall(function() return fn(unpack(args, 1, n)) end, ARK_NTC.Trace or debug.traceback)
    if not ok and ARK_NTC.Erreur then ARK_NTC.Erreur(err) end
    return ok, err
end

-- Événement d'instance puis de classe (de la classe de l'instance jusqu'à la racine)
function CL.Declencher(obj, ev, ...)
    local ab = rawget(obj, "__abonnes")
    if ab and ab[ev] then
        local l = {}
        for i, fn in ipairs(ab[ev]) do l[i] = fn end
        for _, fn in ipairs(l) do CL.Appeler(fn, obj, ...) end
    end
    local c = getmetatable(obj)
    while c do
        local evc = rawget(c, "__evClasse")
        if evc and evc[ev] then
            local l = {}
            for i, fn in ipairs(evc[ev]) do l[i] = fn end
            for _, fn in ipairs(l) do CL.Appeler(fn, obj, ...) end
        end
        c = rawget(c, "__parent")
    end
end

-- Gestionnaires distants d'une instance (classe la plus proche qui en a)
function CL.GestionnairesDistants(obj, ev)
    local c = getmetatable(obj)
    while c do
        local d = rawget(c, "__distants")
        if d and d[ev] and #d[ev] > 0 then return d[ev] end
        c = rawget(c, "__parent")
    end
end

local function AbonnerInstance(obj, ev, fn)
    local ab = rawget(obj, "__abonnes")
    if not ab then
        ab = {}
        rawset(obj, "__abonnes", ab)
    end
    ab[ev] = ab[ev] or {}
    table.insert(ab[ev], fn)
    return fn
end

local function DesabonnerInstance(obj, ev, fn)
    local ab = rawget(obj, "__abonnes")
    if not ab or not ab[ev] then return end
    if fn then Retirer(ab[ev], fn) else ab[ev] = {} end
end

function CL.Instancier(cls, id, ...)
    local obj = setmetatable({}, cls)
    if not id then
        CL.ProchainId = CL.ProchainId + 1
        id = CL.ProchainId
    end
    rawset(obj, "__id", id)
    rawset(obj, "__valeurs", {})
    instances[id] = obj
    local liste = rawget(cls, "__liste")
    if liste then liste[obj] = true end
    return obj
end

local function Construire(cls, ...)
    local fab = cls.__fabrique
    if fab then return fab(cls, ...) end
    local obj = CL.Instancier(cls)
    obj:Constructor(...)
    CL.Declencher(obj, "Spawn")
    return obj
end

function CL.CreerClasse(nom, parent, drapeaux)
    local C = {}
    C.__index = C
    rawset(C, "__nomClasse", nom)
    rawset(C, "__parent", parent)
    rawset(C, "__drapeaux", drapeaux or (parent and rawget(parent, "__drapeaux")))
    rawset(C, "__evClasse", {})
    rawset(C, "__distants", {})
    rawset(C, "__liste", setmetatable({}, {__mode = "k"}))
    setmetatable(C, {
        __index = parent,
        __call = Construire,
        __tostring = function() return "Classe " .. nom end,
    })
    C.Inherit = function(sNom, fl) return CL.CreerClasse(sNom, C, fl) end
    C.ClassSubscribe = function(ev, fn)
        local t = rawget(C, "__evClasse")
        t[ev] = t[ev] or {}
        table.insert(t[ev], fn)
        return fn
    end
    C.ClassUnsubscribe = function(ev, fn)
        local t = rawget(C, "__evClasse")
        if not t[ev] then return end
        if fn then Retirer(t[ev], fn) else t[ev] = {} end
    end
    -- Classe.Subscribe(ev, fn) (événement de classe) ou inst:Subscribe(ev, fn)
    C.Subscribe = function(a, b, c)
        if type(a) == "string" then return C.ClassSubscribe(a, b) end
        return AbonnerInstance(a, b, c)
    end
    C.Unsubscribe = function(a, b, c)
        if type(a) == "string" then return C.ClassUnsubscribe(a, b) end
        return DesabonnerInstance(a, b, c)
    end
    C.SubscribeRemote = function(ev, fn)
        local t = rawget(C, "__distants")
        t[ev] = t[ev] or {}
        table.insert(t[ev], fn)
        return fn
    end
    C.UnsubscribeRemote = function(ev, fn)
        local t = rawget(C, "__distants")
        if not t[ev] then return end
        if fn then Retirer(t[ev], fn) else t[ev] = {} end
    end
    -- instances valides de la classe et de ses sous-classes
    C.GetAll = function()
        local l = {}
        for _, obj in pairs(instances) do
            if obj.IsA and obj:IsA(C) and obj:IsValid() then l[#l + 1] = obj end
        end
        table.sort(l, function(x, y) return x.__id < y.__id end)
        return l
    end
    C.GetByID = function(id) return instances[id] end
    registre[nom] = C
    return C
end

function CL.GetClassByName(nom) return registre[nom] end

function CL.IsA(obj, cls)
    return type(obj) == "table" and obj.IsA ~= nil and obj:IsA(cls)
end

-- Racine des classes d'origine ---------------------------------------------------

local BC = registre.BaseClass or CL.CreerClasse("BaseClass", nil)
CL.BaseClass = BC

function BC:Constructor() end

function BC:GetID() return rawget(self, "__id") end
function BC:GetClass() return getmetatable(self) end
function BC:GetClassName() return rawget(getmetatable(self), "__nomClasse") end
function BC:IsA(cls)
    local c = getmetatable(self)
    while c do
        if c == cls then return true end
        c = rawget(c, "__parent")
    end
    return false
end
function BC:IsValid() return not rawget(self, "__detruit") end
function BC:IsBeingDestroyed() return rawget(self, "__enDestruction") == true end

function BC:SetValue(k, v, bSync)
    local t = rawget(self, "__valeurs")
    if not t then
        t = {}
        rawset(self, "__valeurs", t)
    end
    t[k] = v
    CL.Declencher(self, "ValueChange", k, v)
    if bSync and CL.OnValeurSynchro then CL.OnValeurSynchro(self, k, v) end
end

function BC:GetValue(k, d)
    local t = rawget(self, "__valeurs")
    local v = t and t[k]
    if v == nil then return d end
    return v
end

function BC:AddReplicatedPlayer(p)
    local t = rawget(self, "__joueurs") or {}
    t[#t + 1] = p
    rawset(self, "__joueurs", t)
end

function BC:CallRemote(ev, ...)
    if ARK_NTC.Reseau and ARK_NTC.Reseau.AppelDistant then
        return ARK_NTC.Reseau.AppelDistant(self, ev, ...)
    end
end

function BC:Destroy()
    if rawget(self, "__detruit") or rawget(self, "__enDestruction") then return end
    rawset(self, "__enDestruction", true)
    CL.Declencher(self, "Destroy")
    rawset(self, "__detruit", true)
    instances[rawget(self, "__id")] = nil
    if CL.OnDetruit then CL.OnDetruit(self) end
end

