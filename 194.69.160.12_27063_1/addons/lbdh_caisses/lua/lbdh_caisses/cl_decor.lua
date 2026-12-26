-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_decor.lua
--[[
    LBDH - Caisses : decor anime de la vitrine et caisses en images (02/10).

    Sa demande, apres trois series d'ebauches (CAISSES-VITRINE-ANIMEE-EBAUCHES.html, son choix « A · Voile ») :
    garder l'interface actuelle, mettre derriere un depot anime et, a la place des modeles 3D, les caisses
    de sa reference (images detourees). Trois ambiances selon l'heure du serveur, reglables dans la Gestion :
      jour  : crepuscule, soleil bas, rayons qui balaient, poussiere doree, eclats sur les flaques, oiseaux
      brume : nappes de brume qui traversent le depot, lumiere qui respire, oiseaux
      nuit  : pluie, eclaboussures, deux lanternes qui vacillent, projecteurs, lueurs lointaines du front
    et, derriere la caisse, de la brume au sol et des lumieres floues. Le depot couvre tout l'ecran de l'onglet
    Caisses ; un voile (voile.png) l'assombrit sous la fiche, le fil, le rail et la barre, pour que tout reste lisible.
    Rien ne suit la souris (retire le 02/10 : « ça fait bouger ou trembler le menu »).

    02/10 soir (« améliore le fond encore », ebauches CAISSES-RETOUCHES-EBAUCHES.html, il a tout pris) :
      Profondeur       : chaque decor est decoupe en 6 plans selon la profondeur ; ils glissent a des vitesses
                         differentes (travelling lent, ~26 s), avec une legere avancee de la camera
      Ciel vivant      : des nuages passent derriere les tentes ; au crepuscule leur ombre glisse sur le sol
      Le front au loin : colonnes de fumee derriere le camp, lueurs d'artillerie a l'horizon ; avions au crepuscule ;
                         la nuit, fusees eclairantes qui descendent et eclairent le depot, tracantes au loin
    Les effets du ciel et du front sont glisses ENTRE les plans (derriere les tentes).

    Images : materials/lbdh/caisses/decor/ (jour.jpg, brume.jpg, nuit.jpg 1920x1080 ; plans <decor>_c0.jpg et
    <decor>_c1..5.png ; tache.png, voile.png, nuages.png, fumee.png ; par caisse caisse_<id>.png + caisse_<id>_mini.png ;
    guitare.png + guitare_mini.png). Sans les plans : l'image plate d'avant ; sans image du tout (pack pas a jour),
    RIEN ne change : fond noir et caisses 3D d'avant. Un joueur peut couper le decor (reglages du menu, cookie
    lbdh_caisses_decor).
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P

local DEC = LBDH_Caisses.Decor or {}
LBDH_Caisses.Decor = DEC

local DOSSIER = "lbdh/caisses/decor/"

-- Les trois decors. u, v : positions dans l'image (0..1). decal : cadrage propre au decor (fraction de
-- l'ecran) pour que la caisse, a gauche, tombe sur le sol libre (la nuit : la lanterne gauche sort du
-- cadre, la droite passe derriere la fiche). kb : travelling lent (zoom de -> a, deplacement x y).
DEC.DECORS = {
    jour = { image = "jour.jpg", zoom = 1, x = 0, y = 0, kb = { 1.02, 1.06, -0.005, -0.003, 38 }, ox = 0.34, oy = 0.30,
        lum = 0.9, caisse = 0.98, soleil = { 0.338, 0.185 } },
    brume = { image = "brume.jpg", zoom = 1.2, x = 0, y = -0.09, kb = { 1.03, 1.06, 0.005, -0.003, 48 }, ox = 0.5, oy = 0.6,
        lum = 0.76, caisse = 0.86 },
    nuit = { image = "nuit.jpg", zoom = 1.32, x = -0.156, y = 0, kb = { 1.0, 1.025, 0, -0.002, 50 }, ox = 0.5, oy = 0.6,
        lum = 0.95, caisse = 0.68, lanternes = { { 0.239, 0.685 }, { 0.712, 0.683 } } },
}

-- Plans de chaque decor (caisses-da-ebauches/livrer_decor.py, profondeur estimee en local par Depth Anything V2) :
-- { x, y, w, h, f } en pixels de l'image 1920x1080 ; f = profondeur moyenne du plan (0 = ciel, 1 = premier plan).
-- Plan 1 = <decor>_c0.jpg (ciel et lointain, plein, demi-resolution), plans 2..6 = <decor>_c1..5.png (recadres ;
-- sous les objets plus proches, chacun garde une bande de fond reconstitue : rien ne se troue quand ils glissent).
DEC.COUCHES = {
    jour = { { 0, 0, 1920, 1080, 0.008 }, { 0, 64, 1920, 597, 0.067 }, { 0, 70, 1920, 660, 0.120 }, { 0, 618, 1920, 257, 0.309 }, { 0, 734, 1920, 294, 0.549 }, { 0, 872, 1920, 208, 0.830 } },
    brume = { { 0, 0, 1920, 1080, 0.033 }, { 0, 316, 1920, 390, 0.080 }, { 0, 318, 1920, 468, 0.179 }, { 0, 323, 1920, 567, 0.327 }, { 0, 420, 1920, 620, 0.505 }, { 0, 875, 1920, 205, 0.747 } },
    nuit = { { 0, 0, 1920, 1080, 0.022 }, { 0, 156, 1920, 577, 0.130 }, { 0, 227, 1920, 587, 0.206 }, { 0, 500, 1920, 432, 0.399 }, { 0, 501, 1920, 540, 0.613 }, { 0, 914, 1920, 166, 0.855 } },
}
-- Glissement : un plan de facteur g = sqrt(f) se decale de A * g px (a 1080p) et grossit de Zd * g, autour du point
-- (px, py) de l'ecran, sur une periode de T s. marge : zoom de plus sur le tout, pour que les bords ne se decouvrent pas.
DEC.PROF = { A = 22, T = 26, Zd = 0.03, marge = 1.035, px = 0.5, py = 0.62 }

-- Rapport largeur / hauteur des images de caisses (fichiers livres avec le pack).
DEC.CAISSES = {
    campagne = 846 / 520, arsenal_us = 857 / 520, arsenal_de = 817 / 520, extras = 734 / 520, tresor = 715 / 520,
}
-- Objets dessines en image plutot qu'en modele (02/10 soir : « l'image de la guitare est mal faite ») : rapport
-- largeur / hauteur. guitare.png = rendu du vrai modele du jeu (Martin D-45), bois patine (son choix « B »).
DEC.OBJETS = { guitare = 1002 / 751 }

local mats = {}
local function Mat(nom, drapeaux)
    local m = mats[nom]
    if m == nil then
        m = false
        -- 29/11 (audit perf) : la version VTF compressee (meme nom, .vmt), quand le pack la fournit, se charge en
        -- quelques ms au lieu de 30 a 70 et prend 4 a 8 fois moins de memoire video ; sinon l'image d'origine.
        local vmt = DOSSIER .. string.StripExtension(nom)
        if file.Exists("materials/" .. vmt .. ".vmt", "GAME") then
            local essai = Material(vmt)
            if essai and not essai:IsError() then m = essai end
        elseif file.Exists("materials/" .. DOSSIER .. nom, "GAME") then
            local essai = Material(DOSSIER .. nom, drapeaux or "smooth")
            if essai and not essai:IsError() then m = essai end
        end
        mats[nom] = m
    end
    return m or nil
end
DEC.Mat = Mat

-- Le joueur peut couper le decor (reglages du menu).
DEC.coupe = cookie.GetNumber("lbdh_caisses_decor", 1) == 0
function DEC.Couper(non)
    DEC.coupe = non and true or false
    cookie.Set("lbdh_caisses_decor", DEC.coupe and "0" or "1")
end

-- Les six plans du decor, ou nil s'il en manque un (on garde alors l'image plate).
local function Plans(nom)
    local L = DEC.COUCHES[nom]
    if not L then return nil end
    local liste = {}
    for k = 1, #L do
        local m = Mat(nom .. "_c" .. (k - 1) .. (k == 1 and ".jpg" or ".png"))
        if not m then return nil end
        liste[k] = m
    end
    return liste
end

--------------------------------------------------------------------------------
--                       AMBIANCE SELON L'HEURE DU SERVEUR                     --
--------------------------------------------------------------------------------
-- Minute du jour sur le serveur (0..1439), publiee par sv_gestion.lua ; a defaut, l'horloge du joueur.
function DEC.MinuteServeur()
    local m = GetGlobal2Int("lbdh_caisses_minute", -1)
    if m >= 0 then return m end
    local t = os.date("*t")
    return t.hour * 60 + t.min
end

-- Ambiance du moment : forcee dans la Gestion, sinon la derniere dont l'heure est passee. Avant la
-- premiere (l'apres-midi) : la premiere ; apres minuit : la derniere de la veille.
function DEC.AmbianceA(m)
    local A = C.Ambiance or {}
    if DEC.DECORS[A.force or ""] then return A.force end
    local seuils = {}
    for _, nom in ipairs({ "jour", "brume", "nuit" }) do
        if isnumber(A[nom]) then seuils[#seuils + 1] = { A[nom], nom } end
    end
    if #seuils == 0 then return "jour" end
    table.sort(seuils, function(a, b) return a[1] < b[1] end)
    local a = m >= 720 and seuils[1][2] or seuils[#seuils][2]
    for _, s in ipairs(seuils) do if m >= s[1] then a = s[2] end end
    return a
end

function DEC.Ambiance() return DEC.AmbianceA(DEC.MinuteServeur()) end

-- Le decor est-il dessine ? (onglet Caisses, images presentes, pas coupe par le joueur)
function DEC.Actif(ecran)
    if DEC.coupe then return false end
    if ecran and ecran ~= "caisses" then return false end
    local nom = DEC.Ambiance()
    local d = DEC.DECORS[nom]
    return d ~= nil and (Plans(nom) ~= nil or Mat(d.image) ~= nil)
end

--------------------------------------------------------------------------------
--                                  EFFETS                                     --
--------------------------------------------------------------------------------
-- 02/10 soir, apres son essai en solo : « plus animé derrière la caisse ». Derriere la caisse (moitie gauche) :
-- brume au sol qui passe, lumieres floues qui flottent (bokeh) ; puis par ambiance : rayons qui balaient et vols
-- d'oiseaux (crepuscule), nappes plus denses et lumiere qui respire (brume), projecteurs qui fouillent le ciel (nuit).
-- Plus d'effet de profondeur a la souris (« ça fait bouger ou trembler le menu »).
local R = math.Rand
local SIM = {}   -- etat des effets de l'ambiance en cours (recree a chaque changement d'ambiance ou de taille)
function DEC.Sim() return SIM end   -- (lu par le banc)

local TEINTES = {   -- brume au sol, lumieres floues
    jour = { sol = { 215, 182, 135 }, solA = { 0.10, 0.17 }, flou = { 255, 205, 140 }, flouK = { 0.05, 0.12 } },
    brume = { sol = { 214, 220, 216 }, solA = { 0.16, 0.26 }, flou = { 200, 215, 225 }, flouK = { 0.04, 0.08 } },
    nuit = { sol = { 120, 132, 155 }, solA = { 0.08, 0.14 }, flou = { 255, 180, 110 }, flouK = { 0.05, 0.11 } },
}

-- Ciel vivant : nuages plus sombres que le ciel (un nuage pale sur un ciel pale ne se voit pas), effaces vers
-- l'horizon (fraction de l'ecran). Le front au loin : colonnes de fumee en fraction de l'ECRAN (la ou le ciel se
-- voit : au-dessus de la caisse, a gauche de la fiche ; la base cachee derriere les tentes), lueurs a l'horizon.
-- plan : le front passe juste apres ce plan (au crepuscule, devant la tente du fond : le grand pan de tente de
-- gauche cache le ciel ; ailleurs derriere tout le camp).
local CIEL = {
    jour = { nuage = { 118, 90, 80 }, nuageA = 0.55, horizon = 0.42, fumee = { 56, 49, 45 }, fumeeA = 0.55, plan = 2,
        colonnes = { { 0.41, 0.47, 1 }, { 0.48, 0.45, 0.75 }, { 0.03, 0.40, 0.6 } }, lueur = 0.18, hz = 0.42 },
    brume = { nuage = { 150, 156, 160 }, nuageA = 0.34, horizon = 0.5, fumee = { 118, 118, 116 }, fumeeA = 0.26, plan = 1,
        colonnes = { { 0.10, 0.47, 0.8 }, { 0.30, 0.45, 0.65 } }, lueur = 0.22, hz = 0.46 },
    nuit = { nuage = { 66, 78, 104 }, nuageA = 0.5, horizon = 0.3, fumee = { 22, 22, 26 }, fumeeA = 0.6, plan = 1,
        colonnes = { { 0.37, 0.36, 1 }, { 0.30, 0.35, 0.7 } }, lueur = 0.42, hz = 0.34 },
}

local function Nouvelles(nom, w, h)
    local s = { nom = nom, t = 0, w = w, h = h }
    local T = TEINTES[nom]
    -- derriere la caisse : brume au sol et lumieres floues, dans la moitie gauche
    s.sol = {}
    for i = 1, 8 do s.sol[i] = { x = R(-w * 0.1, w * 0.62), y = R(h * 0.58, h * 0.72), rx = R(260, 520), ry = R(40, 80), v = R(6, 18), a = R(T.solA[1], T.solA[2]), ph = R(0, 6.3) } end
    s.flous = {}
    for i = 1, 22 do s.flous[i] = { x = R(0, w * 0.56), y = R(h * 0.14, h * 0.7), r = R(14, 52), vx = R(-5, 9), vy = -R(2, 9), k = R(T.flouK[1], T.flouK[2]), ph = R(0, 6.3) } end
    if nom == "jour" then
        s.poussiere = {}
        for i = 1, 110 do s.poussiere[i] = { x = R(0, w * (i <= 75 and 0.6 or 1)), y = R(0, h), vx = R(4, 14), vy = -R(3, 12), r = R(0.6, 2.2), ph = R(0, 6.3) } end
        s.eclats = {}
        for i = 1, 22 do s.eclats[i] = { x = R(0, w * 0.52), y = R(h * 0.64, h * 0.8), ph = R(0, 6.3), v = R(0.6, 2) } end
    elseif nom == "brume" then
        s.nappes = {}
        for i = 1, 26 do
            local derriere = i > 18   -- les dernieres restent derriere la caisse
            s.nappes[i] = { x = R(-w * 0.12, w * (derriere and 0.55 or 1.12)), y = R(h * (derriere and 0.4 or 0.3), h * (derriere and 0.7 or 0.82)),
                rx = R(380, 900), ry = R(70, 160), v = R(8, derriere and 16 or 34), a = R(0.06, derriere and 0.16 or 0.13), derriere = derriere }
        end
    elseif nom == "nuit" then
        s.gouttes, s.ronds = {}, {}
        for i = 1, 240 do
            local v = R(1300, 2000)
            s.gouttes[i] = { x = R(-90, w + 90), y = R(0, h), v = v, l = 14 + v / 70, sol = R(h * 0.67, h * 0.86) }
        end
        s.eclair, s.prochain = 0, R(3, 8)
    end
    -- vols d'oiseaux (crepuscule et brume) : un groupe de temps en temps
    s.oiseaux, s.vol = {}, R(3, 8)
    -- ciel vivant : deux couches de nuages (grande et lente, petite et plus rapide)
    s.nuages = { { u = math.random(), v = 6, e = 1, a = 1, y = -0.18 }, { u = math.random(), v = 11, e = 0.72, a = 0.7, y = -0.05 } }
    s.ombre = 0
    -- le front au loin
    s.fumees, s.flash, s.flashProchain = {}, 0, R(2, 5)
    s.avions, s.avionsProchain = {}, R(6, 12)
    s.fusees, s.fuseeProchaine, s.tracantes, s.tracProchaine = {}, R(1.5, 4), {}, R(2, 5)
    return s
end

--------------------------------------------------------------------------------
--                                  DESSIN                                     --
--------------------------------------------------------------------------------
local LUEUR = Material("sprites/light_glow02_add")
-- degrade additif (opaque a gauche) : faisceaux des projecteurs
local FAISCEAU = CreateMaterial("lbdh_decor_faisceau", "UnlitGeneric", { ["$basetexture"] = "gui/gradient", ["$additive"] = 1,
    ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1 })

local function Lueur(x, y, w, h, r, g, b, k)
    if k <= 0 then return end
    surface.SetMaterial(LUEUR)
    surface.SetDrawColor(r * k, g * k, b * k, 255)
    surface.DrawTexturedRect(x - w / 2, y - h / 2, w, h)
end

-- Faisceau partant de (ox, oy) dans la direction a (degres, ecran : -90 = vers le haut), opaque a la base.
local function Faisceau(ox, oy, a, long, larg, r, g, b, k)
    local rad = math.rad(a)
    surface.SetMaterial(FAISCEAU)
    surface.SetDrawColor(r * k, g * k, b * k, 255)
    surface.DrawTexturedRectRotated(ox + math.cos(rad) * long / 2, oy + math.sin(rad) * long / 2, long, larg, -a)
end

-- Rectangle de l'image a l'ecran : remplissage (« cover »), cadrage du decor, travelling (nombres a virgule : l'image
-- est dessinee par coordonnees de texture, elle glisse sans sauter d'un pixel a l'autre). marge : zoom en plus.
local function Cadre(d, w, h, t, marge)
    local iw, ih = 1920, 1080
    local base = math.max(w / iw, h / ih)
    local kb = d.kb
    local p = (1 - math.cos(t / kb[5] * math.pi)) / 2           -- aller-retour adouci
    local z = d.zoom * (kb[1] + (kb[2] - kb[1]) * p) * (marge or 1)
    local lw, lh = iw * base * z, ih * base * z
    local x = w * d.ox - lw * d.ox + w * (d.x + kb[3] * p)
    local y = h * d.oy - lh * d.oy + h * (d.y + kb[4] * p)
    return { x = x, y = y, lw = lw, lh = lh }
end

-- Glissement d'un plan de facteur g (0 = ciel immobile, 1 = premier plan) : decalage dx (px) et grossissement s.
local function Glisse(t, g, h)
    local P = DEC.PROF
    local a = t / P.T * math.pi * 2
    return P.A * h / 1080 * math.sin(a) * g, 1 + P.Zd * (1 - math.cos(a)) / 2 * g
end

-- Point (u, v) de l'image -> ecran, sur un plan de facteur g (g = 0 : l'image plate, sans glissement).
local function Ecran(c, u, v, g, t, w, h)
    local dx, s = Glisse(t, g or 0, h)
    local px, py = w * DEC.PROF.px, h * DEC.PROF.py
    return px + (c.x + u * c.lw - px) * s + dx, py + (c.y + v * c.lh - py) * s
end

-- Toute la texture dans le rectangle a virgule (x0, y0)-(x1, y1), borne a l'ecran : la virgule passe dans les
-- coordonnees de texture (DrawTexturedRect arrondit au pixel : le plan avancerait par sauts).
local function RectFin(x0, y0, x1, y1, w, h)
    local X0, Y0 = math.max(0, math.ceil(x0)), math.max(0, math.ceil(y0))
    local X1, Y1 = math.min(w, math.floor(x1)), math.min(h, math.floor(y1))
    if X1 <= X0 or Y1 <= Y0 then return end
    local lw, lh = x1 - x0, y1 - y0
    surface.DrawTexturedRectUV(X0, Y0, X1 - X0, Y1 - Y0, (X0 - x0) / lw, (Y0 - y0) / lh, (X1 - x0) / lw, (Y1 - y0) / lh)
end

local function Plan(mat, c, L, t, w, h, l)
    local g = math.sqrt(L[5])
    local x0, y0 = Ecran(c, L[1] / 1920, L[2] / 1080, g, t, w, h)
    local x1, y1 = Ecran(c, (L[1] + L[3]) / 1920, (L[2] + L[4]) / 1080, g, t, w, h)
    surface.SetMaterial(mat)
    surface.SetDrawColor(l, l, l, 255)
    RectFin(x0, y0, x1, y1, w, h)
end

-- Voile de lisibilite : voile.png, calcule d'avance (caisses-da-ebauches/voile.py) pour un assombrissement VISIBLE
-- continu (le moteur melange l'alpha en lumiere lineaire : un degrade d'alpha lineaire suivi d'un aplat faisait une
-- « grosse barre qui coupe », vue en jeu le 02/10). Sans le fichier : des bandes etroites a l'alpha corrige.
local function Voile(w, h)
    local v = Mat("voile.png")
    if v then
        surface.SetMaterial(v)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)
        return
    end
    local f = P.fond
    local n = 48
    for i = 0, n - 1 do
        local x = (i + 0.5) / n
        local t = math.Clamp((x - 0.25) / 0.32, 0, 1)
        local vis = 0.78 * t * t * (3 - 2 * t)
        if vis > 0.004 then
            surface.SetDrawColor(f.r, f.g, f.b, ST.Ombre(vis))
            surface.DrawRect(math.floor(w * i / n), 0, math.ceil(w / n) + 1, h)
        end
    end
    ST.DegradeHaut(0, h * 0.58, w, h * 0.42, f, ST.Ombre(0.9))
end

-- Brume au sol et lumieres floues, derriere la caisse (toutes les ambiances).
local function Derriere(nom, w, h, t, dt, tache)
    local T = TEINTES[nom]
    for _, b in ipairs(SIM.sol) do
        b.x = b.x + b.v * dt
        local rw, rh = ST.M(b.rx) * 2, ST.M(b.ry) * 2
        if b.x - rw / 2 > w * 0.66 then b.x = -rw / 2 end
        local a = b.a * (0.7 + 0.3 * math.sin(t * 0.35 + b.ph))
        if tache then
            surface.SetMaterial(tache)
            surface.SetDrawColor(T.sol[1], T.sol[2], T.sol[3], 255 * a)
            surface.DrawTexturedRect(b.x - rw / 2, b.y - rh / 2, rw, rh)
        end
    end
    for _, q in ipairs(SIM.flous) do
        q.x = q.x + (q.vx + math.sin(t * 0.3 + q.ph) * 4) * dt
        q.y = q.y + (q.vy + math.cos(t * 0.25 + q.ph) * 3) * dt
        if q.y < h * 0.08 or q.x > w * 0.6 or q.x < -60 then q.x, q.y = R(0, w * 0.56), R(h * 0.55, h * 0.72) end
        local d = ST.M(q.r) * 2
        Lueur(q.x, q.y, d, d, T.flou[1], T.flou[2], T.flou[3], q.k * (0.55 + 0.45 * math.sin(t * 0.8 + q.ph)))
    end
end

-- Vols d'oiseaux : un groupe traverse le ciel de temps en temps (silhouettes en V qui battent des ailes).
local function Oiseaux(w, h, dt, sombre)
    SIM.vol = SIM.vol - dt
    if SIM.vol <= 0 then
        SIM.vol = R(14, 26)
        local y, v, n = R(h * 0.1, h * 0.28), R(70, 120), math.random(3, 6)
        for i = 1, n do
            SIM.oiseaux[#SIM.oiseaux + 1] = { x = -R(20, 140) - i * R(18, 40), y = y + R(-30, 30), v = v * R(0.92, 1.08), e = R(5, 8), ph = R(0, 6.3), f = R(6, 9) }
        end
    end
    surface.SetDrawColor(sombre[1], sombre[2], sombre[3], sombre[4])
    for i = #SIM.oiseaux, 1, -1 do
        local o = SIM.oiseaux[i]
        o.x = o.x + o.v * dt
        o.y = o.y + math.sin(o.x * 0.01 + o.ph) * 6 * dt
        if o.x > w + 40 then table.remove(SIM.oiseaux, i) else
            local e = ST.M(o.e)
            local aile = math.sin(SIM.t * o.f + o.ph) * e * 0.55
            surface.DrawLine(o.x - e, o.y - aile, o.x, o.y + e * 0.25)
            surface.DrawLine(o.x, o.y + e * 0.25, o.x + e, o.y - aile)
            surface.DrawLine(o.x - e, o.y - aile + 1, o.x, o.y + e * 0.25 + 1)
            surface.DrawLine(o.x, o.y + e * 0.25 + 1, o.x + e, o.y - aile + 1)
        end
    end
end

-- Deux projecteurs fouillent le ciel derriere la caisse (nuit).
local function Projecteurs(w, h, t)
    for _, pj in ipairs({ { 0.07, 0.52, -78, 0.0 }, { 0.43, 0.5, -104, 2.1 } }) do
        local ox, oy = w * pj[1], h * pj[2]
        local a = pj[3] + 24 * math.sin(t * 0.17 + pj[4])
        local long = h * 0.95
        Faisceau(ox, oy, a, long, ST.M(150), 150, 165, 205, 0.05)
        Faisceau(ox, oy, a, long, ST.M(70), 175, 190, 230, 0.08)
        Faisceau(ox, oy, a, long * 0.9, ST.M(26), 200, 212, 240, 0.10)
        Lueur(ox, oy, ST.M(120), ST.M(70), 190, 200, 235, 0.25)
    end
end

-- Ciel vivant : nuages.png (1024x512, raccord sans couture, charge « noclamp » : la texture se repete) qui defile
-- par ses coordonnees de texture (a la virgule : pas de saut d'un pixel a l'autre), par bandes horizontales dont
-- l'alpha tombe vers l'horizon (ils ne debordent pas sur le lointain du plan du ciel). Les plans suivants les cachent.
local BANDES_CIEL = 12
local function Nuages(nom, w, h, dt)
    local tex = Mat("nuages.png", "smooth noclamp")
    if not tex then return end
    local Q = CIEL[nom]
    local k = h / 1080
    local bas = math.floor(h * Q.horizon)
    surface.SetMaterial(tex)
    for _, L in ipairs(SIM.nuages) do
        local tw = w * 1.1 * L.e             -- une tuile : largeur a l'ecran (hauteur = la moitie)
        local th = tw / 2
        L.u = (L.u + dt * L.v * k / tw) % 1
        local ty = th * L.y
        for j = 0, BANDES_CIEL - 1 do
            local y0, y1 = math.floor(bas * j / BANDES_CIEL), math.floor(bas * (j + 1) / BANDES_CIEL)
            local m = (y0 + y1) / 2 / bas
            local fondu = m < 0.75 and 1 or math.max(0, 1 - (m - 0.75) / 0.25)
            local a = 255 * Q.nuageA * L.a * fondu
            if a > 1 and y1 > y0 then
                surface.SetDrawColor(Q.nuage[1], Q.nuage[2], Q.nuage[3], a)
                surface.DrawTexturedRectUV(0, y0, w, y1 - y0, L.u, (y0 - ty) / th, L.u + w / tw, (y1 - ty) / th)
            end
        end
    end
end

-- Ombre des nuages qui glisse sur le sol (crepuscule), apres les plans ; le haut de la bande s'adoucit.
local function OmbresNuages(w, h, dt)
    local tex = Mat("nuages.png", "smooth noclamp")
    if not tex then return end
    local tw = 2600 * h / 1080
    SIM.ombre = (SIM.ombre + dt * 9 * h / 1080 / tw) % 1
    surface.SetMaterial(tex)
    local haut, fondu = h * 0.56, h * 0.06
    for j = 0, 5 do
        local y0 = math.floor(j < 5 and haut + fondu * j / 5 or haut + fondu)
        local y1 = math.floor(j < 5 and haut + fondu * (j + 1) / 5 or h)
        if y1 > y0 then
            surface.SetDrawColor(0, 0, 0, 255 * 0.22 * (j < 5 and (j + 1) / 6 or 1))
            surface.DrawTexturedRectUV(0, y0, w, y1 - y0, SIM.ombre, (y0 - h * 0.5) / (tw / 2), SIM.ombre + w / tw, (y1 - h * 0.5) / (tw / 2))
        end
    end
end

-- Le front au loin (derriere le camp) : colonnes de fumee, lueurs d'artillerie ; avions (crepuscule) ; fusees
-- eclairantes et tracantes (nuit). dx : glissement du plan des tentes.
local function Front(nom, w, h, t, dt)
    local Q = CIEL[nom]
    local k = h / 1080
    local dx = Glisse(t, 0.3, h)
    local fumee = Mat("fumee.png")
    -- colonnes de fumee : des bouffees qui montent, grossissent, derivent avec le vent
    for _, c in ipairs(Q.colonnes) do
        if #SIM.fumees < 160 and math.random() < dt * 5 * c[3] then
            SIM.fumees[#SIM.fumees + 1] = { x = c[1] * w + R(-10, 10) * k, y = c[2] * h, r = R(26, 44) * c[3] * k, vy = -R(26, 40) * c[3] * k,
                vx = R(4, 12) * k, vie = 0, max = R(12, 17), f = c[3] }
        end
    end
    if fumee then surface.SetMaterial(fumee) end
    for i = #SIM.fumees, 1, -1 do
        local p = SIM.fumees[i]
        p.vie = p.vie + dt
        if p.vie > p.max then table.remove(SIM.fumees, i) else
            p.x = p.x + (p.vx + p.vie * 3 * k) * dt
            p.y = p.y + p.vy * dt
            p.r = p.r + 7 * dt * p.f * k
            if fumee then
                local a = math.min(1, p.vie / 1.2) * (1 - p.vie / p.max) * Q.fumeeA
                surface.SetDrawColor(Q.fumee[1], Q.fumee[2], Q.fumee[3], 255 * a)
                surface.DrawTexturedRect(p.x + dx - p.r, p.y - p.r, p.r * 2, p.r * 2)
            end
        end
    end
    if nom == "nuit" then   -- le pied des colonnes rougeoie
        for _, c in ipairs(Q.colonnes) do
            Lueur(c[1] * w + dx, c[2] * h + 10 * k, 260 * k, 90 * k, 255, 120, 50, 0.22 + 0.06 * math.sin(t * 3.1 + c[1] * 9))
        end
    end
    -- lueurs d'artillerie a l'horizon (parfois doublees)
    SIM.flashProchain = SIM.flashProchain - dt
    if SIM.flashProchain <= 0 then SIM.flashProchain, SIM.flash, SIM.flashX, SIM.flashDouble = R(3.5, 8), 1, R(0.15, 0.95), math.random() < 0.5 end
    if SIM.flash > 0 then
        SIM.flash = SIM.flash - dt / 1.4
        local e = 1 - SIM.flash
        local a = e < 0.06 and e / 0.06 or ((SIM.flashDouble and e > 0.3 and e < 0.4) and 0.8 or math.max(0, 1 - (e - 0.06) / 0.5))
        Lueur(SIM.flashX * 0.55 * w + dx, Q.hz * h, 700 * k, 220 * k, 255, 190, 120, Q.lueur * a)
    end
    if nom == "jour" then
        -- une formation d'avions passe de temps en temps, tres haut
        SIM.avionsProchain = SIM.avionsProchain - dt
        if SIM.avionsProchain <= 0 then
            SIM.avionsProchain = R(26, 40)
            local y = R(h * 0.1, h * 0.2)
            for _, o in ipairs({ { 0, 0 }, { -34, -12 }, { -34, 12 }, { -68, -24 }, { -68, 24 } }) do
                SIM.avions[#SIM.avions + 1] = { x = (-80 + o[1]) * k, y = y + o[2] * k, v = 46 * k }
            end
        end
        surface.SetDrawColor(40, 32, 28, 190)
        for i = #SIM.avions, 1, -1 do
            local a = SIM.avions[i]
            a.x = a.x + a.v * dt
            if a.x > w + 100 * k then table.remove(SIM.avions, i) else
                surface.DrawRect(a.x - 7 * k, a.y - 1 * k, 14 * k, 2 * k)
                surface.DrawRect(a.x - 1.5 * k, a.y - 9 * k, 3 * k, 18 * k)
                surface.DrawRect(a.x - 7 * k, a.y - 3 * k, 2 * k, 6 * k)
            end
        end
    elseif nom == "nuit" then
        -- fusees eclairantes, dans la trouee de ciel entre la tente et le camion (le reste du ciel est sous la barre)
        SIM.fuseeProchaine = SIM.fuseeProchaine - dt
        if SIM.fuseeProchaine <= 0 then
            SIM.fuseeProchaine = R(9, 15)
            SIM.fusees[#SIM.fusees + 1] = { x = R(w * 0.3, w * 0.48), y = R(h * 0.1, h * 0.14), vie = 0, max = 13, ph = R(0, 6.3) }
        end
        -- tracantes : rafales de cinq, vertes ou rouges
        SIM.tracProchaine = SIM.tracProchaine - dt
        if SIM.tracProchaine <= 0 then
            SIM.tracProchaine = R(2.5, 6)
            local x0, dir = R(w * 0.3, w * 0.5), math.random() < 0.5 and 1 or -1
            local col = math.random() < 0.5 and { 140, 255, 150 } or { 255, 120, 80 }
            for i = 0, 4 do
                SIM.tracantes[#SIM.tracantes + 1] = { x = x0, y = h * 0.3, vx = dir * R(300, 420) * k, vy = -R(120, 200) * k, vie = -i * 0.09, col = col }
            end
        end
        for i = #SIM.tracantes, 1, -1 do
            local p = SIM.tracantes[i]
            p.vie = p.vie + dt
            if p.vie > 1.1 then table.remove(SIM.tracantes, i) elseif p.vie >= 0 then
                p.vy = p.vy + 120 * k * dt
                p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
                local a = 1 - p.vie / 1.1
                surface.SetDrawColor(p.col[1], p.col[2], p.col[3], 255 * a)
                surface.DrawLine(p.x, p.y, p.x - p.vx * 0.03, p.y - p.vy * 0.03)
                surface.DrawLine(p.x, p.y + 1, p.x - p.vx * 0.03, p.y - p.vy * 0.03 + 1)
                Lueur(p.x, p.y, 16 * k, 16 * k, p.col[1], p.col[2], p.col[3], 0.5 * a)
            end
        end
        for i = #SIM.fusees, 1, -1 do
            local f = SIM.fusees[i]
            f.vie = f.vie + dt
            if f.vie >= f.max then table.remove(SIM.fusees, i) else
                f.y = f.y + 16 * k * dt
                f.x = f.x + math.sin(f.vie * 0.7 + f.ph) * 9 * k * dt
                local a = math.min(1, f.vie / 0.6) * math.min(1, (f.max - f.vie) / 2) * (0.88 + 0.12 * math.sin(f.vie * 23))
                f.a = a
                -- le filet de fumee laisse en montant
                if fumee then
                    surface.SetMaterial(fumee)
                    for j = 1, 6 do
                        local r = (6 + j * 3) * k
                        surface.SetDrawColor(190, 190, 200, 255 * 0.16 * a * (1 - j / 7))
                        surface.DrawTexturedRect(f.x + math.sin(j * 1.3 + f.ph) * 4 * k - r, f.y - j * 30 * k - r, r * 2, r * 2)
                    end
                end
                Lueur(f.x, f.y, 70 * k, 70 * k, 255, 250, 225, a)
                Lueur(f.x, f.y, 420 * k, 420 * k, 255, 235, 190, 0.32 * a)
            end
        end
    end
end

-- La lumiere des fusees eclairantes sur tout le depot (apres les plans).
local function LumiereFusees(w, h)
    local k, fx = 0, w / 2
    for _, f in ipairs(SIM.fusees) do if (f.a or 0) > k then k, fx = f.a, f.x end end
    if k > 0 then Lueur(fx, h * 0.3, w * 1.8, h * 1.6, 170, 175, 190, 0.2 * k) end
end

-- Le decor entier, sur tout l'ecran (fond du menu). e : fondu d'ouverture du menu (0..1).
function DEC.Dessiner(w, h, e)
    local nom = DEC.Ambiance()
    local d = DEC.DECORS[nom]
    if not d then return false end
    local plans = Plans(nom)
    local mat = not plans and Mat(d.image) or nil
    if not plans and not mat then return false end
    local dt = math.min(FrameTime(), 0.05)
    if not SIM.nom or SIM.nom ~= nom or SIM.w ~= w or SIM.h ~= h then SIM = Nouvelles(nom, w, h) end
    SIM.t = SIM.t + dt
    local t = SIM.t
    local anim = ST.Design.animations ~= false
    local ta = anim and t or 0
    if not anim then dt = 0 end
    local l = 255 * d.lum * (e or 1)
    local tache = Mat("tache.png")
    local Q = CIEL[nom]

    -- l'image : par plans qui glissent (sinon l'image plate) ; le ciel vivant et le front se glissent entre eux
    local c = Cadre(d, w, h, ta, plans and DEC.PROF.marge or 1)
    local function E(u, v, g) return Ecran(c, u, v, plans and g or 0, ta, w, h) end
    if plans then
        local L = DEC.COUCHES[nom]
        Plan(plans[1], c, L[1], ta, w, h, l)
        if nom == "jour" then   -- le halo du soleil appartient au ciel : nuages et fumees passent DEVANT
            local sx, sy = E(d.soleil[1], d.soleil[2], 0.09)
            Lueur(sx, sy, ST.M(900), ST.M(900), 255, 200, 140, 0.42 + (anim and 0.05 * math.sin(t * 0.5) or 0))
        end
        Nuages(nom, w, h, dt)
        if anim then
            if nom == "nuit" then Projecteurs(w, h, t) end
            if nom ~= "nuit" then Oiseaux(w, h, dt, nom == "jour" and { 28, 22, 18, 210 } or { 40, 44, 46, 170 }) end
            if Q.plan == 1 then Front(nom, w, h, t, dt) end
        end
        for k = 2, #plans do
            Plan(plans[k], c, L[k], ta, w, h, l)
            if anim and k == Q.plan then Front(nom, w, h, t, dt) end
        end
        if nom == "jour" then OmbresNuages(w, h, dt) end
    else
        surface.SetMaterial(mat)
        surface.SetDrawColor(l, l, l, 255)
        surface.DrawTexturedRectUV(0, 0, w, h, math.max(0, -c.x / c.lw), math.max(0, -c.y / c.lh), math.min(1, (w - c.x) / c.lw), math.min(1, (h - c.y) / c.lh))
    end

    if nom == "jour" then
        local sx, sy = E(d.soleil[1], d.soleil[2], 0.09)
        if not plans then Lueur(sx, sy, ST.M(900), ST.M(900), 255, 200, 140, 0.42 + (anim and 0.05 * math.sin(t * 0.5) or 0)) end
        if anim then
            -- rayons : le halo du soleil etire, tourne vers le sol ; ils balaient lentement et respirent
            for i, r in ipairs({ { 22, 70, 9 }, { 38, 110, 12 }, { 55, 60, 8 }, { 71, 130, 14 }, { 88, 80, 10 }, { 104, 120, 13 }, { 123, 60, 9 }, { 140, 90, 11 } }) do
                local ang = r[1] + 6 * math.sin(t * 0.11 + i * 0.9)
                local a = math.rad(ang)
                local long = ST.M(1500)
                local k = 0.12 + 0.08 * math.sin(t / r[3] * math.pi * 2 + i)
                surface.SetMaterial(LUEUR)
                surface.SetDrawColor(255 * k, 205 * k, 140 * k, 255)
                surface.DrawTexturedRectRotated(sx + math.cos(a) * long * 0.45, sy + math.sin(a) * long * 0.45, long, ST.M(r[2]) * 1.6, -ang)
            end
            if not plans then Oiseaux(w, h, dt, { 28, 22, 18, 210 }) end
            Derriere(nom, w, h, t, dt, tache)
            for _, q in ipairs(SIM.poussiere) do
                q.x = q.x + (q.vx + math.sin(t * 0.6 + q.ph) * 6) * dt
                q.y = q.y + (q.vy + math.cos(t * 0.5 + q.ph) * 4) * dt
                if q.y < -10 or q.x > w + 20 then q.x, q.y = R(0, w * 0.7), h + 10 end
                local k = math.max(0.12, 1 - math.Distance(q.x, q.y, sx, sy) / ST.M(1100)) * (0.6 + 0.4 * math.sin(t * 1.3 + q.ph))
                Lueur(q.x, q.y, q.r * ST.M(7), q.r * ST.M(7), 255, 222, 165, 0.55 * k)
            end
            for _, s in ipairs(SIM.eclats) do
                local a = math.max(0, math.sin(t * s.v + s.ph)) ^ 6
                if a > 0.02 then
                    surface.SetDrawColor(255, 235, 190, 200 * a)
                    surface.DrawRect(s.x - ST.M(5) * a, s.y, ST.M(10) * a, 1)
                    surface.DrawRect(s.x, s.y - ST.M(3) * a, 1, ST.M(6) * a)
                end
            end
        end
    elseif nom == "brume" then
        if anim then
            -- une lumiere froide respire derriere la caisse, comme un soleil voile
            Lueur(w * 0.27, h * 0.4, ST.M(1200), ST.M(760), 205, 215, 225, 0.07 + 0.05 * math.sin(t * 0.4))
            if not plans then Oiseaux(w, h, dt, { 40, 44, 46, 170 }) end
            Derriere(nom, w, h, t, dt, tache)
            for _, b in ipairs(SIM.nappes) do
                b.x = b.x + b.v * dt
                local rw, rh = ST.M(b.rx) * 2, ST.M(b.ry) * 2
                if b.x - rw / 2 > (b.derriere and w * 0.66 or w) then b.x = -rw / 2 b.y = R(h * (b.derriere and 0.4 or 0.3), h * (b.derriere and 0.7 or 0.82)) end
                local a = b.a * (0.75 + 0.25 * math.sin(t * 0.2 + b.x * 0.002))
                if tache then
                    surface.SetMaterial(tache)
                    surface.SetDrawColor(210, 216, 212, 255 * a)
                    surface.DrawTexturedRect(b.x - rw / 2, b.y - rh / 2, rw, rh)
                else
                    Lueur(b.x, b.y, rw, rh, 210, 216, 212, a * 0.6)
                end
            end
        end
    elseif nom == "nuit" then
        -- deux projecteurs fouillent le ciel derriere la caisse (avec les plans : deja dessines, derriere les tentes)
        if anim and not plans then Projecteurs(w, h, t) end
        -- lanternes qui vacillent (et la caisse avec elles : DEC.teinte, lue par le dessin des caisses) ; elles
        -- suivent le plan des lanternes
        local f = 0.84 + 0.07 * math.sin(t * 7.3) + 0.05 * math.sin(t * 13.7 + 1.3) + 0.04 * math.sin(t * 29.1 + 0.4) + R(-0.025, 0.025)
        if not anim then f = 0.88 end
        for i, lp in ipairs(d.lanternes) do
            local lx, ly = E(lp[1], lp[2], 0.78)
            local g = f * (i == 1 and 1 or 0.96)
            Lueur(lx, ly, ST.M(420) * (0.94 + g * 0.08), ST.M(420) * (0.94 + g * 0.08), 255, 175, 95, 0.5 * g)
        end
        DEC.flamme = f
        if anim then
            Derriere(nom, w, h, t, dt, tache)
            surface.SetDrawColor(185, 200, 228, 62)
            for _, q in ipairs(SIM.gouttes) do
                q.y = q.y + q.v * dt
                q.x = q.x - q.v * 0.16 * dt
                if q.y > q.sol then
                    if #SIM.ronds < 70 and math.random() < 0.5 then SIM.ronds[#SIM.ronds + 1] = { x = q.x, y = q.sol, r = 1, a = 0.5 } end
                    q.x, q.y, q.sol = R(-90, w + 90), -R(40, 240), R(h * 0.67, h * 0.86)
                end
                surface.DrawLine(q.x, q.y, q.x + q.l * 0.16, q.y - q.l)
            end
            for i = #SIM.ronds, 1, -1 do
                local s = SIM.ronds[i]
                s.r, s.a = s.r + 26 * dt, s.a - 1.4 * dt
                if s.a <= 0 then table.remove(SIM.ronds, i) else
                    surface.SetDrawColor(200, 210, 230, 255 * s.a)
                    surface.DrawLine(s.x - s.r, s.y, s.x + s.r, s.y)
                    surface.DrawLine(s.x - s.r * 0.6, s.y - s.r * 0.18, s.x + s.r * 0.6, s.y - s.r * 0.18)
                end
            end
            -- lueurs lointaines du front : deux eclats rapprochees, toutes les 6 a 14 s
            SIM.prochain = SIM.prochain - dt
            if SIM.prochain <= 0 then SIM.prochain, SIM.eclair = R(6, 14), 1.3 end
            if SIM.eclair > 0 then
                SIM.eclair = SIM.eclair - dt
                local k = 1.3 - SIM.eclair
                local a = (k < 0.1 and k / 0.1) or (k < 0.26 and 1 - (k - 0.1) / 0.16 * 0.85) or (k < 0.42 and 0.15 + (k - 0.26) / 0.16 * 0.5) or math.max(0, 0.65 - (k - 0.42) * 0.75)
                Lueur(w * 0.55, -h * 0.05, w * 1.4, h * 1.0, 150, 170, 220, 0.45 * a)
            end
            if plans then LumiereFusees(w, h) end
        end
    end

    Voile(w, h)
    return true
end

-- Lumiere du decor sur la caisse de la vitrine (0..1) ; la nuit, elle suit les lanternes.
function DEC.TeinteCaisse()
    local nom = DEC.Ambiance()
    if nom == "nuit" then return 0.58 + (DEC.flamme or 0.88) * 0.12 end
    local d = DEC.DECORS[nom]
    return d and d.caisse or 1
end

--------------------------------------------------------------------------------
--                            CAISSES EN IMAGES                                --
--------------------------------------------------------------------------------
-- Image de la caisse c (la petite pour le rail), ou nil (pas d'image : modele 3D comme avant).
function DEC.ImageCaisse(c, h)
    if not c or not DEC.CAISSES[c.id] then return nil end
    if h and h < ST.M(150) then
        local mini = Mat("caisse_" .. c.id .. "_mini.png")
        if mini then return mini end
    end
    return Mat("caisse_" .. c.id .. ".png")
end

-- Les appelants donnent des coordonnees ECRAN (celles qu'attendait cam.Start3D du modele 3D). Dans un Paint VGUI,
-- surface.* ajoute la position du panneau : en jeu la caisse sortait decalee de la position de sa scene (sous la
-- barre RELANCER) et celles du rail sortaient de leur tuile (rail vide), bug vu sur sa capture du 02/10. Un maillage,
-- lui, est dessine en coordonnees ecran (comme ST.PolyAA) : on dessine donc l'image en quadrilatere.
local matsEcran = {}
local function MatEcran(nom, mat)
    local m = matsEcran[nom]
    if not m then
        m = CreateMaterial("lbdh_decor_ecran_" .. string.gsub(nom, "%W", "_"), "UnlitGeneric", { ["$basetexture"] = "vgui/white",
            ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1 })
        m:SetTexture("$basetexture", mat:GetTexture("$basetexture"))
        matsEcran[nom] = m
    end
    return m
end
local POS = Vector(0, 0, 0)
local function QuadEcran(m, x, y, w, h, r, g, b, a)
    render.SetMaterial(m)
    mesh.Begin(MATERIAL_QUADS, 1)
        POS:SetUnpacked(x, y, 0) mesh.Position(POS) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        POS:SetUnpacked(x + w, y, 0) mesh.Position(POS) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        POS:SetUnpacked(x + w, y + h, 0) mesh.Position(POS) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        POS:SetUnpacked(x, y + h, 0) mesh.Position(POS) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.End()
end

-- Meme contrat que LBDH_Caisses.DessinerCaisse (cl_caisse3d.lua) : rectangle ECRAN, clip, cadre, lumiere (0..1,
-- caisse en retrait), ouverture (nil ou 0..1). La secousse arrive deja dans x, y (appelants). Renvoie false sans image.
-- DEC.teinte (0..1) : lumiere du decor sur la caisse de la vitrine, posee par l'appelant le temps du dessin.
function LBDH_Caisses.DessinerCaisseImage(c, x, y, w, h, clip, cadre, lumiere, ouverture)
    local mat = DEC.ImageCaisse(c, h)
    if not mat then return false end
    local rapport = DEC.CAISSES[c.id]
    local s = math.min(w / rapport, h) * 1.08 / (cadre or 1)
    local o = ouverture and math.Clamp(ouverture, 0, 1) or 0
    local eo = 1 - (1 - o) ^ 3
    local dh = s * (1 + 0.06 * eo)
    local dw = dh * rapport
    local cx, bas = x + w / 2, y + h / 2 + s / 2 - h * 0.04 * eo
    local k = (lumiere and lumiere < 1) and (0.25 + 0.5 * lumiere) or 1
    k = k * (DEC.teinte or 1)
    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    -- ombre portee au sol, puis la caisse (pas de fondu a l'ouverture : l'ecran du resultat la garde « ouverte » 8 s)
    local tache = Mat("tache.png")
    if tache then QuadEcran(MatEcran("tache.png", tache), cx - dw * 0.5, bas - dh * 0.09, dw, dh * 0.2, 0, 0, 0, 200 * (1 - 0.5 * eo)) end
    local mini = h < ST.M(150) and Mat("caisse_" .. c.id .. "_mini.png") ~= nil
    QuadEcran(MatEcran("caisse_" .. c.id .. (mini and "_mini" or ""), mat), cx - dw / 2, bas - dh, dw, dh, 255 * k, 255 * k, 255 * k, 255)
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
    return true
end

-- Objet en image (DEC.OBJETS : la guitare), meme contrat que DessinerVisuel : rectangle ECRAN, clip, alpha. Centre,
-- proportions gardees, la petite image dans les petits cadres (cartes, roulette). Renvoie false sans image.
function LBDH_Caisses.DessinerObjetImage(nom, x, y, w, h, clip, alpha)
    local rapport = DEC.OBJETS[nom]
    if not rapport then return false end
    local grand = Mat(nom .. ".png")
    if not grand then return false end
    local mini = h < ST.M(150) and Mat(nom .. "_mini.png") or nil
    local dw = w * 0.92
    local dh = dw / rapport
    if dh > h * 0.92 then dh = h * 0.92 dw = dh * rapport end
    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    QuadEcran(MatEcran(nom .. (mini and "_mini" or ""), mini or grand), x + (w - dw) / 2, y + (h - dh) / 2, dw, dh, 255, 255, 255, 255 * math.Clamp(alpha or 1, 0, 1))
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
    return true
end

--------------------------------------------------------------------------------
--                  PRECHARGEMENT PENDANT L'ECRAN DE CHARGEMENT               --
--------------------------------------------------------------------------------
-- 29/11 (audit perf) : a la premiere ouverture du menu, les 6 plans du decor (PNG de 1920 px) et les images des
-- caisses se chargeaient d'un coup, 27 a 70 ms de jeu fige chacun (journaux lbdh_freeze de la prod : 382 saccades
-- le 18/10 rien que pour les plans). Ce fichier est lu pendant l'ecran de chargement : on y charge le decor de
-- l'ambiance du moment (horloge du joueur, celle du serveur n'est pas encore arrivee), les effets et les caisses.
-- ~30 Mo de memoire video ; les deux autres ambiances restent chargees a la demande (~18 Mo chacune).
-- Recharge a chaud (deploiement SFTP), rien n'est refait : le joueur est en jeu, le gel se verrait.
-- lbdh_caisses_prechargement 0 coupe le prechargement (au prochain chargement).
local cvPrecharge = CreateClientConVar("lbdh_caisses_prechargement", "1", true, false,
    "Caisses : precharger le decor et les images des caisses pendant l'ecran de chargement")

local function Precharger()
    if not cvPrecharge:GetBool() or DEC.coupe then return end
    if IsValid(LocalPlayer()) then return end
    local t0, n = SysTime(), 0
    local function charger(nom) if Mat(nom) then n = n + 1 end end
    local amb = DEC.Ambiance()
    local d = DEC.DECORS[amb]
    if d then
        if not Plans(amb) then charger(d.image) else n = n + #DEC.COUCHES[amb] end
    end
    for _, nom in ipairs({ "tache.png", "voile.png", "fumee.png" }) do charger(nom) end
    Mat("nuages.png", "smooth noclamp")
    for id in pairs(DEC.CAISSES) do
        charger("caisse_" .. id .. ".png")
        charger("caisse_" .. id .. "_mini.png")
    end
    MsgC(Color(210, 160, 50), "[LBDH Caisses] ", color_white, string.format("prechargement : %d image(s), decor %s, %d ms\n",
        n, tostring(amb), math.Round((SysTime() - t0) * 1000)))
end

local okPre, errPre = pcall(Precharger)
if not okPre then ErrorNoHalt("[LBDH Caisses] prechargement : " .. tostring(errPre) .. "\n") end

