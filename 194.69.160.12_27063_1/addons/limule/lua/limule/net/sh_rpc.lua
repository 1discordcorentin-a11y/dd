-- oink.industries
-- lua source: addons/limule/lua/limule/net/sh_rpc.lua
--[[ Demande / réponse entre client et serveur (RPC), sur Limule.Net.
     Le contrat se déclare des deux côtés (shared/) ; le code qui répond, dans server/ seulement :
     un fichier shared est téléchargé par chaque joueur, il ne doit pas contenir la logique du serveur.
       -- shared/
       Limule.Net.RPC("monaddon.inventaire", {
           request  = { page = "u8" },                         -- schéma de la demande (facultatif)
           response = { items = { "list", "str(32)", 200 } },  -- schéma de la réponse (facultatif)
           perm = "monaddon.voir",       -- vérifiée côté serveur ; sans elle : réponse « refusé »
           rate = 5,                     -- demandes par seconde et par joueur (10 par défaut) ; au-delà : « occupé »
           concurrent = 4,               -- demandes en cours à la fois par joueur (4 par défaut) ; au-delà : « occupé »
           maxBytes = 256,               -- taille max d'une demande, vérifiée avant de la lire (4096 par défaut)
           timeout = 10,                 -- secondes avant d'abandonner côté client
       })
       -- server/ : tourne dans Limule.Async.Run, peut donc attendre (Await)
       Limule.Net.Serve("monaddon.inventaire", function(data, ply)
           local ok, rows = A.DB.Query("SELECT ...", { ply:SteamID64() }):Await()
           if not ok then return nil, rows end                    -- échec : nil, erreur
           return { items = ... }                                 -- réponse
       end)
     Client :
       Limule.Net.Call("monaddon.inventaire", { page = 1 }):Then(function(ok, res) end)
       Limule.Async.Run(function()
           local ok, res = Limule.Net.Call("monaddon.inventaire", { page = 1 }):Await()
       end)
     En échec, res est une Limule.Error : limule.rpc.busy (trop de demandes : rate ou concurrent, réponse immédiate),
     limule.rpc.timeout (pas de réponse à temps), limule.rpc.denied (perm), limule.rpc.failed (erreur Lua dans le
     handler ou aucun Serve, détails en console serveur), limule.rpc.bad_response (réponse hors schéma),
     limule.rpc.too_big (réponse de plus de 64 Ko, la limite de GMod), ou l'erreur renvoyée (code + message traduit
     dans la langue du joueur ; jamais la trace). Sens client -> serveur seulement.
     Un client qui insiste bien au-delà de rate (3 fois plus) est jeté en silence et compte dans l'anti-abus. ]]--

local N = Limule.Net
local As = Limule.Async
N.RPCs = N.RPCs or {}

local ERR_CODE, ERR_TEXT = 96, 255
local DEFAULT_TIMEOUT, DEFAULT_RATE, DEFAULT_CONCURRENT = 10, 10, 4
local HARD_RATE = 3   -- au-delà de rate x 3 par seconde : plus de réponse, Limule.Net jette et compte l'abus

-- Échecs : un seul message pour tous les RPC (l'id de la demande suffit au client).
N.Message("limule.rpc_fail", { dir = "toClient", schema = { id = "u32", code = "str(96)", text = "str(255)" } })

-- Client : [id] = { task, name, timer }. Gardé dans Limule.Net : un rechargement (limule_dev) ne perd rien.
N._rpcPending = N._rpcPending or {}
local pending = N._rpcPending

local function clip(s, max)
    s = tostring(s or "")
    if #s > max then s = string.sub(s, 1, max) end
    return s
end

function N.RPC(name, def)
    def = def or {}
    if def.handle ~= nil then
        error("Limule.Net.RPC(" .. tostring(name) .. "): no handle here, use Limule.Net.Serve in a server file", 2)
    end

    local reqSchema = { id = "u32" }
    if def.request then reqSchema.data = def.request end
    local resSchema = { id = "u32" }
    if def.response then resSchema.data = def.response end

    local r = N.RPCs[name] or {}
    r.name, r.perm = name, def.perm
    r.timeout = tonumber(def.timeout) or DEFAULT_TIMEOUT
    r.rate = def.rate == nil and DEFAULT_RATE or def.rate
    r.concurrent = tonumber(def.concurrent) or DEFAULT_CONCURRENT
    r.inflight = r.inflight or setmetatable({}, { __mode = "k" })  -- [joueur] = demandes en cours
    r.recent = r.recent or setmetatable({}, { __mode = "k" })      -- [joueur] = { count, reset }
    N.RPCs[name] = r

    --[[ Demande : perm et débit normal vérifiés ici, pour répondre (« refusé », « occupé ») au lieu de laisser
         le client attendre le délai. Limule.Net ne garde que la limite dure (rate x 3), qui jette et compte l'abus. ]]--
    N.Message(name, {
        dir = "toServer", schema = reqSchema, rate = r.rate and r.rate * HARD_RATE or false, maxBytes = def.maxBytes or 4096,
        alive = def.alive, public = true,
        receive = SERVER and function(msg, ply) r.serve(msg, ply) end or nil,
    })
    N.Message(name .. "-reply", {
        dir = "toClient", schema = resSchema,
        receive = CLIENT and function(msg)
            local p = pending[msg.id]
            if not p or p.name ~= name then return end
            pending[msg.id] = nil
            timer.Remove(p.timer)
            p.task:Resolve(msg.data)
        end or nil,
    })

    if SERVER then
        local function fail(ply, id, err)
            if not IsValid(ply) then return end
            err = Limule.Errors.From(err)
            N.Send("limule.rpc_fail", ply, { id = id, code = clip(err.code, ERR_CODE), text = clip(err:Message(ply), ERR_TEXT) })
        end

        local function overRate(ply)
            if not r.rate then return false end
            local now = SysTime()
            local w = r.recent[ply]
            if not w then
                w = { count = 0, reset = 0 }
                r.recent[ply] = w
            end
            if now >= w.reset then w.count, w.reset = 0, now + 1 end
            w.count = w.count + 1
            return w.count > r.rate
        end

        function r.serve(msg, ply)
            local id = msg.id
            if r.perm and not Limule.Perm.Has(ply, r.perm) then
                return fail(ply, id, Limule.Error("limule.rpc.denied", { name = name }))
            end
            if overRate(ply) or (r.inflight[ply] or 0) >= r.concurrent then
                return fail(ply, id, Limule.Error("limule.rpc.busy", { name = name }, { retryable = true }))
            end
            if not r.handle then
                return fail(ply, id, Limule.Error("limule.rpc.failed", { name = name }))
            end
            -- Une place prise jusqu'à la réponse ; rendue au plus tard après le délai du client (+5 s), même si
            -- le handler n'en finit jamais (bug d'addon) : il ne bloque pas le joueur pour toujours.
            r.inflight[ply] = (r.inflight[ply] or 0) + 1
            local released = false
            local function release()
                if released then return end
                released = true
                r.inflight[ply] = math.max((r.inflight[ply] or 1) - 1, 0)
            end
            timer.Simple(r.timeout + 5, release)
            As.RunNamed("rpc " .. name, r.handle, msg.data, ply):Then(function(ok, res, err)
                release()
                if not IsValid(ply) then return end
                if not ok then return fail(ply, id, Limule.Error("limule.rpc.failed", { name = name })) end
                if res == nil and err ~= nil then return fail(ply, id, err) end
                local sent, why = N.Send(name .. "-reply", ply, { id = id, data = res })
                if not sent then
                    fail(ply, id, Limule.Error(why == "too_big" and "limule.rpc.too_big" or "limule.rpc.bad_response", { name = name }))
                end
            end)
        end
    end
    return r
end

if SERVER then
    -- Le code qui répond à un RPC déclaré par Limule.Net.RPC. fn(data, ply) -> réponse, ou nil, erreur.
    function N.Serve(name, fn)
        local r = N.RPCs[name]
        if not r then error("Limule.Net.Serve: unknown RPC " .. tostring(name) .. " (declare it with Limule.Net.RPC first)", 2) end
        if not isfunction(fn) then error("Limule.Net.Serve(" .. tostring(name) .. "): function expected", 2) end
        r.handle = fn
    end

    -- Mêmes arguments que la vraie (côté client), pour la doc et les erreurs.
    function N.Call(name, data)
        error("Limule.Net.Call: client only (the server answers with Limule.Net.Serve): " .. tostring(name), 2)
    end
    return
end

function N.Serve()
    error("Limule.Net.Serve: server only (put it in a server/ file)", 2)
end

N.Receive("limule.rpc_fail", function(msg)
    local p = pending[msg.id]
    if not p then return end
    pending[msg.id] = nil
    timer.Remove(p.timer)
    -- Texte déjà traduit par le serveur, dans la langue du joueur.
    p.task:Reject(Limule.Error(msg.code, { name = p.name }, { translated = msg.text }))
end)

N._rpcSeq = N._rpcSeq or 0

-- Envoie la demande ; renvoie une tâche (ok, réponse) ou (false, Limule.Error).
function N.Call(name, data)
    local task = As.Task()
    local r = N.RPCs[name]
    if not r then
        ErrorNoHalt(debug.traceback("[LimuleLib] net: unknown RPC " .. tostring(name), 2) .. "\n")
        task:Reject(Limule.Error("limule.rpc.unknown", { name = tostring(name) }))
        return task
    end

    N._rpcSeq = N._rpcSeq % 4294967295 + 1
    local id = N._rpcSeq
    if not N.SendToServer(name, { id = id, data = data }) then
        task:Reject(Limule.Error("limule.rpc.bad_request", { name = name }))
        return task
    end

    local tid = "Limule.RPC." .. id
    pending[id] = { task = task, name = name, timer = tid }
    timer.Create(tid, r.timeout, 1, function()
        if not pending[id] then return end
        pending[id] = nil
        task:Reject(Limule.Error("limule.rpc.timeout", { name = name }, { retryable = true }))
    end)
    task.onCancel = function()
        pending[id] = nil
        timer.Remove(tid)
    end
    return task
end

-- Demandes en attente de réponse (tests, débogage).
function N.PendingCalls()
    local n = 0
    for _ in pairs(pending) do n = n + 1 end
    return n
end

