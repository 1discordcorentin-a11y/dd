-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_crane.lua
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
--  ARK_MEDICAL — LES GESTES DE LA TETE (minijeu « crane_geste »)
--
--  Selon la blessure :
--
--    traumatisme cranien  le cuir chevelu rase, le repere de l'hematome.
--                         L'incision ; puis le vilebrequin : on TOURNE la
--                         souris autour du repere, chaque tour creuse (table
--                         externe, diploe, table interne : le son change) ;
--                         la table franchie, on s'arrete avant la dure-mere.
--                         Au microscope, on aspire les caillots sans insister
--                         sur la dure-mere a nu. Les agrafes.
--    lesion oculaire      l'oeil en gros plan. Le blepharostat ouvre les
--                         paupieres ; la fluoresceine fait briller la lesion ;
--                         sous la lampe a fente (clic droit), l'aiguille tenue
--                         sur le corps etranger, puis sur l'anneau de rouille ;
--                         jamais dans l'axe visuel. Un patient eveille bouge
--                         l'oeil et cligne. Pommade, pansement.
--
--  Les chiffres vivent dans ARK_MED_CRANE (sh_medical_crane), les
--  primitives dans ARK_MED_DESSIN.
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
local sin, cos, pi, clamp, atan2 = math.sin, math.cos, math.pi, math.Clamp, math.atan2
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

local C2 = {
    cheveux = Color(34, 26, 22),  os = Color(232, 224, 204),   os2 = Color(186, 170, 140),
    caillot = Color(70, 6, 12),   dure = Color(206, 150, 150), sang = Color(120, 8, 16),
    acier = Color(196, 204, 212), acier2 = Color(110, 118, 126), sclere = Color(244, 240, 236),
    vaisseau = Color(206, 70, 70), pupille = Color(8, 8, 10),  fluo = Color(150, 255, 90),
    rouille = Color(150, 80, 30), corps = Color(40, 34, 30),   pommade = Color(255, 255, 220),
    pansement = Color(236, 232, 222), feutre = Color(120, 60, 170),
}
local IRIS = { Color(92, 58, 34), Color(120, 96, 52), Color(70, 110, 160), Color(80, 120, 80), Color(110, 118, 126) }

local E = {
    incision = { scene = "incision", court = "INCISION", titre = "INCISER LE CUIR CHEVELU",
        hint = "Le scalpel au début du tracé, clic maintenu, suivez-le jusqu'au bout." },
    trepan = { scene = "trepan", court = "TRÉPAN", titre = "LA TRÉPANATION",
        hint = "Clic maintenu et TOURNEZ autour du repère : le vilebrequin creuse. La table interne franchie, arrêtez." },
    evacuation = { scene = "evacuation", court = "HÉMATOME", titre = "ÉVACUER L'HÉMATOME",
        hint = "Clic droit maintenu : l'aspiration. Passez sur chaque caillot, n'insistez pas sur la dure-mère." },
    fermeture = { scene = "fermeture", court = "FERMETURE", titre = "LA FERMETURE",
        hint = "Une agrafe à chaque repère." },
    blepharo = { scene = "blepharo", court = "BLÉPHAROSTAT", titre = "OUVRIR L'ŒIL",
        hint = "Posez le blépharostat sur l'œil : il tient les paupières ouvertes." },
    fluo = { scene = "fluo", court = "FLUORESCÉINE", titre = "LA FLUORESCÉINE",
        hint = "Deux gouttes sur l'œil : la lésion de la cornée va briller." },
    retrait = { scene = "retrait", court = "RETRAIT", titre = "RETIRER LE CORPS ÉTRANGER",
        hint = "Clic droit : la lampe à fente. Tenez l'aiguille sur le corps étranger, puis sur l'anneau de rouille. Jamais dans l'axe." },
    pansement = { scene = "pansement", court = "PANSEMENT", titre = "POMMADE ET PANSEMENT",
        hint = "Une touche de pommade sur l'œil, puis le pansement occlusif." },
}
local NUMS = { "1", "2", "3", "4" }

local T
local PH = {}

-- cl_medical_minigames (le cadre, et sa fonction Register) se charge APRES
-- ce fichier : on s'inscrit directement dans sa table, comme la chirurgie de
-- l'oeil. Le cadre garde ce qui y est deja (Games = Games or {}).
local function Inscrire(id, def)
    def.id = id
    ARK_MED_MG.Games[id] = def
end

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

local function Sursaut(p, G)
    if G.dort then return end
    G.sursaut = G.clock
    p.Shake = max(p.Shake or 0, 9 * G.U)
end

local function DistSeg(px, py, x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    local l2 = dx * dx + dy * dy
    local t = l2 > 0 and clamp(((px - x1) * dx + (py - y1) * dy) / l2, 0, 1) or 0
    return Dist(px, py, x1 + dx * t, y1 + dy * t), t
end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    local X = ARK_MED_CRANE
    T = X and X.Tempo
    if not (T and D and BR) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        nom = isstring(cfg.inj) and cfg.inj or "TÊTE", variante = X.Variante(cfg),
        dort = cfg.dort == true, sursaut = -9, vInst = 0, lastX = nil, lastY = nil, coupT = -9,
        peau = BR.PEAU_DEFAUT,
    }
    p.G = G
    for k = 1, 90 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    local function X0(v) return G.cx + v * U end
    local function Y0(v) return G.oy + v * U end
    G.zone = { x = X0(-930), y = Y0(150), w = 1310 * U, h = 720 * U }
    G.panneau = { x = X0(410), y = Y0(150), w = 480 * U, h = 720 * U }
    G.plateau = { x = X0(-930), y = Y0(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone

    if G.variante == "trepan" then
        G.etapes = { E.incision, E.trepan, E.evacuation, E.fermeture }
        G.hx, G.hy, G.hrx, G.hry = Z.x + 520 * U, Z.y + 360 * U, 330 * U, 300 * U
        G.sx = G.hx + math.Rand(-90, 90) * U
        G.sy = G.hy + math.Rand(-70, 70) * U
        G.ix0, G.iy0 = G.sx, G.sy - 90 * U
        G.ix1, G.iy1 = G.sx, G.sy + 90 * U
        G.coupe, G.prof, G.tourne = 0, 0, nil
        G.poils = {}
        for k = 1, 260 do
            local a, r = math.Rand(0, TAU), sqrt(math.random()) * 0.95
            G.poils[k] = { G.hx + cos(a) * r * 230 * U, G.hy + sin(a) * r * 200 * U }
        end
        -- les caillots, au microscope (coordonnees du champ grossi)
        G.mic = { x = Z.x + Z.w * 0.4, y = Z.y + Z.h * 0.5, r = 230 * U }
        G.caillots = {}
        for i = 1, math.random(3, 4) do
            local a, r = math.Rand(0, TAU), math.Rand(0.15, 0.75) * G.mic.r
            G.caillots[i] = { x = G.mic.x + cos(a) * r, y = G.mic.y + sin(a) * r, t = math.Rand(18, 30) * U, expo = 0, parti = false }
        end
        G.agrafes = {}
        for k = 1, 3 do
            local s = (k - 0.5) / 3
            G.agrafes[k] = { x = G.ix0 + (G.ix1 - G.ix0) * s, y = G.iy0 + (G.iy1 - G.iy0) * s, posee = false }
        end
    else
        G.etapes = { E.blepharo, E.fluo, E.retrait, E.pansement }
        G.ex, G.ey, G.erx, G.ery = Z.x + 560 * U, Z.y + 360 * U, 300 * U, 170 * U
        G.ri, G.rp = 115 * U, 42 * U
        G.iris = IRIS[math.random(#IRIS)]
        G.ouvert = G.dort and 0.15 or 0.55
        G.cligne = -9
        G.prochainCligne = math.Rand(2, 4)
        -- le corps etranger : sur la cornee, hors de l'axe visuel
        local a, r = math.Rand(0, TAU), math.Rand(0.45, 0.85) * G.ri
        G.cex, G.cey = cos(a) * r, sin(a) * r * 0.85
        G.vaisseaux = {}
        for k = 1, 16 do
            local s = k % 2 == 0 and 1 or -1
            local x0 = s * math.Rand(0.55, 0.95) * G.erx
            local y0 = math.Rand(-0.6, 0.6) * G.ery
            G.vaisseaux[k] = { x0, y0, x0 - s * math.Rand(40, 90) * U, y0 + math.Rand(-20, 20) * U }
        end
        G.gouttes, G.fluoT = 0, nil
        G.blepha = { x = Z.x + 140 * U, y = Z.y + Z.h - 90 * U, pose = false, porte = false }
        G.blepha.rx, G.blepha.ry = G.blepha.x, G.blepha.y
        G.patch = { x = Z.x + Z.w - 160 * U, y = Z.y + Z.h - 100 * U, pose = false, porte = false }
        G.patch.rx, G.patch.ry = G.patch.x, G.patch.y
        G.etat = "corps"   -- corps -> rouille -> propre
        G.tenue = 0
    end
    Avancer(p, G, 1)
end

-- ── L'oeil bouge (patient eveille) ──────────────────────────────────────────
local function Derive(G)
    if G.dort then return 0, 0 end
    local t, U = G.clock, G.U
    return 14 * U * (sin(t * 0.9) + 0.5 * sin(t * 2.3)), 7 * U * sin(t * 1.3 + 1)
end
local function Oeil(G)
    local dx, dy = Derive(G)
    return G.ex + dx, G.ey + dy
end
local function Corps(G)
    local x, y = Oeil(G)
    return x + G.cex, y + G.cey
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Incision(G) return G.ix0, G.iy0, G.ix1, G.iy1 end
function PH.Site(G) return G.sx, G.sy end
function PH.Caillot(G, i) local c = G.caillots[i] return c.x, c.y end
function PH.Oeil(G) return Oeil(G) end
function PH.Corps(G) return Corps(G) end
function PH.Blepha(G) return G.blepha.x, G.blepha.y end
function PH.Patch(G) return G.patch.x, G.patch.y end

-- ── Mise a jour ─────────────────────────────────────────────────────────────
local function Incision(p, G, mx, my)
    if not G.scalpel then return end
    local U = G.U
    local d, t = DistSeg(mx, my, G.ix0, G.iy0, G.ix1, G.iy1)
    if G.clock - G.coupT > 0.6 then
        if d > T.devie * U then
            G.coupT = G.clock
            p:Warn("Vous déviez du tracé.", 0.5, 4)
            Sursaut(p, G)
        elseif G.vInst > T.scalpel_max * U and G.clock - (G.scalpelT or 0) > 0.1 then
            G.coupT = G.clock
            p:Warn("Trop vite : l'incision est irrégulière.", 0.5, 3)
        end
    end
    if d <= T.devie * U * 1.6 and t > G.coupe and t - G.coupe < 0.15 then G.coupe = t end
    if G.coupe >= 0.99 then
        G.coupe, G.scalpel = 1, nil
        Son("physics/flesh/flesh_squishy_impact_hard1.wav", 120, 0.35)
        Info(p, G, "Le cuir chevelu est ouvert : l'os est à nu.")
        Suivant(p, G)
    end
end

local function Trepan(p, G, dt, mx, my)
    local Tr = G.tourne
    if not Tr or not G.gauche then return end
    local U = G.U
    local r = Dist(mx, my, G.sx, G.sy)
    if r < 40 * U or r > 150 * U then
        if not Tr.dit then
            Tr.dit = true
            Info(p, G, "Tournez autour du repère : ni trop près, ni trop loin.")
        end
        Tr.a = nil
        return
    end
    Tr.dit = false
    local a = atan2(my - G.sy, mx - G.sx)
    if Tr.a then
        local d = a - Tr.a
        while d > pi do d = d - TAU end
        while d < -pi do d = d + TAU end
        local avant = G.prof
        G.prof = G.prof + abs(d) / (TAU * T.tours)
        Tr.w = Tr.w + (abs(d) / max(dt, 0.001) - Tr.w) * min(1, dt * 6)
        if Tr.w > T.tours_max * TAU and G.clock - G.coupT > 1.5 then
            G.coupT = G.clock
            p:Warn("Trop vite : l'os chauffe.", 0.5, 3)
        end
        -- le son de la meche, couche par couche
        local q0, q1 = floor(avant * 16), floor(G.prof * 16)
        if q1 > q0 then
            local couche = G.prof < 0.35 and 70 or (G.prof < 0.65 and 140 or (G.prof < T.table_int and 80 or 190))
            Son("physics/concrete/concrete_scrape_smooth1.wav", couche, 0.18)
            D.Emettre(G, G.sx + math.Rand(-20, 20) * U, G.sy, math.Rand(-80, 80) * U, -math.Rand(60, 140) * U, 0.7, 3 * U, D.P_POUSS)
        end
        if avant < T.table_int and G.prof >= T.table_int then
            Son("physics/body/body_medium_break3.wav", 140, 0.4)
            Info(p, G, "Ça cède : la table interne est franchie. Arrêtez.")
        end
        if G.prof >= T.dure_mere then
            G.tourne = nil
            G.prof = T.dure_mere
            p:Warn("Vous touchez la dure-mère !", 1, 8)
            Sursaut(p, G)
            Suivant(p, G)
        end
    end
    Tr.a = a
end

local function Evacuation(p, G, dt, mx, my)
    if not G.droite then G.aspire = 0 return end
    local U, M0 = G.U, G.mic
    if Dist(mx, my, M0.x, M0.y) > M0.r then return end
    local touche = false
    for _, c in ipairs(G.caillots) do
        if not c.parti and Dist(mx, my, c.x, c.y) <= c.t + 14 * U then
            touche = true
            c.expo = c.expo + dt
            if c.expo >= T.caillot then
                c.parti = true
                Son("ambient/water/water_splash2.wav", 170, 0.15)
            end
        end
    end
    if touche then G.aspire = 0 else G.aspire = (G.aspire or 0) + dt end
    if G.aspire > 1.0 and G.clock - G.coupT > 2 then
        G.coupT = G.clock
        p:Warn("Doucement : la dure-mère est à nu, l'aspiration la blesse.", 0.5, 3)
    end
    local reste = 0
    for _, c in ipairs(G.caillots) do if not c.parti then reste = reste + 1 end end
    G.reste = reste
    if reste == 0 then
        Info(p, G, "L'hématome est évacué : le cerveau bat de nouveau.")
        Suivant(p, G)
    end
end

local function Retrait(p, G, dt, mx, my)
    if not G.aiguille then return end
    local U = G.U
    local cx, cy = Corps(G)
    if Dist(mx, my, cx, cy) > 16 * U then
        G.aiguille = nil
        G.tenue = 0
        Info(p, G, "L'aiguille a glissé : suivez l'œil.")
        return
    end
    G.tenue = G.tenue + dt
    local besoin = G.etat == "corps" and T.aiguille or T.rouille
    if G.tenue >= besoin then
        G.aiguille, G.tenue = nil, 0
        if G.etat == "corps" then
            G.etat = "rouille"
            Son("physics/metal/metal_solid_impact_soft1.wav", 190, 0.3)
            Info(p, G, "Le corps étranger est sorti. Reste l'anneau de rouille.")
        else
            G.etat = "propre"
            Son("buttons/button14.wav", 130, 0.35)
            Info(p, G, "La cornée est propre.")
            Suivant(p, G)
        end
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
        if c then G.peau = c end
    end
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.crane_geste.Release(p, MOUSE_LEFT) end
        if G.droite and not input.IsMouseDown(MOUSE_RIGHT) then G.droite = false end
    end
    G.vInst = G.lastX and Dist(mx, my, G.lastX, G.lastY) / max(dt, 0.001) or 0
    G.lastX, G.lastY = mx, my
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            q.vy = q.vy + 400 * G.U * dt
        end
    end
    -- l'oeil d'un patient eveille cligne tant qu'aucun blepharostat ne le tient
    if G.variante == "oeil" then
        if G.blepha.pose then
            G.ouvert = min(1, G.ouvert + dt * 3)
        elseif not G.dort and G.clock >= G.prochainCligne then
            G.cligne = G.clock
            G.prochainCligne = G.clock + math.Rand(2.5, 4.5)
        end
    end
    if G.trans > 0 then G.trans = G.trans - dt return end
    local sc = G.scene
    if sc == "incision" then Incision(p, G, mx, my)
    elseif sc == "trepan" then Trepan(p, G, dt, mx, my)
    elseif sc == "evacuation" then Evacuation(p, G, dt, mx, my)
    elseif sc == "blepharo" then
        if G.blepha.porte then G.blepha.x, G.blepha.y = mx, my end
    elseif sc == "fluo" then
        if G.fluoT and G.clock - G.fluoT >= 0.6 then
            G.fluoT = nil
            Info(p, G, "La lésion brille : le corps étranger est au milieu.")
            Suivant(p, G)
        end
    elseif sc == "retrait" then Retrait(p, G, dt, mx, my)
    elseif sc == "pansement" then
        if G.patch.porte then G.patch.x, G.patch.y = mx, my end
    end
    if G.finT and G.clock - G.finT >= 0.6 then
        p:Win(clamp(1 - 0.8 * p.Errors / max(1, p.MaxErr), 0.4, 1))
    end
end

-- ── Clics ───────────────────────────────────────────────────────────────────
local function DansOeil(G, x, y)
    local ox, oy = Oeil(G)
    local dx, dy = (x - ox) / G.erx, (y - oy) / (G.ery * max(0.2, G.ouvert))
    return dx * dx + dy * dy <= 1
end

local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = true return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 or G.finT then return end
    local sc, U = G.scene, G.U
    if sc == "incision" then
        local px = G.ix0 + (G.ix1 - G.ix0) * G.coupe
        local py = G.iy0 + (G.iy1 - G.iy0) * G.coupe
        if Dist(mx, my, px, py) <= 26 * U then
            G.scalpel, G.scalpelT = true, G.clock
        else
            Info(p, G, G.coupe > 0 and "Reprenez là où l'incision s'arrête." or "Commencez au début du tracé.")
        end
    elseif sc == "trepan" then
        G.tourne = { a = nil, w = 0, dit = false }
    elseif sc == "fermeture" then
        for _, a in ipairs(G.agrafes) do
            if not a.posee and Dist(mx, my, a.x, a.y) <= 22 * U then
                a.posee = true
                Son("physics/metal/metal_solid_impact_soft1.wav", 170, 0.35)
                local reste = 0
                for _, b in ipairs(G.agrafes) do if not b.posee then reste = reste + 1 end end
                if reste == 0 then
                    G.finT = G.clock
                    Info(p, G, "Refermé : la pression est retombée.")
                end
                return
            end
        end
    elseif sc == "blepharo" then
        local B = G.blepha
        if Dist(mx, my, B.x, B.y) <= 40 * U then B.porte = true end
    elseif sc == "fluo" then
        if G.fluoT then return end
        if DansOeil(G, mx, my) and G.clock - (G.cligne or -9) > 0.2 then
            G.gouttes = G.gouttes + 1
            Son("ambient/water/drip3.wav", 130, 0.4)
            if G.gouttes >= 2 then G.fluoT = G.clock end
        else
            Info(p, G, "Sur l'œil, entre les paupières.")
        end
    elseif sc == "retrait" then
        if G.aiguille then return end
        local cx, cy = Corps(G)
        local ox, oy = Oeil(G)
        if Dist(mx, my, cx, cy) <= 16 * U then
            G.aiguille, G.tenue = true, 0
        elseif Dist(mx, my, ox, oy) <= G.rp then
            p:Warn("L'axe visuel ! Une cicatrice ici, et il ne verra plus net.", 1, 6)
            Sursaut(p, G)
        elseif Dist(mx, my, ox, oy) <= G.ri then
            p:Warn("Vous rayez la cornée.", 0.5, 4)
            Sursaut(p, G)
        else
            Info(p, G, "Sur la cornée, là où la fluorescéine brille.")
        end
    elseif sc == "pansement" then
        if not G.pommade then
            if DansOeil(G, mx, my) then
                G.pommade = true
                Son("ambient/water/drip2.wav", 90, 0.3)
                Info(p, G, "Pommade posée : le pansement, maintenant.")
            end
            return
        end
        local P = G.patch
        if Dist(mx, my, P.x, P.y) <= 60 * U then P.porte = true end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = false return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = false
    local sc, U = G.scene, G.U
    local mx, my = p:CursorPos()
    if sc == "incision" then
        G.scalpel = nil
    elseif sc == "trepan" then
        G.tourne = nil
        if G.prof >= T.table_int then
            Info(p, G, "Le trou est fait : l'hématome apparaît.")
            Suivant(p, G)
        end
    elseif sc == "blepharo" and G.blepha.porte then
        local B = G.blepha
        B.porte = false
        local ox, oy = Oeil(G)
        if Dist(mx, my, ox, oy) <= 40 * U then
            B.pose = true
            Son("physics/metal/metal_box_impact_soft1.wav", 170, 0.3)
            Info(p, G, "Les paupières sont tenues.")
            Suivant(p, G)
        else
            B.x, B.y = B.rx, B.ry
            Info(p, G, "Posez-le au milieu de l'œil.")
        end
    elseif sc == "retrait" and G.aiguille then
        G.aiguille, G.tenue = nil, 0
        Info(p, G, "Relâché trop tôt : reprenez.")
    elseif sc == "pansement" and G.patch.porte then
        local P = G.patch
        P.porte = false
        local ox, oy = Oeil(G)
        if Dist(mx, my, ox, oy) <= 50 * U then
            P.pose, P.x, P.y = true, ox, oy
            G.finT = G.clock
            Son("physics/cardboard/cardboard_box_impact_soft2.wav", 130, 0.3)
            Info(p, G, "L'œil est protégé.")
        else
            P.x, P.y = P.rx, P.ry
            Info(p, G, "Le pansement doit couvrir l'œil.")
        end
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function DessinerCrane(p, G, sx, sy)
    local U = G.U
    local hx, hy = G.hx + sx, G.hy + sy
    Boite(hx - G.hrx - 20 * U, hy - G.hry - 20 * U, (G.hrx + 20 * U) * 2, (G.hry + 20 * U) * 2, G.hry, CA(C2.cheveux, 255))
    Boite(hx - 240 * U, hy - 210 * U, 480 * U, 420 * U, 200 * U, CA(G.peau, 255))
    Tache(hx - 60 * U, hy - 60 * U, 180 * U, COL.blanc, 25)
    for _, q in ipairs(G.poils) do
        surface.SetDrawColor(CA(C2.cheveux, 70))
        surface.DrawRect(q[1] + sx, q[2] + sy, max(1, 1.4 * U), max(1, 1.4 * U))
    end
    Tache(G.sx + sx, G.sy + sy, 120 * U, COL.iode, 80)
    if G.coupe < 1 then
        -- le repere de l'hematome, le trace
        Trait(G.sx - 14 * U + sx, G.sy + sy, G.sx + 14 * U + sx, G.sy + sy, 3 * U, CA(C2.feutre, 220))
        for k = 0, 11 do
            if k % 2 == 0 then
                local a, b = k / 12, (k + 1) / 12
                Trait(G.ix0 + sx, G.iy0 + (G.iy1 - G.iy0) * a + sy, G.ix1 + sx, G.iy0 + (G.iy1 - G.iy0) * b + sy, 2 * U, CA(C2.feutre, 220))
            end
        end
        local cy = G.iy0 + (G.iy1 - G.iy0) * G.coupe
        if G.coupe > 0 then Trait(G.ix0 + sx, G.iy0 + sy, G.ix0 + sx, cy + sy, 4 * U, CA(C2.sang, 240)) end
        if not G.scalpel then Cercle(G.ix0 + sx, cy + sy, (22 + 3 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200)) end
        return
    end
    -- le cuir chevelu ecarte, l'os a nu, le trou
    Boite(G.sx - 76 * U + sx, G.sy - 100 * U + sy, 152 * U, 200 * U, 70 * U, CA(C2.sang, 230))
    Boite(G.sx - 64 * U + sx, G.sy - 90 * U + sy, 128 * U, 180 * U, 60 * U, CA(C2.os, 255))
    for s = -1, 1, 2 do
        Boite(G.sx + s * 74 * U - 8 * U + sx, G.sy - 70 * U + sy, 16 * U, 140 * U, 6 * U, CA(C2.acier, 255))
    end
    local f = clamp(G.prof / T.table_int, 0, 1)
    if G.prof > 0 then
        Rond(G.sx + sx, G.sy + sy, 26 * U, CA(C2.os2, 255 * min(1, f * 3)))
        Rond(G.sx + sx, G.sy + sy, 26 * U * f, CA(G.prof >= T.table_int and C2.caillot or C2.os2, 255))
        if G.prof >= T.table_int then Tache(G.sx + sx, G.sy + sy, 20 * U, C2.sang, 120) end
    end
    if G.scene == "trepan" then
        Cercle(G.sx + sx, G.sy + sy, 40 * U, 1.5 * U, CA(COL.accent, 90))
        Cercle(G.sx + sx, G.sy + sy, 150 * U, 1.5 * U, CA(COL.accent, 90))
    end
    if G.scene == "fermeture" or G.finT then
        Boite(G.sx - 64 * U + sx, G.sy - 90 * U + sy, 128 * U, 180 * U, 60 * U, CA(G.peau, 255))
        Trait(G.ix0 + sx, G.iy0 + sy, G.ix1 + sx, G.iy1 + sy, 4 * U, CA(C2.sang, 230))
        for _, a in ipairs(G.agrafes) do
            if a.posee then
                Trait(a.x - 10 * U + sx, a.y - 3 * U + sy, a.x + 10 * U + sx, a.y - 3 * U + sy, 3 * U, CA(C2.acier, 255))
                Trait(a.x - 10 * U + sx, a.y + 3 * U + sy, a.x + 10 * U + sx, a.y + 3 * U + sy, 3 * U, CA(C2.acier, 255))
            else
                Cercle(a.x + sx, a.y + sy, (12 + 2 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
            end
        end
    end
end

local function DessinerMicroscope(p, G)
    local U, M0 = G.U, G.mic
    Rond(M0.x, M0.y, M0.r + 20 * U, CA(COL.noir, 240))
    Rond(M0.x, M0.y, M0.r, CA(C2.dure, 255))
    -- la dure-mere qui bat, ses vaisseaux
    local b = 0.5 + 0.5 * sin(G.clock * 7.5)
    for k = 0, 5 do
        local a = k / 6 * TAU + 0.3
        Trait(M0.x + cos(a) * M0.r * 0.15, M0.y + sin(a) * M0.r * 0.15, M0.x + cos(a + 0.4) * M0.r * 0.9,
            M0.y + sin(a + 0.4) * M0.r * 0.9, 4 * U, CA(C2.sang, 140 + 40 * b))
    end
    for _, c in ipairs(G.caillots) do
        if not c.parti then
            local f = 1 - c.expo / T.caillot * 0.6
            Rond(c.x, c.y, c.t * f, CA(C2.caillot, 255))
            Rond(c.x - c.t * 0.3, c.y - c.t * 0.3, c.t * 0.3 * f, CA(COL.blanc, 40))
        end
    end
    Cercle(M0.x, M0.y, M0.r, 6 * U, CA(C2.os2, 255))
    SimpleText("MICROSCOPE", F_SMALL, M0.x, M0.y - M0.r - 34 * U, CA(COL.dim, 230), TA_C)
end

--- La hauteur du bord des paupieres a l'abscisse x (ouverture o).
local function Bord(G, ex, x, o)
    local t = clamp((x - ex) / (G.erx + 30 * G.U), -1, 1)
    return sqrt(max(0, 1 - t * t)) * G.ery * 1.05 * o
end

local function DessinerOeil(p, G, sx, sy)
    local U, Z = G.U, G.zone
    local ox, oy = Oeil(G)
    ox, oy = ox + sx, oy + sy
    local ex, ey = G.ex + sx, G.ey + sy
    -- le visage autour
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(G.peau, 255))
    Tache(ex - 60 * U, ey - 230 * U, 300 * U, COL.blanc, 20)
    Trait(ex - 260 * U, ey - 250 * U, ex + 240 * U, ey - 230 * U, 30 * U, CA(C2.cheveux, 220))
    -- le blanc, ses vaisseaux, l'iris, la pupille
    Boite(ex - G.erx, ey - G.ery, G.erx * 2, G.ery * 2, G.ery, CA(C2.sclere, 255))
    for _, v in ipairs(G.vaisseaux) do
        Trait(v[1] + ox, v[2] + oy, v[3] + ox, v[4] + oy, max(1, 1.5 * U), CA(C2.vaisseau, 110))
    end
    Rond(ox, oy, G.ri, CA(CM(G.iris, COL.noir, 0.35, 255), 255))
    Rond(ox, oy, G.ri * 0.86, CA(G.iris, 255))
    for k = 0, 23 do
        local a = k / 24 * TAU
        Trait(ox + cos(a) * G.rp * 1.2, oy + sin(a) * G.rp * 1.2, ox + cos(a) * G.ri * 0.8, oy + sin(a) * G.ri * 0.8,
            max(1, 1.5 * U), CA(CM(G.iris, COL.blanc, 0.25, 255), 90))
    end
    Rond(ox, oy, G.rp, CA(C2.pupille, 255))
    Rond(ox - G.ri * 0.35, oy - G.ri * 0.35, 16 * U, CA(COL.blanc, 160))
    -- la lesion (brille a la fluoresceine), le corps etranger, la rouille
    local cx, cy = ox + G.cex, oy + G.cey
    if G.gouttes >= 2 or (G.fluoT ~= nil) then
        local f = G.fluoT and clamp((G.clock - G.fluoT) / 0.6, 0, 1) or 1
        Tache(cx, cy, 30 * U, C2.fluo, 160 * f)
        Trait(cx - 18 * U, cy - 6 * U, cx + 12 * U, cy + 8 * U, 2 * U, CA(C2.fluo, 200 * f))
    elseif G.gouttes == 1 then
        Tache(ox, oy, G.ri, C2.fluo, 50)
    end
    if G.etat ~= "propre" then
        Cercle(cx, cy, 6 * U, 2.5 * U, CA(C2.rouille, 220))
        if G.etat == "corps" then Rond(cx, cy, 3.5 * U, CA(C2.corps, 255)) end
    end
    if G.pommade then Tache(ox, oy - 20 * U, G.ri * 0.8, C2.pommade, 70) end
    -- les paupieres : elles couvrent ce qui n'est pas ouvert, et clignent
    local cl = clamp(1 - abs(G.clock - G.cligne - 0.08) / 0.08, 0, 1)
    local o = G.ouvert * (1 - cl)
    local n = 24
    for i = 0, n - 1 do
        local x0, x1 = ex - G.erx - 30 * U + (G.erx * 2 + 60 * U) * i / n, ex - G.erx - 30 * U + (G.erx * 2 + 60 * U) * (i + 1) / n
        local b0, b1 = Bord(G, ex, x0, o), Bord(G, ex, x1, o)
        Quad(x0, ey - G.ery - 60 * U, x1, ey - G.ery - 60 * U, x1, ey - b1, x0, ey - b0, CA(G.peau, 255))
        Quad(x0, ey + b0, x1, ey + b1, x1, ey + G.ery + 60 * U, x0, ey + G.ery + 60 * U, CA(G.peau, 255))
        Trait(x0, ey - b0, x1, ey - b1, 4 * U, CA(C2.cheveux, 220))
        if i % 2 == 0 then Trait(x0, ey - b0, x0 - 4 * U, ey - b0 - 14 * U, 2 * U, CA(C2.cheveux, 230)) end
        Trait(x0, ey + b0, x1, ey + b1, 2 * U, CA(CM(G.peau, COL.noir, 0.4, 255), 200))
    end
    -- le blepharostat
    local B = G.blepha
    local bx, by = B.pose and ex or B.x, B.pose and ey or B.y
    local ouv = B.pose and G.ery * 1.05 or 40 * U
    Trait(bx - 60 * U, by - ouv, bx + 60 * U, by - ouv, 4 * U, CA(C2.acier, 255))
    Trait(bx - 60 * U, by + ouv, bx + 60 * U, by + ouv, 4 * U, CA(C2.acier, 255))
    Arc(bx - 60 * U, by, ouv, 4 * U, pi * 0.5, pi * 1.5, CA(C2.acier2, 255))
    -- le pansement
    local P = G.patch
    if G.scene == "pansement" or P.pose then
        Boite(P.x - 90 * U, P.y - 70 * U, 180 * U, 140 * U, 60 * U, CA(C2.pansement, 250))
        Boite(P.x - 70 * U, P.y - 50 * U, 140 * U, 100 * U, 46 * U, CA(COL.blanc, 120))
    end
end

local function DessinerLampe(p, G, mx, my, sx, sy)
    -- la lampe a fente : la zone sous le curseur, grossie trois fois
    local U = G.U
    local r = 130 * U
    local ox, oy = Oeil(G)
    local cx, cy = ox + G.cex, oy + G.cey
    render.SetScissorRect(floor(mx - r), floor(my - r), floor(mx + r), floor(my + r), true)
    surface.SetDrawColor(CA(COL.noir, 255))
    surface.DrawRect(mx - r, my - r, r * 2, r * 2)
    local k = 3
    local x1, y1 = mx + (ox - mx) * k, my + (oy - my) * k
    Rond(x1, y1, G.ri * k, CA(G.iris, 255))
    Rond(x1, y1, G.rp * k, CA(C2.pupille, 255))
    local x2, y2 = mx + (cx - mx) * k, my + (cy - my) * k
    if G.gouttes >= 2 then Tache(x2, y2, 30 * U * k, C2.fluo, 160) end
    if G.etat ~= "propre" then
        Cercle(x2, y2, 6 * U * k, 2.5 * U * k, CA(C2.rouille, 230))
        if G.etat == "corps" then Rond(x2, y2, 3.5 * U * k, CA(C2.corps, 255)) end
    end
    -- la fente de lumiere
    Boite(mx - 6 * U, my - r, 12 * U, r * 2, 0, CA(COL.lampe, 50))
    render.SetScissorRect(0, 0, 0, 0, false)
    RNDX.DrawOutlined(12 * U, mx - r, my - r, r * 2, r * 2, CA(COL.accent, 220), max(1, 3 * U))
end

local function DessinerPanneau(p, G)
    local P, U = G.panneau, G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("BLESSURE", F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, P.x + 16 * U, P.y + 30 * U, CA(COL.texte, 255))
    SimpleText(G.dort and "Patient anesthésié" or "Patient éveillé", F_SMALL, P.x + 16 * U, P.y + 70 * U,
        CA(G.dort and COL.vert or COL.ambre, 230))
    local y, sc = P.y + 120 * U, G.scene
    if sc == "incision" then
        SimpleText("INCISION", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * G.coupe, 18 * U, 6 * U, CA(COL.accent, 230))
    elseif sc == "trepan" then
        SimpleText("PROFONDEUR", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        local bx, by, bw = P.x + 16 * U, y + 26 * U, P.w - 32 * U
        local k = bw / 1.1
        Boite(bx, by, bw, 26 * U, 6 * U, CA(COL.noir, 180))
        Boite(bx, by, k * 0.35, 26 * U, 4 * U, CA(C2.os2, 200))
        Boite(bx + k * 0.65, by, k * (T.table_int - 0.65), 26 * U, 4 * U, CA(C2.os2, 200))
        Boite(bx + k * T.table_int, by, k * (T.dure_mere - T.table_int), 26 * U, 4 * U, CA(COL.vert, 120))
        Boite(bx + k * T.dure_mere, by, bw - k * T.dure_mere, 26 * U, 4 * U, CA(COL.rouge, 120))
        Trait(bx + k * min(1.1, G.prof), by - 6 * U, bx + k * min(1.1, G.prof), by + 32 * U, max(1, 3 * U), CA(COL.blanc, 240))
        SimpleText("table externe · diploé · table interne · dure-mère", F_SMALL, bx, by + 34 * U, CA(COL.dim, 200))
    elseif sc == "evacuation" then
        SimpleText(Txt(G, "caill", G.reste or #G.caillots, "CAILLOTS  %d"), F_SUB, P.x + 16 * U, y, CA(COL.texte, 240))
        SimpleText(G.droite and "ASPIRATION" or "clic droit : aspirer", F_SMALL, P.x + 16 * U, y + 34 * U,
            CA(G.droite and COL.vert or COL.dim, 230))
    elseif sc == "fluo" then
        SimpleText(Txt(G, "gtt", G.gouttes, "GOUTTES  %d / 2"), F_SUB, P.x + 16 * U, y, CA(COL.texte, 240))
    elseif sc == "retrait" then
        SimpleText(G.etat == "corps" and "CORPS ÉTRANGER" or "ANNEAU DE ROUILLE", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        local besoin = G.etat == "corps" and T.aiguille or T.rouille
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * clamp(G.tenue / besoin, 0, 1), 18 * U, 6 * U, CA(COL.vert, 230))
        SimpleText(G.droite and "LAMPE À FENTE" or "clic droit : lampe à fente", F_SMALL, P.x + 16 * U, y + 52 * U,
            CA(G.droite and COL.vert or COL.dim, 230))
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
    local sx, sy = ox, oy - jolt * 8 * U

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    if G.variante == "trepan" then
        Lueur(G.hx, G.hy, 700 * U, CA(COL.lampe, 30))
        if G.scene == "evacuation" then DessinerMicroscope(p, G) else DessinerCrane(p, G, sx, sy) end
    else
        DessinerOeil(p, G, sx, sy)
        if G.scene == "retrait" and G.droite then DessinerLampe(p, G, mx, my, sx, sy) end
    end
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Rond(q.x, q.y, q.taille * (0.5 + 0.5 * f), CA(C2.os, 200 * f))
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
    elseif sc == "trepan" then
        -- le vilebrequin : la meche au repere, la manivelle sous la main
        Trait(G.sx, G.sy, mx, my, 6 * U, CA(C2.acier2, 255))
        Rond(mx, my, 12 * U, CA(C2.acier, 255))
        Rond(G.sx, G.sy, 9 * U, CA(C2.acier, 255))
        return
    elseif sc == "evacuation" then
        Trait(mx, my, mx + 120 * U, my - 80 * U, 8 * U, CA(C2.acier, 240))
        Rond(mx, my, 5 * U, CA(COL.noir, 230))
        return
    elseif sc == "retrait" then
        Trait(mx, my, mx + 110 * U, my - 40 * U, 2 * U, CA(C2.acier, 255))
        Trait(mx + 40 * U, my - 14 * U, mx + 110 * U, my - 40 * U, 6 * U, CA(C2.acier2, 255))
        return
    elseif sc == "fluo" then
        Boite(mx - 8 * U, my - 70 * U, 16 * U, 56 * U, 6 * U, CA(C2.fluo, 200))
        Rond(mx, my - 8 * U, 5 * U, CA(C2.fluo, 255))
        return
    end
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

Inscrire("crane_geste", {
    name = "TÊTE",
    hint = "",
    limit = 150, maxErr = 3,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

