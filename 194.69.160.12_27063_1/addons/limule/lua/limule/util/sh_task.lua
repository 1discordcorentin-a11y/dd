-- oink.industries
-- lua source: addons/limule/lua/limule/util/sh_task.lua
--[[ Coroutines : attendre un résultat sans callbacks imbriqués, et étaler un gros travail sur plusieurs frames.

     Tâche (Limule.Async.Task) : un résultat à venir, toujours (ok, ...) comme les callbacks de la lib.
       task:Then(function(ok, ...) end)    -- tout de suite si le résultat est déjà là
       local ok, a, b = task:Await()       -- seulement dans Limule.Async.Run ou Job
       task:Cancel()                       -- ok = false, erreur limule.async.cancelled
       task:IsDone()

     Run : lance fn dans une coroutine, où on peut attendre. Renvoie une tâche (ok, ce que fn renvoie).
       Limule.Async.Run(function()
           local ok, rows = A.DB.Query("SELECT ...", {}):Await()
           local ok2, inv = Limule.Net.Call("monaddon.inventaire", { page = 1 }):Await()
           Limule.Async.Sleep(2)
       end)
       Limule.Async.Await(function(done) http.Fetch(url, function(b) done(true, b) end) end)  -- n'importe quel callback

     Job : comme Run, mais sous budget de temps. Limule.Async.Yield() rend la main si le morceau de frame
     du travail est épuisé ; la suite repart à la frame suivante. Plusieurs travaux se partagent la frame.
       local job = Limule.Async.Job("monaddon.scan", function()
           for _, ent in ipairs(ents.GetAll()) do
               ...
               Limule.Async.Yield()
           end
           return n
       end, { budget = 1 })                -- ms par frame pour ce travail (1 par défaut)
       job:Then(function(ok, n) end)
     Une erreur dans fn est affichée (avec sa trace) et donne ok = false, erreur limule.internal. ]]--

Limule.Async = Limule.Async or {}
local A = Limule.Async
local E = Limule.Errors
local log = Limule.Log("async")

local SysTime = SysTime
local coroutine = coroutine

local function pack(...)
    return { n = select("#", ...), ... }
end

-- === Tâche ======================================================================

local Task = A.TaskMeta or {}
A.TaskMeta = Task
Task.__index = Task

function A.Task()
    return setmetatable({ cbs = {} }, Task)
end

function A.IsTask(v)
    return getmetatable(v) == Task
end

function Task:_settle(res)
    if self.result then return false end
    self.result = res
    local cbs = self.cbs
    self.cbs = nil
    for _, cb in ipairs(cbs) do Limule.Try("Async task callback", cb, unpack(res, 1, res.n)) end
    return true
end

-- Résultat réussi : les callbacks reçoivent (true, ...).
function Task:Resolve(...)
    return self:_settle(pack(true, ...))
end

-- Échec : les callbacks reçoivent (false, Limule.Error).
function Task:Reject(err)
    return self:_settle(pack(false, E.From(err)))
end

-- Termine avec un résultat déjà au format (ok, ...).
function Task:Settle(ok, ...)
    if ok then return self:Resolve(...) end
    return self:Reject(...)
end

function Task:Then(cb)
    if self.result then
        Limule.Try("Async task callback", cb, unpack(self.result, 1, self.result.n))
    else
        self.cbs[#self.cbs + 1] = cb
    end
    return self
end

function Task:IsDone()
    return self.result ~= nil
end

-- (ok, ...) si la tâche est finie, rien sinon.
function Task:Result()
    if self.result then return unpack(self.result, 1, self.result.n) end
end

function Task:Await()
    return A.Await(self)
end

function Task:Cancel()
    if self.result then return false end
    if self.onCancel then Limule.Try("Async task cancel", self.onCancel) end
    return self:Reject(Limule.Error("limule.async.cancelled"))
end

-- === Coroutines =================================================================

--[[ [coroutine] = fil ; un fil = { co, task, label, job, budget, waiting, resume, sliceStart, dead }
     Faible des deux côtés : la valeur (le fil) pointe vers sa clé (f.co), et LuaJIT ne libère pas une entrée
     à clé faible dont la valeur tient la clé. Un fil en attente reste vivant tant que quelqu'un peut le
     reprendre (le done de son Await) ; un fil fini est retiré tout de suite.
     État gardé dans Limule.Async : un rechargement du fichier (limule_dev) ne perd ni les fils ni les travaux. ]]--
A._fibers = A._fibers or setmetatable({}, { __mode = "kv" })
A._jobs = A._jobs or {}  -- travaux en cours, dans l'ordre d'arrivée
A._turn = A._turn or 1   -- premier travail servi à la prochaine frame (tour de rôle)
local fibers = A._fibers

local function finish(f, res)
    f.dead = true
    fibers[f.co] = nil
    if res[1] then
        f.task:_settle(res)
    else
        f.task:Reject(res[2])
    end
end

-- Fait avancer un fil jusqu'à sa prochaine pause (Await, Yield) ou sa fin.
local function step(f, ...)
    if f.dead then return end
    f.sliceStart = SysTime()
    local ok, err = coroutine.resume(f.co, ...)
    if not ok then
        -- Ne devrait pas arriver : le corps tourne dans Limule.Try.
        ErrorNoHalt("[LimuleLib] " .. f.label .. " failed:\n" .. tostring(err) .. "\n")
        if not f.dead then finish(f, pack(false, err)) end
    end
    if coroutine.status(f.co) == "dead" then
        f.dead = true
        fibers[f.co] = nil
    end
end

local function newFiber(label, fn, args, job, budget)
    local f = { label = label, task = A.Task(), job = job, budget = budget }
    f.co = coroutine.create(function()
        -- (true, ce que fn renvoie) ou (false, erreur) : déjà au format d'une tâche.
        finish(f, pack(Limule.Try(label, fn, unpack(args, 1, args.n))))
    end)
    fibers[f.co] = f
    f.task.onCancel = function()
        f.dead = true
        f.waiting = false
        fibers[f.co] = nil
    end
    return f
end

function A.Run(fn, ...)
    if not isfunction(fn) then error("Limule.Async.Run: function expected", 2) end
    local f = newFiber("Async.Run", fn, pack(...), false)
    step(f)
    return f.task
end

-- Comme Run, avec un nom pour les erreurs affichées (« rpc monaddon.x failed »).
function A.RunNamed(label, fn, ...)
    if not isfunction(fn) then error("Limule.Async.RunNamed: function expected", 2) end
    local f = newFiber(tostring(label), fn, pack(...), false)
    step(f)
    return f.task
end

-- Coroutine de la lib en cours (nil hors Run / Job).
function A.Current()
    local co = coroutine.running()
    return co and fibers[co] or nil
end

function A.InFiber()
    return A.Current() ~= nil
end

--[[ Attend une tâche, ou une fonction work(done) qui appellera done(ok, ...) une fois.
     Renvoie ce que done a reçu. Hors coroutine de la lib : erreur (il faudrait figer le jeu). ]]--
function A.Await(x)
    local f = A.Current()
    if not f then error("Limule.Async.Await: only inside Limule.Async.Run or Limule.Async.Job", 2) end

    local work = x
    if A.IsTask(x) then
        work = function(done) x:Then(done) end
    elseif not isfunction(x) then
        error("Limule.Async.Await: task or function(done) expected", 2)
    end

    local yielded, settled, early = false, false, nil
    local function done(...)
        if settled then return end
        settled = true
        if not yielded then
            early = pack(...)
            return
        end
        if f.dead then return end
        f.waiting = false
        if f.job then
            f.resume = pack(...)   -- le planificateur reprend le travail à la prochaine frame
        else
            step(f, ...)
        end
    end

    local ok, err = Limule.Try("Async.Await", work, done)
    if not ok and not settled then
        settled = true
        return false, E.From(err)
    end
    if early then return unpack(early, 1, early.n) end

    yielded = true
    f.waiting = true
    -- Un fil annulé n'est plus jamais repris : il reste suspendu ici, puis le ramasse-miettes l'emporte.
    return coroutine.yield()
end

-- Attend `seconds` secondes (dans Run ou Job).
function A.Sleep(seconds)
    return A.Await(function(done) timer.Simple(seconds or 0, function() done(true) end) end)
end

-- === Travaux sous budget ========================================================

A.JobBudget = A.JobBudget or 1                        -- ms par frame et par travail, par défaut
A.FrameBudget = A.FrameBudget or (SERVER and 4 or 2)   -- ms par frame pour tous les travaux ensemble

-- Dans un travail : rend la main si son budget de frame est épuisé. Renvoie true s'il a cédé.
-- Ailleurs (Run, code normal) : ne fait rien.
function A.Yield()
    local f = A.Current()
    if not f or not f.job then return false end
    if SysTime() - f.sliceStart < f.budget then return false end
    coroutine.yield()
    return true
end

function A.Job(name, fn, opts)
    if not isstring(name) then error("Limule.Async.Job: name expected", 2) end
    if not isfunction(fn) then error("Limule.Async.Job: function expected", 2) end
    opts = opts or {}
    local budget = (tonumber(opts.budget) or A.JobBudget) / 1000
    local f = newFiber("job " .. name, fn, pack(unpack(opts.args or {})), true, math.max(budget, 0))
    f.name = name
    f.owner = Limule.Perf.OwnerOf(fn) or string.match(name, "^([^%.]+)")
    A._jobs[#A._jobs + 1] = f
    -- Premier morceau tout de suite : un petit travail finit sans attendre une frame.
    if Limule.Perf.On then Limule.Perf.Run(Limule.Perf.Entry("job", name, f.owner), step, f) else step(f) end
    return f.task
end

-- Travaux en cours : { { name, waiting }, ... }
function A.Jobs()
    local out = {}
    for _, f in ipairs(A._jobs) do
        if not f.dead then out[#out + 1] = { name = f.name, waiting = f.waiting == true } end
    end
    return out
end

-- Fils de la lib encore en vie (Run et Job en attente ou en cours) : tests, débogage.
function A.FiberCount()
    local n = 0
    for _ in pairs(fibers) do n = n + 1 end
    return n
end

local function runJobs()
    local jobs = A._jobs
    if #jobs == 0 then return end
    local turn = A._turn
    local t0 = SysTime()
    local cap = A.FrameBudget / 1000
    local count = #jobs
    if turn > count then turn = 1 end
    local i, served = turn, 0
    repeat
        local f = jobs[i]
        if not f.dead and not f.waiting then
            local res = f.resume
            f.resume = nil
            local e = Limule.Perf.On and Limule.Perf.Entry("job", f.name, f.owner)
            if res then
                if e then Limule.Perf.Run(e, step, f, unpack(res, 1, res.n)) else step(f, unpack(res, 1, res.n)) end
            elseif e then
                Limule.Perf.Run(e, step, f)
            else
                step(f)
            end
            served = served + 1
        end
        i = i % count + 1
    until i == turn or SysTime() - t0 >= cap
    A._turn = i

    -- Ménage : les travaux finis sortent de la liste.
    local alive = {}
    for _, f in ipairs(jobs) do
        if not f.dead then alive[#alive + 1] = f end
    end
    if #alive ~= #jobs then
        A._jobs = alive
        A._turn = 1
    end
    if served == 0 then return end
    if Limule.IsDebug("async") then log.debug("jobs: %d served in %.2f ms", served, (SysTime() - t0) * 1000) end
end

hook.Add("Think", "Limule.Async.Jobs", runJobs)

