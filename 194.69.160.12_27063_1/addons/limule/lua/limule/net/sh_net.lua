-- oink.industries
-- lua source: addons/limule/lua/limule/net/sh_net.lua
--[[ Réseau typé.
       Limule.Net.Message("monaddon.ouvrir", {
           dir = "toClient",                  -- "toClient" (défaut), "toServer" ou "both"
           schema = { id = "u32", nom = "str(64)", liste = { "list", "u8", 16 } },
           perm = "monaddon.admin",           -- reçu du client : vérifiée avant de lire
           rate = 10,                         -- par seconde et par joueur (false = illimité)
           maxBytes = 4096,                   -- reçu du client : taille max, vérifiée avant de lire
           receive = function(data, ply) end,
       })
       Limule.Net.Send(name, ply, data) / Broadcast(name, data) / SendToServer(name, data)
     Gros volumes (au-delà de 64 Ko) : stream = true, voir net/sh_stream.lua. data est alors une table (JSON) ou
     une chaîne, maxBytes sa taille max avant compression (1 Mo par défaut), et Send prend un 4e argument
     done(ok, raison) appelé quand tout est arrivé.
     Types : bool, u8 u16 u32, i8 i16 i32, f32 f64, str(max), ent, player, vec, ang, color,
     { "list", type, max }, table imbriquée. Suffixe "?" : valeur facultative (ex. "u8?").
     Sans schéma : data est une fonction qui écrit, et receive lit à la main (data = nil).
     Messages refusés : jetés en silence ; un joueur qui insiste lance Limule.NetAbuse puis est kické. ]]--

Limule.Net = Limule.Net or {}
local N = Limule.Net
N.Messages = N.Messages or {}
N.ReadyPlayers = N.ReadyPlayers or setmetatable({}, { __mode = "k" })

local PREFIX = "limule:"
local log = Limule.Log("net")

-- === Codec ==================================================================

local INT = { u8 = { 8, false }, u16 = { 16, false }, u32 = { 32, false }, i8 = { 8, true }, i16 = { 16, true }, i32 = { 32, true } }
local SIMPLE = { bool = true, f32 = true, f64 = true, ent = true, player = true, vec = true, ang = true, color = true }

local function bitsFor(max)
    local b = 1
    while 2 ^ b - 1 < max do b = b + 1 end
    return b
end

local compile

function compile(spec, path)
    if isstring(spec) then
        local optional = string.sub(spec, -1) == "?"
        if optional then spec = string.sub(spec, 1, -2) end
        local f = { optional = optional, path = path }

        local max = string.match(spec, "^str%((%d+)%)$")
        if max then
            f.t, f.max = "str", tonumber(max)
        elseif INT[spec] then
            f.t, f.bits, f.signed = "int", INT[spec][1], INT[spec][2]
            f.lo = f.signed and -2 ^ (f.bits - 1) or 0
            f.hi = f.signed and 2 ^ (f.bits - 1) - 1 or 2 ^ f.bits - 1
        elseif SIMPLE[spec] then
            f.t = spec
        elseif spec == "str" then
            error("net schema " .. path .. ": str needs a max size, ex. str(64)", 0)
        else
            error("net schema " .. path .. ": unknown type " .. spec, 0)
        end
        return f
    end

    if istable(spec) and spec[1] == "list" then
        local max = spec[3]
        if not isnumber(max) or max < 1 or max > 65535 or max ~= math.floor(max) then
            error("net schema " .. path .. ": list needs a max between 1 and 65535", 0)
        end
        return { t = "list", item = compile(spec[2], path .. "[]"), max = max, bits = bitsFor(max), path = path }
    end

    if istable(spec) then
        local keys = {}
        for k in pairs(spec) do
            if not isstring(k) then error("net schema " .. path .. ": field names must be strings", 0) end
            keys[#keys + 1] = k
        end
        table.sort(keys)

        local fields = {}
        for _, k in ipairs(keys) do
            local f = compile(spec[k], path .. "." .. k)
            f.key = k
            fields[#fields + 1] = f
        end
        return { t = "struct", fields = fields, path = path }
    end

    error("net schema " .. path .. ": invalid type", 0)
end

-- Vérifie une valeur avant tout envoi : renvoie un message d'erreur, ou nil si elle est valide.
local function validate(f, v)
    if v == nil then
        if f.optional or f.t == "struct" and #f.fields == 0 then return end
        return "missing value at " .. f.path
    end

    local t = f.t
    if t == "int" then
        if not isnumber(v) or v ~= math.floor(v) or v < f.lo or v > f.hi then
            return f.path .. ": expected an integer in [" .. f.lo .. ", " .. f.hi .. "], got " .. tostring(v)
        end
    elseif t == "bool" then
        if not isbool(v) then return f.path .. ": expected a boolean" end
    elseif t == "f32" or t == "f64" then
        if not isnumber(v) or v ~= v or v == math.huge or v == -math.huge then return f.path .. ": expected a finite number" end
    elseif t == "str" then
        if not isstring(v) then return f.path .. ": expected a string" end
        if #v > f.max then return f.path .. ": string longer than " .. f.max .. " bytes" end
    elseif t == "ent" then
        if not isentity(v) then return f.path .. ": expected an entity (or NULL)" end
    elseif t == "player" then
        if not (IsValid(v) and v:IsPlayer()) then return f.path .. ": expected a valid player" end
    elseif t == "vec" then
        if not isvector(v) then return f.path .. ": expected a Vector" end
    elseif t == "ang" then
        if not isangle(v) then return f.path .. ": expected an Angle" end
    elseif t == "color" then
        if not (istable(v) and isnumber(v.r) and isnumber(v.g) and isnumber(v.b)) then return f.path .. ": expected a Color" end
    elseif t == "list" then
        if not istable(v) then return f.path .. ": expected a list" end
        if #v > f.max then return f.path .. ": list longer than " .. f.max end
        for i = 1, #v do
            local err = validate(f.item, v[i])
            if err then return err end
        end
    elseif t == "struct" then
        if not istable(v) then return f.path .. ": expected a table" end
        for _, fld in ipairs(f.fields) do
            local err = validate(fld, v[fld.key])
            if err then return err end
        end
    end
end

-- Écrit une valeur déjà validée.
local write

function write(f, v)
    if f.optional then
        net.WriteBool(v ~= nil)
        if v == nil then return end
    end

    local t = f.t
    if t == "int" then
        if f.signed then net.WriteInt(v, f.bits) else net.WriteUInt(v, f.bits) end
    elseif t == "bool" then net.WriteBool(v)
    elseif t == "f32" then net.WriteFloat(v)
    elseif t == "f64" then net.WriteDouble(v)
    elseif t == "str" then net.WriteString(v)
    elseif t == "ent" or t == "player" then net.WriteEntity(v)
    elseif t == "vec" then net.WriteVector(v)
    elseif t == "ang" then net.WriteAngle(v)
    elseif t == "color" then net.WriteColor(v, true)
    elseif t == "list" then
        net.WriteUInt(#v, f.bits)
        for i = 1, #v do write(f.item, v[i]) end
    elseif t == "struct" then
        v = v or {}
        for _, fld in ipairs(f.fields) do write(fld, v[fld.key]) end
    end
end

local function bad(msg) error({ limuleNet = msg }, 0) end

-- Lit une valeur ; lève une erreur { limuleNet = raison } si les données sont invalides.
local read

function read(f)
    if f.optional and not net.ReadBool() then return nil end

    local t = f.t
    if t == "int" then
        if f.signed then return net.ReadInt(f.bits) end
        return net.ReadUInt(f.bits)
    elseif t == "bool" then return net.ReadBool()
    elseif t == "f32" or t == "f64" then
        local v = t == "f32" and net.ReadFloat() or net.ReadDouble()
        if v ~= v or v == math.huge or v == -math.huge then bad(f.path .. ": not a finite number") end
        return v
    elseif t == "str" then
        local s = net.ReadString()
        if #s > f.max then bad(f.path .. ": string too long") end
        return s
    elseif t == "ent" then return net.ReadEntity()
    elseif t == "player" then
        local p = net.ReadEntity()
        if not (IsValid(p) and p:IsPlayer()) then bad(f.path .. ": not a player") end
        return p
    elseif t == "vec" then return net.ReadVector()
    elseif t == "ang" then return net.ReadAngle()
    elseif t == "color" then return net.ReadColor(true)
    elseif t == "list" then
        local n = net.ReadUInt(f.bits)
        if n > f.max then bad(f.path .. ": list too long") end
        local out = {}
        for i = 1, n do out[i] = read(f.item) end
        return out
    elseif t == "struct" then
        local out = {}
        for _, fld in ipairs(f.fields) do out[fld.key] = read(fld) end
        return out
    end
end

-- Partagé avec Limule.Vars.
N._compile, N._validate, N._write, N._read = compile, validate, write, read

local function readError(err)
    return istable(err) and err.limuleNet or tostring(err)
end
N._readError = readError

-- === Abus ===================================================================

local cvKick, cvAbuse
if SERVER then
    cvKick = CreateConVar("limule_net_kick", "1", FCVAR_ARCHIVE, "LimuleLib: kick players who flood invalid net messages")
    cvAbuse = CreateConVar("limule_net_abuse", "50", FCVAR_ARCHIVE, "LimuleLib: rejected net messages in 10 s before Limule.NetAbuse")
end

local ABUSE_WINDOW = 10
local abuse = setmetatable({}, { __mode = "k" })

-- Message refusé : jeté en silence ; au-delà du seuil, hook puis kick.
local function reject(ply, m, reason, notAbuse)
    if Limule.IsDebug("net") then
        log.debug("rejected %s from %s: %s", m.name, tostring(ply), reason)
    end
    if notAbuse then return end

    local now = SysTime()
    local a = abuse[ply]
    if not a or now >= a.reset then
        a = { count = 0, reset = now + ABUSE_WINDOW }
        abuse[ply] = a
    end
    a.count = a.count + 1
    if a.count < cvAbuse:GetInt() then return end

    a.count, a.reset = 0, now + ABUSE_WINDOW
    log.warn("%s (%s) floods invalid net messages (%s: %s)", ply:Nick(), ply:SteamID64(), m.name, reason)

    if Limule.Hooks.Ask("Limule.NetAbuse", ply, m.name, reason) == true then return end
    if cvKick:GetBool() then
        Limule.Hooks.Run("Limule.NetKicked", ply, m.name, reason)
        ply:Kick(Limule.L("limule.net.kicked", nil, ply))
    end
end

--[[ Refus décidé dans un handler (permission propre à l'objet visé, données incohérentes...) : compté comme
     les refus faits avant la lecture, pour qu'un joueur qui insiste finisse par Limule.NetAbuse puis le kick. ]]--
function N.Reject(ply, name, reason)
    if CLIENT or not IsValid(ply) then return end
    local m = N.Messages[name]
    if m then reject(ply, m, tostring(reason or "refused")) end
end

local function allowRate(m, ply)
    if not m.rate then return true end
    local now = SysTime()
    local r = m.rates[ply]
    if not r then
        r = { count = 0, reset = 0 }
        m.rates[ply] = r
    end
    if now >= r.reset then r.count, r.reset = 0, now + 1 end
    r.count = r.count + 1
    return r.count <= m.rate
end

-- === Réception ==============================================================

local function blocked()
    error("net.ReadTable and net.ReadType are not allowed on data sent by clients", 2)
end

-- Lecture manuelle d'un message client : ReadTable / ReadType coupés le temps du handler.
local function manualFromClient(m, len, ply)
    local readTable, readType = net.ReadTable, net.ReadType
    net.ReadTable, net.ReadType = blocked, blocked
    Limule.Try(m.label, m.receive, nil, ply, len)
    net.ReadTable, net.ReadType = readTable, readType
end

local function onReceive(m, len, ply)
    -- Lib à moitié chargée : les handlers déjà branchés tomberaient sur des fonctions absentes.
    if Limule.BootError then return end
    -- Même chose pour un addon arrêté après une erreur (fichier qui plante, migration échouée).
    local owner = Limule.Addons[m.owner]
    if owner and owner.state == "failed" then
        log.debug("%s ignored: addon %s is stopped", m.name, m.owner)
        return
    end

    if SERVER then
        if not IsValid(ply) then return end
        if m.dir == "toClient" then return reject(ply, m, "wrong direction") end
        if not allowRate(m, ply) then return reject(ply, m, "rate limit") end
        if len > m.maxBytes * 8 then return reject(ply, m, "too big (" .. math.ceil(len / 8) .. " bytes)") end
        if m.perm and not Limule.Perm.Has(ply, m.perm) then return reject(ply, m, "no permission " .. m.perm) end
        if m.alive and not ply:Alive() then return reject(ply, m, "dead", true) end
    elseif m.dir == "toServer" then
        return
    end

    if not m.receive then
        log.debug("%s received but has no receiver", m.name)
        return
    end

    if not m.schema then
        if SERVER then return manualFromClient(m, len, ply) end
        return Limule.Try(m.label, m.receive, nil, nil, len)
    end

    local ok, data = pcall(read, m.schema)
    if not ok then
        if SERVER then return reject(ply, m, "bad data: " .. readError(data)) end
        log.warn("%s: bad data from server: %s", m.name, readError(data))
        return
    end
    Limule.Try(m.label, m.receive, data, ply, len)
end

-- === Déclaration ============================================================

local DIRS = { toClient = true, toServer = true, both = true }

function N.Message(name, def)
    def = def or {}
    if not isstring(name) or not string.match(name, "^[a-z][a-z0-9_]*%.[%w_%.%-]+$") then
        error("Limule.Net.Message: invalid name " .. tostring(name) .. " (expected <addon>.<name>)", 2)
    end
    local dir = def.dir or "toClient"
    if not DIRS[dir] then error("Limule.Net.Message(" .. name .. "): invalid dir " .. tostring(dir), 2) end

    local m = N.Messages[name] or { rates = setmetatable({}, { __mode = "k" }) }
    m.name = name
    m.netName = PREFIX .. name
    m.label = "net " .. name
    m.owner = string.match(name, "^([^%.]+)")
    m.dir = dir
    m.schema = def.schema and compile(def.schema, name) or nil
    m.perm = def.perm
    m.alive = def.alive
    m.rate = def.rate == nil and 10 or def.rate
    m.stream = def.stream == true or nil
    m.allow = def.allow
    m.maxBytes = def.maxBytes or (m.stream and 1048576 or 4096)
    m.unreliable = def.unreliable
    m.receive = def.receive or m.receive
    N.Messages[name] = m
    -- Mesuré par limule_perf (lecture, contrôles et handler), au nom de l'addon qui préfixe le message.
    m.perf = m.perf or Limule.Perf.Entry("net", name, string.match(name, "^([^%.]+)"))

    -- Gros volumes : pas de net string, le transport découpé de net/sh_stream.lua s'en charge.
    if m.stream then
        if m.schema then error("Limule.Net.Message(" .. name .. "): a stream message takes no schema", 2) end
        if N._StreamRegister then N._StreamRegister(m) end
        return m
    end

    if SERVER then
        util.AddNetworkString(m.netName)
        if dir ~= "toClient" and not m.perm and not def.public and Limule.IsDebug("net") then
            log.debug("%s accepts data from any player (no perm)", name)
        end
    end
    net.Receive(m.netName, function(len, ply)
        if Limule.Perf.On then
            Limule.Perf.AddBytes(m.perf, math.ceil(len / 8))
            return Limule.Perf.Run(m.perf, onReceive, m, len, ply)
        end
        onReceive(m, len, ply)
    end)
    return m
end

function N.Receive(name, fn)
    local m = N.Messages[name]
    if not m then error("Limule.Net.Receive: unknown message " .. tostring(name), 2) end
    m.receive = fn
end

-- === Envoi ==================================================================

local TO_CLIENT = { toClient = true, both = true }
local TO_SERVER = { toServer = true, both = true }

-- Limite d'un message dans GMod : 64 Ko. Au-delà, l'envoi est refusé (message pas parti, erreur affichée).
local MAX_MESSAGE = 65533

local function tooBig(name)
    local n = net.BytesWritten()
    if n <= MAX_MESSAGE then return false end
    ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. name .. " is too big (" .. n .. " bytes, GMod allows 64 KB)", 4) .. "\n")
    return true
end

-- Valide, puis démarre et écrit le message. Renvoie le message, ou nil et la raison ("invalid", "too_big")
-- (erreur affichée) si rien n'est parti.
local function prepare(name, data, allowed)
    local m = N.Messages[name]
    if not m then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: unknown message " .. tostring(name), 3) .. "\n")
        return
    end
    if not allowed[m.dir] then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. name .. " cannot be sent this way (dir = " .. m.dir .. ")", 3) .. "\n")
        return
    end

    if m.schema then
        local err = isfunction(data) and "a schema message takes a data table, not a function" or validate(m.schema, data)
        if err then
            ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. name .. ": " .. err, 3) .. "\n")
            return
        end
        net.Start(m.netName, m.unreliable)
        -- Données déjà validées : une erreur ici vient du tampon de GMod plein (plus de 64 Ko).
        local ok, writeErr = pcall(write, m.schema, data)
        if not ok then
            ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. name .. " could not be written (too big?): " .. tostring(writeErr), 3) .. "\n")
            return nil, "too_big"
        end
        if tooBig(name) then return nil, "too_big" end
        return m
    end

    if data ~= nil and not isfunction(data) then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. name .. " has no schema: pass a writer function", 3) .. "\n")
        return
    end
    net.Start(m.netName, m.unreliable)
    if data then
        local ok = Limule.Try("net write " .. name, data)
        if not ok then return nil, "invalid" end
    end
    if tooBig(name) then return nil, "too_big" end
    return m
end

-- limule_perf : un envoi (écriture des données comprise : JSON, compression) compte sous « send <message> ».
local Perf = Limule.Perf
local function sendEntry(name)
    local m = N.Messages[name]
    if not m then return Perf.Entry("send", tostring(name), "?") end
    m.perfSend = m.perfSend or Perf.Entry("send", name, string.match(name, "^([^%.]+)"))
    return m.perfSend
end

-- Octets du message en cours d'écriture, fois le nombre de copies envoyées.
local function countBytes(name, copies)
    if Perf.On then Perf.AddBytes(sendEntry(name), net.BytesWritten() * copies) end
end

local function copiesFor(target)
    if isentity(target) then return target.IsBot and target:IsBot() and 0 or 1 end
    if istable(target) then
        local n = 0
        for _, p in ipairs(target) do
            if not (p.IsBot and p:IsBot()) then n = n + 1 end
        end
        return n
    end
    if target.GetCount then return target:GetCount() end  -- CRecipientFilter
    return 1
end

if SERVER then
    --[[ Cible encore là ? Un rappel asynchrone (base, HTTP) répond souvent à un joueur parti entre-temps :
         joueur invalide = rien n'est écrit ; dans une liste, les joueurs partis sont retirés. ]]--
    local function liveTarget(target)
        if isentity(target) then return IsValid(target) and target or nil end
        if istable(target) then
            local out = {}
            for _, ply in ipairs(target) do
                if IsValid(ply) then out[#out + 1] = ply end
            end
            return #out > 0 and out or nil
        end
        return target -- CRecipientFilter
    end

    -- Les retours : true, ou false et la raison ("gone", "invalid", "too_big").
    local function send(name, target, data)
        target = liveTarget(target)
        if not target then
            log.debug("%s not sent: the player left", tostring(name))
            return false, "gone"
        end
        local m, why = prepare(name, data, TO_CLIENT)
        if not m then return false, why or "invalid" end
        countBytes(name, copiesFor(target))
        net.Send(target)
        return true
    end

    local function broadcast(name, data)
        local m, why = prepare(name, data, TO_CLIENT)
        if not m then return false, why or "invalid" end
        -- Les bots ne reçoivent rien : seuls les vrais joueurs comptent.
        countBytes(name, player.GetHumans and #player.GetHumans() or #player.GetAll())
        net.Broadcast()
        return true
    end

    -- target : un joueur, une table de joueurs ou un CRecipientFilter. Obligatoire.
    function N.Send(name, target, data, done)
        if target == nil then
            ErrorNoHalt(debug.traceback("[LimuleLib] net: Send(" .. tostring(name) .. ") needs a target, use Broadcast", 2) .. "\n")
            return false
        end
        local sm = N.Messages[name]
        if sm and sm.stream then return N._StreamSend(sm, target, data, done) end
        if Perf.On then return Perf.Run(sendEntry(name), send, name, target, data) end
        return send(name, target, data)
    end

    function N.Broadcast(name, data, done)
        local sm = N.Messages[name]
        if sm and sm.stream then return N._StreamSend(sm, player.GetAll(), data, done) end
        if Perf.On then return Perf.Run(sendEntry(name), broadcast, name, data) end
        return broadcast(name, data)
    end
else
    local function sendToServer(name, data)
        local m, why = prepare(name, data, TO_SERVER)
        if not m then return false, why or "invalid" end
        countBytes(name, 1)
        net.SendToServer()
        return true
    end

    function N.SendToServer(name, data, done)
        local sm = N.Messages[name]
        if sm and sm.stream then return N._StreamSend(sm, nil, data, done) end
        if Perf.On then return Perf.Run(sendEntry(name), sendToServer, name, data) end
        return sendToServer(name, data)
    end
end

-- === Joueur prêt ============================================================
-- Le client prévient quand il a fini de charger ; le serveur peut alors lui envoyer son état.

N.Message("limule.ready", { dir = "toServer", rate = 1, maxBytes = 8, public = true })

if SERVER then
    function N.IsReady(ply)
        return N.ReadyPlayers[ply] == true
    end

    -- Joueurs prêts, dans une table neuve.
    function N.ReadyList()
        local out = {}
        for _, ply in ipairs(player.GetAll()) do
            if N.ReadyPlayers[ply] then out[#out + 1] = ply end
        end
        return out
    end

    N.Receive("limule.ready", function(_, ply)
        if N.ReadyPlayers[ply] then return end
        N.ReadyPlayers[ply] = true
        Limule.Hooks.Run("Limule.PlayerReady", ply)
    end)
else
    -- N._BeforeReady : ce que le serveur doit savoir avant « prêt » (ex. variables connues, net/sh_vars.lua).
    N._BeforeReady = N._BeforeReady or {}
    Limule.OnGameReady(function()
        for id, fn in SortedPairs(N._BeforeReady) do Limule.Try("net before ready " .. id, fn) end
        N.SendToServer("limule.ready")
    end)
end

