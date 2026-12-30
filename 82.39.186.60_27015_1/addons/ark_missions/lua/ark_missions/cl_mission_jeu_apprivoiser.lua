-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_jeu_apprivoiser.lua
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

if SERVER then return end

-- ============================================================================
--  MINI-JEU « APPRIVOISER » (mission Le chat perdu)
--
--  Le chat, en gros plan dans un medaillon, renifle l'air. On lui tend une
--  friandise (la souris) : tant qu'elle reste pres de son museau, sans geste
--  brusque, sa CONFIANCE monte. Un mouvement trop vif et il sursaute (il
--  feule, recule, la confiance chute). De temps en temps un bruit de la foret
--  (un corbeau s'envole, une branche craque) : il faut alors NE PLUS BOUGER
--  le temps qu'il se rassure. A 100 %, il se laisse prendre dans les bras.
--
--  Chaque chat est different : son pelage (noir, gris raye, blanc) et son
--  temperament (craintif, joueur, paresseux, gourmand, fier) changent la taille
--  de la zone, ses mouvements de tete et la frequence des bruits.
--
--  Le visage est dessine en formes (RNDX + polygones) : oreilles, yeux qui
--  suivent la friandise, paupieres, pupilles qui se dilatent, moustaches,
--  bouche qui feule. Aucun modele, aucune texture.
--
--  Recette « UI poussee » (UI_AVANCEE.md) : horloge locale (un sursaut fige le
--  temps 90 ms), sons, secousse, particules en reserves prealouees, textes
--  prepares hors du dessin, zero allocation dans les Paint, panneau
--  temporaire : aucun hook permanent (hors reconstruction des polices).
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
local J = ARK_MISSIONS.Jeux or {}
ARK_MISSIONS.Jeux = J

local RNDX = include("rndx.lua")
local IsValid, RealTime, LocalPlayer = IsValid, RealTime, LocalPlayer
local floor, max, min, sqrt = math.floor, math.max, math.min, math.sqrt
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R, TA_T, TA_B = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM

local K = ScrH() / 1080
local function S(v) return max(1, floor(v * K)) end

-- polices : les ArkUI_* de la charte (citees par leur nom) + deux du jeu
local F_TITRE, F_NUM = "ArkMissionJeu_Titre", "ArkMissionJeu_Num"
local F_H2, F_SMALL, F_TINY = "ArkUI_H2", "ArkUI_Small", "ArkUI_Tiny"
local function Polices()
    K = ScrH() / 1080
    surface.CreateFont(F_TITRE, { font = "Chinese Rocks Rg", size = S(54), weight = 500, antialias = true, extended = true })
    surface.CreateFont(F_NUM, { font = "Chakra Petch", size = S(24), weight = 700, antialias = true, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkMissionJeu_Polices", Polices)

-- ── Palette ─────────────────────────────────────────────────────────────────
local OR          = Color(232, 168, 72)
local TEXTE       = Color(240, 236, 228)
local TEXTE_2     = Color(168, 162, 154)
local ROUGE       = Color(226, 84, 84)
local VERT        = Color(118, 196, 110)
local NOIR        = Color(0, 0, 0)
local BLANC       = Color(255, 255, 255)
local VOILE       = Color(8, 10, 14)
local FOND_FROID  = Color(24, 30, 40)
local FOND_CHAUD  = Color(62, 44, 26)
local OEIL        = Color(250, 250, 246)
local PUPILLE     = Color(16, 14, 18)
local TRAIT       = Color(22, 20, 24)
local POISSON     = Color(150, 180, 200)
local POISSON_DOS = Color(102, 130, 152)
local PLUME       = Color(30, 30, 36)
local FEUILLE     = Color(150, 112, 52)
local SOUFFLE     = Color(220, 226, 232)

-- pelages (famille de peau du modele) : 0 noir, 1 gris raye, 2 blanc
local PELAGES = {
    [0] = { fourrure = Color(42, 42, 46), ombre = Color(26, 26, 30), museau = Color(66, 66, 72), rayure = nil,
            nez = Color(70, 56, 62), moustache = Color(206, 206, 212), oreille = Color(146, 94, 108) },
    [1] = { fourrure = Color(142, 143, 142), ombre = Color(112, 113, 112), museau = Color(180, 181, 180), rayure = Color(64, 64, 68),
            nez = Color(72, 60, 64), moustache = Color(238, 238, 238), oreille = Color(198, 132, 146) },
    [2] = { fourrure = Color(234, 232, 228), ombre = Color(204, 202, 198), museau = Color(250, 250, 248), rayure = nil,
            nez = Color(228, 142, 156), moustache = Color(150, 150, 156), oreille = Color(238, 170, 182) },
}

-- temperaments (mode) : zone, amplitude des mouvements de tete, vitesse de
-- confiance, intervalle des bruits, frequence a laquelle il detourne la tete,
-- seuil du geste brusque
local TEMPERAMENTS = {
    [0] = { zone = 1.00, ampl = 1.00, gain = 1.00, evt = { 6, 9 },   detour = { 7, 11 }, brusque = 1.00 },  -- ordinaire
    [1] = { zone = 0.80, ampl = 0.90, gain = 0.85, evt = { 4.5, 7 }, detour = { 7, 11 }, brusque = 0.80 },  -- craintif
    [2] = { zone = 1.00, ampl = 1.45, gain = 1.05, evt = { 6, 9 },   detour = { 5, 8 },  brusque = 1.00 },  -- joueur
    [3] = { zone = 1.10, ampl = 0.55, gain = 0.80, evt = { 8, 12 },  detour = { 9, 14 }, brusque = 1.10 },  -- paresseux
    [4] = { zone = 1.35, ampl = 1.00, gain = 1.25, evt = { 6, 9 },   detour = { 8, 12 }, brusque = 1.00 },  -- gourmand
    [5] = { zone = 0.95, ampl = 0.90, gain = 0.90, evt = { 6, 9 },   detour = { 3, 5 },  brusque = 1.00 },  -- fier
}
local NIVEAUX = { [1] = { zone = 1.15, gain = 1.15 }, [2] = { zone = 1.00, gain = 1.00 }, [3] = { zone = 0.85, gain = 0.90 } }

-- reglages de base (a 1080p)
local RM, HR, ZONE = 230, 118, 66
local AMPL_X, AMPL_Y, DETOUR = 55, 34, 95
local V_BRUSQUE, V_CALME, V_IMMOBILE = 1700, 900, 90
local GAIN, PERTE_HORS, PERTE_BRUSQUE = 12, 3, 16
local GAIN_RASSURE, PERTE_EFFRAIE = 7, 14
local FENETRE_EVT = 1.4
local PALIERS = { 35, 70 }
-- « CONFIANCE 64 % », « 0:23 » : faits une fois (les secondes a l'ouverture
-- d'une partie), jamais pendant qu'elle se joue
local TXT_PCT, TXT_SEC = {}, {}
for p = 0, 100 do TXT_PCT[p] = "CONFIANCE  " .. p .. " %" end
local function PreparerSecondes(n)
    for s = 0, n do
        if not TXT_SEC[s] then TXT_SEC[s] = string.format("%d:%02d", math.floor(s / 60), s % 60) end
    end
end

-- ── Sons ────────────────────────────────────────────────────────────────────
local MIAOU = "slayn/arkaia/arkaia_chat/chatmiole.wav"
local FEULE = "slayn/arkaia/arkaia_sfx/chatattaque.wav"
local BRUITS = {
    -- fly1.wav n'existe pas ; flap2.wav BOUCLE SANS FIN (repere smpl du wav, lu le 19/12) : coupe apres `duree` s
    { son = "npc/crow/flap2.wav", duree = 1.4, particule = "plume", texte = "Un corbeau s'envole !" },
    { son = "physics/wood/wood_plank_break1.wav", particule = "feuille", texte = "Une branche craque !" },
    { son = "npc/crow/idle1.wav", particule = "plume", texte = "Un corbeau croasse !" },
}
local function Son(chemin, hauteur, volume, duree)
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    lp:EmitSound(chemin, 60, hauteur or 100, volume or 0.6, CHAN_STATIC)
    if duree then
        timer.Simple(duree, function() if IsValid(lp) then lp:StopSound(chemin) end end)
    end
end

-- ── Couleurs de brouillon (anneau : aucune allocation au dessin) ────────────
local ANNEAU, ia = {}, 0
for i = 1, 40 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 40 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end
local function CM(a, b, t, alpha)
    ia = ia % 40 + 1
    local c = ANNEAU[ia]
    t = clamp(t, 0, 1)
    c.r = a.r + (b.r - a.r) * t
    c.g = a.g + (b.g - a.g) * t
    c.b = a.b + (b.b - a.b) * t
    c.a = alpha or 255
    return c
end

local function OutCubic(t) t = clamp(t, 0, 1) local u = 1 - t return 1 - u * u * u end
local function OutBack(t) t = clamp(t, 0, 1) local u = t - 1 return 1 + 2.70158 * u * u * u + 1.70158 * u * u end
local function Approche(cur, cible, dt, v) return cur + (cible - cur) * clamp(dt * v, 0, 1) end

-- ── Primitives ──────────────────────────────────────────────────────────────
--- Disque de rayon `r` (RNDX.DrawCircle prend le DIAMETRE).
local function Rond(x, y, r, col)
    if r < 0.5 then return end
    RNDX.DrawCircle(x, y, r * 2, col)
end

--- Capsule centree (pupille, oeil ferme, feuille).
local function Capsule(x, y, w, h, col)
    if w < 0.5 or h < 0.5 then return end
    RNDX.Draw(min(w, h) * 0.5, x - w * 0.5, y - h * 0.5, w, h, col)
end

local TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
--- Triangle plein ; remis dans le sens horaire a l'ecran (surface.DrawPoly
--- elimine l'autre sens).
local function Triangle(x1, y1, x2, y2, x3, y3, col)
    if (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) < 0 then x2, y2, x3, y3 = x3, y3, x2, y2 end
    TRI[1].x, TRI[1].y = x1, y1
    TRI[2].x, TRI[2].y = x2, y2
    TRI[3].x, TRI[3].y = x3, y3
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(TRI)
end

--- Trait epais de (x1, y1) a (x2, y2).
local function Trait(x1, y1, x2, y2, ep, col)
    local dx, dy = x2 - x1, y2 - y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated((x1 + x2) * 0.5, (y1 + y2) * 0.5, l, ep, -math.deg(math.atan2(dy, dx)))
end

-- Arc d'anneau par quadrilateres, sens horaire (meme recette que le tableau).
local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Arc(cx, cy, r, ep, a0, a1, col)
    if a1 <= a0 then return end
    local n = max(2, math.ceil((a1 - a0) / (pi * 2) * 72))
    local ri = r - ep
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 0, n - 1 do
        local t0 = a0 + (a1 - a0) * (i / n)
        local t1 = a0 + (a1 - a0) * ((i + 1) / n)
        local c0, s0, c1, s1 = cos(t0), sin(t0), cos(t1), sin(t1)
        QUAD[1].x, QUAD[1].y = cx + c0 * r, cy + s0 * r
        QUAD[2].x, QUAD[2].y = cx + c1 * r, cy + s1 * r
        QUAD[3].x, QUAD[3].y = cx + c1 * ri, cy + s1 * ri
        QUAD[4].x, QUAD[4].y = cx + c0 * ri, cy + s0 * ri
        surface.DrawPoly(QUAD)
    end
end

-- ── Reserves de particules (prealouees) ─────────────────────────────────────
local function Reserve(n)
    local t = { i = 0 }
    for k = 1, n do t[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, rot = 0, vr = 0, taille = 1, genre = 1 } end
    return t
end
local function Emettre(res, x, y, vx, vy, duree, taille, genre, vr)
    res.i = res.i % #res + 1
    local p = res[res.i]
    p.x, p.y, p.vx, p.vy = x, y, vx, vy
    p.vie, p.duree, p.taille, p.genre = duree, duree, taille, genre or 1
    p.rot, p.vr = math.Rand(0, 360), vr or 0
end
local function Avancer(res, dt, gravite)
    for k = 1, #res do
        local p = res[k]
        if p.vie > 0 then
            p.vie = p.vie - dt
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            p.vy = p.vy + (gravite or 0) * dt
            p.rot = p.rot + p.vr * dt
        end
    end
end

-- ── Le visage du chat ───────────────────────────────────────────────────────
--- Dessine la tete centree en (cx, cy), rayon hr. `e` = expression :
---   oreilles 0 (aplaties) .. 1 (dressees), pupille 0 (fente) .. 1 (ronde),
---   paupiere 0 (ouvert) .. 1 (ferme), regardX / regardY (-1..1), feule (0..1),
---   content (0..1 : yeux en demi-lune), frisson (moustaches), a (opacite).
local function Oreille(cx, cy, hr, cote, e, pel, a)
    -- base de l'oreille sur le crane, pointe qui se couche vers l'exterieur
    local o = e.oreilles
    local bx1, by1 = cx + cote * hr * 0.95, cy - hr * 0.30
    local bx2, by2 = cx + cote * hr * 0.22, cy - hr * 0.86
    local px = cx + cote * hr * (1.35 - o * 0.52)
    local py = cy - hr * (0.72 + o * 0.70)
    Triangle(bx1, by1, bx2, by2, px, py, CA(pel.fourrure, a))
    -- l'interieur, rose, un peu plus petit
    local gx, gy = (bx1 + bx2 + px) / 3, (by1 + by2 + py) / 3
    local k = 0.58
    Triangle(gx + (bx1 - gx) * k, gy + (by1 - gy) * k + hr * 0.03, gx + (bx2 - gx) * k, gy + (by2 - gy) * k + hr * 0.03,
        gx + (px - gx) * k, gy + (py - gy) * k + hr * 0.05, CA(pel.oreille, a))
end

local function Oeil(x, y, hr, e, pel, a)
    local r = hr * 0.235
    Rond(x, y, r + max(1, hr * 0.022), CA(TRAIT, a))
    Rond(x, y, r, CA(OEIL, a))
    -- pupille : fente au calme, ronde quand il a peur ou qu'il est intrigue
    local pw = hr * (0.10 + 0.24 * e.pupille)
    local ph = hr * (0.36 + 0.02 * e.pupille)
    local ox, oy = e.regardX * r * 0.38, e.regardY * r * 0.30
    Capsule(x + ox, y + oy, pw, ph, CA(PUPILLE, a))
    Rond(x + ox - pw * 0.22, y + oy - ph * 0.22, hr * 0.045, CA(BLANC, 230 * a / 255))
    -- paupiere : fourrure posee sur le haut de l'oeil (elle deborde sur le front,
    -- de la meme couleur : invisible)
    local p = e.paupiere
    if p > 0.02 then
        local haut = y - r - hr * 0.04
        local h = (2 * r + hr * 0.04) * p
        RNDX.Draw(0, x - r - 2, haut - hr * 0.1, 2 * r + 4, h + hr * 0.1, CA(pel.fourrure, a))
        Trait(x - r * 0.95, haut + h, x + r * 0.95, haut + h, max(2, hr * 0.03), CA(TRAIT, a))
    end
end

local function DessinerChat(cx, cy, hr, e, pel)
    local a = e.a
    if a <= 1 then return end

    Oreille(cx, cy, hr, -1, e, pel, a)
    Oreille(cx, cy, hr, 1, e, pel, a)

    -- tete et joues : la forme ronde et large du bas d'un visage de chat
    Rond(cx, cy + hr * 0.06, hr * 1.02, CA(pel.ombre, a))
    Rond(cx, cy, hr, CA(pel.fourrure, a))
    Rond(cx - hr * 0.48, cy + hr * 0.30, hr * 0.60, CA(pel.fourrure, a))
    Rond(cx + hr * 0.48, cy + hr * 0.30, hr * 0.60, CA(pel.fourrure, a))

    -- rayures du chat gris : le « M » du front et les traits des joues
    if pel.rayure then
        local rc = CA(pel.rayure, a)
        Capsule(cx, cy - hr * 0.66, hr * 0.075, hr * 0.30, rc)
        Capsule(cx - hr * 0.22, cy - hr * 0.60, hr * 0.07, hr * 0.26, rc)
        Capsule(cx + hr * 0.22, cy - hr * 0.60, hr * 0.07, hr * 0.26, rc)
        for s = -1, 1, 2 do
            Trait(cx + s * hr * 0.70, cy + hr * 0.12, cx + s * hr * 1.02, cy + hr * 0.06, hr * 0.06, rc)
            Trait(cx + s * hr * 0.74, cy + hr * 0.32, cx + s * hr * 1.04, cy + hr * 0.30, hr * 0.06, rc)
        end
    end

    -- museau
    Rond(cx - hr * 0.15, cy + hr * 0.40, hr * 0.21, CA(pel.museau, a))
    Rond(cx + hr * 0.15, cy + hr * 0.40, hr * 0.21, CA(pel.museau, a))

    -- yeux (ou demi-lunes quand il est aux anges)
    local ey = cy - hr * 0.06
    if e.content > 0.5 then
        local ep = max(2, hr * 0.05)
        for s = -1, 1, 2 do
            local x = cx + s * hr * 0.40
            Trait(x - hr * 0.16, ey + hr * 0.04, x, ey - hr * 0.07, ep, CA(TRAIT, a))
            Trait(x, ey - hr * 0.07, x + hr * 0.16, ey + hr * 0.04, ep, CA(TRAIT, a))
        end
    else
        Oeil(cx - hr * 0.40, ey, hr, e, pel, a)
        Oeil(cx + hr * 0.40, ey, hr, e, pel, a)
    end

    -- nez et bouche
    local nx, ny = cx, cy + hr * 0.28
    Triangle(nx - hr * 0.09, ny - hr * 0.035, nx + hr * 0.09, ny - hr * 0.035, nx, ny + hr * 0.07, CA(pel.nez, a))
    local ep = max(2, hr * 0.028)
    if e.feule > 0.05 then
        -- il feule : gueule ouverte, deux crocs
        local ow, oh = hr * (0.20 + 0.10 * e.feule), hr * (0.12 + 0.14 * e.feule)
        Capsule(nx, ny + hr * 0.20, ow, oh, CA(TRAIT, a))
        local fy = ny + hr * 0.20 - oh * 0.5
        Triangle(nx - ow * 0.30, fy, nx - ow * 0.14, fy, nx - ow * 0.22, fy + oh * 0.45, CA(OEIL, a))
        Triangle(nx + ow * 0.14, fy, nx + ow * 0.30, fy, nx + ow * 0.22, fy + oh * 0.45, CA(OEIL, a))
    else
        Trait(nx, ny + hr * 0.06, nx, ny + hr * 0.13, ep, CA(TRAIT, a))
        Trait(nx, ny + hr * 0.13, nx - hr * 0.10, ny + hr * 0.19, ep, CA(TRAIT, a))
        Trait(nx, ny + hr * 0.13, nx + hr * 0.10, ny + hr * 0.19, ep, CA(TRAIT, a))
    end

    -- moustaches (elles fremissent quand il renifle)
    local fr = e.frisson
    local mc = CA(pel.moustache, 220 * a / 255)
    local mep = max(1, hr * 0.018)
    for s = -1, 1, 2 do
        for k = 0, 2 do
            local y0 = ny + hr * (0.10 + k * 0.07)
            Trait(cx + s * hr * 0.28, y0, cx + s * hr * 1.08, y0 + hr * (-0.10 + k * 0.10) + fr * sin(k * 2.1 + e.t * 30) * hr * 0.03, mep, mc)
        end
    end
end

-- ── La friandise (le curseur) ───────────────────────────────────────────────
local function DessinerPoisson(x, y, t, sens, eclat)
    local w, h = t, t * 0.46
    RNDX.DrawShadows(h * 0.5, x - w * 0.5, y - h * 0.5 + t * 0.12, w, h, CA(NOIR, 140), S(8), S(10))
    -- queue
    local qx = x - sens * w * 0.5
    Triangle(qx, y, qx - sens * t * 0.34, y - t * 0.26, qx - sens * t * 0.34, y + t * 0.26, CA(POISSON_DOS, 255))
    Capsule(x, y, w, h, CA(POISSON, 255))
    Capsule(x, y - h * 0.18, w * 0.78, h * 0.34, CA(POISSON_DOS, 200))
    Rond(x + sens * w * 0.30, y - h * 0.06, t * 0.055, CA(TRAIT, 255))
    if eclat > 0.02 then
        local s = t * 0.22 * eclat
        local ex, ey = x + sens * w * 0.12, y - h * 0.9
        Trait(ex - s, ey, ex + s, ey, max(1, S(2)), CA(BLANC, 255 * eclat))
        Trait(ex, ey - s, ex, ey + s, max(1, S(2)), CA(BLANC, 255 * eclat))
    end
end

-- ── Le jeu ──────────────────────────────────────────────────────────────────
local ACTIF

local function Alea(m)
    m.seed = (m.seed * 1103515245 + 12345) % 2147483648
    return m.seed / 2147483648
end
local function Entre(m, a, b) return a + (b - a) * Alea(m) end

local function Indice(m, texte, col, duree)
    m.indice, m.indiceCol = texte, col or TEXTE
    m.indiceFin = duree and (m.H + duree) or nil
end

local function IndiceDeFond(m)
    if m.indiceFin and m.H < m.indiceFin then return end
    local txt, col
    if m.evtFin and m.H < m.evtFin then
        return
    elseif m.dans then
        if m.confiance >= 70 then txt, col = m.txtRonron, VERT
        elseif m.confiance >= 35 then txt, col = "Il se détend, continuez", TEXTE
        else txt, col = "Il renifle la friandise…", TEXTE end
    elseif m.horsDepuis and m.H - m.horsDepuis > 1.2 then
        txt, col = "Il détourne la tête : rapprochez la friandise", TEXTE_2
    else
        txt, col = "Approchez doucement la friandise de son museau", TEXTE_2
    end
    if txt ~= m.indice then m.indice, m.indiceCol, m.indiceFin = txt, col, nil end
end

local function Terminer(m, gagne, texte)
    if m.phase == "gagne" or m.phase == "perdu" then return end
    m.phase = gagne and "gagne" or "perdu"
    m.phaseT = m.H
    Indice(m, texte, gagne and VERT or ROUGE)
    if gagne then
        Son(MIAOU, 96, 0.7)
        Son("garrysmod/ui_click.wav", 120, 0.5)
        for _ = 1, 14 do
            local ang = math.Rand(0, pi * 2)
            local v = math.Rand(S(160), S(320))
            Emettre(m.etoiles, m.cx, m.cy, cos(ang) * v, sin(ang) * v, math.Rand(0.7, 1.2), math.Rand(S(6), S(12)), 1, 0)
        end
    else
        Son(FEULE, 104, 0.6)
    end
end

local function Sursaut(m)
    if m.H < (m.sursautCD or 0) then return end
    m.sursautCD = m.H + 0.9
    m.sursautFin = m.H + 0.7
    m.effrois = m.effrois + 1
    m.confiance = max(0, m.confiance - PERTE_BRUSQUE)
    m.secousse = 1
    m.hitstopFin = RealTime() + 0.09
    Son(FEULE, math.random(98, 108), 0.55)
    Indice(m, "Trop brusque !", ROUGE, 1.1)
end

local function DebutBruit(m)
    local b = BRUITS[1 + floor(Alea(m) * #BRUITS) % #BRUITS]
    m.evtFin = m.H + FENETRE_EVT
    m.evtCote = Alea(m) < 0.5 and -1 or 1
    m.evtBouge = 0
    m.evtBruit = b
    Son(b.son, 100, 0.75, b.duree)
    Indice(m, "Ne bougez plus !", OR, FENETRE_EVT)
    -- ce qui traverse l'ecran, du cote du bruit
    local sw, sh = m:GetWide(), m:GetTall()
    local x0 = m.evtCote < 0 and -S(40) or sw + S(40)
    for _ = 1, 10 do
        Emettre(m.debris, x0, sh * math.Rand(0.15, 0.7), -m.evtCote * math.Rand(S(260), S(520)), math.Rand(-S(60), S(90)),
            math.Rand(1.6, 2.6), math.Rand(S(10), S(18)), b.particule == "plume" and 1 or 2, math.Rand(-180, 180))
    end
end

local function FinBruit(m)
    m.evtFin = nil
    if m.evtBouge <= V_IMMOBILE * K * 1.6 then
        m.confiance = min(100, m.confiance + GAIN_RASSURE)
        Indice(m, "Il se rassure", VERT, 1.2)
        Son(MIAOU, 122, 0.35)
    else
        m.confiance = max(0, m.confiance - PERTE_EFFRAIE)
        m.effrois = m.effrois + 1
        m.sursautFin = m.H + 0.6
        m.secousse = 0.7
        Son(FEULE, 110, 0.45)
        Indice(m, "Vous l'avez effrayé", ROUGE, 1.2)
    end
    m.evtProchain = m.H + Entre(m, m.temp.evt[1], m.temp.evt[2])
end

--- Un pas de jeu (horloge locale).
local function Jouer(m, dt)
    local now = m.H
    local tmp = m.temp

    -- la trajectoire du museau : lente, organique, differente a chaque chat
    local ax, ay = AMPL_X * K * tmp.ampl, AMPL_Y * K * tmp.ampl
    local tx = ax * sin(now * 0.55 + m.ph1) + ax * 0.45 * sin(now * 1.27 + m.ph2)
    local ty = ay * sin(now * 0.71 + m.ph3) + ay * 0.35 * sin(now * 1.9 + m.ph1)
    if now >= m.detourProchain and not m.detourFin then
        m.detourFin = now + Entre(m, 1.2, 2)
        m.detourX = (Alea(m) < 0.5 and -1 or 1) * DETOUR * K
    end
    if m.detourFin then
        tx = tx + m.detourX
        if now >= m.detourFin then
            m.detourFin = nil
            m.detourProchain = now + Entre(m, tmp.detour[1], tmp.detour[2])
        end
    end
    if m.evtFin then tx = tx + m.evtCote * DETOUR * K * 0.8 end
    m.nezX = Approche(m.nezX, tx, dt, m.evtFin and 9 or 3.2)
    m.nezY = Approche(m.nezY, ty, dt, 3.2)

    -- la friandise
    local d = sqrt((m.mx - m.nvx) ^ 2 + (m.my - m.nvy) ^ 2)
    local rz = ZONE * K * tmp.zone * m.niv.zone
    m.rz = rz
    m.dans = d <= rz
    if m.dans then
        m.horsDepuis = nil
    elseif not m.horsDepuis then
        m.horsDepuis = now
    end

    -- geste brusque
    local vBrusque = V_BRUSQUE * K * tmp.brusque
    if m.vit > vBrusque then
        m.brusqueDepuis = m.brusqueDepuis or now
        if now - m.brusqueDepuis >= 0.05 then Sursaut(m) end
    else
        m.brusqueDepuis = nil
    end

    -- les bruits de la foret
    if m.evtFin then
        if m.vit > m.evtBouge then m.evtBouge = m.vit end
        if now >= m.evtFin then FinBruit(m) end
    elseif now >= m.evtProchain then
        DebutBruit(m)
    end

    -- la confiance
    local sursaute = now < (m.sursautFin or 0)
    if m.dans and not sursaute then
        local calme = clamp(1 - m.vit / (V_CALME * K), 0.25, 1)
        m.confiance = min(100, m.confiance + m.gain * calme * dt)
        m.souffleA = (m.souffleA or 0) - dt
        if m.souffleA <= 0 then
            m.souffleA = 0.28
            for s = -1, 1, 2 do
                Emettre(m.souffles, m.nvx + s * S(10), m.nvy + S(4), s * math.Rand(S(40), S(80)), math.Rand(-S(10), S(20)), 0.6, S(5), 1, 0)
            end
        end
    elseif m.horsDepuis and now - m.horsDepuis > 0.8 then
        m.confiance = max(0, m.confiance - PERTE_HORS * dt)
    end
    -- plafond dans le temps : bonus compris, personne ne finit avant le
    -- minimum que le serveur exige (plus une seconde)
    local plafond = m.depart + m.vPlafond * (now - m.debutJeu)
    if m.confiance > plafond then m.confiance = plafond end
    if m.confiance > m.pic then m.pic = m.confiance end

    -- paliers : un petit miaulement
    for _, palier in ipairs(PALIERS) do
        if m.confiance >= palier and (m.paliers[palier] ~= true) then
            m.paliers[palier] = true
            m.pulse = 1
            Son(MIAOU, palier == 35 and 110 or 100, 0.45)
        end
    end

    -- ronron (ondes sur les joues)
    if m.confiance >= 70 and m.dans then
        m.ondeA = (m.ondeA or 0) - dt
        if m.ondeA <= 0 then
            m.ondeA = 0.55
            Emettre(m.ondes, 0, 0, 0, 0, 0.9, 1, 1, 0)
        end
    end

    -- fin
    if m.confiance >= 100 then
        Terminer(m, true, m.nom .. " se laisse prendre dans vos bras")
    elseif now - m.debutJeu >= m.duree then
        Terminer(m, false, m.nom .. " se lasse et s'éloigne")
    elseif m.confiance <= 0 and m.pic >= 20 and m.effrois >= 3 then
        Terminer(m, false, m.nom .. " s'enfuit !")
    end
end

--- Les expressions suivent l'etat, lissees.
local function Exprimer(m, dt)
    local e = m.expr
    local now = m.H
    local sursaute = now < (m.sursautFin or 0)
    local oreilles, pupille, paupiere, feule, content = 0.6, 0.18, 0, 0, 0
    if m.phase == "gagne" then
        oreilles, pupille, content = 0.7, 0.2, 1
    elseif m.phase == "perdu" then
        oreilles, pupille, feule = 0, 1, 0.8
    elseif sursaute then
        oreilles, pupille, feule = 0, 1, 1
    elseif m.evtFin then
        oreilles, pupille = 0.25, 0.9
    elseif m.dans then
        oreilles, pupille = 1, 0.55
        if m.confiance >= 60 then oreilles, pupille, paupiere = 0.7, 0.22, 0.42 end
    elseif m.confiance < 35 then
        oreilles, pupille = 0.38, 0.3
    end
    -- clignements
    if now >= m.clignA then
        m.clignFin = now + 0.12
        m.clignA = now + math.Rand(2.4, 5)
    end
    if now < (m.clignFin or 0) and not sursaute then paupiere = 1 end

    e.oreilles = Approche(e.oreilles, oreilles, dt, sursaute and 22 or 8)
    e.pupille = Approche(e.pupille, pupille, dt, sursaute and 20 or 6)
    e.paupiere = Approche(e.paupiere, paupiere, dt, paupiere == 1 and 40 or 10)
    e.feule = Approche(e.feule, feule, dt, feule > 0 and 24 or 6)
    e.content = content
    e.frisson = Approche(e.frisson, m.dans and 1 or 0, dt, 6)
    e.t = now

    -- les yeux suivent la friandise (ou le bruit)
    local gx, gy
    if m.evtFin then
        gx, gy = m.evtCote, -0.2
    else
        local dx, dy = m.mx - m.cx, m.my - m.cy
        local l = max(1, sqrt(dx * dx + dy * dy))
        local f = min(1, l / (S(260)))
        gx, gy = dx / l * f, dy / l * f
    end
    e.regardX = Approche(e.regardX, gx, dt, 10)
    e.regardY = Approche(e.regardY, gy, dt, 10)
end

local function Penser(m)
    -- ECHAP : filet si le moteur ouvre son menu malgre la pile d'ARK_UI
    if gui.IsGameUIVisible() then
        gui.HideGameUI()
        if m.UIArmee then m:Abandonner() end
        return
    end
    m.UIArmee = true

    local reel = RealTime()
    local dtr = clamp(reel - (m.dernier or reel), 0, 0.1)
    m.dernier = reel
    m.ech = reel < (m.hitstopFin or 0) and 0.06 or 1
    local dt = dtr * m.ech
    m.H = m.H + dt

    -- souris : position et vitesse lissee (px/s)
    local mx, my = gui.MousePos()
    local v = sqrt((mx - m.mx) ^ 2 + (my - m.my) ^ 2) / max(dtr, 1e-3)
    m.mx, m.my = mx, my
    m.vit = Approche(m.vit, v, dtr, 14)

    -- geometrie du visage
    local w, h = m:GetWide(), m:GetTall()
    m.mcx, m.mcy = w * 0.5, h * 0.5 - S(10)
    local ech = 0.86 + 0.14 * (m.confiance / 100)
    if m.H < (m.sursautFin or 0) then ech = ech - 0.07 end
    m.echTete = Approche(m.echTete, ech, dt, 9)
    m.cx, m.cy = m.mcx + m.nezX * 0.8, m.mcy + m.nezY * 0.8
    local hr = HR * K * m.echTete
    m.hr = hr
    m.nvx, m.nvy = m.cx, m.cy + hr * 0.30

    if m.phase == "entree" then
        if m.H - m.phaseT >= 0.6 then
            m.phase = "jeu"
            m.debutJeu = m.H
            m.evtProchain = m.H + Entre(m, m.temp.evt[1], m.temp.evt[2]) * 0.8
            m.detourProchain = m.H + Entre(m, m.temp.detour[1], m.temp.detour[2])
            Son(MIAOU, 115, 0.5)
        end
    elseif m.phase == "jeu" then
        Jouer(m, dt)
        IndiceDeFond(m)
    elseif m.H - m.phaseT >= (m.phase == "gagne" and 1.5 or 1.3) then
        m:Fin(m.phase == "gagne")
        return
    end

    Exprimer(m, dt)
    m.secousse = max(0, (m.secousse or 0) - dtr * 3)
    m.pulse = max(0, (m.pulse or 0) - dtr * 2.5)
    m.eclat = Approche(m.eclat or 0, m.dans and 1 or 0, dtr, 8)
    m.affConf = Approche(m.affConf, m.confiance, dtr, 7)
    Avancer(m.souffles, dt, 0)
    Avancer(m.debris, dt, S(40))
    Avancer(m.etoiles, dt, S(260))
    Avancer(m.ondes, dt, 0)

    -- textes qui changent : pris dans des caches remplis une fois, jamais
    -- fabriques dans le Paint
    local pct = floor(m.affConf + 0.5)
    if pct ~= m._pct then
        m._pct = pct
        m.pctTxt = TXT_PCT[pct] or ("CONFIANCE  " .. pct .. " %")
        TXT_PCT[pct] = m.pctTxt
    end
    local reste = m.phase == "jeu" and max(0, m.duree - (m.H - m.debutJeu)) or m.duree
    local sec = math.ceil(reste)
    if sec ~= m._sec then
        m._sec = sec
        m.resteTxt = TXT_SEC[sec] or string.format("%d:%02d", floor(sec / 60), sec % 60)
        TXT_SEC[sec] = m.resteTxt
    end
end

local function Peindre(m, w, h)
    local k = OutCubic((m.H - m.ne) / 0.35)
    local fin = (m.phase == "gagne" or m.phase == "perdu") and OutCubic((m.H - m.phaseT - 0.9) / 0.4) or 0
    local a = k * (1 - fin)

    surface.SetDrawColor(CA(VOILE, 190 * a))
    surface.DrawRect(0, 0, w, h)

    local sx = (m.secousse or 0) * sin(m.H * 90) * S(7)
    local sy = (m.secousse or 0) * cos(m.H * 77) * S(4)
    local mcx, mcy = m.mcx + sx, m.mcy + sy
    local pop = OutBack((m.H - m.ne) / 0.45)
    local rm = RM * K * pop * (1 + 0.035 * (m.pulse or 0))
    local chaud = m.affConf / 100

    -- halo chaud derriere le medaillon, qui grandit avec la confiance
    Rond(mcx, mcy, rm * (1.18 + 0.1 * chaud), CM(FOND_FROID, OR, chaud, 26 * a))
    RNDX.DrawShadows(rm, mcx - rm, mcy - rm, rm * 2, rm * 2, CA(NOIR, 200 * a), S(30), S(40))
    Rond(mcx, mcy, rm, CM(FOND_FROID, FOND_CHAUD, chaud, 255 * a))
    Rond(mcx, mcy, rm * 0.82, CM(FOND_FROID, FOND_CHAUD, chaud * 0.6 + 0.1, 120 * a))

    -- anneau de confiance
    local ep = S(10)
    Arc(mcx, mcy, rm + S(16), ep, 0, pi * 2, CA(NOIR, 120 * a))
    local conf = m.affConf / 100
    if conf > 0.002 then
        Arc(mcx, mcy, rm + S(16), ep, -pi * 0.5, -pi * 0.5 + pi * 2 * conf, CM(OR, VERT, (conf - 0.7) / 0.3, 255 * a))
    end

    -- la zone ou le chat veut la friandise
    if m.phase == "jeu" and m.rz then
        local zc = m.dans and OR or TEXTE_2
        if m.H < (m.sursautFin or 0) then zc = ROUGE end
        RNDX.DrawCircleOutlined(m.nvx + sx, m.nvy + sy, m.rz * 2, CA(zc, (m.dans and 170 or 90) * a), max(1, S(2)))
    end

    -- le chat
    local pel = m.pelage
    local e = m.expr
    local sortie = m.phase == "perdu" and OutCubic((m.H - m.phaseT) / 1.1) or 0
    e.a = 255 * min(1, k * 1.4) * (1 - sortie)
    DessinerChat(m.cx + sx + sortie * S(260) * (m.fuiteCote or 1), m.cy + sy, m.hr, e, pel)

    -- ondes du ronron, souffles, debris, etoiles
    for i = 1, #m.ondes do
        local p = m.ondes[i]
        if p.vie > 0 then
            local t = 1 - p.vie / p.duree
            for s = -1, 1, 2 do
                RNDX.DrawCircleOutlined(m.cx + s * m.hr * 0.9 + sx, m.cy + m.hr * 0.45 + sy, m.hr * (0.25 + t * 0.5) * 2,
                    CA(OR, 150 * (1 - t) * a), max(1, S(2)))
            end
        end
    end
    for i = 1, #m.souffles do
        local p = m.souffles[i]
        if p.vie > 0 then Rond(p.x + sx, p.y + sy, p.taille * (1.5 - p.vie / p.duree), CA(SOUFFLE, 150 * (p.vie / p.duree) * a)) end
    end
    for i = 1, #m.debris do
        local p = m.debris[i]
        if p.vie > 0 then
            local al = 230 * min(1, p.vie / 0.4) * a
            draw.NoTexture()
            surface.SetDrawColor(CA(p.genre == 1 and PLUME or FEUILLE, al))
            surface.DrawTexturedRectRotated(p.x, p.y, p.taille * 1.6, p.taille * 0.55, p.rot)
        end
    end
    for i = 1, #m.etoiles do
        local p = m.etoiles[i]
        if p.vie > 0 then
            local t = p.vie / p.duree
            Trait(p.x - p.taille, p.y, p.x + p.taille, p.y, max(1, S(2)), CA(OR, 255 * t))
            Trait(p.x, p.y - p.taille, p.x, p.y + p.taille, max(1, S(2)), CA(OR, 255 * t))
        end
    end

    -- le « ! » du bruit
    if m.evtFin then
        local t = 1 - (m.evtFin - m.H) / FENETRE_EVT
        local ex, ey = m.cx + m.evtCote * m.hr * 0.9, m.cy - m.hr * 1.25
        SimpleText("!", F_TITRE, ex, ey - OutBack(t * 3) * S(6), CA(OR, 255 * a), TA_C, TA_C)
    end

    -- textes
    local ty = mcy - RM * K - S(70)
    SimpleText("APPRIVOISER", F_TITRE, w * 0.5, ty - S(42) + (1 - k) * S(20), CA(TEXTE, 255 * a), TA_C, TA_B)
    SimpleText(m.titre, F_H2, w * 0.5, ty - S(34), CA(OR, 255 * a), TA_C, TA_T)
    SimpleText(m.sousTitre, F_SMALL, w * 0.5, ty - S(6), CA(TEXTE_2, 255 * a), TA_C, TA_T)

    local by = mcy + RM * K + S(40)
    SimpleText(m.indice or "", F_H2, w * 0.5, by, CA(m.indiceCol or TEXTE, 255 * a), TA_C, TA_T)
    SimpleText(m.pctTxt or "", F_NUM, w * 0.5 - S(12), by + S(40), CA(OR, 255 * a), TA_R, TA_T)
    SimpleText(m.resteTxt or "", F_NUM, w * 0.5 + S(12), by + S(40), CA(TEXTE_2, 255 * a), TA_L, TA_T)
    SimpleText("Échap : laisser le chat tranquille", F_TINY, w * 0.5, h - S(40), CA(TEXTE_2, 180 * a), TA_C, TA_C)
end

local function PeindreFriandise(m, w, h)
    if m.phase == "gagne" or m.phase == "perdu" then return end
    local sens = m.mx < m.nvx and 1 or -1
    DessinerPoisson(m.mx, m.my + sin(m.H * 4) * S(2), S(46), sens, m.eclat or 0)
end

local function Ouvrir(params, finir)
    if IsValid(ACTIF) then ACTIF:Remove() end
    K = ScrH() / 1080
    local UI = ARK_UI

    local m = vgui.Create("EditablePanel")
    m:SetSize(ScrW(), ScrH())
    m:SetPos(0, 0)
    m:MakePopup()
    m:SetKeyboardInputEnabled(false)
    m:SetCursor("blank")
    ACTIF = m

    local temp = TEMPERAMENTS[params.mode or 0] or TEMPERAMENTS[0]
    local niv = NIVEAUX[params.niveau or 2] or NIVEAUX[2]
    m.temp, m.niv = temp, niv
    m.pelage = PELAGES[params.variante or 0] or PELAGES[0]
    m.titre = params.titre ~= "" and params.titre or "UN CHAT"
    m.sousTitre = params.sous_titre or ""
    m.nom = string.match(m.titre, "^([^·]+)") or "Le chat"
    m.nom = string.Trim(m.nom)
    m.nom = string.upper(string.sub(m.nom, 1, 1)) .. string.lower(string.sub(m.nom, 2))
    m.txtRonron = m.nom .. " ronronne…"
    m.duree = clamp(tonumber(params.max) or 40, 10, 250)
    PreparerSecondes(math.ceil(m.duree))
    m.seed = (tonumber(params.graine) or 1) + 1
    m.ph1, m.ph2, m.ph3 = Entre(m, 0, pi * 2), Entre(m, 0, pi * 2), Entre(m, 0, pi * 2)
    m.confiance = clamp(tonumber(params.depart) or 8, 0, 90)
    m.affConf, m.pic = m.confiance, m.confiance
    -- vitesse de confiance bornee : meme parfait, on met plus que le minimum
    -- que le serveur exige (params.min), avec une seconde de marge
    local gain = GAIN * temp.gain * niv.gain
    local minimum = (tonumber(params.min) or 6.5) + 1
    m.depart = m.confiance
    m.vPlafond = (100 - m.confiance) / minimum
    m.gain = min(gain, m.vPlafond)

    m.H, m.ne, m.phase, m.phaseT = 0, 0, "entree", 0
    m.debutJeu, m.evtProchain, m.detourProchain = 0, 1e9, 1e9
    m.effrois, m.paliers = 0, {}
    local mx, my = gui.MousePos()
    m.mx, m.my, m.vit = mx, my, 0
    m.nezX, m.nezY, m.echTete = 0, 0, 0.86
    m.mcx, m.mcy, m.cx, m.cy, m.nvx, m.nvy, m.hr = ScrW() * 0.5, ScrH() * 0.5, ScrW() * 0.5, ScrH() * 0.5, ScrW() * 0.5, ScrH() * 0.5, HR * K
    m.clignA = 1.5
    m.fuiteCote = math.random() < 0.5 and -1 or 1
    m.expr = { oreilles = 0.5, pupille = 0.3, paupiere = 0, feule = 0, content = 0, frisson = 0, regardX = 0, regardY = 0, t = 0, a = 0 }
    m.souffles, m.debris, m.etoiles, m.ondes = Reserve(12), Reserve(14), Reserve(16), Reserve(4)
    Indice(m, "Approchez doucement la friandise de son museau", TEXTE_2)
    m.pctTxt, m.resteTxt = "", ""

    local fini = false
    function m:Fin(gagne)
        if fini then return end
        fini = true
        local score = 0
        if gagne then
            score = clamp(floor(100 - self.effrois * 12 - (self.H - self.debutJeu) / self.duree * 30), 10, 100)
        end
        finir(gagne, score)
        self:Remove()
    end
    function m:Abandonner()
        if fini then return end
        fini = true
        finir(false, 0)
        self:Remove()
    end
    m.OnRemove = function(self)
        if ACTIF == self then ACTIF = nil end
        if not fini then
            fini = true
            finir(false, 0)
        end
    end
    if UI and UI.PrendreEchap then UI.PrendreEchap(m, function(p) p:Abandonner() end) end

    m.Think = Penser
    m.Paint = Peindre
    m.PaintOver = PeindreFriandise
    Son(MIAOU, 118, 0.4)
end

J.Enregistrer = J.Enregistrer or function(nom, def) J.Types = J.Types or {} J.Types[nom] = def end
J.Enregistrer("apprivoiser", { Ouvrir = Ouvrir })

