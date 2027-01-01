-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_gps.lua
--[[-------------------------------------------------------------------------
    LP HUD 3.1 : GPS. Itinéraire qui suit les routes, calculé chez le joueur (aucun message réseau).

    Réseau : grille de 64 u tirée du plan (cl_routes_donnees.lua), 1 bit par cellule.
    Recherche : A* sur la grille, étalée sur plusieurs images (Config.GPS.BudgetMs par image),
    avec une pénalité près des bords pour que le tracé reste au milieu de la chaussée.
    Suivi : 5 fois par seconde, le tracé est raccourci jusqu'au joueur ; recalcul s'il s'en écarte ;
    effacé à l'arrivée. Le hook Think n'existe que pendant un guidage.

    API (client) :
      LPHud.GPS.Aller(pos, nom)   → lance un guidage vers pos (Vector), nom facultatif
      LPHud.GPS.Effacer()         → arrête le guidage
      LPHud.GPS.Dest              → { x, y, nom } ou nil
      LPHud.GPS.Chemin            → liste de points { x, y } du joueur à la destination, ou nil
      LPHud.GPS.Reste             → distance restante en unités
      hooks : LPHud_GPS_Depart(dest), LPHud_GPS_Arrivee(dest)
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local G   = cfg.GPS or {}
local floor, max, min, abs, sqrt, huge = math.floor, math.max, math.min, math.abs, math.sqrt, math.huge

H.GPS = H.GPS or {}
local GPS = H.GPS

local RACINE2 = 1.41421356
local METRES  = 0.01905            -- 1 unité = 1,905 cm (échelle des décors Source)

---------------------------------------------------------------- réseau de routes (chargé au premier guidage)
local reseau                       -- nil = pas encore chargé ; false = indisponible sur cette map
-- pénalité de coût selon la distance au bord de la chaussée (en cellules) : le tracé préfère le milieu
local PENALITE = { [1] = 2.0, [2] = 0.9, [3] = 0.3 }

local function charger()
    if reseau ~= nil then return reseau end
    local src = H.RoutesDonnees and H.RoutesDonnees[game.GetMap()]
    if not src or not src.bits then reseau = false return false end
    local brut = util.Base64Decode(src.bits)
    local n = src.n
    local parLigne = n / 8
    if not brut or #brut < n * parLigne then reseau = false return false end

    local d = {}
    local byte = string.byte
    for o = 0, n * parLigne - 1 do
        local v = byte(brut, o + 1)
        local base = o * 8
        local m = 128
        for k = 1, 8 do
            if v >= m then d[base + k] = 255 v = v - m else d[base + k] = 0 end
            m = m / 2
        end
    end
    -- distance au bord, plafonnée à 4 (deux passes)
    local total = n * n
    for i = 1, total do
        if d[i] > 0 then
            local cx = (i - 1) % n
            local g = (cx > 0) and d[i - 1] or 0
            local h = (i > n) and d[i - n] or 0
            local v = min(g, h) + 1
            d[i] = v < 4 and v or 4
        end
    end
    for i = total, 1, -1 do
        local c = d[i]
        if c > 1 then
            local cx = (i - 1) % n
            local dr = (cx < n - 1) and d[i + 1] or 0
            local b = (i + n <= total) and d[i + n] or 0
            local v = min(dr, b) + 1
            if v < c then d[i] = v end
        end
    end
    local pen = {}
    for i = 1, total do pen[i] = PENALITE[d[i]] or 0 end

    reseau = { n = n, c = src.cellule, x0 = src.x0, yHaut = src.y0 + src.taille, d = d, pen = pen }
    return reseau
end

-- monde → indice de cellule (nil hors grille) ; indice → centre de la cellule
local function indice(R, wx, wy)
    local cx, cy = floor((wx - R.x0) / R.c), floor((R.yHaut - wy) / R.c)
    if cx < 0 or cy < 0 or cx >= R.n or cy >= R.n then return nil end
    return cy * R.n + cx + 1, cx, cy
end
local function centre(R, i)
    local cx = (i - 1) % R.n
    local cy = (i - 1 - cx) / R.n
    return R.x0 + (cx + 0.5) * R.c, R.yHaut - (cy + 0.5) * R.c
end

-- cellule de route la plus proche (recherche en anneaux), ou nil au-delà de `rayon` cellules
local function routeProche(R, wx, wy, rayon)
    local n, d = R.n, R.d
    local cx0, cy0 = floor((wx - R.x0) / R.c), floor((R.yHaut - wy) / R.c)
    local meilleur, md = nil, huge
    for r = 0, rayon do
        if meilleur and r > sqrt(md) + 1 then break end
        for cy = cy0 - r, cy0 + r do
            if cy >= 0 and cy < n then
                local bord = (cy == cy0 - r or cy == cy0 + r)
                local pas = bord and 1 or (2 * r)
                if pas == 0 then pas = 1 end
                for cx = cx0 - r, cx0 + r, pas do
                    if cx >= 0 and cx < n then
                        local i = cy * n + cx + 1
                        if d[i] > 0 then
                            local dd = (cx - cx0) ^ 2 + (cy - cy0) ^ 2
                            if dd < md then meilleur, md = i, dd end
                        end
                    end
                end
            end
        end
    end
    return meilleur
end

---------------------------------------------------------------- A* par tranches
local function nouvelleRecherche(R, depart, arrivee)
    local n = R.n
    local ax = (arrivee - 1) % n
    local ay = (arrivee - 1 - ax) / n
    local r = { R = R, depart = depart, arrivee = arrivee, ax = ax, ay = ay,
        g = { [depart] = 0 }, parent = {}, ferme = {}, tn = {}, tf = {}, taille = 0, pas = 0 }
    r.tn[1], r.tf[1], r.taille = depart, 0, 1
    return r
end

local function pousser(r, noeud, f)
    local tn, tf = r.tn, r.tf
    local i = r.taille + 1
    r.taille = i
    while i > 1 do
        local p = floor(i / 2)
        if tf[p] <= f then break end
        tn[i], tf[i] = tn[p], tf[p]
        i = p
    end
    tn[i], tf[i] = noeud, f
end

local function tirer(r)
    local tn, tf = r.tn, r.tf
    local taille = r.taille
    local tete = tn[1]
    local dn, df = tn[taille], tf[taille]
    tn[taille], tf[taille] = nil, nil
    taille = taille - 1
    r.taille = taille
    if taille > 0 then
        local i = 1
        while true do
            local e = i * 2
            if e > taille then break end
            if e < taille and tf[e + 1] < tf[e] then e = e + 1 end
            if tf[e] >= df then break end
            tn[i], tf[i] = tn[e], tf[e]
            i = e
        end
        tn[i], tf[i] = dn, df
    end
    return tete
end

-- avance la recherche de `iterations` nœuds. Renvoie "fini", "echec" ou nil (à poursuivre).
local function avancer(r, iterations)
    local R = r.R
    local n, d, pen = R.n, R.d, R.pen
    local g, parent, ferme = r.g, r.parent, r.ferme
    local ax, ay, arrivee = r.ax, r.ay, r.arrivee
    for _ = 1, iterations do
        if r.taille == 0 then return "echec" end
        local cur = tirer(r)
        if not ferme[cur] then
            if cur == arrivee then return "fini" end
            ferme[cur] = true
            r.pas = r.pas + 1
            local cx = (cur - 1) % n
            local cy = (cur - 1 - cx) / n
            local gc = g[cur]
            local gauche, droite, haut, bas = cx > 0, cx < n - 1, cy > 0, cy < n - 1
            local og = gauche and d[cur - 1] > 0
            local od = droite and d[cur + 1] > 0
            local oh = haut and d[cur - n] > 0
            local ob = bas and d[cur + n] > 0
            for k = 1, 8 do
                local v, cout, vx, vy
                if k == 1 then if og then v, cout, vx, vy = cur - 1, 1, cx - 1, cy end
                elseif k == 2 then if od then v, cout, vx, vy = cur + 1, 1, cx + 1, cy end
                elseif k == 3 then if oh then v, cout, vx, vy = cur - n, 1, cx, cy - 1 end
                elseif k == 4 then if ob then v, cout, vx, vy = cur + n, 1, cx, cy + 1 end
                -- diagonales : seulement si les deux côtés sont de la route (pas de coin coupé)
                elseif k == 5 then if og and oh and d[cur - n - 1] > 0 then v, cout, vx, vy = cur - n - 1, RACINE2, cx - 1, cy - 1 end
                elseif k == 6 then if od and oh and d[cur - n + 1] > 0 then v, cout, vx, vy = cur - n + 1, RACINE2, cx + 1, cy - 1 end
                elseif k == 7 then if og and ob and d[cur + n - 1] > 0 then v, cout, vx, vy = cur + n - 1, RACINE2, cx - 1, cy + 1 end
                else if od and ob and d[cur + n + 1] > 0 then v, cout, vx, vy = cur + n + 1, RACINE2, cx + 1, cy + 1 end
                end
                if v and not ferme[v] then
                    local ng = gc + cout * (1 + pen[v])
                    local ancien = g[v]
                    if not ancien or ng < ancien then
                        g[v] = ng
                        parent[v] = cur
                        local dx, dy = abs(vx - ax), abs(vy - ay)
                        local hh = (dx > dy) and (dx + (RACINE2 - 1) * dy) or (dy + (RACINE2 - 1) * dx)
                        pousser(r, v, ng + hh)
                    end
                end
            end
        end
    end
    return nil
end

---------------------------------------------------------------- du chemin de cellules au tracé
-- simplification (Douglas-Peucker, sans récursion)
local function simplifier(pts, tolerance)
    local nb = #pts
    if nb < 3 then return pts end
    local garde = { [1] = true, [nb] = true }
    local pile = { { 1, nb } }
    while #pile > 0 do
        local s = table.remove(pile)
        local a, b = s[1], s[2]
        local ax, ay, bx, by = pts[a].x, pts[a].y, pts[b].x, pts[b].y
        local dx, dy = bx - ax, by - ay
        local l2 = dx * dx + dy * dy
        local pire, pd = nil, tolerance * tolerance
        for i = a + 1, b - 1 do
            local px, py = pts[i].x - ax, pts[i].y - ay
            local t = l2 > 0 and max(0, min(1, (px * dx + py * dy) / l2)) or 0
            local ex, ey = px - t * dx, py - t * dy
            local dd = ex * ex + ey * ey
            if dd > pd then pire, pd = i, dd end
        end
        if pire then
            garde[pire] = true
            pile[#pile + 1] = { a, pire }
            pile[#pile + 1] = { pire, b }
        end
    end
    local out = {}
    for i = 1, nb do if garde[i] then out[#out + 1] = pts[i] end end
    return out
end

-- angles arrondis : chaque sommet est remplacé par deux points, à `rayon` au plus de part et d'autre
local function arrondir(pts, rayon)
    local nb = #pts
    if nb < 3 then return pts end
    local out = { pts[1] }
    for i = 2, nb - 1 do
        local p, a, b = pts[i], pts[i - 1], pts[i + 1]
        local d1 = sqrt((p.x - a.x) ^ 2 + (p.y - a.y) ^ 2)
        local d2 = sqrt((b.x - p.x) ^ 2 + (b.y - p.y) ^ 2)
        local r1, r2 = min(rayon, d1 / 3), min(rayon, d2 / 3)
        if d1 > 0 and d2 > 0 then
            out[#out + 1] = { x = p.x + (a.x - p.x) * r1 / d1, y = p.y + (a.y - p.y) * r1 / d1 }
            out[#out + 1] = { x = p.x + (b.x - p.x) * r2 / d2, y = p.y + (b.y - p.y) * r2 / d2 }
        else
            out[#out + 1] = p
        end
    end
    out[#out + 1] = pts[nb]
    return out
end

local function longueur(pts)
    local l = 0
    for i = 2, #pts do l = l + sqrt((pts[i].x - pts[i - 1].x) ^ 2 + (pts[i].y - pts[i - 1].y) ^ 2) end
    return l
end

local function construire(r, px, py, dest)
    local R = r.R
    local cellules = {}
    local cur = r.arrivee
    while cur do
        cellules[#cellules + 1] = cur
        cur = r.parent[cur]
    end
    local pts = { { x = px, y = py } }
    for i = #cellules, 1, -1 do
        local x, y = centre(R, cellules[i])
        pts[#pts + 1] = { x = x, y = y }
    end
    -- dernier point sur route : sert à reconnaître l'arrivée quand la destination est dans un bâtiment
    local fx, fy = centre(R, r.arrivee)
    dest.fin = { x = fx, y = fy }
    pts[#pts + 1] = { x = dest.x, y = dest.y }
    pts = simplifier(pts, R.c * 0.75)
    return arrondir(pts, G.Arrondi or 110)
end

---------------------------------------------------------------- état du guidage
local etat = { rech = nil, prochainSuivi = 0, horsDepuis = nil, dernierCalcul = 0 }

local function positionJoueur()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    local p = ply:GetPos()
    return p.x, p.y
end

local function lancerRecherche()
    local dest = GPS.Dest
    local px, py = positionJoueur()
    if not dest or not px then return end
    etat.dernierCalcul = RealTime()
    local R = charger()
    if not R then                                   -- pas de réseau sur cette map : ligne droite
        GPS.Chemin = { { x = px, y = py }, { x = dest.x, y = dest.y } }
        GPS.Direct = true
        etat.rech = nil
        return
    end
    local rayon = G.RayonRoute or 48
    local a, b = routeProche(R, px, py, rayon), routeProche(R, dest.x, dest.y, rayon)
    if not a or not b then
        GPS.Chemin = { { x = px, y = py }, { x = dest.x, y = dest.y } }
        GPS.Direct = true
        etat.rech = nil
        return
    end
    GPS.Direct = false
    etat.rech = nouvelleRecherche(R, a, b)
end

-- point du tracé le plus proche du joueur : raccourcit le tracé, renvoie l'écart
local function suivre(px, py)
    local pts = GPS.Chemin
    if not pts or #pts < 2 then return 0 end
    local ms, mt, md = 1, 0, huge
    for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local l2 = dx * dx + dy * dy
        local t = l2 > 0 and max(0, min(1, ((px - a.x) * dx + (py - a.y) * dy) / l2)) or 0
        local ex, ey = a.x + t * dx - px, a.y + t * dy - py
        local dd = ex * ex + ey * ey
        if dd < md then ms, mt, md = i, t, dd end
    end
    local a, b = pts[ms], pts[ms + 1]
    local neuf = { { x = a.x + (b.x - a.x) * mt, y = a.y + (b.y - a.y) * mt } }
    for i = ms + 1, #pts do neuf[#neuf + 1] = pts[i] end
    GPS.Chemin = neuf
    GPS.Reste = longueur(neuf) + sqrt(md)
    return sqrt(md)
end

local function penser()
    local dest = GPS.Dest
    if not dest then hook.Remove("Think", "LPHud.GPS") return end
    local px, py = positionJoueur()
    if not px then return end

    local r = etat.rech
    if r then
        local fin = SysTime() + (G.BudgetMs or 2.5) / 1000
        local res
        repeat res = avancer(r, 200) until res or SysTime() >= fin
        if res == "fini" then
            GPS.Chemin = construire(r, px, py, dest)
            GPS.Reste = longueur(GPS.Chemin)
            etat.rech, etat.horsDepuis = nil, nil
        elseif res == "echec" then
            GPS.Chemin = { { x = px, y = py }, { x = dest.x, y = dest.y } }
            GPS.Direct = true
            etat.rech = nil
        end
    end

    local t = RealTime()
    if t < etat.prochainSuivi then return end
    etat.prochainSuivi = t + 0.2

    -- arrivée : près de la destination, ou au bout de la route quand la destination est juste derrière (bâtiment, cour).
    -- Marge = distance parcourue depuis le dernier contrôle, pour ne pas la manquer à grande vitesse.
    local marge = etat.px and min(600, sqrt((px - etat.px) ^ 2 + (py - etat.py) ^ 2)) or 0
    etat.px, etat.py = px, py
    local ecartDest = sqrt((dest.x - px) ^ 2 + (dest.y - py) ^ 2)
    local arrive = ecartDest <= (G.Arrivee or 300) + marge
    local fin = dest.fin
    if not arrive and fin and not GPS.Direct then
        arrive = sqrt((fin.x - px) ^ 2 + (fin.y - py) ^ 2) <= (G.ArriveeRoute or 220) + marge
            and sqrt((fin.x - dest.x) ^ 2 + (fin.y - dest.y) ^ 2) <= (G.ArriveeFin or 900)
    end
    if arrive then
        local nom = dest.nom
        -- le repère personnel visé a servi : il est retiré de la carte (Config.Carte.RepereRetireArrivee)
        if (cfg.Carte or {}).RepereRetireArrivee ~= false and H.Reperes and H.RepereRetirer then
            for _, rp in ipairs(H.Reperes) do
                if rp.x == dest.x and rp.y == dest.y then H.RepereRetirer(rp) break end
            end
        end
        GPS.Effacer(true)
        if H.Notifier then H.Notifier(nom and ("GPS : arrivée à « " .. nom .. " »") or "GPS : destination atteinte", 0, 4) end
        hook.Run("LPHud_GPS_Arrivee", dest)
        return
    end
    if not GPS.Chemin then GPS.Reste = ecartDest return end

    if GPS.Direct then
        GPS.Chemin = { { x = px, y = py }, { x = dest.x, y = dest.y } }
        GPS.Reste = ecartDest
        -- une route est peut-être à portée maintenant : nouvel essai de temps en temps
        if not etat.rech and reseau and t - etat.dernierCalcul > 5 then lancerRecherche() end
        return
    end

    local ecart = suivre(px, py)
    if ecart > (G.Ecart or 600) then
        etat.horsDepuis = etat.horsDepuis or t
        if not etat.rech and t - etat.horsDepuis > 1.2 and t - etat.dernierCalcul > 2 then lancerRecherche() end
    else
        etat.horsDepuis = nil
    end
end

---------------------------------------------------------------- API
function GPS.Aller(pos, nom)
    if not pos then return end
    GPS.Dest = { x = pos.x, y = pos.y, nom = nom }
    GPS.Chemin, GPS.Reste, GPS.Direct = nil, nil, false
    etat.horsDepuis, etat.prochainSuivi, etat.px, etat.py = nil, 0, nil, nil
    lancerRecherche()
    hook.Add("Think", "LPHud.GPS", penser)
    hook.Run("LPHud_GPS_Depart", GPS.Dest)
end

function GPS.Effacer(silencieux)
    local avait = GPS.Dest ~= nil
    GPS.Dest, GPS.Chemin, GPS.Reste, GPS.Direct = nil, nil, nil, false
    etat.rech, etat.horsDepuis = nil, nil
    hook.Remove("Think", "LPHud.GPS")
    if avait and not silencieux and H.Notifier then H.Notifier("GPS : itinéraire effacé", 0, 3) end
end

function GPS.EnCalcul() return etat.rech ~= nil end

-- « 350 m », « 1,2 km »
function GPS.TexteDistance(unites)
    local m = (unites or 0) * METRES
    if m < 1000 then return tostring(max(10, floor(m / 10 + 0.5) * 10)) .. " m" end
    local km = floor(m / 100 + 0.5) / 10
    return (string.gsub(string.format("%.1f", km), "%.", ",")) .. " km"
end

---------------------------------------------------------------- dessin du tracé (minimap et grande carte)
-- versEcran(wx, wy) → sx, sy. (x, y, w, h) : zone visible, pour ne pas dessiner ce qui est dehors.
local quad = { {}, {}, {}, {} }
local function segment(x1, y1, x2, y2, demi)
    local dx, dy = x2 - x1, y2 - y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.01 then return end
    local nx, ny = -dy / l * demi, dx / l * demi
    -- sens horaire à l'écran (y vers le bas), exigé par surface.DrawPoly
    quad[1].x, quad[1].y = x1 - nx, y1 - ny
    quad[2].x, quad[2].y = x2 - nx, y2 - ny
    quad[3].x, quad[3].y = x2 + nx, y2 + ny
    quad[4].x, quad[4].y = x1 + nx, y1 + ny
    surface.DrawPoly(quad)
end

local ecran = {}
function GPS.Tracer(versEcran, largeur, a255, x, y, w, h)
    local pts = GPS.Chemin
    if not pts or #pts < 2 then return end
    local c = G.Couleur or { 111, 168, 255 }
    local contour = G.Contour or { 11, 20, 40 }
    local nb = #pts
    for i = 1, nb do
        local e = ecran[i] or {}
        e.x, e.y = versEcran(pts[i].x, pts[i].y)
        ecran[i] = e
    end
    local marge = largeur * 2
    local x2, y2 = x + w + marge, y + h + marge
    x, y = x - marge, y - marge
    draw.NoTexture()
    for passe = 1, 2 do
        local demi = (passe == 1) and (largeur / 2 + max(1, largeur * 0.3)) or (largeur / 2)
        local col = (passe == 1) and contour or c
        local alpha = (passe == 1) and a255 * 0.85 or a255
        surface.SetDrawColor(col[1], col[2], col[3], alpha)
        for i = 1, nb - 1 do
            local a, b = ecran[i], ecran[i + 1]
            if not ((a.x < x and b.x < x) or (a.x > x2 and b.x > x2) or (a.y < y and b.y < y) or (a.y > y2 and b.y > y2)) then
                segment(a.x, a.y, b.x, b.y, demi)
            end
        end
        for i = 2, nb - 1 do
            local p = ecran[i]
            if p.x > x and p.x < x2 and p.y > y and p.y < y2 then H.Rond(p.x, p.y, demi, col, alpha) end
        end
        draw.NoTexture()
    end
end

-- accès pour les bancs d'essai et le diagnostic
GPS._interne = { charger = charger, routeProche = routeProche, nouvelleRecherche = nouvelleRecherche, avancer = avancer,
    construire = construire, simplifier = simplifier, arrondir = arrondir, longueur = longueur, indice = indice, centre = centre,
    suivre = suivre, penser = penser, etat = etat }

concommand.Add("lp_gps_diag", function()
    local R = charger()
    print("[LP HUD] GPS : réseau " .. (R and (R.n .. " × " .. R.n .. " cellules de " .. R.c .. " u") or "ABSENT pour " .. game.GetMap()))
    if GPS.Dest then
        print(string.format("  destination %s (%d, %d), reste %s, %d points, %s%s", tostring(GPS.Dest.nom or "repère"), GPS.Dest.x, GPS.Dest.y,
            GPS.TexteDistance(GPS.Reste), GPS.Chemin and #GPS.Chemin or 0, GPS.Direct and "ligne droite" or "sur route", etat.rech and ", calcul en cours" or ""))
    else
        print("  aucun guidage")
    end
end)
concommand.Add("lp_gps_effacer", function() GPS.Effacer() end)

