-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_reseau.lua
-- ───────────────────────────────────────────────────────────────
-- Réseau : NW.Call / NW.Broadcast / NW.Subscribe du moteur d'origine,
-- messages distants des classes (CallRemote / SubscribeRemote), réplication
-- des acteurs. Un seul message GMod (« ark_nt ») : nom + arguments encodés
-- (types d'Unreal, entités, tables).
-- Côté serveur : débit par joueur limité, taille bornée, seuls les noms
-- écoutés (NW.Subscribe du code d'origine ou internes) sont traités.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local CL = ARK_NTC.ClassLib
local R = ARK_NTC.Reseau or {}
ARK_NTC.Reseau = R

local unpack = unpack or table.unpack
local VM, RM, QM, CM = UE.VM, UE.RM, UE.QM, UE.CM

if SERVER then util.AddNetworkString("ark_nt") end

R.InternesSV = R.InternesSV or {}      -- nom -> fn(ply, ...)
R.InternesCL = R.InternesCL or {}      -- nom -> fn(...)
R.AbonnesSV = R.AbonnesSV or {}        -- nom -> {fn(pJoueur, ...)}   (NW.Subscribe du code d'origine)
R.AbonnesCL = R.AbonnesCL or {}        -- nom -> {fn(...)}
R.Echos = R.Echos or {}                -- nom -> fn(cible, ...) : NW.Call d'origine traité par le serveur GMod

-- Encodage ------------------------------------------------------------------------

local function Num(x)
    if x ~= x then return "N" end
    if x == math.huge then return "I" end
    if x == -math.huge then return "J" end
    return "n" .. string.format("%.17g", x) .. ";"
end

local function Echapper(s)
    return (s:gsub(".", function(c)
        local b = c:byte()
        if b < 32 or b == 37 then return string.format("%%%02X", b) end
    end))
end
local function Desechapper(s)
    return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

local function F(x) return string.format("%.17g", x or 0) end

local Enc
Enc = function(v, out, vus, prof)
    local t = type(v)
    if v == nil then
        out[#out + 1] = "_"
    elseif t == "boolean" then
        out[#out + 1] = v and "T" or "F"
    elseif t == "number" then
        out[#out + 1] = Num(v)
    elseif t == "string" then
        local e = Echapper(v)
        out[#out + 1] = "s" .. #e .. ":" .. e
    elseif t == "table" then
        local mt = getmetatable(v)
        if mt == VM then
            out[#out + 1] = "v" .. F(v.X) .. "," .. F(v.Y) .. "," .. F(v.Z) .. ";"
        elseif mt == RM then
            out[#out + 1] = "r" .. F(v.Pitch) .. "," .. F(v.Yaw) .. "," .. F(v.Roll) .. ";"
        elseif mt == QM then
            out[#out + 1] = "q" .. F(v.X) .. "," .. F(v.Y) .. "," .. F(v.Z) .. "," .. F(v.W) .. ";"
        elseif mt == CM then
            out[#out + 1] = "c" .. F(v.R) .. "," .. F(v.G) .. "," .. F(v.B) .. "," .. F(v.A) .. ";"
        elseif v.__estJoueur then
            local p = v.__ply
            if IsValid(p) then out[#out + 1] = "p" .. p:EntIndex() .. ";" else out[#out + 1] = "_" end
        elseif v.__estActeur then
            if v:IsValid() then out[#out + 1] = "e" .. v:GetID() .. ";" else out[#out + 1] = "_" end
        elseif rawget(v, "__id") and v.IsA then
            out[#out + 1] = "k" .. rawget(v, "__id") .. ";"
        elseif rawget(v, "_nID") and rawget(v, "_eOwner") then
            -- AOIHitBox (table serveur) : identifiant seul
            out[#out + 1] = "h" .. rawget(v, "_nID") .. ";"
        else
            if vus[v] or prof > 12 then
                out[#out + 1] = "_"
                return
            end
            vus[v] = true
            out[#out + 1] = "{"
            for k, x in pairs(v) do
                local tk = type(k)
                if tk ~= "function" and type(x) ~= "function" then
                    Enc(k, out, vus, prof + 1)
                    Enc(x, out, vus, prof + 1)
                end
            end
            out[#out + 1] = "}"
            vus[v] = nil
        end
    else
        out[#out + 1] = "_"          -- fonctions, userdata : non transmis
    end
end

function R.Encoder(...)
    local n = select("#", ...)
    local args = {...}
    local out = {"a" .. n .. ";"}
    local vus = {}
    for i = 1, n do Enc(args[i], out, vus, 0) end
    return table.concat(out)
end

-- Décodage ------------------------------------------------------------------------

local function Nombres(s, i, n)
    local j = s:find(";", i, true)
    if not j then error("encodage tronqué") end
    local l = {}
    -- « * 1.0 » : toujours un flottant (sans effet sous LuaJIT ; évite les entiers 32 bits d'un banc Lua 5.3)
    for x in s:sub(i, j - 1):gmatch("[^,]+") do l[#l + 1] = (tonumber(x) or 0) * 1.0 end
    for k = 1, n do l[k] = l[k] or 0 end
    return l, j + 1
end

local Dec
Dec = function(s, i, ctx, prof)
    ctx.n = ctx.n + 1
    if ctx.n > 20000 or prof > 16 then error("message trop complexe") end
    local c = s:sub(i, i)
    if c == "_" then return nil, i + 1 end
    if c == "T" then return true, i + 1 end
    if c == "F" then return false, i + 1 end
    if c == "N" then return 0 / 0, i + 1 end
    if c == "I" then return math.huge, i + 1 end
    if c == "J" then return -math.huge, i + 1 end
    if c == "n" then
        local j = s:find(";", i, true)
        if not j then error("encodage tronqué") end
        return (tonumber(s:sub(i + 1, j - 1)) or 0) * 1.0, j + 1
    end
    if c == "s" then
        local j = s:find(":", i, true)
        if not j then error("encodage tronqué") end
        local len = tonumber(s:sub(i + 1, j - 1)) or 0
        -- la lecture ne fait qu'avancer, et jamais au-dela du message
        if len ~= math.floor(len) or len < 0 or j + len > #s then error("longueur invalide") end
        return Desechapper(s:sub(j + 1, j + len)), j + len + 1
    end
    if c == "v" then
        local l, j = Nombres(s, i + 1, 3)
        return UE.Vector(l[1], l[2], l[3]), j
    end
    if c == "r" then
        local l, j = Nombres(s, i + 1, 3)
        return UE.Rotator(l[1], l[2], l[3]), j
    end
    if c == "q" then
        local l, j = Nombres(s, i + 1, 4)
        return UE.Quat(l[1], l[2], l[3], l[4]), j
    end
    if c == "c" then
        local l, j = Nombres(s, i + 1, 4)
        return UE.Color(l[1], l[2], l[3], l[4]), j
    end
    if c == "p" or c == "e" or c == "k" or c == "h" then
        local j = s:find(";", i, true)
        if not j then error("encodage tronqué") end
        local id = tonumber(s:sub(i + 1, j - 1))
        local obj
        if c == "p" then obj = R.ResoudreJoueur and R.ResoudreJoueur(id)
        elseif c == "e" then obj = R.ResoudreActeur and R.ResoudreActeur(id)
        elseif c == "k" then obj = CL.Instances[id]
        else obj = R.ResoudreAOI and R.ResoudreAOI(id) end
        return obj, j + 1
    end
    if c == "{" then
        local t = {}
        i = i + 1
        while s:sub(i, i) ~= "}" do
            if i > #s then error("encodage tronqué") end
            local k, v
            k, i = Dec(s, i, ctx, prof + 1)
            v, i = Dec(s, i, ctx, prof + 1)
            if k ~= nil and k == k then t[k] = v end
        end
        return t, i + 1
    end
    error("encodage inconnu : " .. c)
end

-- renvoie n, {valeurs} (ou nil si le message est invalide)
function R.Decoder(s)
    if type(s) ~= "string" or s:sub(1, 1) ~= "a" then return nil end
    local ok, n, vals = pcall(function()
        local j = s:find(";", 1, true)
        local n = tonumber(s:sub(2, j - 1)) or 0
        if n ~= math.floor(n) or n < 0 or n > 64 then error("nombre d'arguments invalide") end
        local i, vals, ctx = j + 1, {}, {n = 0}
        for k = 1, n do vals[k], i = Dec(s, i, ctx, 0) end
        return n, vals
    end)
    if not ok then return nil end
    return n, vals
end

-- Envoi ------------------------------------------------------------------------------

function R.Envoyer(nom, cibles, ...)
    if CLIENT then return R.EnvoyerServeur(nom, ...) end
    local liste = {}
    if cibles == true then
        liste = player.GetHumans and player.GetHumans() or player.GetAll()
    elseif type(cibles) == "table" then
        for _, p in ipairs(cibles) do
            if IsValid(p) and not (p.IsBot and p:IsBot()) then liste[#liste + 1] = p end
        end
    elseif IsValid(cibles) then
        liste = {cibles}
    end
    if #liste == 0 then return end
    local charge = R.Encoder(...)
    if #charge > 60000 then
        ARK_NTC.Log("message trop gros, non envoyé : " .. nom .. " (" .. #charge .. " octets)")
        return
    end
    net.Start("ark_nt")
    net.WriteString(nom)
    net.WriteString(charge)
    if #liste == 1 then net.Send(liste[1]) else net.Send(liste) end
end

function R.EnvoyerServeur(nom, ...)
    if SERVER then return end
    local charge = R.Encoder(...)
    if #charge > (C.ANTISPAM.octets or 24000) then
        ARK_NTC.Log("message trop gros, non envoyé : " .. nom)
        return
    end
    net.Start("ark_nt")
    net.WriteString(nom)
    net.WriteString(charge)
    net.SendToServer()
end

-- Réception ---------------------------------------------------------------------------

local debits = {}          -- ply -> {jetons, t}

local function Debit(ply, octets)
    local d = debits[ply]
    local t = SysTime and SysTime() or CurTime()
    local max = C.ANTISPAM.messages or 90
    local maxO = C.ANTISPAM.octets_seconde or 48000
    if not d then
        d = {jetons = max, octets = maxO, t = t}
        debits[ply] = d
    end
    d.jetons = math.min(max, d.jetons + (t - d.t) * max)
    d.octets = math.min(maxO, d.octets + (t - d.t) * maxO)
    d.t = t
    if d.jetons < 1 or d.octets < octets then return false end
    d.jetons = d.jetons - 1
    d.octets = d.octets - octets
    return true
end

local function Distribuer(liste, ...)
    if not liste then return end
    local copie = {}
    for i, fn in ipairs(liste) do copie[i] = fn end
    for _, fn in ipairs(copie) do CL.Appeler(fn, ...) end
end

net.Receive("ark_nt", function(len, ply)
    local nom = net.ReadString()
    local charge = net.ReadString()
    if SERVER then
        if not IsValid(ply) or not Debit(ply, #charge) then return end
        if #charge > (C.ANTISPAM.octets or 24000) then return end
        local fnInterne = R.InternesSV[nom]
        local abonnes = R.AbonnesSV[nom]
        if not fnInterne and not abonnes then return end
        local n, vals = R.Decoder(charge)
        if not n then return end
        if fnInterne then
            CL.Appeler(fnInterne, ply, unpack(vals, 1, n))
        else
            Distribuer(abonnes, ARK_NTC.Joueur(ply), unpack(vals, 1, n))
        end
    else
        local n, vals = R.Decoder(charge)
        if not n then return end
        local fnInterne = R.InternesCL[nom]
        if fnInterne then
            CL.Appeler(fnInterne, unpack(vals, 1, n))
        else
            Distribuer(R.AbonnesCL[nom], unpack(vals, 1, n))
        end
    end
end)

if SERVER then
    hook.Add("PlayerDisconnected", "ArkNT_Debit", function(ply) debits[ply] = nil end)
end

-- NW du moteur d'origine ---------------------------------------------------------------

local function Joueurs(cible)
    local l = {}
    if cible == nil then return l end
    if type(cible) == "table" and cible.__estJoueur then
        if IsValid(cible.__ply) then l[1] = cible.__ply end
    elseif type(cible) == "table" then
        for _, p in pairs(cible) do
            if type(p) == "table" and p.__estJoueur and IsValid(p.__ply) then l[#l + 1] = p.__ply end
        end
    end
    return l
end
R.Joueurs = Joueurs

function R.CreerNW(bServeur)
    local NW = {}
    function NW.AddNWString() end
    if bServeur then
        function NW.Call(nom, cible, ...)
            local echo = R.Echos[nom]
            if echo then
                CL.Appeler(echo, cible, ...)
                return
            end
            local l = Joueurs(cible)
            if #l == 0 then return end
            R.Envoyer(nom, l, ...)
        end
        function NW.Broadcast(nom, ...)
            local echo = R.Echos[nom]
            if echo then CL.Appeler(echo, nil, ...) end
            R.Envoyer(nom, true, ...)
        end
        function NW.Subscribe(nom, fn)
            R.AbonnesSV[nom] = R.AbonnesSV[nom] or {}
            table.insert(R.AbonnesSV[nom], fn)
            return fn
        end
        function NW.Unsubscribe(nom, fn)
            local l = R.AbonnesSV[nom]
            if not l then return end
            for i = #l, 1, -1 do if fn == nil or l[i] == fn then table.remove(l, i) end end
        end
    else
        function NW.Call(nom, ...) R.EnvoyerServeur(nom, ...) end
        NW.Broadcast = NW.Call
        function NW.Subscribe(nom, fn)
            R.AbonnesCL[nom] = R.AbonnesCL[nom] or {}
            table.insert(R.AbonnesCL[nom], fn)
            return fn
        end
        function NW.Unsubscribe(nom, fn)
            local l = R.AbonnesCL[nom]
            if not l then return end
            for i = #l, 1, -1 do if fn == nil or l[i] == fn then table.remove(l, i) end end
        end
    end
    return NW
end

-- Événements locaux (Events.Call / Events.Subscribe)
function R.CreerEvents()
    local abonnes = {}
    local Events = {}
    function Events.Subscribe(nom, fn)
        abonnes[nom] = abonnes[nom] or {}
        table.insert(abonnes[nom], fn)
        return fn
    end
    function Events.Unsubscribe(nom, fn)
        local l = abonnes[nom]
        if not l then return end
        for i = #l, 1, -1 do if fn == nil or l[i] == fn then table.remove(l, i) end end
    end
    function Events.Call(nom, ...) Distribuer(abonnes[nom], ...) end
    Events.CallRemote = function() end
    Events.SubscribeRemote = function() end
    Events.BroadcastRemote = function() end
    return Events
end

-- Messages distants des classes (Skill : Execute, GetTrace…) -----------------------------

function R.AppelDistant(obj, ev, ...)
    local id = obj:GetID()
    if SERVER then
        local cible = ...
        local l = Joueurs(cible)
        if #l == 0 then return end
        -- le client n'a le droit de répondre qu'à ce que le serveur lui a demandé
        local attente = rawget(obj, "__attente") or {}
        rawset(obj, "__attente", attente)
        attente[ev] = (attente[ev] or 0) + 1
        R.Envoyer("__remote", l, id, ev, select(2, ...))
    else
        R.EnvoyerServeur("__remote", id, ev, ...)
    end
end

R.InternesCL["__remote"] = function(id, ev, ...)
    local obj = CL.Instances[id]
    if not obj or not obj:IsValid() then return end
    local l = CL.GestionnairesDistants(obj, ev)
    if not l then return end
    for _, fn in ipairs(l) do CL.Appeler(fn, obj, ...) end
end

R.InternesSV["__remote"] = function(ply, id, ev, ...)
    if type(id) ~= "number" or type(ev) ~= "string" then return end
    local obj = CL.Instances[id]
    if not obj or not obj:IsValid() or not obj.GetPlayerNetwork then return end
    local pAuto = obj:GetPlayerNetwork()
    if not pAuto or pAuto.__ply ~= ply then return end
    if ev == "Execute" then
        if rawget(obj, "__execute") then return end         -- une seule exécution par instance
        rawset(obj, "__execute", true)
        if R.ValiderExecution and not R.ValiderExecution(obj, ...) then
            if obj.End then obj:End() end
            return
        end
    else
        local attente = rawget(obj, "__attente")
        if not attente or (attente[ev] or 0) <= 0 then return end
        attente[ev] = attente[ev] - 1
        if R.ValiderArguments and not R.ValiderArguments(obj, ...) then return end
    end
    local l = CL.GestionnairesDistants(obj, ev)
    if not l then return end
    for _, fn in ipairs(l) do CL.Appeler(fn, obj, pAuto, ...) end
end

