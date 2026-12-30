-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/sh_academy_livre.lua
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
--  ARK_ACADEMY — LE LIVRE DE L'ACADÉMIE (manuel de cours)
--
--  Un livre par village, commun à tous ses shinobis, rédigé EN JEU par le
--  personnel de l'Académie (professeurs, direction). Chacun le lit à son rythme :
--  la page où il s'est arrêté, ses marque-pages et ses notes sont sauvés par
--  PERSONNAGE.
--
--  Le texte d'un chapitre s'écrit en lignes simples (voir LIV.AIDE) ; la mise en
--  page est faite chez le client, à taille FIXE : « ouvrez à la page 12 » désigne
--  la même page chez tout le monde, quel que soit l'écran.
--
--  Fichiers : sh_ (ce fichier : réglages + lecture du texte), server/sv_academy_livre
--  (base, droits, réseau), client/cl_academy_livre (le livre), client/
--  cl_academy_livre_edition (l'atelier de rédaction), entities/ent_ark_academy_livre.
-- ============================================================================

if SERVER then AddCSLuaFile() end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Livre = ARK_ACADEMY.Livre or {}
local LIV = ARK_ACADEMY.Livre

-- ── Gabarit d'une page (unités de la texture de page, identiques pour tous) ──
LIV.PAGE_W, LIV.PAGE_H = 1000, 1380
LIV.MARGE_HAUT, LIV.MARGE_BAS = 118, 128
LIV.MARGE_EXT, LIV.MARGE_INT = 92, 104

-- ── Limites (le serveur coupe tout ce qui dépasse) ──────────────────────────
LIV.CHAPITRES_MAX = 40
LIV.TITRE_MAX     = 60
LIV.TEXTE_MAX     = 24000      -- caractères de texte par chapitre
LIV.MARQUES_MAX   = 6          -- rubans d'un lecteur
LIV.NOTES_MAX     = 60         -- notes d'un lecteur (une par page)
LIV.NOTE_MAX      = 280        -- caractères d'une note
LIV.IMG_MAX       = 300        -- longueur d'une adresse d'image
LIV.BLOB_MAX      = 60000      -- octets compressés envoyés d'un coup

LIV.TITRE_LIVRE = "Manuel de l'Académie"

-- Couleurs des chapitres (onglets de soie, numéros, filets). Indice stocké en base.
LIV.COULEURS = {
    { 158, 38, 34 },    -- vermillon
    { 34, 84, 138 },    -- indigo
    { 44, 108, 62 },    -- vert de Konoha
    { 166, 118, 30 },   -- or
    { 96, 56, 128 },    -- glycine
    { 26, 116, 116 },   -- jade
    { 128, 72, 40 },    -- cuivre
    { 62, 62, 74 },     -- encre
}

-- Teinte de la couverture selon le village (cuir neutre teinté au dessin).
LIV.COUVERTURES = {
    Konoha = { 52, 82, 56 },
    Suna   = { 128, 92, 52 },
    Kiri   = { 44, 70, 102 },
    Kumo   = { 92, 92, 104 },
    Iwa    = { 96, 72, 56 },
}
LIV.COUVERTURE_DEFAUT = { 70, 52, 44 }

LIV.NET = {
    Ouvrir   = "ARK_Livre_Ouvrir",      -- C->S : je veux lire (version en cache)
    Donnees  = "ARK_Livre_Donnees",     -- S->C : droits, lecture, et contenu si changé
    Lecteur  = "ARK_Livre_Lecteur",     -- C->S : page, rubans, notes
    Edition  = "ARK_Livre_Edition",     -- C->S : opération de rédaction
    Version  = "ARK_Livre_Version",     -- S->C : le livre de votre village a changé
    Montrer  = "ARK_Livre_Montrer",     -- C->S : un professeur montre une page
    Montre   = "ARK_Livre_Montre",      -- S->C : « ouvrez à la page N »
    Reponse  = "ARK_Livre_Reponse",     -- S->C : résultat d'une opération (jamais de refus muet)
    Medias   = "ARK_Livre_Medias",      -- C->S demande, S->C liste : images et vidéos de la page Cours du hub
    BlocNotes = "ARK_Livre_BlocNotes",  -- C->S lire/écrire, S->C contenu : le bloc-notes personnel
}

-- Le bloc-notes : des feuillets personnels (oraux, négociations, cours), par personnage.
LIV.BLOC = {
    FEUILLETS_MAX = 30,
    TITRE_MAX     = 60,
    TEXTE_MAX     = 6000,
}

LIV.HUB = "https://hub.arkaia-community.com"

--- Le village d'un joueur (même source que tout le reste de l'Académie).
function LIV.Faction(ply)
    local f = IsValid(ply) and ply:GetNWString("CharacterFaction", "") or ""
    return f ~= "" and f or "Konoha"
end

--- SEULEMENT CE QUE NOUS SERVONS (même règle que les sujets d'examen) : une adresse
--- extérieure, c'est l'IP de chaque lecteur qui part chez un tiers.
---
--- Deux sortes d'adresses : une image déposée sur le hub (/uploads/…, /gazette/…), ou un
--- média de la page COURS du hub (/cours/media/<id>#image ou #video), là où l'Académie
--- dépose déjà ses schémas et ses vidéos pour le tableau de classe.
function LIV.ImageOK(v)
    local u = string.Trim(tostring(v or ""))
    if u == "" or #u > LIV.IMG_MAX then return nil end
    if LIV.MediaCours(u) then return u end
    if not string.match(u, "^https://hub%.arkaia%-community%.com/[%w%._/%-]+$") then return nil end
    return u
end

--- Un média de la page Cours du hub ? Rend son numéro et son genre (« image » ou « video »).
function LIV.MediaCours(u)
    local id, genre = string.match(tostring(u or ""), "^https://hub%.arkaia%-community%.com/cours/media/(%d+)#(%a+)$")
    if id and (genre == "image" or genre == "video") and #id <= 9 then return tonumber(id), genre end
end

--- L'image légère que le jeu télécharge pour peindre une page : l'aperçu JPEG du hub pour
--- un média de cours (image réduite, ou image prise dans la vidéo), la version « jeu » sinon.
--- `petit` : la vignette de 320 px (médiathèque de l'atelier).
function LIV.Apercu(u, petit)
    local id = LIV.MediaCours(u)
    if id then return LIV.HUB .. "/cours/apercu/" .. id .. (petit and "?petit" or "") end
    return u .. (string.find(u, "?", 1, true) and "&" or "?") .. "jeu=1"
end

-- ── Le texte d'un chapitre ─────────────────────────────────────────────────
LIV.AIDE = {
    { "# Titre",                "grand titre de partie" },
    { "## Sous-titre",          "titre de paragraphe" },
    { "- élément",              "liste à puces" },
    { "1. élément",             "liste numérotée" },
    { "> phrase",               "citation, à la main" },
    { "!! phrase",              "encadré « À retenir »" },
    { "![légende](adresse)",    "image ou vidéo du hub (bouton Image / vidéo)" },
    { "---",                    "trait de pinceau" },
    { "===",                    "page suivante" },
    { "**gras** *italique*",    "dans le texte" },
}

--- Lit le texte d'un chapitre et rend une liste de blocs :
--- { t = "h1"|"h2"|"p"|"li"|"ol"|"cite"|"cadre"|"img"|"sep"|"saut", txt, n, url }
--- Les lignes consécutives d'un paragraphe sont jointes ; une ligne vide le termine.
function LIV.Lire(texte)
    local blocs, para = {}, nil
    local function finPara()
        if para then blocs[#blocs + 1] = { t = "p", txt = para } para = nil end
    end
    texte = string.gsub(tostring(texte or ""), "\r", "")
    for ligne in string.gmatch(texte .. "\n", "(.-)\n") do
        local l = string.Trim(ligne)
        if l == "" then
            finPara()
        elseif l == "===" then
            finPara() blocs[#blocs + 1] = { t = "saut" }
        elseif l == "---" then
            finPara() blocs[#blocs + 1] = { t = "sep" }
        elseif string.sub(l, 1, 3) == "## " then
            finPara() blocs[#blocs + 1] = { t = "h2", txt = string.sub(l, 4) }
        elseif string.sub(l, 1, 2) == "# " then
            finPara() blocs[#blocs + 1] = { t = "h1", txt = string.sub(l, 3) }
        elseif string.sub(l, 1, 3) == "!! " then
            finPara() blocs[#blocs + 1] = { t = "cadre", txt = string.sub(l, 4) }
        elseif string.sub(l, 1, 2) == "> " then
            finPara() blocs[#blocs + 1] = { t = "cite", txt = string.sub(l, 3) }
        elseif string.match(l, "^[%-%*] ") then
            finPara() blocs[#blocs + 1] = { t = "li", txt = string.sub(l, 3) }
        elseif string.match(l, "^%d+[%.%)] ") then
            finPara()
            local n, reste = string.match(l, "^(%d+)[%.%)] (.*)$")
            blocs[#blocs + 1] = { t = "ol", n = tonumber(n) or 1, txt = reste }
        elseif string.match(l, "^!%[.-%]%(.-%)$") then
            finPara()
            local leg, url = string.match(l, "^!%[(.-)%]%((.-)%)$")
            local ok = LIV.ImageOK(url)
            local _, genre = LIV.MediaCours(ok)
            blocs[#blocs + 1] = { t = genre == "video" and "video" or "img", txt = leg or "", url = ok, cours = genre ~= nil }
        else
            para = para and (para .. " " .. l) or l
        end
    end
    finPara()
    return blocs
end

--- Coupe un texte en morceaux { texte, gras, ital } selon **gras** et *italique*.
function LIV.Morceaux(txt)
    local out, gras, ital, pos = {}, false, false, 1
    txt = tostring(txt or "")
    while pos <= #txt do
        local a = string.find(txt, "*", pos, true)
        if not a then
            out[#out + 1] = { string.sub(txt, pos), gras, ital }
            break
        end
        if a > pos then out[#out + 1] = { string.sub(txt, pos, a - 1), gras, ital } end
        if string.sub(txt, a, a + 1) == "**" then
            gras = not gras
            pos = a + 2
        else
            ital = not ital
            pos = a + 1
        end
    end
    return out
end

--- Chiffres romains pour « Chapitre III ».
function LIV.Romain(n)
    local v = { { 10, "X" }, { 9, "IX" }, { 5, "V" }, { 4, "IV" }, { 1, "I" } }
    local s = ""
    n = math.Clamp(math.floor(tonumber(n) or 1), 1, 39)
    for _, p in ipairs(v) do
        while n >= p[1] do s = s .. p[2] n = n - p[1] end
    end
    return s
end

