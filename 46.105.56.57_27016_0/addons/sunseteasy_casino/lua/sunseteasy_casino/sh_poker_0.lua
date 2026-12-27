-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/sh_poker.lua
--[[
    Poker (Texas Hold'em entre joueurs, mises plafonnées par tour de parole) : règles communes au serveur et au joueur.
    La maison ne prend rien. Places : sh_tables_liste.lua (écrit par _outils/casino/jeux_tables.py), repère des tables : sh_tables.lua.
    Une carte = 1 à 52 comme au blackjack : famille * 13 + rang (pique, cœur, carreau, trèfle ; as = 1, valet dame roi = 11 à 13). 0 = carte cachée.
    Tout se compte en jetons de la petite blinde : caves, relances et partages en sont toujours des multiples.
]]
AddCSLuaFile()
local V = SunsetCasinoBati

-- ------------------------------------------------------------ réglages (une ligne par table, dans l'ordre de V.TablesPK)
-- caves : choix proposés, du minimum au maximum ; toujours des multiples de la petite blinde
V.ReglesPK = {
    { petite = 10, grosse = 20, caves = { 300, 400, 500, 600, 700, 800, 900, 1000 } },
    { petite = 50, grosse = 100, caves = { 1000, 1500, 2000, 2500, 3000, 3500, 4000, 5000 } },
}
V.PK_MAX = 1000 -- ce qu'un joueur peut miser au plus dans un tour de parole (multiple des petites blindes)
V.PK_TOUR = 20 -- secondes pour parler, ensuite parole si possible, sinon couché
V.PK_ABSENCES = 2 -- tours de suite sans répondre : on se lève
V.PK_DEPART = 4 -- secondes avant de distribuer, dès que deux joueurs ont des jetons
V.PK_FIN = 6 -- secondes d'affichage du gagnant (1 de plus par pot secondaire)
V.PK_INACTIF = 180 -- assis sans jetons : la place est rendue
V.PK_DONNE, V.PK_CARTE = .12, .3 -- secondes entre deux cartes : à la donne, sur la table
V.PK_TAPIS = 1.8 -- secondes entre deux tours quand plus personne ne peut miser

-- ------------------------------------------------------------ réseau "SunsetCasino.Poker"
V.PK = {
    LIBRE = 0, DEPART = 1, JEU = 2, ABATTAGE = 3, FIN = 4, -- étape de la table
    CAVER = 0, COUCHER = 1, SUIVRE = 2, RELANCER = 3, -- demandes du joueur (nombre : choix de cave, rien, somme à payer, mise totale voulue)
    DEHORS = 0, ENJEU = 1, COUCHE = 2, ATAPIS = 3, -- le joueur dans ce coup
    BLINDE = 1, PAROLE = 2, SUIT = 3, RELANCE = 4, TAPIS = 5, PASSE = 6, -- ce qu'il vient de faire
}

-- ------------------------------------------------------------ places
V.TapisPK = V.Tapis(V.TablesPK, V.PlacesPK, 86, -50, 56)

-- ------------------------------------------------------------ valeur d'une main
-- Meilleure main de cinq cartes parmi les cartes données (2 à 7).
-- Renvoie la force (plus grand = meilleur, égal = partage), la catégorie (0 carte haute ... 8 quinte flush), les rangs qui comptent
-- (as = 14) et les cartes retenues { [carte] = true }. Les cartes cachées ne comptent pas.
function V.MainPK(cartes)
    local fam, par, rangs = {}, {}, {} -- fam[f] : rangs de la famille ; par[r] : cartes du rang
    for _, c in ipairs(cartes) do
        if c > 0 then
            local f, r = math.floor((c - 1) / 13), (c - 1) % 13 + 1
            if r == 1 then r = 14 end
            fam[f] = fam[f] or {}
            fam[f][r] = c
            if not par[r] then
                par[r] = {}
                rangs[#rangs + 1] = r
            end
            par[r][#par[r] + 1] = c
        end
    end
    table.sort(rangs, function(a, b) return a > b end)
    local prises, cles = {}, {}
    -- la plus haute suite de cinq dans une table rang -> quelque chose
    local function suite(t)
        for h = 14, 5, -1 do
            local ok = true
            for k = 0, 4 do
                local r = h - k
                if not t[r == 1 and 14 or r] then ok = false break end
            end
            if ok then return h end
        end
    end
    local function prendre(r, n) for k = 1, n do prises[par[r][k]] = true end end
    local function rendre(cat)
        local force = cat
        for k = 1, 5 do force = force * 15 + (cles[k] or 0) end
        return force, cat, cles, prises
    end
    local couleur
    for f = 0, 3 do
        local n = 0
        for _ in pairs(fam[f] or {}) do n = n + 1 end
        if n >= 5 then couleur = fam[f] end
    end
    local h = couleur and suite(couleur)
    if h then
        for k = 0, 4 do prises[couleur[h - k == 1 and 14 or h - k]] = true end
        cles[1] = h
        return rendre(8)
    end
    -- rangs groupés : carrés, brelans, paires, du plus haut au plus bas
    local groupe = { {}, {}, {}, {} }
    for _, r in ipairs(rangs) do
        local g = groupe[#par[r]]
        g[#g + 1] = r
    end
    -- complète jusqu'à cinq cartes avec les plus hautes qui restent
    local function completer(n, sauf1, sauf2)
        for _, r in ipairs(rangs) do
            if n == 0 then return end
            if r ~= sauf1 and r ~= sauf2 then
                prendre(r, 1)
                cles[#cles + 1] = r
                n = n - 1
            end
        end
    end
    if groupe[4][1] then
        local r = groupe[4][1]
        cles[1] = r
        prendre(r, 4)
        completer(1, r)
        return rendre(7)
    end
    local b, p = groupe[3][1], groupe[3][2] or 0
    p = math.max(p, groupe[2][1] or 0) -- deux brelans : le plus petit sert de paire
    if b and p > 0 then
        cles[1], cles[2] = b, p
        prendre(b, 3)
        prendre(p, 2)
        return rendre(6)
    end
    if couleur then
        for r = 14, 2, -1 do
            if couleur[r] and #cles < 5 then
                cles[#cles + 1] = r
                prises[couleur[r]] = true
            end
        end
        return rendre(5)
    end
    h = suite(par)
    if h then
        for k = 0, 4 do prendre(h - k == 1 and 14 or h - k, 1) end
        cles[1] = h
        return rendre(4)
    end
    if b then
        cles[1] = b
        prendre(b, 3)
        completer(2, b)
        return rendre(3)
    end
    local p1, p2 = groupe[2][1], groupe[2][2]
    if p1 then
        cles[1], cles[2] = p1, p2
        prendre(p1, 2)
        if p2 then prendre(p2, 2) end
        completer(p2 and 1 or 3, p1, p2)
        return rendre(p2 and 2 or 1)
    end
    completer(5)
    return rendre(0)
end

local UN = { [11] = "valet", [12] = "dame", [13] = "roi", [14] = "as" }
local PL = { [11] = "valets", [12] = "dames", [13] = "rois", [14] = "as" }
local CH = { "", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix" }
local function un(r) return UN[r] or CH[r] end
local function des(r) return PL[r] or CH[r] end
local function de(r) return r == 14 and "d'as" or "de " .. des(r) end
local function au(r) return r == 14 and "à l'as" or r == 12 and "à la dame" or "au " .. un(r) end
-- Nom d'une main : catégorie et rangs donnés par V.MainPK
function V.NomMainPK(cat, r)
    if cat == 8 then return r[1] == 14 and "Quinte flush royale" or "Quinte flush " .. au(r[1]) end
    if cat == 7 then return "Carré " .. de(r[1]) end
    if cat == 6 then return "Full aux " .. des(r[1]) .. " par les " .. des(r[2]) end
    if cat == 5 then return "Couleur " .. au(r[1]) end
    if cat == 4 then return "Quinte " .. au(r[1]) end
    if cat == 3 then return "Brelan " .. de(r[1]) end
    if cat == 2 then return "Deux paires, " .. des(r[1]) .. " et " .. des(r[2]) end
    if cat == 1 then return "Paire " .. de(r[1]) end
    return "Carte haute, " .. un(r[1])
end

-- ------------------------------------------------------------ pots
--[[ mises : { { total misé dans le coup, encore en jeu (true / false) }, ... }
     Renvoie { { montant = , joueurs = { indices qui peuvent le gagner } }, ... }, pot principal d'abord.
     Ce qu'un joueur couché a misé de plus que tous ceux qui restent va au dernier pot. ]]
function V.PotsPK(mises)
    local paliers, vu, reste, pots = {}, {}, 0, {}
    for _, m in ipairs(mises) do
        reste = reste + m[1]
        if m[2] and m[1] > 0 and not vu[m[1]] then
            vu[m[1]] = true
            paliers[#paliers + 1] = m[1]
        end
    end
    table.sort(paliers)
    local avant = 0
    for n, p in ipairs(paliers) do
        local pot = { montant = 0, joueurs = {} }
        for k, m in ipairs(mises) do
            pot.montant = pot.montant + math.max(0, math.min(m[1], p) - avant)
            if m[2] and m[1] >= p then pot.joueurs[#pot.joueurs + 1] = k end
        end
        if n == #paliers then pot.montant = reste end
        reste, avant = reste - pot.montant, p
        pots[n] = pot
    end
    if #pots == 0 and reste > 0 then -- les blindes sont parties avant qu'un autre ait misé : à celui qui reste
        local pot = { montant = reste, joueurs = {} }
        for k, m in ipairs(mises) do
            if m[2] then pot.joueurs[#pot.joueurs + 1] = k end
        end
        if #pot.joueurs > 0 then pots[1] = pot end
    end
    return pots
end

--[[ Ce que le joueur k peut faire. places[k] = { etat, mise (ce tour), tapis, libre (il peut encore relancer) }
     haut : plus grosse mise du tour ; relance : plus petite relance permise.
     Renvoie la somme à payer pour suivre, la plus petite et la plus grande mise totale possibles en relançant (nil = il ne peut pas),
     sans dépasser V.PK_MAX. ]]
function V.ChoixPK(places, k, haut, relance)
    local P, J = places[k], V.PK
    local autres, mieux = 0, 0
    for j, Q in pairs(places) do
        if j ~= k and (Q.etat == J.ENJEU or Q.etat == J.ATAPIS) then
            mieux = math.max(mieux, Q.mise)
            if Q.etat == J.ENJEU then autres = autres + 1 end
        end
    end
    if autres == 0 then haut = mieux end -- tous les autres sont à tapis : inutile de payer plus que leur mise
    local payer = math.Clamp(haut - P.mise, 0, P.tapis)
    local tout = math.min(P.mise + P.tapis, V.PK_MAX)
    if autres == 0 or not P.libre or tout <= haut then return payer end
    return payer, math.min(tout, haut + relance), tout
end

