-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_commun.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- CE QUE LES ÉCRANS DE LA COURSE PARTAGENT : couleurs, polices, textes, noms. Charte : l'or agit, le cyan glacé informe.

if SERVER then return end

local L = ARK_LUGE

function L.S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
local S = L.S

L.COL = {
    OR = Color(232, 168, 72), GLACE = Color(143, 208, 255), GLACE_T = Color(191, 229, 255), TEXTE = Color(232, 238, 246),
    MUET = Color(146, 160, 181), PALE = Color(216, 224, 236), BLANC = Color(255, 255, 255), NOIR = Color(0, 0, 0), ENCRE = Color(26, 18, 6),
    VERRE = Color(13, 17, 25), ROUGE = Color(226, 84, 84), FILET = Color(255, 255, 255, 23),
}

-- Une police GMod se donne en hauteur de cellule, pas en corps : le facteur de la famille rend la taille des maquettes.
local CELLULE = { ["Poppins"] = 1.762, ["Chakra Petch"] = 1.814, ["Chinese Rocks Rg"] = 1.2 }
local POLICES = {
    ARK_Luge_Titre   = { "Chinese Rocks Rg", 44, 500 },
    ARK_Luge_Compte  = { "Chinese Rocks Rg", 190, 500 },
    ARK_Luge_Place   = { "Chakra Petch", 64, 700 },
    ARK_Luge_Gros    = { "Chakra Petch", 30, 600 },
    ARK_Luge_Moyen   = { "Chakra Petch", 21, 600 },
    ARK_Luge_Chiffre = { "Chakra Petch", 15, 600 },
    ARK_Luge_Touche  = { "Chakra Petch", 13, 600 },
    ARK_Luge_Fort    = { "Poppins", 17, 600 },
    ARK_Luge_Corps   = { "Poppins", 15, 500 },
    ARK_Luge_CorpsB  = { "Poppins", 15, 700 },
    ARK_Luge_Petit   = { "Poppins", 13, 500 },
}
-- Chaque police a son double flou : l'ombre qui garde un texte blanc lisible sur la neige.
local FLOU = {}
for nom in pairs(POLICES) do FLOU[nom] = nom .. "_F" end
local function Polices()
    for nom, d in pairs(POLICES) do
        local t = { font = d[1], size = S(d[2] * CELLULE[d[1]]), weight = d[3], antialias = true, extended = true }
        surface.CreateFont(nom, t)
        t.blursize = math.min(12, math.max(2, S(d[2] * 0.16)))
        surface.CreateFont(FLOU[nom], t)
    end
    -- panneaux posés dans la map : taille fixe, indépendante de l'écran
    surface.CreateFont("ARK_Luge_Map_Titre", { font = "Chinese Rocks Rg", size = 120, weight = 500, antialias = true, extended = true })
    surface.CreateFont("ARK_Luge_Map_Gros", { font = "Chakra Petch", size = 92, weight = 600, antialias = true, extended = true })
    surface.CreateFont("ARK_Luge_Map_Corps", { font = "Poppins", size = 58, weight = 500, antialias = true, extended = true })
    surface.CreateFont("ARK_Luge_Map_CorpsB", { font = "Poppins", size = 58, weight = 700, antialias = true, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_Luge_Polices", Polices)

-- ── Dessiner sans rien allouer ──────────────────────────────────────────────

local ombre, encre, plat = Color(0, 0, 0, 200), Color(0, 0, 0), Color(0, 0, 0)

--- Texte avec une ombre double, une douce et une nette : lisible sur la neige, sans bloc derrière.
function L.Texte(txt, police, x, y, col, ax, ay, a)
    a = a or 255
    ombre.a = a * a / 255                            -- elle s'éteint avant le texte, sinon il grisaille en partant
    draw.SimpleText(txt, FLOU[police], x, y + 1, ombre, ax, ay)
    ombre.a = ombre.a * 0.7
    draw.SimpleText(txt, police, x + 1, y + 1, ombre, ax, ay)
    encre.r, encre.g, encre.b, encre.a = col.r, col.g, col.b, (col.a or 255) * a / 255
    return draw.SimpleText(txt, police, x, y, encre, ax, ay)
end
--- Texte sans ombre, pour les panneaux.
function L.Ecrire(txt, police, x, y, col, ax, ay, a)
    encre.r, encre.g, encre.b, encre.a = col.r, col.g, col.b, (col.a or 255) * (a or 255) / 255
    return draw.SimpleText(txt, police, x, y, encre, ax, ay)
end
function L.C(col, a)
    plat.r, plat.g, plat.b, plat.a = col.r, col.g, col.b, a or col.a
    return plat
end
function L.Large(txt, police)
    surface.SetFont(police)
    return (surface.GetTextSize(txt))
end

--- Une touche de clavier. Rend sa largeur.
function L.Touche(txt, x, y, h, a)
    a = a or 255
    local w = math.max(h * 1.1, L.Large(txt, "ARK_Luge_Touche") + S(14))
    local UI = ARK_UI
    if UI then
        UI.Draw(S(5), x, y, w, h, L.C(L.COL.NOIR, 110 * a / 255))
        UI.Draw(S(5), x, y, w, h, L.C(L.COL.BLANC, 24 * a / 255))
        UI.Out(S(5), x, y, w, h, L.C(L.COL.BLANC, 80 * a / 255), 1)
    end
    L.Texte(txt, "ARK_Luge_Touche", x + w / 2, y + h / 2 - 1, L.COL.BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, a)
    return w
end

--- La touche du joueur pour une commande du jeu (« +forward » -> « Z »).
function L.ToucheDe(commande, defaut)
    local k = input.LookupBinding(commande, true)
    if not k or k == "" then return defaut end
    if k == "SPACE" then return "ESPACE" end
    if k == "MOUSE1" then return "CLIC" end
    if k == "MOUSE2" then return "CLIC DROIT" end
    return string.upper(k)
end

-- ── Les noms ────────────────────────────────────────────────────────────────

--- « Prénom NOM » -> prénom, NOM
function L.Couper(nom)
    local p, n = string.match(nom, "^(%S+)%s+(.+)$")
    if p then return p, n end
    return nom, ""
end

--- « Prénom » léger, « NOM » gras, sur `large` pixels au plus. Rend la largeur écrite.
function L.Nom(nom, polL, polG, x, y, col, large, a, sansOmbre)
    local p, n = L.Couper(nom)
    local f = sansOmbre and L.Ecrire or L.Texte
    local w1 = L.Large(p .. " ", polL)
    if n == "" then
        if large and L.Large(p, polG) > large then p = L.Court(p, polG, large) end
        return f(p, polG, x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
    end
    if large and w1 + L.Large(n, polG) > large then n = L.Court(n, polG, large - w1) end
    f(p, polL, x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
    f(n, polG, x + w1, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
    return w1 + L.Large(n, polG)
end

local courts = {}
function L.Court(txt, police, large)
    large = math.floor(large)
    local t = courts[police] or {}
    courts[police] = t
    local cle = txt .. large
    if t[cle] then return t[cle] end
    if L.Large(txt, police) <= large then
        t[cle] = txt
        return txt
    end
    local n = utf8.len(txt) or #txt
    local r = txt
    while n > 1 and L.Large(r .. "…", police) > large do
        n = n - 1
        r = utf8.sub(txt, 1, n)
    end
    t[cle] = r .. "…"
    return t[cle]
end

local noms, nomsA = {}, 0
--- Le nom que CE joueur connaît (inconnu ou masqué : ce qu'affiche déjà sa plaque). Relu toutes les deux secondes.
function L.NomDe(ent)
    local t = RealTime()
    if t - nomsA > 2 then noms, nomsA = {}, t end
    local p = isnumber(ent) and Entity(ent) or ent
    if not IsValid(p) or not p:IsPlayer() then return "Coureur" end
    if noms[p] then return noms[p] end
    local nom
    if p:IsBot() then nom = "Robot " .. p:EntIndex()
    elseif KL_DisplayName then nom = KL_DisplayName(LocalPlayer(), p) end
    if not isstring(nom) or nom == "" or nom == "???" then nom = "Inconnu" end
    noms[p] = nom
    return nom
end

L.KMH = 0.01905 * 3.6                -- une unité = 1,905 cm

