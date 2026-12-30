-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/sh_trace.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE TRACÉ : une ligne de points au milieu de la piste, avec sa largeur. Tout en découle : la place de chacun, les
-- bords de neige, le retour à la dernière porte, les bannières. Les points viennent de sh_pistes.lua.

local L = ARK_LUGE
L.Traces = L.Traces or {}

local max, min, sqrt, abs, floor = math.max, math.min, math.sqrt, math.abs, math.floor

local function V(t) return Vector(t[1], t[2], t[3]) end

--- Où se trouve un point par rapport au tracé.
-- `i0` : le dernier tronçon connu. On ne cherche qu'autour, pour qu'une piste qui passe au-dessus d'elle-même ne fasse
-- sauter personne d'un étage à l'autre. Sans lui, on cherche partout.
-- Rend : tronçon, distance parcourue, écart au milieu (positif à droite), largeur, hauteur du milieu, distance au milieu.
function L.Projeter(T, x, y, z, i0)
    local n = T.n - 1
    local a, b = 1, n
    if i0 and i0 > 0 then a, b = max(1, i0 - 2), min(n, i0 + 4) end
    local bi, be, bt = a, math.huge, 0
    local px, py, pz, dx, dy, dz, lg = T.px, T.py, T.pz, T.dx, T.dy, T.dz, T.lg
    for i = a, b do
        local rx, ry, rz = x - px[i], y - py[i], z - pz[i]
        local t = rx * dx[i] + ry * dy[i] + rz * dz[i]
        if t < 0 then t = 0 elseif t > lg[i] then t = lg[i] end
        local ex, ey, ez = rx - dx[i] * t, ry - dy[i] * t, rz - dz[i] * t
        local e = ex * ex + ey * ey + ez * ez
        if e < be then bi, be, bt = i, e, t end
    end
    local k = bt / lg[bi]
    local larg = T.la[bi] + (T.la[bi + 1] - T.la[bi]) * k
    local ecart = (x - px[bi]) * T.rx[bi] + (y - py[bi]) * T.ry[bi]
    return bi, T.cum[bi] + bt, ecart, larg, pz[bi] + dz[bi] * bt, sqrt(be)
end

--- Le point du tracé à la distance `s`, et sa direction (nombres).
function L.PointA(T, s)
    s = max(0, min(T.lon, s))
    local a, b = 1, T.n - 1
    while a < b do
        local m = floor((a + b + 1) / 2)
        if T.cum[m] <= s then a = m else b = m - 1 end
    end
    local t = s - T.cum[a]
    return T.px[a] + T.dx[a] * t, T.py[a] + T.dy[a] * t, T.pz[a] + T.dz[a] * t, T.dx[a], T.dy[a], T.dz[a], a
end

--- Comme Projeter, raccourcis compris. `r`, `j` : le raccourci où l'on est (0 = la piste) et son tronçon.
-- Sur un raccourci, la distance parcourue est ramenée à celle de la piste entre ses deux bouts : les places restent justes.
-- Rend : tronçon de la piste, distance, écart, largeur, hauteur du milieu, distance au milieu, raccourci, son tronçon.
function L.Situer(T, x, y, z, i0, r, j)
    if r > 0 then
        local R = T.raccourcis[r]
        local k, sb, e, la, zb, l = L.Projeter(R, x, y, z, j)
        -- près des deux bouts, on est sur la piste dès qu'elle nous tient
        if sb < 1400 or sb > R.lon - 1400 then
            local i, s, ep, lp, zp, loin = L.Projeter(T, x, y, z, R.im[k])
            if abs(ep) < lp / 2 - 18 and loin < lp / 2 + 60 then return i, s, ep, lp, zp, loin, 0, 0 end
        end
        return R.im[k], R.s0 + (R.s1 - R.s0) * sb / R.lon, e, la, zb, l, r, k
    end
    local i, s, ecart, larg, zm, loin = L.Projeter(T, x, y, z, i0)
    if abs(ecart) > larg / 2 - 18 then
        -- assez loin de la piste pour être ramené : un raccourci qui le tient encore, même par son bord, vaut mieux
        -- (au lac, on le rejoint par le côté sans passer par son entrée)
        local hors = abs(ecart) > larg / 2 + L.COURSE.HORS
        local m = hors and L.COURSE.HORS or -18
        for n, R in ipairs(T.raccourcis) do
            if hors or (i >= R.debut - 4 and i <= R.fin + 4) then
                local k, sb, e, la, zb, l = L.Projeter(R, x, y, z)
                if abs(e) < la / 2 + m and l < la / 2 + m + 78 and (not hors or abs(z - zb) < 300) then
                    return R.im[k], R.s0 + (R.s1 - R.s0) * sb / R.lon, e, la, zb, l, n, k
                end
            end
        end
    end
    return i, s, ecart, larg, zm, loin, 0, 0
end

--- Coupe le segment A->B par une boîte élargie. Rend la part du trajet où l'on y entre (0 à 1), ou nil.
function L.CroiseBoite(ax, ay, az, bx, by, bz, mi, ma, ex, ez)
    local t0, t1 = 0, 1
    local function Axe(a, b, m, M)
        local d = b - a
        if abs(d) < 0.0001 then return a >= m and a <= M end
        local u, v = (m - a) / d, (M - a) / d
        if u > v then u, v = v, u end
        t0, t1 = max(t0, u), min(t1, v)
        return t0 <= t1
    end
    if not Axe(ax, bx, mi.x - ex, ma.x + ex) then return nil end
    if not Axe(ay, by, mi.y - ex, ma.y + ex) then return nil end
    if not Axe(az, bz, mi.z - ez, ma.z + ez) then return nil end
    return t0
end

--- Une suite de points { x, y, z, largeur } devient une ligne mesurée. Moins de deux points : nil.
local function Ligne(points, T)
    T.px, T.py, T.pz, T.la, T.dx, T.dy, T.dz, T.rx, T.ry, T.lg, T.cum = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    local k = 0
    for _, p in ipairs(points or {}) do
        -- deux points confondus feraient un tronçon sans direction
        if k == 0 or (T.px[k] - p[1]) ^ 2 + (T.py[k] - p[2]) ^ 2 + (T.pz[k] - p[3]) ^ 2 > 4 then
            k = k + 1
            T.px[k], T.py[k], T.pz[k], T.la[k] = p[1], p[2], p[3], tonumber(p[4]) or 400
        end
    end
    if k < 2 then return nil end
    T.n, T.cum[1] = k, 0
    for i = 1, k - 1 do
        local x, y, z = T.px[i + 1] - T.px[i], T.py[i + 1] - T.py[i], T.pz[i + 1] - T.pz[i]
        local l = sqrt(x * x + y * y + z * z)
        T.lg[i], T.dx[i], T.dy[i], T.dz[i] = l, x / l, y / l, z / l
        local h = max(0.0001, sqrt(x * x + y * y))
        T.rx[i], T.ry[i] = y / h, -x / h                 -- la droite de la piste
        T.cum[i + 1] = T.cum[i] + l
    end
    T.lon = T.cum[k]
    return T
end

--- Range un tracé brut (format de points_festival.json, partie `course`).
-- Les portes absentes sont posées tous les `pas` unités ; l'arrivée est toujours la dernière porte.
function L.PoserTrace(nom, brut)
    local T = Ligne(brut.trace, { nom = nom, essai = brut.essai == true, props = brut.props == true, carte = brut.carte,
        titre = brut.titre, niveau = brut.niveau, resume = brut.resume, ordre = tonumber(brut.ordre) or 0, portes = {}, grille = {}, raccourcis = {} })
    if not T then return nil, "tracé de moins de deux points" end
    local k = T.n
    for _, e in ipairs(brut.carte and L.ETROITS[brut.carte] or {}) do
        local _, de, _, _, _, l1 = L.Projeter(T, e.de[1], e.de[2], e.de[3])
        local _, a, _, _, _, l2 = L.Projeter(T, e.a[1], e.a[2], e.a[3])
        if l1 < 200 and l2 < 200 and a > de then
            for i = 1, k do
                local m = e.larg + max(0, de - T.cum[i], T.cum[i] - a) * L.ETROIT_FONDU
                if T.la[i] > m then T.la[i] = m end
            end
        end
    end

    -- les raccourcis : chacun quitte la piste et y revient, sans porte entre les deux
    for _, r in ipairs(brut.raccourcis or {}) do
        local R = Ligne(r.trace, { nom = r.nom, im = {} })
        if R then
            local n = R.n
            local a, s0 = L.Projeter(T, R.px[1], R.py[1], R.pz[1], tonumber(r.debut))
            local z, s1 = L.Projeter(T, R.px[n], R.py[n], R.pz[n], tonumber(r.fin))
            if s1 > s0 + 200 then
                R.debut, R.fin, R.s0, R.s1 = a, z, s0, s1
                for i = 1, n do R.im[i] = select(7, L.PointA(T, s0 + (s1 - s0) * R.cum[i] / R.lon)) end
                T.raccourcis[#T.raccourcis + 1] = R
            end
        end
    end

    local function Porte(mi, ma, nom)
        mi, ma = V(mi), V(ma)
        OrderVectors(mi, ma)
        local c = (mi + ma) / 2
        local i, s = L.Projeter(T, c.x, c.y, c.z)
        T.portes[#T.portes + 1] = { min = mi, max = ma, s = s, i = i, nom = nom }
    end
    for _, p in ipairs(brut.portes or {}) do Porte(p.min, p.max, p.nom) end
    if #T.portes == 0 then
        local pas = tonumber(brut.pas_portes) or 1500
        for j = 1, floor(T.lon / pas - 0.5) do
            local x, y, z, _, _, _, i = L.PointA(T, j * pas)
            local d = T.la[i] / 2 + 40
            Porte({ x - d, y - d, z - 60 }, { x + d, y + d, z + 420 })
            T.portes[#T.portes].s = j * pas
        end
    end
    local a = brut.arrivee
    if istable(a) and a.min and a.max then
        Porte(a.min, a.max)
    else
        local x, y, z = L.PointA(T, T.lon - 40)
        local d = T.la[k] / 2 + 60
        Porte({ x - d, y - d, z - 60 }, { x + d, y + d, z + 420 })
    end
    table.sort(T.portes, function(u, v) return u.s < v.s end)
    T.nb = #T.portes
    T.fin = T.portes[T.nb].s

    -- les crevasses à sauter, du bord d'envol au bord d'arrivée : écrites en points de la map, retrouvées sur la ligne
    T.trous = {}
    for _, q in ipairs(brut.trous or {}) do
        local _, a = L.Projeter(T, q[1][1], q[1][2], q[1][3])
        local _, b = L.Projeter(T, q[2][1], q[2][2], q[2][3])
        if b > a then T.trous[#T.trous + 1] = { a, b } end
    end

    for i, g in ipairs(brut.grille or {}) do T.grille[i] = { pos = V(g), yaw = tonumber(g[4]) or 0 } end
    if #T.grille == 0 then
        -- grille de secours : rangées de quatre au début du tracé
        local yaw = math.deg(math.atan2(T.dy[1], T.dx[1]))
        for i = 0, L.COURSE.PLACES_MAX - 1 do
            local s, c = 60 + floor(i / 4) * 95, (i % 4 - 1.5) * 62
            local x, y, z = L.PointA(T, s)
            T.grille[i + 1] = { pos = Vector(x + T.rx[1] * c, y + T.ry[1] * c, z + 8), yaw = yaw }
        end
    end
    T.rampes = brut.rampes or brut.carte and L.RAMPES[brut.carte] or nil      -- celles de la piste, sinon celles de la map
    T.retour = istable(brut.retour_oasis) and V(brut.retour_oasis) or nil
    T.retourYaw = istable(brut.retour_oasis) and tonumber(brut.retour_oasis[4]) or 0

    -- Le comptoir, la tribune : hors de la course, au même endroit du fichier
    local s = istable(brut.stand) and brut.stand or {}
    T.gerant = istable(s.gerant) and { pos = V(s.gerant), yaw = tonumber(s.gerant[4]) or 0 } or nil
    T.inscription = istable(s.inscription) and { pos = V(s.inscription), yaw = tonumber(s.inscription[4]) or 0 } or nil
    T.passage = istable(brut.passage) and V(brut.passage) or nil       -- là où le chemin à pied traverse
    T.tribune = {}
    for i, p in ipairs(istable(s.tribune) and s.tribune or {}) do T.tribune[i] = { pos = V(p), yaw = tonumber(p[4]) or 0 } end

    L.Traces[nom] = T
    return T
end

--- La crevasse de cet endroit de la piste, élargie de `avant` et `apres` : son début et sa fin, ou nil.
function L.TrouA(T, s, avant, apres)
    for _, q in ipairs(T.trous) do
        if s > q[1] - avant and s < q[2] + apres then return q[1], q[2] end
    end
    return nil
end

--- La même course par son raccourci numéro `k`, pour une map où la grande boucle est bouchée. Elle porte son propre nom :
--- le serveur choisit, les joueurs la reçoivent par ce nom.
function L.PoserDetour(nom, brut, k)
    local T, r = L.Traces[nom], brut.raccourcis and brut.raccourcis[k]
    if not T or not r then return nil end
    local points, autres = {}, {}
    for i = 1, r.debut do points[i] = brut.trace[i] end
    local function Ajouter(p)
        local q = points[#points]
        if (q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2 > 60 * 60 then points[#points + 1] = p end
    end
    for _, p in ipairs(r.trace) do Ajouter(p) end
    for i = r.fin, #brut.trace do Ajouter(brut.trace[i]) end
    for i, a in ipairs(brut.raccourcis) do
        if i ~= k then autres[#autres + 1] = { nom = a.nom, trace = a.trace } end
    end
    local copie = {}
    for c, v in pairs(brut) do copie[c] = v end
    copie.trace, copie.raccourcis = points, autres
    local D = L.PoserTrace(nom .. "_detour", copie)
    if not D then return nil end
    D.detourDe = nom
    T.detour, T.evite = D, { T.raccourcis[k].s0, T.raccourcis[k].s1 }
    return D
end

--- Les pistes de cette map, dans l'ordre voulu (`ordre`, puis le nom) : le même sur le serveur et chez chaque joueur.
function L.Pistes()
    local carte, l = string.lower(game.GetMap()), {}
    for _, T in pairs(L.Traces) do
        if not T.essai and not T.detourDe and (T.carte == nil or string.find(carte, T.carte, 1, true)) then l[#l + 1] = T end
    end
    table.sort(l, function(a, b)
        if a.ordre ~= b.ordre then return a.ordre < b.ordre end
        return a.nom < b.nom
    end)
    return l
end

--- La piste demandée, sinon la première de cette map. Course allumée, le serveur regarde une fois si la grande boucle
--- passe, et prend le détour si elle est bouchée.
function L.TraceDe(nom)
    if nom and nom ~= "" and L.Traces[nom] then return L.Traces[nom] end
    local T = L.Pistes()[1]
    if T and SERVER and T.detour and L.Actif() and not L.PisteLa(T) and L.PisteLa(T.detour) then return T.detour end
    return T
end

