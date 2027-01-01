-- oink.industries
-- lua source: addons/lp_meteo/lua/lp_meteo/sh_temps.lua
--[[-------------------------------------------------------------------------
    lp_meteo : heure et calculs communs (partagé)
    L'heure n'est jamais envoyée en continu : le serveur transmet un point de départ
    (position dans le cycle p0 à l'instant t0 = CurTime), la vitesse et l'état « figé ».
    Chacun recalcule l'heure exacte avec CurTime() (synchronisé par le moteur).
    Position du cycle p ∈ [0, 1[ : 0 = 6 h (lever). Le jour (6 h → 21 h) occupe JourMinutes,
    la nuit (21 h → 6 h) NuitMinutes : la nuit passe donc plus vite.
---------------------------------------------------------------------------]]
local cfg = LPMeteo.Config
local floor = math.floor

LPMeteo.Etat = LPMeteo.Etat or {
    p0 = 0, t0 = 0, vit = 1, fige = false,
    temps = 1, int = 1, prec = 1, precInt = 1, tr0 = 0, tr1 = 0,
    auto = cfg.Auto, prochain = 0,
}

local function fracJour() return cfg.JourMinutes / (cfg.JourMinutes + cfg.NuitMinutes) end
function LPMeteo.DureeCycle() return (cfg.JourMinutes + cfg.NuitMinutes) * 60 end

-- position du cycle → heure (0-24)
function LPMeteo.HeureDe(p)
    local f = fracJour()
    local h
    if p < f then h = 6 + p / f * 15 else h = 21 + (p - f) / (1 - f) * 9 end
    return h % 24
end

-- heure → position du cycle
function LPMeteo.PositionDe(h)
    h = h % 24
    local f = fracJour()
    if h < 6 then h = h + 24 end
    if h < 21 then return (h - 6) / 15 * f end
    return f + (h - 21) / 9 * (1 - f)
end

function LPMeteo.Position(t)
    local e = LPMeteo.Etat
    if e.fige then return e.p0 % 1 end
    return (e.p0 + ((t or CurTime()) - e.t0) * e.vit / LPMeteo.DureeCycle()) % 1
end

function LPMeteo.Heure(t) return LPMeteo.HeureDe(LPMeteo.Position(t)) end

function LPMeteo.Format(h)
    local m = floor((h % 1) * 60)
    return string.format("%02d:%02d", floor(h) % 24, m)
end

-- jour (1) / nuit (0), continu : aube et crépuscule linéaires
function LPMeteo.Jour(h)
    local a0, a1 = cfg.Aube[1], cfg.Aube[2]
    local c0, c1 = cfg.Crepuscule[1], cfg.Crepuscule[2]
    if h >= a1 and h <= c0 then return 1 end
    if h >= a0 and h < a1 then return (h - a0) / (a1 - a0) end
    if h > c0 and h <= c1 then return 1 - (h - c0) / (c1 - c0) end
    return 0
end

-- palier de lumière de la carte (lettre lightstyle) pour une heure
function LPMeteo.Palier(h)
    local p = cfg.Paliers
    local i = floor(LPMeteo.Jour(h) * (#p - 1) + 0.5) + 1
    return p[math.Clamp(i, 1, #p)], i
end

-- lumière « réelle » de la carte au palier courant, entre 0 et 1 (pour compenser l'écart avec la teinte continue)
function LPMeteo.JourPalier(h)
    local _, i = LPMeteo.Palier(h)
    return (i - 1) / (#cfg.Paliers - 1)
end

-- hauteur du soleil (-1 nuit … 1 midi) et direction
function LPMeteo.Soleil(h)
    local a = (h - 6) / 15 * math.pi           -- 6 h → 0, 13 h 30 → π/2, 21 h → π
    local elev = math.sin(a)
    local lacet = math.rad(cfg.SoleilLacet) + a
    return elev, Vector(math.cos(lacet) * math.cos(math.asin(math.Clamp(elev, -1, 1))), math.sin(lacet) * math.cos(math.asin(math.Clamp(elev, -1, 1))), elev)
end

---------------------------------------------------------------- météo : paramètres mélangés
local beau = cfg.Temps[1]
local function lerp(a, b, t) return a + (b - a) * t end
-- distances de brouillard : mélange logarithmique (30 000 → 650 u passe vite à « épais », pas d'effet nul jusqu'à 90 %)
local log, exp = math.log, math.exp
local function llerp(a, b, t) return exp(lerp(log(math.max(a, 1)), log(math.max(b, 1)), t)) end

-- paramètres d'un temps à une intensité (0-1) : mélange depuis « beau temps »
local function params(n, int, sortie)
    local t = cfg.Temps[n] or beau
    sortie.nuages = lerp(beau.nuages, t.nuages, int)
    sortie.pluie = lerp(beau.pluie, t.pluie, int)
    sortie.fd = lerp(beau.brouillard[1], t.brouillard[1], int)
    sortie.ff = llerp(beau.brouillard[2], t.brouillard[2], int)
    sortie.fdens = lerp(beau.brouillard[3], t.brouillard[3], int)
    sortie.eclairs = t.eclairs and int >= 0.5
    -- 1.5.0 : part de neige dans les précipitations (0 pluie … 1 neige) et force du vent
    local nb, nt = beau.neige or 0, t.neige == true and 1 or (tonumber(t.neige) or 0)
    sortie.neige = nt > 0 and nt or nb             -- la neige ne « monte » pas avec l'intensité : c'est de la neige ou non
    sortie.vent = lerp(beau.vent or 0, t.vent or 0, int)
    return sortie
end

local A, B = {}, {}
-- paramètres actuels (transition comprise) → table réutilisée (aucune allocation par image)
local R = {}
function LPMeteo.Parametres(t)
    local e = LPMeteo.Etat
    t = t or CurTime()
    local f = 1
    if e.tr1 > e.tr0 and t < e.tr1 then f = math.Clamp((t - e.tr0) / (e.tr1 - e.tr0), 0, 1) end
    f = f * f * (3 - 2 * f)                      -- fondu doux (début et fin lents)
    -- 1.3.0 : changement pendant un fondu → le nouveau fondu part de l'état affiché à cet instant (e.depart),
    -- pas de la cible du fondu précédent (sinon saut visible)
    local d = e.depart
    if d then
        A.nuages, A.pluie, A.fd, A.ff, A.fdens, A.eclairs = d.nuages, d.pluie, d.fd, d.ff, d.fdens, d.eclairs
        A.neige, A.vent = d.neige or 0, d.vent or 0
    else
        params(e.prec, e.precInt, A)
    end
    params(e.temps, e.int, B)
    R.nuages = lerp(A.nuages, B.nuages, f)
    R.pluie = lerp(A.pluie, B.pluie, f)
    R.fd = lerp(A.fd, B.fd, f)
    R.ff = llerp(A.ff, B.ff, f)
    R.fdens = lerp(A.fdens, B.fdens, f)
    R.eclairs = f > 0.5 and B.eclairs or A.eclairs
    -- pluie → neige : la part de neige suit le fondu (on passe par de la neige fondue) ; sans précipitation au
    -- départ (beau temps → neige), c'est de la neige dès les premiers flocons
    local na, nb = A.neige, B.neige
    if A.pluie < 0.05 then na = nb elseif B.pluie < 0.05 then nb = na end
    R.neige = lerp(na, nb, f)
    R.vent = lerp(A.vent, B.vent, f)
    R.transition = f < 1
    return R
end

function LPMeteo.NomTemps(n) local t = cfg.Temps[n] return t and t.nom or "?" end

