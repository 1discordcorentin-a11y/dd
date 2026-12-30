-- oink.industries
-- lua source: addons/ark_reroll/lua/autorun/sh_reroll_pupils_config.lua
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

ARK_REROLL_PUPILS = ARK_REROLL_PUPILS or {}
ARK_REROLL_PUPILS.Config = ARK_REROLL_PUPILS.Config or {}

local BASE_PATH = "models/ark_characters/ark_eyecolor/"

ARK_REROLL_PUPILS.Config.Palettes = {
    [1] = {
        name = "Palette 1",
        price = 100,
        count = 30,
        materials = {},
        icons = {},
    },
    [2] = {
        name = "Palette 2",
        price = 200,
        count = 30,
        materials = {},
        icons = {},
    },
}

for i = 1, 30 do
    ARK_REROLL_PUPILS.Config.Palettes[1].materials[i] = BASE_PATH .. "ark_palette1/ark_pallette_" .. i
    ARK_REROLL_PUPILS.Config.Palettes[1].icons[i] = "ark_yeuxv2/ark_palette1/ark_pallette_" .. i .. ".png"
end

for i = 1, 30 do
    ARK_REROLL_PUPILS.Config.Palettes[2].materials[i] = BASE_PATH .. "ark_palette2/ark_pallette_" .. i .. "_v2"
    ARK_REROLL_PUPILS.Config.Palettes[2].icons[i] = "ark_yeuxv2/ark_palette2/ark_pallette_" .. i .. "_v2.png"
end

-- ── LA PUPILLE DU PERSONNAGE : possedee, equipee ou retiree ──
--
-- Une pupille tiree reste au PERSONNAGE (colonne ark_pupille_boutique), qu'il
-- la porte ou non. Le joueur l'equipe ou la retire quand il veut, gratuitement ;
-- la retirer remet l'oeil neutre, et c'est l'iris regle chez le chirurgien qui
-- se voit de nouveau (ARK_SendCharacterUpdate).
--
-- Ces regles sont partagees : le serveur decide avec elles, l'ecran ne s'en
-- sert que pour retrouver l'icone d'une pupille a partir de son materiau.

local RP = ARK_REROLL_PUPILS

-- Repli si le createur n'est pas charge : c'est la valeur de ARK_YEUX.NEUTRE.
local NEUTRE_DEFAUT = "models/ark_characters/ark_eyecolor/ark_marron1"

function RP.Neutre()
    return (ARK_YEUX and ARK_YEUX.NEUTRE) or NEUTRE_DEFAUT
end

-- Index materiau -> { palette, numero }. Reconstruit seulement si la table des
-- palettes change (rechargement du fichier) : une lecture n'alloue rien.
local indexSource, indexMat = nil, {}

--- Rend palette, numero si `mat` est une pupille de boutique, sinon nil.
function RP.EstPupille(mat)
    if type(mat) ~= "string" or mat == "" then return nil end
    local palettes = RP.Config and RP.Config.Palettes
    if not palettes then return nil end
    if indexSource ~= palettes then
        indexSource, indexMat = palettes, {}
        for p, cfg in pairs(palettes) do
            for i, m in pairs(cfg.materials or {}) do
                indexMat[m] = { p, i }
            end
        end
    end
    local e = indexMat[mat]
    if e then return e[1], e[2] end
    return nil
end

--- Une des couleurs simples du createur. Ce sont les seules rangees a la racine
--- de ark_eyecolor : pupilles de boutique, yeux de clan, de dojutsu et oeil
--- creve vivent tous dans un sous-dossier.
function RP.EstCouleurSimple(mat)
    if type(mat) ~= "string" or mat == "" then return false end
    if mat == RP.Neutre() then return true end
    local CAT = ARK_CREATOR_CAT
    if CAT and CAT.Pupilles then
        for _, v in ipairs(CAT.Pupilles) do
            if v == mat then return true end
        end
        return false
    end
    return string.match(mat, "^models/ark_characters/ark_eyecolor/ark_[^/]+$") ~= nil
end

--- Un oeil qu'une pupille de boutique peut recouvrir : vide, neutre, couleur
--- simple, ou une autre pupille de boutique. JAMAIS un oeil creve ou une pupille
--- de clan : ceux-la ne se rachetent pas. Un oeil GREFFE par l'hopital se lit
--- dans son dossier, pas sur la fiche : voir RP.Libres.
function RP.OeilLibre(mat)
    if type(mat) ~= "string" or mat == "" then return true end
    if RP.EstPupille(mat) then return true end
    return RP.EstCouleurSimple(mat)
end

-- Les deux yeux tels qu'ils se voient : la colonne droite vide retombe sur la
-- gauche (ARK_SendCharacterUpdate), c'est le cas des fiches d'avant la greffe.
local function Effectifs(fiche)
    local g = fiche.ark_eye_submat_left
    local d = fiche.ark_eye_submat_right
    if type(g) ~= "string" then g = "" end
    if type(d) ~= "string" or d == "" then d = g end
    return g, d
end

--- Les yeux qu'une pupille de boutique peut recouvrir : gauche, droit (bool).
---
--- `orbites` (serveur, facultatif) : ce que l'hopital sait de chaque orbite,
--- { g = ..., d = ... } rempli par ARK_ORBITES.Recouvrable. true = oeil greffe :
--- il se recouvre comme un oeil d'origine, quelle que soit la pupille qu'il
--- porte (sans ca, apres n'importe quelle greffe, meme celle de son propre oeil,
--- le skin paye ne revenait plus jamais sur cette orbite). false = orbite videe,
--- jamais. nil = l'hopital n'en sait rien, la fiche decide.
function RP.Libres(fiche, orbites)
    local g, d = Effectifs(fiche)
    local lg, ld = RP.OeilLibre(g), RP.OeilLibre(d)
    if type(orbites) == "table" then
        if orbites.g ~= nil then lg = orbites.g and true or false end
        if orbites.d ~= nil then ld = orbites.d and true or false end
    end
    return lg, ld
end

--- L'etat d'une fiche : possedee (materiau ou nil), portee (bool), peutPorter
--- (bool). La pupille VISIBLE passe avant la colonne : une fiche d'avant la
--- colonne, ou une pupille donnee par le staff, n'est connue que par ses yeux.
---
--- PORTEE = sur CHAQUE oeil qu'elle peut couvrir. Un oeil regreffe a cote d'un
--- oeil qui la porte encore la laisse donc equipable : avant, « deja portee »
--- refusait de la poser sur l'oeil greffe.
function RP.Etat(fiche, orbites)
    local g, d = Effectifs(fiche)
    local lg, ld = RP.Libres(fiche, orbites)
    local portee = (RP.EstPupille(g) and g) or (RP.EstPupille(d) and d) or nil
    local gardee = fiche.ark_pupille_boutique
    if not RP.EstPupille(gardee) then gardee = nil end
    local possedee = portee or gardee
    local complete = portee ~= nil and (not lg or g == portee) and (not ld or d == portee)
    local peutPorter = not complete and possedee ~= nil and (lg or ld)
    return possedee, complete, peutPorter and true or false
end

--- Les yeux avec `mat` posee sur chaque oeil libre : gauche, droite, et le
--- nombre d'yeux recouverts. Un oeil creve ou une pupille de clan reste tel quel.
function RP.Poser(fiche, mat, orbites)
    local g, d = Effectifs(fiche)
    local lg, ld = RP.Libres(fiche, orbites)
    local n = 0
    if lg then g, n = mat, n + 1 end
    if ld then d, n = mat, n + 1 end
    return g, d, n
end

--- Les yeux une fois la pupille retiree : gauche, droite, et la pupille qui
--- etait portee (elle reste possedee). Seuls les yeux qui la portaient changent,
--- et ils reviennent a l'oeil neutre.
function RP.Ranger(fiche)
    local g, d = Effectifs(fiche)
    local portee = (RP.EstPupille(g) and g) or (RP.EstPupille(d) and d) or nil
    if RP.EstPupille(g) then g = RP.Neutre() end
    if RP.EstPupille(d) then d = RP.Neutre() end
    return g, d, portee
end

