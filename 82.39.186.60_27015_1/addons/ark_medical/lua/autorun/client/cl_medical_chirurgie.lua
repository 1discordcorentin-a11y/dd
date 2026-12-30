-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_chirurgie.lua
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
--  ARK_MEDICAL — LA CHIRURGIE D'UN MEMBRE (minijeu « chirurgie_geste »)
--
--  Le membre blesse sous les champs operatoires, dans la peau du patient.
--
--    incision     le scalpel suit le trace, d'un bout a l'autre, sans devier
--                 et sans se presser ; les ecarteurs ouvrent le champ
--    hemorragie   le champ se remplit de sang : on aspire (clic droit), on
--                 cherche la branche qui fuit, on la clampe ENTRE l'artere
--                 et la breche (ni l'artere, ni la veine, ni le nerf), puis
--                 deux tours de fil autour de la pince et on serre
--    os broye     les fragments glisses a leur place (ils s'emboitent seuls),
--                 la plaque, et chaque vis : clic tenu sur son trou, la
--                 meche avance seule (le son change a chaque couche d'os)
--    fermeture    les agrafes le long de l'incision
--
--  Les chiffres vivent dans ARK_MED_CHIR (sh_medical_chirurgie), le membre
--  dans ARK_MED_DESSIN.Membre.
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
local sin, cos, pi, clamp, atan2, rad = math.sin, math.cos, math.pi, math.Clamp, math.atan2, math.rad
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
    champ = Color(52, 112, 150),   champ2 = Color(40, 90, 124),  muscle = Color(150, 40, 44),
    muscle2 = Color(110, 24, 30),  fascia = Color(214, 170, 160), artere = Color(214, 40, 48),
    veine = Color(70, 80, 150),    nerf = Color(236, 206, 90),    os = Color(232, 224, 204),
    os2 = Color(190, 176, 150),    sang = Color(120, 8, 16),      acier = Color(196, 204, 212),
    acier2 = Color(110, 118, 126), fil = Color(40, 60, 120),      titane = Color(170, 180, 196),
}

local E = {
    incision = { scene = "incision", court = "INCISION", titre = "L'INCISION",
        hint = "Posez le scalpel au début du tracé, clic maintenu, et suivez-le jusqu'au bout. Sans dévier, sans vous presser." },
    hemostase = { scene = "hemostase", court = "HÉMOSTASE", titre = "TROUVER CE QUI SAIGNE",
        hint = "Clic droit maintenu : aspiration. Trouvez la branche qui fuit, clampez-la entre l'artère et la brèche." },
    ligature = { scene = "ligature", court = "LIGATURE", titre = "LA LIGATURE",
        hint = "Clic maintenu : un tour de fil autour de la pince, puis tirez pour serrer." },
    reduction = { scene = "reduction", court = "RÉDUCTION", titre = "REMETTRE LES FRAGMENTS",
        hint = "Glissez chaque fragment sur sa place : il s'emboîte tout seul." },
    plaque = { scene = "plaque", court = "PLAQUE", titre = "LA PLAQUE",
        hint = "Posez la plaque sur l'os, à cheval sur la fracture." },
    vissage = { scene = "vissage", court = "VISSAGE", titre = "FORER ET VISSER",
        hint = "Clic maintenu sur chaque trou, jusqu'à ce que la vis soit posée." },
    fermeture = { scene = "fermeture", court = "FERMETURE", titre = "LA FERMETURE",
        hint = "Une agrafe à chaque repère, le long de l'incision." },
}
local NUMS = { "1", "2", "3", "4", "5" }
local NTRACE = 48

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

--- Le fragment tenu est-il assez pres de sa place pour s'y emboiter ? Il
--- se remet droit tout seul : pas d'angle a viser (retour de Slayn, 12/10 :
--- tourner a la molette etait trop complexe).
local function PretAPoser(G, f, mx, my)
    return Dist(mx, my, f.sx, f.sy) <= 40 * G.U
end

local function Sursaut(p, G)
    if G.dort then return end
    G.sursaut = G.clock
    p.Shake = max(p.Shake or 0, 9 * G.U)
end

--- Distance d'un point a un segment, et la fraction le long du segment.
local function DistSeg(px, py, x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    local l2 = dx * dx + dy * dy
    local t = l2 > 0 and clamp(((px - x1) * dx + (py - y1) * dy) / l2, 0, 1) or 0
    return Dist(px, py, x1 + dx * t, y1 + dy * t), t
end

-- ── Le champ operatoire : ce qu'on voit une fois la peau ouverte ───────────
local function YArtere(G, x) return G.fy + G.ry * 0.38 + 6 * G.U * sin((x - G.fx) / (60 * G.U)) end
local function YVeine(G, x) return G.fy + G.ry * 0.58 + 4 * G.U * sin((x - G.fx) / (80 * G.U) + 1) end
local function YNerf(G, x) return G.fy - G.ry * 0.5 + 5 * G.U * sin((x - G.fx) / (50 * G.U) + 2) end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    local X = ARK_MED_CHIR
    T = X and X.Tempo
    if not (T and D and BR and M) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local zone = isstring(cfg.zone) and cfg.zone or ""
    local membre = zone:find("jambe", 1, true) and "jambe" or "bras"
    local os = X.EstOs(cfg)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        nom = isstring(cfg.inj) and cfg.inj or "CHIRURGIE", os = os,
        dort = cfg.dort == true, sursaut = -9, vInst = 0, lastX = nil, lastY = nil, coupT = -9,
        coupe = 0, sang = 0, trace = {}, traceI = 0,
    }
    p.G = G
    for k = 1, 90 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    for k = 1, NTRACE do G.trace[k] = { x = 0, y = 0 } end
    local function X0(v) return G.cx + v * U end
    local function Y0(v) return G.oy + v * U end
    G.zone = { x = X0(-930), y = Y0(150), w = 1310 * U, h = 720 * U }
    G.panneau = { x = X0(410), y = Y0(150), w = 480 * U, h = 720 * U }
    G.plateau = { x = X0(-930), y = Y0(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone
    M.Nouveau(G, membre, Z.x + 60 * U, Z.w - 120 * U, Z.y + 300 * U, (membre == "jambe" and 175 or 150) * U)

    -- le trace de l'incision, et le champ qu'elle ouvrira
    G.ix0, G.iy0 = M.Point(G, 0.3, 0.05)
    G.ix1, G.iy1 = M.Point(G, 0.7, 0.05)
    G.fx, G.fy = (G.ix0 + G.ix1) * 0.5, (G.iy0 + G.iy1) * 0.5
    G.rx, G.ry = (G.ix1 - G.ix0) * 0.5 + 10 * U, (membre == "jambe" and 92 or 80) * U

    if os then
        G.etapes = { E.incision, E.reduction, E.plaque, E.vissage, E.fermeture }
        G.yb = G.fy - G.ry * 0.05
        G.eb = (membre == "jambe" and 22 or 17) * U
        local n = 3
        local gx0, gx1 = G.fx - G.rx * 0.32, G.fx + G.rx * 0.32
        G.frags = {}
        for i = 1, n do
            local a, b = gx0 + (gx1 - gx0) * (i - 1) / n, gx0 + (gx1 - gx0) * i / n
            local cx = (a + b) * 0.5
            local hw = (b - a) * 0.5
            local f = { sx = cx, sy = G.yb, pts = {}, place = false, rot = 0 }
            -- la forme du fragment : un trapeze casse (local, angle 0)
            f.pts[1], f.pts[2] = -hw + math.Rand(-4, 4) * U, -G.eb * 1.05
            f.pts[3], f.pts[4] = hw + math.Rand(-4, 4) * U, -G.eb * 1.05
            f.pts[5], f.pts[6] = hw + math.Rand(-6, 6) * U, G.eb * 1.05
            f.pts[7], f.pts[8] = -hw + math.Rand(-6, 6) * U, G.eb * 1.05
            -- deplace dans le champ, tourne
            local an = math.Rand(0, TAU)
            f.x = clamp(cx + cos(an) * G.rx * 0.45, G.fx - G.rx * 0.75, G.fx + G.rx * 0.75)
            f.y = clamp(G.yb + sin(an) * G.ry * 0.55, G.fy - G.ry * 0.6, G.fy + G.ry * 0.6)
            f.rot = rad(math.Rand(25, 70)) * (math.random() < 0.5 and -1 or 1)
            G.frags[i] = f
        end
        G.plaque = { w = (gx1 - gx0) * 1.7, h = 16 * U, x = Z.x + Z.w - 220 * U, y = Z.y + Z.h - 80 * U,
            posee = false, porte = false }
        G.plaque.rx, G.plaque.ry = G.plaque.x, G.plaque.y
        G.trous = {}
        for i = 1, T.vis do
            local f = (i - 0.5) / T.vis
            G.trous[i] = { x = G.fx - G.plaque.w * 0.5 + G.plaque.w * f, y = G.yb, visse = false }
        end
    else
        G.etapes = { E.incision, E.hemostase, E.ligature, E.fermeture }
        -- la branche qui fuit : elle part de l'artere vers le haut
        local xj = G.fx + math.Rand(-0.35, 0.35) * G.rx
        G.jx, G.jy = xj, YArtere(G, xj)
        local an = rad(math.Rand(-118, -62))
        local l = math.Rand(95, 125) * U
        G.tx, G.ty = G.jx + cos(an) * l, G.jy + sin(an) * l
        if G.ty < YNerf(G, G.tx) + 14 * U then G.ty = YNerf(G, G.tx) + 14 * U end
    end
    G.agrafes = {}
    for k = 1, T.agrafes do
        local s = (k - 0.5) / T.agrafes
        G.agrafes[k] = { x = G.ix0 + (G.ix1 - G.ix0) * s, y = G.iy0 + (G.iy1 - G.iy0) * s, posee = false }
    end
    -- 18/12 : les compteurs suivent les reglages (ARK_MED_CHIR.Tempo) au lieu de totaux ecrits en dur
    -- (« / 7 » agrafes pour 4 posees, « / 2 » tours pour 1). Formats faits une fois par partie.
    G.fmtTours = "%d / " .. T.tours
    G.fmtVis = "VIS  %d / " .. T.vis
    G.fmtAgr = "AGRAFES  %d / " .. T.agrafes
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Incision(G) return G.ix0, G.iy0, G.ix1, G.iy1 end
function PH.Breche(G) return G.tx, G.ty end
function PH.Jonction(G) return G.jx, G.jy end
function PH.Cible(G)   -- le milieu du segment ou l'on clampe
    return G.jx + (G.tx - G.jx) * 0.48, G.jy + (G.ty - G.jy) * 0.48
end
function PH.Artere(G, x) return x, YArtere(G, x) end
function PH.Veine(G, x) return x, YVeine(G, x) end
function PH.Nerf(G, x) return x, YNerf(G, x) end
function PH.Champ(G) return G.fx, G.fy, G.rx, G.ry end
function PH.DansChamp(G, x, y)
    local dx, dy = (x - G.fx) / G.rx, (y - G.fy) / G.ry
    return dx * dx + dy * dy <= 1
end

-- ── Mise a jour ─────────────────────────────────────────────────────────────
local function Incision(p, G, dt, mx, my)
    if not G.scalpel then return end
    local U = G.U
    local d, t = DistSeg(mx, my, G.ix0, G.iy0, G.ix1, G.iy1)
    if G.clock - G.coupT > 0.6 then
        if d > T.devie * U then
            G.coupT = G.clock
            p:Warn("Vous déviez du tracé.", 0.5, 4)
            D.Gerbe(G, mx, my, 5, D.P_SANG, 120 * U, 3 * U)
            Sursaut(p, G)
        elseif G.vInst > T.scalpel_max * U and G.clock - (G.scalpelT or 0) > 0.1 then
            -- (le premier instant herite du geste d'approche : il ne compte pas)
            G.coupT = G.clock
            p:Warn("Trop vite : l'incision est irrégulière.", 0.5, 3)
        end
    end
    if d <= T.devie * U * 1.6 and t > G.coupe and t - G.coupe < 0.12 then G.coupe = t end
    if G.coupe >= 0.99 then
        G.coupe, G.scalpel = 1, nil
        Son("physics/flesh/flesh_squishy_impact_hard1.wav", 120, 0.35)
        Info(p, G, "La peau est ouverte : les écarteurs tiennent le champ.")
        G.sang = G.os and 0 or 0.55
        Suivant(p, G)
    end
end

local function Hemostase(p, G, dt, mx, my)
    if G.clampe then return end
    local U = G.U
    if G.droite and PH.DansChamp(G, mx, my) then
        G.sang = max(0, G.sang - T.aspire * dt)
        G.aspT = (G.aspT or 0) + dt
        if G.aspT > 0.35 then G.aspT = 0 Son("ambient/water/water_splash1.wav", 160, 0.12) end
    else
        G.sang = min(1, G.sang + T.remplit * dt * (0.8 + 0.4 * sin(G.clock * 7.5)))
    end
    if G.sang >= T.noye and G.clock - G.coupT > 3 then
        G.coupT = G.clock
        p:Warn("Le champ est noyé : aspirez.", 0.5, 2)
    end
end

local function Ligature(p, G, dt, mx, my)
    local L = G.lig
    if not L or not G.gauche then return end
    local U = G.U
    local cx, cy = G.clx, G.cly
    local r = Dist(mx, my, cx, cy)
    G.traceI = G.traceI % NTRACE + 1
    G.trace[G.traceI].x, G.trace[G.traceI].y = mx, my
    if L.etat == "tours" then
        if r < 12 * U or r > 90 * U then
            if L.acc ~= 0 then Info(p, G, "Le fil glisse : tournez autour de la pince, ni trop près ni trop loin.") end
            L.acc, L.a = 0, nil
            return
        end
        local a = atan2(my - cy, mx - cx)
        if L.a then
            local d = a - L.a
            while d > pi do d = d - TAU end
            while d < -pi do d = d + TAU end
            L.acc = L.acc + d
        end
        L.a = a
        if abs(L.acc) >= T.tours * TAU then
            L.etat = "serre"
            Son("physics/cardboard/cardboard_box_impact_soft1.wav", 170, 0.3)
            Info(p, G, "Le fil fait le tour : tirez pour serrer le nœud.")
        end
    elseif r >= 90 * U then
        G.lig = nil
        G.ligature = true
        Son("physics/cardboard/cardboard_box_impact_soft2.wav", 150, 0.35)
        Info(p, G, "Le nœud tient : la pince peut venir, ça ne saigne plus.")
        Suivant(p, G)
    end
end

--- La meche avance seule tant qu'on tient le clic sur le trou ; au bout,
--- la vis est posee (retour de Slayn, 12/10 : viser la profondeur etait trop
--- complexe). Le son dit encore la couche d'os traversee.
local function Forage(p, G, dt)
    local F = G.forage
    if not F then return end
    F.d = min(1, F.d + dt / T.forage)
    local couche = F.d < 0.3 and 1 or (F.d < 0.7 and 2 or 3)
    F.bip = (F.bip or 0) + dt
    if F.bip > (couche == 2 and 0.07 or 0.14) then
        F.bip = 0
        Son("buttons/blip1.wav", couche == 1 and 70 or (couche == 2 and 150 or 80), 0.12)
    end
    if F.d >= 1 then
        G.forage = nil
        F.t.visse = true
        Son("physics/metal/metal_box_impact_soft2.wav", 140, 0.35)
        local reste = 0
        for _, t in ipairs(G.trous) do if not t.visse then reste = reste + 1 end end
        Info(p, G, reste == 0 and "Toutes les vis tiennent." or "Vissée.")
        if reste == 0 then Suivant(p, G) end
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
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.chirurgie_geste.Release(p, MOUSE_LEFT) end
        if G.droite and not input.IsMouseDown(MOUSE_RIGHT) then G.droite = false end
    end
    G.vInst = G.lastX and Dist(mx, my, G.lastX, G.lastY) / max(dt, 0.001) or 0
    G.lastX, G.lastY = mx, my
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            q.vy = q.vy + 600 * G.U * dt
        end
    end
    -- la breche gicle au rythme du coeur tant qu'elle n'est pas clampee
    if not G.os and G.coupe >= 1 and not G.clampe then
        G.jetT = (G.jetT or 0) + dt
        if G.jetT > 0.12 then
            G.jetT = 0
            local f = 0.5 + 0.5 * sin(G.clock * 7.5)
            D.Emettre(G, G.tx, G.ty, math.Rand(-60, 60) * G.U, -(120 + 260 * f) * G.U, 0.5, (3 + 3 * f) * G.U, D.P_SANG)
        end
    end
    if G.trans > 0 then G.trans = G.trans - dt return end
    local sc = G.scene
    if sc == "incision" then Incision(p, G, dt, mx, my)
    elseif sc == "hemostase" then Hemostase(p, G, dt, mx, my)
    elseif sc == "ligature" then Ligature(p, G, dt, mx, my)
    elseif sc == "reduction" then
        local f = G.tenu
        if f then f.x, f.y = mx, my end
    elseif sc == "plaque" then
        local P = G.plaque
        if P.porte then P.x, P.y = mx, my end
    elseif sc == "vissage" then Forage(p, G, dt)
    elseif sc == "fermeture" then
        if G.finT and G.clock - G.finT >= 0.6 then
            p:Win(clamp(1 - 0.8 * p.Errors / max(1, p.MaxErr), 0.4, 1))
        end
    end
end

-- ── Clics ───────────────────────────────────────────────────────────────────
local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = true return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 then return end
    local sc, U = G.scene, G.U
    if sc == "incision" then
        local px = G.ix0 + (G.ix1 - G.ix0) * G.coupe
        local py = G.iy0 + (G.iy1 - G.iy0) * G.coupe
        if Dist(mx, my, px, py) <= 26 * U then
            G.scalpel, G.scalpelT = true, G.clock
        else
            Info(p, G, G.coupe > 0 and "Reprenez là où l'incision s'arrête." or "Commencez au début du tracé.")
        end
    elseif sc == "hemostase" then
        if not PH.DansChamp(G, mx, my) then return end
        if G.sang > 0.6 then
            Info(p, G, "On n'y voit rien : aspirez d'abord.")
            return
        end
        local cx, cy = PH.Cible(G)
        local dCible = DistSeg(mx, my, G.jx + (G.tx - G.jx) * 0.22, G.jy + (G.ty - G.jy) * 0.22,
            G.jx + (G.tx - G.jx) * 0.75, G.jy + (G.ty - G.jy) * 0.75)
        if dCible <= 16 * U then
            G.clampe, G.clx, G.cly = true, mx, my
            G.sang = min(G.sang, 0.3)
            Son("physics/metal/metal_box_impact_soft1.wav", 150, 0.4)
            Info(p, G, "Clampée : la fuite s'arrête.")
            Suivant(p, G)
        elseif Dist(mx, my, G.tx, G.ty) <= 16 * U then
            p:Warn("Sur la brèche même : ça saigne encore. Clampez en amont.", 0.5, 3)
        elseif abs(my - YNerf(G, mx)) <= 9 * U then
            p:Warn("Le nerf ! La pince l'écrase.", 1, 8)
            Sursaut(p, G)
        elseif abs(my - YArtere(G, mx)) <= 10 * U then
            p:Warn("L'artère principale : le membre n'est plus irrigué.", 1, 7)
        elseif abs(my - YVeine(G, mx)) <= 10 * U then
            p:Warn("La veine : ce n'est pas elle qui saigne.", 0.5, 4)
        else
            p:Warn("Rien à clamper ici.", 0.5, 3)
        end
    elseif sc == "ligature" then
        if Dist(mx, my, G.clx, G.cly) <= 90 * U then
            G.lig = { etat = "tours", acc = 0, a = nil }
        end
    elseif sc == "reduction" then
        for _, f in ipairs(G.frags) do
            if not f.place and Dist(mx, my, f.x, f.y) <= 24 * U then G.tenu = f return end
        end
    elseif sc == "plaque" then
        local P = G.plaque
        if abs(mx - P.x) <= P.w * 0.5 and abs(my - P.y) <= 20 * U then P.porte = true end
    elseif sc == "vissage" then
        if G.forage then return end
        for _, t in ipairs(G.trous) do
            if not t.visse and Dist(mx, my, t.x, t.y) <= 12 * U then
                G.forage = { t = t, d = 0 }
                return
            end
        end
    elseif sc == "fermeture" then
        for _, a in ipairs(G.agrafes) do
            if not a.posee and Dist(mx, my, a.x, a.y) <= 22 * U then
                a.posee = true
                Son("physics/metal/metal_solid_impact_soft1.wav", 170, 0.35)
                local reste = 0
                for _, b in ipairs(G.agrafes) do if not b.posee then reste = reste + 1 end end
                if reste == 0 then
                    G.finT = G.clock
                    Info(p, G, "Refermé : la chirurgie est terminée.")
                end
                return
            end
        end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = false return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = false
    local sc, U = G.scene, G.U
    if sc == "incision" then
        G.scalpel = nil
    elseif sc == "ligature" then
        if G.lig then Info(p, G, "Le fil s'est défait : refaites le tour.") end
        G.lig = nil
    elseif sc == "reduction" and G.tenu then
        local f = G.tenu
        G.tenu = nil
        f.x, f.y = p:CursorPos()   -- la ou on le lache, pas ou il etait a l'image d'avant
        if PretAPoser(G, f, f.x, f.y) then
            f.place, f.x, f.y, f.rot = true, f.sx, f.sy, 0
            Son("physics/body/body_medium_impact_soft1.wav", 150, 0.3)
            local reste = 0
            for _, q in ipairs(G.frags) do if not q.place then reste = reste + 1 end end
            Info(p, G, reste == 0 and "L'os est reconstitué." or "Un fragment en place.")
            if reste == 0 then Suivant(p, G) end
        end
    elseif sc == "plaque" and G.plaque.porte then
        local P = G.plaque
        P.porte = false
        P.x, P.y = p:CursorPos()
        if Dist(P.x, P.y, G.fx, G.yb) <= 26 * U then
            P.posee, P.x, P.y = true, G.fx, G.yb
            Son("physics/metal/metal_solid_impact_soft1.wav", 120, 0.4)
            Info(p, G, "La plaque enjambe le foyer : vissez.")
            Suivant(p, G)
        else
            P.x, P.y = P.rx, P.ry
            Info(p, G, "Centrez la plaque sur l'os, à cheval sur la fracture.")
        end
    elseif sc == "vissage" and G.forage then
        G.forage = nil
        Info(p, G, "Lâché trop tôt : tenez le clic jusqu'à ce que la vis soit posée.")
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function DessinerChamps(G)
    -- les champs operatoires bleus autour de la fenetre
    local U, Z = G.U, G.zone
    local x0, x1 = G.ix0 - 90 * U, G.ix1 + 90 * U
    local y0, y1 = G.fy - G.ry - 70 * U, G.fy + G.ry + 70 * U
    Boite(Z.x, Z.y, Z.w, y0 - Z.y, 0, CA(C2.champ, 245))
    Boite(Z.x, y1, Z.w, Z.y + Z.h - y1, 0, CA(C2.champ, 245))
    Boite(Z.x, y0, x0 - Z.x, y1 - y0, 0, CA(C2.champ2, 245))
    Boite(x1, y0, Z.x + Z.w - x1, y1 - y0, 0, CA(C2.champ2, 245))
    for k = 0, 6 do
        local x = Z.x + Z.w * k / 7
        Trait(x, Z.y, x + 40 * U, y0, 1, CA(COL.noir, 30))
    end
end

local function Fragment(G, f, a)
    local c, s = cos(f.rot), sin(f.rot)
    local P = f.pts
    local x1, y1 = f.x + P[1] * c - P[2] * s, f.y + P[1] * s + P[2] * c
    local x2, y2 = f.x + P[3] * c - P[4] * s, f.y + P[3] * s + P[4] * c
    local x3, y3 = f.x + P[5] * c - P[6] * s, f.y + P[5] * s + P[6] * c
    local x4, y4 = f.x + P[7] * c - P[8] * s, f.y + P[7] * s + P[8] * c
    Quad(x1, y1, x2, y2, x3, y3, x4, y4, CA(C2.os, a))
    Trait(x1, y1, x2, y2, max(1, 2 * G.U), CA(C2.os2, a))
    Trait(x4, y4, x3, y3, max(1, 2 * G.U), CA(C2.os2, a))
end

local function DessinerChampOuvert(p, G, sx, sy)
    local U = G.U
    local fx, fy = G.fx + sx, G.fy + sy
    -- l'ouverture, les berges, le muscle et ses fibres
    Boite(fx - G.rx - 8 * U, fy - G.ry - 8 * U, (G.rx + 8 * U) * 2, (G.ry + 8 * U) * 2, G.ry + 8 * U, CA(C2.fascia, 255))
    Boite(fx - G.rx, fy - G.ry, G.rx * 2, G.ry * 2, G.ry, CA(C2.muscle, 255))
    for k = -5, 5 do
        local y = fy + k * G.ry * 0.16
        Trait(fx - G.rx * 0.85, y, fx + G.rx * 0.85, y + 4 * U, max(1, 1.5 * U), CA(C2.muscle2, 120))
    end
    -- les structures
    local px, pyA, pyV, pyN
    for i = 0, 24 do
        local x = fx - G.rx * 0.88 + G.rx * 1.76 * i / 24
        local ya, yv, yn = YArtere(G, x - sx) + sy, YVeine(G, x - sx) + sy, YNerf(G, x - sx) + sy
        if px then
            Trait(px, pyV, x, yv, 14 * U, CA(C2.veine, 230))
            local pul = 1 + 0.12 * sin(G.clock * 7.5)
            Trait(px, pyA, x, ya, 12 * U * pul, CA(C2.artere, 240))
            Trait(px, pyA - 3 * U, x, ya - 3 * U, 2 * U, CA(COL.blanc, 70))
            Trait(px, pyN, x, yn, 7 * U, CA(C2.nerf, 230))
        end
        px, pyA, pyV, pyN = x, ya, yv, yn
    end
    if G.os then
        -- l'os, ses fragments a leur place ou eparpilles
        local gx0, gx1 = G.fx - G.rx * 0.32 + sx, G.fx + G.rx * 0.32 + sx
        Boite(fx - G.rx * 0.9, G.yb + sy - G.eb, gx0 - (fx - G.rx * 0.9), G.eb * 2, G.eb, CA(C2.os, 255))
        Boite(gx1, G.yb + sy - G.eb, fx + G.rx * 0.9 - gx1, G.eb * 2, G.eb, CA(C2.os, 255))
        if G.scene == "reduction" then
            -- les places vides ; celle du fragment tenu passe au vert quand il
            -- est assez pres pour s'y emboiter
            for _, f in ipairs(G.frags) do
                if not f.place then
                    local col, ep = COL.accent, 1.5
                    if G.tenu == f and PretAPoser(G, f, f.x, f.y) then col, ep = COL.vert, 3 end
                    RNDX.DrawOutlined(4 * U, f.sx - (gx1 - gx0) / (#G.frags * 2) + sx, f.sy - G.eb + sy, (gx1 - gx0) / #G.frags,
                        G.eb * 2, CA(col, 200), max(1, ep * U))
                end
            end
        end
        for _, f in ipairs(G.frags) do if f.place or f ~= G.tenu then Fragment(G, f, 255) end end
        local P = G.plaque
        if P.posee then
            Boite(P.x - P.w * 0.5 + sx, P.y - P.h * 0.5 + sy, P.w, P.h, 6 * U, CA(C2.titane, 255))
            for _, t in ipairs(G.trous) do
                Rond(t.x + sx, t.y + sy, 6 * U, CA(t.visse and C2.acier or COL.noir, 255))
                if t.visse then
                    Trait(t.x - 4 * U + sx, t.y + sy, t.x + 4 * U + sx, t.y + sy, 2 * U, CA(C2.acier2, 255))
                elseif G.forage and G.forage.t == t then
                    Arc(t.x + sx, t.y + sy, 16 * U, 4 * U, -pi * 0.5, -pi * 0.5 + TAU * G.forage.d, CA(COL.vert, 240))
                elseif G.scene == "vissage" then
                    Cercle(t.x + sx, t.y + sy, (11 + 2 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
                end
            end
        end
    else
        -- la branche, sa breche, la pince et le fil
        Trait(G.jx + sx, G.jy + sy, G.tx + sx, G.ty + sy, 7 * U, CA(C2.artere, 240))
        if not G.clampe then
            Rond(G.tx + sx, G.ty + sy, 6 * U, CA(C2.sang, 255))
        end
        if G.clampe then
            local x, y = G.clx + sx, G.cly + sy
            if not G.ligature then
                Trait(x - 40 * U, y - 60 * U, x, y, 5 * U, CA(C2.acier, 255))
                Trait(x - 52 * U, y - 52 * U, x, y, 5 * U, CA(C2.acier2, 255))
                Cercle(x - 48 * U, y - 64 * U, 9 * U, 3 * U, CA(C2.acier, 255))
            end
            if G.ligature then
                Cercle(x, y, 7 * U, 3 * U, CA(C2.fil, 255))
                Trait(x + 6 * U, y, x + 22 * U, y - 10 * U, 2 * U, CA(C2.fil, 255))
                Trait(x + 6 * U, y, x + 22 * U, y + 8 * U, 2 * U, CA(C2.fil, 255))
            end
        end
        -- le sang qui remplit le champ
        if G.sang > 0.01 then
            Boite(fx - G.rx, fy - G.ry, G.rx * 2, G.ry * 2, G.ry, CA(C2.sang, 250 * min(1, G.sang * 1.25)))
            Tache(fx - G.rx * 0.3, fy - G.ry * 0.3, G.ry * 0.6, COL.blanc, 25 * G.sang)
        end
    end
end

local function DessinerFil(G)
    local L = G.lig
    if not L then return end
    local U = G.U
    local px, py
    for k = 1, NTRACE do
        local q = G.trace[(G.traceI + k - 1) % NTRACE + 1]
        if q.x ~= 0 and px then Trait(px, py, q.x, q.y, 2 * U, CA(C2.fil, 60 + 180 * k / NTRACE)) end
        if q.x ~= 0 then px, py = q.x, q.y end
    end
    Arc(G.clx, G.cly, 30 * U, 5 * U, -pi * 0.5, -pi * 0.5 + min(TAU, abs(L.acc) / T.tours), CA(COL.vert, 220))
end

local function DessinerPanneau(p, G)
    local P, U = G.panneau, G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("INTERVENTION", F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, P.x + 16 * U, P.y + 30 * U, CA(COL.texte, 255))
    SimpleText(G.membre == "jambe" and "JAMBE" or "BRAS", F_SMALL, P.x + P.w - 16 * U, P.y + 10 * U, CA(COL.dim, 230), TA_R)
    SimpleText(G.dort and "Patient anesthésié" or "Patient CONSCIENT", F_SMALL, P.x + 16 * U, P.y + 70 * U,
        CA(G.dort and COL.vert or COL.rouge, 230))
    local y, sc = P.y + 120 * U, G.scene
    if sc == "incision" then
        SimpleText("INCISION", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * G.coupe, 18 * U, 6 * U, CA(COL.accent, 230))
    elseif sc == "hemostase" then
        SimpleText("SANG DANS LE CHAMP", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * G.sang, 18 * U, 6 * U, CA(G.sang > 0.6 and COL.rouge or C2.sang, 230))
        SimpleText(G.droite and "ASPIRATION" or "clic droit : aspirer", F_SMALL, P.x + 16 * U, y + 52 * U,
            CA(G.droite and COL.vert or COL.dim, 230))
    elseif sc == "ligature" then
        local L = G.lig
        SimpleText("TOURS DE FIL", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        SimpleText(Txt(G, "tours", L and floor(abs(L.acc) / TAU) or 0, G.fmtTours), F_SUB, P.x + 16 * U, y + 22 * U, CA(COL.texte, 240))
    elseif sc == "reduction" then
        local n = 0
        for _, f in ipairs(G.frags) do if f.place then n = n + 1 end end
        SimpleText("FRAGMENTS EN PLACE", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        for k, f in ipairs(G.frags) do
            Rond(P.x + 30 * U + (k - 1) * 40 * U, y + 40 * U, 13 * U, CA(f.place and COL.vert or COL.noir, f.place and 220 or 150))
        end
    elseif sc == "vissage" then
        SimpleText("LA MÈCHE", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        local bx, by, bw = P.x + 16 * U, y + 26 * U, P.w - 32 * U
        local d = G.forage and G.forage.d or 0
        Boite(bx, by, bw, 18 * U, 6 * U, CA(COL.noir, 180))
        Boite(bx, by, bw * d, 18 * U, 6 * U, CA(COL.vert, 230))
        local n = 0
        for _, t in ipairs(G.trous) do if t.visse then n = n + 1 end end
        SimpleText(Txt(G, "vis", n, G.fmtVis), F_SUB, P.x + 16 * U, y + 60 * U, CA(COL.texte, 240))
    elseif sc == "fermeture" then
        local n = 0
        for _, a in ipairs(G.agrafes) do if a.posee then n = n + 1 end end
        SimpleText(Txt(G, "agr", n, G.fmtAgr), F_SUB, P.x + 16 * U, y, CA(COL.texte, 240))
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
    local mx, my = p:CursorPos()
    local U, Z = G.U, G.zone
    local jolt = clamp(1 - (G.clock - G.sursaut) / 0.3, 0, 1)
    local sx, sy = ox, oy - jolt * 10 * U

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    Lueur(G.fx, G.fy, 700 * U, CA(COL.lampe, 30))
    M.Dessiner(G, sx, sy)
    -- la peau badigeonnee autour du trace
    Tache(G.fx + sx, G.fy + sy, G.rx * 1.25, COL.iode, 70)
    if G.coupe < 1 then
        -- le trace, et ce qui est deja coupe
        local n = 16
        for k = 0, n - 1 do
            if k % 2 == 0 then
                local a, b = k / n, (k + 1) / n
                Trait(G.ix0 + (G.ix1 - G.ix0) * a + sx, G.iy0 + (G.iy1 - G.iy0) * a + sy,
                    G.ix0 + (G.ix1 - G.ix0) * b + sx, G.iy0 + (G.iy1 - G.iy0) * b + sy, 2 * U, CA(COL.feutre, 220))
            end
        end
        local cx, cy = G.ix0 + (G.ix1 - G.ix0) * G.coupe, G.iy0 + (G.iy1 - G.iy0) * G.coupe
        if G.coupe > 0 then
            Trait(G.ix0 + sx, G.iy0 + sy, cx + sx, cy + sy, 4 * U, CA(C2.sang, 240))
        end
        if not G.scalpel then Cercle(cx + sx, cy + sy, (22 + 3 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200)) end
    else
        DessinerChamps(G)
        DessinerChampOuvert(p, G, sx, sy)
        -- les ecarteurs
        for s = -1, 1, 2 do
            local y = G.fy + s * (G.ry + 6 * U) + sy
            Boite(G.fx - 60 * U + sx, y - 6 * U, 120 * U, 12 * U, 4 * U, CA(C2.acier, 255))
            Trait(G.fx + sx, y, G.fx + sx, y + s * 120 * U, 8 * U, CA(C2.acier2, 255))
        end
        if G.scene == "fermeture" or G.finT then
            Boite(G.fx - G.rx + sx, G.fy - G.ry * 0.25 + sy, G.rx * 2, G.ry * 0.5, G.ry * 0.25, CA(G.peau, 255))
            Trait(G.ix0 + sx, G.iy0 + sy, G.ix1 + sx, G.iy1 + sy, 4 * U, CA(C2.sang, 230))
            for _, a in ipairs(G.agrafes) do
                if a.posee then
                    Trait(a.x - 3 * U + sx, a.y - 10 * U + sy, a.x - 3 * U + sx, a.y + 10 * U + sy, 3 * U, CA(C2.acier, 255))
                    Trait(a.x + 3 * U + sx, a.y - 10 * U + sy, a.x + 3 * U + sx, a.y + 10 * U + sy, 3 * U, CA(C2.acier, 255))
                    Trait(a.x - 3 * U + sx, a.y - 10 * U + sy, a.x + 3 * U + sx, a.y - 10 * U + sy, 3 * U, CA(C2.acier, 255))
                else
                    Cercle(a.x + sx, a.y + sy, (12 + 2 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
                end
            end
        end
    end
    if G.tenu then Fragment(G, G.tenu, 255) end
    local P = G.plaque
    if P and not P.posee and G.scene == "plaque" then
        Boite(P.x - P.w * 0.5, P.y - P.h * 0.5, P.w, P.h, 6 * U, CA(C2.titane, 255))
        for _, t in ipairs(G.trous) do Rond(P.x - G.fx + t.x, P.y, 5 * U, CA(COL.noir, 255)) end
    end
    DessinerFil(G)
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Rond(q.x, q.y, q.taille * (0.5 + 0.5 * f), CA(C2.sang, 230 * f))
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
    if sc == "incision" then
        Trait(mx, my, mx + 22 * U, my - 22 * U, 3 * U, CA(C2.acier, 255))
        Trait(mx + 22 * U, my - 22 * U, mx + 90 * U, my - 90 * U, 9 * U, CA(C2.acier2, 255))
        return
    elseif sc == "hemostase" and G.droite then
        Trait(mx, my, mx + 110 * U, my - 70 * U, 10 * U, CA(C2.acier, 240))
        Rond(mx, my, 6 * U, CA(COL.noir, 230))
        return
    elseif sc == "vissage" then
        Trait(mx, my, mx, my - 70 * U, 4 * U, CA(C2.acier, 255))
        Boite(mx - 18 * U, my - 130 * U, 36 * U, 60 * U, 8 * U, CA(C2.acier2, 255))
        return
    end
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

Inscrire("chirurgie_geste", {
    name = "CHIRURGIE",
    hint = "",
    limit = 220, maxErr = 4,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

