-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_transfusion.lua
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
--  ARK_MEDICAL — LA POSE D'UNE TRANSFUSION (minijeu « transfusion »)
--
--  Cinq temps, comme a l'hopital, chacun en un ou deux gestes :
--
--    1 controle ultime   la carte au lit du patient : piquer le doigt, ouvrir le
--                        segment de la poche (les reactifs se melangent seuls),
--                        puis LIRE l'agglutination et designer les deux groupes.
--                        Une poche incompatible se voit ici : on l'ecarte, ou on
--                        la pose en connaissance de cause
--    2 ligne             percer la poche, presser la chambre, tenir le clamp
--                        ouvert le temps de la purge et le relacher a temps
--    3 catheter          enfoncer jusqu'au reflux, relacher : le catheter
--                        glisse, le mandrin sort, le garrot se desserre, on
--                        branche
--    4 debit             la molette du clamp : 20 a 30 gouttes par minute, tenues
--    5 surveillance      les premieres minutes au moniteur ; un rejet se
--                        declare (fievre, pouls, douleurs lombaires) et il
--                        faut arreter a temps
--
--  Les temps imposes vivent dans ARK_MED_TRANSFU.Tempo (sh_medical_transfusion),
--  le bras et les primitives dans ARK_MED_DESSIN (cl_medical_dessin). Les
--  issues du geste : success (posee, surveillee), refus (poche ecartee au
--  controle), arret (transfusion arretee), choc (rejet laisse couler), fail.
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local D = ARK_MED_DESSIN
local RNDX = include("rndx.lua")
local IsValid = IsValid
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
local sin, cos, atan2, pi, clamp, rad = math.sin, math.cos, math.atan2, math.pi, math.Clamp, math.rad
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_B = TEXT_ALIGN_BOTTOM or 4
local TAU = pi * 2
local F_TITRE, F_SUB, F_SMALL, F_NUM = "ARK_MG_Title", "ARK_MG_Sub", "ARK_MG_Small", "ARK_MG_Num"

local COL = D.COL
local CA, CM, OutCubic = D.CA, D.CM, D.OutCubic
local Rond, Cercle, Boite, Trait, Quad, Tri, Arc, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Tri, D.Arc, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur
local Emettre, Gerbe = D.Emettre, D.Gerbe
local P_SANG, P_ETINC = D.P_SANG, D.P_ETINC
local BR = D.Bras

local C2 = {
    antiA  = Color(70, 128, 220),  antiB  = Color(228, 196, 58),
    antiD  = Color(200, 206, 214), carte  = Color(244, 242, 236),
    carte2 = Color(214, 210, 200), encre  = Color(40, 44, 52),
    poche  = Color(116, 12, 20),   poche2 = Color(164, 28, 36),
    etiq   = Color(246, 246, 240), tige   = Color(170, 176, 184),
    chambre = Color(214, 232, 238), roul  = Color(84, 92, 102),
    gaine  = Color(236, 240, 244), embase = Color(64, 168, 108),
    pans   = Color(200, 222, 232), rose   = Color(232, 176, 170),
    caillot = Color(96, 6, 12),
    solute = Color(196, 226, 240), solute2 = Color(226, 242, 250),
    sacSolute = Color(214, 232, 240),
}
local REACTIF = { A = C2.antiA, B = C2.antiB, D = C2.antiD }
local NOM_REACTIF = { A = "ANTI-A", B = "ANTI-B", D = "ANTI-D" }

-- Chaque temps est une SCENE. La transfusion les joue toutes ; la pose d'une
-- perfusion (soluté) n'en garde que trois : ligne, catheter, debit.
local E = {
    controle = { scene = "controle", court = "CONTRÔLE", titre = "CONTRÔLE ULTIME AU LIT DU PATIENT",
      hint = "Piquez le doigt du patient et ouvrez le segment de la poche, puis lisez la carte." },
    ligne = { scene = "ligne", court = "LIGNE", titre = "PRÉPARATION DE LA LIGNE",
      hint = "Percez la poche, pressez la chambre, puis tenez le clamp ouvert pour purger." },
    catheter = { scene = "catheter", court = "CATHÉTER", titre = "POSE DU CATHÉTER",
      hint = "Clic maintenu sur le repère, glissez vers la pointe jusqu'au reflux, puis relâchez." },
    debit = { scene = "debit", court = "DÉBIT", titre = "RÉGLAGE DU DÉBIT",
      hint = "Tournez la molette du clamp : 20 à 30 gouttes par minute, et tenez ce débit." },
    surveillance = { scene = "surveillance", court = "SURVEILLER", titre = "SURVEILLANCE DES PREMIÈRES MINUTES",
      hint = "Surveillez le patient. Au moindre signe de rejet, maintenez ARRÊTER." },
    debit_perf = { scene = "debit", court = "DÉBIT", titre = "RÉGLAGE DU DÉBIT",
      hint = "Tournez la molette du clamp : 35 à 50 gouttes par minute (un litre en huit heures)." },
}
local MODES = {
    transfusion = { E.controle, E.ligne, E.catheter, E.debit, E.surveillance },
    perfusion   = { E.ligne, E.catheter, E.debit_perf },
}
local TEMPS = MODES.transfusion

local GROUPES = { "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-" }
local NUMS = { "1", "2", "3", "4", "5" }
local LEGENDE = {
    "Grumeaux rouges = l'antigène est là.",
    "Mélange lisse = il n'y est pas.",
    "Grumeaux en ANTI-A seul  → groupe A",
    "Grumeaux en ANTI-B seul  → groupe B",
    "Dans les deux  → AB      Aucun  → O",
    "Grumeaux en ANTI-D  → rhésus +",
}
local SIGNES = { "Fièvre, frissons", "Pouls qui s'emballe", "Tension qui chute", "Douleurs lombaires" }

local function Bosse(f, c, l) local x = (f - c) / l return math.exp(-x * x) end

local T, XF
local PH = {}

-- ── Utilitaires du geste ────────────────────────────────────────────────────

local function Info(p, G, msg) G.info, G.infoT = msg, p.Clock end

local function Douleur(G, d)
    if G.dort then return end
    G.stress = clamp(G.stress + d, 0, 1)
end

local function Avancer(p, G, n)
    G.temps = n
    G.scene = G.etapes[n].scene
    G.trans = T.transition
    G.transDebut = p.Clock
    p.Titre, p.Hint = G.etapes[n].titre, G.etapes[n].hint
    Son("buttons/lightswitch2.wav", 110 + n * 6, 0.35)
end

--- Une issue qui n'est ni une reussite ni un echec ordinaire (poche ecartee,
--- transfusion arretee, choc). Le cadre affiche `msg`, en vert si `vert`.
local function Terminer(p, issue, msg, vert)
    if p.Done then return end
    p.Done, p.DoneAt, p.Msg, p.DoneVert = issue, p.Clock, msg, vert
    p.Score = 1
    Son(vert and "slayn/arkaia/arkaia_medical/heal_2.wav" or "buttons/button10.wav", vert and 110 or 60, 0.8)
    if p.Cb then p.Cb(issue, 1) end
    if timer and timer.Simple then
        timer.Simple(2.6, function() if IsValid(p) and p.Remove then p:Remove() end end)
    end
end

local function Score(p)
    return clamp(1 - (p.Errors / max(1, p.MaxErr)) * 0.8, 0.35, 1)
end

--- Le temps suivant ; apres le dernier, le geste est reussi.
local function Suivant(p, G)
    if G.temps < #G.etapes then Avancer(p, G, G.temps + 1) else p:Win(Score(p)) end
end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    XF = ARK_MED_TRANSFU
    T = XF and XF.Tempo
    if not (T and D and BR) then p.G = { erreur = true } return end

    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        dort = cfg.dort == true,
        bl = clamp(tonumber(cfg.bl) or 100, 0, 100),
        pat = isstring(cfg.pat) and cfg.pat or "PATIENT",
        donneur = isstring(cfg.donneur) and cfg.donneur or "?",
        recu = isstring(cfg.recu) and cfg.recu or "O+",
        donne = isstring(cfg.donne) and cfg.donne or "O+",
        hemat = 0, hematCible = 0, ecg = {}, ecgI = 1, ecgAcc = 0, coeur = math.random(),
    }
    -- la pose d'une perfusion : une poche de solute, pas de sang
    G.inj = isstring(cfg.inj) and cfg.inj or nil
    G.mode = cfg.mode == "perfusion" and "perfusion" or "transfusion"
    G.perf = G.mode == "perfusion"
    G.etapes = MODES[G.mode]
    G.compatible = G.perf or XF.Compatible(G.recu, G.donne)
    G.liq = G.perf and C2.solute or COL.sang
    G.liq2 = G.perf and C2.solute2 or COL.sang2
    G.debitMin = G.perf and T.perf_debit_min or T.debit_min
    G.debitMax = G.perf and T.perf_debit_max or T.debit_max
    -- libelles prepares une fois : rien ne se concatene au dessin
    G.sangDe = "Sang de " .. G.donneur
    G.pocheTxt = G.donne .. "  ·  " .. G.donneur
    G.incompatTxt = "INCOMPATIBLE : POCHE " .. G.donne .. " → " .. G.recu
    G.plates = G.bl < 40
    G.stress = G.dort and 0 or math.Rand(0.15, 0.4)
    p.G = G
    for k = 1, 120 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    for k = 1, 160 do G.ecg[k] = 0 end

    local function X(v) return G.cx + v * U end
    local function Y(v) return G.oy + v * U end
    G.zone = { x = X(-930), y = Y(150), w = 1310 * U, h = 720 * U }
    G.mon = { x = X(410), y = Y(150), w = 480 * U, h = 200 * U }
    G.fiche = { x = X(410), y = Y(365), w = 480 * U, h = 150 * U }
    G.ctx = { x = X(410), y = Y(530), w = 480 * U, h = 345 * U }
    G.plateau = { x = X(-930), y = Y(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone

    -- 1. la carte de controle ultime
    local carte = { x = Z.x + 40 * U, y = Z.y + 30 * U, w = 1230 * U, h = 470 * U }
    G.carte = carte
    local rangs = {}
    for r = 1, 2 do
        local ry = carte.y + (r == 1 and 130 or 340) * U
        local grp = r == 1 and G.recu or G.donne
        local ant = XF.Antigenes(grp)
        local puits = {}
        for k, a in ipairs({ "A", "B", "D" }) do
            local amas = {}
            for j = 1, 22 do
                amas[j] = { a = math.Rand(0, TAU), rf = sqrt(math.random()) * 0.8, s = math.Rand(3, 8) * U }
            end
            puits[k] = { ant = a, x = carte.x + (520 + (k - 1) * 200) * U, y = ry, r = 70 * U,
                agglu = ant[a], depot = false, mix = 0, travel = 0, amas = amas }
        end
        rangs[r] = { y = ry, grp = grp, puits = puits, source = false,
            sx = carte.x + 270 * U, sy = ry }
    end
    G.c = { rangs = rangs, choix = {}, lu = false, decision = false }
    G.chipsY = { carte.y + carte.h + 30 * U, carte.y + carte.h + 86 * U }
    G.chipX0, G.chipW, G.chipH, G.chipGap = carte.x + 160 * U, 96 * U, 42 * U, 10 * U
    G.valider = { x = carte.x + 1030 * U, y = G.chipsY[1], w = 190 * U, h = 98 * U }
    G.choixBoutons = {
        ecarter = { x = carte.x + 250 * U, y = carte.y + 270 * U, w = 330 * U, h = 64 * U },
        poser   = { x = carte.x + 650 * U, y = carte.y + 270 * U, w = 330 * U, h = 64 * U },
    }

    -- 2. la ligne de transfusion
    local pole = Z.x + 330 * U
    local l = {
        pole = pole, sacY = Z.y + 30 * U, sacW = 190 * U, sacH = 200 * U,
        portX = pole, portY = Z.y + 244 * U,
        restX = pole + 240 * U, restY = Z.y + 304 * U,
        plante = false, roul = 0, niv = 0, nivAff = 0, front = 0, purge = false,
        tient = false, deborde = 0,
    }
    l.sx, l.sy = l.restX, l.restY
    -- la tubulure, relative a la pointe du perforateur
    local ctrl = { { 0, 160 }, { 0, 250 }, { 0, 330 }, { 70, 400 }, { 260, 428 }, { 520, 432 }, { 800, 432 } }
    local pts = BR.Courbe(ctrl, 60)
    local long, cum = 0, { 0 }
    for i = 2, #pts do
        long = long + Dist(pts[i - 1].u, pts[i - 1].v, pts[i].u, pts[i].v)
        cum[i] = long
    end
    for i = 1, #pts do pts[i].s = cum[i] / long end
    l.chemin = pts
    l.sClamp = 90 / long
    G.l = l

    -- 3. le bras (meme bras que la prise de sang)
    G.ax0, G.ax1, G.ay = X(-900), X(360), Y(520)
    G.g = { tension = 0.66, pose = true }
    BR.Nouveau(G, G.plates and 0.75 or 1)
    G.gonflement = 1
    local med
    for _, v in ipairs(G.veines) do if v.id == "mediane" then med = v end end
    local best, bi = -1, 1
    for i = 3, #med.pts - 2 do
        local q = med.pts[i]
        if q.u >= 0.33 and q.u <= 0.66 then
            local da = BR.Proche(G.artere, q.x, q.y)
            if da > best then best, bi = da, i end
        end
    end
    G.m = { veine = med, i = bi, x = med.pts[bi].x, y = med.pts[bi].y }
    G.k = { phase = "aiguille", angle = 25, prof = 0, entree = false, cath = 0, flash = 0,
        comp = 0, garrot = true, branche = false }

    -- 4. le debit
    G.d = { x = Z.x + 520 * U, y = Z.y + 150 * U, w = 170 * U, h = 380 * U,
        rx = Z.x + 900 * U, ry0 = Z.y + 150 * U, rh = 400 * U,
        o = 0, form = 0, chute = -1, n = 0, tenue = 0, aFlot = false }

    -- 5. la surveillance
    G.s = { t = 0, stop = 0 }
    G.vit = { fc = 74, sys = 122, dia = 78, temp = 36.8, spo2 = 98 }

    if G.dort then Info(p, G, "Patient sous anesthésie : il ne bougera pas.") end
    Avancer(p, G, 1)
end

-- ── Ce qu'il faut savoir pour jouer (lu aussi par le banc) ─────────────────

function PH.Chip(G, r, k)
    local x = G.chipX0 + (k - 1) * (G.chipW + G.chipGap)
    return x, G.chipsY[r], G.chipW, G.chipH
end

function PH.Dans(px, py, b) return px >= b.x and px <= b.x + b.w and py >= b.y and py <= b.y + b.h end

function PH.Pointe(G)
    local l = G.l
    if l.plante then return l.portX, l.portY end
    return l.sx, l.sy
end

--- Point de la tubulure a l'abscisse s (0 : sous la chambre, 1 : l'embout).
function PH.SurLigne(G, s)
    local pts = G.l.chemin
    local ox, oy = PH.Pointe(G)
    s = clamp(s, 0, 1)
    for i = 2, #pts do
        if pts[i].s >= s then
            local a, b = pts[i - 1], pts[i]
            local t = (s - a.s) / max(1e-6, b.s - a.s)
            return ox + (a.u + (b.u - a.u) * t) * G.U, oy + (a.v + (b.v - a.v) * t) * G.U
        end
    end
    local q = pts[#pts]
    return ox + q.u * G.U, oy + q.v * G.U
end

function PH.Chambre(G)
    local ox, oy = PH.Pointe(G)
    local U = G.U
    return ox - 25 * U, oy + 40 * U, 50 * U, 120 * U
end

function PH.Clamp(G)
    local x, y = PH.SurLigne(G, G.l.sClamp)
    return x, y, 56 * G.U
end

function PH.Direction(G)
    local v, i = G.m.veine, G.m.i
    local a, b = v.pts[max(1, i - 1)], v.pts[min(#v.pts, i + 1)]
    local dx, dy = a.x - b.x, a.y - b.y
    local l = max(1e-6, sqrt(dx * dx + dy * dy))
    dx, dy = dx / l, dy / l
    if dx > 0 then dx, dy = -dx, -dy end
    return dx, dy
end

local MM_ECRAN, L_AIG = 3.0, 32

--- Le catheter vu de dessus : entree, embase du catheter, poignee du mandrin.
function PH.Catheter(G, mx, my)
    local k = G.k
    local dx, dy = PH.Direction(G)
    local ex, ey
    if k.entree then ex, ey = G.m.x, G.m.y else ex, ey = mx, my end
    local f = MM_ECRAN * G.U * cos(rad(k.angle))
    local embase = max(0, L_AIG - k.prof - k.cath) * f
    local mandrin = max(0, L_AIG - k.prof) * f + 26 * G.U
    return ex, ey, ex - dx * embase, ey - dy * embase, ex - dx * mandrin, ey - dy * mandrin
end

function PH.Compression(G)
    local dx, dy = PH.Direction(G)
    return G.m.x + dx * 70 * G.U, G.m.y + dy * 70 * G.U
end

function PH.Garrot(G)
    return BR.X(G, BR.U_GARROT), BR.Y(G, BR.U_GARROT)
end

function PH.Debit(o) return 160 * max(0, o) ^ 2.4 end

function PH.Roulette(G)
    local d = G.d
    return d.rx, d.ry0 + d.rh * (1 - d.o)
end

function PH.Stop(G)
    local M = G.mon
    return { x = M.x + 16 * G.U, y = G.ctx.y + G.ctx.h - 84 * G.U, w = M.w - 32 * G.U, h = 66 * G.U }
end

-- ── 1. Le controle ultime ───────────────────────────────────────────────────
-- Piquer le doigt (ou ouvrir le segment) depose une goutte dans les trois
-- reactifs du rang, et la spatule melange d'elle-meme. Le geste qui compte est
-- la LECTURE : designer les deux groupes.
local function ControleUpdate(p, G, dt, mx, my)
    for _, r in ipairs(G.c.rangs) do
        if r.source then
            for k, q in ipairs(r.puits) do
                if q.mix < 1 then
                    q.mix = clamp((G.clock - r.auto - (k - 1) * T.melange_decal) / T.melange, 0, 1)
                    if q.mix >= 1 then Son("buttons/button14.wav", 170, 0.25) end
                end
            end
        end
    end
end

local function ToutMelange(G)
    for _, r in ipairs(G.c.rangs) do
        for _, q in ipairs(r.puits) do if q.mix < 1 then return false end end
    end
    return true
end

local function ControleClick(p, G, mx, my)
    local c = G.c
    if c.decision then
        local B = G.choixBoutons
        if PH.Dans(mx, my, B.ecarter) then
            Terminer(p, "refus", "POCHE ÉCARTÉE", true)
        elseif PH.Dans(mx, my, B.poser) then
            c.decision, G.force = false, true
            Son("buttons/button10.wav", 80, 0.5)
            Suivant(p, G)
        end
        return
    end
    for ri, r in ipairs(c.rangs) do
        if not r.source and Dist(mx, my, r.sx, r.sy) <= 44 * G.U then
            r.source, r.auto = true, G.clock
            for _, q in ipairs(r.puits) do q.depot = true end
            Son(ri == 1 and "physics/flesh/flesh_squishy_impact_hard1.wav" or "physics/plastic/plastic_box_impact_soft1.wav",
                ri == 1 and 220 or 150, 0.25)
            Son("ambient/water/drip1.wav", 130, 0.35)
            return
        end
        if not r.source then
            for _, q in ipairs(r.puits) do
                if Dist(mx, my, q.x, q.y) <= q.r then
                    Info(p, G, ri == 1 and "Piquez d'abord le doigt du patient."
                        or "Ouvrez d'abord le segment de la poche.")
                    return
                end
            end
        end
    end
    if not ToutMelange(G) then return end
    for r = 1, 2 do
        for k, g in ipairs(GROUPES) do
            local x, y, w, h = PH.Chip(G, r, k)
            if mx >= x and mx <= x + w and my >= y and my <= y + h then
                c.choix[r] = g
                Son("buttons/lightswitch2.wav", 160, 0.2)
                return
            end
        end
    end
    if PH.Dans(mx, my, G.valider) then
        if not (c.choix[1] and c.choix[2]) then
            Info(p, G, "Désignez le groupe du patient et celui de la poche.")
            return
        end
        local ok1, ok2 = c.choix[1] == G.recu, c.choix[2] == G.donne
        if not (ok1 and ok2) then
            p:Warn("Lecture fausse : relisez les puits.", 1, 6)
            if not ok1 then c.choix[1] = nil end
            if not ok2 then c.choix[2] = nil end
            return
        end
        c.lu = true
        if G.compatible then
            Info(p, G, "Contrôle conforme : la poche est compatible.")
            Suivant(p, G)
        else
            c.decision = true
            Son("buttons/blip1.wav", 70, 0.6)
        end
    end
end

-- ── 2. La ligne ─────────────────────────────────────────────────────────────
-- Trois gestes : percer la poche, presser la chambre, tenir le clamp ouvert le
-- temps de la purge. Le clamp est ferme d'origine ; on le relache quand le
-- liquide atteint la zone verte, au bout de la tubulure.
local function LigneUpdate(p, G, dt, mx, my)
    local l = G.l
    if l.porte then l.sx, l.sy = mx, my end
    -- la roulette suit la main : ouverte tant qu'on la tient
    if l.tient then l.roul = min(1, l.roul + dt * 6) else l.roul = max(0, l.roul - dt * 6) end
    if l.nivAff < l.niv then l.nivAff = min(l.niv, l.nivAff + dt * 1.5) end

    -- la purge : le liquide descend la tubulure tant que le clamp est ouvert
    if l.plante and not l.purge and l.roul > 0.1 then
        l.front = min(1, l.front + l.roul ^ 1.5 * dt / T.purge)
        if l.front >= 1 and l.tient then
            l.deborde = l.deborde + dt
            if l.deborde >= T.purge_grace then
                if not l.goutteDit then
                    l.goutteDit = true
                    p:Warn("Le liquide goutte par terre : relâchez le clamp plus tôt.", 0.5, 4)
                end
                if math.random() < dt * 6 then
                    local x, y = PH.SurLigne(G, 1)
                    Emettre(G, x, y, 0, 40 * G.U, 0.8, 3 * G.U, G.perf and P_ETINC or P_SANG)
                end
            end
        end
    end

    if l.purge then
        if G.clock - l.finT >= T.souffle then Suivant(p, G) end
        return
    end
    -- la consigne suit le geste
    if not l.plante then
        p.Hint = "Saisissez le perforateur et plantez-le dans le port de la poche."
    elseif l.niv < T.chambre_min then
        p.Hint = "Pressez la chambre compte-gouttes (un clic) : elle se remplit."
    else
        p.Hint = "Maintenez le clamp ouvert ; relâchez quand le liquide atteint la zone verte, au bout."
    end
end

local function LigneClick(p, G, mx, my)
    local l, U = G.l, G.U
    if not l.plante then
        local px, py = PH.Pointe(G)
        if Dist(mx, my, px, py + 20 * U) <= 34 * U then l.porte = true end
        return
    end
    local x, y, w, h = PH.Chambre(G)
    if mx >= x - 6 * U and mx <= x + w + 6 * U and my >= y and my <= y + h then
        if l.niv < T.chambre_min then
            l.niv, l.presseT = (T.chambre_min + T.chambre_max) * 0.5, G.clock
            Son("ambient/water/drip3.wav", 120, 0.3)
        end
        return
    end
    local cx, cy, ch = PH.Clamp(G)
    if not l.purge and abs(mx - cx) <= 28 * U and abs(my - cy) <= ch * 0.5 + 6 * U then
        if l.niv < T.chambre_min then
            Info(p, G, "Remplissez d'abord la chambre compte-gouttes.")
            return
        end
        l.tient = true
        Son("physics/plastic/plastic_box_impact_soft1.wav", 160, 0.2)
    end
end

local function LigneRelease(p, G)
    local l = G.l
    if l.porte then
        l.porte = false
        -- la position du relacher fait foi (l'image suivante ne viendra pas)
        l.sx, l.sy = p:CursorPos()
        if Dist(l.sx, l.sy, l.portX, l.portY) <= 30 * G.U then
            l.plante = true
            Son("physics/plastic/plastic_box_impact_soft1.wav", 110, 0.5)
        else
            l.sx, l.sy = l.restX, l.restY
        end
    end
    if l.tient then
        l.tient = false
        if not l.purge and l.front >= T.purge_ok then
            l.purge, l.finT = true, G.clock
            Son("physics/plastic/plastic_box_impact_soft2.wav", 120, 0.4)
            Info(p, G, "Ligne purgée, sans air : prête à brancher.")
        end
    end
end

-- ── 3. Le catheter ──────────────────────────────────────────────────────────
-- Un seul geste d'adresse : enfoncer jusqu'au reflux, sans traverser la veine,
-- et relacher. La suite se joue d'elle-meme : le catheter glisse, le mandrin
-- sort sous la veine comprimee, le garrot se desserre, la ligne se branche.
local function CatheterUpdate(p, G, dt, mx, my)
    local k = G.k
    local v = G.m.veine
    local dx, dy = PH.Direction(G)
    local s = sin(rad(k.angle))
    local haut, bas = v.zc - v.rl, v.zc + v.rl

    if k.phase == "aiguille" then
        if k.entree and G.gauche and k.m0x then
            local voulu = max(0, k.p0 + ((mx - k.m0x) * dx + (my - k.m0y) * dy) / (12 * G.U))
            local pas = T.aiguille_vmax * dt
            k.pousse = voulu > k.prof + 0.01
            k.prof = clamp(voulu, k.prof - pas, k.prof + pas)
        else
            k.pousse = false
        end
        k.prof = clamp(k.prof, 0, 26)
        if k.entree and k.prof <= 0 then
            k.entree, k.dans = false, false
            Info(p, G, "Aiguille ressortie : visez de nouveau le repère.")
            return
        end
        if not k.entree then return end
        local z = k.prof * s
        if k.pousse then Douleur(G, dt * 0.02) end
        local dans = z >= haut and z <= bas
        if dans and not k.dans then
            Son("ambient/water/drip2.wav", 110, 0.45)
            p.Hint = "Reflux ! Relâchez : le cathéter se pose."
        end
        k.dans = dans
        if dans then k.flash = min(1, k.flash + dt * 3) k.transfix = false end
        if z > bas and not k.transfix then
            k.transfix = true
            G.hematCible = G.hematCible + 0.5
            p:Warn("Veine transfixiée : un hématome se forme. Reculez jusqu'au reflux.", 1, 9)
            Douleur(G, 0.15)
            Gerbe(G, G.m.x, G.m.y, 6, P_SANG, 60 * G.U, 2.4 * G.U)
        end

    elseif k.phase == "pose" then
        local t = G.clock - k.poseT
        k.cath = T.catheter_mm * OutCubic(t / 0.45)
        if t >= 0.45 and not k.mandrin then
            k.mandrin = true
            Son("physics/plastic/plastic_box_impact_soft1.wav", 170, 0.35)
        end
        if t >= 0.8 and k.garrot then
            k.garrot = false
            Son("physics/rubber/rubber_tire_impact_soft1.wav", 110, 0.4)
        end
        if t >= 0.95 and not k.branche then
            k.branche, k.pansT = true, G.clock
            Son("physics/plastic/plastic_box_impact_soft2.wav", 130, 0.45)
        end
        if t >= T.pose then Suivant(p, G) end
    end
end

local function CatheterClick(p, G, mx, my)
    local k = G.k
    if k.phase ~= "aiguille" then return end
    if not k.entree then
        if Dist(mx, my, G.m.x, G.m.y) <= 20 * G.U then
            k.entree, k.dans, k.transfix = true, false, false
            k.prof = 0.05
        else
            Info(p, G, "Piquez sur le repère, dans l'axe de la veine.")
            return
        end
    end
    k.m0x, k.m0y, k.p0 = mx, my, k.prof
end

local function CatheterRelease(p, G)
    local k = G.k
    if k.phase ~= "aiguille" or not k.entree then return end
    if k.dans then
        k.phase, k.poseT = "pose", G.clock
        p.Hint = "Le cathéter glisse, le mandrin sort, le garrot se desserre : on branche."
    else
        Info(p, G, k.transfix and "Trop loin : reprenez l'aiguille et reculez."
            or "Pas encore de reflux : reprenez l'aiguille et avancez.")
    end
end

-- ── 4. Le debit ─────────────────────────────────────────────────────────────
-- La molette du clamp ; les vraies gouttes tombent au rythme du reglage. Le
-- debit tenu dans la plage prescrite, c'est regle.
local function DebitUpdate(p, G, dt, mx, my)
    local d = G.d
    if d.tire then d.o = clamp(d.tire.o0 + (d.tire.y0 - my) / (1000 * G.U), 0, 1) end
    local debit = PH.Debit(d.o)
    if debit > 80 and not d.aFlot then
        d.aFlot = true
        p:Warn("Débit à flot : la poche part beaucoup trop vite.", 0.5, 4)
    end
    if d.chute >= 0 then
        d.chute = d.chute + dt / 0.3
        if d.chute >= 1 then d.chute = -1 end
    end
    d.form = d.form + dt * debit / 60
    if d.form >= 1 then
        d.form = d.form - 1
        d.chute = 0
        d.n = d.n + 1
        Son("ambient/water/drip1.wav", 150, 0.18)
    end
    if debit >= G.debitMin and debit <= G.debitMax then
        d.tenue = d.tenue + dt
        if d.tenue >= T.debit_tenue then
            Info(p, G, string.format("Débit réglé : %d gouttes par minute.", floor(debit + 0.5)))
            Suivant(p, G)
        end
    else
        d.tenue = 0
    end
end

local function DebitClick(p, G, mx, my)
    local d = G.d
    local rx, ry = PH.Roulette(G)
    if Dist(mx, my, rx, ry) <= 44 * G.U then d.tire = { y0 = my, o0 = d.o } end
end

-- ── 5. La surveillance ──────────────────────────────────────────────────────
local function Reaction(G)
    if G.compatible then return 0 end
    return clamp((G.s.t - T.reaction) / T.reaction_delai, 0, 1)
end

local function SurveillanceUpdate(p, G, dt, mx, my)
    local s = G.s
    s.t = s.t + dt
    local f = Reaction(G)
    local v = G.vit
    v.fc = 74 + 70 * f + sin(G.clock * 1.3) * 2
    v.sys, v.dia = 122 - 38 * f, 78 - 28 * f
    v.temp = 36.8 + 2.7 * f
    v.spo2 = 98 - 7 * f
    if f > 0 then Douleur(G, dt * 0.2) end

    if G.gauche and PH.Dans(mx, my, PH.Stop(G)) then
        s.stop = s.stop + dt
        if s.stop >= T.stop then
            if f > 0 then
                Terminer(p, "arret", "TRANSFUSION ARRÊTÉE À TEMPS", true)
            else
                Terminer(p, "arret", "ARRÊTÉE SANS MOTIF : POCHE PERDUE", false)
            end
            return
        end
    else
        s.stop = 0
    end

    if f >= 1 then
        Terminer(p, "choc", "CHOC TRANSFUSIONNEL", false)
    elseif G.compatible and s.t >= T.surveillance then
        p:Win(Score(p))
    end
end

-- ── Le sursaut (pendant la ponction) ───────────────────────────────────────
local function Sursaut(p, G, dt)
    local k = G.k
    if G.dort or G.scene ~= "catheter" or k.phase ~= "aiguille" or not k.entree or k.cath > 0 then G.sursautA = nil return end
    if not G.sursautA then
        local lambda = 0.03 + G.stress * G.stress * 0.45
        if math.random() < lambda * dt then G.sursautA = G.clock + 0.7 end
        return
    end
    if G.clock < G.sursautA then return end
    G.sursautA = nil
    p.Shake = 7 * G.U
    Son("physics/body/body_medium_impact_soft2.wav", 120, 0.3)
    local ampl = (G.droite and 0.5 or 1.4) * math.Rand(0.7, 1.2)
    k.prof = clamp(k.prof + (math.random() < 0.7 and ampl or -ampl), 0, 26)
end

-- ── Le cadre : mise a jour, clics ──────────────────────────────────────────
local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()

    if not G.peauLue and IsValid(p.Patient) then
        G.peauLue = true
        local c = BR.PeauDe(p.Patient)
        if c then BR.Teintes(G, c) end
    end
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.transfusion.Release(p, MOUSE_LEFT) end
        if G.droite and not input.IsMouseDown(MOUSE_RIGHT) then ARK_MED_MG.Games.transfusion.Release(p, MOUSE_RIGHT) end
    end

    -- le coeur
    if G.dort then G.stress = 0 else G.stress = max(0, G.stress - dt * 0.008) end
    local bpm = (G.scene == "surveillance" and G.vit.fc) or ((G.dort and 60 or 68) + G.stress * 50)
    if G.scene ~= "surveillance" then G.vit.fc = bpm end
    G.coeur = G.coeur + dt * bpm / 60
    if floor(G.coeur) ~= floor(G.coeur - dt * bpm / 60) then G.batt = G.clock end
    G.ecgAcc = G.ecgAcc + dt
    while G.ecgAcc >= 1 / 80 do
        G.ecgAcc = G.ecgAcc - 1 / 80
        G.ecgI = G.ecgI % #G.ecg + 1
        local f = G.coeur % 1
        G.ecg[G.ecgI] = 0.12 * Bosse(f, 0.12, 0.035) - 0.15 * Bosse(f, 0.255, 0.012) + Bosse(f, 0.28, 0.014)
            - 0.25 * Bosse(f, 0.305, 0.014) + 0.28 * Bosse(f, 0.52, 0.06)
    end

    G.hemat = G.hemat + (G.hematCible - G.hemat) * min(1, dt * 0.8)
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            if q.genre == P_SANG then q.vy = q.vy + 600 * G.U * dt end
        end
    end

    if G.trans > 0 then G.trans = G.trans - dt return end

    Sursaut(p, G, dt)
    local sc = G.scene
    if sc == "controle" then ControleUpdate(p, G, dt, mx, my)
    elseif sc == "ligne" then LigneUpdate(p, G, dt, mx, my)
    elseif sc == "catheter" then CatheterUpdate(p, G, dt, mx, my)
    elseif sc == "debit" then DebitUpdate(p, G, dt, mx, my)
    elseif sc == "surveillance" then SurveillanceUpdate(p, G, dt, mx, my) end
end

local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_LEFT then G.gauche = true end
    if mc == MOUSE_RIGHT then G.droite = true end
    if G.trans > 0 or mc ~= MOUSE_LEFT then return end
    local sc = G.scene
    if sc == "controle" then ControleClick(p, G, mx, my)
    elseif sc == "ligne" then LigneClick(p, G, mx, my)
    elseif sc == "catheter" then CatheterClick(p, G, mx, my)
    elseif sc == "debit" then DebitClick(p, G, mx, my) end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc == MOUSE_RIGHT then G.droite = false return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = false
    if G.d then G.d.tire = nil end
    if G.trans > 0 then return end
    if G.scene == "ligne" then LigneRelease(p, G)
    elseif G.scene == "catheter" then CatheterRelease(p, G) end
end

local function Wheel(p, delta)
    local G = p.G
    if not G or G.erreur or G.trans > 0 then return end
    if G.scene == "debit" then
        G.d.o = clamp(G.d.o + (delta > 0 and 0.01 or -0.01), 0, 1)
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function Panneau(G, P, titre)
    local U = G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    if titre then SimpleText(titre, F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230)) end
end

local function Bouton(G, B, texte, col, survol)
    local U = G.U
    Boite(B.x, B.y, B.w, B.h, 10 * U, CA(col, survol and 255 or 210))
    SimpleText(texte, F_SUB, B.x + B.w * 0.5, B.y + B.h * 0.5, CA(COL.fond, 255), TA_C, TEXT_ALIGN_CENTER)
end

-- ── 1. La carte ─────────────────────────────────────────────────────────────
local function DessinerPuits(G, q)
    local U = G.U
    local reac = REACTIF[q.ant]
    Rond(q.x, q.y, q.r + 4 * U, CA(C2.carte2, 255))
    if not q.depot then
        Rond(q.x, q.y, q.r, CA(reac, 200))
        Rond(q.x - q.r * 0.3, q.y - q.r * 0.35, q.r * 0.22, CA(COL.blanc, 70))
    else
        local m = q.mix
        if q.agglu then
            -- les globules s'agglutinent : des grumeaux rouges dans un fond clair
            Rond(q.x, q.y, q.r, CM(reac, C2.rose, m * 0.7, 230))
            for j = 1, #q.amas do
                local a = q.amas[j]
                local rr = q.r * a.rf
                Rond(q.x + cos(a.a) * rr, q.y + sin(a.a) * rr, a.s * (0.4 + 0.6 * m), CA(C2.caillot, 120 + 135 * m))
            end
        else
            -- pas d'antigene : un melange lisse, uniformement rouge
            Rond(q.x, q.y, q.r, CM(reac, COL.sang2, 0.35 + 0.55 * m, 240))
        end
        if m > 0 and m < 1 then
            local a = G.clock * 14
            Trait(q.x, q.y, q.x + cos(a) * q.r * 0.55, q.y + sin(a) * q.r * 0.55, 5 * U, CA(C2.tige, 255))
        end
        if m < 1 then
            Arc(q.x, q.y, q.r + 10 * U, 4 * U, -pi * 0.5, -pi * 0.5 + TAU * m, CA(COL.accent, 220))
        else
            Cercle(q.x, q.y, q.r + 8 * U, 2.5 * U, CA(COL.vert, 220))
        end
        Rond(q.x - q.r * 0.3, q.y - q.r * 0.35, q.r * 0.18, CA(COL.blanc, 50))
    end
    SimpleText(NOM_REACTIF[q.ant], F_SMALL, q.x, q.y + q.r + 12 * U, CA(C2.encre, 230), TA_C)
end

local function DessinerCarte(p, G, mx, my)
    local U, c, K = G.U, G.c, G.carte
    RNDX.DrawShadows(16 * U, K.x, K.y, K.w, K.h, CA(COL.noir, 180), 20 * U, 30 * U)
    Boite(K.x, K.y, K.w, K.h, 16 * U, CA(C2.carte, 255))
    Boite(K.x, K.y, K.w, 46 * U, 16 * U, CA(C2.encre, 255))
    SimpleText("CARTE DE CONTRÔLE ULTIME PRÉTRANSFUSIONNEL", F_SMALL, K.x + 24 * U, K.y + 14 * U, CA(COL.blanc, 240))
    for ri, r in ipairs(c.rangs) do
        SimpleText(ri == 1 and "PATIENT" or "POCHE", F_SUB, K.x + 30 * U, r.y - 52 * U, CA(C2.encre, 255))
        SimpleText(ri == 1 and G.pat or G.sangDe, F_SMALL, K.x + 30 * U, r.y - 24 * U, CA(C2.encre, 200))
        -- la source : le doigt du patient, ou le segment de la poche
        if ri == 1 then
            Trait(r.sx - 110 * U, r.sy + 30 * U, r.sx - 6 * U, r.sy + 4 * U, 40 * U, CA(G.peau, 255))
            Rond(r.sx, r.sy, 20 * U, CA(G.peau, 255))
            Rond(r.sx + 4 * U, r.sy - 4 * U, 7 * U, CA(G.peauClaire, 200))
            if r.source then
                Rond(r.sx + 10 * U, r.sy - 16 * U, 8 * U, CA(COL.sang2, 255))
            else
                Trait(r.sx + 30 * U, r.sy - 40 * U, r.sx + 70 * U, r.sy - 80 * U, 8 * U, CA(C2.tige, 255))
            end
        else
            Trait(r.sx - 80 * U, r.sy + 10 * U, r.sx + 20 * U, r.sy - 10 * U, 16 * U, CA(C2.poche2, 255))
            if r.source then Rond(r.sx + 26 * U, r.sy - 12 * U, 8 * U, CA(COL.sang2, 255)) end
        end
        local survol = not r.source and Dist(mx, my, r.sx, r.sy) <= 44 * U
        if not r.source then
            Cercle(r.sx, r.sy, (34 + 3 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, survol and 255 or 160))
            SimpleText(ri == 1 and "PIQUER" or "OUVRIR", F_SMALL, r.sx, r.sy + 46 * U, CA(COL.accent, 220), TA_C)
        end
        for _, q in ipairs(r.puits) do DessinerPuits(G, q) end
    end

    -- la lecture
    if ToutMelange(G) and not c.decision then
        for ri = 1, 2 do
            local _, y0 = PH.Chip(G, ri, 1)
            SimpleText(ri == 1 and "PATIENT" or "POCHE", F_SMALL, K.x, y0 + G.chipH * 0.5, CA(COL.dim, 230), TA_L, TEXT_ALIGN_CENTER)
            for k, g in ipairs(GROUPES) do
                local x, y, w, h = PH.Chip(G, ri, k)
                local sel = c.choix[ri] == g
                local sv = mx >= x and mx <= x + w and my >= y and my <= y + h
                Boite(x, y, w, h, 8 * U, CA(sel and COL.accent or COL.panneau, sel and 255 or (sv and 255 or 220)))
                SimpleText(g, F_SUB, x + w * 0.5, y + h * 0.5, CA(sel and COL.fond or COL.texte, 255), TA_C, TEXT_ALIGN_CENTER)
            end
        end
        local B = G.valider
        Bouton(G, B, "VALIDER", (c.choix[1] and c.choix[2]) and COL.vert or COL.dim, PH.Dans(mx, my, B))
    end

    -- la poche ne passe pas : on decide
    if c.decision then
        Boite(K.x + 180 * U, K.y + 150 * U, 870 * U, 210 * U, 14 * U, CA(COL.fond, 245))
        RNDX.DrawOutlined(14 * U, K.x + 180 * U, K.y + 150 * U, 870 * U, 210 * U, CA(COL.rouge, 255), max(1, 2 * U))
        SimpleText(G.incompatTxt, F_TITRE, K.x + 615 * U,
            K.y + 200 * U, CA(COL.rouge, 255), TA_C, TEXT_ALIGN_CENTER)
        local B = G.choixBoutons
        Bouton(G, B.ecarter, "ÉCARTER LA POCHE", COL.vert, PH.Dans(mx, my, B.ecarter))
        Bouton(G, B.poser, "POSER QUAND MÊME", COL.rouge, PH.Dans(mx, my, B.poser))
    end
end

-- ── 2. La ligne ─────────────────────────────────────────────────────────────
local function DessinerLigne(p, G, mx, my)
    local U, l = G.U, G.l
    -- la potence et la poche
    Trait(l.pole, G.zone.y + 10 * U, l.pole, G.zone.y + G.zone.h - 10 * U, 10 * U, CA(C2.tige, 255))
    Trait(l.pole - 60 * U, l.sacY - 8 * U, l.pole + 60 * U, l.sacY - 8 * U, 6 * U, CA(C2.tige, 255))
    local sx0 = l.pole - l.sacW * 0.5
    RNDX.DrawShadows(30 * U, sx0, l.sacY, l.sacW, l.sacH, CA(COL.noir, 160), 10 * U, 16 * U)
    if G.perf then
        -- une poche souple de serum physiologique : le liquide se voit a travers
        Boite(sx0, l.sacY, l.sacW, l.sacH, 30 * U, CA(C2.sacSolute, 150))
        Boite(sx0 + 8 * U, l.sacY + 40 * U, l.sacW - 16 * U, l.sacH - 50 * U, 24 * U, CA(C2.solute, 120))
        Boite(sx0 + 14 * U, l.sacY + 14 * U, l.sacW * 0.2, l.sacH - 40 * U, 16 * U, CA(COL.blanc, 70))
        Boite(sx0 + 30 * U, l.sacY + 60 * U, l.sacW - 60 * U, 86 * U, 6 * U, CA(C2.etiq, 230))
        SimpleText("NaCl 0,9 %", F_SUB, l.pole, l.sacY + 72 * U, CA(C2.encre, 255), TA_C)
        SimpleText("500 mL", F_SMALL, l.pole, l.sacY + 108 * U, CA(C2.encre, 200), TA_C)
    else
        Boite(sx0, l.sacY, l.sacW, l.sacH, 30 * U, CA(C2.poche, 255))
        Boite(sx0 + 14 * U, l.sacY + 14 * U, l.sacW * 0.25, l.sacH - 40 * U, 16 * U, CA(C2.poche2, 140))
        Boite(sx0 + 30 * U, l.sacY + 60 * U, l.sacW - 60 * U, 86 * U, 6 * U, CA(C2.etiq, 245))
        SimpleText("CGR", F_SMALL, l.pole, l.sacY + 68 * U, CA(C2.encre, 255), TA_C)
        SimpleText(G.donne, F_NUM, l.pole, l.sacY + 86 * U, CA(COL.rouge, 255), TA_C)
        SimpleText(Txt(G, "sac", G.donneur, "%s"), F_SMALL, l.pole, l.sacY + 124 * U, CA(C2.encre, 200), TA_C)
    end
    Boite(l.portX - 7 * U, l.sacY + l.sacH - 4 * U, 14 * U, 18 * U, 3 * U, CA(COL.plast, 255))

    -- le perforateur, la chambre, la tubulure
    local tx, ty = PH.Pointe(G)
    local x, y, w, h = PH.Chambre(G)
    -- tubulure : vide (translucide), puis le sang jusqu'au front
    local px, py
    for i = 0, 60 do
        local s = i / 60
        local qx, qy = PH.SurLigne(G, s)
        if px then
            Trait(px, py, qx, qy, 8 * U, CA(COL.plast, 110))
            if l.plante and s <= l.front then Trait(px, py, qx, qy, 5 * U, CA(G.liq, 240)) end
        end
        px, py = qx, qy
    end
    -- la zone verte du bout : on referme le clamp quand le liquide y est
    if l.plante and not l.purge then
        local ax, ay
        for i = 0, 8 do
            local qx, qy = PH.SurLigne(G, T.purge_ok + (1 - T.purge_ok) * i / 8)
            if ax then Trait(ax, ay + 10 * U, qx, qy + 10 * U, 3 * U, CA(COL.vert, 210)) end
            ax, ay = qx, qy
        end
    end
    local ex, ey = PH.SurLigne(G, 1)
    Boite(ex - 8 * U, ey - 8 * U, 22 * U, 16 * U, 4 * U, CA(COL.plast, 255))
    -- la chambre compte-gouttes, pressee d'un coup
    local pf = l.presseT and max(0, 1 - (p.Clock - l.presseT) / 0.25) or 0
    local cw = w * (1 - 0.2 * pf)
    Trait(tx, ty, tx, y, 10 * U, CA(COL.plast, 255))
    Tri(tx, ty - 10 * U, tx - 6 * U, ty + 4 * U, tx + 6 * U, ty + 4 * U, CA(C2.tige, 255))
    Boite(tx - cw * 0.5, y, cw, h, 12 * U, CA(C2.chambre, 120))
    if l.nivAff > 0 then
        local nh = (h - 10 * U) * min(1, l.nivAff)
        Boite(tx - cw * 0.5 + 4 * U, y + h - 5 * U - nh, cw - 8 * U, nh, 8 * U, CA(G.liq, 235))
    end
    local m1 = y + h - 5 * U - (h - 10 * U) * T.chambre_min
    local m2 = y + h - 5 * U - (h - 10 * U) * T.chambre_max
    Trait(tx - cw * 0.5 - 8 * U, m1, tx - cw * 0.5 + 6 * U, m1, 2 * U, CA(COL.vert, 230))
    Trait(tx - cw * 0.5 - 8 * U, m2, tx - cw * 0.5 + 6 * U, m2, 2 * U, CA(COL.vert, 230))
    RNDX.DrawOutlined(12 * U, tx - cw * 0.5, y, cw, h, CA(COL.blanc, 120), max(1, 1.2 * U))
    if l.plante and l.niv < T.chambre_min then
        RNDX.DrawOutlined(14 * U, tx - cw * 0.5 - 6 * U, y - 6 * U, cw + 12 * U, h + 12 * U,
            CA(COL.accent, 140 + 100 * sin(p.Clock * 5)), max(1, 2 * U))
        SimpleText("PRESSER", F_SMALL, tx - cw * 0.5 - 14 * U, y + h * 0.5, CA(COL.accent, 230), TA_R, TEXT_ALIGN_CENTER)
    end
    -- des gouttes tombent dans la chambre quand la ligne coule
    if l.plante and l.roul > 0.1 and l.front < 1 then
        local f = (p.Clock * (1 + 3 * l.roul)) % 1
        Rond(tx, y + 8 * U + f * h * 0.35, 4 * U, CA(G.liq2, 230))
    end
    -- le clamp a roulette
    local cx, cy, ch = PH.Clamp(G)
    Boite(cx - 20 * U, cy - ch * 0.5, 40 * U, ch, 8 * U, CA(COL.plast, 245))
    local ry = cy + ch * 0.5 - 10 * U - (ch - 20 * U) * l.roul
    Rond(cx, ry, 13 * U, CA(C2.roul, 255))
    for k = -1, 1 do Trait(cx - 10 * U, ry + k * 5 * U, cx + 10 * U, ry + k * 5 * U, 1.5 * U, CA(COL.blanc, 80)) end
    SimpleText(l.roul > 0.1 and "OUVERT" or "FERMÉ", F_SMALL, cx + 30 * U, cy, CA(l.roul > 0.1 and COL.ambre or COL.vert, 240), TA_L, TEXT_ALIGN_CENTER)
    if l.plante and l.niv >= T.chambre_min and not l.purge and not l.tient then
        Cercle(cx, cy, (40 + 3 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, 220))
        SimpleText("MAINTENIR", F_SMALL, cx - 48 * U, cy, CA(COL.accent, 230), TA_R, TEXT_ALIGN_CENTER)
    end
    -- le port de la poche, cible du perforateur
    if not l.plante then
        Cercle(l.portX, l.portY, (22 + 3 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, 200))
    end
end

-- ── 3. Le bras et le catheter ───────────────────────────────────────────────
local function DessinerCatheter(p, G, sx, sy, mx, my)
    local U, k = G.U, G.k
    BR.Dessiner(p, G, sx, sy)
    BR.DessinerVeines(p, G, sx, sy)
    -- la zone deja desinfectee, et le repere
    Tache(G.m.x + sx, G.m.y + sy, 60 * U, COL.iode2, 90)
    if G.hemat > 0.02 then Tache(G.m.x + sx + 6 * U, G.m.y + sy + 4 * U, (16 + 46 * min(1.5, G.hemat)) * U, COL.hemat, 110) end
    if not k.entree then
        Cercle(G.m.x + sx, G.m.y + sy, (20 + 3 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, 200))
    end
    -- le garrot
    if k.garrot then
        local gx, gy = PH.Garrot(G)
        local th = BR.T(G, BR.U_GARROT) * (1 - BR.Pince(G, BR.U_GARROT))
        Boite(gx - 13 * U + sx, gy - th - 8 * U + sy, 26 * U, th * 2 + 16 * U, 6 * U, CA(COL.caout, 255))
    end
    local dx, dy = PH.Direction(G)
    local ex, ey, hx, hy, mdx, mdy = PH.Catheter(G, mx, my)
    ex, ey, hx, hy, mdx, mdy = ex + sx, ey + sy, hx + sx, hy + sy, mdx + sx, mdy + sy
    local t = k.phase == "pose" and (p.Clock - k.poseT) or 0
    if k.phase == "aiguille" or t < 0.75 then
        -- l'aiguille (mandrin) ; pendant la pose, elle recule et s'efface
        local f = k.phase == "pose" and clamp((t - 0.45) / 0.3, 0, 1) or 0
        local o = OutCubic(f) * 90 * U
        local ox, oy = -dx * o, -dy * o
        local a = 1 - f
        Trait(ex + 4 * U + ox, ey + 6 * U + oy, mdx + 10 * U + ox, mdy + 14 * U + oy, 6 * U, CA(COL.noir, 45 * a))
        Trait(ex + ox, ey + oy, mdx + ox, mdy + oy, 2.4 * U, CA(COL.acier, 255 * a))
        -- la poignee du mandrin, transparente : le reflux s'y voit
        Trait(mdx + ox, mdy + oy, mdx - dx * 34 * U + ox, mdy - dy * 34 * U + oy, 14 * U, CA(COL.verre, 150 * a))
        if k.flash > 0 then
            Trait(mdx + ox, mdy + oy, mdx - dx * 34 * U * k.flash + ox, mdy - dy * 34 * U * k.flash + oy, 8 * U, CA(COL.sang, 240 * a))
        end
    end
    if k.entree then
        -- la gaine du catheter, son embase verte et ses ailettes
        Trait(ex, ey, hx, hy, 5 * U, CA(C2.gaine, 170))
        Trait(hx, hy, hx - dx * 22 * U, hy - dy * 22 * U, 14 * U, CA(C2.embase, 255))
        Trait(hx - dy * 18 * U, hy + dx * 18 * U, hx + dy * 18 * U, hy - dx * 18 * U, 5 * U, CA(C2.embase, 230))
    end
    if k.phase == "pose" and t >= 0.4 and t < 1.0 then
        -- la veine comprimee en amont, le temps que le mandrin sorte
        local cx, cy = PH.Compression(G)
        local f = clamp((t - 0.4) / 0.4, 0, 1)
        Rond(cx + sx, cy + sy, 15 * U, CA(G.peauClaire or COL.blanc, 200 * (1 - clamp((t - 0.8) / 0.2, 0, 1))))
        Arc(cx + sx, cy + sy, 30 * U, 4 * U, -pi * 0.5, -pi * 0.5 + TAU * f, CA(COL.vert, 230))
    end
    if k.branche then
        Trait(hx - dx * 22 * U, hy - dy * 22 * U, hx - dx * 22 * U + 120 * U, hy - dy * 22 * U - 260 * U, 7 * U, CA(G.liq, 220))
        local f = OutCubic((p.Clock - (k.pansT or p.Clock)) / 0.5)
        Boite(ex - 50 * U * f, ey - 40 * U * f, 100 * U * f, 80 * U * f, 10 * U, CA(C2.pans, 90))
    end
end

local function DessinerCoupe(p, G)
    local C, U, k = G.ctx, G.U, G.k
    Panneau(G, C, "COUPE — LA POINTE ET LA GAINE")
    local ix, iy, iw, ih = C.x + 10 * U, C.y + 40 * U, C.w - 20 * U, C.h - 80 * U
    local mm = 17 * U
    local y0 = iy + 30 * U
    render.SetScissorRect(ix, iy, ix + iw, iy + ih, true)
    Boite(ix, iy, iw, y0 - iy, 0, CA(COL.fond, 255))
    Boite(ix, y0, iw, 0.6 * mm, 0, CA(G.peau, 255))
    Boite(ix, y0 + 0.6 * mm, iw, 1.6 * mm, 0, CA(COL.derme, 255))
    Boite(ix, y0 + 2.2 * mm, iw, ih, 0, CA(COL.graisse, 235))
    local v = G.m.veine
    local vy = y0 + v.zc * mm
    local va = 255
    Boite(ix, vy - v.rl * mm, iw, v.rl * 2 * mm, 0, CA(COL.sang, va))
    local ex = ix + iw * 0.7
    if k.phase == "aiguille" or not k.mandrin then
        local a = rad(k.angle)
        local ca, sa = cos(a), sin(a)
        local tx, ty
        if k.entree then tx, ty = ex - k.prof * ca * mm, y0 + k.prof * sa * mm
        else tx, ty = ex + 10 * U * ca, y0 - 10 * U * sa end
        -- la gaine s'arrete en retrait de la pointe ; glissee, elle suit la veine
        local g = T.gaine
        local gx, gy = tx + g * ca * mm, ty - g * sa * mm
        Trait(gx, gy, gx + ca * 420 * U, gy - sa * 420 * U, 7 * U, CA(C2.gaine, 200))
        if k.cath > 0 then
            local over = k.cath - g
            if over > 0 then
                Trait(gx, gy, tx - over * mm, vy, 7 * U, CA(C2.gaine, 210))
            end
        end
        Trait(tx, ty, tx + ca * 420 * U, ty - sa * 420 * U, 3 * U, CA(COL.acier, 255))
        Tri(tx, ty, tx + ca * 10 * U, ty - sa * 10 * U - 3 * U, tx + ca * 10 * U, ty - sa * 10 * U + 3 * U, CA(COL.acier, 255))
        Arc(ex, y0, 46 * U, 3 * U, -rad(30), -rad(15), CA(COL.vert, 120))
        SimpleText(Txt(G, "angle", k.angle, "%d°"), F_SMALL, ex + 56 * U, y0 - 22 * U, CA(COL.texte, 240))
    else
        Trait(ex, y0, ex - 20 * mm, vy, 7 * U, CA(C2.gaine, 220))
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    local etat, col = "AU-DESSUS DE LA PEAU", COL.dim
    local s = sin(rad(k.angle))
    if k.phase ~= "aiguille" then etat, col = "CATHÉTER EN PLACE", COL.vert
    elseif k.entree then
        local z = k.prof * s
        if k.transfix then etat, col = "VEINE TRAVERSÉE — RECULEZ", COL.rouge
        elseif k.dans then etat, col = "REFLUX — RELÂCHEZ", COL.vert
        elseif z < 2.2 then etat, col = "DERME", COL.texte
        else etat, col = "HYPODERME", COL.texte end
    end
    SimpleText(etat, F_SUB, C.x + 16 * U, C.y + C.h - 12 * U, CA(col, 255), TA_L, TA_B)
end

-- ── 4. La chambre en gros plan ──────────────────────────────────────────────
local function DessinerDebit(p, G, mx, my)
    local U, d = G.U, G.d
    local cx = d.x + d.w * 0.5
    -- la poche au-dessus, la chambre, la tubulure
    Boite(cx - 120 * U, G.zone.y + 10 * U, 240 * U, 90 * U, 26 * U, CA(G.perf and C2.sacSolute or C2.poche, G.perf and 170 or 255))
    Trait(cx, G.zone.y + 100 * U, cx, d.y, 12 * U, CA(COL.plast, 255))
    Boite(d.x, d.y, d.w, d.h, 30 * U, CA(C2.chambre, 110))
    local surf = d.y + d.h * 0.62
    Boite(d.x + 6 * U, surf, d.w - 12 * U, d.y + d.h - surf - 6 * U, 24 * U, CA(G.liq, 235))
    Trait(cx, d.y + d.h, cx, G.zone.y + G.zone.h - 10 * U, 12 * U, CA(G.liq, 220))
    -- le compte-gouttes : la goutte se forme, grossit, tombe
    local bec = d.y + 40 * U
    Boite(cx - 10 * U, d.y, 20 * U, 40 * U, 4 * U, CA(COL.plast, 255))
    local r = 6 * U + 7 * U * min(1, d.form)
    Rond(cx, bec + r * 0.7, r, CA(G.liq2, 255))
    if d.chute >= 0 then
        local f = d.chute
        local y = bec + 12 * U + (surf - bec - 12 * U) * f * f
        if f < 0.95 then Rond(cx, y, 8 * U, CA(G.liq2, 255)) end
        if f > 0.85 then Cercle(cx, surf, (10 + 40 * (f - 0.85) / 0.15) * U, 2 * U, CA(G.liq2, 200 * (1 - f))) end
    end
    RNDX.DrawOutlined(30 * U, d.x, d.y, d.w, d.h, CA(COL.blanc, 120), max(1, 1.5 * U))
    -- la molette du clamp
    Boite(d.rx - 24 * U, d.ry0 - 20 * U, 48 * U, d.rh + 40 * U, 12 * U, CA(COL.plast, 230))
    local rx, ry = PH.Roulette(G)
    Rond(rx, ry, 20 * U, CA(C2.roul, 255))
    for k = -2, 2 do Trait(rx - 14 * U, ry + k * 5 * U, rx + 14 * U, ry + k * 5 * U, 1.5 * U, CA(COL.blanc, 70)) end
    if Dist(mx, my, rx, ry) <= 44 * U or d.tire then Cercle(rx, ry, 28 * U, 2 * U, CA(COL.accent, 220)) end
    SimpleText("OUVRIR", F_SMALL, d.rx, d.ry0 - 28 * U, CA(COL.dim, 230), TA_C, TA_B)
    SimpleText("FERMER", F_SMALL, d.rx, d.ry0 + d.rh + 28 * U, CA(COL.dim, 230), TA_C)
end

local function DessinerCompteur(p, G)
    local C, U, d = G.ctx, G.U, G.d
    Panneau(G, C, "DÉBIT DE LA LIGNE")
    local debit = floor(PH.Debit(d.o) + 0.5)
    local lo, hi = G.debitMin, G.debitMax
    local bon = debit >= lo and debit <= hi
    SimpleText(Txt(G, "debit", debit, "%d"), F_NUM, C.x + 24 * U, C.y + 44 * U,
        CA(bon and COL.vert or (debit > 80 and COL.rouge or COL.texte), 255))
    SimpleText("GOUTTES / MIN", F_SMALL, C.x + 120 * U, C.y + 56 * U, CA(COL.dim, 230))
    SimpleText(Txt(G, "ngouttes", d.n, "%d gouttes tombées"), F_SMALL, C.x + 24 * U, C.y + 100 * U, CA(COL.dim, 230))
    -- la jauge, avec la plage prescrite
    local gx, gy, gw = C.x + 24 * U, C.y + 150 * U, C.w - 48 * U
    Boite(gx, gy, gw, 14 * U, 7 * U, CA(COL.noir, 170))
    Boite(gx + gw * lo / 80, gy, gw * (hi - lo) / 80, 14 * U, 7 * U, CA(COL.vert, 160))
    local x = gx + gw * clamp(debit / 80, 0, 1)
    Boite(x - 3 * U, gy - 8 * U, 6 * U, 30 * U, 3 * U, CA(COL.blanc, 255))
    SimpleText("0", F_SMALL, gx, gy + 22 * U, CA(COL.dim, 200))
    SimpleText("80", F_SMALL, gx + gw, gy + 22 * U, CA(COL.dim, 200), TA_R)
    -- le debit tenu
    local f = clamp(d.tenue / T.debit_tenue, 0, 1)
    Boite(gx, gy + 56 * U, gw, 8 * U, 4 * U, CA(COL.noir, 170))
    if f > 0 then Boite(gx, gy + 56 * U, gw * f, 8 * U, 4 * U, CA(COL.vert, 230)) end
    SimpleText(bon and "Dans la plage : gardez ce débit" or "Amenez le débit dans la plage verte", F_SMALL,
        gx, gy + 72 * U, CA(bon and COL.vert or COL.dim, 230))
    SimpleText(G.perf and "Prescrit : 35 à 50 gouttes / min" or "Départ : 20 à 30 gouttes / min, surveillé", F_SMALL, C.x + 24 * U, C.y + 270 * U, CA(COL.dim, 220))
    SimpleText("Molette ou glisser la roulette", F_SMALL, C.x + 24 * U, C.y + 296 * U, CA(COL.dim, 200))
end

-- ── 5. La surveillance ──────────────────────────────────────────────────────
local BULLES = {
    { f = 0.05, txt = "J'ai froid… je tremble." },
    { f = 0.35, txt = "J'ai mal dans le bas du dos !" },
    { f = 0.7,  txt = "J'étouffe…" },
}

local function DessinerSurveillance(p, G, mx, my)
    local U, Z = G.U, G.zone
    local f = Reaction(G)
    -- la frise des premieres minutes
    local fx, fy, fw = Z.x + 80 * U, Z.y + 80 * U, Z.w - 160 * U
    Boite(fx, fy, fw, 16 * U, 8 * U, CA(COL.noir, 170))
    Boite(fx, fy, fw * clamp(G.s.t / T.surveillance, 0, 1), 16 * U, 8 * U, CA(COL.accent, 230))
    SimpleText("0 min", F_SMALL, fx, fy + 24 * U, CA(COL.dim, 220))
    SimpleText("15 min", F_SMALL, fx + fw, fy + 24 * U, CA(COL.dim, 220), TA_R)
    -- le patient
    local px, py = Z.x + 330 * U, Z.y + 400 * U
    local teint = CM(G.peau, COL.rouge, f * 0.45, 255)
    Rond(px, py, 110 * U, teint)
    Rond(px - 38 * U, py - 20 * U, 10 * U, CA(COL.fond, 255))
    Rond(px + 38 * U, py - 20 * U, 10 * U, CA(COL.fond, 255))
    local bouche = 40 * U
    if f > 0.3 then
        Arc(px, py + 60 * U, bouche, 5 * U, -pi * 0.85, -pi * 0.15, CA(COL.fond, 255))
    else
        Arc(px, py + 10 * U, bouche, 5 * U, pi * 0.2, pi * 0.8, CA(COL.fond, 255))
    end
    if f > 0.05 then
        local tremble = math.Rand(-1, 1) * 3 * U * f
        Rond(px + tremble, py - 120 * U, 6 * U, CA(COL.blanc, 120 * f))
    end
    local by = py - 160 * U
    for _, b in ipairs(BULLES) do
        if f >= b.f then
            Boite(px + 140 * U, by, 520 * U, 56 * U, 14 * U, CA(COL.blanc, 235))
            SimpleText(b.txt, F_SUB, px + 160 * U, by + 28 * U, CA(C2.encre, 255), TA_L, TEXT_ALIGN_CENTER)
            by = by + 70 * U
        end
    end
    if G.compatible then
        SimpleText("Le patient va bien.", F_SUB, px + 160 * U, py + 150 * U, CA(COL.vert, 230))
    end
end

-- ── Le moniteur, la fiche, le plateau ───────────────────────────────────────
local function DessinerMoniteur(p, G)
    local M, U, v = G.mon, G.U, G.vit
    Panneau(G, M, "PATIENT")
    SimpleText(G.pat, F_SUB, M.x + 16 * U, M.y + 28 * U, CA(COL.texte, 255))
    local f = G.batt and clamp((G.clock - G.batt) / 0.3, 0, 1) or 1
    Rond(M.x + M.w - 128 * U, M.y + 34 * U, (9 + 4 * (1 - f)) * U, CA(COL.rouge, 220))
    SimpleText(Txt(G, "fc", floor(v.fc), "%d"), F_NUM, M.x + M.w - 50 * U, M.y + 14 * U,
        CA(v.fc > 110 and COL.rouge or COL.vert, 255), TA_R)
    SimpleText("BPM", F_SMALL, M.x + M.w - 16 * U, M.y + 22 * U, CA(COL.dim, 230), TA_R)
    local x0, y0, lw, lh = M.x + 16 * U, M.y + 96 * U, M.w - 32 * U, 30 * U
    local n = #G.ecg
    local px, py
    for k = 1, n do
        local idx = (G.ecgI + k - 1) % n + 1
        local x = x0 + (k - 1) / (n - 1) * lw
        local y = y0 - G.ecg[idx] * lh
        if px then Trait(px, py, x, y, 2 * U, CA(COL.vert, 60 + 190 * (k / n))) end
        px, py = x, y
    end
    local cy = M.y + M.h - 44 * U
    local code = floor(v.sys) * 1000 + floor(v.dia)
    if G.taCode ~= code then G.taCode, G.taTxt = code, string.format("%d/%d", floor(v.sys), floor(v.dia)) end
    SimpleText("TA", F_SMALL, M.x + 16 * U, cy, CA(COL.dim, 230))
    SimpleText(G.taTxt, F_SUB, M.x + 16 * U, cy + 16 * U,
        CA(v.sys < 95 and COL.rouge or COL.texte, 255))
    SimpleText("T°", F_SMALL, M.x + 170 * U, cy, CA(COL.dim, 230))
    SimpleText(Txt(G, "temp", floor(v.temp * 10 + 0.5) / 10, "%.1f"), F_SUB, M.x + 170 * U, cy + 16 * U,
        CA(v.temp > 38 and COL.rouge or COL.texte, 255))
    SimpleText("SpO2", F_SMALL, M.x + 300 * U, cy, CA(COL.dim, 230))
    SimpleText(Txt(G, "spo2", floor(v.spo2), "%d %%"), F_SUB, M.x + 300 * U, cy + 16 * U,
        CA(v.spo2 < 94 and COL.rouge or COL.texte, 255))
    if G.sursautA and floor(G.clock * 8) % 2 == 0 then
        SimpleText("LE PATIENT SE CRISPE", F_SUB, M.x + M.w * 0.5, M.y + 58 * U, CA(COL.rouge, 255), TA_C)
    end
end

local function DessinerFiche(p, G)
    local F, U, c = G.fiche, G.U, G.c
    if G.perf then
        Panneau(G, F, "PRESCRIPTION")
        SimpleText("Soluté", F_SMALL, F.x + 16 * U, F.y + 38 * U, CA(COL.dim, 230))
        SimpleText("NaCl 0,9 %  ·  500 mL", F_SUB, F.x + 140 * U, F.y + 34 * U, CA(COL.texte, 255))
        SimpleText("Débit", F_SMALL, F.x + 16 * U, F.y + 72 * U, CA(COL.dim, 230))
        SimpleText("35 à 50 gouttes / min", F_SUB, F.x + 140 * U, F.y + 68 * U, CA(COL.texte, 255))
        SimpleText(G.inj or "Remplissage vasculaire", F_SUB, F.x + 16 * U, F.y + F.h - 12 * U, CA(COL.accent, 255), TA_L, TA_B)
        return
    end
    Panneau(G, F, "DOSSIER ET POCHE")
    SimpleText("Receveur", F_SMALL, F.x + 16 * U, F.y + 38 * U, CA(COL.dim, 230))
    SimpleText(c.lu and G.recu or "à contrôler", F_SUB, F.x + 140 * U, F.y + 34 * U, CA(c.lu and COL.texte or COL.ambre, 255))
    SimpleText("Poche", F_SMALL, F.x + 16 * U, F.y + 72 * U, CA(COL.dim, 230))
    SimpleText(G.pocheTxt, F_SUB, F.x + 140 * U, F.y + 68 * U, CA(COL.texte, 255))
    local etat, col = "Contrôle ultime à faire", COL.ambre
    if c.lu then
        if G.compatible then etat, col = "Contrôle ultime conforme", COL.vert
        else etat, col = "INCOMPATIBLE — posée quand même", COL.rouge end
    end
    SimpleText(etat, F_SUB, F.x + 16 * U, F.y + F.h - 12 * U, CA(col, 255), TA_L, TA_B)
end

local function DessinerLegende(p, G)
    local C, U = G.ctx, G.U
    Panneau(G, C, "LIRE LA CARTE")
    for i, t in ipairs(LEGENDE) do
        SimpleText(t, F_SMALL, C.x + 20 * U, C.y + 36 * U + (i - 1) * 30 * U, CA(i <= 2 and COL.texte or COL.dim, 235))
    end
    SimpleText("Piquez, ouvrez : le mélange se fait seul", F_SMALL, C.x + 20 * U, C.y + C.h - 40 * U, CA(COL.accent, 220))
end

local function EtapeLigne(G, i, txt, ok)
    local C, U = G.ctx, G.U
    local y = C.y + 44 * U + (i - 1) * 46 * U
    Rond(C.x + 34 * U, y + 10 * U, 11 * U, CA(ok and COL.vert or COL.dim, 230))
    SimpleText(txt, F_SUB, C.x + 58 * U, y + 10 * U, CA(ok and COL.texte or COL.dim, 255), TA_L, TEXT_ALIGN_CENTER)
end

local function DessinerEtapesLigne(p, G)
    local l = G.l
    Panneau(G, G.ctx, "LA LIGNE")
    EtapeLigne(G, 1, "Poche percée", l.plante)
    EtapeLigne(G, 2, "Chambre remplie", l.niv >= T.chambre_min)
    EtapeLigne(G, 3, "Tubulure purgée", l.purge)
end

local function DessinerStop(p, G, mx, my)
    local B = PH.Stop(G)
    local U = G.U
    local f = G.s.stop / T.stop
    Boite(B.x, B.y, B.w, B.h, 12 * U, CA(COL.rouge, PH.Dans(mx, my, B) and 255 or 200))
    if f > 0 then Boite(B.x, B.y, B.w * f, B.h, 12 * U, CA(COL.blanc, 80)) end
    SimpleText("ARRÊTER LA TRANSFUSION", F_SUB, B.x + B.w * 0.5, B.y + B.h * 0.5, CA(COL.blanc, 255), TA_C, TEXT_ALIGN_CENTER)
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
            SimpleText(NUMS[i], F_SMALL, cx0, cy0, CA(COL.fond, 255), TA_C, TEXT_ALIGN_CENTER)
        end
        SimpleText(G.etapes[i].court, F_SMALL, x + 56 * U, cy0, CA(col, 240), TA_L, TEXT_ALIGN_CENTER)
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
    SimpleText(G.etapes[G.temps].titre, F_TITRE, x + (1 - entree) * 60 * U, y + 4 * U, CA(COL.texte, a), TA_C, TEXT_ALIGN_CENTER)
end

local function Paint(p, w, h, ox, oy)
    local G = p.G
    if not G or G.erreur then return end
    local mx, my = p:CursorPos()
    local U, Z = G.U, G.zone
    local sx = ox + (G.sursautA and math.Rand(-1.5, 1.5) * U or 0)
    local sy = oy

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(G.scene == "controle" and COL.drap2 or COL.drap, 255))
    Lueur(Z.x + Z.w * 0.4, Z.y + Z.h * 0.45, 560 * U, CA(COL.lampe, 22))

    local sc = G.scene
    if sc == "controle" then DessinerCarte(p, G, mx, my)
    elseif sc == "ligne" then DessinerLigne(p, G, mx, my)
    elseif sc == "catheter" then DessinerCatheter(p, G, sx, sy, mx, my)
    elseif sc == "debit" then DessinerDebit(p, G, mx, my)
    elseif sc == "surveillance" then DessinerSurveillance(p, G, mx, my) end

    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Rond(q.x, q.y, q.taille, CA(q.genre == P_SANG and COL.sang2 or COL.blanc, 220 * f))
        end
    end

    DessinerMoniteur(p, G)
    DessinerFiche(p, G)
    if sc == "controle" then DessinerLegende(p, G)
    elseif sc == "ligne" then DessinerEtapesLigne(p, G)
    elseif sc == "catheter" then DessinerCoupe(p, G)
    elseif sc == "debit" then DessinerCompteur(p, G)
    elseif sc == "surveillance" then
        Panneau(G, G.ctx, "SIGNES DE REJET")
        for i, l in ipairs(SIGNES) do
            SimpleText(l, F_SUB, G.ctx.x + 24 * U, G.ctx.y + 40 * U + (i - 1) * 40 * U, CA(COL.texte, 230))
        end
        DessinerStop(p, G, mx, my)
    end
    DessinerPlateau(p, G)

    if G.info and p.Clock - (G.infoT or -9) < 3 then
        local a = 255 * clamp(3 - (p.Clock - G.infoT), 0, 1)
        SimpleText(G.info, F_SUB, Z.x + Z.w * 0.5, G.plateau.y - 14 * U, CA(COL.ambre, a), TA_C, TA_B)
    end
    DessinerBandeau(p, G)
end

local function Curseur(p, mx, my)
    local G = p.G
    if not G or G.erreur then return end
    local U = G.U
    if G.scene == "catheter" and G.k.phase == "aiguille" and not G.k.entree then
        Cercle(mx, my, 10 * U, 1.5 * U, CA(COL.accent, 200))
        return
    end
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

ARK_MED_MG.Register("transfusion", {
    name = "TRANSFUSION",
    hint = "",
    limit = 240, maxErr = 5,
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

-- LA POSE D'UNE PERFUSION : le meme geste, trois scenes (ligne, catheter,
-- debit), une poche de serum physiologique. Le serveur l'appelle par son nom
-- pour en tirer son propre plancher de duree.
ARK_MED_MG.Register("perfusion_veineuse", {
    name = "POSE DE PERFUSION",
    hint = "",
    limit = 180, maxErr = 4,
    Init = function(p, cfg) cfg.mode = "perfusion" Init(p, cfg) end,
    Update = Update,
    Click = Click,
    Release = Release,
    Wheel = Wheel,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
    MODES = MODES,
})

