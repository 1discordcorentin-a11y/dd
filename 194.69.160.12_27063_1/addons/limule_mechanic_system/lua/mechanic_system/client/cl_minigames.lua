-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/mechanic_system/client/cl_minigames.lua
-- LBDH : les 4 mini-jeux de réparation, réécrits pour LimuleLib v3 (kit des entraînements, ou repli).
-- Le serveur tire le mini-jeu et sa solution (lbdh_mecano.minijeu) ; ici on ne fait qu'afficher, envoyer chaque coup
-- (lbdh_mecano.coup) et montrer le verdict du serveur (lbdh_mecano.retour). Plus aucune réussite décidée ici.
-- Une seule fenêtre : en haut la consigne, le compteur, les erreurs et le temps (anneau) ; au centre le jeu ; en bas
-- l'aide (ou le dernier verdict) et « Abandonner ». Croix, Échap, Abandonner et la mort ferment et abandonnent.
-- Corrigé au passage (carte_soins_mecano.md 2.5) : saisie des boulons sur la zone de jeu et la touche E seulement
-- (plus « n'importe quel clic, croix comprise »), titre du diagnostic enfin dessiné dans un Paint, organes sans
-- doublon et vrai indice (symptôme), fils et écrous anticrénelés, géométrie de la roue recalculée à chaque image.
local M = LimuleMechanic
local UI = Limule.UI
local S = UI.S
local A = M.A
local JEU = M.JEU

local GENRE_NOM = { "lbdh_mecano.genre.vehicule", "lbdh_mecano.genre.roue", "lbdh_mecano.genre.char", "lbdh_mecano.genre.lvs" }
local HAUT, BAS = 86, 52   -- bandes du haut et du bas, px 1080p

local function T(cle, vars) return Limule.L(cle, vars) end

local function envoyer(J, a, b, t)
    A.Net.SendToServer("coup", { id = J.id, a = a, b = b or 0, t = t or 0 })
end

-- Verdict passager affiché dans la bande du bas (à la place de l'aide) et liseré de la zone de jeu.
local function signaler(J, ok, texte)
    local C = UI.Colors
    J.flashOk, J.flashT = ok, RealTime()
    if texte then J.msg, J.msgOk, J.msgT = texte, ok, RealTime() end
    if not ok then J.secousseT = RealTime() end
    M.SonOutil(ok)
    return C
end

local function survol(pnl, x, y, r)
    local mx, my = pnl:CursorPos()
    return (mx - x) ^ 2 + (my - y) ^ 2 <= r * r
end

local JEUX = {}

-- =============================================================================================================
-- 1. Serrage au couple : cadran de clé dynamométrique (arc de 240°), aiguille en aller-retour, zone dorée.
-- =============================================================================================================
local B = {}
JEUX[JEU.BOULONS] = B

function B.Init(J)
    J.t0 = RealTime()
end

function B.Compteur(J) return T("lbdh_mecano.jeu.boulons.etape", { n = math.min(J.etape, J.n), t = J.n }) end

local function fracDeV(v)   -- position 0..1 sur le cadran -> fraction d'anneau depuis le haut (sens horaire)
    return ((-120 + 240 * v) % 360) / 360
end

-- Segments d'anneau : liste { a, b, couleur } couvrant [0, 1], qu'on « repeint » par intervalles.
local function repeindre(liste, a, b, col)
    local out = {}
    for _, s in ipairs(liste) do
        if s[2] <= a or s[1] >= b then
            out[#out + 1] = s
        else
            if s[1] < a then out[#out + 1] = { s[1], a, s[3] } end
            out[#out + 1] = { math.max(s[1], a), math.min(s[2], b), col }
            if s[2] > b then out[#out + 1] = { b, s[2], s[3] } end
        end
    end
    return out
end

local anneau = {}
local function arc(cx, cy, r, ep, zoneA, zoneB, colZone, alpha)
    local C = UI.Colors
    local l = { { 0, 1 / 3, C.Surface3 }, { 1 / 3, 2 / 3, C.Surface1 }, { 2 / 3, 1, C.Surface3 } }
    local fa, fb = fracDeV(zoneA), fracDeV(zoneB)
    if fa <= fb then
        l = repeindre(l, fa, fb, colZone)
    else
        l = repeindre(repeindre(l, fa, 1, colZone), 0, fb, colZone)
    end
    for i = #anneau, 1, -1 do anneau[i] = nil end
    for i, s in ipairs(l) do anneau[i] = { s[3], s[2] - s[1] } end
    UI.Ring(cx, cy, r, ep, anneau, alpha)
end

function B.Position(J)
    if J.attente or J.fini then return J.posFige or 0 end
    return M.Aiguille(RealTime() - J.t0, M.VitesseBoulon(math.min(J.etape, J.n)))
end

function B.Paint(J, pnl, w, h, K, C)
    local cx, cy = w / 2, h * 0.6
    local r = math.min(w * 0.36, h * 0.52)
    local ep = S(20)
    local z = J.zones[math.min(J.etape, J.n)] or 0.5
    local pos = B.Position(J)
    local dedans = pos >= z and pos <= z + J.largeur
    local alpha = UI.PanelAlpha(pnl)
    arc(cx, cy, r, ep, z, z + J.largeur, dedans and C.AccentHover or C.Accent, alpha)
    -- graduations (tous les dixièmes), côté intérieur
    local rg = r - ep - S(12)
    for i = 0, 10 do
        local a = math.rad(-120 + 24 * i)
        UI.Dot(cx + math.sin(a) * rg, cy - math.cos(a) * rg, S(i % 5 == 0 and 6 or 4), C.Line2)
    end
    -- aiguille
    local col = C.Text
    local k = J.flashT and (1 - (RealTime() - J.flashT) / 0.45) or 0
    if k > 0 then col = UI.Mix(C.Text, J.flashOk and C.Ok or C.Bad, math.Clamp(k, 0, 1)) end
    M.Aiguille2D(cx, cy, -120 + 240 * pos, r - ep / 2, S(7), col)
    UI.Dot(cx, cy, S(30), C.Surface3)
    UI.Dot(cx, cy, S(14), col)
    K.TexteMid(T("lbdh_mecano.jeu.boulons.couple"), 15, 700, cx, cy + r * 0.45, C.Text3, TEXT_ALIGN_CENTER)
end

function B.Appui(J)
    if J.attente or J.fini then return end
    local t = RealTime() - J.t0
    J.posFige = M.Aiguille(t, M.VitesseBoulon(math.min(J.etape, J.n)))
    J.attente = true
    envoyer(J, J.etape, 0, t)
end

function B.Presse(J, pnl, code)
    if code == MOUSE_LEFT then B.Appui(J) end
end

function B.Verdict(J, d)
    J.attente = false
    signaler(J, d.ok, T(d.ok and "lbdh_mecano.jeu.boulons.serre" or "lbdh_mecano.jeu.boulons.rate"))
    J.t0 = RealTime()
end

-- =============================================================================================================
-- 2. Câblage : bornes à gauche, faisceau à droite ; glisser une borne sur un fil (ou cliquer l'un puis l'autre).
-- =============================================================================================================
local W = {}
JEUX[JEU.CABLAGE] = W

function W.Init(J)
    J.reliees, J.prises = {}, {}
end

function W.Compteur(J) return T("lbdh_mecano.jeu.cablage.etape", { n = J.etape - 1, t = J.n }) end

local function geoFils(J, w, h)
    local haut, bas = S(56), h - S(18)
    local pas = (bas - haut) / J.n
    return S(150), w - S(150), function(i) return haut + pas * (i - 0.5) end
end

local function noeudSous(J, pnl, w, h)
    local lx, rx, Y = geoFils(J, w, h)
    for i = 1, J.n do
        if not J.reliees[i] and survol(pnl, lx, Y(i), S(24)) then return "g", i end
        if not J.prises[i] and survol(pnl, rx, Y(i), S(24)) then return "d", i end
    end
end

function W.Paint(J, pnl, w, h, K, C)
    local lx, rx, Y = geoFils(J, w, h)
    local ep = S(8)
    K.TexteMid(T("lbdh_mecano.jeu.cablage.bornes"), 15, 700, lx, S(22), C.Text3, TEXT_ALIGN_CENTER)
    K.TexteMid(T("lbdh_mecano.jeu.cablage.fils"), 15, 700, rx, S(22), C.Text3, TEXT_ALIGN_CENTER)

    -- faisceau : chaque fil arrive du bord droit jusqu'à sa cosse
    for i = 1, J.n do
        local f = M.FILS[J.droite[i]]
        M.Trait(rx, Y(i), w - S(14), Y(i), ep, f.col)
        K.TexteMid(T("lbdh_mecano.couleur." .. f.cle), 15, 500, rx + S(30), Y(i) - S(17), C.Text3)
    end
    -- fils reliés, fil en attente du verdict, fil tiré à la souris
    for g, d in pairs(J.reliees) do M.Cable(lx, Y(g), rx, Y(d), ep, M.FILS[J.gauche[g]].col) end
    if J.attente then
        M.Cable(lx, Y(J.attente[1]), rx, Y(J.attente[2]), ep, UI.Mix(M.FILS[J.gauche[J.attente[1]]].col, C.Surface1, 0.45))
    end
    local tire = J.drag or J.sel
    if tire and not J.attente then
        local mx, my = pnl:CursorPos()
        local i = tire[2]
        if tire[1] == "g" then
            M.Cable(lx, Y(i), mx, my, ep, M.FILS[J.gauche[i]].col, S(10))
        else
            M.Cable(mx, my, rx, Y(i), ep, M.FILS[J.droite[i]].col, S(10))
        end
    end

    local fauxK = J.fauxT and (1 - (RealTime() - J.fauxT) / 0.6) or 0
    local cote, sous = noeudSous(J, pnl, w, h)
    for i = 1, J.n do
        local y = Y(i)
        -- borne (gauche)
        local fg = M.FILS[J.gauche[i]]
        UI.Dot(lx, y, S(36), C.Surface3)
        UI.Dot(lx, y, S(22), fg.col)
        if J.reliees[i] then UI.Dot(lx, y, S(8), C.Surface1) end
        K.TexteMid(T("lbdh_mecano.couleur." .. fg.cle), 15, 500, lx - S(30), y, C.Text2, TEXT_ALIGN_RIGHT)
        -- cosse (droite)
        local fd = M.FILS[J.droite[i]]
        UI.Dot(rx, y, S(32), fd.col)
        UI.Dot(rx, y, S(12), J.prises[i] and fd.col or C.Surface1)
        -- survol, sélection, faux contact
        local selG = tire and tire[1] == "g" and tire[2] == i
        local selD = tire and tire[1] == "d" and tire[2] == i
        if selG or (cote == "g" and sous == i) then K.Anneau(lx, y, S(22), S(3), 1, C.Accent) end
        if selD or (cote == "d" and sous == i) then K.Anneau(rx, y, S(20), S(3), 1, C.Accent) end
        if fauxK > 0 and J.faux then
            if J.faux[1] == i then K.Anneau(lx, y, S(22), S(3), 1, C.Bad, fauxK) end
            if J.faux[2] == i then K.Anneau(rx, y, S(20), S(3), 1, C.Bad, fauxK) end
        end
    end
end

local function tenter(J, g, d)
    if J.attente or J.fini then return end
    J.attente = { g, d }
    J.sel, J.drag = nil, nil
    envoyer(J, g, d, 0)
end

function W.Presse(J, pnl, code)
    if code ~= MOUSE_LEFT or J.attente or J.fini then return end
    local cote, i = noeudSous(J, pnl, pnl:GetWide(), pnl:GetTall())
    if not cote then J.sel = nil return end
    if J.sel and J.sel[1] ~= cote then
        if cote == "d" then tenter(J, J.sel[2], i) else tenter(J, i, J.sel[2]) end
        return
    end
    J.drag = { cote, i }
    pnl:MouseCapture(true)
    UI.Sound("click")
end

function W.Relache(J, pnl, code)
    if code ~= MOUSE_LEFT then return end
    pnl:MouseCapture(false)
    local drag = J.drag
    J.drag = nil
    if not drag or J.attente then return end
    local cote, i = noeudSous(J, pnl, pnl:GetWide(), pnl:GetTall())
    if cote and cote ~= drag[1] then
        if cote == "d" then tenter(J, drag[2], i) else tenter(J, i, drag[2]) end
    elseif cote == drag[1] and i == drag[2] then
        J.sel = drag   -- simple clic : la borne reste choisie, on clique ensuite le fil
    else
        J.sel = nil
    end
end

function W.Verdict(J, d)
    J.attente = nil
    if d.ok then
        J.reliees[d.a], J.prises[d.b] = d.b, true
        signaler(J, true)
    else
        J.faux, J.fauxT = { d.a, d.b }, RealTime()
        signaler(J, false, T("lbdh_mecano.jeu.cablage.faux"))
    end
end

-- =============================================================================================================
-- 3. Recherche de panne : un symptôme, quatre organes ; désigner celui en cause (3 pannes).
-- =============================================================================================================
local D = {}
JEUX[JEU.DIAG] = D

function D.Init(J)
    J.manche, J.essayes = 1, {}
end

function D.Compteur(J) return T("lbdh_mecano.jeu.diag.etape", { n = math.min(J.manche, J.n), t = J.n }) end

local function geoDiag(w, h)
    local hs, gap = S(108), S(12)
    local tw, th = (w - gap) / 2, (h - hs - S(14) - gap) / 2
    return hs, function(i)
        local c, l = (i - 1) % 2, math.floor((i - 1) / 2)
        return c * (tw + gap), hs + S(14) + l * (th + gap), tw, th
    end
end

local function tuileSous(pnl, w, h)
    local _, R = geoDiag(w, h)
    local mx, my = pnl:CursorPos()
    for i = 1, M.DIAG.choix do
        local x, y, tw, th = R(i)
        if mx >= x and mx <= x + tw and my >= y and my <= y + th then return i end
    end
end

function D.Paint(J, pnl, w, h, K, C)
    local m = J.manches[math.min(J.manche, #J.manches)]
    if not m then return end
    local hs, R = geoDiag(w, h)
    K.Cadre(0, 0, w, hs, S(10), C.Surface2, C.Line)
    K.Texte(T("lbdh_mecano.jeu.diag.symptome"), 15, 700, S(18), S(14), C.Text3)
    local sy = M.SYMPTOMES[m.symptome]
    K.Paragraphe(sy and T("lbdh_mecano.symptome." .. sy.cle) or "", 19, 500, S(18), S(40), w - S(36), C.Text)

    local essayes = J.essayes[J.manche] or {}
    local sous = (not J.attente and not J.trouve and not J.fini) and tuileSous(pnl, w, h) or nil
    for i = 1, #m.organes do
        local o = M.ORGANES[m.organes[i]]
        local x, y, tw, th = R(i)
        local fond, bord, txt, tag, tagCol, tagIc = C.Surface2, C.Line, C.Text, nil, nil, nil
        if J.trouve == i then
            fond, bord, tag, tagCol, tagIc = UI.Mix(C.Surface2, C.Ok, 0.12), C.Ok, T("lbdh_mecano.jeu.diag.trouve"), C.Ok, "check-circle"
        elseif essayes[i] then
            fond, txt, tag, tagCol, tagIc = C.Surface1, C.Text3, T("lbdh_mecano.jeu.diag.en_etat"), C.Ok, "check"
        elseif J.attente == i then
            bord, tag, tagCol = C.Accent, T("lbdh_mecano.commun.attente"), C.Text3
        elseif sous == i and not essayes[i] then
            fond, bord = UI.Mix(C.Surface2, C.Accent, 0.08), C.Accent
        end
        K.Cadre(x, y, tw, th, S(10), fond, bord)
        local cy = y + th / 2
        local ic = S(48)
        UI.RoundRect(x + S(16), cy - ic / 2, ic, ic, S(10), essayes[i] and C.Surface2 or C.Surface3)
        UI.DrawIcon(o.icone, x + S(16) + ic / 2, cy, 24, essayes[i] and C.Text3 or C.Accent)
        local nx = x + S(16) + ic + S(14)
        if tag then
            UI.DrawFit(pnl, T("lbdh_mecano.organe." .. o.cle), K.Font(19, 600), nx, cy - S(11), x + tw - nx - S(12), txt,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if tagIc then UI.DrawIcon(tagIc, nx + S(8), cy + S(15), 15, tagCol) end
            K.TexteMid(tag, 15, 600, nx + (tagIc and S(22) or 0), cy + S(15), tagCol)
        else
            UI.DrawFit(pnl, T("lbdh_mecano.organe." .. o.cle), K.Font(19, 600), nx, cy, x + tw - nx - S(12), txt,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end

function D.Presse(J, pnl, code)
    if code ~= MOUSE_LEFT or J.attente or J.trouve or J.fini then return end
    local i = tuileSous(pnl, pnl:GetWide(), pnl:GetTall())
    if not i or (J.essayes[J.manche] and J.essayes[J.manche][i]) then return end
    J.attente = i
    UI.Sound("click")
    envoyer(J, J.manche, i, 0)
end

function D.Verdict(J, d)
    J.attente = nil
    if d.ok then
        J.trouve, J.trouveT, J.mancheSuivante = d.b, RealTime(), d.etape
        signaler(J, true, T("lbdh_mecano.jeu.diag.trouve"))
    else
        J.essayes[J.manche] = J.essayes[J.manche] or {}
        J.essayes[J.manche][d.b] = true
        signaler(J, false)
    end
end

function D.Think(J)
    if J.trouve and not J.fini and RealTime() - J.trouveT > 0.8 then
        J.trouve = nil
        J.manche = J.mancheSuivante or (J.manche + 1)
    end
end

-- =============================================================================================================
-- 4. Serrage des écrous : roue de Jeep MB (Military Stuff 1), 5 écrous à maintenir une seconde, en étoile.
-- =============================================================================================================
local RO = {}
JEUX[JEU.ROUE] = RO

-- LBDH : roue de combat de Jeep MB (1942) livrée dans Military Stuff 1, ses écrous à 15,5 % de l'image ; l'ancienne
-- jante en repli tant que le pack n'est pas republié ; sinon une roue dessinée.
local MAT_JEEP = Material("lbdh/mecano/roue_jeep_mb.png", "smooth mips")
local MAT_ANCIEN = Material("limulemechanic/imagesminigame/imageroue.png", "smooth")

function RO.Init(J)
    J.serres = {}
    if not MAT_JEEP:IsError() then
        J.mat, J.rayon = MAT_JEEP, 0.155
    elseif not MAT_ANCIEN:IsError() then
        J.mat, J.rayon = MAT_ANCIEN, 80 / 350
    else
        J.mat, J.rayon = nil, 0.2
    end
end

function RO.Compteur(J) return T("lbdh_mecano.jeu.roue.etape", { n = J.etape - 1, t = J.n }) end

local function geoRoue(J, w, h)
    local taille = math.min(w, h) * 0.94
    local cx, cy = w / 2, h / 2
    local rr = taille * J.rayon
    local nr = math.max(S(14), taille * 0.045)
    return taille, cx, cy, function(i)
        local a = (i - 1) / J.n * math.pi * 2 - math.pi / 2
        return cx + math.cos(a) * rr, cy + math.sin(a) * rr
    end, nr
end

local function ecrouSous(J, pnl, w, h)
    local _, _, _, P, nr = geoRoue(J, w, h)
    for i = 1, J.n do
        local x, y = P(i)
        if survol(pnl, x, y, nr + S(4)) then return i end
    end
end

function RO.Paint(J, pnl, w, h, K, C)
    local taille, cx, cy, P, nr = geoRoue(J, w, h)
    if J.mat then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(J.mat)
        surface.DrawTexturedRect(cx - taille / 2, cy - taille / 2, taille, taille)
    else
        UI.Dot(cx, cy, taille * 0.98, UI.Mix(C.Bg, C.Surface3, 0.3))
        UI.Dot(cx, cy, taille * 0.66, C.Surface3)
        UI.Dot(cx, cy, taille * 0.58, C.Line2)
        UI.Dot(cx, cy, taille * 0.2, C.Surface2)
    end
    local sous = (not J.attente and not J.tient and not J.fini) and ecrouSous(J, pnl, w, h) or nil
    local fauxK = J.fauxT and (1 - (RealTime() - J.fauxT) / 0.6) or 0
    for i = 1, J.n do
        local x, y = P(i)
        local ep = S(4)
        if J.serres[i] then
            K.Anneau(x, y, nr, ep, 1, C.Ok)
        elseif J.tient == i then
            K.Anneau(x, y, nr, ep, (RealTime() - J.tientT) / J.maintien, C.Accent)
        elseif J.attente == i then
            K.Anneau(x, y, nr, ep, 1, C.Accent, 0.55 + 0.45 * math.abs(math.sin(RealTime() * 8)))
        elseif fauxK > 0 and J.faux == i then
            K.Anneau(x, y, nr, ep, 1, C.Bad, math.Clamp(fauxK, 0, 1))
        elseif sous == i then
            K.Anneau(x, y, nr, ep, 1, C.AccentHover)
        else
            K.Anneau(x, y, nr, S(3), 1, C.Text2)
        end
    end
end

function RO.Presse(J, pnl, code)
    if code ~= MOUSE_LEFT or J.attente or J.fini then return end
    local i = ecrouSous(J, pnl, pnl:GetWide(), pnl:GetTall())
    if not i or J.serres[i] then return end
    J.tient, J.tientT = i, RealTime()
    pnl:MouseCapture(true)
end

function RO.Relache(J, pnl)
    pnl:MouseCapture(false)
    J.tient = nil
end

function RO.Think(J, pnl)
    if not J.tient then return end
    local i = J.tient
    if not input.IsMouseDown(MOUSE_LEFT) or ecrouSous(J, pnl, pnl:GetWide(), pnl:GetTall()) ~= i then
        J.tient = nil
        pnl:MouseCapture(false)
        return
    end
    if RealTime() - J.tientT >= J.maintien then
        J.tient = nil
        J.attente = i
        pnl:MouseCapture(false)
        envoyer(J, i, 0, J.maintien)
    end
end

function RO.Verdict(J, d)
    J.attente = nil
    if d.ok then
        J.serres[d.a] = true
        signaler(J, true)
    elseif d.b ~= 1 then   -- b = 1 : écrou refusé sans faute (maintien jugé trop court), on le relâche
        J.faux, J.fauxT = d.a, RealTime()
        signaler(J, false, T("lbdh_mecano.jeu.roue.mauvais"))
    end
end

-- =============================================================================================================
-- Fenêtre
-- =============================================================================================================
-- LBDH : la bande du bas ne redit pas la consigne du haut : elle donne les commandes (câblage) ou une règle que la
-- consigne ne dit pas (boulons de plus en plus rapides, organe sain = erreur, premier écrou libre).
local AIDE = {
    [JEU.BOULONS] = { "info", "lbdh_mecano.jeu.boulons.aide" },
    [JEU.CABLAGE] = { "hand-grabbing", "lbdh_mecano.jeu.cablage.aide" },
    [JEU.DIAG] = { "info", "lbdh_mecano.jeu.diag.aide" },
    [JEU.ROUE] = { "info", "lbdh_mecano.jeu.roue.aide" },
}

local function peindreHaut(J, w, K, C)
    local h = S(HAUT)
    local reste = J.fini and (J.resteFige or 0) or math.max(0, J.limite - (RealTime() - J.debut))
    J.reste = reste
    -- temps (anneau) à droite
    local rcx, rcy, rr = w - S(28), h / 2 - S(4), S(26)
    K.Anneau(rcx, rcy, rr, S(5), J.limite > 0 and reste / J.limite or 0)
    K.TexteMid(tostring(math.ceil(reste)), 15, 700, rcx, rcy, reste / math.max(J.limite, 1) > 0.25 and C.Text or C.Bad,
        TEXT_ALIGN_CENTER)
    -- compteur et erreurs
    local jx = rcx - rr - S(16)
    K.TexteMid(JEUX[J.jeu].Compteur(J), 19, 700, jx, rcy - S(11), C.Text, TEXT_ALIGN_RIGHT)
    local colF = (J.fautes == 0 and C.Text3) or (J.fautes >= J.fautesMax - 1 and C.Bad) or C.Warn
    K.TexteMid(T("lbdh_mecano.commun.erreurs", { n = J.fautes, t = J.fautesMax }), 15, 600, jx, rcy + S(13), colF, TEXT_ALIGN_RIGHT)
    -- consigne à gauche (trois lignes au plus)
    local maxW = jx - S(140)
    K.Paragraphe(T("lbdh_mecano.jeu." .. M.JEU_CLE[J.jeu] .. ".consigne"), 19, 500, 0, 0, math.max(maxW, S(200)), C.Text2)
end

local function peindreBas(J, w, h, K, C)
    local cy = h - S(BAS) / 2 + S(4)
    local msgK = J.msgT and (1 - math.max(0, RealTime() - J.msgT - 1.0) / 0.3) or 0
    if J.msg and msgK > 0 then
        local col = J.msgOk and C.Ok or C.Bad
        UI.DrawIcon(J.msgOk and "check-circle" or "x-circle", S(10), cy, 18, UI.Alpha(col, 255 * msgK))
        K.TexteMid(J.msg, 19, 600, S(30), cy, UI.Alpha(col, 255 * msgK))
    else
        local a = AIDE[J.jeu]
        UI.DrawIcon(a[1], S(10), cy, 18, C.Text3)
        K.TexteMid(T(a[2]), 15, 500, S(30), cy, C.Text3)
    end
end

-- Voile de fin sur la zone de jeu (réussi : la réparation reprend ; raté : raison).
local function peindreFin(J, pnl, w, h, K, C)
    local t = math.Clamp((RealTime() - J.finT) / 0.25, 0, 1)
    UI.RoundRect(0, 0, w, h, S(10), UI.Alpha(C.Surface1, 235 * t))
    local col = J.reussi and C.Ok or C.Bad
    local cy = h / 2 - S(18)
    UI.DrawIcon(J.reussi and "check-circle" or "x-circle", w / 2, cy, 56, UI.Alpha(col, 255 * t), "fill")
    K.TexteMid(T(J.reussi and "lbdh_mecano.commun.reussi" or "lbdh_mecano.commun.rate"), 25, 700, w / 2, cy + S(54),
        UI.Alpha(C.Text, 255 * t), TEXT_ALIGN_CENTER)
    if not J.reussi and J.raison and M.RAISON[J.raison] then
        K.TexteMid(T("lbdh_mecano.raison." .. M.RAISON[J.raison]), 19, 500, w / 2, cy + S(84), UI.Alpha(C.Text2, 255 * t),
            TEXT_ALIGN_CENTER)
    end
end

local function ouvrir(J)
    local K = M.K()
    local jeu = JEUX[J.jeu]
    local f = K.Fenetre({
        titre = T("lbdh_mecano.jeu." .. M.JEU_CLE[J.jeu] .. ".nom"),
        sousTitre = T("lbdh_mecano.commun.titre") .. " · " .. T(GENRE_NOM[J.genre] or GENRE_NOM[1]),
        icone = M.JEU_ICONE[J.jeu],
        largeur = 720, hauteur = 630,
        onClose = function()
            if M.Jeu == J then
                local lp = LocalPlayer()
                if not J.fini and IsValid(lp) and lp:Alive() then A.Net.SendToServer("annuler", { id = J.id }) end
                M.Jeu = nil
            end
        end,
    })
    J.fen = f

    local p = vgui.Create("EditablePanel", f:Corps())
    p:Dock(FILL)
    local zone = vgui.Create("EditablePanel", p)
    local quitter = K.Bouton(p, T("lbdh_mecano.commun.abandonner"), function() f:Fermer() end,
        { variant = "ghost", petit = true, icone = "x" })

    p.PerformLayout = function(_, w, h)
        local pad = S(16)
        zone.bx, zone.by = pad, S(HAUT) + pad
        zone:SetPos(zone.bx, zone.by)
        zone:SetSize(w - pad * 2, h - S(HAUT) - S(BAS) - pad * 2)
        quitter:SetPos(w - quitter:GetWide(), h - S(BAS) / 2 + S(4) - quitter:GetTall() / 2)
    end
    p.Paint = function(_, w, h)
        local C = UI.Colors
        peindreHaut(J, w, M.K(), C)
        -- carte de la zone de jeu, liseré teinté par le dernier verdict
        local k = J.flashT and math.Clamp(1 - (RealTime() - J.flashT) / 0.45, 0, 1) or 0
        local bord = k > 0 and UI.Mix(C.Line, J.flashOk and C.Ok or C.Bad, k) or C.Line
        local zx, zy = S(HAUT), h - S(HAUT) - S(BAS)
        M.K().Carte(0, zx, w, zy, C.Surface1, bord)
        peindreBas(J, w, h, M.K(), C)
    end
    p.Think = function()
        if jeu.Think then jeu.Think(J, zone) end
        -- secousse d'un raté : la zone de jeu tremble 0,3 s
        if zone.bx then
            local dx = 0
            local e = J.secousseT and RealTime() - J.secousseT
            if e and e < 0.3 then dx = math.Round(math.sin(e * 60) * S(5) * (1 - e / 0.3)) end
            if dx ~= zone.dx then
                zone.dx = dx
                zone:SetPos(zone.bx + dx, zone.by)
            end
        end
        if J.fini and not f.closing and RealTime() - J.finT > 1.6 then f:Fermer() end
    end

    zone:SetMouseInputEnabled(true)
    zone.Paint = function(s, w, h)
        local C = UI.Colors
        jeu.Paint(J, s, w, h, M.K(), C)
        if J.fini then peindreFin(J, s, w, h, M.K(), C) end
    end
    zone.OnMousePressed = function(s, code) if not J.fini and jeu.Presse then jeu.Presse(J, s, code) end end
    zone.OnMouseReleased = function(s, code) if jeu.Relache then jeu.Relache(J, s, code) end end

    -- Touche E / Espace : serrage au couple ; le reste (Échap) va à la fenêtre.
    local base = f.OnKeyCodePressed
    f.OnKeyCodePressed = function(s, code)
        if (code == KEY_E or code == KEY_SPACE) and J.jeu == JEU.BOULONS then return B.Appui(J) end
        return base(s, code)
    end
    zone.OnKeyCodePressed = function(_, code) return f:OnKeyCodePressed(code) end
    p.OnKeyCodePressed = zone.OnKeyCodePressed
    return f
end

-- === Réseau ======================================================================================================

A.Net.Receive("minijeu", function(d)
    if not JEUX[d.jeu] then return end
    if M.Jeu and IsValid(M.Jeu.fen) then
        M.Jeu.fini = true   -- pas d'« annuler » pour l'ancien
        M.Jeu.fen:Fermer(true)
    end
    local J = {
        id = d.id, jeu = d.jeu, genre = d.genre, limite = d.limite, fautesMax = d.fautesMax, n = d.n,
        zones = d.zones, largeur = d.largeur, gauche = d.gauche, droite = d.droite, manches = d.manches,
        maintien = d.maintien, etape = 1, fautes = 0, debut = RealTime(),
    }
    JEUX[d.jeu].Init(J)
    M.Jeu = J
    ouvrir(J)
end)

A.Net.Receive("retour", function(d)
    local J = M.Jeu
    if not J or J.id ~= d.id or J.fini then return end
    J.etape, J.fautes = d.etape, d.fautes
    if d.a > 0 then JEUX[J.jeu].Verdict(J, d) end
    if d.fini then
        J.fini, J.reussi, J.raison, J.finT = true, d.reussi, d.raison, RealTime()
        J.resteFige = J.reste
        M.K().Son(d.reussi and "succes" or "echec")
    end
end)

