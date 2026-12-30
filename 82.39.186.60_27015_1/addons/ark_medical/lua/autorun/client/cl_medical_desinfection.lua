-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_desinfection.lua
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
--  ARK_MEDICAL — LA DESINFECTION D'UNE PLAIE (minijeu « desinfection_geste »)
--
--  Le membre blesse en gros plan, et SA plaie : une coupure fine, une plaie
--  profonde qui baille, des lacerations, une plaie beante, une ecorchure
--  pleine de gravillons, les trous laisses par des eclats, de vieilles
--  cicatrices. Quatre temps :
--
--    1 lavage      clic maintenu, le jet de serum : il emporte la terre et
--                  les croutes, a condition de BALAYER (immobile sur la plaie,
--                  il enfonce les saletes)
--    2 detersion   ce que l'eau n'emporte pas, a la pince : tenir jusqu'a ce
--                  qu'elle morde, sortir doucement (s'il y a des graviers)
--    3 antisepsie  peindre du centre vers l'exterieur, sans jamais revenir
--                  vers la plaie ; puis laisser secher sans toucher
--    4 pansement   la compresse sur la plaie, deux sparadraps
--
--  Les chiffres et la plaie de chaque blessure vivent dans ARK_MED_DESINF
--  (sh_medical_desinfection), le membre dans ARK_MED_DESSIN.Membre.
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

-- cl_medical_dessin se charge APRES ce fichier (ordre alphabetique du dossier
-- autorun) : sans lui, rien ne se dessine. On l'inclut d'abord s'il manque.
if not (ARK_MED_DESSIN and ARK_MED_DESSIN.Membre) then include("cl_medical_dessin.lua") end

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
    terre = Color(96, 74, 52),    croute = Color(84, 26, 22),   gravier = Color(128, 124, 116),
    gravier2 = Color(90, 88, 82), eau = Color(150, 206, 236),   chair = Color(176, 52, 58),
    chair2 = Color(120, 22, 30),  cicatrice = Color(214, 150, 150), seringue = Color(232, 238, 242),
    acier = Color(190, 198, 206), acier2 = Color(110, 118, 126), compresse = Color(248, 248, 244),
    sparadrap = Color(232, 214, 186), bleu = Color(112, 72, 140),
}

local E = {
    lavage = { scene = "lavage", court = "LAVAGE", titre = "LAVER LA PLAIE",
        hint = "Clic maintenu : le jet de sérum. Balayez la terre et les croûtes, ne restez pas planté sur la plaie." },
    detersion = { scene = "detersion", court = "DÉTERSION", titre = "RETIRER LES GRAVIERS",
        hint = "Pince sur un gravier, tenez jusqu'à ce qu'elle morde, puis sortez-le doucement." },
    antisepsie = { scene = "antisepsie", court = "ANTISEPSIE", titre = "L'ANTISEPTIQUE",
        hint = "Partez de la plaie et peignez vers l'extérieur, sans jamais revenir vers elle. Puis laissez sécher." },
    pansement = { scene = "pansement", court = "PANSEMENT", titre = "LE PANSEMENT",
        hint = "Posez la compresse sur la plaie : les sparadraps suivent." },
}
local NUMS = { "1", "2", "3", "4" }
-- la peau a peindre : peu d'anneaux, larges (le geste reste, il est court)
local NR, NS = 5, 12
local PINCEAU, JET = 42, 62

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
    local e = G.etapes[n]
    G.scene = e.scene
    G.trans = T.transition
    G.transDebut = p.Clock
    p.Titre, p.Hint = e.titre, e.hint
    Son("buttons/lightswitch2.wav", 110 + n * 6, 0.35)
end
local function Suivant(p, G) Avancer(p, G, G.temps + 1) end

local function Sursaut(p, G, msg)
    if G.dort then return end
    G.sursaut = G.clock
    p.Shake = max(p.Shake or 0, 7 * G.U)
    if msg then Info(p, G, msg) end
end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Rot(cx, cy, a, x, y)
    local c, s = cos(a), sin(a)
    return cx + x * c - y * s, cy + x * s + y * c
end

local function Init(p, cfg)
    local X = ARK_MED_DESINF
    T = X and X.Tempo
    if not (T and D and BR and M) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local zone = isstring(cfg.zone) and cfg.zone or ""
    local membre = zone:find("jambe", 1, true) and "jambe" or "bras"
    local P = X.Plaie(cfg)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        nom = isstring(cfg.inj) and cfg.inj or "PLAIE", forme = P.forme,
        dort = cfg.dort == true, sursaut = -9, vInst = 0, lastX = nil, lastY = nil, coupT = -9,
        immobile = 0, debris = {}, graviers = {}, cellules = {}, peintes = 0,
    }
    p.G = G
    for k = 1, 90 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    local function X0(v) return G.cx + v * U end
    local function Y0(v) return G.oy + v * U end
    G.zone = { x = X0(-930), y = Y0(150), w = 1310 * U, h = 720 * U }
    G.panneau = { x = X0(410), y = Y0(150), w = 480 * U, h = 720 * U }
    G.plateau = { x = X0(-930), y = Y0(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone
    M.Nouveau(G, membre, Z.x + 60 * U, Z.w - 120 * U, Z.y + 300 * U, (membre == "jambe" and 175 or 150) * U)

    -- la plaie de CETTE blessure, sur le membre
    local wx, wy = M.Point(G, math.Rand(0.38, 0.62), math.Rand(-0.15, 0.15))
    G.wx, G.wy, G.rw = wx, wy, P.rayon * U
    local a = math.Rand(-0.5, 0.5)
    G.angle = a
    local f = G.forme
    local g = {}
    G.forme_g = g
    if f == "coupure" or f == "profonde" then
        local l = (f == "coupure" and 40 or 60) * U
        g[1], g[2] = Rot(wx, wy, a, -l, 0)
        g[3], g[4] = Rot(wx, wy, a, l, 0)
    elseif f == "lacerations" or f == "cicatrices" then
        for k = 1, 3 do
            local oy = (k - 2) * 26 * U
            for i = 0, 4 do
                local x = (i - 2) * 18 * U
                local y = oy + (f == "lacerations" and math.Rand(-6, 6) or (i - 2) * (i - 2) * 1.6) * U
                g[#g + 1], g[#g + 2] = Rot(wx, wy, a + (k - 2) * 0.15, x, y)
            end
        end
    elseif f == "beante" or f == "abrasion" then
        local rx, ry = (f == "beante" and 58 or 88) * U, (f == "beante" and 28 or 52) * U
        for i = 0, 13 do
            local t = i / 14 * TAU
            local j = math.Rand(0.82, 1.12)
            g[#g + 1], g[#g + 2] = Rot(wx, wy, a, cos(t) * rx * j, sin(t) * ry * j)
        end
        if f == "abrasion" then
            G.griffes = {}
            for i = 1, 18 do
                local x, y = math.Rand(-0.8, 0.8) * rx, math.Rand(-0.7, 0.7) * ry
                local x1, y1 = Rot(wx, wy, a, x - 14 * U, y)
                local x2, y2 = Rot(wx, wy, a, x + 14 * U, y + math.Rand(-3, 3) * U)
                G.griffes[i] = { x1, y1, x2, y2 }
            end
        end
    elseif f == "trous" then
        for _ = 1, 5 do
            g[#g + 1] = wx + math.Rand(-60, 60) * U
            g[#g + 1] = wy + math.Rand(-30, 30) * U
        end
    end

    -- la saleté : ce que l'eau emporte, ce qu'il faut sortir a la pince
    for i = 1, P.debris do
        local an, r = math.Rand(0, TAU), math.Rand(0.15, 1.25) * G.rw
        local d = { x = wx + cos(an) * r, y = wy + sin(an) * r * 0.6, expo = 0, parti = false,
            croute = math.random() < 0.35, grains = {} }
        for k = 1, math.random(4, 7) do
            d.grains[k] = { math.Rand(-14, 14) * U, math.Rand(-9, 9) * U, math.Rand(1.6, 4.2) * U }
        end
        G.debris[i] = d
    end
    for i = 1, P.graviers do
        local an, r = (i / P.graviers) * TAU + math.Rand(-0.4, 0.4), math.Rand(0.15, 0.55) * G.rw
        G.graviers[i] = { x = wx + cos(an) * r, y = wy + sin(an) * r * 0.5, t = math.Rand(6, 9) * U,
            rot = math.Rand(0, TAU), sorti = false }
    end
    -- la peau a peindre autour, en anneaux
    local r0, r1 = G.rw * 0.85, G.rw + 110 * U
    G.r1 = r1
    for i = 1, NR do
        local r = r0 + (r1 - r0) * (i - 0.5) / NR
        for j = 1, NS do
            local t = (j - 0.5) / NS * TAU
            G.cellules[#G.cellules + 1] = { x = wx + cos(t) * r, y = wy + sin(t) * r, peinte = false }
        end
    end
    -- le pansement
    local C = max(120 * U, G.rw * 2.3)
    G.compresse = { x = Z.x + Z.w - 200 * U, y = Z.y + Z.h - 120 * U, c = C, posee = false, porte = false }
    G.compresse.rx, G.compresse.ry = G.compresse.x, G.compresse.y
    G.spara = {
        { x0 = wx - C * 0.5 - 60 * U, y = wy, fin = wx - C * 0.5 + 40 * U, sens = 1, fait = false },
        { x0 = wx + C * 0.5 + 60 * U, y = wy, fin = wx + C * 0.5 - 40 * U, sens = -1, fait = false },
    }
    G.etapes = P.graviers > 0 and { E.lavage, E.detersion, E.antisepsie, E.pansement }
        or { E.lavage, E.antisepsie, E.pansement }
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Plaie(G) return G.wx, G.wy, G.rw end
function PH.Debris(G, i) local d = G.debris[i] return d.x, d.y end
function PH.Gravier(G, i) local g = G.graviers[i] return g.x, g.y end
function PH.Compresse(G) return G.compresse.x, G.compresse.y end
function PH.Spara(G, k) local s = G.spara[k] return s.x0, s.y, s.fin end
function PH.Couverture(G) return G.peintes / #G.cellules end

-- ── Mise a jour ─────────────────────────────────────────────────────────────
local function Lavage(p, G, dt, mx, my)
    if not G.gauche then G.immobile = 0 return end
    local U = G.U
    if math.random() < dt * 30 then
        D.Emettre(G, mx + math.Rand(-10, 10) * U, my, math.Rand(-80, 80) * U, math.Rand(40, 160) * U, 0.6, 3 * U, D.P_POUSS)
    end
    for _, d in ipairs(G.debris) do
        if not d.parti and Dist(mx, my, d.x, d.y) <= JET * U then
            d.expo = d.expo + dt
            if d.expo >= T.lavage then
                d.parti = true
                D.Gerbe(G, d.x, d.y, 5, D.P_SANG, 120 * U, 3 * U)
            end
        end
    end
    -- le jet immobile sur la plaie enfonce ce qu'il devait emporter
    if Dist(mx, my, G.wx, G.wy) <= G.rw and G.vInst < 60 * U then
        G.immobile = G.immobile + dt
        if G.immobile > T.insiste then
            G.immobile = 0
            p:Warn("Le jet enfonce les saletés : balayez, ne restez pas planté.", 0.5, 3)
            Sursaut(p, G)
        end
    else
        G.immobile = 0
    end
    local reste = 0
    for _, d in ipairs(G.debris) do if not d.parti then reste = reste + 1 end end
    G.reste = reste
    if reste == 0 then
        G.gauche = false
        Info(p, G, "La plaie est propre à l'eau.")
        Suivant(p, G)
    end
end

local function Detersion(p, G, dt, mx, my)
    local P = G.pince
    if not P then return end
    local g, U = P.g, G.U
    if P.etat == "prise" then
        if Dist(mx, my, g.x, g.y) > 18 * U then
            G.pince = nil
            Info(p, G, "La pince glisse sur le gravier.")
            return
        end
        P.t = P.t + dt
        if P.t >= T.prise then
            P.etat, P.gx, P.gy = "tire", mx, my
            Son("physics/metal/metal_box_impact_soft1.wav", 170, 0.3)
        end
    else
        if G.vInst > T.vmax * U then
            G.pince = nil
            p:Warn("Vous arrachez : le tissu se déchire.", 0.5, 4)
            D.Gerbe(G, g.x, g.y, 8, D.P_SANG, 220 * U, 4 * U)
            Sursaut(p, G, "Le patient grimace.")
            return
        end
        if Dist(mx, my, P.gx, P.gy) >= T.tire * U then
            g.sorti = true
            G.pince = nil
            Son("physics/concrete/rock_impact_soft1.wav", 140, 0.4)
            local reste = 0
            for _, q in ipairs(G.graviers) do if not q.sorti then reste = reste + 1 end end
            Info(p, G, reste == 0 and "Plus rien d'incrusté." or "Un gravier de moins.")
            if reste == 0 then Suivant(p, G) end
        end
    end
end

local function Antisepsie(p, G, dt, mx, my)
    local U = G.U
    if G.secheT then
        if G.clock - G.secheT >= T.sechage then
            G.secheT = nil
            Info(p, G, "L'antiseptique a séché.")
            Suivant(p, G)
        end
        return
    end
    local Tr = G.trait
    if not (Tr and Tr.ok and G.gauche) then return end
    local r = Dist(mx, my, G.wx, G.wy)
    if r > Tr.rmax then Tr.rmax = r end
    if r < Tr.rmax - T.retour * U then
        Tr.ok = false
        p:Warn("Vous ramenez les germes vers la plaie : toujours du centre vers l'extérieur.", 0.5, 3)
        return
    end
    for _, c in ipairs(G.cellules) do
        if not c.peinte and Dist(mx, my, c.x, c.y) <= PINCEAU * U then
            c.peinte = true
            G.peintes = G.peintes + 1
        end
    end
    if not G.pique then
        G.pique = true
        Sursaut(p, G, "« Ça pique ! »")
    end
    if G.peintes / #G.cellules >= T.couverture then
        G.trait = nil
        G.secheT = G.clock
        Info(p, G, "Couvert : laissez sécher, sans toucher.")
    end
end

local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()
    if not G.peauLue then
        G.peauLue = true
        local c = IsValid(p.Patient) and BR.PeauDe(p.Patient)
        if c then BR.Teintes(G, c) end
    end
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.desinfection_geste.Release(p, MOUSE_LEFT) end
    end
    G.vInst = G.lastX and Dist(mx, my, G.lastX, G.lastY) / max(dt, 0.001) or 0
    G.lastX, G.lastY = mx, my
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            q.vy = q.vy + 500 * G.U * dt
        end
    end
    if G.trans > 0 then G.trans = G.trans - dt return end
    local sc = G.scene
    if sc == "lavage" then Lavage(p, G, dt, mx, my)
    elseif sc == "detersion" then Detersion(p, G, dt, mx, my)
    elseif sc == "antisepsie" then Antisepsie(p, G, dt, mx, my)
    elseif sc == "pansement" then
        local C = G.compresse
        if C.porte then C.x, C.y = mx, my end
        if G.finT and G.clock - G.finT >= 0.6 then
            p:Win(clamp(1 - 0.8 * p.Errors / max(1, p.MaxErr), 0.4, 1))
        end
    end
end

-- ── Clics ───────────────────────────────────────────────────────────────────
local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur or mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 then return end
    local sc, U = G.scene, G.U
    if sc == "detersion" then
        if G.pince then return end
        for _, g in ipairs(G.graviers) do
            if not g.sorti and Dist(mx, my, g.x, g.y) <= 20 * U then
                G.pince = { g = g, etat = "prise", t = 0 }
                Son("buttons/lightswitch2.wav", 160, 0.25)
                return
            end
        end
        if Dist(mx, my, G.wx, G.wy) <= G.rw then
            p:Warn("Pince dans la plaie, à vide : vous la fouillez.", 0.5, 3)
            Sursaut(p, G)
        end
    elseif sc == "antisepsie" then
        if G.secheT then
            p:Warn("Laissez sécher l'antiseptique : n'y touchez pas.", 0.5, 3)
            G.secheT = G.clock
            return
        end
        if Dist(mx, my, G.wx, G.wy) <= G.rw + 30 * U then
            G.trait = { rmax = 0, ok = true }
        else
            G.trait = nil
            Info(p, G, "Partez du bord de la plaie, puis vers l'extérieur.")
        end
    elseif sc == "pansement" then
        local C = G.compresse
        if not C.posee then
            if abs(mx - C.x) <= C.c * 0.5 and abs(my - C.y) <= C.c * 0.5 then C.porte = true end
            return
        end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur or mc ~= MOUSE_LEFT then return end
    G.gauche = false
    local sc = G.scene
    if sc == "detersion" and G.pince then
        G.pince = nil
        Info(p, G, "La pince a lâché le gravier.")
    elseif sc == "antisepsie" then
        G.trait = nil
    elseif sc == "pansement" then
        local C = G.compresse
        if C.porte then
            C.porte = false
            C.x, C.y = p:CursorPos()   -- la ou on la lache, pas ou elle etait a l'image d'avant
            if Dist(C.x, C.y, G.wx, G.wy) <= 40 * G.U then
                C.posee, C.x, C.y = true, G.wx, G.wy
                Son("physics/cardboard/cardboard_box_impact_soft2.wav", 130, 0.3)
                timer.Simple(0.3, function() Son("physics/cardboard/cardboard_box_impact_soft1.wav", 150, 0.3) end)
                -- les sparadraps se tirent d'eux-memes par-dessus les bords
                G.tapeT, G.finT = G.clock, G.clock + 0.7
                Info(p, G, "Pansement posé : la plaie est protégée.")
            else
                C.x, C.y = C.rx, C.ry
                Info(p, G, "La compresse doit couvrir toute la plaie.")
            end
        end
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function DessinerPlaie(G, sx, sy)
    local U, g, f = G.U, G.forme_g, G.forme
    local x, y = G.wx + sx, G.wy + sy
    Tache(x, y, G.rw * 1.3, C2.bleu, f == "cicatrices" and 15 or 35)
    if f == "coupure" or f == "profonde" then
        local ep = (f == "coupure" and 5 or 16) * U
        Trait(g[1] + sx, g[2] + sy, g[3] + sx, g[4] + sy, ep + 6 * U, CA(C2.chair, 200))
        Trait(g[1] + sx, g[2] + sy, g[3] + sx, g[4] + sy, ep, CA(C2.chair2, 255))
        if f == "profonde" then
            Trait(g[1] + sx, g[2] + sy, g[3] + sx, g[4] + sy, ep * 0.35, CA(COL.noir, 200))
        end
    elseif f == "lacerations" or f == "cicatrices" then
        local cic = f == "cicatrices"
        for p0 = 1, #g - 9, 10 do
            for i = p0, p0 + 6, 2 do
                local x1, y1, x2, y2 = g[i] + sx, g[i + 1] + sy, g[i + 2] + sx, g[i + 3] + sy
                if cic then
                    Trait(x1, y1, x2, y2, 9 * U, CA(C2.cicatrice, 220))
                    Trait(x1, y1 - 2 * U, x2, y2 - 2 * U, 2 * U, CA(COL.blanc, 70))
                else
                    Trait(x1, y1, x2, y2, 11 * U, CA(C2.chair, 220))
                    Trait(x1, y1, x2, y2, 4 * U, CA(C2.chair2, 255))
                end
            end
        end
    elseif f == "beante" or f == "abrasion" then
        local n = #g
        for i = 1, n - 1, 2 do
            local j = i + 2 > n and 1 or i + 2
            Tri(x, y, g[i] + sx, g[i + 1] + sy, g[j] + sx, g[j + 1] + sy, CA(f == "beante" and C2.chair or COL.derme, 245))
        end
        if f == "beante" then
            Tache(x, y, G.rw * 0.45, C2.chair2, 200)
            Tache(x + 10 * U, y - 4 * U, G.rw * 0.18, COL.graisse, 120)
        else
            for _, l in ipairs(G.griffes) do Trait(l[1] + sx, l[2] + sy, l[3] + sx, l[4] + sy, 2 * U, CA(C2.chair, 160)) end
        end
    elseif f == "trous" then
        for i = 1, #g - 1, 2 do
            Rond(g[i] + sx, g[i + 1] + sy, 9 * U, CA(C2.chair, 220))
            Rond(g[i] + sx, g[i + 1] + sy, 5 * U, CA(COL.noir, 230))
        end
    end
end

local function DessinerSalete(G, sx, sy)
    local U = G.U
    for _, d in ipairs(G.debris) do
        if not d.parti then
            local f = 1 - d.expo / T.lavage * 0.6
            for _, q in ipairs(d.grains) do
                Rond(d.x + q[1] + sx, d.y + q[2] + sy, q[3] * f, CA(d.croute and C2.croute or C2.terre, 230))
            end
        end
    end
    for _, g in ipairs(G.graviers) do
        if not g.sorti then
            local x, y = g.x + sx, g.y + sy
            local P = G.pince
            if P and P.g == g and P.etat == "tire" then
                local mx, my = G.lastX or x, G.lastY or y
                x, y = mx, my
            end
            Rond(x + 2 * U, y + 3 * U, g.t, CA(COL.noir, 80))
            Rond(x, y, g.t, CA(C2.gravier, 255))
            Rond(x - g.t * 0.3, y - g.t * 0.3, g.t * 0.4, CA(COL.blanc, 70))
            Cercle(x, y, g.t, max(1, U), CA(C2.gravier2, 255))
        end
    end
end

local function DessinerAntiseptique(G, sx, sy)
    local U = G.U
    local sec = G.secheT and clamp((G.clock - G.secheT) / T.sechage, 0, 1) or (G.temps > 0 and G.scene ~= "antisepsie" and G.peintes > 0 and 1 or 0)
    for _, c in ipairs(G.cellules) do
        if c.peinte then Rond(c.x + sx, c.y + sy, 22 * U, CA(COL.iode, 120 - 30 * sec)) end
    end
    if G.peintes > 0 and sec < 1 then
        Tache(G.wx + sx - 30 * U, G.wy + sy - 20 * U, G.r1 * 0.5, COL.blanc, 30 * (1 - sec))
    end
end

local function DessinerPansement(G, sx, sy)
    local U, C = G.U, G.compresse
    if G.scene ~= "pansement" and not C.posee then return end
    local x, y = C.x + (C.posee and sx or 0), C.y + (C.posee and sy or 0)
    Boite(x - C.c * 0.5 + 6 * U, y - C.c * 0.5 + 8 * U, C.c, C.c, 8 * U, CA(COL.noir, 60))
    Boite(x - C.c * 0.5, y - C.c * 0.5, C.c, C.c, 8 * U, CA(C2.compresse, 250))
    for k = 1, 5 do
        local o = -C.c * 0.5 + k * C.c / 6
        Trait(x - C.c * 0.5, y + o, x + C.c * 0.5, y + o, 1, CA(COL.dim, 50))
        Trait(x + o, y - C.c * 0.5, x + o, y + C.c * 0.5, 1, CA(COL.dim, 50))
    end
    if C.posee then
        Tache(x, y, G.rw * 0.4, C2.chair, 50)
        for k, S in ipairs(G.spara) do
            local f = clamp((G.clock - (G.tapeT or G.clock) - (k - 1) * 0.25) / 0.3, 0, 1)
            if f > 0 then
                local x2 = S.x0 + (S.fin - S.x0) * f
                local xa, xb = min(S.x0, x2), max(S.x0, x2)
                Boite(xa + sx, S.y - C.c * 0.42 + sy, xb - xa, C.c * 0.84, 4 * U, CA(C2.sparadrap, 245))
            end
        end
    end
end

local function DessinerPanneau(p, G)
    local P, U = G.panneau, G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("PLAIE", F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, P.x + 16 * U, P.y + 30 * U, CA(COL.texte, 255))
    SimpleText(G.membre == "jambe" and "JAMBE" or "BRAS", F_SMALL, P.x + P.w - 16 * U, P.y + 10 * U, CA(COL.dim, 230), TA_R)
    SimpleText(G.dort and "Patient anesthésié" or "Patient conscient : ça pique", F_SMALL, P.x + 16 * U, P.y + 70 * U,
        CA(G.dort and COL.vert or COL.ambre, 230))
    local y, sc = P.y + 120 * U, G.scene
    if sc == "lavage" then
        SimpleText("SALETÉS À EMPORTER", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        SimpleText(Txt(G, "reste", G.reste or #G.debris, "%d"), F_SUB, P.x + 16 * U, y + 22 * U, CA(COL.texte, 240))
        local f = clamp(G.immobile / T.insiste, 0, 1)
        SimpleText("JET IMMOBILE", F_SMALL, P.x + 16 * U, y + 70 * U, CA(COL.dim, 230))
        Boite(P.x + 16 * U, y + 96 * U, P.w - 32 * U, 14 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 96 * U, (P.w - 32 * U) * f, 14 * U, 6 * U, CA(f > 0.7 and COL.rouge or COL.vert, 220))
    elseif sc == "detersion" then
        local n = 0
        for _, g in ipairs(G.graviers) do if not g.sorti then n = n + 1 end end
        SimpleText("GRAVIERS INCRUSTÉS", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        SimpleText(Txt(G, "grav", n, "%d"), F_SUB, P.x + 16 * U, y + 22 * U, CA(COL.texte, 240))
        local Pc = G.pince
        if Pc and Pc.etat == "prise" then
            Arc(P.x + P.w - 50 * U, y + 30 * U, 22 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * min(1, Pc.t / T.prise), CA(COL.accent, 230))
        end
    elseif sc == "antisepsie" then
        local f = G.peintes / #G.cellules
        SimpleText("PEAU COUVERTE", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U + (P.w - 32 * U) * T.couverture, y + 26 * U, 3 * U, 18 * U, 0, CA(COL.blanc, 200))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * f, 18 * U, 6 * U, CA(COL.iode, 230))
        if G.secheT then
            local s = clamp((G.clock - G.secheT) / T.sechage, 0, 1)
            SimpleText("SÉCHAGE", F_SMALL, P.x + 16 * U, y + 70 * U, CA(COL.dim, 230))
            Boite(P.x + 16 * U, y + 96 * U, P.w - 32 * U, 14 * U, 6 * U, CA(COL.noir, 170))
            Boite(P.x + 16 * U, y + 96 * U, (P.w - 32 * U) * s, 14 * U, 6 * U, CA(COL.vert, 220))
        end
    end
end

local function DessinerPlateau(p, G)
    local P, U = G.plateau, G.U
    local n = #G.etapes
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
        SimpleText(G.etapes[i].court, F_SMALL, x + 56 * U, cy0, CA(col, 240), TA_L, TA_M)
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
    SimpleText(G.etapes[G.temps].titre, F_TITRE, x + (1 - entree) * 60 * U, y + 4 * U, CA(COL.texte, a), TA_C, TA_M)
end

local function Paint(p, w, h, ox, oy)
    local G = p.G
    if not G or G.erreur then return end
    local U, Z = G.U, G.zone
    local jolt = clamp(1 - (G.clock - G.sursaut) / 0.3, 0, 1)
    local sx, sy = ox, oy - jolt * 10 * U

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    Lueur(G.L.x0 + G.L.len * 0.5, G.L.yc, 640 * U, CA(COL.lampe, 22))
    M.Dessiner(G, sx, sy)
    if G.scene == "lavage" and G.gauche then Tache(G.wx + sx, G.wy + sy, G.rw * 1.5, C2.eau, 35) end
    DessinerAntiseptique(G, sx, sy)
    DessinerPlaie(G, sx, sy)
    DessinerSalete(G, sx, sy)
    if G.scene == "antisepsie" and not G.secheT and G.peintes == 0 then
        Cercle(G.wx + sx, G.wy + sy, G.rw + (20 + 4 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
    end
    DessinerPansement(G, sx, sy)
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            local col = q.genre == D.P_SANG and C2.terre or C2.eau
            Rond(q.x, q.y, q.taille * (0.5 + 0.5 * f), CA(col, 200 * f))
        end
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
    local U, sc = G.U, G.scene
    if sc == "lavage" then
        -- la seringue de serum, et son jet
        Trait(mx + 18 * U, my - 18 * U, mx + 90 * U, my - 90 * U, 18 * U, CA(C2.seringue, 240))
        Trait(mx + 90 * U, my - 90 * U, mx + 112 * U, my - 112 * U, 4 * U, CA(C2.acier2, 255))
        Trait(mx + 6 * U, my - 6 * U, mx + 18 * U, my - 18 * U, 3 * U, CA(C2.acier, 255))
        if G.gauche then Trait(mx + 6 * U, my - 6 * U, mx, my, 5 * U, CA(C2.eau, 220)) end
        return
    elseif sc == "detersion" then
        local P = G.pince
        local o = P and 2 * U or 9 * U
        Trait(mx + 97 * U, my - 110 * U, mx + o, my, 5 * U, CA(C2.acier, 255))
        Trait(mx + 83 * U, my - 110 * U, mx - o, my, 5 * U, CA(C2.acier2, 255))
        return
    elseif sc == "antisepsie" and not G.secheT then
        Trait(mx + 10 * U, my - 10 * U, mx + 100 * U, my - 100 * U, 5 * U, CA(C2.acier, 255))
        Rond(mx, my, 14 * U, CA(COL.iode2, 240))
        return
    end
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

Inscrire("desinfection_geste", {
    name = "DÉSINFECTION",
    hint = "",
    limit = 120, maxErr = 4,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

