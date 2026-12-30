-- oink.industries
-- lua source: addons/ark_planning/lua/ark_planning/cl_planning_grille.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- La semaine du planning des bureaux (Kage, academie), et les outils de texte
-- communs avec l'ecran de l'arrivee (cl_planning.lua, qui dessine sa propre
-- grille). Charte UI d'Arkaia (Charte_UI/PROMPT_DESIGN_UI.md) :
--   - neutres sombres, filets de 1 px discrets ;
--   - l'or sert a AGIR (boutons) et a marquer la carte choisie ;
--   - le cyan glace, a plat, sert a INFORMER : aujourd'hui, l'heure presente ;
--   - un evenement = une carte sombre, la couleur de sa categorie en bande ;
--     ce qui est passe s'efface par le fond, jamais par le texte.
--
-- La GRILLE (G.Disposer) : les heures en lignes, la soiree entiere.
--
-- TOUT SE MESURE A LA MISE EN PAGE : coupes de texte, positions, etats. Le
-- dessin ne fait que relire : aucune allocation par image.
--
-- ARK_UI se charge apres cet addon (ordre alphabetique) : il est lu a l'usage.

if not CLIENT then return end

local P = ARK_PLANNING
local G = P.Grille or {}
P.Grille = G

-- ── Les couleurs ────────────────────────────────────────────────────────────

local TEXTE      = Color(232, 238, 246)
local MUET       = Color(146, 160, 181)   -- UI.MUTED
local TERNE      = Color(100, 113, 133)
local GLACE      = Color(143, 208, 255)   -- #8FD0FF : l'info
local GLACE_TXT  = Color(191, 229, 255)   -- #BFE5FF : texte sur pastille glacee
local OR         = Color(232, 168, 72)    -- UI.GOLD : agir (le meme or que l'accueil)
local SUR_OR     = Color(26, 20, 10)      -- texte d'un bouton d'or
local BLANC      = Color(255, 255, 255)
local NOIR       = Color(0, 0, 0)
local FOND       = Color(17, 21, 28)      -- le panneau
local FOND_2     = Color(23, 28, 37)      -- un panneau pose dans le panneau
local CARTE      = Color(29, 35, 46)
local CARTE_SURV = Color(37, 44, 57)
local OMBRE      = Color(0, 0, 0, 230)

G.TEXTE, G.MUET, G.TERNE, G.GLACE, G.GLACE_TXT = TEXTE, MUET, TERNE, GLACE, GLACE_TXT
G.OR, G.SUR_OR, G.BLANC, G.NOIR, G.FOND, G.FOND_2, G.CARTE, G.CARTE_SURV, G.OMBRE =
    OR, SUR_OR, BLANC, NOIR, FOND, FOND_2, CARTE, CARTE_SURV, OMBRE
-- anciens noms, lus par l'editeur
G.BEIGE, G.BEIGE_PALE, G.BEIGE_MORT, G.ENCRE, G.CLAIR = TEXTE, MUET, TERNE, SUR_OR, BLANC

-- couleurs de travail : reecrites, jamais recreees
local sc1 = Color(0, 0, 0)
local sc2 = Color(0, 0, 0)
local function C(col, a)
    sc1.r, sc1.g, sc1.b, sc1.a = col.r, col.g, col.b, a or col.a
    return sc1
end
local function Mix(a, b, t)
    sc2.r = a.r + (b.r - a.r) * t
    sc2.g = a.g + (b.g - a.g) * t
    sc2.b = a.b + (b.b - a.b) * t
    sc2.a = 255
    return sc2
end
G.C, G.Mix = C, Mix

G.Palettes = {
    -- les bureaux du Kage : opaque, pour s'y concentrer
    nuit = {
        texte = TEXTE, pale = MUET, mort = TERNE, accent = GLACE, accentTxt = GLACE_TXT, choisi = OR,
        ligne = BLANC, ligneHeure = 13, ligneDemi = 5, ligneJour = 9, teinteJour = 6,
        carte = CARTE, carteA = 255, carteSurv = CARTE_SURV, carteSurvA = 255, bord = BLANC, bordA = 12,
        pastille = BLANC, pastilleA = 9, puceTxt = MUET, encoursA = 40, encoursTxt = GLACE_TXT,
    },
}

--- La palette `nom` : « nuit » (bureau du Kage) ou « papier » (bureau de
--- l'academie, son encre rouge).
function G.Palette(nom)
    if nom == "papier" then
        local PAP = ARK_ACADEMY and ARK_ACADEMY.Papier
        if PAP and PAP.ENCRE then
            if not G.Palettes.papier then
                local function Melange(a, b, t)
                    return Color(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t)
                end
                G.Palettes.papier = {
                    texte = PAP.ENCRE_FORT, pale = PAP.ENCRE_PALE, mort = PAP.ENCRE_MORTE,
                    accent = PAP.ROUGE, accentTxt = PAP.ROUGE, choisi = PAP.ROUGE,
                    ligne = PAP.ENCRE, ligneHeure = 44, ligneDemi = 16, ligneJour = 28, teinteJour = 12,
                    carte = Melange(PAP.PAPIER, PAP.ENCRE, 0.07), carteA = 255,
                    carteSurv = Melange(PAP.PAPIER, PAP.ENCRE, 0.13), carteSurvA = 255,
                    bord = PAP.ENCRE, bordA = 40, pastille = PAP.ENCRE, pastilleA = 18,
                    puceTxt = PAP.ENCRE_PALE, encoursA = 40, encoursTxt = PAP.ROUGE,
                }
            end
            return G.Palettes.papier
        end
    end
    return G.Palettes.nuit
end

local MOIS_COURTS = { "janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août",
                      "sept.", "oct.", "nov.", "déc." }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août",
               "septembre", "octobre", "novembre", "décembre" }
G.MOIS_COURTS, G.MOIS = MOIS_COURTS, MOIS

-- ── Les polices (Poppins, a l'echelle ScrH()/1080, refaites si l'ecran change) ─

local POLICES = {
    Titre  = { 30, 700 },
    Grand  = { 24, 700 },   -- titre du detail
    Jour   = { 18, 700 },
    Carte  = { 17, 700 },   -- titre d'une carte
    Corps  = { 16, 400 },
    Texte  = { 15, 500 },
    Puce   = { 14, 600 },   -- horaire en pastille
    Bouton = { 18, 600 },
}
local function Echelle(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
local function CreerPolices()
    for nom, d in pairs(POLICES) do
        surface.CreateFont("ArkPlan_" .. nom, {
            font = "Poppins", size = Echelle(d[1]), weight = d[2], antialias = true, extended = true,
        })
    end
end
CreerPolices()
hook.Add("OnScreenSizeChanged", "ARK_Planning_Polices", CreerPolices)

local NOMS_POLICES = {}
for nom in pairs(POLICES) do NOMS_POLICES[nom] = "ArkPlan_" .. nom end
function G.F(nom) return NOMS_POLICES[nom] end

-- ── Le texte, mesure une fois ───────────────────────────────────────────────

local CAR = "[%z\1-\127\194-\244][\128-\191]*"
local ELLIPSE = "…"

--- `txt` tenant dans `large` pixels en police `police` (coupe sur un caractere
--- entier, jamais au milieu d'un octet). `force` : l'ellipse est mise meme si
--- le texte tient (ligne coupee par le nombre de lignes).
local function Couper(txt, police, large, force)
    surface.SetFont(police)
    if not force and surface.GetTextSize(txt) <= large then return txt end
    local cars = {}
    for c in string.gmatch(txt, CAR) do cars[#cars + 1] = c end
    local n = #cars
    while n > 0 do
        local s = table.concat(cars, "", 1, n) .. ELLIPSE
        if surface.GetTextSize(s) <= large then return s end
        n = n - 1
    end
    return ELLIPSE
end
G.Couper = Couper

--- Les lignes de `txt` dans `large` pixels, `max` lignes au plus.
local function Lignes(txt, police, large, max)
    surface.SetFont(police)
    local out, ligne = {}, ""
    for mot in string.gmatch(txt or "", "%S+") do
        local essai = ligne == "" and mot or (ligne .. " " .. mot)
        if surface.GetTextSize(essai) <= large then
            ligne = essai
        else
            if ligne ~= "" then out[#out + 1] = ligne end
            ligne = mot
        end
    end
    if ligne ~= "" then out[#out + 1] = ligne end
    local trop = #out > max
    for i = #out, max + 1, -1 do out[i] = nil end
    for i = 1, #out do
        out[i] = Couper(out[i], police, large, trop and i == #out)
    end
    return out
end
G.Lignes = Lignes

local function Haut(police)
    surface.SetFont(police)
    local _, h = surface.GetTextSize("Ag")
    return h
end
G.Haut = Haut

local function Large(police, txt)
    surface.SetFont(police)
    return (surface.GetTextSize(txt))
end
G.Large = Large

--- Un texte espace (surtitre) : chaque caractere et sa position, mesures une fois.
function G.Espacer(txt, police, esp)
    surface.SetFont(police)
    local t = { c = {}, x = {}, police = police }
    local x = 0
    for c in string.gmatch(txt, CAR) do
        t.c[#t.c + 1] = c
        t.x[#t.x + 1] = x
        x = x + surface.GetTextSize(c) + esp
    end
    t.w = math.max(0, x - esp)
    return t
end

function G.DessinerEspace(t, x, y, col, ay)
    if not t then return end
    local c, xs, f = t.c, t.x, t.police
    for i = 1, #c do
        draw.SimpleText(c[i], f, x + xs[i], y, col, TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
    end
end

--- Le jour et l'heure d'un evenement : « Samedi 12 déc. · 20:30 – 22:00 ».
function G.Horaire(e)
    return P.Heure(e.minute) .. " – " .. P.Heure(e.minute + e.cases * P.Pas)
end

-- ── Les etats d'un evenement ────────────────────────────────────────────────

local function Etats(liste, semaine, locale)
    for _, b in ipairs(liste) do
        local d, f = P.Bornes(semaine, b.e)
        b.passe = f <= locale
        b.encours = d <= locale and locale < f
    end
end

-- ── La carte d'un evenement ─────────────────────────────────────────────────

--- Dessine la carte `b` (x, y, w, h, cat, et ce que sa mise en page a coupe).
--- `a` : opacite ; `survol`, `choisi` : etats de la souris.
local function DessinerCarte(pal, b, a, survol, choisi)
    local UI = ARK_UI
    local S = UI.S
    local r = S(8)
    local fond = b.passe and 0.55 or 1
    if survol then
        UI.Draw(r, b.x, b.y, b.w, b.h, C(pal.carteSurv, pal.carteSurvA * a * fond))
    else
        UI.Draw(r, b.x, b.y, b.w, b.h, C(pal.carte, pal.carteA * a * fond))
    end
    -- la bande de la categorie
    UI.Draw(S(2), b.x + S(6), b.y + S(7), S(3), b.h - S(14), C(b.cat.couleur, (b.passe and 120 or 255) * a))
    if choisi then
        UI.Out(r, b.x, b.y, b.w, b.h, C(pal.choisi, 255 * a), 1)
    elseif b.encours then
        UI.Out(r, b.x, b.y, b.w, b.h, C(pal.accent, 150 * a), 1)
    else
        UI.Out(r, b.x, b.y, b.w, b.h, C(pal.bord, pal.bordA * a), 1)
    end
    local txt = b.passe and pal.pale or pal.texte
    local lignes = b.lignes
    for i = 1, #lignes do
        draw.SimpleText(lignes[i], b.police, b.tx, b.ty + (i - 1) * b.hp, C(txt, 255 * a))
    end
    if b.heureTxt then
        draw.SimpleText(b.heureTxt, G.F("Texte"), b.tx, b.hy, C(b.encours and pal.accentTxt or pal.pale, 255 * a))
    end
end

-- ══ LA GRILLE : les heures en lignes ════════════════════════════════════════

--- Un etat de semaine. `palette` : « nuit » ou « papier ».
function G.Nouvelle(palette)
    return { palette = palette or "nuit", liste = {}, blocs = {}, plus = {}, semaine = 0, tetes = {},
             heures = {}, debut = P.Debut, cases = P.Cases }
end

--- Pose la grille dans (x, y, w, h) : jours, heures (de g.debut, g.cases
--- cases), et les cartes de g.liste pour la semaine g.semaine.
function G.Disposer(g, x, y, w, h)
    local UI = ARK_UI
    local S = UI.S
    g.pal = G.Palette(g.palette)
    g.mode = "grille"
    g.debut = g.debut or P.Debut
    g.cases = g.cases or P.Cases
    g.x, g.y, g.w, g.h = x, y, w, h
    g.colH = S(58)
    g.teteH = S(54)
    g.colW = (w - g.colH) / 7
    g.caseH = (h - g.teteH) / g.cases

    g.heures = {}
    for i = 0, g.cases do
        local m = g.debut + i * P.Pas
        if m % 60 == 0 then
            g.heures[#g.heures + 1] = { i = i, txt = P.Heure(m), y = math.floor(y + g.teteH + i * g.caseH) }
        end
    end

    local fJ = G.F("Jour")
    g.tetes = {}
    for j = 0, 6 do
        local nom = P.JOURS[j + 1]
        if Large(fJ, nom) > g.colW - S(12) then nom = P.JOURS_COURTS[j + 1] end
        local d, m = P.Date(g.semaine, j)
        g.tetes[j] = { nom = nom, date = d .. " " .. MOIS_COURTS[m] }
    end
    g.plus = {}
    G.Blocs(g)
end

--- Les cartes des evenements (positions, lignes de texte).
function G.Blocs(g)
    local UI = ARK_UI
    local S = UI.S
    local fT, fP, fM = G.F("Carte"), G.F("Texte"), G.F("Texte")
    local hT, hP, hM = Haut(fT), Haut(fP), Haut(fM)
    local pad = S(3)
    local fin = g.debut + g.cases * P.Pas
    g.blocs = {}
    for _, e in ipairs(g.liste or {}) do
        local ef = e.minute + e.cases * P.Pas
        if ef > g.debut and e.minute < fin then
            local cat = P.Categories[e.cat] or P.Categories[1]
            local b = { e = e, cat = cat }
            local d0 = math.max(e.minute, g.debut)
            local nb = (math.min(ef, fin) - d0) / P.Pas
            b.x = math.floor(g.x + g.colH + e.jour * g.colW + pad)
            b.y = math.floor(g.y + g.teteH + (d0 - g.debut) / P.Pas * g.caseH + S(2))
            b.w = math.floor(g.colW - pad * 2)
            b.h = math.floor(nb * g.caseH - S(4))

            local m = math.min(S(9), math.floor(b.h * 0.16))
            local iw = b.w - S(20) - S(8)
            local dispo = b.h - m * 2
            local police, hp = fT, hT
            if dispo < hT + hM then police, hp = fP, hP end
            local avecHeure = dispo >= hp + hM
            local nl = math.max(1, math.floor((dispo - (avecHeure and hM or 0)) / hp))
            b.police, b.hp = police, hp
            b.lignes = Lignes(e.titre, police, iw, nl)
            b.heureTxt = avecHeure and Couper(G.Horaire(e), fM, iw) or nil
            local contenu = #b.lignes * hp + (b.heureTxt and hM or 0)
            b.tx = b.x + S(20)
            b.ty = (contenu + m * 2 > b.h) and math.floor(b.y + (b.h - contenu) * 0.5) or (b.y + m)
            b.hy = b.ty + #b.lignes * hp
            g.blocs[#g.blocs + 1] = b
        end
    end
    G.Temps(g, g.locale or P.Locale())
end

--- L'instant present (secondes locales de Paris) : aujourd'hui, le filet de
--- l'heure, ce qui est passe ou en cours. A rappeler quand la minute change.
function G.Temps(g, locale)
    g.locale = locale
    local sem, jour, minute = P.Instant(locale)
    g.auj = (sem == g.semaine) and jour or nil
    g.nowY, g.nowTxt = nil, nil
    if g.mode == "grille" and g.auj and g.caseH and minute >= g.debut and minute < g.debut + g.cases * P.Pas then
        g.nowY = math.floor(g.y + g.teteH + (minute - g.debut) / P.Pas * g.caseH)
        g.nowTxt = P.Heure(minute)
        g.nowW = Large(G.F("Puce"), g.nowTxt)
    end
    -- l'heure que la pastille de l'heure presente recouvrirait se tait
    local heures = g.heures or {}
    local garde = ARK_UI and ARK_UI.S(20) or 20
    for k = 1, #heures do
        local hr = heures[k]
        hr.cache = g.nowY ~= nil and hr.y ~= nil and math.abs(hr.y - g.nowY) < garde
    end
    Etats(g.blocs or {}, g.semaine, locale)
end

--- Dessine la grille, a l'opacite `a` (0..1). `survol` : la carte sous la
--- souris ; `choisi` : l'id de l'evenement selectionne ; `vide` : texte quand
--- la semaine est vide (nil = rien).
function G.Dessiner(g, a, survol, choisi, vide)
    local UI = ARK_UI
    if not UI or not g.pal then return end
    local S = UI.S
    local pal = g.pal
    local fJ, fM = G.F("Jour"), G.F("Texte")
    local gx, gy = g.x + g.colH, g.y + g.teteH
    local gw, gh = g.colW * 7, g.caseH * g.cases

    -- 1. La colonne d'aujourd'hui.
    if g.auj then
        UI.Draw(S(8), math.floor(gx + g.auj * g.colW), g.y, math.ceil(g.colW), g.teteH + gh,
            C(pal.accent, pal.teinteJour * a))
    end

    -- 2. Les filets : heures pleines, demi-heures, jours.
    for i = 0, g.cases do
        local plein = (g.debut + i * P.Pas) % 60 == 0
        surface.SetDrawColor(C(pal.ligne, (plein and pal.ligneHeure or pal.ligneDemi) * a))
        surface.DrawRect(gx, math.floor(gy + i * g.caseH), gw, 1)
    end
    surface.SetDrawColor(C(pal.ligne, pal.ligneJour * a))
    for j = 1, 6 do
        surface.DrawRect(math.floor(gx + j * g.colW), gy, 1, gh)
    end

    -- 3. Les heures, sur leur filet.
    local heures = g.heures
    for k = 1, #heures do
        local hr = heures[k]
        if not hr.cache then
            draw.SimpleText(hr.txt, fM, gx - S(10), hr.y, C(pal.pale, 255 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- 4. Les jours.
    for j = 0, 6 do
        local t = g.tetes[j]
        local cx = gx + (j + 0.5) * g.colW
        local auj = (j == g.auj)
        draw.SimpleText(t.nom, fJ, cx, g.y + g.teteH * 0.36, C(auj and pal.accentTxt or pal.texte, 255 * a),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(t.date, fM, cx, g.y + g.teteH * 0.74, C(auj and pal.accent or pal.pale, 255 * a),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- 5. L'heure presente, sous les cartes : un filet sur aujourd'hui.
    if g.nowY then
        UI.Draw(0, math.floor(gx + g.auj * g.colW), g.nowY, math.ceil(g.colW), S(2), C(pal.accent, 255 * a))
    end

    -- 6. Les evenements.
    local blocs = g.blocs
    for i = 1, #blocs do
        local b = blocs[i]
        DessinerCarte(pal, b, a, survol == b, choisi ~= nil and choisi == b.e.id)
    end
    if #blocs == 0 and vide then
        draw.SimpleText(vide, G.F("Corps"), gx + gw * 0.5, gy + gh * 0.5, C(pal.mort, 255 * a),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- 7. L'evenement en preparation (remplissage).
    local f = g.fantome
    if f and f.jour and f.minute and f.cases then
        local fx = math.floor(gx + f.jour * g.colW + S(3))
        local fy = math.floor(gy + (f.minute - g.debut) / P.Pas * g.caseH + S(2))
        local fw = math.floor(g.colW - S(6))
        local fh = math.floor(f.cases * g.caseH - S(4))
        local col = (P.Categories[f.cat] or P.Categories[1]).couleur
        UI.Draw(S(8), fx, fy, fw, fh, C(col, 70 * a))
        UI.Out(S(8), fx, fy, fw, fh, C(f.gene and UI.DANGER or col, 255 * a), S(2))
    end

    -- 8. L'heure presente : la pastille, dans la marge des heures.
    if g.nowY then
        local ly = g.nowY
        local pw = g.nowW + S(14)
        local ph = S(22)
        local px = gx - S(6) - pw
        UI.Draw(math.floor(ph * 0.5), px, ly - math.floor(ph * 0.5), pw, ph, C(g.palette == "papier" and pal.accent or FOND, 255 * a))
        UI.Draw(math.floor(ph * 0.5), px, ly - math.floor(ph * 0.5), pw, ph, C(pal.accent, 46 * a))
        draw.SimpleText(g.nowTxt, G.F("Puce"), px + pw * 0.5, ly, C(g.palette == "papier" and BLANC or pal.accentTxt, 255 * a),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- ── Sous la souris ──────────────────────────────────────────────────────────

--- La carte sous (mx, my), ou nil.
function G.BlocSous(g, mx, my)
    local blocs = g.blocs
    for i = #blocs, 1, -1 do
        local b = blocs[i]
        if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then return b end
    end
    return nil
end

--- La case sous (mx, my) : jour, minute ; ou nil (grille seulement).
function G.CaseSous(g, mx, my)
    if g.mode ~= "grille" or not g.colW then return nil end
    local gx, gy = g.x + g.colH, g.y + g.teteH
    if mx < gx or my < gy then return nil end
    local j = math.floor((mx - gx) / g.colW)
    local i = math.floor((my - gy) / g.caseH)
    if j < 0 or j > 6 or i < 0 or i >= g.cases then return nil end
    return j, g.debut + i * P.Pas
end

-- ── La legende, sur une ligne ───────────────────────────────────────────────

--- Pose la legende sur une ligne a partir de (x, y) : rend la largeur prise.
function G.DisposerLegende(lg, x, y)
    local UI = ARK_UI
    local S = UI.S
    local f = G.F("Texte")
    lg.items = lg.items or {}
    local cx = x
    for i, c in ipairs(P.Categories) do
        local tw = Large(f, c.nom)
        lg.items[i] = { cat = c, x = cx, y = y, tw = tw }
        cx = cx + S(8) + S(8) + tw + S(22)
    end
    lg.w = cx - S(22) - x
    return lg.w
end

function G.DessinerLegende(lg, a, pal)
    local UI = ARK_UI
    local S = UI.S
    local f = G.F("Texte")
    pal = pal or G.Palettes.nuit
    local items = lg.items
    if not items then return end
    for i = 1, #items do
        local it = items[i]
        UI.Draw(S(4), it.x, it.y - S(4), S(8), S(8), C(it.cat.couleur, 255 * a))
        draw.SimpleText(it.cat.nom, f, it.x + S(16), it.y, C(pal.pale, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

