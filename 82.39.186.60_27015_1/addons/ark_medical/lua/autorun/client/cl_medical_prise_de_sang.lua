-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_prise_de_sang.lua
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
--  ARK_MEDICAL — LA PRISE DE SANG (minijeu « prise_de_sang »)
--
--  Une vraie ponction veineuse, en quatre temps, sur le bras du patient vu en
--  gros plan (dans SA couleur de peau) :
--
--    1 preparer      tirer la languette du garrot jusqu'a la tension juste ;
--                    palper les veines au doigt, eviter ce qui bat (l'artere),
--                    marquer ; la compresse desinfecte, on laisse secher
--    2 ponction      clic maintenu sur le repere, geste vers la pointe jusqu'au
--                    reflux, relacher ; une COUPE montre la peau, la veine,
--                    l'artere
--    3 tubes         l'ordre de prelevement d'un laboratoire ; ils se
--                    remplissent seuls, le garrot se relache quand le sang coule
--    4 retrait       clic maintenu sur le point : compresse, aiguille retiree,
--                    compression, pansement
--
--  Le geste s'adapte au patient : peau foncee = veines peu visibles (on palpe),
--  sang perdu = veines plates et debit faible, patient anesthesie = aucun
--  sursaut. Les temps imposes vivent dans ARK_MED_PRELEV.Tempo (partage) : le
--  serveur en deduit le temps d'un geste parfait.
--
--  Souris seule, comme les autres gestes (le clavier reste au jeu). Recette
--  « UI poussee » : couleurs de brouillon en anneau, reserves preallouees,
--  libelles prepares au changement de valeur, aucune allocation dans Paint.
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local RNDX = include("rndx.lua")
local IsValid, LocalPlayer = IsValid, LocalPlayer
local floor, max, min, sqrt, abs, exp = math.floor, math.max, math.min, math.sqrt, math.abs, math.exp
local sin, cos, atan2, pi, clamp, rad = math.sin, math.cos, math.atan2, math.pi, math.Clamp, math.rad
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_T = TEXT_ALIGN_TOP
local TAU = pi * 2

local F_TITRE, F_BIG, F_SUB, F_SMALL, F_NUM = "ARK_MG_Title", "ARK_MG_Big", "ARK_MG_Sub",
    "ARK_MG_Small", "ARK_MG_Num"

local D = ARK_MED_DESSIN
local COL = D.COL
local CA, CM, OutCubic = D.CA, D.CM, D.OutCubic
local Rond, Cercle, Boite, Trait, Quad, Tri, Arc, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Tri, D.Arc, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur
local P_SANG, P_ETINC, P_POUSS = D.P_SANG, D.P_ETINC, D.P_POUSS
local Emettre, Gerbe = D.Emettre, D.Gerbe
local BR = D.Bras
local NSEG, NBANDE, U_GARROT, U_PLI = BR.NSEG, BR.NBANDE, BR.U_GARROT, BR.U_PLI
local BrasX, BrasY, BrasT, Point, Pince, Proche = BR.X, BR.Y, BR.T, BR.Point, BR.Pince, BR.Proche
local PeauDe, Teintes = BR.PeauDe, BR.Teintes

-- ── Les temps du geste ──────────────────────────────────────────────────────
-- Les GESTES, dans l'ordre ; plusieurs forment un meme TEMPS a l'ecran (le
-- garrot, la palpation et la desinfection preparent la ponction).
local TEMPS = {
    { id = "garrot", etape = 1,
      hint = "Saisissez la languette du garrot et tirez-la jusqu'à la tension juste, puis relâchez." },
    { id = "palpation", etape = 1,
      hint = "Palpez le pli du coude : sentez la veine sous le doigt, évitez ce qui bat. Cliquez pour marquer." },
    { id = "desinfection", etape = 1,
      hint = "La compresse désinfecte la zone : laissez sécher sans y toucher." },
    { id = "ponction", etape = 2,
      hint = "Clic maintenu sur le repère, glissez vers la pointe jusqu'au reflux, puis relâchez." },
    { id = "tubes", etape = 3,
      hint = "Branchez les tubes dans l'ordre de prélèvement : ils se remplissent seuls." },
    { id = "retrait", etape = 4,
      hint = "Clic maintenu sur le point de ponction : compresse, retrait de l'aiguille, compression." },
}
local ETAPES = {
    { court = "PRÉPARER", titre = "GARROT, REPÉRAGE, DÉSINFECTION" },
    { court = "PIQUER", titre = "PONCTION VEINEUSE" },
    { court = "TUBES", titre = "REMPLISSAGE DES TUBES" },
    { court = "COMPRIMER", titre = "RETRAIT ET COMPRESSION" },
}

-- ============================================================================
--  LE JEU
-- ============================================================================
local T                       -- ARK_MED_PRELEV.Tempo, lu a l'ouverture
local NUMS = { "1", "2", "3", "4" }
local function Bosse(f, c, l) local d = (f - c) / l return math.exp(-d * d) end
local PH = {}

local function Info(p, G, msg)
    G.info, G.infoT = msg, p.Clock
end

local function Douleur(G, d)
    if G.dort then return end
    G.stress = clamp(G.stress + d, 0, 1)
end

local function Avancer(p, G, n)
    local avant = G.etape
    G.temps = n
    G.etape = TEMPS[n].etape
    p.Titre, p.Hint = ETAPES[G.etape].titre, TEMPS[n].hint
    -- un nouveau TEMPS a son bandeau ; un geste du meme temps s'enchaine
    if G.etape ~= avant then
        G.trans = T.transition
        G.transDebut = p.Clock
        Son("buttons/lightswitch2.wav", 110 + G.etape * 6, 0.35)
    end
end

local function Init(p, cfg)
    T = ARK_MED_PRELEV and ARK_MED_PRELEV.Tempo
    if not T then
        p.G = { erreur = true }
        return
    end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, etape = 0, trans = 0, clock = 0,
        parts = { i = 0 },
        dort = cfg.dort == true,
        bl = clamp(tonumber(cfg.bl) or 100, 0, 100),
        nom = isstring(cfg.inj) and cfg.inj or "PATIENT",
        g = { tension = 0, tient = false, pose = false, relache = false },
        traces = { i = 0 }, ecg = {}, ecgI = 1, ecgAcc = 0, coeur = math.random(),
        hemat = 0, hematCible = 0,
    }
    p.G = G
    for k = 1, 140 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    for k = 1, 90 do G.traces[k] = { t = -99, x = 0, y = 0, f = 0 } end
    for k = 1, 180 do G.ecg[k] = 0 end

    local function X(v) return G.cx + v * U end
    local function Y(v) return G.oy + v * U end
    G.X, G.Y = X, Y

    -- disposition
    G.ax0, G.ax1, G.ay = X(-900), X(360), Y(520)
    G.zone = { x = X(-930), y = Y(150), w = 1310 * U, h = 720 * U }
    G.mon = { x = X(410), y = Y(150), w = 480 * U, h = 180 * U }
    G.coupe = { x = X(410), y = Y(345), w = 480 * U, h = 310 * U }
    G.rack = { x = X(410), y = Y(670), w = 480 * U, h = 205 * U }
    G.plateau = { x = X(-930), y = Y(892), w = 1820 * U, h = 58 * U }

    -- le patient
    G.stress = G.dort and 0 or math.Rand(0.15, 0.42) + (G.bl < 40 and 0.1 or 0)
    G.plates = G.bl < 40
    local fbl = G.plates and 0.75 or 1

    BR.Nouveau(G, fbl)

    -- les tubes du bilan, ranges en desordre dans le portoir
    G.liste = ARK_MED_PRELEV.TubesValides(cfg.tubes)
    G.tubes = {}
    local ordre = {}
    for i = 1, #G.liste do ordre[i] = i end
    for i = #ordre, 2, -1 do
        local j = math.random(1, i)
        ordre[i], ordre[j] = ordre[j], ordre[i]
    end
    local defs = {}
    for _, d in ipairs(ARK_MED_PRELEV.TUBES) do defs[d.id] = d end
    for slot, idx in ipairs(ordre) do
        local id = G.liste[idx]
        local d = defs[id]
        G.tubes[#G.tubes + 1] = { id = id, nom = d.nom, rang = idx,
            bouchon = Color(d.bouchon[1], d.bouchon[2], d.bouchon[3]),
            x = G.rack.x + (60 + (slot - 1) * 92) * U, y = G.rack.y + 34 * U,
            etat = "portoir", plein = 0 }
    end
    G.legende = {}
    for i, d in ipairs(ARK_MED_PRELEV.TUBES) do
        G.legende[i] = { nom = d.nom, col = Color(d.bouchon[1], d.bouchon[2], d.bouchon[3]) }
    end

    -- graisse de la coupe
    G.adipo = {}
    for k = 1, 36 do
        G.adipo[k] = { x = math.Rand(0, 1), z = math.Rand(2.5, 11), r = math.Rand(5, 11) * U }
    end
    G.globules = {}
    for k = 1, 22 do G.globules[k] = { x = math.Rand(0, 1), dz = math.Rand(-0.7, 0.7) } end

    G.n = { angle = 30, prof = 0, entree = false }
    G.t = { cour = 1, ox = 0, oy = 0, garrotOff = false }
    G.r = { phase = "compresse", comp = 0, saign = 0 }

    if G.dort then G.info, G.infoT = "Patient sous anesthésie : il ne bougera pas.", 0 end
    if G.plates then G.info, G.infoT = "Patient exsangue : veines plates, débit faible.", 0 end
    Avancer(p, G, 1)
end

-- ── Ce qu'il faut savoir pour jouer (lu aussi par le banc) ─────────────────
function PH.Languette(G)
    local x = BrasX(G, U_GARROT)
    local yb = BrasY(G, U_GARROT) + BrasT(G, U_GARROT) * (1 - Pince(G, U_GARROT))
    return x, yb + 28 * G.U + G.g.tension * 200 * G.U, yb
end

function PH.Gonflement(G)
    if not G.g.pose then return 0 end
    if G.t.garrotOff then return max(0.45, 1 - (G.clock - (G.t.offT or G.clock)) * 0.3) end
    return clamp((G.clock - G.g.t0) / T.gonflement, 0, 1)
end

--- La veine la plus proche du point (x, y), parmi celles qu'on peut piquer.
function PH.VeineProche(G, x, y)
    local bv, bd, bi = nil, math.huge, 1
    for _, v in ipairs(G.veines) do
        local d, i = Proche(v.pts, x, y)
        if d < bd and v.pts[i].u >= 0.30 and v.pts[i].u <= 0.72 then bv, bd, bi = v, d, i end
    end
    return bv, bd, bi
end

function PH.Direction(G)
    local v, i = G.m.veine, G.m.i
    local a, b = v.pts[max(1, i - 1)], v.pts[min(#v.pts, i + 1)]
    local dx, dy = a.x - b.x, a.y - b.y
    local l = max(1e-6, sqrt(dx * dx + dy * dy))
    dx, dy = dx / l, dy / l
    if dx > 0 then dx, dy = -dx, -dy end   -- l'aiguille pointe vers l'epaule
    return dx, dy
end

local MM_ECRAN = 3.0   -- px (a l'echelle) par mm d'aiguille, vue de dessus
local L_AIGUILLE = 30  -- mm

--- Point d'entree, partie visible de l'aiguille, et prise du porte-tube.
function PH.Aiguille(G, mx, my)
    local dx, dy = PH.Direction(G)
    local n = G.n
    local ex, ey
    if n.entree or G.temps > 4 then ex, ey = G.m.x, G.m.y else ex, ey = mx, my end
    local exp_ = (L_AIGUILLE - n.prof) * MM_ECRAN * G.U * cos(rad(n.angle))
    local hx, hy = ex - dx * exp_, ey - dy * exp_
    return ex, ey, hx, hy, hx - dx * 40 * G.U, hy - dy * 40 * G.U
end

function PH.Profondeur(G)
    return G.n.prof * sin(rad(G.n.angle))
end

function PH.Zone(G)
    return G.m.x, G.m.y, 74 * G.U
end

-- ── Les temps ───────────────────────────────────────────────────────────────

local function Garrot(p, G, dt, mx, my)
    local g = G.g
    if g.tient then
        local _, _, yb = PH.Languette(G)
        g.tension = clamp((my - yb - 28 * G.U) / (200 * G.U), 0, 1)
        if g.tension > T.tension_max then Douleur(G, dt * 0.25) end
    elseif not g.pose and g.tension > 0 then
        g.tension = max(0, g.tension - dt * 2.5)   -- la languette lachee revient
    end
end

local function Palpation(p, G, dt, mx, my)
    -- sentir les veines sous le doigt
    local sw = PH.Gonflement(G)
    local v, d, i = PH.VeineProche(G, mx, my)
    G.palpe = 0
    if v then
        local f = clamp(1 - (d - v.r) / (26 * G.U), 0, 1) * (0.5 + 0.5 * sw)
        G.palpe = f
        if f > 0.35 and G.clock - (G.dernTrace or 0) > 0.07 then
            local q = v.pts[i]
            local last = G.traces[G.traces.i]
            if not last or Dist(last.x, last.y, q.x, q.y) > 9 * G.U or G.clock - last.t > 1.5 then
                G.traces.i = G.traces.i % #G.traces + 1
                local tr = G.traces[G.traces.i]
                tr.x, tr.y, tr.t, tr.f, tr.r = q.x, q.y, G.clock, f, v.r
                G.dernTrace = G.clock
            end
        end
    end
    -- ce qui bat : l'artere
    local da, ai = Proche(G.artere, mx, my)
    G.surArtere = da < 34 * G.U and (1 - da / (34 * G.U)) or 0
    G.artereI = ai
end

local function Desinfection(p, G, dt, mx, my)
    local d = G.d
    if d.seche then
        d.seche = d.seche + dt
        if d.seche >= T.sechage then Avancer(p, G, 4) end
        if math.random() < dt * 14 then
            local zx, zy, rz = PH.Zone(G)
            local a, r = math.Rand(0, TAU), math.Rand(0, rz)
            Emettre(G, zx + cos(a) * r, zy + sin(a) * r, 0, -18 * G.U, 0.7, 2 * G.U, P_ETINC)
        end
        return
    end
    -- la compresse imbibee tourne d'elle-meme, du centre vers le bord
    local zx, zy, rz = PH.Zone(G)
    local f = clamp((G.clock - d.debut) / T.frottement, 0, 1)
    local f0 = d.f or 0
    local rs = 26 * G.U
    for k = 1, 6 do
        local ff = f0 + (f - f0) * k / 6
        local a = ff * 6 * pi
        local x, y = zx + cos(a) * rz * ff, zy + sin(a) * rz * ff
        for _, c in ipairs(d.cases) do
            if not c.ok and Dist(x, y, c.x, c.y) <= rs then
                c.ok = true
                d.n = d.n + 1
            end
        end
        local tr = d.traits[d.traits.i]
        if not tr or Dist(tr.x, tr.y, x, y) > 6 * G.U then
            d.traits.i = d.traits.i % #d.traits + 1
            local q = d.traits[d.traits.i]
            q.x, q.y, q.on = x, y, true
        end
        d.cx, d.cy = x, y
    end
    d.f = f
    d.frot = d.frot + dt
    if G.clock - (d.son or 0) > 0.28 then
        d.son = G.clock
        Son("physics/cardboard/cardboard_box_impact_soft2.wav", 175, 0.12)
    end
    if f >= 1 then
        for _, c in ipairs(d.cases) do
            if not c.ok then c.ok = true d.n = d.n + 1 end
        end
        d.seche = 0
        Info(p, G, "Laissez sécher : ne touchez plus à la zone.")
    end
end

local function Ponction(p, G, dt, mx, my)
    local n = G.n
    local v = G.m.veine
    local dx, dy = PH.Direction(G)
    local s = sin(rad(n.angle))

    if n.entree and G.gauche then
        local proj = ((mx - n.m0x) * dx + (my - n.m0y) * dy) / (12 * G.U)
        local voulu = max(0, n.p0 + proj)
        local pas = T.aiguille_vmax * dt
        n.pousse = voulu > n.prof + 0.01
        n.prof = clamp(voulu, n.prof - pas, n.prof + pas)
    else
        n.pousse = false
    end
    n.prof = clamp(n.prof, 0, 26)

    if n.entree and n.prof <= 0 then
        n.entree, n.perce = false, false
        Info(p, G, "Aiguille ressortie : visez de nouveau le repère.")
        return
    end
    if not n.entree then return end

    local z = n.prof * s
    if z > 0.6 and not n.perce then
        n.perce = true
        Son("physics/flesh/flesh_squishy_impact_hard1.wav", 175, 0.25)
        Douleur(G, 0.04)
    end
    if n.pousse then Douleur(G, dt * 0.02) end

    local haut, bas = v.zc - v.rl, v.zc + v.rl
    local dans = z >= haut and z <= bas
    if dans and not n.dans then
        Son("ambient/water/drip2.wav", 110, 0.45)
        p.Hint = "Reflux ! Relâchez : l'aiguille reste dans la veine."
    end
    n.dans = dans
    if dans then
        n.flash = min(1, (n.flash or 0) + dt * 3)
        n.transfix = false
    end

    if z > bas and not n.transfix then
        n.transfix = true
        G.hematCible = G.hematCible + 0.5
        p:Warn("Veine transfixiée : un hématome se forme. Reculez jusqu'au reflux.", 1, 9)
        Douleur(G, 0.15)
        Gerbe(G, G.m.x, G.m.y, 6, P_SANG, 60 * G.U, 2.4 * G.U)
    end
    if v.artere then
        local az = v.zc + v.rl + 2.6
        if z >= az and not n.artere then
            n.artere = true
            G.hematCible = G.hematCible + 0.6
            p:Warn("ARTÈRE PIQUÉE : retirez immédiatement.", 2, 14)
            Douleur(G, 0.3)
            Gerbe(G, G.m.x, G.m.y, 14, P_SANG, 120 * G.U, 3 * G.U)
        elseif z < az - 0.5 then
            n.artere = false
        end
    end

    if dans and not G.gauche then
        n.stable = (n.stable or 0) + dt
        if n.stable >= T.stable then
            n.angleBon = n.angle >= T.angle_bon_min and n.angle <= T.angle_bon_max
            Avancer(p, G, 5)
        end
    else
        n.stable = 0
    end
end

local function DebitTube(G)
    return T.tube * (G.plates and 1.5 or 1)
end

local function Tubes(p, G, dt, mx, my)
    local t = G.t
    -- la main qui tient le porte-tube tremble un peu ; un sursaut l'arrache
    t.ox = t.ox * (1 - min(1, dt * 0.9))
    t.oy = t.oy * (1 - min(1, dt * 0.9))
    local _, _, _, _, gx, gy = PH.Aiguille(G, mx, my)
    t.gx = gx + t.ox + sin(G.clock * 1.3) * 7 * G.U
    t.gy = gy + t.oy + cos(G.clock * 1.7) * 6 * G.U

    local tb = t.branche
    if tb then
        if tb.etat == "vol" then
            tb.vol = tb.vol + dt
            if tb.vol >= T.vol_tube then
                tb.etat = "branche"
                Son("physics/plastic/plastic_box_impact_soft1.wav", 140, 0.45)
            end
        elseif tb.etat == "branche" then
            tb.plein = min(1, tb.plein + dt / DebitTube(G))
            t.coule = true
            if math.random() < dt * 3 then Son("ambient/water/drip3.wav", 150, 0.12) end
            -- le sang coule : on relache le garrot
            if tb.plein > 0.3 and not t.garrotOff then
                t.garrotOff, t.offT = true, G.clock
                Son("physics/rubber/rubber_tire_impact_soft1.wav", 110, 0.4)
                Info(p, G, "Le sang coule : garrot relâché.")
            end
            if tb.plein >= 1 then
                tb.etat = "plein"
                t.branche = nil
                t.cour = t.cour + 1
                Son("physics/plastic/plastic_box_impact_soft2.wav", 120, 0.45)
                if t.cour > #G.liste then Avancer(p, G, 6) end
            end
        end
    end

    if G.g.pose and not t.garrotOff and not G.garrotLong and G.clock - G.g.t0 > T.garrot_max then
        G.garrotLong = true
        p:Warn("Garrot trop long : le sang se concentre.", 0.5, 4)
    end
end

local function Retrait(p, G, dt, mx, my)
    local r = G.r
    if r.phase == "retrait" then
        -- l'aiguille sort sous la compresse
        local f = (G.clock - r.t0) / T.retrait
        G.n.prof = r.prof0 * (1 - OutCubic(f))
        if f >= 1 then
            r.phase = "compression"
            G.n.prof = 0
            G.n.sortie = true
            Son("physics/flesh/flesh_squishy_impact_hard1.wav", 200, 0.2)
            Gerbe(G, G.m.x, G.m.y, 3, P_SANG, 30 * G.U, 2 * G.U)
            p.Hint = "Gardez le clic : comprimez le point de ponction."
        end
    elseif r.phase == "compression" then
        local sur = G.gauche and Dist(mx, my, G.m.x, G.m.y) <= 40 * G.U
        if sur then
            r.comp = r.comp + dt
            if r.comp >= T.compression then
                r.phase = "pansement"
                r.fin = G.clock
                Son("slayn/arkaia/arkaia_medical/heal_2.wav", 110, 0.8)
            end
        else
            r.comp = max(0, r.comp - dt * 0.5)
            r.saign = min(1, r.saign + dt * 0.12)
        end
    elseif r.phase == "pansement" and G.clock - r.fin >= 0.7 then
        r.phase = "fini"
        local q = G.m.qual or 1
        local errQ = 1 - (p.Errors / max(1, p.MaxErr)) * 0.8
        p:Win(clamp(errQ * (0.7 + 0.3 * q), 0.35, 1))
    end
end

-- ── Le sursaut du patient ───────────────────────────────────────────────────
local function Sursaut(p, G, dt)
    if G.dort then G.sursautA = nil return end
    local actif = (G.temps == 4 and G.n.entree) or (G.temps == 5 and G.t.branche ~= nil)
    if not actif then G.sursautA = nil return end
    if not G.sursautA then
        local lambda = 0.03 + G.stress * G.stress * 0.45
        if math.random() < lambda * dt then G.sursautA = G.clock + 0.7 end
        return
    end
    if G.clock < G.sursautA then return end
    G.sursautA = nil
    p.Shake = 7 * G.U
    Son("physics/body/body_medium_impact_soft2.wav", 120, 0.3)
    if G.temps == 4 then
        local ampl = (G.droite and 0.5 or 1.4) * math.Rand(0.7, 1.2)
        G.n.prof = clamp(G.n.prof + (math.random() < 0.7 and ampl or -ampl), 0, 26)
    else
        local a = math.Rand(0, TAU)
        G.t.ox, G.t.oy = cos(a) * 40 * G.U, sin(a) * 40 * G.U
    end
end

local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()

    -- la peau du patient, des qu'on le connait
    if not G.peauLue and IsValid(p.Patient) then
        G.peauLue = true
        local c = PeauDe(p.Patient)
        if c then Teintes(G, c) end
    end

    -- un bouton relache hors du panneau ne passe pas par Release
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.prise_de_sang.Release(p, MOUSE_LEFT) end
        if G.droite and not input.IsMouseDown(MOUSE_RIGHT) then G.droite = false end
    end

    -- le coeur et le moniteur
    if G.dort then G.stress = 0 else G.stress = max(0, G.stress - dt * 0.008) end
    local bpm = (G.dort and 58 or 66) + G.stress * 56
    local avant = G.coeur
    G.coeur = G.coeur + dt * bpm / 60
    if floor(G.coeur) ~= floor(avant) then
        G.batt = G.clock
        if G.temps == 2 and G.surArtere and G.surArtere > 0.25 then
            Son("physics/body/body_medium_impact_soft1.wav", 70, 0.18 + 0.2 * G.surArtere)
            local q = G.artere[G.artereI or 1]
            G.pouls, G.poulsX, G.poulsY = G.clock, q.x, q.y
        end
    end
    G.bpm = bpm
    G.ecgAcc = G.ecgAcc + dt
    while G.ecgAcc >= 1 / 80 do
        G.ecgAcc = G.ecgAcc - 1 / 80
        G.ecgI = G.ecgI % #G.ecg + 1
        local f = G.coeur % 1
        G.ecg[G.ecgI] = 0.12 * Bosse(f, 0.12, 0.035) - 0.15 * Bosse(f, 0.255, 0.012) + Bosse(f, 0.28, 0.014)
            - 0.25 * Bosse(f, 0.305, 0.014) + 0.28 * Bosse(f, 0.52, 0.06)
    end

    -- l'hematome s'etend doucement
    G.hemat = G.hemat + (G.hematCible - G.hemat) * min(1, dt * 0.8)

    -- particules
    for k = 1, #G.parts do
        local q = G.parts[k]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            if q.genre == P_SANG then q.vy = q.vy + 600 * G.U * dt end
        end
    end

    if G.trans > 0 then
        G.trans = G.trans - dt
        return
    end

    Sursaut(p, G, dt)
    local tps = G.temps
    if tps == 1 then Garrot(p, G, dt, mx, my)
    elseif tps == 2 then Palpation(p, G, dt, mx, my)
    elseif tps == 3 then Desinfection(p, G, dt, mx, my)
    elseif tps == 4 then Ponction(p, G, dt, mx, my)
    elseif tps == 5 then Tubes(p, G, dt, mx, my)
    elseif tps == 6 then Retrait(p, G, dt, mx, my) end
end

-- ── Les clics ───────────────────────────────────────────────────────────────
local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = true end
    if mc == MOUSE_LEFT then G.gauche = true end
    if G.trans > 0 then return end
    local tps = G.temps

    if tps == 1 and mc == MOUSE_LEFT then
        local lx, ly = PH.Languette(G)
        if Dist(mx, my, lx, ly) <= 48 * G.U then
            G.g.tient = true
            Son("physics/rubber/rubber_tire_impact_soft1.wav", 140, 0.3)
        else
            Info(p, G, "Saisissez la languette bleue du garrot.")
        end

    elseif tps == 2 and mc == MOUSE_LEFT then
        if PH.Gonflement(G) < 1 then
            Info(p, G, "Laissez les veines se remplir sous le garrot…")
            return
        end
        local da = Proche(G.artere, mx, my)
        local v, d, i = PH.VeineProche(G, mx, my)
        if da < 22 * G.U then
            p:Warn("Ça bat sous le doigt : c'est l'artère.", 1, 7)
            Douleur(G, 0.08)
        elseif v and d <= v.r + 10 * G.U then
            local q = v.pts[i]
            local qual = v.qual
            if v.id ~= "mediane" then
                local med = G.veines[3].pts
                if Dist(q.x, q.y, med[1].x, med[1].y) < 26 * G.U or Dist(q.x, q.y, med[#med].x, med[#med].y) < 26 * G.U then
                    qual = qual * 0.75
                    Info(p, G, "Repère sur une bifurcation : la veine fuira plus facilement.")
                end
            end
            G.m = { veine = v, i = i, x = q.x, y = q.y, qual = qual }
            -- la zone a desinfecter : une grille de cases autour du repere
            local cases, rz = {}, 74 * G.U
            for a = -5, 5 do
                for b = -5, 5 do
                    local cx, cy = q.x + a * rz / 5, q.y + b * rz / 5
                    if Dist(cx, cy, q.x, q.y) <= rz then cases[#cases + 1] = { x = cx, y = cy, ok = false } end
                end
            end
            local traits = { i = 0 }
            for k = 1, 260 do traits[k] = { x = 0, y = 0, on = false } end
            G.d = { cases = cases, n = 0, frot = 0, traits = traits, debut = G.clock }
            Son("buttons/button14.wav", 150, 0.3)
            Avancer(p, G, 3)
        else
            Info(p, G, "Pas de veine sous le doigt ici : palpez encore.")
        end

    elseif tps == 3 and mc == MOUSE_LEFT then
        Info(p, G, "Ne touchez pas : la zone sèche.")

    elseif tps == 4 and mc == MOUSE_LEFT then
        local n = G.n
        if not n.entree then
            if Dist(mx, my, G.m.x, G.m.y) <= 20 * G.U then
                n.entree, n.perce, n.dans = true, false, false
                n.prof = 0.05
            else
                Info(p, G, "Piquez sur le repère, dans l'axe de la veine.")
                return
            end
        end
        n.m0x, n.m0y, n.p0 = mx, my, n.prof

    elseif tps == 5 then
        local t = G.t
        if mc ~= MOUSE_LEFT then return end
        for _, tb in ipairs(G.tubes) do
            if tb.etat == "portoir" and mx >= tb.x - 22 * G.U and mx <= tb.x + 22 * G.U
               and my >= tb.y - 10 * G.U and my <= tb.y + 150 * G.U then
                if t.branche then
                    Info(p, G, "Un tube est déjà branché : laissez-le se remplir.")
                elseif tb.id ~= G.liste[t.cour] then
                    p:Warn("Ordre de prélèvement : ce tube vient plus tard.", 0.5, 5)
                else
                    tb.etat, tb.vol = "vol", 0
                    t.branche = tb
                end
                return
            end
        end

    elseif tps == 6 and mc == MOUSE_LEFT then
        local r = G.r
        if r.phase == "compresse" then
            if Dist(mx, my, G.m.x, G.m.y) <= 34 * G.U then
                if G.g.pose and not G.t.garrotOff then G.t.garrotOff, G.t.offT = true, G.clock end
                r.phase, r.t0, r.prof0 = "retrait", G.clock, G.n.prof
                Son("physics/cardboard/cardboard_box_impact_soft1.wav", 150, 0.25)
            else
                Info(p, G, "Posez la compresse sur le point de ponction.")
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
    if G.trans > 0 then return end

    if G.temps == 1 then
        local g = G.g
        if not g.tient then return end
        g.tient = false
        if g.tension >= T.tension_min and g.tension <= T.tension_max then
            g.pose, g.t0 = true, G.clock
            Son("physics/rubber/rubber_tire_impact_soft1.wav", 95, 0.55)
            Avancer(p, G, 2)
        elseif g.tension < T.tension_min then
            Info(p, G, "Garrot trop lâche : tirez davantage.")
        else
            p:Warn("Garrot trop serré : le patient grimace.", 0.5, 6)
            Douleur(G, 0.15)
        end
    end
end

-- l'angle est celui qu'il faut (30°) : la molette ne sert a rien ici
local function Wheel(p, delta) end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function DessinerFond(p, G)
    local Z, U = G.zone, G.U
    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    -- les plis du drap
    for k = 0, 6 do
        local x = Z.x + (0.08 + k * 0.14) * Z.w
        Trait(x, Z.y + 10 * U, x + 90 * U, Z.y + Z.h - 10 * U, 26 * U, CA(COL.drap2, 70))
        Trait(x + 16 * U, Z.y + 10 * U, x + 106 * U, Z.y + Z.h - 10 * U, 3 * U, CA(COL.blanc, 10))
    end
end

local function DessinerBras(p, G, sx, sy) BR.Dessiner(p, G, sx, sy) end

local function DessinerVeines(p, G, sx, sy)
    G.gonflement = PH.Gonflement(G)
    BR.DessinerVeines(p, G, sx, sy)
end

local function DessinerGarrot(p, G, sx, sy)
    local U, g = G.U, G.g
    if G.t.garrotOff and (G.clock - (G.t.offT or 0)) > 0.6 then return end
    local x = BrasX(G, U_GARROT) + sx
    local yc = BrasY(G, U_GARROT) + sy
    local th = BrasT(G, U_GARROT) * (1 - Pince(G, U_GARROT))
    local bw = 30 * U * (1 - 0.22 * g.tension)
    local chute = G.t.garrotOff and OutCubic((G.clock - G.t.offT) / 0.6) or 0
    local a = 255 * (1 - chute)
    -- la chair pincee de part et d'autre
    if g.tension > 0.05 then
        Trait(x - bw * 0.5 - 4 * U, yc - th, x - bw * 0.5 - 4 * U, yc + th, 6 * U, CA(G.peauSombre, 90 * g.tension))
        Trait(x + bw * 0.5 + 4 * U, yc - th, x + bw * 0.5 + 4 * U, yc + th, 6 * U, CA(G.peauSombre, 90 * g.tension))
    end
    Boite(x - bw * 0.5, yc - th - 8 * U + chute * 60 * U, bw, th * 2 + 16 * U, 6 * U, CA(COL.caout, a))
    Boite(x - bw * 0.5 + 4 * U, yc - th - 6 * U + chute * 60 * U, bw * 0.25, th * 2 + 12 * U, 4 * U, CA(COL.blanc, 40 * (1 - chute)))
    if G.temps == 1 or (G.temps > 1 and chute == 0) then
        local lx, ly, yb = PH.Languette(G)
        lx, ly, yb = lx + sx, ly + sy, yb + sy
        Quad(x - bw * 0.4, yb + 6 * U, x + bw * 0.4, yb + 6 * U, lx + 10 * U, ly - 18 * U, lx - 10 * U, ly - 18 * U,
            CA(COL.caout2, a))
        Boite(lx - 14 * U, ly - 22 * U, 28 * U, 44 * U, 6 * U, CA(COL.caout, a))
        for k = -1, 1 do Trait(lx - 8 * U, ly + k * 8 * U, lx + 8 * U, ly + k * 8 * U, 2 * U, CA(COL.caout2, a)) end
        Boite(x - bw * 0.6, yb + 2 * U, bw * 1.2, 10 * U, 3 * U, CA(COL.noir, 180 * (1 - chute)))
    end
    -- la jauge de tension, au premier temps
    if G.temps == 1 then
        local lx, _, yb = PH.Languette(G)
        local jx, jy, jh = lx + 60 * U + sx, yb + 28 * U + sy, 200 * U
        Boite(jx - 6 * U, jy, 12 * U, jh, 6 * U, CA(COL.noir, 160))
        Boite(jx - 6 * U, jy + jh * T.tension_min, 12 * U, jh * (T.tension_max - T.tension_min), 6 * U, CA(COL.vert, 150))
        Boite(jx - 6 * U, jy + jh * T.tension_max, 12 * U, jh * (1 - T.tension_max), 6 * U, CA(COL.rouge, 140))
        local my = jy + jh * g.tension
        Boite(jx - 14 * U, my - 3 * U, 28 * U, 6 * U, 3 * U, CA(COL.blanc, 240))
        SimpleText("TENSION", F_SMALL, jx, jy - 8 * U, CA(COL.dim, 230), TA_C, TEXT_ALIGN_BOTTOM or 4)
    end
end

local function DessinerTraces(G, sx, sy)
    local U = G.U
    for k = 1, #G.traces do
        local q = G.traces[k]
        local age = G.clock - q.t
        if age < 5 then
            local a = (1 - age / 5) * 150 * q.f
            Cercle(q.x + sx, q.y + sy, (q.r or 8 * U) + 4 * U, 1.5 * U, CA(COL.accent, a))
        end
    end
    -- l'artere, sentie au doigt : un battement rouge
    if G.pouls and G.clock - G.pouls < 0.5 then
        local f = (G.clock - G.pouls) / 0.5
        Cercle(G.poulsX + sx, G.poulsY + sy, (10 + f * 30) * U, 3 * U, CA(COL.artere, 200 * (1 - f)))
    end
end

local function DessinerZone(G, sx, sy)
    if not G.m then return end
    local U = G.U
    local d = G.d
    local zx, zy, rz = G.m.x + sx, G.m.y + sy, 74 * U
    if d then
        local sec = d.seche and clamp(d.seche / T.sechage, 0, 1) or (G.temps > 3 and 1 or 0)
        -- l'antiseptique : brun et brillant mouille, mat une fois sec
        for k = 1, #d.traits do
            local q = d.traits[k]
            if q.on then
                Rond(q.x + sx, q.y + sy, 19 * U, CM(COL.iode, COL.iode2, sec, 70 - 25 * sec))
            end
        end
        if sec < 1 then
            for k = 1, #d.traits, 3 do
                local q = d.traits[k]
                if q.on then Rond(q.x + sx - 5 * U, q.y + sy - 6 * U, 4 * U, CA(COL.blanc, 70 * (1 - sec))) end
            end
        end
        if G.temps == 3 then
            local cov = d.n / max(1, #d.cases)
            Cercle(zx, zy, rz + 6 * U, 2 * U, CA(COL.accent, 70))
            Arc(zx, zy, rz + 12 * U, 4 * U, -pi * 0.5, -pi * 0.5 + TAU * cov, CA(cov >= T.couverture and COL.vert or COL.accent, 220))
        end
    end
    -- le repere au feutre
    if G.temps < 6 or G.r.phase == "compresse" then
        local s = 7 * U
        Trait(zx - s, zy - s, zx + s, zy + s, 2.4 * U, CA(COL.feutre, 220))
        Trait(zx - s, zy + s, zx + s, zy - s, 2.4 * U, CA(COL.feutre, 220))
    end
end

local function DessinerTubeAxe(G, x1, y1, dx, dy, tb, U, longueur)
    -- un tube enfiche dans le porte-tube : bouchon cote aiguille, fond dehors
    local x2, y2 = x1 - dx * longueur, y1 - dy * longueur
    Trait(x1, y1, x2, y2, 18 * U, CA(COL.verre, 90))
    if tb.plein > 0 then
        local f = tb.plein
        local xa, ya = x2 + dx * 3 * U, y2 + dy * 3 * U
        Trait(xa, ya, xa + dx * (longueur - 18 * U) * f, ya + dy * (longueur - 18 * U) * f, 13 * U, CA(COL.sang, 240))
    end
    Trait(x1, y1, x1 - dx * 16 * U, y1 - dy * 16 * U, 22 * U, CA(tb.bouchon, 255))
    Trait(x1, y1, x2, y2, 2 * U, CA(COL.blanc, 60))
end

local function DessinerAiguille(p, G, sx, sy, mx, my)
    if G.temps < 4 or not G.m then return end
    if G.temps == 6 and G.r.phase ~= "compresse" and G.r.phase ~= "retrait" then return end
    local U = G.U
    local n = G.n
    local dx, dy = PH.Direction(G)
    local ex, ey, hx, hy, gx, gy = PH.Aiguille(G, mx, my)
    local tremb = G.temps == 5 and 0.4 or 0
    local ox, oy = sx + (G.t.ox or 0) * tremb, sy + (G.t.oy or 0) * tremb
    ex, ey, hx, hy, gx, gy = ex + ox, ey + oy, hx + ox, hy + oy, gx + ox, gy + oy
    -- l'ombre sur la peau, plus loin quand l'aiguille est haute
    local h = n.entree and 3 or 12
    Trait(ex + h * U, ey + h * 1.3 * U, gx + 16 * U, gy + 20 * U, 6 * U, CA(COL.noir, 45))
    -- la fosse de la peau autour du point d'entree
    if n.entree then
        Rond(ex, ey, 5 * U, CA(G.peauSombre, 120))
    end
    -- l'aiguille (partie visible)
    Trait(ex, ey, hx, hy, 2.6 * U, CA(COL.acier, 255))
    Trait(ex, ey, hx, hy, 1 * U, CA(COL.blanc, 160))
    if not n.entree then
        Tri(ex, ey, ex - dx * 4 * U - dy * 2 * U, ey - dy * 4 * U + dx * 2 * U, ex + dy * 2 * U, ey - dx * 2 * U, CA(COL.acier, 255))
    end
    -- l'embout : le reflux de sang s'y voit
    local bx, by = hx - dx * 12 * U, hy - dy * 12 * U
    Trait(hx, hy, bx, by, 10 * U, CA(COL.verre, 150))
    if (n.flash or 0) > 0 then
        local col = n.artere and COL.artere or COL.sang
        Trait(hx, hy, hx - dx * 12 * U * n.flash, hy - dy * 12 * U * n.flash, 6 * U, CA(col, 240))
    end
    -- le porte-tube
    local px2, py2 = bx - dx * 70 * U, by - dy * 70 * U
    Trait(bx, by, px2, py2, 26 * U, CA(COL.plast, 120))
    Trait(bx, by, px2, py2, 2 * U, CA(COL.blanc, 120))
    Trait(px2 - dy * 26 * U, py2 + dx * 26 * U, px2 + dy * 26 * U, py2 - dx * 26 * U, 6 * U, CA(COL.plast, 200))
    -- le tube branche
    local tb = G.t.branche
    if tb and tb.etat == "branche" then
        DessinerTubeAxe(G, bx - dx * 8 * U, by - dy * 8 * U, dx, dy, tb, U, 96 * U)
    end
    -- le tube qui se remplit
    if G.temps == 5 and tb and tb.etat == "branche" then
        Arc(G.t.gx + sx, G.t.gy + sy, 36 * U, 4 * U, -pi * 0.5, -pi * 0.5 + TAU * tb.plein, CA(COL.sang2, 230))
    end
end

local function DessinerHematome(G, sx, sy)
    if not G.m then return end
    local U = G.U
    if G.hemat > 0.02 then
        Tache(G.m.x + sx + 6 * U, G.m.y + sy + 4 * U, (16 + 46 * min(1.5, G.hemat)) * U, COL.hemat, 110 * min(1, G.hemat + 0.3))
    end
    local r = G.r
    if r.saign > 0.02 then
        Tache(G.m.x + sx, G.m.y + sy, (6 + 18 * r.saign) * U, COL.sang, 200)
    end
end

local function DessinerSoins(G, sx, sy, mx, my)
    if G.temps ~= 6 or not G.m then return end
    local U, r = G.U, G.r
    local x, y = G.m.x + sx, G.m.y + sy
    if r.phase == "pansement" or r.phase == "fini" then
        local f = OutCubic((G.clock - r.fin) / 0.6)
        Boite(x - 34 * U * f, y - 14 * U, 68 * U * f, 28 * U, 7 * U, CA(COL.pansem, 255))
        Boite(x - 12 * U * f, y - 9 * U, 24 * U * f, 18 * U, 4 * U, CA(COL.blanc, 230))
    elseif r.phase ~= "compresse" then
        Boite(x - 22 * U, y - 22 * U, 44 * U, 44 * U, 6 * U, CA(COL.coton, 240))
        if r.phase == "compression" then
            local f = r.comp / T.compression
            Arc(x, y, 34 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * f, CA(COL.vert, 230))
            if G.gauche and Dist(mx, my, G.m.x, G.m.y) <= 32 * G.U then
                Rond(x, y, 10 * U, CA(COL.sang, 60 + 60 * f))
            end
        end
    end
end

local function DessinerParticules(G)
    for k = 1, #G.parts do
        local q = G.parts[k]
        if q.vie > 0 then
            local f = q.vie / q.duree
            if q.genre == P_SANG then
                Rond(q.x, q.y, q.taille, CA(COL.sang2, 230 * f))
            elseif q.genre == P_ETINC then
                Rond(q.x, q.y, q.taille * f, CA(COL.blanc, 160 * f))
            else
                Rond(q.x, q.y, q.taille * (2 - f), CA(COL.dim, 80 * f))
            end
        end
    end
end

-- ── Le moniteur du patient ──────────────────────────────────────────────────
local function DessinerMoniteur(p, G)
    local M, U = G.mon, G.U
    Boite(M.x, M.y, M.w, M.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, M.x, M.y, M.w, M.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("PATIENT", F_SMALL, M.x + 16 * U, M.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, M.x + 16 * U, M.y + 28 * U, CA(COL.texte, 255))
    -- le coeur
    local f = G.batt and clamp((G.clock - G.batt) / 0.3, 0, 1) or 1
    local hx, hy = M.x + M.w - 128 * U, M.y + 34 * U
    Rond(hx, hy, (9 + 4 * (1 - f)) * U, CA(COL.rouge, 220))
    SimpleText(Txt(G, "bpm", floor(G.bpm or 70), "%d"), F_NUM, M.x + M.w - 50 * U, M.y + 14 * U,
        CA(COL.vert, 255), TA_R)
    SimpleText("BPM", F_SMALL, M.x + M.w - 16 * U, M.y + 22 * U, CA(COL.dim, 230), TA_R)
    -- l'ECG qui defile
    local x0, y0, lw, lh = M.x + 16 * U, M.y + 92 * U, M.w - 32 * U, 34 * U
    local n = #G.ecg
    local px, py
    for k = 1, n do
        local idx = (G.ecgI + k - 1) % n + 1
        local x = x0 + (k - 1) / (n - 1) * lw
        local y = y0 - G.ecg[idx] * lh
        if px then Trait(px, py, x, y, 2 * U, CA(COL.vert, 60 + 190 * (k / n))) end
        px, py = x, y
    end
    -- anxiete, garrot
    local by = M.y + M.h - 40 * U
    SimpleText("ANXIÉTÉ", F_SMALL, M.x + 16 * U, by - 2 * U, CA(COL.dim, 230))
    Boite(M.x + 16 * U, by + 18 * U, 180 * U, 8 * U, 4 * U, CA(COL.noir, 170))
    local s = G.stress
    Boite(M.x + 16 * U, by + 18 * U, 180 * U * s, 8 * U, 4 * U,
        s < 0.5 and CM(COL.vert, COL.ambre, s * 2, 240) or CM(COL.ambre, COL.rouge, (s - 0.5) * 2, 240))
    local gtxt, gcol = "GARROT —", COL.dim
    if G.g.pose and not G.t.garrotOff then
        local sec = floor(G.clock - G.g.t0)
        gtxt = Txt(G, "garrot", sec, "GARROT %02ds")
        gcol = sec >= T.garrot_max and COL.rouge or (sec >= T.garrot_max - 12 and COL.ambre or COL.texte)
    elseif G.t.garrotOff then
        gtxt, gcol = "GARROT RELÂCHÉ", COL.vert
    end
    SimpleText(gtxt, F_SMALL, M.x + M.w - 16 * U, by - 2 * U, CA(gcol, 240), TA_R)
    local etat = G.dort and "SOUS ANESTHÉSIE" or (G.plates and "VEINES PLATES" or nil)
    if etat then SimpleText(etat, F_SMALL, M.x + M.w - 16 * U, by + 16 * U, CA(COL.ambre, 240), TA_R) end
    if G.sursautA and floor(G.clock * 8) % 2 == 0 then
        SimpleText("LE PATIENT SE CRISPE", F_SUB, M.x + M.w * 0.5, M.y + 58 * U, CA(COL.rouge, 255), TA_C)
    end
end

-- ── La coupe : ce que l'aiguille traverse ──────────────────────────────────
local function DessinerCoupe(p, G)
    local C, U = G.coupe, G.U
    Boite(C.x, C.y, C.w, C.h, 12 * U, CA(COL.panneau, 235))
    SimpleText("COUPE — PLI DU COUDE", F_SMALL, C.x + 16 * U, C.y + 10 * U, CA(COL.dim, 230))
    local ix, iy, iw, ih = C.x + 10 * U, C.y + 40 * U, C.w - 20 * U, C.h - 50 * U
    local mm = 17 * U
    local y0 = iy + 30 * U
    render.SetScissorRect(ix, iy, ix + iw, iy + ih, true)
    -- l'air au-dessus
    Boite(ix, iy, iw, y0 - iy, 0, CA(COL.fond, 255))
    -- les couches
    Boite(ix, y0, iw, 0.6 * mm, 0, CA(G.peau, 255))
    Boite(ix, y0 + 0.6 * mm, iw, 1.6 * mm, 0, CA(COL.derme, 255))
    Boite(ix, y0 + 2.2 * mm, iw, ih, 0, CA(COL.graisse, 235))
    for k = 1, #G.adipo do
        local a = G.adipo[k]
        Cercle(ix + a.x * iw, y0 + a.z * mm, a.r, max(1, 1.2 * U), CA(COL.noir, 28))
    end
    local v = G.m and G.m.veine
    local n = G.n
    local ex = ix + iw * 0.66
    if v then
        local zc, rl = v.zc, v.rl
        local vy = y0 + zc * mm
        local va = 255
        -- l'artere, sous la basilique
        if v.artere then
            local az = zc + rl + 2.6 + 1.4
            local pul = G.batt and (1 - clamp((G.clock - G.batt) / 0.25, 0, 1)) or 0
            local ar = (1.4 + 0.25 * pul) * mm
            Boite(ix, y0 + az * mm - ar, iw, ar * 2, 0, CA(COL.artere, 235))
            SimpleText("ARTÈRE", F_SMALL, ix + 8 * U, y0 + az * mm - 8 * U, CA(COL.blanc, 200))
        end
        Boite(ix, vy - rl * mm - 2 * U, iw, rl * 2 * mm + 4 * U, 0, CA(COL.hemat, va * 0.8))
        Boite(ix, vy - rl * mm, iw, rl * 2 * mm, 0, CA(COL.sang, va))
        for k = 1, #G.globules do
            local g = G.globules[k]
            local x = ix + ((g.x - G.clock * 0.08) % 1) * iw
            Rond(x, vy + g.dz * rl * mm, 3 * U, CA(COL.sang2, va * 0.8))
        end
        SimpleText(v.nom, F_SMALL, ix + 8 * U, vy - rl * mm - 4 * U, CA(COL.blanc, 210), TA_L, TEXT_ALIGN_BOTTOM or 4)
        -- l'hematome
        if G.hemat > 0.02 then
            local tx = ex - n.prof * cos(rad(n.angle)) * mm
            Tache(tx, vy + rl * mm, (20 + 40 * min(1.5, G.hemat)) * U, COL.hemat, 120)
        end
    end
    -- l'aiguille
    if G.temps >= 4 and v and not n.sortie then
        local a = rad(n.angle)
        local ca, sa = cos(a), sin(a)
        local tx, ty
        if n.entree or G.temps > 4 then
            tx, ty = ex - n.prof * ca * mm, y0 + n.prof * sa * mm
        else
            tx, ty = ex + 10 * U * ca, y0 - 10 * U * sa
        end
        local bx, by = tx + ca * 420 * U, ty - sa * 420 * U
        Trait(tx, ty, bx, by, 4 * U, CA(COL.acier, 255))
        Trait(tx, ty, bx, by, 1.4 * U, CA(COL.blanc, 170))
        Tri(tx, ty, tx + ca * 10 * U, ty - sa * 10 * U - 3 * U, tx + ca * 10 * U, ty - sa * 10 * U + 3 * U,
            CA(COL.acier, 255))
        -- l'angle, et la plage juste
        local r = 46 * U
        Arc(ex, y0, r, 3 * U, -rad(T.angle_bon_max), -rad(T.angle_bon_min), CA(COL.vert, 120))
        Arc(ex, y0, r - 6 * U, 2 * U, -a, 0, CA(COL.blanc, 160))
        SimpleText(Txt(G, "angle", n.angle, "%d°"), F_SMALL, ex + r + 8 * U, y0 - 22 * U, CA(COL.texte, 240))
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    RNDX.DrawOutlined(12 * U, C.x, C.y, C.w, C.h, CA(COL.bord, 255), max(1, 1.5 * U))

    -- ce que dit la pointe
    if G.temps == 4 and v then
        local z = PH.Profondeur(G)
        local etat, col = "AU-DESSUS DE LA PEAU", COL.dim
        if n.entree then
            if n.artere then etat, col = "ARTÈRE !", COL.rouge
            elseif n.dans then etat, col = "REFLUX — RELÂCHEZ", COL.vert
            elseif n.transfix then etat, col = "VEINE TRAVERSÉE — RECULEZ", COL.rouge
            elseif z < 0.6 then etat, col = "ÉPIDERME", COL.texte
            elseif z < 2.2 then etat, col = "DERME", COL.texte
            else etat, col = "HYPODERME", COL.texte end
        end
        SimpleText(etat, F_SUB, C.x + 16 * U, C.y + C.h - 6 * U, CA(col, 255), TA_L, TEXT_ALIGN_BOTTOM or 4)
        SimpleText(Txt(G, "prof", floor(z * 10 + 0.5) / 10, "%.1f mm"), F_SUB, C.x + C.w - 16 * U,
            C.y + C.h - 6 * U, CA(COL.texte, 230), TA_R, TEXT_ALIGN_BOTTOM or 4)
    end
end

-- ── Le portoir ──────────────────────────────────────────────────────────────
local function DessinerTubeDebout(G, x, y, tb, U, a)
    local h = 140 * U
    Boite(x - 13 * U, y + 10 * U, 26 * U, h, 12 * U, CA(COL.verre, 70 * a / 255))
    if tb.plein > 0 then
        local f = tb.plein
        Boite(x - 10 * U, y + 10 * U + (h - 4 * U) * (1 - f), 20 * U, (h - 4 * U) * f, 9 * U, CA(COL.sang, a))
    end
    Boite(x - 9 * U, y + 50 * U, 18 * U, 50 * U, 3 * U, CA(COL.blanc, 150 * a / 255))
    Boite(x - 16 * U, y - 6 * U, 32 * U, 24 * U, 6 * U, CA(tb.bouchon, a))
    RNDX.DrawOutlined(12 * U, x - 13 * U, y + 10 * U, 26 * U, h, CA(COL.blanc, 80 * a / 255), max(1, U))
end

local function DessinerPortoir(p, G, mx, my)
    local R, U = G.rack, G.U
    Boite(R.x, R.y, R.w, R.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, R.x, R.y, R.w, R.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("PORTOIR", F_SMALL, R.x + 16 * U, R.y + 10 * U, CA(COL.dim, 230))
    -- l'ordre de prelevement d'un laboratoire
    local lx = R.x + R.w - 16 * U
    for i = #G.legende, 1, -1 do
        local l = G.legende[i]
        Rond(lx - 6 * U, R.y + 19 * U, 6 * U, CA(l.col, 255))
        lx = lx - 18 * U
    end
    SimpleText("ORDRE", F_SMALL, lx - 4 * U, R.y + 10 * U, CA(COL.dim, 200), TA_R)
    for _, tb in ipairs(G.tubes) do
        if tb.etat == "portoir" or tb.etat == "plein" then
            local survol = G.temps == 5 and tb.etat == "portoir" and abs(mx - tb.x) <= 22 * U
                and my >= tb.y - 10 * U and my <= tb.y + 150 * U
            if survol then Rond(tb.x, tb.y + 70 * U, 46 * U, CA(COL.accent, 30)) end
            DessinerTubeDebout(G, tb.x, tb.y, tb, U, 255)
            SimpleText(tb.nom, F_SMALL, tb.x, tb.y + 154 * U, CA(tb.etat == "plein" and COL.vert or COL.dim, 230), TA_C)
        elseif tb.etat == "vol" and G.m then
            local _, _, _, _, gx, gy = PH.Aiguille(G, mx, my)
            local f = OutCubic(tb.vol / T.vol_tube)
            DessinerTubeDebout(G, tb.x + (gx - tb.x) * f, tb.y + (gy - 70 * U - tb.y) * f, tb, U, 255 * (1 - f * 0.6))
        end
    end
end

-- ── Le plateau des temps ────────────────────────────────────────────────────
local function DessinerPlateau(p, G)
    local P, U = G.plateau, G.U
    local n = #ETAPES
    local gap = 14 * U
    local cw = (P.w - gap * (n - 1)) / n
    for i = 1, n do
        local x = P.x + (i - 1) * (cw + gap)
        local fait, cour = i < G.etape, i == G.etape
        local col = fait and COL.vert or (cour and COL.accent or COL.dim)
        Boite(x, P.y, cw, P.h, 10 * U, CA(COL.panneau, cour and 245 or 200))
        if cour then
            local pul = 0.5 + 0.5 * sin(p.Clock * 4)
            RNDX.DrawOutlined(10 * U, x, P.y, cw, P.h, CA(COL.accent, 140 + 100 * pul), max(1, 2 * U))
        end
        local cx0, cy0 = x + 30 * U, P.y + P.h * 0.5
        Rond(cx0, cy0, 15 * U, CA(col, fait and 230 or 200))
        if fait then
            Trait(cx0 - 7 * U, cy0, cx0 - 2 * U, cy0 + 5 * U, 3 * U, CA(COL.fond, 255))
            Trait(cx0 - 2 * U, cy0 + 5 * U, cx0 + 7 * U, cy0 - 5 * U, 3 * U, CA(COL.fond, 255))
        else
            SimpleText(NUMS[i], F_SMALL, cx0, cy0, CA(COL.fond, 255), TA_C, TEXT_ALIGN_CENTER)
        end
        SimpleText(ETAPES[i].court, F_SMALL, x + 56 * U, P.y + P.h * 0.5, CA(col, 240), TA_L, TEXT_ALIGN_CENTER)
    end
end

-- ── Le bandeau d'un temps ───────────────────────────────────────────────────
local function DessinerBandeau(p, G)
    if G.trans <= 0 or not G.temps then return end
    local U = G.U
    local age = p.Clock - (G.transDebut or 0)
    local entree = OutCubic(age / 0.3)
    local sortie = clamp((T.transition - age) / 0.25, 0, 1)
    local a = 255 * min(entree, sortie)
    local x = G.zone.x + G.zone.w * 0.5
    local y = G.zone.y + G.zone.h * 0.5
    Boite(G.zone.x, y - 46 * U, G.zone.w, 92 * U, 0, CA(COL.noir, 150 * a / 255))
    Trait(x - G.zone.w * 0.5 * entree, y + 40 * U, x + G.zone.w * 0.5 * entree, y + 40 * U, 2 * U, CA(COL.accent, a))
    SimpleText(Txt(G, "bandeau", G.etape, "TEMPS %d"), F_SMALL, x, y - 30 * U, CA(COL.accent, a), TA_C)
    SimpleText(ETAPES[G.etape].titre, F_TITRE, x + (1 - entree) * 60 * U, y + 4 * U, CA(COL.texte, a), TA_C, TEXT_ALIGN_CENTER)
end

local function Paint(p, w, h, ox, oy)
    local G = p.G
    if not G or G.erreur then return end
    local mx, my = p:CursorPos()
    local U = G.U
    -- le bras tremble un peu quand le patient va sursauter
    local tx = G.sursautA and math.Rand(-1.5, 1.5) * U or 0
    local sx, sy = ox + tx, oy

    DessinerFond(p, G)
    local lx, ly = Point(G, U_PLI, 0)
    Lueur(lx + sx, ly + sy, 560 * U, CA(COL.lampe, 26))
    DessinerBras(p, G, sx, sy)
    DessinerVeines(p, G, sx, sy)
    DessinerZone(G, sx, sy)
    DessinerHematome(G, sx, sy)
    if G.temps == 2 then DessinerTraces(G, sx, sy) end
    DessinerGarrot(p, G, sx, sy)
    DessinerAiguille(p, G, sx, sy, mx, my)
    DessinerSoins(G, sx, sy, mx, my)
    DessinerParticules(G)

    -- les bords du champ se fondent dans le noir
    local Z = G.zone
    for k = 0, 9 do
        local a = 255 * (1 - k / 10) ^ 2
        surface.SetDrawColor(CA(COL.fond, a))
        surface.DrawRect(Z.x - 40 * U + k * 12 * U, Z.y, 12 * U, Z.h)
        surface.DrawRect(Z.x + Z.w - (k + 1) * 12 * U, Z.y, 12 * U, Z.h)
    end

    DessinerMoniteur(p, G)
    DessinerCoupe(p, G)
    DessinerPortoir(p, G, mx, my)
    DessinerPlateau(p, G)

    -- l'information du moment (ce n'est pas une erreur : ambre, pas rouge)
    if G.info and p.Clock - (G.infoT or -9) < 3 then
        local a = 255 * clamp(3 - (p.Clock - G.infoT), 0, 1)
        SimpleText(G.info, F_SUB, G.zone.x + G.zone.w * 0.5, G.plateau.y - 14 * U, CA(COL.ambre, a), TA_C,
            TEXT_ALIGN_BOTTOM or 4)
    end
    DessinerBandeau(p, G)
end

-- ── Le curseur : l'instrument du temps ──────────────────────────────────────
local function Curseur(p, mx, my)
    local G = p.G
    if not G or G.erreur then return end
    local U = G.U
    local tps = G.temps
    if tps == 2 then
        -- le doigt gante
        Trait(mx + 18 * U, my + 46 * U, mx + 3 * U, my + 7 * U, 22 * U, CA(COL.latex, 235))
        Rond(mx + 2 * U, my + 4 * U, 11 * U, CA(COL.latex, 245))
        Rond(mx + 4 * U, my + 1 * U, 5 * U, CA(COL.blanc, 90))
        if (G.palpe or 0) > 0.35 then Cercle(mx, my, (16 + 6 * G.palpe) * U, 2 * U, CA(COL.accent, 220 * G.palpe)) end
    elseif tps == 3 and G.d and not G.d.seche and G.d.cx then
        -- la compresse imbibee, qui passe d'elle-meme
        local cx, cy = G.d.cx, G.d.cy
        Boite(cx - 16 * U, cy - 16 * U, 32 * U, 32 * U, 8 * U, CA(COL.coton, 245))
        Boite(cx - 12 * U, cy - 12 * U, 24 * U, 24 * U, 6 * U, CA(COL.iode, 150))
        Rond(mx, my, 4 * U, CA(COL.accent, 255))
    elseif tps == 6 and G.r.phase == "compresse" then
        Boite(mx - 22 * U, my - 22 * U, 44 * U, 44 * U, 6 * U, CA(COL.coton, 200))
    elseif tps == 4 and G.n and not G.n.entree then
        Cercle(mx, my, 10 * U, 1.5 * U, CA(COL.accent, 200))
    else
        Rond(mx, my, 4 * U, CA(COL.accent, 255))
        Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
    end
end

ARK_MED_MG.Register("prise_de_sang", {
    name = "PRISE DE SANG",
    hint = "",
    limit = 150, maxErr = 5,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Wheel = Wheel,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
    TEMPS = TEMPS,
})

