-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/cl_poker.lua
--[[
    Poker, côté joueur : cartes, jetons et bouton du donneur posés sur le tapis, vue de près, choix, sons.
    Le serveur envoie l'état complet de la table ; on le compare au précédent pour faire glisser et retourner les cartes.
    Une carte à 0 est cachée : on ne sait pas laquelle c'est. Une table vide ne coûte rien ; une table qui joue : trois dessins
    (jetons, ombres, cartes) gardés en mémoire entre deux mouvements.
]]
local V = SunsetCasinoBati
local J = V.PK
local NET = "SunsetCasino.Poker"
local PLANCHE = Material("models/sunseteasy/casino/cartes_jeu")
local PLEINE = Material("models/sunseteasy/casino/jetons_jeu") -- la même planche sans transparence : les jetons ont du relief
local DOS, OMBRE, DESSUS, TRANCHE, BLANC, ROND = 52, 53, 54, 60, 66, 67 -- cases de la planche (_outils/casino/jeux_cartes.py)
local LC, HC = 3.6, 5.04 -- cartes des joueurs
local Z, NP, TP = V.TapisZ, #V.PlacesPK, V.TapisPK
local LR, LV, LB = 228, 220, 202 -- lumière de la salle
local sin, cos, rad, floor, min, max = math.sin, math.cos, math.rad, math.floor, math.min, math.max

V.PokerVus = V.PokerVus or {} -- numéro -> { etat, cartes, jetons... }
local B = V.PokerVus
local ecran, iCave, iRelance = nil, 1, 0

local function son(nom, i, fort, hauteur, delai)
    local function jouer() sound.Play("sunseteasy_casino/" .. nom .. ".wav", TP:Monde(i, 0, 0, 40), 60, hauteur or 100, fort) end
    if delai and delai > 0 then timer.Simple(delai, jouer) else jouer() end
end

-- ------------------------------------------------------------ où va chaque chose (repère de la table)
local COTES = {}
for k, q in ipairs(V.PlacesPK) do
    local a = rad(q[5])
    COTES[k] = { x = q[3], y = q[4], dx = sin(a), dy = -cos(a), dir = math.atan2(-cos(a), sin(a)) } -- d, dir : du joueur vers le milieu
end
-- o vers la droite, a vers l'avant, à partir du point q tourné vers q.dx, q.dy
local function point(q, o, a) return q.x + q.dy * o + q.dx * a, q.y - q.dx * o + q.dy * a end
local function lieu(k, o, a) return point(COTES[k], o, a) end -- a vers le milieu de la table, à partir des cartes du joueur k

--[[ Assis, on voit la table derrière ses cartes. Chacun la dessine chez lui : pour lui, ses cartes, les cartes communes et les pots se
     tournent dans son sens et se rapprochent. Debout, et aux deux places de face, les cartes communes sont dans les cadres du feutre.
     x, y : milieu des cartes communes ; l, h : leur taille ; moi : où sont mes cartes
     pot : distance des pots derrière elles ; piles, ecart, g, d : nombre de piles, vide entre deux pots, place libre à gauche et à droite ]]
local FACE = { x = 0, y = 0, dx = 0, dy = -1, dir = -math.pi / 2, l = 4.1, h = 5.74, pot = 7.6, piles = 14, ecart = 1.4, g = -30, d = 30 }
-- place -> x, y, part du sens d'origine gardée par mes cartes, mes jetons avancés de, g, d (table pleine : rien ne se touche)
local REGLAGES = {
    [1] = { -20, -2, .65, 0, -6.4, 16 }, [2] = { -22, -1, 0, 0, -8.9, 16 }, [3] = { -17, -5, .3, 1, -16, 12 },
    [6] = { 18, -5, .3, 0, -12, 16 }, [7] = { 21, -2, .3, 1, -16, 9.5 }, [8] = { 20, -2, .65, 1, -16, 9.8 },
}
local VUES = {}
local function sens(W, dx, dy)
    local n = math.sqrt(dx * dx + dy * dy)
    W.dx, W.dy, W.dir = dx / n, dy / n, math.atan2(dy, dx)
    return W
end
for k, q in ipairs(COTES) do
    local r = REGLAGES[k]
    if r then
        local W = sens({ x = r[1], y = r[2], l = 4.6, h = 6.44, pot = 7.5, piles = 7, ecart = .6, g = r[5], d = r[6] }, r[1] - q.x, r[2] - q.y)
        W.moi = sens({ x = q.x, y = q.y, avance = r[4] }, W.dx * (1 - r[3]) + q.dx * r[3], W.dy * (1 - r[3]) + q.dy * r[3])
        VUES[k] = W
    else
        VUES[k] = FACE
    end
end
local SABOT = { 0, -14.2, -math.pi / 2 } -- devant le bac du croupier

-- ------------------------------------------------------------ mains
local function vivant(P) return P and (P.etat == J.ENJEU or P.etat == J.ATAPIS) end
-- Main d'un joueur avec les cartes sur la table : force, catégorie, rangs, cartes retenues (rien si ses cartes sont cachées)
local function main(N, P)
    if not P or not P.cartes or P.cartes[1] == 0 then return end
    local C = { P.cartes[1], P.cartes[2] }
    for _, c in ipairs(N.commun) do C[#C + 1] = c end
    return V.MainPK(C)
end
-- Nom de la main, calculé une fois par message (chaque message refait les places)
local function nommer(N, P)
    if P.nomMain == nil then
        local _, cat, r = main(N, P)
        P.nomMain, P.cat = cat and V.NomMainPK(cat, r) or false, cat
    end
    return P.nomMain, P.cat
end
-- Cartes retenues par le ou les gagnants d'un abattage (nil si le coup s'est fini sans montrer les cartes)
local function gagnantes(N)
    if N.phase ~= J.FIN or #N.commun < 5 then return end
    local vus, clair = 0, {}
    for k = 1, NP do
        local P = N.places[k]
        if vivant(P) and P.cartes[1] > 0 then
            vus = vus + 1
            if P.gain > 0 then
                local _, _, _, prises = main(N, P)
                for c in pairs(prises) do clair[c] = true end
            end
        end
    end
    return vus > 1 and clair or nil
end

-- ------------------------------------------------------------ cartes en mouvement
local GLISSE, TOURNE = .38, .22
local function ou(o, t) -- position, direction et hauteur d'une carte à l'instant t
    local q = min(1, max(0, (t - o.t0) / o.d))
    local e = 1 - (1 - q) ^ 3
    local tour = (o.h1 - o.h0 + math.pi) % (2 * math.pi) - math.pi
    return o.x0 + (o.x1 - o.x0) * e, o.y0 + (o.y1 - o.y0) * e, o.h0 + tour * e, o.z + sin(q * math.pi) * 1.1
end
local function face(o, t) -- 0 = dos, 1 = face
    if not o.tf then return o.f1 end
    return o.f0 + (o.f1 - o.f0) * min(1, max(0, (t - o.tf) / TOURNE))
end

local function ranger(T, N, t, direct, place) -- place : la mienne, ou nil
    local av, voulu, ordre = T.cartes, {}, {}
    local delai, clair = .05, gagnantes(N) -- à la fin, les cartes qui ne servent pas au gagnant s'assombrissent
    N.montre = clair ~= nil
    N.dessus = N.montre or N.phase == J.ABATTAGE -- cartes retournées : tout le monde regarde la table d'en haut, de face
    local W = not N.dessus and VUES[place] or FACE
    T.vue, T.cotes = W, setmetatable({}, { __index = COTES })
    if W.moi then T.cotes[place] = W.moi end
    local function carte(cle, c, pas, l, h, x, y, dir)
        cle = N.coup .. "_" .. cle
        local o = av[cle]
        if not o then
            o = { c = c, f1 = c > 0 and 1 or 0 }
            if direct then
                o.x0, o.y0, o.h0, o.t0, o.d = x, y, dir, t - 9, .1
            else
                o.x0, o.y0, o.h0, o.t0, o.d, o.f0 = SABOT[1], SABOT[2], SABOT[3], t + delai, GLISSE, 0
                if c > 0 then o.tf = o.t0 + .3 end
                son("carte", T.i, .45, math.random(94, 108), delai)
                delai = delai + pas
            end
        else
            if (o.x1 ~= x or o.y1 ~= y) and t > o.t0 then -- je m'assois ou je me lève : elle se tourne vers moi
                o.x0, o.y0, o.h0 = ou(o, t)
                o.t0, o.d = t, GLISSE
            end
            if o.c ~= c and c > 0 then -- abattage : le joueur retourne ses cartes
                o.c, o.f0, o.f1, o.tf = c, 0, 1, t + delai
                son("carte", T.i, .45, 122, delai)
                delai = delai + .08
            end
        end
        o.x1, o.y1, o.h1, o.l, o.h = x, y, dir, l, h
        o.z, o.sombre = Z + .1, clair ~= nil and not clair[c]
        voulu[cle] = o
        ordre[#ordre + 1] = o
    end
    for n = 1, 2 do
        for j = 1, NP do
            local k = (N.bouton + j - 1) % NP + 1
            local P = N.places[k]
            if vivant(P) then
                local q = T.cotes[k]
                local x, y = point(q, n == 1 and -1.9 or 1.9, 0)
                carte(k .. "_" .. n, P.cartes[n], V.PK_DONNE, LC, HC, x, y, q.dir)
            end
        end
    end
    for n, c in ipairs(N.commun) do
        local x, y = point(W, (n - 3) * 5.4, 0)
        carte("t" .. n, c, V.PK_CARTE, W.l, W.h, x, y, W.dir)
    end
    -- cartes couchées ou finies : rendues au croupier, face cachée
    local sortie = 0
    for cle, o in pairs(av) do
        if not voulu[cle] and not direct then
            local f = face(o, t)
            o.x0, o.y0, o.h0 = ou(o, t)
            o.x1, o.y1, o.h1 = SABOT[1], SABOT[2], SABOT[3]
            o.t0, o.d, o.f0, o.f1, o.tf, o.part, o.sombre = t + sortie, .35, f, 0, t + sortie, t + sortie + .35, false
            sortie = sortie + .015
            ordre[#ordre + 1] = o
        end
    end
    if sortie > 0 then son("carte", T.i, .4, 80) end
    for _, o in ipairs(T.ordre) do -- une carte déjà en route vers le croupier va au bout
        if o.part and t < o.part and not table.HasValue(ordre, o) then ordre[#ordre + 1] = o end
    end
    T.cartes, T.ordre, T.fige = voulu, ordre, false
    T.fin = t
    for _, o in ipairs(ordre) do T.fin = max(T.fin, o.t0 + o.d, (o.tf or 0) + TOURNE) end
end

-- ------------------------------------------------------------ dessin
local tc, ts, tx, ty, tz -- la table en cours de dessin
local function surTable(i)
    local t = TP[i]
    tc, ts, tx, ty, tz = t.c, t.s, t.x, t.y, t.z
end
local function monde(x, y, z) return Vector(tx + x * tc - y * ts, ty + x * ts + y * tc, tz + z) end
local function uv(k, u, v) return (k % 16 * 128 + 2 + u * 124) / 2048, (floor(k / 16) * 204 + 2 + v * 200) / 1024 end

-- Rectangle posé à plat, son haut tourné vers la direction h ; leve = hauteur du bord droit (carte qu'on retourne)
local function plat(S, x, y, z, h, l, ht, k, r, g, b, a, leve)
    local fx, fy = cos(h) * ht / 2, sin(h) * ht / 2
    local rx, ry = sin(h) * l / 2, -cos(h) * l / 2
    local zd = z + (leve or 0)
    local u0, v0 = uv(k, 0, 0)
    local u1, v1 = uv(k, 1, 1)
    S(monde(x + fx - rx, y + fy - ry, z), u0, v0, r, g, b, a)
    S(monde(x + fx + rx, y + fy + ry, zd), u1, v0, r, g, b, a)
    S(monde(x - fx + rx, y - fy + ry, zd), u1, v1, r, g, b, a)
    S(monde(x - fx - rx, y - fy - ry, z), u0, v1, r, g, b, a)
end

local function visible(o, t) return t >= o.t0 and (not o.part or t < o.part) end
local function cartes(T, t, S)
    for _, o in ipairs(T.ordre) do
        if visible(o, t) then
            local x, y, h, z = ou(o, t)
            local f = face(o, t)
            local c, s = math.abs(cos(f * math.pi)), sin(f * math.pi)
            local e = o.sombre and t > (o.tf or 0) + TOURNE and .36 or 1
            plat(S, x, y, z - .03, h, o.l * 1.5 * max(.3, c), o.h * 1.36, OMBRE, 0, 0, 0, 120)
            plat(S, x, y, z, h, o.l * max(.04, c), o.h, f > .5 and o.c > 0 and o.c - 1 or DOS, LR * e, LV * e, LB * e, 255, o.l * s)
        end
    end
end

-- Jetons empilés de z0 à z1 ; n = leur nombre ; genre = case de la planche, nil = jeton uni de couleur C
local R = 1.5
local function rouleau(S, x, y, z0, z1, n, genre, C)
    for j = 0, 15 do
        local a, b = rad(j * 22.5), rad(j * 22.5 + 22.5)
        local u0, v0 = uv(genre and TRANCHE + genre or BLANC, j % 8 / 8, 0)
        local u1, v1 = uv(genre and TRANCHE + genre or BLANC, (j % 8 + 1) / 8, n / 8)
        local f = .72 + .28 * cos(a + .2 - 1.2)
        local r, g, k = LR * f, LV * f, LB * f
        if not genre then r, g, k = r * C[1] / 255, g * C[2] / 255, k * C[3] / 255 end
        local xa, ya, xb, yb = x + R * cos(a), y + R * sin(a), x + R * cos(b), y + R * sin(b)
        S(monde(xa, ya, z1), u0, v0, r, g, k, 255)
        S(monde(xb, yb, z1), u1, v0, r, g, k, 255)
        S(monde(xb, yb, z0), u1, v1, r, g, k, 255)
        S(monde(xa, ya, z0), u0, v1, r, g, k, 255)
    end
end
local FACES = {}
for j = 1, 13, 2 do FACES[#FACES + 1] = { 0, j, j + 1, j + 2 } end
local function dessus(S, x, y, z, genre, h, C) -- h : le haut du chiffre
    local r, g, b = LR, LV, LB
    if not genre then r, g, b = r * C[1] / 255, g * C[2] / 255, b * C[3] / 255 end
    for _, f in ipairs(FACES) do
        for _, j in ipairs(f) do
            local a = rad(j * 22.5)
            local u, v = uv(genre and DESSUS + genre or BLANC, .5 + .47 * sin(h - a), .5 - .47 * cos(h - a))
            S(monde(x + R * cos(a), y + R * sin(a), z), u, v, r, g, b, 255)
        end
    end
end

-- Range un montant en colonnes de 8 jetons au plus : { { { genre, nombre }, ... }, ... } ; on n'en montre pas plus de nb
local function colonnes(montant, nb)
    local L, reste = {}, 0
    for _, q in ipairs(V.Jetons) do
        local n = floor(montant / q[1])
        montant = montant - n * q[1]
        while n > 0 do
            if reste == 0 then
                if #L == nb then return L end
                L[#L + 1], reste = {}, 8
            end
            local m = min(n, reste)
            local C = L[#L]
            C[#C + 1] = { genre = q[2], n = m }
            n, reste = n - m, reste - m
        end
    end
    return L
end
local function ombre(S, x, y) plat(S, x, y, Z + .03, 0, 6, 6, OMBRE, 0, 0, 0, 130) end
local function colonne(S, dessous, x, y, C, h)
    if dessous then return ombre(dessous, x, y) end
    local z = Z + .03
    for n, q in ipairs(C) do
        local z1 = z + q.n * .34
        rouleau(S, x, y, z, z1, q.n, q.genre)
        z = z1
        if n == #C then dessus(S, x, y, z, q.genre, h) end
    end
end

-- Bouton du donneur : jeton blanc marqué d'un D
local OS = { 255, 250, 236 }
local TRAITS = { { -.42, 0, .24, 1.3 }, { -.1, .54, .62, .22 }, { -.1, -.54, .62, .22 }, { .37, 0, .24, .74 }, { .2, .42, .24, .24 }, { .2, -.42, .24, .24 } } -- droite, haut, largeur, hauteur
local function bouton(S, dessous, q)
    local x, y = point(q, 4.4, 4.2)
    if dessous then return ombre(dessous, x, y) end
    local h = q.dir
    rouleau(S, x, y, Z + .03, Z + .5, 1, nil, OS)
    dessus(S, x, y, Z + .5, nil, h, OS)
    for _, q in ipairs(TRAITS) do
        plat(S, x + sin(h) * q[1] + cos(h) * q[2], y - cos(h) * q[1] + sin(h) * q[2], Z + .54, h, q[3], q[4], BLANC, 40, 12, 18, 255)
    end
end

local MISE, TAS = { 0, -3.1 }, { { -5.4, 1.6 }, { -5.4, -1.6 }, { -8.5, 1.6 }, { -8.5, -1.6 } }
-- S : jetons ; dessous : ombres des piles et rond allumé (l'un ou l'autre est nil)
local function jetons(T, S, dessous)
    local N = T.etat
    for k = 1, NP do
        local P = N.places[k]
        if P then
            local q = T.cotes[k]
            local h = q.dir
            if dessous and N.tour == k then -- le rond de celui qui parle s'allume
                plat(dessous, q.x, q.y, Z + .05, 0, 10.4, 10.4, ROND, 255, 205, 95, 255)
            end
            for n, C in ipairs(colonnes(P.tapis - P.gain, #TAS)) do
                local x, y = point(q, TAS[n][1], TAS[n][2] + (q.avance or 0))
                colonne(S, dessous, x, y, C, h)
            end
            for n, C in ipairs(colonnes(P.mise + P.gain, #MISE)) do
                local x, y = point(q, MISE[n], 4.8)
                colonne(S, dessous, x, y, C, h)
            end
        end
    end
    if N.phase >= J.JEU and N.bouton > 0 then bouton(S, dessous, T.cotes[N.bouton]) end
    -- pots côte à côte, derrière les cartes communes
    local W, L = T.vue, {}
    local large = -W.ecart
    for n, m in ipairs(N.pots) do
        L[n] = colonnes(m, max(1, min(4, floor(W.piles / #N.pots))))
        large = large + #L[n] * 3.1 + W.ecart
    end
    local o = max(W.g - 1.55, min(W.d + 1.55 - large, -large / 2))
    T.lieuxPots = {}
    for n, K in ipairs(L) do
        local haut = 0
        for _, q in ipairs(K[1] or {}) do haut = haut + q.n * .34 end
        T.lieuxPots[n] = { o + #K * 1.55, haut } -- milieu, hauteur
        for _, C in ipairs(K) do
            local x, y = point(W, o + 1.55, W.pot)
            colonne(S, dessous, x, y, C, W.dir)
            o = o + 3.1
        end
        o = o + W.ecart
    end
end

-- Garde un dessin immobile en mémoire
local function figer(ancien, remplir)
    if ancien then ancien:Destroy() end
    local t, q = {}, {}
    remplir(function(p, u, v, r, g, b, a)
        q[#q + 1] = { pos = p, u = u, v = v, color = Color(r, g, b, a) }
        if #q == 4 then
            for _, k in ipairs({ 1, 2, 3, 1, 3, 4 }) do t[#t + 1] = q[k] end
            q = {}
        end
    end)
    if #t == 0 then return end
    local m = Mesh()
    m:BuildFromTriangles(t)
    return m
end
local function direct(p, u, v, r, g, b, a)
    mesh.Position(p)
    mesh.TexCoord(0, u, v)
    mesh.Color(r, g, b, a)
    mesh.AdvanceVertex()
end

-- Appelé par le morceau du décor qui porte les tables ("jeuxtables")
function V.DessinsTables.poker()
    if not next(B) then return end
    local oeil, t = EyePos(), CurTime()
    for i, T in pairs(B) do
        local q = TP[i]
        if (oeil.x - q.x) ^ 2 + (oeil.y - q.y) ^ 2 < 810000 then
            surTable(i)
            if T.jetonsVieux then
                T.jetonsVieux = nil
                T.mJetons = figer(T.mJetons, function(S) jetons(T, S) end)
                T.mOmbres = figer(T.mOmbres, function(S) jetons(T, nil, S) end)
            end
            if T.mJetons then
                render.SetMaterial(PLEINE)
                T.mJetons:Draw()
            end
            render.SetMaterial(PLANCHE)
            if T.mOmbres then T.mOmbres:Draw() end
            if t < T.fin then
                T.fige = false
                local n = 0
                for _, o in ipairs(T.ordre) do if visible(o, t) then n = n + 2 end end
                if n > 0 then
                    mesh.Begin(MATERIAL_QUADS, n)
                        cartes(T, t, direct)
                    mesh.End()
                end
            else
                if not T.fige then
                    T.fige = true
                    T.mCartes = figer(T.mCartes, function(S) cartes(T, t, S) end)
                end
                if T.mCartes then T.mCartes:Draw() end
            end
        end
    end
end

-- ------------------------------------------------------------ messages du serveur
local ouvrir
local function oublier(i)
    for _, m in ipairs({ "mJetons", "mOmbres", "mCartes" }) do
        if B[i][m] then B[i][m]:Destroy() end
    end
    B[i] = nil
end
-- Une table occupée donne des nouvelles toutes les 3 s ; sans nouvelles (on est parti loin), on l'oublie
timer.Create("SunsetCasinoBati.Poker", 4, 0, function()
    for i, T in pairs(B) do
        if CurTime() - T.vu > 12 then oublier(i) end
    end
end)
local function maPlace(N)
    for k = 1, NP do
        local P = N.places[k]
        if P and P.assis and P.ply == LocalPlayer() then return k, P end
    end
end
local function choix(N, k) return V.ChoixPK(N.places, k, N.haut, N.relance) end
local function nom(P) return IsValid(P.ply) and P.ply:Nick() or "Un joueur parti" end

net.Receive(NET, function()
    local i = net.ReadUInt(2)
    if i == 0 then
        if net.ReadUInt(2) == 1 then
            notification.AddLegacy("Cette table est complète.", NOTIFY_ERROR, 3)
        elseif IsValid(ecran) then
            ecran.refus = RealTime()
        end
        return
    end
    local N = { commun = {}, pots = {}, places = {} }
    N.phase, N.coup, N.bouton, N.tour = net.ReadUInt(3), net.ReadUInt(8), net.ReadUInt(4), net.ReadUInt(4)
    N.fin, N.haut, N.relance = net.ReadFloat(), net.ReadUInt(32), net.ReadUInt(32)
    for k = 1, net.ReadUInt(3) do N.commun[k] = net.ReadUInt(6) end
    for k = 1, net.ReadUInt(4) do N.pots[k] = net.ReadUInt(32) end
    local cle = { N.phase, N.coup, N.bouton, N.tour, floor(N.fin * 10), N.haut, N.relance, table.concat(N.commun, "."), table.concat(N.pots, ".") }
    for k = 1, NP do
        if net.ReadBool() then
            local P = { ply = net.ReadEntity(), assis = net.ReadBool(), etat = net.ReadUInt(2) }
            P.tapis, P.mise, P.gain = net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(32)
            P.dit, P.libre = net.ReadUInt(3), net.ReadBool()
            if P.etat ~= J.DEHORS then
                local a = net.ReadUInt(6)
                P.cartes = { a, net.ReadUInt(6) }
            end
            cle[#cle + 1] = table.concat({ k, tostring(P.ply), tostring(P.assis), P.etat, P.tapis, P.mise, P.gain, P.dit, tostring(P.libre), P.cartes and table.concat(P.cartes, ".") or "" }, "/")
            N.places[k] = P
        end
    end
    cle = table.concat(cle, "|")
    local t, T = CurTime(), B[i]
    if not T then
        T = { i = i, cartes = {}, ordre = {}, fin = 0 }
        B[i] = T
    end
    local neuf = not T.vu or t - T.vu > 8 -- on arrive : tout est déjà posé
    T.vu = t
    local k, P = maPlace(N)
    if cle ~= T.cle or neuf then
        local A = T.etat
        ranger(T, N, t, neuf, k)
        T.etat, T.cle, T.jetonsVieux = N, cle, true
        if A and not neuf then
            local mises = N.pots[1] ~= nil and N.pots[1] ~= A.pots[1]
            for j = 1, NP do
                local X, Y = A.places[j], N.places[j]
                if X and Y and Y.ply == X.ply then
                    if Y.mise > X.mise or Y.tapis - Y.gain > X.tapis and N.phase <= J.DEPART then mises = true end
                    if Y.dit == J.PAROLE and X.dit ~= Y.dit then son("bouton", i, .35, 70) end -- deux doigts sur le tapis
                end
            end
            if N.phase == J.FIN and A.phase ~= J.FIN then
                if P and P.gain > 0 then
                    local x, gagnants = P.gain / V.ReglesPK[i].grosse, 0 -- en grosses blindes
                    for j = 1, NP do
                        if N.places[j] and N.places[j].gain > 0 then gagnants = gagnants + 1 end
                    end
                    T.bilan = { coup = N.coup, depuis = RealTime(), montant = P.gain, duree = V.DureeGain(x / 4), beau = x >= 40,
                        mention = (x >= 100 and "Énorme pot !" or x >= 40 and "Superbe pot !" or gagnants > 1 and "Pot partagé" or "Gagné !") .. "   "
                            .. (N.montre and nommer(N, P) or "Les autres se sont couchés") }
                    if IsValid(ecran) then V.Fete(ecran, x / 5, x >= 40) end
                    son(x >= 20 and "gain_moyen" or "gain_petit", i, .8)
                else
                    mises = true
                end
            end
            if mises then son("jetons", i, .6, math.random(96, 106)) end
            if k and N.tour == k and A.tour ~= k then surface.PlaySound("sunseteasy_casino/piece.wav") end
        end
        if k and N.tour == k and (not A or A.tour ~= k) then
            local _, mini = choix(N, k)
            iRelance = mini or 0
        end
    end
    if k and not IsValid(ecran) then ouvrir(i, k) end
    if not next(N.places) and t > T.fin and #T.ordre == 0 then oublier(i) end -- plus personne : on oublie la table
end)

-- ------------------------------------------------------------ vue de près
local BAS, HAUT = Material("vgui/gradient-d"), Material("vgui/gradient-u")
local DIT = { [J.SUIT] = "Suit", [J.RELANCE] = "Mise", [J.TAPIS] = "Tapis" }

local function demander(op, n)
    if RealTime() < (ecran.prochain or 0) then return end
    ecran.prochain = RealTime() + .2
    net.Start(NET)
    net.WriteUInt(op, 2)
    net.WriteUInt(n or 0, 32)
    net.SendToServer()
end
local function bruit() surface.PlaySound("sunseteasy_casino/bouton.wav") end

local function peutCaver(i, N, P) -- entre deux coups seulement
    local C = V.ReglesPK[i].caves
    return (N.phase < J.JEU or N.phase == J.FIN or P.etat == J.DEHORS) and P.tapis < C[#C]
end
-- On choisit sa cave : sans jetons, ou après R
local function choisitCave(i, N, P) return peutCaver(i, N, P) and (P.tapis == 0 or ecran.cave) end
local function reglerCave(i, P, n) -- on ne fait que compléter
    local C = V.ReglesPK[i].caves
    n = math.Clamp(n, 1, #C)
    while C[n] <= P.tapis and n < #C do n = n + 1 end
    return n
end
local function pot(N)
    local n = 0
    for _, m in ipairs(N.pots) do n = n + m end
    for _, P in pairs(N.places) do n = n + P.mise end
    return n
end
-- Relance : multiple de la petite blinde, entre le minimum et le tapis
local function arrondir(i, n, mini, maxi)
    local u = V.ReglesPK[i].petite
    return math.Clamp(floor(n / u + .5) * u, mini, maxi)
end
local function cran(T, k, n) -- molette, flèches, - et +
    local i, N = T.i, T.etat
    local P = N.places[k]
    if choisitCave(i, N, P) then
        local avant = reglerCave(i, P, iCave)
        iCave = reglerCave(i, P, avant + n)
        if iCave ~= avant then bruit() end
    elseif N.tour == k and N.phase == J.JEU then
        local _, mini, maxi = choix(N, k)
        if not mini then return end
        local m = arrondir(i, iRelance + n * V.ReglesPK[i].grosse, mini, maxi)
        if m ~= iRelance then bruit() end
        iRelance = m
    end
end

-- Ce que je peux faire maintenant : { touche, texte, code, action }, puis les réglages de la relance (5e valeur : choisi)
local function boutons(T, k)
    local i, N, L, M = T.i, T.etat, {}, {}
    local P = N.places[k]
    if choisitCave(i, N, P) then
        iCave = reglerCave(i, P, iCave)
        L[1] = { "-", nil, nil, function() cran(T, k, -1) end }
        L[2] = { "+", nil, nil, function() cran(T, k, 1) end }
        L[3] = { "ESPACE", P.tapis == 0 and "Prendre ces jetons" or "Compléter", KEY_SPACE, function()
            demander(J.CAVER, iCave)
            ecran.cave = nil
        end }
    elseif N.phase == J.JEU and N.tour == k then
        local payer, mini, maxi = choix(N, k)
        if payer > 0 then L[1] = { "1", "Se coucher", KEY_1, function() demander(J.COUCHER) end } end
        L[#L + 1] = { "2", payer == 0 and "Parole" or (payer == P.tapis and "Tapis " or "Suivre ") .. V.Argent(payer), KEY_2, function() demander(J.SUIVRE, payer) end }
        if mini then
            iRelance = math.Clamp(iRelance, mini, maxi)
            local n = iRelance
            local tout = maxi == P.mise + P.tapis -- sinon la limite de la table arrête la mise avant
            L[#L + 1] = { "3", (n == maxi and tout and "Tapis " or N.haut == 0 and "Miser " or "Relancer à ") .. V.Argent(n), KEY_3, function() demander(J.RELANCER, n) end }
            if mini < maxi then
                M[1] = { "-", nil, nil, function() cran(T, k, -1) end }
                M[2] = { "+", nil, nil, function() cran(T, k, 1) end }
                local total = pot(N) + payer
                for j, q in ipairs({ { "Demi-pot", KEY_4, N.haut + total / 2 }, { "Pot", KEY_5, N.haut + total }, { tout and "Tapis" or "Maximum", KEY_6, maxi } }) do
                    local m = arrondir(i, q[3], mini, maxi)
                    M[#M + 1] = { tostring(j + 3), q[1], q[2], function()
                        iRelance = m
                        bruit()
                    end, n == m }
                end
            end
        end
    end
    return L, M
end

function ouvrir(i, place)
    iCave = 1
    -- assis derrière ses cartes, les yeux vers le milieu de la table
    local q, W = COTES[place], VUES[place]
    local cx, cy, vx, vy = q.x * .7, q.y + 16, q.x * .5, q.y - 11 -- de face : un peu tourné vers les cartes communes
    if W.moi then
        local dx, dy = (W.dx + W.moi.dx) / 2, (W.dy + W.moi.dy) / 2
        cx, cy, vx, vy = q.x - dx * 16, q.y - dy * 16, q.x + dx * 11, q.y + dy * 11
    end
    local fov = math.deg(2 * math.atan(math.tan(rad(31.3)) * max(1, 16 / 9 / (ScrW() / ScrH())))) -- écran 4/3 : on voit quand même les deux bouts
    local ASSIS = { TP:Monde(i, cx, cy, Z + 25), TP:Monde(i, vx, vy, Z) }
    local hx, hy = max(-5, min(5, q.x * .4)), 34.6 -- d'en haut, quand les cartes se retournent
    local EN_HAUT = { TP:Monde(i, hx, hy, Z + 64), TP:Monde(i, hx * .3, 1, Z) }
    local p = V.OuvrirVue(ASSIS[1], ASSIS[2], fov, function(ply)
        local x, y, z = TP:Local(i, ply:GetPos()) -- trop près de la caméra
        return (x - cx) ^ 2 + (y - cy) ^ 2 < 620 and z > -40 and z < 90
    end)
    ecran = p
    local autour = {} -- les places, de la plus proche à la plus loin
    for j, c in ipairs(COTES) do
        autour[#autour + 1] = { j = j, loin = math.sqrt((c.x - cx) ^ 2 + (c.y - cy) ^ 2) }
    end
    table.sort(autour, function(a, b) return a.loin < b.loin end)

    function p:Think()
        local T = B[i]
        local k, P
        if T and T.etat then k, P = maPlace(T.etat) end
        if not k or (RealTime() > self.depuis + 2 and not LocalPlayer():InVehicle()) then return self:Remove() end
        if not peutCaver(i, T.etat, P) then self.cave = nil end
        if T.etat.dessus ~= (self.leve or false) then
            self.leve = T.etat.dessus
            local C = self.leve and EN_HAUT or ASSIS
            self:Aller(C[1], C[2], fov, .9)
        end
        local L, M = boutons(T, k)
        for _, G in ipairs({ L, M }) do
            for _, c in ipairs(G) do
                if c[3] and self:Appui(c[3]) then return c[4]() end
            end
        end
        if self:Appui(KEY_LEFT) then cran(T, k, -1) end
        if self:Appui(KEY_RIGHT) then cran(T, k, 1) end
        if self:Appui(KEY_R) and P.tapis > 0 and peutCaver(i, T.etat, P) then self.cave = not self.cave end
    end
    function p:OnMouseWheeled(s)
        local T = B[i]
        local k = T and T.etat and maPlace(T.etat)
        if k then cran(T, k, s) end
        return true
    end
    function p:OnMousePressed(b) if b == MOUSE_LEFT and self.survol then self.survol() end end

    function p:Paint(l, h)
        local E, T = Sunset and Sunset.Epure, B[i]
        local k = T and T.etat and maPlace(T.etat)
        if not E or not k then return end
        local N, t = T.etat, CurTime()
        local P = N.places[k]
        local vis = min(1, (RealTime() - self.depuis) / .6)
        local grand, moyen, petit = Sunset:CreateFont("Bold", 26), Sunset:CreateFont("Bold", 18), Sunset:CreateFont("Bold", 14)
        surface.SetDrawColor(6, 5, 12, 235 * vis)
        surface.SetMaterial(BAS)
        surface.DrawTexturedRect(0, floor(h * .72), l, h - floor(h * .72))
        surface.SetDrawColor(6, 5, 12, 130 * vis)
        surface.SetMaterial(HAUT)
        surface.DrawTexturedRect(0, 0, l, floor(h * .2))
        local function ici(x, y, z) -- nil derrière la caméra
            local m = TP:Monde(i, x, y, z)
            return (m - self.vers):Dot(self.cible - self.vers) > 0 and m:ToScreen() or nil
        end
        local pose = t >= T.fin -- plus rien ne bouge : on peut nommer les mains

        -- ce que chacun vient de faire : devant ses cartes, ou sous son nom quand c'est trop loin pour se voir
        local function geste(Q)
            if Q.gain > 0 then return "+ " .. V.Argent(Q.mise + Q.gain), E.cVert end
            if Q.dit == J.PAROLE then return "Parole", E.cGris end
            if Q.mise > 0 then return (DIT[Q.dit] and DIT[Q.dit] .. " " or "") .. V.Argent(Q.mise), E.cTexte end
        end
        local dits = {}
        for j = 1, NP do
            local Q = N.places[j]
            local txt, c = nil, nil
            if Q then txt, c = geste(Q) end
            if txt then
                local x, y = point(T.cotes[j], 0, 8)
                local s = ici(x, y, Z + .2)
                if s and s.y > h * .11 and s.x > E.U(40) and s.x < l - E.U(40) then E.Texte(txt, petit, s.x, s.y, c, TEXT_ALIGN_CENTER, nil, vis)
                else dits[j] = { txt, c } end
            end
        end
        -- autour de la table : nom, jetons, main. Un nom qui en couvrirait un plus proche se décale vers le bord
        local poses = {}
        local function libre(x, y)
            if x < E.U(60) or x > l - E.U(60) then return false end
            for _, q in ipairs(poses) do
                if math.abs(q[1] - x) < E.U(116) and math.abs(q[2] - y) < E.U(self.leve and 66 or 50) then return false end
            end
            return true
        end
        for _, c in ipairs(autour) do
            local j = c.j
            local Q = (j ~= k or self.leve) and N.places[j] -- ma place : seulement d'en haut
            local pres = c.loin < 48 and not self.leve -- tout près : au bord de ses cartes ; plus loin : au-dessus de son bord de table
            local x, y = lieu(j, 0, pres and -5 or -11.5)
            local s = Q and ici(x, y, pres and Z or Z + 5)
            if s then
                local sx, sy = math.Clamp(s.x, E.U(110), l - E.U(110)), math.Clamp(s.y, h * .125, h * .8)
                local bord = sx < l / 2 and -E.U(118) or E.U(118)
                for _, d in ipairs({ { 0, 0 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 1, 1 }, { -1, 1 }, { 2, 0 }, { -2, 0 }, { 0, 2 } }) do
                    if libre(sx + d[1] * bord, sy + d[2] * E.U(52)) then
                        sx, sy = sx + d[1] * bord, sy + d[2] * E.U(52)
                        break
                    end
                end
                poses[#poses + 1] = { sx, sy }
                local parle = N.tour == j
                local txt, coul = V.Argent(Q.tapis), E.cTexte
                if Q.etat == J.COUCHE then txt, coul = "Couché", E.cGris
                elseif Q.etat == J.ATAPIS and Q.tapis == 0 then txt, coul = "À tapis", E.cAmbre
                elseif Q.tapis == 0 then txt, coul = "Sans jetons", E.cGris end
                E.Texte(j == k and "Toi" or nom(Q), petit, sx, sy - E.U(9), (parle or j == k) and E.cOr or E.cGris, TEXT_ALIGN_CENTER, nil, vis)
                E.Texte(txt, moyen, sx, sy + E.U(9), coul, TEXT_ALIGN_CENTER, nil, vis)
                if parle then
                    local f = math.Clamp((N.fin - t) / V.PK_TOUR, 0, 1)
                    E.Barre(sx - E.U(38), sy + E.U(23), E.U(76), max(2, E.U(3)), f, f < .3 and E.cRouge or E.cOr, vis)
                else
                    -- cartes retournées : le nom de sa main
                    local main_ = pose and N.phase >= J.ABATTAGE and vivant(Q) and nommer(N, Q)
                    local d = dits[j]
                    if main_ then d = { main_, Q.gain > 0 and E.cVert or E.cTexte } end
                    if d then E.Texte(d[1], petit, sx, sy + E.U(26), d[2], TEXT_ALIGN_CENTER, nil, vis) end
                end
            end
        end
        for n, m in ipairs(N.pots) do
            local q = T.lieuxPots and T.lieuxPots[n] or { 0, 0 }
            local x, y = point(T.vue, q[1], T.vue.pot + 1.5)
            local s = ici(x, y, Z + q[2])
            if s then E.Texte((#N.pots == 1 and "Pot " or "") .. V.Argent(m), #N.pots == 1 and moyen or petit, s.x, s.y - E.U(12), E.cOr, TEXT_ALIGN_CENTER, nil, vis) end
        end

        -- ce qui se passe
        local titre, sous, c = nil, nil, E.cTexte
        if N.phase == J.FIN then
            local n, X = 0, nil
            for j = 1, NP do
                local Q = N.places[j]
                if Q and Q.gain > 0 then
                    n = n + 1
                    if not X or Q.gain > X.gain then X = Q end
                end
            end
            local G = P.gain > 0 and T.bilan
            if G and G.coup == N.coup then
                V.DessinGain(self, G, l, h, h * .2, function(f) son("compte", i, .35, 100 + 70 * f) end)
            elseif X then
                titre = n > 1 and "Pot partagé" or (X == P and "Tu gagnes " or nom(X) .. " gagne ") .. V.Argent(X.gain)
                if N.montre and n == 1 then sous = nommer(N, X) end
            end
        elseif choisitCave(i, N, P) then titre = P.tapis == 0 and "Choisis tes jetons" or "Complète tes jetons"
        elseif N.phase == J.LIBRE then titre = "En attente d'un autre joueur"
        elseif N.phase == J.DEPART then titre = "Prochain coup dans " .. max(1, math.ceil(N.fin - t)) .. " s"
        elseif N.phase == J.ABATTAGE then titre = "Abattage"
        elseif N.tour == k then titre, c = "À toi de parler", E.cOr
        elseif P.etat == J.DEHORS then titre = "Tu joues au prochain coup"
        elseif N.tour > 0 and N.places[N.tour] then titre = "Au tour de " .. nom(N.places[N.tour]) end
        V.DessinFete(self, l, h)
        if titre then E.Texte(titre, Sunset:CreateFont("Bold", 28), l / 2, floor(h * .075), c, TEXT_ALIGN_CENTER, nil, vis) end
        if sous then E.Texte(sous, Sunset:CreateFont("Bold", 20), l / 2, floor(h * .075) + E.U(30), E.cTexte, TEXT_ALIGN_CENTER, nil, vis) end

        -- mes choix, en bas
        self.survol = nil
        local mx, my = gui.MouseX(), gui.MouseY()
        local function rangee(L, y, taille, police, ecart)
            local large = -ecart
            for _, q in ipairs(L) do
                q.l = E.LargeurTouche(q[1], taille) + (q[2] and E.U(8) + E.Largeur(q[2], police) or 0)
                large = large + q.l + ecart
            end
            local x = l / 2 - large / 2
            for _, q in ipairs(L) do
                local dessus = mx > x - ecart / 2 and mx < x + q.l + ecart / 2 and my > y - E.U(taille * 1.3) and my < y + E.U(taille * 1.3)
                if dessus then self.survol = q[4] end
                local lt = E.Touche(x, y, q[1], taille, vis)
                if q[2] then E.Texte(q[2], police, x + lt + E.U(8), y, (dessus or q[5]) and E.cOr or E.cTexte, nil, nil, vis) end
                x = x + q.l + ecart
            end
        end
        local y = floor(h * .927)
        local L, M = boutons(T, k)
        rangee(L, y, 17, Sunset:CreateFont("Bold", 20), E.U(30))
        rangee(M, floor(h * .955), 11, petit, E.U(18))
        if choisitCave(i, N, P) then
            local R2 = V.ReglesPK[i]
            local rouge = self.refus and RealTime() - self.refus < 2
            E.Texte(rouge and "Pas assez d'argent" or V.Argent(R2.caves[iCave]), grand, l / 2, y - E.U(44), rouge and E.cRouge or E.cOr, TEXT_ALIGN_CENTER, nil, vis)
            E.Texte("Blindes " .. V.Argent(R2.petite) .. " / " .. V.Argent(R2.grosse) .. ", " .. V.Argent(V.PK_MAX) .. " maximum par tour", petit, l / 2, y - E.U(72), E.cGris, TEXT_ALIGN_CENTER, nil, vis)
        else -- mes jetons et ma main, sous mes cartes
            if pose or not P.cartes or P.etat == J.COUCHE then
                local main_, cat = nommer(N, P)
                self.main = P.etat == J.COUCHE and "Couché" or main_ and (cat > 0 or #N.commun > 0) and main_ or nil
            end
            local moi = N.tour == k
            E.Texte(V.Argent(P.tapis) .. (self.main and "   " .. self.main or ""), moyen, l / 2, floor(h * .886), P.etat == J.COUCHE and E.cGris or E.cTexte, TEXT_ALIGN_CENTER, nil, vis)
            if moi then
                local f = math.Clamp((N.fin - t) / V.PK_TOUR, 0, 1)
                E.Barre(l / 2 - E.U(130), floor(h * .899), E.U(260), max(3, E.U(4)), f, f < .3 and E.cRouge or E.cOr, vis)
            end
        end
        self:SetCursor(self.survol and "hand" or "arrow")
        local bas = { { "E", N.phase == J.JEU and vivant(P) and "Se lever (couche ta main)" or "Se lever" } }
        if choisitCave(i, N, P) then table.insert(bas, 1, { "MOLETTE", "Changer" })
        elseif #M > 0 then table.insert(bas, 1, { "MOLETTE", "Changer la relance" }) end
        if P.tapis > 0 and peutCaver(i, N, P) then table.insert(bas, 1, { "R", self.cave and "Garder mes jetons" or "Recaver" }) end
        local large = -E.U(20)
        for _, q in ipairs(bas) do large = large + E.LargeurTouche(q[1], 12) + E.U(6) + E.Largeur(q[2], petit) + E.U(20) end
        local x = l / 2 - large / 2
        for _, q in ipairs(bas) do
            x = x + E.Touche(x, floor(h * .981), q[1], 12, vis) + E.U(6)
            x = x + E.Texte(q[2], petit, x, floor(h * .981), E.cGris, nil, nil, vis) + E.U(20)
        end
    end
end

function V.Invites.poker(moi)
    local i, k = TP:Visee(moi, function(i, k) return B[i] and B[i].etat and B[i].etat.places[k] ~= nil end)
    if not i then return end
    if not k then return "Table complète", true end
    return "Jouer au poker, blindes " .. V.ReglesPK[i].petite .. " / " .. V.ReglesPK[i].grosse
end

