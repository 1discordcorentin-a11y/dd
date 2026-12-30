-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_extraction.lua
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
--  ARK_MEDICAL — L'EXTRACTION D'ECLATS (minijeu « extraction_eclats »)
--
--  Le membre blesse en gros plan (le bras ou la jambe, selon la blessure),
--  dans la peau du patient, crible de plaies d'entree. L'eclat n'est pas sous
--  le trou : il a chemine. Deux temps :
--
--    1 extraction  clic droit maintenu : la scopie montre les eclats sous la
--                  peau, l'os, le nerf et l'artere (le tube chauffe : le temps
--                  de scopie est compte). Clic sur l'eclat, la pince tenue
--                  dessus jusqu'a ce qu'elle morde, puis on tire DANS L'AXE de
--                  son trajet ; trop de cote, ca dechire ; trop vite, ca
--                  accroche. Le nerf et l'artere ne pardonnent pas. L'eclat
--                  sorti part seul au haricot
--    2 hemostase   les plaies saignent : un pansement compressif, tenu
--
--  Un patient conscient sursaute. Les chiffres vivent dans ARK_MED_EXTRAC
--  (sh_medical_extraction), les primitives dans ARK_MED_DESSIN.
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local D = ARK_MED_DESSIN
local RNDX = include("rndx.lua")
local IsValid = IsValid
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_B = TEXT_ALIGN_BOTTOM or 4
local TA_M = TEXT_ALIGN_CENTER
local TAU = pi * 2
local F_TITRE, F_SUB, F_SMALL = "ARK_MG_Title", "ARK_MG_Sub", "ARK_MG_Small"

local COL = D.COL
local CA, CM, OutCubic = D.CA, D.CM, D.OutCubic
local Rond, Cercle, Boite, Trait, Quad, Tri, Arc, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Tri, D.Arc, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur
local BR = D.Bras
local M = D.Membre

local C2 = {
    film = Color(8, 12, 16),     mou = Color(74, 84, 92),     os = Color(226, 233, 238),
    metal = Color(255, 255, 255), nerf = Color(236, 206, 90),  artere = Color(220, 60, 70),
    acier = Color(190, 198, 206), acier2 = Color(110, 118, 126), compresse = Color(246, 246, 240),
    croute = Color(70, 16, 20),  bleu = Color(96, 70, 120),   sang = Color(150, 14, 22),
}

local E = {
    extraction = { scene = "extraction", court = "EXTRACTION", titre = "EXTRACTION DES ÉCLATS",
        hint = "Clic droit maintenu : scopie. Clic sur l'éclat, tenez jusqu'à ce que la pince morde, puis tirez dans l'axe." },
    hemostase = { scene = "hemostase", court = "HÉMOSTASE", titre = "HÉMOSTASE",
        hint = "Pansement compressif : clic maintenu sur le membre, jusqu'à ce que ça ne saigne plus." },
}
local ETAPES = { E.extraction, E.hemostase }
local NUMS = { "1", "2" }

-- les os (v du centre, epaisseur en px a l'echelle), le nerf, l'artere
local OS = {
    bras  = { -0.24, 22, 0.22, 18 },
    jambe = { -0.14, 34, 0.44, 14 },
}
local NSEG = 36

-- cl_medical_minigames (le cadre, et sa fonction Register) se charge APRES
-- ce fichier : on s'inscrit directement dans sa table, comme la chirurgie de
-- l'oeil. Le cadre garde ce qui y est deja (Games = Games or {}).
local function Inscrire(id, def)
    def.id = id
    ARK_MED_MG.Games[id] = def
end

local T
local PH = {}

local function Info(p, G, msg) G.info, G.infoT = msg, p.Clock end

local function Avancer(p, G, n)
    G.temps = n
    G.scene = ETAPES[n].scene
    G.trans = T.transition
    G.transDebut = p.Clock
    p.Titre, p.Hint = ETAPES[n].titre, ETAPES[n].hint
    Son("buttons/lightswitch2.wav", 110 + n * 6, 0.35)
end

local Demi, Point = M.Demi, M.Point
local function VNerf(u) return -0.58 + 0.07 * sin(u * 9) end
local function VArtere(u) return 0.66 + 0.05 * sin(u * 7 + 1) end

--- (u, v) du membre sous un point d'ecran (nil hors du membre).
local function Repere(G, x, y)
    local u, v = M.Repere(G, x, y)
    if u < 0 or u > 1 or v < -1 or v > 1 then return nil end
    return u, v
end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    local X = ARK_MED_EXTRAC
    T = X and X.Tempo
    if not (T and D and BR and M) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local zone = isstring(cfg.zone) and cfg.zone or ""
    local membre = zone:find("jambe", 1, true) and "jambe" or "bras"
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        os = OS[membre],
        nom = isstring(cfg.inj) and cfg.inj or "ÉCLATS MÉTALLIQUES",
        dort = cfg.dort == true, pale = (tonumber(cfg.bl) or 100) < 60,
        scopie = T.scopie, eclats = {}, sortis = 0, lances = 0, pince = nil, comp = nil,
        sursaut = -9, vitesse = 0, lastX = nil, lastY = nil, coupT = -9,
    }
    p.G = G
    for k = 1, 90 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    local function X0(v) return G.cx + v * U end
    local function Y0(v) return G.oy + v * U end
    G.zone = { x = X0(-930), y = Y0(150), w = 1310 * U, h = 720 * U }
    G.panneau = { x = X0(410), y = Y0(150), w = 480 * U, h = 720 * U }
    G.plateau = { x = X0(-930), y = Y0(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone
    -- le membre et sa peau, eclaires comme le bras des autres gestes
    M.Nouveau(G, membre, Z.x + 70 * U, Z.w - 140 * U, Z.y + 290 * U, (membre == "jambe" and 175 or 150) * U)
    G.haricot = { x = Z.x + Z.w - 300 * U, y = Z.y + Z.h - 170 * U, w = 260 * U, h = 130 * U }

    -- les eclats : la ou ils sont, la plaie par ou ils sont entres, leur trajet
    local n = ARK_MED_EXTRAC.Nombre(cfg)
    for i = 1, n do
        local s
        for _ = 1, 40 do
            local u = math.Rand(0.1, 0.9)
            local v = math.Rand(-0.82, 0.86)
            local ok = abs(v - G.os[1]) * Demi(G, u) > G.os[2] * U + 10 * U
                and abs(v - G.os[3]) * Demi(G, u) > G.os[4] * U + 10 * U
                and abs(v - VNerf(u)) * Demi(G, u) > 18 * U and abs(v - VArtere(u)) * Demi(G, u) > 18 * U
            for _, o in ipairs(G.eclats) do
                if abs(o.u - u) * G.L.len < 120 * U then ok = false end
            end
            if ok then s = { u = u, v = v } break end
        end
        if not s then s = { u = 0.1 + 0.8 * (i - 0.5) / n, v = 0.1 } end
        s.x, s.y = Point(G, s.u, s.v)
        -- la plaie d'entree : a cote, l'eclat a chemine
        local a = math.Rand(0, TAU)
        local d = math.Rand(26, 48) * U
        s.hx, s.hy = s.x + cos(a) * d, s.y + sin(a) * d * 0.5
        local hu, hv = Repere(G, s.hx, s.hy)
        if not hu then s.hx, s.hy = s.x + 30 * U, s.y end
        s.ax, s.ay = (s.hx - s.x), (s.hy - s.y)
        local al = sqrt(s.ax * s.ax + s.ay * s.ay)
        s.ax, s.ay = s.ax / al, s.ay / al
        s.mm = math.random(8, 22)
        s.mmTxt = s.mm .. " mm"
        s.taille = math.Rand(9, 15) * U
        s.rot = math.Rand(0, TAU)
        s.forme = { math.Rand(0.7, 1.1), math.Rand(0.35, 0.6), math.Rand(0.8, 1.2), math.Rand(0.3, 0.55) }
        s.dehors, s.plateau, s.saigne, s.comprime = false, false, false, false
        s.tir = 0
        G.eclats[i] = s
    end
    G.dernierSaigne = 0
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Eclat(G, i) local s = G.eclats[i] return s.x, s.y end
function PH.Plaie(G, i) local s = G.eclats[i] return s.hx, s.hy end
function PH.Axe(G, i) local s = G.eclats[i] return s.ax, s.ay, s.mm * T.traction * G.U end
function PH.Haricot(G) local H = G.haricot return H.x + H.w * 0.5, H.y + H.h * 0.5 end
function PH.Nerf(G, u) return Point(G, u, VNerf(u)) end
function PH.Artere(G, u) return Point(G, u, VArtere(u)) end
function PH.Dans(px, py, b) return px >= b.x and px <= b.x + b.w and py >= b.y and py <= b.y + b.h end

-- ── Le geste ────────────────────────────────────────────────────────────────
local function Sursaut(p, G)
    if G.dort then return end
    G.sursaut = G.clock
    p.Shake = max(p.Shake or 0, 9 * G.U)
    Info(p, G, "Le patient sursaute : il n'est pas endormi.")
end

local function Saigner(G, x, y, n, force)
    D.Gerbe(G, x, y, n, D.P_SANG, force * G.U, 4 * G.U)
end

local function Lacher(p, G)
    local P = G.pince
    if not P then return end
    local s = P.s
    G.pince = nil
    if P.etat == "traction" then
        s.tir = 0
        Info(p, G, "La pince a lâché : l'éclat est resté dedans.")
    end
end

local function Extraction(p, G, dt, mx, my)
    -- la scopie : on la tient, le tube chauffe
    local avant = G.scopie
    G.scope = G.droite and G.scopie > 0
    if G.scope then
        G.scopie = max(0, G.scopie - dt)
        if avant > 0 and G.scopie <= 0 then Info(p, G, "Le tube surchauffe : plus de scopie pour cet examen.") end
    end
    local P = G.pince
    if not P then return end
    local s = P.s
    if P.etat == "prise" then
        if Dist(mx, my, s.x, s.y) > 30 * G.U then
            G.pince = nil
            Info(p, G, "La pince glisse : l'éclat n'est pas pris.")
            return
        end
        P.t = P.t + dt
        if P.t >= T.prise then
            P.etat, P.gx, P.gy = "traction", mx, my
            Son("physics/metal/metal_box_impact_soft1.wav", 160, 0.35)
            Info(p, G, "La pince a mordu : tirez dans l'axe du trajet.")
        end
    elseif P.etat == "traction" then
        s.saigne = true
        local dx, dy = mx - P.gx, my - P.gy
        local long = dx * s.ax + dy * s.ay
        local cote = abs(dx * s.ay - dy * s.ax)
        s.tir = clamp(long / (s.mm * T.traction * G.U), 0, 1)
        if G.clock - G.coupT > 0.8 then
            if cote > T.cote_max * G.U then
                G.coupT = G.clock
                p:Warn("Vous déchirez : tirez dans l'axe de l'éclat.", 0.5, 5)
                Saigner(G, s.x, s.y, 10, 260)
                Sursaut(p, G)
            elseif max(G.vitesse, G.vInst or 0) > T.vmax * G.U then
                G.coupT = G.clock
                p:Warn("Trop brusque : l'éclat accroche.", 0.5, 4)
                Saigner(G, s.x, s.y, 6, 200)
                Sursaut(p, G)
            end
        end
        if s.tir >= 1 then
            -- dehors : la pince le porte d'elle-meme au haricot
            s.dehors = true
            G.pince = nil
            G.lances = G.lances + 1
            s.slot, s.volT, s.vx0, s.vy0 = G.lances, G.clock, mx, my
            Son("physics/flesh/flesh_squishy_impact_hard1.wav", 140, 0.35)
            Saigner(G, s.hx, s.hy, 8, 180)
        end
    end
end

local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()
    G.mx, G.my = mx, my
    if not G.peauLue then
        G.peauLue = true
        local c = IsValid(p.Patient) and BR.PeauDe(p.Patient)
        if c then BR.Teintes(G, c) end
        if G.pale then
            local c2 = CM(G.peau, COL.blanc, 0.3, 255)
            BR.Teintes(G, Color(c2.r * 0.92, c2.g * 0.92, c2.b * 0.92))
        end
    end
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.extraction_eclats.Release(p, MOUSE_LEFT) end
        if G.droite and not input.IsMouseDown(MOUSE_RIGHT) then G.droite = false end
    end
    -- la vitesse de la main
    -- (lissee pour la jauge, instantanee pour juger : un arrachage d'un coup
    -- sec tient en deux images, la moyenne n'aurait pas le temps de monter)
    G.vInst = 0
    if G.lastX then
        local v = Dist(mx, my, G.lastX, G.lastY) / max(dt, 0.001)
        G.vInst = v
        G.vitesse = G.vitesse + (v - G.vitesse) * min(1, dt * 10)
    end
    G.lastX, G.lastY = mx, my
    -- le sang : particules, et les plaies qui saignent
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            q.vy = q.vy + 900 * G.U * dt
            q.vx = q.vx * (1 - min(1, dt * 2))
        end
    end
    if G.clock - G.dernierSaigne > (G.pale and 0.5 or 0.25) then
        G.dernierSaigne = G.clock
        for _, s in ipairs(G.eclats) do
            if s.saigne and not s.comprime then D.Emettre(G, s.hx, s.hy, math.Rand(-20, 20) * G.U, 30 * G.U, 0.9, 3 * G.U, D.P_SANG) end
        end
    end

    -- les eclats sortis volent jusqu'au haricot
    for _, s in ipairs(G.eclats) do
        if s.volT and not s.plateau and G.clock - s.volT >= T.vol then
            s.plateau = true
            G.sortis = G.sortis + 1
            Son("physics/metal/metal_solid_impact_soft1.wav", 150, 0.5)
            Info(p, G, G.sortis >= #G.eclats and "Tous les éclats sont sortis." or "Au haricot.")
        end
    end

    if G.trans > 0 then G.trans = G.trans - dt return end
    if G.scene == "extraction" then
        Extraction(p, G, dt, mx, my)
        if G.sortis >= #G.eclats and not G.pince then
            Avancer(p, G, 2)
        end
    elseif G.scene == "hemostase" then
        local C = G.comp
        if C then
            if not Repere(G, mx, my) then
                G.comp = nil
                Info(p, G, "Le pansement a glissé du membre.")
            else
                C.t = C.t + dt
                if C.t >= T.compression then
                    for _, s in ipairs(G.eclats) do s.comprime = true end
                    G.comp = nil
                    Son("buttons/button14.wav", 120, 0.35)
                    Info(p, G, "Hémostase faite : pansements posés.")
                    G.finT = G.clock
                end
            end
        end
        if G.finT and G.clock - G.finT >= 0.6 then
            p:Win(clamp(1 - 0.8 * p.Errors / max(1, p.MaxErr), 0.4, 1))
        end
    end
end

local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = true return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 then return end
    if G.scene == "extraction" then
        if G.pince then return end
        for _, s in ipairs(G.eclats) do
            if not s.dehors and Dist(mx, my, s.x, s.y) <= 22 * G.U then
                G.pince = { s = s, etat = "prise", t = 0 }
                Son("buttons/lightswitch2.wav", 150, 0.25)
                return
            end
        end
        local u, v = Repere(G, mx, my)
        if not u then return end
        local d = Demi(G, u)
        if abs(v - VArtere(u)) * d < 10 * G.U then
            p:Warn("L'artère ! Elle saigne à flots.", 1, 10)
            Saigner(G, mx, my, 26, 520)
            Sursaut(p, G)
        elseif abs(v - VNerf(u)) * d < 10 * G.U then
            p:Warn("Le nerf : une décharge, la main du patient se crispe.", 1, 9)
            Sursaut(p, G)
        else
            p:Warn("Pince dans le vide : vous fouillez la plaie.", 0.5, 4)
            Saigner(G, mx, my, 5, 160)
            Sursaut(p, G)
        end
    elseif G.scene == "hemostase" then
        if not G.finT and Repere(G, mx, my) then G.comp = { t = 0 } end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = false return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = false
    if G.pince then Lacher(p, G) end
    if G.comp then
        G.comp = nil
        Info(p, G, "Tenez le pansement plus longtemps.")
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function DessinerMembre(p, G, sx, sy)
    local jolt = clamp(1 - (G.clock - G.sursaut) / 0.3, 0, 1)
    sy = sy - jolt * 10 * G.U
    M.Dessiner(G, sx, sy)
    return sy
end

local function DessinerPlaies(p, G, sx, sy)
    local U = G.U
    for _, s in ipairs(G.eclats) do
        local x, y = s.hx + sx, s.hy + sy
        Tache(x, y, 24 * U, C2.bleu, 40)
        if s.comprime then
            -- le pansement
            Boite(x - 26 * U, y - 20 * U, 52 * U, 40 * U, 6 * U, CA(COL.pansem, 250))
            Boite(x - 12 * U, y - 9 * U, 24 * U, 18 * U, 4 * U, CA(C2.compresse, 255))
            Rond(x, y, 5 * U, CA(C2.sang, 90))
        else
            Rond(x, y, 10 * U, CA(C2.croute, 230))
            Rond(x, y, 6 * U, CA(COL.noir, 220))
            if s.saigne then
                local l = min(70, 14 + (G.clock * 20) % 50) * U
                Trait(x, y + 4 * U, x + 2 * U, y + l, 5 * U, CA(C2.sang, 200))
                Rond(x, y, 8 * U, CA(COL.sang2, 160 + 60 * sin(G.clock * 6)))
            end
        end
    end
end

local function DessinerEclat(G, s, x, y, a, col)
    local U, f = G.U, s.forme
    local r = s.taille
    local c, si = cos(s.rot), sin(s.rot)
    local p1x, p1y = x + c * r * f[1], y + si * r * f[1]
    local p2x, p2y = x - si * r * f[2], y + c * r * f[2]
    local p3x, p3y = x - c * r * f[3], y - si * r * f[3]
    local p4x, p4y = x + si * r * f[4], y - c * r * f[4]
    Tri(p1x, p1y, p2x, p2y, p3x, p3y, CA(col, a))
    Tri(p1x, p1y, p3x, p3y, p4x, p4y, CA(col, a))
    Trait(p1x, p1y, p3x, p3y, max(1, 1 * U), CA(COL.blanc, a * 0.6))
end

local function DessinerScopie(p, G, mx, my, sx, sy)
    local U, L = G.U, G.L
    local r = 150 * U
    render.SetScissorRect(floor(mx - r), floor(my - r), floor(mx + r), floor(my + r), true)
    surface.SetDrawColor(CA(C2.film, 240))
    surface.DrawRect(mx - r, my - r, r * 2, r * 2)
    -- les parties molles, les os
    for i = 0, NSEG - 1 do
        local u0, u1 = i / NSEG, (i + 1) / NSEG
        local xa, xb = L.x0 + u0 * L.len + sx, L.x0 + u1 * L.len + sx
        local ta, tb = Demi(G, u0), Demi(G, u1)
        Quad(xa, L.yc - ta + sy, xb, L.yc - tb + sy, xb, L.yc + tb + sy, xa, L.yc + ta + sy, CA(C2.mou, 150))
        for b = 1, 3, 2 do
            local v, e = G.os[b], G.os[b + 1] * U
            local ya, yb = L.yc + v * ta + sy, L.yc + v * tb + sy
            Quad(xa, ya - e, xb, yb - e, xb, yb + e, xa, ya + e, CA(C2.os, 210))
            Quad(xa, ya - e * 0.4, xb, yb - e * 0.4, xb, yb + e * 0.4, xa, ya + e * 0.4, CA(C2.mou, 120))
        end
        -- le nerf et l'artere, au chakra
        local na, nb = L.yc + VNerf(u0) * ta + sy, L.yc + VNerf(u1) * tb + sy
        Trait(xa, na, xb, nb, 4 * U, CA(C2.nerf, 170))
        local aa, ab = L.yc + VArtere(u0) * ta + sy, L.yc + VArtere(u1) * tb + sy
        Trait(xa, aa, xb, ab, 6 * U, CA(C2.artere, 140 + 60 * sin(G.clock * 7.5)))
    end
    -- les eclats, plus blancs que l'os ; leur trajet jusqu'a la plaie
    for _, s in ipairs(G.eclats) do
        if not s.dehors then
            local x = s.x + s.ax * s.tir * s.mm * T.traction * U + sx
            local y = s.y + s.ay * s.tir * s.mm * T.traction * U + sy
            Trait(x, y, s.hx + sx, s.hy + sy, max(1, 2 * U), CA(C2.mou, 220))
            DessinerEclat(G, s, x, y, 255, C2.metal)
            Rond(x, y, 22 * U, CA(C2.metal, 18))
            SimpleText(s.mmTxt, F_SMALL, x + 18 * U, y - 18 * U, CA(COL.accent, 230))
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    RNDX.DrawOutlined(16 * U, mx - r, my - r, r * 2, r * 2, CA(COL.accent, 220), max(1, 3 * U))
    SimpleText("SCOPIE", F_SMALL, mx - r + 12 * U, my - r + 8 * U, CA(COL.accent, 230))
end

local function DessinerHaricot(p, G)
    local U, H = G.U, G.haricot
    Boite(H.x + 8 * U, H.y + 10 * U, H.w, H.h, H.h * 0.5, CA(COL.noir, 90))
    Boite(H.x, H.y, H.w, H.h, H.h * 0.5, CA(C2.acier, 255))
    Boite(H.x + 14 * U, H.y + 12 * U, H.w - 28 * U, H.h - 24 * U, (H.h - 24 * U) * 0.5, CA(C2.acier2, 255))
    Boite(H.x + 30 * U, H.y + 20 * U, H.w * 0.5, 10 * U, 5 * U, CA(COL.blanc, 70))
    for _, s in ipairs(G.eclats) do
        if s.plateau then
            DessinerEclat(G, s, H.x + 50 * U + (s.slot - 1) * 34 * U, H.y + H.h * 0.55, 255, C2.acier)
        elseif s.volT then
            -- en vol, en cloche, de la pince au haricot
            local f = OutCubic((G.clock - s.volT) / T.vol)
            local tx, ty = H.x + 50 * U + (s.slot - 1) * 34 * U, H.y + H.h * 0.55
            local x = s.vx0 + (tx - s.vx0) * f
            local y = s.vy0 + (ty - s.vy0) * f - sin(f * pi) * 120 * U
            DessinerEclat(G, s, x, y, 255, C2.acier)
        end
    end
    SimpleText("HARICOT", F_SMALL, H.x + H.w * 0.5, H.y + H.h + 6 * U, CA(COL.dim, 200), TA_C)
end

local function DessinerPince(p, G, mx, my, ferme)
    local U = G.U
    local o = ferme and 2 * U or 9 * U
    local bx, by = mx + 90 * U, my - 110 * U
    Trait(bx + 7 * U, by, mx + o, my, 5 * U, CA(C2.acier, 255))
    Trait(bx - 7 * U, by, mx - o, my, 5 * U, CA(C2.acier2, 255))
    Trait(bx + 7 * U, by, mx + o, my, 1.5 * U, CA(COL.blanc, 160))
    Cercle(bx + 18 * U, by - 18 * U, 11 * U, 3 * U, CA(C2.acier, 255))
    Cercle(bx - 4 * U, by - 26 * U, 11 * U, 3 * U, CA(C2.acier, 255))
end

local function DessinerPanneau(p, G)
    local P, U = G.panneau, G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("BLESSURE", F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, P.x + 16 * U, P.y + 30 * U, CA(COL.texte, 255))
    SimpleText(G.membre == "jambe" and "JAMBE" or "BRAS", F_SMALL, P.x + P.w - 16 * U, P.y + 10 * U, CA(COL.dim, 230), TA_R)
    -- les eclats
    SimpleText("ÉCLATS SORTIS", F_SMALL, P.x + 16 * U, P.y + 80 * U, CA(COL.dim, 230))
    local n = #G.eclats
    for i = 1, n do
        local s = G.eclats[i]
        local x = P.x + 30 * U + (i - 1) * 56 * U
        Rond(x, P.y + 124 * U, 18 * U, CA(s.plateau and COL.vert or COL.noir, s.plateau and 220 or 150))
        if s.plateau then
            Trait(x - 7 * U, P.y + 124 * U, x - 2 * U, P.y + 129 * U, 3 * U, CA(COL.fond, 255))
            Trait(x - 2 * U, P.y + 129 * U, x + 7 * U, P.y + 119 * U, 3 * U, CA(COL.fond, 255))
        end
    end
    -- la scopie
    SimpleText("SCOPIE", F_SMALL, P.x + 16 * U, P.y + 168 * U, CA(COL.dim, 230))
    local bx, by, bw, bh = P.x + 16 * U, P.y + 194 * U, P.w - 32 * U, 18 * U
    local f = G.scopie / T.scopie
    Boite(bx, by, bw, bh, 6 * U, CA(COL.noir, 170))
    Boite(bx, by, bw * f, bh, 6 * U, CA(f < 0.25 and COL.rouge or COL.accent, 220))
    SimpleText(Txt(G, "scopie", floor(G.scopie * 10 + 0.5) / 10, "%.1f s"), F_SMALL, bx + bw, by + bh + 6 * U, CA(COL.texte, 220), TA_R)
    -- la pince
    SimpleText("PINCE", F_SMALL, P.x + 16 * U, P.y + 250 * U, CA(COL.dim, 230))
    local P0 = G.pince
    local etat = "libre"
    if P0 then
        if P0.etat == "prise" then etat = "elle mord…"
        elseif P0.etat == "traction" then etat = "traction"
        else etat = "libre" end
    end
    SimpleText(etat, F_SUB, P.x + 16 * U, P.y + 272 * U, CA(P0 and COL.accent or COL.texte, 240))
    if P0 and P0.etat == "prise" then
        Arc(P.x + P.w - 50 * U, P.y + 284 * U, 22 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * min(1, P0.t / T.prise), CA(COL.accent, 230))
    elseif P0 and P0.etat == "traction" then
        local s = P0.s
        local tx, ty, tw = P.x + 16 * U, P.y + 312 * U, P.w - 32 * U
        Boite(tx, ty, tw, 14 * U, 6 * U, CA(COL.noir, 170))
        Boite(tx, ty, tw * s.tir, 14 * U, 6 * U, CA(COL.vert, 220))
        SimpleText(s.mmTxt, F_SMALL, tx + tw, ty + 20 * U, CA(COL.dim, 220), TA_R)
    end
    -- la main
    SimpleText("MAIN", F_SMALL, P.x + 16 * U, P.y + 360 * U, CA(COL.dim, 230))
    local tr = clamp(G.vitesse / (T.vmax * U), 0, 1.4)
    Boite(P.x + 16 * U, P.y + 386 * U, P.w - 32 * U, 14 * U, 6 * U, CA(COL.noir, 170))
    Boite(P.x + 16 * U, P.y + 386 * U, (P.w - 32 * U) * min(1, tr), 14 * U, 6 * U, CA(tr > 1 and COL.rouge or COL.vert, 220))
    -- le patient
    SimpleText("PATIENT", F_SMALL, P.x + 16 * U, P.y + 440 * U, CA(COL.dim, 230))
    SimpleText(G.dort and "Anesthésié" or "Conscient : il sent tout", F_SUB, P.x + 16 * U, P.y + 462 * U,
        CA(G.dort and COL.vert or COL.ambre, 240))
    SimpleText("Clic droit : scopie", F_SMALL, P.x + 16 * U, P.y + P.h - 60 * U, CA(COL.dim, 200))
    SimpleText("Clic gauche : pince, pansement", F_SMALL, P.x + 16 * U, P.y + P.h - 34 * U, CA(COL.dim, 200))
end

local function DessinerPlateau(p, G)
    local P, U = G.plateau, G.U
    local n = #ETAPES
    local gap = 14 * U
    local cw = (P.w - gap * (n - 1)) / n
    for i = 1, n do
        local x = P.x + (i - 1) * (cw + gap)
        local fait, cour = i < G.temps, i == G.temps
        local col = fait and COL.vert or (cour and COL.accent or COL.dim)
        Boite(x, P.y, cw, P.h, 10 * U, CA(COL.panneau, cour and 245 or 200))
        if cour then
            RNDX.DrawOutlined(10 * U, x, P.y, cw, P.h, CA(COL.accent, 140 + 100 * (0.5 + 0.5 * sin(p.Clock * 4))), max(1, 2 * U))
        end
        local cx0, cy0 = x + 30 * U, P.y + P.h * 0.5
        Rond(cx0, cy0, 15 * U, CA(col, fait and 230 or 200))
        if fait then
            Trait(cx0 - 7 * U, cy0, cx0 - 2 * U, cy0 + 5 * U, 3 * U, CA(COL.fond, 255))
            Trait(cx0 - 2 * U, cy0 + 5 * U, cx0 + 7 * U, cy0 - 5 * U, 3 * U, CA(COL.fond, 255))
        else
            SimpleText(NUMS[i], F_SMALL, cx0, cy0, CA(COL.fond, 255), TA_C, TA_M)
        end
        SimpleText(ETAPES[i].court, F_SMALL, x + 56 * U, cy0, CA(col, 240), TA_L, TA_M)
    end
end

local function DessinerBandeau(p, G)
    if G.trans <= 0 then return end
    local U, Z = G.U, G.zone
    local age = p.Clock - (G.transDebut or 0)
    local entree = OutCubic(age / 0.3)
    local a = 255 * min(entree, clamp((T.transition - age) / 0.25, 0, 1))
    local x, y = Z.x + Z.w * 0.5, Z.y + Z.h * 0.5
    Boite(Z.x, y - 46 * U, Z.w, 92 * U, 0, CA(COL.noir, 150 * a / 255))
    Trait(x - Z.w * 0.5 * entree, y + 40 * U, x + Z.w * 0.5 * entree, y + 40 * U, 2 * U, CA(COL.accent, a))
    SimpleText(Txt(G, "bandeau", G.temps, "TEMPS %d"), F_SMALL, x, y - 30 * U, CA(COL.accent, a), TA_C)
    SimpleText(ETAPES[G.temps].titre, F_TITRE, x + (1 - entree) * 60 * U, y + 4 * U, CA(COL.texte, a), TA_C, TA_M)
end

local function Paint(p, w, h, ox, oy)
    local G = p.G
    if not G or G.erreur then return end
    local mx, my = p:CursorPos()
    local U, Z = G.U, G.zone

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    Lueur(G.L.x0 + G.L.len * 0.5, G.L.yc, 640 * U, CA(COL.lampe, 22))
    local sy = DessinerMembre(p, G, ox, oy)
    DessinerPlaies(p, G, ox, sy)
    DessinerHaricot(p, G)
    -- l'eclat qui remonte son trajet : on le voit pointer hors de la plaie
    local P = G.pince
    if P and P.etat == "traction" and P.s.tir > 0.6 then
        local s = P.s
        DessinerEclat(G, s, s.hx + ox, s.hy + sy, 255 * (P.s.tir - 0.6) / 0.4, C2.acier)
    end
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Rond(q.x, q.y, q.taille * (0.5 + 0.5 * f), CA(C2.sang, 230 * f))
        end
    end
    if G.scene == "extraction" and G.scope and G.trans <= 0 then DessinerScopie(p, G, mx, my, ox, sy) end
    if G.comp then
        -- les compresses sur chaque plaie, la main qui appuie
        local f = min(1, G.comp.t / T.compression)
        for _, s in ipairs(G.eclats) do
            Boite(s.hx - 30 * U, s.hy - 30 * U, 60 * U, 60 * U, 6 * U, CA(C2.compresse, 250 * min(1, f * 4)))
            for k = 1, 4 do Trait(s.hx - 26 * U, s.hy - 30 * U + k * 12 * U, s.hx + 26 * U, s.hy - 30 * U + k * 12 * U, 1, CA(COL.dim, 80)) end
            Tache(s.hx, s.hy, (8 + 16 * f) * U, C2.sang, 120)
        end
        Arc(mx, my, 44 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * f, CA(COL.vert, 230))
    end

    DessinerPanneau(p, G)
    DessinerPlateau(p, G)
    if G.info and p.Clock - (G.infoT or -9) < 3 then
        local a = 255 * clamp(3 - (p.Clock - G.infoT), 0, 1)
        SimpleText(G.info, F_SUB, Z.x + Z.w * 0.5, Z.y + Z.h - 12 * U, CA(COL.ambre, a), TA_C, TA_B)
    end
    DessinerBandeau(p, G)
end

local function Curseur(p, mx, my)
    local G = p.G
    if not G or G.erreur then return end
    local U = G.U
    if G.scene == "extraction" and PH.Dans(mx, my, G.zone) then
        local P = G.pince
        DessinerPince(p, G, mx, my, P ~= nil and P.etat ~= "prise")
        return
    end
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

Inscrire("extraction_eclats", {
    name = "EXTRACTION D'ÉCLATS",
    hint = "",
    limit = 130, maxErr = 3,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

