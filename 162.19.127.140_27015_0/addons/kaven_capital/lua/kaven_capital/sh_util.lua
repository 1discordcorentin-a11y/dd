-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/sh_util.lua


local KC = KavenCapital
KC.Util = KC.Util or {}
local U = KC.Util

local exp, log, sqrt, floor, abs, min, max = math.exp, math.log, math.sqrt, math.floor, math.abs, math.min, math.max

function U.Borne(x, a, b)
    if x < a then return a end
    if x > b then return b end
    return x
end

function U.Sigmoide(x)
    return 1 / (1 + exp(-x))
end

function U.Logit(p)
    p = U.Borne(p, 1e-6, 1 - 1e-6)
    return log(p / (1 - p))
end

function U.Aleatoire(a, b)
    if a == nil then return math.random() end
    return a + (b - a) * math.random()
end


function U.Normale()
    local u1 = max(math.random(), 1e-12)
    local u2 = math.random()
    return sqrt(-2 * log(u1)) * math.cos(2 * math.pi * u2)
end


function U.TiragePondere(liste, champ)
    local total = 0
    for k, v in pairs(liste) do
        local w = champ and v[champ] or v
        if type(w) == "number" and w > 0 then total = total + w end
    end
    if total <= 0 then return nil end
    local r = math.random() * total
    for k, v in pairs(liste) do
        local w = champ and v[champ] or v
        if type(w) == "number" and w > 0 then
            r = r - w
            if r <= 0 then return k, v end
        end
    end

    local dk, dv
    for k, v in pairs(liste) do
        local w = champ and v[champ] or v
        if type(w) == "number" and w > 0 then dk, dv = k, v end
    end
    return dk, dv
end

function U.Choix(t)
    if #t == 0 then return nil end
    return t[math.random(1, #t)]
end

function U.Copie(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = U.Copie(v) end
    return c
end

function U.Compte(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end


function U.Arrondi(x)
    local s = x < 0 and -1 or 1
    x = abs(x)
    if x < 100 then return s * floor(x + 0.5) end
    local p = 10 ^ (floor(log(x) / log(10)) - 2)
    return s * floor(x / p + 0.5) * p
end


local ESP = "\194\160"
function U.Argent(x, sansSigne)
    x = floor((x or 0) + 0.5)
    local neg = x < 0
    local s = string.format("%d", abs(x))
    local morceaux = {}
    local tete = #s % 3
    if tete > 0 then morceaux[1] = s:sub(1, tete) end
    for i = tete + 1, #s, 3 do morceaux[#morceaux + 1] = s:sub(i, i + 2) end
    local res = table.concat(morceaux, ESP)
    return (neg and "-" or "") .. res .. (sansSigne and "" or ESP .. "$")
end


function U.ArgentCourt(x)
    local a = abs(x or 0)
    local neg = (x or 0) < 0 and "-" or ""
    local function f(v)
        local t = string.format(v >= 100 and "%.0f" or "%.1f", v)
        t = t:gsub("%.0$", ""):gsub("%.", ",")
        return t
    end
    if a >= 1e9 then return neg .. f(a / 1e9) .. " Md$" end
    if a >= 1e6 then return neg .. f(a / 1e6) .. " M$" end
    if a >= 1e3 then return neg .. f(a / 1e3) .. " k$" end
    return neg .. floor(a + 0.5) .. " $"
end

function U.Pourcent(x, signe)
    local v = floor(x * 100 + 0.5)
    if signe and v > 0 then return "+" .. v .. " %" end
    return v .. " %"
end


function U.Gabarit(txt, vars)
    if not txt then return "" end
    return (txt:gsub("{([%w_]+)}", function(k)
        local v = vars[k]
        if v == nil then return "{" .. k .. "}" end
        return tostring(v)
    end))
end


function U.EMA(ancien, nouveau, alpha)
    if ancien == nil then return nouveau end
    return ancien + (nouveau - ancien) * alpha
end


function U.Pousser(anneau, valeur, taille)
    anneau[#anneau + 1] = valeur
    while #anneau > taille do table.remove(anneau, 1) end
end

function U.Temps()
    return os.time()
end

