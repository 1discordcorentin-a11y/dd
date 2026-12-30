-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_env.lua
-- ───────────────────────────────────────────────────────────────
-- Environnement du code d'origine : les fichiers nanos (jutsus, Skill,
-- BaseSkill, passifs…) tournent dans une table à part (setfenv / load avec
-- env) où Vector, Rotator, Color, Wait, Timer, NW, Trace, CharacterSimple…
-- sont ceux du moteur d'origine, émulés ici. Les globales GMod (Vector,
-- Angle, Player…) ne sont jamais écrasées.
-- Le code d'origine est chargé tel quel : seules deux tournures de Lua 5.4
-- que LuaJIT (GMod) refuse sont réécrites au chargement, en mémoire :
--   a | b              -> a + b  (drapeaux de collision, bits distincts)
--   goto continue      -> goto ark_continue  (« continue » est un mot réservé de GMod)
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local CL = ARK_NTC.ClassLib
local R = ARK_NTC.Reseau

local unpack = unpack or table.unpack

-- Journal ----------------------------------------------------------------------------

function ARK_NTC.Trace(err) return debug.traceback(tostring(err), 2) end

function ARK_NTC.Log(msg)
    MsgN("[ark_nt] " .. tostring(msg))
end

local uniques = {}
function ARK_NTC.LogUnique(cle, msg)
    if uniques[cle] then return end
    uniques[cle] = true
    ARK_NTC.Log(msg)
end

local dernieres = {}
function ARK_NTC.Erreur(err)
    err = tostring(err)
    if ARK_NTC.OnErreur then ARK_NTC.OnErreur(err) end
    local t = CurTime()
    local cle = err:sub(1, 200)
    if dernieres[cle] and t - dernieres[cle] < 1 then return end
    dernieres[cle] = t
    ErrorNoHalt("[ark_nt] " .. err .. "\n")
end

-- Appel protégé qui rend les valeurs de retour (nil si erreur)
local function Protege(fn, ...)
    local args, n = {...}, select("#", ...)
    local res = {xpcall(function() return fn(unpack(args, 1, n)) end, ARK_NTC.Trace)}
    if not res[1] then
        ARK_NTC.Erreur(res[2])
        return
    end
    return unpack(res, 2, table.maxn(res))
end
ARK_NTC.Protege = Protege

-- Temps (ms comme le moteur d'origine) -------------------------------------------------

function ARK_NTC.Ms() return CurTime() * 1000 end

-- Timer (Timer.SetTimeout / SetInterval du moteur) -------------------------------------

local Timer = {}
ARK_NTC.Timer = Timer
local actifs = {}
local prochain = 0

local function Nom(id) return "ark_nt_t" .. id end

function Timer.SetTimeout(fn, ms)
    prochain = prochain + 1
    local id = prochain
    actifs[id] = {fin = CurTime() + (ms or 0) / 1000, delai = (ms or 0) / 1000}
    timer.Create(Nom(id), math.max((ms or 0) / 1000, 0), 1, function()
        actifs[id] = nil
        Protege(fn)
    end)
    return id
end

function Timer.SetInterval(fn, ms)
    prochain = prochain + 1
    local id = prochain
    local d = math.max((ms or 0) / 1000, 0.001)
    actifs[id] = {fin = CurTime() + d, delai = d}
    timer.Create(Nom(id), d, 0, function()
        local a = actifs[id]
        if not a then return end
        a.fin = CurTime() + a.delai
        local r = Protege(fn)
        if r == false and actifs[id] then
            actifs[id] = nil
            timer.Remove(Nom(id))
        end
    end)
    return id
end

function Timer.ClearTimeout(id)
    if not id then return end
    actifs[id] = nil
    timer.Remove(Nom(id))
end
Timer.ClearInterval = Timer.ClearTimeout

function Timer.IsValid(id) return id ~= nil and actifs[id] ~= nil end
function Timer.GetRemainingTime(id)
    local a = actifs[id]
    if not a then return 0 end
    return math.max(0, (a.fin - CurTime()) * 1000)
end
function Timer.GetElapsedTime(id)
    local a = actifs[id]
    if not a then return 0 end
    return math.max(0, (a.delai - (a.fin - CurTime())) * 1000)
end
-- lie la minuterie à une entité : supprimée avec elle
function Timer.Bind(id, ent)
    if not id or type(ent) ~= "table" then return end
    local l = rawget(ent, "__timersLies") or {}
    rawset(ent, "__timersLies", l)
    l[id] = true
end
function Timer.Pause() end
function Timer.Resume() end
function Timer.ResetElapsedTime(id)
    local a = actifs[id]
    if a then a.fin = CurTime() + a.delai end
end

function ARK_NTC.Wait(n, fn)
    return Timer.SetTimeout(fn, (n or 0) * 1000)
end

function ARK_NTC.OnNextTick(fn)
    timer.Simple(0, function() Protege(fn) end)
end

-- Réécriture au chargement (Lua 5.4 -> LuaJIT) --------------------------------------------

-- Parcourt le source (chaînes, commentaires, chaînes longues) et ne touche qu'aux
-- jetons « | », « goto continue » et « ::continue:: ». Les lignes sont conservées.
function ARK_NTC.Transpiler(code)
    local out, i, n = {}, 1, #code
    local modifs, alertes = 0, {}
    local function Ajouter(s) out[#out + 1] = s end
    while i <= n do
        local c = code:sub(i, i)
        if c == "-" and code:sub(i + 1, i + 1) == "-" then
            local eq = code:match("^%[(=*)%[", i + 2)
            local j
            if eq then
                local fin = code:find("]" .. eq .. "]", i + 2, true)
                j = fin and fin + #eq + 2 or n + 1
            else
                j = code:find("\n", i + 2, true) or n + 1
            end
            Ajouter(code:sub(i, j - 1))
            i = j
        elseif c == '"' or c == "'" then
            local j = i + 1
            while j <= n do
                local d = code:sub(j, j)
                if d == "\\" then j = j + 2
                elseif d == c or d == "\n" then break
                else j = j + 1 end
            end
            Ajouter(code:sub(i, j))
            i = j + 1
        elseif c == "[" and code:match("^%[=*%[", i) then
            local eq = code:match("^%[(=*)%[", i)
            local fin = code:find("]" .. eq .. "]", i, true)
            local j = fin and fin + #eq + 1 or n
            Ajouter(code:sub(i, j))
            i = j + 1
        elseif c == "|" then
            if code:sub(i + 1, i + 1) == "|" then alertes[#alertes + 1] = "« || » ligne " .. select(2, code:sub(1, i):gsub("\n", "")) + 1 end
            Ajouter("+")
            modifs = modifs + 1
            i = i + 1
        elseif c == "/" and code:sub(i + 1, i + 1) == "/" then
            alertes[#alertes + 1] = "« // » ligne " .. (select(2, code:sub(1, i):gsub("\n", "")) + 1)
            Ajouter("//")
            i = i + 2
        elseif c:match("[%a_]") then
            local mot = code:match("^[%w_]+", i)
            if mot == "goto" then
                local ws, nom = code:match("^(%s+)([%w_]+)", i + 4)
                if nom == "continue" then
                    Ajouter("goto" .. ws .. "ark_continue")
                    i = i + 4 + #ws + #nom
                    modifs = modifs + 1
                else
                    Ajouter(mot)
                    i = i + #mot
                end
            else
                if mot == "continue" then alertes[#alertes + 1] = "« continue » ligne " .. (select(2, code:sub(1, i):gsub("\n", "")) + 1) end
                Ajouter(mot)
                i = i + #mot
            end
        elseif c == ":" and code:sub(i + 1, i + 1) == ":" then
            local tout, nom = code:match("^(::%s*([%w_]+)%s*::)", i)
            if nom == "continue" then
                Ajouter("::ark_continue::")
                i = i + #tout
                modifs = modifs + 1
            else
                Ajouter("::")
                i = i + 2
            end
        else
            local j = i
            -- recopie d'un bloc sans caractère spécial
            local bloc = code:match("^[^%-\"'%[|/%a_:]+", i)
            if bloc then
                Ajouter(bloc)
                i = i + #bloc
            else
                Ajouter(c)
                i = j + 1
            end
        end
    end
    return table.concat(out), modifs, alertes
end

-- Compile un source dans l'environnement donné
function ARK_NTC.Compiler(code, nom, env)
    if setfenv then
        local fn = CompileString(code, nom, false)
        if type(fn) == "string" then return nil, fn end
        if not fn then return nil, "compilation impossible : " .. nom end
        setfenv(fn, env)
        return fn
    end
    return load(code, "@" .. nom, "t", env)
end

ARK_NTC.Charges = ARK_NTC.Charges or {}

-- Texte d'un source d'origine. Ceux de ARK_NTC.SOURCES viennent de leur module genere, des deux cotes : chez un client
-- de serveur dedie, file.Read rend nil (sh_ark_ntc_init.lua). Les autres (passifs, methodes de combat : serveur seul)
-- sont lus sur le disque.
function ARK_NTC.LireSource(chemin)
    local m = ARK_NTC.SOURCES and ARK_NTC.SOURCES[chemin]
    if not m then return file.Read(chemin, "LUA") end
    local code = include(m)
    if not isstring(code) then
        ARK_NTC.Erreur("module de source illisible : " .. m)
        return file.Read(chemin, "LUA")
    end
    if SERVER then
        -- source change sans regenerer le module : le serveur et les clients liraient le meme texte, mais pas le nouveau
        local disque = file.Read(chemin, "LUA")
        if disque and (disque:gsub("\r\n?", "\n")) ~= code then
            ARK_NTC.Log(chemin .. " differe de " .. m .. " : relancer generer_sources_ntc.py (le module fait foi)")
        end
    end
    return code
end

-- Charge un fichier d'origine (lua/<chemin>) dans l'environnement
function ARK_NTC.ChargerFichier(chemin, env, bTranspiler)
    local code = ARK_NTC.LireSource(chemin)
    if not code then
        ARK_NTC.Erreur("fichier introuvable : " .. chemin)
        return false
    end
    local modifs, alertes = 0, {}
    if bTranspiler then code, modifs, alertes = ARK_NTC.Transpiler(code) end
    for _, a in ipairs(alertes) do ARK_NTC.Log(chemin .. " : " .. a .. " (tournure non prise en charge par GMod)") end
    local fn, err = ARK_NTC.Compiler(code, chemin, env)
    if not fn then
        ARK_NTC.Erreur("compilation " .. chemin .. " : " .. tostring(err))
        return false
    end
    local ok = xpcall(fn, function(e) ARK_NTC.Erreur(ARK_NTC.Trace(e)) end)
    ARK_NTC.Charges[chemin] = {ok = ok, modifs = modifs}
    return ok
end

-- Traces du moteur (Trace.LineSingle, BoxMulti…) ----------------------------------------
-- Positions en cm d'Unreal. Un tir qui ne touche rien rend Location = Normal = (0,0,0)
-- (le code d'origine teste IsNearlyZero sur ce résultat).

local CollisionChannel = {
    WorldStatic = 1, WorldDynamic = 2, Pawn = 4, PhysicsBody = 8, Vehicle = 16,
    Destructible = 32, Mesh = 64, Foliage = 128, Water = 256, Visibility = 512, Camera = 1024,
}
local TraceMode = {
    DrawDebug = 1, TraceComplex = 2, ReturnPhysicalMaterial = 4, ReturnEntity = 8,
    ReturnNames = 16, ReturnUV = 32, TraceOnlyVisibility = 64,
}
local CollisionType = {Normal = 0, StaticOnly = 1, NoCollision = 2, IgnoreOnlyPawn = 3, Auto = 4}
local AttachmentRule = {KeepRelative = 0, KeepWorld = 1, SnapToTarget = 2}
ARK_NTC.Enums = {CollisionChannel = CollisionChannel, TraceMode = TraceMode, CollisionType = CollisionType, AttachmentRule = AttachmentRule}

local function A(x, bit)
    return x and math.floor(x / bit) % 2 == 1
end
ARK_NTC.Bit = A

local Trace = {}
ARK_NTC.TraceUE = Trace

local function Manque()
    return {Success = false, Location = UE.Vector(0, 0, 0), ImpactPoint = UE.Vector(0, 0, 0), Normal = UE.Vector(0, 0, 0),
        Distance = 0, ActorName = "", ComponentName = "", BoneName = ""}
end
Trace.Manque = Manque

-- entités GMod à ignorer (enveloppes d'origine -> entités)
local function Filtre(ignores)
    local f = {}
    for _, e in ipairs(ignores or {}) do
        if type(e) == "table" and e.__ent and IsValid(e.__ent) then f[#f + 1] = e.__ent end
    end
    return f
end

-- canal -> masque GMod : décor (+ props) ; persos seulement si Pawn
local function Masque(canaux)
    if A(canaux, CollisionChannel.Pawn) then return MASK_SHOT end
    return MASK_SOLID
end

local function ResultatTrace(tr, debut, fin)
    if not tr or not tr.Hit then return Manque() end
    local ent
    if IsValid(tr.Entity) and ARK_NTC.Acteur_GMod then ent = ARK_NTC.Acteur_GMod(tr.Entity) end
    local pos = UE.DepuisSource(tr.HitPos)
    local nom = tr.HitWorld and "World" or (IsValid(tr.Entity) and tr.Entity:GetClass() or "")
    if IsValid(tr.Entity) and tr.Entity:GetClass():find("^prop_") then nom = "WorldProp" end
    return {Success = true, Location = pos, ImpactPoint = pos, Normal = UE.DirDepuisSource(tr.HitNormal),
        Entity = ent, Distance = (pos - debut):Size(), ActorName = nom, ComponentName = nom, BoneName = ""}
end

function Trace.LineSingle(debut, fin, canaux, mode, ignores)
    if not debut or not fin then return Manque() end
    local f = Filtre(ignores)
    local sansPersos = not A(canaux, CollisionChannel.Pawn)
    local tr = util.TraceLine({
        start = UE.VersSource(debut), endpos = UE.VersSource(fin), mask = Masque(canaux),
        filter = function(e)
            for _, x in ipairs(f) do if e == x then return false end end
            if sansPersos and (e:IsPlayer() or e:IsNPC() or (e.IsNextBot and e:IsNextBot())) then return false end
            return true
        end,
    })
    if tr and tr.StartSolid and tr.FractionLeftSolid and tr.FractionLeftSolid >= 1 then return Manque() end
    return ResultatTrace(tr, debut, fin)
end

function Trace.LineMulti(debut, fin, canaux, mode, ignores)
    local r = Trace.LineSingle(debut, fin, canaux, mode, ignores)
    if r.Success then return {r} end
    return {}
end

-- balayage d'une boîte orientée (demi-tailles ext) le long d'un segment, contre
-- les persos (Pawn) : touches triées par distance
function Trace.BoxMulti(debut, fin, ext, rot, canaux, mode, ignores)
    local res = {}
    if not debut or not fin then return res end
    rot = rot or UE.Rotator()
    ext = ext or UE.Vector(1, 1, 1)
    local ign = {}
    for _, e in ipairs(ignores or {}) do if type(e) == "table" then ign[e] = true end end
    if A(canaux, CollisionChannel.Pawn) and ARK_NTC.Balayer then
        for _, h in ipairs(ARK_NTC.Balayer(debut, fin, ext, rot, nil, ign)) do res[#res + 1] = h end
    end
    if A(canaux, CollisionChannel.WorldStatic) or A(canaux, CollisionChannel.WorldDynamic) then
        local r = Trace.LineSingle(debut, fin, canaux - (A(canaux, CollisionChannel.Pawn) and CollisionChannel.Pawn or 0), mode, ignores)
        if r.Success then res[#res + 1] = r end
    end
    table.sort(res, function(a, b) return (a.Distance or 0) < (b.Distance or 0) end)
    return res
end

function Trace.BoxSingle(debut, fin, ext, rot, canaux, mode, ignores)
    return Trace.BoxMulti(debut, fin, ext, rot, canaux, mode, ignores)[1] or Manque()
end

function Trace.SphereMulti(debut, fin, rayon, canaux, mode, ignores)
    local res = {}
    local ign = {}
    for _, e in ipairs(ignores or {}) do if type(e) == "table" then ign[e] = true end end
    if A(canaux, CollisionChannel.Pawn) and ARK_NTC.Balayer then
        for _, h in ipairs(ARK_NTC.Balayer(debut, fin, nil, nil, rayon or 1, ign)) do res[#res + 1] = h end
    end
    if A(canaux, CollisionChannel.WorldStatic) or A(canaux, CollisionChannel.WorldDynamic) then
        local r = Trace.LineSingle(debut, fin, canaux - (A(canaux, CollisionChannel.Pawn) and CollisionChannel.Pawn or 0), mode, ignores)
        if r.Success then res[#res + 1] = r end
    end
    table.sort(res, function(a, b) return (a.Distance or 0) < (b.Distance or 0) end)
    return res
end

function Trace.SphereSingle(debut, fin, rayon, canaux, mode, ignores)
    return Trace.SphereMulti(debut, fin, rayon, canaux, mode, ignores)[1] or Manque()
end
function Trace.CapsuleMulti(debut, fin, rayon, demi, canaux, mode, ignores)
    return Trace.SphereMulti(debut, fin, rayon, canaux, mode, ignores)
end
function Trace.CapsuleSingle(debut, fin, rayon, demi, canaux, mode, ignores)
    return Trace.SphereSingle(debut, fin, rayon, canaux, mode, ignores)
end

-- Debug (convar ark_nt_debug) -------------------------------------------------------------

local cvDebug = CreateConVar("ark_nt_debug", "0", FCVAR_NONE, "Dessine les hitbox et traces des jutsus de nature")
ARK_NTC.CvDebug = cvDebug

local Debug = {}
local function Couleur(c) if c and c.R then return Color(c.R * 255, c.G * 255, c.B * 255) end return Color(255, 0, 0) end
function Debug.DrawSphere(pos, rayon, seg, couleur, duree)
    if not cvDebug:GetBool() or not debugoverlay then return end
    debugoverlay.Sphere(UE.VersSource(pos), UE.U(rayon or 10), (duree and duree > 0) and duree or 0.1, Couleur(couleur), true)
end
function Debug.DrawPoint(pos, couleur, taille, duree)
    if not cvDebug:GetBool() or not debugoverlay then return end
    debugoverlay.Cross(UE.VersSource(pos), (taille or 4), (duree and duree > 0) and duree or 0.1, Couleur(couleur), true)
end
function Debug.DrawLine(a, b, couleur, duree)
    if not cvDebug:GetBool() or not debugoverlay then return end
    debugoverlay.Line(UE.VersSource(a), UE.VersSource(b), (duree and duree > 0) and duree or 0.1, Couleur(couleur), true)
end
function Debug.DrawBox(pos, ext, rot, couleur, duree)
    if not cvDebug:GetBool() or not debugoverlay then return end
    local e = Vector(UE.U(ext.X), UE.U(ext.Y), UE.U(ext.Z))
    debugoverlay.BoxAngles(UE.VersSource(pos), -e, e, UE.AngleVersSource(rot or UE.Rotator()), (duree and duree > 0) and duree or 0.1, Couleur(couleur))
end
function Debug.DrawString() end

-- Console / Package ----------------------------------------------------------------------

local Console = {
    Log = function(...) ARK_NTC.Log(table.concat({...}, " ")) end,
    Warn = function(...) ARK_NTC.Log("attention : " .. table.concat({...}, " ")) end,
    Error = function(...) ARK_NTC.Erreur(table.concat({...}, " ")) end,
    Debug = function(...) if cvDebug:GetBool() then ARK_NTC.Log(table.concat({...}, " ")) end end,
    RegisterCommand = function() end,
}

-- BindClassValueChange (extension d'origine, nebulib/value_change.lua)
local function CreerBindClassValueChange(env)
    return function(sClass, sTargetKey, fnOnValChange)
        local cls = env[sClass]
        if not cls or not cls.Subscribe then
            ARK_NTC.LogUnique("bind" .. tostring(sClass), "BindClassValueChange : classe inconnue " .. tostring(sClass))
            return
        end
        cls.Subscribe("Spawn", function(self)
            local xVal = self:GetValue(sTargetKey)
            if xVal == nil then return end
            fnOnValChange(self, sTargetKey, xVal)
        end)
        cls.Subscribe("ValueChange", function(self, sKey, xNewVal)
            if sKey ~= sTargetKey then return end
            fnOnValChange(self, sTargetKey, xNewVal)
        end)
        for _, e in ipairs(cls.GetAll()) do
            local xVal = e:GetValue(sTargetKey)
            if xVal ~= nil then Protege(fnOnValChange, e, sTargetKey, xVal) end
        end
    end
end

-- API Server du moteur (côté serveur) : horloge en ms, « Tick » -------------------------------

if SERVER then
    local ticksServeur = {}
    ARK_NTC.ServeurAPI = {
        GetTime = function() return CurTime() * 1000 end,
        GetTickRate = function() return math.floor(1 / math.max(engine and engine.TickInterval and engine.TickInterval() or 0.03, 0.001) + 0.5) end,
        Subscribe = function(ev, fn)
            if ev == "Tick" then ticksServeur[#ticksServeur + 1] = fn end
            return fn
        end,
        Unsubscribe = function(ev, fn)
            if ev ~= "Tick" then return end
            for i = #ticksServeur, 1, -1 do if fn == nil or ticksServeur[i] == fn then table.remove(ticksServeur, i) end end
        end,
    }
    hook.Add("Think", "ArkNT_TickServeur", function()
        if #ticksServeur == 0 then return end
        local dt = FrameTime()
        local l = {}
        for i, fn in ipairs(ticksServeur) do l[i] = fn end
        for _, fn in ipairs(l) do Protege(fn, dt) end
    end)
end

-- Création de l'environnement --------------------------------------------------------------

local STD = {"assert", "error", "ipairs", "next", "pairs", "pcall", "xpcall", "print", "rawequal", "rawget", "rawset",
    "rawlen", "select", "setmetatable", "getmetatable", "tonumber", "tostring", "type", "unpack", "coroutine", "string",
    "os", "debug", "collectgarbage"}

function ARK_NTC.CreerEnv()
    local bServeur = SERVER
    local K = ARK_NTC.Classes
    local env = {}
    for _, k in ipairs(STD) do env[k] = _G[k] end
    env.unpack = unpack
    env._VERSION = "Lua 5.4"
    env.math = setmetatable({
        Clamp = function(v, a, b) if v < a then return a elseif v > b then return b end return v end,
        Round = function(v, d) local m = 10 ^ (d or 0) return math.floor(v * m + 0.5) / m end,
        Approach = function(c, t, i) i = math.abs(i) if c < t then return math.min(c + i, t) elseif c > t then return math.max(c - i, t) end return t end,
        Pow = function(a, b) return a ^ b end,
        atan = function(y, x) if x then return (math.atan2 or math.atan)(y, x) end return math.atan(y) end,
    }, {__index = math})
    env.table = setmetatable({
        ArrayHasValue = function(t, v) for _, x in ipairs(t or {}) do if x == v then return true end end return false end,
        Count = function(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end,
        Copy = function(t)
            local function cp(x, vus)
                if type(x) ~= "table" then return x end
                if vus[x] then return vus[x] end
                local r = {}
                vus[x] = r
                for k, v in pairs(x) do r[cp(k, vus)] = cp(v, vus) end
                return setmetatable(r, getmetatable(x))
            end
            return cp(t, {})
        end,
        HasValue = function(t, v) for _, x in pairs(t or {}) do if x == v then return true end end return false end,
        GetKeys = function(t) local r = {} for k in pairs(t or {}) do r[#r + 1] = k end return r end,
        unpack = unpack,
    }, {__index = table})
    env._G = env
    env.load = function(s, nom) return ARK_NTC.Compiler(s, nom or "load", env) end

    -- moteur
    env.Server = bServeur and ARK_NTC.ServeurAPI or nil
    env.Client = (not bServeur) and ARK_NTC.ClientAPI or nil
    env.Vector = UE.VectorGlobal
    env.Rotator = UE.RotatorGlobal
    env.Quat = UE.QuatGlobal
    env.Color = UE.ColorGlobal
    env.Vector2D = function(x, y) return {X = x or 0, Y = y or x or 0} end
    env.IsValid = function(o)
        if type(o) ~= "table" or not o.IsValid then return false end
        return o:IsValid() and true or false
    end
    env.Wait = ARK_NTC.Wait
    env.OnNextTick = ARK_NTC.OnNextTick
    env.Timer = Timer
    env.Console = Console
    env.Package = {Require = function() end, Export = function() end, Subscribe = function() end, GetName = function() return "arkaia-core" end}
    env.Events = R.CreerEvents()
    env.NW = R.CreerNW(bServeur)
    env.Trace = Trace
    env.Debug = Debug
    env.CollisionChannel = CollisionChannel
    env.TraceMode = TraceMode
    env.CollisionType = CollisionType
    env.AttachmentRule = AttachmentRule
    env.SoundType = {SFX = 0, Music = 1, UI = 2}
    env.SoundLoopMode = {Default = 0, Forever = 1, Never = 2}
    env.GrabMode = {Disabled = 0, Enabled = 1}
    env.InputEvent = {Pressed = 0, Released = 1}
    env.AssetType = {Animation = 1, Particle = 2, Sound = 3, StaticMesh = 4, SkeletalMesh = 5, Blueprint = 6}
    env.JSON = {stringify = function(t) return util.TableToJSON(t) end, parse = function(s) return util.JSONToTable(s) end}
    env.CurTime = ARK_NTC.Ms
    env.Input = ARK_NTC.InputAPI or {Subscribe = function() end, Unsubscribe = function() end, Register = function() end, Bind = function() end}
    env.BindClassValueChange = CreerBindClassValueChange(env)
    env.UnbindClassValueChange = function() end
    -- types de statistiques (sh_stats.lua d'origine)
    env.STAT_DEFAULT, env.STAT_ADD, env.STAT_PASSIVE, env.STAT_OVERWRITE = 1, 2, 3, 4
    env.STAT_RATIO, env.STAT_TOTAL, env.STAT_BASE_PERCENT = 5, 6, 7

    -- classes
    env.BaseClass = CL.BaseClass
    env.ClassLib = CL
    for nom, cls in pairs(K) do env[nom] = cls end
    env.Character = K.CharacterSimple
    env.AOIHitBox_LaunchBatch = ARK_NTC.AOIHitBox_LaunchBatch or function() end
    env.TriggerSystemHP = nil          -- défini par sv_combat_methods (d'origine)

    -- table GM du code d'origine (distincte du gamemode GMod)
    local GM = {Modules = {Mudra = {Config = {}}}, tParticlesIDs = {}, tDecalsIDs = {}, bNoCameraScroll = false, Skill = {}}
    if ARK_NTC.InstallerGM then ARK_NTC.InstallerGM(GM, env) end
    env.GM = GM

    -- LP / LC : joueur et perso locaux (client), recalculés à chaque lecture
    setmetatable(env, {__index = function(_, k)
        if k == "LC" then return ARK_NTC.LC and ARK_NTC.LC() or nil end
        if k == "LP" then return ARK_NTC.LP and ARK_NTC.LP() or nil end
    end})
    return env
end

