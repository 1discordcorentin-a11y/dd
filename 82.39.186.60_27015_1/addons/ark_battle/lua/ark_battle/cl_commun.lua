-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_commun.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- CE QUE LE JOUEUR SAIT, et la carte dessinée. Les écrans lisent BN.C ; ils ne décident de rien.
--
-- L'allure est celle de l'arène : plaques sombres biseautées, coins coupés, chiffres en Chakra Petch, une couleur par
-- rareté. Une carte (bord, image, nom, phrase) coûte une trentaine de dessins : elle est peinte UNE fois dans une
-- planche, puis chaque image n'affiche plus qu'un morceau de planche par carte.

if not CLIENT then return end

local BN = ARK_BATTLE
local NET, PH, ACT, EVT = BN.NET, BN.PHASE, BN.ACT, BN.EVT

BN.C = BN.C or { phase = 0, fin = 0, camp = 0, prepa = 0, objectif = 0, essai = false, inscrits = { 0, 0 }, score = { 0, 0 },
    moi = { niv = 1, xp = 0, cout = 1, attente = 0, serie = 0, relances = 0, tombe = 0, protege = 0, touche = 0, gratuit = 0 },
    cartes = {}, reveles = {} }
local C = BN.C

BN.COULEUR = {
    texte = Color(232, 238, 246), doux = Color(200, 210, 223), autre = Color(151, 163, 181), glace = Color(143, 208, 255),
    or_ = Color(232, 168, 72), alerte = Color(236, 176, 70), danger = Color(226, 84, 84), fond = Color(9, 12, 18, 130),
    nuit = Color(17, 25, 38, 214), verre = Color(17, 25, 38, 168), ligne = Color(143, 208, 255, 50),
    carteNom = Color(243, 239, 230), carteTexte = Color(201, 198, 189), blanc = Color(255, 255, 255), touche = Color(9, 12, 18, 210),
}
local COL = BN.COULEUR
-- l'arène : plaques sombres, mon camp en clair, l'autre en gris
COL.plaque, COL.plaqueFort, COL.mien, COL.sien = Color(9, 12, 18, 204), Color(9, 12, 18, 230), Color(232, 238, 246), Color(111, 123, 140)
COL.piste = Color(232, 238, 246, 40)
-- une couleur par rareté : commune, rare, épique, légendaire, interdite
BN.RARE = { Color(169, 179, 193), Color(143, 208, 255), Color(180, 140, 240), Color(242, 165, 65), Color(224, 72, 62) }

local function S(v) return ARK_UI.S(v) end

-- ── Polices et images ───────────────────────────────────────────────────────

local FAMILLES = { t = { "Poppins", 500, 1.4 }, g = { "Poppins", 700, 1.4 }, n = { "Chakra Petch", 700, 1.3 } }
local polices = {}

--- Une police créée une fois par taille. `quoi` : t texte, g gras, n chiffres. `px` : la hauteur voulue en 1080p ;
--- elle suit la hauteur de l'écran, comme les places (ARK_UI.S), sinon le texte déborde de ses plaques.
function BN.Police(quoi, px, ombre)
    local fam = FAMILLES[quoi]
    local taille = math.max(9, math.floor(px * ScrH() / 1080 * fam[3] + 0.5))
    local nom = "ArkBattle_" .. quoi .. taille .. (ombre and "o" or "")
    if not polices[nom] then
        surface.CreateFont(nom, { font = fam[1], size = taille, weight = fam[2], antialias = true, extended = true, shadow = ombre == true })
        polices[nom] = true
    end
    return nom
end

local images = {}
--- Une image du jeu, chargée à la première demande, ou nil si elle n'est pas là.
function BN.Image(nom)
    local m = images[nom]
    if m == nil then
        m = Material("ark_battle/" .. nom)
        if not m or m:IsError() then m = false end
        images[nom] = m
    end
    return m or nil
end

-- 18/12/2026, Slayn : « les sons font un petit peu trop […] IA ». Plus de bips : chaque son est pris dans ce que les
-- joueurs ont déjà, articles 5 et 8 du Workshop ou HL2. Aucun fichier neuf. { chemin, volume, hauteur }, un ou deux.
local SONS = {
    depart       = { { "arkaia_postfx/grave_impact.wav", 0.5, 95 } },                       -- coup sourd, tambour de guerre
    fin          = { { "arkaia_postfx/grave_grondement.wav", 0.4, 95 } },
    victoire     = { { "ark_ui/ark_nature/ark_jutsu_unlock.wav", 0.5, 100 } },              -- technique apprise
    niveau       = { { "ark_ui/ark_nature/ark_jutsu_upgrade.wav", 0.45, 100 } },            -- technique montée d'un niveau
    prise        = { { "slayn/arkaia/arkaia_x/kunai_throw.wav", 0.35, 110 } },
    offre        = { { "slayn/arkaia/arkaia_papier/feuille_1.wav", 0.5, 100 } },            -- le parchemin s'ouvre
    offre_epique = { { "slayn/arkaia/arkaia_papier/feuille_1.wav", 0.5, 100 }, { "slayn/arkaia/arkaia_miscellaneous/chakra1.wav", 0.25, 105 } },
    offre_or     = { { "slayn/arkaia/arkaia_papier/feuille_1.wav", 0.5, 100 }, { "slayn/arkaia/arkaia_kiri_hachibi/startchakra2.wav", 0.3, 100 } },
    legendaire   = { { "slayn/arkaia/arkaia_kiri_hachibi/startchakra2.wav", 0.3, 90 } },
    elimination  = { { "slayn/arkaia/arkaia_combat/arkaia_coup_de_grace.wav", 0.45, 100 } },
    active_prete = { { "weapons/slam/mine_mode.wav", 0.22, 110 } },                          -- HL2 : la carte active est prête
    alerte       = { { "slayn/arkaia/arkaia_combat/arkaia_battement.wav", 0.5, 100 } },     -- hors de la zone : le cœur bat
    ouverture    = { { "ark_ui/ark_nature/ark_intro.wav", 0.45, 100 } },
    page         = { { "slayn/arkaia/arkaia_papier/page_2.wav", 0.4, 100 } },
}
local sonJoue, sonExiste = {}, {}

function BN.Son(nom, volume)
    local reglage = cookie.GetNumber("ark_battle_son", 1)
    if reglage <= 0 then return end
    local now = RealTime()
    if now - (sonJoue[nom] or -1) < 0.3 then return end          -- jamais deux fois le même en 0,3 s
    local p = LocalPlayer()
    if not IsValid(p) then return end
    sonJoue[nom] = now
    for _, s in ipairs(SONS[nom] or { { "ark_battle/" .. nom .. ".wav", 0.6, 100 } }) do
        local ok = sonExiste[s[1]]
        if ok == nil then ok = file.Exists("sound/" .. s[1], "GAME") sonExiste[s[1]] = ok end
        if ok then p:EmitSound(s[1], 0, s[3], math.min(1, s[2] * (volume or 1) * reglage), CHAN_STATIC) end
    end
end

-- ── Les formes de l'arène : coins coupés, jamais arrondis ───────────────────

-- les sommets sont réutilisés : un polygone se lit aussitôt dessiné
local sommets = {}
local function Sommets(n)
    local t = sommets[n]
    if not t then
        t = {}
        for i = 1, n do t[i] = { x = 0, y = 0, u = 0, v = 0 } end
        sommets[n] = t
    end
    return t
end
BN.Sommets = Sommets

--- Un quadrilatère aux bords haut et bas horizontaux. a et b rentrent les coins du haut (gauche, droite), c et d ceux
--- du bas : une plaque biseautée, une touche, une barre au bout coupé.
function BN.Trapeze(x, y, w, h, a, b, c, d, col)
    local t = Sommets(4)
    t[1].x, t[1].y = x + a, y
    t[2].x, t[2].y = x + w - b, y
    t[3].x, t[3].y = x + w - d, y + h
    t[4].x, t[4].y = x + c, y + h
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawPoly(t)
end

--- La forme d'une carte : coins haut droit et bas gauche coupés de k. Avec `mat`, l'image y est posée (u0..v1).
--- La couleur de dessin est celle de l'appelant.
function BN.Pans(x, y, w, h, k, mat, u0, v0, u1, v1)
    local t = Sommets(6)
    t[1].x, t[1].y = x, y
    t[2].x, t[2].y = x + w - k, y
    t[3].x, t[3].y = x + w, y + k
    t[4].x, t[4].y = x + w, y + h
    t[5].x, t[5].y = x + k, y + h
    t[6].x, t[6].y = x, y + h - k
    if mat then
        local du, dv = (u1 - u0) / w, (v1 - v0) / h
        for i = 1, 6 do
            local p = t[i]
            p.u, p.v = u0 + (p.x - x) * du, v0 + (p.y - y) * dv
        end
        surface.SetMaterial(mat)
    else
        draw.NoTexture()
    end
    surface.DrawPoly(t)
end

-- « épique » -> « ÉPIQUE » : string.upper ne connaît pas les accents
local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["î"] = "Î", ["ï"] = "Ï",
    ["ô"] = "Ô", ["û"] = "Û", ["ù"] = "Ù", ["ç"] = "Ç" }
function BN.Majuscules(s) return (string.gsub(string.upper(s), "\195[\160-\191]", ACCENTS)) end

local espaces = {}
--- Un libellé en capitales espacées. La place de chaque lettre est mesurée une fois, le dessin pose lettre à lettre.
--- `pas` à 0 : d'un seul trait (un dessin au lieu d'un par lettre), pour ce qui est à l'écran tout le combat.
function BN.Espace(texte, police, pas)
    local cle = police .. "|" .. pas .. "|" .. texte
    local e = espaces[cle]
    if e then return e end
    e = { police = police, l = {}, x = {} }
    surface.SetFont(police)
    local x = 0
    if pas <= 0 then
        e.l[1], e.x[1] = texte, 0
        x = surface.GetTextSize(texte)
    else
        for ch in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
            e.l[#e.l + 1], e.x[#e.x + 1] = ch, x
            x = x + surface.GetTextSize(ch) + pas
        end
    end
    e.w = math.max(0, x - math.max(0, pas))
    local _, h = surface.GetTextSize(texte)
    e.h = h
    espaces[cle] = e
    return e
end

function BN.Ecrire(e, x, y, col)
    surface.SetFont(e.police)
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    for i = 1, #e.l do
        surface.SetTextPos(x + e.x[i], y)
        surface.DrawText(e.l[i])
    end
end

-- ── La carte ────────────────────────────────────────────────────────────────

local mises = {}
local REF = 190                -- la largeur de référence d'une carte, en 1080p

--- La mise en page d'une carte pour une largeur : lignes, places, polices. Calculée une fois.
local function Mise(c, w)
    -- « 15 % » et « 12 s » ne se coupent jamais en fin de ligne (espace insécable)
    local phrase = string.gsub(string.gsub(BN.Phrase(c.id), "(%d) (%%)", "%1\194\160%2"), "(%d) (s%f[%A])", "%1\194\160%2")
    local cle = c.id .. w .. phrase
    local m = mises[cle]
    if m then return m end
    local k = w / REF
    local kp = k * 1080 / ScrH()        -- les polices suivent déjà l'écran : seulement la taille de la carte
    m = { h = math.floor(w * 1.5), k = k, kp = kp, coin = math.floor(24 * k + 0.5), bord = math.max(1, math.floor(2 * k + 0.5)),
        barre = math.max(2, math.floor(5 * k + 0.5)), fNom = BN.Police("n", 20 * kp), fTxt = BN.Police("t", 13 * kp),
        fGras = BN.Police("g", 13 * kp), mots = {}, noms = {} }
    m.rarete = BN.Espace(BN.Majuscules(BN.RARETES[c.r] or ""), BN.Police("n", 12 * kp), math.max(1, math.floor(1.8 * k + 0.5)))
    local gauche = math.floor(15 * k)
    local large = w - gauche * 2
    -- le nom, sur deux lignes au plus
    surface.SetFont(m.fNom)
    local ligne = ""
    for mot in string.gmatch(c.nom, "%S+") do
        local essai = ligne == "" and mot or (ligne .. " " .. mot)
        if ligne ~= "" and surface.GetTextSize(essai) > large then m.noms[#m.noms + 1] = ligne ligne = mot else ligne = essai end
    end
    m.noms[#m.noms + 1] = ligne
    -- la phrase, mot à mot : les nombres ressortent
    local pasNom, pas = math.floor(22 * k + 0.5), math.floor(17 * k + 0.5)
    local x, l = 0, 0
    surface.SetFont(m.fTxt)
    local espace = surface.GetTextSize(" ")
    for mot in string.gmatch(phrase, "[^ ]+") do
        local gras = string.find(mot, "%d") ~= nil
        local police = gras and m.fGras or m.fTxt
        surface.SetFont(police)
        local lm = surface.GetTextSize(mot)
        if x > 0 and x + lm > large then x, l = 0, l + 1 end
        m.mots[#m.mots + 1] = { mot, police, x, l, gras }
        x = x + lm + espace
    end
    -- le bloc de texte s'appuie sur le bas de la carte
    local yTxt = m.h - math.floor(18 * k) - (l + 1) * pas
    m.yNom, m.pasNom, m.gauche = yTxt - math.floor(6 * k) - #m.noms * pasNom, pasNom, gauche
    for _, t in ipairs(m.mots) do t[3], t[4] = gauche + t[3], yTxt + t[4] * pas end
    -- le dégradé sombre commence au-dessus du nom
    m.yOmbre = math.min(math.floor(m.h * 0.46), m.yNom - math.floor(40 * k))
    mises[cle] = m
    return m
end

local function Rect(x, y, w, h, col) surface.SetDrawColor(col.r, col.g, col.b, col.a) surface.DrawRect(x, y, w, h) end
local function Texte(t, police, x, y, col)
    surface.SetFont(police)
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    surface.SetTextPos(x, y)
    surface.DrawText(t)
end
BN.Rect, BN.Texte = Rect, Texte

local OMBRE, PUCE = Color(9, 12, 18, 235), Color(9, 12, 18, 200)
local VIDE = Color(26, 33, 45)

--- Peint une carte : bord à la couleur de la rareté, image, barre de rareté, puis le nom et la phrase sur le bas
--- assombri. `fois` : le nombre d'exemplaires. `opaque(oui)` est fourni par la planche : seuls le bord et l'image
--- écrivent la transparence, les coins coupés restent vides.
local function Peindre(c, x, y, w, fois, opaque)
    local m = Mise(c, w)
    local h, k, b, rar = m.h, m.coin, m.bord, BN.RARE[c.r] or BN.RARE[1]
    opaque(true)
    surface.SetDrawColor(rar.r, rar.g, rar.b, 255)
    BN.Pans(x, y, w, h, k)
    local img = BN.Image("c/" .. c.id)
    local ki = math.max(1, k - math.floor(b * 0.6))
    if img then
        surface.SetDrawColor(255, 255, 255, 255)
        BN.Pans(x + b, y + b, w - b * 2, h - b * 2, ki, img, 0, 0, 1, 1)
    else
        surface.SetDrawColor(VIDE.r, VIDE.g, VIDE.b, 255)
        BN.Pans(x + b, y + b, w - b * 2, h - b * 2, ki)
    end
    opaque(false)
    -- la barre de rareté, le long du haut, coupée avec le coin
    BN.Trapeze(x + b, y + b, w - b * 2, m.barre, 0, ki, 0, ki - m.barre, rar)
    -- le bas assombri : un dégradé, puis plein jusqu'au bord coupé
    local y0, y1 = y + m.yOmbre, y + math.floor(h * 0.7)
    if y1 <= y0 then y1 = y0 + 1 end
    local n = 14
    local pas = (y1 - y0) / n
    for i = 1, n do                     -- des bandes jointives, jamais superposées : pas de ligne plus sombre
        local ya, yb = math.floor(y0 + (i - 1) * pas), math.floor(y0 + i * pas)
        surface.SetDrawColor(OMBRE.r, OMBRE.g, OMBRE.b, OMBRE.a * (i - 0.5) / n)
        if yb > ya then surface.DrawRect(x + b, ya, w - b * 2, yb - ya) end
    end
    local t = Sommets(5)
    t[1].x, t[1].y = x + b, y1
    t[2].x, t[2].y = x + w - b, y1
    t[3].x, t[3].y = x + w - b, y + h - b
    t[4].x, t[4].y = x + b + ki, y + h - b
    t[5].x, t[5].y = x + b, y + h - b - ki
    draw.NoTexture()
    surface.SetDrawColor(OMBRE.r, OMBRE.g, OMBRE.b, OMBRE.a)
    surface.DrawPoly(t)
    -- la rareté, sur une puce sombre
    local e, px, py = m.rarete, math.floor(7 * m.k), math.floor(5 * m.k)
    local rx, ry = x + math.floor(12 * m.k), y + math.floor(15 * m.k)
    Rect(rx, ry, e.w + px * 2, e.h + py, PUCE)
    BN.Ecrire(e, rx + px, ry + math.floor(py * 0.6), rar)
    -- le nom et la phrase
    for i, nom in ipairs(m.noms) do Texte(nom, m.fNom, x + m.gauche, y + m.yNom + (i - 1) * m.pasNom, COL.carteNom) end
    for _, mot in ipairs(m.mots) do Texte(mot[1], mot[2], x + mot[3], y + mot[4], mot[5] and COL.blanc or COL.carteTexte) end
    -- plusieurs exemplaires : la marque en haut à droite, sous le coin coupé
    if fois and fois > 1 then
        local f = BN.Police("n", 14 * m.kp)
        local marque = "×" .. fois
        surface.SetFont(f)
        local tw, th = surface.GetTextSize(marque)
        local lw, lh = tw + px * 2, th + py
        local bx = x + w - math.floor(14 * m.k) - lw
        Rect(bx, ry, lw, lh, PUCE)
        Texte(marque, f, bx + px, ry + math.floor(py / 2), COL.blanc)
    end
end

--- Le cadre et l'image seuls, en petit (liste de mes cartes).
function BN.Vignette(c, x, y, w)
    local h, b = math.floor(w * 1.5), math.max(1, math.floor(w * 0.05))
    local k, rar = math.max(2, math.floor(w * 0.13)), BN.RARE[c.r] or BN.RARE[1]
    surface.SetDrawColor(rar.r, rar.g, rar.b, 255)
    BN.Pans(x, y, w, h, k)
    local img = BN.Image("c/" .. c.id)
    -- le haut de l'image : le bas est assombri pour le texte des grandes cartes
    if img then
        surface.SetDrawColor(255, 255, 255, 255)
        BN.Pans(x + b, y + b, w - b * 2, h - b * 2, math.max(1, k - b), img, 0.12, 0, 0.88, 0.62)
    else
        surface.SetDrawColor(VIDE.r, VIDE.g, VIDE.b, 255)
        BN.Pans(x + b, y + b, w - b * 2, h - b * 2, math.max(1, k - b))
    end
    return h
end

-- ── Les planches ────────────────────────────────────────────────────────────

local planches = {}
local function Puissance(v) local p = 64 while p < v do p = p * 2 end return math.min(4096, p) end

--- Peint une liste de cartes dans une texture. Chaque élément : { carte, nil, fois }.
-- Rend la planche : `mat`, `w`, `h`, et pour chaque case ses bords de texture.
function BN.Planche(nom, liste, w)
    local h, marge = math.floor(w * 1.5), 2
    local parLigne = math.max(1, math.min(#liste, math.floor(2048 / (w + marge))))
    local lignes = math.ceil(#liste / parLigne)
    local tw, th = Puissance(parLigne * (w + marge)), Puissance(lignes * (h + marge))
    local cle = nom .. "_" .. tw .. "x" .. th
    local pl = planches[cle]
    if not pl then
        local rt = GetRenderTargetEx("ark_battle_" .. cle, tw, th, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_RGBA8888)
        pl = { rt = rt, mat = CreateMaterial("ark_battle_m_" .. cle, "UnlitGeneric", { ["$basetexture"] = rt:GetName(),
            ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1 }) }
        planches[cle] = pl
    end
    pl.w, pl.h, pl.cases = w, h, {}
    -- les polices et les mises en page se préparent avant d'ouvrir la texture
    for _, e in ipairs(liste) do Mise(e[1], w) end
    -- le moteur n'écrit JAMAIS la transparence de lui-même avec ces matériaux : sans le forcer, la planche reste
    -- invisible (vu en jeu le 17/12). Bord et image la posent à 1, le reste n'y touche pas.
    local function Opaque(oui) render.OverrideAlphaWriteEnable(true, oui) end
    render.PushRenderTarget(pl.rt)
    render.Clear(0, 0, 0, 0)
    cam.Start2D()
        for i, e in ipairs(liste) do
            local x, y = ((i - 1) % parLigne) * (w + marge), math.floor((i - 1) / parLigne) * (h + marge)
            Peindre(e[1], x, y, w, e[3], Opaque)
            pl.cases[i] = { x / tw, y / th, (x + w) / tw, (y + h) / th }
        end
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    return pl
end

--- Affiche la case `i` à l'échelle `echelle`, centrée sur x, le haut en y.
function BN.DessinerCase(pl, i, xc, y, echelle, alpha)
    local u = pl.cases[i]
    if not u then return end
    local w, h = pl.w * echelle, pl.h * echelle
    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.SetMaterial(pl.mat)
    surface.DrawTexturedRectUV(xc - w / 2, y, w, h, u[1], u[2], u[3], u[4])
end

-- ── Vers le serveur ─────────────────────────────────────────────────────────

function BN.Envoyer(act, num, k)
    net.Start(NET.ACTION)
        net.WriteUInt(act, 4)
        net.WriteUInt(num or 0, 16)
        net.WriteUInt(k or 0, 2)
    net.SendToServer()
end

-- ── Depuis le serveur ───────────────────────────────────────────────────────

function BN.JeJoue() return C.camp > 0 and C.phase > 0 end

--- Le dessin n'existe que pour ceux qu'il concerne : rien d'accroché le reste du temps.
function BN.Brancher()
    if BN.JeJoue() then
        hook.Add("HUDPaint", "ARK_Battle_HUD", BN.DessinerHUD)
    else
        hook.Remove("HUDPaint", "ARK_Battle_HUD")
        C.offre, C.cartes, C.reveles = nil, {}, {}
        if BN.FermerIntro then BN.FermerIntro() end
    end
    if C.phase == PH.ATTENTE then
        hook.Add("HUDPaint", "ARK_Battle_Annonce", BN.DessinerAnnonce)
    else
        hook.Remove("HUDPaint", "ARK_Battle_Annonce")
    end
end

net.Receive(NET.ETAT, function()
    local avant, campAvant, prepaAvant = C.phase, C.camp, C.prepa
    C.phase, C.fin = net.ReadUInt(2), net.ReadFloat()
    C.inscrits[1], C.inscrits[2] = net.ReadUInt(7), net.ReadUInt(7)
    C.objectif, C.essai, C.pays = net.ReadUInt(10), net.ReadBool(), net.ReadBool()
    C.partie = net.ReadUInt(32)
    if net.ReadBool() then C.camp, C.prepa = net.ReadUInt(2), net.ReadFloat() end
    if C.phase == PH.FERME then C.camp, C.prepa = 0, 0 end
    if C.phase == PH.ATTENTE and avant ~= PH.ATTENTE then C.score[1], C.score[2] = 0, 0 end
    if C.phase ~= PH.COMBAT then C.offre = nil end
    BN.Brancher()
    BN.TextesHUD(true)
    -- l'introduction : à l'inscription, ou en entrant pendant le combat
    if BN.JeJoue() and campAvant == 0 and C.phase ~= PH.BILAN and BN.OuvrirIntro then BN.OuvrirIntro() end
    if prepaAvant > 0 and C.prepa == 0 and BN.FermerIntro then BN.FermerIntro() end
    if C.phase == PH.COMBAT and avant == PH.ATTENTE and BN.JeJoue() then BN.DebutCombat() end
end)

net.Receive(NET.SCORE, function()
    C.score[1], C.score[2] = net.ReadUInt(10), net.ReadUInt(10)
    BN.TextesHUD()
end)

net.Receive(NET.MOI, function()
    local m, niv = C.moi, C.moi.niv
    m.niv, m.xp, m.cout = net.ReadUInt(7), net.ReadUInt(16), math.max(1, net.ReadUInt(16))
    m.attente, m.serie, m.relances = net.ReadUInt(5), net.ReadUInt(7), net.ReadUInt(3)
    m.tombe, m.protege, m.touche, m.gratuit = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    m.sursaut = net.ReadUInt(6)
    m.stase = net.ReadFloat()
    if m.niv > niv and BN.JeJoue() then
        BN.Son("niveau")
        if C.phase == PH.COMBAT and BN.NiveauGagne then BN.NiveauGagne() end
    end
    BN.TextesHUD()
end)

-- Stase d'Ange gardien : le serveur coupe le mouvement (sv_declencheur, hook ARK_Battle_Stase) ; on le coupe aussi ici,
-- sinon la prédiction avance le joueur et le serveur le ramène, il tremble. L'heure de fin suffit : rien ne reste figé.
local IMMOBILE = bit.bnot(bit.bor(IN_JUMP, IN_DUCK))
hook.Add("SetupMove", "ARK_Battle_Stase", function(ply, mv)
    if CurTime() >= (C.moi.stase or 0) or ply ~= LocalPlayer() then return end
    mv:SetButtons(bit.band(mv:GetButtons(), IMMOBILE))
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    local v = mv:GetVelocity()
    v.x, v.y = 0, 0
    if v.z > 0 then v.z = 0 end
    mv:SetVelocity(v)
end)

net.Receive(NET.OFFRE, function()
    local num, fin, l = net.ReadUInt(16), net.ReadFloat(), {}
    for i = 1, net.ReadUInt(2) do l[i] = BN.Cartes[net.ReadUInt(7)] end
    if BN.OuvrirOffre then BN.OuvrirOffre(num, fin, l) end
end)

net.Receive(NET.CARTES, function()
    C.cartes = {}
    for i = 1, net.ReadUInt(6) do
        local c, n = BN.Cartes[net.ReadUInt(7)], net.ReadUInt(2)
        if c then C.cartes[#C.cartes + 1] = { c, nil, n } end
    end
end)

--- Ce que JE peux lire du nom d'un joueur, à partir de son numéro : la règle du TAB du serveur (KL_DisplayName : un
--- inconnu reste inconnu ; le staff lit comme dans le TAB). Le serveur n'envoie jamais de nom.
function BN.NomDe(i)
    local p = i and i > 0 and Entity(i)
    if not IsValid(p) or not p:IsPlayer() then return "Inconnu" end
    if p:IsBot() then return p:Nick() end
    local moi = LocalPlayer()
    local n
    if p == moi then n = p:GetNWString("CharacterName", "")
    elseif KL_DisplayName then n = KL_DisplayName(moi, p) end
    if not n or n == "" or n == "???" then return "Inconnu" end
    return n
end

net.Receive(NET.EVT, function()
    local type, nom, n = net.ReadUInt(4), net.ReadString(), net.ReadFloat()
    if type == EVT.SON then
        cookie.Set("ark_battle_son", n / 100)
        BN.Son("prise")
        return
    end
    if type == EVT.REFUS then
        -- la réponse à un appui de la carte active s'affiche en grand (cl_offre.lua), pas en plus dans le chat
        if not (BN.RefusCarte and BN.RefusCarte(nom)) then chat.AddText(COL.or_, "[" .. BN.NOM .. "] ", COL.texte, nom) end
    elseif type == EVT.REVELE then
        C.reveles[tonumber(nom) or 0] = n
    elseif type == EVT.PRISE then
        if BN.OffrePrise then BN.OffrePrise(n) end
    else
        if string.sub(nom, 1, 1) == "#" then nom = BN.NomDe(tonumber(string.sub(nom, 2))) end
        BN.Evenement(type, nom, n)
    end
end)

