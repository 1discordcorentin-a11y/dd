-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/sh_journal.lua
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
--  LE JOURNAL DU SERVEUR — l'edition en cours
-- ═══════════════════════════════════════════════════════════════
--
-- A sa premiere selection de personnage, chaque compte voit l'edition en
-- cours UNE fois : plus a la selection suivante, ni apres une reconnexion
-- (sv_journal.lua retient « deja lu » par compte et par edition). Il faut la
-- laisser `Lecture` secondes a l'ecran avant de pouvoir entrer dans le jeu.
--
-- LES EDITIONS PRECEDENTES SE FEUILLETTENT : fleche de gauche (ou touche
-- GAUCHE) vers les plus anciennes, fleche de droite pour revenir. Le temps de
-- lecture ne compte que sur l'edition du jour. `!journal` dans le chat rouvre
-- le journal a tout moment, sans temps de lecture.
--
-- NOUVELLE EDITION : DEPUIS LE HUB (page « Gazette »), plus besoin de ce
-- fichier ni d'un item Workshop — voir plus bas. A la main (Workshop) :
--   1. `python scripts/journal_paliers.py <image.png> <nom>` decoupe l'image en
--      paliers, dans le depot ET dans l'item Workshop des interfaces
--      (materials/slayn/arkaia/arkaia_journal/) ;
--   2. l'ajouter EN TETE de `EditionsWorkshop` avec un nom NEUF (tout le monde la
--      revoit une fois, meme ceux qui ont lu la precedente), sa date et son
--      format. Les anciennes restent dessous : ce sont les archives, leurs
--      images doivent rester dans l'item Workshop.
-- `ARK_JOURNAL.Coupe = true` coupe le journal.
--
-- POURQUOI DES PALIERS : la feuille s'affiche pixel pour pixel. Une seule
-- grande image, reduite a l'ecran par la carte graphique, floutait les petits
-- caracteres. Chaque palier est la feuille a une hauteur d'ecran courante
-- (84 % de 768, 900, 1080, 1200, 1440 et 2160 pixels), posee en haut a gauche
-- d'une toile transparente aux dimensions puissance de deux. `image` contient
-- `%d`, remplace par la hauteur du palier. Une image unique (sans `%d`) reste
-- acceptee.
--
-- La musique joue tant que le journal est a l'ecran (en boucle s'il le faut)
-- et part avec lui. Fichier dans l'item Workshop des sons
-- (sound/slayn/arkaia/arkaia_journal/). `Musique = ""` : pas de musique.

ARK_JOURNAL = ARK_JOURNAL or {}

local DOSSIER = "slayn/arkaia/arkaia_journal/"

-- Editions de l'item Workshop (avant le hub). De la plus recente a la plus
-- ancienne. `format` : largeur, hauteur de l'image d'origine (ses proportions).
ARK_JOURNAL.EditionsWorkshop = {
    { nom = "gazette_konoha_005", date = "09/10/2026",
      image = DOSSIER .. "arkaia_gazette_konoha_005_%d.png", format = { 1024, 1536 } },
    { nom = "gazette_konoha_004", date = "08/10/2026",
      image = DOSSIER .. "arkaia_gazette_konoha_004_%d.png", format = { 1024, 1536 } },
    { nom = "gazette_konoha_003", date = "07/10/2026",
      image = DOSSIER .. "arkaia_gazette_konoha_003_%d.png", format = { 1024, 1536 } },
    { nom = "gazette_konoha_002", date = "06/10/2026",
      image = DOSSIER .. "arkaia_gazette_konoha_002_%d.png", format = { 1616, 2416 } },
    { nom = "gazette_konoha_001", date = "05/10/2026",
      image = DOSSIER .. "arkaia_gazette_konoha_001_%d.png", format = { 1025, 1535 } },
}
ARK_JOURNAL.Paliers = { 645, 756, 907, 1008, 1209, 1814 }   -- hauteurs livrees
ARK_JOURNAL.Lecture = 30               -- secondes avant de pouvoir entrer dans le jeu
ARK_JOURNAL.Musique = "sound/slayn/arkaia/arkaia_journal/arkaia_gazette_konoha.wav"
ARK_JOURNAL.Volume  = 0.75             -- 75 % du volume du fichier

-- Les fleches pour feuilleter (chevrons blancs, teintes au dessin).
ARK_JOURNAL.Fleches = { DOSSIER .. "arkaia_journal_fleche_g.png", DOSSIER .. "arkaia_journal_fleche_d.png" }

-- `true` coupe le journal (plus aucune edition n'est montree).
ARK_JOURNAL.Coupe = false

-- ── Les editions publiees depuis le hub ─────────────────────────────────────
--
-- La page « Gazette » du hub (hub.arkaia-community.com, droit gazette.publish)
-- met les six paliers en ligne et ecrit une ligne SIGNEE dans la table
-- `ark_journal_editions`. sv_journal.lua la lit et l'envoie aux joueurs ;
-- cl_journal.lua telecharge l'image a la taille de l'ecran (cache disque, par
-- edition). Elles passent DEVANT les editions Workshop : la plus recente du hub
-- devient l'edition du jour, les autres restent feuilletables.
--
-- Une image du hub n'est acceptee qu'a cette adresse EXACTE :
--   HubPrefixe .. nom .. "/%d.png"
ARK_JOURNAL.HubPrefixe = "https://hub.arkaia-community.com/gazette/"
ARK_JOURNAL.HubMax     = 20            -- editions du hub gardees (archives comprises)
ARK_JOURNAL.EditionsHub = ARK_JOURNAL.EditionsHub or {}

--- Une edition du hub est-elle bien formee ? Nom, date, adresse exacte, proportions.
function ARK_JOURNAL.EditionHubValide(e)
    if not istable(e) then return false end
    local nom = e.nom
    local okNom = isstring(nom) and (string.match(nom, "^gazette_%d%d%d%d%d%d%d%d_%d%d%d%d%d%d$")
        or string.match(nom, "^gazette_%d%d%d%d%d%d%d%d_%d%d%d%d%d%d_%d%d?$"))
    if not okNom then return false end
    if not isstring(e.date) or not string.match(e.date, "^%d%d/%d%d/%d%d%d%d$") then return false end
    if e.image ~= ARK_JOURNAL.HubPrefixe .. nom .. "/%d.png" then return false end
    local f = e.format
    local L = istable(f) and tonumber(f[1])
    local H = istable(f) and tonumber(f[2])
    if not L or not H or L < 200 or H < 300 or L > 10000 or H > 10000 then return false end
    return true
end

--- Recompose la liste : editions du hub (plus recente d'abord), puis celles du
--- Workshop. L'edition du jour est la premiere.
function ARK_JOURNAL.Recomposer()
    local liste, vus = {}, {}
    for _, src in ipairs({ ARK_JOURNAL.EditionsHub, ARK_JOURNAL.EditionsWorkshop }) do
        for _, e in ipairs(src) do
            if not vus[e.nom] then
                vus[e.nom] = true
                liste[#liste + 1] = e
            end
        end
    end
    ARK_JOURNAL.Editions = liste
    local e = liste[1]
    ARK_JOURNAL.Edition = (e and not ARK_JOURNAL.Coupe) and e.nom or ""
    ARK_JOURNAL.Image   = e and e.image or ""
    ARK_JOURNAL.Format  = e and e.format or { 1, 1 }
end

--- Pose les editions du hub (plus recente d'abord) apres verification de leur
--- forme. Rend la liste retenue.
function ARK_JOURNAL.PoserEditionsHub(liste)
    local ok = {}
    for _, e in ipairs(liste or {}) do
        if #ok >= ARK_JOURNAL.HubMax then break end
        if ARK_JOURNAL.EditionHubValide(e) then
            ok[#ok + 1] = { nom = e.nom, date = e.date, image = e.image, hub = true,
                            format = { tonumber(e.format[1]), tonumber(e.format[2]) } }
        end
    end
    ARK_JOURNAL.EditionsHub = ok
    ARK_JOURNAL.Recomposer()
    return ok
end

ARK_JOURNAL.Recomposer()

