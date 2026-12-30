-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_sol.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN SUIKO, BRIQUE COMMUNE : LE SOL QUI S'OUVRE (client).
--
-- Slayn, 10/12/2026 : « Je veux pas des arbres qui apparaissent comme ça… quelque chose qui sort du sol, qui a un effet
-- sur le sol, qu'il y a un petit tremblement, du post-process ». Une technique ne pose donc jamais sa plante : elle ouvre
-- d'abord le sol avec SOL.Ouvrir, et la plante sort du trou. Quatre temps, les memes pour tout le clan :
--   annonce   les fissures courent du centre vers le bord, la lumiere monte dedans ;
--   montee    les dalles se dressent, du centre vers le bord, la terre vole ; secousse pour les joueurs proches ;
--   tenue     plus rien ne bouge : les dalles sont cuites en quelques maillages ;
--   retombee  les dalles redescendent et rentrent sous le sol, la lumiere s'eteint.
-- Forme « jardin » (arbre geant) : seules les dalles du pied restent dressees. Les autres, loin du trou, se soulevent
-- pendant la montee puis se recouchent a l'heure `retrait`, du centre vers le bord, quand les fleurs arrivent.
-- Forme « haie » (ronces) : pas un disque, un arc de cercle, tourne par `lacet` ; tout s'y lit du milieu vers les bouts.
-- Le dessus d'une dalle porte la texture du sol touche (grille de secours par matiere de surface : le relief de la map
-- ne donne pas la sienne). Tout est dans le jeu de base : rien a publier pour cette brique.
--
-- COUT : on ne rapetisse rien pres du joueur, on retire ce qui ne se voit pas (S.LOD).
--   niveau 3  moins de 40 m : toutes les dalles, fissures, terre qui vole ;
--   niveau 2  moins de 90 m : une dalle sur trois (les plus hautes), fissures ;
--   niveau 1  au-dela : la lueur seule ;   niveau 0 ou hors champ : rien.
-- Les formes sont construites une fois pour tous (SOL.Preparer, une poignee de maillages par image).
-- La geometrie (SOL.Dalles, SOL.MaillerDalle, SOL.Fissures) est du Lua pur : la planche hors jeu dessine ces sommets.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local SOL = S.SOL or {}
S.SOL = SOL
local LOD = S.LOD or {}
S.LOD = LOD

local floor, sqrt, min, max = math.floor, math.sqrt, math.min, math.max
local cos, sin, exp = math.cos, math.sin, math.exp

-- ── Distance et champ de vision ────────────────────────────────────────────────────────────────────────────────────
LOD.PRES, LOD.MOYEN, LOD.LOIN = 1600, 3600, 12000

--- 3 pres, 2 moyen, 1 loin, 0 rien ; la distance se compte depuis le BORD de l'effet (une chose enorme reste pleine).
function LOD.Niveau(oeil, pos, rayon)
    local d = oeil:Distance(pos) - rayon
    if d > LOD.LOIN then return 0 elseif d > LOD.MOYEN then return 1 elseif d > LOD.PRES then return 2 end
    if S.CV_FX and not S.CV_FX:GetBool() then return 2 end
    return 3
end

local CV_ULTRA
--- petit PC : /fps ULTRA, ou effets du clan coupes
function LOD.Petit()
    if S.CV_FX and not S.CV_FX:GetBool() then return true end
    CV_ULTRA = CV_ULTRA or GetConVar("ark_ultra_extreme")
    return CV_ULTRA ~= nil and CV_ULTRA:GetBool()
end

--- la sphere (pos, rayon) touche-t-elle le champ de vision ? demi = cosinus du demi-angle de la vue (large par defaut)
function LOD.EnVue(oeil, avant, pos, rayon, demi)
    local x, y, z = pos.x - oeil.x, pos.y - oeil.y, pos.z - oeil.z
    local d2 = x * x + y * y + z * z
    if d2 <= rayon * rayon then return true end
    local devant = x * avant.x + y * avant.y + z * avant.z
    if devant < -rayon then return false end
    local c = demi or 0.42 -- 65 degres de chaque cote : couvre un champ de 100 en ecran large, coins compris
    -- cone elargi de la sphere : distance du centre a la surface du cone
    local cote = sqrt(max(0, d2 - devant * devant))
    return cote * c - devant * sqrt(1 - c * c) <= rayon
end

-- ── Geometrie (Lua pur, aucune API du jeu) : tout est dans un disque de rayon 1 ─────────────────────────────────────
local function Graine(s)
    local x = s % 2147483647
    if x <= 0 then x = x + 2147483646 end
    return function(a, b)
        x = x * 16807 % 2147483647
        local r = (x - 1) / 2147483646
        if a then return a + (b - a) * r end
        return r
    end
end
SOL.Graine = Graine

--- garde le cote (p - (px, py)) . (nx, ny) <= 0 d'un polygone plat { x1, y1, x2, y2, ... }
local function Couper(poly, px, py, nx, ny)
    local out, n = {}, #poly
    for i = 1, n, 2 do
        local j = (i + 1) % n + 1
        local ax, ay, bx, by = poly[i], poly[i + 1], poly[j], poly[j + 1]
        local da, db = (ax - px) * nx + (ay - py) * ny, (bx - px) * nx + (by - py) * ny
        if da <= 0 then out[#out + 1] = ax out[#out + 1] = ay end
        if (da < 0 and db > 0) or (da > 0 and db < 0) then
            local k = da / (da - db)
            out[#out + 1] = ax + (bx - ax) * k
            out[#out + 1] = ay + (by - ay) * k
        end
    end
    return out
end

--- Le disque casse en n dalles (cellules de Voronoi), avec un trou au centre (la plante en sort). SOL.Semer pose les
--- centres, SOL.Tailler coupe `lot` dalles et rend true a la fin : 84 dalles d'un coup feraient 1,4 Mo en une image.
--- Les dalles sont dans `out` : { x, y, d, a, poly = { x, y, ... } relatif au centre de la dalle, alea }
function SOL.Semer(graine, n, trou)
    local rnd = Graine(graine)
    local g = {}
    for i = 1, n do
        local r = sqrt(trou * trou + (1 - trou * trou) * (i - 0.5) / n) * rnd(0.93, 1.05)
        local a = i * 2.39996 + rnd(-0.28, 0.28)
        g[i] = { r * cos(a), r * sin(a) }
    end
    return { g = g, rnd = rnd, graine = graine, n = n, trou = trou, fait = 0, out = {} }
end

function SOL.Tailler(semis, lot)
    local g, rnd, graine, n, trou, out = semis.g, semis.rnd, semis.graine, semis.n, semis.trou, semis.out
    local dernier = min(n, semis.fait + lot)
    for i = semis.fait + 1, dernier do
        local gx, gy = g[i][1], g[i][2]
        local poly = {}
        for k = 0, 19 do
            local a = k / 20 * 6.28319
            local r = 1 + 0.06 * sin(5 * a + graine)
            poly[#poly + 1] = r * cos(a)
            poly[#poly + 1] = r * sin(a)
        end
        for j = 1, n do
            if j ~= i and #poly >= 6 then
                local nx, ny = g[j][1] - gx, g[j][2] - gy
                poly = Couper(poly, (g[j][1] + gx) / 2, (g[j][2] + gy) / 2, nx, ny)
            end
        end
        local lg = sqrt(gx * gx + gy * gy)
        if #poly >= 6 then poly = Couper(poly, gx / lg * trou, gy / lg * trou, -gx / lg, -gy / lg) end
        if #poly >= 6 then
            local cx, cy, m = 0, 0, #poly / 2
            for k = 1, #poly, 2 do cx, cy = cx + poly[k], cy + poly[k + 1] end
            cx, cy = cx / m, cy / m
            local rel = {}
            for k = 1, #poly, 2 do
                rel[k] = (poly[k] - cx) * 0.94
                rel[k + 1] = (poly[k + 1] - cy) * 0.94
            end
            local a = math.atan2(cy, cx)
            local axe = a + rnd(-0.75, 0.75) -- chacune bascule un peu de travers : un sol casse, pas une corolle
            out[#out + 1] = { x = cx, y = cy, d = sqrt(cx * cx + cy * cy), a = a, ux = -sin(axe), uy = cos(axe), poly = rel, alea = rnd(0.55, 1.45) }
        end
    end
    semis.fait = dernier
    return dernier >= n
end

--- Un arc casse en dalles, meme principe. arc = { rayon, demi (angle), large (demi-largeur) }, en fraction du rayon du
--- chantier : le milieu de l'arc est a l'origine, son creux du cote -y. `d` : 0 au milieu, 1 aux bouts ; `w` : -1 a 1 en travers.
function SOL.SurArc(arc, u, w)
    local a, r = u * arc.demi, arc.rayon + w * arc.large
    return sin(a) * r, cos(a) * r - arc.rayon, a
end

function SOL.SemerArc(graine, n, arc)
    local rnd = Graine(graine)
    local g, rangs = {}, 3
    local col = floor(n / rangs)
    for i = 0, col * rangs - 1 do
        local r = i % rangs
        local u = ((floor(i / rangs) + 0.5 + (r % 2) * 0.5 - 0.25) / col * 2 - 1) + rnd(-0.30, 0.30) / col
        local w = (r - 1) * 0.62 + rnd(-0.16, 0.16)
        local x, y = SOL.SurArc(arc, u, w)
        g[i + 1] = { x, y, u, w }
    end
    return { g = g, rnd = rnd, arc = arc, n = #g, fait = 0, out = {} }
end

function SOL.TaillerArc(semis, lot)
    local g, rnd, arc, n, out = semis.g, semis.rnd, semis.arc, semis.n, semis.out
    local dernier = min(n, semis.fait + lot)
    for i = semis.fait + 1, dernier do
        local gx, gy, u, w = g[i][1], g[i][2], g[i][3], g[i][4]
        local a = u * arc.demi
        local tx, ty, nx, ny = cos(a), -sin(a), sin(a), cos(a) -- le long de l'arc ; en travers, vers le dehors
        -- le morceau de bande autour du centre : bord dechire, bouts arrondis
        local dehors, dedans = (1 - w) * arc.large * rnd(0.8, 1.15), (1 + w) * arc.large * rnd(0.8, 1.15)
        local l = 0.32
        local poly = { gx - tx * l - nx * dedans, gy - ty * l - ny * dedans, gx + tx * l - nx * dedans, gy + ty * l - ny * dedans,
            gx + tx * l + nx * dehors, gy + ty * l + ny * dehors, gx - tx * l + nx * dehors, gy - ty * l + ny * dehors }
        for j = 1, n do
            if j ~= i and #poly >= 6 then
                poly = Couper(poly, (g[j][1] + gx) / 2, (g[j][2] + gy) / 2, g[j][1] - gx, g[j][2] - gy)
            end
        end
        for c = -1, 1, 2 do
            if #poly >= 6 then
                local bx, by, ba = SOL.SurArc(arc, c, 0)
                poly = Couper(poly, bx, by, cos(ba) * c, -sin(ba) * c)
            end
        end
        if #poly >= 6 then
            local cx, cy, m = 0, 0, #poly / 2
            for k = 1, #poly, 2 do cx, cy = cx + poly[k], cy + poly[k + 1] end
            cx, cy = cx / m, cy / m
            local rel = {}
            for k = 1, #poly, 2 do
                rel[k] = (poly[k] - cx) * 0.94
                rel[k + 1] = (poly[k + 1] - cy) * 0.94
            end
            -- une dalle bascule loin de la ligne des tiges : le bord cote tiges se dresse
            local cote = w < 0 and -1 or 1
            local vers = math.atan2(ny * cote, nx * cote)
            local axe = vers + rnd(-0.6, 0.6)
            out[#out + 1] = { x = cx, y = cy, d = min(1, math.abs(u)), w = w, a = vers, ux = -sin(axe), uy = cos(axe), poly = rel, alea = rnd(0.55, 1.45) }
        end
    end
    semis.fait = dernier
    return dernier >= n
end

--- toutes les dalles d'un coup (tests, planche hors jeu)
function SOL.Dalles(graine, n, trou)
    local semis = SOL.Semer(graine, n, trou)
    SOL.Tailler(semis, n)
    return semis.out
end

--- Une dalle en triangles : dessus (texture du sol) et flancs (terre), qui rentrent vers le bas. Sommets
--- { x, y, z, u, v, lumiere }. Le bord est recoupe pour un contour cassant.
function SOL.MaillerDalle(d, epais, rnd)
    local p, q = d.poly, {}
    local n = #p / 2
    for i = 0, n - 1 do
        local ax, ay = p[2 * i + 1], p[2 * i + 2]
        local j = (i + 1) % n
        local bx, by = p[2 * j + 1], p[2 * j + 2]
        q[#q + 1] = { ax, ay }
        local l = sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
        if l > 0.12 then
            local e = rnd(-0.10, 0.10) * l
            q[#q + 1] = { (ax + bx) / 2 - (by - ay) / l * e, (ay + by) / 2 + (bx - ax) / l * e }
        end
    end
    local dessus, flancs, m = {}, {}, #q
    local bas = {}
    for i = 1, m do
        local x, y = q[i][1], q[i][2]
        bas[i] = { x * 0.96 + rnd(-0.006, 0.006), y * 0.96 + rnd(-0.006, 0.006), -0.34 * epais * rnd(0.8, 1.2),
            x * 0.66 + rnd(-0.012, 0.012), y * 0.66 + rnd(-0.012, 0.012), -epais * rnd(0.8, 1.2) }
    end
    local function Mettre(t, x, y, z, u, v, l) t[#t + 1] = { x, y, z, u, v, l } end
    for i = 1, m do
        local j = i % m + 1
        local ax, ay, bx, by = q[i][1], q[i][2], q[j][1], q[j][2]
        -- (Source : face visible = sens horaire vu de dessus)
        Mettre(dessus, 0, 0, 0.01, d.x, d.y, 1)
        Mettre(dessus, bx, by, 0, d.x + bx, d.y + by, 0.92)
        Mettre(dessus, ax, ay, 0, d.x + ax, d.y + ay, 0.92)
        local A, B = bas[i], bas[j]
        local nx, ny = by - ay, ax - bx
        local l = sqrt(nx * nx + ny * ny) + 1e-6
        local e = 0.62 + 0.20 * (nx * 0.6 + ny * 0.35) / l -- un cote plus clair que l'autre : le volume se lit
        local u0, u1 = (ax * -ny + ay * nx) / l, (bx * -ny + by * nx) / l
        local function Bande(x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, l1, l2)
            Mettre(flancs, x1, y1, z1, u0, -z1, l1) Mettre(flancs, x2, y2, z2, u1, -z2, l1) Mettre(flancs, x3, y3, z3, u1, -z3, l2)
            Mettre(flancs, x1, y1, z1, u0, -z1, l1) Mettre(flancs, x3, y3, z3, u1, -z3, l2) Mettre(flancs, x4, y4, z4, u0, -z4, l2)
        end
        Bande(ax, ay, 0, bx, by, 0, B[1], B[2], B[3], A[1], A[2], A[3], e, e * 0.9)
        Bande(A[1], A[2], A[3], B[1], B[2], B[3], B[4], B[5], B[6], A[4], A[5], A[6], e * 0.9, e * 0.45)
    end
    return dessus, flancs
end

--- Les fissures : n branches qui partent du trou en zigzag et se divisent. SOL.ANNEAUX listes de triangles (l'onde les
--- allume l'une apres l'autre). Sommets { x, y, intensite } : la largeur se fond sur les bords, sans texture.
--- Une liste de plus, SOL.NAPPE : la lumiere sous les dalles, vue par les joints une fois le sol leve.
SOL.ANNEAUX, SOL.NAPPE = 5, 6
function SOL.Fissures(graine, n, trou, arc)
    local rnd = Graine(graine * 31 + 7)
    local out = {}
    for i = 1, SOL.NAPPE do out[i] = {} end
    local function Trait(ax, ay, bx, by, wa, wb, ia, ib)
        local dx, dy = bx - ax, by - ay
        local l = sqrt(dx * dx + dy * dy)
        if l < 1e-5 then return end
        local nx, ny = -dy / l, dx / l
        local d = sqrt(((ax + bx) / 2) ^ 2 + ((ay + by) / 2) ^ 2)
        local t = out[min(SOL.ANNEAUX, floor(min(d, 0.999) * SOL.ANNEAUX) + 1)]
        for c = -1, 1, 2 do
            local xa, ya, xb, yb = ax + nx * wa * c, ay + ny * wa * c, bx + nx * wb * c, by + ny * wb * c
            t[#t + 1] = { ax, ay, ia } t[#t + 1] = { bx, by, ib } t[#t + 1] = { xb, yb, 0 }
            t[#t + 1] = { ax, ay, ia } t[#t + 1] = { xb, yb, 0 } t[#t + 1] = { xa, ya, 0 }
        end
    end
    local function Branche(x, y, a, reste, w, prof)
        local pas = 0.085
        local total = reste
        while reste > 0 do
            local a2 = a + rnd(-0.55, 0.55)
            local l = pas * rnd(0.7, 1.3)
            local x2, y2 = x + cos(a2) * l, y + sin(a2) * l
            local k, k2 = reste / total, max(0, reste - l) / total
            Trait(x, y, x2, y2, w * k + 0.002, w * k2 + 0.001, 0.35 + 0.65 * k, 0.35 + 0.65 * k2)
            if prof < 2 and rnd() < 0.30 then Branche(x2, y2, a2 + (rnd() < 0.5 and -1 or 1) * rnd(0.5, 1.0), reste * rnd(0.35, 0.6), w * k * 0.6, prof + 1) end
            x, y, reste = x2, y2, reste - l
        end
    end
    if arc then
        -- deux longues fissures le long des tiges, du milieu vers les bouts, et leurs branches en travers
        local nappe = out[SOL.NAPPE]
        for c = -1, 1, 2 do
            for rang = -1, 1, 2 do
                local x, y = SOL.SurArc(arc, 0, rang * 0.3)
                for i = 1, n do
                    local u = i / n
                    local x2, y2, a2 = SOL.SurArc(arc, c * u, rang * 0.35 + rnd(-0.42, 0.42))
                    Trait(x, y, x2, y2, 0.020 * (1.15 - 0.6 * u), 0.020 * (1.15 - 0.6 * u), 1, 1)
                    if rnd() < 0.55 then Branche(x2, y2, 1.5708 * rang - a2 + rnd(-0.6, 0.6), arc.large * rnd(0.5, 1.3), 0.012, 1) end
                    x, y = x2, y2
                end
            end
        end
        local function Coin(u, w, l)
            local x, y = SOL.SurArc(arc, u, w)
            nappe[#nappe + 1] = { x, y, l }
        end
        for i = -8, 7 do
            local u, v = i / 8, (i + 1) / 8
            local lu, lv = 0.6 * (1 - u * u), 0.6 * (1 - v * v)
            for c = -1, 1, 2 do
                Coin(u, 0, lu) Coin(v, 0, lv) Coin(v, c * 1.1, 0)
                Coin(u, 0, lu) Coin(v, c * 1.1, 0) Coin(u, c * 1.1, 0)
            end
        end
        return out
    end
    for i = 0, 23 do
        local a, b = i / 24 * 6.28319, (i + 1) / 24 * 6.28319
        local ca, sa, cb, sb = cos(a), sin(a), cos(b), sin(b)
        local t = out[SOL.NAPPE]
        t[#t + 1] = { 0, 0, 0.75 } t[#t + 1] = { cb * 0.34, sb * 0.34, 0.42 } t[#t + 1] = { ca * 0.34, sa * 0.34, 0.42 }
        t[#t + 1] = { ca * 0.34, sa * 0.34, 0.42 } t[#t + 1] = { cb * 0.34, sb * 0.34, 0.42 } t[#t + 1] = { cb * 0.8, sb * 0.8, 0 }
        t[#t + 1] = { ca * 0.34, sa * 0.34, 0.42 } t[#t + 1] = { cb * 0.8, sb * 0.8, 0 } t[#t + 1] = { ca * 0.8, sa * 0.8, 0 }
    end
    for i = 1, n do
        local a = (i + rnd(-0.3, 0.3)) / n * 6.28319
        Branche(cos(a) * trou * 0.6, sin(a) * trou * 0.6, a, (1 - trou) * rnd(0.75, 1.1), 0.022, 0)
    end
    return out
end

-- ── Les temps ──────────────────────────────────────────────────────────────────────────────────────────────────────
--- sortie qui depasse un peu puis revient : la terre pousse, elle ne glisse pas
local function Elan(k)
    if k <= 0 then return 0 elseif k >= 1 then return 1 end
    local c = k - 1
    return 1 + 2.3 * c * c * c + 1.3 * c * c
end
SOL.Elan = Elan
local function Doux(k) if k <= 0 then return 0 elseif k >= 1 then return 1 end return k * k * (3 - 2 * k) end
SOL.Doux = Doux

SOL.VAGUE, SOL.RECOUCHE = 0.6, 0.45 -- retrait d'une dalle de passage : retard au bord, duree
local ETAL = 0.55 -- part de la montee qui separe la premiere dalle (centre) de la derniere (bord)

--- levee d'une dalle (0 sous le sol, 1 en place) a l'age t ; d = sa distance au centre, 0 a 1
function SOL.Levee(T, t, d)
    local u = t - T.annonce
    if u <= 0 then return 0 end
    if T.retrait and d > T.garde then
        return Elan((u - d * ETAL * T.montee) / (T.montee * (1 - ETAL))) * (1 - Doux((t - T.retrait - d * SOL.VAGUE) / SOL.RECOUCHE))
    end
    local fin = T.annonce + T.montee + T.tenue
    if t < fin then
        local dur = T.montee * (1 - ETAL)
        return Elan((u - d * ETAL * T.montee) / dur)
    end
    -- retombee : le bord d'abord, le centre en dernier
    local dur = T.retombee * (1 - ETAL)
    return 1 - Doux((t - fin - (1 - d) * ETAL * T.retombee) / dur)
end

--- lumiere d'un anneau de fissures (1 = le plus proche du centre)
function SOL.Lueur(T, t, anneau)
    local k = (anneau - 0.5) / SOL.ANNEAUX
    local a = Doux((t - k * T.annonce * 0.8) / max(0.05, T.annonce * 0.35))
    -- la nappe n'annonce rien (un rond plat par terre) : elle vient avec les dalles
    if anneau == SOL.NAPPE then a = Doux((t - T.annonce) / (T.montee * 0.5)) end
    local pic = T.annonce + T.montee
    local tenue = 1 - 0.62 * Doux((t - pic) / 0.8)
    local fin = pic + T.tenue
    return a * tenue * (1 - Doux((t - fin) / max(0.05, T.retombee)))
end

--- plan moyen du sol : pente x, pente y (par unite du disque) et hauteur au centre ; z[k] = false : pas de sol
function SOL.Pente(dalles, z)
    local n, sx, sy, sz, xx, yy, xy, xz, yz = 0, 0, 0, 0, 0, 0, 0, 0, 0
    for k = 1, #dalles do
        local h = z[k]
        if h then
            local x, y = dalles[k].x, dalles[k].y
            n, sx, sy, sz = n + 1, sx + x, sy + y, sz + h
            xx, yy, xy, xz, yz = xx + x * x, yy + y * y, xy + x * y, xz + x * h, yz + y * h
        end
    end
    if n < 4 then return 0, 0, n > 0 and sz / n or nil end
    local mx, my, mz = sx / n, sy / n, sz / n
    xx, yy, xy, xz, yz = xx - n * mx * mx, yy - n * my * my, xy - n * mx * my, xz - n * mx * mz, yz - n * my * mz
    local det = xx * yy - xy * xy
    if det < 1e-6 then return 0, 0, mz end
    local a, b = (xz * yy - yz * xy) / det, (yz * xx - xz * xy) / det
    return a, b, mz - a * mx - b * my
end

--- hauteur et bascule d'une dalle, en fraction du rayon et en radians : forte pres du trou, nulle au bord
function SOL.Relief(d, trou, alea, r)
    if r then
        -- une couronne de dalles dressees autour du pied, puis un sol casse a peine souleve
        local x, y = (d - r.place) / r.large, max(0, d - r.place) / r.large
        return r.haut * exp(-x * x) * alea + r.fond * (1 - d) * alea, r.bascule * exp(-y * y) * (0.6 + 0.4 * alea) + 0.05 * alea
    end
    local x = (d - trou * 1.5) / 0.26
    return 0.25 * exp(-x * x) * alea + 0.035 * (1 - d) * alea, 0.85 * exp(-max(0, d - trou * 1.4) / 0.26) * (0.6 + 0.4 * alea)
end

--- pour l'arc : dresse le long des tiges, presque a plat au bord de la bande
function SOL.ReliefArc(w, alea)
    local x = w / 0.75
    return 0.075 * exp(-x * x) * alea + 0.012 * alea, (0.20 + 0.42 * exp(-x * x)) * (0.6 + 0.4 * alea)
end

if not CLIENT then return end

-- ── Formes partagees ───────────────────────────────────────────────────────────────────────────────────────────────
-- deux tailles de casse : grande (arbre, haie, corolles) et petite (bourgeon, pied d'une tige)
SOL.FORMES = {
    grande = { graine = 5, n = 36, trou = 0.14, epais = 0.16, branches = 11 },
    jardin = { graine = 23, n = 84, trou = 0.17, epais = 0.085, branches = 15, garde = 0.36,
        relief = { place = 0.22, large = 0.085, haut = 0.085, fond = 0.016, bascule = 0.62 } },
    petite = { graine = 11, n = 16, trou = 0.20, epais = 0.22, branches = 7 },
    -- arc de 14 m, demi-largeur 1,7 m, pour un chantier de 300 u de rayon (memes nombres que la haie, cl_ronces.lua)
    haie = { graine = 31, n = 45, epais = 0.11, branches = 9, arc = { rayon = 380 / 300, demi = 0.75, large = 0.23 } },
}
local TERRE = Vector(1, 1, 1)

local function MatSol(nom, tex)
    return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$vertexcolor"] = "1", ["$nocull"] = "1" })
end
local MAT_TERRE = MatSol("ark_suiko_sol_terre1", "nature/dirtfloor006a")
local MAT_LUEUR = CreateMaterial("ark_suiko_sol_lueur1", "UnlitGeneric",
    { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$additive"] = "1", ["$nocull"] = "1" })
local MAT_GLOW = Material("sprites/light_glow02_add")
local MAT_FUMEE = Material("particle/particle_smokegrenade")
local MAT_MOTTE = Material("effects/fleck_cement1")

-- matiere de surface -> texture du jeu de base
local PAR_MATIERE = {
    grass = "nature/grassfloor002a", dirt = "nature/dirtfloor006a", mud = "nature/mudfloor001a", sand = "nature/sandfloor005a",
    snow = "nature/snowfloor001a", ice = "nature/snowfloor001a", gravel = "nature/gravelfloor002a", rock = "nature/rockfloor005a",
    concrete = "nature/rockfloor005a", tile = "nature/rockfloor005a", brick = "nature/rockfloor005a", boulder = "nature/rockfloor005a",
}
local parTexture, nTextures = {}, 0
--- le materiau du dessus des dalles pour ce point du sol (un par texture rencontree, 12 au plus)
function SOL.MateriauDe(tr)
    local tex
    local h = tr.HitTexture
    -- le relief et les modeles ne disent pas leur texture (« **displacement** », « **studio** »)
    if h and h ~= "" and h:sub(1, 1) ~= "*" and not h:find("^[Tt][Oo][Oo][Ll][Ss]/") then
        local m = Material(h)
        local t = not m:IsError() and m:GetTexture("$basetexture")
        if t and not t:IsError() then tex = t:GetName() end
    end
    if not tex then
        local s = string.lower(util.GetSurfacePropName(tr.SurfaceProps or 0) or "")
        tex = PAR_MATIERE[s]
        if not tex then
            for cle, v in pairs(PAR_MATIERE) do if s:find(cle, 1, true) then tex = v break end end
        end
        tex = tex or PAR_MATIERE.dirt
    end
    if parTexture[tex] then return parTexture[tex] end
    if nTextures >= 12 then return MAT_TERRE end
    nTextures = nTextures + 1
    parTexture[tex] = MatSol("ark_suiko_sol_t" .. nTextures, tex)
    return parTexture[tex]
end

local VC = Vector()
local function Ecrire(im, tris, teinte)
    mesh.Begin(im, MATERIAL_TRIANGLES, #tris / 3)
    for i = 1, #tris do
        local v = tris[i]
        local l = 255 * v[6] * teinte
        VC:SetUnpacked(v[1], v[2], v[3])
        mesh.Position(VC)
        mesh.TexCoord(0, v[4], v[5])
        mesh.Color(l, l, l, 255)
        mesh.AdvanceVertex()
    end
    mesh.End()
end

--- Construit un morceau d'une forme ; rend true quand elle est prete. A inscrire par la technique qui s'en sert :
--- FX.Prechauffer(function() return S.SOL.Preparer("grande") end) : 12 dalles taillees, puis 4 maillees, par image.
function SOL.Preparer(nom)
    local f = SOL.FORMES[nom]
    if f.prete then return true end
    if not f.dalles then
        f.semis = f.semis or (f.arc and SOL.SemerArc(f.graine, f.n, f.arc) or SOL.Semer(f.graine, f.n, f.trou))
        if not (f.arc and SOL.TaillerArc or SOL.Tailler)(f.semis, 12) then return false end
        f.dalles, f.semis = f.semis.out, nil
        f.rnd = Graine(f.graine * 97 + 1)
        f.fait = 0
        for _, d in ipairs(f.dalles) do
            if f.arc then d.h, d.b = SOL.ReliefArc(d.w, d.alea) else d.h, d.b = SOL.Relief(d.d, f.trou, d.alea, f.relief) end
        end
        -- les plus hautes d'abord : de loin, on n'en garde que le premier tiers
        table.sort(f.dalles, function(a, b) return a.h > b.h end)
        return false
    end
    -- (les fissures ont leur propre image, apres la derniere dalle)
    local dernier = f.fait
    for _ = 1, 4 do
        local d = f.dalles[f.fait + 1]
        if not d then break end
        d.dessus, d.flancs = SOL.MaillerDalle(d, f.epais, f.rnd)
        d.imDessus, d.imFlancs = Mesh(), Mesh()
        Ecrire(d.imDessus, d.dessus, 1)
        Ecrire(d.imFlancs, d.flancs, 1)
        f.fait = f.fait + 1
    end
    if f.fait > dernier then return false end
    f.anneaux = {}
    for i, t in ipairs(SOL.Fissures(f.graine, f.branches, f.trou, f.arc)) do
        if #t > 0 then
            local im = Mesh()
            mesh.Begin(im, MATERIAL_TRIANGLES, #t / 3)
            for k = 1, #t do
                local v = t[k]
                VC:SetUnpacked(v[1], v[2], 0)
                mesh.Position(VC)
                mesh.TexCoord(0, 0, 0)
                mesh.Color(255 * v[3], 255 * v[3], 255 * v[3], 255)
                mesh.AdvanceVertex()
            end
            mesh.End()
            f.anneaux[i] = im
        end
    end
    f.prete = true
    return true
end

-- ── Chantiers ouverts ──────────────────────────────────────────────────────────────────────────────────────────────
local chantiers = {}
SOL.chantiers = chantiers
SOL.MAX = 8           -- au-dela, le plus ancien se referme
local TRACES = 12     -- traces de sol par image, tous chantiers confondus
local HAUT = Vector(0, 0, 1)

--- Ouvre le sol. o = { pos, rayon, forme = "grande" | "petite", temps = { annonce, montee, tenue, retombee },
---   teinte = { r, g, b }, secousse (0 = aucune), eclosion = nom d'un effet d'ecran joue au bout de la montee,
---   debut = heure de l'annonce (maintenant par defaut : un retardataire reprend le sol ou il en est),
---   lacet = angle en degres (forme « haie ») }
--- temps.retrait (forme « jardin ») : age ou les dalles de passage se recouchent.
--- Rend le chantier ; SOL.Fermer(ch) avance la retombee (technique coupee), SOL.Regler(ch, heure) la place.
function SOL.Ouvrir(o)
    local f = SOL.FORMES[o.forme or "grande"]
    while not SOL.Preparer(o.forme or "grande") do end
    if #chantiers >= SOL.MAX then SOL.Retirer(1) end
    local T = o.temps
    local ch = {
        o = Vector(o.pos), R = o.rayon, f = f, t0 = o.debut or CurTime(),
        T = { annonce = T.annonce, montee = T.montee, tenue = T.tenue, retombee = T.retombee, retrait = f.garde and T.retrait, garde = f.garde },
        teinte = o.teinte or { 176, 110, 255 }, secousse = o.secousse or 1, eclosion = o.eclosion,
        z = {}, trace = 0, parti = {}, mat = MAT_TERRE, lum = Vector(0.5, 0.5, 0.5), px = 0, py = 0, pz = o.pos.z, eclat = 0.6, uv = Matrix(), uvT = Matrix(),
        lx = 0, ly = 0, lacet = math.rad(o.lacet or 0), c = 1, s = 0,
    }
    if ch.lacet ~= 0 then ch.c, ch.s = cos(ch.lacet), sin(ch.lacet) end
    ch.fin = ch.t0 + T.annonce + T.montee + T.tenue + T.retombee
    local e = ch.R / 160 -- une texture de sol couvre 160 u environ
    ch.uv:SetScale(Vector(e, e, 1))
    ch.uvT:SetScale(Vector(e, e, 1))
    chantiers[#chantiers + 1] = ch
    return ch
end

local function JeterCuisson(ch)
    if not ch.cuits then return end
    for _, im in ipairs(ch.cuits) do im.a:Destroy() im.b:Destroy() end
    ch.cuits, ch.cuit, ch.paquets = nil, nil, nil
end

function SOL.Retirer(i)
    local ch = chantiers[i]
    if not ch then return end
    JeterCuisson(ch)
    if ch.em then ch.em:Finish() ch.em = nil end
    ch.ferme = true
    table.remove(chantiers, i)
end

function SOL.Fermer(ch)
    if ch.ferme then return end
    local t = CurTime() - ch.t0
    local debut = ch.T.annonce + ch.T.montee
    if t >= debut + ch.T.tenue then return end
    -- coupe en pleine montee : on laisse finir la montee, puis le sol se referme
    ch.T.tenue = max(0, t - debut)
    ch.fin = ch.t0 + debut + ch.T.tenue + ch.T.retombee
end

--- la retombee commencera a `heure` (jamais avant la fin de la montee)
function SOL.Regler(ch, heure)
    if ch.ferme then return end
    local T = ch.T
    T.tenue = max(0, heure - ch.t0 - T.annonce - T.montee)
    ch.fin = ch.t0 + T.annonce + T.montee + T.tenue + T.retombee
end

-- ── Secousse et ecran ──────────────────────────────────────────────────────────────────────────────────────────────
-- Effets d'ecran du clan, ajoutes au catalogue commun cote client seulement : JouerLocal les lit par leur nom, et la
-- numerotation du reseau (faite au chargement du catalogue) ne bouge pas.
if ARK_FX and ARK_FX.Presets then
    ARK_FX.Presets["suiko_annonce"] = { fadeIn = 0.35, hold = 0.45, fadeOut = 0.6, courbe = ARK_FX.DOUX,
        couleur = { brightness = -0.04, contrast = 1.08, colour = 0.72 } }
    ARK_FX.Presets["suiko_eclosion"] = { fadeIn = 0.05, hold = 0.12, fadeOut = 0.9, courbe = ARK_FX.COUP,
        couleur = { brightness = 0.05, contrast = 1.10, colour = 1.28, addr = 0.015, addb = 0.03 }, halo = 0.45,
        secousse = { amplitude = 1.6, frequence = 12 }, recul = 3 }
end

--- part de l'effet pour ce joueur : pleine jusqu'a `portee` / 3, puis elle tombe a zero a `portee`
function SOL.Part(oeil, pos, portee)
    return 1 - Doux((oeil:Distance(pos) - portee / 3) / (portee * 2 / 3))
end

function SOL.Ecran(nom, pos, portee, force)
    local k = SOL.Part(EyePos(), pos, portee) * (force or 1)
    if k > 0.03 and ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal(nom, k) end
end

function SOL.Secouer(pos, force, duree, portee)
    if force <= 0 or EyePos():DistToSqr(pos) > portee * portee then return end
    util.ScreenShake(pos, force, 9, duree, portee)
end

-- ── Vie des chantiers ──────────────────────────────────────────────────────────────────────────────────────────────
local DEPART, ARRIVEE, VEL, GRAV, PT = Vector(), Vector(), Vector(), Vector(), Vector()
local TR, TRES = { start = DEPART, endpos = ARRIVEE, mask = MASK_SOLID_BRUSHONLY }, {}
TR.output = TRES

local function Tracer(ch, x, y)
    local o = ch.o
    x, y = x * ch.c - y * ch.s, x * ch.s + y * ch.c
    DEPART:SetUnpacked(o.x + x * ch.R, o.y + y * ch.R, o.z + 96)
    ARRIVEE:SetUnpacked(o.x + x * ch.R, o.y + y * ch.R, o.z - 200)
    util.TraceLine(TR)
    return TRES
end

--- terre, mottes et poussiere quand une dalle perce
local function Percer(ch, d, z)
    if not ch.em then ch.em = ParticleEmitter(ch.o, false) end
    local em = ch.em
    if not em then return end
    PT:SetUnpacked(ch.o.x + (d.x * ch.c - d.y * ch.s) * ch.R, ch.o.y + (d.x * ch.s + d.y * ch.c) * ch.R, z + 4)
    local ca, sa = cos(d.a + ch.lacet), sin(d.a + ch.lacet)
    local f = (0.5 + min(1, d.h * 7)) * math.Clamp(ch.R / 420, 1, 2)
    local e = ch.eclat
    for _ = 1, 3 do
        local p = em:Add(MAT_MOTTE, PT)
        if p then
            VEL:SetUnpacked(ca * math.Rand(10, 90) + math.Rand(-40, 40), sa * math.Rand(10, 90) + math.Rand(-40, 40), math.Rand(140, 300) * f)
            GRAV:SetUnpacked(0, 0, -620)
            p:SetVelocity(VEL) p:SetGravity(GRAV)
            p:SetDieTime(math.Rand(0.8, 1.3))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(2.5, 7) * f) p:SetEndSize(1)
            p:SetRoll(math.Rand(0, 6.28)) p:SetRollDelta(math.Rand(-6, 6))
            p:SetColor(96 * e, 76 * e, 60 * e)
        end
    end
    local p = em:Add(MAT_FUMEE, PT)
    if p then
        VEL:SetUnpacked(ca * math.Rand(30, 70), sa * math.Rand(30, 70), math.Rand(20, 60))
        p:SetVelocity(VEL)
        p:SetAirResistance(60)
        p:SetDieTime(math.Rand(1.1, 1.8))
        p:SetStartAlpha(95) p:SetEndAlpha(0)
        p:SetStartSize(ch.R * 0.05) p:SetEndSize(ch.R * 0.17)
        p:SetRoll(math.Rand(0, 6.28)) p:SetRollDelta(math.Rand(-0.5, 0.5))
        p:SetColor(176 * e, 152 * e, 132 * e)
    end
end

hook.Add("Think", "ArkSuiko_Sol", function()
    if not chantiers[1] then return end
    local now = CurTime()
    local oeil = EyePos()
    local reste = TRACES
    for i = #chantiers, 1, -1 do
        local ch = chantiers[i]
        if now >= ch.fin then
            SOL.Retirer(i)
        else
            local t = now - ch.t0
            ch.niv = LOD.Niveau(oeil, ch.o, ch.R)
            local dalles = ch.f.dalles
            -- le sol sous chaque dalle, releve pendant l'annonce ; la premiere trace donne aussi matiere et lumiere
            while reste > 0 and ch.trace < #dalles do
                reste = reste - 1
                ch.trace = ch.trace + 1
                local d = dalles[ch.trace]
                local tr = Tracer(ch, d.x, d.y)
                -- pas de sol sous la dalle (bord d'une falaise, vide) : elle n'existe pas
                ch.z[ch.trace] = tr.Hit and not tr.StartSolid and tr.HitPos.z or false
                if not ch.vu and tr.Hit and not tr.StartSolid then
                    ch.vu = true
                    ch.mat = SOL.MateriauDe(tr)
                    VC:Set(tr.HitPos)
                    VC.z = VC.z + 8
                    ch.lum:Set(render.ComputeLighting(VC, HAUT))
                    ch.eclat = math.Clamp(0.2 + (ch.lum.x + ch.lum.y + ch.lum.z) * 0.5, 0.2, 1)
                end
            end
            if not ch.pente and ch.trace >= #dalles then
                ch.pente = true
                local a, b, c = SOL.Pente(dalles, ch.z)
                ch.lx, ch.ly, ch.pz = a, b, c or ch.o.z                       -- pente dans le repere de la forme
                ch.px, ch.py = a * ch.c - b * ch.s, a * ch.s + b * ch.c       -- et dans celui du monde
            end
            if not ch.a1 then
                ch.a1 = true
                if t < ch.T.annonce then SOL.Ecran("suiko_annonce", ch.o, ch.R * 4 + 400, 0.8) end
            end
            if not ch.a2 and t >= ch.T.annonce then
                ch.a2 = true
                if t < ch.T.annonce + ch.T.montee then SOL.Secouer(ch.o, 3.2 * ch.secousse, ch.T.montee + 0.3, ch.R * 3 + 400) end
            end
            if not ch.a3 and t >= ch.T.annonce + ch.T.montee then
                ch.a3 = true
                if ch.eclosion and t < ch.T.annonce + ch.T.montee + 0.5 then SOL.Ecran(ch.eclosion, ch.o, ch.R * 4 + 400, 1) end
            end
            -- chaque dalle crache sa terre une fois, quand elle perce
            if ch.niv == 3 and t > ch.T.annonce and t < ch.T.annonce + ch.T.montee then
                for k = 1, #dalles do
                    if not ch.parti[k] and ch.z[k] and SOL.Levee(ch.T, t, dalles[k].d) > 0.12 then
                        ch.parti[k] = true
                        Percer(ch, dalles[k], ch.z[k])
                    end
                end
            elseif ch.em and t > ch.T.annonce + ch.T.montee then
                ch.em:Finish()
                ch.em = nil
            end
        end
    end
end)

-- ── Dessin ─────────────────────────────────────────────────────────────────────────────────────────────────────────
local M = Matrix()
local m = {}
--- pose la dalle d levee de k : 12 nombres dans m (lignes x, y, z), sans allocation
local function Poser(ch, d, zs, k)
    local R = ch.R
    local a = d.b * k
    local c, s = cos(a), sin(a)
    local ux, uy, v = d.ux, d.uy, 1 - c
    -- rotation autour de la tangente : le bord cote trou se dresse
    m[1], m[2], m[3] = (c + ux * ux * v) * R, ux * uy * v * R, uy * s * R
    m[5], m[6], m[7] = ux * uy * v * R, (c + uy * uy * v) * R, -ux * s * R
    local lc, ls = ch.c, ch.s
    if ls ~= 0 then
        local a1, a2, a3, b1, b2, b3 = m[1], m[2], m[3], m[5], m[6], m[7]
        m[1], m[2], m[3] = a1 * lc - b1 * ls, a2 * lc - b2 * ls, a3 * lc - b3 * ls
        m[5], m[6], m[7] = a1 * ls + b1 * lc, a2 * ls + b2 * lc, a3 * ls + b3 * lc
    end
    local px, py = ch.px / R, ch.py / R
    m[9] = -uy * s * R + px * m[1] + py * m[5]
    m[10] = ux * s * R + px * m[2] + py * m[6]
    m[11] = c * R + px * m[3] + py * m[7]
    m[4], m[8] = ch.o.x + (d.x * lc - d.y * ls) * R, ch.o.y + (d.x * ls + d.y * lc) * R
    -- au repos, la dalle attend sous la surface (pas de plaque visible avant la montee ni apres la retombee)
    m[12] = zs - 3 * (1 - min(1, k * 4)) + d.h * R * k
end
SOL.Poser, SOL.m = Poser, m

--- Les dalles en place sont cuites par paquets de 9 : deux dessins par paquet au lieu de deux par dalle.
local PAQUET = 9
--- la dalle k est-elle dressee pendant ce calme ? (pas de sol dessous : non ; dalle de passage deja recouchee : non)
local function Dressee(ch, k)
    return ch.z[k] and (ch.tout or not (ch.T.retrait and ch.f.dalles[k].d > ch.T.garde))
end

--- rend le maillage du paquet, ou nil s'il n'a aucune dalle dressee
local function EcrireCuit(ch, cle, de, a)
    local dalles = ch.f.dalles
    local n = 0
    for k = de, a do if Dressee(ch, k) then n = n + #dalles[k][cle] end end
    if n == 0 then return nil end
    local im = Mesh()
    local e = ch.R / 160
    mesh.Begin(im, MATERIAL_TRIANGLES, n / 3)
    for k = de, a do
        if Dressee(ch, k) then
            local d = dalles[k]
            Poser(ch, d, ch.z[k], 1)
            for _, v in ipairs(d[cle]) do
                local x, y, z = v[1], v[2], v[3]
                VC:SetUnpacked(m[1] * x + m[2] * y + m[3] * z + m[4], m[5] * x + m[6] * y + m[7] * z + m[8], m[9] * x + m[10] * y + m[11] * z + m[12])
                local l = 255 * v[6]
                mesh.Position(VC)
                mesh.TexCoord(0, v[4] * e, v[5] * e)
                mesh.Color(l, l, l, 255)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
    return im
end

--- un paquet par image ; rend true quand tout est cuit
local function Cuire(ch)
    if ch.cuit then return true end
    local n = #ch.f.dalles
    if ch.trace < n then return false end
    ch.cuits = ch.cuits or {}
    local de = (ch.paquets or 0) * PAQUET + 1
    local a = EcrireCuit(ch, "dessus", de, min(n, de + PAQUET - 1))
    if a then ch.cuits[#ch.cuits + 1] = { a = a, b = EcrireCuit(ch, "flancs", de, min(n, de + PAQUET - 1)) } end
    ch.paquets = (ch.paquets or 0) + 1
    ch.cuit = ch.paquets * PAQUET >= n
    return ch.cuit
end

local UN = Matrix()
local function Reglage(revetement, lum, uv)
    revetement:SetVector("$color", lum)
    revetement:SetMatrix("$basetexturetransform", uv)
    render.SetMaterial(revetement)
end

local function DessinerDalles(ch, t, cle, n)
    local dalles = ch.f.dalles
    for k = 1, n do
        local zs = ch.z[k]
        if zs then
            local d = dalles[k]
            local l = SOL.Levee(ch.T, t, d.d)
            if l > 0.01 then
                Poser(ch, d, zs, l)
                M:SetUnpacked(m[1], m[2], m[3], m[4], m[5], m[6], m[7], m[8], m[9], m[10], m[11], m[12], 0, 0, 0, 1)
                cam.PushModelMatrix(M)
                d[cle]:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

hook.Add("PostDrawOpaqueRenderables", "ArkSuiko_Sol", function(profondeur, ciel, ciel3d)
    if not chantiers[1] or profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local now, oeil, avant = CurTime(), EyePos(), EyeVector()
    for i = 1, #chantiers do
        local ch = chantiers[i]
        local t = now - ch.t0
        if t > ch.T.annonce and (ch.niv or 0) >= 2 and LOD.EnVue(oeil, avant, ch.o, ch.R * 1.1) then
            local fixe = ch.T.annonce + ch.T.montee
            local calme = t > fixe and t < fixe + ch.T.tenue
            if ch.T.retrait and calme then
                -- deux calmes : tout est dresse jusqu'au retrait, puis il ne reste que le pied
                local tout = t < ch.T.retrait
                if ch.tout ~= tout then JeterCuisson(ch) ch.tout = tout end
                calme = tout or t > ch.T.retrait + SOL.VAGUE + SOL.RECOUCHE
            end
            if ch.niv == 3 and calme and Cuire(ch) then
                Reglage(ch.mat, ch.lum, UN)
                for k = 1, #ch.cuits do ch.cuits[k].a:Draw() end
                Reglage(MAT_TERRE, ch.lum, UN)
                for k = 1, #ch.cuits do ch.cuits[k].b:Draw() end
            else
                if ch.cuits and t >= fixe + ch.T.tenue then JeterCuisson(ch) end
                local n = min(ch.trace, ch.niv == 3 and #ch.f.dalles or floor(#ch.f.dalles / 3))
                Reglage(ch.mat, ch.lum, ch.uv)
                DessinerDalles(ch, t, "imDessus", n)
                Reglage(MAT_TERRE, ch.lum, ch.uvT)
                DessinerDalles(ch, t, "imFlancs", n)
            end
        end
    end
    -- le materiau de terre est partage : on le rend neutre
    MAT_TERRE:SetVector("$color", TERRE)
end)

local COL, TEINTE = Color(255, 255, 255), Vector()
hook.Add("PostDrawTranslucentRenderables", "ArkSuiko_Sol", function(profondeur, ciel)
    if not chantiers[1] or profondeur or ciel then return end
    local now, oeil, avant = CurTime(), EyePos(), EyeVector()
    for i = 1, #chantiers do
        local ch = chantiers[i]
        if (ch.niv or 0) >= 1 and LOD.EnVue(oeil, avant, ch.o, ch.R * 1.1) then
            local t, c, R = now - ch.t0, ch.teinte, ch.R
            local pouls = 0.9 + 0.1 * sin(now * 7 + i)
            if ch.niv >= 2 then
                M:SetUnpacked(R * ch.c, -R * ch.s, 0, ch.o.x, R * ch.s, R * ch.c, 0, ch.o.y, ch.lx, ch.ly, R, ch.pz + 1.5, 0, 0, 0, 1)
                render.SetMaterial(MAT_LUEUR)
                cam.PushModelMatrix(M)
                for k, im in pairs(ch.f.anneaux) do
                    local l = SOL.Lueur(ch.T, t, k) * pouls
                    if l > 0.02 then
                        TEINTE:SetUnpacked(c[1] / 255 * l, c[2] / 255 * l, c[3] / 255 * l)
                        MAT_LUEUR:SetVector("$color", TEINTE)
                        im:Draw()
                    end
                end
                cam.PopModelMatrix()
            end
            local l = SOL.Lueur(ch.T, t, 1) * pouls
            if l > 0.02 then
                COL.r, COL.g, COL.b = c[1] * l * 0.55, c[2] * l * 0.55, c[3] * l * 0.55
                render.SetMaterial(MAT_GLOW)
                PT:Set(ch.o)
                PT.z = PT.z + R * 0.05
                render.DrawSprite(PT, R * 1.5, R * 0.8, COL)
            end
        end
    end
end)

hook.Add("PostCleanupMap", "ArkSuiko_Sol", function() for i = #chantiers, 1, -1 do SOL.Retirer(i) end end)

