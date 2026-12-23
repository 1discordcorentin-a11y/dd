-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/sh_blackjack.lua
--[[
    Blackjack : règles communes au serveur et au joueur.
    Six paquets neufs et mélangés à chaque donne. La banque tire jusqu'à 16 et reste à 17 ; blackjack payé 3 pour 2 ; on peut doubler
    et séparer une fois (une seule carte sur chaque as séparé). Places : sh_tables_liste.lua (écrit par _outils/casino/jeux_tables.py).
    Une carte = 1 à 52 : famille * 13 + rang (pique, cœur, carreau, trèfle ; as = 1, valet dame roi = 11 à 13). 0 = carte cachée.
]]
AddCSLuaFile()
local V = SunsetCasinoBati

-- ------------------------------------------------------------ réglages
V.MisesBJ = { 100, 200, 300, 400, 500, 600, 800, 1000 } -- des centaines : un blackjack paie 3 pour 2 et le plus petit jeton vaut 50
V.BJ_MISES = 10 -- secondes pour miser à partir de la première mise (tout le monde a misé : on sert tout de suite)
V.BJ_TOUR = 15 -- secondes pour se décider
V.BJ_FIN = 4 -- secondes d'affichage des résultats
V.BJ_INACTIF = 180 -- assis sans miser : la place est rendue

-- ------------------------------------------------------------ réseau "SunsetCasino.Blackjack"
V.BJ = {
    LIBRE = 0, MISES = 1, JEU = 2, BANQUE = 3, FIN = 4, -- étape de la table
    MISER = 0, TIRER = 1, RESTER = 2, DOUBLER = 3, SEPARER = 4, -- demandes du joueur
    PERDU = 1, EGALITE = 2, GAGNE = 3, BLACKJACK = 4, SAUTE = 5, -- résultat d'une main
}
V.BJ_DONNE, V.BJ_CARTE = .24, .6 -- secondes entre deux cartes : à la donne, quand la banque tire

-- Total d'une main, et true si un as y compte encore pour 11. Les cartes cachées ne comptent pas.
function V.TotalBJ(cartes)
    local n, as = 0, false
    for _, c in ipairs(cartes) do
        if c > 0 then
            local r = (c - 1) % 13 + 1
            n = n + math.min(r, 10)
            as = as or r == 1
        end
    end
    if as and n <= 11 then return n + 10, true end
    return n, false
end

-- Deux cartes du même rang : on peut séparer
function V.PaireBJ(cartes)
    return #cartes == 2 and cartes[1] > 0 and (cartes[1] - 1) % 13 == (cartes[2] - 1) % 13
end

-- ------------------------------------------------------------ places
local prete
function V.TableBJ(i)
    if not prete then
        prete = {}
        for k, t in ipairs(V.TablesBJ) do
            local a = math.rad(t[4])
            prete[k] = { x = t[1], y = t[2], z = t[3], rot = t[4], c = math.Round(math.cos(a)), s = math.Round(math.sin(a)) }
        end
    end
    return prete[i]
end
-- Repère de la table (joueurs vers +y, banque vers -y) <-> map
function V.MondeTable(i, x, y, z)
    local t = V.TableBJ(i)
    return Vector(t.x + x * t.c - y * t.s, t.y + x * t.s + y * t.c, t.z + z)
end
function V.LocalTable(i, p)
    local t = V.TableBJ(i)
    local dx, dy = p.x - t.x, p.y - t.y
    return dx * t.c + dy * t.s, dy * t.c - dx * t.s, p.z - t.z
end

-- La table de blackjack regardée de près et la place visée ; prise(table, place) dit si elle est occupée.
-- Renvoie table, place (nil = table complète)
function V.TableVisee(ply, prise)
    local p, oeil = ply:GetEyeTrace().HitPos, ply:EyePos()
    if not p or oeil:DistToSqr(p) > 13000 then return end
    for i = 1, #V.TablesBJ do
        local x, y, z = V.LocalTable(i, p)
        if x > -60 and x < 60 and y > -26 and y < 52 and z > -2 and z < 72 then
            -- un tabouret visé en plein : lui ; sinon le plus proche du joueur
            local jx, jy = V.LocalTable(i, oeil)
            local mieux, place
            for k, q in ipairs(V.PlacesBJ) do
                if not prise(i, k) then
                    local d = math.sqrt((q[2] - jx) ^ 2 + (q[3] - jy) ^ 2)
                    if (q[2] - x) ^ 2 + (q[3] - y) ^ 2 < 180 then d = d - 1000 end
                    if not mieux or d < mieux then mieux, place = d, k end
                end
            end
            return i, place
        end
    end
end

