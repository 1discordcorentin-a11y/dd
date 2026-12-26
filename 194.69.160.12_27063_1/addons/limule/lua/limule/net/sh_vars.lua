-- oink.industries
-- lua source: addons/limule/lua/limule/net/sh_vars.lua
--[[ Variables synchronisées serveur -> clients (remplacent NW2).
       Limule.Vars.Define("monaddon.lie", { type = "bool", to = "owner", default = false })
         to = "all" (défaut), "owner" (le joueur, ou le propriétaire de l'entité) ou "perm:<permission>"
       Limule.Vars.Set(ply, "monaddon.lie", true)       -- serveur ; ent = nil pour une variable globale
       Limule.Vars.Get(ply, "monaddon.lie")             -- partout
       Limule.Vars.OnChange("monaddon.lie", "id", function(ent, old, new) end)
     Les changements d'un tick partent groupés, en messages de 32 Ko au plus ; un joueur qui arrive reçoit ce qu'il a
     le droit de voir. Le client dit au serveur quelles variables il connaît : une variable déclarée seulement côté
     serveur (Define hors d'un fichier shared) n'est pas envoyée, et la console le signale, au lieu de bloquer les autres.
     Pour une valeur qui change à chaque tick sur beaucoup d'entités, préférer ENT:NetworkVar. ]]--

Limule.Vars = Limule.Vars or {}
local V = Limule.Vars
local N = Limule.Net
V.Defs = V.Defs or {}
V.Callbacks = V.Callbacks or {}

local NET_PREFIX = "limule.var:"
local GLOBAL = "global"  -- clé des variables globales, côté serveur comme client
local SOFT_BYTES = 32000 -- un message de variables s'arrête dès qu'il dépasse cette taille (limite net : 64 Ko)
local MAX_KNOWN = 4096   -- noms retenus au plus par joueur (liste envoyée par le client)
local log = Limule.Log("vars")

-- Serveur : store[ent ou GLOBAL][nom] ; client : store[index d'entité ou GLOBAL][nom].
V._store = V._store or {}
local store = V._store

function V.Define(name, def)
    if not isstring(name) or not string.match(name, "^[a-z][a-z0-9_]*%.[%w_%.%-]+$") then
        error("Limule.Vars.Define: invalid name " .. tostring(name) .. " (expected <addon>.<name>)", 2)
    end
    if not istable(def) or def.type == nil then error("Limule.Vars.Define(" .. name .. "): type is required", 2) end

    local to, perm = def.to or "all", nil
    if to ~= "all" and to ~= "owner" then
        perm = string.match(to, "^perm:(.+)$")
        if not perm then error("Limule.Vars.Define(" .. name .. "): invalid to " .. tostring(to), 2) end
        to = "perm"
    end

    local isNew = V.Defs[name] == nil
    V.Defs[name] = { name = name, field = N._compile(def.type, name), to = to, perm = perm, default = def.default }
    if SERVER then util.AddNetworkString(NET_PREFIX .. name) end
    if CLIENT and isNew and V._AfterDefine then V._AfterDefine(name) end
end

function V.OnChange(name, id, fn)
    V.Callbacks[name] = V.Callbacks[name] or {}
    V.Callbacks[name][id] = fn
end

local function fire(name, ent, old, new)
    local cbs = V.Callbacks[name]
    if not cbs then return end
    for id, fn in pairs(cbs) do
        Limule.Try("Vars.OnChange " .. name .. " / " .. tostring(id), fn, ent, old, new)
    end
end

-- Une table est copiée à l'entrée : modifier sa table puis rappeler Set doit être vu comme un changement.
local function own(v)
    return istable(v) and table.Copy(v) or v
end

local function same(a, b)
    if a == b then return true end
    if istable(a) and istable(b) then return Limule.Table.DeepEqual(a, b) end
    return false
end

local function keyOf(ent)
    if ent == nil then return GLOBAL end
    if SERVER then return ent end
    if not IsValid(ent) then return nil end -- entité disparue : V.Get rend la valeur par défaut
    return ent:EntIndex()
end

function V.Get(ent, name, default)
    local bucket = store[keyOf(ent)]
    local v = bucket and bucket[name]
    -- Serveur : une copie, la valeur gardée (et le défaut) ne changent que par Set.
    -- Client : la référence (pas d'allocation par image si un Paint lit une table ; le client ne fait pas de Set).
    if v ~= nil then return SERVER and own(v) or v end
    local d = V.Defs[name]
    if d and d.default ~= nil then return SERVER and own(d.default) or d.default end
    return default
end

if SERVER then
    local dirty, scheduled = {}, false

    local function ownerOf(key)
        if key == GLOBAL or not IsValid(key) then return nil end
        if key:IsPlayer() then return key end
        local owner = key.CPPIGetOwner and key:CPPIGetOwner() or key:GetOwner()
        if IsValid(owner) and owner:IsPlayer() then return owner end
    end

    -- Permissions d'un envoi : une question par joueur et par permission, pas une par variable (CAMI coûte).
    local function permCache()
        return setmetatable({}, { __mode = "k" })
    end

    local function hasPerm(cache, ply, perm)
        local mine = cache[ply]
        if not mine then
            mine = {}
            cache[ply] = mine
        end
        local v = mine[perm]
        if v == nil then
            v = Limule.Perm.Has(ply, perm) == true
            mine[perm] = v
        end
        return v
    end

    local function canSee(cache, ply, d, key)
        if d.to == "all" then return true end
        if d.to == "owner" then return ownerOf(key) == ply end
        return hasPerm(cache, ply, d.perm)
    end

    --[[ Variables que chaque client ne connaît pas (Define seulement côté serveur) : jamais envoyées, sinon il ne
         pourrait pas lire la suite du message. Rempli par limule.vars_known ; sans liste, on suppose qu'il connaît tout. ]]--
    V._unknown = V._unknown or setmetatable({}, { __mode = "k" })
    local unknown = V._unknown
    local said = {}

    local function knows(ply, name)
        local u = unknown[ply]
        return not (u and u[name])
    end

    -- Écrit des entrées { key, name } à partir de from, jusqu'à SOFT_BYTES ; renvoie la première non écrite.
    local function writeSome(entries, from)
        local i = from
        while i <= #entries do
            local key, name = entries[i][1], entries[i][2]
            local d = V.Defs[name]
            local bucket = store[key]
            local value = bucket and bucket[name]
            net.WriteBool(true) -- une entrée de plus
            net.WriteBool(key == GLOBAL)
            if key ~= GLOBAL then net.WriteUInt(key:EntIndex(), 16) end
            net.WriteUInt(util.NetworkStringToID(NET_PREFIX .. name), 16)
            net.WriteBool(value ~= nil)
            if value ~= nil then N._write(d.field, value) end
            i = i + 1
            if net.BytesWritten() >= SOFT_BYTES then break end
        end
        net.WriteBool(false) -- fin du message
        return i
    end

    local function sendList(target, entries)
        local i = 1
        while i <= #entries do
            local nextIndex
            N.Send("limule.vars", target, function() nextIndex = writeSome(entries, i) end)
            if not nextIndex or nextIndex <= i then return end -- écriture en échec : déjà affiché
            i = nextIndex
        end
    end

    -- Sans les variables que ce joueur ne connaît pas.
    local function filtered(ply, entries)
        local out = {}
        for _, e in ipairs(entries) do
            if knows(ply, e[2]) then out[#out + 1] = e end
        end
        return out
    end

    -- target : un joueur ou une liste. Les joueurs qui connaissent tout reçoivent le même message.
    local function sendEntries(target, entries)
        local players = isentity(target) and { target } or target
        local common, apart = {}, {}
        for _, ply in ipairs(players) do
            if unknown[ply] then apart[#apart + 1] = ply else common[#common + 1] = ply end
        end
        if #common > 0 then sendList(common, entries) end
        for _, ply in ipairs(apart) do
            local mine = filtered(ply, entries)
            if #mine > 0 then sendList(ply, mine) end
        end
    end

    -- Range une entrée modifiée : dans le lot commun, ou dans le lot de chaque joueur qui peut la voir.
    local function route(key, name, ready, readySet, cache, all, perPlayer)
        local d = V.Defs[name]
        if d.to == "all" then
            all[#all + 1] = { key, name }
            return
        end
        if d.to == "owner" then
            local owner = ownerOf(key)
            if owner and readySet[owner] then
                perPlayer[owner] = perPlayer[owner] or {}
                table.insert(perPlayer[owner], { key, name })
            end
            return
        end
        for _, ply in ipairs(ready) do
            if hasPerm(cache, ply, d.perm) then
                perPlayer[ply] = perPlayer[ply] or {}
                table.insert(perPlayer[ply], { key, name })
            end
        end
    end

    local function flush()
        scheduled = false
        local all, perPlayer = {}, {}
        local ready = N.ReadyList()
        local readySet, cache = {}, permCache()
        for _, ply in ipairs(ready) do readySet[ply] = true end

        for key, names in pairs(dirty) do
            if key == GLOBAL or IsValid(key) then
                for name in pairs(names) do route(key, name, ready, readySet, cache, all, perPlayer) end
            end
        end
        dirty = {}

        if #all > 0 and #ready > 0 then sendEntries(ready, all) end
        for ply, entries in pairs(perPlayer) do sendEntries(ply, entries) end
    end
    V._Flush = flush -- tests

    -- Liste des variables connues du client, par morceaux ; à la fin, celles du serveur qui n'y sont pas.
    local partial = setmetatable({}, { __mode = "k" })
    N.Message("limule.vars_known", { dir = "toServer", rate = 20, maxBytes = 60000, public = true,
        schema = { names = { "list", "str(96)", 500 }, last = "bool", late = "bool" },
        receive = function(data, ply)
            if data.late then
                -- Déclarées après l'arrivée du joueur : retirées des inconnues.
                local u = unknown[ply]
                if u then
                    for _, name in ipairs(data.names) do u[name] = nil end
                    if next(u) == nil then unknown[ply] = nil end
                end
                return
            end
            local got = partial[ply] or { n = 0, set = {} }
            partial[ply] = got
            for _, name in ipairs(data.names) do
                if got.n < MAX_KNOWN and not got.set[name] then
                    got.set[name] = true
                    got.n = got.n + 1
                end
            end
            if not data.last then return end
            partial[ply] = nil
            local missing
            for name in pairs(V.Defs) do
                if not got.set[name] then
                    missing = missing or {}
                    missing[name] = true
                    if not said[name] then
                        said[name] = true
                        log.warn(Limule.L("limule.vars.not_on_client", { name = name }))
                    end
                end
            end
            unknown[ply] = missing
        end,
    })

    function V.Set(ent, name, value)
        local d = V.Defs[name]
        if not d then error("Limule.Vars.Set: unknown variable " .. tostring(name), 2) end
        if ent ~= nil and not IsValid(ent) then return end
        if value ~= nil then
            local err = N._validate(d.field, value)
            if err then error("Limule.Vars.Set: " .. err, 2) end
        end

        local key = keyOf(ent)
        local bucket = store[key]
        if not bucket then
            bucket = {}
            store[key] = bucket
        end
        local old = bucket[name]
        if same(old, value) then return end
        value = own(value)
        bucket[name] = value

        dirty[key] = dirty[key] or {}
        dirty[key][name] = true
        if not scheduled then
            scheduled = true
            timer.Simple(0, flush)
        end
        fire(name, ent, old, value)
    end

    -- Tout ce que ce joueur a le droit de voir.
    function V.SendSnapshot(ply)
        local entries, cache = {}, permCache()
        for key, bucket in pairs(store) do
            if key == GLOBAL or IsValid(key) then
                for name in pairs(bucket) do
                    local d = V.Defs[name]
                    if d and canSee(cache, ply, d, key) then entries[#entries + 1] = { key, name } end
                end
            end
        end
        if #entries > 0 then sendEntries(ply, entries) end
    end

    --[[ Snapshot à chaque envoi de perms : à l'arrivée du joueur (Limule.Perm envoie sa liste
         dès qu'il est prêt), puis à chaque changement de rang, qui peut ouvrir des variables "perm:". ]]--
    hook.Add("Limule.PermsChanged", "Limule.Vars", function(ply)
        if N.IsReady(ply) then V.SendSnapshot(ply) end
    end)

    hook.Add("EntityRemoved", "Limule.Vars", function(ent)
        if not store[ent] then return end
        store[ent] = nil
        dirty[ent] = nil
        local ready = N.ReadyList()
        if #ready > 0 then
            local index = ent:EntIndex()
            N.Send("limule.vars_drop", ready, { index = index })
        end
    end)
else
    local function apply(key, name, value)
        local bucket = store[key]
        if not bucket then
            bucket = {}
            store[key] = bucket
        end
        local old = bucket[name]
        bucket[name] = value
        if same(old, value) then return end
        fire(name, key ~= GLOBAL and Entity(key) or nil, old, value)
    end

    N.Message("limule.vars", {
        dir = "toClient",
        receive = function()
            while net.ReadBool() do
                local key = net.ReadBool() and GLOBAL or net.ReadUInt(16)
                local full = util.NetworkIDToString(net.ReadUInt(16)) or ""
                local name = string.sub(full, #NET_PREFIX + 1)
                local d = V.Defs[name]
                if not d then
                    -- Impossible de lire la suite sans connaître le type (le serveur ne devrait plus l'envoyer).
                    log.error("unknown variable %s from server (Define it in a shared file)", full)
                    return
                end
                local value
                if net.ReadBool() then
                    local ok, v = pcall(N._read, d.field)
                    if not ok then
                        log.error("variable %s: %s", name, N._readError(v))
                        return
                    end
                    value = v
                end
                apply(key, name, value)
            end
        end,
    })

    -- Perm perdue : on efface les variables "perm:" qu'on n'a plus le droit de voir.
    hook.Add("Limule.PermsChanged", "Limule.Vars", function()
        for key, bucket in pairs(store) do
            for name, old in pairs(bucket) do
                local d = V.Defs[name]
                if d and d.to == "perm" and not Limule.Perm.Has(LocalPlayer(), d.perm) then
                    bucket[name] = nil
                    fire(name, key ~= GLOBAL and Entity(key) or nil, old, nil)
                end
            end
        end
    end)

    -- Variables connues, envoyées juste avant « prêt » (puis celles déclarées plus tard).
    N.Message("limule.vars_known", { dir = "toServer", schema = { names = { "list", "str(96)", 500 }, last = "bool", late = "bool" } })
    local sentKnown = false
    local function sendKnown(names, late)
        for from = 1, math.max(#names, 1), 500 do
            local chunk = {}
            for i = from, math.min(from + 499, #names) do chunk[#chunk + 1] = names[i] end
            N.SendToServer("limule.vars_known", { names = chunk, last = from + 500 > #names, late = late == true })
        end
    end
    N._BeforeReady = N._BeforeReady or {}
    N._BeforeReady.vars = function()
        sentKnown = true
        local names = {}
        for name in pairs(V.Defs) do
            if #name <= 96 then names[#names + 1] = name end
        end
        table.sort(names)
        sendKnown(names)
    end
    V._AfterDefine = function(name)
        -- Déclarée après l'arrivée : un morceau de plus (le serveur la suppose connue s'il ne l'a pas encore vue).
        if sentKnown and #name <= 96 then sendKnown({ name }, true) end
    end

    N.Message("limule.vars_drop", {
        dir = "toClient",
        schema = { index = "u16" },
        receive = function(data)
            local bucket = store[data.index]
            if not bucket then return end
            store[data.index] = nil
            for name, old in pairs(bucket) do fire(name, Entity(data.index), old, nil) end
        end,
    })
end

if SERVER then
    N.Message("limule.vars", { dir = "toClient" })
    N.Message("limule.vars_drop", { dir = "toClient", schema = { index = "u16" } })
end

