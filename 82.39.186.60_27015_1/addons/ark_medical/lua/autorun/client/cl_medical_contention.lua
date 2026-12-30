-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_contention.lua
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
--  ARK_MEDICAL — L'ATTELLE ET LE PLATRE (minijeux « attelle_geste »,
--  « platre_geste »)
--
--  Le membre blesse en gros plan, l'avant-bras ou la jambe selon la blessure,
--  dans la peau du patient.
--
--  L'attelle : une FRACTURE se reduit d'abord (le membre est coude au foyer :
--  on saisit le bout, on tire dans l'axe, PUIS on realigne ; tourner sans
--  tirer, ca frotte) ; l'attelle doit prendre les deux articulations ; le
--  bandage s'enroule du bout vers le haut en chevauchant la moitie de la
--  bande (trop d'ecart : un trou ; trop chevauche : ca serre) ; et le
--  controle : l'ongle appuye doit se recolorer en moins de deux secondes,
--  sinon on desserre.
--
--  Le platre : le jersey qu'on remonte, les bandes platrees trempees juste
--  assez (le coeur mouille, pas encore pris) et enroulees de meme, le
--  modelage a la paume avant la prise, le controle.
--
--  Les chiffres vivent dans ARK_MED_CONT (sh_medical_contention), les
--  primitives et la peau dans ARK_MED_DESSIN (cl_medical_dessin).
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
local sin, cos, pi, clamp, atan2, rad, deg = math.sin, math.cos, math.pi, math.Clamp, math.atan2, math.rad, math.deg
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_B = TEXT_ALIGN_BOTTOM or 4
local TA_M = TEXT_ALIGN_CENTER
local TAU = pi * 2
local F_TITRE, F_SUB, F_SMALL = "ARK_MG_Title", "ARK_MG_Sub", "ARK_MG_Small"

local COL = D.COL
local CA, CM, OutCubic = D.CA, D.CM, D.OutCubic
local Rond, Cercle, Boite, Trait, Quad, Arc, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Arc, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur
local BR = D.Bras
local M = D.Membre

local C2 = {
    attelle = Color(150, 160, 172), mousse = Color(70, 120, 170), crepe = Color(236, 226, 204),
    crepe2 = Color(196, 184, 160),  platre = Color(238, 238, 232), mouille = Color(206, 216, 222),
    jersey = Color(214, 218, 224),  eau = Color(84, 146, 188),     bassine = Color(170, 180, 190),
    bleu = Color(112, 72, 140),     ongle = Color(232, 186, 186),  bulle = Color(220, 240, 250),
}

local NCELL = 24
local NUMS = { "1", "2", "3", "4" }

local E = {
    reduction = { scene = "reduction", court = "RÉDUCTION", titre = "RÉDUIRE LA FRACTURE",
        hint = "Saisissez le bout du membre : tirez d'abord dans l'axe, puis réalignez. Relâchez quand c'est droit." },
    attelle = { scene = "attelle", court = "ATTELLE", titre = "L'ATTELLE",
        hint = "Glissez l'attelle sous le membre : elle doit prendre les deux articulations." },
    bandage = { scene = "bandage", court = "BANDAGE", titre = "LE BANDAGE",
        hint = "Clic maintenu, passez d'un bord à l'autre, du bout vers le haut, en chevauchant la moitié de la bande." },
    protection = { scene = "protection", court = "JERSEY", titre = "LE JERSEY",
        hint = "Saisissez le jersey au bout du membre et remontez-le jusqu'en haut." },
    bandes = { scene = "bandes", court = "BANDES", titre = "LES BANDES PLÂTRÉES",
        hint = "Trempez la bande jusqu'à ce que les bulles cessent, puis enroulez du bout vers le haut." },
    modelage = { scene = "modelage", court = "MODELAGE", titre = "LE MODELAGE",
        hint = "Lissez le plâtre de la paume, clic maintenu, avant qu'il ne prenne." },
    controle = { scene = "controle", court = "CONTRÔLE", titre = "LE CONTRÔLE",
        hint = "Appuyez sur un ongle (clic maintenu), relâchez : il doit se recolorer en moins de deux secondes." },
}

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

-- ── Le membre (commun aux gestes : cl_medical_dessin) ───────────────────────
local Demi, Angle, Point = M.Demi, M.Angle, M.Point

--- (u, v) d'un point d'ecran, membre redresse (nil hors du membre).
local function Repere(G, x, y)
    local u, v = M.Repere(G, x, y)
    if u < 0 or u > 1.3 then return nil end
    return u, v
end

-- ── Init ────────────────────────────────────────────────────────────────────
local function InitCommun(p, cfg, platre)
    local X = ARK_MED_CONT
    T = X and X.Tempo
    if not (T and D and BR and M) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local zone = isstring(cfg.zone) and cfg.zone or ""
    local membre = zone:find("jambe", 1, true) and "jambe" or "bras"
    local fracture = X.FRACTURES[cfg.injId] and true or false
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        platre = platre, fracture = fracture,
        entorse = cfg.injId == "entorse",
        nom = isstring(cfg.inj) and cfg.inj or "FRACTURE",
        dort = cfg.dort == true, theta = 0, uf = math.Rand(0.42, 0.58), sursaut = -9,
        vInst = 0, lastX = nil, lastY = nil, coupT = -9,
    }
    p.G = G
    for k = 1, 60 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    local function X0(v) return G.cx + v * U end
    local function Y0(v) return G.oy + v * U end
    G.zone = { x = X0(-930), y = Y0(150), w = 1310 * U, h = 720 * U }
    G.panneau = { x = X0(410), y = Y0(150), w = 480 * U, h = 720 * U }
    G.plateau = { x = X0(-930), y = Y0(892), w = 1820 * U, h = 58 * U }
    local Z = G.zone
    -- le membre et sa peau, eclaires comme ceux des autres gestes
    M.Nouveau(G, membre, Z.x + 60 * U, Z.w - 330 * U, Z.y + 300 * U, (membre == "jambe" and 160 or 130) * U)

    G.bd = { front = 1.0, strips = {}, serre = 0, side = nil, uSum = 0, uN = 0 }
    G.ongle = { tenu = false, appui = 0, relT = nil, attente = 0 }
    if platre then
        G.etapes = { E.protection, E.bandes, E.modelage, E.controle }
        G.jersey = 1.06
        G.rouleau = { etat = "sec", t = 0, tours = 0, porte = false, x = 0, y = 0 }
        G.bassine = { x = Z.x + 70 * U, y = Z.y + Z.h - 150 * U, w = 240 * U, h = 120 * U }
        G.reposRouleau = { x = Z.x + 400 * U, y = Z.y + Z.h - 90 * U }
        G.bosses = {}
        for i = 1, NCELL * 2 do G.bosses[i] = math.Rand(0.2, 0.7) end
        G.bullesT = 0
    else
        G.etapes = fracture and { E.reduction, E.attelle, E.bandage, E.controle } or { E.attelle, E.bandage, E.controle }
        if fracture then
            G.theta0 = rad(math.Rand(13, 22)) * (math.random() < 0.5 and -1 or 1)
            G.theta = G.theta0
        end
        G.att = { w = G.L.len * 0.96, h = G.L.e * 2.7, x = Z.x + Z.w * 0.42, y = Z.y + Z.h - 70 * U,
            cx = G.L.x0 + G.L.len * 0.5, cy = G.L.yc, porte = false, posee = false }
        G.att.rx, G.att.ry = G.att.x, G.att.y
    end
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Point(G, u, v) return Point(G, u, v) end
function PH.Demi(G, u) return Demi(G, u) end
function PH.Foyer(G) return G.L.x0 + G.uf * G.L.len, G.L.yc end
function PH.Ongle(G) return Point(G, 1.0, 0) end
function PH.Desserrer(G) local P = G.panneau return P.x + 30 * G.U, P.y + 560 * G.U end
function PH.Dans(px, py, b) return px >= b.x and px <= b.x + b.w and py >= b.y and py <= b.y + b.h end

-- le bout du doigt (ou de l'orteil) du milieu, ou l'on appuie
local function Ongle(G)
    local x, y = Point(G, 1.0, -0.15)
    local a = Angle(G, 1)
    local l = (G.membre == "jambe" and 70 or 118) * G.U
    return x + cos(a) * l, y + sin(a) * l
end
PH.Ongle = Ongle

local function Sursaut(p, G, msg)
    if G.dort then return end
    G.sursaut = G.clock
    p.Shake = max(p.Shake or 0, 8 * G.U)
    if msg then Info(p, G, msg) end
end

-- ── L'enroulement : une passe d'un bord a l'autre pose une bande ───────────
local function Poser(p, G, up)
    local bd, U = G.bd, G.U
    if up > bd.front + 0.02 then
        Info(p, G, "Remontez : le bout du membre est déjà fait.")
        return false
    end
    local av = (bd.front - up) * G.L.len
    if av > T.avance_max * U then
        p:Warn("Trou dans la bande : chevauchez la moitié de la précédente.", 0.5, 3)
    elseif av < T.avance_min * U * 0.5 then
        bd.serre = bd.serre + 1
        if bd.serre == T.serre_max then Info(p, G, "Ça s'épaissit : ça va serrer.") end
    end
    bd.front = min(bd.front, up)
    bd.strips[#bd.strips + 1] = up
    Son("physics/cardboard/cardboard_box_impact_soft1.wav", 120 + math.random(0, 30), 0.25)
    return true
end

local function Passe(p, G, mx, my)
    local W = G.bd
    local u = (mx - G.L.x0) / G.L.len
    local v = (my - G.L.yc) / Demi(G, u)
    if abs(v) < 0.6 and u >= -0.02 and u <= 1.02 then W.uSum, W.uN = W.uSum + u, W.uN + 1 end
    local side = v < -1.05 and -1 or (v > 1.05 and 1 or 0)
    if side ~= 0 then
        local pose = false
        -- (une passe trop vive pour etre echantillonnee au milieu se compte
        -- a l'endroit ou elle franchit le bord)
        if W.side and side ~= W.side then pose = Poser(p, G, W.uN > 0 and W.uSum / W.uN or u) end
        W.side, W.uSum, W.uN = side, 0, 0
        return pose
    end
    return false
end

-- ── Mise a jour ─────────────────────────────────────────────────────────────
local function Reduction(p, G, mx, my)
    local R = G.red
    if not R then return end
    local fx, fy = PH.Foyer(G)
    local a = atan2(my - fy, mx - fx)
    local r = Dist(mx, my, fx, fy)
    R.traction = r - R.r0
    local d = a - R.a0
    while d > pi do d = d - TAU end
    while d < -pi do d = d + TAU end
    local voulu = clamp(R.th0 + d, rad(-40), rad(40))
    if R.traction < T.traction * G.U then
        if abs(voulu - R.th0) > rad(2) and G.clock - G.coupT > 1 then
            G.coupT = G.clock
            p:Warn("Ça frotte : tirez d'abord dans l'axe.", 0.5, 4)
            Sursaut(p, G, "Le patient hurle : les fragments s'accrochent.")
        end
    else
        G.theta = voulu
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
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then p.Def.Release(p, MOUSE_LEFT) end
    end
    G.vInst = G.lastX and Dist(mx, my, G.lastX, G.lastY) / max(dt, 0.001) or 0
    G.lastX, G.lastY = mx, my
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
        end
    end
    if G.trans > 0 then G.trans = G.trans - dt return end

    local sc = G.scene
    if sc == "reduction" then
        Reduction(p, G, mx, my)
    elseif sc == "attelle" then
        local A = G.att
        if A.porte then A.x, A.y = mx, my end
    elseif sc == "bandage" or sc == "bandes" then
        if sc == "bandes" then
            local Rl = G.rouleau
            if Rl.porte and Rl.etat ~= "pret" then
                Rl.x, Rl.y = mx, my
                if PH.Dans(mx, my, G.bassine) then
                    Rl.t = Rl.t + dt
                    G.bullesT = G.bullesT + dt
                    if Rl.t < T.trempage_min and G.bullesT > 0.06 then
                        G.bullesT = 0
                        D.Emettre(G, mx + math.Rand(-30, 30) * G.U, my, 0, -80 * G.U, 0.7, 4 * G.U, D.P_POUSS)
                    end
                end
            end
        end
        if G.gauche and (sc == "bandage" or G.rouleau.etat == "pret") then
            if Passe(p, G, mx, my) then
                if sc == "bandes" then
                    local Rl = G.rouleau
                    Rl.tours = Rl.tours + 1
                    if Rl.tours >= T.tours_rouleau and G.bd.front > 0.05 then
                        Rl.etat, Rl.t, Rl.tours, Rl.porte = "sec", 0, 0, false
                        G.gauche = false
                        Info(p, G, "Bande finie : trempez-en une autre.")
                    end
                end
                if G.bd.front <= 0.05 then
                    G.gauche = false
                    Info(p, G, sc == "bandage" and "Le bandage tient le membre." or "Le plâtre couvre le membre.")
                    Suivant(p, G)
                end
            end
        end
    elseif sc == "protection" then
        if G.tireJersey then
            local u = (mx - G.L.x0) / G.L.len
            G.jersey = clamp(min(G.jersey, u), 0, 1.06)
            if G.jersey <= 0.04 then
                G.tireJersey = false
                Son("physics/cardboard/cardboard_box_impact_soft2.wav", 140, 0.3)
                Info(p, G, "Le jersey couvre le membre.")
                Suivant(p, G)
            end
        end
    elseif sc == "modelage" then
        G.modT0 = G.modT0 or G.clock
        if G.gauche and G.vInst > 200 * G.U then
            local u, v = Repere(G, mx, my)
            if u and u <= 1 and abs(v) <= 1.1 then
                for i = 1, NCELL * 2 do
                    local cu = ((i - 1) % NCELL + 0.5) / NCELL
                    local cv = i <= NCELL and -0.5 or 0.5
                    local cx, cy = Point(G, cu, cv)
                    if Dist(mx, my, cx, cy) < 75 * G.U then
                        G.bosses[i] = max(0, G.bosses[i] - dt * G.vInst / (260 * G.U))
                    end
                end
            end
        end
        local reste = 0
        for i = 1, NCELL * 2 do if G.bosses[i] > 0.08 then reste = reste + 1 end end
        G.reste = reste
        if reste == 0 then
            Info(p, G, "Le plâtre est lisse.")
            Suivant(p, G)
        elseif G.clock - G.modT0 > T.prise then
            p:Warn("Le plâtre a pris avec des bosses : il blessera.", 1, 6)
            for i = 1, NCELL * 2 do G.bosses[i] = 0 end
            Suivant(p, G)
        end
    elseif sc == "controle" then
        local O = G.ongle
        if O.tenu then O.appui = O.appui + dt end
        if O.relT and G.clock - O.relT >= O.attente then
            O.relT = nil
            if G.bd.serre >= T.serre_max then
                p:Warn("Trop serré : l'ongle reste pâle. Desserrez.", 0.5, 4)
                G.desserrer = true
            else
                G.finT = G.clock
                Info(p, G, "Recoloration normale : le sang passe.")
                Son("buttons/button14.wav", 120, 0.4)
            end
        end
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
    local sc = G.scene
    local U = G.U
    if sc == "reduction" then
        local u, v = Repere(G, mx, my)
        if u and u > G.uf + 0.08 and abs(v) <= 1.15 then
            local fx, fy = PH.Foyer(G)
            G.red = { a0 = atan2(my - fy, mx - fx), r0 = Dist(mx, my, fx, fy), th0 = G.theta, traction = 0 }
            Sursaut(p, G)
        end
    elseif sc == "attelle" then
        local A = G.att
        if PH.Dans(mx, my, { x = A.x - A.w * 0.5, y = A.y - A.h * 0.5, w = A.w, h = A.h }) then A.porte = true end
    elseif sc == "bandage" then
        G.bd.side, G.bd.uSum, G.bd.uN = nil, 0, 0
    elseif sc == "bandes" then
        local Rl = G.rouleau
        if Rl.etat == "pret" then
            G.bd.side, G.bd.uSum, G.bd.uN = nil, 0, 0
        elseif Dist(mx, my, G.reposRouleau.x, G.reposRouleau.y) <= 50 * U then
            Rl.porte, Rl.t = true, 0
        end
    elseif sc == "protection" then
        local u, v = Repere(G, mx, my)
        if u and u >= G.jersey - 0.08 and abs(v) <= 1.2 then G.tireJersey = true end
    elseif sc == "controle" then
        if G.desserrer then
            local x, y = PH.Desserrer(G)
            if mx >= x and mx <= x + 260 * U and my >= y and my <= y + 50 * U then
                G.desserrer, G.bd.serre = false, 0
                Info(p, G, "Bandage desserré : contrôlez à nouveau.")
                Son("physics/cardboard/cardboard_box_impact_soft1.wav", 90, 0.3)
            end
            return
        end
        if G.finT or G.ongle.relT then return end
        local ox, oy = Ongle(G)
        if Dist(mx, my, ox, oy) <= 30 * U then G.ongle.tenu, G.ongle.appui = true, 0 end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur or mc ~= MOUSE_LEFT then return end
    G.gauche = false
    local sc = G.scene
    if sc == "reduction" and G.red then
        local R = G.red
        G.red = nil
        if abs(G.theta) <= rad(T.alignement) and R.traction >= T.traction * G.U then
            G.theta = 0
            Son("physics/body/body_medium_break2.wav", 110, 0.5)
            Sursaut(p, G)
            Info(p, G, "Le foyer est réduit : l'os est dans l'axe.")
            Suivant(p, G)
        else
            G.theta = G.theta * 0.5 + G.theta0 * 0.5
            Info(p, G, "Les fragments se redéplacent : gardez la traction jusqu'à l'alignement.")
        end
    elseif sc == "attelle" and G.att.porte then
        local A = G.att
        A.porte = false
        A.x, A.y = p:CursorPos()   -- la ou on la lache, pas ou elle etait a l'image d'avant
        if Dist(A.x, A.y, A.cx, A.cy) <= 26 * G.U then
            A.posee, A.x, A.y = true, A.cx, A.cy
            Son("physics/wood/wood_box_impact_soft1.wav", 110, 0.4)
            Info(p, G, "L'attelle prend les deux articulations.")
            Suivant(p, G)
        else
            A.x, A.y = A.rx, A.ry
            Info(p, G, "Centrez-la sous le membre : une articulation au-dessus, une au-dessous.")
        end
    elseif sc == "bandes" then
        local Rl = G.rouleau
        if Rl.porte and Rl.etat ~= "pret" then
            Rl.porte = false
            if Rl.t <= 0 then
                Rl.x, Rl.y = G.reposRouleau.x, G.reposRouleau.y
            elseif Rl.t < T.trempage_min then
                p:Warn("Bande trop vite sortie : le cœur est resté sec.", 0.5, 3)
                Rl.t = 0
            elseif Rl.t > T.trempage_max then
                p:Warn("Bande trop longtemps dans l'eau : elle a commencé à prendre.", 0.5, 3)
                Rl.t = 0
            else
                Rl.etat = "pret"
                Info(p, G, "Bande à point : enroulez.")
                Son("ambient/water/drip2.wav", 110, 0.4)
            end
        end
    elseif sc == "protection" then
        G.tireJersey = false
    elseif sc == "controle" and G.ongle.tenu then
        local O = G.ongle
        O.tenu = false
        if O.appui < T.blanchiment then
            Info(p, G, "Appuyez plus longtemps sur l'ongle.")
        else
            O.relT = G.clock
            O.attente = G.bd.serre >= T.serre_max and T.recolo_serre or T.recoloration
        end
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function DessinerAttelle(G, a)
    local A, U = G.att, G.U
    local x, y = A.x - A.w * 0.5, A.y - A.h * 0.5
    Boite(x + 8 * U, y + 10 * U, A.w, A.h, 16 * U, CA(COL.noir, 60 * a / 255))
    Boite(x, y, A.w, A.h, 16 * U, CA(C2.attelle, a))
    Boite(x + 12 * U, y + 12 * U, A.w - 24 * U, A.h - 24 * U, 12 * U, CA(C2.mousse, a))
    for k = 1, 3 do
        local sx = x + A.w * k / 4
        Boite(sx - 14 * U, y - 6 * U, 28 * U, A.h + 12 * U, 6 * U, CA(COL.noir, a * 0.35))
    end
end

local function Bande(G, u, col, col2, a)
    local U = G.U
    local W = T.bande * U
    local h = Demi(G, u) * 1.05
    local x = G.L.x0 + u * G.L.len
    local yc = G.L.yc
    Quad(x - W * 0.5 + W * 0.18, yc - h, x + W * 0.5 + W * 0.18, yc - h,
        x + W * 0.5 - W * 0.18, yc + h, x - W * 0.5 - W * 0.18, yc + h, CA(col, a))
    Quad(x - W * 0.5, yc, x + W * 0.5, yc, x + W * 0.5 - W * 0.18, yc + h, x - W * 0.5 - W * 0.18, yc + h, CA(col2, a * 0.45))
    Trait(x - W * 0.5 + W * 0.18, yc - h, x - W * 0.5 - W * 0.18, yc + h, max(1, 1.5 * U), CA(col2, a))
end

local function DessinerMembre(p, G, sx, sy)
    local U, L = G.U, G.L
    local jolt = clamp(1 - (G.clock - G.sursaut) / 0.3, 0, 1)
    sy = sy - jolt * 10 * U
    -- l'ombre et la peau (le membre commun), puis la main ou le pied
    M.Dessiner(G, sx, sy)
    -- la main (ou le pied), qui suit le bout
    local a1 = Angle(G, 1)
    local c1, s1 = cos(a1), sin(a1)
    local serre = G.scene == "controle" and G.bd.serre >= T.serre_max
    local peauBout = serre and CM(G.peau, C2.bleu, 0.35, 255) or G.peau
    local px, py = Point(G, 1.0, 0)
    if G.membre == "bras" then
        Rond(px + c1 * 40 * U + sx, py + s1 * 40 * U + sy, L.e * 0.78, CA(peauBout, 255))
        for k = -1, 2 do
            local bx, by = Point(G, 1.0, -0.15 + k * 0.36)
            local l = (k == -1 or k == 2) and 96 or 118
            Trait(bx + c1 * 40 * U + sx, by + s1 * 40 * U + sy, bx + c1 * l * U + sx, by + s1 * l * U + sy, 24 * U, CA(peauBout, 255))
        end
        local tx, ty = Point(G, 0.97, -1.0)
        Trait(tx + sx, ty + sy, tx + (c1 * 60 + s1 * 30) * U + sx, ty + (s1 * 60 - c1 * 30) * U + sy, 26 * U, CA(peauBout, 255))
    else
        Rond(px + c1 * 26 * U + sx, py + s1 * 26 * U + sy, L.e * 0.7, CA(peauBout, 255))
        for k = -2, 2 do
            local bx, by = Point(G, 1.0, k * 0.3)
            Trait(bx + c1 * 40 * U + sx, by + s1 * 40 * U + sy, bx + c1 * 70 * U + sx, by + s1 * 70 * U + sy, 18 * U, CA(peauBout, 255))
        end
    end
    -- l'hematome du foyer, l'enflure d'une entorse
    if G.fracture then
        local fx, fy = Point(G, G.uf, 0.1)
        Tache(fx + sx, fy + sy, L.e * 0.8, C2.bleu, G.platre and 30 or 55)
    end
    if G.entorse then
        local fx, fy = Point(G, 0.95, 0)
        Tache(fx + sx, fy + sy, L.e * 0.9, C2.bleu, 50)
    end
    return sy
end

local function DessinerHabillage(p, G, sx, sy)
    local U = G.U
    if G.platre then
        -- le jersey
        if G.jersey < 1.06 then
            local u0 = max(0, G.jersey)
            for i = 0, 29 do
                local ua, ub = u0 + (1.06 - u0) * i / 30, u0 + (1.06 - u0) * (i + 1) / 30
                local ha, hb = Demi(G, ua) * 1.03, Demi(G, ub) * 1.03
                local xa, xb = G.L.x0 + ua * G.L.len + sx, G.L.x0 + ub * G.L.len + sx
                Quad(xa, G.L.yc - ha + sy, xb, G.L.yc - hb + sy, xb, G.L.yc + hb + sy, xa, G.L.yc + ha + sy, CA(C2.jersey, 235))
                if i % 2 == 0 then Trait(xa, G.L.yc - ha + sy, xa, G.L.yc + ha + sy, max(1, U), CA(COL.dim, 60)) end
            end
        end
        local mouille = G.scene == "bandes" or G.scene == "modelage"
        for _, u in ipairs(G.bd.strips) do Bande(G, u, mouille and C2.mouille or C2.platre, C2.crepe2, 250) end
        if G.scene == "modelage" then
            for i = 1, NCELL * 2 do
                local b = G.bosses[i]
                if b > 0.08 then
                    local cu = ((i - 1) % NCELL + 0.5) / NCELL
                    local cx, cy = Point(G, cu, i <= NCELL and -0.5 or 0.5)
                    Tache(cx + sx, cy + sy, (10 + 26 * b) * U, COL.blanc, 70 * b)
                    Rond(cx + sx + 6 * U, cy + sy + 8 * U, (4 + 8 * b) * U, CA(COL.noir, 40 * b))
                end
            end
        end
    else
        for _, u in ipairs(G.bd.strips) do Bande(G, u, C2.crepe, C2.crepe2, 250) end
    end
end

local function DessinerBassine(p, G)
    local U, B = G.U, G.bassine
    Boite(B.x + 6 * U, B.y + 8 * U, B.w, B.h, B.h * 0.4, CA(COL.noir, 70))
    Boite(B.x, B.y, B.w, B.h, B.h * 0.4, CA(C2.bassine, 255))
    Boite(B.x + 12 * U, B.y + 12 * U, B.w - 24 * U, B.h - 24 * U, (B.h - 24 * U) * 0.4, CA(C2.eau, 230))
    Boite(B.x + 30 * U, B.y + 20 * U, B.w * 0.4, 8 * U, 4 * U, CA(COL.blanc, 60))
    SimpleText("EAU TIÈDE", F_SMALL, B.x + B.w * 0.5, B.y + B.h + 6 * U, CA(COL.dim, 200), TA_C)
    local Rl = G.rouleau
    if Rl.etat ~= "pret" then
        local x, y = Rl.porte and Rl.x or G.reposRouleau.x, Rl.porte and Rl.y or G.reposRouleau.y
        Boite(x - 50 * U, y - 24 * U, 100 * U, 48 * U, 20 * U, CA(Rl.t > 0 and C2.mouille or C2.platre, 255))
        Cercle(x + 40 * U, y, 20 * U, max(1, 2 * U), CA(COL.dim, 160))
    end
end

local function DessinerPanneau(p, G)
    local P, U = G.panneau, G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("BLESSURE", F_SMALL, P.x + 16 * U, P.y + 10 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, P.x + 16 * U, P.y + 30 * U, CA(COL.texte, 255))
    SimpleText(G.membre == "jambe" and "JAMBE" or "AVANT-BRAS", F_SMALL, P.x + P.w - 16 * U, P.y + 10 * U, CA(COL.dim, 230), TA_R)
    SimpleText(G.dort and "Patient anesthésié" or "Patient conscient", F_SMALL, P.x + 16 * U, P.y + 70 * U,
        CA(G.dort and COL.vert or COL.ambre, 230))
    local sc = G.scene
    local y = P.y + 120 * U
    if sc == "reduction" then
        SimpleText("ANGULATION", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        SimpleText(Txt(G, "angle", floor(abs(deg(G.theta)) + 0.5), "%d°"), F_SUB, P.x + 16 * U, y + 22 * U,
            CA(abs(deg(G.theta)) <= T.alignement and COL.vert or COL.ambre, 240))
        local tr = G.red and G.red.traction or 0
        SimpleText("TRACTION", F_SMALL, P.x + 16 * U, y + 70 * U, CA(COL.dim, 230))
        local f = clamp(tr / (T.traction * U * 1.6), 0, 1)
        Boite(P.x + 16 * U, y + 96 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U + (P.w - 32 * U) * 0.625, y + 96 * U, (P.w - 32 * U) * 0.375, 18 * U, 6 * U, CA(COL.vert, 90))
        Boite(P.x + 16 * U, y + 96 * U, (P.w - 32 * U) * f, 18 * U, 6 * U, CA(f >= 0.625 and COL.vert or COL.accent, 230))
    elseif sc == "bandage" or sc == "bandes" then
        SimpleText("BANDE", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        local couvert = clamp((1 - G.bd.front) / 0.95, 0, 1)
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * couvert, 18 * U, 6 * U, CA(COL.accent, 230))
        SimpleText(Txt(G, "tours", #G.bd.strips, "%d tours"), F_SMALL, P.x + P.w - 16 * U, y + 50 * U, CA(COL.dim, 220), TA_R)
        SimpleText("SERRAGE", F_SMALL, P.x + 16 * U, y + 90 * U, CA(COL.dim, 230))
        local sf = clamp(G.bd.serre / T.serre_max, 0, 1)
        Boite(P.x + 16 * U, y + 116 * U, P.w - 32 * U, 14 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 116 * U, (P.w - 32 * U) * sf, 14 * U, 6 * U, CA(sf >= 1 and COL.rouge or COL.vert, 220))
        if sc == "bandes" then
            local Rl = G.rouleau
            SimpleText("TREMPAGE", F_SMALL, P.x + 16 * U, y + 160 * U, CA(COL.dim, 230))
            local bx, bw = P.x + 16 * U, P.w - 32 * U
            Boite(bx, y + 186 * U, bw, 18 * U, 6 * U, CA(COL.noir, 170))
            Boite(bx + bw * T.trempage_min / 7, y + 186 * U, bw * (T.trempage_max - T.trempage_min) / 7, 18 * U, 6 * U, CA(COL.vert, 90))
            Boite(bx, y + 186 * U, bw * clamp(Rl.t / 7, 0, 1), 18 * U, 6 * U, CA(C2.eau, 230))
            SimpleText(Rl.etat == "pret" and Txt(G, "rl", T.tours_rouleau - Rl.tours, "bande prête : %d tours")
                or "bande sèche", F_SMALL, bx, y + 212 * U, CA(Rl.etat == "pret" and COL.vert or COL.dim, 230))
        end
    elseif sc == "modelage" then
        local t0 = G.modT0 or G.clock
        local f = clamp((G.clock - t0) / T.prise, 0, 1)
        SimpleText("LE PLÂTRE PREND", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        Boite(P.x + 16 * U, y + 26 * U, P.w - 32 * U, 18 * U, 6 * U, CA(COL.noir, 170))
        Boite(P.x + 16 * U, y + 26 * U, (P.w - 32 * U) * f, 18 * U, 6 * U, CA(f > 0.75 and COL.rouge or COL.ambre, 230))
        SimpleText(Txt(G, "bosses", G.reste or NCELL * 2, "%d bosses"), F_SUB, P.x + 16 * U, y + 60 * U, CA(COL.texte, 240))
    elseif sc == "controle" then
        local O = G.ongle
        SimpleText("RECOLORATION", F_SMALL, P.x + 16 * U, y, CA(COL.dim, 230))
        local t = O.relT and (G.clock - O.relT) or 0
        SimpleText(Txt(G, "recolo", floor(t * 10 + 0.5) / 10, "%.1f s"), F_SUB, P.x + 16 * U, y + 22 * U,
            CA(t > 2 and COL.rouge or COL.texte, 240))
        if O.tenu then
            Arc(P.x + P.w - 50 * U, y + 30 * U, 22 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * min(1, O.appui / T.blanchiment), CA(COL.accent, 230))
        end
        if G.desserrer then
            local x, yy = PH.Desserrer(G)
            Boite(x, yy, 260 * U, 50 * U, 10 * U, CA(COL.ambre, 230))
            SimpleText("DESSERRER", F_SUB, x + 130 * U, yy + 25 * U, CA(COL.fond, 255), TA_C, TA_M)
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
    local mx, my = p:CursorPos()
    local U, Z = G.U, G.zone
    local sc = G.scene

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(COL.drap, 255))
    Lueur(G.L.x0 + G.L.len * 0.5, G.L.yc, 640 * U, CA(COL.lampe, 22))
    if not G.platre and G.att.posee then DessinerAttelle(G, 255) end
    local sy = DessinerMembre(p, G, ox, oy)
    DessinerHabillage(p, G, ox, sy)
    if not G.platre and not G.att.posee and sc == "attelle" then
        DessinerAttelle(G, G.att.porte and 200 or 255)
        local A = G.att
        RNDX.DrawOutlined(16 * U, A.cx - A.w * 0.5, A.cy - A.h * 0.5, A.w, A.h,
            CA(COL.accent, 90 + 80 * (0.5 + 0.5 * sin(G.clock * 4))), max(1, 2 * U))
    end
    if sc == "reduction" then
        local fx, fy = PH.Foyer(G)
        Cercle(fx + ox, fy + sy, 30 * U, max(1, 2 * U), CA(COL.rouge, 120 + 80 * sin(G.clock * 5)))
        if not G.red then
            local gx, gy = Point(G, 0.85, 0)
            Cercle(gx + ox, gy + sy, (34 + 4 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
        end
    elseif sc == "bandes" then
        DessinerBassine(p, G)
    elseif sc == "bandage" and #G.bd.strips == 0 then
        local x, y = Point(G, 0.97, 0)
        Cercle(x, y, (40 + 4 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
    elseif sc == "protection" and G.jersey > 0.9 then
        local x, y = Point(G, 1.0, 0)
        Cercle(x, y, (40 + 4 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
    elseif sc == "controle" then
        local x, y = Ongle(G)
        local O = G.ongle
        local blanc = O.tenu and min(1, O.appui / 0.3) or (O.relT and clamp(1 - (G.clock - O.relT) / O.attente, 0, 1) or 0)
        Rond(x, y, 11 * U, CM(C2.ongle, COL.blanc, blanc, 255))
        if not O.tenu and not O.relT and not G.finT then
            Cercle(x, y, (26 + 3 * sin(G.clock * 5)) * U, 2 * U, CA(COL.accent, 200))
        end
    end
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Cercle(q.x, q.y, q.taille * (1.4 - f * 0.4), max(1, U), CA(C2.bulle, 200 * f))
        end
    end
    if sc == "bandes" and G.rouleau.etat == "pret" and G.gauche then
        Rond(mx, my, 16 * U, CA(C2.mouille, 230))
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
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

local function Definition(id, nom, platre)
    return {
        name = nom, hint = "", limit = platre and 180 or 150, maxErr = 4,
        Init = function(p, cfg) InitCommun(p, cfg, platre) end,
        Update = Update, Click = Click, Release = Release, Paint = Paint, Cursor = Curseur,
        PH = PH,
    }
end
Inscrire("attelle_geste", Definition("attelle_geste", "ATTELLE", false))
Inscrire("platre_geste", Definition("platre_geste", "PLÂTRE", true))

