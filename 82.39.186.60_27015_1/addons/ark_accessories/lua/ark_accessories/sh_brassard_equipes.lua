-- oink.industries
-- lua source: addons/ark_accessories/lua/ark_accessories/sh_brassard_equipes.lua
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

-- Brassards d'équipe ninja : une seule texture, une couleur par équipe.
--
-- La texture du brassard est BLANCHE (mesurée : luminance 255/255 sur toute la zone
-- couverte par les UV). Multiplier un blanc par une couleur donne cette couleur en
-- saturation pleine — inutile de fabriquer une texture par équipe. Vingt VTF de 341 Ko
-- auraient pesé 6,8 Mo dans le téléchargement des joueurs pour zéro information nouvelle.
--
-- L'index d'équipe voyage dans le champ `iSkin` de l'accessoire, déjà réseauté sur
-- 5 bits (0-31) par sv_accessories.lua. Aucun message à modifier, aucune limite atteinte :
-- il reste 11 emplacements libres. L'index 0 laisse le brassard blanc d'origine.
--
-- Ajouter une équipe = une ligne ici. Aucun contenu workshop à republier.

ARK_BRASSARD = ARK_BRASSARD or {}

ARK_BRASSARD.Modele = "models/slayn/arkaia/arkaia_brassard_police_konoha/arkaia_brassard_police_konoha.mdl"

ARK_BRASSARD.Equipes = {
    [ 1] = { nom = "Rouge",       col = Color(255,   0,   0) },
    [ 2] = { nom = "Vermillon",   col = Color(255,  77,   0) },
    [ 3] = { nom = "Orange",      col = Color(255, 153,   0) },
    [ 4] = { nom = "Jaune",       col = Color(255, 229,   0) },
    [ 5] = { nom = "Citron",      col = Color(204, 255,   0) },
    [ 6] = { nom = "Chartreuse",  col = Color(128, 255,   0) },
    [ 7] = { nom = "Vert vif",    col = Color( 51, 255,   0) },
    [ 8] = { nom = "Vert",        col = Color(  0, 255,  25) },
    [ 9] = { nom = "Emeraude",    col = Color(  0, 255, 102) },
    [10] = { nom = "Jade",        col = Color(  0, 255, 179) },
    [11] = { nom = "Cyan",        col = Color(  0, 255, 255) },
    [12] = { nom = "Azur",        col = Color(  0, 178, 255) },
    [13] = { nom = "Bleu roi",    col = Color(  0, 102, 255) },
    [14] = { nom = "Bleu",        col = Color(  0,  25, 255) },
    [15] = { nom = "Indigo",      col = Color( 51,   0, 255) },
    [16] = { nom = "Violet",      col = Color(128,   0, 255) },
    [17] = { nom = "Amethyste",   col = Color(204,   0, 255) },
    [18] = { nom = "Magenta",     col = Color(255,   0, 230) },
    [19] = { nom = "Fuchsia",     col = Color(255,   0, 153) },
    [20] = { nom = "Rose",        col = Color(255,   0,  77) },
}

-- Couleur d'une équipe, ou nil si l'index n'est pas une équipe (brassard neutre).
-- Appelée par frame et par accessoire rendu : lookup direct, aucune allocation.
function ARK_BRASSARD.Couleur(sModel, iIndex)
    if sModel ~= ARK_BRASSARD.Modele then return nil end
    local t = ARK_BRASSARD.Equipes[iIndex or 0]
    return t and t.col or nil
end

-- ─── Brassard integre aux TENUES (greffe geometrique) ───────────────────────────
--
-- Cinq tenues portent le brassard comme DERNIER sous-materiau (greffe du 21/08).
-- Index 0-based pour SetSubMaterial. Le brassard du modele source
-- (man_tactic_vest_2_variant) fait partie de son materiau principal : pas teintable.
ARK_BRASSARD.VestSlots = {
    ["models/slayn/arkaia/arkaia_man_examiner/arkaia_man_examiner.mdl"]                                     = 1,
    ["models/slayn/arkaia/arkaia_man_examiner_chief/arkaia_man_examiner_chief.mdl"]                         = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_1_kiri/arkaia_man_tactic_vest_1_kiri.mdl"]                 = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_1_konoha/arkaia_man_tactic_vest_1_konoha.mdl"]             = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_1_suna/arkaia_man_tactic_vest_1_suna.mdl"]                 = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_1_variant/arkaia_man_tactic_vest_1_variant.mdl"]           = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_2_kiri/arkaia_man_tactic_vest_2_kiri.mdl"]                 = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_2_suna/arkaia_man_tactic_vest_2_suna.mdl"]                 = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_2_variant/arkaia_man_tactic_vest_2_variant.mdl"]           = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_2_variant_mask/arkaia_man_tactic_vest_2_variant_mask.mdl"] = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_3_kiri/arkaia_man_tactic_vest_3_kiri.mdl"]                 = 1,
    ["models/slayn/arkaia/arkaia_man_tactic_vest_4_kiri/arkaia_man_tactic_vest_4_kiri.mdl"]                 = 2,
    ["models/slayn/arkaia/arkaia_man_vest_03/arkaia_man_vest_03.mdl"]                                       = 1,
    ["models/slayn/arkaia/arkaia_man_vest_03_b/arkaia_man_vest_03_b.mdl"]                                   = 1,
    ["models/slayn/arkaia/arkaia_man_vest_03_c/arkaia_man_vest_03_c.mdl"]                                   = 1,
    ["models/slayn/arkaia/arkaia_man_vest_06/arkaia_man_vest_06.mdl"]                                       = 1,
    ["models/slayn/arkaia/arkaia_man_vest_07/arkaia_man_vest_07.mdl"]                                       = 2,
    ["models/slayn/arkaia/arkaia_woman_examiner_outfit/arkaia_woman_examiner_outfit.mdl"]                   = 1,
    ["models/slayn/arkaia/arkaia_woman_kirigakure_chunin_1/arkaia_woman_kirigakure_chunin_1.mdl"]           = 2,
    ["models/slayn/arkaia/arkaia_woman_tactic_vest/arkaia_woman_tactic_vest.mdl"]                           = 1,
    ["models/slayn/arkaia/arkaia_woman_tactic_vest_2/arkaia_woman_tactic_vest_2.mdl"]                       = 1,
    ["models/slayn/arkaia/arkaia_woman_tactic_vest_mask/arkaia_woman_tactic_vest_mask.mdl"]                 = 1,
    ["models/slayn/arkaia/arkaia_woman_vest_01/arkaia_woman_vest_01.mdl"]                                   = 1,
}

-- Nom de materiau du VMT d'equipe (20 fichiers statiques dans
-- materials/slayn/arkaia/arkaia_brassard_team/team_<slug>.vmt : texture blanche
-- multipliee par $color2 -> couleur pleine, aucun code de rendu, networke par le moteur).
-- Les slots distincts occupes par le brassard, toutes tenues confondues.
-- Sert au nettoyage : quand la tenue portee n'a pas de brassard, ce sont ceux-la
-- qu'il faut relacher pour ne pas peindre une piece quelconque de la tenue suivante.
ARK_BRASSARD.SlotsConnus = {}
do
    local vus = {}
    for _, s in pairs(ARK_BRASSARD.VestSlots) do
        if not vus[s] then vus[s] = true; ARK_BRASSARD.SlotsConnus[#ARK_BRASSARD.SlotsConnus + 1] = s end
    end
    table.sort(ARK_BRASSARD.SlotsConnus)
end

local function slugify(sNom)
    local s = string.lower(sNom)
    s = s:gsub("é","e"):gsub("è","e"):gsub("ê","e"):gsub("[^a-z0-9]+","_"):gsub("^_+",""):gsub("_+$","")
    return s
end

function ARK_BRASSARD.MaterielEquipe(iIndex)
    local t = ARK_BRASSARD.Equipes[iIndex or 0]
    if not t then return nil end
    return "slayn/arkaia/arkaia_brassard_team/team_" .. slugify(t.nom)
end

-- Applique (ou retire, iIndex nil/0) la couleur d'equipe sur N'IMPORTE QUELLE entite
-- portant une tenue greffee : joueur en jeu (serveur, networke par le moteur) ou
-- ClientsideModel d'apercu dans les menus (client, local).
function ARK_BRASSARD.AppliquerEntite(ent, iIndex)
    if not IsValid(ent) then return false end

    local iSlot = ARK_BRASSARD.VestSlots[string.lower(ent:GetModel() or "")]

    -- NETTOYAGE D'ABORD, ET C'EST OBLIGATOIRE.
    --
    -- SetSubMaterial est un override porte par l'ENTITE, pas par le modele : il
    -- SURVIT a SetModel. Une teinte posee sur le slot 1 d'un gilet a brassard
    -- restait donc collee et ressortait sur le slot 1 de la tenue SUIVANTE, qui
    -- n'a pas de brassard du tout et dont ce slot est une piece quelconque
    -- (symptome : une manche ou un plastron peint en couleur d'equipe).
    --
    -- On relache tous les slots de brassard connus SAUF celui de la tenue
    -- courante. Balayer l'ensemble plutot que de se fier a une memoire posee
    -- sur l'entite couvre aussi les joueurs teints avant ce correctif, ou apres
    -- un redemarrage serveur : dans ces cas-la, il n'y a aucune memoire a lire.
    --
    -- Sans danger : sur le CORPS d'un joueur, seul le sous-materiau 0 est
    -- revendique ailleurs (ARK_ApplyBodySkinColor, teinte de peau). Les slots
    -- des tenues greffees n'appartiennent qu'au brassard — les sous-materiaux
    -- de visage, cheveux et bandeau vivent sur l'entite TETE, pas ici.
    for _, s in ipairs(ARK_BRASSARD.SlotsConnus) do
        if s ~= iSlot and ent:GetSubMaterial(s) ~= "" then
            ent:SetSubMaterial(s, "")
        end
    end

    if not iSlot then return false end      -- tenue sans brassard greffe : rien a teindre

    local sMat = iIndex and iIndex > 0 and ARK_BRASSARD.MaterielEquipe(iIndex) or ""
    if ent:GetSubMaterial(iSlot) ~= sMat then
        ent:SetSubMaterial(iSlot, sMat)
    end
    return true
end

-- SERVEUR : la meme chose sur le joueur. SetSubMaterial serveur est networke :
-- tous les clients voient la couleur, zero code de rendu.
function ARK_BRASSARD.AppliquerTenue(ply, iIndex)
    return ARK_BRASSARD.AppliquerEntite(ply, iIndex)
end

