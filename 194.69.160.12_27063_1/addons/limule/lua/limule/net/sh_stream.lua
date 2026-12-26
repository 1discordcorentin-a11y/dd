-- oink.industries
-- lua source: addons/limule/lua/limule/net/sh_stream.lua
--[[ Gros volumes réseau (au-delà des 64 Ko d'un message net).
       Limule.Net.Message("monaddon.catalogue", {
           dir = "toClient",
           stream = true,                     -- découpé en morceaux, recollé et vérifié avant receive
           maxBytes = 2 * 1024 * 1024,        -- taille max avant compression (1 Mo par défaut)
           perm = "monaddon.admin",           -- reçu du client : vérifiée avant de réserver la mémoire
           allow = function(ply) return true end, -- reçu du client : autre contrôle, au même moment
           rate = 1,                          -- envois commencés par seconde et par joueur
           receive = function(data, ply) end, -- data : la table ou la chaîne envoyée
       })
       Limule.Net.Send("monaddon.catalogue", ply, catalogue, function(ok, reason) end)
     Transport : StreamNet d'InfHorus (MIT, limule/thirdparty/streamnet), rangé dans Limule._StreamNet. Morceaux
     de 16 Ko, réenvoi des morceaux perdus, contrôle CRC, abandon au bout de 20 s sans progrès, nettoyage à la
     déconnexion. Côté serveur, un joueur a au plus 4 transferts et 8 Mo en cours, un seul par message.
     Un transfert refusé (taille, permission, cadence) compte comme un message refusé : Limule.NetAbuse puis kick. ]]--

local N = Limule.Net
local log = Limule.Log("net")
local PATH = "limule/thirdparty/streamnet/streamnet.lua"

if SERVER then AddCSLuaFile(PATH) end

-- Réglages posés avant le chargement (StreamNet garde ceux qui existent déjà).
Limule._StreamNet = Limule._StreamNet or {}
local SN = Limule._StreamNet
SN.Config = SN.Config or {}
local cfg = SN.Config
cfg.ChannelName = "limule.stream"
cfg.MaximumIncomingTransfersPerPeer = cfg.MaximumIncomingTransfersPerPeer or 4
cfg.MaximumIncomingBytesPerPeer = cfg.MaximumIncomingBytesPerPeer or 8 * 1024 * 1024

local fn, err = Limule._CompileLua(PATH)
local loaded = fn ~= nil
if loaded then loaded, err = pcall(fn) end
N.StreamReady = loaded and isfunction(SN.SendRaw) or false
if not N.StreamReady then
    log.error("stream transport not loaded, big messages cannot be sent: %s", tostring(err or "missing file"))
end

local byLower = {} -- nom StreamNet en minuscules -> message Limule

local function isFailed(m)
    local owner = Limule.Addons[m.owner]
    return owner and owner.state == "failed"
end

-- Contrôles serveur avant de réserver la mémoire du transfert.
local function onHeader(m, ply)
    if Limule.BootError or isFailed(m) then return false, "stopped" end
    if not IsValid(ply) then return false, "no player" end
    if m.perm and not Limule.Perm.Has(ply, m.perm) then
        N.Reject(ply, m.name, "stream: no permission " .. m.perm)
        return false, "no permission"
    end
    if m.allow then
        local ok, res = Limule.Try(m.label .. " allow", m.allow, ply)
        if not ok or res ~= true then
            N.Reject(ply, m.name, "stream: refused by allow")
            return false, "refused"
        end
    end
    if m.alive and not ply:Alive() then return false, "dead" end
    return true
end

-- Charge utile : « J » + JSON pour une table, « S » + texte pour une chaîne.
local function encode(data)
    if istable(data) then
        local json = util.TableToJSON(data)
        if not json then return nil, "table cannot be turned into JSON" end
        return "J" .. json
    elseif isstring(data) then
        return "S" .. data
    end
    return nil, "stream data must be a table or a string"
end

local function decode(bytes)
    local tag, rest = string.sub(bytes, 1, 1), string.sub(bytes, 2)
    if tag == "S" then return true, rest end
    if tag == "J" then
        local t = util.JSONToTable(rest, false, true)
        if istable(t) then return true, t end
    end
    return false
end

local function deliver(m, bytes, ply)
    if Limule.BootError or isFailed(m) then return end
    if SERVER then
        if not IsValid(ply) then return end
        -- Permission relue : elle a pu changer pendant le transfert.
        if m.perm and not Limule.Perm.Has(ply, m.perm) then return N.Reject(ply, m.name, "stream: no permission " .. m.perm) end
    end
    if not m.receive then
        log.debug("%s received but has no receiver", m.name)
        return
    end
    local ok, data = decode(bytes)
    if not ok then
        if SERVER then return N.Reject(ply, m.name, "stream: bad data") end
        log.warn("%s: bad data from server", m.name)
        return
    end
    Limule.Try(m.label, m.receive, data, ply, #bytes)
end

function N._StreamRegister(m)
    if not N.StreamReady then return end
    byLower[string.lower(m.netName)] = m
    local policy = {
        Direction = m.dir == "toServer" and "client_to_server" or m.dir == "toClient" and "server_to_client" or "any",
        MaxBytes = m.maxBytes + 1, -- + la lettre J / S
        MaxInFlight = 1,
        MaxPerWindow = m.rate and { Limit = m.rate, Window = 1 } or nil,
    }
    if SERVER then policy.OnHeader = function(ply) return onHeader(m, ply) end end
    SN.Receive(m.netName, policy, function(a, b)
        local ply, bytes
        if SERVER then ply, bytes = a, b else bytes = a end
        if Limule.Perf.On then return Limule.Perf.Run(m.perf, deliver, m, bytes, ply) end
        deliver(m, bytes, ply)
    end)
end

-- Messages déclarés avant ce fichier (rechargement) : branchés maintenant.
for _, m in pairs(N.Messages) do
    if m.stream then N._StreamRegister(m) end
end

if SERVER and N.StreamReady then
    -- Refus du transport (taille, cadence, sens...) : comptés comme les autres messages refusés.
    SN.OnRejected(function(ply, info)
        local m = byLower[string.lower(tostring(info.Name or ""))]
        if m and IsValid(ply) and info.Rule ~= "OnHeader" then
            N.Reject(ply, m.name, "stream: " .. tostring(info.Rule))
        end
    end)
end

local TO_CLIENT = { toClient = true, both = true }
local TO_SERVER = { toServer = true, both = true }

-- Envoi : target = joueur ou liste (serveur), nil (client). done(ok, raison) une fois tout arrivé ou abandonné.
function N._StreamSend(m, target, data, done)
    local function finish(ok, reason)
        if done then Limule.Try(m.label .. " done", done, ok, reason) end
        return ok
    end
    local allowed = SERVER and TO_CLIENT or TO_SERVER
    if not allowed[m.dir] then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. m.name .. " cannot be sent this way (dir = " .. m.dir .. ")", 3) .. "\n")
        return finish(false, "wrong direction")
    end
    local payload, e = encode(data)
    if not payload then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. m.name .. ": " .. e, 3) .. "\n")
        return finish(false, e)
    end
    if #payload - 1 > m.maxBytes then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: " .. m.name .. ": " .. (#payload - 1) .. " bytes, more than maxBytes " .. m.maxBytes, 3) .. "\n")
        return finish(false, "too big")
    end
    if not N.StreamReady then return finish(false, "stream transport not loaded") end

    local opts = {}
    if SERVER then
        if isentity(target) then target = { target } end
        local list = {}
        for _, ply in ipairs(target or {}) do
            if IsValid(ply) then list[#list + 1] = ply end
        end
        if #list == 0 then return finish(true) end
        if done then
            opts.OnAllComplete = function(summary)
                finish((summary.Failed or 0) == 0, (summary.Failed or 0) > 0 and "failed for " .. summary.Failed .. " player(s)" or nil)
            end
        end
        local id, why = SN.SendRaw(m.netName, list, payload, opts)
        if not id then return finish(false, tostring(why or "not started")) end
        return true
    end

    if done then opts.OnComplete = function(ok, reason) finish(ok == true, reason) end end
    local id, why = SN.SendRaw(m.netName, payload, opts)
    if not id then return finish(false, tostring(why or "not started")) end
    return true
end

