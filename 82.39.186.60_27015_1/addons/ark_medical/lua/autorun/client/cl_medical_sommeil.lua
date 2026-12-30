-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_sommeil.lua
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
--  ARK_MEDICAL — LE SOMMEIL D'UNE ANESTHÉSIE (client)
--
--  Trois moments, tirés de deux NWFloat posées par le serveur
--  (sv_medical_anesthesie.lua) : l'heure de l'injection et celle du réveil.
--
--    1. ENDORMISSEMENT — la vue se trouble, les paupières tombent.
--    2. SOMMEIL        — l'écran devient un rêve, avec trois petits jeux :
--                        compter les moutons qui sautent la barrière, attraper
--                        les étoiles filantes, recueillir des lucioles. Rien de
--                        ce qu'on y fait ne touche le monde ; un record se garde.
--    3. RÉVEIL         — la vue revient lentement.
--
--  Les autres joueurs voient des « Z » monter au-dessus du lit.
--
--  Recette « UI poussée » : l'état est relu à 5 Hz (jamais par image), les
--  réserves (moutons, étoiles, lucioles, étoiles du fond) sont allouées à
--  l'ouverture du rêve, les textes sont préparés hors du dessin, les couleurs
--  passent par un anneau de brouillon. Aucun hook ne travaille à vide : chaque
--  dessin sort à la première ligne quand personne ne dort.
-- ============================================================================

local RNDX = include("rndx.lua")
local IsValid, LocalPlayer, CurTime, RealTime = IsValid, LocalPlayer, CurTime, RealTime
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TAU = pi * 2

local K = ScrH() / 1080
local function S(v) return max(1, floor(v * K + 0.5)) end
hook.Add("OnScreenSizeChanged", "ARK_Med_Sommeil_Echelle", function() K = ScrH() / 1080 end)

-- polices de la charte, citées par leur nom (ark_ui se charge après nous)
local F_DISPLAY, F_H2, F_BODY, F_SMALL, F_TINY, F_NUM =
    "ArkUI_Display", "ArkUI_H2", "ArkUI_Body", "ArkUI_Small", "ArkUI_Tiny", "ArkUI_Num"

local function Reglage(cle, defaut)
    local a = ARK_MEDICAL and ARK_MEDICAL.Config and ARK_MEDICAL.Config.anesthesie
    return tonumber(a and a[cle]) or defaut
end

-- ── Palette ─────────────────────────────────────────────────────────────────
local COL = {
    nuit    = Color(10, 14, 34),  nuit2  = Color(30, 26, 62),
    lune    = Color(240, 236, 210), creux = Color(214, 208, 180),
    etoile  = Color(255, 250, 230), or_   = Color(240, 196, 92),
    texte   = Color(236, 238, 248), dim   = Color(150, 156, 190),
    herbe   = Color(22, 46, 40),   herbe2 = Color(30, 62, 50),
    bois    = Color(120, 86, 60),  laine  = Color(244, 242, 236),
    laine2  = Color(214, 210, 204), tete  = Color(52, 50, 58),
    luciole = Color(214, 255, 120), verre = Color(190, 220, 240),
    noir    = Color(0, 0, 0),      blanc  = Color(255, 255, 255),
    accent  = Color(150, 170, 255),
}

local ANNEAU, ia = {}, 0
for i = 1, 48 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 48 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end

local function Rond(x, y, r, col)
    if r < 0.5 then return end
    RNDX.DrawCircle(x, y, r * 2, col)
end

local function Cercle(x, y, r, ep, col)
    if r < 0.5 then return end
    RNDX.DrawCircleOutlined(x, y, r * 2, col, ep)
end

local function Trait(x1, y1, x2, y2, ep, col)
    local dx, dy = x2 - x1, y2 - y1
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated((x1 + x2) * 0.5, (y1 + y2) * 0.5, l, ep,
        -math.deg(math.atan2(dy, dx)))
end

local function Son(chemin, hauteur, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(chemin, 60, hauteur or 100, vol or 0.4, CHAN_STATIC) end
end

-- « 12 », « Record 37 », « Reveil dans 9:41 » : faits une fois, jamais
-- pendant le dessin.
local TXT_N, TXT_RECORD = {}, {}
for n = 0, 999 do
    TXT_N[n] = tostring(n)
    TXT_RECORD[n] = "Record " .. n
end
local TXT_REVEIL = {}
local function TexteReveil(s)
    s = clamp(floor(s), 0, 3600)
    local t = TXT_REVEIL[s]
    if not t then
        t = string.format("Reveil dans %d:%02d", floor(s / 60), s % 60)
        TXT_REVEIL[s] = t
    end
    return t
end

-- ── L'ÉTAT, relu à 5 Hz ─────────────────────────────────────────────────────

local etat = { debut = 0, fin = 0, reveilA = nil }
local Reve -- le panneau du rêve

local function Endormi() return etat.fin > CurTime() end

local OuvrirReve, FermerReve

timer.Create("ARK_Med_Sommeil_Etat", 0.2, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fin = lp:GetNWFloat("ArkMed_Sommeil", 0)
    local avant = etat.fin > CurTime()
    etat.debut = lp:GetNWFloat("ArkMed_SommeilDebut", 0)
    etat.fin = fin
    local maintenant = fin > CurTime()

    -- le réveil : la fin est passée, ou le serveur a tout remis à zéro
    if avant and not maintenant then
        etat.reveilA = RealTime()
        if FermerReve then FermerReve() end
        Son("ambient/levels/canals/windchime2.wav", 110, 0.35)
    end

    -- le rêve s'ouvre une fois la vue tombée
    if maintenant and not IsValid(Reve)
        and CurTime() >= etat.debut + Reglage("endormissement", 8) then
        if OuvrirReve then OuvrirReve() end
    end
end)

-- Un dormeur n'appuie sur rien : le serveur efface ses commandes, on fait de
-- même ici pour que la prédiction ne joue pas ce que le serveur refusera.
hook.Add("StartCommand", "ARK_Med_Sommeil_Commandes", function(ply, cmd)
    if etat.fin <= 0 or ply ~= LocalPlayer() then return end
    if not Endormi() then return end
    cmd:ClearButtons()
    cmd:ClearMovement()
end)

-- ── 1 et 3. LA VUE QUI TOMBE, LA VUE QUI REVIENT ────────────────────────────

local MAT_BLUR = Material("pp/blurscreen")
local MAT_DEGRADE = Material("gui/gradient_down")

local function Flou(w, h, force)
    if force <= 0.02 then return end
    surface.SetMaterial(MAT_BLUR)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        MAT_BLUR:SetFloat("$blur", force * i * 2)
        MAT_BLUR:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, w, h)
    end
end

--- Les paupières : deux bandes noires qui se rejoignent au centre.
local function Paupieres(w, h, ferme)
    if ferme <= 0.01 then return end
    local hh = h * 0.5 * clamp(ferme, 0, 1)
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, w, hh)
    surface.DrawRect(0, h - hh, w, hh)
end

hook.Add("HUDPaint", "ARK_Med_Sommeil_Vue", function()
    if etat.fin <= 0 and not etat.reveilA then return end
    local w, h = ScrW(), ScrH()

    if Endormi() then
        local E = Reglage("endormissement", 8)
        local f = clamp((CurTime() - etat.debut) / E, 0, 1)
        if f >= 1 then
            -- le rêve couvre l'écran ; le temps qu'il s'ouvre, le noir tient
            if not IsValid(Reve) then
                surface.SetDrawColor(0, 0, 0, 255)
                surface.DrawRect(0, 0, w, h)
            end
            return
        end
        -- les paupières battent, de plus en plus lourdes
        local battement = max(0, sin(RealTime() * (2.5 + f * 2)))
        local ferme = f * 0.75 + battement * f * 0.35
        Flou(w, h, f * 2.4)
        surface.SetDrawColor(0, 0, 0, 160 * f)
        surface.DrawRect(0, 0, w, h)
        Paupieres(w, h, ferme)
        SimpleText("Vos paupieres s'alourdissent...", F_H2, w * 0.5, h * 0.5,
            CA(COL.texte, 220 * (1 - f * 0.6)), TA_C, TA_C)
        return
    end

    -- le réveil : du noir vers la vue, à travers le flou
    if etat.reveilA then
        local R = Reglage("reveil", 6)
        local r = (RealTime() - etat.reveilA) / R
        if r >= 1 then etat.reveilA = nil return end
        local reste = 1 - r
        Flou(w, h, reste * 2)
        surface.SetDrawColor(0, 0, 0, 230 * reste * reste)
        surface.DrawRect(0, 0, w, h)
        Paupieres(w, h, reste * 0.6 + max(0, sin(RealTime() * 3)) * reste * 0.25)
    end
end)

-- ── 2. LE RÊVE ──────────────────────────────────────────────────────────────

local JEUX = {
    { id = "moutons",  nom = "MOUTONS",  libelle = "Moutons comptes" },
    { id = "etoiles",  nom = "ETOILES",  libelle = "Etoiles attrapees" },
    { id = "lucioles", nom = "LUCIOLES", libelle = "Lucioles recueillies" },
}

local function Record(id) return cookie.GetNumber("ark_reve_" .. id, 0) end

local function Reserve(n, champs)
    local t = {}
    for k = 1, n do
        local e = { actif = false }
        for c, v in pairs(champs) do e[c] = v end
        t[k] = e
    end
    return t
end

local function Libre(res)
    for k = 1, #res do if not res[k].actif then return res[k] end end
    return nil
end

--- Un « +1 » qui monte et s'efface, en réserve aussi.
local function Bulle(R, x, y, txt)
    local b = Libre(R.bulles)
    if not b then return end
    b.actif, b.x, b.y, b.t, b.txt = true, x, y, 0, txt
end

-- ── Les moutons ─────────────────────────────────────────────────────────────
--
-- Ils courent de gauche à droite et sautent la barrière. On compte celui qu'on
-- attrape EN L'AIR ; un mouton touché au sol bêle et sautille, sans compter.

local MOUTONS = {}

function MOUTONS.Geo(w, h)
    return h * 0.78, w * 0.5      -- le sol, la barrière
end

function MOUTONS.Avancer(R, dt, w, h)
    local sol, bx = MOUTONS.Geo(w, h)
    R.mtProchain = R.mtProchain - dt
    if R.mtProchain <= 0 then
        R.mtProchain = math.Rand(1.4, 2.4)
        local m = Libre(R.moutons)
        if m then
            m.actif, m.x, m.v, m.compte, m.bond, m.t = true, -S(80), S(math.Rand(170, 240)), false, 0, 0
        end
    end
    local elan = S(260)
    for _, m in ipairs(R.moutons) do
        if m.actif then
            m.x = m.x + m.v * dt
            m.t = m.t + dt
            m.bond = max(0, m.bond - dt * 3)
            -- le saut : un arc au-dessus de la barrière
            local s = (m.x - (bx - elan * 0.5)) / elan
            m.saut = (s > 0 and s < 1) and s or nil
            if m.x > w + S(90) then m.actif = false end
        end
    end
end

function MOUTONS.Pos(m, w, h)
    local sol = MOUTONS.Geo(w, h)
    local y = sol - S(34)
    if m.saut then y = y - sin(m.saut * pi) * S(130) end
    y = y - sin(m.bond * pi) * S(26)
    return m.x, y
end

function MOUTONS.Clic(R, mx, my, w, h)
    for _, m in ipairs(R.moutons) do
        if m.actif and not m.compte then
            local x, y = MOUTONS.Pos(m, w, h)
            if abs(mx - x) <= S(40) and abs(my - y) <= S(30) then
                if m.saut and m.saut > 0.12 and m.saut < 0.88 then
                    m.compte = true
                    R.scores.moutons = R.scores.moutons + 1
                    Bulle(R, x, y - S(40), "+1")
                    Son("buttons/blip1.wav", 150 + math.random(0, 20), 0.35)
                else
                    m.bond = 1
                    Bulle(R, x, y - S(40), "Beee")
                    Son("buttons/blip2.wav", 70, 0.25)
                end
                return
            end
        end
    end
end

local function DessinerMouton(m, x, y, t)
    -- pattes qui courent
    local p = sin(t * 14) * S(5)
    for k = -1, 1, 2 do
        Trait(x + k * S(12), y + S(14), x + k * S(12) + p, y + S(30), S(5), CA(COL.tete, 255))
        Trait(x + k * S(5), y + S(14), x + k * S(5) - p, y + S(30), S(5), CA(COL.tete, 255))
    end
    -- la laine : des boules serrées
    Rond(x - S(14), y, S(15), CA(COL.laine2, 255))
    Rond(x + S(12), y + S(2), S(15), CA(COL.laine2, 255))
    Rond(x, y - S(8), S(17), CA(COL.laine, 255))
    Rond(x - S(10), y + S(4), S(14), CA(COL.laine, 255))
    Rond(x + S(10), y - S(2), S(14), CA(COL.laine, 255))
    -- la tête, devant, et l'oreille
    RNDX.Draw(S(9), x + S(20), y - S(14), S(20), S(18), CA(COL.tete, 255))
    Rond(x + S(36), y - S(9), S(2), CA(COL.blanc, 255))
    RNDX.Draw(S(3), x + S(18), y - S(16), S(9), S(6), CA(COL.tete, 255))
    if m.compte then
        Rond(x, y - S(36), S(5), CA(COL.or_, 255))
    end
end

function MOUTONS.Dessiner(R, w, h, t)
    local sol, bx = MOUTONS.Geo(w, h)
    -- la prairie
    RNDX.Draw(0, 0, sol, w, h - sol, CA(COL.herbe, 255))
    RNDX.Draw(0, 0, sol, w, S(10), CA(COL.herbe2, 255))
    -- la barrière
    for k = -1, 1 do
        RNDX.Draw(S(3), bx + k * S(46) - S(5), sol - S(76), S(10), S(80), CA(COL.bois, 255))
    end
    RNDX.Draw(S(3), bx - S(70), sol - S(64), S(140), S(9), CA(COL.bois, 255))
    RNDX.Draw(S(3), bx - S(70), sol - S(36), S(140), S(9), CA(COL.bois, 255))
    for _, m in ipairs(R.moutons) do
        if m.actif then
            local x, y = MOUTONS.Pos(m, w, h)
            DessinerMouton(m, x, y, m.t)
        end
    end
end

-- ── Les étoiles filantes ────────────────────────────────────────────────────
--
-- Elles traversent le ciel ; on attrape la tête d'un clic. Chaque étoile
-- attrapée rejoint une constellation qui se dessine en bas de l'écran.

local ETOILES = {}
local CONSTELLATION = 12

function ETOILES.Avancer(R, dt, w, h)
    R.etProchain = R.etProchain - dt
    if R.etProchain <= 0 then
        R.etProchain = math.Rand(0.9, 1.7)
        local e = Libre(R.filantes)
        if e then
            local depuisGauche = math.random() < 0.5
            e.actif, e.t = true, 0
            e.x = depuisGauche and math.Rand(-S(40), w * 0.4) or math.Rand(w * 0.6, w + S(40))
            e.y = math.Rand(-S(30), h * 0.25)
            local v = S(math.Rand(520, 760))
            local a = math.Rand(0.35, 0.65)
            e.vx = (depuisGauche and 1 or -1) * cos(a) * v
            e.vy = sin(a) * v
            e.vie = math.Rand(1.3, 1.9)
        end
    end
    for _, e in ipairs(R.filantes) do
        if e.actif then
            e.t = e.t + dt
            e.x, e.y = e.x + e.vx * dt, e.y + e.vy * dt
            if e.t >= e.vie then e.actif = false end
        end
    end
end

function ETOILES.Clic(R, mx, my, w, h)
    for _, e in ipairs(R.filantes) do
        if e.actif and abs(mx - e.x) <= S(34) and abs(my - e.y) <= S(34) then
            e.actif = false
            R.scores.etoiles = R.scores.etoiles + 1
            R.constN = R.constN % CONSTELLATION + 1
            if R.constN == 1 then R.constFlash = 0 end
            if R.constN == CONSTELLATION then
                R.constFlash = 1.5
                Bulle(R, w * 0.5, h * 0.66, "Constellation complete !")
                Son("ambient/levels/canals/windchime2.wav", 120, 0.4)
            else
                Bulle(R, e.x, e.y - S(20), "+1")
                Son("buttons/blip1.wav", 190, 0.3)
            end
            return
        end
    end
end

function ETOILES.Dessiner(R, w, h, t)
    for _, e in ipairs(R.filantes) do
        if e.actif then
            local f = 1 - e.t / e.vie
            -- la traîne : trois segments qui s'éteignent
            for k = 1, 3 do
                local d = k * 0.05
                Trait(e.x - e.vx * (d - 0.05), e.y - e.vy * (d - 0.05),
                    e.x - e.vx * d, e.y - e.vy * d, S(4 - k), CA(COL.etoile, 200 * f / k))
            end
            Rond(e.x, e.y, S(5), CA(COL.blanc, 255 * f))
            Rond(e.x, e.y, S(11), CA(COL.or_, 70 * f))
        end
    end
    -- la constellation qui se construit
    local n = R.constN
    local eclat = R.constFlash > 0 and (0.6 + 0.4 * sin(t * 12)) or 1
    for i = 1, CONSTELLATION do
        local p = R.constPts[i]
        local x, y = w * p[1], h * p[2]
        if i <= n then
            if i > 1 then
                local q = R.constPts[i - 1]
                Trait(w * q[1], h * q[2], x, y, S(2), CA(COL.accent, 150 * eclat))
            end
            Rond(x, y, S(5), CA(COL.etoile, 255 * eclat))
            Rond(x, y, S(10), CA(COL.or_, 60 * eclat))
        else
            Rond(x, y, S(2), CA(COL.dim, 80))
        end
    end
end

-- ── Les lucioles ────────────────────────────────────────────────────────────
--
-- Le jeu calme : on approche le bocal d'une luciole, doucement, et on le tient
-- sur elle le temps qu'elle y entre. Une main trop vive les fait fuir.

local LUCIOLES = {}

function LUCIOLES.Avancer(R, dt, w, h, mx, my, vitesse)
    for i, l in ipairs(R.lucioles) do
        if not l.actif then
            l.retour = l.retour - dt
            if l.retour <= 0 then
                l.actif, l.x, l.y, l.prise = true, math.Rand(w * 0.1, w * 0.9), math.Rand(h * 0.25, h * 0.75), 0
            end
        else
            local tt = RealTime() * 0.6 + i * 1.7
            l.x = l.x + (sin(tt * 1.3) * S(40) + cos(tt * 0.7 + i) * S(25)) * dt
            l.y = l.y + (cos(tt * 1.1) * S(30) + sin(tt * 0.9 + i) * S(20)) * dt
            l.x, l.y = clamp(l.x, S(30), w - S(30)), clamp(l.y, h * 0.18, h * 0.8)
            local d = sqrt((mx - l.x) ^ 2 + (my - l.y) ^ 2)
            if d < S(150) and vitesse > S(900) then
                -- une main brusque : elle s'écarte
                l.x = l.x + (l.x - mx) / max(d, 1) * S(240) * dt
                l.y = l.y + (l.y - my) / max(d, 1) * S(240) * dt
                l.prise = max(0, l.prise - dt * 2)
            elseif d <= S(30) then
                l.prise = l.prise + dt / 0.7
                if l.prise >= 1 then
                    l.actif, l.retour = false, math.Rand(1.5, 3.5)
                    R.scores.lucioles = R.scores.lucioles + 1
                    R.bocal = 1
                    Bulle(R, l.x, l.y - S(24), "+1")
                    Son("buttons/blip1.wav", 175, 0.3)
                end
            else
                l.prise = max(0, l.prise - dt)
            end
        end
    end
    R.bocal = max(0, R.bocal - dt)
end

function LUCIOLES.Dessiner(R, w, h, t)
    for i, l in ipairs(R.lucioles) do
        if l.actif then
            local scint = 0.55 + 0.45 * sin(t * 4 + i * 1.3)
            Rond(l.x, l.y, S(16), CA(COL.luciole, 40 * scint))
            Rond(l.x, l.y, S(4), CA(COL.luciole, 255 * scint))
            if l.prise > 0 then
                Cercle(l.x, l.y, S(22), S(2), CA(COL.or_, 220 * l.prise))
            end
        end
    end
end

-- ── Le panneau ──────────────────────────────────────────────────────────────

local function NouveauReve()
    local R = {
        jeu = 1, t = 0,
        scores = { moutons = 0, etoiles = 0, lucioles = 0 },
        moutons = Reserve(7, { x = 0, v = 0, compte = false, bond = 0, t = 0 }),
        filantes = Reserve(6, { x = 0, y = 0, vx = 0, vy = 0, t = 0, vie = 1 }),
        lucioles = Reserve(9, { x = 0, y = 0, prise = 0, retour = 0 }),
        bulles = Reserve(10, { x = 0, y = 0, t = 0, txt = "" }),
        fond = {}, constPts = {}, constN = 0, constFlash = 0,
        mtProchain = 0.3, etProchain = 0.5, bocal = 0,
        -- les records se lisent à l'ouverture, pas à chaque image
        records = { moutons = Record("moutons"), etoiles = Record("etoiles"),
                    lucioles = Record("lucioles") },
        lastX = 0, lastY = 0, vitesse = 0,
    }
    for i = 1, 90 do
        R.fond[i] = { math.random(), math.random() * 0.72, math.Rand(0.6, 2.2), math.Rand(0, 6) }
    end
    -- la constellation : une ligne qui serpente en bas du ciel
    for i = 1, CONSTELLATION do
        R.constPts[i] = { 0.18 + (i - 1) / (CONSTELLATION - 1) * 0.64,
                          0.62 + sin(i * 1.3) * 0.05 + (i % 3) * 0.012 }
    end
    for _, l in ipairs(R.lucioles) do l.retour = math.Rand(0, 1.2) end
    return R
end

local function Onglets(w, h)
    local bw, bh = S(170), S(44)
    local x0 = w * 0.5 - (#JEUX * bw + (#JEUX - 1) * S(14)) * 0.5
    return x0, h - S(84), bw, bh
end

OuvrirReve = function()
    if IsValid(Reve) then return end
    local p = vgui.Create("EditablePanel")
    Reve = p
    ARK_MED_REVE = p   -- lu par cl_medical_voix : le dormeur garde son micro
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()
    -- le dormeur peut toujours parler : le clavier reste au jeu
    p:SetKeyboardInputEnabled(false)
    p:SetCursor("blank")
    p.R = NouveauReve()
    p.Ouverture = RealTime()
    p.LastReal = RealTime()

    function p:Think()
        if not Endormi() then self:Remove() return end
        local now = RealTime()
        local dt = min(now - self.LastReal, 0.1)
        self.LastReal = now
        local R = self.R
        R.t = R.t + dt
        R.constFlash = max(0, R.constFlash - dt)
        local w, h = self:GetWide(), self:GetTall()
        local mx, my = self:CursorPos()
        local d = sqrt((mx - R.lastX) ^ 2 + (my - R.lastY) ^ 2)
        R.vitesse = R.vitesse + (d / max(dt, 0.001) - R.vitesse) * min(1, dt * 8)
        R.lastX, R.lastY = mx, my

        local id = JEUX[R.jeu].id
        if id == "moutons" then MOUTONS.Avancer(R, dt, w, h)
        elseif id == "etoiles" then ETOILES.Avancer(R, dt, w, h)
        else LUCIOLES.Avancer(R, dt, w, h, mx, my, R.vitesse) end

        for _, b in ipairs(R.bulles) do
            if b.actif then
                b.t = b.t + dt
                if b.t >= 1.1 then b.actif = false end
            end
        end
    end

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT then return end
        local R = self.R
        local w, h = self:GetWide(), self:GetTall()
        local mx, my = self:CursorPos()
        local x0, y0, bw, bh = Onglets(w, h)
        if my >= y0 and my <= y0 + bh then
            for i = 1, #JEUX do
                local x = x0 + (i - 1) * (bw + S(14))
                if mx >= x and mx <= x + bw then
                    if R.jeu ~= i then
                        R.jeu = i
                        Son("ui/buttonclickrelease.wav", 120, 0.3)
                    end
                    return
                end
            end
        end
        local id = JEUX[R.jeu].id
        if id == "moutons" then MOUTONS.Clic(R, mx, my, w, h)
        elseif id == "etoiles" then ETOILES.Clic(R, mx, my, w, h) end
    end

    function p:OnRemove()
        -- les records s'écrivent ICI, une fois : jamais pendant le jeu
        local R = self.R
        for id, n in pairs(R.scores) do
            if n > (R.records[id] or 0) then cookie.Set("ark_reve_" .. id, tostring(n)) end
        end
        if Reve == self then Reve = nil end
    end

    function p:Paint(w, h)
        local R = self.R
        local t = R.t
        local ouv = clamp((RealTime() - self.Ouverture) / 1.5, 0, 1)

        -- la nuit, en dégradé, et ses étoiles qui scintillent
        surface.SetDrawColor(COL.nuit)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(MAT_DEGRADE)
        surface.SetDrawColor(COL.nuit2)
        surface.DrawTexturedRect(0, h * 0.35, w, h * 0.65)
        for i = 1, #R.fond do
            local f = R.fond[i]
            local a = 90 + 110 * (0.5 + 0.5 * sin(t * f[3] + f[4]))
            Rond(w * f[1], h * f[2], S(1.3), CA(COL.etoile, a))
        end
        -- la lune
        local lx, ly = w * 0.84, h * 0.2
        Rond(lx, ly, S(70), CA(COL.lune, 30))
        Rond(lx, ly, S(46), CA(COL.lune, 255))
        Rond(lx - S(12), ly - S(10), S(9), CA(COL.creux, 255))
        Rond(lx + S(14), ly + S(12), S(6), CA(COL.creux, 255))

        local id = JEUX[R.jeu].id
        if id == "moutons" then MOUTONS.Dessiner(R, w, h, t)
        elseif id == "etoiles" then ETOILES.Dessiner(R, w, h, t)
        else LUCIOLES.Dessiner(R, w, h, t) end

        -- les « Z » du dormeur, en haut à gauche
        for k = 0, 2 do
            local c = (t * 0.35 + k / 3) % 1
            SimpleText("Z", F_H2, S(90) + c * S(60) + k * S(10), S(150) - c * S(80),
                CA(COL.dim, 220 * (1 - c)), TA_C, TA_C)
        end

        -- les « +1 »
        for _, b in ipairs(R.bulles) do
            if b.actif then
                SimpleText(b.txt, F_BODY, b.x, b.y - b.t * S(40),
                    CA(COL.or_, 255 * (1 - b.t / 1.1)), TA_C, TA_C)
            end
        end

        -- l'en-tête : on dort, et pour combien de temps encore
        SimpleText("VOUS DORMEZ", F_DISPLAY, w * 0.5, S(48), CA(COL.texte, 240), TA_C, TA_C)
        local reste = etat.fin - CurTime()
        SimpleText(TexteReveil(reste), F_SMALL, w * 0.5, S(90),
            CA(COL.dim, 230), TA_C, TA_C)

        -- le score du jeu en cours, et son record
        local j = JEUX[R.jeu]
        local n = clamp(R.scores[j.id], 0, 999)
        SimpleText(j.libelle, F_SMALL, w - S(40), S(40), CA(COL.dim, 230), TA_R, TA_C)
        SimpleText(TXT_N[n], F_NUM, w - S(40), S(76), CA(COL.texte, 250), TA_R, TA_C)
        SimpleText(TXT_RECORD[clamp(max(n, R.records[j.id]), 0, 999)], F_TINY,
            w - S(40), S(108), CA(COL.or_, 220), TA_R, TA_C)

        -- les onglets
        local x0, y0, bw, bh = Onglets(w, h)
        for i = 1, #JEUX do
            local x = x0 + (i - 1) * (bw + S(14))
            local cour = (i == R.jeu)
            RNDX.Draw(S(10), x, y0, bw, bh, CA(cour and COL.accent or COL.noir, cour and 90 or 120))
            RNDX.DrawOutlined(S(10), x, y0, bw, bh, CA(cour and COL.accent or COL.dim, 200), S(2))
            SimpleText(JEUX[i].nom, F_SMALL, x + bw * 0.5, y0 + bh * 0.5,
                CA(cour and COL.texte or COL.dim, 240), TA_C, TA_C)
        end

        -- le curseur : un bocal pour les lucioles, une main de rêve sinon
        local mx, my = self:CursorPos()
        if id == "lucioles" then
            RNDX.DrawOutlined(S(8), mx - S(16), my - S(18), S(32), S(38), CA(COL.verre, 220), S(2))
            if R.bocal > 0 then Rond(mx, my + S(2), S(10), CA(COL.luciole, 200 * R.bocal)) end
        else
            Cercle(mx, my, S(9), S(2), CA(COL.texte, 230))
            Rond(mx, my, S(2), CA(COL.texte, 255))
        end

        -- l'ouverture du rêve : il sort du noir
        if ouv < 1 then
            surface.SetDrawColor(0, 0, 0, 255 * (1 - ouv))
            surface.DrawRect(0, 0, w, h)
        end
    end
end

FermerReve = function()
    if IsValid(Reve) then Reve:Remove() end
    Reve = nil
end

-- ── LES « Z » AU-DESSUS DES DORMEURS (pour les autres) ──────────────────────
--
-- Ensemble actif balayé à 4 Hz (OPTIMISATION.md §2) : le dessin ne lit plus
-- aucune NWVar, et sort aussitôt quand personne ne dort.

local dormeurs, nDormeurs = {}, 0
local DIST2 = 900 * 900

timer.Create("ARK_Med_Sommeil_Dormeurs", 0.25, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local now, pos = CurTime(), lp:GetPos()
    nDormeurs = 0
    for _, pl in ipairs(player.GetAll()) do
        if pl ~= lp and pl:GetNWFloat("ArkMed_Sommeil", 0) > now
            and pl:GetPos():DistToSqr(pos) < DIST2 then
            nDormeurs = nDormeurs + 1
            dormeurs[nDormeurs] = pl
        end
    end
    for i = nDormeurs + 1, #dormeurs do dormeurs[i] = nil end
end)

local ANG_Z = Angle(0, 0, 90)
local HAUT = Vector(0, 0, 0)

hook.Add("PostDrawTranslucentRenderables", "ARK_Med_Sommeil_Z", function(depth, _, ciel3d)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if nDormeurs == 0 or depth or ciel3d then return end
    local yaw = EyeAngles().y
    ANG_Z.y = yaw - 90
    local t = RealTime()
    for i = 1, nDormeurs do
        local pl = dormeurs[i]
        if IsValid(pl) then
            HAUT:Set(pl:GetPos())
            HAUT.z = HAUT.z + 44
            cam.Start3D2D(HAUT, ANG_Z, 0.2)
            for k = 0, 2 do
                local c = (t * 0.35 + k / 3 + i * 0.13) % 1
                SimpleText("Z", F_DISPLAY, c * 90 + k * 14, -c * 160, CA(COL.texte, 230 * (1 - c)), TA_C, TA_C)
            end
            cam.End3D2D()
        end
    end
end)

