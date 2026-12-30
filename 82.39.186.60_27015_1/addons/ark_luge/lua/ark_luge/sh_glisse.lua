-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/sh_glisse.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LA CONDUITE. C'est le joueur qui glisse, la luge n'est qu'affichée sous lui : aucun objet physique, rien à
-- synchroniser. Le déplacement du moteur est remplacé par `L.Pas`, calculé à l'identique chez le coureur et au serveur :
-- la luge répond tout de suite à la touche, même à 100 ms.
--
-- Ce que le réseau corrige déjà (place, vitesse) reste dans le déplacement. Le reste (braquage, dérapage, élan) tient
-- dans `st`. Chez le coureur, le moteur rejoue plusieurs fois les mêmes touches : l'état de chaque commande est gardé
-- dans un anneau, pour repartir du bon à chaque relecture.
--
-- L'écouteur `Move` n'existe que pendant une course.

local L = ARK_LUGE
local G = L.GLISSE

local max, min, abs, sqrt, floor = math.max, math.min, math.abs, math.sqrt, math.floor
local sin, cos, rad, deg, atan2 = math.sin, math.cos, math.rad, math.deg, math.atan2

L.Coureurs = L.Coureurs or {}        -- [joueur] = { T, go, st, … } ; le même nom des deux côtés

local CHAMPS = { "s", "y", "d", "c", "b", "bt", "tw", "dep", "pat", "g", "i", "ps", "ec", "ch", "at", "el", "nx", "ny", "nz", "r", "j", "ca", "cv",
    "fe", "sq", "nu", "tu", "air", "tr", "sa" }
local NB = #CHAMPS

--- s : braquage lissé ; y : cap ; d, c : sens et durée du dérapage ; b, bt : élan restant et total ; tw : heure où l'on a
--- pressé « avancer » ; dep : départ jugé (1 bon, 2 trop tôt, 3 ordinaire) ; pat : patinage restant ; g : au sol ;
--- i, ps, ec : tronçon, distance parcourue, écart au milieu ; r, j : raccourci et son tronçon (0 : sur la piste) ;
--- ch, at, el : choc, atterrissage et élan de ce pas ; n : neige. Mode à pouvoirs : fe, clic tenu ; sq, nu, tu : l'objet dont on
--- s'est servi, combien de fois, quand ; air, tr, sa : temps en l'air, figure, saut tenu.
function L.EtatNeuf(yaw)
    return { s = 0, y = yaw or 0, d = 0, c = 0, b = 0, bt = 0, tw = -1, dep = 0, pat = 0, g = 1, i = 0, ps = 0, ec = 0,
        ch = 0, at = 0, el = 0, nx = 0, ny = 0, nz = 1, r = 0, j = 0, ca = 0, cv = 0,
        fe = 0, sq = 0, nu = 0, tu = -9, air = 0, tr = 0, sa = 0 }
end

function L.CopierEtat(de, vers)
    for k = 1, NB do
        local c = CHAMPS[k]
        vers[c] = de[c]
    end
    return vers
end

--- Le regard d'un coureur porte son cap (lacet) et son geste (tangage) : braquage de -20 à 20, dérapage ±55 en plus.
function L.CoderGeste(st) return st.s * 20 + st.d * 55 end

-- ── Toucher la piste ────────────────────────────────────────────────────────
-- Seules la map et ses décorations fixes arrêtent la luge : ni les joueurs, ni les objets posés, ni une technique.
local function MapSeule() return false end
local function MapEtPiste(e) return e:GetClass() == "prop_dynamic" end        -- piste d'essai, faite de plaques

L.BOITE_BAS, L.BOITE_HAUT = Vector(-14, -14, 0), Vector(14, 14, 44)
local res = {}
local td = { start = Vector(), endpos = Vector(), mins = L.BOITE_BAS, maxs = L.BOITE_HAUT,
    mask = MASK_PLAYERSOLID, collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT, filter = MapSeule, output = res }
local function Trace(ax, ay, az, bx, by, bz)
    td.start:SetUnpacked(ax, ay, az)
    td.endpos:SetUnpacked(bx, by, bz)
    util.TraceHull(td)
    return res
end
function L.TraceDeLaPiste(T) td.filter = T.props and MapEtPiste or MapSeule return td.filter end

--- La neige sous un point du tracé (nombre) : la ligne de la map peut passer un peu au-dessus ou au-dessous.
function L.SolSous(T, x, y, z)
    L.TraceDeLaPiste(T)
    for _, h in ipairs({ 60, 20, 140 }) do
        local tr = Trace(x, y, z + h, x, y, z - 200)
        if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    end
    return z
end

--- La rampe de neige sous ce point : sa hauteur et sa normale, ou nil.
function L.Rampe(T, x, y)
    local l = T.rampes
    if not l then return nil end
    for i = 1, #l do
        local r = l[i]
        local d = x * r.x + y * r.y - r.pied
        if d > 0 and d < r.long then
            local q = x * r.y - y * r.x - r.milieu
            local bord = (r.demi - abs(q)) * r.cote          -- les deux flancs descendent aussi
            if bord > 0 then
                if bord >= d * r.pente then
                    local n = 1 / sqrt(1 + r.pente * r.pente)
                    return r.z + d * r.pente, -r.x * r.pente * n, -r.y * r.pente * n, n
                end
                local n, sg = 1 / sqrt(1 + r.cote * r.cote), q > 0 and 1 or -1
                return r.z + bord, r.y * sg * r.cote * n, -r.x * sg * r.cote * n, n
            end
        end
    end
    return nil
end

--- Une luge tient-elle ici ? Rien dedans, du sol dessous. (L.TraceDeLaPiste d'abord.)
function L.PlaceLibre(p)
    local tr = Trace(p.x, p.y, p.z + 24, p.x, p.y, p.z - 140)
    return tr.Hit and not tr.StartSolid
end

--- Les places de la grille où une luge tient vraiment. Mesuré une fois.
function L.Grille(T)
    if T.libres then return T.libres end
    L.TraceDeLaPiste(T)
    local l = {}
    for _, g in ipairs(T.grille) do
        if L.PlaceLibre(g.pos) then l[#l + 1] = g end
    end
    T.libres = l
    return l
end

--- Les places de front à la distance `s` : dix couloirs, du bord gauche au bord droit, à hauteur de coureur.
local COULOIRS = 10
local function Front(T, s)
    local x, y, z, _, _, _, i = L.PointA(T, s)
    local l, pas = {}, (T.la[i] - 120) / (COULOIRS - 1)
    for k = 1, COULOIRS do
        local e = (k - (COULOIRS + 1) / 2) * pas
        l[k] = { x + T.rx[i] * e, y + T.ry[i] * e, z + 34 }
    end
    return l
end

--- Peut-on aller de `s0` à `s1` sans traverser un mur ? D'un pas à l'autre, on peut changer d'un couloir.
--- Rend faux et l'endroit où tout est bouché.
function L.Passe(T, s0, s1)
    L.TraceDeLaPiste(T)
    local avant, ouvert = Front(T, s0), {}
    for k = 1, COULOIRS do ouvert[k] = true end
    for s = s0 + 96, s1, 96 do
        local front, suite, un = Front(T, s), {}, false
        for k, b in ipairs(front) do
            for j = max(1, k - 1), min(COULOIRS, k + 1) do
                if ouvert[j] and not suite[k] then
                    local a = avant[j]
                    local tr = Trace(a[1], a[2], a[3], b[1], b[2], b[3])
                    if not tr.StartSolid and (not tr.Hit or tr.HitNormal.z >= G.sol_min) then suite[k], un = true, true end
                end
            end
        end
        if not un then return false, s end
        avant, ouvert = front, suite
    end
    return true
end

--- La piste est-elle vraiment sur cette map ? Assez de places libres, quelque chose sous la ligne tout du long, et un
--- passage dans la partie qu'un détour saurait éviter. Mesuré une fois.
function L.PisteLa(T)
    if T.la_ok ~= nil then return T.la_ok end
    L.TraceDeLaPiste(T)
    local n, trous = 0, 0
    for s = 0, T.fin, 1500 do
        local x, y, z = L.PointA(T, s)
        if not L.TrouA(T, s, 60, 60) then                    -- au-dessus d'une crevasse, le vide est voulu
            n = n + 1
            if not Trace(x, y, z + 60, x, y, z - 140).Hit then trous = trous + 1 end
        end
    end
    -- la cascade est un saut : rien dessous sur ~1 400 u
    T.la_ok = trous <= n * 0.08 and #L.Grille(T) >= L.COURSE.PLACES_MIN and (not T.evite or L.Passe(T, T.evite[1], T.evite[2]))
    return T.la_ok
end

local function Vers(a, b, pas)
    if a < b then return min(b, a + pas) end
    return max(b, a - pas)
end

local function Elan(st, duree)
    if duree > st.b then st.b, st.bt = duree, duree end
    st.el = 1
end

--- La ligne passée, la luge va seule se ranger dans son couloir : huit de front, sur deux rangs. Rend le braquage.
local function Ranger(n, T, i, ecart, larg, vx, vy, vh)
    if vh < 60 then return 0 end
    local but = (floor((n - 1) / 2) % 8 - 3.5) * min(105, (larg - 160) / 8)
    local biais = (vx * T.rx[i] + vy * T.ry[i]) / vh                  -- ce dont elle part déjà vers la droite
    return max(-1, min(1, (max(-0.7, min(0.7, (but - ecart) / 200)) - biais) * 5))
end

--- Mode à pouvoirs, jusqu'à trente-six : huit couloirs, cinq rangs. Les rangs du fond servent d'abord : plus il reste
--- de neige, plus on a de quoi changer de couloir.
local RANGS = { 3, 2, 4, 1, 0 }
local function ResteKart(n, T, s)
    local libre = T.lon - T.fin
    return T.fin + min(900, libre * 0.45) + RANGS[floor((n - 1) / 8) % 5 + 1] * min(120, libre * 0.12) - s
end
--- Rend de combien tourner vers la droite, en degrés, pour viser sa place.
local function RangerKart(n, T, i, s, ecart, larg, vx, vy, vh)
    if vh < 20 then return 0 end
    local e = ((n - 1) % 8 - 3.5) * min(105, (larg - 160) / 8) - ecart
    local d = max(G.range_pres, ResteKart(n, T, s) * G.range_loin)
    return deg(atan2(e, d) - atan2(vx * T.rx[i] + vy * T.ry[i], vx * T.dx[i] + vy * T.dy[i]))
end

--- Ce qu'il lui reste à glisser avant sa place : le second rang s'arrête un peu plus loin que le premier.
local function Reste(n, T, s)
    local libre = T.lon - T.fin
    return T.fin + min(1100, libre * 0.6) + (n % 2) * min(170, libre * 0.2) - s
end

--- La hauteur libre la plus proche au-dessus d'un point pris dans la neige, jusqu'à une marche, ou nil.
local function Sortir(x, y, z)
    for h = 5, G.marche, 5 do
        local tr = Trace(x, y, z + h, x, y, z)
        if not tr.StartSolid then return tr.HitPos.z + 0.1 end
    end
    return nil
end

--- Passe par-dessus une marche basse : monter, avancer, redescendre. Rend la place, ou nil si c'est un mur.
local function Enjamber(x, y, z, mx, my)
    local zh = Trace(x, y, z, x, y, z + G.marche).HitPos.z
    local tr = Trace(x, y, zh, x + mx, y + my, zh)
    if tr.StartSolid or tr.Fraction <= 0.05 then return nil end
    local ax, ay = tr.HitPos.x, tr.HitPos.y
    tr = Trace(ax, ay, zh, ax, ay, zh - G.marche - 2)
    if not tr.Hit or tr.StartSolid or tr.HitNormal.z < G.sol_min then return nil end
    return ax, ay, tr.HitPos.z
end

--- Un pas de conduite. `b` : touches { gauche, droite, avant, arriere, saut } ; `t` : l'heure de la commande.
--- Rend la nouvelle place et la nouvelle vitesse ; `st` est mis à jour.
function L.Pas(st, x, y, z, vx, vy, vz, b, t, dt, c)
    local T = c.T
    st.ch, st.at, st.el = 0, 0, 0
    td.filter = T.props and MapEtPiste or MapSeule

    -- ── le départ ──
    if b.avant then
        if st.tw < 0 then st.tw = t end
    else
        st.tw = -1
    end
    if t < c.go then
        st.s, st.d, st.c, st.b, st.dep, st.pat = 0, 0, 0, 0, 0, 0
        return x, y, z, 0, 0, 0
    end
    if st.dep == 0 then
        if st.tw >= 0 then
            local e = st.tw - c.go
            if e < -G.depart_avant then
                st.dep, st.pat = 2, G.depart_trop
            elseif e <= G.depart_apres then
                st.dep = 1
                Elan(st, G.depart_elan)
            else
                st.dep = 3
            end
        elseif t - c.go > G.depart_apres then
            st.dep = 3
        end
    end

    -- ── où en est-on sur la piste ──
    local i, s, ecart, larg, _, loin, r, j = L.Situer(T, x, y, z, st.i, st.r, st.j)
    if loin > 1400 then i, s, ecart, larg, _, loin, r, j = L.Situer(T, x, y, z, nil, 0, 0) end
    local fini = c.fini ~= nil or s >= T.fin
    local pousse = b.avant and not fini
    local vire, plafond, frein = 1, nil, nil
    if c.kart then vire, plafond, frein = L.KartAvant(st, b, t, dt, c, s, ecart, fini) end

    -- ── tourner ──
    local vh = sqrt(vx * vx + vy * vy)
    local dir = (b.droite and 1 or 0) - (b.gauche and 1 or 0)
    local tourne
    if fini then
        if c.kart then
            tourne = RangerKart(c.n or 1, T, i, s, ecart, larg, vx, vy, vh)
            dir = max(-1, min(1, tourne / 15))
        else
            dir = Ranger(c.n or 1, T, i, ecart, larg, vx, vy, vh)
        end
    end
    st.s = Vers(st.s, dir, ((dir == 0 or dir * st.s < 0) and G.retour or G.braquage) * dt)

    if b.saut and not fini then
        if st.d == 0 and st.g == 1 and vh > G.derape_vmin and abs(st.s) > 0.25 then
            st.d, st.c = st.s > 0 and 1 or -1, 0
        end
    elseif st.d ~= 0 then
        if not fini then
            if st.c >= G.derape_2 then Elan(st, G.elan_2) elseif st.c >= G.derape_1 then Elan(st, G.elan_1) end
        end
        st.d, st.c = 0, 0
    end
    if st.d ~= 0 then
        if vh < G.derape_vmin * 0.7 then st.d, st.c = 0, 0
        elseif st.g == 1 then st.c = min(9, st.c + dt) end
    end

    local couche = b.avant and vh > G.couche
    local k = max(0, min(1, (vh - 500) / (G.vmax - 500)))
    local taux = G.virage + (G.virage_vite - G.virage) * k
    local braque = st.s
    if st.d ~= 0 then
        braque = st.d * (0.62 + 0.38 * st.s * st.d)
        taux = taux * G.derape
    elseif couche then
        taux = taux * G.virage_groupe
    end
    if st.g == 0 then taux = taux * G.virage_air end
    if vire < 1 then taux = taux * vire end
    local a = -braque * taux * dt
    if tourne then a = -max(-G.range_vire * dt, min(G.range_vire * dt, st.g == 1 and tourne or 0)) end
    if vh > 30 then
        local ca, sa = cos(rad(a)), sin(rad(a))
        vx, vy = vx * ca - vy * sa, vx * sa + vy * ca
    else
        st.y = st.y + a
    end

    -- ── la neige sous la luge ──
    local v = sqrt(vx * vx + vy * vy + vz * vz)
    local tr = Trace(x, y, z + 1, x, y, z - (st.g == 1 and 4 + v * dt * G.colle or 3))
    local sol, nx, ny, nz, zs = false, 0, 0, 1, nil
    if tr.Hit and not tr.StartSolid and tr.HitNormal.z >= G.sol_min then
        local n = tr.HitNormal
        nx, ny, nz, zs = n.x, n.y, n.z, tr.HitPos.z
    end
    local zr, px, py, pz = L.Rampe(T, x, y)
    if zr and zr > (zs or -math.huge) and z - zr < (st.g == 1 and 4 + v * dt * G.colle or 3) then zs, nx, ny, nz = zr, px, py, pz end
    if zs then
        local vn = vx * nx + vy * ny + vz * nz
        if st.g == 1 or vn < 40 then
            sol = true
            z = zs
            vx, vy, vz = vx - nx * vn, vy - ny * vn, vz - nz * vn
            if st.g == 1 then
                -- la pente change sous la luge : on garde la vitesse, seule la direction suit la neige
                local v2 = sqrt(vx * vx + vy * vy + vz * vz)
                if v2 > 1 and v > v2 then
                    local f = min(v / v2, 1.12)
                    vx, vy, vz = vx * f, vy * f, vz * f
                end
            elseif vn < -120 then
                st.at = -vn
                local f = 1 - min(0.18, (-vn - 120) / 3200)
                vx, vy, vz = vx * f, vy * f, vz * f
            end
        end
    end
    st.g = sol and 1 or 0

    if st.pat > 0 then st.pat = max(0, st.pat - dt) end
    local elan = st.b > 0
    if elan then st.b = max(0, st.b - dt) end

    if sol then
        st.nx, st.ny, st.nz = nx, ny, nz
        -- la pente
        local monte = (vh > 30 and vx * nx + vy * ny or cos(rad(st.y)) * nx + sin(rad(st.y)) * ny) < 0
        local g = G.gravite * (monte and G.montee or G.pente) * dt * (st.pat > 0 and 0.3 or 1) * (fini and 0.2 or 1)
        vx, vy, vz = vx + nx * nz * g, vy + ny * nz * g, vz - (1 - nz * nz) * g

        v = sqrt(vx * vx + vy * vy + vz * vz)
        -- la direction de la luge : celle de la vitesse, ou le cap à l'arrêt
        local dx, dy, dz
        if v > 30 then
            dx, dy, dz = vx / v, vy / v, vz / v
        else
            dx, dy = cos(rad(st.y)), sin(rad(st.y))
            dz = -(dx * nx + dy * ny) / nz
            local l = sqrt(dx * dx + dy * dy + dz * dz)
            dx, dy, dz = dx / l, dy / l, dz / l
            v = max(0, vx * dx + vy * dy + vz * dz)
        end
        if pousse and st.pat <= 0 and v < G.pousse_max then
            v = v + G.pousse * (1 - v / G.pousse_max) * dt
        end
        if elan then v = v + G.elan * dt end
        local perte = G.frottement * G.gravite * nz + G.air * v * v * (couche and G.groupe or 1) * (elan and 0.6 or 1)
            + G.perte_virage * abs(st.s)
        if st.d ~= 0 then perte = perte + G.derape_perte end
        if b.arriere and not fini then perte = perte + G.frein end
        if fini then                                   -- un freinage régulier, qui finit juste à sa place
            local r = c.kart and ResteKart(c.n or 1, T, s) or Reste(c.n or 1, T, s)
            perte = r > 8 and v * v / (2 * r) or 2500
            if r > 70 and v < 240 then perte = -500 end
        end
        v = max(0, v - perte * dt)
        local cap = elan and G.vmax_elan or G.vmax
        if v > cap then v = max(cap, v - 900 * dt) end
        if plafond and v > plafond then v = max(plafond, v - frein * dt) end
        vx, vy, vz = dx * v, dy * v, dz * v
    else
        vz = vz - G.gravite * dt
        if fini then vx, vy = vx * (1 - dt), vy * (1 - dt) end
    end

    -- ── avancer, contourner ──
    local reste, x0, y0, z0 = dt, x, y, z
    for _ = 1, 4 do
        if reste <= 0 or (vx == 0 and vy == 0 and vz == 0) then break end
        local mx, my, mz = vx * reste, vy * reste, vz * reste
        tr = Trace(x, y, z, x + mx, y + my, z + mz)
        if tr.StartSolid then
            -- pris dans un raccord de la neige : on ressort par le haut sans perdre sa vitesse
            local zh = Sortir(x, y, z)
            if not zh then
                z = z + 60 * dt
                st.co = (st.co or 0) + dt
                break
            end
            z = zh
            tr = Trace(x, y, z, x + mx, y + my, z + mz)
            if tr.StartSolid then break end
        end
        st.co = 0
        local p = tr.HitPos
        local fr = tr.Fraction
        if fr >= 1 then x, y, z = p.x, p.y, p.z break end
        local n = tr.HitNormal
        local hx, hy, hz = n.x, n.y, n.z
        x, y, z = p.x, p.y, p.z
        reste = reste * (1 - fr)
        local vn = vx * hx + vy * hy + vz * hz
        -- l'arête d'un raccord se lit comme une pente raide et lancerait la luge en l'air : si l'on peut la passer, on la passe
        local raide = sol and vn < -200 and hz >= G.sol_min and hx * nx + hy * ny + hz * nz < 0.9
        local ax, ay, az
        if raide then ax, ay, az = Enjamber(x, y, z, vx * reste, vy * reste) end
        if ax then
            x, y, z, reste = ax, ay, az, 0
        elseif hz >= G.sol_min then
            -- la neige remonte : la vitesse suit la pente
            local v1 = sqrt(vx * vx + vy * vy + vz * vz)
            if vn < 0 then vx, vy, vz = vx - hx * vn, vy - hy * vn, vz - hz * vn end
            local v2 = sqrt(vx * vx + vy * vy + vz * vz)
            if sol and v2 > 1 then
                local f = min(v1 / v2, 1.12)
                vx, vy, vz = vx * f, vy * f, vz * f
            elseif vn < -120 then
                st.at = max(st.at, -vn)
            end
            st.nx, st.ny, st.nz, st.g = hx, hy, hz, 1
        else
            -- une marche basse se passe, un mur renvoie
            local passe = false
            if sol then
                ax, ay, az = Enjamber(x, y, z, vx * reste, vy * reste)
                if ax then x, y, z, passe, reste = ax, ay, az, true, 0 end
            end
            if not passe and vn < 0 then
                st.ch = max(st.ch, -vn)
                local f = 1 - min(G.choc, -vn / 2600)
                vx, vy, vz = (vx - hx * vn * 1.18) * f, (vy - hy * vn * 1.18) * f, (vz - hz * vn * 1.18) * f
                if sol and vz > 0 then vz = min(vz, 60) end
            elseif not passe then
                break
            end
        end
    end

    -- un raccord de la neige peut retenir la luge sur place : on l'enjambe
    if st.g == 1 and reste > dt * 0.5 and vx * vx + vy * vy > 900 and abs(x - x0) + abs(y - y0) < 0.5 then
        local ax, ay, az = Enjamber(x, y, z, vx * reste, vy * reste)
        if ax then x, y, z = ax, ay, az end
    end

    -- calée dans un angle, entre deux faces raides : sa vitesse ne monte pas dans le vide, et si elle n'en sort pas
    -- seule en une seconde et demie, le serveur la remet en piste comme une luge prise dans un mur
    local v2 = vx * vx + vy * vy + vz * vz
    if v2 * dt * dt > 4 and (x - x0) ^ 2 + (y - y0) ^ 2 + (z - z0) ^ 2 < v2 * dt * dt * 0.01 then
        if st.ca == 0 then st.cv = sqrt(v2) end
        st.ca = st.ca + dt
        local f = min(1, st.cv / sqrt(v2))
        vx, vy, vz = vx * f, vy * f, vz * f
        st.co = max(st.co or 0, st.ca - 0.8)
    else
        st.ca = 0
    end

    -- ── le bourrelet de neige au bord ──
    i, s, ecart, larg, _, _, r, j = L.Situer(T, x, y, z, i, r, j)
    local demi = larg / 2 - 18
    if abs(ecart) > demi and not fini then
        local sg = ecart > 0 and 1 or -1
        local ox, oy
        if r > 0 then ox, oy = T.raccourcis[r].rx[j] * sg, T.raccourcis[r].ry[j] * sg else ox, oy = T.rx[i] * sg, T.ry[i] * sg end
        local vo = vx * ox + vy * oy
        local rappel = min(220, (abs(ecart) - demi) * 6)
        if vo > 0 then
            st.ch = max(st.ch, vo)
            local f = 1 - min(G.bord, vo / 2600)
            vx, vy, vz = (vx - ox * vo * 1.15) * f, (vy - oy * vo * 1.15) * f, vz * f
            vo = -vo * 0.15 * f
        end
        if vo > -rappel then vx, vy = vx - ox * (vo + rappel), vy - oy * (vo + rappel) end
    end

    zr = L.Rampe(T, x, y)
    if zr and z < zr then z = zr end

    vh = sqrt(vx * vx + vy * vy)
    if vh > 30 then st.y = deg(atan2(vy, vx)) end
    st.i, st.ps, st.ec, st.r, st.j = i, s, ecart, r, j
    if c.kart then L.KartApres(st, b, dt, fini) end
    return x, y, z, vx, vy, vz
end

-- ── Le déplacement du moteur, remplacé ──────────────────────────────────────

local ANNEAU = 128
local touches = {}
local vPos, vVit = Vector(), Vector()

--- L'état d'où repart cette commande.
local function EtatAvant(c, n)
    if SERVER or n == 0 then return c.st end
    local r = c.anneau[(n - 1) % ANNEAU]
    if r and r.n == n - 1 then return r end
    return c.st
end

local function Deplacer(ply, mv)
    local c = L.Coureurs[ply]
    if not c then return end
    local n = 0
    if CLIENT then
        local cmd = ply:GetCurrentCommand()
        n = cmd and cmd:CommandNumber() or 0
    end
    local st = c.st
    if CLIENT and n ~= 0 then
        local case = n % ANNEAU
        local r = c.anneau[case] or {}
        c.anneau[case] = r
        L.CopierEtat(EtatAvant(c, n), r)
        r.n = n
        st = r
    end
    touches.gauche = mv:KeyDown(IN_MOVELEFT)
    touches.droite = mv:KeyDown(IN_MOVERIGHT)
    touches.avant = mv:KeyDown(IN_FORWARD)
    touches.arriere = mv:KeyDown(IN_BACK)
    touches.saut = mv:KeyDown(IN_JUMP)
    touches.tir = c.kart and mv:KeyDown(IN_BULLRUSH) or false        -- le clic, déplacé là où aucune arme ne le voit

    local dt = FrameTime()
    local o, v = mv:GetOrigin(), mv:GetVelocity()
    local ox, oy, oz = o.x, o.y, o.z
    -- un passant ou un objet sur la piste : le moteur croit le coureur coincé et le ramène en arrière. La place calculée
    -- prime ; plus loin, c'est une téléportation, et on la suit.
    if SERVER and c.px then
        local d = abs(ox - c.px) + abs(oy - c.py) + abs(oz - c.pz)
        if d > 0.1 and d < 400 then ox, oy, oz = c.px, c.py, c.pz end
    end
    c.servi = nil
    local x, y, z, vx, vy, vz = L.Pas(st, ox, oy, oz, v.x, v.y, v.z, touches, CurTime(), dt, c)
    vPos:SetUnpacked(x, y, z)
    vVit:SetUnpacked(vx, vy, vz)
    mv:SetOrigin(vPos)
    mv:SetVelocity(vVit)
    if SERVER then
        c.px, c.py, c.pz = x, y, z
        L.ApresPas(ply, c, ox, oy, oz, x, y, z, vx, vy, vz, dt)
    elseif IsFirstTimePredicted() then
        if st ~= c.st then L.CopierEtat(st, c.st) end
        if L.PasLocal then L.PasLocal(c, st, vx, vy, vz) end
    end
    return true
end

--- Pose ou retire l'écouteur selon qu'il y a des coureurs.
function L.VeillerConduite()
    if next(L.Coureurs) ~= nil then
        hook.Add("Move", "ARK_Luge_Conduite", Deplacer)
    else
        hook.Remove("Move", "ARK_Luge_Conduite")
    end
end
L.VeillerConduite()

-- Ni dash ni double saut sur la luge (le serveur et l'écran du coureur posent la même question).
hook.Add("Ark_DeplacementRefuse", "ARK_Luge", function(ply)
    if L.Coureurs[ply] then return true end
end)

