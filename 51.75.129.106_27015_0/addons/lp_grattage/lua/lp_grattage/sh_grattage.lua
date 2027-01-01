-- oink.industries
-- lua source: addons/lp_grattage/lua/lp_grattage/sh_grattage.lua
--[[-------------------------------------------------------------------------
    lp_grattage : fonctions partagées (recherche d'un ticket, chances, textes).
    Le tirage et la grille ne sont utilisés que par le serveur ; ils sont ici pour la commande de simulation et les tests.
---------------------------------------------------------------------------]]
local G = LPGrattage
local cfg = G.Config

function G.Ticket(id)
    for i, t in ipairs(cfg.Tickets) do
        if t.id == id then return t, i end
    end
end

function G.TicketN(i) return cfg.Tickets[i] end

-- « 10 000 € » (espaces entre les milliers)
function G.Argent(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local signe = ""
    if s:sub(1, 1) == "-" then signe, s = "-", s:sub(2) end
    s = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return signe .. s .. " €"
end

function G.GainMax(t)
    local m = 0
    for _, g in ipairs(t.gains) do m = math.max(m, g[1]) end
    return m
end

-- chance totale de gagner (%)
function G.ChanceGain(t)
    local s = 0
    for _, g in ipairs(t.gains) do s = s + g[2] end
    return s
end

-- retour moyen (part des mises rendue, 0-1)
function G.Retour(t)
    local s = 0
    for _, g in ipairs(t.gains) do s = s + g[1] * g[2] / 100 end
    return s / t.prix
end

-- « 0,15 % »
function G.Pourcent(p)
    local s
    if p >= 10 then s = string.format("%.0f", p)
    elseif p >= 1 then s = string.format("%.1f", p)
    elseif p >= 0.01 then s = string.format("%.2f", p)
    else s = string.format("%.3f", p) end             -- 0,005 % : jamais arrondi à 0,01 %
    if s:find("%.") then s = s:gsub("0+$", ""):gsub("%.$", "") end
    return (s:gsub("%.", ",")) .. " %"
end

-- « 1 sur 667 »
function G.UneSur(p)
    if p <= 0 then return "—" end
    local n = math.floor(100 / p + 0.5)
    return "1 sur " .. G.Argent(n):gsub(" €$", "")
end

-- tirage : index du gain (1..n) ou 0 (perdu)
function G.Tirer(t, aleatoire)
    local r = (aleatoire or math.random)() * 100
    local cumul = 0
    for i, g in ipairs(t.gains) do
        cumul = cumul + g[2]
        if r < cumul then return i end
    end
    return 0
end

function G.NbCases(t) return t.cases and #t.cases or 9 end

-- la grille peut-elle être remplie sans faux triple ?
function G.GrilleValide(t)
    local n, c = #t.gains, G.NbCases(t)
    return c >= 3 and n * 2 >= c and (n - 1) * 2 >= c - 3
end

-- grille de 3 ou 9 cases (index de montant) : 3 fois le gain s'il y en a un, les autres montants 2 fois au plus
-- (jamais un deuxième triple) ; perdant : aucun triple. Renvoie nil si la grille est impossible à remplir.
function G.Grille(t, gi, aleatoire)
    local rnd = aleatoire or math.random
    local n = #t.gains
    local total = G.NbCases(t)
    if not G.GrilleValide(t) then return nil end
    local cases, compte = {}, {}
    if gi and gi > 0 then
        for _ = 1, 3 do cases[#cases + 1] = gi end
        compte[gi] = 3
    end
    while #cases < total do
        local candidats = {}
        for i = 1, n do
            if i ~= gi and (compte[i] or 0) < 2 then candidats[#candidats + 1] = i end
        end
        if #candidats == 0 then return nil end
        local c = candidats[math.floor(rnd() * #candidats) + 1] or candidats[1]
        cases[#cases + 1] = c
        compte[c] = (compte[c] or 0) + 1
    end
    for i = #cases, 2, -1 do                     -- mélange
        local j = math.floor(rnd() * i) + 1
        cases[i], cases[j] = cases[j], cases[i]
    end
    return cases
end

-- gain lu sur une grille (contrôle : le montant présent 3 fois, sinon 0)
function G.GainGrille(t, cases)
    local compte = {}
    for _, c in ipairs(cases) do compte[c] = (compte[c] or 0) + 1 end
    for i, k in pairs(compte) do
        if k >= 3 and t.gains[i] then return i, t.gains[i][1] end
    end
    return 0, 0
end

