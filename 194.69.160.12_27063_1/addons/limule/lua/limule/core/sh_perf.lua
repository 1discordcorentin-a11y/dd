-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_perf.lua
--[[ Mesure du temps passé dans la lib et ses addons (commande limule perf). Rien n'est mesuré hors mesure :
     chaque point de passage ne fait alors qu'un test de Limule.Perf.On.
       limule perf [secondes]   -- mesure (60 s par défaut, 600 au plus), puis affiche le rapport en console
       limule perf stop         -- arrête tout de suite et affiche le rapport
     Mesuré : hooks (lib et addons, reconnus à leur fichier), messages Limule.Net reçus et envoyés, requêtes SQLite
     et réponses MySQL, réponses HTTP, minuteries de la lib et de Limule.Async, et ce qu'un addon emballe lui-même :
       timer.Create("MonAddon.Poll", 30, 0, Limule.Perf.Wrap("timer", "MonAddon.Poll", function() ... end))
     Le temps d'un appel ne compte pas celui des appels mesurés qu'il contient (pas de double compte) ; le pire appel
     aussi est en temps propre : il désigne le vrai coupable, pas le hook qui l'a lancé.
     Aussi : les travaux Limule.Async.Job, et les octets de chaque message Limule.Net (reçus, et envoyés en comptant
     chaque copie), dans la section « network » du rapport. ]]--

Limule.Perf = Limule.Perf or {}
local P = Limule.Perf
P.On = P.On or false
P.Entries = P.Entries or {}   -- [clé] = { kind, name, owner, calls, total, max, bytes }

local SysTime = SysTime
local child = 0                 -- temps des appels mesurés imbriqués dans l'appel en cours
local tickId, tickAcc, worstTick = -1, 0, 0

-- === Propriétaire d'une fonction ================================================

local owners = setmetatable({}, { __mode = "k" })
local aliases = setmetatable({}, { __mode = "k" })

-- wrapper compte au nom du fichier de fn (emballages de la lib : Limule.Scope...).
function P.Alias(wrapper, fn)
    aliases[wrapper] = fn
end

-- L'addon dont le fichier contient fn (son dossier lua/<root>/), "limule" pour la lib, sinon nil.
function P.OwnerOf(fn)
    if not isfunction(fn) then return nil end
    if aliases[fn] then return P.OwnerOf(aliases[fn]) end
    local known = owners[fn]
    if known ~= nil then return known or nil end
    local src = string.lower(debug.getinfo(fn, "S").short_src or "")
    local found = false
    local function under(root)
        return string.find(src, "^" .. root .. "/") or string.find(src, "[/\"]" .. root .. "/")
    end
    for id, a in pairs(Limule.Addons or {}) do
        if under(string.lower(a.root or id)) then found = id break end
    end
    if not found and under("limule") then found = "limule" end
    owners[fn] = found
    return found or nil
end

-- === Mesure =====================================================================

function P.Entry(kind, name, owner)
    owner = owner or "?"
    local key = kind .. "\0" .. name .. "\0" .. owner
    local e = P.Entries[key]
    if not e then
        e = { kind = kind, name = name, owner = owner, calls = 0, total = 0, max = 0, bytes = 0 }
        P.Entries[key] = e
    end
    return e
end

-- Octets d'un message réseau (reçu, ou envoyé : une copie par destinataire), seulement pendant une mesure.
function P.AddBytes(e, n)
    if P.On then e.bytes = (e.bytes or 0) + n end
end

local function record(e, dt, saved)
    local own = dt - child
    child = saved + dt
    e.calls = e.calls + 1
    e.total = e.total + own
    if own > e.max then e.max = own end
    local t = engine.TickCount()
    if t ~= tickId then
        if tickAcc > worstTick then worstTick = tickAcc end
        tickId, tickAcc = t, 0
    end
    tickAcc = tickAcc + own
end

local function finish(e, t0, saved, ...)
    record(e, SysTime() - t0, saved)
    return ...
end

-- Appelle fn(...) en comptant son temps dans e (Limule.Perf.Entry), seulement pendant une mesure.
function P.Run(e, fn, ...)
    if not P.On then return fn(...) end
    local saved = child
    child = 0
    local t0 = SysTime()
    return finish(e, t0, saved, fn(...))
end

--[[ fn emballée : mesurée sous kind / name, au nom de owner : un id d'addon, ou une fonction dont le fichier dit
     l'addon (par défaut fn elle-même). Le propriétaire n'est cherché qu'à la première mesure. ]]--
function P.Wrap(kind, name, fn, owner)
    local e
    return function(...)
        if not P.On then return fn(...) end
        if not e then
            local who = owner or fn
            e = P.Entry(kind, name, isfunction(who) and P.OwnerOf(who) or who)
        end
        return P.Run(e, fn, ...)
    end
end

-- === Hooks ======================================================================

local wrapped = {}
local skipped = 0

--[[ Priorité d'un hook, pour le remettre à sa place : renvoie (ok, priorité).
     GMod : pas de priorités, ok. ULib (ULX) : lue dans hook.GetULibTable. Srlion : il ne dit pas la priorité ;
     sa table façon ULib (présente avec ULX) range un hook normal dans [0] : on n'emballe que ceux-là, les autres
     (PRE_HOOK, POST_HOOK...) ne sont pas mesurés plutôt que déplacés. ]]--
local function priorityOf(kind, event, id)
    if kind == "gmod" then return true, nil end
    local ut = isfunction(hook.GetULibTable) and hook.GetULibTable() or nil
    local buckets = ut and ut[event]
    if not istable(buckets) then return false end
    if kind == "srlion" then
        return istable(buckets[0]) and buckets[0][id] ~= nil, nil
    end
    for prio, list in pairs(buckets) do
        if istable(list) and list[id] ~= nil then return true, prio end
    end
    return false
end

-- Les hooks de la lib et des addons sont emballés le temps de la mesure (ceux ajoutés pendant ne le sont pas).
local function wrapHooks()
    local kind = Limule.HookLib()
    local list = {}
    skipped = 0
    for event, hooks in pairs(hook.GetTable()) do
        for id, fn in pairs(hooks) do
            local owner = P.OwnerOf(fn)
            if owner then
                local ok, prio = priorityOf(kind, event, id)
                if ok then
                    list[#list + 1] = { event, id, fn, owner, prio }
                else
                    skipped = skipped + 1
                end
            end
        end
    end
    for _, h in ipairs(list) do
        local event, id, fn, owner, prio = h[1], h[2], h[3], h[4], h[5]
        local e = P.Entry("hook", event .. " " .. (isstring(id) and id or tostring(id)), owner)
        local w = function(...) return P.Run(e, fn, ...) end
        hook.Add(event, id, w, prio)
        wrapped[#wrapped + 1] = { event, id, fn, w, prio }
    end
    return #list
end

local function unwrapHooks()
    local all = hook.GetTable()
    for _, h in ipairs(wrapped) do
        local event, id, fn, w, prio = h[1], h[2], h[3], h[4], h[5]
        if all[event] and all[event][id] == w and (isstring(id) or IsValid(id)) then hook.Add(event, id, fn, prio) end
    end
    wrapped = {}
end

-- === Début, fin, rapport ========================================================

local started, hookCount = 0, 0

function P.Start()
    if P.On then return false end
    for _, e in pairs(P.Entries) do e.calls, e.total, e.max, e.bytes = 0, 0, 0, 0 end
    child, tickId, tickAcc, worstTick = 0, -1, 0, 0
    hookCount = wrapHooks()
    started = SysTime()
    P.On = true
    return true
end

-- Arrête la mesure ; renvoie les lignes du rapport.
function P.Stop()
    if not P.On then return nil end
    P.On = false
    unwrapHooks()
    if tickAcc > worstTick then worstTick = tickAcc end

    local secs = math.max(SysTime() - started, 0.001)
    local tickLen = engine.TickInterval()
    local ticks = math.max(secs / tickLen, 1)
    local list, byOwner, total = {}, {}, 0
    for _, e in pairs(P.Entries) do
        if e.calls > 0 then
            list[#list + 1] = e
            total = total + e.total
            local o = byOwner[e.owner] or { owner = e.owner, total = 0, calls = 0, max = 0 }
            byOwner[e.owner] = o
            o.total, o.calls = o.total + e.total, o.calls + e.calls
            if not o.worst or e.max > o.max then o.max, o.worst = e.max, e end
        end
    end
    table.sort(list, function(a, b) return a.total > b.total end)
    local owners = {}
    for _, o in pairs(byOwner) do owners[#owners + 1] = o end
    table.sort(owners, function(a, b) return a.total > b.total end)

    local ms = function(s) return string.format("%.2f ms", s * 1000) end
    local out = {}
    out[#out + 1] = string.format("LimuleLib perf: %.0f s, %d hooks watched, tick %.1f ms (%d/s)", secs, hookCount,
        tickLen * 1000, math.Round(1 / tickLen))
    if skipped > 0 then
        out[#out + 1] = string.format("  %d hook(s) with a priority (%s) not measured, to keep their order", skipped, Limule.HookLib())
    end
    out[#out + 1] = string.format("  total %s = %.3f ms per tick on average (%.2f %% of the tick), worst tick %s",
        ms(total), total / ticks * 1000, total / ticks / tickLen * 100, ms(worstTick))
    out[#out + 1] = "  by addon:"
    for _, o in ipairs(owners) do
        out[#out + 1] = string.format("    %-16s %10s %8d calls   worst call %s (%s %s)", o.owner, ms(o.total), o.calls,
            ms(o.max), o.worst.kind, o.worst.name)
    end
    out[#out + 1] = "  heaviest (total, calls, average, worst call):"
    for i = 1, math.min(#list, 15) do
        local e = list[i]
        out[#out + 1] = string.format("    %10s %7d %9.1f us %10s  %-5s %-12s %s", ms(e.total), e.calls,
            e.total / e.calls * 1e6, ms(e.max), e.kind, e.owner, string.sub(e.name, 1, 60))
    end
    if #list == 0 then out[#out + 1] = "    (nothing ran)" end

    -- Réseau : octets par message, reçus (in) et envoyés (out, toutes les copies).
    local netList, bytesIn, bytesOut = {}, 0, 0
    for _, e in ipairs(list) do
        if (e.bytes or 0) > 0 then
            netList[#netList + 1] = e
            if e.kind == "send" then bytesOut = bytesOut + e.bytes else bytesIn = bytesIn + e.bytes end
        end
    end
    if #netList > 0 then
        table.sort(netList, function(a, b) return a.bytes > b.bytes end)
        local size = function(b)
            if b < 1024 then return string.format("%d B", b) end
            if b < 1048576 then return string.format("%.1f KB", b / 1024) end
            return string.format("%.2f MB", b / 1048576)
        end
        out[#out + 1] = string.format("  network: in %s (%s/s), out %s (%s/s) ; heaviest (bytes, messages, per message, per second):",
            size(bytesIn), size(bytesIn / secs), size(bytesOut), size(bytesOut / secs))
        for i = 1, math.min(#netList, 10) do
            local e = netList[i]
            out[#out + 1] = string.format("    %10s %7d %10s %10s/s  %-3s %-12s %s", size(e.bytes), e.calls, size(e.bytes / e.calls),
                size(e.bytes / secs), e.kind == "send" and "out" or "in", e.owner, string.sub(e.name, 1, 60))
        end
    end
    return out
end

if CLIENT then return end

-- === Commande ===================================================================

local requester -- joueur qui a lancé la mesure (nil = console)

-- Console du serveur, et celle de l'admin qui a lancé la mesure (sauf l'hôte d'un serveur local : c'est la même).
local function say(ply, line)
    print(line)
    if IsValid(ply) and not ply:IsListenServerHost() then ply:PrintMessage(HUD_PRINTCONSOLE, line .. "\n") end
end

local function report()
    timer.Remove("Limule.Perf.Stop")
    local lines = P.Stop()
    if not lines then return end
    for _, l in ipairs(lines) do say(requester, l) end
    requester = nil
end

-- limule perf [secondes|stop] (cmd/sh_console.lua, console du serveur ou admin limule.admin).
function P.Console(ply, arg)
    if arg == "stop" then
        if not P.On then return say(ply, "LimuleLib perf: no measurement running") end
        return report()
    end
    if P.On then return say(ply, "LimuleLib perf: already measuring (limule perf stop to end now)") end
    local secs = math.Clamp(math.floor(tonumber(arg) or 60), 5, 600)
    requester = IsValid(ply) and ply or nil
    P.Start()
    timer.Create("Limule.Perf.Stop", secs, 1, report)
    say(ply, string.format("LimuleLib perf: measuring for %d s (limule perf stop to end now)", secs))
end

