-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_intro.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- L'INTRODUCTION : quatre pages montrées, pas expliquées. Le score, le niveau et les cartes y sont les vrais
-- éléments de l'écran, dessinés par les mêmes fonctions. → page suivante, ← page précédente, Entrée ferme à la
-- dernière (18/12/2026, Slayn : « Fais en sorte qu'on doit faire la flèche de droite pour pouvoir… sinon tu utilises
-- déjà les binds qu'il y a déjà »). Aucune touche déjà prise par le serveur : les flèches sont lues par cl_offre.lua,
-- leurs binds du jeu retenus le temps de l'introduction. Déjà vue : un rappel de six secondes, Entrée le ferme.

if not CLIENT then return end

local BN = ARK_BATTLE
local C, COL, ACT, PH = BN.C, BN.COULEUR, BN.ACT, BN.PHASE
local function S(v) return ARK_UI.S(v) end

local VUE = "ark_battle_intro"
local ETAPES = {
    { titre = "Deux villages, un score à atteindre.", img = "intro1", pied = "Au pays neutre, sans guerre ni mort." },
    { titre = "Chaque coup gagnant te fait monter.", img = "intro2" },
    { titre = "Un niveau gagné, une carte à choisir.", essai = { "pas_leger", "disparition", "verre" }, pied = "En jeu : flèches, puis Entrée." },
    { titre = "Tu tombes ? Tu reviens aussitôt.", img = "intro3", pied = "Rien ne change pour ton personnage." },
    -- Slayn, 18/12 : « ça doit juste expliquer […] les flèches et appuyer sur entrée pour choisir une carte, et aussi le
    -- clic molette pour une carte active, et aussi qu'ils doivent utiliser leur tab menu »
    { titre = "Les touches, d'un coup d'œil.", touches = true, pied = "Revoir ce tutoriel : /escarmouche_aide" },
}
local COURT = 6          -- le rappel, quand l'introduction est déjà vue
-- Slayn (21:4x) : au lancement, 15 s pour lire. Les touches d'abord, puis le reste (→).
local ORDRE = { 5, 1, 2, 3, 4 }
local I                  -- l'introduction ouverte

local function Taille(police, texte) surface.SetFont(police) return surface.GetTextSize(texte) end

-- les nombres qui défilent : chaque texte n'est créé et mesuré qu'une fois
local nombres = {}
local function Nombre(police, n)
    local cle = police .. n
    local e = nombres[cle]
    if not e then
        e = { tostring(n) }
        e[2], e[3] = Taille(police, e[1])
        nombres[cle] = e
    end
    return e
end

--- Le panneau et tout ce qui s'y pose : calculés à l'ouverture et à chaque changement d'écran.
local function Preparer()
    local w, vh, marge = S(760), S(332), S(30)
    local h = S(26) + S(18) + S(44) + S(16) + vh + S(20) + S(36) + S(20)
    I.x, I.y, I.w, I.h, I.vh, I.marge = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() / 2 - h / 2), w, h, vh, marge
    I.iw = w - marge * 2
    I.vx, I.vy = I.x + marge, I.y + S(24) + S(18) + S(62)
    I.fTitre, I.fPied = BN.Police("g", 28), BN.Police("t", 14)
    I.entete = BN.Espace(BN.Majuscules(BN.NOM), BN.Police("g", 12), S(2))
    -- le rappel des touches, d'un seul trait : Chakra Petch porte les flèches, Poppins non
    I.aide = BN.Espace("← → · Entrée", BN.Police("n", 15), 0)
    -- étape 1 : les plaques du score, comme en haut de l'écran
    local P = { y = I.vy + vh - S(118), h = S(46), chrono = S(86), cx = math.floor(I.vx + I.iw / 2),
        fScore = BN.Police("n", 32, true), fTemps = BN.Police("n", 20, true), temps = "24:00" }
    P.hS = select(2, Taille(P.fScore, "8"))
    P.hT = select(2, Taille(P.fTemps, "8"))
    P.wTemps = Taille(P.fTemps, P.temps)
    local wMax = Taille(P.fScore, "888")
    for i = 1, 2 do
        P[i] = { lab = BN.Espace(BN.Majuscules(BN.VILLAGES[i]), BN.Police("g", 14, true), 0), mien = i == 1 }
        P[i].w = S(22) * 2 + P[i].lab.w + S(12) + wMax
    end
    P[1].x, P[2].x = P.cx - P.chrono / 2 - S(4) - P[1].w, P.cx + P.chrono / 2 + S(4)
    I.P = P
    -- étape 2 : mon niveau
    local X = { fNiv = BN.Police("n", 28, true), fXp = BN.Police("n", 13, true), lab = BN.Espace("NIVEAU", BN.Police("g", 13, true), 0) }
    X.hNiv = select(2, Taille(X.fNiv, "8"))
    X.hXp = select(2, Taille(X.fXp, "8"))
    I.X = X
    I.gain = BN.PreparerGain and BN.PreparerGain("+100", "Élimination · Kaito HOZUKI")
    -- étape 3 : trois vraies cartes, le cadre doré sur celle du milieu (un changement d'écran garde où elles en sont)
    local l = {}
    for i, id in ipairs(ETAPES[3].essai) do l[i] = { BN.Carte[id] } end
    local avant = I.o
    local o = { cartes = {}, sel = avant and avant.sel or 2, t = avant and avant.t or RealTime(),
        choix = avant and avant.choix, tChoix = avant and avant.tChoix }
    for i, e in ipairs(l) do o.cartes[i] = e[1] end
    o.pl = BN.Planche("intro", l, S(190))
    I.o = o
    -- étape 4 : la ligne du retour
    I.fRetour = BN.Police("n", 30, true)
    -- étape 5 : les touches, lues dans les vrais réglages (Chakra Petch pour les touches : Poppins n'a pas les flèches)
    local tab = input.LookupBinding and input.LookupBinding("+showscores")
    local fl, en = "← →", "ENTRÉE"
    if BN.AideFleches then fl, en = BN.AideFleches(true) en = string.upper(en) end
    local T = { fCle = BN.Police("n", 17, true), fTxt = BN.Police("t", 16), l = {
        { fl, "Choisir une carte, à chaque niveau" },
        { en, "Prendre la carte choisie" },
        { "↓", "Changer les trois (carte Relance)" },
        { BN.ToucheAction and BN.ToucheAction() or "CLIC MOLETTE", "Utiliser ta carte active : une seule, elle se recharge" },
        { tab and string.upper(tab) or "TAB", "Score, tes cartes, tes stats : survole une carte" },
        { math.floor(BN.R("battle_hors_zone")) .. " S", "Hors du pays neutre plus longtemps : tu quittes la partie" },
        { "XP", "Tuer plus fort que toi rapporte plus d'XP" },
    } }
    T.wCle = 0
    for _, r in ipairs(T.l) do T.wCle = math.max(T.wCle, (Taille(T.fCle, r[1]))) end
    T.hCle = select(2, Taille(T.fCle, "8"))
    T.hTxt = select(2, Taille(T.fTxt, "8"))
    I.T = T
end

function BN.IntroRepeindre() if I then Preparer() end end
hook.Add("OnScreenSizeChanged", "ARK_Battle_Intro", function() BN.IntroRepeindre() end)

--- 18/12/2026, Slayn (21:3x) : « le tutoriel doit s'activer à chaque fois qu'on lance un escarmouche ». Une fois par
--- partie (C.partie, la clé envoyée par le serveur), jamais deux dans la même : ni au retour dans le pays, ni après une
--- mort ou une reconnexion. `/escarmouche_aide` (ou la commande `escarmouche_aide`) le rouvre. `force` : à la demande.
function BN.OuvrirIntro(force)
    if not force and (C.partie or 0) > 0 and cookie.GetString(VUE, "") == tostring(C.partie) then
        if C.prepa > 0 then BN.Envoyer(ACT.PRET) end      -- déjà vue : le combat ne l'attend pas
        return
    end
    local court = false
    -- `phase` : ouverte pendant l'attente, elle s'efface quand le combat part
    I = { pos = 1, etape = court and 3 or ORDRE[1], t = RealTime(), court = court, phase = C.phase }
    -- vu dès qu'il s'ouvre : fermé par le départ du combat, il ne revient pas dans la même partie
    if not force and (C.partie or 0) > 0 then cookie.Set(VUE, tostring(C.partie)) end
    Preparer()
    I.o.t, I.cycle = I.t + 0.1, I.t + 0.1
    BN.Son("ouverture")
    if BN.BrancherFleches then BN.BrancherFleches() end
end

local function Finir()
    if not I then return end
    I = nil
    if (C.partie or 0) > 0 then cookie.Set(VUE, tostring(C.partie)) end
    if C.prepa > 0 then BN.Envoyer(ACT.PRET) end        -- entré en cours de partie : le combat m'attend
end
function BN.FermerIntro() I = nil end
function BN.PasserIntro() if not I then return false end Finir() return true end
function BN.IntroOuverte() return I ~= nil end

concommand.Add("escarmouche_aide", function() BN.OuvrirIntro(true) end)
hook.Add("OnPlayerChat", "ARK_Battle_Aide", function(qui, texte)
    if qui ~= LocalPlayer() then return end
    local t = string.lower(string.Trim(texte or ""))
    if t == "/escarmouche_aide" or t == "!escarmouche_aide" then BN.OuvrirIntro(true) return true end
end)

--- Prendre une carte de l'étape 3 (les outils de rendu s'en servent ; en jeu, la démonstration choisit seule).
function BN.AppuiIntro(i)
    if not I or I.etape ~= 3 or I.o.choix then return false end
    I.o.choix, I.o.tChoix, I.o.sel = i, RealTime(), i
    return true
end

local function Aller(n)
    I.pos, I.etape, I.t, I.part, I.tNiv = n, ORDRE[n], RealTime(), nil, nil
    I.o.choix, I.o.t, I.o.sel, I.cycle = nil, I.t + 0.1, 2, I.t + 0.1
    BN.Son("page")
end

--- → page suivante, ← page précédente, Entrée ferme à la dernière (touches lues par cl_offre.lua).
function BN.FlecheIntro(k)
    if not I then return end
    local derniere = I.court or I.pos >= #ORDRE
    if k == KEY_RIGHT then
        if not derniere then Aller(I.pos + 1) end
    elseif k == KEY_LEFT then
        if not I.court and I.pos > 1 then Aller(I.pos - 1) end
    elseif (k == KEY_ENTER or k == KEY_PAD_ENTER) and derniere then
        Finir()
    end
end

-- ── Les étapes ──────────────────────────────────────────────────────────────

local DESSIN = {}

-- le score, tel qu'il sera en haut de l'écran : il monte, les barres du bas se remplissent
DESSIN[1] = function(t)
    local k = ARK_UI.EaseOut(math.Clamp((t - 0.6) / 5, 0, 1))
    local P = I.P
    local a, b = Nombre(P.fScore, math.floor(300 * k)), Nombre(P.fScore, math.floor(264 * k))
    P[1].score, P[1].ws, P[2].score, P[2].ws = a[1], a[2], b[1], b[2]
    BN.DessinerPlaques(P, P.temps, P.wTemps, k, k * 0.88)
end

-- l'XP qui monte à chaque élimination, puis le niveau
local XPS = { "0 / 300", "100 / 300", "200 / 300", "300 / 300", "12 / 400" }
DESSIN[2] = function(t)
    local coups = math.Clamp(math.floor((t - 0.8) / 1.5) + 1, 0, 4)
    local part = coups >= 4 and 0.12 or coups / 3
    I.part = I.part and (part < I.part and part or I.part + (part - I.part) * math.min(1, RealFrameTime() * 7)) or 0
    local X = I.X
    local niv, xp = Nombre(X.fNiv, coups >= 4 and 2 or 1), Nombre(X.fXp, XPS[coups + 1])
    X.niv, X.wNiv, X.xp, X.wXp = niv[1], niv[2], xp[1], xp[2]
    if coups >= 4 and not I.tNiv then I.tNiv = RealTime() end
    local lw = S(420)
    BN.DessinerXP(X, math.floor(I.vx + I.iw / 2 - lw / 2), I.vy + I.vh - S(44), lw, I.part, I.tNiv and RealTime() - I.tNiv)
    local depuis = (t - 0.8) % 1.5
    if coups >= 1 and coups <= 3 and I.gain then BN.DessinerGain(I.gain, I.vx + I.iw / 2, I.vy + S(110), depuis, 1.3) end
end

-- trois vraies cartes : elles jaillissent du bas, le cadre doré passe à droite, la carte est prise ; puis on recommence
DESSIN[3] = function()
    local o, rt = I.o, RealTime()
    local u = rt - I.cycle
    if u > 5 then I.cycle, o.t, o.choix, o.sel, u = rt, rt, nil, 2, 0 end
    if not o.choix then
        if u > 2.6 then o.choix, o.tChoix, o.sel = 3, rt, 3
        elseif u > 1.6 then o.sel = 3 end
    end
    local w, ecart = o.pl.w, S(20)
    local total = w * 3 + ecart * 2
    BN.DessinerMain(o, math.floor(I.vx + I.iw / 2 - total / 2), I.vy + S(36), w, o.pl.h, ecart, rt)
end

-- à terre, puis debout : le temps réel du retour
DESSIN[4] = function(t)
    local u = t % 4
    local texte = u < 1.4 and "À terre" or u < 2 and "0,6 s" or "De retour, en pleine forme"
    local l = Nombre(I.fRetour, texte)
    local w, ph = l[2] + S(44), l[3] + S(16)
    local x, y = I.vx + I.iw / 2 - w / 2, I.vy + I.vh - S(84)
    BN.Trapeze(x, y, w, ph, S(14), 0, 0, S(14), COL.plaqueFort)
    BN.Texte(texte, I.fRetour, x + S(22), y + S(8), u < 1.4 and COL.alerte or COL.texte)
end

-- les touches : une ligne chacune, la touche en or dans sa plaque, ce qu'elle fait à côté
DESSIN[5] = function()
    local T = I.T
    local pas = math.floor(I.vh / #T.l)
    local kx, kw = I.vx + S(10), T.wCle + S(24)
    for i, r in ipairs(T.l) do
        local y = I.vy + (i - 1) * pas
        local cy = y + math.floor(pas / 2)
        BN.Trapeze(kx, cy - T.hCle / 2 - S(5), kw, T.hCle + S(10), S(8), 0, 0, S(8), COL.plaqueFort)
        BN.Texte(r[1], T.fCle, kx + S(12), cy - T.hCle / 2, COL.or_)
        BN.Texte(r[2], T.fTxt, kx + kw + S(18), cy - T.hTxt / 2, COL.texte)
    end
end

-- ── Le panneau ──────────────────────────────────────────────────────────────

local FOND, PISTE = Color(9, 12, 18, 218), Color(232, 238, 246, 40)

function BN.DessinerIntro(now, rt)
    if not I then return end
    -- ouverte pendant l'attente, le combat part : elle s'efface, et reviendra entière la prochaine fois
    if C.phase == PH.COMBAT and I.phase ~= PH.COMBAT then I = nil return end
    local e = ETAPES[I.etape]
    local t = rt - I.t
    if I.court and t > COURT then Finir() return end

    local x, y, w, h, coin = I.x, I.y, I.w, I.h, S(24)
    ARK_UI.Blur(x, y, w, h, nil, 0, coin * 2, coin * 2, 0)
    surface.SetDrawColor(FOND.r, FOND.g, FOND.b, FOND.a)
    BN.Pans(x, y, w, h, coin)
    BN.Rect(x, y, w - coin, S(2), COL.or_)
    BN.Ecrire(I.entete, x + I.marge, y + S(24), COL.or_)
    BN.Texte(e.titre, I.fTitre, x + I.marge, y + S(42), COL.texte)
    -- l'image de l'étape, coins coupés comme les cartes
    local img = e.img and BN.Image(e.img)
    if img then
        surface.SetDrawColor(255, 255, 255, 255)
        BN.Pans(I.vx, I.vy, I.iw, I.vh, S(16), img, 0, 0, 1, 1)
    end
    DESSIN[I.etape](t)
    -- le pied : où l'on en est, ce qu'il faut savoir, les touches
    local yy, xx = I.vy + I.vh + S(20), x + I.marge
    if not I.court then
        for i = 1, #ORDRE do
            BN.Rect(xx, yy + S(16), S(54), S(4), i <= I.pos and COL.or_ or PISTE)
            xx = xx + S(61)
        end
        xx = xx + S(8)
    end
    if e.pied then BN.Texte(e.pied, I.fPied, xx, yy + S(8), COL.doux) end
    BN.Ecrire(I.aide, x + w - I.marge - I.aide.w, yy + S(18) - I.aide.h / 2, COL.or_)
end

