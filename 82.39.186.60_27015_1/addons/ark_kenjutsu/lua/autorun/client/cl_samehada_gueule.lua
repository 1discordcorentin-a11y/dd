-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_samehada_gueule.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ═══ SAMEHADA : LA GUEULE (23 octobre 2026) ═════════════════════════════════
--
-- La devoration de Samehada se voyait a peine : la victime disparaissait d'un
-- coup et gardait le monde sous les yeux pendant dix secondes. Le serveur
-- annonce trois temps (kenjutsu/abilities/sv_samehada.lua), on les met en scene.
--
--  LA VICTIME, sur son ecran : la gueule se referme sur elle, puis l'interieur
--   (peau bleue, deux rangees de dents, gencives, langue, gorge noire). Chaque
--   morsure claque les machoires : secousse, eclair rouge, sang sur l'ecran et
--   sur les dents, craquement ; son chakra file en filaments bleus vers la
--   gorge. Son, etouffe : battements de coeur, ventre. A la sortie la gueule
--   s'ouvre sur la lumiere ; si elle y meurt, elle se referme pour de bon.
--   La gueule est DESSINEE (polygones precalcules a la resolution) : nette sur
--   tout ecran, animable, et rien a telecharger.
--
--  LES AUTRES : la victime est aspiree dans la lame (son corps, tete comprise,
--   tourne et rapetisse jusqu'a la gueule, trainee de sang, claquement). A
--   chaque morsure, sang et craquement sur la lame, qui goutte tout du long.
--   A la sortie, la victime est recrachee dans une gerbe de sang.
--
--  Tout est borne dans le temps (aucun message d'arret ne peut manquer), les
--  hooks ne sont poses que pendant un effet, et le dessin ne cree rien par
--  image (polygones, matrices et vecteurs reutilises).
--  Sons et particules : contenu de base du jeu et catalogue arkaia (legeres,
--  a duree finie).

local AVALE, MORSURE, SORTIE = 1, 2, 3

local SON_ASPIRE   = "npc/barnacle/barnacle_tongue_pull1.wav"
local SON_CLAQUE   = "npc/ichthyosaur/snap.wav"
local SON_GRONDE   = "npc/ichthyosaur/attack_growl1.wav"
local SON_CRAQUE   = { "npc/barnacle/barnacle_crunch2.wav", "npc/barnacle/barnacle_crunch3.wav" }
local SON_CHAIR    = { "physics/flesh/flesh_squishy_impact_hard1.wav", "physics/flesh/flesh_squishy_impact_hard2.wav",
                       "physics/flesh/flesh_squishy_impact_hard3.wav", "physics/flesh/flesh_squishy_impact_hard4.wav" }
local SON_DEGLUTIT = { "npc/barnacle/barnacle_gulp1.wav", "npc/barnacle/barnacle_gulp2.wav" }
local SON_CRACHE   = "physics/flesh/flesh_bloody_break.wav"
local SON_EAU      = "ambient/water/water_splash2.wav"
local SON_COEUR    = "player/heartbeat1.wav"          -- boucle seul : une fois, puis StopSound
local SON_VENTRE   = "ambient/water/underwater.wav"   -- boucle

local FX_GOUTTE  = "arkaia_swordhit_blood_2"     -- 6
local FX_MORSURE = "arkaia_blood_short"          -- 17,5
local FX_GERBE   = "arkaia_blood_explosion_01"   -- 21
local FX_MORT    = "arkaia_blood_3"              -- 70

local DUREE_ASPIRE = 0.55
local DIST_EFFETS2 = 2500 * 2500
local ANG_ZERO = Angle(0, 0, 0)
local ANG_BAS  = Angle(90, 0, 0)

-- ════════════════════════════════════════════════════════════════════════════
--  LA GUEULE DE SAMEHADA (ecran de la victime)
-- ════════════════════════════════════════════════════════════════════════════

-- Palette, d'apres les dessins faits pour la gueule (peau bleue de requin,
-- dents ivoire ombrees, chair pourpre, gorge noire).
local C_PEAU, C_PEAU_BORD, C_PEAU_REFLET = { 44, 80, 138, 255 }, { 20, 36, 74, 255 }, { 128, 172, 222, 150 }
local C_GENCIVE, C_GENCIVE_BORD = { 152, 40, 66, 255 }, { 104, 22, 46, 255 }
local C_DENT, C_DENT_OMBRE, C_DENT_TRAIT, C_DENT_REFLET = { 234, 235, 238, 255 }, { 166, 170, 184, 255 }, { 32, 12, 22, 255 }, { 255, 255, 255, 190 }
local C_DENT2, C_DENT2_OMBRE, C_DENT2_TRAIT = { 150, 138, 146, 255 }, { 98, 86, 96, 255 }, { 22, 6, 12, 255 }
local C_LANGUE, C_LANGUE_REFLET, C_LANGUE_SILLON = { 150, 46, 74, 255 }, { 190, 84, 110, 170 }, { 104, 26, 48, 255 }
local C_GORGE = {
    { 92, 17, 36, 255 }, { 76, 12, 30, 255 }, { 58, 8, 23, 255 },
    { 38, 5, 15, 255 }, { 20, 2, 8, 255 }, { 5, 0, 2, 255 },
}

local W, H, G = 0, 0, nil

local function Sens(v)   -- surface.DrawPoly veut l'ordre horaire (a l'ecran, y vers le bas)
    local a = 0
    for i = 1, #v do
        local p, q = v[i], v[i % #v + 1]
        a = a + p.x * q.y - q.x * p.y
    end
    if a < 0 then
        for i = 1, math.floor(#v / 2) do v[i], v[#v + 1 - i] = v[#v + 1 - i], v[i] end
    end
    return v
end

local function Poly(liste, c, ...)
    local pts = { ... }
    local v = {}
    for i = 1, #pts, 2 do v[#v + 1] = { x = pts[i], y = pts[i + 1] } end
    liste[#liste + 1] = { c[1], c[2], c[3], c[4], v = Sens(v) }
end

local function Ellipse(liste, c, cx, cy, rx, ry, n)
    local v = {}
    for i = 0, n - 1 do
        local a = i / n * math.pi * 2
        v[#v + 1] = { x = cx + math.cos(a) * rx, y = cy + math.sin(a) * ry }
    end
    liste[#liste + 1] = { c[1], c[2], c[3], c[4], v = Sens(v) }
end

-- Bande entre deux ellipses homothetiques, de l'angle a0 a a1 (quadrilateres
-- convexes : surface.DrawPoly ne sait pas remplir un polygone creux).
local function Bande(liste, c, cx, cy, rx, ry, k0, k1, a0, a1, n)
    for i = 0, n - 1 do
        local u0, u1 = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
        local c0, s0, c1, s1 = math.cos(u0), math.sin(u0), math.cos(u1), math.sin(u1)
        Poly(liste, c,
            cx + c0 * rx * k0, cy + s0 * ry * k0, cx + c1 * rx * k0, cy + s1 * ry * k0,
            cx + c1 * rx * k1, cy + s1 * ry * k1, cx + c0 * rx * k1, cy + s0 * ry * k1)
    end
end

-- Du bord de la gueule jusqu'hors de l'ecran (vers le haut ou le bas) : la levre.
local function Levre(liste, c, cx, cy, rx, ry, a0, a1, n, loin)
    for i = 0, n - 1 do
        local u0, u1 = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
        local x0, y0 = cx + math.cos(u0) * rx, cy + math.sin(u0) * ry
        local x1, y1 = cx + math.cos(u1) * rx, cy + math.sin(u1) * ry
        Poly(liste, c, x0, y0, x1, y1, x1, loin, x0, loin)
    end
end

-- Une rangee de dents sur l'arc [a0, a1] de l'ellipse (rx, ry). Retourne aussi
-- les pointes, ou le sang viendra se poser.
local function Dents(liste, pointes, cx, cy, rx, ry, a0, a1, n, hMin, hMax, cl, co, ct, reflet)
    local pas = (a1 - a0) / n
    for i = 0, n - 1 do
        local a = a0 + pas * (i + 0.5)
        local bx, by = cx + math.cos(a) * rx, cy + math.sin(a) * ry
        local ax, ay = cx + math.cos(a - pas * 0.5) * rx, cy + math.sin(a - pas * 0.5) * ry
        local zx, zy = cx + math.cos(a + pas * 0.5) * rx, cy + math.sin(a + pas * 0.5) * ry
        local larg = math.sqrt((zx - ax) ^ 2 + (zy - ay) ^ 2) * 0.96
        local h = hMin + (hMax - hMin) * math.abs(math.sin(a)) ^ 1.6
        -- vers le centre, surtout a la verticale : des crocs, pas des rayons
        local dx, dy = (cx - bx) * 0.28, cy - by
        local l = math.sqrt(dx * dx + dy * dy)
        dx, dy = dx / l, dy / l
        local tx, ty = -dy, dx
        local px, py = bx + dx * h, by + dy * h
        local lx, ly = bx - tx * larg * 0.5, by - ty * larg * 0.5
        local rx2, ry2 = bx + tx * larg * 0.5, by + ty * larg * 0.5
        local o = math.max(2, H / 360)
        Poly(liste, ct, lx - tx * o, ly - ty * o, rx2 + tx * o, ry2 + ty * o, px + dx * o * 1.6, py + dy * o * 1.6)
        -- moitie eclairee du cote du centre de l'ecran
        local gauche = bx < cx
        Poly(liste, gauche and co or cl, lx, ly, bx, by, px, py)
        Poly(liste, gauche and cl or co, bx, by, rx2, ry2, px, py)
        if reflet then
            local e = gauche and 1 or -1
            local qx, qy = bx + tx * larg * 0.18 * e + dx * h * 0.10, by + ty * larg * 0.18 * e + dy * h * 0.10
            Poly(liste, C_DENT_REFLET, qx, qy, qx + tx * larg * 0.10 * e, qy + ty * larg * 0.10 * e, px - dx * h * 0.12, py - dy * h * 0.12)
        end
        if pointes then
            pointes[#pointes + 1] = { x = px, y = py, dx = dx, dy = dy, tx = tx, ty = ty, h = h, l = larg,
                sang = 0, vu = 0, tri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } } }
        end
    end
end

local function Construire()
    W, H = ScrW(), ScrH()
    local cx, cy = W * 0.5, H * 0.5
    local RX, RY = W * 0.56, H * 0.47
    local PI = math.pi
    G = { gorge = {}, haut = {}, bas = {}, arrH = {}, arrB = {}, langue = {}, pointesH = {}, pointesB = {},
          cx = cx, cy = cy, ferme = H * 0.29 }

    -- la gorge, du rouge sombre au noir
    local gx, gy = cx, cy + H * 0.04
    local rg = { { 0.62, 0.64 }, { 0.47, 0.49 }, { 0.35, 0.37 }, { 0.25, 0.27 }, { 0.16, 0.18 }, { 0.08, 0.10 } }
    for i = 1, #rg do Ellipse(G.gorge, C_GORGE[i], gx, gy, W * rg[i][1], H * rg[i][2], 36) end
    G.gx, G.gy = gx, gy

    -- la langue, au fond de la machoire du bas
    Ellipse(G.langue, C_LANGUE, cx, cy + H * 0.40, W * 0.33, H * 0.17, 32)
    Ellipse(G.langue, C_LANGUE_REFLET, cx - W * 0.06, cy + H * 0.32, W * 0.15, H * 0.045, 24)
    Ellipse(G.langue, C_LANGUE_SILLON, cx, cy + H * 0.41, W * 0.010, H * 0.09, 12)

    -- dents du fond, plus petites et dans l'ombre
    Dents(G.arrH, nil, cx, cy, RX * 0.80, RY * 0.74, PI + 0.22, 2 * PI - 0.22, 13, H * 0.05, H * 0.11, C_DENT2, C_DENT2_OMBRE, C_DENT2_TRAIT, false)
    Dents(G.arrB, nil, cx, cy, RX * 0.80, RY * 0.74, 0.22 + 0.11, PI - 0.22 + 0.11, 13, H * 0.05, H * 0.11, C_DENT2, C_DENT2_OMBRE, C_DENT2_TRAIT, false)

    -- machoire du haut : levre bleue, bord sombre, reflets, gencive, crocs
    local a0, a1 = PI + 0.08, 2 * PI - 0.08
    Levre(G.haut, C_PEAU, cx, cy, RX, RY, a0, a1, 28, -H * 2)
    Bande(G.haut, C_PEAU_BORD, cx, cy, RX, RY, 1.0, 1.07, a0, a1, 28)
    Bande(G.haut, C_PEAU_REFLET, cx, cy, RX, RY, 1.17, 1.20, PI + 0.55, PI + 1.15, 6)
    Bande(G.haut, C_PEAU_REFLET, cx, cy, RX, RY, 1.13, 1.15, 2 * PI - 0.95, 2 * PI - 0.50, 5)
    Bande(G.haut, C_GENCIVE, cx, cy, RX, RY, 0.90, 1.0, a0, a1, 28)
    Bande(G.haut, C_GENCIVE_BORD, cx, cy, RX, RY, 0.88, 0.905, a0, a1, 28)
    Dents(G.haut, G.pointesH, cx, cy, RX * 0.95, RY * 0.95, PI + 0.16, 2 * PI - 0.16, 15, H * 0.09, H * 0.23, C_DENT, C_DENT_OMBRE, C_DENT_TRAIT, true)

    -- machoire du bas, decalee d'un demi-croc pour que les dents se croisent
    local b0, b1 = 0.08, PI - 0.08
    Levre(G.bas, C_PEAU, cx, cy, RX, RY, b0, b1, 28, H * 3)
    Bande(G.bas, C_PEAU_BORD, cx, cy, RX, RY, 1.0, 1.07, b0, b1, 28)
    Bande(G.bas, C_PEAU_REFLET, cx, cy, RX, RY, 1.15, 1.18, 0.60, 1.05, 5)
    Bande(G.bas, C_GENCIVE, cx, cy, RX, RY, 0.90, 1.0, b0, b1, 28)
    Bande(G.bas, C_GENCIVE_BORD, cx, cy, RX, RY, 0.88, 0.905, b0, b1, 28)
    local dp = (PI - 0.32) / 15 * 0.5
    Dents(G.bas, G.pointesB, cx, cy, RX * 0.95, RY * 0.95, 0.16 + dp, PI - 0.16 + dp, 15, H * 0.08, H * 0.20, C_DENT, C_DENT_OMBRE, C_DENT_TRAIT, true)

    -- filets de salive entre les machoires (sommets reecrits a chaque image)
    G.salive = {}
    for _, f in ipairs({ -0.30, -0.13, 0.04, 0.19, 0.32 }) do
        local x = cx + W * f
        local k = math.sqrt(math.max(0, 1 - ((x - cx) / (RX * 0.90)) ^ 2))
        G.salive[#G.salive + 1] = { x = x, yH = cy - RY * 0.90 * k, yB = cy + RY * 0.90 * k, w = H / 300 + math.abs(f) * 2,
            v = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } } }
    end
end

-- Cercle unite, mis a la taille par matrice : aucune table par image. Centre
-- en (1, 1) et non en (0, 0) : surface.DrawPoly decoupe au cadre de l'ecran
-- dans le repere LOCAL, un cercle centre sur l'origine perdait trois quarts.
local CERCLE = {}
for i = 0, 17 do
    local a = i / 18 * math.pi * 2
    CERCLE[#CERCLE + 1] = { x = 1 + math.cos(a), y = 1 + math.sin(a) }
end
local CARRE = { { x = 0, y = 0 }, { x = 1, y = 0 }, { x = 1, y = 1 }, { x = 0, y = 1 } }

local M, VT, VS = Matrix(), Vector(), Vector(1, 1, 1)
local function Pousser(dx, dy, s, ox, oy)
    M:Identity()
    ox, oy = ox or 0, oy or 0
    VT.x, VT.y, VT.z = dx + ox, dy + oy, 0
    M:Translate(VT)
    if s and s ~= 1 then
        VS.x, VS.y, VS.z = s, s, 1
        M:Scale(VS)
        VT.x, VT.y = -ox, -oy
        M:Translate(VT)
    end
    cam.PushModelMatrix(M, true)   -- compose avec la matrice en place (la machoire)
end
local function PousserRect(x, y, sx, sy)
    M:Identity()
    VT.x, VT.y, VT.z = x, y, 0
    M:Translate(VT)
    VS.x, VS.y, VS.z = sx, sy, 1
    M:Scale(VS)
    cam.PushModelMatrix(M, true)
end

local function Peindre(liste)
    for i = 1, #liste do
        local p = liste[i]
        surface.SetDrawColor(p[1], p[2], p[3], p[4])
        surface.DrawPoly(p.v)
    end
end

local function Rond(x, y, r)
    PousserRect(x - r, y - r, r, r)
    surface.DrawPoly(CERCLE)
    cam.PopModelMatrix()
end

local function Lerp1(t, a, b) return a + (b - a) * t end
local function Doux(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function Rebond(t)   -- sortie avec un leger depassement
    t = math.Clamp(t, 0, 1)
    local s = 1.6
    t = t - 1
    return t * t * ((s + 1) * t + s) + 1
end

-- ── Etat de l'ecran (nil = aucune devoration) ───────────────────────────────
local E = nil
local NB_TACHES, NB_FILS = 18, 36

local function NouvelEtat(duree)
    local e = { t0 = CurTime(), duree = duree, tb = -10, nb = 0, fin = nil, cause = 0,
                claque = false, taches = {}, fils = {}, prochaineTache = 1, prochainFil = 1 }
    for i = 1, NB_TACHES do e.taches[i] = { on = false } end
    for i = 1, NB_FILS do e.fils[i] = { on = false } end
    return e
end

-- Ouverture des machoires : 1 = ouverte au repos, 0 = fermee, > 1 = grande ouverte.
local function Ouverture(e, now)
    local t = now - e.t0
    local repos = 0.86 + 0.05 * math.sin(now * 2.3) + 0.02 * math.sin(now * 5.1)
    local o
    if t < 0.30 then
        o = Lerp1(Doux(t / 0.30) ^ 1.6, 2.4, 0.10)                 -- la gueule se referme sur elle
    elseif t < 0.38 then
        o = 0.10
    elseif t < 1.0 then
        o = Lerp1(Rebond((t - 0.38) / 0.62), 0.10, repos)
    else
        o = repos
    end
    -- morsure : claque en 0,09 s, tient, se rouvre en 0,45 s
    local db = now - e.tb
    if db < 0.65 then
        local c
        if db < 0.09 then c = Doux(db / 0.09)
        elseif db < 0.16 then c = 1
        else c = 1 - Rebond((db - 0.16) / 0.45) end
        o = Lerp1(math.Clamp(c, 0, 1), o, 0.05)
    end
    if e.fin then
        local df = now - e.fin
        if e.cause == 1 then
            o = Lerp1(Doux(df / 0.22), o, -0.02)                   -- morte : elle se referme
        else
            o = Lerp1(Doux(df / 0.38) ^ 0.7, o, 2.8)               -- recrachee : grande ouverte
        end
    end
    return o
end

local function DessinerGueule()
    local e = E
    if not e then return end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if not G or ScrW() ~= W or ScrH() ~= H then Construire() end

    local now = CurTime()
    local t = now - e.t0
    local o = Ouverture(e, now)

    -- opacite d'ensemble : arrivee rapide, sortie sur la lumiere ou le noir
    local alpha = math.Clamp(t / 0.12, 0, 1)
    if e.fin then
        local df = now - e.fin
        if e.cause == 1 then
            alpha = alpha * (1 - math.Clamp((df - 1.6) / 0.8, 0, 1))
        else
            alpha = alpha * (1 - math.Clamp((df - 0.28) / 0.30, 0, 1))
        end
    end
    if alpha <= 0 then return end
    surface.SetAlphaMultiplier(alpha)
    draw.NoTexture()

    -- secousse a la morsure (et a la fermeture d'entree)
    local db = now - e.tb
    local amp = 0
    if db < 0.35 then amp = H * 0.022 * (1 - db / 0.35) end
    if t > 0.28 and t < 0.6 then amp = math.max(amp, H * 0.028 * (1 - (t - 0.28) / 0.32)) end
    local sx, sy = amp * math.sin(now * 91), amp * math.cos(now * 77)

    -- 1. la gorge, qui respire (deglutition lente)
    surface.SetDrawColor(64, 10, 26, 255)
    surface.DrawRect(0, 0, W, H)
    Pousser(sx, sy, 1 + 0.035 * math.sin(now * 4.4), G.gx, G.gy)
    Peindre(G.gorge)
    cam.PopModelMatrix()

    -- 2. filaments de chakra aspires vers la gorge
    for i = 1, NB_FILS do
        local f = e.fils[i]
        if f.on then
            local k = (now - f.t0) / f.d
            if k >= 1 then
                f.on = false
            elseif k > 0 then
                local q = k * k
                local x, y = Lerp1(q, f.x, G.gx), Lerp1(q, f.y, G.gy)
                local r = f.r * (1 - k * 0.65)
                surface.SetDrawColor(60, 150, 255, 70 * (1 - k * 0.5))
                Rond(x + sx, y + sy, r * 2.4)
                surface.SetDrawColor(110, 195, 255, 235 * (1 - k * 0.5))
                Rond(x + sx, y + sy, r)
                surface.SetDrawColor(225, 248, 255, 220 * (1 - k * 0.8))
                Rond(x + sx, y + sy, r * 0.45)
            end
        end
    end

    -- 3. le noir gagne quand la gueule se ferme
    local noir = math.Clamp((0.95 - o) / 0.9, 0, 1)
    if noir > 0 then
        surface.SetDrawColor(0, 0, 0, 235 * noir)
        surface.DrawRect(0, 0, W, H)
    end

    local dh = (1 - o) * G.ferme
    -- 4. dents du fond (elles bougent moins : elles sont plus loin)
    Pousser(0, sy + dh * 0.78)
    Peindre(G.arrH)
    cam.PopModelMatrix()
    Pousser(0, sy - dh * 0.78)
    Peindre(G.arrB)
    Peindre(G.langue)
    cam.PopModelMatrix()

    -- 5. salive tendue entre les machoires
    for i = 1, #G.salive do
        local s = G.salive[i]
        local yH, yB = s.yH + dh + sy, s.yB - dh + sy
        local gap = yB - yH
        local vis = math.Clamp((gap - H * 0.10) / (H * 0.25), 0, 1) * math.Clamp((H * 0.95 - gap) / (H * 0.3), 0, 1)
        if vis > 0.02 then
            local mx = s.x + math.sin(now * 1.7 + i) * H * 0.012
            local w = s.w * (0.6 + 0.4 * (1 - gap / H))
            local v = s.v
            v[1].x, v[1].y = s.x - w, yH
            v[2].x, v[2].y = s.x + w, yH
            v[3].x, v[3].y = mx + w * 0.4, yB
            v[4].x, v[4].y = mx - w * 0.4, yB
            surface.SetDrawColor(236, 206, 216, 110 * vis)
            surface.DrawPoly(v)
        end
    end

    -- 6. les machoires : levre, gencive, crocs, et le sang qui s'y accroche.
    -- surface.DrawPoly coupe a l'ecran AVANT la matrice : une machoire qui se
    -- deplace decouvre une bande au bord (comblee juste apres par un aplat de
    -- peau), et les machoires ne tremblent qu'a la verticale (sinon les cotes
    -- se decouvriraient).
    for j = 1, 2 do
        local haut = j == 1
        Pousser(0, sy + (haut and dh or -dh))
        Peindre(haut and G.haut or G.bas)
        local pointes = haut and G.pointesH or G.pointesB
        for i = 1, #pointes do
            local p = pointes[i]
            if p.sang > 0 then
                -- le sang « monte » doucement vers sa valeur
                p.vu = p.vu + (p.sang - p.vu) * math.min(1, FrameTime() * 6)
                local k = p.vu
                local tri = p.tri
                local bx, by = p.x - p.dx * p.h * 0.42 * k, p.y - p.dy * p.h * 0.42 * k
                tri[1].x, tri[1].y = p.x + p.dx * 2, p.y + p.dy * 2
                tri[2].x, tri[2].y = bx - p.tx * p.l * 0.30 * k, by - p.ty * p.l * 0.30 * k
                tri[3].x, tri[3].y = bx + p.tx * p.l * 0.30 * k, by + p.ty * p.l * 0.30 * k
                surface.SetDrawColor(128, 6, 12, 235)
                surface.DrawPoly(Sens(tri))
                if haut and k > 0.25 then
                    -- coulure sous les crocs du haut, avec sa goutte
                    local len = p.h * 0.55 * (k - 0.25) * (1 + 0.12 * math.sin(now * 2 + i))
                    surface.SetDrawColor(112, 4, 10, 230)
                    PousserRect(p.x - H * 0.002, p.y, H * 0.004, len)
                    surface.DrawPoly(CARRE)
                    cam.PopModelMatrix()
                    Rond(p.x, p.y + len, H * 0.0045)
                end
            end
        end
        cam.PopModelMatrix()
    end
    -- apres les machoires : l'aplat du bas cache aussi les crocs du haut qui
    -- descendent derriere la levre du bas quand la gueule se ferme
    local hH, hB = dh + sy, dh - sy
    surface.SetDrawColor(C_PEAU[1], C_PEAU[2], C_PEAU[3], 255)
    if hH > 0 then surface.DrawRect(0, 0, W, math.ceil(hH) + 1) end
    if hB > 0 then surface.DrawRect(0, H - math.ceil(hB) - 1, W, math.ceil(hB) + 1) end

    -- 7. taches de sang sur l'ecran
    for i = 1, NB_TACHES do
        local tache = e.taches[i]
        if tache.on then
            local age = now - tache.t0
            local a = math.Clamp(1 - (age - 5) / 2, 0, 1) * math.Clamp(age / 0.06, 0, 1)
            if a <= 0 then
                tache.on = false
            else
                local r = tache.r * math.min(1, 0.55 + age * 5)
                -- opaque : les ronds d'une meme tache se fondent au lieu de faire des bulles
                surface.SetDrawColor(86, 2, 8, 255 * a)
                Rond(tache.x, tache.y, r)
                for k = 1, #tache.sat do
                    local s = tache.sat[k]
                    Rond(tache.x + s[1] * r, tache.y + s[2] * r, s[3] * r)
                end
                -- elle coule, depuis son bord bas, et finit en goutte
                local len = math.min(tache.coule, age * tache.coule * 0.30)
                if len > 1 then
                    PousserRect(tache.x - r * 0.10, tache.y + r * 0.5, r * 0.20, len)
                    surface.DrawPoly(CARRE)
                    cam.PopModelMatrix()
                    Rond(tache.x, tache.y + r * 0.5 + len, r * 0.17)
                end
                surface.SetDrawColor(132, 8, 14, 255 * a)
                Rond(tache.x - r * 0.18, tache.y - r * 0.16, r * 0.50)
                surface.SetDrawColor(205, 72, 72, 140 * a)
                Rond(tache.x - r * 0.33, tache.y - r * 0.33, r * 0.11)
            end
        end
    end

    -- 8. eclairs : rouge a la morsure, blanc a la sortie
    if db < 0.25 then
        surface.SetDrawColor(170, 0, 0, 120 * (1 - db / 0.25))
        surface.DrawRect(0, 0, W, H)
    end
    if e.fin and e.cause ~= 1 then
        local df = now - e.fin
        local f = df < 0.22 and df / 0.22 or 1 - (df - 0.22) / 0.40
        if f > 0 then
            surface.SetDrawColor(255, 250, 238, 255 * math.Clamp(f, 0, 1))
            surface.DrawRect(0, 0, W, H)
        end
    end

    surface.SetAlphaMultiplier(1)
end

local function Tacher(e, n)
    for _ = 1, n do
        local tache = e.taches[e.prochaineTache]
        e.prochaineTache = e.prochaineTache % NB_TACHES + 1
        tache.on, tache.t0 = true, CurTime()
        -- surtout vers les bords, la ou les dents mordent
        local bord = math.random() < 0.5
        tache.x = bord and (math.random() < 0.5 and math.Rand(0.04, 0.28) or math.Rand(0.72, 0.96)) * W or math.Rand(0.2, 0.8) * W
        tache.y = math.Rand(0.08, 0.6) * H
        tache.r = H * math.Rand(0.028, 0.065)
        tache.coule = H * math.Rand(0.06, 0.24)
        tache.sat = tache.sat or {}
        for k = 1, 9 do
            local a = math.Rand(0, math.pi * 2)
            -- moitie collee a la tache (contour irregulier), moitie projetee autour
            local d = k <= 5 and math.Rand(0.55, 0.95) or math.Rand(1.2, 2.3)
            tache.sat[k] = tache.sat[k] or {}
            tache.sat[k][1], tache.sat[k][2] = math.cos(a) * d, math.sin(a) * d
            tache.sat[k][3] = k <= 5 and math.Rand(0.45, 0.70) or math.Rand(0.10, 0.28)
        end
    end
end

local function Aspirer(e, n)
    local now = CurTime()
    for i = 1, n do
        local f = e.fils[e.prochainFil]
        e.prochainFil = e.prochainFil % NB_FILS + 1
        local a = math.Rand(0, math.pi * 2)
        f.on, f.t0, f.d = true, now + i * 0.03, math.Rand(0.6, 1.05)
        f.x, f.y = W * 0.5 + math.cos(a) * W * math.Rand(0.30, 0.52), H * 0.5 + math.sin(a) * H * math.Rand(0.30, 0.50)
        f.r = H * math.Rand(0.011, 0.022)
    end
end

local function SaignerDents()
    if not G then return end
    for _, pointes in ipairs({ G.pointesH, G.pointesB }) do
        for i = 1, #pointes do
            local p = pointes[i]
            -- les crocs de devant prennent le plus de sang
            local devant = 1 - math.abs(p.x - W * 0.5) / (W * 0.6)
            if math.random() < 0.35 + devant * 0.5 then
                p.sang = math.min(1, p.sang + math.Rand(0.12, 0.32) * (0.5 + devant))
            end
        end
    end
end

local function NettoyerDents()
    if not G then return end
    for _, pointes in ipairs({ G.pointesH, G.pointesB }) do
        for i = 1, #pointes do pointes[i].sang, pointes[i].vu = 0, 0 end
    end
end

-- ── Le son de l'ecran : a poser et retirer une fois (jamais dans le dessin) ──
local sonsPoses = false
local function PoserSons(lp)
    if sonsPoses then return end
    sonsPoses = true
    lp:EmitSound(SON_VENTRE, 75, 100, 0.55)
    lp:EmitSound(SON_COEUR, 75, 100, 0.7)
    lp:SetDSP(15, false)
end
local function RetirerSons(lp)
    if not sonsPoses then return end
    sonsPoses = false
    if IsValid(lp) then
        lp:StopSound(SON_VENTRE)
        lp:StopSound(SON_COEUR)
        lp:SetDSP(0, true)
    end
end

-- ════════════════════════════════════════════════════════════════════════════
--  CE QUE VOIENT LES AUTRES : l'aspiration, les morsures sur la lame
-- ════════════════════════════════════════════════════════════════════════════

local SCENES, CLONES = {}, {}

-- Le bout de la lame, la ou Samehada a sa gueule (calcule une fois par modele,
-- sur l'axe le plus long de la lame).
local BOUT = {}
local function BoutDeLame(csm)
    local mdl = csm:GetModel()
    local b = BOUT[mdl]
    if not b then
        local mn, mx = csm:GetModelBounds()
        local ext = mx - mn
        local axe = (ext.x >= ext.y and ext.x >= ext.z) and "x" or (ext.y >= ext.z and "y" or "z")
        b = (mn + mx) * 0.5
        local bout = math.abs(mx[axe]) >= math.abs(mn[axe]) and mx[axe] or mn[axe]
        b[axe] = b[axe] + (bout - b[axe]) * 0.85
        BOUT[mdl] = b
    end
    return b
end

local OS_MAIN = {}
local function Gueule(porteur)
    local w = porteur:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == "ark_swep_samehada" and IsValid(w._swordCSM) then
        local csm = w._swordCSM
        return csm:LocalToWorld(BoutDeLame(csm) * (csm:GetModelScale() or 1))
    end
    local mdl = porteur:GetModel()
    local os_ = OS_MAIN[mdl]
    if os_ == nil then
        os_ = porteur:LookupBone("ValveBiped.Bip01_R_Hand") or false
        OS_MAIN[mdl] = os_
    end
    if os_ then
        local m = porteur:GetBoneMatrix(os_)
        if m then return m:GetTranslation() + porteur:GetForward() * 16 + porteur:GetUp() * 8 end
    end
    return porteur:GetPos() + porteur:GetForward() * 30 + porteur:GetUp() * 50
end

local SEQ_ASPIRE = { "arkaia_m_beaten_spinblowoff", "arkaia_m_beaten_d29nj1_start" }

-- Victime masquee : sa tete est une ombre. Le masque ne suit pas le corps qui retrecit, et le visage ne doit pas se voir.
local MAT_OMBRE = Material("models/debug/debugwhite")

local function CreerClone(porteur, victime, depart)
    local fp
    if victime:IsPlayer() and ARK_CreateFakePlayer then
        fp = ARK_CreateFakePlayer(victime)
        if fp and IsValid(fp.head) then fp.head:AddEffects(EF_BONEMERGE_FASTCULL) end
    end
    if not fp then
        local mdl = victime:GetModel()
        if not mdl or mdl == "" then return end
        local cs = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if not IsValid(cs) then return end
        cs:SetNoDraw(true)
        cs:SetSkin(victime:GetSkin())
        fp = { body = cs }
    end
    local b = fp.body
    for _, nom in ipairs(SEQ_ASPIRE) do
        local s = b:LookupSequence(nom)
        if s and s >= 0 then
            b:ResetSequence(s)
            b:SetCycle(0)
            b:SetPlaybackRate(1.4)
            break
        end
    end
    local vers = porteur:GetPos() - depart
    CLONES[#CLONES + 1] = { fp = fp, porteur = porteur, depart = depart, t0 = CurTime(),
        yaw = vers:Angle().y, echelle = b:GetModelScale() or 1, pos = Vector(), ang = Angle(),
        prochaineTrace = 0, masque = victime:IsPlayer() and ARK_EstMasque ~= nil and ARK_EstMasque(victime) == true }
end

local function FinirClone(c, ok)
    if ok and IsValid(c.porteur) then
        local g = Gueule(c.porteur)
        ParticleEffect(FX_GERBE, g, ANG_ZERO)
        sound.Play(SON_CLAQUE, g, 80, math.random(95, 105), 1)
        sound.Play(SON_CRAQUE[math.random(2)], g, 75, math.random(92, 104), 1)
    end
    if IsValid(c.fp.head) then c.fp.head:Remove() end
    if IsValid(c.fp.body) then c.fp.body:Remove() end
end

local function DessinerClones(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_PasseRefraction then return end
    local now = CurTime()
    for i = #CLONES, 1, -1 do
        local c = CLONES[i]
        local t = (now - c.t0) / DUREE_ASPIRE
        local b = c.fp.body
        if t >= 1 or not IsValid(b) or not IsValid(c.porteur) then
            FinirClone(c, t >= 1)
            table.remove(CLONES, i)
        else
            local e = t * t * (0.35 + 0.65 * t)          -- lent au depart, happe a la fin
            local g = Gueule(c.porteur)
            local s = Lerp1(e, c.echelle, c.echelle * 0.06)
            local p = c.pos
            p.x = Lerp1(e, c.depart.x, g.x)
            p.y = Lerp1(e, c.depart.y, g.y)
            p.z = Lerp1(e, c.depart.z, g.z - 36 * s) + math.sin(e * math.pi) * 28
            local a = c.ang
            a.p = Lerp1(e, 0, 80)
            a.y = c.yaw + e * 220
            a.r = math.sin(t * 22) * 12 * (1 - e)
            b:SetPos(p)
            b:SetAngles(a)
            if c.s ~= s then b:SetModelScale(s, 0) c.s = s end
            if ARK_AvancerAnim then ARK_AvancerAnim(b) else b:FrameAdvance() end
            b:SetupBones()
            b:DrawModel()
            local h = c.fp.head
            if IsValid(h) then
                h:SetupBones()
                if c.masque then
                    render.SuppressEngineLighting(true)
                    render.ResetModelLighting(0, 0, 0)
                    render.MaterialOverride(MAT_OMBRE)
                    render.SetColorModulation(0, 0, 0)
                    h:DrawModel()
                    render.SetColorModulation(1, 1, 1)
                    render.MaterialOverride(nil)
                    render.SuppressEngineLighting(false)
                else
                    h:DrawModel()
                    if ARK_DessinerCheveux then ARK_DessinerCheveux(h) end
                end
            end
            if now >= c.prochaineTrace then
                c.prochaineTrace = now + 0.07
                p.z = p.z + 36 * s
                ParticleEffect(FX_GOUTTE, p, ANG_ZERO)
            end
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════════
--  Cycle de vie : les hooks ne vivent que pendant un effet
-- ════════════════════════════════════════════════════════════════════════════

local actifs = false
local Penser

local function Allumer()
    if actifs then return end
    actifs = true
    hook.Add("Think", "ARK_SamehadaGueule", Penser)
    hook.Add("HUDPaintBackground", "ARK_SamehadaGueule", DessinerGueule)
    hook.Add("PostDrawOpaqueRenderables", "ARK_SamehadaGueule", DessinerClones)
end

local function Eteindre()
    actifs = false
    hook.Remove("Think", "ARK_SamehadaGueule")
    hook.Remove("HUDPaintBackground", "ARK_SamehadaGueule")
    hook.Remove("PostDrawOpaqueRenderables", "ARK_SamehadaGueule")
end

local function FinirEcran(cause)
    if not E or E.fin then return end
    E.fin, E.cause = CurTime(), cause
    local lp = LocalPlayer()
    if cause == 1 then
        surface.PlaySound(SON_CRAQUE[1])
        surface.PlaySound(SON_DEGLUTIT[math.random(2)])
        if ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal("fondu_noir", 1) end
    else
        surface.PlaySound(SON_CRACHE)
        surface.PlaySound(SON_EAU)
        if ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal("fondu_blanc", 0.45) end
    end
    if cause ~= 1 then RetirerSons(lp) end
end

Penser = function()
    local now = CurTime()
    local lp = LocalPlayer()

    if E then
        local t = now - E.t0
        if not E.claque and t >= 0.27 then
            E.claque = true
            surface.PlaySound(SON_CLAQUE)
            surface.PlaySound(SON_CRAQUE[2])
            Tacher(E, 3)
            SaignerDents()
        end
        -- preuves locales : plus avalee, morte, ou echeance depassee
        if not E.fin then
            if t > 0.8 and IsValid(lp) and not lp:GetNWBool("Samehada_Devoured", false) then
                FinirEcran(lp:Alive() and 0 or 1)
            elseif IsValid(lp) and not lp:Alive() then
                FinirEcran(1)
            elseif t > E.duree + 2 then
                FinirEcran(2)
            end
        end
        if E.fin then
            local reste = (E.cause == 1) and 2.5 or 0.7
            if now - E.fin >= reste then
                RetirerSons(lp)
                NettoyerDents()
                E = nil
            end
        end
    end

    for porteur, sc in pairs(SCENES) do
        if now > sc.echeance or not IsValid(porteur) then
            SCENES[porteur] = nil
        elseif now >= sc.goutte then
            sc.goutte = now + 0.45
            local g = Gueule(porteur)
            if g:DistToSqr(EyePos()) < DIST_EFFETS2 then ParticleEffect(FX_GOUTTE, g, ANG_BAS) end
        end
    end

    if not E and #CLONES == 0 and next(SCENES) == nil then Eteindre() end
end

-- ════════════════════════════════════════════════════════════════════════════
--  Reception
-- ════════════════════════════════════════════════════════════════════════════

for _, s in ipairs({ SON_ASPIRE, SON_CLAQUE, SON_GRONDE, SON_CRACHE, SON_EAU, SON_COEUR, SON_VENTRE }) do util.PrecacheSound(s) end
for _, l in ipairs({ SON_CRAQUE, SON_CHAIR, SON_DEGLUTIT }) do for _, s in ipairs(l) do util.PrecacheSound(s) end end

net.Receive("ARK_Samehada_Gueule", function()
    local quoi = net.ReadUInt(2)
    local porteur = net.ReadEntity()
    local victime = net.ReadEntity()
    local lp = LocalPlayer()
    local now = CurTime()

    if quoi == AVALE then
        local depart = net.ReadVector()
        local duree = net.ReadFloat()
        if victime == lp then
            E = NouvelEtat(duree)
            NettoyerDents()
            surface.PlaySound(SON_ASPIRE)
            surface.PlaySound(SON_GRONDE)
            PoserSons(lp)
            Allumer()
        elseif IsValid(porteur) then
            SCENES[porteur] = { victime = victime, echeance = now + duree + 2, goutte = now + 0.6 }
            if IsValid(victime) and depart:DistToSqr(EyePos()) < DIST_EFFETS2 then
                CreerClone(porteur, victime, depart)
                sound.Play(SON_ASPIRE, depart, 75, 100, 1)
            end
            Allumer()
        end

    elseif quoi == MORSURE then
        local n = net.ReadUInt(8)
        local vole = net.ReadBool()
        if victime == lp and E and not E.fin then
            E.tb, E.nb = now, n
            Tacher(E, math.random(2, 3))
            SaignerDents()
            if vole then Aspirer(E, 14) end
            surface.PlaySound(SON_CRAQUE[n % 2 + 1])
            surface.PlaySound(SON_CHAIR[math.random(4)])
            if n % 3 == 0 then surface.PlaySound(SON_DEGLUTIT[math.random(2)]) end
        elseif IsValid(porteur) then
            local g = Gueule(porteur)
            if g:DistToSqr(EyePos()) < DIST_EFFETS2 then
                ParticleEffect(FX_MORSURE, g, ANG_ZERO)
                sound.Play(SON_CRAQUE[math.random(2)], g, 72, math.random(92, 108), 1)
                if n % 3 == 0 then sound.Play(SON_DEGLUTIT[math.random(2)], g, 68, 100, 1) end
            end
            if porteur == lp and ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal("impact", 0.3) end
        end

    elseif quoi == SORTIE then
        local sortie = net.ReadVector()
        local cause = net.ReadUInt(2)
        if victime == lp then
            FinirEcran(cause)
        end
        if IsValid(porteur) then SCENES[porteur] = nil end
        if victime ~= lp and sortie:DistToSqr(EyePos()) < DIST_EFFETS2 then
            if cause == 1 then
                local g = IsValid(porteur) and Gueule(porteur) or sortie
                ParticleEffect(FX_MORT, g, ANG_ZERO)
                sound.Play(SON_CRAQUE[1], g, 80, 90, 1)
                sound.Play(SON_DEGLUTIT[math.random(2)], g, 75, 95, 1)
            else
                ParticleEffect(FX_GERBE, sortie + Vector(0, 0, 40), ANG_ZERO)
                sound.Play(SON_CRACHE, sortie, 78, 100, 1)
                sound.Play(SON_EAU, sortie, 70, 100, 1)
            end
        end
    end
end)

