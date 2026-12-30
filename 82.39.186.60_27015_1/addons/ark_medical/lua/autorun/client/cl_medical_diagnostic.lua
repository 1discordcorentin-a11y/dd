-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_diagnostic.lua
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
--  ARK_MEDICAL — LE DIAGNOSTIC AU CHAKRA (minijeu « diagnostic_chakra »)
--
--  Le corps du patient en planche, de face. La paume du soignant, chargee de
--  chakra, revele sous elle le reseau : les canaux, les tenketsu. Ce qu'on y
--  cherche depend de la blessure :
--
--    empoisonnement  le toxique teinte le reseau autour de son point
--                    d'entree, dans la zone touchee. On le remonte la ou il
--                    est le plus dense, on designe la source ; puis la paume
--                    posee dessus, on tire LENTEMENT une goutte de poison
--                    hors de la peau (trop vite, de travers : elle eclate)
--    reseau abime    des canaux rompus, qui crepitent. On les trouve tous,
--                    puis on ponte chacun en dosant le flux de chakra :
--                    trop peu, le pont ne tient pas ; trop, ca reflue
--
--  Les chiffres vivent dans ARK_MED_DIAG (sh_medical_diagnostic), les
--  primitives dans ARK_MED_DESSIN (cl_medical_dessin).
-- ============================================================================

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local D = ARK_MED_DESSIN
local RNDX = include("rndx.lua")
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
local Rond, Cercle, Boite, Trait, Quad, Arc, Tache = D.Rond, D.Cercle, D.Boite, D.Trait, D.Quad, D.Arc, D.Tache
local Son, Dist, Txt, Lueur = D.Son, D.Dist, D.Txt, D.Lueur

local C2 = {
    planche = Color(14, 26, 36),   corps = Color(30, 48, 62),    bord = Color(74, 112, 132),
    canal = Color(62, 205, 210),   poison = Color(172, 82, 214), poison2 = Color(120, 214, 100),
    paume = Color(110, 236, 140),  eau = Color(170, 226, 240),  fiole = Color(200, 220, 230),
    rupture = Color(255, 210, 120),
}

local ZONES_NOM = { tete = "TÊTE", thorax = "TORSE", bras_d = "BRAS DROIT", bras_g = "BRAS GAUCHE",
    jambe_d = "JAMBE DROITE", jambe_g = "JAMBE GAUCHE" }
local ZONES_COURT = { tete = "tête", thorax = "torse", bras_d = "bras droit", bras_g = "bras gauche",
    jambe_d = "jambe droite", jambe_g = "jambe gauche" }

-- ── Le reseau de chakra (unites du corps, de face : 0 en haut du crane, x < 0
--    a gauche de l'ecran = cote droit du patient, qui nous fait face)
local CANAUX = {
    { "thorax", 0, 120, 0, 420 },
    { "thorax", 0, 150, -70, 160 },        { "thorax", 0, 150, 70, 160 },
    { "thorax", 0, 420, -40, 430 },        { "thorax", 0, 420, 40, 430 },
    { "thorax", -50, 157, -40, 430 },      { "thorax", 50, 157, 40, 430 },
    { "thorax", 0, 210, 16, 214 },
    { "tete", 0, 120, 0, 94 },             { "tete", 0, 94, 0, 58 },
    { "bras_d", -70, 160, -95, 290, -110, 410, -116, 452 },
    { "bras_g", 70, 160, 95, 290, 110, 410, 116, 452 },
    { "jambe_d", -40, 430, -46, 590, -48, 730, -50, 762 },
    { "jambe_g", 40, 430, 46, 590, 48, 730, 50, 762 },
}
local NOEUDS, ARETES, VOISINS = {}, {}, {}
do
    local index = {}
    local function Noeud(x, y, zone)
        local k = floor(x + 0.5) .. ":" .. floor(y + 0.5)
        if index[k] then return index[k] end
        NOEUDS[#NOEUDS + 1] = { x = x, y = y, zone = zone }
        index[k] = #NOEUDS
        VOISINS[#NOEUDS] = {}
        return #NOEUDS
    end
    local function Arete(a, b)
        if a == b then return end
        ARETES[#ARETES + 1] = { a = a, b = b }
        local v = VOISINS
        v[a][#v[a] + 1] = b
        v[b][#v[b] + 1] = a
    end
    for _, c in ipairs(CANAUX) do
        local zone = c[1]
        local prec = Noeud(c[2], c[3], zone)
        for i = 2, #c - 3, 2 do
            local x1, y1, x2, y2 = c[i], c[i + 1], c[i + 2], c[i + 3]
            local l = sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
            local n = max(1, math.ceil(l / 24))
            for j = 1, n do
                local t = j / n
                local q = Noeud(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, zone)
                Arete(prec, q)
                prec = q
            end
        end
    end
    -- l'anneau du crane, relie au centre et au cou
    local centre, bas = Noeud(0, 58, "tete"), Noeud(0, 94, "tete")
    local anneau = {}
    for i = 0, 11 do
        local t = pi * 0.5 + i / 12 * TAU
        anneau[i + 1] = i == 0 and bas or Noeud(cos(t) * 30, 58 + sin(t) * 36, "tete")
    end
    for i = 1, 12 do Arete(anneau[i], anneau[i % 12 + 1]) end
    Arete(centre, anneau[7])
end

local E = {
    poison1 = { scene = "diag", court = "PALPATION", titre = "REMONTER LE POISON",
        hint = "Promenez la paume : le réseau s'éclaire. Remontez le poison là où il est le plus dense, cliquez la source." },
    poison2 = { scene = "soin", court = "PRÉLÈVEMENT", titre = "PRÉLEVER LE TOXIQUE",
        hint = "Clic maintenu sur la source, montez LENTEMENT et droit : la goutte de poison sort de la peau." },
    chakra1 = { scene = "diag", court = "PALPATION", titre = "CARTOGRAPHIER LES RUPTURES",
        hint = "Promenez la paume : le réseau s'éclaire. Cliquez chaque canal rompu (ils crépitent)." },
    chakra2 = { scene = "soin", court = "PONTAGE", titre = "PONTER LES RUPTURES",
        hint = "Clic maintenu sur une rupture : le flux monte. Relâchez dans la zone juste." },
}
local NUMS = { "1", "2" }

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

local function PX(G, x) return G.ox + x * G.s end
local function PY(G, y) return G.oy + y * G.s end

-- ── Init ────────────────────────────────────────────────────────────────────
local function Init(p, cfg)
    local X = ARK_MED_DIAG
    T = X and X.Tempo
    if not (T and D) then p.G = { erreur = true } return end
    local w, h = p:GetWide(), p:GetTall()
    local U = min(w / 1920, h / 1080)
    local poison = X.EstPoison(cfg)
    local zone = isstring(cfg.zone) and cfg.zone or ""
    if zone == "oeil_g" or zone == "oeil_d" then zone = "tete" end
    if not ZONES_NOM[zone] then zone = poison and "bras_d" or "thorax" end
    local G = {
        U = U, w = w, h = h, cx = w * 0.5, oy0 = (h - 1080 * U) * 0.5,
        txt = {}, temps = 0, trans = 0, clock = 0, parts = { i = 0 },
        poison = poison, zone = zone, nom = isstring(cfg.inj) and cfg.inj or "DIAGNOSTIC",
        etapes = poison and { E.poison1, E.poison2 } or { E.chakra1, E.chakra2 },
        lit = {}, c = {}, rompue = {}, ruptures = {}, trouves = 0, pontes = 0,
        vInst = 0, lastX = nil, lastY = nil, blip = 0,
    }
    p.G = G
    for k = 1, 80 do G.parts[k] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, taille = 1, genre = 1 } end
    local function X0(v) return G.cx + v * U end
    local function Y0(v) return G.oy0 + v * U end
    G.zoneR = { x = X0(-930), y = Y0(150), w = 760 * U, h = 720 * U }
    G.panneau = { x = X0(-150), y = Y0(150), w = 1040 * U, h = 720 * U }
    G.plateau = { x = X0(-930), y = Y0(892), w = 1820 * U, h = 58 * U }
    G.s = 0.86 * U
    G.ox, G.oy = G.zoneR.x + G.zoneR.w * 0.5, G.zoneR.y + 18 * U
    for i = 1, #NOEUDS do G.lit[i], G.c[i] = -99, 0 end

    -- ce que la blessure a fait au reseau, dans SA zone
    local dansZone = {}
    for i, n in ipairs(NOEUDS) do if n.zone == zone then dansZone[#dansZone + 1] = i end end
    if poison then
        local cand = {}
        for _, i in ipairs(dansZone) do if #VOISINS[i] >= 2 then cand[#cand + 1] = i end end
        if #cand == 0 then cand = dansZone end
        local src = cand[math.random(#cand)]
        G.source = src
        local R = math.random(4, 6)
        local dist, file = { [src] = 0 }, { src }
        local k = 1
        while file[k] do
            local i = file[k]
            k = k + 1
            for _, j in ipairs(VOISINS[i]) do
                if not dist[j] then dist[j] = dist[i] + 1 file[#file + 1] = j end
            end
        end
        for i = 1, #NOEUDS do
            local d = dist[i]
            if d and d <= R then G.c[i] = (1 - d / (R + 1)) * (d == 0 and 1 or math.Rand(0.82, 1)) end
        end
        G.temp = string.format("%.1f °C", math.Rand(38.6, 40.2))
        G.pouls = tostring(math.random(108, 132))
    else
        local cand = {}
        for e, A in ipairs(ARETES) do
            if NOEUDS[A.a].zone == zone and NOEUDS[A.b].zone == zone then
                table.insert(cand, math.random(#cand + 1), e)
            end
        end
        -- des ruptures qui ne se touchent pas ; au besoin, voisines (jamais
        -- moins que le minimum : le plancher du serveur le suppose)
        local n = math.random(T.ruptures_min, T.ruptures_max)
        local pris = {}
        for passe = 1, 2 do
            for _, e in ipairs(cand) do
                if #G.ruptures >= n then break end
                local A = ARETES[e]
                if not G.rompue[e] and (passe == 2 or (not pris[A.a] and not pris[A.b])) then
                    pris[A.a], pris[A.b] = true, true
                    G.rompue[e] = true
                    local a, b = NOEUDS[A.a], NOEUDS[A.b]
                    G.ruptures[#G.ruptures + 1] = { e = e, x = (a.x + b.x) * 0.5, y = (a.y + b.y) * 0.5,
                        trouve = false, ponte = false }
                end
            end
            if #G.ruptures >= T.ruptures_min then break end
        end
        G.dispersion = string.format("%d %%", math.random(28, 46))
    end
    Avancer(p, G, 1)
end

-- ── Reperes (lus aussi par le banc) ─────────────────────────────────────────
function PH.Noeud(G, i) return PX(G, NOEUDS[i].x), PY(G, NOEUDS[i].y) end
function PH.NbNoeuds() return #NOEUDS end
function PH.Rupture(G, k) local r = G.ruptures[k] return PX(G, r.x), PY(G, r.y) end
function PH.Zone(i) return NOEUDS[i].zone end
function PH.ZonesArete(e) local A = ARETES[e] return NOEUDS[A.a].zone, NOEUDS[A.b].zone end

local function NoeudPres(G, mx, my, r)
    local best, bi = r, nil
    for i, n in ipairs(NOEUDS) do
        local d = Dist(mx, my, PX(G, n.x), PY(G, n.y))
        if d <= best then best, bi = d, i end
    end
    return bi
end

-- ── Mise a jour, clics ──────────────────────────────────────────────────────
local function Update(p, dt)
    local G = p.G
    if not G or G.erreur then p:Fail("GESTE INDISPONIBLE") return end
    G.clock = p.Clock
    local mx, my = p:CursorPos()
    if input and input.IsMouseDown then
        if G.gauche and not input.IsMouseDown(MOUSE_LEFT) then ARK_MED_MG.Games.diagnostic_chakra.Release(p, MOUSE_LEFT) end
    end
    G.vInst = G.lastX and Dist(mx, my, G.lastX, G.lastY) / max(dt, 0.001) or 0
    G.lastX, G.lastY = mx, my
    -- la paume eclaire le reseau sous elle ; ce qu'on mesure dessous
    local r = T.paume * G.U
    local conc, crep = 0, 0
    for i, n in ipairs(NOEUDS) do
        if Dist(mx, my, PX(G, n.x), PY(G, n.y)) <= r then
            G.lit[i] = G.clock
            conc = max(conc, G.c[i])
        end
    end
    for _, ru in ipairs(G.ruptures) do
        if not ru.ponte and Dist(mx, my, PX(G, ru.x), PY(G, ru.y)) <= r then crep = crep + 1 end
    end
    G.conc, G.crep = conc, crep
    -- la resonance s'entend : plus c'est dense, plus le bip est rapide
    local sig = G.poison and conc or min(1, crep * 0.5)
    if sig > 0.05 and G.scene == "diag" then
        G.blip = G.blip + dt
        if G.blip >= 0.9 - sig * 0.7 then
            G.blip = 0
            Son("buttons/blip1.wav", 90 + floor(sig * 110), 0.15)
        end
    end
    if PH.DansZone(G, mx, my) and math.random() < dt * 14 then
        D.Emettre(G, mx + math.Rand(-30, 30) * G.U, my + math.Rand(-20, 20) * G.U, 0, -60 * G.U, 0.8, 3 * G.U, D.P_ETINC)
    end
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            q.vie = q.vie - dt
            q.x, q.y = q.x + q.vx * dt, q.y + q.vy * dt
            if q.genre == D.P_SANG then q.vy = q.vy + 700 * G.U * dt end
        end
    end
    if G.trans > 0 then G.trans = G.trans - dt return end

    if G.bilanT then
        if G.clock - G.bilanT >= T.bilan then p:Win(clamp(1 - 0.8 * p.Errors / max(1, p.MaxErr), 0.4, 1)) end
        return
    end
    if G.scene ~= "soin" then return end
    if G.poison and G.goutte then
        local gt = G.goutte
        gt.prog = clamp((gt.y0 - my) / (T.levee * G.U), 0, 1)
        if abs(mx - gt.x0) > T.levee_cote * G.U or G.vInst > T.levee_vmax * G.U then
            G.goutte = nil
            p:Warn("La goutte éclate : le poison retombe dans la plaie.", 0.5, 5)
            D.Gerbe(G, mx, my, 14, D.P_SANG, 260 * G.U, 4 * G.U)
        elseif gt.prog >= 1 then
            G.goutte = nil
            G.fiole = true
            G.bilanT = G.clock
            Son("ambient/water/drip2.wav", 120, 0.5)
            Info(p, G, "Toxique prélevé : la synthèse de l'antidote peut commencer.")
        end
    elseif G.flux then
        local F = G.flux
        if Dist(mx, my, PX(G, F.r.x), PY(G, F.r.y)) > 34 * G.U then
            G.flux = nil
            Info(p, G, "La paume a quitté la rupture.")
        else
            F.v = F.v + dt / T.flux
            if F.v >= 1 then
                G.flux = nil
                p:Warn("Surcharge : le chakra reflue dans le bras du soignant.", 0.5, 6)
                D.Gerbe(G, PX(G, F.r.x), PY(G, F.r.y), 16, D.P_ETINC, 300 * G.U, 4 * G.U)
            end
        end
    end
end

function PH.DansZone(G, x, y)
    local Z = G.zoneR
    return x >= Z.x and x <= Z.x + Z.w and y >= Z.y and y <= Z.y + Z.h
end

local function Click(p, mx, my, mc)
    local G = p.G
    if not G or G.erreur or mc ~= MOUSE_LEFT then return end
    G.gauche = true
    if G.trans > 0 or G.bilanT then return end
    if G.scene == "diag" then
        if G.poison then
            local i = NoeudPres(G, mx, my, 24 * G.U)
            if not i then return end
            if i == G.source then
                Son("buttons/button14.wav", 115, 0.4)
                Info(p, G, "Source du poison : " .. ZONES_COURT[NOEUDS[i].zone] .. ".")
                G.trouve = true
                Avancer(p, G, 2)
            elseif G.c[i] > 0 then
                p:Warn("Du poison ici, mais ce n'est pas la source : remontez vers le plus dense.", 0.5, 4)
            else
                p:Warn("Rien ici : ce canal est sain.", 0.5, 4)
            end
            return
        end
        for _, ru in ipairs(G.ruptures) do
            if not ru.trouve and Dist(mx, my, PX(G, ru.x), PY(G, ru.y)) <= 24 * G.U then
                ru.trouve = true
                G.trouves = G.trouves + 1
                Son("buttons/button14.wav", 115, 0.4)
                if G.trouves >= #G.ruptures then
                    Info(p, G, "Toutes les ruptures sont repérées.")
                    Avancer(p, G, 2)
                else
                    Info(p, G, "Rupture repérée.")
                end
                return
            end
        end
        if NoeudPres(G, mx, my, 24 * G.U) then p:Warn("Ce canal est intact.", 0.5, 4) end
        return
    end
    if G.poison then
        local x, y = PX(G, NOEUDS[G.source].x), PY(G, NOEUDS[G.source].y)
        if Dist(mx, my, x, y) <= 30 * G.U then
            G.goutte = { x0 = x, y0 = y, prog = 0 }
            Son("ambient/water/drip3.wav", 100, 0.3)
        end
        return
    end
    for _, ru in ipairs(G.ruptures) do
        if not ru.ponte and Dist(mx, my, PX(G, ru.x), PY(G, ru.y)) <= 26 * G.U then
            G.flux = { r = ru, v = 0 }
            return
        end
    end
end

local function Release(p, mc)
    local G = p.G
    if not G or G.erreur or mc ~= MOUSE_LEFT then return end
    G.gauche = false
    if G.goutte then
        G.goutte = nil
        Info(p, G, "La goutte retombe dans la peau.")
    end
    local F = G.flux
    if F then
        G.flux = nil
        local b = T.flux_juste
        if F.v < b[1] then
            Info(p, G, "Trop faible : le pont ne tient pas.")
        else
            F.r.ponte = true
            G.pontes = G.pontes + 1
            Son("ambient/energy/spark1.wav", 140, 0.3)
            if G.pontes >= #G.ruptures then
                G.bilanT = G.clock
                Info(p, G, "Le réseau est ponté : la perfusion pourra le nourrir.")
            else
                Info(p, G, "Le pont tient.")
            end
        end
    end
end

-- ============================================================================
--  LE RENDU
-- ============================================================================

local function Capsule(G, x1, y1, x2, y2, r1, r2, col, a)
    local X1, Y1, X2, Y2 = PX(G, x1), PY(G, y1), PX(G, x2), PY(G, y2)
    local dx, dy = X2 - X1, Y2 - Y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    local nx, ny = -dy / l, dx / l
    local R1, R2 = r1 * G.s, r2 * G.s
    Quad(X1 + nx * R1, Y1 + ny * R1, X2 + nx * R2, Y2 + ny * R2, X2 - nx * R2, Y2 - ny * R2,
        X1 - nx * R1, Y1 - ny * R1, CA(col, a))
    Rond(X1, Y1, R1, CA(col, a))
    Rond(X2, Y2, R2, CA(col, a))
end

local function Ovale(G, x, y, rx, ry, col, a)
    local X, Y = PX(G, x), PY(G, y)
    local r = min(rx, ry) * G.s
    Boite(X - rx * G.s, Y - ry * G.s, rx * 2 * G.s, ry * 2 * G.s, r, CA(col, a))
end

local function DessinerCorps(G, col, a, gros)
    Ovale(G, 0, 58, 44 + gros, 54 + gros, col, a)
    Capsule(G, 0, 104, 0, 130, 16 + gros, 18 + gros, col, a)
    Quad(PX(G, -78 - gros), PY(G, 140 - gros), PX(G, 78 + gros), PY(G, 140 - gros),
        PX(G, 58 + gros), PY(G, 425), PX(G, -58 - gros), PY(G, 425), CA(col, a))
    Quad(PX(G, -58 - gros), PY(G, 410), PX(G, 58 + gros), PY(G, 410),
        PX(G, 66 + gros), PY(G, 452 + gros), PX(G, -66 - gros), PY(G, 452 + gros), CA(col, a))
    for s = -1, 1, 2 do
        Rond(PX(G, s * 70), PY(G, 158), (24 + gros) * G.s, CA(col, a))
        Capsule(G, s * 72, 158, s * 97, 292, 20 + gros, 16 + gros, col, a)
        Capsule(G, s * 97, 292, s * 112, 412, 15 + gros, 12 + gros, col, a)
        Ovale(G, s * 116, 440, 13 + gros, 24 + gros, col, a)
        Capsule(G, s * 40, 440, s * 46, 592, 28 + gros, 20 + gros, col, a)
        Capsule(G, s * 46, 592, s * 48, 732, 19 + gros, 12 + gros, col, a)
        Ovale(G, s * 52, 754, 15 + gros, 12 + gros, col, a)
    end
end

local function Eclat(G, i)
    return clamp(1 - (G.clock - G.lit[i]) / T.trace, 0, 1)
end

local function DessinerReseau(G)
    local U, t = G.U, G.clock
    for e, A in ipairs(ARETES) do
        local a, b = NOEUDS[A.a], NOEUDS[A.b]
        local f = min(Eclat(G, A.a), Eclat(G, A.b))
        local c = (G.c[A.a] + G.c[A.b]) * 0.5
        local x1, y1, x2, y2 = PX(G, a.x), PY(G, a.y), PX(G, b.x), PY(G, b.y)
        local col = c > 0.02 and CM(C2.canal, C2.poison, min(1, c * 1.4), 255) or C2.canal
        local al = 14 + 200 * f
        if G.rompue[e] then
            local ru
            for _, r in ipairs(G.ruptures) do if r.e == e then ru = r break end end
            if ru and ru.ponte then
                Trait(x1, y1, x2, y2, max(1, 3 * U), CA(COL.blanc, 60 + 160 * f))
            else
                Trait(x1, y1, x1 + (x2 - x1) * 0.32, y1 + (y2 - y1) * 0.32, max(1, 2.4 * U), CA(col, al))
                Trait(x2, y2, x2 + (x1 - x2) * 0.32, y2 + (y1 - y2) * 0.32, max(1, 2.4 * U), CA(col, al))
                if f > 0.05 then
                    local mx, my = (x1 + x2) * 0.5, (y1 + y2) * 0.5
                    for k = 0, 3 do
                        local fl = 0.5 + 0.5 * sin(t * 17 + k * 2.1 + e)
                        Rond(mx + sin(t * 9 + k) * 6 * U, my + cos(t * 11 + k * 1.7) * 6 * U, (1.2 + 1.6 * fl) * U,
                            CA(C2.rupture, 255 * f * fl))
                    end
                    if ru and ru.trouve then Cercle(mx, my, 20 * U, max(1, 2 * U), CA(COL.ambre, 200 * f + 40)) end
                end
            end
        else
            local fl = 0.65 + 0.35 * sin(t * 4 - (a.y + b.y) * 0.02)
            Trait(x1, y1, x2, y2, max(1, (2.2 + c * 2.5) * U), CA(col, al * fl))
        end
    end
    for i, n in ipairs(NOEUDS) do
        local f = Eclat(G, i)
        local c = G.c[i]
        local x, y = PX(G, n.x), PY(G, n.y)
        if c > 0.02 then
            local pul = i == G.source and (0.75 + 0.25 * sin(t * 6)) or 1
            Rond(x, y, (3 + 6 * c * pul) * U, CA(C2.poison, (20 + 220 * f) * (0.4 + 0.6 * c)))
            if f > 0.2 and c > 0.5 then Tache(x, y, 16 * c * U, C2.poison, 60 * f) end
        else
            Rond(x, y, 2.6 * U, CA(C2.canal, 18 + 200 * f))
        end
    end
end

local function DessinerGoutte(G)
    local gt, U = G.goutte, G.U
    if not gt then return end
    local y = gt.y0 - gt.prog * T.levee * U
    local r = (10 + 12 * gt.prog) * U
    Trait(gt.x0, gt.y0, gt.x0, y + r * 0.6, max(1, (3 - 2 * gt.prog) * U), CA(C2.poison, 200))
    Rond(gt.x0, y, r * 1.35, CA(C2.eau, 90))
    Rond(gt.x0, y, r, CA(C2.poison, 230))
    Rond(gt.x0 - r * 0.35, y - r * 0.35, r * 0.3, CA(COL.blanc, 150))
    Cercle(gt.x0, gt.y0 - T.levee * U, 14 * U, max(1, 2 * U), CA(COL.vert, 160))
end

local function DessinerPanneau(p, G)
    local P, U = G.panneau, G.U
    Boite(P.x, P.y, P.w, P.h, 12 * U, CA(COL.panneau, 235))
    RNDX.DrawOutlined(12 * U, P.x, P.y, P.w, P.h, CA(COL.bord, 255), max(1, 1.5 * U))
    SimpleText("BLESSURE", F_SMALL, P.x + 20 * U, P.y + 14 * U, CA(COL.dim, 230))
    SimpleText(G.nom, F_SUB, P.x + 20 * U, P.y + 34 * U, CA(COL.texte, 255))
    SimpleText("ZONE ATTEINTE", F_SMALL, P.x + 20 * U, P.y + 80 * U, CA(COL.dim, 230))
    SimpleText(ZONES_NOM[G.zone], F_SUB, P.x + 20 * U, P.y + 100 * U, CA(COL.ambre, 240))
    local cx = P.x + 520 * U
    if G.poison then
        SimpleText("TEMPÉRATURE", F_SMALL, cx, P.y + 14 * U, CA(COL.dim, 230))
        SimpleText(G.temp, F_SUB, cx, P.y + 34 * U, CA(COL.rouge, 240))
        SimpleText("POULS", F_SMALL, cx + 220 * U, P.y + 14 * U, CA(COL.dim, 230))
        SimpleText(G.pouls, F_SUB, cx + 220 * U, P.y + 34 * U, CA(COL.ambre, 240))
    else
        SimpleText("CHAKRA DISPERSÉ", F_SMALL, cx, P.y + 14 * U, CA(COL.dim, 230))
        SimpleText(G.dispersion, F_SUB, cx, P.y + 34 * U, CA(COL.ambre, 240))
    end
    -- ce que la paume sent
    local by = P.y + 170 * U
    SimpleText(G.poison and "DENSITÉ DU TOXIQUE SOUS LA PAUME" or "CRÉPITEMENTS SOUS LA PAUME", F_SMALL,
        P.x + 20 * U, by, CA(COL.dim, 230))
    local v = G.poison and (G.conc or 0) or min(1, (G.crep or 0) * 0.5)
    Boite(P.x + 20 * U, by + 26 * U, P.w - 40 * U, 22 * U, 8 * U, CA(COL.noir, 170))
    Boite(P.x + 20 * U, by + 26 * U, (P.w - 40 * U) * v, 22 * U, 8 * U, CA(G.poison and C2.poison or C2.rupture, 230))
    if G.poison then
        local cy = P.y + 280 * U
        SimpleText("ÉCHANTILLON", F_SMALL, P.x + 20 * U, cy, CA(COL.dim, 230))
        local fx, fy = P.x + 60 * U, cy + 30 * U
        Boite(fx, fy, 60 * U, 150 * U, 20 * U, CA(C2.fiole, 60))
        RNDX.DrawOutlined(20 * U, fx, fy, 60 * U, 150 * U, CA(C2.fiole, 200), max(1, 2 * U))
        local niv = G.fiole and 1 or (G.goutte and G.goutte.prog * 0.3 or 0)
        if niv > 0 then Boite(fx + 6 * U, fy + 150 * U - 144 * U * niv * 0.7, 48 * U, 144 * U * niv * 0.7 - 6 * U, 14 * U, CA(C2.poison, 220)) end
        if G.goutte then
            SimpleText("LEVÉE", F_SMALL, P.x + 160 * U, cy + 40 * U, CA(COL.dim, 230))
            Boite(P.x + 160 * U, cy + 66 * U, 400 * U, 18 * U, 6 * U, CA(COL.noir, 170))
            Boite(P.x + 160 * U, cy + 66 * U, 400 * U * G.goutte.prog, 18 * U, 6 * U, CA(COL.vert, 220))
            local vv = clamp(G.vInst / (T.levee_vmax * U), 0, 1.3)
            SimpleText("VITESSE", F_SMALL, P.x + 160 * U, cy + 100 * U, CA(COL.dim, 230))
            Boite(P.x + 160 * U, cy + 126 * U, 400 * U, 14 * U, 6 * U, CA(COL.noir, 170))
            Boite(P.x + 160 * U, cy + 126 * U, 400 * U * min(1, vv), 14 * U, 6 * U, CA(vv > 0.8 and COL.rouge or COL.vert, 220))
        end
    else
        local cy = P.y + 280 * U
        SimpleText("RUPTURES", F_SMALL, P.x + 20 * U, cy, CA(COL.dim, 230))
        for k, ru in ipairs(G.ruptures) do
            local x = P.x + 40 * U + (k - 1) * 60 * U
            local col = ru.ponte and COL.vert or (ru.trouve and COL.ambre or COL.noir)
            Rond(x, cy + 44 * U, 18 * U, CA(col, ru.trouve and 220 or 150))
        end
        if G.flux then
            local b = T.flux_juste
            local fx, fy, fw = P.x + 20 * U, cy + 110 * U, P.w - 40 * U
            SimpleText("FLUX DE CHAKRA", F_SMALL, fx, fy - 26 * U, CA(COL.dim, 230))
            Boite(fx, fy, fw, 26 * U, 8 * U, CA(COL.noir, 180))
            Boite(fx + fw * b[1], fy, fw * (b[2] - b[1]), 26 * U, 6 * U, CA(COL.vert, 120))
            Boite(fx, fy + 4 * U, fw * min(1, G.flux.v), 18 * U, 6 * U, CA(G.flux.v > b[2] and COL.rouge or C2.canal, 230))
        end
    end
    if G.bilanT then
        local a = 255 * clamp((G.clock - G.bilanT) / 0.4, 0, 1)
        local y = P.y + P.h - 140 * U
        Boite(P.x + 20 * U, y, P.w - 40 * U, 110 * U, 10 * U, CA(COL.lampe, a * 0.95))
        SimpleText("BILAN", F_SMALL, P.x + 40 * U, y + 14 * U, CA(COL.fond, a))
        if G.poison then
            SimpleText("Toxique localisé et prélevé : antidote à synthétiser.", F_SUB, P.x + 40 * U, y + 44 * U, CA(COL.fond, a))
        else
            SimpleText(Txt(G, "bilan", #G.ruptures, "%d ruptures pontées : le réseau attend sa perfusion."), F_SUB,
                P.x + 40 * U, y + 44 * U, CA(COL.fond, a))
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
    local U, P = G.U, G.plateau
    local age = p.Clock - (G.transDebut or 0)
    local entree = OutCubic(age / 0.3)
    local a = 255 * min(entree, clamp((T.transition - age) / 0.25, 0, 1))
    local x, y = G.cx, G.zoneR.y + G.zoneR.h * 0.5
    Boite(P.x, y - 46 * U, P.w, 92 * U, 0, CA(COL.noir, 150 * a / 255))
    Trait(x - P.w * 0.5 * entree, y + 40 * U, x + P.w * 0.5 * entree, y + 40 * U, 2 * U, CA(COL.accent, a))
    SimpleText(Txt(G, "bandeau", G.temps, "TEMPS %d"), F_SMALL, x, y - 30 * U, CA(COL.accent, a), TA_C)
    SimpleText(G.etapes[G.temps].titre, F_TITRE, x + (1 - entree) * 60 * U, y + 4 * U, CA(COL.texte, a), TA_C, TA_M)
end

local function Paint(p, w, h, ox, oy)
    local G = p.G
    if not G or G.erreur then return end
    local mx, my = p:CursorPos()
    local U, Z = G.U, G.zoneR
    G.ox = Z.x + Z.w * 0.5 + ox
    G.oy = Z.y + 18 * U + oy

    RNDX.DrawShadows(18 * U, Z.x, Z.y, Z.w, Z.h, CA(COL.noir, 200), 26 * U, 40 * U)
    Boite(Z.x, Z.y, Z.w, Z.h, 18 * U, CA(C2.planche, 255))
    for k = 1, 9 do
        surface.SetDrawColor(CA(C2.bord, 12))
        surface.DrawRect(Z.x + k * Z.w / 10, Z.y, 1, Z.h)
    end
    DessinerCorps(G, C2.bord, 90, 2)
    DessinerCorps(G, C2.corps, 255, 0)
    DessinerReseau(G)
    -- la paume du soignant, chargee de chakra
    if PH.DansZone(G, mx, my) then
        local r = T.paume * U
        Lueur(mx, my, r * 1.3, CA(C2.paume, 60))
        Cercle(mx, my, r, max(1, 1.5 * U), CA(C2.paume, 90 + 40 * sin(G.clock * 5)))
        Rond(mx, my, 6 * U, CA(C2.paume, 230))
    end
    DessinerGoutte(G)
    if G.flux then
        local F = G.flux
        local x, y = PX(G, F.r.x), PY(G, F.r.y)
        Lueur(x, y, (60 + 80 * F.v) * U, CA(F.v > T.flux_juste[2] and COL.rouge or C2.canal, 120))
        Arc(x, y, 30 * U, 5 * U, -pi * 0.5, -pi * 0.5 + TAU * min(1, F.v), CA(F.v > T.flux_juste[2] and COL.rouge or COL.vert, 230))
    end
    for i = 1, #G.parts do
        local q = G.parts[i]
        if q.vie > 0 then
            local f = q.vie / q.duree
            Rond(q.x, q.y, q.taille * (0.4 + 0.6 * f), CA(q.genre == D.P_SANG and C2.poison or C2.paume, 220 * f))
        end
    end
    SimpleText(ZONES_NOM[G.zone], F_SMALL, Z.x + 16 * U, Z.y + 12 * U, CA(COL.dim, 200))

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
    if PH.DansZone(G, mx, my) then return end
    local U = G.U
    Rond(mx, my, 4 * U, CA(COL.accent, 255))
    Cercle(mx, my, 12 * U, 1.5 * U, CA(COL.blanc, 140))
end

Inscrire("diagnostic_chakra", {
    name = "DIAGNOSTIC AU CHAKRA",
    hint = "",
    limit = 120, maxErr = 3,
    Init = Init,
    Update = Update,
    Click = Click,
    Release = Release,
    Paint = Paint,
    Cursor = Curseur,
    PH = PH,
})

