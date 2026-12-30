-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/sh_creator_yeux.lua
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

-- ═══════════════════════════════════════════════════════════════
--  ARK_YEUX — l'iris : couleur libre et taille
-- ═══════════════════════════════════════════════════════════════
--
-- Les 25 « pupilles » du createur etaient UNE SEULE image repeinte 25 fois.
-- Mesure faite sur les 25 textures, profil radial identique au pixel pres :
-- pupille r 0-15, iris r 16-52, limbe r 53-67, blanc au-dela — et un canal
-- alpha a 255 partout, donc aucun masque exploitable dedans.
--
-- On remplace tout ca par UNE image fabriquee : un atlas de 25 cellules, cinq
-- tailles d'iris par cinq tailles de pupille, ou l'alpha ne vaut 1 QUE sur
-- l'iris. Le materiau porte $blendtintbybasealpha : $color2 ne teinte donc que
-- l'iris, et le blanc de l'oeil comme la pupille gardent leur noir et blanc.
--
-- Resultat : couleur libre x 25 formes x deux yeux independants, pour une
-- image de 53 Ko et pas un asset commande.

ARK_YEUX = ARK_YEUX or {}
local M = ARK_YEUX

-- L'OEIL « NEUTRE ». Quand un personnage a un iris regle, le createur ecrit ce
-- chemin dans les deux colonnes de sous-materiau. Toute autre valeur veut dire
-- que quelqu'un d'autre a pose un oeil — une greffe de l'hopital, une pupille
-- de clan — et celui-la doit gagner : le serveur cesse alors d'envoyer l'iris.
M.NEUTRE = "models/ark_characters/ark_eyecolor/ark_marron1"

M.ATLAS      = "ark_creator/ark_cr_oeil.png"
-- Memes pixels, pupille et limbe a alpha 255 : seul atlas qui supporte les
-- mips sans griser un iris sombre (voir cl_creator_yeux.lua, Atlas).
M.ATLAS_V2   = "ark_creator/ark_cr_oeil2.png"
M.ATLAS_COLS = 8
M.ATLAS_ROWS = 4

-- Les rayons reellement dessines dans l'atlas, en pixels d'une cellule de 256.
-- Le troisieme cran de chaque liste est la valeur d'ORIGINE du modele : un
-- personnage regle sur (3, 3) a exactement l'oeil qu'il avait avant.
M.IRIS    = { 36, 44, 52, 60, 68 }
M.PUPILLE = { 9, 12, 15, 19, 24 }

M.IRIS_DEF, M.PUPILLE_DEF = 3, 3

-- LES YEUX PARTICULIERS (12/12/2026). Quatre dessins qui ne se reglent pas en
-- taille, dans leur propre planche (ark_cr_oeil_formes.png, quatre cases sur
-- une rangee, meme convention que l'atlas v2). Un par oeil : un oeil voile a
-- cote d'un oeil sain est le cas le plus courant. 0 = l'oeil normal, celui de
-- tous les personnages d'avant ; le champ n'est alors pas ecrit et leur fiche
-- reste identique au caractere pres. L'ORDRE EST L'IDENTIFIANT ENREGISTRE :
-- on ajoute a la fin, on ne reordonne jamais.
M.ATLAS_F = "ark_creator/ark_cr_oeil_formes.png"
M.FORMES  = { "Voilé", "Fente", "Cerclé", "Sans pupille" }

-- La couleur de depart : le marron de ark_marron1, l'iris le plus courant.
M.COULEUR_DEF = { r = 92, g = 64, b = 54 }

-- Quelques raccourcis, releves sur les anciennes textures pour que personne ne
-- perde sa couleur en passant au reglage libre.
M.TEINTES = {
    { nom = "Marron",   r =  92, g =  64, b =  54 },
    { nom = "Noisette", r = 138, g =  99, b =  53 },
    { nom = "Ambre",    r = 186, g = 138, b =  56 },
    { nom = "Vert",     r =  92, g = 124, b =  56 },
    { nom = "Bleu",     r =   0, g = 127, b = 255 },
    { nom = "Gris",     r = 150, g = 158, b = 166 },
    { nom = "Noir",     r =  16, g =  16, b =  16 },
    { nom = "Rouge",    r = 168, g =  28, b =  36 },
    { nom = "Violet",   r = 132, g =  92, b = 200 },
    { nom = "Rose",     r = 214, g =  72, b = 128 },
}

-- Les conversions teinte/saturation/luminosite vivent dans ARK_MARQUES : un
-- seul jeu de formules pour tout le createur, appele au moment ou on s'en sert.
function M.HSVversRGB(h, s, v) return ARK_MARQUES.HSVversRGB(h, s, v) end
function M.RGBversHSV(r, g, b) return ARK_MARQUES.RGBversHSV(r, g, b) end

function M.Teinte(i)
    return M.TEINTES[math.Clamp(math.floor(tonumber(i) or 1), 1, #M.TEINTES)]
end

function M.NomTeinte(r, g, b)
    for i = 1, #M.TEINTES do
        local t = M.TEINTES[i]
        if t.r == r and t.g == g and t.b == b then return t.nom, i end
    end
    return "Libre", 0
end

-- Le rang de la cellule dans l'atlas, et la transformation de lecture que le
-- materiau doit porter pour n'echantillonner QUE cette cellule.
--
-- Sous forme de CHAINE et posee a la CONSTRUCTION du materiau : c'est la
-- syntaxe des .vmt, que CreateMaterial sait analyser. La poser apres coup sur
-- un materiau deja bati ne serait pas relu.
function M.Cellule(iris, pupille)
    iris    = math.Clamp(math.floor(tonumber(iris)    or M.IRIS_DEF),    1, #M.IRIS)
    pupille = math.Clamp(math.floor(tonumber(pupille) or M.PUPILLE_DEF), 1, #M.PUPILLE)
    return (iris - 1) * #M.PUPILLE + (pupille - 1)
end

function M.Transformation(iris, pupille)
    local n = M.Cellule(iris, pupille)
    local c, l = n % M.ATLAS_COLS, math.floor(n / M.ATLAS_COLS)
    return string.format("center 0 0 scale %.6f %.6f rotate 0 translate %.6f %.6f",
        1 / M.ATLAS_COLS, 1 / M.ATLAS_ROWS, c / M.ATLAS_COLS, l / M.ATLAS_ROWS)
end

-- La meme fenetre, sur la planche des yeux particuliers.
function M.TransformationForme(f)
    local n = #M.FORMES
    f = math.Clamp(math.floor(tonumber(f) or 1), 1, n)
    return string.format("center 0 0 scale %.6f 1 rotate 0 translate %.6f 0", 1 / n, (f - 1) / n)
end

function M.NomForme(f)
    return M.FORMES[f or 0] or "Normal"
end

-- ── LE FORMAT DE STOCKAGE ──────────────────────────────────────────────────
--
-- Une seule colonne pour les deux yeux, comme ark_marques : la taille est
-- commune (deux orbites du meme visage ont le meme calibre), la couleur est
-- propre a chacune.
--
-- `tonumber` accepte "nan" et "inf", et toute comparaison avec NaN est fausse :
-- un `if v < 1 or v > 5` laisserait passer NaN. D'ou ce filtre avant tout borne.
local function Nombre(v, defaut)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return defaut end
    return n
end

local function Canal(v, defaut)
    return math.Clamp(math.floor(Nombre(v, defaut)), 0, 255)
end

function M.Nettoyer(t)
    if not istable(t) then return nil end
    local d = M.COULEUR_DEF
    local g = istable(t.g) and t.g or {}
    local dr = istable(t.d) and t.d or g
    local p = {
        i = math.Clamp(math.floor(Nombre(t.i, M.IRIS_DEF)),    1, #M.IRIS),
        p = math.Clamp(math.floor(Nombre(t.p, M.PUPILLE_DEF)), 1, #M.PUPILLE),
        g = { Canal(g[1], d.r), Canal(g[2], d.g), Canal(g[3], d.b) },
        d = { Canal(dr[1], d.r), Canal(dr[2], d.g), Canal(dr[3], d.b) },
    }
    -- l'oeil particulier n'est ecrit que s'il existe (voir M.FORMES)
    local fg = math.Clamp(math.floor(Nombre(t.fg, 0)), 0, #M.FORMES)
    local fd = math.Clamp(math.floor(Nombre(t.fd, 0)), 0, #M.FORMES)
    if fg > 0 then p.fg = fg end
    if fd > 0 then p.fd = fd end
    return p
end

-- Chaine vide = ce personnage n'a pas d'iris regle, et garde le materiau
-- d'oeil que sa fiche porte deja. C'est le cas de tous ceux d'avant.
function M.Encoder(t)
    local p = M.Nettoyer(t)
    if not p then return "" end
    return util.TableToJSON(p)
end

function M.Decoder(json)
    if not isstring(json) or json == "" then return nil end
    local ok, t = pcall(util.JSONToTable, json)
    if not ok or not istable(t) then return nil end
    return M.Nettoyer(t)
end

-- Deux reglages se comparent souvent (dedup reseau, garde de reconstruction).
function M.Signature(t)
    local p = M.Nettoyer(t)
    if not p then return "" end
    local s = string.format("%d:%d:%d,%d,%d:%d,%d,%d",
        p.i, p.p, p.g[1], p.g[2], p.g[3], p.d[1], p.d[2], p.d[3])
    if p.fg or p.fd then s = s .. string.format(":%d,%d", p.fg or 0, p.fd or 0) end
    return s
end

