-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/sh_kart.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LES CASES MYSTÈRES : le mode à pouvoirs. On fonce dans un paquet, on en tire un objet, on s'en sert d'un clic.
-- Éteint par défaut (`ark_luge_kart`). Allumé, les courses gratuites du comptoir se courent avec lui ; une course avec
-- mise reste toujours une course ordinaire. Un lobby le demande pour sa salle (`kart = true`, L.OuvrirSalle).
--
-- Le serveur décide de tout : case prise, objet tiré, coup reçu. Ce qui change la conduite est calculé ici, à
-- l'identique chez le coureur : l'élan part à la touche, et un coup reçu est une fenêtre de temps, rejouée juste même
-- quand elle arrive avec 100 ms de retard.

local L = ARK_LUGE
local max, min, abs, floor = math.max, math.min, math.abs, math.floor

L.Interrupteur("ark_luge_kart", "kart.txt", "1 = les courses de luge gratuites se courent avec les cases mystères, 0 = éteint")
function L.KartPermis() return L.Allume("ark_luge_kart") end

L.KART = {
    PLACES = 36,                -- coureurs par piste : deux pistes à la fois font 72
    FRONT = 8,                  -- luges de front sur la grille
    PAS_FRONT = 84, PAS_RANG = 100,

    PREMIERE = 2600,            -- la première rangée de cases, depuis le départ
    ENTRE = 7600,               -- d'une rangée à la suivante
    DOUBLE = 380,               -- chaque rangée est double : à trente, une seule ne suffit pas
    FRONT_CASES = 8,
    PRISE = 62,                 -- demi-largeur d'une case, luge comprise
    HAUTEUR = 34,               -- la case flotte au-dessus de la neige
    RETOUR = 1.6,               -- secondes avant qu'une case prise revienne
    TIRAGE = 1.2,               -- le temps que l'objet se dévoile ; ensuite seulement, on peut s'en servir

    PLAQUE_LONG = 130, PLAQUE_LARGE = 78,       -- demi-longueur et demi-largeur d'une plaque d'élan
    PLAQUE_ELAN = 0.8,
    FIGURE_AIR = 0.45,          -- secondes en l'air pour qu'une figure compte
    FIGURE_TOUCHE = 0.5,        -- saut pressé au plus tard une demi-seconde après l'envol
    FIGURE_ELAN = 0.8,

    ENTRE_COUPS = 0.35,         -- entre deux charges du même objet
    REPIT = 2.4,                -- intouchable après un coup
    POSES = 40,                 -- objets posés sur une piste, au plus
    BOULE_V = 2500, SHURIKEN_V = 2400,          -- vitesse au moins : toujours plus que la luge
    SUIVRE = 420,               -- le shuriken se rabat vers sa cible, en unités par seconde
    TOUCHE = { [2] = 58, [3] = 54, [4] = 66, [5] = 70 },            -- demi-largeur de chaque objet, luge comprise
    ECLAT = 170,                -- le cadeau piégé éclate sur ce rayon
    ENTRE_BOURRASQUES = 14,     -- une seule bourrasque à la fois sur une piste
}

-- Ce qu'un coup fait à la conduite, le temps qu'il dure : `vire` ce qu'il reste de braquage, `plafond` la vitesse où il
-- ramène, `frein` à quelle allure. Personne n'est arrêté ni jeté dehors, et l'élan revient à la fin (`relance`).
L.EFFETS = {
    { cle = "touche",     duree = 1.0,  vire = 0.3,  plafond = 600,  frein = 2400, relance = 0.4 },
    { cle = "verglas",    duree = 0.85, vire = 0.08, plafond = 900,  frein = 700,  relance = 0.2 },
    { cle = "bourrasque", duree = 1.8,  vire = 0.9,  plafond = 1050, frein = 900,  relance = 0.3 },
}
L.EFFET = { TOUCHE = 1, VERGLAS = 2, BOURRASQUE = 3 }

-- Les objets. `parts` : ses chances en tête, au milieu et en queue de course. `elan` : secondes d'élan pour qui s'en sert.
L.OBJET = { CHOCOLAT = 1, BOULE = 2, SHURIKEN = 3, VERGLAS = 4, CADEAU = 5, BOUCLIER = 6, BOURRASQUE = 7, ATTELAGE = 8 }
L.OBJETS = {
    { nom = "Chocolat chaud",     charges = 1, parts = { 12, 16, 6 }, elan = 1.1 },
    { nom = "Boule de neige",     charges = 1, parts = { 20, 16, 4 } },
    { nom = "Shuriken de glace",  charges = 1, parts = { 0, 14, 14 } },
    { nom = "Plaque de verglas",  charges = 1, parts = { 28, 12, 0 } },
    { nom = "Cadeau piégé",       charges = 1, parts = { 24, 12, 0 } },
    { nom = "Bouclier de glace",  charges = 1, parts = { 22, 12, 4 } },
    { nom = "Bourrasque",         charges = 1, parts = { 0, 5, 14 } },
    { nom = "Attelage de renne",  charges = 1, parts = { 0, 0, 20 }, elan = 3.2 },
    -- les mêmes par trois, pour ceux de derrière
    { nom = "Chocolat chaud",     charges = 3, parts = { 0, 8, 28 }, elan = 1.1, comme = 1 },
    { nom = "Boule de neige",     charges = 3, parts = { 0, 12, 10 }, comme = 2 },
}
-- Ce que le serveur raconte aux écrans.
L.KART_EV = { CASE = 1, DON = 2, SERVI = 3, OBJET = 4, FIN = 5, COUP = 6, ABRI = 7, BRISE = 8, FIGURE = 9 }
L.OBJET_DUREE = { BOULE = 1.7, SHURIKEN = 5, VERGLAS = 25, CADEAU = 30, BOUCLIER = 8 }

--- Le tirage. `q` : 0 en tête, 1 en queue. `hasard` entre 0 et 1. `sans` : un objet refusé cette fois.
function L.KartTirage(q, hasard, sans)
    local total, l = 0, {}
    for i, o in ipairs(L.OBJETS) do
        local p = o.parts
        local v = q < 0.5 and p[1] + (p[2] - p[1]) * q * 2 or p[2] + (p[3] - p[2]) * (q * 2 - 1)
        if i == sans then v = 0 end
        l[i] = v
        total = total + v
    end
    local x = hasard * total
    for i = 1, #l do
        x = x - l[i]
        if x < 0 and l[i] > 0 then return i end
    end
    return 1
end

-- ── Ce qu'il y a sur la piste ───────────────────────────────────────────────

--- L'élan qu'il faut pour sauter une crevasse : rien n'y ralentit personne, et rien n'y est posé.
function L.ZoneSaut(T, s) return L.TrouA(T, s, L.COURSE.ELAN, 150) ~= nil end

--- Les rangées de cases et les plaques d'élan d'une piste. Calculées une fois, les mêmes des deux côtés : à intervalle
--- régulier, en glissant plus loin quand la place est prise par une crevasse ou un tremplin.
function L.KartPiste(T)
    if T.kart then return T.kart end
    local K = L.KART
    local q = { rangs = {}, cases = {}, plaques = {} }
    local function Libre(s, avant, apres)
        if L.TrouA(T, s, avant, apres) then return false end
        for d = -400, 400, 80 do
            local x, y = L.PointA(T, s + d)
            if L.Rampe(T, x, y) then return false end
        end
        return true
    end
    --- Un point de la piste à `e` du milieu, sur la neige.
    local function Lieu(s, e)
        local x, y, z, dx, dy, _, i = L.PointA(T, s)
        x, y = x + T.rx[i] * e, y + T.ry[i] * e
        return x, y, L.SolSous(T, x, y, z), dx, dy
    end
    local function Rangee(s)
        local _, _, _, _, _, _, i = L.PointA(T, s)
        local large = T.la[i] - 170
        local n = max(3, min(K.FRONT_CASES, floor(large / 100) + 1))
        local r = { s = s, de = #q.cases + 1, a = #q.cases + n }
        for k = 1, n do
            local e = (k - (n + 1) / 2) * large / (n - 1)
            local x, y, z = Lieu(s, e)
            q.cases[#q.cases + 1] = { s = s, e = e, x = x, y = y, z = z }
        end
        q.rangs[#q.rangs + 1] = r
    end
    local s = K.PREMIERE
    while s < T.fin - 2600 and #q.cases < 240 do
        if Libre(s, L.COURSE.ELAN + 400, 700) and Libre(s + K.DOUBLE, L.COURSE.ELAN + 400, 700) then
            Rangee(s)
            Rangee(s + K.DOUBLE)
            s = s + K.ENTRE
        else
            s = s + 200
        end
    end
    -- une plaque d'un côté, puis de l'autre, entre deux rangées de cases
    local cote = 1
    s = K.PREMIERE + K.ENTRE * 0.45
    while s < T.fin - 1800 do
        if Libre(s, 900, 500) then
            local _, _, _, _, _, _, i = L.PointA(T, s)
            local e = cote * T.la[i] * 0.24
            local x, y, z, dx, dy = Lieu(s, e)
            q.plaques[#q.plaques + 1] = { s = s, e = e, x = x, y = y, z = z, dx = dx, dy = dy }
            cote = -cote
            s = s + K.ENTRE * 0.5
        else
            s = s + 200
        end
    end
    T.kart = q
    return q
end

--- Une plaque d'élan sous la luge ?
function L.SurPlaque(T, s, e)
    local l, K = L.KartPiste(T).plaques, L.KART
    for i = 1, #l do
        local p = l[i]
        if p.s > s + K.PLAQUE_LONG then return false end
        if s < p.s + K.PLAQUE_LONG and abs(e - p.e) < K.PLAQUE_LARGE then return true end
    end
    return false
end

--- La case touchée en passant de `s0` à `s1`, ou nil. `z` : la hauteur de la luge.
function L.CaseTouchee(T, s0, s1, e, z)
    if s1 <= s0 or s1 - s0 > 400 then return nil end
    local q = L.KartPiste(T)
    for r = 1, #q.rangs do
        local g = q.rangs[r]
        if g.s > s1 then return nil end
        if g.s > s0 then
            for i = g.de, g.a do
                local b = q.cases[i]
                if abs(e - b.e) < L.KART.PRISE and abs(z - b.z) < 120 then return i end
            end
        end
    end
    return nil
end

--- La grille du mode : huit de front, les places où une luge tient vraiment.
function L.GrilleKart(T)
    if T.libresKart then return T.libresKart end
    local K, l = L.KART, {}
    L.TraceDeLaPiste(T)
    for r = 0, math.ceil(K.PLACES / K.FRONT) + 1 do
        local x, y, z, dx, dy, _, i = L.PointA(T, 60 + r * K.PAS_RANG)
        local n = min(K.FRONT, floor((T.la[i] - 130) / K.PAS_FRONT) + 1)
        for k = 1, n do
            local e = (k - (n + 1) / 2) * K.PAS_FRONT
            local p = Vector(x + T.rx[i] * e, y + T.ry[i] * e, z + 8)
            if #l < K.PLACES and L.PlaceLibre(p) then l[#l + 1] = { pos = p, yaw = math.deg(math.atan2(dy, dx)) } end
        end
    end
    T.libresKart = l
    return l
end
--- Combien de coureurs sur cette piste, dans ce mode.
function L.PlacesKart(nom)
    local T = L.TraceDe(nom)
    return T and #L.GrilleKart(T) or 0
end

-- ── Dans la conduite ────────────────────────────────────────────────────────

local function Elancer(st, duree)
    if duree > st.b then st.b, st.bt = duree, duree end
    st.el = 1
end

--- L'objet que tient ce coureur, prêt ou en train de se dévoiler : { id, charges, seq, dispo }, et ce qu'il en reste.
function L.KartTenu(c, st)
    local d = c.don
    if not d then return nil, 0 end
    local reste = st.sq == d.seq and d.charges - st.nu or d.charges
    if reste <= 0 then return nil, 0 end
    return d, reste
end

--- Ni verglas ni cadeau devant une crevasse : personne n'y serait touché, l'objet reste en main.
function L.KartRetenu(T, st, id)
    id = L.OBJETS[id].comme or id
    return (id == L.OBJET.VERGLAS or id == L.OBJET.CADEAU) and L.ZoneSaut(T, st.ps)
end

--- Clic : une charge part. Le même calcul des deux côtés, à la même commande.
local function Servir(st, t, c)
    local d = L.KartTenu(c, st)
    if not d or t < d.dispo or t < st.tu + L.KART.ENTRE_COUPS or L.KartRetenu(c.T, st, d.id) then return end
    if st.sq ~= d.seq then st.sq, st.nu = d.seq, 0 end
    st.nu, st.tu = st.nu + 1, t
    local o = L.OBJETS[d.id]
    if o.elan then Elancer(st, o.elan) end
    c.servi = d.id
end

--- Avant de tourner : l'objet, la plaque sous la luge, le coup reçu. Rend ce qu'il reste de braquage, et la vitesse où
--- le coup ramène avec son freinage.
function L.KartAvant(st, b, t, dt, c, s, ecart, fini)
    if b.tir and st.fe == 0 and not fini then Servir(st, t, c) end
    st.fe = b.tir and 1 or 0
    if fini then return 1 end
    if st.g == 1 and st.r == 0 and L.SurPlaque(c.T, s, ecart) then Elancer(st, L.KART.PLAQUE_ELAN) end

    local x = c.fx
    if not x or t < x.t0 or t > x.t1 + 0.06 then return 1 end
    local e = L.EFFETS[x.k]
    if t >= x.t1 then
        Elancer(st, e.relance)
        return 1
    end
    st.b, st.d, st.c = 0, 0, 0
    if L.ZoneSaut(c.T, s) then return 1 end
    return e.vire, e.plafond, e.frein
end

--- Après le déplacement : la figure. Saut pressé à l'envol, élan à l'atterrissage.
function L.KartApres(st, b, dt, fini)
    local K = L.KART
    if st.g == 0 then
        st.air = st.air + dt
        if b.saut and st.sa == 0 and st.air < K.FIGURE_TOUCHE and not fini then st.tr = 1 end
    else
        if st.tr == 1 and st.air >= K.FIGURE_AIR and not fini then Elancer(st, K.FIGURE_ELAN) end
        st.air, st.tr = 0, 0
    end
    st.sa = b.saut and 1 or 0
end

--- Remis en piste : ce qu'il a déjà lancé ne lui revient pas.
function L.KartReposer(c0, avant)
    local st = c0.st
    st.sq, st.nu, st.tu, st.fe = avant.sq, avant.nu, avant.tu, avant.fe
end

