-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_style.lua
--[[
    LBDH - Intendance : style et primitives de dessin.

    Direction « E » choisie le 17/09 (Desktop\Claude code\INTENDANCE-EBAUCHES.html) :
    fusion de ses deux ebauches preferees. De A (Front) : le jeu floute et tres sombre
    derriere, la barre du haut, les titres Oswald en capitales, un texte ivoire, un
    SEUL accent laiton, la rarete en fin lisere. De D (Vitrine) : l'objet presente
    seul sous un halo, les filets laiton. Regle apprise des versions refusees : une
    matiere, une palette courte, deux polices, aucune texture.

    L'ebauche est dessinee en 1920 x 1080 : M() convertit ses pixels a l'ecran.
    Tout ce qui fait le style est dans ST.Design (editeur lbdh_design, proprietaires).

    Polices : un VRAI fichier par graisse (resource/fonts du pack Military Stuff 1,
    familles « LBDH Oswald SemiBold », « LBDH Barlow Medium »...). Une graisse fabriquee
    par Windows desaligne les lettres dans GMod. Sans le pack : Bahnschrift et Segoe UI.
    Sons : sound/lbdh/caisses/ du meme pack (sons du 17/09), sinon l'ancien
    sound/lbdh/intendance/, sinon un son de GMod.
]]

local ST = {}
LBDH_Caisses.Style = ST
local C = LBDH_Caisses.Config

--------------------------------------------------------------------------------
--                                 DESIGN                                      --
--------------------------------------------------------------------------------
ST.DEFAUT = {
    echelle = 1,          -- multiplie toutes les dimensions
    texte = 1,            -- multiplie la taille des polices
    marge = 72,           -- marges laterales de l'ecran
    fondAlpha = 249,      -- alpha du voile sombre sur le jeu floute (melange lineaire : 249 en laisse ~20 %)
    flou = true,
    lueurs = 1,           -- intensite des halos
    animations = true,    -- false : pas de particules, de rayons ni de secousse (animations reduites)
    couleursLib = true,   -- la palette suit LimuleLib.UI.Colors quand la lib est la (sinon `couleurs` ci-dessous)
    colonnes = 6, carteHauteur = 262,   -- grille du paquetage / collection
    bandeCarte = 290, bandeH = 360,     -- roulette
    colonneGauche = 300,
    polices = { texte = "barlow", titre = "oswald" },
    couleurs = {
        fond = "#0a0a09", panneau = "#0e0e0c", texte = "#e8e2d2", texte2 = "#a8a291", dim = "#8e897a",
        accent = "#c4a25c", accentFg = "#14110a", rouge = "#c8614f",
        reglementaire = "#8f9188", soigne = "#84a05f", rare = "#6a93b4", distinction = "#9a7eb4", legendaire = "#c4262c",
        heroique = "#f2e4b8",   -- 22/09 : Legendaire rouge sang, Heroique ivoire dore (effet « Nacre »)
    },
}
ST.FICHIER_DESIGN = "lbdh_caisses_design_e.json"

local function Fusionner(base, sur)
    for k, v in pairs(sur or {}) do
        if istable(v) and istable(base[k]) then Fusionner(base[k], v) else base[k] = v end
    end
    return base
end
ST.Fusionner = Fusionner

ST.Design = table.Copy(ST.DEFAUT)
do
    local brut = file.Read(ST.FICHIER_DESIGN, "DATA")
    local t = brut and util.JSONToTable(brut)
    if istable(t) then Fusionner(ST.Design, t) end
end
local D = ST.Design

function ST.Hex(s)
    s = string.gsub(tostring(s or ""), "#", "")
    if #s ~= 6 then return 255, 255, 255 end
    return tonumber(string.sub(s, 1, 2), 16) or 255, tonumber(string.sub(s, 3, 4), 16) or 255, tonumber(string.sub(s, 5, 6), 16) or 255
end
function ST.VersHex(c) return string.format("#%02x%02x%02x", c.r, c.g, c.b) end

-- i* : voiles ivoire (fonds de carte, filets) ; a* : voiles laiton. Ce sont des couleurs
-- « voile » (champ v = opacite VISUELLE voulue sur fond sombre), dessinees en additif :
-- le moteur melange la transparence en espace lineaire, un blanc a alpha 10 (4 %) y
-- ressort a 22 % (mesure du 17/09 sur noir : alpha 10 -> 56, 26 -> 90, 128 -> 188).
-- ST.Rect / Contour / Cadre / Degrade* reconnaissent ces couleurs ; ST.V en fabrique.
local function V(r, g, b, v) return { r = r, g = g, b = b, a = 255, v = v } end
ST.P = {
    fond = Color(10, 10, 9), panneau = Color(14, 14, 12), noir = Color(6, 6, 5, 184),
    texte = Color(232, 226, 210), texte2 = Color(168, 162, 145), dim = Color(142, 137, 122),
    accent = Color(196, 162, 92), accent2 = Color(214, 184, 120), accentFg = Color(20, 17, 10),
    rouge = Color(200, 97, 79), accent3 = Color(122, 102, 60), voile = Color(4, 4, 3),
    i4 = V(232, 226, 210, 0.04), i8 = V(232, 226, 210, 0.08), i10 = V(232, 226, 210, 0.10),
    i16 = V(232, 226, 210, 0.16), i30 = V(232, 226, 210, 0.30),
    a14 = V(196, 162, 92, 0.14), a22 = V(196, 162, 92, 0.22), a30 = V(196, 162, 92, 0.30),
    a40 = V(196, 162, 92, 0.40), a60 = V(196, 162, 92, 0.60),
}
local P = ST.P

-- LimuleLib v3 (07/11, sa demande « refais le menu des caisses avec la lib », ébauche A de
-- CAISSES-V3-EBAUCHES.html : même disposition, habillage v3) : quand la v3 est chargée, palette v3 (surfaces,
-- filets, or du serveur), Manrope sans capitales espacées, boutons et puces à coins ronds. Sans la v3, rien ne
-- change. Les surfaces sont OPAQUES (la transparence se mélange trop fort dans GMod).
function ST.V3()
    local U = Limule and Limule.UI
    return istable(U) and istable(U.Colors) and U.Colors.Surface1 ~= nil
end
P.s1, P.s2, P.s3 = Color(22, 25, 28), Color(29, 33, 37), Color(38, 43, 48)
P.ligne, P.ligne2, P.ok = Color(47, 53, 59), Color(58, 66, 74), Color(61, 220, 151)

-- Couleurs v3 pour ce menu (07/11, vérif v3) : celles du joueur, sauf avec le thème clair expérimental de la lib
-- (limule_ui_theme light) : tout le menu repose sur des voiles clairs et un décor sombre, il deviendrait illisible.
-- On garde alors la palette sombre de la lib, avec l'accent du serveur.
function ST.CouleursV3()
    local U = Limule.UI
    local L = U.Colors
    if U.Theme and U.Theme ~= "dark" and istable(U.Themes) and istable(U.Themes.dark) then
        return setmetatable({ Accent = L.Accent, AccentHover = L.AccentHover, OnAccent = L.OnAccent }, { __index = U.Themes.dark })
    end
    return L
end

-- Formes lisses de la lib v3 (07/11, vérif v3) : draw.RoundedBox fait des coins et des bouts « en octogone » sous
-- 20 px ; UI.RoundRect, UI.Pill et UI.Dot tirent leurs bords d'une texture de cercle lissée. Fonctions publiques
-- de la lib, appelées telles quelles (la lib n'est pas modifiée) ; sans elles, draw.RoundedBox comme avant.
local function UIv3(nom)
    local U = ST.V3() and Limule.UI
    return U and isfunction(U[nom]) and U[nom] or nil
end

-- Boîte à coins ronds, couleur opaque.
function ST.Boite(x, y, w, h, col, r)
    r = r or ST.M(6)
    local RR = UIv3("RoundRect")
    if RR and w >= 1 and h >= 1 then return RR(x, y, w, h, r, col) end
    draw.RoundedBox(r, x, y, w, h, col)
end
-- Boîte bordée d'un filet (v3) : le filet puis le fond un pixel en retrait.
function ST.BoiteFilet(x, y, w, h, fond, filet, r)
    r = r or ST.M(6)
    ST.Boite(x, y, w, h, filet or P.ligne, r)
    ST.Boite(x + 1, y + 1, w - 2, h - 2, fond or P.s1, math.max(0, r - 1))
end
-- Pilule (bouts ronds) : interrupteurs, compteurs, jauges, barres de chances.
function ST.Pilule(x, y, w, h, col)
    -- 11/11 : UI.Pill de la lib ne sait faire que des pilules couchées ; un trait vertical (rareté, onglet)
    -- devenait un disque de la hauteur du trait (vu en jeu dans la visionneuse). Debout : UI.RoundRect.
    if h > w then
        local RoundRect = UIv3("RoundRect")
        if RoundRect and w >= 1 then return RoundRect(x, y, w, h, math.floor(w / 2), col) end
        draw.RoundedBox(math.floor(w / 2), x, y, w, h, col)
        return
    end
    local Pill = UIv3("Pill")
    if Pill and w >= 1 and h >= 1 then return Pill(x, y, w, h, col) end
    draw.RoundedBox(math.floor(math.min(w, h) / 2), x, y, w, h, col)
end
-- Pilule bordée : le filet, puis le fond un pixel en retrait.
function ST.PiluleFilet(x, y, w, h, fond, filet)
    ST.Pilule(x, y, w, h, filet or P.ligne)
    ST.Pilule(x + 1, y + 1, w - 2, h - 2, fond or P.s1)
end
-- Point rond centré sur (cx, cy), diamètre d.
function ST.Point(cx, cy, d, col)
    local Dot = UIv3("Dot")
    if Dot then return Dot(cx, cy, d, col) end
    draw.RoundedBox(math.floor(d / 2), math.Round(cx - d / 2), math.Round(cy - d / 2), d, d, col)
end

ST.Raretes = {
    reglementaire = Color(143, 145, 136), soigne = Color(132, 160, 95), rare = Color(106, 147, 180),
    distinction = Color(154, 126, 180), legendaire = Color(196, 38, 44), heroique = Color(242, 228, 184),
}
function ST.CouleurRarete(id) return ST.Raretes[id] or P.dim end
function ST.Rarete(id) return LBDH_Caisses.RareteInfo(id) or C.Raretes[1] end
-- Meme couleur, autre alpha (0..255). Pour un voile : son opacite est multipliee par a / 255.
function ST.A(c, a)
    if c.v then return { r = c.r, g = c.g, b = c.b, a = 255, v = c.v * a / 255 } end
    return Color(c.r, c.g, c.b, a)
end
-- Voile clair : la couleur col a l'opacite visuelle v (0..1), dessinee en additif.
function ST.V(col, v) return { r = col.r, g = col.g, b = col.b, a = 255, v = v } end
-- Alpha (0..255) d'un voile SOMBRE qui doit eteindre ce qu'il couvre de la part v (0..1) :
-- en lineaire, un noir a 70 % d'alpha ne retire que 42 % de la lumiere visible.
function ST.Ombre(v) return 255 * (1 - (1 - math.Clamp(v, 0, 1)) ^ 2.2) end

function ST.MajEchelle() ST.k = math.min(ScrW() / 1920, ScrH() / 1080) end
ST.MajEchelle()
function ST.S(v) return math.Round(v * (ST.k or 1)) end
-- hauteur de la barre du menu : 80 px en v3 (comme le bandeau du F4 v3), 94 avant
function ST.HauteurBarre() return ST.M(ST.V3() and 80 or 94) end
function ST.M(v) return math.Round(v * (ST.k or 1) * (D.echelle or 1)) end
local S, M = ST.S, ST.M

-- Les couleurs sont modifiees SUR PLACE : tout le code garde ses references.
local function Depuis(c, hex, a)
    c.r, c.g, c.b = ST.Hex(hex)
    if a then c.a = a end
end

-- Palette de LimuleLib (demande du proprietaire, 17/09 : le menu doit porter les couleurs de la lib du
-- serveur, comme le F4 et la boutique) : accent dore, fonds, textes, rouge. Les raretes et ce que la lib n'a pas restent ceux de `couleurs`. Lue a chaque
-- ouverture du menu (AppliquerDesign) : cet addon se charge avant limulelibv2.
function ST.CouleursLib(K)
    local function H3(c, repli) return (istable(c) and c.r) and ST.VersHex(c) or repli end
    if D.couleursLib ~= false and ST.V3() then
        local L = ST.CouleursV3()
        return setmetatable({
            fond = H3(L.Bg, K.fond), panneau = H3(L.Surface1, K.panneau),
            texte = H3(L.Text, K.texte), texte2 = H3(L.Text2, K.texte2), dim = H3(L.Text3, K.dim),
            accent = H3(L.Accent, K.accent), accentFg = H3(L.OnAccent, K.accentFg), rouge = H3(L.Bad, K.rouge),
        }, { __index = K })
    end
    local L = D.couleursLib ~= false and LimuleLib and LimuleLib.UI and LimuleLib.UI.Colors
    if not istable(L) then return K end
    local function H(c, repli) return (istable(c) and c.r) and ST.VersHex(c) or repli end
    return setmetatable({
        fond = H(L.Dark, K.fond), panneau = H(L.Background, K.panneau),
        texte = H(L.Text, K.texte), texte2 = H(L.TextMuted, K.texte2), dim = H(L.TextDim, K.dim),
        accent = H(L.Accent, K.accent), accentFg = H(L.Dark, K.accentFg), rouge = H(L.Danger, K.rouge),
        -- (la Legendaire suivait l'accent dore jusqu'au 22/09 ; elle est rouge sang depuis, a sa demande)
    }, { __index = K })
end

local function Copier(c, src)
    if istable(src) and src.r then c.r, c.g, c.b = src.r, src.g, src.b end
end

function ST.AppliquerDesign()
    local K = ST.CouleursLib(D.couleurs)
    Depuis(P.fond, K.fond) Depuis(P.panneau, K.panneau)
    Depuis(P.texte, K.texte) Depuis(P.texte2, K.texte2) Depuis(P.dim, K.dim)
    Depuis(P.accent, K.accent) Depuis(P.accentFg, K.accentFg) Depuis(P.rouge, K.rouge)
    P.accent2.r, P.accent2.g, P.accent2.b = math.min(255, P.accent.r + 18), math.min(255, P.accent.g + 22), math.min(255, P.accent.b + 28)
    P.accent3.r, P.accent3.g, P.accent3.b = P.accent.r * 0.62, P.accent.g * 0.62, P.accent.b * 0.62
    -- le fond des cartes et le voile des fenetres derivent du fond : ils suivent la palette
    P.noir.r, P.noir.g, P.noir.b = P.fond.r * 0.6, P.fond.g * 0.6, P.fond.b * 0.6
    P.voile.r, P.voile.g, P.voile.b = P.fond.r * 0.4, P.fond.g * 0.4, P.fond.b * 0.4
    for _, n in ipairs({ "i4", "i8", "i10", "i16", "i30" }) do Depuis(P[n], K.texte) end
    for _, n in ipairs({ "a14", "a22", "a30", "a40", "a60" }) do Depuis(P[n], K.accent) end
    for id, c in pairs(ST.Raretes) do if K[id] then Depuis(c, K[id]) end end
    if ST.V3() then
        local L = ST.CouleursV3()
        Copier(P.s1, L.Surface1) Copier(P.s2, L.Surface2) Copier(P.s3, L.Surface3)
        Copier(P.ligne, L.Line) Copier(P.ligne2, L.Line2) Copier(P.ok, L.Ok)
        if istable(L.AccentHover) and L.AccentHover.r then Copier(P.accent2, L.AccentHover) end
    end
    ST.MARGE = M(D.marge)
end
ST.AppliquerDesign()

--------------------------------------------------------------------------------
--                                 POLICES                                     --
--------------------------------------------------------------------------------
-- Par genre : cle -> { nom, k, [graisse] = { famille, fichier } }. systeme = police Windows.
-- k : hauteur de ligne de la police en em (usWinAscent + usWinDescent). GMod prend `size`
-- pour la hauteur de LIGNE, l'ebauche donne le corps (px CSS) : size = corps x k, sinon
-- Oswald sort un tiers trop petit. Oswald SemiBold (tiree de la variable v4) avait 1,702 :
-- ses metriques ont ete alignees sur Medium / Bold dans le fichier du pack.
ST.FAMILLES = {
    texte = {
        barlow = { nom = "Barlow", k = 1.361, [400] = { "LBDH Barlow Regular", "lbdh_barlow_regular.ttf" }, [500] = { "LBDH Barlow Medium", "lbdh_barlow_medium.ttf" }, [600] = { "LBDH Barlow SemiBold", "lbdh_barlow_semibold.ttf" } },
        montserrat = { nom = "Montserrat", k = 1.562, [400] = { "LBDH Montserrat Regular", "lbdh_montserrat_regular.ttf" }, [500] = { "LBDH Montserrat Medium", "lbdh_montserrat_medium.ttf" }, [600] = { "LBDH Montserrat SemiBold", "lbdh_montserrat_semibold.ttf" } },
        segoe = { nom = "Segoe UI (Windows)", systeme = true, k = 1.33, [400] = { "Segoe UI" }, [600] = { "Segoe UI Semibold" } },
        -- Manrope de LimuleLib v3 (memes noms et graisses que la lib)
        manrope = { nom = "Manrope", k = 1.366, [400] = { "Manrope", "limule-manrope-regular.ttf" }, [500] = { "Manrope Medium", "limule-manrope-medium.ttf" },
            [600] = { "Manrope SemiBold", "limule-manrope-semibold.ttf" }, [700] = { "Manrope", "limule-manrope-bold.ttf" } },
    },
    titre = {
        oswald = { nom = "Oswald", k = 1.358, [500] = { "LBDH Oswald Medium", "lbdh_oswald_medium.ttf" }, [600] = { "LBDH Oswald SemiBold", "lbdh_oswald_semibold.ttf" }, [700] = { "LBDH Oswald Bold", "lbdh_oswald_bold.ttf" } },
        barlowc = { nom = "Barlow Condensed", k = 1.349, [500] = { "LBDH Barlow Condensed Medium", "lbdh_barlowc_medium.ttf" }, [600] = { "LBDH Barlow Condensed SemiBold", "lbdh_barlowc_semibold.ttf" }, [700] = { "LBDH Barlow Condensed Bold", "lbdh_barlowc_bold.ttf" } },
        bahnschrift = { nom = "Bahnschrift (Windows)", systeme = true, k = 1.2, [500] = { "Bahnschrift SemiBold Condensed" }, [700] = { "Bahnschrift Bold Condensed" } },
        -- titres v3 : un cran plus gras que le texte (Oswald 600 -> Manrope 700)
        manrope = { nom = "Manrope", k = 1.366, [500] = { "Manrope SemiBold", "limule-manrope-semibold.ttf", 600 },
            [600] = { "Manrope", "limule-manrope-bold.ttf", 700 }, [700] = { "Manrope", "limule-manrope-bold.ttf", 700 } },
    },
}
local REPLI_GENRE = { texte = "segoe", titre = "bahnschrift" }

local dispo = {}
local function Dispo(fichier)
    if not fichier then return true end
    if dispo[fichier] == nil then dispo[fichier] = file.Exists("resource/fonts/" .. fichier, "GAME") end
    return dispo[fichier]
end
ST.PolicesPack = function() return Dispo("lbdh_oswald_semibold.ttf") and Dispo("lbdh_barlow_regular.ttf") end

local function FamilleComplete(fam)
    for g, def in pairs(fam) do
        if isnumber(g) and not Dispo(def[2]) then return false end
    end
    return true
end

-- Liste { cle, nom } des familles d'un genre dont les fichiers sont la (editeur).
function ST.ChoixPolices(genre)
    local out = {}
    for cle, fam in pairs(ST.FAMILLES[genre] or {}) do
        if FamilleComplete(fam) then out[#out + 1] = { cle, fam.nom } end
    end
    table.sort(out, function(a, b) return a[2] < b[2] end)
    return out
end

local function Face(genre, graisse)
    local fam = ST.FAMILLES[genre][D.polices[genre] or ""] or ST.FAMILLES[genre][REPLI_GENRE[genre]]
    if ST.V3() and FamilleComplete(ST.FAMILLES[genre].manrope) then fam = ST.FAMILLES[genre].manrope end
    if not FamilleComplete(fam) then fam = ST.FAMILLES[genre][REPLI_GENRE[genre]] end
    local choisie, plusPetite
    for g in pairs(fam) do
        if isnumber(g) then
            if g <= graisse and (not choisie or g > choisie) then choisie = g end
            if not plusPetite or g < plusPetite then plusPetite = g end
        end
    end
    choisie = choisie or plusPetite
    return fam[choisie][1], fam[choisie][3] or choisie, fam.k or 1.2
end

-- Petites tailles dessinees en double puis reduites de moitie (08/10, sa remarque : « les i mal positionnes et
-- trop proches de certaines lettres », capture : « Pi èce d'apparat » sous les cartes). Windows arrondit au pixel
-- la largeur et la place de chaque lettre : a 19-20 px, celles de Barlow tombent mal (« Pi èce », « Springfi eld »,
-- « un e pi èce »), et aucun reglage de police n'y change rien (graisse, hinting retire, largeurs exactes : essayes
-- en jeu). La meme police a 38 px, reduite avec un filtre lineaire, est reguliere. Voir Dessiner, plus bas.
local DOUBLE_MAX = 26
local DOUBLES = {}   -- police -> sa version en double taille

-- Tailles de Manrope a eviter dans GMod (rendu GDI, mesure du 06/11) : 18 px mal espace dans toutes les graisses,
-- 16-17 px perdent les espaces entre les mots sous le Bold, 22 px serre en Medium. Meme regle que closetter et le
-- concessionnaire (PxSain), sur la taille FINALE en pixels.
local function PxSain(px, gr)
    if px == 18 then return 19 end
    if (px == 16 or px == 17) and gr < 700 then return 15 end
    if px == 22 and gr == 500 then return 21 end
    return px
end
-- direct : la police sert telle quelle (DTextEntry). Sinon, une petite taille est tracee en double (trame 2 x px) :
-- c'est la trame qui doit etre saine (9 -> trame 18, 11 Medium -> trame 22 : un pixel de plus).
local function PxManrope(px, gr, direct)
    if direct or px > DOUBLE_MAX then return PxSain(px, gr) end
    if PxSain(px * 2, gr) ~= px * 2 then px = px + 1 end
    return px
end

local polices = {}
local function Creer(genre, taille, graisse, direct)
    local face, poids, k = Face(genre, graisse)
    local px = math.max(9, math.Round(M(taille) * k * (D.texte or 1)))
    if string.find(face, "Manrope", 1, true) then px = PxManrope(px, poids, direct) end
    local nom = "LBDH_Int_" .. px .. "_" .. poids .. "_" .. string.gsub(face, "%W", "")
    if not polices[nom] then
        surface.CreateFont(nom, { font = face, size = px, weight = poids, antialias = true, extended = true })
        if px <= DOUBLE_MAX then
            surface.CreateFont(nom .. "_x2", { font = face, size = px * 2, weight = poids, antialias = true, extended = true })
            DOUBLES[nom] = nom .. "_x2"
        end
        polices[nom] = true
    end
    return nom
end
-- taille : corps du texte en pixels de l'ebauche (px CSS, 1920 de large).
function ST.Police(taille, graisse) return Creer("texte", taille, graisse or 400) end
function ST.Titre(taille, graisse) return Creer("titre", taille, graisse or 600) end
-- Polices d'un champ de saisie (DTextEntry) : dessinees telles quelles par GMod, sans la version double.
function ST.PoliceChamp(taille, graisse) return Creer("texte", taille, graisse or 400, true) end
function ST.TitreChamp(taille, graisse) return Creer("titre", taille, graisse or 600, true) end

local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î", ["û"] = "Û", ["ù"] = "Ù", ["ë"] = "Ë" }
function ST.Maj(s)
    if ST.V3() then return s or "" end   -- v3 : pas de capitales forcees
    if LimuleLib and LimuleLib.UI and LimuleLib.UI.Upper then return LimuleLib.UI.Upper(s) end
    s = string.upper(s or "")
    for min, maj in pairs(ACCENTS) do s = string.gsub(s, min, maj) end
    return s
end

-- Caches des mesures de texte (25/09) : les Paint du menu recoupaient, retronquaient et
-- remesuraient lettre par lettre les memes textes a chaque image. Les cles contiennent la police
-- (son nom porte la taille) : un changement d'echelle cree d'autres cles. Vides des qu'ils grossissent
-- trop (soldes, prix : des textes qui changent).
local function Cache()
    return { n = 0, t = {} }
end
local function Lire(c, cle) return c.t[cle] end
local function Ecrire(c, cle, v)
    if c.n > 3000 then c.t, c.n = {}, 0 end
    c.t[cle] = v
    c.n = c.n + 1
    return v
end
local CACHE_COUPE, CACHE_TRONQUE, CACHE_ETIQUETTE = Cache(), Cache(), Cache()

-- Espaces lisibles (29/09, « des lettres trop collees ») : a petite taille, l'espace de Barlow tombe a
-- 1 ou 2 px dans GMod (« Leplus souventune piece », « dela caisse ») et surface.CreateFont n'a aucun
-- reglage d'espacement. ST.Texte dessine alors mot par mot avec un espace d'au moins 27 % de la hauteur
-- du texte ; ST.Largeur, ST.Tronquer et ST.Couper mesurent de la meme facon.
local SimpleText = draw.SimpleText

-- Taille d'un texte telle qu'il sera dessine (version double / 2 pour les petites tailles).
local function Mesure(texte, police)
    local d = DOUBLES[police]
    if d then
        surface.SetFont(d)
        local w, h = surface.GetTextSize(texte)
        return w / 2, h / 2
    end
    surface.SetFont(police)
    return surface.GetTextSize(texte)
end

-- Comme draw.SimpleText ; une petite taille passe par sa version double, reduite de moitie par une matrice.
-- Dans un Paint, la matrice recoit des points ECRAN (decalage du panneau deja ajoute) : on le compense, et le
-- decoupage VGUI, qui rognerait le dessin avant la matrice, est remplace par le meme rectangle en materiel.
-- Essai en jeu (08/10) dans une liste qui defile : texte a sa place, coupe net au bord de la liste.
local GetPanelPaintState = surface.GetPanelPaintState
local mDouble, vDecale, vDemi
local function Dessiner(texte, police, x, y, col, ax, ay)
    local d = DOUBLES[police]
    local etat = d and GetPanelPaintState and GetPanelPaintState()
    if not etat then return SimpleText(texte, police, x, y, col, ax, ay) end
    if not mDouble then mDouble, vDecale, vDemi = Matrix(), Vector(0, 0, 0), Vector(0.5, 0.5, 1) end
    vDecale.x, vDecale.y = (etat.translate_x or 0) * 0.5, (etat.translate_y or 0) * 0.5
    mDouble:Identity()
    mDouble:Translate(vDecale)
    mDouble:Scale(vDemi)
    local decoupe = DisableClipping(true)
    local ciseaux = etat.scissor_enabled
    if ciseaux then render.SetScissorRect(etat.scissor_left, etat.scissor_top, etat.scissor_right, etat.scissor_bottom, true) end
    render.PushFilterMin(TEXFILTER.LINEAR)
    render.PushFilterMag(TEXFILTER.LINEAR)
    cam.PushModelMatrix(mDouble, true)
    local w, h = SimpleText(texte, d, x * 2, y * 2, col, ax, ay)
    cam.PopModelMatrix()
    render.PopFilterMag()
    render.PopFilterMin()
    if ciseaux then render.SetScissorRect(0, 0, 0, 0, false) end
    DisableClipping(decoupe)
    return w / 2, h / 2
end

local ESPACES = {}
local function Espace(police)
    local e = ESPACES[police]
    if e then return e end
    local natif = Mesure(" ", police)
    local _, h = Mesure("Hg", police)
    e = { natif = natif, voulu = math.max(natif, math.Round(h * 0.27)), h = h }
    -- v3 (07/11, vérif v3) : Manrope garde SON espace (0,20 em). Les 27 % de la ligne, pensés pour Barlow, la
    -- presque doublaient (« Trésor  de  guerre », « 12 345 » lu comme deux nombres) ; et depuis le 08/10 une petite
    -- taille est tracée en double, où Manrope ne perd plus ses espaces.
    if string.find(police, "Manrope", 1, true) then e.voulu, e.manrope = natif, true end
    ESPACES[police] = e
    return e
end
-- v3 : une seule espace entre les mots (les « ·  » doubles de la v2, faits pour les capitales espacées, ouvraient
-- des trous).
local function UneEspace(texte)
    if string.find(texte, "  ", 1, true) then return (string.gsub(texte, "  +", " ")) end
    return texte
end
local function LargeurTexte(texte, police)
    texte = tostring(texte or "")
    local e = Espace(police)
    if e.manrope then texte = UneEspace(texte) end
    local w = Mesure(texte, police)
    if e.voulu <= e.natif then return w end
    local _, n = string.gsub(texte, " ", " ")
    return w + n * (e.voulu - e.natif)
end

-- Meme appel et memes retours que draw.SimpleText.
function ST.Texte(texte, police, x, y, col, ax, ay)
    texte = tostring(texte or "")
    local e = Espace(police)
    if e.manrope then
        -- centrage optique de Manrope (comme UI.TextCY de la lib) : sa ligne de base tombe a 78 % de la boite, un
        -- texte centre sortait 1 a 2 px trop bas dans les boutons et les pastilles, sous les icones ; on le remonte
        -- de 6 % de la hauteur de ligne
        if ay == TEXT_ALIGN_CENTER then y = y - math.Round(e.h * 0.06) end
        return Dessiner(UneEspace(texte), police, x, y, col, ax, ay)
    end
    if e.voulu <= e.natif or not string.find(texte, " ", 1, true) then
        return Dessiner(texte, police, x, y, col, ax, ay)
    end
    local total = LargeurTexte(texte, police)
    local sx = x
    if ax == TEXT_ALIGN_CENTER then sx = x - total / 2 elseif ax == TEXT_ALIGN_RIGHT then sx = x - total end
    local mots = string.Explode(" ", texte)
    local h = 0
    for i, mot in ipairs(mots) do
        if mot ~= "" then
            local w, hh = Dessiner(mot, police, sx, y, col, TEXT_ALIGN_LEFT, ay)
            sx = sx + (w or 0)
            h = hh or h
        end
        if i < #mots then sx = sx + e.voulu end
    end
    return total, h
end

local function CouperSansCache(texte, police, maxW)
    local lignes, cur = {}, ""
    for mot in string.gmatch(texte or "", "%S+") do
        local essai = (cur == "") and mot or (cur .. " " .. mot)
        if cur ~= "" and LargeurTexte(essai, police) > maxW then
            lignes[#lignes + 1] = cur
            cur = mot
        else
            cur = essai
        end
    end
    if cur ~= "" then lignes[#lignes + 1] = cur end
    return table.concat(lignes, "\n")
end

-- (les largeurs de texte sont entieres : couper a maxW ou a son arrondi inferieur, c'est pareil)
function ST.Couper(texte, police, maxW)
    if LBDH_Langue and LBDH_Langue.T then texte = LBDH_Langue.T(texte) end -- version anglaise
    local cle = police .. "\1" .. math.floor(maxW) .. "\1" .. tostring(texte or "")
    return Lire(CACHE_COUPE, cle) or Ecrire(CACHE_COUPE, cle, CouperSansCache(texte, police, maxW))
end

-- Retire le dernier caractere (UTF-8 : on recule sur les octets de continuation ;
-- utf8.offset de GMod se plaint quand la chaine finit sur un « · »).
local function SansDernier(s)
    local i = #s
    while i > 1 do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then break end
        i = i - 1
    end
    return string.sub(s, 1, i - 1)
end

function ST.Tronquer(texte, police, maxW)
    texte = texte or ""
    local cle = police .. "\1" .. math.floor(maxW) .. "\1" .. texte
    local deja = Lire(CACHE_TRONQUE, cle)
    if deja then return deja end
    if LargeurTexte(texte, police) <= maxW then return Ecrire(CACHE_TRONQUE, cle, texte) end
    while #texte > 1 and LargeurTexte(texte .. "…", police) > maxW do
        texte = SansDernier(texte)
    end
    return Ecrire(CACHE_TRONQUE, cle, texte .. "…")
end

function ST.Largeur(texte, police)
    return LargeurTexte(texte, police)
end

--------------------------------------------------------------------------------
--                                 SONS                                        --
--------------------------------------------------------------------------------
-- Repli sans le pack Military Stuff 1 ("" : rien).
local REPLI = {
    clic = "garrysmod/ui_click.wav", onglet = "garrysmod/ui_click.wav", survol = "garrysmod/ui_hover.wav",
    erreur = "buttons/button10.wav", secousse = "physics/wood/wood_box_impact_hard3.wav",
    ouverture = "items/ammocrate_open.wav", roulette_tension = "",
    menu_ouvrir = "buttons/lightswitch2.wav", menu_fermer = "buttons/lightswitch2.wav",
    roulette_depart = "", roulette_tic = "buttons/blip1.wav", roulette_arret = "buttons/latchlocked2.wav",
    gain_reglementaire = "items/ammo_pickup.wav", gain_soigne = "items/ammo_pickup.wav",
    gain_rare = "items/battery_pickup.wav", gain_distinction = "garrysmod/save_load1.wav",
    gain_legendaire = "ambient/levels/citadel/weapon_disintegrate1.wav",
    gain_heroique = "ambient/levels/citadel/weapon_disintegrate1.wav",
    points = "garrysmod/content_downloaded.wav", vente = "garrysmod/content_downloaded.wav",
    annonce = "garrysmod/ui_click.wav", achat = "items/ammocrate_open.wav",
}
local sonsDispo = {}
local function Present(chemin)
    if sonsDispo[chemin] == nil then sonsDispo[chemin] = file.Exists("sound/" .. chemin, "GAME") end
    return sonsDispo[chemin]
end
-- Sons tires de son pack (25/09) : un fichier par cle, sound/lbdh/caisses_pack/<cle>.wav, prioritaires.
-- Sinon C.Sons[cle] : un nom, ou { nom du 17/09, ancien nom }. On cherche le son du 17/09
-- (sound/lbdh/caisses), puis l'ancien (sound/lbdh/intendance), puis un son de GMod.
local function Chemin(cle)
    -- 11/11 : sons choisis par lui dans sa banque (page SONS-CAISSES-PROPOSITIONS), prioritaires sur tout le reste
    local choix = "lbdh/caisses_choix/" .. cle .. ".wav"
    if Present(choix) then return choix end
    local pack = "lbdh/caisses_pack/" .. cle .. ".wav"
    if Present(pack) then return pack end
    local nom = C.Sons[cle]
    if not nom then return REPLI[cle] end
    local neuf, ancien = nom, nom
    if istable(nom) then neuf, ancien = nom[1], nom[2] end
    local chemin = "lbdh/caisses/" .. neuf .. ".wav"
    if Present(chemin) then return chemin end
    chemin = "lbdh/intendance/" .. ancien .. ".wav"
    if Present(chemin) then return chemin end
    return REPLI[cle]
end
ST.CheminSon = Chemin

-- volume (0..1) et pitch (100 = normal) facultatifs.
function ST.Son(cle, volume, pitch)
    local etat = LBDH_Caisses.Etat
    if etat and etat.sons == false then return end
    local chemin = Chemin(cle)
    if not chemin or chemin == "" then return end
    -- volume general du menu (reglage LimuleLib « Caisses », voir cl_menu) : 1 par defaut
    if ST.volume and ST.volume < 1 then
        volume = (volume or 1) * ST.volume
        if volume <= 0.01 then return end
    end
    local ply = LocalPlayer()
    if ((volume and volume < 1) or (pitch and pitch ~= 100)) and IsValid(ply) then
        ply:EmitSound(chemin, 75, pitch or 100, volume or 1, CHAN_STATIC)
        return
    end
    surface.PlaySound(chemin)
end

-- Tic de la roulette : le pitch suit la vitesse (80 a l'arret -> 120 a fond).
function ST.Tic(vitesse)
    ST.Son("roulette_tic", 0.35, math.Round(80 + 40 * math.Clamp(vitesse or 1, 0, 1)))
end

--------------------------------------------------------------------------------
--                                ANIMATION                                    --
--------------------------------------------------------------------------------
-- Sortie en douceur (cubique).
function ST.Ease(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
-- Sortie avec rebond : depasse 1 de 8 % au plus, puis revient (la bande qui se cale sur le gagnant).
function ST.Rebond(t)
    t = math.Clamp(t, 0, 1) - 1
    return 1 + 2.5 * t * t * t + 1.5 * t * t
end

-- Apparition en cascade : 0..1 pour l'element i cree a t0 (duree, pas entre elements).
function ST.Apparition(t0, i, duree, pas)
    return ST.Ease((CurTime() - t0 - (i or 0) * (pas or 0.03)) / (duree or 0.32))
end

-- Valeur lissee par panneau : s[cle] tend vers cible (vitesse par seconde).
function ST.Lisser(s, cle, cible, vitesse)
    local v = s[cle]
    if v == nil then v = cible end
    v = v + (cible - v) * math.Clamp(FrameTime() * (vitesse or 12), 0, 1)
    s[cle] = v
    return v
end

-- Applique l'apparition en cascade a un panneau (a appeler dans son Paint) : renvoie e (0..1).
function ST.Entree(s, duree, pas)
    local e = ST.Apparition(s.t0 or 0, s.rang or 0, duree, pas)
    if e < 1 then s:SetAlpha(255 * e) elseif s:GetAlpha() ~= 255 then s:SetAlpha(255) end
    return e
end

-- Eclair plein ecran (grosse rarete) : dessine par le menu.
function ST.Flash(col, duree)
    ST.flash = { t = CurTime(), col = col or P.accent, duree = duree or 0.6 }
end
function ST.DessinerFlash(w, h)
    local f = ST.flash
    if not f then return end
    local e = (CurTime() - f.t) / f.duree
    if e >= 1 then ST.flash = nil return end
    ST.Rect(0, 0, w, h, ST.V(f.col, 0.4 * (1 - e) ^ 2))
end

-- Particules (poussiere doree de la vitrine, braises d'un gain) : points lumineux additifs, en
-- coordonnees ECRAN, dessines par le cadre du menu (il survit a la reconstruction d'une page :
-- les braises de la roulette continuent sur l'ecran du resultat). Elles n'avancent que quand le
-- menu les dessine : ST.ViderParticules a chaque ouverture, sinon elles reprendraient figees.
-- p = { x, y, vx, vy, g (gravite, px/s2), frein (1/s), r (rayon), a (0..1), vie (s), col, ondule, ph }
local PLAFOND = 260
ST.particules = {}
function ST.ViderParticules() ST.particules = {} end
function ST.Emettre(n, fabrique)
    if D.animations == false then return end
    local liste = ST.particules
    for i = 1, n do
        if #liste >= PLAFOND then return end
        local p = fabrique(i)
        p.age = 0
        liste[#liste + 1] = p
    end
end
function ST.DessinerParticules()
    local liste = ST.particules
    if #liste == 0 then return end
    local dt = math.min(FrameTime(), 0.05)
    surface.SetMaterial(ST.Mat.lueur)
    local j = 1
    for i = 1, #liste do
        local p = liste[i]
        p.age = p.age + dt
        if p.age < p.vie then
            p.vx = p.vx * (1 - dt * (p.frein or 0))
            p.vy = p.vy + (p.g or 0) * dt
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            if p.ondule then p.x = p.x + math.sin(p.age * p.ondule + (p.ph or 0)) * 12 * dt end
            -- elle nait en 15 % de sa vie, puis s'eteint ; le sprite est additif : la couleur fait l'intensite
            local k = p.age / p.vie
            local a = (k < 0.15 and k / 0.15 or 1 - (k - 0.15) / 0.85) * (p.a or 1)
            local d = p.r * (1 - 0.4 * k) * 5
            if p.eclat and ST.Eclat then
                ST.Eclat(p.x, p.y, p.r * 4 * (1 - 0.5 * k), a, p.col, (p.rot or 0) + p.age * 0.8)
                surface.SetMaterial(ST.Mat.lueur)   -- ST.Eclat change de matiere
            else
                surface.SetDrawColor(p.col.r * a, p.col.g * a, p.col.b * a, 255)
                surface.DrawTexturedRect(p.x - d / 2, p.y - d / 2, d, d)
            end
            liste[j] = p
            j = j + 1
        end
    end
    for i = j, #liste do liste[i] = nil end
end

--------------------------------------------------------------------------------
--                              PRIMITIVES 2D                                  --
--------------------------------------------------------------------------------
local DEGRADE_H = Material("gui/gradient")        -- opaque a gauche -> transparent a droite
local DEGRADE_HAUT = Material("gui/gradient_up")  -- opaque en bas -> transparent en haut
local DEGRADE_BAS = Material("gui/gradient_down") -- opaque en haut -> transparent en bas
local LUEUR = Material("sprites/light_glow02_add")
-- versions additives (voiles clairs) : le blanc de VGUI et les trois degrades
local BLANC_ADD = Material("vgui/white_additive")
local function Additif(nom, source)
    local tex = source:GetTexture("$basetexture")
    return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = tex:GetName(), ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1 })
end
local ADD_H, ADD_HAUT, ADD_BAS = Additif("lbdh_int_e_add_h", DEGRADE_H), Additif("lbdh_int_e_add_haut", DEGRADE_HAUT), Additif("lbdh_int_e_add_bas", DEGRADE_BAS)
ST.Mat = { h = DEGRADE_H, haut = DEGRADE_HAUT, bas = DEGRADE_BAS, lueur = LUEUR }

-- Le moteur ecrase les valeurs basses (23 ressort a 16, 9 a 2) : on les remonte.
local function Comp(t)
    if t <= 0.3 then return 0 end
    return math.min(255, t + math.max(0, 7 - t * 0.09))
end
local function CouleurVoile(col, k)
    local v = col.v * (k or 1)
    surface.SetDrawColor(Comp(col.r * v), Comp(col.g * v), Comp(col.b * v), 255)
end

--------------------------------------------------------------------------------
--                    FORMES ANTICRENELEES (29/09, bords nets)                 --
--------------------------------------------------------------------------------
-- GMod ne lisse rien en 2D : surface.DrawPoly remplit ses pixels en tout ou rien (pastille du prix et cadres
-- de cartes « en escalier », sa remarque du 29/09). Methode de la roue de la guitare : un maillage dont chaque
-- bord porte une frange d'un pixel ou l'alpha tombe a 0. Dans un Paint, surface ajoute seul le decalage du
-- panel, pas le maillage : on lui passe des points ECRAN (ox, oy = Panel:LocalToScreen(0, 0)) et on le
-- decoupe nous-memes (clip = { x1, y1, x2, y2 } ecran, facultatif).
local MAT_AA
local function MatAA()
    MAT_AA = MAT_AA or CreateMaterial("lbdh_caisses_aa", "UnlitGeneric", { ["$basetexture"] = "vgui/white",
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1 })
    return MAT_AA
end

-- Normale de chaque sommet (en onglet, bornee) vers l'exterieur d'un polygone convexe.
local function Onglets(pts)
    local n = #pts
    local cx, cy = 0, 0
    for _, p in ipairs(pts) do cx, cy = cx + p.x / n, cy + p.y / n end
    local normales = {}
    for i = 1, n do
        local a, b = pts[i], pts[i % n + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local l = math.sqrt(dx * dx + dy * dy)
        if l < 0.0001 then l = 1 end
        local nx, ny = dy / l, -dx / l
        if nx * ((a.x + b.x) / 2 - cx) + ny * ((a.y + b.y) / 2 - cy) < 0 then nx, ny = -nx, -ny end
        normales[i] = { nx, ny }
    end
    local out = {}
    for i = 1, n do
        local p, q = normales[(i - 2) % n + 1], normales[i]
        local mx, my = p[1] + q[1], p[2] + q[2]
        local l = math.sqrt(mx * mx + my * my)
        if l < 0.0001 then mx, my, l = q[1], q[2], 1 end
        mx, my = mx / l, my / l
        local k = 1 / math.max(0.35, mx * q[1] + my * q[2])
        out[i] = { mx * k, my * k }
    end
    return out
end

-- Anneaux : pour chaque sommet, le point decale de d (d > 0 : vers l'exterieur) ; bandes entre anneaux voisins.
local function Bandes(pts, ox, oy, rangs, col, clip)
    local n = #pts
    if n < 3 then return end
    local og = Onglets(pts)
    local am = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
    local r, g, b, a = col.r, col.g, col.b, (col.a or 255) * am
    local v = Vector(0, 0, 0)
    local function S(i, rang)
        local p, o, d = pts[i], og[i], rang[1]
        v:SetUnpacked(ox + p.x + o[1] * d, oy + p.y + o[2] * d, 0)
        mesh.Position(v)
        mesh.Color(r, g, b, a * rang[2])
        mesh.AdvanceVertex()
    end
    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    render.SetMaterial(MatAA())
    local plein = rangs.plein
    mesh.Begin(MATERIAL_TRIANGLES, (plein and (n - 2) or 0) + n * (#rangs - 1) * 2)
        if plein then
            -- interieur plein (eventail sur l'anneau « plein »)
            for i = 2, n - 1 do S(1, plein) S(i, plein) S(i + 1, plein) end
        end
        for k = 1, #rangs - 1 do
            local r1, r2 = rangs[k], rangs[k + 1]
            for i = 1, n do
                local j = i % n + 1
                S(i, r1) S(j, r1) S(j, r2)
                S(i, r1) S(j, r2) S(i, r2)
            end
        end
    mesh.End()
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
end

-- Polygone convexe plein, bords lisses. pts : points locaux { {x=,y=}, ... }.
function ST.PolyAA(pts, ox, oy, col, clip)
    Bandes(pts, ox, oy, { { -0.5, 1 }, { 0.5, 0 }, plein = { -0.5, 1 } }, col, clip)
end

-- Polygone simple quelconque, concave permis (l'eclair de l'ouverture rapide, 02/10), bords lisses. tris : les
-- triangles de l'interieur ({ i, j, k } indices de pts). La frange ne suit que le CONTOUR : deux PolyAA accoles
-- laisseraient une couture le long de leur bord commun. Normales tirees du sens du polygone (aire signee), pas de
-- son centre comme Onglets (faux aux sommets rentrants) ; onglet borne aux angles aigus.
function ST.PolyAAConcave(pts, tris, ox, oy, col, clip)
    local n = #pts
    if n < 3 then return end
    local aire = 0
    for i = 1, n do
        local a, b = pts[i], pts[i % n + 1]
        aire = aire + a.x * b.y - b.x * a.y
    end
    local sens = aire > 0 and 1 or -1
    local nrm = {}
    for i = 1, n do
        local a, b = pts[i], pts[i % n + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local l = math.sqrt(dx * dx + dy * dy)
        if l < 0.0001 then l = 1 end
        nrm[i] = { dy / l * sens, -dx / l * sens }
    end
    local og = {}
    for i = 1, n do
        local p, q = nrm[(i - 2) % n + 1], nrm[i]
        local mx, my = p[1] + q[1], p[2] + q[2]
        local l = math.sqrt(mx * mx + my * my)
        if l < 0.0001 then mx, my, l = q[1], q[2], 1 end
        mx, my = mx / l, my / l
        local k = 1 / math.max(0.35, mx * q[1] + my * q[2])
        og[i] = { mx * k, my * k }
    end
    local am = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
    local r, g, b, a = col.r, col.g, col.b, (col.a or 255) * am
    local v = Vector(0, 0, 0)
    local function S(i, d, k)
        local p, o = pts[i], og[i]
        v:SetUnpacked(ox + p.x + o[1] * d, oy + p.y + o[2] * d, 0)
        mesh.Position(v)
        mesh.Color(r, g, b, a * k)
        mesh.AdvanceVertex()
    end
    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    render.SetMaterial(MatAA())
    mesh.Begin(MATERIAL_TRIANGLES, #tris + n * 2)
        for _, t in ipairs(tris) do S(t[1], -0.5, 1) S(t[2], -0.5, 1) S(t[3], -0.5, 1) end
        for i = 1, n do
            local j = i % n + 1
            S(i, -0.5, 1) S(j, -0.5, 1) S(j, 0.5, 0)
            S(i, -0.5, 1) S(j, 0.5, 0) S(i, 0.5, 0)
        end
    mesh.End()
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
end

-- Contour d'un polygone convexe (epaisseur ep, 1 par defaut), bords lisses.
function ST.ContourAA(pts, ox, oy, col, ep, clip)
    local e = math.max(1, ep or 1) / 2
    Bandes(pts, ox, oy, { { -e - 0.5, 0 }, { -e + 0.5, 1 }, { e - 0.5, 1 }, { e + 0.5, 0 } }, col, clip)
end

function ST.Rect(x, y, w, h, col)
    if col.v then
        if col.v <= 0.004 then return end
        surface.SetMaterial(BLANC_ADD)
        CouleurVoile(col)
        surface.DrawTexturedRect(x, y, w, h)
        return
    end
    surface.SetDrawColor(col)
    surface.DrawRect(x, y, w, h)
end

function ST.Contour(x, y, w, h, col)
    if col.v then
        if col.v <= 0.004 then return end
        surface.SetMaterial(BLANC_ADD)
        CouleurVoile(col)
        surface.DrawTexturedRect(x, y, w, 1)
        surface.DrawTexturedRect(x, y + h - 1, w, 1)
        surface.DrawTexturedRect(x, y + 1, 1, h - 2)
        surface.DrawTexturedRect(x + w - 1, y + 1, 1, h - 2)
        return
    end
    surface.SetDrawColor(col)
    surface.DrawOutlinedRect(x, y, w, h, 1)
end

-- v3 : un voile clair (col.v) devient la couleur opaque qu'il donnerait sur la surface (la transparence se mele trop
-- fort dans GMod). Fond : Surface1 vers la teinte ; filet : Line vers la teinte (un voile de 10 % ou moins = Line).
local function Opaque(col, base, retrait)
    if not col.v then return col end
    return ST.Melange(base, Color(col.r, col.g, col.b), math.Clamp(col.v - (retrait or 0), 0, 1))
end

-- (cl_apercu appelle encore l'ancienne forme avec un rayon en 5e argument : on le saute)
-- v3 (07/11, vérif v3) : carte opaque à coins ronds (Recherche, CarteValeur, messages vides, champs des fenêtres,
-- tuiles de la Gestion…) ; un filet seul reste un contour droit.
function ST.Cadre(x, y, w, h, fond, bord, bord2)
    if isnumber(fond) then fond, bord = bord, bord2 end
    if ST.V3() and fond then
        local f = Opaque(fond, P.s1)
        if f == P.noir then f = P.fond end   -- le fond « puits » des champs : opaque (Bg de la lib)
        -- (un fond translucide laisserait voir le filet dessous : pendant un fondu, pas de filet)
        if bord and (f.a or 255) >= 250 then ST.BoiteFilet(x, y, w, h, f, Opaque(bord, P.ligne, 0.1), M(8)) else ST.Boite(x, y, w, h, f, M(8)) end
        return
    end
    if fond then ST.Rect(x, y, w, h, fond) end
    if bord then ST.Contour(x, y, w, h, bord) end
end
ST.Opaque = Opaque

-- Halo : le sprite est additif, c'est la couleur qui fait l'intensite (l'alpha seul ne
-- l'attenue pas). clip = { x1, y1, x2, y2 } ecran, pour ne pas deborder d'une carte.
function ST.Lueur(x, y, w, h, col, a, clip)
    local k = math.min(1, (a or 255) / 255 * (D.lueurs or 1))
    if k <= 0 then return end
    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    surface.SetMaterial(LUEUR)
    surface.SetDrawColor(col.r * k, col.g * k, col.b * k, 255)
    surface.DrawTexturedRect(x - w / 2, y - h / 2, w, h)
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
end

-- Degrades : col opaque (a = alpha) ou voile clair (col.v ; a / 255 le module).
local function MatDegrade(col, a, normal, additif)
    if col.v then
        surface.SetMaterial(additif)
        CouleurVoile(col, (a or 255) / 255)
    else
        surface.SetMaterial(normal)
        surface.SetDrawColor(col.r, col.g, col.b, a or 255)
    end
end

function ST.DegradeHaut(x, y, w, h, col, a)
    MatDegrade(col, a, DEGRADE_HAUT, ADD_HAUT)
    surface.DrawTexturedRect(x, y, w, h)
end

function ST.DegradeBas(x, y, w, h, col, a)
    MatDegrade(col, a, DEGRADE_BAS, ADD_BAS)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Degrade horizontal : opaque a gauche (droite si inverse) -> transparent.
function ST.DegradeH(x, y, w, h, col, a, inverse)
    MatDegrade(col, a, DEGRADE_H, ADD_H)
    if inverse then surface.DrawTexturedRectUV(x, y, w, h, 1, 0, 0, 1) else surface.DrawTexturedRect(x, y, w, h) end
end

-- Filet qui s'efface aux deux bouts (le « sol » de la vitrine).
function ST.FiletFondu(cx, y, w, col, a)
    ST.DegradeH(cx, y, w / 2, 1, col, a or 255)
    ST.DegradeH(cx - w / 2, y, w / 2, 1, col, a or 255, true)
end

function ST.Carre(x, y, d, col)
    ST.Rect(x, y, d, d, col)
end

-- Reflet qui balaie une carte (survol) : une bande claire inclinee qui traverse le rectangle de
-- gauche a droite, e = 0..1. A dessiner dans le Paint du panneau de la carte : c'est le decoupage
-- VGUI du panneau qui l'empeche de deborder. Additif : la couleur fait l'intensite.
--------------------------------------------------------------------------------
--                    EFFET DE RARETE : HEROIQUE « NACRE »                     --
--------------------------------------------------------------------------------
-- Choisi le 22/09 sur ebauches (Desktop\Claude code\CAISSES-HEROIQUE-EBAUCHES.html, ebauche A) : « un
-- peu blanc / jaune avec des diamants en reflets ». Ivoire dore ; le lisere du bas ondule en blanc ; des
-- eclats de diamant blancs et jaunes s'allument un a un sur la carte, par-dessus l'objet. Animations
-- reduites (reglage du joueur) : lisere et socle seuls, sans eclats ni ondulation.

-- Branche fine d'un eclat : losange tres allonge, centre (cx, cy), angle ang, demi-longueur long.
local function Branche(cx, cy, ang, long, larg)
    local dx, dy = math.cos(ang), math.sin(ang)
    local px, py = -dy * larg, dx * larg
    surface.DrawPoly({
        { x = cx + dx * long, y = cy + dy * long, u = 0, v = 0 },
        { x = cx + px, y = cy + py, u = 0, v = 0 },
        { x = cx - dx * long, y = cy - dy * long, u = 0, v = 0 },
        { x = cx - px, y = cy - py, u = 0, v = 0 },
    })
end
-- Eclat de diamant : croix fine a quatre branches, petites diagonales, coeur lumineux. Additif : k (0..1)
-- dose par la couleur. Laisse la matiere additive en place.
local BLANC = Color(255, 255, 255)
function ST.Eclat(cx, cy, r, k, col, rot)
    if k <= 0.01 or r < 1 then return end
    rot = rot or 0
    surface.SetMaterial(BLANC_ADD)
    surface.SetDrawColor(col.r * k, col.g * k, col.b * k, 255)
    Branche(cx, cy, rot - math.pi / 2, r, r * 0.09)
    Branche(cx, cy, rot, r * 0.8, r * 0.08)
    surface.SetDrawColor(col.r * k * 0.7, col.g * k * 0.7, col.b * k * 0.7, 255)
    Branche(cx, cy, rot + math.pi / 4, r * 0.36, r * 0.06)
    Branche(cx, cy, rot - math.pi / 4, r * 0.36, r * 0.06)
    ST.Lueur(cx, cy, r * 2.2, r * 2.2, col, 230 * k)
    ST.Lueur(cx, cy, r * 0.7, r * 0.7, BLANC, 255 * k)
    surface.SetMaterial(BLANC_ADD)
end

-- pulsation breve : 0 la plupart du temps, un flash de temps en temps
local function Flash(t, periode, phase) return math.max(0, math.sin((t / periode + phase) * math.pi * 2)) ^ 4 end
-- points d'eclat de la carte : { x, y (fractions), phase, periode (s), taille }
local POINTS_NACRE = {
    { 0.22, 0.30, 0.00, 1.2, 1.00 }, { 0.71, 0.24, 0.35, 1.8, 0.80 }, { 0.52, 0.47, 0.62, 1.2, 1.15 },
    { 0.86, 0.52, 0.15, 3.6, 0.70 }, { 0.33, 0.58, 0.80, 1.8, 0.75 }, { 0.12, 0.72, 0.47, 3.6, 0.60 },
    { 0.62, 0.66, 0.25, 1.2, 0.65 }, { 0.44, 0.18, 0.55, 3.6, 0.85 },
}
local NACRE_BLANC, NACRE_JAUNE = Color(255, 255, 245), Color(255, 236, 160)
-- graine 0..1 par piece : dans une grille, les cartes ne scintillent pas toutes ensemble aux memes
-- endroits (vu en jeu le 22/09 : douze chars qui clignotaient en choeur)
local graines = {}
function ST.Graine(id)
    id = tostring(id or "")
    local g = graines[id]
    if not g then
        local h = 7
        for i = 1, #id do h = (h * 31 + string.byte(id, i)) % 1000003 end
        g = (h % 997) / 997
        graines[id] = g
    end
    return g
end
ST.EFFETS = {
    heroique = {
        -- sous l'objet : lueur ivoire, cadre a sa couleur, lisere qui ondule
        socle = function(x, y, w, h, col, a, clip)
            ST.Lueur(x + w / 2, y + h * 0.4, w * 1.2, h * 0.9, col, 55 * a, clip)
            ST.Contour(x, y, w, h, ST.V(col, 0.40 * a))
            local bh = M(4)
            local by = y + h - bh
            ST.Rect(x, by, w, bh, Color(col.r, col.g, col.b, 255 * a))
            if D.animations ~= false then
                local t = RealTime()
                local n = 24
                for i = 0, n - 1 do
                    local onde = math.max(0, math.sin(((i + 0.5) / n * 1.4 - t / 1.8) * math.pi * 2)) ^ 3
                    if onde > 0.02 then ST.Rect(x + w * i / n, by, math.ceil(w / n), bh, ST.V(NACRE_BLANC, 0.85 * onde * a)) end
                end
            end
            ST.DegradeHaut(x + 1, y + h * 0.6, w - 2, h * 0.4 - bh, ST.V(col, 0.16 * a))
        end,
        -- par-dessus l'objet : les eclats
        dessus = function(x, y, w, h, a, grand, graine)
            if D.animations == false then return end
            graine = graine or 0
            local t = RealTime() + graine * 3.6
            local miroir = graine > 0.5
            local s = (grand and 1.25 or 1) * 1.45 * math.Clamp(h / M(262), 0.6, 1.3)
            for i, p in ipairs(POINTS_NACRE) do
                local fx = miroir and (1 - p[1]) or p[1]
                ST.Eclat(x + w * fx, y + h * p[2], M(15) * p[5] * s, Flash(t, p[4], p[3]) * a, i % 2 == 0 and NACRE_JAUNE or NACRE_BLANC, 0)
            end
        end,
        -- gerbe d'eclats au gain (roulette), a la place des braises rondes
        gerbe = { NACRE_BLANC, NACRE_JAUNE, NACRE_BLANC },
    },
}

--------------------------------------------------------------------------------
--                    MISE EN SCENE DES CAISSES DE PRESTIGE                    --
--------------------------------------------------------------------------------
-- 25/09, sa demande : « faut que la caisse elle en jette » (Tresor de guerre, Coffre du Marechal, Caisson
-- d'honneur, Coffre des As : C.Caisses[i].prestige). Or chaud, rayons de lumiere qui tournent derriere la
-- caisse, eclats qui s'allument sur elle, gerbe doree et eclair a l'ouverture, bouton en or.
ST.OR, ST.OR2, ST.OR_FONCE, ST.OR_TEXTE = Color(216, 178, 90), Color(246, 216, 142), Color(120, 86, 28), Color(34, 24, 8)
local OR_BLANC = Color(255, 246, 214)

-- Rayons de lumiere autour de (cx, cy) : n pinceaux additifs qui tournent lentement et s'eteignent vers
-- l'exterieur (quatre troncons de plus en plus faibles par rayon : surface.DrawPoly n'a qu'une couleur).
function ST.Rayons(cx, cy, R, k, t, col, n)
    if k <= 0.01 or D.animations == false then return end
    col, n = col or ST.OR, n or 14
    draw.NoTexture()
    surface.SetMaterial(BLANC_ADD)
    local r0 = R * 0.16
    for i = 1, n do
        local a = t * 0.10 + i / n * math.pi * 2
        local larg = (i % 2 == 0) and 0.055 or 0.035           -- un rayon sur deux plus large
        local puls = 0.65 + 0.35 * math.sin(t * 0.9 + i * 1.7)
        for seg = 0, 3 do
            local ra, rb = r0 + (R - r0) * seg / 4, r0 + (R - r0) * (seg + 1) / 4
            local ka = k * puls * (1 - seg / 4) ^ 1.6 * 0.32
            if ka > 0.004 then
                surface.SetDrawColor(Comp(col.r * ka), Comp(col.g * ka), Comp(col.b * ka), 255)
                local c1, s1 = math.cos(a - larg), math.sin(a - larg)
                local c2, s2 = math.cos(a + larg), math.sin(a + larg)
                -- sommets dans le sens des aiguilles d'une montre a l'ecran : dans l'autre sens, DrawPoly ne
                -- dessine rien (vu en jeu le 25/09 : aucun rayon)
                surface.DrawPoly({
                    { x = cx + c1 * rb, y = cy + s1 * rb }, { x = cx + c2 * rb, y = cy + s2 * rb },
                    { x = cx + c2 * ra, y = cy + s2 * ra }, { x = cx + c1 * ra, y = cy + s1 * ra },
                })
            end
        end
    end
end

-- Eclats qui s'allument un a un sur la caisse (coordonnees ECRAN du rectangle). s : table qui garde la
-- cadence (une par caisse dessinee) ; debit : eclats par seconde.
function ST.EclatsSur(s, x, y, w, h, debit)
    if D.animations == false then return end
    local t = RealTime()
    s.prochainEclat = s.prochainEclat or t
    if t < s.prochainEclat then return end
    s.prochainEclat = t + 1 / (debit or 5) * math.Rand(0.6, 1.4)
    ST.Emettre(1, function()
        return { x = x + w * math.Rand(0.08, 0.92), y = y + h * math.Rand(0.05, 0.75), vx = 0, vy = -M(4), r = M(math.Rand(2.4, 4.2)),
            a = math.Rand(0.7, 1), vie = math.Rand(0.7, 1.1), col = math.random() < 0.5 and OR_BLANC or ST.OR2,
            eclat = true, rot = math.Rand(-0.3, 0.3) }
    end)
end

-- Ouverture d'une caisse de prestige : eclair dore, gerbe d'eclats et braises depuis (px, py) ecran, et le son
-- du gain Heroique (celui du pack de sons s'il est la).
function ST.GerbePrestige(px, py)
    ST.Flash(ST.OR2, 0.9)
    ST.Emettre(46, function(i)
        local ang, v = math.Rand(-math.pi * 0.95, -math.pi * 0.05), M(math.Rand(160, 520))
        return { x = px + M(math.Rand(-60, 60)), y = py + M(math.Rand(-20, 20)), vx = math.cos(ang) * v, vy = math.sin(ang) * v,
            g = M(120), frein = 1.5, r = M(math.Rand(2.5, 4.8)), a = math.Rand(0.8, 1), vie = math.Rand(1.0, 1.9),
            col = i % 3 == 0 and OR_BLANC or ST.OR2, eclat = true, rot = math.Rand(-0.4, 0.4) }
    end)
    ST.Emettre(70, function()
        local ang, v = math.Rand(-math.pi, 0), M(math.Rand(60, 360))
        return { x = px + M(math.Rand(-110, 110)), y = py + M(math.Rand(-20, 20)), vx = math.cos(ang) * v, vy = math.sin(ang) * v,
            g = M(80), frein = 1.3, r = M(math.Rand(1, 3)), a = math.Rand(0.5, 1), vie = math.Rand(0.9, 2.4),
            col = math.random() < 0.3 and OR_BLANC or ST.OR, ondule = math.Rand(1, 3), ph = math.Rand(0, 6) }
    end)
    -- 11/11 : plus le son du gain Heroique (il a son son long a lui, « un son heroique on sait pas pourquoi ») :
    -- l'ancien coup du pack, s'il est la
    local etat, ply = LBDH_Caisses.Etat, LocalPlayer()
    local p = "lbdh/caisses_pack/gain_heroique.wav"
    if not (etat and etat.sons == false) and IsValid(ply) and file.Exists("sound/" .. p, "GAME") then
        ply:EmitSound(p, 75, 100, 0.55 * (ST.volume or 1), CHAN_STATIC)
    end
end

function ST.Reflet(x, y, w, h, e)
    if e <= 0 or e >= 1 then return end
    local bande, pente = w * 0.30, h * 0.32
    local cx = x - bande - pente + (w + bande * 2 + pente * 2) * e
    local k = math.sin(e * math.pi)                       -- il s'allume puis s'eteint en traversant
    surface.SetMaterial(BLANC_ADD)
    -- trois bandes emboitees qui s'additionnent : clair au milieu, presque rien aux bords (une seule
    -- bande unie faisait une plaque grise aux bords durs, vu en jeu le 17/09)
    for _, b in ipairs({ { 1, 9 }, { 0.58, 11 }, { 0.26, 14 } }) do
        local l, dx = bande * b[1], bande * (1 - b[1]) / 2
        surface.SetDrawColor(Comp(b[2] * k), Comp(b[2] * 0.94 * k), Comp(b[2] * 0.80 * k), 255)
        surface.DrawPoly({
            { x = cx + dx + pente, y = y }, { x = cx + dx + pente + l, y = y },
            { x = cx + dx + l, y = y + h }, { x = cx + dx, y = y + h },
        })
    end
end

-- Piece de monnaie (lots d'argent, cl_apercu) : disque laiton.
function ST.Piece(x, y, d)
    draw.RoundedBox(d / 2, x, y, d, d, Color(90, 72, 36))
    draw.RoundedBox(d / 2 - 1, x + 1, y + 1, d - 2, d - 2, P.accent)
    draw.RoundedBox(d * 0.35, x + d * 0.15, y + d * 0.15, d * 0.7, d * 0.7, P.accent2)
end

-- Capitales espacees : les lettres (en capitales), leur largeur et leur hauteur, et la largeur totale,
-- mesurees une fois par texte, police et espacement (cache). Avant le 25/09, chaque titre passait a
-- chaque image par ST.Maj (une dizaine de gsub), utf8 et un GetTextSize par lettre.
local function Lettres(texte, police, espace)
    texte = texte or ""
    local cle = police .. "\1" .. espace .. "\1" .. texte
    local l = Lire(CACHE_ETIQUETTE, cle)
    if l then return l end
    surface.SetFont(police)
    l = { total = -espace }
    for _, code in utf8.codes(ST.Maj(texte)) do
        local ch = utf8.char(code)
        local w, h = surface.GetTextSize(ch)
        l[#l + 1] = { ch, w, h }
        l.total = l.total + w + espace
    end
    return Ecrire(CACHE_ETIQUETTE, cle, l)
end

-- Largeur d'un texte en capitales espacees, sans le dessiner.
function ST.LargeurEtiquette(texte, police, espace)
    if ST.V3() then return ST.Largeur(texte, police) end
    return math.max(0, Lettres(texte, police, espace or M(2)).total)
end

-- Texte en capitales espacees (titres, etiquettes, boutons). Renvoie la largeur.
-- Meme placement que l'ancien draw.SimpleText par lettre (arrondi au pixel superieur, alignement
-- vertical sur la hauteur de chaque lettre), en appels surface directs.
local SetFont, SetTextColor, SetTextPos, DrawText, ceil = surface.SetFont, surface.SetTextColor, surface.SetTextPos, surface.DrawText, math.ceil
function ST.Etiquette(texte, police, x, y, col, espace, ax, ay)
    -- v3 : un texte normal, sans capitales ni espacement
    if ST.V3() then return (ST.Texte(texte, police, x, y, col, ax, ay)) end
    espace = espace or M(2)
    local l = Lettres(texte, police, espace)
    local total = l.total
    if ax == TEXT_ALIGN_CENTER then x = x - total / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - total end
    SetFont(police)
    SetTextColor(col.r, col.g, col.b, col.a or 255)
    for i = 1, #l do
        local lettre = l[i]
        local ly = y
        if ay == TEXT_ALIGN_CENTER then ly = y - lettre[3] / 2 elseif ay == TEXT_ALIGN_BOTTOM then ly = y - lettre[3] end
        SetTextPos(ceil(x), ceil(ly))
        DrawText(lettre[1])
        x = x + lettre[2] + espace
    end
    return total
end

-- Etiquette de section : Oswald 14, tres espacee (« DERNIERS GAINS DU SERVEUR »).
function ST.Sur(texte, x, y, col, ax, ay)
    if ST.V3() then return (ST.Texte(texte, ST.Police(15, 700), x, y, col or P.dim, ax, ay)) end
    return ST.Etiquette(texte, ST.Titre(14, 500), x, y, col or P.dim, M(5), ax, ay)
end

-- Icone Phosphor de LimuleLib v3 (nom Phosphor, taille en pixels ECRAN). plein : true (Fill) ou "gras" (Bold).
-- false sans la v3, ou si le fichier de la police manque chez le joueur (pack pas telecharge : il verrait des carres
-- vides) : l'appelant dessine alors son trace d'avant.
local POLICES_ICONES = {}
local FICHIERS_ICONES = { r = { "Phosphor", "limule-phosphor.ttf" }, f = { "Phosphor-Fill", "limule-phosphor-fill.ttf" }, b = { "Phosphor-Bold", "limule-phosphor-bold.ttf" } }
function ST.Icone(nom, x, y, px, col, plein)
    local U = Limule and Limule.UI
    local g = U and U.Icon and U.Icon(nom)
    if not g then return false end
    local style = plein == "gras" and "b" or (plein and "f" or "r")
    local def = FICHIERS_ICONES[style]
    if not Dispo(def[2]) then return false end
    px = math.max(8, math.Round(px))
    local cle = style .. px
    local f = POLICES_ICONES[cle]
    if not f then
        f = "LBDH_Int_ic_" .. cle
        surface.CreateFont(f, { font = def[1], size = px, weight = 400, extended = true, antialias = true })
        POLICES_ICONES[cle] = f
    end
    draw.SimpleText(g, f, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

-- Croix de fermeture centree sur (cx, cy), demi-cote d : icone Phosphor (lisse) en v3, sinon deux traits doubles.
function ST.Croix(cx, cy, d, col)
    if ST.V3() and ST.Icone("x", cx, cy, d * 2.75, col) then return end
    surface.SetDrawColor(col)
    for i = 0, 1 do
        surface.DrawLine(cx - d + i, cy - d, cx + d + i, cy + d)
        surface.DrawLine(cx - d + i, cy + d, cx + d + i, cy - d)
    end
end

--------------------------------------------------------------------------------
--                                 BOUTONS                                     --
--------------------------------------------------------------------------------
local function TexteBouton(texte) return isfunction(texte) and texte() or texte end
ST.TexteBouton = TexteBouton

-- Entre deux couleurs. Si l'une est un voile, le resultat en est un (une couleur pleine vaut v = 1).
local function Melange(a, b, e)
    local r, g, bl = a.r + (b.r - a.r) * e, a.g + (b.g - a.g) * e, a.b + (b.b - a.b) * e
    if a.v or b.v then
        local va, vb = a.v or (a.a or 255) / 255, b.v or (b.a or 255) / 255
        return { r = r, g = g, b = bl, a = 255, v = va + (vb - va) * e }
    end
    return Color(r, g, bl, (a.a or 255) + ((b.a or 255) - (a.a or 255)) * e)
end
ST.Melange = Melange

-- Paint d'un DButton. style : plein (laiton) | contour (filet laiton) | gris (filet ivoire) |
-- texte ; actif = false le grise. Survol lisse, enfoncement d'un pixel.
-- v3 : plein (or) | or (prestige) | contour (fond Surface2, texte or) | gris (Surface2) | texte.
local function BoutonV3(s, w, h, texte, style, taille, actif)
    local f = ST.Police(taille or 16, 700)
    local r = M(6)
    if actif == false then
        ST.Boite(0, 0, w, h, P.s2, r)
        ST.Texte(TexteBouton(texte), f, w / 2, h / 2, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
    local dy = s.Depressed and 1 or 0
    local col
    if style == "plein" then
        ST.Boite(0, dy, w, h - dy, ST.Melange(P.accent, P.accent2, e), r)
        col = P.accentFg
    elseif style == "or" then
        ST.Boite(0, dy, w, h - dy, ST.Melange(ST.OR, ST.OR2, 0.25 + 0.5 * e), r)
        local t = (RealTime() % 2.6) / 0.9
        if t < 1 and D.animations ~= false then ST.Reflet(0, dy, w, h - dy, t) end
        col = ST.OR_TEXTE
    elseif style == "texte" then
        col = ST.Melange(P.dim, P.texte, e)
    else
        ST.BoiteFilet(0, dy, w, h - dy, ST.Melange(P.s2, P.s3, e), ST.Melange(P.ligne, P.ligne2, e), r)
        col = style == "contour" and P.accent or P.texte
    end
    ST.Texte(TexteBouton(texte), f, w / 2, h / 2 + dy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ST.Bouton(s, w, h, texte, style, taille, actif)
    if ST.V3() then return BoutonV3(s, w, h, texte, style, taille, actif) end
    local f = ST.Titre(taille or 16, 600)
    local esp = M((taille or 16) * 0.16)
    if actif == false then
        ST.Contour(0, 0, w, h, P.i10)
        ST.Etiquette(TexteBouton(texte), f, w / 2, h / 2, P.dim, esp, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
    local dy = s.Depressed and 1 or 0
    local col
    if style == "plein" then
        ST.Rect(0, dy, w, h - dy, Melange(P.accent, P.accent2, e))
        ST.Rect(0, dy, w, 1, ST.V(P.texte, 0.30))
        ST.Rect(0, h - 2, w, 2, ST.A(P.accentFg, 60))
        col = P.accentFg
    elseif style == "contour" then
        ST.Rect(0, dy, w, h - dy, ST.V(P.accent, 0.16 * e))
        ST.Contour(0, dy, w, h - dy, Melange(P.a60, P.accent, e))
        col = P.accent
    elseif style == "texte" then
        col = Melange(P.dim, P.texte, e)
    elseif style == "or" then
        -- caisses de prestige (25/09) : or chaud, lumiere du haut, un reflet qui traverse toutes les 2,6 s
        ST.Rect(0, dy, w, h - dy, Melange(ST.OR, ST.OR2, 0.25 + 0.5 * e))
        ST.DegradeBas(0, dy, w, (h - dy) * 0.55, ST.V(P.texte, 0.22))
        ST.Rect(0, dy, w, 1, ST.V(P.texte, 0.50))
        ST.Rect(0, h - 2, w, 2, ST.A(ST.OR_FONCE, 220))
        local t = (RealTime() % 2.6) / 0.9
        if t < 1 and D.animations ~= false then ST.Reflet(0, dy, w, h - dy, t) end
        col = ST.OR_TEXTE
    else
        ST.Rect(0, dy, w, h - dy, ST.V(P.texte, 0.09 * e))
        ST.Contour(0, dy, w, h - dy, Melange(P.i30, P.texte, e * 0.6))
        col = P.texte
    end
    ST.Etiquette(TexteBouton(texte), f, w / 2, h / 2 + dy, col, esp, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ST.LargeurBouton(texte, taille)
    if ST.V3() then return ST.Largeur(texte, ST.Police(taille or 16, 700)) + M(48) end
    return ST.LargeurEtiquette(texte, ST.Titre(taille or 16, 600), M((taille or 16) * 0.16)) + M(56)
end

-- Puce de filtre : eteinte (filet ivoire), allumee (filet et texte laiton).
function ST.Chip(s, w, h, texte, on)
    local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
    if ST.V3() then
        -- puce v3 : allumee = Surface3 et texte clair, eteinte = texte gris (fond au survol)
        if on then ST.BoiteFilet(0, 0, w, h, P.s3, P.ligne2, M(5))
        else ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s1, P.s2, e), P.ligne, M(5)) end
        ST.Texte(TexteBouton(texte), ST.Police(14, 600), w / 2, h / 2, on and P.texte or ST.Melange(P.texte2, P.texte, e), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    if on then
        ST.Cadre(0, 0, w, h, P.a14, P.accent)
    else
        ST.Cadre(0, 0, w, h, ST.V(P.texte, 0.06 * e), Melange(P.i16, P.i30, e))
    end
    ST.Etiquette(TexteBouton(texte), ST.Titre(14, 500), w / 2, h / 2, on and P.accent or Melange(P.dim, P.texte, e), M(2.2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
function ST.LargeurChip(texte)
    if ST.V3() then return ST.Largeur(texte, ST.Police(14, 600)) + M(30) end
    return ST.LargeurEtiquette(texte, ST.Titre(14, 500), M(2.2)) + M(34)
end

-- Interrupteur 44 x 22 : filet laiton, curseur a droite (laiton) quand il est allume.
function ST.Interrupteur(x, y, on, e)
    local w, h = M(44), M(22)
    e = e or (on and 1 or 0)
    if ST.V3() then
        -- pilule v3 : or quand c'est allume, curseur rond (pilule et point lisses de la lib)
        ST.PiluleFilet(x, y, w, h, ST.Melange(P.s3, P.accent, e), ST.Melange(P.ligne, P.accent, e))
        local d = h - M(8)
        ST.Point(x + M(4) + (w - M(8) - d) * e + d / 2, y + h / 2, d, ST.Melange(P.dim, P.accentFg, e))
        return w
    end
    ST.Contour(x, y, w, h, on and P.accent or P.i30)
    local d = h - M(6)
    ST.Rect(x + M(3) + (w - M(6) - d) * e, y + M(3), d, d, Melange(P.dim, P.accent, e))
    return w
end

-- Case a cocher laiton.
function ST.Case(x, y, d, on)
    if ST.V3() and not on then ST.BoiteFilet(x, y, d, d, P.s2, P.ligne2, M(4)) return end
    if on then
        if ST.V3() then
            ST.Boite(x, y, d, d, P.accent, M(4))
            -- coche Phosphor (lisse) ; sans la police, le trace d'avant
            if ST.Icone("check", x + d / 2, y + d / 2, d * 0.74, P.accentFg, "gras") then return end
        else
            ST.Rect(x, y, d, d, P.accent)
        end
        surface.SetDrawColor(P.accentFg)
        for i = 0, 1 do
            surface.DrawLine(x + d * 0.22 + i, y + d * 0.52, x + d * 0.42 + i, y + d * 0.72)
            surface.DrawLine(x + d * 0.42 + i, y + d * 0.72, x + d * 0.8 + i, y + d * 0.28)
        end
    else
        ST.Cadre(x, y, d, d, P.noir, P.i30)
    end
end

-- Barre de defilement fine pour un DScrollPanel.
function ST.Defilement(parent)
    local defil = vgui.Create("DScrollPanel", parent)
    local vbar = defil:GetVBar()
    vbar:SetHideButtons(true)
    vbar:SetWide(M(4))
    vbar:DockMargin(M(10), 0, 0, 0)
    vbar.Paint = function(_, w, h)
        if ST.V3() then ST.Pilule(0, 0, w, h, P.s1) return end   -- v3 : rail et poignee en pilules opaques
        ST.Rect(0, 0, w, h, P.i8)
    end
    vbar.btnGrip.Paint = function(s, w, h)
        local actif = s:IsHovered() or s.Depressed
        if ST.V3() then ST.Pilule(0, 0, w, h, actif and P.ligne2 or P.s3) return end
        ST.Rect(0, 0, w, h, actif and P.accent or P.i30)
    end
    return defil
end

--------------------------------------------------------------------------------
--                               CARTE D'OBJET                                 --
--------------------------------------------------------------------------------
-- Carte de l'ebauche E : filet ivoire, lisere de rarete en bas, halo derriere l'arme,
-- petite etiquette de rarete, visuel, arme (Oswald), skin (Barlow), valeur en bas a droite.
-- o : objet du catalogue. x, y locaux ; ox, oy = coin ecran du panel (3D) ; opts :
--   chance = "0,6 %" (a la place de la valeur), valeur = false, possede = bool, sel = bool,
--   gagne = bool, grand = bool (roulette : pas de valeur), survolE = 0..1, barre = 0..1
--   (boutons au survol : la valeur s'efface), clip = {x1,y1,x2,y2}, alpha = 0..1
function ST.CarteObjet(o, x, y, w, h, ox, oy, opts)
    opts = opts or {}
    local col = ST.CouleurRarete(o.rarete)
    local a = opts.alpha or 1
    local e = opts.survolE or 0
    local grand = opts.grand
    local function A(c, k)
        if c.v then return ST.V(c, c.v * a * (k or 1)) end
        return Color(c.r, c.g, c.b, (c.a or 255) * a * (k or 1))
    end
    local clipCarte = { ox + x, oy + y, ox + x + w, oy + y + h }
    if opts.clip then
        clipCarte = { math.max(clipCarte[1], opts.clip[1]), math.max(clipCarte[2], opts.clip[2]),
            math.min(clipCarte[3], opts.clip[3]), math.min(clipCarte[4], opts.clip[4]) }
    end
    local chaud = opts.sel or opts.gagne
    local effet = ST.EFFETS[o.rarete]

    if ST.V3() then
        -- v3 (07/11, vérif v3) : carte opaque à coins ronds, filet (or si choisie ou gagnante), halo de rareté doux
        -- derrière l'arme, trait de rareté en pilule. Plus de voiles ni de dégradés : leurs coins carrés
        -- débordaient de l'arrondi. Le fond reste opaque sur une carte pâlie (pièce possédée).
        local fa = math.min(1, a / 0.45)
        ST.BoiteFilet(x, y, w, h, ST.A(ST.Melange(P.s1, P.s2, e), 255 * fa),
            ST.A(chaud and P.accent or ST.Melange(P.ligne, P.ligne2, e), 255 * fa), M(8))
        local halo = chaud and P.accent or ST.Melange(P.texte, col, 0.72)
        ST.Lueur(x + w / 2, y + h * 0.38, w * 1.1, h * 0.9, halo, (chaud and 90 or (45 + 40 * e)) * a, clipCarte)
        local bh = M(effet and 4 or 3)
        local bx, bw, by = x + M(10), w - M(20), y + h - M(6) - bh
        if effet then ST.Lueur(x + w / 2, y + h * 0.4, w, h * 0.8, col, 50 * a, clipCarte) end
        ST.Pilule(bx, by, bw, bh, ST.A(col, 255 * a))
        if effet and D.animations ~= false then
            -- Héroïque « Nacre » : le liseré ondule en blanc, entre les deux bouts ronds de la pilule
            local t, n = RealTime(), 24
            local x0, lw = bx + bh, bw - bh * 2
            for i = 0, n - 1 do
                local onde = math.max(0, math.sin(((i + 0.5) / n * 1.4 - t / 1.8) * math.pi * 2)) ^ 3
                if onde > 0.02 then ST.Rect(x0 + lw * i / n, by, math.ceil(lw / n), bh, ST.V(NACRE_BLANC, 0.85 * onde * a)) end
            end
        end
    else
    -- fond, lumiere qui tombe du haut, halo derriere l'arme, filets. Le halo prend la teinte de la
    -- rarete (choix du 17/09 : il detache les armes sombres que les lampes n'eclairent pas), fondue
    -- dans l'ivoire pour rester desaturee ; laiton si la carte est choisie ou gagnante.
    ST.Rect(x, y, w, h, A(P.noir, 0.4))
    ST.DegradeBas(x + 1, y + 1, w - 2, h * 0.46, ST.V(P.texte, 0.06 * a))
    -- la rarete monte du lisere du bas : une lueur douce, plus vive au survol
    ST.DegradeHaut(x + 1, y + h * 0.52, w - 2, h * 0.48 - M(3), ST.V(col, (0.11 + 0.07 * e) * a))
    local halo = chaud and P.accent or ST.Melange(P.texte, col, 0.72)
    ST.Lueur(x + w / 2, y + h * 0.38, w * 1.3, h, halo, (chaud and 110 or (70 + 50 * e)) * a, clipCarte)
    ST.Contour(x, y, w, h, A(chaud and P.accent or ST.Melange(P.i10, P.a60, e)))
    if effet then
        effet.socle(x, y, w, h, col, a, clipCarte)
    else
        ST.Rect(x, y + h - M(3), w, M(3), A(col))
    end
    end

    local pad = M(grand and 20 or 16)
    ST.Etiquette(ST.Rarete(o.rarete).nom, ST.Police(grand and 11 or 10, 600), x + pad, y + pad, A(col), M(grand and 2.8 or 2.4))
    if opts.sel then
        ST.Case(x + w - M(12) - M(22), y + M(10), M(22), true)
    elseif opts.possede then
        ST.Etiquette("Possédé", ST.Police(10, 600), x + w - pad, y + pad, A(P.accent), M(2), TEXT_ALIGN_RIGHT)
    end

    -- arme (ou nom seul pour un extra / un lot), skin
    local titre = o.titre
    if not titre or titre == "" or titre == "Extra" or titre == "Lot" then titre = nil end
    local fa = ST.Titre(grand and 21 or 18, 500)
    local fs = ST.Police(grand and 15 or 14, 400)
    local hA, hS = M(grand and 28 or 24), M(grand and 22 or 20)
    local ty = y + h - M(3) - (grand and M(16) or M(44)) - hA - hS
    local maxW = w - pad * 2
    ST.Texte(ST.Tronquer(titre or o.nom or "", fa, maxW), fa, x + pad, ty, A(opts.possede == false and P.texte2 or P.texte))
    ST.Texte(ST.Tronquer(titre and (o.nom or "") or (o.type == "lot" and "Lot" or "Extra"), fs, maxW), fs, x + pad, ty + hA, A(P.dim))

    -- valeur (ou chance) en bas a droite ; elle s'efface quand les boutons de survol montent
    local va = 1 - (opts.barre or 0)
    if not grand and va > 0.02 then
        local by = y + h - M(3) - M(11)
        if opts.chance then
            ST.Texte(opts.chance, ST.Titre(17, 500), x + w - pad, by, A(P.texte2, va), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        elseif opts.valeur == true then   -- (03/10, sa demande) plus de cote sur les cartes, sauf si demandee
            local v = LBDH_Caisses.ValeurObjet(o)
            if v > 0 then
                local fp = ST.Titre(12, 500)
                local pw = ST.LargeurEtiquette("pts", fp, M(1.2))
                ST.Etiquette("pts", fp, x + w - pad, by - M(2), A(P.dim, va), M(1.2), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                ST.Texte(LBDH_Caisses.Nombre(v), ST.Titre(17, 500), x + w - pad - pw - M(5), by, A(P.texte, va), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            end
        end
    end

    -- visuel : entre l'etiquette et le nom, leve de quelques pixels au survol
    local vy = y + pad + M(20)
    local vh = ty - M(10) - vy
    local vx, vw = x + M(12), w - M(24)
    if vh > M(20) then
        local lever = M(5) * e
        -- (pas d'ombre portee sous l'arme : essayee le 17/09, avec et sans sol eclaire ; sur une carte
        -- noire elle ne se lit pas, et la forcer donnait une barre lumineuse sous chaque arme)
        LBDH_Caisses.DessinerVisuel(o, ox + vx, oy + vy - lever, vw, vh, clipCarte, a, vx, vy - lever)
    end
    -- les eclats passent PAR-DESSUS l'objet (ils brillent sur lui)
    if effet then effet.dessus(x, y, w, h, a, grand, ST.Graine(o.id)) end
end

