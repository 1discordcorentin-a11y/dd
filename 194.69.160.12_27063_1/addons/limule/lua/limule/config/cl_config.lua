-- oink.industries
-- lua source: addons/limule/lua/limule/config/cl_config.lua
--[[ Config, côté client : valeurs des champs client (Limule.Config.Get), et API de l'éditeur (phase 7).
       Limule.Config.Open(id, function(values, secretsSet, rev, hashes) end, onDenied, onWait) -- config complète
         onDenied(reason, size) : reason = "too_big" (size = octets de JSON) ou nil (pas la permission)
         onWait(size) : grosse config, elle arrive par le stream
       Limule.Config.Save(id, changes, base, force, function(ok, res) end)
         base = { clé = empreinte reçue à l'ouverture (hashes) } ; res = { rev, errors, conflicts, changed, hashes }
     Hook Limule.ConfigChanged(id, rev, by) : un autre admin a enregistré cette config. ]]--

local C = Limule.Config
local N = Limule.Net

-- Avant réception : défauts des champs client.
function C._Load(def)
    def._rev = 0
    def._values = C._sanitize(def, {}, C._isClient)
    C._apply(def, nil)
end

local function applyValues(id, rev, full, data)
    local def = C.List[id]
    if not def or not istable(data) then return end

    local changed = {}
    if full then
        def._values = C._sanitize(def, data, C._isClient)
        changed = C.ClientFields(def)
    else
        for k, v in pairs(data) do
            local f = def.byKey[k]
            if f and C._isClient(f) then
                def._values[k] = C._sanitizeValue(f, v)
                changed[#changed + 1] = k
            end
        end
    end
    def._rev = rev
    table.sort(changed)
    C._apply(def, changed)
end

N.Receive("limule.config.values", function()
    local id = net.ReadString()
    local rev = net.ReadUInt(32)
    local full = net.ReadBool()
    applyValues(id, rev, full, C._readBlob())
end)

local function fromJSON(json)
    local t = isstring(json) and util.JSONToTable(json, false, true) -- clés des champs map gardées en chaînes
    return istable(t) and t or nil
end

N.Receive("limule.config.values_big", function(json)
    local t = fromJSON(json)
    if t and isstring(t.id) then applyValues(t.id, tonumber(t.rev) or 0, t.full == true, t.data) end
end)

local pendingOpen, pendingSave = {}, {}

--[[ onDenied : le serveur a refusé (pas la permission, config inconnue, ou trop grosse même pour le stream).
     onWait(size) : la config arrive par le stream (size octets de JSON), cb suivra. ]]--
function C.Open(id, cb, onDenied, onWait)
    pendingOpen[id] = { cb = cb, onDenied = onDenied, onWait = onWait }
    N.SendToServer("limule.config.open", { id = id })
end

local function opened(id, rev, values, secrets, hashes)
    local p = pendingOpen[id]
    pendingOpen[id] = nil
    if not p then return end
    if istable(values) then
        if p.cb then Limule.Try("config open " .. id, p.cb, values, istable(secrets) and secrets or {}, rev, istable(hashes) and hashes or {}) end
    elseif p.onDenied then
        Limule.Try("config denied " .. id, p.onDenied)
    end
end

N.Receive("limule.config.full", function()
    local id = net.ReadString()
    local rev = net.ReadUInt(32)
    local status = net.ReadUInt(2)
    if status == C.OPEN_OK then
        return opened(id, rev, C._readBlob(), C._readBlob(), C._readBlob())
    end
    local p = pendingOpen[id]
    if status == C.OPEN_STREAM then
        local size = net.ReadUInt(32)
        if p and p.onWait then Limule.Try("config wait " .. id, p.onWait, size) end
        return
    end
    local size = status == C.OPEN_TOO_BIG and net.ReadUInt(32) or nil
    pendingOpen[id] = nil
    if p and p.onDenied then Limule.Try("config denied " .. id, p.onDenied, size and "too_big" or nil, size) end
end)

N.Receive("limule.config.full_big", function(json)
    local t = fromJSON(json)
    if t and isstring(t.id) then opened(t.id, tonumber(t.rev) or 0, t.values, t.secrets, t.hashes) end
end)

--[[ Renvoie "net" (un message), "stream" (gros envoi : la réponse peut prendre plusieurs secondes) ou false
     (trop gros : cb a déjà reçu le refus). ]]--
function C.Save(id, changes, base, force, cb)
    local raws = { C._pack(changes), C._pack(base), C._pack(force) }
    if C._packSize(raws) <= C.MAX_BLOB then
        pendingSave[id] = cb
        N.SendToServer("limule.config.save", function()
            net.WriteString(id)
            for _, raw in ipairs(raws) do C._writeRaw(raw) end
        end)
        return "net"
    end

    local json = util.TableToJSON({ id = id, changes = changes or {}, base = base or {}, force = force or {} }) or ""
    if #json > C.MAX_STREAM then
        -- Rien ne part : la raison tout de suite, au lieu d'attendre une réponse qui ne viendra pas.
        pendingSave[id] = nil
        local msg = Limule.L("limule.config.save_too_big", { kb = C._kb(#json), max = C._kb(C.MAX_STREAM) })
        if cb then Limule.Try("config save " .. id, cb, false, { errors = { _ = msg }, conflicts = {}, changed = {} }) end
        return false
    end
    pendingSave[id] = cb
    N.SendToServer("limule.config.save_big", json, function(ok)
        if ok or pendingSave[id] ~= cb then return end
        -- Transfert abandonné (réseau, refus du serveur) : on le dit plutôt que d'attendre.
        pendingSave[id] = nil
        if cb then Limule.Try("config save " .. id, cb, false, { errors = { _ = Limule.L("limule.config.stream_failed") }, conflicts = {}, changed = {} }) end
    end)
    return "stream"
end

local function saved(id, ok, rev, res)
    res = istable(res) and res or {}
    res.rev = rev
    local cb = pendingSave[id]
    pendingSave[id] = nil
    if cb then Limule.Try("config save " .. id, cb, ok, res) end
end

N.Receive("limule.config.result", function()
    local id = net.ReadString()
    local ok = net.ReadBool()
    local rev = net.ReadUInt(32)
    saved(id, ok, rev, C._readBlob())
end)

N.Receive("limule.config.result_big", function(json)
    local t = fromJSON(json)
    if t and isstring(t.id) then saved(t.id, t.ok == true, tonumber(t.rev) or 0, t.res) end
end)

N.Receive("limule.config.changed", function(data)
    Limule.Hooks.Run("Limule.ConfigChanged", data.id, data.rev, data.by)
end)

