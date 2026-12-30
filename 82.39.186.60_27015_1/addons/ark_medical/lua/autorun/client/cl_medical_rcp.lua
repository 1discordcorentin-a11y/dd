-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_rcp.lua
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
--  ARK_MEDICAL — LA REANIMATION CARDIO-PULMONAIRE (minijeu « rcp »)
--
--  Le patient en arret, vu de dessus. Quatre temps, comme on l'enseigne :
--
--    1 bilan          tapoter les epaules (on appelle a l'aide en meme temps :
--                     le defibrillateur arrive), basculer la tete,
--                     regarder-ecouter-sentir : rien
--    2 massage        les mains au milieu du sternum ; on POMPE a la souris,
--                     bouton tenu : la profondeur suit le geste (5 a 6 cm), au
--                     rythme de 100 a 120 par minute, en relachant tout. 15
--                     compressions, puis 2 insufflations au masque
--    3 defibrillateur les electrodes collees, on ne touche plus pendant
--                     l'analyse, « choc recommande », on choque
--    4 reprise        on reprend aussitot ; a la nouvelle analyse, un cycle
--                     de qualite fait repartir le coeur. Sinon : un autre choc
--
--  Un moniteur suit la fibrillation (et les compressions qui la bousculent),
--  des jauges de qualite disent la profondeur et le rythme a chaque poussee.
--  Les chiffres vivent dans ARK_MED_RCP.Tempo (sh_medical_rcp), les
--  primitives et la peau dans ARK_MED_DESSIN (cl_medical_dessin).
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local D = ARK_MED_DESSIN
local RNDX = include("rndx.lua")
local IsValid, LocalPlayer = IsValid, LocalPlayer
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_B = TEXT_ALIGN_BOTTOM or 4
local TA_M = TEXT_ALIGN_CENTER
local TAU = pi * 2
local F_TITRE, F_SUB, F_SMALL, F_NUM = "ARK_MG_Title", "ARK_MG_Sub", "ARK_MG_Small", "ARK_MG_Num"

local COL = D.COL
local CA, CM, OutCubic = D.CA, D.CM, D.OutCubic
local Rond, Cercle, Boite, Trait, Quad, Tri, Arc, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Tri, D.Arc, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur
local BR = D.Bras

local C2 = {
    pantalon = Color(40, 56, 82),  dae = Color(232, 206, 52),  dae2 = Color(196, 168, 30),
    ecran = Color(16, 30, 26),     choc = Color(244, 120, 32), electrode = Color(240, 242, 244),
    cable = Color(40, 44, 50),     masque = Color(210, 236, 246), valve = Color(70, 80, 96),
    levre = Color(170, 86, 92),    cyanose = Color(96, 104, 160), cheveux = Color(36, 28, 24),
}

local E = {
    bilan    = { scene = "bilan", court = "BILAN", titre = "BILAN : LE PATIENT NE RÉPOND PAS",
                 hint = "Tapotez les épaules, basculez la tête, vérifiez la respiration." },
    massage  = { scene = "rcp", court = "MASSAGE", titre = "MASSAGE CARDIAQUE",
                 hint = "Mains au milieu du sternum : clic maintenu, poussez vers le bas puis remontez, en rythme." },
    dae      = { scene = "dae", court = "DÉFIBRILLER", titre = "LE DÉFIBRILLATEUR",
                 hint = "Collez les électrodes : sous la clavicule droite, et sur le flanc gauche." },
    reprise  = { scene = "reprise", court = "REPRISE", titre = "REPRISE DU MASSAGE",
                 hint = "Reprenez tout de suite : 15 compressions, 2 insufflations, puis le défibrillateur analyse." },
}
local ETAPES = { E.bilan, E.massage, E.dae, E.reprise }
local NUMS = { "1", "2", "3", "4" }
local ETAT_RYTHME = { fv = "FIBRILLATION VENTRICULAIRE", sinus = "RYTHME SINUSAL" }
local HINT_DAE = {
    electrodes = E.dae.hint,
    analyse    = "Le défibrillateur analyse : ne touchez plus le patient.",
    choc       = "Choc recommandé : écartez-vous, appuyez sur le bouton orange.",
    rosc       = "Le pouls revient : gardez un œil sur la respiration.",
}
local HINT_INS = "Deux insufflations : clic maintenu sur le masque, environ une seconde chacune."

local T
local PH = {}

local function Bosse(f, c, l) local x = (f - c) / l return math.exp(-x * x) end

local function Info(p, G, msg) G.info, G.infoT = msg, p.Clock end

local function Avancer(p, G, n)
    G.temps = n
    G.scene = ETAPES[n].scene
    G.trans = T.transition
    G.transDebut = p.Clock
    p.Titre, p.Hint = ETAPES[n].titre, ETAPES[n].hint
    Son("buttons/lightswitch2.wav", 110 + n * 6, 0.35)
end

local function Suivant(p, G) Avancer(p, G, G.temps + 1) end

-- ── Le corps ────────────────────────────────────────────────────────────────
local PROFIL = { { 0, 0.86 }, { 0.06, 1.0 }, { 0.35, 0.93 }, { 0.7, 0.78 }, { 1, 0.84 } }
local function Largeur(v)
    if v <= 0 then return PROFIL[1][2] end
    for i = 2, #PROFIL do
        local a, b = PROFIL[i - 1], PROFIL[i]
        if v <= b[1] then
            local t = (v - a[1]) / (b[1] - a[1])
            t = (1 - cos(t * pi)) * 0.5
            return a[2] + (b[2] - a[2]) * t
        end
    end
    return PROFIL[#PROFIL][2]
end

local NSL = 28
local PX_CM = 26   -- pixels de souris (a l'echelle U) par centimetre de compression

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    T = ARK_MED_RCP and ARK_MED_RCP.Tempo
    if not (T and D and BR) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        nom = isstring(cfg.inj) and cfg.inj or "PATIENT",
        rythme = "fv", ecg = {}, ecgI = 1, ecgAcc = 0, ecgT = 0, flashChoc = -9, sursaut = -9,
        coeur = 0, battu = 0, roscT = -9, metro = 0,
    }
    p.G = G
    for k = 1, 220 do G.ecg[k] = 0 end
    for k = 1, 80 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    local function X(v) return G.cx + v * U end
    local function Y(v) return G.oy + v * U end
    G.zone = { x = X(-930), y = Y(150), w = 1310 * U, h = 720 * U }
    G.mon = { x = X(410), y = Y(150), w = 480 * U, h = 230 * U }
    G.qual = { x = X(410), y = Y(395), w = 480 * U, h = 475 * U }
    G.plateau = { x = X(-930), y = Y(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone

    -- le corps : torse, tete, bras
    G.tx, G.ty, G.th = Z.x + 470 * U, Z.y + 210 * U, 480 * U
    G.hw = 215 * U
    -- l'ombrage du torse (meme eclairage que le bras), dans la peau du patient
    G.ombrage, G.reflet = {}, {}
    local lx, ly = -0.42, 1
    local ln = sqrt(lx * lx + ly * ly)
    lx, ly = lx / ln, ly / ln
    for k = 1, BR.NBANDE do
        local v = -1 + (k - 0.5) * 2 / BR.NBANDE
        local nx, ny = v, sqrt(max(0, 1 - v * v))
        local d = max(0, nx * lx + ny * ly)
        G.ombrage[k] = 0.18 + 0.87 * d
        G.reflet[k] = max(0, d - 0.86) * 260
    end
    BR.Teintes(G, BR.PEAU_DEFAUT)
    G.mainPeau = BR.PEAU_DEFAUT

    -- les reperes du massage
    G.sternum = { x = G.tx, y = G.ty + 0.36 * G.th }
    G.epaules = { { x = G.tx - 0.92 * G.hw, y = G.ty + 0.05 * G.th }, { x = G.tx + 0.92 * G.hw, y = G.ty + 0.05 * G.th } }
    G.aide = { x = Z.x + Z.w - 380 * U, y = Z.y + 30 * U, w = 350 * U, h = 64 * U }

    -- le defibrillateur, les electrodes et leurs places : sous la clavicule
    -- droite du patient (a gauche de l'ecran), et sur son flanc gauche
    G.dae = { x = Z.x + 900 * U, y = Z.y + 420 * U, w = 330 * U, h = 240 * U }
    G.cibles = { { x = G.tx - 0.55 * G.hw, y = G.ty + 0.13 * G.th }, { x = G.tx + 0.80 * G.hw, y = G.ty + 0.50 * G.th } }
    G.pads = {
        { x = G.dae.x + 80 * U, y = G.dae.y + 196 * U },
        { x = G.dae.x + 180 * U, y = G.dae.y + 196 * U },
    }
    for _, pd in ipairs(G.pads) do pd.rx, pd.ry = pd.x, pd.y end
    G.boutonChoc = { x = G.dae.x + G.dae.w - 66 * U, y = G.dae.y + 100 * U, r = 40 * U }

    G.b = { epaules = false, aide = false, tete = 0, teteOk = false, resp = 0, respOk = false }
    G.m = { tenu = false, prof = 0, pic = 0, bas = false, n = 0, total = 0, bons = 0, mauvais = 0,
        cTotal = 0, cBons = 0, qCycle = 0, compT = -9, juste = false,
        ins = 0, insT = 0, insTenu = false, pause = 0, souleve = 0, place = true, cycles = 0,
        sous = "compressions", rythme = nil, dernier = nil, picAff = 0, cotes = false }
    G.d = { sous = "electrodes", t = 0, chocs = 0, charge = 0 }
    G.fmtComp = "COMPRESSIONS  %d / " .. T.compressions
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Sternum(G) return G.sternum.x, G.sternum.y end
function PH.Epaule(G, i) return G.epaules[i].x, G.epaules[i].y end
function PH.Tete(G)
    return G.tx, G.ty - 100 * G.U - 14 * G.U * G.b.tete
end
function PH.Menton(G)
    local x, y = PH.Tete(G)
    return x, y + 92 * G.U - 10 * G.U * G.b.tete
end
function PH.Bouche(G)
    local x, y = PH.Tete(G)
    return x, y + 50 * G.U
end
function PH.Cible(G, j) return G.cibles[j].x, G.cibles[j].y end
function PH.Dans(px, py, b) return px >= b.x and px <= b.x + b.w and py >= b.y and py <= b.y + b.h end
function PH.SurTorse(G, x, y)
    local v = (y - G.ty) / G.th
    if v < 0 or v > 1 then return false end
    return abs(x - G.tx) <= G.hw * Largeur(v)
end
PH.PX_CM = PX_CM

-- ── Le massage : une compression se lit sur le geste ───────────────────────
local function FinCycle(p, G)
    local m = G.m
    m.cycles = m.cycles + 1
    m.qCycle = m.cTotal > 0 and m.cBons / m.cTotal or 0
    m.n, m.ins, m.sous, m.cTotal, m.cBons, m.dernier = 0, 0, "compressions", 0, 0, nil
    if G.scene == "rcp" then
        Info(p, G, "Le défibrillateur arrive : collez les électrodes.")
        Suivant(p, G)
    else
        G.d.sous, G.d.t = "analyse", 0
        Info(p, G, "Analyse du rythme : ne touchez plus le patient.")
        Son("buttons/blip1.wav", 110, 0.4)
    end
end

local function Compression(p, G, intervalle)
    local m = G.m
    m.pause, m.pauseDite = 0, false
    if intervalle and intervalle < T.intervalle_min then
        Info(p, G, "Trop rapide : la compression ne compte pas.")
        return
    end
    local pic = m.pic
    m.n, m.total, m.cTotal = m.n + 1, m.total + 1, m.cTotal + 1
    m.rythme = intervalle and 60 / intervalle or nil
    m.picAff, m.compT = pic, G.clock
    local raison
    if not m.place then raison = "Mains mal placées : au milieu du sternum."
    elseif pic < T.profondeur_min then raison = "Plus profond : 5 à 6 cm."
    elseif pic > T.profondeur_max then raison = "Trop fort : vous allez casser des côtes."
    elseif m.rythme and m.rythme < T.rythme_min then raison = "Plus vite : 100 à 120 par minute."
    elseif m.rythme and m.rythme > T.rythme_max then raison = "Moins vite : 100 à 120 par minute." end
    m.juste = not raison
    if raison then
        m.mauvais = m.mauvais + 1
        if m.mauvais % 6 == 0 then p:Warn(raison, 0.5, 4) else Info(p, G, raison) end
    else
        m.bons, m.cBons, m.mauvais = m.bons + 1, m.cBons + 1, 0
    end
    if pic > 7.5 and not m.cotes then
        m.cotes = true
        p:Warn("Craquement : une côte a cédé.", 1, 8)
    end
    Son("physics/body/body_medium_impact_soft1.wav", 80 + floor(pic * 6), 0.12)
    if m.n >= T.compressions then
        m.sous, m.tenu, m.dernier = "insufflations", false, nil
        Info(p, G, "Quinze : deux insufflations au masque.")
        Son("buttons/blip1.wav", 90, 0.4)
    end
end

local function Massage(p, G, dt, my)
    local m, d = G.m, G.d
    if d.sous == "analyse" or d.sous == "choc" or d.sous == "rosc" then return end
    if m.insTenu then
        m.insT = m.insT + dt
        m.souleve = min(1, m.insT)
    else
        m.souleve = max(0, m.souleve - dt * 1.2)
    end
    if m.sous == "compressions" then
        if m.tenu then
            m.prof = clamp((my - m.y0) / (PX_CM * G.U), 0, 8)
        else
            m.prof = max(0, m.prof - dt * 20)
        end
        if not m.bas and m.prof > 2 then m.bas, m.pic = true, m.prof end
        if m.bas then
            m.pic = max(m.pic, m.prof)
            if m.prof < 1 then
                m.bas = false
                local intervalle = m.dernier and (G.clock - m.dernier) or nil
                m.dernier = G.clock
                Compression(p, G, intervalle)
            end
        end
        -- le metronome du defibrillateur, a 110 par minute
        G.metro = G.metro + dt
        if G.metro >= 60 / 110 then
            G.metro = G.metro - 60 / 110
            Son("buttons/blip1.wav", 165, 0.12)
        end
    end
    -- le temps sans massage se compte (une compression le remet a zero)
    m.pause = m.pause + dt
    if m.pause > T.interruption_max and not m.pauseDite then
        m.pauseDite = true
        p:Warn("Massage interrompu trop longtemps.", 0.5, 4)
    end
end

-- ── Le defibrillateur ───────────────────────────────────────────────────────
local function Choquer(p, G)
    local d = G.d
    d.chocs = d.chocs + 1
    G.flashChoc, G.sursaut = G.clock, G.clock
    p.Shake = 14 * G.U
    for _, pd in ipairs(G.pads) do D.Gerbe(G, pd.x, pd.y, 14, D.P_ETINC, 420 * G.U, 5 * G.U) end
    Son("ambient/energy/zap1.wav", 100, 0.8)
    Info(p, G, "Choc délivré. Reprenez TOUT DE SUITE le massage.")
    G.m.dernier, G.m.pause, G.m.pauseDite = nil, 0, false
    d.sous = "massage"
    if G.scene == "dae" then Suivant(p, G) end
end

local function Defibrillateur(p, G, dt, mx, my)
    local d = G.d
    if d.sous == "analyse" then
        if G.gauche and PH.SurTorse(G, mx, my) then
            d.t = 0
            if not d.toucheDit then
                d.toucheDit = true
                p:Warn("Ne touchez pas le patient pendant l'analyse.", 1, 6)
            end
            return
        end
        d.toucheDit = false
        d.t = d.t + dt
        local duree = d.chocs == 0 and T.analyse or T.reanalyse
        if d.t >= duree then
            if d.chocs > 0 and G.m.qCycle >= T.qualite_reprise then
                d.sous, d.t = "rosc", 0
                G.rythme, G.roscT = "sinus", G.clock
                Info(p, G, "Pas de choc indiqué : le pouls revient !")
                Son("slayn/arkaia/arkaia_medical/heal_3.wav", 100, 0.9)
            elseif d.chocs >= T.chocs_max then
                p:Fail("LE CŒUR NE REPART PAS")
            else
                d.sous, d.charge = "choc", 0
                Info(p, G, d.chocs > 0 and "Massage insuffisant : choc recommandé." or "Choc recommandé : écartez-vous.")
                Son("buttons/blip1.wav", 70, 0.6)
            end
        end
    elseif d.sous == "choc" then
        local avant = d.charge
        d.charge = min(1, d.charge + dt / T.charge)
        if avant < 1 and d.charge >= 1 then Son("buttons/button17.wav", 120, 0.5) end
    elseif d.sous == "rosc" then
        d.t = d.t + dt
        if d.t >= T.rosc then
            local q = G.m.total > 0 and G.m.bons / G.m.total or 0
            p:Win(clamp(q * 0.7 + (1 - p.Errors / max(1, p.MaxErr)) * 0.3, 0.35, 1))
        end
    end
end

-- ── Mise a jour, clics ──────────────────────────────────────────────────────
local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()
    if not G.peauLue then
        G.peauLue = true
        local c = IsValid(p.Patient) and BR.PeauDe(p.Patient)
        if c then BR.Teintes(G, c) end
        local lp = LocalPlayer and LocalPlayer()
        local cm = IsValid(lp) and BR.PeauDe(lp)
        if cm then G.mainPeau = cm end
    end
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.rcp.Release(p, MOUSE_LEFT) end
    end

    -- le moniteur : fibrillation, compressions, choc, puis rythme sinusal
    G.ecgAcc = G.ecgAcc + dt
    while G.ecgAcc >= 1 / 80 do
        G.ecgAcc = G.ecgAcc - 1 / 80
        G.ecgT = G.ecgT + 1 / 80
        local t = G.ecgT
        local v
        if G.rythme == "sinus" then
            G.coeur = G.coeur + (1 / 80) * 82 / 60
            local f = G.coeur % 1
            v = 0.12 * Bosse(f, 0.12, 0.035) - 0.15 * Bosse(f, 0.255, 0.012) + Bosse(f, 0.28, 0.014)
                - 0.25 * Bosse(f, 0.305, 0.014) + 0.28 * Bosse(f, 0.52, 0.06)
            if floor(G.coeur + 0.72) > G.battu then
                G.battu = floor(G.coeur + 0.72)
                Son("buttons/blip1.wav", 130, 0.25)
            end
        else
            local a = 0.32 + 0.14 * sin(t * 0.7) + 0.06 * sin(t * 2.3)
            v = a * (sin(t * 29) * 0.6 + sin(t * 41 + 1.3) * 0.3 + sin(t * 17 + 0.5) * 0.4)
        end
        v = v - G.m.prof * 0.09
        if G.clock - G.flashChoc < 0.12 then v = v + 1.4 end
        G.ecgI = G.ecgI % #G.ecg + 1
        G.ecg[G.ecgI] = v
    end
    local fr = max(0, 1 - dt * 3)
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            q.vx, q.vy = q.vx * fr, q.vy * fr + 300 * G.U * dt
        end
    end

    if G.trans > 0 then G.trans = G.trans - dt return end

    local sc = G.scene
    if sc == "bilan" then
        local b = G.b
        if b.tient == "tete" then
            b.tete = clamp((b.y0 - my) / (60 * G.U), 0, 1)
        elseif b.tient == "resp" then
            local bx, by = PH.Bouche(G)
            if Dist(mx, my, bx, by) <= 50 * G.U then
                b.resp = b.resp + dt
                if b.resp >= T.respiration and not b.respOk then
                    b.respOk = true
                    b.tient = nil
                    Info(p, G, "Aucune respiration normale : massez !")
                    Son("buttons/blip1.wav", 80, 0.5)
                end
            end
        end
        if b.respOk and b.aide and b.epaules then
            Suivant(p, G)
            return
        end
        if not b.epaules then p.Hint = "Tapotez les épaules du patient : réagit-il ?"
        elseif not b.aide then p.Hint = "Appelez à l'aide : qu'on vous apporte le défibrillateur."
        elseif not b.teteOk then p.Hint = "Basculez la tête en arrière : saisissez le menton et tirez-le vers le haut."
        elseif not b.respOk then p.Hint = "Regardez, écoutez, sentez : clic maintenu sur la bouche."
        end
        return
    end
    if sc == "rcp" then
        Massage(p, G, dt, my)
    elseif sc == "dae" then
        local d = G.d
        for _, pd in ipairs(G.pads) do
            if pd.porte then pd.x, pd.y = mx, my end
        end
        if d.sous == "electrodes" and G.pads[1].cible and G.pads[2].cible then
            d.sous, d.t = "analyse", 0
            Info(p, G, "Analyse du rythme : ne touchez plus le patient.")
            Son("buttons/blip1.wav", 110, 0.4)
        end
        Defibrillateur(p, G, dt, mx, my)
    elseif sc == "reprise" then
        Massage(p, G, dt, my)
        Defibrillateur(p, G, dt, mx, my)
    end
    if G.scene ~= sc or p.Done then return end
    local d = G.d
    if HINT_DAE[d.sous] then p.Hint = HINT_DAE[d.sous]
    elseif G.m.sous == "insufflations" then p.Hint = HINT_INS
    else p.Hint = ETAPES[G.temps].hint end
end

local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur then return end
    if mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 then return end
    local sc = G.scene
    if sc == "bilan" then
        local b = G.b
        for i = 1, 2 do
            local x, y = PH.Epaule(G, i)
            if Dist(mx, my, x, y) <= 60 * G.U then
                b.epaules = true
                Son("physics/body/body_medium_impact_soft1.wav", 140, 0.25)
                if not b.aide then
                    b.aide = true
                    Info(p, G, "Pas de réaction : à l'aide ! Un collègue court chercher le défibrillateur.")
                    Son("buttons/button14.wav", 120, 0.4)
                end
                return
            end
        end
        if PH.Dans(mx, my, G.aide) then
            if not b.aide then
                b.aide = true
                Info(p, G, "Un collègue court chercher le défibrillateur.")
                Son("buttons/button14.wav", 120, 0.4)
            end
            return
        end
        local cx, cy = PH.Menton(G)
        if not b.teteOk and Dist(mx, my, cx, cy) <= 36 * G.U then
            b.tient, b.y0 = "tete", my + b.tete * 60 * G.U
            return
        end
        local bx, by = PH.Bouche(G)
        if Dist(mx, my, bx, by) <= 50 * G.U then
            if not b.teteOk then
                Info(p, G, "Libérez d'abord les voies aériennes : basculez la tête.")
            elseif not b.respOk then
                b.tient = "resp"
            end
        end
        return
    end
    local d = G.d
    if d.sous == "choc" then
        if Dist(mx, my, G.boutonChoc.x, G.boutonChoc.y) <= G.boutonChoc.r then
            if d.charge < 1 then Info(p, G, "Le défibrillateur se charge…") else Choquer(p, G) end
        end
        return
    end
    if sc == "rcp" or sc == "reprise" then
        local m = G.m
        if d.sous == "analyse" or d.sous == "rosc" then return end
        if m.sous == "compressions" and PH.SurTorse(G, mx, my) then
            m.tenu, m.y0, m.hx, m.hy = true, my, mx, my
            local sx, sy = PH.Sternum(G)
            m.place = abs(mx - sx) <= 45 * G.U and abs(my - sy) <= 60 * G.U
            if not m.place then
                if my > sy + 60 * G.U then p:Warn("Mains trop bas : sur l'appendice xiphoïde.", 0.5, 4)
                else p:Warn("Mains mal placées : au milieu du sternum.", 0.5, 4) end
            end
        elseif m.sous == "insufflations" then
            local bx, by = PH.Bouche(G)
            if Dist(mx, my, bx, by) <= 60 * G.U then m.insTenu, m.insT = true, 0 end
        end
        return
    end
    if sc == "dae" and d.sous == "electrodes" then
        for _, pd in ipairs(G.pads) do
            if not pd.cible and Dist(mx, my, pd.x, pd.y) <= 40 * G.U then
                pd.porte = true
                return
            end
        end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur or mc ~= MOUSE_LEFT then return end
    G.gauche = false
    local mx, my = p:CursorPos()
    local b, m = G.b, G.m
    if b.tient == "tete" then
        if b.tete >= 0.8 then
            b.teteOk, b.tete = true, 1
            Info(p, G, "Tête basculée, menton levé : les voies aériennes sont libres.")
            Son("physics/body/body_medium_impact_soft1.wav", 170, 0.15)
        else
            b.tete = 0
        end
    end
    b.tient = nil
    m.tenu = false
    if m.insTenu then
        m.insTenu = false
        local t = m.insT
        if t < T.insuff_min then
            Info(p, G, "Insufflation trop courte : la poitrine ne s'est pas soulevée.")
        else
            if t > T.insuff_max then p:Warn("Insufflation trop forte : l'air passe dans l'estomac.", 0.5, 4) end
            m.ins = m.ins + 1
            Son("ambient/wind/wind_snippet1.wav", 160, 0.2)
            if m.ins >= T.insufflations then FinCycle(p, G) end
        end
    end
    for i, pd in ipairs(G.pads) do
        if pd.porte then
            pd.porte = false
            local place
            for j, c in ipairs(G.cibles) do
                local prise = G.pads[3 - i].cible == j
                if not prise and Dist(mx, my, c.x, c.y) <= 55 * G.U then place = j end
            end
            if place then
                pd.cible, pd.x, pd.y = place, G.cibles[place].x, G.cibles[place].y
                Son("physics/plastic/plastic_box_impact_soft1.wav", 140, 0.35)
            else
                pd.x, pd.y = pd.rx, pd.ry
                Info(p, G, "Sous la clavicule droite, et sur le flanc gauche, sous l'aisselle.")
            end
        end
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function Ang(v) return pi + clamp((v - 60) / 100, 0, 1) * pi end
local function Ycm(by, bh, cm) return by + bh * clamp(cm / 8, 0, 1) end

local function DessinerCorps(p, G, sx, sy, jolt)
    local U = G.U
    local Z = G.zone
    local tx, ty, th, hw = G.tx + sx, G.ty + sy - jolt * 18 * U, G.th, G.hw
    local m = G.m
    local gonfle = m.souleve * 0.035

    -- l'ombre du corps sur le drap
    Boite(tx - hw - 10 * U, ty - 20 * U, hw * 2 + 50 * U, th + 220 * U, 80 * U, CA(COL.noir, 70))
    -- le bas du corps, habille
    Boite(tx - hw * 0.82, ty + th - 30 * U, hw * 1.64, Z.y + Z.h - (ty + th) + 30 * U, 30 * U, CA(C2.pantalon, 255))
    -- les bras, le long du corps
    for s = -1, 1, 2 do
        local bx = tx + s * (hw * 1.02 + 34 * U)
        Boite(bx - 38 * U, ty + 10 * U, 76 * U, th * 0.92, 36 * U, CA(G.bandes[s < 0 and 3 or 9], 255))
        Boite(bx - 38 * U + (s < 0 and 0 or 46 * U), ty + 10 * U, 30 * U, th * 0.92, 30 * U, CA(G.peauSombre, 60))
    end
    -- le cou et la tete
    local hx, hy = PH.Tete(G)
    hx, hy = hx + sx, hy + sy - jolt * 18 * U
    Boite(tx - 52 * U, hy + 40 * U, 104 * U, ty - hy - 20 * U, 20 * U, CA(G.bandes[6], 255))
    Boite(hx - 72 * U, hy - 88 * U, 144 * U, 176 * U, 72 * U, CA(G.bandes[7], 255))
    Boite(hx - 72 * U, hy - 88 * U, 144 * U, 70 * U, 60 * U, CA(C2.cheveux, 235))
    Boite(hx + 28 * U, hy - 60 * U, 40 * U, 130 * U, 30 * U, CA(G.peauSombre, 50))
    -- le visage : les yeux clos, la bouche (ouverte une fois la tete basculee),
    -- les levres bleuies tant que le coeur ne bat pas
    Trait(hx - 40 * U, hy + 6 * U, hx - 16 * U, hy + 8 * U, 3 * U, CA(G.peauSombre, 200))
    Trait(hx + 16 * U, hy + 8 * U, hx + 40 * U, hy + 6 * U, 3 * U, CA(G.peauSombre, 200))
    Trait(hx, hy + 14 * U, hx - 4 * U, hy + 34 * U, 4 * U, CA(G.peauSombre, 90))
    local cya = G.rythme == "sinus" and clamp(1 - (G.clock - G.roscT) / 1.5, 0, 1) or 1
    local bo = G.b.tete
    if bo > 0.2 then
        Boite(hx - 18 * U, hy + 44 * U, 36 * U, (6 + 12 * bo) * U, 8 * U, CM(C2.levre, C2.cyanose, cya * 0.8, 255))
        Boite(hx - 13 * U, hy + 47 * U, 26 * U, (2 + 8 * bo) * U, 5 * U, CA(COL.noir, 200))
    else
        Trait(hx - 18 * U, hy + 50 * U, hx + 18 * U, hy + 50 * U, 4 * U, CM(C2.levre, C2.cyanose, cya * 0.8, 230))
    end
    -- le torse : un cylindre ombre, tranche par tranche ; la poitrine se
    -- souleve a l'insufflation
    for i = 0, NSL - 1 do
        local v0, v1 = i / NSL, (i + 1) / NSL
        local w0 = hw * Largeur(v0) * (1 + gonfle * max(0, 1 - v0 / 0.6))
        local w1 = hw * Largeur(v1) * (1 + gonfle * max(0, 1 - v1 / 0.6))
        local y0, y1 = ty + v0 * th, ty + v1 * th
        for k = 1, BR.NBANDE do
            local u0 = -1 + (k - 1) * 2 / BR.NBANDE
            local u1 = -1 + k * 2 / BR.NBANDE
            Quad(tx + u0 * w0, y0, tx + u1 * w0, y0, tx + u1 * w1, y1, tx + u0 * w1, y1, G.bandes[k])
        end
    end
    -- les epaules arrondies
    Rond(tx - hw * 0.9, ty + 26 * U, 34 * U, CA(G.bandes[2], 255))
    Rond(tx + hw * 0.9, ty + 26 * U, 34 * U, CA(G.bandes[10], 255))
    -- clavicules, sternum, pectoraux, cotes, nombril
    Trait(tx - 8 * U, ty + 26 * U, tx - hw * 0.75, ty + 18 * U, 4 * U, CA(G.peauSombre, 70))
    Trait(tx + 8 * U, ty + 26 * U, tx + hw * 0.75, ty + 18 * U, 4 * U, CA(G.peauSombre, 70))
    Trait(tx, ty + 34 * U, tx, ty + 0.42 * th, 3 * U, CA(G.peauSombre, 45))
    Arc(tx - 70 * U, ty + 0.18 * th, 80 * U, 4 * U, pi * 0.15, pi * 0.85, CA(G.peauSombre, 70))
    Arc(tx + 70 * U, ty + 0.18 * th, 80 * U, 4 * U, pi * 0.15, pi * 0.85, CA(G.peauSombre, 70))
    Rond(tx - 82 * U, ty + 0.30 * th, 7 * U, CA(G.peauSombre, 140))
    Rond(tx + 82 * U, ty + 0.30 * th, 7 * U, CA(G.peauSombre, 140))
    for k = 0, 2 do
        local y = ty + (0.46 + k * 0.06) * th
        Arc(tx, y - 120 * U, 170 * U - k * 6 * U, 2 * U, pi * 0.22, pi * 0.35, CA(G.peauSombre, 30))
        Arc(tx, y - 120 * U, 170 * U - k * 6 * U, 2 * U, pi * 0.65, pi * 0.78, CA(G.peauSombre, 30))
    end
    Rond(tx, ty + 0.80 * th, 6 * U, CA(G.peauSombre, 150))
    -- l'enfoncement sous les mains
    if m.prof > 0.1 and m.hx then
        Tache(m.hx + sx, m.hy + sy, (24 + 10 * m.prof) * U, G.peauSombre, 14 * m.prof)
    end
end

local function DessinerMains(p, G, sx, sy)
    local U, m = G.U, G.m
    local x, y = m.hx + sx, m.hy + sy + m.prof * 3 * U
    local pc = G.mainPeau
    Boite(x - 54 * U, y - 36 * U, 124 * U, 96 * U, 34 * U, CA(COL.noir, 60))
    Boite(x - 62 * U, y - 46 * U, 124 * U, 92 * U, 34 * U, CA(pc, 255))
    for k = 0, 3 do
        local x0, x1 = x - 44 * U + k * 28 * U, x - 50 * U + k * 30 * U
        Trait(x0, y - 40 * U, x1, y - 92 * U, 22 * U, CA(pc, 255))
        Trait(x0, y - 40 * U, x1, y - 92 * U, 2 * U, CM(pc, COL.noir, 0.35, 255))
    end
    Boite(x - 50 * U, y - 26 * U, 110 * U, 70 * U, 30 * U, CM(pc, COL.blanc, 0.08, 255))
    Trait(x + 40 * U, y + 10 * U, x + 92 * U, y - 24 * U, 24 * U, CA(pc, 255))
end

local function DessinerMasque(p, G, sx, sy)
    local U, m = G.U, G.m
    local bx, by = PH.Bouche(G)
    bx, by = bx + sx, by + sy
    local f = m.insTenu and 1 or 0.4
    Boite(bx - 50 * U, by - 40 * U, 100 * U, 78 * U, 34 * U, CA(C2.masque, 120 + 80 * f))
    RNDX.DrawOutlined(34 * U, bx - 50 * U, by - 40 * U, 100 * U, 78 * U, CA(COL.blanc, 200), max(1, 2 * U))
    Rond(bx, by - 2 * U, 13 * U, CA(C2.valve, 255))
    if m.insTenu then
        Arc(bx, by, 64 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * min(1, m.insT / T.insuff_max),
            CA(m.insT > T.insuff_max and COL.rouge or (m.insT >= T.insuff_min and COL.vert or COL.accent), 230))
    else
        Cercle(bx, by, (60 + 4 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, 200))
    end
end

local function DessinerDAE(p, G)
    local U, A, d = G.U, G.dae, G.d
    RNDX.DrawShadows(24 * U, A.x, A.y, A.w, A.h, CA(COL.noir, 160), 12 * U, 20 * U)
    Boite(A.x, A.y, A.w, A.h, 24 * U, CA(C2.dae, 255))
    Boite(A.x, A.y + A.h - 70 * U, A.w, 70 * U, 24 * U, CA(C2.dae2, 255))
    Boite(A.x + 20 * U, A.y + 22 * U, 190 * U, 110 * U, 10 * U, CA(C2.ecran, 255))
    local msg = "COLLEZ LES ÉLECTRODES"
    if d.sous == "analyse" then msg = "ANALYSE…"
    elseif d.sous == "choc" then msg = d.charge < 1 and "CHARGE…" or "CHOC !"
    elseif d.sous == "massage" then msg = "COMMENCEZ LA RCP"
    elseif d.sous == "rosc" then msg = "PAS DE CHOC" end
    SimpleText(msg, F_SMALL, A.x + 115 * U, A.y + 62 * U, CA(COL.vert, 240), TA_C, TA_M)
    if d.sous == "analyse" then
        local duree = d.chocs == 0 and T.analyse or T.reanalyse
        Boite(A.x + 40 * U, A.y + 94 * U, 150 * U, 8 * U, 4 * U, CA(COL.noir, 200))
        Boite(A.x + 40 * U, A.y + 94 * U, 150 * U * clamp(d.t / duree, 0, 1), 8 * U, 4 * U, CA(COL.vert, 230))
    end
    -- le bouton de choc
    local B = G.boutonChoc
    local pret = d.sous == "choc" and d.charge >= 1
    local pul = pret and (0.5 + 0.5 * sin(G.clock * 10)) or 0
    Rond(B.x, B.y, B.r + 6 * U, CA(COL.noir, 90))
    Rond(B.x, B.y, B.r, CA(C2.choc, 150 + 105 * pul))
    Tri(B.x + 4 * U, B.y - 26 * U, B.x - 14 * U, B.y + 4 * U, B.x + 2 * U, B.y + 2 * U, CA(COL.blanc, 255))
    Tri(B.x - 4 * U, B.y + 26 * U, B.x + 14 * U, B.y - 4 * U, B.x - 2 * U, B.y - 2 * U, CA(COL.blanc, 255))
    if pret then Cercle(B.x, B.y, B.r + (12 + 8 * pul) * U, 3 * U, CA(C2.choc, 200)) end
    if d.sous == "choc" and d.charge < 1 then
        Arc(B.x, B.y, B.r + 12 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * d.charge, CA(COL.blanc, 220))
    end
end

local function DessinerElectrodes(p, G, sx, sy, jolt)
    local U = G.U
    for i, pd in ipairs(G.pads) do
        local x, y = pd.x, pd.y
        if pd.cible then x, y = x + sx, y + sy - jolt * 18 * U end
        -- le cable jusqu'a l'appareil
        local ax, ay = G.dae.x + 120 * U + i * 30 * U, G.dae.y + G.dae.h - 20 * U
        local mx2, my2 = (x + ax) * 0.5, max(y, ay) + 50 * U
        Trait(ax, ay, mx2, my2, 4 * U, CA(C2.cable, 255))
        Trait(mx2, my2, x, y, 4 * U, CA(C2.cable, 255))
        Boite(x - 46 * U, y - 34 * U, 92 * U, 68 * U, 12 * U, CA(C2.electrode, 250))
        RNDX.DrawOutlined(12 * U, x - 46 * U, y - 34 * U, 92 * U, 68 * U, CA(COL.dim, 200), max(1, 1.5 * U))
        Rond(x - 6 * U, y - 4 * U, 10 * U, CA(COL.rouge, 220))
        Rond(x + 6 * U, y - 4 * U, 10 * U, CA(COL.rouge, 220))
        Tri(x - 16 * U, y, x + 16 * U, y, x, y + 18 * U, CA(COL.rouge, 220))
    end
    if G.d.sous == "electrodes" then
        for j, c in ipairs(G.cibles) do
            if G.pads[1].cible ~= j and G.pads[2].cible ~= j then
                RNDX.DrawOutlined(12 * U, c.x - 46 * U + sx, c.y - 34 * U + sy, 92 * U, 68 * U,
                    CA(COL.accent, 140 + 100 * (0.5 + 0.5 * sin(G.clock * 5))), max(1, 2 * U))
            end
        end
    end
end

local function DessinerParticules(G)
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Rond(q.x, q.y, q.taille * (0.4 + 0.6 * f), CA(f > 0.55 and COL.blanc or C2.choc, 255 * f))
        end
    end
end

local function DessinerMoniteur(p, G)
    local M, U = G.mon, G.U
    Boite(M.x, M.y, M.w, M.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, M.x, M.y, M.w, M.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("PATIENT", F_SMALL, M.x + 16 * U, M.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, M.x + 16 * U, M.y + 28 * U, CA(COL.texte, 255))
    local sinus = G.rythme == "sinus"
    SimpleText("POULS", F_SMALL, M.x + M.w - 16 * U, M.y + 10 * U, CA(COL.dim, 230), TA_R)
    SimpleText(sinus and "82" or "—", F_NUM, M.x + M.w - 16 * U, M.y + 30 * U, CA(sinus and COL.vert or COL.rouge, 255), TA_R)
    local x0, y0, lw, lh = M.x + 16 * U, M.y + 128 * U, M.w - 32 * U, 40 * U
    local n = #G.ecg
    local px, py
    local col = sinus and COL.vert or COL.ambre
    for k = 1, n do
        local idx = (G.ecgI + k - 1) % n + 1
        local x = x0 + (k - 1) / (n - 1) * lw
        local y = y0 - clamp(G.ecg[idx], -1.6, 1.6) * lh
        if px then Trait(px, py, x, y, 2 * U, CA(col, 60 + 190 * (k / n))) end
        px, py = x, y
    end
    SimpleText(ETAT_RYTHME[G.rythme], F_SMALL, M.x + 16 * U, M.y + M.h - 10 * U, CA(col, 240), TA_L, TA_B)
    if G.clock - G.flashChoc < 0.25 then
        Boite(M.x, M.y, M.w, M.h, 12 * U, CA(COL.blanc, 180 * (1 - (G.clock - G.flashChoc) / 0.25)))
    end
end

local function DessinerQualite(p, G)
    local Q, U, m = G.qual, G.U, G.m
    Boite(Q.x, Q.y, Q.w, Q.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, Q.x, Q.y, Q.w, Q.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("QUALITÉ DU MASSAGE", F_SMALL, Q.x + 16 * U, Q.y + 10 * U, CA(COL.dim, 230))
    -- la profondeur, en direct ; le trait blanc garde la derniere poussee
    local bx, by, bh = Q.x + 40 * U, Q.y + 50 * U, 300 * U
    local flash = clamp(1 - (G.clock - m.compT) / 0.4, 0, 1)
    Boite(bx, by, 34 * U, bh, 10 * U, CA(COL.noir, 170))
    local yMin, yMax = Ycm(by, bh, T.profondeur_min), Ycm(by, bh, T.profondeur_max)
    Boite(bx, yMin, 34 * U, yMax - yMin, 6 * U, CA(COL.vert, 150))
    Boite(bx + 4 * U, by, 26 * U, Ycm(by, bh, m.prof) - by, 8 * U, CA(COL.accent, 230))
    if m.picAff > 0 then
        local yp = Ycm(by, bh, m.picAff)
        Boite(bx - 6 * U, yp - 2 * U, 46 * U, 4 * U, 2 * U, CA(COL.blanc, 240))
        if flash > 0 then
            Cercle(bx + 17 * U, yp, (20 + 18 * (1 - flash)) * U, 2 * U, CA(m.juste and COL.vert or COL.rouge, 230 * flash))
        end
    end
    SimpleText(Txt(G, "prof", floor(m.prof * 10 + 0.5) / 10, "%.1f cm"), F_SUB, bx + 50 * U, Ycm(by, bh, m.prof),
        CA(COL.texte, 255), TA_L, TA_M)
    SimpleText("PROFONDEUR", F_SMALL, bx - 10 * U, by + bh + 10 * U, CA(COL.dim, 220))
    -- le rythme
    local rx, ry = Q.x + 330 * U, Q.y + 170 * U
    local r = 90 * U
    Arc(rx, ry, r, 10 * U, pi, TAU, CA(COL.noir, 170))
    Arc(rx, ry, r, 10 * U, Ang(T.rythme_min), Ang(T.rythme_max), CA(COL.vert, 170))
    if m.rythme then
        local a = Ang(m.rythme)
        Trait(rx, ry, rx + cos(a) * (r - 4 * U), ry + sin(a) * (r - 4 * U), 4 * U, CA(COL.blanc, 240))
        SimpleText(Txt(G, "rythme", floor(m.rythme + 0.5), "%d / min"), F_SUB, rx, ry + 16 * U, CA(COL.texte, 255), TA_C)
    end
    Rond(rx, ry, 6 * U, CA(COL.blanc, 240))
    SimpleText("RYTHME", F_SMALL, rx, ry + 46 * U, CA(COL.dim, 220), TA_C)
    -- le metronome
    local f = (G.clock * 110 / 60) % 1
    Rond(rx, ry - r - 30 * U, (8 + 8 * (1 - f)) * U, CA(COL.accent, 100 + 155 * (1 - f)))
    -- les compteurs
    local cx, cy = Q.x + 200 * U, Q.y + 290 * U
    SimpleText(m.sous == "compressions" and Txt(G, "comp", m.n, G.fmtComp)
        or Txt(G, "ins", m.ins, "INSUFFLATIONS  %d / 2"), F_SUB, cx, cy, CA(COL.texte, 255))
    local q = m.cTotal > 0 and m.cBons / m.cTotal or m.qCycle
    SimpleText(Txt(G, "q", floor(q * 100 + 0.5), "JUSTES  %d %%"), F_SUB, cx, cy + 34 * U,
        CA(q >= T.qualite_reprise and COL.vert or COL.ambre, 255))
    SimpleText(Txt(G, "cycle", m.cycles + 1, "CYCLE  %d"), F_SMALL, cx, cy + 70 * U, CA(COL.dim, 230))
    if m.pause > 3 and (G.scene == "rcp" or G.scene == "reprise") and G.d.sous == "massage" or
        (m.pause > 3 and G.scene == "rcp") then
        SimpleText(Txt(G, "pause", floor(m.pause), "SANS MASSAGE  %d s"), F_SUB, cx, cy + 100 * U,
            CA(m.pause > T.interruption_max and COL.rouge or COL.ambre, 255))
    end
    SimpleText(Txt(G, "chocs", G.d.chocs, "CHOCS DÉLIVRÉS  %d"), F_SMALL, cx, Q.y + Q.h - 30 * U, CA(COL.dim, 230))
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
    local sx, sy = ox, oy
    local sc = G.scene
    local jolt = clamp(1 - (G.clock - G.sursaut) / 0.35, 0, 1)

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    Lueur(G.tx, G.ty + G.th * 0.3, 620 * U, CA(COL.lampe, 22))
    DessinerCorps(p, G, sx, sy, jolt)
    if sc == "dae" or sc == "reprise" then
        DessinerDAE(p, G)
        DessinerElectrodes(p, G, sx, sy, jolt)
    end

    -- les reperes et les gestes du temps
    if sc == "bilan" then
        local b = G.b
        if not b.epaules then
            for i = 1, 2 do
                local x, y = PH.Epaule(G, i)
                Cercle(x + sx, y + sy, (40 + 4 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, 200))
            end
        end
        local A = G.aide
        Boite(A.x, A.y, A.w, A.h, 12 * U, CA(b.aide and COL.vert or COL.rouge, PH.Dans(mx, my, A) and 255 or 210))
        SimpleText(b.aide and "AIDE APPELÉE" or "APPELER À L'AIDE  ·  DÉFIBRILLATEUR", F_SMALL,
            A.x + A.w * 0.5, A.y + A.h * 0.5, CA(COL.blanc, 255), TA_C, TA_M)
        if not b.teteOk then
            local cx, cy = PH.Menton(G)
            Cercle(cx + sx, cy + sy, (26 + 3 * sin(p.Clock * 5)) * U, 2 * U, CA(COL.accent, b.epaules and 220 or 90))
            if b.tient == "tete" then
                Rond(cx + sx - 14 * U, cy + sy + 6 * U, 11 * U, CA(G.mainPeau, 255))
                Rond(cx + sx + 14 * U, cy + sy + 6 * U, 11 * U, CA(G.mainPeau, 255))
                Trait(cx + sx, cy + sy - 20 * U, cx + sx, cy + sy - 70 * U, 3 * U, CA(COL.accent, 160))
            end
        elseif not b.respOk then
            local bx, by = PH.Bouche(G)
            Cercle(bx + sx, by + sy, 50 * U, 2 * U, CA(COL.accent, 180))
            Arc(bx + sx, by + sy, 60 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * min(1, b.resp / T.respiration), CA(COL.accent, 230))
            if b.tient == "resp" then
                SimpleText("REGARDER  ·  ÉCOUTER  ·  SENTIR", F_SMALL, bx + sx, by + sy + 70 * U, CA(COL.texte, 230), TA_C)
            end
        end
    elseif sc == "rcp" or sc == "reprise" then
        local m, d = G.m, G.d
        if m.sous == "compressions" then
            if m.tenu then DessinerMains(p, G, sx, sy)
            elseif d.sous ~= "analyse" and d.sous ~= "rosc" and d.sous ~= "choc" then
                local x, y = PH.Sternum(G)
                Cercle(x + sx, y + sy, (40 + 5 * sin(p.Clock * (110 / 60) * TAU)) * U, 3 * U, CA(COL.accent, 200))
            end
        else
            DessinerMasque(p, G, sx, sy)
        end
    end
    DessinerParticules(G)

    if G.clock - G.flashChoc < 0.2 then
        surface.SetDrawColor(CA(COL.blanc, 200 * (1 - (G.clock - G.flashChoc) / 0.2)))
        surface.DrawRect(Z.x, Z.y, Z.w, Z.h)
    end

    DessinerMoniteur(p, G)
    DessinerQualite(p, G)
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
    if G.m.tenu then return end
    local U = G.U
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

ARK_MED_MG.Register("rcp", {
    name = "RÉANIMATION",
    hint = "",
    limit = 220, maxErr = 6,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

