-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/sh_roulette.lua
--[[
    Roulette : règles communes au serveur et au joueur (roulette européenne, un seul zéro).
    Une mise = le numéro de sa case du tapis (V.CasesRL) et un montant. Le serveur tire le numéro quand les mises sont fermées.
    Tapis : mêmes mesures que l'image du feutre (_outils/casino/jeux_matieres.py) ; roue : même ordre que la texture (_outils/casino/jeux_roue.py).
]]
AddCSLuaFile()
local V = SunsetCasinoBati

-- ------------------------------------------------------------ réglages
V.JetonsRL = { 50, 100, 500, 1000 } -- des multiples de 50 (réseau), dessinés dans V.Jetons (cl_vue.lua)
V.RL_MAX = 1000 -- total des mises d'un joueur par tour
V.RL_CASES = 40 -- cases différentes par joueur et par tour
V.RL_MISES = 10 -- la bille part toute seule tant de secondes après le dernier jeton posé (ou retiré), par n'importe qui à la table
V.RL_MISES_MAX = 45 -- et au plus tard tant de secondes après la première mise, même si quelqu'un continue à miser
V.RL_ROUE = 9.2 -- la bille tourne et se pose
V.RL_FIN = 6 -- résultat affiché
V.RL_INACTIF = 180 -- assis sans miser : on rend la place

V.RL = { LIBRE = 0, MISES = 1, ROUE = 2, FIN = 3, POSER = 1, RETIRER = 2, EFFACER = 3, REMETTRE = 4, PRET = 5, PLEIN = 1, PAUVRE = 2, MAXI = 3 }
V.RLT = V.Tapis(V.TablesRL, V.PlacesRL, 78, -34, 54)

V.SuiteRL = { 0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26 }
V.RougesRL = {}
for _, n in ipairs({ 1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36 }) do V.RougesRL[n] = true end

-- ------------------------------------------------------------ les cases du tapis
local X0, Y0, C = 10.8, -2.7, 4.1 -- coin du « 3 » côté zéro (repère de la table) et côté d'une case ; les numéros vont vers -x, les joueurs sont en +y
V.TapisRL = { x = X0, y = Y0, c = C }
V.CasesRL = {} -- code -> { nums = { numéros }, dans = { [numéro] = true }, gain, x, y, nom, cadre = { x0, y0, x1, y1 } (cases du bord) }
local CLES = {} -- "a,b" -> code ; a et b : demi-cases depuis le coin (impair = milieu d'une case, pair = une ligne)
local L = V.CasesRL
local function case(nums, gain, x, y, nom, cle, cadre)
    local dans = {}
    for _, n in ipairs(nums) do dans[n] = true end
    L[#L + 1] = { nums = nums, dans = dans, gain = gain, x = x, y = y, nom = nom, cadre = cadre }
    if cle then CLES[cle] = #L end
end
local function grille(a, b, nums, gain, nom)
    table.sort(nums)
    case(nums, gain, X0 - a * C / 2, Y0 + b * C / 2, nom, a .. "," .. b)
end
local function num(k, j) return k * 3 + 3 - j end -- colonne k (0 à 11), rangée j (0 = côté banque)

case({ 0 }, 35, X0 + 1.5, Y0 + 1.5 * C, "Le zéro", "0")
for k = 0, 11 do
    for j = 0, 2 do
        local n = num(k, j)
        grille(2 * k + 1, 2 * j + 1, { n }, 35, "Numéro " .. n)
        if j < 2 then grille(2 * k + 1, 2 * j + 2, { n, n - 1 }, 17, "Cheval " .. n - 1 .. " et " .. n) end
        if k > 0 then grille(2 * k, 2 * j + 1, { n - 3, n }, 17, "Cheval " .. n - 3 .. " et " .. n) end
        if k > 0 and j < 2 then grille(2 * k, 2 * j + 2, { n - 4, n - 3, n - 1, n }, 8, "Carré " .. n - 4 .. " à " .. n) end
    end
    local a = k * 3 + 1
    grille(2 * k + 1, 6, { a, a + 1, a + 2 }, 11, "Transversale " .. a .. " à " .. a + 2)
    if k > 0 then grille(2 * k, 6, { a - 3, a - 2, a - 1, a, a + 1, a + 2 }, 5, "Sixain " .. a - 3 .. " à " .. a + 2) end
end
for j = 0, 2 do grille(0, 2 * j + 1, { 0, 3 - j }, 17, "Cheval 0 et " .. 3 - j) end
grille(0, 2, { 0, 2, 3 }, 11, "Transversale 0, 2 et 3")
grille(0, 4, { 0, 1, 2 }, 11, "Transversale 0, 1 et 2")
grille(0, 6, { 0, 1, 2, 3 }, 8, "Carré 0 à 3")

local DEHORS = #L -- les codes suivants : cases du bord
local function bord(garde, gain, nom, x0, y0, x1, y1)
    local nums = {}
    for n = 1, 36 do if garde(n) then nums[#nums + 1] = n end end
    case(nums, gain, (x0 + x1) / 2, (y0 + y1) / 2, nom, nil, { x0, y0, x1, y1 })
end
for j = 0, 2 do bord(function(n) return n % 3 == (3 - j) % 3 end, 2, "Colonne de " .. 3 - j .. " à " .. 36 - j, X0 - 12 * C, Y0 + j * C, X0 - 13 * C, Y0 + (j + 1) * C) end
for k = 0, 2 do bord(function(n) return n > 12 * k and n <= 12 * k + 12 end, 2, 12 * k + 1 .. " à " .. 12 * k + 12, X0 - 4 * k * C, Y0 + 3 * C, X0 - (4 * k + 4) * C, Y0 + 3.85 * C) end
for k, q in ipairs({
    { "1 à 18", function(n) return n < 19 end }, { "Pair", function(n) return n % 2 == 0 end }, { "Rouge", function(n) return V.RougesRL[n] end },
    { "Noir", function(n) return not V.RougesRL[n] end }, { "Impair", function(n) return n % 2 == 1 end }, { "19 à 36", function(n) return n > 18 end },
}) do bord(q[2], 1, q[1], X0 - (2 * k - 2) * C, Y0 + 3.85 * C, X0 - 2 * k * C, Y0 + 4.8 * C) end

-- Case visée (repère de la table), ou nil : près d'un trait on mise sur le trait (à cheval, carré...)
local PRES = .26
local function demi(v, haut)
    local i = math.floor(v)
    local f = v - i
    if f < PRES then return 2 * i elseif f > 1 - PRES then return math.min(haut, 2 * i + 2) end
    return 2 * i + 1
end
function V.CaseRL(x, y)
    local u, v = (X0 - x) / C, (y - Y0) / C
    if v < 0 or v > 4.8 then return end
    if v > 3 + PRES * .8 or u > 12 then
        for k = DEHORS + 1, #L do
            local q = L[k].cadre
            if x <= q[1] and x >= q[3] and y >= q[2] and y <= q[4] then return k end
        end
        return
    end
    if u < -PRES then return u > -.75 and v > .3 and v < 2.7 and CLES["0"] or nil end
    local b = math.max(1, demi(v, 6))
    return CLES[(u < PRES and 0 or math.min(23, demi(u, 23))) .. "," .. b]
end

-- Argent rendu par un tapis { [code] = montant } quand n sort (mise comprise)
function V.GainRL(mises, n)
    local g = 0
    for k, m in pairs(mises) do
        if L[k].dans[n] then g = g + m * (L[k].gain + 1) end
    end
    return g
end

-- « 17, noir, impair »
function V.DireRL(n)
    if n == 0 then return "0" end
    return n .. ", " .. (V.RougesRL[n] and "rouge" or "noir") .. ", " .. (n % 2 == 0 and "pair" or "impair")
end

