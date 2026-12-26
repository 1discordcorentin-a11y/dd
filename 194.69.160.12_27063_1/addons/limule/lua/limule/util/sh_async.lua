-- oink.industries
-- lua source: addons/limule/lua/limule/util/sh_async.lua
--[[ Outils asynchrones. Convention de la lib : les callbacks reçoivent (ok, ...).
     Les fonctions utilisateur tournent via Limule.Try : une erreur a sa trace, sans tout casser.
     Coroutines (Run, Await, Sleep, Job, Yield, Task) : util/sh_task.lua. ]]--

Limule.Async = Limule.Async or {}
local A = Limule.Async
A._uid = A._uid or 0

local function uid(kind)
    A._uid = A._uid + 1
    return "Limule." .. kind .. "." .. A._uid
end

local function pack(...)
    return { n = select("#", ...), ... }
end

-- Lance fn au prochain tick.
function A.Next(fn, ...)
    local args = pack(...)
    timer.Simple(0, Limule.Perf.Wrap("async", "Next", function() Limule.Try("Async.Next", fn, unpack(args, 1, args.n)) end, fn))
end

--[[ Debounce : fn tourne `delay` secondes après le DERNIER appel, avec ses arguments.
     Renvoie la fonction et de quoi annuler. ]]--
function A.Debounce(delay, fn)
    local id = uid("Debounce")
    local function call(...)
        local args = pack(...)
        timer.Create(id, delay, 1, Limule.Perf.Wrap("async", "Debounce", function() Limule.Try("Debounce", fn, unpack(args, 1, args.n)) end, fn))
    end
    local function cancel() timer.Remove(id) end
    return call, cancel
end

--[[ Throttle : au plus un appel toutes les `interval` secondes, le premier part tout de suite.
     trailing = true : le dernier appel ignoré part à la fin de l'intervalle. ]]--
function A.Throttle(interval, fn, trailing)
    local id = uid("Throttle")
    local nextRun, pending = 0, nil

    local function fire(args)
        nextRun = SysTime() + interval
        Limule.Try("Throttle", fn, unpack(args, 1, args.n))
    end

    return function(...)
        local now = SysTime()
        if now >= nextRun then
            timer.Remove(id)
            pending = nil
            return fire(pack(...))
        end
        if not trailing then return end

        pending = pack(...)
        if not timer.Exists(id) then
            timer.Create(id, nextRun - now, 1, Limule.Perf.Wrap("async", "Throttle", function()
                local args = pending
                pending = nil
                if args then fire(args) end
            end, fn))
        end
    end
end

--[[ Une seule exécution à la fois par clé : les appels arrivés pendant ce temps
     reçoivent le même résultat. work(done) doit appeler done(ok, ...) une fois.
       local fetch = Limule.Async.SingleFlight()
       fetch("guild", function(done) ... done(true, data) end, function(ok, data) end) ]]--
function A.SingleFlight()
    local inflight = {}

    return function(key, work, cb)
        local waiters = inflight[key]
        if waiters then
            waiters[#waiters + 1] = cb
            return
        end

        waiters = { cb }
        inflight[key] = waiters

        local finished = false
        local function done(...)
            if finished then return end
            finished = true
            inflight[key] = nil
            for _, w in ipairs(waiters) do
                if w then Limule.Try("SingleFlight callback", w, ...) end
            end
        end

        local ok, err = Limule.Try("SingleFlight " .. tostring(key), work, done)
        if not ok then done(false, Limule.Errors.From(err)) end
    end
end

--[[ Réessaie avec un délai qui grandit. work(attempt, done) ; done(ok, ...) ; cb(ok, ...) à la fin.
     opts = { attempts = 3, delay = 1, factor = 2, max = 30, jitter = 0.2 }
     Une Limule.Error non retryable arrête tout de suite ; opts.retryIf(...) décide à la place si fournie. ]]--
function A.Retry(opts, work, cb)
    opts = opts or {}
    local attempts = opts.attempts or 3
    local delay, factor = opts.delay or 1, opts.factor or 2
    local maxWait, jitter = opts.max or 30, opts.jitter or 0.2
    local attempt = 0

    local function finish(...)
        if cb then Limule.Try("Retry callback", cb, ...) end
    end

    local function worthRetrying(err, ...)
        if opts.retryIf then return opts.retryIf(err, ...) end
        if Limule.IsError(err) then return err.retryable end
        return true
    end

    local run
    local function result(ok, ...)
        if ok or attempt >= attempts or not worthRetrying(...) then
            return finish(ok, ...)
        end
        local wait = math.min(maxWait, delay * factor ^ (attempt - 1))
        wait = math.max(0, wait * (1 + jitter * (math.random() * 2 - 1)))
        timer.Simple(wait, run)
    end

    function run()
        attempt = attempt + 1
        local called = false
        local ok, err = Limule.Try("Retry", work, attempt, function(...)
            if called then return end
            called = true
            result(...)
        end)
        if not ok and not called then
            called = true
            result(false, Limule.Errors.From(err)) -- un bug ne se corrige pas en réessayant
        end
    end

    run()
end

