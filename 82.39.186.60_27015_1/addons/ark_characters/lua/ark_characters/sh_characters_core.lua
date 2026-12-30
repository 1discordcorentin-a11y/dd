-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/sh_characters_core.lua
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

ARK_CHARACTER_CREATOR_PAGE1_UI = ARK_CHARACTER_CREATOR_PAGE1_UI or {}

ARK_CHARACTER_CREATOR_PAGE1_UI.PATHS = {
    BACKGROUND_MAIN     = "ark_characters/ark_background/ark_character_background.png",
    BUTTON_BACK         = "ark_characters/ark_autre/ark_character_goback.png",
    BUTTON_NEXT         = "ark_characters/ark_autre/ark_character_next.png",
    BUTTON_DISCONNECT   = "ark_characters/ark_autre/ark_disconnect.png",
    BUTTON_SCALE        = "ark_characters/ark_autre/ark_scale.png",

    VIEWER_BACKGROUND   = "ark_characters/ark_creator1/ark_background/ark_creatorslot_bg.png",
    CREATOR2_BACKGROUND = "ark_characters/ark_creator2/ark_background/ark_creator2_background.png",

    RECTANGLE_MAIN      = "ark_characters/ark_creator2/ark_rectangle/ark_creator_rectangle.png",
    ARROW_RIGHT         = "ark_characters/ark_creator2/ark_rectangle/ark_fleche_droite.png",
    ARROW_LEFT          = "ark_characters/ark_creator2/ark_rectangle/ark_fleche_gauche.png",

    HAIR_BLANC          = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_blanc.png",
    HAIR_BLEU           = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_bleu.png",
    HAIR_BRUN           = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_brun.png",
    HAIR_GRIS           = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_gris.png",
    HAIR_JAUNE          = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_jaune.png",
    HAIR_MARRON         = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_marron.png",
    HAIR_NOIR           = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_noir.png",
    HAIR_ROSE           = "ark_characters/ark_creator2/ark_hair_color/ark_haircolor_rose.png",

    EYE_BLEU            = "ark_characters/ark_creator2/ark_eye_color/ark_eyecolor_bleu.png",
    EYE_BRUN            = "ark_characters/ark_creator2/ark_eye_color/ark_eyecolor_brun.png",
    EYE_GRISCLAIR       = "ark_characters/ark_creator2/ark_eye_color/ark_eyecolor_grisclair.png",
    EYE_GRISFONCE       = "ark_characters/ark_creator2/ark_eye_color/ark_eyecolor_grisfonce.png",
    EYE_VERT            = "ark_characters/ark_creator2/ark_eye_color/ark_eyecolor_vert.png",
}

ARK_CHARACTER_CREATOR_PAGE1_UI.DIMENSIONS = {
    BACKGROUND_MAIN     = { w = 1920, h = 1080 },
    VIEWER_BACKGROUND   = { w = 546,  h = 760 },
    CREATOR2_BACKGROUND = { w = 791,  h = 760 },
    RECTANGLE_MAIN      = { w = 695,  h = 66 },
    ARROW_RIGHT         = { w = 35,   h = 38 },
    ARROW_LEFT          = { w = 35,   h = 38 },
    BUTTON_BACK         = { w = 78,   h = 78 },
    BUTTON_NEXT         = { w = 95,   h = 78 },
    BUTTON_DISCONNECT   = { w = 50,   h = 50 },
    BUTTON_SCALE        = { w = 50,   h = 50 },
    HAIR_ICON           = { w = 32,   h = 32 },
    EYE_ICON            = { w = 32,   h = 32 },
}

ARK_CHARACTER_CREATOR_PAGE1_UI.POSITIONS = {
    BACKGROUND_MAIN     = { x = 0,    y = 0 },
    VIEWER_BACKGROUND   = { x = 179,  y = 160 },
    CREATOR2_BACKGROUND = { x = 923,  y = 160 },

    RECTANGLE_MAIN      = { x = 970,  y = 252 },
    RECTANGLE_EYE       = { x = 970,  y = 435 },
    RECTANGLE_EYEBROW   = { x = 970,  y = 623 },
    RECTANGLE_NOSE      = { x = 970,  y = 710 },
    RECTANGLE_MOUTH     = { x = 970,  y = 807 },

    ARROW_RIGHT         = { x = 1617, y = 260 },
    ARROW_LEFT          = { x = 986,  y = 260 },

    BUTTON_BACK         = { x = 57,   y = 953 },
    BUTTON_NEXT         = { x = 1770, y = 953 },
    BUTTON_DISCONNECT   = { x = 32,   y = 1323 },
    BUTTON_SCALE        = { x = 607,  y = 805 },

    HAIR_BLANC          = { x = 1308, y = 364 },
    HAIR_BLEU           = { x = 1050, y = 370 },
    HAIR_BRUN           = { x = 1100, y = 370 },
    HAIR_GRIS           = { x = 1150, y = 370 },
    HAIR_JAUNE          = { x = 1200, y = 370 },
    HAIR_MARRON         = { x = 1250, y = 370 },
    HAIR_NOIR           = { x = 986,  y = 364 },
    HAIR_ROSE           = { x = 1350, y = 370 },

    EYE_BLEU            = { x = 1000, y = 450 },
    EYE_BRUN            = { x = 981,  y = 542 },
    EYE_GRISCLAIR       = { x = 1100, y = 450 },
    EYE_GRISFONCE       = { x = 1150, y = 450 },
    EYE_VERT            = { x = 1200, y = 450 },

    EYE_ARROW_LEFT      = { x = 986,  y = 445 },
    EYE_ARROW_RIGHT     = { x = 1617, y = 444 },

    EYEBROW_ARROW_LEFT  = { x = 986,  y = 633 },
    EYEBROW_ARROW_RIGHT = { x = 1617, y = 632 },

    NOSE_ARROW_LEFT     = { x = 986,  y = 720 },
    NOSE_ARROW_RIGHT    = { x = 1617, y = 719 },

    MOUTH_ARROW_LEFT    = { x = 985,  y = 817 },
    MOUTH_ARROW_RIGHT   = { x = 1616, y = 816 },
}

ARK_SkinColorMap = {

    ["models/ark_characters/ark_skincolor/ark_skincolor_peau1"] = Vector(0.988, 0.910, 0.816),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau2"] = Vector(0.957, 0.843, 0.698),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau3"] = Vector(0.957, 0.796, 0.647),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau4"] = Vector(0.914, 0.765, 0.604),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau5"] = Vector(0.882, 0.725, 0.537),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau6"] = Vector(0.776, 0.525, 0.259),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau7"] = Vector(0.851, 0.651, 0.420),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau8"] = Vector(0.729, 0.478, 0.341),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau9"] = Vector(0.631, 0.400, 0.243),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau10"] = Vector(0.549, 0.333, 0.137),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau11"] = Vector(0.420, 0.267, 0.137),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau12"] = Vector(0.420, 0.259, 0.149),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau13"] = Vector(0.290, 0.173, 0.114),
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau14"] = Vector(0.169, 0.110, 0.071),
    -- couleur exclusive commande SAM setpeau (#645b58)
    ["models/ark_characters/ark_skincolor/ark_skincolor_staff"] = Vector(0.392, 0.357, 0.345),
}

for k, v in pairs(ARK_SkinColorMap) do
    local newKey = k:gsub("models/ark_characters/", "models/ark_characters/")
    if newKey ~= k then ARK_SkinColorMap[newKey] = v end
end

function ARK_ToVector(col)
    if not col then return Vector(1,1,1) end
    if isvector(col) then return col end

    if isstring(col) then
        if ARK_SkinColorMap[col] then
            return ARK_SkinColorMap[col]
        end
        local r, g, b = col:match("([%d%.]+)[%s,]+([%d%.]+)[%s,]+([%d%.]+)")
        if r and g and b then
            return Vector(tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1)
        end
    end

    if istable(col) then
        return Vector(
            tonumber(col.r) or tonumber(col[1]) or 1,
            tonumber(col.g) or tonumber(col[2]) or 1,
            tonumber(col.b) or tonumber(col[3]) or 1
        )
    end

    return Vector(1,1,1)
end

if CLIENT then
    function ARK_ShowMenuLoadingScreen()
        if IsValid(ARK_LoadingScreen) then ARK_LoadingScreen:Remove() end

        ARK_LoadingScreen = vgui.Create("DPanel")
        ARK_LoadingScreen:SetSize(ScrW(), ScrH())
        ARK_LoadingScreen:SetPos(0, 0)
        ARK_LoadingScreen:SetZPos(9999)
        ARK_LoadingScreen:SetMouseInputEnabled(false)

        local bgMat = Material("ark_characters_v2/selection/ark_background.png", "noclamp smooth")

        ARK_LoadingScreen.Paint = function(self, w, h)

            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, w, h)

            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(bgMat)
            surface.DrawTexturedRect(0, 0, w, h)
        end
    end
end

ARK_CHARACTER_CREATOR_PAGE2_UI = ARK_CHARACTER_CREATOR_PAGE2_UI or {}

ARK_CHARACTER_CREATOR_PAGE2_UI.PATHS = {
    BACKGROUND_MAIN   = "ark_characters/ark_background/ark_character_background.png",
    VIEWER_BACKGROUND = "ark_characters/ark_creator1/ark_background/ark_creatorslot_bg.png",
    BUTTON_BACK       = "ark_characters/ark_autre/ark_character_goback.png",
    BUTTON_NEXT       = "ark_characters/ark_autre/ark_character_next.png",
    BUTTON_DISCONNECT = "ark_characters/ark_autre/ark_disconnect.png",

    SIZE              = "ark_characters/ark_autre/ark_size.png",
    FACTION_KONOHA    = "ark_characters/ark_creator3/ark_creator_konoha.png",
    FACTION_KIRI      = "ark_characters/ark_creator3/ark_creator_kiri.png",
    FACTION_SUNA      = "ark_characters/ark_creator3/ark_creator_suna.png",
    SLOT_BACKGROUND   = "ark_characters/ark_creator3/ark_creator_background.png",
    BUTTON_BOY        = "ark_characters/ark_creator3/ark_creator_boy.png",
    BUTTON_GIRL       = "ark_characters/ark_creator3/ark_creator_girl.png",

    SKIN_1            = "models/ark_characters/ark_skincolor/ark_skincolor_1.png",
    SKIN_2            = "models/ark_characters/ark_skincolor/ark_skincolor_2.png",
    SKIN_3            = "models/ark_characters/ark_skincolor/ark_skincolor_3.png",
    SKIN_4            = "models/ark_characters/ark_skincolor/ark_skincolor_4.png",
    SKIN_5            = "models/ark_characters/ark_skincolor/ark_skincolor_5.png",
}

ARK_CHARACTER_CREATOR_PAGE2_UI.DIMENSIONS = {
    BACKGROUND_MAIN   = { w = 1920, h = 1080 },
    VIEWER_BACKGROUND = { w = 546,  h = 760 },
    BUTTON_BACK       = { w = 78,   h = 78 },
    BUTTON_NEXT       = { w = 95,   h = 78 },
    BUTTON_DISCONNECT = { w = 50,   h = 50 },

    SIZE              = { w = 433,  h = 58 },
    FACTION_KONOHA    = { w = 383,  h = 262 },
    FACTION_KIRI      = { w = 383,  h = 262 },
    FACTION_SUNA      = { w = 383,  h = 262 },
    SLOT_BACKGROUND   = { w = 646,  h = 448 },
    BUTTON_BOY        = { w = 526,  h = 90 },
    BUTTON_GIRL       = { w = 526,  h = 90 },
    SKIN              = { w = 30,   h = 30 },
}

ARK_CHARACTER_CREATOR_PAGE2_UI.POSITIONS = {
    BACKGROUND_MAIN   = { x = 0,    y = 0 },
    VIEWER_BACKGROUND = { x = 179,  y = 160 },

    SIZE              = { x = 236,  y = 791 },
    FACTION_KONOHA    = { x = 897,  y = 160 },
    FACTION_KIRI      = { x = 1124, y = 160 },
    FACTION_SUNA      = { x = 1351, y = 160 },
    SLOT_BACKGROUND   = { x = 991,  y = 459 },
    BUTTON_BOY        = { x = 1061, y = 535 },
    BUTTON_GIRL       = { x = 1061, y = 657 },

    BUTTON_BACK       = { x = 57,   y = 953 },
    BUTTON_NEXT       = { x = 1770, y = 953 },
    BUTTON_DISCONNECT = { x = 32,   y = 1323 },

    SKIN_1            = { x = 1063, y = 823 },
}

SELECT_UI_PATHS = {
    BACKGROUND        = "ark_characters_v2/selection/ark_background.png",
    SLOT_LEFT         = "ark_characters_v2/selection/ark_slot_left.png",
    SLOT_MIDDLE       = "ark_characters_v2/selection/ark_slot_mid.png",
    SLOT_RIGHT        = "ark_characters_v2/selection/ark_slot_right.png",

    SLOT_LEFT_EMPTY   = "ark_characters_v2/selection/ark_slot_left.png",
    SLOT_MIDDLE_EMPTY = "ark_characters_v2/selection/ark_slot_mid.png",
    SLOT_RIGHT_EMPTY  = "ark_characters_v2/selection/ark_slot_right.png",

    LANTERN_G         = "ark_characters_v2/selection/ark_lantern_gauche.png",
    LANTERN_D         = "ark_characters_v2/selection/ark_lantern_droite.png",

    TITLE_SELECT      = "ark_characters_v2/selection/ark_select_text.png",
    TITlE_ANIM        = "ark_characters_v2/selection/ark_anim_text.png",

    BTN_BACK          = "ark_characters_v2/selection/ark_back.png",
    BTN_ANIM          = "ark_characters_v2/selection/ark_animateur_btn.png",

    LOCK              = "ark_characters_v2/selection/ark_lock.png",
    VIP               = "ark_characters_v2/selection/ark_vip.png",
    VIP_PLUS          = "ark_characters_v2/selection/ark_vip_plus.png",
    PLUS              = "ark_characters_v2/selection/ark_plus.png",
}

SELECT_UI_DIMENSIONS = {
    BACKGROUND        = { w = 1920, h = 1080 },
    SLOT_LEFT         = { w = 454,  h = 696 },
    SLOT_MIDDLE       = { w = 454,  h = 696 },
    SLOT_RIGHT        = { w = 454,  h = 696 },
    SLOT_LEFT_EMPTY   = { w = 454,  h = 696 },
    SLOT_MIDDLE_EMPTY = { w = 454,  h = 696 },
    SLOT_RIGHT_EMPTY  = { w = 454,  h = 696 },

    LANTERN_G         = { w = 870,  h = 867 },
    LANTERN_D         = { w = 1340, h = 1080 },

    TITLE_SELECT      = { w = 1086, h = 137 },
    TITLE_ANIM        = { w = 389,  h = 137 },

    BTN_BACK          = { w = 35,   h = 50 },
    BTN_ANIM          = { w = 210,  h = 50 },

    LOCK              = { w = 67,   h = 67 },
    VIP               = { w = 103,  h = 99 },
    VIP_PLUS          = { w = 123,  h = 99 },
    PLUS              = { w = 70,   h = 70 },
}

SELECT_UI_POSITIONS = {
    BACKGROUND        = { x = 0,    y = 0 },
    SLOT_LEFT         = { x = 188,  y = 193 },
    SLOT_MIDDLE       = { x = 743,  y = 193 },
    SLOT_RIGHT        = { x = 1298, y = 193 },

    LANTERN_G         = { x = -125, y = -78 },
    LANTERN_D         = { x = 1603, y = -78 },

    TITLE_SELECT      = { x = 442,  y = 27 },
    TITLE_ANIM        = { x = 775,  y = 38 },

    BTN_BACK          = { x = 107,  y = 954 },
    BTN_ANIM          = { x = 1579, y = 993 },
}

-- PERSONNAGES D'ANIMATION : combien un animateur peut en avoir.
--
-- Rien a voir avec les emplacements de joueur (3, VIP mis a part) : ce pool est
-- separe en base (ark_is_animation_character) et hors progression. Un animateur
-- monte des scenes, il lui faut des figurants — le plafond n'est la que pour
-- borner la table, pas pour rationner.
--
-- L'ecran animateur compte exactement autant de places dans son decor
-- (cl_characters_animator.lua, NB_PLACES) : les deux chiffres vont ensemble,
-- un personnage sans place a l'ecran serait invisible et injouable.
ARK_ANIM_MAX_CHARACTERS = 10

ARK_CHAR_WHITELIST = ARK_CHAR_WHITELIST or {}

ARK_CHAR_WHITELIST.MODELS = {
    ["models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"] = true,
    ["models/arkaia/slayn/2/naruto_head/head_01.mdl"] = true,
    ["models/arkaia/slayn/2/naruto_head/head_02.mdl"] = true,
    ["models/player/kleiner.mdl"] = true,
}

ARK_HEAD_MODELS = ARK_HEAD_MODELS or {
    "models/arkaia/slayn/2/naruto_head/head_01.mdl",
    "models/arkaia/slayn/2/naruto_head/head_02.mdl",
}

ARK_HAIR_BG_PER_HEAD = 92
ARK_HAIR_BG_SUR_TETE = ARK_HAIR_BG_PER_HEAD * #ARK_HEAD_MODELS   -- 184

-- LE CRANE NU N'EXISTE PAS DANS LE MODELE : les 92 sous-modeles du bodygroup
-- « Headgear » sont 92 vraies coiffures. Le 1 (Man_AllBack_02) est le premier
-- des quarante-trois qui n'utilisent QUE le materiau des cheveux — ni bande de
-- tissu, ni plaque de village. Choisi la et rendu invisible, il fait un crane
-- nu ; le 0, lui, porte le bandeau et le collait a tout le monde.
ARK_HAIR_BG_CHAUVE = 1

-- CE QU'IL FAUT POSER SUR UN CRANE, POUR UN INDEX DE COIFFURE DONNE.
--
-- En dessous de la 184e, l'index EST le bodygroup. Au-dela, c'est un index
-- global : la coiffure vit dans un modele a part, et le crane doit rester nu.
-- Passer l'index global tel quel a SetBodygroup demanderait un sous-modele qui
-- n'existe pas — le moteur ne dit rien et laisse le sous-modele 0, c'est-a-dire
-- une coupe qui n'est pas la sienne.
--
-- Ce calcul etait recopie a la main dans SEPT fichiers, et trois l'avaient
-- oublie. Il n'existe plus qu'ici.
function ARK_BodygroupCraneNu(index)
    local n = tonumber(index)
    if not n then return nil end
    if n >= ARK_HAIR_BG_SUR_TETE then return ARK_HAIR_BG_CHAUVE end
    return n
end

-- ── LES COIFFURES QUI NE SONT PAS SUR LA TETE ──────────────────────────────
--
-- Nos 184 premieres coiffures sont FONDUES dans les deux modeles de tete, en
-- bodygroup « Headgear ». En ajouter une demandait de recompiler un visage de
-- 1,3 Mo, et on plafonnait donc a ce que les deux tetes portaient.
--
-- Les suivantes vivent dans des modeles de CHEVEUX SEULS : pas de visage, pas
-- de flex, juste un bodygroup. Ils portent exactement les 28 os de nos tetes,
-- donc un bone merge suffit a les poser. Ajouter des coiffures ne coute plus
-- qu'un fichier.
--
-- L'ENTITE N'EXISTE QUE SI ELLE SERT. Un personnage coiffe dans les 184
-- premieres n'en paie pas une seule : c'est la difference entre une troisieme
-- entite par joueur et une troisieme entite par joueur CONCERNE.
--
--  liste les bodygroups RETENUS de chaque modele, dans l'ordre. Les
-- doublons de nos 184 en sont absents, et le sous-modele 123 de cheveux_2 aussi
-- (il reclame un materiau qui n'existe nulle part, meme pas a la source).
local PREFIXE = "models/arkaia/slayn/2/naruto_head/"

ARK_HAIR_MODELES = {
    { modele = PREFIXE .. "arkaia_cheveux_2.mdl",
      cheveux = { 0, 3, 4, 5, 6, 12, 13, 15, 16, 17, 18 }, tissu = { 1, 7, 11 }, plaque = { 2 },
      texture = { [3] = "arkaia/slayn/2/naruto_head/texture_jinpachi", [6] = "arkaia/slayn/2/naruto_head/texture_mifunehair", [12] = "models/slayn/arkaia/naruto_head/eraz_txt1", [13] = "models/slayn/arkaia/naruto_head/eraz_txt3", [15] = "models/slayn/arkaia/naruto_head/eraz_txt2", [16] = "models/slayn/arkaia/naruto_head/eraz_txt4", [17] = "models/slayn/arkaia/naruto_head/eraz_txt5", [18] = "models/slayn/arkaia/naruto_head/eraz_txt5" },
      bgs = { 20, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 124, 125, 126, 127, 128, 129 } },
    { modele = PREFIXE .. "arkaia_cheveux_3.mdl",
      cheveux = { 0 }, tissu = {  }, plaque = {  },
      bgs = { 0 } },
    { modele = PREFIXE .. "arkaia_cheveux_4.mdl",
      cheveux = { 0 }, tissu = { 1 }, plaque = {  },
      bgs = { 0, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78 } },
    { modele = PREFIXE .. "arkaia_cheveux_5.mdl",
      cheveux = { 0 }, tissu = { 1 }, plaque = { 2 },
      bgs = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76 } },
    -- NOS COUPES A NOUS (atelier des coupes). Une par bodygroup, dans l'ordre de
    -- mise en ligne : on ajoute a la fin de `bgs`, jamais au milieu.
    -- `dessin` : la texture porte le crane tondu et les brins, elle ne doit
    -- jamais etre remplacee par un aplat (TeindreCheveux). Les liens rouges ont
    -- leur couleur dans leur materiau : ni tissu ni plaque a teindre.
    { modele = "models/arkaia/41870263/arkaia_41870263.mdl",
      cheveux = { 0 }, tissu = {  }, plaque = {  }, dessin = true,
      texture = { [0] = "models/arkaia/41870263/arkaia_41870263_a" },
      bgs = { 0, 1, 2, 3 } }, -- 315 : sept tresses collees ; 316 : haute queue a quatre bulles ; 317 : noeud a deux boucles ; 318 : eventail
}

-- Combien de coiffures chaque modele apporte, et l'index global ou il commence.
do
    local n = ARK_HAIR_BG_SUR_TETE
    for _, src in ipairs(ARK_HAIR_MODELES) do
        src.depart = n
        n = n + #src.bgs
    end
    ARK_HAIR_BG_TOTAL = n
end

-- Les coiffures qui n'ont NI bande de tissu NI plaque de village dans leur
-- maillage : le reglage de couleur de bandeau n'y change rien. Releve sur les
-- materiaux de chaque sous-modele, pas devine.
ARK_HAIR_SANS_BANDEAU = {}
for _, g in ipairs({ 184, 185, 186, 187, 188, 189, 190, 192, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 209, 210, 211, 212, 214, 220, 221, 222, 223, 224, 225, 226, 227, 229, 232, 233, 235, 238, 242, 243, 244, 245, 246, 248, 249, 252, 253, 254, 256, 257, 259, 260, 261, 263, 264, 265, 266, 269, 270, 271, 273, 274, 275, 276, 280, 281, 283, 284, 285, 286, 287, 288, 289, 290, 291, 293, 294, 297, 299, 300, 304, 305, 306, 307, 308, 309, 310, 311, 312, 315, 316, 317, 318 }) do ARK_HAIR_SANS_BANDEAU[g] = true end

-- Le modele de cheveux d'un index global, ou nil si la coiffure est portee par
-- la tete elle-meme.
function ARK_ResolveCheveuxModele(globalIndex)
    globalIndex = math.floor(tonumber(globalIndex) or 0)
    if globalIndex < ARK_HAIR_BG_SUR_TETE then return nil end
    for _, src in ipairs(ARK_HAIR_MODELES) do
        local rang = globalIndex - src.depart
        if rang >= 0 and rang < #src.bgs then
            return src.modele, src.bgs[rang + 1]
        end
    end
    return nil
end

-- LA VALEUR STOCKEE EST CELLE QUE CETTE FONCTION REND. Pour les 184 premieres
-- c'est un bodygroup local, et le modele de tete dit laquelle des deux ; au-dela
-- c'est l'index global lui-meme, sur la tete par defaut. Les deux plages ne se
-- recouvrent pas (0..91 contre 184 et plus), donc ARK_GetGlobalHairIndex sait
-- toujours d'ou il vient — et aucune colonne n'a eu besoin de bouger.
function ARK_ResolveHeadByHairBodygroup(globalIndex)
    globalIndex = tonumber(globalIndex) or 0
    if globalIndex < 0 then globalIndex = 0 end
    if globalIndex >= (ARK_HAIR_BG_TOTAL or ARK_HAIR_BG_SUR_TETE) then
        globalIndex = (ARK_HAIR_BG_TOTAL or ARK_HAIR_BG_SUR_TETE) - 1
    end
    if globalIndex >= ARK_HAIR_BG_SUR_TETE then
        -- coiffure portee par un modele a part : la tete reste nue
        return ARK_HEAD_MODELS[1], globalIndex
    end
    local headIdx     = math.floor(globalIndex / ARK_HAIR_BG_PER_HEAD) + 1
    local realBodygrp = globalIndex % ARK_HAIR_BG_PER_HEAD
    return ARK_HEAD_MODELS[headIdx] or ARK_HEAD_MODELS[1], realBodygrp
end

function ARK_GetGlobalHairIndex(headModel, realBodygroup)
    realBodygroup = tonumber(realBodygroup) or 0
    if realBodygroup >= ARK_HAIR_BG_SUR_TETE then return realBodygroup end
    for i, mdl in ipairs(ARK_HEAD_MODELS) do
        if mdl == headModel then
            return (i - 1) * ARK_HAIR_BG_PER_HEAD + realBodygroup
        end
    end
    return realBodygroup
end

ARK_CHAR_WHITELIST.FACTIONS = {
    ["Konoha"] = true,
    ["Kiri"] = true,
    ["Suna"] = true,
    ["Nukenin"] = true,
    ["Akatsuki"] = true,
    ["Vagabond"] = true,
}

ARK_CHAR_FACTION_MODELS = {
    ["Konoha"] = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl",
    ["Suna"] = "models/slayn/arkaia/arkaia_archeologue/arkaia_archeologue.mdl",
    ["Kiri"] = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl",
    ["Nukenin"] = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"
}

ARK_CHAR_DEFAULT_MODEL = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl"

for _, mdl in pairs(ARK_CHAR_FACTION_MODELS) do
    ARK_CHAR_WHITELIST.MODELS[mdl] = true
end

ARK_CHAR_WHITELIST.HAIR_SUBMATS = {
    ["models/ark_characters/hair_color/ark_haircolor_blanc1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_blanc2"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_blanc3"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_bleu1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_bleu3"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_bleu4-1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_bleu5"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_bleu6"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron2"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron3"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron5"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron6"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron7"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_marron8"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_noire1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_noire5"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_orange"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_rose"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_rouge1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_rouge2"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_rouge3"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_vert1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_vert2"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_violet1"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_violet2"] = true,
    ["models/ark_characters/hair_color/ark_haircolor_violet3"] = true,
    [""] = true,
}

ARK_CHAR_WHITELIST.EYE_SUBMATS = {
    ["models/ark_characters/ark_eyecolor/ark_blanc1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_bleu1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_bleu2"] = true,
    ["models/ark_characters/ark_eyecolor/ark_bleu3"] = true,
    ["models/ark_characters/ark_eyecolor/ark_bleu4"] = true,
    ["models/ark_characters/ark_eyecolor/ark_bleu5"] = true,
    ["models/ark_characters/ark_eyecolor/ark_marron1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_marron2"] = true,
    ["models/ark_characters/ark_eyecolor/ark_marron3"] = true,
    ["models/ark_characters/ark_eyecolor/ark_marron4"] = true,
    ["models/ark_characters/ark_eyecolor/ark_marron5"] = true,
    ["models/ark_characters/ark_eyecolor/ark_noir1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_noir2"] = true,
    ["models/ark_characters/ark_eyecolor/ark_noir3"] = true,
    ["models/ark_characters/ark_eyecolor/ark_noir4"] = true,
    ["models/ark_characters/ark_eyecolor/ark_noir5"] = true,
    ["models/ark_characters/ark_eyecolor/ark_rose1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_rouge1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_rouge2"] = true,
    ["models/ark_characters/ark_eyecolor/ark_vert1"] = true,
    ["models/ark_characters/ark_eyecolor/ark_vert2"] = true,
    ["models/ark_characters/ark_eyecolor/ark_vert3"] = true,
    ["models/ark_characters/ark_eyecolor/ark_vert4"] = true,
    ["models/ark_characters/ark_eyecolor/ark_vert5"] = true,
    ["models/ark_characters/ark_eyecolor/ark_violet1"] = true,
}

local yeux_v2 = {
    "ark_autre/ark_byakugan-1", "ark_autre/ark_chinoike", "ark_autre/ark_jiraiya",
    "ark_autre/ark_kakuzu", "ark_autre/ark_Kyuubi", "ark_autre/ark_marque maudite",
    "ark_autre/ark_orochimaru", "ark_autre/ark_sanbi", "ark_autre/ark_shukaku",
    "ark_uchiha/ark_Mangekyou", "ark_uchiha/ark_sharingan_cosmetique", "ark_uchiha/ark_sharingan_cosmetique2",
    "ark_uchiha/ark_sharingan_cosmetique3", "ark_uchiha/ark_sharingan_cosmetique4", "ark_uchiha/ark_sharingan_cosmetique5",
    "ark_uchiha/ark_sharingan_cosmetique6", "ark_uchiha/ark_sharingan_cosmetique7-1", "ark_uchiha/ark_sharingan_cosmetique7",
    "ark_uchiha/ark_tomoe1", "ark_uchiha/ark_tomoe2", "ark_uchiha/ark_tomoe3",
    "ark_toshi/ark_hoshigaki", "ark_toshi/ark_jashin", "ark_toshi/ark_kakuzu", "ark_toshi/ark_manekineko",
    "ark_clan/izuno/pupilles",
}
for i=1, 30 do table.insert(yeux_v2, "ark_palette1/ark_pallette_"..i) end
for i=1, 30 do table.insert(yeux_v2, "ark_palette2/ark_pallette_"..i.."_v2") end

for _, mat in ipairs(yeux_v2) do
    ARK_CHAR_WHITELIST.EYE_SUBMATS["models/ark_characters/ark_eyecolor/" .. mat] = true
end

ARK_CHAR_WHITELIST.EYE_SUBMATS["models/ark_characters/ark_clan/izuno/pupilles"] = true
for i = 1, 4 do ARK_CHAR_WHITELIST.EYE_SUBMATS["models/ark_characters/ark_soleil/ark_soleil_" .. i] = true end   -- Taiyogan
-- Yeux du Renouveau (clan Suiko) : l'oeil greffe, une fois le clan ouvert (ARK_SUIKO.MODE 2)
if ARK_SUIKO and (ARK_SUIKO.MODE or 0) >= 2 then
    ARK_CHAR_WHITELIST.EYE_SUBMATS["models/ark_characters/ark_suiko/ark_suiko_1"] = true
end
ARK_CHAR_WHITELIST.EYE_SUBMATS["models/ark_characters/ark_karatachi/ark_kirisogan"] = true

ARK_CHAR_WHITELIST.BANDEAU_SUBMATS = {
    ["models/ark_characters/ark_bandeau/ark_bandeau_1"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_2"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_3"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_4"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_5"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_6"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_7"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_8"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_9"] = true,
    ["models/ark_characters/ark_bandeau/ark_bandeau_10"] = true,
}

ARK_CHAR_WHITELIST.SKIN_COLORS = {
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau1"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau2"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau3"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau4"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau5"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau6"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau7"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau8"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau9"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau10"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau11"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau12"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau13"] = true,
    ["models/ark_characters/ark_skincolor/ark_skincolor_peau14"] = true,
}

local function ARK_DuplicateWhitelistPaths(wl)
    local toAdd = {}
    for k, v in pairs(wl) do
        if isstring(k) then
            local newKey = k:gsub("models/ark_characters/", "models/ark_characters/")
            if newKey ~= k then toAdd[newKey] = true end
            local oldKey = k:gsub("models/ark_characters/", "models/ark_characters/")
            if oldKey ~= k then toAdd[oldKey] = true end
        end
    end
    for k, v in pairs(toAdd) do wl[k] = v end
end

ARK_DuplicateWhitelistPaths(ARK_CHAR_WHITELIST.HAIR_SUBMATS)
ARK_DuplicateWhitelistPaths(ARK_CHAR_WHITELIST.EYE_SUBMATS)
ARK_DuplicateWhitelistPaths(ARK_CHAR_WHITELIST.BANDEAU_SUBMATS)
ARK_DuplicateWhitelistPaths(ARK_CHAR_WHITELIST.SKIN_COLORS)

-- UNE COULEUR LIBRE : trois nombres en 0..1 separes par des virgules.
--
-- C'est la forme que prennent les cheveux, les sourcils et le bandeau quand le
-- joueur choisit sa teinte au nuancier plutot qu'une pastille du catalogue.
-- ARK_ToVector sait deja la lire ; les colonnes concernees sont des VARCHAR.
--
-- La chaine est relue composante par composante, rien de ce qui arrive du
-- client n'est recopie tel quel. Et une couleur ne donne aucun droit : c'est la
-- seule raison pour laquelle on peut se permettre de la laisser libre.
--
-- LA PEAU N'EN FAIT PAS PARTIE : ses quatorze carnations restent une liste
-- fermee (voir ARK_ValidateCharacterPayload).
function ARK_EstCouleurLibre(v)
    if not isstring(v) then return false end
    local r, g, b = string.match(v, "^([%d%.]+),([%d%.]+),([%d%.]+)$")
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
    if not r or not g or not b then return false end
    -- r ~= r : NaN. Un « nan,nan,nan » passerait le motif et ferait un Vector
    -- que le moteur n'aime pas.
    if r ~= r or g ~= g or b ~= b then return false end
    return r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1
end

ARK_CHAR_WHITELIST.GENDERS = {
    ["Homme"] = true,
    ["Femme"] = true,
}

local function ucfirst(str)
    return (str and str ~= "") and (str:sub(1,1):upper() .. str:sub(2):lower()) or str
end

-- LE NOM D'UN PERSONNAGE, RELU CARACTERE PAR CARACTERE.
--
-- L'ancien motif `^[A-Za-zÀ-ÿ%s%-']+$` travaillait sur des OCTETS : « À-ÿ »
-- y devenait la plage 0x80-0xC3, qui laissait passer l'espace insecable, les
-- caracteres de controle et n'importe quel octet UTF-8 isole. `%s`, lui,
-- acceptait tabulations et sauts de ligne : un nom sur deux lignes dans le
-- chat, ou un nom de clan colle par un blanc que le filtre ne voyait pas.
--
-- On decode donc le texte et on ne garde que les lettres ASCII, les lettres
-- latines accentuees (U+00C0 a U+00FF, sans × ni ÷), l'espace simple, le
-- tiret et l'apostrophe. Le nom est RECONSTRUIT a partir de ces caracteres :
-- ce qui part en base est toujours de l'UTF-8 propre. Les espaces sont
-- resserres et rognes, parce que l'ancien ecran colle « prenom .. " " .. nom »
-- et peut laisser un blanc final sans que le joueur y soit pour rien.
--
-- Rend le nom normalise, ou nil.
local function LettreDeNom(cp)
    return (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122)
        or cp == 32 or cp == 45 or cp == 39
        or (cp >= 0xC0 and cp <= 0xFF and cp ~= 0xD7 and cp ~= 0xF7)
end

function ARK_CHAR_NomNormalise(nom)
    if not isstring(nom) or nom == "" or #nom > 256 then return nil end
    if not utf8.len(nom) then return nil end

    local morceaux, lettres = {}, 0
    local ok = pcall(function()
        for _, cp in utf8.codes(nom) do
            if not LettreDeNom(cp) then error("caractere refuse") end
            if cp ~= 32 and cp ~= 45 and cp ~= 39 then lettres = lettres + 1 end
            morceaux[#morceaux + 1] = utf8.char(cp)
        end
    end)
    -- Un nom fait au moins d'une lettre : « - ' - » n'en est pas un.
    if not ok or lettres == 0 then return nil end

    local propre = string.Trim((string.gsub(table.concat(morceaux), " +", " ")))
    if propre == "" then return nil end
    return propre
end

-- LES MORPHS DU VISAGE, NETTOYES UNE FOIS POUR TOUTES.
--
-- Seul le type « table » etait verifie : la table du client partait telle
-- quelle en base et en memoire, puis sur le fil, ou `net.WriteFloat` plantait
-- sur la premiere valeur qui n'etait pas un nombre — dans le Tick de vidage, a
-- chaque rediffusion. Au-dela de 255 entrees, le compteur sur huit bits
-- debordait et chaque client lisait la suite du message de travers.
--
-- Un nom de morph est un identifiant court ; un poids, un nombre fini entre 0
-- et 1. Les deux ecrans n'envoient rien d'autre (l'ancien envoie aussi les
-- zeros de chaque categorie : moins d'une centaine d'entrees). Seuls les poids
-- non nuls sont gardes : un morph absent vaut zero chez le client.
--
-- Rend la table propre, ou nil si le client a envoye autre chose.
ARK_CHAR_FLEX_MAX = 128

function ARK_CHAR_NettoyerFlex(flex)
    if flex == nil then return {} end
    if not istable(flex) then return nil end

    if ARK_FACE and not ARK_FACE.ValidMetadata(flex) then return nil end
    if ARK_PILOSITE and not ARK_PILOSITE.Valide(flex) then return nil end
    local propre, n = {}, 0
    for nom, poids in pairs(flex) do
        n = n + 1
        if n > ARK_CHAR_FLEX_MAX then return nil end
        if not isstring(nom) or #nom > 48 or not string.match(nom, "^[%w_%-%.]+$") then return nil end
        -- poids ~= poids : NaN.
        if not isnumber(poids) or poids ~= poids or poids < 0 or poids > 1 then return nil end
        if poids > 0 then propre[nom] = poids end
    end
    return propre
end

-- UN NOMBRE FINI. tonumber("nan") et tonumber("inf") rendent des nombres, et
-- les bornes `x < a or x > b` laissent passer NaN sans rien dire.
local function NombreFini(v)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return nil end
    return n
end

-- UN MORCEAU DE NOM QUI EST UN NOM DE CLAN RESERVE.
local function MorceauReserve(payload, morceau)
    if not ARK_CLANS then return false end
    if not (ARK_CLANS[morceau] or ARK_CLANS[ucfirst(morceau)]) then return false end
    if not SERVER then return false end
    local canUse = hook.Run("ARK_CanUseClanName", payload._ply, morceau)
    local ply = payload._ply
    local isAdmin = IsValid(ply) and ply:IsAdmin()
    return canUse ~= true and not isAdmin
end

--- LE NOM QU'UN JOUEUR SE DONNE CHEZ LE CHIRURGIEN.
---
--- Mêmes règles qu'à la création : caractères relus un par un
--- (ARK_CHAR_NomNormalise), 2 à 48 octets, et pas de nom de clan qu'on ne
--- porte pas. Deux différences, voulues :
---   · un morceau réservé REFUSE au lieu d'être retiré en silence : le joueur
---     choisit son nom, il doit savoir pourquoi on le lui refuse ;
---   · un nom de clan est accepté s'il est celui du clan du personnage, ou s'il
---     figurait déjà dans son nom (né dans un clan, nommé par le staff…) : on
---     ne retire à personne ce qu'il porte déjà.
---
--- Rend le nom normalisé, ou nil et la raison du refus.
function ARK_CHAR_ValiderNom(ply, complet)
    if not isstring(complet) then return nil, "Nom invalide." end
    local nom = ARK_CHAR_NomNormalise(complet)
    if not nom then return nil, "Lettres, espaces, tirets et apostrophes uniquement." end
    if #nom < 2 or #nom > 48 then return nil, "Le nom complet fait de 2 a 48 caracteres." end

    local deja = {}
    local fiche = IsValid(ply) and ply.Ark_CharacterData
    for mot in string.gmatch((fiche and fiche.ark_firstname) or "", "[^ %-']+") do
        deja[string.lower(mot)] = true
    end
    local clan = (fiche and fiche.ark_clan) or (IsValid(ply) and ply:GetNWString("Ark_Clan", "")) or ""
    if clan ~= "" then deja[string.lower(clan)] = true end

    local payload = { _ply = ply }
    for mot in string.gmatch(nom, "[^ %-']+") do
        if not deja[string.lower(mot)] and MorceauReserve(payload, mot) then
            return nil, "« " .. mot .. " » est un nom de clan reserve."
        end
    end
    return nom
end

function ARK_ValidateCharacterPayload(payload, isUpdate)
    if not payload or type(payload) ~= "table" then return false, "Invalid payload type" end

    local data = {
        firstName = payload.firstName or payload.first_name,
        bodyModel = payload.bodyModel or payload.body_model,
        headModel = payload.headModel or payload.head_model,
        faction   = payload.faction,
        sex       = payload.sex,
        hairSubmat = payload.hairSubmat or payload.hair_submat,
        -- Les sourcils n'etaient pas repris ici : le controle plus bas lisait
        -- un champ qui n'existait pas et ne s'executait jamais.
        browSubmat = payload.browSubmat or payload.brow_submat,
        eyeSubmatL = payload.eyeSubmatLeft or payload.eye_submat_left,
        eyeSubmatR = payload.eyeSubmatRight or payload.eye_submat_right,
        skinColor = payload.skinColor or payload.skin_color,
        bandeauSubmat = payload.bandeauSubmat or payload.bandeau_submat,
        scale     = payload.scale,
        taille    = payload.taille,
        flex      = payload.flex,
        hairBG    = payload.hairBodygroup or payload.hair_bodygroup
    }

    if not isUpdate then
        if not data.firstName or type(data.firstName) ~= "string" then return false, "Missing name" end

        local nom = ARK_CHAR_NomNormalise(data.firstName)
        if not nom then return false, "Invalid characters in name" end

        -- CHAQUE MORCEAU COMPTE, qu'il soit separe par un espace, un tiret ou
        -- une apostrophe : « Uchiha-X » ou « D'Uchiha » passaient le filtre,
        -- qui ne coupait que sur l'espace.
        local gardes = {}
        local wasFiltered = false
        for mot, sep in string.gmatch(nom, "([^ %-']+)([ %-']*)") do
            if MorceauReserve(payload, mot) then
                wasFiltered = true
            else
                gardes[#gardes + 1] = mot .. sep
            end
        end

        if wasFiltered then
            local newName = string.Trim((string.gsub(table.concat(gardes), "[ %-']+$", "")))
            if newName == "" then newName = "Citoyen" end
            nom = newName

            if SERVER then
                print("[Arkaïa Security] Name sanitized for " .. (IsValid(payload._ply) and payload._ply:Nick() or "Unknown") .. ": removed restricted clan part. New name: " .. newName)
            end
        end

        -- Le nom normalise est celui qui part en base : on le repose sur le
        -- payload, que l'appelant relit ensuite.
        if payload.firstName then payload.firstName = nom end
        if payload.first_name then payload.first_name = nom end
        data.firstName = nom

        if #data.firstName < 2 or #data.firstName > 48 then return false, "Invalid name length" end
    end

    local head = tostring(data.headModel):lower()
    local whitelistedModels = {}
    for k, v in pairs(ARK_CHAR_WHITELIST.MODELS) do whitelistedModels[k:lower()] = v end

    -- LE CORPS NE SE CHOISIT QU'A LA CREATION, dans la liste blanche.
    --
    -- En chirurgie, on acceptait tout modele dont le prefixe etait autorise et
    -- qui etait le `model` d'une fiche QUELCONQUE du catalogue d'objets : une
    -- tenue de boutique jamais achetee, un uniforme de grade, une arme, un
    -- familier — ecrits en base comme corps du personnage, sans possession ni
    -- equipement. La chirurgie ne lit plus le corps envoye par le client (elle
    -- garde celui de la fiche) ; un changement de tenue passe uniquement par
    -- l'equipement de l'objet, qui l'ecrit lui-meme.
    if not isUpdate then
        local body = tostring(data.bodyModel):lower()
        if not whitelistedModels[body] then
            return false, "Invalid body model (Creation): " .. body
        end
    end

    -- LA TETE SE VALIDE CONTRE LES TETES, pas contre les corps : la liste des
    -- corps laissait poser un corps entier (kleiner, corps de faction) en tete.
    local teteConnue = false
    for _, mdl in ipairs(ARK_HEAD_MODELS or {}) do
        if mdl:lower() == head then teteConnue = true break end
    end
    if not teteConnue then return false, "Invalid head model: " .. head end

    if not isUpdate then
        local faction = tostring(data.faction):lower()
        local foundFaction = false
        for k, v in pairs(ARK_CHAR_WHITELIST.FACTIONS) do
            if k:lower() == faction then foundFaction = true break end
        end
        if not foundFaction then return false, "Invalid faction: " .. tostring(data.faction) end
    end

    local sex = tostring(data.sex):lower()
    local foundSex = false
    for k, v in pairs(ARK_CHAR_WHITELIST.GENDERS) do
        if k:lower() == sex then foundSex = true break end
    end
    if not foundSex then return false, "Invalid gender: " .. tostring(data.sex) end

    local deux = ARK_CHEVEUX2 ~= nil and ARK_CHEVEUX2.Valide(data.hairSubmat)
    if not deux and not ARK_EstCouleurLibre(data.hairSubmat)
       and not ARK_CHAR_WHITELIST.HAIR_SUBMATS[data.hairSubmat or ""] then
        return false, "Invalid hair texture"
    end
    -- Deux couleurs sur une coupe au dessin peint : le createur envoie deja la premiere seule, seul un envoi brut passe ici.
    if deux and data.hairBG ~= nil
       and not ARK_CHEVEUX2.Compatible(ARK_GetGlobalHairIndex(data.headModel, data.hairBG)) then
        return false, "Invalid hair colors"
    end
    -- Les sourcils : vides quand ils suivent les cheveux, sinon une teinte du
    -- catalogue ou une couleur libre, comme les cheveux.
    if (data.browSubmat or "") ~= ""
       and not ARK_EstCouleurLibre(data.browSubmat)
       and not ARK_CHAR_WHITELIST.HAIR_SUBMATS[data.browSubmat] then
        return false, "Invalid brow texture"
    end
    if not ARK_CHAR_WHITELIST.EYE_SUBMATS[data.eyeSubmatL or ""] then return false, "Invalid eye texture (L)" end
    if not ARK_CHAR_WHITELIST.EYE_SUBMATS[data.eyeSubmatR or ""] then return false, "Invalid eye texture (R)" end
    if not ARK_EstCouleurLibre(data.bandeauSubmat)
       and not ARK_CHAR_WHITELIST.BANDEAU_SUBMATS[data.bandeauSubmat or ""] then
        return false, "Invalid headband texture"
    end
    -- LA PEAU RESTE FERMEE A SES QUATORZE CARNATIONS. La pilosite, elle,
    -- accepte une couleur libre (voir plus haut) : une teinte de cheveux ne
    -- choque personne, une peau fluo si.
    if not ARK_CHAR_WHITELIST.SKIN_COLORS[data.skinColor or ""] then
        return false, "Invalid skin color: " .. tostring(data.skinColor)
    end

    local scale = NombreFini(data.scale)
    if not scale or scale < 0.7 or scale > 1.2 then return false, "Invalid scale: " .. tostring(data.scale) end

    -- LA TAILLE CHOISIE, quand elle est fournie. Elle etait bornee a
    -- l'interieur de son registre, mais la valeur BRUTE partait ensuite dans
    -- ark_scale et dans la diffusion a tous : 0,05 rendait le modele presque
    -- invisible chez les autres, 40 en faisait un geant qui couvrait l'ecran.
    if data.taille ~= nil then
        local taille = NombreFini(data.taille)
        if not taille or taille < 0.7 or taille > 1.2 then
            return false, "Invalid size: " .. tostring(data.taille)
        end
    end

    if not ARK_CHAR_NettoyerFlex(data.flex) then return false, "Invalid flex data" end
    -- Le plafond suit le catalogue : 255 tenait quand les coiffures etaient les
    -- 184 bodygroups des deux tetes, plus depuis qu'il y a des modeles a part.
    -- Un index est un ENTIER fini : NaN passait les deux bornes.
    if data.hairBG ~= nil then
        local bg = NombreFini(data.hairBG)
        if not bg or bg ~= math.floor(bg) or bg < 0 or bg >= (ARK_HAIR_BG_TOTAL or 184) then
            return false, "Invalid hair bodygroup"
        end
    end

    return true
end

if CLIENT then

local _arkSkinMatID = 0

-- La texture moteur "error" renvoie IsError() == false. Ne jamais la
-- recopier dans les parametres d'eclairage d'une tete.
local function HeadTexture(mat, key)
    if not mat or mat:IsError() then return nil end
    local values = mat:GetKeyValues() or {}
    if values[key] == nil then return nil end
    local tex = mat:GetTexture(key)
    if not tex or tex:IsError() then return nil end
    local name = tex:GetName():lower()
    if name == "error" or name == "__error" then return nil end
    return tex
end

-- LE VISAGE EST REGLE COMME CELUI DE SOLVE, sur les memes textures.
--
-- Banc du 19/11/2026 : un visage sans normal map ne passe pas par le meme
-- chemin du shader que le corps. Sous une lanterne il sortait blanc-jaune
-- brule (255,255,147 contre 191,126,78), et la rampe du corps y dessinait des
-- taches en paliers. Solve pose une normal map PLATE fixe, sa rampe actuelle,
-- phong 24 en bord de silhouette et rimlight 4 : peau propre, relief sur les
-- cils et le contour des yeux.
--
-- Les trois textures sont deja dans l'article 1, identiques a l'octet a celles
-- de Solve. Jamais la normal map de la tenue : c'etait la cause des reflets
-- roses sur les visages (09/08).
local VISAGE_NORMALE = "arkaia/slayn/1/normal"
local VISAGE_RAMPE   = "arkaia/slayn/553/lightwarptexture2"
local VISAGE_PHONG   = "arkaia/slayn/919/phong_exp"

local RAMPES_DE_TENUE_FAUSSES = {
    ["arkaia/slayn/1/lightwarptexture"]    = true,
    ["arkaia/slayn/115/lightwarptexture2"] = true,
}

-- LES TRAITS DU VISAGE. Sur nos deux tetes, 8 826 triangles de la peau sont,
-- chez Solve, passes au materiau des sourcils (remplissage des sourcils, cils,
-- traits des oreilles) et a celui de la bouche. Ils occupent une zone a part de
-- la plaque, ou la peau ne va jamais. Ce masque les repeint par-dessus la
-- plaque avec l'atlas des sourcils, teinte de la couleur des sourcils.
-- Absent tant que l'article 1 n'est pas republie : le visage s'en passe.
local VISAGE_TRAITS  = "slayn/arkaia/arkaia_visage_traits/arkaia_traits_tete"
local SOURCILS_DEF   = Vector(0.16, 0.12, 0.10)
local traitsPresents

local function TraitsPresents()
    if traitsPresents == nil then
        traitsPresents = file.Exists("materials/" .. VISAGE_TRAITS .. ".vtf", "GAME")
    end
    return traitsPresents
end

function ARK_BuildHeadSkinParams(facePath, bumpPath, lwPath)
    local params = {
        ["$basetexture"]            = facePath,
        ["$bumpmap"]                = VISAGE_NORMALE,
        ["$lightwarptexture"]       = VISAGE_RAMPE,
        ["$blendtintbybasealpha"]   = "1",
        ["$blendtintcoloroverbase"] = "0",
        ["$halflambert"]            = "1",
        ["$nocull"]                 = "1",
        ["$phong"]                  = "1",
        ["$phongboost"]             = "24",
        ["$phongalbedotint"]        = "1",
        ["$phongexponenttexture"]   = VISAGE_PHONG,
        ["$phongfresnelranges"]     = "[0 0 1]",
        ["$rimlight"]               = "1",
        ["$rimlightexponent"]       = "3",
        ["$rimlightboost"]          = "4",
    }
    if TraitsPresents() then
        params["$detail"]            = VISAGE_TRAITS
        params["$detailscale"]       = "1"
        params["$detailblendmode"]   = "2"
        params["$detailblendfactor"] = "1"
        params["$detailtint"]        = string.format("[%f %f %f]", SOURCILS_DEF.x, SOURCILS_DEF.y, SOURCILS_DEF.z)
    end
    return params
end

-- La couleur des sourcils, notee quand la pilosite les peint (sous-materiau 3
-- de la tete). Les vingt-sept planches portent leur couleur au centre : on la
-- connait d'avance, mesuree sur les .vtf.
local SOURCILS_PLANCHES = {
    ark_haircolor_blanc1 = { 192, 192, 192 }, ark_haircolor_blanc2 = { 217, 217, 217 },
    ark_haircolor_blanc3 = { 255, 255, 255 }, ark_haircolor_bleu1 = { 10, 16, 30 },
    ark_haircolor_bleu3 = { 27, 41, 79 }, ["ark_haircolor_bleu4-1"] = { 32, 81, 255 },
    ark_haircolor_bleu5 = { 65, 224, 208 }, ark_haircolor_bleu6 = { 0, 229, 255 },
    ark_haircolor_marron1 = { 107, 67, 35 }, ark_haircolor_marron2 = { 107, 67, 35 },
    ark_haircolor_marron3 = { 60, 46, 46 }, ark_haircolor_marron5 = { 90, 61, 43 },
    ark_haircolor_marron6 = { 165, 125, 82 }, ark_haircolor_marron7 = { 200, 162, 76 },
    ark_haircolor_marron8 = { 230, 201, 123 }, ark_haircolor_noire1 = { 2, 2, 2 },
    ark_haircolor_noire5 = { 8, 8, 8 }, ark_haircolor_orange = { 230, 125, 33 },
    ark_haircolor_rose = { 255, 79, 153 }, ark_haircolor_rouge1 = { 90, 14, 27 },
    ark_haircolor_rouge2 = { 123, 12, 13 }, ark_haircolor_rouge3 = { 137, 4, 2 },
    ark_haircolor_vert1 = { 0, 167, 107 }, ark_haircolor_vert2 = { 57, 255, 21 },
    ark_haircolor_violet1 = { 74, 32, 112 }, ark_haircolor_violet2 = { 107, 13, 173 },
    ark_haircolor_violet3 = { 156, 0, 255 },
}

-- Le meme sous-materiau, relu sous ses trois formes : une couleur libre, le nom
-- d'un materiau de teinte (« !ArkTeinte_M_<crc>_r_g_b ») ou d'une planche
-- recadree (« !ArkPlanche_M_<crc du chemin> »), ou le chemin d'une planche.
local planchesParCRC
local function PlancheDeCRC(crc)
    if not planchesParCRC then
        planchesParCRC = {}
        for nom in pairs(SOURCILS_PLANCHES) do
            planchesParCRC[util.CRC("models/ark_characters/hair_color/" .. nom)] = nom
        end
    end
    return planchesParCRC[crc]
end

-- La couleur d'une planche de pilosite, en 0..255 ; nil si ce n'en est pas une.
function ARK_TeinteDePlanche(chemin)
    local c = isstring(chemin) and SOURCILS_PLANCHES[string.GetFileFromFilename(chemin):lower()]
    if c then return c[1], c[2], c[3] end
end

function ARK_NoterSourcils(head, valeur)
    if not IsValid(head) or not isstring(valeur) or valeur == "" then return end
    local vec
    if ARK_EstCouleurLibre and ARK_EstCouleurLibre(valeur) then
        vec = ARK_ToVector(valeur)
    else
        local r, g, b = string.match(valeur, "^!ArkTeinte_%a_%d+_(%d+)_(%d+)_(%d+)$")
        if r then
            vec = Vector(tonumber(r) / 255, tonumber(g) / 255, tonumber(b) / 255)
        else
            local crc = string.match(valeur, "^!ArkPlanche_%a_(%d+)$")
            local nom = crc and PlancheDeCRC(crc) or string.GetFileFromFilename(valeur):lower()
            local c = nom and SOURCILS_PLANCHES[nom]
            if c then vec = Vector(c[1] / 255, c[2] / 255, c[3] / 255) end
        end
    end
    if not vec then return end
    head._ArkSourcilsTeinte = vec
    if head._ArkSkinMat and head._ArkSkinMatTraits then
        head._ArkSkinMat:SetVector("$detailtint", vec)
    end
end

-- Lu par cl_characters_ui.lua : la tenue d'un joueur hors de vue attend son retour. 0 = posée à la réception, comme avant.
CreateConVar("ark_tenue_reveil", "1", FCVAR_REPLICATED, "Tenue d'un joueur hors de vue posee a son retour (0 = tout de suite)")

function ARK_ApplyHeadSkinColor(head, skinVec)
    if not IsValid(head) then return end
    skinVec = skinVec or Vector(1, 1, 1)
    head._ArkHeadSkinRequested = skinVec

    local curModel = head:GetModel()
    -- 16/12/2026 (à-coups) : changer de tenue ne refait plus le matériau du visage. Il ne lit plus rien du corps depuis le 19/11
    -- (rampe, relief et reflets fixes, ARK_BuildHeadSkinParams), et en créer un en jeu fige l'image jusqu'à 12 ms avec le multicœur.
    if head._ArkSkinMat and head._ArkSkinModel ~= curModel then
        head._ArkSkinMat = nil
        head._ArkSkinMatName = nil
    end

    if not head._ArkSkinMat then
        local materials = head:GetMaterials()
        -- Repli mis a jour : "models/arkaia/slayn/1/naruto_head/" ne contient plus que
        -- noise2_ark_f.vtf depuis le renommage (§24). Le dossier reel des materiaux de tete
        -- est arkaia/slayn/2/naruto_head/, sans prefixe "models/".
        local facePath  = materials and materials[3] or "arkaia/slayn/2/naruto_head/T_CHR_Face_BC"

        local faceSource = Material(facePath)
        local baseTex = HeadTexture(faceSource, "$basetexture")
        -- Attendre la plaque avant de creer le materiau : pas de visage rose
        -- ni d'allocation de materiaux jetables pendant le chargement.
        if not baseTex then
            if not head._ArkFaceRetryPending then
                head._ArkFaceRetryPending = true
                timer.Simple(0.25, function()
                    if not IsValid(head) then return end
                    head._ArkFaceRetryPending = nil
                    ARK_ApplyHeadSkinColor(head, head._ArkHeadSkinRequested or skinVec)
                end)
            end
            return
        end
        head._ArkFaceRetry = nil
        head._ArkHeadSkinRetry = nil
        -- La rampe du visage ne suit plus celle du corps : 60 % des tenues
        -- portent la rampe de tete de Solve ou son ancienne rampe a 4 paliers,
        -- et le visage en heritait les ombres grises ou les taches.
        head._ArkSkinModel = curModel
        _arkSkinMatID = _arkSkinMatID + 1
        local matName = "ArkHeadSkin_" .. _arkSkinMatID

        local matParams = ARK_BuildHeadSkinParams(facePath)

        -- LES CICATRICES peuvent demander que la texture de base soit lue par
        -- une fenetre plutot qu'en entier : c'est un parametre de materiau, il
        -- ne se pose qu'ici, a la construction.
        if ARK_MARQUES and ARK_MARQUES.ParamsVisage then
            ARK_MARQUES.ParamsVisage(head, matParams)
        end

        head._ArkSkinMat = CreateMaterial(matName, "VertexLitGeneric", matParams)
        head._ArkSkinMatName = matName

        -- Lier chaque texture pour de vrai : CreateMaterial ne lie un chemin
        -- que si la texture est deja chargee (voir LierTexture plus bas).
        head._ArkSkinMat:SetTexture("$basetexture", baseTex)
        head._ArkSkinMat:SetTexture("$bumpmap", VISAGE_NORMALE)
        head._ArkSkinMat:SetTexture("$lightwarptexture", VISAGE_RAMPE)
        head._ArkSkinMat:SetTexture("$phongexponenttexture", VISAGE_PHONG)
        head._ArkSkinMatTraits = matParams["$detail"] ~= nil
        if head._ArkSkinMatTraits then
            head._ArkSkinMat:SetTexture("$detail", VISAGE_TRAITS)
        end
    end
    if head._ArkSkinMatTraits then
        -- Les sourcils sont peints avant la peau ; certains apercus les posent
        -- a la main. On relit donc le sous-materiau 3 quand il a change.
        local sm = head:GetSubMaterial(3) or ""
        if sm ~= head._ArkSourcilsSM then
            head._ArkSourcilsSM = sm
            if sm ~= "" then ARK_NoterSourcils(head, sm) end
        end
        head._ArkSkinMat:SetVector("$detailtint", head._ArkSourcilsTeinte or SOURCILS_DEF)
    end

    -- Clamp la teinte a [0,1] : $color2 multiplie la texture, donc une composante
    -- > 1 SURESPOSE le visage (blanc "explosif"). Certains skin_color en base
    -- depassent 1 -> visage crame. Le blanc pur (1,1,1) reste la teinte max.
    local function clamp01(v)
        return Vector(math.Clamp(v.x, 0, 1), math.Clamp(v.y, 0, 1), math.Clamp(v.z, 0, 1))
    end
    if CLIENT then
        local r = (GetConVar("ark_head_tint_r") and GetConVar("ark_head_tint_r"):GetFloat()) or 1.0
        local g = (GetConVar("ark_head_tint_g") and GetConVar("ark_head_tint_g"):GetFloat()) or 1.0
        local b = (GetConVar("ark_head_tint_b") and GetConVar("ark_head_tint_b"):GetFloat()) or 1.0
        head._ArkSkinMat:SetVector("$color2", clamp01(Vector(skinVec.x * r, skinVec.y * g, skinVec.z * b)))
    else
        head._ArkSkinMat:SetVector("$color2", clamp01(skinVec))
    end
    -- LES MARQUES DU VISAGE (cicatrices) entrent ICI, dans le $basetexture du
    -- materiau qu'on vient de poser -- et pas dans un sous-materiau concurrent,
    -- qui serait ecrase par la ligne suivante des la frame d'apres.
    --
    -- Garde obligatoire : ark_creator se charge APRES ark_characters (ordre
    -- alphabetique), donc ARK_MARQUES est nil quand ce fichier est LU. Il ne
    -- l'est plus quand cette ligne s'execute.
    if ARK_MARQUES and ARK_MARQUES.Appliquer then
        ARK_MARQUES.Appliquer(head)
    end

    head:SetSubMaterial(2, "!" .. head._ArkSkinMatName)
end

if CLIENT then
    CreateClientConVar("ark_head_tint_r", "1.0", true, false, "Multiplier R sur la teinte de peau du head (matching body)")
    CreateClientConVar("ark_head_tint_g", "1.0", true, false, "Multiplier G sur la teinte de peau du head")
    CreateClientConVar("ark_head_tint_b", "1.0", true, false, "Multiplier B sur la teinte de peau du head")
end

-- Couleur de peau EFFECTIVE d'un joueur : applique l'override du clan Hoshigaki (peau
-- bleu-gris, ou blanche si Ark_HoshiWhiteSkin) sinon renvoie la couleur de base. A utiliser
-- PARTOUT ou l'on teinte un modele de ce joueur (jeu ET previews HUD/inventaire/clientside)
-- pour que l'apparence Hoshigaki soit coherente. Source unique de l'override.
function ARK_ResolveEffectiveSkin(plyEnt, baseVec)
    if IsValid(plyEnt) and plyEnt:IsPlayer() then
        -- Rituel Jashin : peau entierement noire pendant le rituel (prioritaire),
        -- coup special ou version RP (sub_jashin_rituel_rp, visuel seul).
        if plyEnt:GetNWBool("Ark_JashinRitualActive", false) or plyEnt:GetNWBool("Ark_JashinRituelRP", false) then
            return Vector(0, 0, 0)
        end
        local clan = (plyEnt.GetClan and plyEnt:GetClan()) or plyEnt:GetNWString("CharacterClan", "")
        if string.lower(clan or "") == "hoshigaki" then
            if plyEnt:GetNWBool("Ark_HoshiWhiteSkin", false) then
                return Vector(0.92, 0.93, 0.96)
            end
            return Vector(0.55, 0.62, 0.68)
        end
    end
    return baseVec
end

-- LA MATIERE DE PEAU DU CORPS EST RENDUE QUAND ON LA QUITTE (21/12/2026, à-coups et mémoire).
--
-- CreateMaterial enregistre une matière GLOBALE par nom, que le moteur ne libère jamais, et coûte ≈ 2,7 ms (banc du
-- 21/12). Chaque changement de tenue, de skin ou de village, et chaque aperçu de corps (boutique, création, SAM,
-- clones) en créait une neuve sous un nom jamais repris : le compte ne faisait que monter, et remettre une tenue déjà
-- portée, ou rouvrir un aperçu, recréait la même.
--
-- Une matière de corps ne dépend, à sa création, que de bodyPath (paramètres, textures liées, rampe : tout en est
-- tiré) ; seule $color2 est propre au porteur, et elle est reposée à chaque appel. Une matière quittée (autre tenue,
-- entité retirée) retourne donc dans une réserve rangée par bodyPath, et le prochain corps qui demande ce bodyPath la
-- reprend telle quelle : mêmes paramètres, mêmes textures, puis sa propre $color2. Une matière n'a jamais qu'un
-- porteur à la fois : elle ne se partage pas, elle se recycle. Une matière quittée n'est rendue qu'au moment où la
-- suivante est posée : le corps ne montre jamais une matière déjà reprise par un autre.
--
-- N'entrent dans la réserve que les matières dont la texture de base était bien chargée à la création. Celles qu'un
-- autre code oublie (Métamorphose, `_ArkBodySkinMat = nil`) ne reviennent pas : elles restent perdues, comme avant.
-- Un retrait pour une remise à jour complète (fullUpdate) ne rend rien : l'entité Lua survit et garde sa matière.
local _arkCorpsReserve  = {}                              -- bodyPath -> { nom, ... } (matières libres)
local _arkCorpsMat      = {}                              -- nom -> IMaterial (matières recyclables)
local _arkCorpsCle      = {}                              -- nom -> bodyPath
local _arkCorpsLibre    = {}                              -- nom -> true quand la matière est dans la réserve
local _arkCorpsPorteurs = setmetatable({}, { __mode = "k" }) -- entité -> true si elle porte une matière recyclable

local function RendreMatiereCorps(nom)
    local cle = nom and _arkCorpsCle[nom]
    if not cle or _arkCorpsLibre[nom] then return end
    _arkCorpsLibre[nom] = true
    local pile = _arkCorpsReserve[cle]
    if not pile then pile = {}; _arkCorpsReserve[cle] = pile end
    pile[#pile + 1] = nom
end

local function ReprendreMatiereCorps(cle)
    local pile = _arkCorpsReserve[cle]
    local n = pile and #pile or 0
    if n == 0 then return end
    local nom = pile[n]
    pile[n] = nil
    _arkCorpsLibre[nom] = nil
    return _arkCorpsMat[nom], nom
end

hook.Add("EntityRemoved", "ARK_RendreMatiereCorps", function(ent, fullUpdate)
    if fullUpdate or not _arkCorpsPorteurs[ent] then return end
    _arkCorpsPorteurs[ent] = nil
    RendreMatiereCorps(ent._ArkBodySkinARendre)
    RendreMatiereCorps(ent._ArkBodySkinMatName)
end)

-- Pour les sondes et ark_debug : matières créées, libres dans la réserve.
function ARK_ReserveMatieresCorps()
    local creees, libres = 0, 0
    for _ in pairs(_arkCorpsCle) do creees = creees + 1 end
    for _ in pairs(_arkCorpsLibre) do libres = libres + 1 end
    return creees, libres
end

-- LES RAMPES DES TENUES (rendu visuel, axe 1, B). Deux rampes de Solve n'ont
-- rien a faire sur une tenue : celle de sa TETE (ombre 25, grise) et son
-- ANCIENNE rampe a 4 paliers (ombre 10). 1 786 materiaux de tenues les portent ;
-- chez Solve, les memes tenues ont sa rampe actuelle (ombre chaude 46,37,38).
-- La peau (sous-materiau 0) la recoit par sa propre matiere ; les AUTRES
-- sous-materiaux gardaient la fausse : 9,6 % des triangles de tenues, dans 347
-- modeles (arkaia_man_coat_04_kiri 83 %). On corrige le materiau charge
-- lui-meme, une fois par chemin : aucun materiau en plus, aucun sous-materiau
-- pose (les bandeaux et skins de village restent maitres des leurs), et le
-- meme effet qu'un .vmt reecrit, sans republier d'article.
local rampesVues = {}
local function RampeDeTenue(chemin)
    if not chemin or chemin == "" or chemin:sub(1, 1) == "!" or rampesVues[chemin] then return end
    rampesVues[chemin] = true
    local m = Material(chemin)
    if not m or m:IsError() then return end
    local lw = m:GetTexture("$lightwarptexture")
    if lw and not lw:IsError() and RAMPES_DE_TENUE_FAUSSES[lw:GetName():lower()] then
        m:SetTexture("$lightwarptexture", VISAGE_RAMPE)
    end
end

function ARK_RampesDeTenue(body)
    if not IsValid(body) then return end
    local mats = body:GetMaterials()
    if not mats then return end
    for i = 1, #mats do
        RampeDeTenue(mats[i])
        RampeDeTenue(body:GetSubMaterial(i - 1))
    end
end

function ARK_ApplyBodySkinColor(body, skinVec)
    if not IsValid(body) then return end
    skinVec = skinVec or Vector(1, 1, 1)

    local curModel = body:GetModel()
    local curSkin  = body:GetSkin()
    local curVillage = body._ArkOutfitVillage
    -- Cache invalide au changement de MODELE ou de SKIN INDEX (materials[1] peut
    -- differer selon le skin). Avant : cle = model seul -> teinte figee sur un
    -- changement de skin index sans changement de model.
    if body._ArkBodySkinMat and (body._ArkBodySkinModel ~= curModel or body._ArkBodySkinSkin ~= curSkin
        or body._ArkBodySkinVillage ~= curVillage) then
        -- Rendue à la réserve quand la suivante sera posée (fin de fonction), pas avant : le corps la montre encore.
        if _arkCorpsCle[body._ArkBodySkinMatName] and not body._ArkBodySkinARendre then
            body._ArkBodySkinARendre = body._ArkBodySkinMatName
        end
        body._ArkBodySkinMat = nil
        body._ArkBodySkinMatName = nil
    end

    if not body._ArkBodySkinMat then
        local materials = body:GetMaterials()
        local bodyPath  = materials and materials[1] or ""
        if curSkin > 0 and ARK_GetOutfitSkinMaterial then
            bodyPath = ARK_GetOutfitSkinMaterial(curModel, curSkin, 0) or bodyPath
        end
        body._ArkBodySkinIsPlate = false
        if ARK_GetOutfitBandeauMaterial then
            bodyPath, body._ArkBodySkinIsPlate = ARK_GetOutfitBandeauMaterial(body, bodyPath)
        end

        -- Si le ClientsideModel n'est pas encore chargé, GetMaterials() est vide.
        -- Créer un matériau sans $basetexture rendrait le corps TRANSPARENT et le
        -- mettrait en CACHE (clé = modèle) => corps invisible persistant ("perso
        -- transparent"). On abandonne et on RETENTE peu après : le corps garde son
        -- skin natif (visible) en attendant que le modèle soit prêt.
        if bodyPath == "" then
            body._ArkSkinRetry = (body._ArkSkinRetry or 0) + 1
            if body._ArkSkinRetry <= 30 then
                timer.Simple(0.1, function()
                    if IsValid(body) then ARK_ApplyBodySkinColor(body, skinVec) end
                end)
            end
            return
        end
        body._ArkSkinRetry = nil

        body._ArkBodySkinModel = curModel
        body._ArkBodySkinSkin  = curSkin
        body._ArkBodySkinVillage = curVillage
        body._ArkBodySkinChemin = bodyPath

        -- Une matière quittée pour ce même bodyPath : reprise telle quelle (voir la réserve plus haut). D'abord celle que
        -- ce corps vient de quitter, si elle sert le même bodyPath (skin ou village changés, même texture).
        local repris, nomRepris
        local quittee = body._ArkBodySkinARendre
        if quittee and _arkCorpsCle[quittee] == bodyPath then
            repris, nomRepris = _arkCorpsMat[quittee], quittee
            body._ArkBodySkinARendre = nil
        else
            repris, nomRepris = ReprendreMatiereCorps(bodyPath)
        end
        if repris then
            body._ArkBodySkinMat = repris
            body._ArkBodySkinMatName = nomRepris
        end
    end

    if not body._ArkBodySkinMat then
        _arkSkinMatID = _arkSkinMatID + 1
        local matName = "ArkBodySkin_" .. _arkSkinMatID
        local bodyPath = body._ArkBodySkinChemin

        local baseMat = Material(bodyPath)
        local bumpTex = baseMat:GetTexture("$bumpmap")
        local lwTex   = baseMat:GetTexture("$lightwarptexture")

        local matParams = {
            ["$basetexture"]            = bodyPath,
            -- Conserver les faces internes des tenues à double face ($nocull est dans $flags).
            ["$nocull"]                 = bit.band(baseMat:GetInt("$flags") or 0, 8192) ~= 0 and "1" or "0",
            ["$blendtintbybasealpha"]   = "1",
            ["$blendtintcoloroverbase"] = "0",
            ["$halflambert"]            = "1",
        }
        -- Reflets (phong + rimlight) : n'ont de sens qu'avec une NORMAL MAP.
        -- Sans bumpmap (ex: uniforme Kiri arkaia_man_uniform_01), $phongboost 24
        -- calcule le speculaire sur des normales plates -> reflets "explosifs"
        -- bizarres sur le corps (et la tete qui herite du bumpmap du corps). On
        -- n'active donc les reflets QUE si le modele fournit une bumpmap, comme
        -- Konoha (man_shirt_07) qui rend proprement.
        -- Phong + rimlight DESACTIVES : corps 100% flat (le $bumpmap reste applique
        -- plus bas via SetTexture pour la coherence cel-shade). Aucun speculaire
        -- re-applique cote Lua -> la peau matche le reste du modele de-phonge.
        -- if bumpTex then
        --     matParams["$phong"]              = "1"
        --     matParams["$phongboost"]         = "24"
        --     matParams["$phongalbedotint"]    = "1"
        --     matParams["$phongfresnelranges"] = "[0 0 1]"
        --     matParams["$rimlight"]           = "1"
        --     matParams["$rimlightexponent"]   = "3"
        --     matParams["$rimlightboost"]      = "4"
        -- end

        body._ArkBodySkinMat = CreateMaterial(matName, "VertexLitGeneric", matParams)
        body._ArkBodySkinMatName = matName

        local baseTex = baseMat:GetTexture("$basetexture")
        if baseTex then
            body._ArkBodySkinMat:SetTexture("$basetexture", baseTex:GetName())
        end
        if bumpTex then
            body._ArkBodySkinMat:SetTexture("$bumpmap", bumpTex:GetName())
        end
        if lwTex then
            -- Deux rampes de Solve n'ont rien a faire sur une tenue : celle de
            -- sa TETE (ombre 25, grise) et son ANCIENNE rampe a 4 paliers
            -- (ombre 10). 1 494 materiaux de tenues les portent ; chez Solve, les
            -- memes tenues ont sa rampe actuelle (ombre chaude 46,37,38).
            local lwNom = lwTex:GetName():lower()
            if RAMPES_DE_TENUE_FAUSSES[lwNom] then lwNom = VISAGE_RAMPE end
            body._ArkBodySkinMat:SetTexture("$lightwarptexture", lwNom)
        end
        -- Recyclable seulement si la texture de base était bien là : une matière ratée ne doit pas être reprise.
        if baseTex and not baseTex:IsError() then
            _arkCorpsMat[matName] = body._ArkBodySkinMat
            _arkCorpsCle[matName] = bodyPath
        end
    end

    -- Clamp01 comme la tete (avant : corps non clampe -> incoherence de teinte
    -- entre tete et corps si une composante depasse 1).
    body._ArkBodySkinMat:SetVector("$color2", body._ArkBodySkinIsPlate and Vector(1, 1, 1) or Vector(
        math.Clamp(skinVec.x, 0, 1),
        math.Clamp(skinVec.y, 0, 1),
        math.Clamp(skinVec.z, 0, 1)))
    body:SetSubMaterial(0, "!" .. body._ArkBodySkinMatName)
    -- La matière quittée n'est plus montrée : elle peut servir à un autre corps.
    if body._ArkBodySkinARendre then
        RendreMatiereCorps(body._ArkBodySkinARendre)
        body._ArkBodySkinARendre = nil
    end
    if _arkCorpsCle[body._ArkBodySkinMatName] then _arkCorpsPorteurs[body] = true end
    if ARK_ApplyOutfitBandeaux then ARK_ApplyOutfitBandeaux(body) end
    ARK_RampesDeTenue(body)
end

    -- ═══════════════════════════════════════════════════════════════
    --  HABILLER UNE TETE — LA PORTE UNIQUE DES APERCUS
    -- ═══════════════════════════════════════════════════════════════
    --
    -- Vingt endroits du depot construisent une tete : la boutique, les
    -- vetements, les masques, les accessoires, l'inventaire, le portrait du
    -- HUD, l'ecran de mort, l'escouade, le menu d'emotes, le panneau du
    -- village, le menu staff, l'apercu SAM, les clones. Chacun repeignait ses
    -- sous-materiaux a la main — une centaine d'appels a SetSubMaterial qui
    -- font tous la meme chose.
    --
    -- Le prix se paie a chaque nouveaute : les cicatrices et l'iris regle
    -- n'apparaissaient nulle part ailleurs qu'en jeu, parce qu'il aurait fallu
    -- penser a les ajouter aux vingt. D'ou cette fonction : UN seul endroit qui
    -- sait habiller une tete, et vingt appels d'une ligne.
    --
    --   head   la tete a habiller
    --   body   le corps, ou nil (sert a la teinte de peau du corps)
    --   data   { subMats = {...}, skin = ..., flexes = {...}, hairBG = n,
    --            bodySkin = n, owner = Player|nil }
    --
    -- `owner` n'est utile que pour un vrai joueur : c'est lui qui porte les
    -- drapeaux de pupille speciale (sharingan, byakugan, oeil creve), qui
    -- doivent primer sur l'iris choisi a la creation.
    -- ── LES TEINTES LIBRES ─────────────────────────────────────────────────
    --
    -- Les vingt-sept couleurs de cheveux et les dix couleurs de bandeau sont des
    -- APLATS : un carre uni de 256 pixels par teinte, sans un pixel de dessin.
    -- Mesure faite sur les .vtf — la mediane et le 95e centile d'une texture y
    -- sont la meme valeur. Elles ne font que donner une couleur au maillage.
    --
    -- On peut donc les remplacer par UNE base claire multipliee par la teinte
    -- voulue, et obtenir exactement le meme rendu pour n'importe quelle couleur.
    -- La base est le blanc le plus clair de la serie (240 sur 255) ; le reste du
    -- chemin jusqu'au blanc pur se perd, et personne ne le voit.
    --
    -- POURQUOI CETTE BASE-LA POUR LE BANDEAU AUSSI : la plus claire de SES
    -- textures plafonne a 92 sur 255. Il faudrait un $color2 de 2,8 pour en
    -- tirer un rouge vif, et un multiplicateur au-dela de 1 ne se comporte pas
    -- pareil d'un materiau a l'autre. Le tissu n'ayant aucun grain a preserver,
    -- la base claire est le choix sur.
    --
    -- UN MATERIAU PAR COULEUR, PAS PAR ENTITE.
    --
    -- CreateMaterial enregistre un materiau GLOBAL par nom, que le moteur ne
    -- libere jamais. Un materiau par entite fuyait donc a chaque tete jetee — et
    -- il s'en jette beaucoup : les vingt-huit apercus de coiffure sont detruits
    -- et recrees des qu'on passe la frontiere entre les deux modeles de tete, et
    -- chaque apercu d'inventaire, de boutique ou d'escouade en cree un.
    --
    -- Le NOM porte la couleur. Deux entites de la meme teinte partagent donc le
    -- meme materiau, et rouvrir un ecran le retrouve au lieu d'en creer un : le
    -- nombre de materiaux ne depasse jamais le nombre de couleurs reellement
    -- portees sur le serveur.
    local TEINTE_BASE = "models/ark_characters/hair_color/ark_haircolor_blanc3"
    local teintesMat  = {}
    local planchesMat = {}

    -- LA PLANCHE DE COULEUR N'EST PAS UN APLAT, ET C'EST TOUT LE PROBLEME.
    --
    -- On l'a longtemps prise pour un carre de couleur unie. Elle ne l'est pas :
    -- c'est une planche de meches peinte en 256 pixels, avec des creux sombres
    -- entre les meches et quatre coins noirs. Onze pour cent de ses texels ne
    -- portent pas la couleur.
    --
    -- Or une coiffure ne lit pas toute la planche : elle lit LA OU SES UV
    -- TOMBENT, et beaucoup n'y tombent que sur quelques texels. Seize coiffures
    -- signalees comme fautives ont ete mesurees sommet par sommet, et le chiffre
    -- colle au symptome sans exception :
    --
    --     no 281, 282  100 % des sommets dans le noir  -> aucune teinte
    --     no 279        98 %                           -> aucune teinte
    --     no 104, 106   90 a 100 %                     -> grise, noire
    --     no 52, 53    100 % (les deux coins du bas)   -> grises
    --     no 233        36 %                           -> teinte a moitie
    --     no 163        31 % (l'avant du crane)        -> teinte derriere seulement
    --     no 237, 299    6 a 10 % (la racine)          -> racines sales
    --
    -- LE CADRAGE. On envoie donc toutes les UV sur UN texel, le centre de la
    -- planche : il porte la couleur pleine sur les vingt-sept planches a la fois,
    -- avec 178 texels de marge avant le premier defaut. Une coiffure ne peut plus
    -- viser a cote. Les 0,001 d'echelle laissent meme les UV negatives (une
    -- coiffure descend a -0,95) dans les deux texels du centre.
    --
    -- Ce que ca coute : le grain des meches de la planche, que 89 % des coiffures
    -- lisaient deja comme un aplat parce qu'elles tenaient dans une seule zone
    -- pleine. Personne ne le verra partir ; tout le monde voyait les coupes
    -- grises.
    local TEINTE_DOSSIER = "models/ark_characters/hair_color/"
    local TEINTE_CADRAGE = "center 0 0 scale 0.001 0.001 rotate 0 translate 0.498 0.498"

    -- LE BANDEAU GARDE DES REFLETS, la pilosite n'en a jamais eu. Ses dix
    -- materiaux d'origine portent bien phong et rimlight — sans normal map, ce
    -- qui est deja le cas aujourd'hui et n'a jamais choque.
    --
    -- Les valeurs sont RABAISSEES (24 -> 8, 4 -> 2) parce que la base claire
    -- renvoie beaucoup plus de lumiere que les tissus sombres d'origine :
    -- reprendre les memes chiffres donnerait un bandeau en plastique verni.
    local REFLETS = {
        ["$phong"] = "1", ["$phongboost"] = "8", ["$phongalbedotint"] = "1",
        ["$phongexponent"] = "20", ["$phongfresnelranges"] = "[0 0 1]",
        ["$rimlight"] = "1", ["$rimlightexponent"] = "3", ["$rimlightboost"] = "2",
    }

    -- LA TEXTURE D'ORIGINE PEUT PORTER UN DESSIN, ET IL FAUT LE GARDER.
    --
    -- Les vingt-sept teintes de cheveux de nos tetes sont des aplats : les
    -- remplacer par une base claire multipliee ne perd rien. Mais sur les
    -- modeles de coiffures, seuls TROIS materiaux sur vingt sont des aplats —
    -- les autres sont des textures peintes de 512 a 1024 pixels, avec jusqu'a
    -- 1600 couleurs. Les ecraser d'un aplat blanc effacait leurs meches et leurs
    -- deux tons.
    --
    -- Or ces materiaux sont DEJA construits pour etre teintes : ils portent
    -- $blendtintbybasealpha, qui multiplie leur dessin par $color2. Il suffit
    -- donc de rebatir le materiau sur SA PROPRE texture. `base` sert a ca ;
    -- absente, on garde l'aplat clair.
    --
    -- MAIS SEULEMENT SI ELLE EST VRAIMENT PEINTE. La texture par defaut des
    -- coiffures, elle, est du blanc pur dont seul l'ALPHA porte un dessin — et
    -- c'est cet alpha que $blendtintbybasealpha prend pour masque de teinte. La
    -- moitie de ses texels y sont a zero, donc la moitie de la coiffure ne
    -- recevait aucune couleur : racines sales, teinte qui s'arrete au milieu du
    -- crane. Ces trois masques-la sont donc sortis de la table : ils passent par
    -- l'aplat cadre, qui teint tout, partout, sans masque.
    -- LIER LA TEXTURE POUR DE VRAI, ET PAS PAR SON NOM.
    --
    -- CreateMaterial accepte un chemin en chaine pour $basetexture, mais ne le
    -- lie que si la texture est deja chargee — sinon le materiau sort avec une
    -- texture nulle et ne dessine RIEN. C'est ce qui a rendu invisibles les 131
    -- coiffures d'un coup : leur materiau etait bati a la volee sur des planches
    -- de couleur que rien n'avait encore chargees.
    --
    -- Le depot connaissait deja le piege : ARK_YEUX fait exactement ca pour son
    -- atlas d'iris, avec le commentaire qui l'explique. On le fait pareil.
    -- Rend true quand la texture est bien en place. L'appelant doit RENONCER a
    -- son materiau si c'est false : mieux vaut la planche du disque, dont la
    -- couleur est imparfaite sur quelques coupes, qu'un materiau muet qui les
    -- fait toutes disparaitre. On echoue du cote visible.
    local function LierTexture(m, chemin)
        if not m then return false end
        local ref = Material(chemin)
        if not ref or ref:IsError() then return false end
        local tex = ref:GetTexture("$basetexture")
        if not tex or tex:IsError() then return false end
        m:SetTexture("$basetexture", tex)
        return true
    end

    -- Une teinte toute faite reste un CHEMIN de materiau, et le .vmt sur le
    -- disque n'a pas de cadrage. On le rebatit donc a l'identique, cadrage en
    -- plus. Un materiau par planche, jamais par entite : le nom porte le chemin.
    local function PlancheRecadree(chemin, reflets)
        local nom = "ArkPlanche_" .. (reflets and "R" or "M") .. "_" .. util.CRC(chemin)
        local m = planchesMat[nom]
        if not m then
            local params = {
                ["$basetexture"]          = chemin,
                ["$lightwarptexture"]     = "models/arkaia/shared/lightwarpshader",
                ["$halflambert"]          = "1",
                ["$basetexturetransform"] = TEINTE_CADRAGE,
            }
            if reflets then
                for cle, v in pairs(REFLETS) do params[cle] = v end
            end
            m = CreateMaterial(nom, "VertexLitGeneric", params)
            if not LierTexture(m, chemin) then return nil end
            planchesMat[nom] = m
        end
        return "!" .. nom
    end

    function ARK_PoserTeinte(ent, index, valeur, reflets, base)
        if not IsValid(ent) or not isstring(valeur) or valeur == "" then return end

        -- DEUX COULEURS (sh_ark_cheveux2.lua) : sur une coupe unie seulement. Une coupe peinte garde son dessin et la premiere
        -- couleur, comme les sourcils et la barbe. Une chaine a une couleur ne passe pas par la.
        if ARK_CHEVEUX2 then
            if string.find(valeur, "|", 1, true) then
                if not reflets and not base and ARK_CHEVEUX2.Poser(ent, index, valeur) then return end
                valeur = string.match(valeur, "^([^|]*)") or ""
            end
            ARK_CHEVEUX2.Quitter(ent, index)
        end

        if not (ARK_EstCouleurLibre and ARK_EstCouleurLibre(valeur)) then
            -- Une des vingt-sept planches de pilosite : elle passe par le
            -- cadrage. Tout autre materiau tout fait (les bandeaux de village)
            -- se pose tel quel, il n'a rien a recadrer.
            local recadree = valeur:sub(1, #TEINTE_DOSSIER) == TEINTE_DOSSIER
                and PlancheRecadree(valeur, reflets)
            ent:SetSubMaterial(index, recadree or valeur)
            return
        end

        local vec = ARK_ToVector(valeur)
        -- Le centre de la planche rend du blanc PLEIN (255), et non les 240 que
        -- donnait sa moyenne : la teinte va donc jusqu'au bout, sur l'aplat
        -- comme sur une texture peinte.
        local r = math.floor(math.Clamp(vec.x, 0, 1) * 255 + 0.5)
        local g = math.floor(math.Clamp(vec.y, 0, 1) * 255 + 0.5)
        local b = math.floor(math.Clamp(vec.z, 0, 1) * 255 + 0.5)
        local nom = "ArkTeinte_" .. (reflets and "R" or "M")
            .. "_" .. util.CRC(base or TEINTE_BASE)
            .. "_" .. r .. "_" .. g .. "_" .. b

        local m = teintesMat[nom]
        if not m then
            local params = {
                ["$basetexture"]            = base or TEINTE_BASE,
                ["$lightwarptexture"]       = "models/arkaia/shared/lightwarpshader",
                ["$halflambert"]            = "1",
                ["$color2"]                 = "[1 1 1]",
            }
            if base then
                -- la marque qui dit au moteur de multiplier le dessin, et non
                -- de le remplacer
                params["$blendtintbybasealpha"]   = "1"
                params["$blendtintcoloroverbase"] = "0"
            else
                params["$basetexturetransform"] = TEINTE_CADRAGE
            end
            if reflets then
                for cle, v in pairs(REFLETS) do params[cle] = v end
            end
            m = CreateMaterial(nom, "VertexLitGeneric", params)
            if not LierTexture(m, base or TEINTE_BASE) then
                -- Sans texture, ce materiau ne dessinerait rien : on rend la
                -- main a la planche du disque plutot que d'effacer la coiffure.
                ent:SetSubMaterial(index, base or TEINTE_BASE)
                return
            end
            m:SetVector("$color2", Vector(r / 255, g / 255, b / 255))
            teintesMat[nom] = m
        end
        ent:SetSubMaterial(index, "!" .. nom)
    end

    -- La teinte telle qu'elle sera RENDUE, en 0..255. L'ecran s'en sert pour que
    -- sa pastille et le mannequin montrent la meme couleur.
    --
    -- Elle rabotait a 240, le blanc moyen de la planche. Depuis que le cadrage
    -- envoie tout le monde sur le centre, la base rend 255 : raboter rendrait le
    -- modele plus clair que la pastille, soit exactement le mensonge que ce
    -- rabot devait empecher.
    function ARK_TeinteRendue(r, g, b)
        return r or 255, g or 255, b or 255
    end

    -- Nom garde : quatre endroits l'appellent, et « pilosite » dit bien ce que
    -- font les sous-materiaux 3 et 5.
    function ARK_PoserPilosite(ent, index, valeur, base)
        -- les sourcils n'ont qu'une couleur : la premiere des cheveux qu'ils suivent
        if index == 3 and ARK_CHEVEUX2 then valeur = ARK_CHEVEUX2.Premiere(valeur) end
        ARK_PoserTeinte(ent, index, valeur, false, base)
        -- le sous-materiau 3 d'une tete, ce sont les sourcils : le visage
        -- reprend leur teinte pour peindre leur remplissage (traits du visage)
        if index == 3 and ARK_NoterSourcils then ARK_NoterSourcils(ent, valeur) end
    end

    -- ── LA TROISIEME ENTITE : LES CHEVEUX ──────────────────────────────────
    --
    -- Au-dela de la 184e coiffure, ce n'est plus un bodygroup de la tete mais un
    -- modele a part. On le monte comme la tete est montee sur le corps : meme
    -- parent, meme bone merge, memes 28 os. Rien de nouveau dans le principe.
    --
    -- ELLE N'EXISTE QUE SI ELLE SERT. Un personnage coiffe dans les 184
    -- premieres n'a pas de troisieme entite du tout — c'est ce qui empeche cette
    -- fonctionnalite de couter cinquante pour cent d'entites a tout le serveur.
    --
    -- Elle meurt avec la tete : CallOnRemove, parce que le parent est le CORPS
    -- (le bone merge y est plus sur qu'en cascade) et que la disparition du
    -- corps ne suffirait pas a la reprendre dans les apercus, ou tete et corps
    -- sont detruits separement.
    -- AUCUNE DES 92 COIFFURES DE LA TETE N'EST « CHAUVE ». Il n'y a pas de
    -- sous-modele vide a selectionner : le bodygroup 0 est une vraie coupe, et
    -- elle se superposait a la nouvelle.
    --
    -- On prend donc le bodygroup 1 (Man_AllBack_02), le premier des quarante-
    -- trois qui n'utilisent QUE le materiau 5 : pas de bande de tissu, pas de
    -- plaque de village, rien que des cheveux. En rendant ce materiau invisible
    -- on obtient un vrai crane nu.
    --
    -- Le bodygroup 0, essaye d'abord, portait AUSSI le bandeau (materiaux 6 et
    -- 7) : des coiffures qui n'en ont pas s'en retrouvaient coiffees, et celles
    -- qui portent le leur en avaient deux.
    local matCaches
    local function CheveuxCaches()
        if not matCaches then
            matCaches = CreateMaterial("ArkCheveuxCaches", "UnlitGeneric", {
                ["$basetexture"] = "vgui/white",
                ["$translucent"] = "1",
                ["$vertexalpha"] = "1",
                ["$alpha"]       = "0",
            })
        end
        return "!ArkCheveuxCaches"
    end

    ARK_MateriauCheveuxCaches = CheveuxCaches

    function ARK_MasquerCheveuxIntegres(head)
        if not IsValid(head) or not IsValid(head.ArkCheveux) then return end
        local materiau = CheveuxCaches()
        if head:GetSubMaterial(5) ~= materiau then head:SetSubMaterial(5, materiau) end
    end

    function ARK_PoserDetailApercu(body, head)
        if IsValid(body) then body:SetLOD(0) end
        if IsValid(head) then
            head:SetLOD(0)
            if IsValid(head.ArkCheveux) then head.ArkCheveux:SetLOD(0) end
        end
    end

    -- ── LA CHEVELURE EST UNE ENTITE SOEUR, PAS UN MORCEAU DE LA TETE ───────
    --
    -- Elle est parentee au CORPS, comme la tete l'est. Cacher la tete ne la
    -- cache donc pas, et le moteur ne propage pas SetNoDraw aux enfants. Deux
    -- consequences que le depot a payees toutes les deux :
    --
    --  1. Les APERCUS mettent corps et tete en SetNoDraw(true) et les dessinent
    --     a la main dans leur panneau. La chevelure, elle, restait visible et se
    --     dessinait dans le MONDE, a l'origine de la map — pendant que le
    --     portrait montrait un crane chauve.
    --  2. Les DOUZE etats qui cachent la tete (mort, mode staff, Kamui, avale,
    --     invisibilite, porte, liquefaction, /hidehead...) laissaient une
    --     coiffure flotter toute seule.
    --
    -- Une seule regle donc : LA CHEVELURE SUIT LA TETE.
    --
    -- ET ELLE LA SUIT AU RENDU, PAS PAR RECOPIE. Recopier le SetNoDraw de la
    -- tete voudrait dire aller le recopier aux SOIXANTE-ET-ONZE endroits du
    -- depot qui basculent la visibilite d'une tete — et se tromper au premier
    -- endroit ajoute apres. Un RenderOverride pose UNE fois sur la chevelure
    -- lit l'etat de la tete a chaque image : tous les etats presents sont
    -- couverts, et les futurs aussi, sans qu'aucun ait a le savoir.
    --
    -- Le cout est nul : la fermeture est creee a la naissance de la chevelure,
    -- pas par image, et le moteur n'appelle RenderOverride que sur ce qu'il
    -- allait dessiner de toute facon.

    -- A appeler juste apres le DrawModel de la tete, dans un apercu. Le bone
    -- merge a deja place la coiffure sur le parent que l'apercu vient de
    -- positionner ; il ne reste qu'a composer les os et la dessiner.
    function ARK_DessinerCheveux(head)
        if not IsValid(head) then return end
        -- Un corps en SetNoDraw vient d'etre dessine a la main par son ecran : ses cicatrices se posent maintenant.
        local corps = ARK_MARQUES_CORPS and head:GetParent()
        if IsValid(corps) and corps:GetNoDraw() and not corps:IsPlayer() then ARK_MARQUES_CORPS.Dessiner(corps) end
        ARK_MasquerCheveuxIntegres(head)
        -- La pilosite, avant les cheveux. La tete d'un joueur la dessine deja
        -- elle-meme (ARK_DrawCharacterHead) : pas deux fois.
        if ARK_PILOSITE and ARK_PILOSITE.Dessiner and not head.ArkPilositeSeule then
            ARK_PILOSITE.Dessiner(head, true)
        end
        local h = head.ArkCheveux
        if not IsValid(h) then return end

        -- ON RETIRE LE RENDEROVERRIDE LE TEMPS DU TRAIT.
        --
        -- Le moteur le consulte pour TOUT DrawModel demande de l'exterieur, pas
        -- seulement pour le sien. Or il dit « la tete est cachee, ne dessine
        -- rien » — ce qui est exactement le cas d'un apercu, ou la tete est en
        -- SetNoDraw et redessinee a la main. Les vignettes de coiffure sont donc
        -- restees chauves alors que le personnage, lui, s'affichait bien.
        --
        -- On ne peut pas s'en sortir par un drapeau lu DANS le override : le
        -- DrawModel qu'il appellerait y rentrerait a nouveau, sans fin.
        local garde = h.RenderOverride
        h.RenderOverride = nil
        -- DANS UN PANNEAU, le bone merge n'est pas mis a jour : la tete y est au
        -- repos a l'origine. On repose donc la meme transformation, les deux
        -- modeles partageant le squelette. Dans un apercu avec corps, le parent
        -- est le corps, que l'apercu vient de positionner : rien a faire.
        if h:GetParent() == head then
            h:SetPos(head:GetPos())
            h:SetAngles(head:GetAngles())
            h:SetModelScale(head:GetModelScale(), 0)
        end
        h:SetLOD(0)
        h:SetupBones()
        h:DrawModel()
        h.RenderOverride = garde
    end

    -- LA COULEUR. Chaque modele a son propre ordre de materiaux : la table dit
    -- lesquels sont des cheveux (releve sur la marque $blendtintbybasealpha de
    -- leur .vmt, celle-la meme dont notre teinte se sert), lesquels sont la
    -- bande de tissu et laquelle est la plaque.
    local function TeindreCheveux(ent, modele, subMats)
        if not IsValid(ent) or not istable(subMats) then return end
        local src
        for _, x in ipairs(ARK_HAIR_MODELES) do
            if x.modele == modele then src = x break end
        end
        if not src then return end
        if subMats.hair and subMats.hair ~= "" then
            -- Une planche de couleur (anciens personnages) se poserait telle
            -- quelle et effacerait le dessin : on n'en garde que la couleur.
            local teinte = subMats.hair
            if src.dessin then
                if ARK_CHEVEUX2 then teinte = ARK_CHEVEUX2.Premiere(teinte) end
                local r, g, b = ARK_TeinteDePlanche(teinte)
                local reecrire = r ~= nil
                if not r and ARK_EstCouleurLibre and ARK_EstCouleurLibre(teinte) then
                    local v = ARK_ToVector(teinte)
                    r, g, b = v.x * 255, v.y * 255, v.z * 255
                end
                -- Sur un noir plein (planche noire1 : 2, 2, 2), le crane tondu et
                -- les brins sont identiques : la coupe devient une tache. Le canal
                -- le plus fort ne descend pas sous 44, la nuance ne change pas.
                local manque = r and 44 - math.max(r, g, b) or 0
                if manque > 0 then
                    r, g, b, reecrire = r + manque, g + manque, b + manque, true
                end
                if reecrire then teinte = string.format("%.3f,%.3f,%.3f", r / 255, g / 255, b / 255) end
            end
            for _, i in ipairs(src.cheveux or {}) do
                ARK_PoserPilosite(ent, i, teinte, src.texture and src.texture[i])
            end
        end
        if subMats.bandeau_base and subMats.bandeau_base ~= "" then
            for _, i in ipairs(src.tissu or {}) do ARK_PoserTeinte(ent, i, subMats.bandeau_base, true) end
        end
        if subMats.bandeau and subMats.bandeau ~= "" then
            for _, i in ipairs(src.plaque or {}) do ent:SetSubMaterial(i, subMats.bandeau) end
        end
    end

    -- LE REGISTRE DES CHEVELURES VIVANTES.
    --
    -- Chacune meurt normalement avec sa tete, par CallOnRemove. Mais une tete
    -- est un ClientsideModel : quand le moteur en dispose lui-meme — parent
    -- detruit, joueur parti, changement de carte — le rappel Lua ne part pas
    -- toujours. La chevelure survit alors a la tete, sans plus rien pour la
    -- reprendre.
    --
    -- Cles faibles : une tete oubliee ici n'empeche pas le ramasse-miettes de
    -- la reprendre, et son entree disparait avec elle.
    local chevelures = setmetatable({}, { __mode = "k" })

    if CLIENT then
        timer.Create("ArkCheveux_Orphelines", 5, 0, function()
            for tete, poil in pairs(chevelures) do
                if not IsValid(tete) then
                    if IsValid(poil) then poil:Remove() end
                    chevelures[tete] = nil
                end
            end
        end)
    end

    local BORNES_MIN, BORNES_MAX = Vector(-64, -64, -48), Vector(64, 64, 140)

    -- LE GARDIEN DE LA CHEVELURE (21/11, « cheveux qui clignotent, d'autres
    -- qui n'apparaissent plus », vu par les AUTRES joueurs).
    --
    -- Deux causes mesurees en jeu sur 55 clients :
    --  1. les bornes de rendu (voir plus bas) ne couvraient pas la tete ;
    --  2. le timer ARK_FixCheveuxFloating (cl_characters_ui.lua) arrachait la
    --     coiffure au corps du double du nouveau combat, 4 fois par seconde
    --     (corrige la-bas).
    -- Apres ces deux correctifs : tete dessinee et coiffure absente = 3 images
    -- sur 58 000. Ce gardien, chez chaque client, garde ce resultat :
    --  * bornes a la taille du personnage (/setsize) ;
    --  * a chaque changement de parent (greffe au double, retour au joueur) :
    --    SetNoDraw(true) puis (false), le moteur la retire puis la reinscrit
    --    dans ses listes de rendu ;
    --  * porteur revenu dans la zone envoyee au client : tete et coiffure
    --    reinscrites de la meme facon.
    -- DIX FOIS PAR SECONDE, PAS A CHAQUE IMAGE (21/11, analyse des FPS du
    -- convoi) : a chaque image, ce tour de tous les joueurs coutait 0,24 ms
    -- par image chez chaque client. Un changement de parent est rattrape en
    -- 0,1 s au plus.
    if CLIENT then
        local function Reinscrire(e)
            if IsValid(e) and not e:GetNoDraw() then
                e:SetNoDraw(true)
                e:SetNoDraw(false)
            end
        end

        hook.Remove("PostRender", "ArkCheveux_Garde")
        timer.Create("ArkCheveux_Garde", 0.1, 0, function()
            for _, ply in ipairs(player.GetAll()) do
                local head = ply.ARKHead
                local h = IsValid(head) and head.ArkCheveux
                if IsValid(h) then
                    local k = math.max(ply:GetModelScale() or 1, 1)
                    if h.ArkBornesK ~= k then
                        h:SetRenderBounds(BORNES_MIN * k, BORNES_MAX * k)
                        h.ArkBornesK = k
                    end
                    local par = h:GetParent()
                    if h.ArkParentVu ~= par then
                        if h.ArkParentVu ~= nil then Reinscrire(h) end
                        h.ArkParentVu = par
                    end
                end
            end
        end)

        hook.Add("NotifyShouldTransmit", "ArkCheveux_Garde", function(ent, oui)
            if not oui or not IsValid(ent) or not ent:IsPlayer() then return end
            timer.Simple(0, function()
                local head = IsValid(ent) and ent.ARKHead
                if not IsValid(head) then return end
                Reinscrire(head)
                Reinscrire(head.ArkCheveux)
            end)
        end)
    end

    function ARK_PoserCheveuxEntite(head, body, hairBG, subMats)
        if not IsValid(head) then return end

        -- ABSENT N'EST PAS ZERO. La porte commune est rappelee sans coiffure a
        -- chaque rhabillage — un essayage de vetement, un masque, un accessoire
        -- ne parlent pas de cheveux et ne redonnent pas l'index. Prendre ce
        -- silence pour « pas de coiffure » DETRUISAIT la chevelure : au premier
        -- essayage dans le magasin, le personnage de l'apercu perdait sa coupe
        -- et gardait le crane chauve pour toute la session.
        --
        -- MAIS LA COULEUR, SI. Les apercus habillent en DEUX passes : la
        -- premiere donne la coiffure sans les sous-materiaux, la seconde les
        -- sous-materiaux sans la coiffure. Sortir tout de suite laissait la
        -- chevelure du magasin de vetements grise pour toute la session.
        if hairBG == nil then
            local h = head.ArkCheveux
            ARK_MasquerCheveuxIntegres(head)
            if IsValid(h) then TeindreCheveux(h, h:GetModel(), subMats) end
            return
        end

        local modele, bg = ARK_ResolveCheveuxModele(hairBG)

        if not modele then
            if IsValid(head.ArkCheveux) then head.ArkCheveux:Remove() end
            head.ArkCheveux = nil
            chevelures[head] = nil
            return
        end
        head:SetSubMaterial(5, CheveuxCaches())

        local parent = IsValid(body) and body or head
        local ent = head.ArkCheveux
        -- GREFFEE AU DOUBLE, ELLE EST A SA PLACE (26/11, Toshi : « quand on
        -- active les pupilles Hyuga les cheveux clignotent »). Le double du
        -- combat (ark_toshi, Minato, trame) la reparente a son corps et le
        -- marque ArkGreffeProxy. Une pupille qui s'ouvre renvoie la fiche du
        -- personnage, appliquee deux fois a 0,25 s d'ecart : la voir hors du
        -- joueur la DETRUISAIT, et la neuve, posee sur le joueur cache, restait
        -- invisible jusqu'a la reprise du double. Le double la rend lui-meme.
        local greffe = IsValid(ent) and ent.ArkGreffeProxy
        local surDouble = greffe ~= nil and greffe ~= false and IsValid(greffe)
            and ent:GetParent() == greffe
        if IsValid(ent) and (ent:GetModel() ~= modele
           or (ent:GetParent() ~= parent and not surDouble)) then
            ent:Remove()
            ent = nil
        end
        if not IsValid(ent) then
            ent = ClientsideModel(modele, RENDERGROUP_OPAQUE)
            if not IsValid(ent) then return end
            ent:SetNoDraw(false)
            -- La tete cachee cache la chevelure. Vaut pour la mort, le mode
            -- staff, le Kamui, l'invisibilite, /hidehead — et vaut aussi dans
            -- les apercus, ou la tete est cachee puis dessinee a la main : sans
            -- ca, la chevelure se dessinait dans le MONDE, a l'origine de la
            -- map, pendant que le portrait montrait un crane chauve.
            --
            -- ARK_DessinerCheveux appelle DrawModel en direct, donc l'apercu
            -- garde le droit de la dessiner alors qu'elle est muette en monde.
            --
            -- ET LE PORTEUR AUSSI, PAS SEULEMENT LA TETE.
            --
            -- La tete n'a pas de bornes de rendu propres : le moteur la coupe
            -- avec son parent, donc elle disparait quand le joueur sort du
            -- champ ou passe dormant. La chevelure, elle, en a (juste en
            -- dessous, et il les lui faut) — le moteur ne la coupe donc PAS avec
            -- lui. Resultat vu en jeu : des coiffures qui flottent seules en
            -- pleine rue, a hauteur de tete, la ou un joueur se tenait.
            ent.RenderOverride = function(e)
                if not IsValid(head) or head:GetNoDraw() then return end
                local porteur = e:GetParent()
                if not IsValid(porteur) or porteur:GetNoDraw()
                   or porteur:IsDormant() then return end
                -- Reflet de l'eau : au-dessus de la surface, cette vue la couperait.
                if ARK_HorsRefraction and ARK_HorsRefraction(porteur) then return end
                e:DrawModel()
            end
            ent:SetParent(parent)
            ent:AddEffects(EF_BONEMERGE)
            ent:AddEffects(EF_BONEMERGE_FASTCULL)
            -- Sans bornes explicites, le moteur calcule celles du modele NU,
            -- qui est vide : la coiffure disparaissait des que le centre du
            -- crane sortait du champ.
            --
            -- ET ELLES COUVRENT TOUT LE CORPS. Fusionnee aux os, la coiffure a
            -- son origine pres des PIEDS (mesure en jeu le 21/11 : 13 a 41 u
            -- au-dessus) : une boite de 40 u autour s'arretait sous la tete, et
            -- le moteur coupait la coiffure des que les jambes sortaient du
            -- champ. Taille du personnage : reprise par le gardien.
            ent:SetRenderBounds(BORNES_MIN, BORNES_MAX)
            ent.ArkBornesK = 1
            head.ArkCheveux = ent
            chevelures[head] = ent
            head:CallOnRemove("ArkCheveux", function(h)
                if IsValid(h.ArkCheveux) then h.ArkCheveux:Remove() end
            end)
        end
        -- Le bodygroup de coiffure est le PREMIER du modele, et c'est le seul :
        -- ces modeles n'ont pas de visage.
        ent:SetBodygroup(0, bg or 0)

        TeindreCheveux(ent, modele, subMats)
    end

    function ARK_HabillerTete(head, body, data)
        if not IsValid(head) or not istable(data) then return end

        local subMats = data.subMats

        -- LA COIFFURE. Le bodygroup s'appelle « headgear » sur la tete comme
        -- sur le corps, et il n'y en a qu'un : on s'arrete au premier trouve.
        -- ipairs S'ARRETE AU PREMIER TROU. Avec un apercu sans corps, la table
        -- { body, head } commence par un nil : la boucle ne tournait pas une
        -- seule fois et la coiffure ne se posait jamais. On les traite un par un.
        if data.hairBG then
            -- LE CRANE RESTE NU AU-DELA DE LA 184e. La valeur stockee y est
            -- l'index global (184 et plus), pas un bodygroup : le passer tel
            -- quel a SetBodygroup demanderait un sous-modele qui n'existe pas.
            local bgTete = ARK_BodygroupCraneNu(data.hairBG)
            local function coiffer(cible)
                if not IsValid(cible) then return end
                for i = 0, cible:GetNumBodyGroups() - 1 do
                    local nom = cible:GetBodygroupName(i)
                    if nom and string.find(string.lower(nom), "headgear") then
                        cible:SetBodygroup(i, bgTete)
                        return
                    end
                end
            end
            coiffer(body)
            coiffer(head)
        end
        -- Au-dela de la 184e, la coiffure est un modele a part : la tete garde
        -- son bodygroup 0 (le crane nu) et l'entite fait le reste.
        if istable(subMats) then
            -- Le bandeau : la bande de tissu (6) porte la couleur choisie, la
            -- plaque (7) le symbole du village.
            --
            -- ON N'Y TOUCHE QUE SI ON A LA VALEUR. La moitie des apercus n'a
            -- jamais de donnee de bandeau — un portrait de village, un clone —
            -- et leur imposer la bande par defaut leur changerait le rendu sans
            -- que personne ne l'ait demande.
            if subMats.bandeau_base and subMats.bandeau_base ~= "" then
                ARK_PoserTeinte(head, 6, subMats.bandeau_base, true)
            end
            if subMats.bandeau and subMats.bandeau ~= "" then
                head:SetSubMaterial(7, subMats.bandeau)
            end

            -- LES SOURCILS ONT LEUR PROPRE COULEUR. Le modele leur donne un
            -- sous-materiau a part (3, contre 5 pour les cheveux) ; c'etait
            -- NOTRE code qui y ecrivait la meme valeur. Vide = ils suivent les
            -- cheveux, ce qui reste le cas de tous les personnages d'avant.
            if subMats.hair and subMats.hair ~= "" then
                ARK_PoserPilosite(head, 5, subMats.hair)
                ARK_PoserPilosite(head, 3, (subMats.brow and subMats.brow ~= "")
                    and subMats.brow or subMats.hair)
            end

            -- LES YEUX. Une pupille speciale active gagne sur tout le reste ;
            -- sinon l'iris regle a la creation ; sinon le materiau de la fiche.
            local eyeTex, special = subMats.eyes, false
            if IsValid(data.owner) and ARK_OcularOverrides then
                for _, o in ipairs(ARK_OcularOverrides) do
                    if data.owner:GetNWBool(o.flag, false) then
                        eyeTex = isfunction(o.texture) and o.texture(data.owner) or o.texture
                        special = true
                        break
                    end
                end
            end

            local iris = false
            if not special and ARK_YEUX and ARK_YEUX.Poser then
                iris = ARK_YEUX.Poser(head, ARK_YEUX.Decoder(subMats.yeux))
            end

            if not iris and eyeTex and eyeTex ~= "" then
                if ARK_YEUX and ARK_YEUX.Retirer then ARK_YEUX.Retirer(head) end
                if istable(eyeTex) then
                    -- Chaque orbite a sa garde : poser une chaine vide REMET le
                    -- materiau du modele, ce qui efface une greffe au lieu de
                    -- la laisser en place.
                    if eyeTex[1] and eyeTex[1] ~= "" then head:SetSubMaterial(0, eyeTex[1]) end
                    if eyeTex[2] and eyeTex[2] ~= "" then head:SetSubMaterial(1, eyeTex[2]) end
                else
                    head:SetSubMaterial(0, eyeTex)
                    head:SetSubMaterial(1, eyeTex)
                end
            end

            -- LES CICATRICES. Elles se posent AVANT la peau : c'est le materiau
            -- du visage qui les porte, et c'est ARK_ApplyHeadSkinColor qui met
            -- leur cuisson en file.
            if ARK_MARQUES and ARK_MARQUES.Poser then
                ARK_MARQUES.Poser(head, ARK_MARQUES.Decoder(subMats.marques))
            end

            -- Celles du CORPS. Un clone n'a pas de corps ici (le serveur l'habille) : c'est le parent de sa tete, et
            -- son texte arrive avec son visage (ARK_CORPS.PoserVisage).
            if ARK_MARQUES_CORPS then
                local corps, texte = body, subMats.marques_corps
                if not IsValid(corps) then
                    corps = head:GetParent()
                    if IsValid(corps) and not texte and ARK_CORPS then texte = ARK_CORPS.Texte(corps, "Ark_MarquesCorps") end
                end
                -- un vrai joueur recoit les siennes avec sa fiche (ARK_ApplyVisuals), jamais d'un apercu
                if IsValid(corps) and not corps:IsPlayer() then
                    ARK_MARQUES_CORPS.Poser(corps, texte, data.sexe or data.gender)
                end
            end
        end

        -- LES CHEVEUX A PART, APRES les sous-materiaux : la pilosite vient
        -- d'ecrire sur le materiau 5 de la tete, et c'est nous qui devons avoir
        -- le dernier mot dessus pour l'effacer.
        ARK_PoserCheveuxEntite(head, body, data.hairBG, subMats)

        -- LA PEAU, en dernier : elle reconstruit le materiau du visage, et les
        -- cicatrices s'y greffent au passage.
        local skinVec = ARK_ToVector(data.skin)
        if IsValid(data.owner) and ARK_ResolveEffectiveSkin then
            skinVec = ARK_ResolveEffectiveSkin(data.owner, skinVec)
        end
        if IsValid(body) then
            if data.bodySkin then body:SetSkin(data.bodySkin) end
            if ARK_SetOutfitBandeau then ARK_SetOutfitBandeau(body, istable(subMats) and subMats.bandeau) end
            ARK_ApplyBodySkinColor(body, skinVec)
            if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(body, data.sexe or data.gender or data.owner) end
        end
        ARK_ApplyHeadSkinColor(head, skinVec)

        if istable(data.flexes) then
            head.ARK_Flexes = data.flexes
            if ARK_FACE then ARK_FACE.Apply(head, data.flexes) end
            for nom, poids in pairs(data.flexes) do
                local id = head:GetFlexIDByName(nom)
                if id then head:SetFlexWeight(id, poids) end
            end
            if ARK_PILOSITE and ARK_PILOSITE.Suivre then ARK_PILOSITE.Suivre(head, data.flexes) end
        end
    end

    function ApplyDraftToEntities(renderPanel, body, head, draft)
        -- Repli sur le brouillon de creation en cours. GetDraft() est une locale de
        -- cl_characters_creation_page1.lua, invisible ici : l'appel aurait plante.
        -- Simple apercu cote client : le serveur revalide tout brouillon a la creation.
        if not draft then
            local lp = LocalPlayer and LocalPlayer()
            draft = IsValid(lp) and lp.ActiveCreationDraft or nil
        end
        if not draft then return end

        draft.submaterials = draft.submaterials or {}
        draft.colors       = draft.colors or {}
        draft.bodygroups   = draft.bodygroups or {}
        draft.flexs        = draft.flexs or {}

        if IsValid(head) then
            local function trySetSub(ent, idx, val)
                if not val then return end
                if type(val) == "string" then ent:SetSubMaterial(idx, val) end
            end

            trySetSub(head, 2, draft.submaterials["face"])

            local bandeauBase = draft.submaterials["bandeau_base"] or "models/ark_characters/ark_bandeau/ark_bandeau_1"
            ARK_PoserTeinte(head, 6, bandeauBase, true)

            -- Plaques de village : noms definitifs arkaia_bandeau_<village>
            -- (17 VMT + 4 variantes rayees, base color + normal map chacun).
            -- Nukenin porte le bandeau raye — le symbole de son village barre.
            -- Historique : l'ancien chemin (headband/..._bc) n'existait pas,
            -- SetSubMaterial echouait en silence et tout le monde portait la
            -- plaque Konoha par defaut du modele.
            local faction = string.lower(draft.faction or "konoha")
            local bandeauSymbol = ""

            if faction == "konoha" then
                bandeauSymbol = "models/slayn/arkaia/naruto_head/arkaia_bandeau_konoha"
            elseif faction == "kiri" then
                bandeauSymbol = "models/slayn/arkaia/naruto_head/arkaia_bandeau_kiri"
            elseif faction == "suna" then
                bandeauSymbol = "models/slayn/arkaia/naruto_head/arkaia_bandeau_sunagakure"
            elseif faction == "nukenin" then
                bandeauSymbol = "models/slayn/arkaia/naruto_head/arkaia_bandeau_konoha_raye"
            else

                bandeauSymbol = "models/slayn/arkaia/naruto_head/arkaia_bandeau_konoha"
            end

            head:SetSubMaterial(7, bandeauSymbol)
            if ARK_SetOutfitBandeau then ARK_SetOutfitBandeau(body, bandeauSymbol) end

            local hairMat = draft.submaterials["hair"]
            if not hairMat or hairMat == "" then hairMat = "models/ark_characters/hair_color/ark_haircolor_noire1" end
            local browMat = draft.submaterials["brow"]
            ARK_PoserPilosite(head, 5, hairMat)
            ARK_PoserPilosite(head, 3, (browMat and browMat ~= "") and browMat or hairMat)
            -- APRES la pilosite, pour la meme raison qu'ailleurs : elle ecrit
            -- sur le materiau 5 et le poseur de cheveux doit passer en dernier.
            ARK_PoserCheveuxEntite(head, body, draft.bodygroups["hair"], draft.submaterials)

            local eyeMat = draft.submaterials["eyes"]
            if not eyeMat or eyeMat == "" or eyeMat == "table" then eyeMat = "models/ark_characters/ark_eyecolor/ark_marron1" end

            -- L'iris regle : il prend la main sur les chemins de la fiche.
            local irisPose = false
            if ARK_YEUX and ARK_YEUX.Poser then
                irisPose = ARK_YEUX.Poser(head, draft.yeux)
            end

            if irisPose then
                -- rien de plus : le materiau est pose
            elseif type(eyeMat) == "string" then
                head:SetSubMaterial(0, eyeMat)
                head:SetSubMaterial(1, eyeMat)
            elseif type(eyeMat) == "table" then
                trySetSub(head, 0, eyeMat[1] or "models/ark_characters/ark_eyecolor/ark_marron1")
                trySetSub(head, 1, eyeMat[2] or "models/ark_characters/ark_eyecolor/ark_marron1")
            end

            local faceSkin = draft.submaterials["face_skin"] or draft.submaterials["body_skin"]

            if not faceSkin and draft.colors then
                faceSkin = draft.colors["face_skin"] or draft.colors["body_skin"]
            end

            if not faceSkin then faceSkin = "models/ark_characters/ark_skincolor/ark_skincolor_peau2" end

            local col = Vector(1, 1, 1)
            if faceSkin then col = ARK_ToVector(faceSkin) end
            -- Les cicatrices AVANT la peau : ARK_ApplyHeadSkinColor termine par
            -- la mise en file de la cuisson, il faut donc que la liste soit
            -- deja posee quand il passe.
            if ARK_MARQUES and ARK_MARQUES.Poser then
                ARK_MARQUES.Poser(head, draft.marques)
            end
            ARK_ApplyHeadSkinColor(head, col)

            if draft.bodygroups["hair"] then
                local bgTete = ARK_BodygroupCraneNu(draft.bodygroups["hair"])
                for i = 0, head:GetNumBodyGroups() - 1 do
                    local bgName = head:GetBodygroupName(i)
                    if bgName and string.find(bgName:lower(), "headgear") then
                        head:SetBodygroup(i, bgTete)
                        break
                    end
                end
            end

            ARK_MasquerCheveuxIntegres(head)
            head:InvalidateBoneCache()
            head:SetupBones()
        end

        if IsValid(body) then
            local bodySkin = draft.submaterials["body_skin"] or draft.submaterials["face_skin"]
            if not bodySkin and draft.colors then
                bodySkin = draft.colors["body_skin"] or draft.colors["face_skin"]
            end

            if not bodySkin then bodySkin = "1 0.858824 0.67451" end

            local colBody = ARK_ToVector(bodySkin) or Vector(1,1,1)
            ARK_ApplyBodySkinColor(body, colBody)
            if ARK_MARQUES_CORPS then
                ARK_MARQUES_CORPS.Poser(body, draft.marques_corps, draft.sexe or draft.gender or draft.ark_sex)
            end

            if draft.bodygroups["hair"] then
                for i = 0, body:GetNumBodyGroups() - 1 do
                    local bgName = body:GetBodygroupName(i)
                    if bgName and string.find(bgName:lower(), "headgear") then
                        body:SetBodygroup(i, ARK_BodygroupCraneNu(draft.bodygroups["hair"]))
                        break
                    end
                end
            end

            local scale = tonumber(draft.size) or 0.804619
            body:SetModelScale(scale, 0)
            if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(body, draft.sexe or draft.gender or draft.ark_sex) end
            -- la silhouette de la fiche (mannequins de la selection) ; le createur
            -- pose la sienne lui-meme, apres ce passage
            if ARK_ApplySilhouette and draft.silhouette then ARK_ApplySilhouette(body, draft.silhouette) end

            body:InvalidateBoneCache()
            body:SetupBones()
        end

        if IsValid(head) then
            ARK_PoserDetailApercu(body, head)
            ARK_MasquerCheveuxIntegres(head)
            head.ARK_Flexes = table.Copy(draft.flexs or {})
            if ARK_FACE then ARK_FACE.Apply(head, head.ARK_Flexes) end

            for i = 0, head:GetFlexNum() - 1 do
                local fname = head:GetFlexName(i)
                local weight = head.ARK_Flexes[fname] or 0
                head:SetFlexWeight(i, weight)
            end

            if renderPanel and renderPanel.flexList and (not renderPanel.flexSelection or #renderPanel.flexSelection == 0) then
                renderPanel.flexSelection = renderPanel.flexSelection or {}
                for cat, list in pairs(renderPanel.flexList) do
                    for i, fname in ipairs(list) do
                        if head.ARK_Flexes[fname] and head.ARK_Flexes[fname] > 0 then
                            renderPanel.flexSelection[cat] = i
                            break
                        end
                    end
                end
            end
        end
    end
end

if CLIENT then

    _G.ARK_PersistentBG = _G.ARK_PersistentBG or nil
    _G.ARK_MenuCount = _G.ARK_MenuCount or 0

    function Ark_ShowPersistentBackground()
        _G.ARK_MenuCount = _G.ARK_MenuCount + 1

        if not IsValid(_G.ARK_PersistentBG) then
            _G.ARK_PersistentBG = vgui.Create("DPanel")
            local bg = _G.ARK_PersistentBG

            bg:SetSize(ScrW(), ScrH())
            bg:SetPos(0, 0)
            bg:SetZPos(-1000)
            bg:SetMouseInputEnabled(false)

            local bgMat = Material("ark_characters_v2/selection/ark_background.png", "noclamp smooth")
            bg.Paint = function(self, w, h)
                surface.SetDrawColor(0, 0, 0, 255)
                surface.DrawRect(0, 0, w, h)

                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(bgMat)
                surface.DrawTexturedRect(0, 0, w, h)
            end
        end
    end

    function Ark_HidePersistentBackground()
        _G.ARK_MenuCount = math.max(0, _G.ARK_MenuCount - 1)

        if _G.ARK_MenuCount <= 0 then
            timer.Create("Ark_RemovePersistentBG", 0.5, 1, function()
                if _G.ARK_MenuCount <= 0 and IsValid(_G.ARK_PersistentBG) then
                    _G.ARK_PersistentBG:Remove()
                    _G.ARK_PersistentBG = nil
                end
            end)
        end
    end
end

-- refresh

-- refresh

-- refresh

-- refresh

