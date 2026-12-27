-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/sh_machines.lua
--[[
    Machines à sous : règles communes au serveur et au joueur.
    Le serveur tire un arrêt par rouleau et n'envoie que ces arrêts : le gain et l'image en sortent par le même calcul (V.Evaluer),
    donc ce qu'on voit sur les rouleaux est toujours ce qui est payé.
    Bandes, gains et places : sh_machines_liste.lua (écrit par _outils/casino/jeux_gains.py).
]]
AddCSLuaFile()
local V = SunsetCasinoBati

-- ------------------------------------------------------------ réglages
V.Mises = { 100, 200, 300, 400, 500 }
V.Portee = 105 -- distance pour s'asseoir (u)

-- Net "SunsetCasino.Machine", du serveur vers les joueurs du casino
V.OP_ASSIS, V.OP_TOUR, V.OP_LEVE, V.OP_REFUS = 0, 1, 2, 3

-- Une machine en nombres : type, position, cosinus et sinus de sa direction
local prete
function V.Machine(i)
    if not prete then
        prete = {}
        for k, m in ipairs(V.Machines) do
            local a = math.rad(m[5])
            prete[k] = { type = V.Types[m[1]], x = m[2], y = m[3], z = m[4], c = math.Round(math.cos(a)), s = math.Round(math.sin(a)), rot = m[5] }
        end
    end
    return prete[i]
end

-- Repère de la machine (x vers la gauche du joueur, y vers lui, z vers le haut) <-> map
function V.MondeMachine(i, x, y, z)
    local m = V.Machine(i)
    return Vector(m.x + x * m.c - y * m.s, m.y + x * m.s + y * m.c, m.z + z)
end
function V.LocalMachine(i, p)
    local m = V.Machine(i)
    local dx, dy = p.x - m.x, p.y - m.y
    return dx * m.c + dy * m.s, dy * m.c - dx * m.s, p.z - m.z
end

-- La machine que le joueur regarde de près (elle ou son tabouret), ou nil
function V.MachineVisee(ply)
    local tr = ply:GetEyeTrace()
    local p = tr.HitPos
    if not p or ply:EyePos():DistToSqr(p) > V.Portee * V.Portee then return end
    for i = 1, #V.Machines do
        local x, y, z = V.LocalMachine(i, p)
        if x > -16.4 and x < 16.4 and y > -16 and y < 44 and z > -2 and z < 98 then return i end
    end
end

-- Symbole d'un rouleau : arrêt du tirage (1 à V.Arrets), ligne de la vitre (0 = celle de l'arrêt)
function V.Symbole(t, arret, ligne)
    return t.bande[(arret - 1 + ligne) % V.Arrets + 1]
end

--[[ Gain d'un tirage. Renvoie : combien de fois la mise, les cases gagnantes { [rouleau * 10 + ligne] = true } (ligne 1 en haut)
     et les lignes gagnantes { numéro, combien de symboles, gain, symbole }, la plus petite d'abord.
     Rouleaux : trois symboles pareils au milieu ; les deux premiers pareils = mise rendue.
     Écran : 3, 4 ou 5 symboles pareils depuis la gauche, sur chacune des lignes de V.Lignes. ]]
V.LigneSeule = { 1, 1, 1 }
function V.Evaluer(t, arrets)
    local cases, gagnantes = {}, {}
    if not t.video then
        local a, b, c = V.Symbole(t, arrets[1], 0), V.Symbole(t, arrets[2], 0), V.Symbole(t, arrets[3], 0)
        if a ~= b then return 0, cases, gagnantes end
        cases[11], cases[21] = true, true
        if b ~= c then return 1, cases, { { 1, 2, 1, a } } end
        cases[31] = true
        return t.gains[a], cases, { { 1, 3, t.gains[a], a } }
    end
    local x = 0
    for num, l in ipairs(V.Lignes) do
        local a, n = V.Symbole(t, arrets[1], l[1] - 1), 1
        while n < 5 and V.Symbole(t, arrets[n + 1], l[n + 1] - 1) == a do n = n + 1 end
        local g = t.gains[a][n] or 0
        if g > 0 then
            x = x + g
            gagnantes[#gagnantes + 1] = { num, n, g, a }
            for k = 1, n do cases[k * 10 + l[k]] = true end
        end
    end
    table.sort(gagnantes, function(p, q) return p[3] == q[3] and p[1] < q[1] or p[3] < q[3] end)
    return x, cases, gagnantes
end

--[[ Quand chaque rouleau s'arrête (secondes après le départ), durée du tour (le serveur paie à la fin), et les rouleaux qui se font
     attendre parce qu'un gros gain est encore possible { [rouleau] = true } ]]
V.Attente = .95
function V.Temps(t, arrets)
    local temps, attente, fin = {}, {}, .9
    if t.video then
        fin = .7
        for k = 1, 5 do
            if k > 2 then
                for _, l in ipairs(V.Lignes) do -- deux fois le plus beau symbole, ou trois (quatre) fois un des trois plus beaux
                    local a, n = V.Symbole(t, arrets[1], l[1] - 1), 1
                    while n < k - 1 and V.Symbole(t, arrets[n + 1], l[n + 1] - 1) == a do n = n + 1 end
                    if n == k - 1 and (a == 1 or n > 2 and a <= 3) then attente[k] = true end
                end
            end
            fin = fin + (k == 1 and 0 or .23) + (attente[k] and V.Attente or 0)
            temps[k] = fin
        end
        return temps, fin + .15, attente
    end
    local a = V.Symbole(t, arrets[1], 0)
    if a <= 2 and V.Symbole(t, arrets[2], 0) == a then return { .9, 1.35, 2.8 }, 2.95, { [3] = true } end -- deux gros symboles : le dernier rouleau se fait attendre
    return { .9, 1.35, 1.8 }, 1.95, attente
end

function V.Argent(n)
    return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or n .. " €"
end

