-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_livre.lua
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

-- ============================================================================
--  LE LIVRE DE L'ACADÉMIE — CLIENT
--
--  FLUIDITÉ : chaque page est mise en page UNE fois puis peinte dans une texture
--  (render target) de taille fixe. À l'écran, une page = un quad ; la page qui
--  tourne = 24 bandes déformées en 3D (DrawPoly), ombrées selon leur angle.
--  Rien n'est alloué dans le Paint (couleurs et sommets réutilisés).
--
--  BEAUTÉ : couverture de cuir teintée par village, emblème doré en relief,
--  papier ivoire HD, titres au pinceau, onglets de soie par chapitre, rubans de
--  marque-pages, notes du lecteur, couverture qui s'ouvre.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Livre = ARK_ACADEMY.Livre or {}
local LIV = ARK_ACADEMY.Livre
local NET = LIV.NET
local PW, PH = LIV.PAGE_W, LIV.PAGE_H

local function S(v) return math.max(1, math.floor(v * ScrH() / 1080)) end
local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function Sortie(k) k = math.Clamp(k, 0, 1) return 1 - (1 - k) ^ 3 end

-- ── Matériaux (textures HD de l'item Workshop) ──────────────────────────────
-- 08/12 (chargement du jeu) : ces images etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin.
local CHEMINS_PARESSEUX = {
    MAT_PAPIER = { "slayn/arkaia/arkaia_livre/arkaia_livre_papier.png", "smooth noclamp" },
    MAT_CUIR = { "slayn/arkaia/arkaia_livre/arkaia_livre_cuir.png", "smooth noclamp" },
    MAT_PINCEAU = { "slayn/arkaia/arkaia_livre/arkaia_livre_pinceau.png", "smooth" },
    MAT_EMBLEME = { "slayn/arkaia/arkaia_livre/arkaia_livre_embleme.png", "smooth mips" },
}
local MATS_PARESSEUX = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_PARESSEUX[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })
local MAT_GRAD_G  = Material("vgui/gradient-l")
local MAT_GRAD_D  = Material("vgui/gradient-r")
local MAT_GRAD_H  = Material("vgui/gradient-u")
local MAT_GRAD_B  = Material("vgui/gradient-d")

local SONS = {
    page = { "slayn/arkaia/arkaia_papier/page_1.wav", "slayn/arkaia/arkaia_papier/page_2.wav", "slayn/arkaia/arkaia_papier/page_3.wav" },
    ouvre = { "slayn/arkaia/arkaia_papier/registre_ouvre.wav" },
    ferme = { "slayn/arkaia/arkaia_papier/registre_ferme.wav" },
    ruban = { "slayn/arkaia/arkaia_papier/feuille_1.wav", "slayn/arkaia/arkaia_papier/feuille_2.wav" },
    plume = { "slayn/arkaia/arkaia_papier/plume_1.wav", "slayn/arkaia/arkaia_papier/plume_2.wav" },
}
local function Son(nom, vol)
    local l = SONS[nom]
    if not l then return end
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(l[math.random(#l)], 60, math.random(95, 105), vol or 0.55, CHAN_STATIC) end
end

-- ── Polices : tailles FIXES dans la page (la texture a toujours la même taille) ──
local function Police(nom, def)
    def.extended = true
    def.antialias = true
    surface.CreateFont("ArkLivre_" .. nom, def)
end
Police("Corps",   { font = "Poppins", size = 38, weight = 500 })
Police("CorpsG",  { font = "Poppins", size = 38, weight = 700 })
Police("CorpsI",  { font = "Poppins", size = 38, weight = 500, italic = true })
Police("CorpsGI", { font = "Poppins", size = 38, weight = 700, italic = true })
Police("H1",      { font = "Chinese Rocks Rg", size = 60, weight = 500 })
Police("H2",      { font = "Poppins", size = 44, weight = 700 })
Police("Cite",    { font = "Caveat", size = 48, weight = 700 })
Police("Chap",    { font = "Caveat", size = 54, weight = 700 })
Police("ChapT",   { font = "Chinese Rocks Rg", size = 92, weight = 500 })
Police("Entete",  { font = "Poppins", size = 25, weight = 600 })
Police("Num",     { font = "Caveat", size = 42, weight = 700 })
Police("Leg",     { font = "Poppins", size = 30, weight = 500, italic = true })
Police("TocT",    { font = "Chinese Rocks Rg", size = 84, weight = 500 })
Police("Toc",     { font = "Poppins", size = 38, weight = 500 })
Police("TocN",    { font = "Caveat", size = 46, weight = 700 })
Police("Titre",   { font = "Chinese Rocks Rg", size = 104, weight = 500 })
Police("Sous",    { font = "Caveat", size = 58, weight = 700 })
Police("Remis",   { font = "Caveat", size = 46, weight = 700 })
Police("Cadre",   { font = "Poppins", size = 27, weight = 700 })
-- interface autour du livre (suit l'écran)
local function PolicesEcran()
    surface.CreateFont("ArkLivre_UI",  { font = "Poppins", size = S(23), weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkLivre_UIB", { font = "Poppins", size = S(23), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkLivre_UIN", { font = "Caveat", size = S(30), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkLivre_Onglet", { font = "Chinese Rocks Rg", size = S(17), weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkLivre_Note", { font = "Caveat", size = S(24), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkLivre_CouvT", { font = "Chinese Rocks Rg", size = 120, weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkLivre_CouvS", { font = "Caveat", size = 64, weight = 700, extended = true, antialias = true })
end
PolicesEcran()
hook.Add("OnScreenSizeChanged", "ARK_Livre_Polices", function()
    PolicesEcran()
    LIV.ToutRepeindre()
end)

-- ── Couleurs (réutilisées : aucune allocation dans le Paint) ────────────────
local ENCRE      = Color(38, 30, 24)
local ENCRE_PALE = Color(108, 92, 76)
local ENCRE_FINE = Color(150, 132, 110)
local PAPIER     = Color(243, 234, 212)
local OR         = Color(214, 176, 98)
local OR_SOMBRE  = Color(120, 88, 38)
local BLANC      = Color(255, 255, 255)
local NOIR       = Color(0, 0, 0)
local _c         = Color(0, 0, 0)
local function C(r, g, b, a) _c.r, _c.g, _c.b, _c.a = r, g, b, a or 255 return _c end
local function CouleurChap(i)
    local k = LIV.COULEURS[math.Clamp(i or 1, 1, #LIV.COULEURS)]
    return k[1], k[2], k[3]
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 1. MISE EN PAGE (une fois par version du contenu)
-- ═══════════════════════════════════════════════════════════════════════════
local CORPS = { [false] = { [false] = "ArkLivre_Corps", [true] = "ArkLivre_CorpsI" },
                [true] = { [false] = "ArkLivre_CorpsG", [true] = "ArkLivre_CorpsGI" } }
local LIGNE = 57
local X0, X1 = 0, 0   -- bornes du texte de la page en cours (dépendent du côté)
local Y_MAX = PH - LIV.MARGE_BAS

local function Mesure(police, s)
    surface.SetFont(police)
    return surface.GetTextSize(s)
end

--- Découpe des morceaux stylés en mots. Un mot « collé » suit le précédent sans espace : la virgule
--- après un **gras**, la fin d'un mot dont seul le début est en *italique*.
local function Mots(morceaux, policeForcee)
    local mots = {}
    for _, m in ipairs(morceaux) do
        local police = policeForcee or CORPS[m[2] and true or false][m[3] and true or false]
        if string.match(m[1], "^%s") and mots[#mots] then mots[#mots].esp = true end
        for mot, esp in string.gmatch(m[1], "(%S+)(%s*)") do
            local prec = mots[#mots]
            mots[#mots + 1] = { s = mot, f = police, w = Mesure(police, mot), esp = esp ~= "", colle = prec ~= nil and not prec.esp }
        end
    end
    return mots
end

--- Coupe en lignes de largeur max (un groupe de mots collés ne se coupe jamais) ; rend { {mots, largeur, blancs} }.
local function Lignes(mots, largeur, espace)
    local lignes, cur, w, blancs = {}, {}, 0, 0
    local i = 1
    while i <= #mots do
        local j, gw = i, mots[i].w
        while mots[j + 1] and mots[j + 1].colle do j = j + 1 gw = gw + mots[j].w end
        local ajout = (#cur > 0 and espace or 0) + gw
        if #cur > 0 and w + ajout > largeur then
            lignes[#lignes + 1] = { mots = cur, w = w, blancs = blancs }
            cur, w, blancs = {}, 0, 0
            ajout = gw
        end
        if #cur > 0 then blancs = blancs + 1 end
        for k = i, j do cur[#cur + 1] = mots[k] end
        w = w + ajout
        i = j + 1
    end
    if #cur > 0 then lignes[#lignes + 1] = { mots = cur, w = w, blancs = blancs } end
    return lignes
end

local Livre = {
    faction = nil, version = nil, chapitres = {}, pages = {}, editeur = false, prof = false,
    lecteur = { position = 0, marques = {}, notes = {} },
}
LIV.Etat = Livre

local function NouvellePage(pages, chap, genre)
    local p = { ops = {}, chap = chap, genre = genre or "texte", liens = {}, images = {} }
    pages[#pages + 1] = p
    p.num = #pages
    return p
end

-- côté de la page : impaire = droite (marge intérieure à gauche)
local function Bornes(num)
    if num % 2 == 1 then return LIV.MARGE_INT, PW - LIV.MARGE_EXT end
    return LIV.MARGE_EXT, PW - LIV.MARGE_INT
end

local function Op(p, o) p.ops[#p.ops + 1] = o return o end

--- Pose les mots d'une ligne à partir de x, espacés de gap (rien entre deux mots collés).
local function PoserMots(p, l, x, y, gap, couleur)
    for k, m in ipairs(l.mots) do
        if k > 1 and not m.colle then x = x + gap end
        Op(p, { k = "txt", x = x, y = y, s = m.s, f = m.f, c = couleur })
        x = x + m.w
    end
end

--- Place les lignes d'un paragraphe ; change de page si besoin. Rend (page, y).
local function PoserLignes(pages, p, y, lignes, opts)
    local espace = opts.espace or Mesure("ArkLivre_Corps", " ")
    for i, l in ipairs(lignes) do
        if y + opts.hauteur > Y_MAX then
            p = NouvellePage(pages, p.chap, "texte")
            X0, X1 = Bornes(p.num)
            y = LIV.MARGE_HAUT + 34
        end
        local x = X0 + (opts.retrait or 0)
        local largeur = X1 - x
        local gap = espace
        -- justifié (sauf dernière ligne d'un paragraphe), comme un vrai livre
        if opts.justifie and i < #lignes and l.blancs > 0 then
            local extra = largeur - l.w
            if extra > 0 and extra < largeur * 0.28 then gap = espace + extra / l.blancs end
        end
        PoserMots(p, l, x, y, gap, opts.couleur or ENCRE)
        if i == 1 and opts.premiere then opts.premiere(p, y) end
        y = y + opts.hauteur
    end
    return p, y
end

local function Paragraphe(pages, p, y, txt, opts)
    opts = opts or {}
    local mots = Mots(LIV.Morceaux(txt), opts.police)
    local largeur = X1 - X0 - (opts.retrait or 0)
    opts.espace = Mesure(opts.police or "ArkLivre_Corps", " ")
    local lignes = Lignes(mots, largeur, opts.espace)
    opts.hauteur = opts.hauteur or LIGNE
    return PoserLignes(pages, p, y, lignes, opts)
end

local function Place(pages, p, y, h)
    if y + h > Y_MAX then
        p = NouvellePage(pages, p.chap, "texte")
        X0, X1 = Bornes(p.num)
        y = LIV.MARGE_HAUT + 34
    end
    return p, y
end

--- En-tête de chapitre : « Chapitre III », titre au pinceau, filet coloré.
local function OuvrirChapitre(pages, idx, ch)
    local p = NouvellePage(pages, idx, "chapitre")
    X0, X1 = Bornes(p.num)
    local r, g, b = CouleurChap(ch.couleur)
    local y = LIV.MARGE_HAUT + 40
    Op(p, { k = "txt", x = X0, y = y, s = "Chapitre " .. LIV.Romain(idx), f = "ArkLivre_Chap", c = Color(r, g, b) })
    y = y + 70
    local mots = Mots({ { string.upper(ch.titre or ""), false, false } }, "ArkLivre_ChapT")
    for _, l in ipairs(Lignes(mots, X1 - X0, Mesure("ArkLivre_ChapT", " "))) do
        PoserMots(p, l, X0, y, Mesure("ArkLivre_ChapT", " "), ENCRE)
        y = y + 86
    end
    y = y + 6
    Op(p, { k = "pinceau", x = X0 - 10, y = y, w = (X1 - X0) * 0.72, h = 46, c = Color(r, g, b, 235) })
    return p, y + 78
end

local function MettreEnPageChapitre(pages, idx, ch, blocs)
    local p, y = OuvrirChapitre(pages, idx, ch)
    local r, g, b = CouleurChap(ch.couleur)
    local nOl = 0
    for _, bl in ipairs(blocs) do
        local t = bl.t
        if t ~= "ol" then nOl = 0 end
        if t == "p" then
            p, y = Paragraphe(pages, p, y, bl.txt, { justifie = true })
            y = y + 16
        elseif t == "h1" then
            p, y = Place(pages, p, y + 20, 130)
            p, y = Paragraphe(pages, p, y, bl.txt, { police = "ArkLivre_H1", hauteur = 62, couleur = Color(r, g, b) })
            Op(p, { k = "pinceau", x = X0 - 6, y = y - 4, w = (X1 - X0) * 0.38, h = 20, c = Color(r, g, b, 200) })
            y = y + 30
        elseif t == "h2" then
            p, y = Place(pages, p, y + 12, 100)
            p, y = Paragraphe(pages, p, y, bl.txt, { police = "ArkLivre_H2", hauteur = 52 })
            y = y + 8
        elseif t == "li" or t == "ol" then
            local etiq
            if t == "ol" then nOl = nOl + 1 etiq = tostring(bl.n or nOl) .. "." end
            p, y = Paragraphe(pages, p, y, bl.txt, { retrait = 40, premiere = function(pp, yy)
                if etiq then
                    Op(pp, { k = "txt", x = X0 + 2, y = yy, s = etiq, f = "ArkLivre_CorpsG", c = Color(r, g, b) })
                else
                    Op(pp, { k = "puce", x = X0 + 14, y = yy + 24, c = Color(r, g, b) })
                end
            end })
            y = y + 8
        elseif t == "cite" then
            p, y = Place(pages, p, y + 6, 110)
            local y0 = y
            p, y = Paragraphe(pages, p, y, bl.txt, { police = "ArkLivre_Cite", hauteur = 55, retrait = 34, couleur = ENCRE_PALE })
            if y > y0 then Op(p, { k = "barre", x = X0 + 6, y = y0 + 6, w = 6, h = y - y0 - 4, c = Color(r, g, b, 210) }) end
            y = y + 22
        elseif t == "cadre" then
            -- mesurer d'abord, pour garder l'encadré entier sur une page
            local mots = Mots(LIV.Morceaux(bl.txt))
            local lignes = Lignes(mots, X1 - X0 - 64, Mesure("ArkLivre_Corps", " "))
            local h = 70 + #lignes * LIGNE + 24
            p, y = Place(pages, p, y + 8, h)
            Op(p, { k = "cadre", x = X0, y = y, w = X1 - X0, h = h, c = Color(r, g, b) })
            Op(p, { k = "txt", x = X0 + 32, y = y + 22, s = "À RETENIR", f = "ArkLivre_Cadre", c = Color(r, g, b) })
            local yy = y + 62
            for _, l in ipairs(lignes) do
                PoserMots(p, l, X0 + 32, yy, Mesure("ArkLivre_Corps", " "), ENCRE)
                yy = yy + LIGNE
            end
            y = y + h + 22
        elseif t == "img" or t == "video" then
            local w = X1 - X0
            -- un média de la page Cours est en 16:9 (le hub le met au format du tableau de classe)
            local h = math.floor(bl.cours and ((w - 28) * 9 / 16 + 28) or (w * 0.6))
            p, y = Place(pages, p, y + 10, h + 74)
            local o = Op(p, { k = "img", x = X0, y = y, w = w, h = h, url = bl.url, leg = bl.txt, video = t == "video" })
            if bl.url then
                p.images[#p.images + 1] = bl.url
                -- cliquer une image l'agrandit, cliquer une vidéo la lance
                p.liens[#p.liens + 1] = { x = X0, y = y, w = w, h = h, media = bl.url, leg = bl.txt }
            end
            y = y + h + 18
            if bl.txt and bl.txt ~= "" then
                Op(p, { k = "txtc", x = (X0 + X1) / 2, y = y, s = bl.txt, f = "ArkLivre_Leg", c = ENCRE_PALE })
                y = y + 40
            end
            y = y + 14
            o.ok = true
        elseif t == "sep" then
            -- un trait qui tomberait seul en haut d'une page ne sépare rien : le changement de page suffit
            if y + 66 <= Y_MAX and y > LIV.MARGE_HAUT + 40 then
                Op(p, { k = "pinceau", x = X0 + (X1 - X0) * 0.25, y = y + 6, w = (X1 - X0) * 0.5, h = 26, c = Color(r, g, b, 150) })
                y = y + 58
            end
        elseif t == "saut" then
            p = NouvellePage(pages, idx, "texte")
            X0, X1 = Bornes(p.num)
            y = LIV.MARGE_HAUT + 34
        end
    end
end

--- Le livre entier : page de titre, sommaire, chapitres. Numérotation unique pour tous.
function LIV.MettreEnPage()
    local pages = {}
    local titre = NouvellePage(pages, nil, "titre")
    -- sommaire : une page tient ~14 entrées
    local PAR_PAGE = 12
    local nToc = math.max(1, math.ceil(#Livre.chapitres / PAR_PAGE))
    local tocs = {}
    for i = 1, nToc do tocs[i] = NouvellePage(pages, nil, "sommaire") end
    local debuts = {}
    for idx, ch in ipairs(Livre.chapitres) do
        -- un chapitre s'ouvre toujours sur une page de DROITE : comme un vrai livre
        if (#pages + 1) % 2 == 0 then NouvellePage(pages, nil, "vierge") end
        debuts[idx] = #pages + 1
        MettreEnPageChapitre(pages, idx, ch, LIV.Lire(ch.texte))
    end
    -- sommaire
    for k, p in ipairs(tocs) do
        X0, X1 = Bornes(p.num)
        local y = LIV.MARGE_HAUT + 20
        if k == 1 then
            Op(p, { k = "txt", x = X0, y = y, s = "SOMMAIRE", f = "ArkLivre_TocT", c = ENCRE })
            y = y + 98
            Op(p, { k = "pinceau", x = X0 - 8, y = y - 6, w = (X1 - X0) * 0.55, h = 30, c = Color(158, 38, 34, 220) })
            y = y + 56
        end
        for idx = (k - 1) * PAR_PAGE + 1, math.min(#Livre.chapitres, k * PAR_PAGE) do
            local ch = Livre.chapitres[idx]
            local r, g, b = CouleurChap(ch.couleur)
            Op(p, { k = "txt", x = X0, y = y - 6, s = LIV.Romain(idx), f = "ArkLivre_TocN", c = Color(r, g, b) })
            local t = ch.titre or ""
            Op(p, { k = "txt", x = X0 + 74, y = y, s = t, f = "ArkLivre_Toc", c = ENCRE })
            local wt = Mesure("ArkLivre_Toc", t)
            local num = tostring(debuts[idx] or "")
            local wn = Mesure("ArkLivre_Toc", num)
            Op(p, { k = "points", x = X0 + 74 + wt + 14, x2 = X1 - wn - 14, y = y + 26 })
            Op(p, { k = "txt", x = X1 - wn, y = y, s = num, f = "ArkLivre_Toc", c = ENCRE })
            p.liens[#p.liens + 1] = { x = X0, y = y - 8, w = X1 - X0, h = 58, page = debuts[idx] }
            y = y + 72
        end
    end
    titre.debuts = debuts
    Livre.pages = pages
    Livre.debuts = debuts
    -- les rubans et l'endroit où l'on était ne doivent pas déborder d'un livre raccourci
    Livre.lecteur.position = math.Clamp(Livre.lecteur.position or 0, 0, #pages)
end

--- Aperçu de l'atelier : le chapitre `ch` mis en page seul (numéros comme s'il ouvrait le livre en page 3).
function LIV.ApercuPages(ch, idx)
    local pages = {}
    NouvellePage(pages, nil, "vierge")
    NouvellePage(pages, nil, "vierge")
    MettreEnPageChapitre(pages, idx or 1, ch, LIV.Lire(ch.texte))
    local out = {}
    for i = 3, #pages do out[#out + 1] = pages[i] end
    return out
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 2. IMAGES DU HUB (cache disque, comme les sujets d'examen)
-- ═══════════════════════════════════════════════════════════════════════════
local Images = {}   -- [url] = { mat, etat = "attente"|"ok"|"ko", essais }
file.CreateDir("ark_academy")
local function CheminImage(cle) return "ark_academy/livre_" .. util.CRC(cle) .. ".jpg" end

local Rafraichir   -- function(url) : repeint les pages qui contiennent cette image

--- Les vraies dimensions d'une image (JPEG ou PNG), lues dans son en-tête. GMod range une
--- image dans une texture aux côtés en puissances de deux : Width/Height de son matériau
--- rendent 1024 x 1024 pour un 1024 x 576, et l'image sortait écrasée dans la page.
local function Dimensions(d)
    if not d or #d < 24 then return end
    if string.sub(d, 1, 4) == "\137PNG" then
        local function U32(i) local a, b, c, e = string.byte(d, i, i + 3) return ((a * 256 + b) * 256 + c) * 256 + e end
        return U32(17), U32(21)
    end
    local i, n = 3, #d
    while i + 8 <= n do
        if string.byte(d, i) ~= 0xFF then return end
        local m = string.byte(d, i + 1)
        if m == 0xFF then
            i = i + 1                          -- octet de remplissage
        else
            local len = string.byte(d, i + 2) * 256 + string.byte(d, i + 3)
            if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
                return string.byte(d, i + 7) * 256 + string.byte(d, i + 8), string.byte(d, i + 5) * 256 + string.byte(d, i + 6)
            end
            i = i + 2 + len
        end
    end
end

--- `petit` : la vignette de 320 px (médiathèque de l'atelier), gardée à part de l'image de page.
local function ChargerImage(url, petit)
    local cle = petit and (url .. "|petit") or url
    local im = Images[cle]
    if im then return im end
    im = { etat = "attente", essais = 0 }
    Images[cle] = im
    local chemin = CheminImage(cle)
    if file.Exists(chemin, "DATA") then
        im.w, im.h = Dimensions(file.Read(chemin, "DATA"))
        im.mat = Material("data/" .. chemin, "smooth mips")
        im.etat = (im.mat and not im.mat:IsError()) and "ok" or "ko"
        return im
    end
    local function Essai()
        im.essais = im.essais + 1
        http.Fetch(LIV.Apercu(url, petit), function(corps)
            local sig = string.sub(corps or "", 1, 4)
            if sig ~= "\137PNG" and string.sub(sig, 1, 3) ~= "\255\216\255" then im.etat = "ko" return end
            file.Write(chemin, corps)
            im.w, im.h = Dimensions(corps)
            im.mat = Material("data/" .. chemin, "smooth mips")
            im.etat = (im.mat and not im.mat:IsError()) and "ok" or "ko"
            if Rafraichir and not petit then Rafraichir(url) end
        end, function()
            if im.essais < 3 then timer.Simple(1.5 * im.essais, Essai) else im.etat = "ko" end
        end)
    end
    Essai()
    return im
end
LIV.ChargerImage = ChargerImage

-- ═══════════════════════════════════════════════════════════════════════════
-- 3. PEINDRE UNE PAGE DANS SA TEXTURE
-- ═══════════════════════════════════════════════════════════════════════════
local POOL = 8
local RTs = {}            -- [i] = { rt, mat, page, version, vu }
local versionPeinte = 0   -- change quand le contenu ou le lecteur change : tout repeindre
local couverturePeinte     -- village dont la couverture est peinte (déclarée ici : LIV.ToutRepeindre l'efface)

-- 18/12 : les 11 textures du livre (8 pages, couverture, garde, aperçu ; 1000 x 1380 RGBA, environ
-- 58 Mio de mémoire vidéo) ne sont créées qu'à la première ouverture, sous les mêmes noms et
-- réglages : un joueur qui n'ouvre jamais le livre ne les paie plus.
local function CreerPages()
    if RTs[1] then return end
    for i = 1, POOL do
        local nom = "ark_livre_page_" .. i
        local rt = GetRenderTargetEx(nom, PW, PH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
        local mat = CreateMaterial(nom .. "_m", "UnlitGeneric", { ["$basetexture"] = nom, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
        mat:SetTexture("$basetexture", rt)
        RTs[i] = { rt = rt, mat = mat, page = nil, v = -1, vu = 0 }
    end
end

local function PeindreFond(num, genre)
    -- papier en tuile, à l'échelle de la page
    surface.SetMaterial(MATS_PARESSEUX.MAT_PAPIER)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRectUV(0, 0, PW, PH, 0, 0, PW / 1024, PH / 1024)
    -- bord extérieur un peu plus sombre (la tranche a pris la lumière et les doigts)
    local droite = num % 2 == 1
    surface.SetMaterial(droite and MAT_GRAD_D or MAT_GRAD_G)
    surface.SetDrawColor(120, 90, 50, 26)
    surface.DrawTexturedRect(droite and PW - 120 or 0, 0, 120, PH)
    surface.SetMaterial(MAT_GRAD_B)
    surface.SetDrawColor(120, 90, 50, 16)
    surface.DrawTexturedRect(0, PH - 90, PW, 90)
    surface.SetMaterial(MAT_GRAD_H)
    surface.DrawTexturedRect(0, 0, PW, 70)
end

local function Pinceau(x, y, w, h, c)
    surface.SetMaterial(MATS_PARESSEUX.MAT_PINCEAU)
    surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
    surface.DrawTexturedRect(x, y, w, h)
end

local function PeindreOps(page)
    for _, o in ipairs(page.ops) do
        local k = o.k
        if k == "txt" then
            draw.SimpleText(o.s, o.f, o.x, o.y, o.c)
        elseif k == "txtc" then
            draw.SimpleText(o.s, o.f, o.x, o.y, o.c, TEXT_ALIGN_CENTER)
        elseif k == "pinceau" then
            Pinceau(o.x, o.y, o.w, o.h, o.c)
        elseif k == "puce" then
            draw.RoundedBox(4, o.x - 5, o.y - 5, 10, 10, o.c)
        elseif k == "barre" then
            surface.SetDrawColor(o.c)
            surface.DrawRect(o.x, o.y, o.w, o.h)
        elseif k == "points" then
            surface.SetDrawColor(ENCRE_FINE)
            local x = o.x
            while x < o.x2 do surface.DrawRect(x, o.y, 3, 3) x = x + 12 end
        elseif k == "cadre" then
            draw.RoundedBox(10, o.x, o.y, o.w, o.h, Color(o.c.r, o.c.g, o.c.b, 22))
            surface.SetDrawColor(o.c.r, o.c.g, o.c.b, 200)
            surface.DrawRect(o.x, o.y + 10, 5, o.h - 20)
        elseif k == "img" then
            local im = o.url and ChargerImage(o.url)
            -- « photo collée » : cadre blanc, ombre, deux rubans adhésifs
            draw.RoundedBox(6, o.x + 6, o.y + 8, o.w, o.h, Color(60, 40, 20, 50))
            draw.RoundedBox(4, o.x, o.y, o.w, o.h, Color(252, 249, 240))
            local m = 14
            if im and im.etat == "ok" and im.mat then
                local tw, th = im.w or im.mat:Width(), im.h or im.mat:Height()
                local bw, bh = o.w - m * 2, o.h - m * 2
                local k2 = math.min(bw / math.max(tw, 1), bh / math.max(th, 1))
                local dw, dh = tw * k2, th * k2
                surface.SetMaterial(im.mat)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(o.x + m + (bw - dw) / 2, o.y + m + (bh - dh) / 2, dw, dh)
            else
                draw.RoundedBox(2, o.x + m, o.y + m, o.w - m * 2, o.h - m * 2, Color(232, 222, 200))
                draw.SimpleText(im and im.etat == "ko" and (o.video and "Vidéo indisponible" or "Image indisponible")
                    or (o.video and "Vidéo en chargement..." or "Image en chargement..."), "ArkLivre_Leg",
                    o.x + o.w / 2, o.y + o.h / 2, ENCRE_FINE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            if o.video then
                -- l'affiche d'une vidéo : voile, gros bouton de lecture, mention VIDÉO
                surface.SetDrawColor(20, 14, 8, 70)
                surface.DrawRect(o.x + m, o.y + m, o.w - m * 2, o.h - m * 2)
                local cx, cy, r = o.x + o.w / 2, o.y + o.h / 2, 64
                draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, Color(250, 244, 230, 235))
                draw.NoTexture()
                surface.SetDrawColor(158, 38, 34, 255)
                surface.DrawPoly({ { x = cx - 20, y = cy - 32 }, { x = cx + 34, y = cy }, { x = cx - 20, y = cy + 32 } })
                draw.RoundedBox(6, o.x + 30, o.y + 30, 124, 40, Color(158, 38, 34, 235))
                draw.SimpleText("VIDÉO", "ArkLivre_Cadre", o.x + 92, o.y + 50, Color(250, 244, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            draw.RoundedBox(2, o.x - 18, o.y - 10, 92, 30, Color(236, 224, 180, 170))
            draw.RoundedBox(2, o.x + o.w - 74, o.y - 10, 92, 30, Color(236, 224, 180, 170))
        end
    end
end

local function PeindrePageTitre(page)
    local cx = PW / 2
    local r, g, b = 52, 82, 56
    local cv = LIV.COUVERTURES[Livre.faction or ""] or LIV.COUVERTURE_DEFAUT
    r, g, b = cv[1], cv[2], cv[3]
    -- filet double, coins
    surface.SetDrawColor(r, g, b, 120)
    surface.DrawOutlinedRect(70, 80, PW - 140, PH - 160, 2)
    surface.DrawOutlinedRect(82, 92, PW - 164, PH - 184, 1)
    -- emblème en encre délavée
    surface.SetMaterial(MATS_PARESSEUX.MAT_EMBLEME)
    surface.SetDrawColor(r, g, b, 60)
    surface.DrawTexturedRect(cx - 260, 300, 520, 520)
    draw.SimpleText("MANUEL", "ArkLivre_Titre", cx, 250, ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("DE L'ACADÉMIE", "ArkLivre_Titre", cx, 350, ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    Pinceau(cx - 300, 420, 600, 50, C(158, 38, 34, 230))
    draw.SimpleText("Académie de " .. (Livre.faction or "Konoha"), "ArkLivre_Sous", cx, 880, ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local lp = LocalPlayer()
    local nom = IsValid(lp) and lp:GetNWString("CharacterName", "") or ""
    if nom == "" and IsValid(lp) then nom = lp:Nick() end
    draw.SimpleText("Remis à " .. nom, "ArkLivre_Remis", cx, 1040, ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    Pinceau(cx - 170, 1080, 340, 18, C(r, g, b, 150))
end

local function PeindreEntete(page)
    if page.genre ~= "texte" or not page.chap then return end
    local ch = Livre.chapitres[page.chap]
    if not ch then return end
    local gauche = page.num % 2 == 0
    local s = gauche and string.upper(LIV.TITRE_LIVRE) or string.upper(ch.titre or "")
    local x = gauche and LIV.MARGE_EXT or PW - LIV.MARGE_EXT
    draw.SimpleText(s, "ArkLivre_Entete", x, 58, ENCRE_FINE, gauche and TEXT_ALIGN_LEFT or TEXT_ALIGN_RIGHT)
    surface.SetDrawColor(ENCRE_FINE.r, ENCRE_FINE.g, ENCRE_FINE.b, 90)
    surface.DrawRect(LIV.MARGE_EXT, 92, PW - LIV.MARGE_EXT * 2, 1)
end

local function PeindrePied(page)
    if page.genre == "titre" or page.genre == "vierge" then return end
    local cx = PW / 2
    draw.SimpleText(tostring(page.num), "ArkLivre_Num", cx, PH - 74, ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    surface.SetDrawColor(ENCRE_FINE.r, ENCRE_FINE.g, ENCRE_FINE.b, 120)
    surface.DrawRect(cx - 70, PH - 76, 34, 1)
    surface.DrawRect(cx + 36, PH - 76, 34, 1)
end

--- Peint VRAIMENT la page dans une texture (appelé depuis PreRender seulement :
--- dans un Paint de panneau, le découpage de l'écran rognerait une page plus haute que lui).
local function Peindre(t, num)
    t.page, t.v, t.vu = num, versionPeinte, RealTime()
    local page = Livre.pages[num]
    render.PushRenderTarget(t.rt)
    render.Clear(PAPIER.r, PAPIER.g, PAPIER.b, 255, true, true)
    cam.Start2D()
        PeindreFond(num, page and page.genre)
        if page then
            if page.genre == "titre" then PeindrePageTitre(page) end
            PeindreEntete(page)
            PeindreOps(page)
            PeindrePied(page)
        end
    cam.End2D()
    render.PopRenderTarget()
end

-- texture d'aperçu de l'atelier (une page, repeinte quand le texte change)
local RT_APERCU, MAT_APERCU   -- créées au premier aperçu demandé (voir CreerPages)
local apercuDemande

--- L'atelier demande l'aperçu d'une page (objet page de LIV.ApercuPages) : peint avant l'image suivante.
function LIV.DemanderApercu(page)
    if not RT_APERCU then
        RT_APERCU = GetRenderTargetEx("ark_livre_apercu", PW, PH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
        MAT_APERCU = CreateMaterial("ark_livre_apercu_m", "UnlitGeneric", { ["$basetexture"] = "ark_livre_apercu", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
        MAT_APERCU:SetTexture("$basetexture", RT_APERCU)
    end
    apercuDemande = page
    hook.Add("PreRender", "ARK_Livre_Apercu", function()
        hook.Remove("PreRender", "ARK_Livre_Apercu")
        local pg = apercuDemande
        if not pg then return end
        render.PushRenderTarget(RT_APERCU)
        render.Clear(PAPIER.r, PAPIER.g, PAPIER.b, 255, true, true)
        cam.Start2D()
            PeindreFond(pg.num, pg.genre)
            PeindreOps(pg)
        cam.End2D()
        render.PopRenderTarget()
    end)
    return MAT_APERCU
end

local Attente = {}          -- [num] = true : pages à peindre avant la prochaine image
local VIDE = { mat = nil }  -- rien de prêt : on dessine le papier seul

--- La texture de la page `num` si elle est prête ; sinon elle est demandée pour l'image suivante.
local function TexturePage(num)
    for _, t in ipairs(RTs) do
        if t.page == num and t.v == versionPeinte then t.vu = RealTime() return t end
    end
    Attente[num] = true
    return VIDE
end

local function PeindreAttente(limite)
    local faites = 0
    for num in pairs(Attente) do
        Attente[num] = nil
        local deja
        for _, t in ipairs(RTs) do if t.page == num and t.v == versionPeinte then deja = t end end
        if not deja then
            local vieux
            for _, t in ipairs(RTs) do
                if not vieux or t.vu < vieux.vu then vieux = t end
            end
            Peindre(vieux, num)
            faites = faites + 1
            if faites >= limite then break end
        end
    end
end

function LIV.ToutRepeindre()
    for _, t in ipairs(RTs) do t.v = -1 end
    couverturePeinte = nil
end

Rafraichir = function(url)
    for _, t in ipairs(RTs) do
        local p = t.page and Livre.pages[t.page]
        if p then
            for _, u in ipairs(p.images) do
                if u == url then t.v = -1 end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 4. LE LIVRE À L'ÉCRAN
-- ═══════════════════════════════════════════════════════════════════════════
local Ecran              -- le panneau ouvert
local POLY = {}          -- sommets réutilisés de la page qui tourne
for i = 1, 4 do POLY[i] = { x = 0, y = 0, u = 0, v = 0 } end
local BANDES = 24
local XS, ZS = {}, {}

local function Geometrie(w)
    local sw, sh = ScrW(), ScrH()
    local hd = math.min(sh * 0.80, (sw * 0.84) / 2 * PH / PW)
    local wd = hd * PW / PH
    w.hd, w.wd = hd, wd
    w.cx, w.cy = sw / 2, sh * 0.47
    w.y0 = w.cy - hd / 2
end

--- Une double page = (gauche, droite) ; page 0 = garde intérieure de la couverture.
local function Double(position)
    local g = position - position % 2
    return g, g + 1
end

local function Dessiner(t, x, y, w, h, lum)
    if not t.mat then
        surface.SetMaterial(MATS_PARESSEUX.MAT_PAPIER)
        surface.SetDrawColor(lum, lum, lum, 255)
        surface.DrawTexturedRectUV(x, y, w, h, 0, 0, PW / 1024, PH / 1024)
        return
    end
    surface.SetMaterial(t.mat)
    surface.SetDrawColor(lum, lum, lum, 255)
    surface.DrawTexturedRect(x, y, w, h)
end

--- La feuille qui tourne : 24 bandes ; courbure, perspective, ombre selon l'angle.
--- sens = 1 : la page de droite passe à gauche. tex1 = recto (vu au départ), tex2 = verso.
local function Feuille(w, theta, sens, tex1, tex2)
    local hd, wd, cx, cy = w.hd, w.wd, w.cx, w.cy
    local courbe = 0.55 * math.sin(theta)
    local x, z = 0, 0
    XS[0], ZS[0] = 0, 0
    for i = 1, BANDES do
        local s = (i - 0.5) / BANDES
        local phi = theta - courbe * s * (1 - theta / math.pi) + courbe * s * (theta / math.pi) * 0.6
        x = x + math.cos(phi) / BANDES
        z = z + math.sin(phi) / BANDES
        XS[i], ZS[i] = x, z
    end
    -- ombre portée sur la page découverte
    local bord = XS[BANDES]
    local fort = math.sin(theta)
    if bord > 0 then
        surface.SetMaterial(MAT_GRAD_G)
        surface.SetDrawColor(0, 0, 0, 120 * fort)
        local xb = cx + sens * bord * wd
        if sens == 1 then surface.DrawTexturedRect(xb, w.y0, wd * 0.22 * fort, hd)
        else surface.SetMaterial(MAT_GRAD_D) surface.DrawTexturedRect(xb - wd * 0.22 * fort, w.y0, wd * 0.22 * fort, hd) end
    end
    for i = 1, BANDES do
        local xa, xb2 = XS[i - 1], XS[i]
        local za, zb = ZS[i - 1], ZS[i]
        local ka, kb = 1 + za * 0.10, 1 + zb * 0.10
        local sxa, sxb = cx + sens * xa * wd, cx + sens * xb2 * wd
        local recto = (xb2 - xa) * sens * sens > 0
        local ua, ub = (i - 1) / BANDES, i / BANDES
        local tex = recto and tex1 or tex2
        local mat = tex.mat or MATS_PARESSEUX.MAT_PAPIER
        if not recto then ua, ub = 1 - ua, 1 - ub end
        if sens == -1 then ua, ub = 1 - ua, 1 - ub end
        local pente = math.abs(xb2 - xa) * BANDES
        local lum = math.floor(255 * (0.58 + 0.42 * pente) * (recto and 1 or 0.93))
        local hA, hB = hd / 2 * ka, hd / 2 * kb
        -- quatre sommets, toujours dans le sens horaire à l'écran
        local gx, dx, gu, du, gh, dh = sxa, sxb, ua, ub, hA, hB
        if sxb < sxa then gx, dx, gu, du, gh, dh = sxb, sxa, ub, ua, hB, hA end
        POLY[1].x, POLY[1].y, POLY[1].u, POLY[1].v = gx, cy - gh, gu, 0
        POLY[2].x, POLY[2].y, POLY[2].u, POLY[2].v = dx, cy - dh, du, 0
        POLY[3].x, POLY[3].y, POLY[3].u, POLY[3].v = dx, cy + dh, du, 1
        POLY[4].x, POLY[4].y, POLY[4].u, POLY[4].v = gx, cy + gh, gu, 1
        surface.SetMaterial(mat)
        surface.SetDrawColor(lum, lum, lum, 255)
        surface.DrawPoly(POLY)
    end
end

-- ── Couverture (texture peinte une fois) ────────────────────────────────────
local RT_COUV, MAT_COUV, RT_GARDE, MAT_GARDE   -- créées à la première ouverture (voir CreerPages)
local function CreerCouverture()
    if RT_COUV then return end
    RT_COUV = GetRenderTargetEx("ark_livre_couverture", PW, PH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
    MAT_COUV = CreateMaterial("ark_livre_couverture_m", "UnlitGeneric", { ["$basetexture"] = "ark_livre_couverture", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
    MAT_COUV:SetTexture("$basetexture", RT_COUV)
    RT_GARDE = GetRenderTargetEx("ark_livre_garde", PW, PH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
    MAT_GARDE = CreateMaterial("ark_livre_garde_m", "UnlitGeneric", { ["$basetexture"] = "ark_livre_garde", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
    MAT_GARDE:SetTexture("$basetexture", RT_GARDE)
end

local function TeinteCuir()
    local cv = LIV.COUVERTURES[Livre.faction or ""] or LIV.COUVERTURE_DEFAUT
    return cv[1], cv[2], cv[3]
end

local function PeindreCouverture()
    local r, g, b = TeinteCuir()
    render.PushRenderTarget(RT_COUV)
    render.Clear(r, g, b, 255, true, true)
    cam.Start2D()
        surface.SetMaterial(MATS_PARESSEUX.MAT_CUIR)
        surface.SetDrawColor(r * 1.25, g * 1.25, b * 1.25, 255)
        surface.DrawTexturedRectUV(0, 0, PW, PH, 0, 0, PW / 900, PH / 900)
        -- usure : bords plus sombres
        surface.SetDrawColor(0, 0, 0, 110)
        surface.SetMaterial(MAT_GRAD_G) surface.DrawTexturedRect(0, 0, 140, PH)
        surface.SetMaterial(MAT_GRAD_D) surface.DrawTexturedRect(PW - 140, 0, 140, PH)
        surface.SetMaterial(MAT_GRAD_H) surface.DrawTexturedRect(0, 0, PW, 120)
        surface.SetMaterial(MAT_GRAD_B) surface.DrawTexturedRect(0, PH - 120, PW, 120)
        -- dos (charnière) à gauche : bande en relief
        surface.SetDrawColor(0, 0, 0, 90) surface.DrawRect(52, 0, 4, PH)
        surface.SetDrawColor(255, 255, 255, 18) surface.DrawRect(57, 0, 2, PH)
        -- filets dorés
        surface.SetDrawColor(OR.r, OR.g, OR.b, 210)
        surface.DrawOutlinedRect(110, 80, PW - 190, PH - 160, 3)
        surface.SetDrawColor(OR.r, OR.g, OR.b, 120)
        surface.DrawOutlinedRect(126, 96, PW - 222, PH - 192, 1)
        -- emblème doré en relief : ombre, éclat, corps
        local ex, ey, es = PW / 2 + 40 - 230, 330, 460
        surface.SetMaterial(MATS_PARESSEUX.MAT_EMBLEME)
        surface.SetDrawColor(0, 0, 0, 120) surface.DrawTexturedRect(ex + 5, ey + 7, es, es)
        surface.SetDrawColor(255, 238, 190, 200) surface.DrawTexturedRect(ex - 2, ey - 2, es, es)
        surface.SetDrawColor(OR.r, OR.g, OR.b, 255) surface.DrawTexturedRect(ex, ey, es, es)
        -- titre
        local tx = PW / 2 + 40
        draw.SimpleText("MANUEL", "ArkLivre_CouvT", tx + 3, 175 + 4, C(0, 0, 0, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("MANUEL", "ArkLivre_CouvT", tx, 175, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("DE L'ACADÉMIE", "ArkLivre_CouvS", tx, 262, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.upper(Livre.faction or "Konoha"), "ArkLivre_CouvS", tx, PH - 200, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End2D()
    render.PopRenderTarget()
    -- garde intérieure : papier marbré dans la teinte du cuir
    render.PushRenderTarget(RT_GARDE)
    render.Clear(r, g, b, 255, true, true)
    cam.Start2D()
        surface.SetMaterial(MATS_PARESSEUX.MAT_PAPIER)
        surface.SetDrawColor(math.min(255, r * 1.15), math.min(255, g * 1.15), math.min(255, b * 1.15), 255)
        surface.DrawTexturedRectUV(0, 0, PW, PH, 0, 0, PW / 700, PH / 700)
        surface.SetMaterial(MATS_PARESSEUX.MAT_EMBLEME)
        surface.SetDrawColor(OR.r, OR.g, OR.b, 18)
        for yy = 0, 4 do
            for xx = 0, 3 do
                local dec = (yy % 2) * 130
                surface.DrawTexturedRect(-60 + xx * 260 + dec, -40 + yy * 300, 150, 150)
            end
        end
    cam.End2D()
    render.PopRenderTarget()
    couverturePeinte = Livre.faction
end

-- ── Le panneau ─────────────────────────────────────────────────────────────
local PANEL = {}

function PANEL:Init()
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self:MakePopup()
    self:SetKeyboardInputEnabled(false)
    self.ouvert = RealTime()
    self.etat = "ouverture"           -- ouverture, lecture, fermeture
    self.position = Livre.lecteur.position or 0
    self.anim = nil                   -- { de, vers, sens, t0, duree }
    self.survol = {}
    self.boutons = {}
    self.touches = {}
    CreerPages()
    CreerCouverture()
    Geometrie(self)
    Son("ouvre", 0.6)
    -- les textures se peignent avant chaque image, hors du Paint ; on prépare l'entourage de la page lue
    -- une texture de rendu peut perdre son contenu (perte du peripherique graphique, autre jeu qui reclame
    -- la memoire video, changement d'ecran) : couverture repeinte a chaque ouverture, double page visible
    -- repeinte toutes les 3 s (deux pages : rien a l'echelle d'une image)
    couverturePeinte = nil
    local rafraichir = RealTime() + 3
    hook.Add("PreRender", "ARK_Livre_Peindre", function()
        if not IsValid(Ecran) then hook.Remove("PreRender", "ARK_Livre_Peindre") return end
        if couverturePeinte ~= Livre.faction then PeindreCouverture() end
        local g = Ecran.position - Ecran.position % 2
        if RealTime() > rafraichir and not Ecran.anim and not Ecran.tire then
            rafraichir = RealTime() + 3
            for _, t in ipairs(RTs) do
                if (t.page == g or t.page == g + 1) and t.v == versionPeinte then Peindre(t, t.page) end
            end
        end
        for _, n in ipairs({ g, g + 1, g + 2, g + 3, g - 2, g - 1 }) do
            if n >= 1 and n <= #Livre.pages then TexturePage(n) end
        end
        PeindreAttente(3)
    end)
    self:Textes()
end

--- Les textes de la barre du bas : refaits à chaque changement de page, jamais par image.
function PANEL:Textes()
    local g, d = Double(self.position)
    local n = #Livre.pages
    if g <= 0 then self.txtPage = "Couverture  ·  " .. n .. " pages"
    elseif d > n then self.txtPage = "Page " .. g .. " / " .. n
    else self.txtPage = "Pages " .. g .. " – " .. d .. "  /  " .. n end
    local ch = Livre.pages[d] and Livre.pages[d].chap or (Livre.pages[g] and Livre.pages[g].chap)
    self.noteIci = Livre.lecteur.notes[tostring(d)] ~= nil
    self.txtChap = ch and Livre.chapitres[ch] and ("Chapitre " .. LIV.Romain(ch) .. "  ·  " .. Livre.chapitres[ch].titre) or LIV.TITRE_LIVRE
end

function PANEL:Aller(page, rapide)
    page = math.Clamp(math.floor(page), 0, #Livre.pages)
    local cible = page - page % 2
    local cur = self.position - self.position % 2
    if cible == cur or self.etat ~= "lecture" then return end
    if self.anim then
        -- on termine tout de suite l'animation en cours, puis on enchaîne
        self.position = self.anim.vers
        cur = self.position - self.position % 2
        self.anim = nil
        if cible == cur then return end
    end
    self.anim = { de = cur, vers = cible, sens = cible > cur and 1 or -1, t0 = RealTime(), duree = rapide and 0.42 or 0.62 }
    Son("page")
end

function PANEL:Fermer()
    if self.etat == "fermeture" then return end
    self.etat = "fermeture"
    self.fermeT0 = RealTime()
    Livre.lecteur.position = self.position
    LIV.SauverLecteur()
    Son("ferme", 0.55)
end

function PANEL:Close() self:Fermer() end

function PANEL:OnRemove()
    if Ecran == self then Ecran = nil end
    if IsValid(LIV.Visionneuse) then LIV.Visionneuse:Remove() end
end

--- Le lien (sommaire) ou le média sous la souris, sur la double page ouverte.
function PANEL:LienSous(mx, my)
    if self.etat ~= "lecture" or self.anim or self.tire then return end
    local g, d = Double(self.position)
    local k = self.wd / PW
    for i = 1, 2 do
        local num = i == 1 and g or d
        local p = Livre.pages[num]
        if p and #p.liens > 0 then
            local px = num % 2 == 1 and self.cx or self.cx - self.wd
            for _, l in ipairs(p.liens) do
                if mx >= px + l.x * k and mx <= px + (l.x + l.w) * k and my >= self.y0 + l.y * k and my <= self.y0 + (l.y + l.h) * k then
                    return l
                end
            end
        end
    end
end

--- La main au survol de ce qui se clique dans la page (calculé au mouvement, jamais par image).
function PANEL:OnCursorMoved(mx, my)
    local main = self:LienSous(mx, my) ~= nil
    if main ~= self.main then
        self.main = main
        self:SetCursor(main and "hand" or "arrow")
    end
end

-- ── Entrées ────────────────────────────────────────────────────────────────
local function Dans(mx, my, b) return b and mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h end

function PANEL:OnMousePressed(code)
    local mx, my = self:CursorPos()
    if code ~= MOUSE_LEFT then
        if code == MOUSE_RIGHT then self:Aller(self.position - 2) end
        return
    end
    for _, b in ipairs(self.boutons) do
        if b.actif ~= false and Dans(mx, my, b) then b.fn(self) return end
    end
    if self.etat ~= "lecture" then return end
    -- liens du sommaire et médias (dans la page, convertis en coordonnées écran)
    local g, d = Double(self.position)
    local l = self:LienSous(mx, my)
    if l then
        if l.media then LIV.Visionner(l.media, l.leg) else self:Aller(l.page, true) end
        return
    end
    -- saisir un coin de page pour la tourner à la main
    local bordD = self.cx + self.wd
    local bordG = self.cx - self.wd
    if my > self.y0 and my < self.y0 + self.hd then
        if mx > bordD - self.wd * 0.22 and mx < bordD + 10 and d <= #Livre.pages then
            self.tire = { sens = 1, de = g, vers = g + 2 }
        elseif mx < bordG + self.wd * 0.22 and mx > bordG - 10 and g > 0 then
            self.tire = { sens = -1, de = g, vers = g - 2 }
        end
        if self.tire then self.tire.depart = mx Son("page", 0.35) end
    end
end

function PANEL:OnMouseReleased(code)
    if code ~= MOUSE_LEFT or not self.tire then return end
    local t = self.tire
    self.tire = nil
    local theta = t.theta or 0
    if theta > math.pi * 0.42 then
        -- relâchée au-delà du milieu : elle finit de tourner
        self.anim = { de = t.de, vers = t.vers, sens = t.sens, t0 = RealTime() - 0.62 * (theta / math.pi), duree = 0.62 }
    else
        self.anim = { de = t.de, vers = t.de, vise = t.vers, sens = t.sens, retour = theta, t0 = RealTime(), duree = 0.25 }
    end
end

function PANEL:OnMouseWheeled(delta)
    if self.etat ~= "lecture" then return end
    self:Aller(self.position + (delta < 0 and 2 or -2))
end

local TOUCHES = { KEY_LEFT, KEY_RIGHT, KEY_ESCAPE, KEY_A, KEY_D }
function PANEL:Think()
    -- l'atelier de rédaction a la main : ses touches ne tournent pas les pages du livre derrière
    local bloc = LIV.PanneauBloc and LIV.PanneauBloc()
    if IsValid(LIV.AtelierOuvert) or IsValid(LIV.Visionneuse) or (IsValid(bloc) and bloc.mode == "ecriture") then
        for _, k in ipairs(TOUCHES) do self.touches[k] = input.IsKeyDown(k) end
        if gui.IsGameUIVisible() then gui.HideGameUI() end
        return
    end
    -- touches (le clavier reste au jeu : on lit les touches sans le capturer)
    for _, k in ipairs(TOUCHES) do
        local bas = input.IsKeyDown(k)
        if bas and not self.touches[k] then
            if k == KEY_ESCAPE then self:Fermer()
            elseif k == KEY_LEFT or k == KEY_A then self:Aller(self.position - 2)
            else self:Aller(self.position + 2) end
        end
        self.touches[k] = bas
    end
    if gui.IsGameUIVisible() and self.etat ~= "fermeture" then gui.HideGameUI() self:Fermer() end
    if self.tire then
        local mx = self:CursorPos()
        local x = (mx - self.cx) / self.wd * self.tire.sens
        self.tire.theta = math.acos(math.Clamp(x, -1, 1))
    end
end

-- ── Dessin ─────────────────────────────────────────────────────────────────
-- actions des boutons, créées une fois (le Paint n'alloue rien)
local ACT = {
    sommaire = function(p) p:Aller(2, true) end,
    marque   = function(p) p:BasculerRuban() end,
    note     = function(p) p:EditerNote() end,
    fermer   = function(p) p:Fermer() end,
    rediger  = function(p) if LIV.OuvrirAtelier then LIV.OuvrirAtelier(p) end end,
    montrer  = function(p) p:Montrer() end,
    bloc     = function() if LIV.OuvrirBloc then LIV.OuvrirBloc() end end,
}
local OPT_DROITE = { droite = true }
local OPT_DROITE_GRAS = { droite = true, gras = true }
local TRI_RUBAN = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local TRI_OMBRE = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local TRI_COIN  = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Tri(t, x1, y1, x2, y2, x3, y3)
    t[1].x, t[1].y, t[2].x, t[2].y, t[3].x, t[3].y = x1, y1, x2, y2, x3, y3
    return t
end
local NotesLignes = {}   -- [texte] = { l1, l2 } : découpe faite une fois par note
local function LignesNote(txt)
    local c = NotesLignes[txt]
    if not c then
        local l = string.Explode("\n", txt)
        c = { string.sub(l[1] or "", 1, 22), l[2] and string.sub(l[2], 1, 22) or nil }
        NotesLignes[txt] = c
    end
    return c
end

local function Bouton(self, id, x, y, texte, fn, opts)
    surface.SetFont(opts and opts.gras and "ArkLivre_UIB" or "ArkLivre_UI")
    local tw, th = surface.GetTextSize(texte)
    local b = self.boutons[id]
    if not b then b = { fn = fn } self.boutons[id] = b self.boutons[#self.boutons + 1] = b end
    local pad = S(14)
    b.w, b.h = tw + pad * 2, th + S(14)
    b.x = (opts and opts.droite) and (x - b.w) or ((opts and opts.centre) and (x - b.w / 2) or x)
    b.y = y
    b.fn = fn
    b.actif = not (opts and opts.inactif)
    local mx, my = self:CursorPos()
    local survol = b.actif and Dans(mx, my, b)
    b.s = Lerp(FrameTime() * 14, b.s or 0, survol and 1 or 0)
    local a = b.actif and 255 or 90
    draw.SimpleText(texte, opts and opts.gras and "ArkLivre_UIB" or "ArkLivre_UI", b.x + pad, b.y + S(7), C(244, 234, 214, a))
    if b.s > 0.01 then
        Pinceau(b.x + pad - S(6), b.y + b.h - S(10), (tw + S(12)) * b.s, S(9), C(214, 176, 98, 230 * b.s))
    end
    return b
end

local T_GARDE, T_COUV = { mat = nil }, { mat = nil }   -- remplis à la première peinture (matériaux créés plus haut)
local W_FEUILLE, W_COUV = {}, {}
function PANEL:Paint(sw, sh)
    T_GARDE.mat, T_COUV.mat = MAT_GARDE, MAT_COUV
    local t = RealTime()
    local o = math.Clamp((t - self.ouvert) / 0.25, 0, 1)
    local fin = self.etat == "fermeture" and math.Clamp((t - self.fermeT0) / 0.42, 0, 1) or 0
    if self.etat == "fermeture" and fin >= 1 then self:Remove() return end
    -- le moteur mélange les interfaces en espace linéaire : un noir à 205 n'assombrit l'image que de moitié
    local voile = 236 * o * (1 - fin)
    surface.SetDrawColor(8, 6, 4, voile)
    surface.DrawRect(0, 0, sw, sh)

    local hd, wd, cx, y0 = self.hd, self.wd, self.cx, self.y0
    -- entrée : le livre monte et grandit un peu ; sortie : il redescend
    local monte = (1 - Sortie(o)) * S(40) + Lisse(fin) * S(60)
    local alpha = (1 - fin)
    if alpha <= 0 then return end
    local yy = y0 + monte
    self.yAff = yy

    -- couverture (cuir) derrière les pages
    local pad = hd * 0.022
    local r, g, b = TeinteCuir()
    local ouvrir = 0
    if self.etat == "ouverture" then
        ouvrir = Lisse((t - self.ouvert - 0.18) / 0.75)
        if ouvrir >= 1 then self.etat = "lecture" end
    elseif self.etat == "fermeture" then
        ouvrir = 1 - Lisse(fin * 1.6)
    else
        ouvrir = 1
    end
    -- ombre portée du livre
    local gOmbre = (wd + pad) * math.Clamp(ouvrir * 2 - 1, 0, 1)
    draw.RoundedBox(S(18), cx - gOmbre - S(4), yy - pad + S(24), gOmbre + wd + pad + S(18), hd + pad * 2 + S(10), C(0, 0, 0, 205 * alpha))
    -- plat arrière (sous la page de droite) et plat avant ouvert (sous la gauche)
    surface.SetMaterial(MATS_PARESSEUX.MAT_CUIR)
    surface.SetDrawColor(r, g, b, 255 * alpha)
    surface.DrawTexturedRectUV(cx, yy - pad, wd + pad, hd + pad * 2, 0, 0, 1.2, 1.8)
    if ouvrir > 0.5 then surface.DrawTexturedRectUV(cx - wd - pad, yy - pad, wd + pad, hd + pad * 2, 0, 0, 1.2, 1.8) end
    -- tranche des pages (épaisseur selon l'avancement)
    local n = math.max(#Livre.pages, 1)
    local avance = math.Clamp(self.position / n, 0, 1)
    local epD = math.floor(S(9) * (1 - avance)) + 1
    local epG = math.floor(S(9) * avance) + 1
    for i = epD, 1, -1 do
        local l = 225 - i * 6
        surface.SetDrawColor(l, l - 10, l - 34, 255 * alpha)
        surface.DrawRect(cx, yy + i, wd + i, hd)
    end
    if ouvrir > 0.5 then
        for i = epG, 1, -1 do
            local l = 225 - i * 6
            surface.SetDrawColor(l, l - 10, l - 34, 255 * alpha)
            surface.DrawRect(cx - wd - i, yy + i, wd + i, hd)
        end
    end

    local pg, pd = Double(self.position)
    local A = self.anim
    local theta, sens, texRecto, texVerso
    if A then
        local u = (t - A.t0) / A.duree
        if A.retour then
            theta = A.retour * (1 - Lisse(u))
        else
            theta = math.pi * Lisse(u)
        end
        sens = A.sens
        if u >= 1 then
            self.position = A.vers
            self.anim = nil
            theta = nil
            self:Textes()
            LIV.SauverLecteurPlusTard(self.position)
            pg, pd = Double(self.position)
        end
    end
    if self.tire and self.tire.theta then theta, sens, A = self.tire.theta, self.tire.sens, self.tire end

    -- pages dessous (ce qui est révélé pendant que la feuille tourne)
    local cible = A and (A.vise or A.vers) or self.position
    local tg, td = Double(cible)
    local gauche = (theta and sens == -1) and tg or pg     -- en reculant, la gauche est déjà la cible
    local droite = (theta and sens == 1) and td or pd      -- en avançant, la droite est déjà la cible
    if theta and sens == 1 then gauche = pg end
    if theta and sens == -1 then droite = pd end
    local k = wd / PW
    self.k = k
    -- page de gauche
    if ouvrir > 0.5 then
        if gauche <= 0 then
            surface.SetMaterial(MAT_GARDE) surface.SetDrawColor(255, 255, 255, 255 * alpha) surface.DrawTexturedRect(cx - wd, yy, wd, hd)
        else
            Dessiner(TexturePage(gauche), cx - wd, yy, wd, hd, 255)
        end
    end
    -- page de droite
    if droite > #Livre.pages then
        surface.SetMaterial(MAT_GARDE) surface.SetDrawColor(255, 255, 255, 255 * alpha) surface.DrawTexturedRect(cx, yy, wd, hd)
    else
        Dessiner(TexturePage(droite), cx, yy, wd, hd, 255)
    end
    -- creux de la reliure : ombre douce des deux côtés du dos
    surface.SetMaterial(MAT_GRAD_D)
    surface.SetDrawColor(30, 18, 8, 120 * alpha)
    surface.DrawTexturedRect(cx - wd * 0.12, yy, wd * 0.12, hd)
    surface.SetMaterial(MAT_GRAD_G)
    surface.DrawTexturedRect(cx, yy, wd * 0.10, hd)
    surface.SetDrawColor(20, 12, 6, 160 * alpha)
    surface.DrawRect(cx - 1, yy, 2, hd)

    -- la feuille qui tourne
    if theta and theta > 0.001 then
        self.yy = yy
        local rec, ver
        if sens == 1 then
            rec = (pd > #Livre.pages) and T_GARDE or TexturePage(pd)
            ver = TexturePage(tg)
        else
            rec = (pg <= 0) and T_GARDE or TexturePage(pg)
            ver = (td > #Livre.pages) and T_GARDE or TexturePage(td)
        end
        local w = W_FEUILLE
        w.hd, w.wd, w.cx, w.cy, w.y0 = hd, wd, cx, yy + hd / 2, yy
        Feuille(w, theta, sens, rec, ver)
    end

    -- la couverture qui s'ouvre / se ferme (même mécanique que les pages)
    if ouvrir < 1 then
        local w = W_COUV
        w.hd, w.wd, w.cx, w.cy, w.y0 = hd + pad * 2, wd + pad, cx, yy + hd / 2, yy - pad
        Feuille(w, math.pi * ouvrir, 1, T_COUV, T_GARDE)
    end

    if self.etat ~= "lecture" then return end

    -- onglets de soie : chapitres pas encore atteints à droite, déjà passés à gauche
    local nb = #Livre.chapitres
    if nb > 0 then
        local hOng = math.min(S(46), (hd * 0.86) / nb - S(4))
        local mx, my = self:CursorPos()
        for i, ch in ipairs(Livre.chapitres) do
            local debut = Livre.debuts[i] or 0
            local aDroite = debut > pd
            local cr, cg, cb = CouleurChap(ch.couleur)
            local oy = yy + hd * 0.07 + (i - 1) * (hOng + S(4))
            local bt = self.boutons["ong" .. i]
            if not bt then
                bt = { fn = function(p) p:Aller(Livre.debuts[i] or 0, true) end }
                self.boutons["ong" .. i] = bt
                self.boutons[#self.boutons + 1] = bt
            end
            local sort = S(26) + (bt.s or 0) * S(10)
            bt.w, bt.h, bt.y = sort, hOng, oy
            bt.x = aDroite and (cx + wd + epD) or (cx - wd - epG - sort)
            local survol = Dans(mx, my, bt)
            bt.s = Lerp(FrameTime() * 12, bt.s or 0, survol and 1 or 0)
            draw.RoundedBoxEx(S(5), bt.x, oy, sort, hOng, C(cr * 0.85, cg * 0.85, cb * 0.85, 255), not aDroite, aDroite, not aDroite, aDroite)
            surface.SetDrawColor(255, 255, 255, 30)
            surface.DrawRect(bt.x, oy, sort, S(2))
            draw.SimpleText(LIV.Romain(i), "ArkLivre_Onglet", bt.x + sort / 2 + (aDroite and S(3) or -S(3)), oy + hOng / 2, C(255, 246, 230, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if survol then
                surface.SetFont("ArkLivre_UIB")
                local tw = surface.GetTextSize(ch.titre)
                local bx = aDroite and (bt.x + sort + S(8)) or (bt.x - tw - S(28))
                draw.RoundedBox(S(6), bx, oy + hOng / 2 - S(15), tw + S(20), S(30), C(24, 18, 12, 235))
                draw.SimpleText(ch.titre, "ArkLivre_UIB", bx + S(10), oy + hOng / 2, C(244, 234, 214), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- rubans du lecteur : pendent sous le livre, près du dos ; posés sur la page marquée
    for i, m in ipairs(Livre.lecteur.marques) do
        local cr, cg, cb = CouleurChap(m.c)
        local mg = Double(m.p)
        local x = cx - S(70) + (i - 1) * S(22)
        if mg == pg then
            -- sur la double page : il traverse la page
            local px = (m.p % 2 == 1) and (cx + wd * 0.78) or (cx - wd * 0.22)
            surface.SetDrawColor(cr, cg, cb, 235)
            surface.DrawRect(px, yy - S(6), S(16), hd + S(40))
            surface.SetDrawColor(0, 0, 0, 40)
            surface.DrawRect(px + S(14), yy - S(6), S(2), hd + S(40))
        else
            local bt = self.boutons["rub" .. i]
            if not bt then
                bt = { fn = function(p)
                    local mm = Livre.lecteur.marques[i]
                    if mm then p:Aller(mm.p, true) Son("ruban") end
                end }
                self.boutons["rub" .. i] = bt
                self.boutons[#self.boutons + 1] = bt
            end
            bt.x, bt.y, bt.w, bt.h = x, yy + hd + S(4), S(16), S(64)
            surface.SetDrawColor(cr, cg, cb, 245)
            surface.DrawRect(x, yy + hd + S(2), S(16), S(54))
            draw.NoTexture()
            surface.DrawPoly(Tri(TRI_RUBAN, x, yy + hd + S(56), x + S(8), yy + hd + S(46), x + S(16), yy + hd + S(56)))
        end
    end

    -- notes du lecteur : petit papier jaune au coin de la page
    for _, num in ipairs({ pg, pd }) do
        local note = Livre.lecteur.notes[tostring(num)]
        if note and num >= 1 and num <= #Livre.pages then
            local nx = (num % 2 == 1) and (cx + wd - S(150)) or (cx - wd + S(24))
            local ny = yy + S(26)
            draw.RoundedBox(S(3), nx + S(3), ny + S(4), S(126), S(92), C(0, 0, 0, 50))
            draw.RoundedBox(S(3), nx, ny, S(126), S(92), C(250, 226, 130, 245))
            local lignes = LignesNote(note)
            draw.SimpleText(lignes[1], "ArkLivre_Note", nx + S(10), ny + S(10), C(70, 52, 20))
            if lignes[2] then draw.SimpleText(lignes[2], "ArkLivre_Note", nx + S(10), ny + S(38), C(70, 52, 20)) end
        end
    end

    -- barre du bas
    local by = yy + hd + S(30)
    draw.SimpleText(self.txtChap or "", "ArkLivre_UIN", cx, by - S(2), C(244, 230, 200, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(self.txtPage or "", "ArkLivre_UI", cx, by + S(38), C(220, 205, 180, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    local bx = cx - wd
    Bouton(self, "sommaire", bx, by, "Sommaire", ACT.sommaire)
    local marque = false
    for _, m in ipairs(Livre.lecteur.marques) do if Double(m.p) == pg then marque = true end end
    Bouton(self, "marque", bx + S(130), by, marque and "Retirer le ruban" or "Marque-page", ACT.marque)
    Bouton(self, "note", bx, by + S(40), self.noteIci and "Modifier ma note" or "Ajouter une note", ACT.note)
    Bouton(self, "bloc", bx + S(215), by + S(40), "Bloc-notes", ACT.bloc)
    local dx = cx + wd
    Bouton(self, "fermer", dx, by, "Fermer", ACT.fermer, OPT_DROITE)
    if Livre.editeur then Bouton(self, "rediger", dx, by + S(40), "Rédiger", ACT.rediger, OPT_DROITE_GRAS) end
    if Livre.prof then Bouton(self, "montrer", dx - S(110), by, "Montrer à la classe", ACT.montrer, OPT_DROITE) end

    -- coin qui se soulève au survol (invite à tourner)
    local mx, my = self:CursorPos()
    local coin = (mx > cx + wd * 0.80 and mx < cx + wd and my > yy + hd * 0.80 and my < yy + hd and pd < #Livre.pages and not theta) and 1 or 0
    self.coin = Lerp(FrameTime() * 10, self.coin or 0, coin)
    if self.coin > 0.02 then
        local c = S(46) * self.coin
        draw.NoTexture()
        surface.SetDrawColor(0, 0, 0, 60 * self.coin)
        surface.DrawPoly(Tri(TRI_OMBRE, cx + wd - c, yy + hd, cx + wd, yy + hd - c, cx + wd, yy + hd))
        surface.SetDrawColor(232, 220, 194, 255)
        surface.DrawPoly(Tri(TRI_COIN, cx + wd - c, yy + hd, cx + wd - c * 0.15, yy + hd - c * 0.15, cx + wd, yy + hd - c))
    end
end

-- ── Rubans, notes, classe ──────────────────────────────────────────────────
function PANEL:BasculerRuban()
    local pg = Double(self.position)
    local marques = Livre.lecteur.marques
    for i, m in ipairs(marques) do
        if Double(m.p) == pg then table.remove(marques, i) Son("ruban") LIV.SauverLecteurPlusTard(self.position) return end
    end
    if #marques >= LIV.MARQUES_MAX then table.remove(marques, 1) end
    local libre = 1
    local prises = {}
    for _, m in ipairs(marques) do prises[m.c] = true end
    for c = 1, #LIV.COULEURS do if not prises[c] then libre = c break end end
    marques[#marques + 1] = { p = math.max(1, pg), c = libre }
    Son("ruban")
    LIV.SauverLecteurPlusTard(self.position)
end

function PANEL:EditerNote()
    local _, pd = Double(self.position)
    if pd > #Livre.pages then pd = pd - 1 end
    if pd < 1 then return end
    local cle = tostring(pd)
    local f = vgui.Create("DFrame")
    f:SetSize(S(420), S(300))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f.Paint = function(_, w, h)
        draw.RoundedBox(S(6), S(4), S(6), w - S(4), h - S(4), C(0, 0, 0, 90))
        draw.RoundedBox(S(6), 0, 0, w - S(4), h - S(6), C(250, 228, 140, 252))
        draw.SimpleText("Ma note · page " .. pd, "ArkLivre_Note", S(16), S(12), C(70, 52, 20))
    end
    local e = vgui.Create("DTextEntry", f)
    e:SetMultiline(true)
    e:SetFont("ArkLivre_Note")
    e:SetValue(Livre.lecteur.notes[cle] or "")
    e:SetPos(S(14), S(50))
    e:SetSize(S(392) - S(4), S(180))
    e:SetPaintBackground(false)
    e:SetTextColor(Color(60, 44, 16))
    e:RequestFocus()
    local function Fin(garder)
        if garder then
            local v = string.sub(string.Trim(e:GetValue() or ""), 1, LIV.NOTE_MAX)
            Livre.lecteur.notes[cle] = v ~= "" and v or nil
            Son("plume")
            LIV.SauverLecteurPlusTard(self.position)
        end
        f:Remove()
    end
    local ok = vgui.Create("DButton", f)
    ok:SetText("") ok:SetPos(S(210), S(244)) ok:SetSize(S(190), S(40))
    ok.DoClick = function() Fin(true) end
    ok.Paint = function(_, w, h) draw.SimpleText("Garder la note", "ArkLivre_UIB", w / 2, h / 2, C(70, 52, 20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    local no = vgui.Create("DButton", f)
    no:SetText("") no:SetPos(S(14), S(244)) no:SetSize(S(150), S(40))
    no.DoClick = function() Fin(false) end
    no.Paint = function(_, w, h) draw.SimpleText("Annuler", "ArkLivre_UI", w / 2, h / 2, C(110, 86, 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
end

function PANEL:Montrer()
    local pg, pd = Double(self.position)
    local page = pd <= #Livre.pages and pd or pg
    net.Start(NET.Montrer)
        net.WriteUInt(math.Clamp(page, 0, 4000), 12)
    net.SendToServer()
end

--- L'atelier de rédaction s'ouvre par-dessus : le livre derrière s'efface dans l'ombre.
function PANEL:PaintOver(w, h)
    local ouvert = IsValid(LIV.AtelierOuvert)
    self.ombreAtelier = math.Approach(self.ombreAtelier or 0, ouvert and 1 or 0, FrameTime() * 5)
    if self.ombreAtelier <= 0 then return end
    surface.SetDrawColor(8, 6, 4, 225 * self.ombreAtelier)
    surface.DrawRect(0, 0, w, h)
end

vgui.Register("ArkLivre", PANEL, "EditablePanel")

-- ═══════════════════════════════════════════════════════════════════════════
-- 4 bis. LA VISIONNEUSE : une image agrandie, une vidéo lue, par-dessus le livre
-- ═══════════════════════════════════════════════════════════════════════════
-- La page est une texture peinte une fois : une vidéo ne peut pas y jouer, et un schéma
-- dense s'y lit mal. Un clic l'ouvre en grand dans le navigateur du jeu, qui lit le
-- fichier ORIGINAL du hub (pas l'aperçu réduit). Échap ou un clic hors du cadre rend le livre.
local function SansGuillemets(u) return (tostring(u or ""):gsub("[\"'<>&\\]", "")) end

local function PageVisionneuse(url, video)
    local src = SansGuillemets(url)
    local fond = "html,body{margin:0;padding:0;background:#0b0907;overflow:hidden;height:100%}"
    if not video then
        return [==[<!DOCTYPE html><html><head><meta charset="utf-8"><style>]==] .. fond ..
            [==[img{width:100%;height:100%;object-fit:contain}</style></head><body><img src="]==] .. src .. [==[" alt=""></body></html>]==]
    end
    local B = ARK_ACADEMY.Board
    local vol = (B and B.Volume) and B.Volume() or 0.35
    -- Chromium ne démarre une vidéo sonore qu'après un geste : on part muet, puis le son
    -- revient dès que la lecture est engagée (même contournement que le tableau de classe).
    return [==[<!DOCTYPE html><html><head><meta charset="utf-8"><style>]==] .. fond ..
        [==[video{width:100%;height:100%;object-fit:contain;background:#000}</style></head>
<body><video id="v" src="]==] .. src .. [==[" autoplay muted playsinline controls controlslist="nodownload"></video>
<script>(function(){
  var v = document.getElementById('v');
  function go(){ var p = v.play(); if (p && p.catch) p.catch(function(){ setTimeout(go, 400); }); }
  v.addEventListener('playing', function(){ v.muted = false; v.volume = ]==] .. string.format("%.2f", vol) .. [==[; }, { once: true });
  v.addEventListener('error', function(){ setTimeout(function(){ try { v.load(); } catch(e){} go(); }, 1500); });
  go();
})();</script></body></html>]==]
end

local VIS = {}

function VIS:Init()
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self:MakePopup()
    self:SetKeyboardInputEnabled(false)
    self.t0 = RealTime()
    self.echap = input.IsKeyDown(KEY_ESCAPE)
    local sw, sh = ScrW(), ScrH()
    local w = math.floor(math.min(sw - S(200), (sh - S(230)) * 16 / 9))
    local h = math.floor(w * 9 / 16)
    self.fx, self.fy, self.fw, self.fh = math.floor((sw - w) / 2), math.floor((sh - h) / 2 + S(16)), w, h
    self.fermer = { x = 0, y = 0, w = 0, h = 0 }
end

function VIS:Montrer(url, leg)
    local _, genre = LIV.MediaCours(url)
    self.video = genre == "video"
    self.leg = (leg and leg ~= "") and leg or (self.video and "Vidéo" or "Image")
    self.html = vgui.Create("DHTML", self)
    self.html:SetPos(self.fx, self.fy)
    self.html:SetSize(self.fw, self.fh)
    self.html:SetAllowLua(false)
    self.html:SetHTML(PageVisionneuse(url, self.video))
    Son(self.video and "ruban" or "page", 0.4)
end

function VIS:Fermer()
    if self.fin then return end
    self.fin = RealTime()
    if IsValid(self.html) then self.html:Remove() end   -- coupe la vidéo tout de suite
end

function VIS:OnMousePressed(code)
    if code ~= MOUSE_LEFT then return end
    local mx, my = self:CursorPos()
    local f = self.fermer
    local horsCadre = mx < self.fx or mx > self.fx + self.fw or my < self.fy - S(70) or my > self.fy + self.fh + S(50)
    if horsCadre or (mx >= f.x and mx <= f.x + f.w and my >= f.y and my <= f.y + f.h) then self:Fermer() end
end

function VIS:Think()
    if self.fin and RealTime() - self.fin > 0.22 then self:Remove() return end
    local e = input.IsKeyDown(KEY_ESCAPE)
    if e and not self.echap then self:Fermer() end
    self.echap = e
    if gui.IsGameUIVisible() then gui.HideGameUI() end
end

function VIS:Paint(w, h)
    local o = math.Clamp((RealTime() - self.t0) / 0.2, 0, 1)
    if self.fin then o = o * (1 - math.Clamp((RealTime() - self.fin) / 0.2, 0, 1)) end
    surface.SetDrawColor(8, 6, 4, 238 * o)
    surface.DrawRect(0, 0, w, h)
    local fx, fy, fw, fh = self.fx, self.fy, self.fw, self.fh
    draw.RoundedBox(S(10), fx - S(10), fy - S(10), fw + S(20), fh + S(20), C(214, 176, 98, 60 * o))
    draw.RoundedBox(S(6), fx - S(3), fy - S(3), fw + S(6), fh + S(6), C(16, 12, 9, 255 * o))
    draw.SimpleText(self.video and "Chargement de la vidéo..." or "Chargement de l'image...", "ArkLivre_UI",
        fx + fw / 2, fy + fh / 2, C(214, 176, 98, 160 * o), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.leg, "ArkLivre_UIN", fx, fy - S(22), C(244, 234, 214, 255 * o), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    -- fermer : en haut à droite du cadre, souligné au pinceau au survol
    surface.SetFont("ArkLivre_UIB")
    local tw, th = surface.GetTextSize("Fermer")
    local f = self.fermer
    f.w, f.h = tw + S(20), th + S(12)
    f.x, f.y = fx + fw - f.w, fy - S(22) - f.h + S(6)
    local mx, my = self:CursorPos()
    local survol = mx >= f.x and mx <= f.x + f.w and my >= f.y and my <= f.y + f.h
    self.s = Lerp(FrameTime() * 14, self.s or 0, survol and 1 or 0)
    draw.SimpleText("Fermer", "ArkLivre_UIB", f.x + S(10), f.y + S(6), C(244, 234, 214, 255 * o))
    if self.s > 0.01 then Pinceau(f.x + S(4), f.y + f.h - S(8), (tw + S(12)) * self.s, S(9), C(214, 176, 98, 230 * self.s * o)) end
    draw.SimpleText("Échap ou clic hors du cadre pour revenir au livre", "ArkLivre_UI", fx + fw / 2, fy + fh + S(22),
        C(244, 234, 214, 120 * o), TEXT_ALIGN_CENTER)
end

vgui.Register("ArkLivreVisionneuse", VIS, "EditablePanel")

--- Ouvre une image en grand, ou lance une vidéo, d'une page du livre.
function LIV.Visionner(url, leg)
    if not LIV.ImageOK(url) then return end
    if IsValid(LIV.Visionneuse) then LIV.Visionneuse:Remove() end
    local v = vgui.Create("ArkLivreVisionneuse")
    v:Montrer(url, leg)
    LIV.Visionneuse = v
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 5. RÉSEAU ET ENREGISTREMENT DU LECTEUR
-- ═══════════════════════════════════════════════════════════════════════════
local pageApresOuverture

function LIV.SauverLecteur()
    local json = util.TableToJSON(Livre.lecteur) or "{}"
    local blob = util.Compress(json) or ""
    if #blob == 0 or #blob > 24000 then return end
    net.Start(NET.Lecteur)
        net.WriteUInt(#blob, 16)
        net.WriteData(blob, #blob)
    net.SendToServer()
end

function LIV.SauverLecteurPlusTard(position)
    Livre.lecteur.position = position or Livre.lecteur.position
    timer.Create("ARK_Livre_Sauver", 2, 1, LIV.SauverLecteur)
end

function LIV.Ouvrir()
    net.Start(NET.Ouvrir)
        net.WriteString(Livre.version or "")
    net.SendToServer()
end

local function Afficher(page)
    if IsValid(Ecran) then
        if page then Ecran:Aller(page, true) end
        return
    end
    if #Livre.pages == 0 then LIV.MettreEnPage() end
    if page then Livre.lecteur.position = page - page % 2 end
    Ecran = vgui.Create("ArkLivre")
    Ecran.NoOpenFade = true
    if ARK_MENU and ARK_MENU.Set then ARK_MENU:Set(Ecran) end
end
LIV.Afficher = Afficher
function LIV.Panneau() return Ecran end

net.Receive(NET.Donnees, function()
    local faction = net.ReadString()
    local version = net.ReadString()
    Livre.editeur = net.ReadBool()
    Livre.prof = net.ReadBool()
    local lect = util.JSONToTable(net.ReadString() or "") or {}
    local demandee = net.ReadInt(13)
    if net.ReadBool() then
        local n = net.ReadUInt(17)
        local t = util.JSONToTable(util.Decompress(net.ReadData(n) or "", 200000) or "") or {}
        Livre.chapitres = t.chapitres or {}
        Livre.faction, Livre.version = faction, version
        Livre.pages = {}
        versionPeinte = versionPeinte + 1
        couverturePeinte = nil
    end
    -- livre republié pendant la lecture : la page, les rubans et les notes du lecteur sont ceux de
    -- l'écran ouvert (le serveur n'en a qu'une copie vieille de quelques secondes)
    if not IsValid(Ecran) then
        Livre.lecteur = {
            position = tonumber(lect.position) or 0,
            marques = istable(lect.marques) and lect.marques or {},
            notes = istable(lect.notes) and lect.notes or {},
        }
    end
    LIV.MettreEnPage()
    versionPeinte = versionPeinte + 1
    local page = (demandee and demandee >= 0) and demandee or pageApresOuverture
    pageApresOuverture = nil
    if IsValid(Ecran) then
        Ecran.position = math.min(Ecran.position, #Livre.pages - #Livre.pages % 2)
        Ecran.anim, Ecran.tire = nil, nil
        Ecran:Textes()
    end
    Afficher(page)
end)

net.Receive(NET.Version, function()
    local faction = net.ReadString()
    local version = net.ReadString()
    if faction == "" and version == "ouvrir" then LIV.Ouvrir() return end
    -- le livre du village a changé : on le recharge si on le lit
    if faction == Livre.faction and version ~= Livre.version and IsValid(Ecran) then LIV.Ouvrir() end
end)

net.Receive(NET.Montre, function()
    local page = net.ReadUInt(12)
    local prof = net.ReadString()
    local lp = LocalPlayer()
    if IsValid(Ecran) then Ecran:Aller(page, true) return end
    if IsValid(lp) and lp:GetNWBool("Ark_InCours", false) then
        pageApresOuverture = page
        LIV.Ouvrir()
        return
    end
    pageApresOuverture = page
    chat.AddText(Color(214, 176, 98), "[Académie] ", Color(240, 232, 214), prof .. " vous demande d'ouvrir le livre à la page " .. page .. " (!livre).")
end)

net.Receive(NET.Reponse, function()
    local ok = net.ReadBool()
    local msg = net.ReadString()
    if LIV.SurReponse then LIV.SurReponse(ok, msg) end
    if notification and notification.AddLegacy then
        notification.AddLegacy(msg, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
    end
end)

concommand.Add("ark_livre", function() LIV.Ouvrir() end)

