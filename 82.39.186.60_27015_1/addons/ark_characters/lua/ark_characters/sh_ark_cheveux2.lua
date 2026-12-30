-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/sh_ark_cheveux2.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- DEUX COULEURS DE CHEVEUX (29/12/2026) : dégradé, mèches ou pointes.
--
-- TOUT TIENT DANS LA CHAÎNE DE COULEUR QUI VOYAGE DÉJÀ PARTOUT (subMats.hair, ark_hair_submat, ark_coupe2_teinte) :
--     "r,g,b"                      une couleur, rien ne change
--     "r,g,b|d,50,40|r,g,b"        première couleur | mode et ses deux réglages | seconde couleur
-- Aucune colonne, aucun champ réseau, et les vingt endroits qui habillent une tête la transportent sans le savoir.
-- ARK_ToVector lit les trois premiers nombres : un code qui ne connaît pas la seconde couleur montre la première.
--
-- LE RENDU. Les coupes unies portent dans leurs coordonnées de texture leur place entre la racine (u = 0) et la pointe (u = 1),
-- et la mèche à laquelle ils appartiennent (v, une valeur par mèche). Trois petits masques, communs à toutes les coupes, disent
-- quelle couleur va où ; les réglages les déplacent. La carte graphique mélange les deux couleurs : rien n'est recopié par joueur.

ARK_CHEVEUX2 = ARK_CHEVEUX2 or {}
local C = ARK_CHEVEUX2

-- Les deux réglages de chaque mode, de 0 à 100 par pas de 5, et leur valeur de départ.
C.PAS   = 5
C.MODES = {
    d = { nom = "Dégradé", reglages = { { nom = "Hauteur", defaut = 40 }, { nom = "Fondu", defaut = 60 } } },
    m = { nom = "Mèches",  reglages = { { nom = "Quantité", defaut = 35 }, { nom = "Départ", defaut = 5 } } },
    p = { nom = "Pointes", reglages = { { nom = "Hauteur", defaut = 45 }, { nom = "Irrégularité", defaut = 50 } } },
}
C.ORDRE = { "d", "m", "p" }

-- LES MODES FERMÉS : absents de l'écran, et refusés à l'écriture. Une valeur reçue ou relue dans un mode fermé rend sa première
-- couleur seule. « Pointes » attend ici un rendu propre sur toutes les coupes ; l'ouvrir : retirer la ligne, et TITRES dans cl_creator_ui.lua.
C.FERMES = { p = true }

--- Un mode qui se choisit, s'envoie et se dessine.
function C.Ouvert(mode)
    return C.MODES[mode] ~= nil and not C.FERMES[mode]
end

local MOTIF = "^([%d%.]+),([%d%.]+),([%d%.]+)|([dmp]),(%d%d?%d?),(%d%d?%d?)|([%d%.]+),([%d%.]+),([%d%.]+)$"

local function Composante(v)
    v = tonumber(v)
    if not v or v ~= v or v < 0 or v > 1 then return nil end
    return v
end

local function Cran(v)
    v = tonumber(v)
    if not v or v ~= v then return nil end
    return math.Clamp(math.floor(v / C.PAS + 0.5) * C.PAS, 0, 100)
end

--- Une couleur « r,g,b » en 0..1, quatre décimales : la même écriture que le nuancier.
local function Couleur(c)
    return string.format("%.4f,%.4f,%.4f", c[1], c[2], c[3])
end

--- Lit une chaîne à deux couleurs. nil pour tout le reste (une couleur, une pastille, une chaîne abîmée).
function C.Lire(v)
    if not isstring(v) or #v > 80 then return nil end
    local r1, g1, b1, mode, p1, p2, r2, g2, b2 = string.match(v, MOTIF)
    if not mode then return nil end
    local a = { Composante(r1), Composante(g1), Composante(b1) }
    local b = { Composante(r2), Composante(g2), Composante(b2) }
    if not (a[1] and a[2] and a[3] and b[1] and b[2] and b[3]) then return nil end
    return { a = a, b = b, mode = mode, p1 = Cran(p1), p2 = Cran(p2) }
end

--- Écrit la chaîne ; nil si le mode est fermé, si le mode ou une couleur ne tient pas. a et b : { r, g, b } en 0..1.
function C.Ecrire(a, mode, p1, p2, b)
    if not C.Ouvert(mode) or not istable(a) or not istable(b) then return nil end
    p1, p2 = Cran(p1), Cran(p2)
    if not p1 or not p2 then return nil end
    local ca, cb = {}, {}
    for i = 1, 3 do
        ca[i], cb[i] = Composante(a[i]), Composante(b[i])
        if not ca[i] or not cb[i] then return nil end
    end
    return Couleur(ca) .. "|" .. mode .. "," .. p1 .. "," .. p2 .. "|" .. Couleur(cb)
end

--- Le contrôle du serveur : la chaîne exacte que C.Ecrire aurait produite, rien d'autre.
function C.Valide(v)
    local l = C.Lire(v)
    return l ~= nil and C.Ecrire(l.a, l.mode, l.p1, l.p2, l.b) == v
end

--- La première couleur seule. Tout ce qui n'a pas deux couleurs revient tel quel.
function C.Premiere(v)
    local l = C.Lire(v)
    return l and Couleur(l.a) or v
end

--- Les coupes qui n'ont qu'une couleur : leur dessin est peint dans la texture. Index global, comme ARK_HAIR_MODELES.
C.UNE_SEULE = { [8] = true, [9] = true, [117] = true, [154] = true, [216] = true, [220] = true }

-- Les coupes de l'atelier marquées `dessin` dans ARK_HAIR_MODELES se reconnaissent seules : rien à ajouter à la liste.
function C.Compatible(index)
    index = tonumber(index) or -1
    if C.UNE_SEULE[index] then return false end
    for _, src in ipairs(ARK_HAIR_MODELES or {}) do
        if src.dessin and src.depart and index >= src.depart and index < src.depart + #src.bgs then return false end
    end
    return true
end

if SERVER then return end

-- ── LE RENDU ─────────────────────────────────────────────────────────────

local DOSSIER = "models/ark_characters/hair_deux/"
local MASQUES = { d = DOSSIER .. "ark_masque_degrade", m = DOSSIER .. "ark_masque_meches", p = DOSSIER .. "ark_masque_pointes" }
local NUANCIER = DOSSIER .. "ark_nuancier"
local RAMPE   = "models/arkaia/shared/lightwarpshader"

-- Avec notre ombrage dessiné ($lightwarptexture), le moteur ignore $detailtint : une matière n'y prend qu'UNE couleur réglable,
-- $color2. La seconde sort donc d'une texture commune où toutes les couleurs existent, lue en un seul point (outils/nuancier.py) :
--   $basetexture = la seconde couleur ; $detail = le masque (mode 4 : son alpha devient celui de la base) ; $color2 = la première,
--   posée là où cet alpha est plein ($blendtintbybasealpha).

-- LA RÉSERVE. Le moteur ne libère jamais une matière : on en garde un nombre borné, et on reprend celle que plus personne ne porte.
-- Une matière se règle en place (couleurs, masque, décalage) : tirer un curseur n'en crée aucune.
C.RESERVE = 160
local cases   = {}                                    -- [n] = { nom, mat, cle, vu }
local parCle  = {}                                    -- cle -> n
local porteurs = setmetatable({}, { __mode = "k" })   -- entité -> { [sous-matière] = n }
local presents

local function Presents()
    if presents == nil then
        presents = file.Exists("materials/" .. MASQUES.m .. ".vtf", "GAME") and file.Exists("materials/" .. NUANCIER .. ".vtf", "GAME")
    end
    return presents
end

--- Le masque d'un mode.
function C.Masque(mode)
    return MASQUES[mode]
end

local function Texture(chemin)
    local ref = Material(chemin)
    local tex = ref and not ref:IsError() and ref:GetTexture("$basetexture")
    if not tex or tex:IsError() then return nil end
    return tex
end

--- Étirement et décalage du masque : u' = (u - centre) * k + 0,5 et v' = v + dv. Les masques changent de couleur à 0,5.
-- Même calcul que cadrage() dans l'outil qui écrit les masques (Createur_Personnage/cheveux/outils/masques.py).
function C.Cadrage(mode, p1, p2)
    p1, p2 = p1 / 100, p2 / 100
    if mode == "d" then
        -- la rampe du masque couvre toute sa largeur : k = 1 / largeur de la transition
        return 1 / (0.12 + 0.88 * p2), 0.95 - 0.80 * p1, 0
    elseif mode == "p" then
        -- les dents du masque montent et descendent de 0,25 : k règle combien il en reste
        return 1 / (0.10 + 1.20 * p2), 0.96 - 0.72 * p1, 0
    end
    -- une mèche est colorée quand sa valeur est sous la quantité : toujours les mêmes, une de plus à chaque cran
    return 1, 0.02 + 0.75 * p2, 0.5 - p1
end

local function Matrice(mode, p1, p2)
    local k, centre, dv = C.Cadrage(mode, p1, p2)
    local m = Matrix()
    m:SetField(1, 1, k)
    m:SetField(1, 4, 0.5 - centre * k)
    m:SetField(2, 4, dv)
    return m
end

-- Clarté affichée d'une couleur unie : $color2 passe par la puissance 2,2, une texture par la courbe sRGB (mesuré en jeu).
local function Lineaire(t) return t <= 0.04045 and t / 12.92 or ((t + 0.055) / 1.055) ^ 2.4 end
local function SRGB(l) return l <= 0.0031308 and 12.92 * l or 1.055 * l ^ (1 / 2.4) - 0.055 end

-- Position d'une composante dans un pavé de 16 points espacés de 17, comme la carte graphique interpole : en lumière.
local function Axe(v)
    local l = math.Clamp(v, 0, 1) ^ 2.2
    local j = math.min(14, math.floor(SRGB(l) * 15))
    local a, b = Lineaire(j / 15), Lineaire((j + 1) / 15)
    return j + math.Clamp((l - a) / (b - a), 0, 1)
end

--- Le point du nuancier qui rend la même couleur que $color2 = c (même règle que point() dans outils/nuancier.py).
function C.Point(c)
    local bleu = math.min(255, math.floor(SRGB(math.Clamp(c[3], 0, 1) ^ 2.2) * 255 + 0.5))
    return (bleu % 16 * 16 + 0.5 + Axe(c[1])) / 256, (math.floor(bleu / 16) * 16 + 0.5 + Axe(c[2])) / 256
end

local function Fixe(c)
    local u, v = C.Point(c)
    local m = Matrix()
    m:SetField(1, 1, 0) m:SetField(2, 2, 0)
    m:SetField(1, 4, u) m:SetField(2, 4, v)
    return m
end

-- Une case quittée est datée : elle resservira en dernier. Une doublure (technique, clone) recopie le NOM de la matière sans
-- s'inscrire ici, et vit quelques secondes de plus que la tête qu'elle imite.
local function Dater(n)
    if cases[n] then cases[n].vu = SysTime() end
end

local function Balayer()
    for ent, t in pairs(porteurs) do
        if not IsValid(ent) then
            for _, k in pairs(t) do Dater(k) end
            porteurs[ent] = nil
        end
    end
end
timer.Create("ArkCheveuxDeux_Balayer", 10, 0, Balayer)      -- sans lui, une tête disparue il y a une heure passerait pour récente

local function Libre(n)
    for ent, t in pairs(porteurs) do
        if IsValid(ent) then
            for _, k in pairs(t) do
                if k == n then return false end
            end
        end
    end
    return true
end

local function CaseLibre()
    if #cases < C.RESERVE then
        local n = #cases + 1
        local nom = "ArkCheveuxDeux_" .. n
        local m = CreateMaterial(nom, "VertexLitGeneric", {
            ["$basetexture"]            = NUANCIER,
            ["$basetexturetransform"]   = "center 0 0 scale 0 0 rotate 0 translate 0 0",
            ["$detail"]                 = MASQUES.d,
            ["$detailscale"]            = "1",
            ["$detailblendmode"]        = "4",
            ["$detailblendfactor"]      = "1",
            ["$detailtexturetransform"] = "center 0 0 scale 1 1 rotate 0 translate 0 0",
            ["$blendtintbybasealpha"]   = "1",
            ["$blendtintcoloroverbase"] = "1",
            ["$color2"]                 = "[1 1 1]",
            ["$lightwarptexture"]       = RAMPE,
            ["$halflambert"]            = "1",
        })
        cases[n] = { nom = nom, mat = m, vu = 0 }
        return n
    end
    Balayer()
    -- la plus ancienne que plus personne ne porte
    local mieux
    for n, c in ipairs(cases) do
        if (not mieux or c.vu < cases[mieux].vu) and Libre(n) then mieux = n end
    end
    return mieux
end

--- Pose les deux couleurs sur une sous-matière. Rend false si ce n'est pas possible : l'appelant pose alors la première couleur.
function C.Poser(ent, index, valeur)
    local l = C.Lire(valeur)
    if not l or not Presents() then return false end
    local cle = C.Ecrire(l.a, l.mode, l.p1, l.p2, l.b)
    if not cle then return false end                        -- mode fermé : la première couleur
    local t = porteurs[ent]
    if not t then t = {} porteurs[ent] = t end
    local n = parCle[cle]
    if not n then
        local avant = t[index]
        t[index] = nil
        n = avant and Libre(avant) and avant or CaseLibre()     -- la case que cette entité quitte resservira en premier
        if not n then return false end
        local c = cases[n]
        local tex, nuancier = Texture(C.Masque(l.mode)), Texture(NUANCIER)
        if not tex or not nuancier then return false end
        c.mat:SetTexture("$basetexture", nuancier)
        c.mat:SetTexture("$detail", tex)
        c.mat:SetVector("$color2", Vector(l.a[1], l.a[2], l.a[3]))
        c.mat:SetMatrix("$basetexturetransform", Fixe(l.b))
        c.mat:SetMatrix("$detailtexturetransform", Matrice(l.mode, l.p1, l.p2))
        if c.cle then parCle[c.cle] = nil end
        c.cle = cle
        parCle[cle] = n
    end
    cases[n].vu = SysTime()
    t[index] = n
    ent:SetSubMaterial(index, "!" .. cases[n].nom)
    return true
end

--- L'entité ne porte plus deux couleurs sur cette sous-matière.
function C.Quitter(ent, index)
    local t = porteurs[ent]
    if not t or not t[index] then return end
    Dater(t[index])
    t[index] = nil
end

--- Pour les essais : nombre de matières créées et de clés vivantes.
function C.Compte()
    return #cases, table.Count(parCle)
end

