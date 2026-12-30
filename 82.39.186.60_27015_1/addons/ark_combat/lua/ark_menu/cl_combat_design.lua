-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_design.lua
-- Geometrie de la livraison ark_menucombatjutsu (canvas 1241 x 773).
local TABS = {
    { key = "jutsu",  mat = "ark_jutsu_unhover_unhover_jutsu",   hf = 1,       nw = 110, nh = 31 },
    { key = "kg",     mat = "ark_jutsu_unhover_unhover_kg",      hf = 0.87097, nw = 212, nh = 28 },
    { key = "clan",   mat = "ark_jutsu_unhover_unhover_clan",    hf = 0.87097, nw = 87,  nh = 27 },
    { key = "classe", mat = "ark_jutsu_unhover_unhover_classe",  hf = 0.87097, nw = 125, nh = 27 },
    { key = "art",    mat = "ark_jutsu_unhover_unhover_art",     hf = 1,       nw = 236, nh = 31 },
    { key = "sub",    mat = "ark_jutsu_unhover_unhover_sub",     hf = 0.96774, nw = 164, nh = 30 },
    { key = "fav",    mat = "ark_jutsu_unhover_unhover_favoris", hf = 0.93548, nw = 142, nh = 29 },
}
local TABS_X, TABS_Y, TABS_H, TABS_GAP = 30, 33, 26.36, 40.56

local EXIT = { x = 1182, y = 125, w = 23 }
local TITLE = { x = 49.64, y = 129.8, h = 65 }
local CHK = { gap = 9, img = 16.7, font = 12 }

local CARD = { x = 34, y = 223.7, w = 354, h = 503.3 }
local JMAIN = { x = 95, y = 249, w = 217, h = 217 }
local JNAME = { cx = 116.3 + 97.5, y = 508, rot = -1.58 }
local JDESC = { x = 77, y = 547, w = 283.3, rot = -1.76 }
local LVLBACK = { x = 179.3, y = 645, w = 96.6, h = 23.1 }
local LVL_POS = {
    { x = 171.9, y = 650.6 }, { x = 193.2, y = 649.1 }, { x = 214.1, y = 647.8 },
    { x = 235.4, y = 647.1 }, { x = 256.3, y = 646.2 },
}
local LVL_PIP = { w = 17.7, h = 17.7 }
local LVLTEXT = { cx = 198 + 25, y = 675, rot = -2.82 }

-- Zone slots : (421.9,154.6) 744.6x448.3, contenu scrollable
local SLOTS = { x = 421.9, y = 154.6, w = 744.6, h = 448.3 }
-- Rangees relatives au contenu : label (15.8, 6.4+113i), rangee (19.06, 55.4+113i)
local ROW_STEP = 113
local ROW = { x = 19.06, y0 = 55.4, w = 658, h = 57, slotW = 56.8, gap = 10 }
local LABEL = { x = 15.8, y0 = 6.4, h = 51 }
local FAV = { dx = 45.7, dy = 0, w = 17.8, h = 16.7 }

-- Pages (label mat + largeur canvas, hauteur si differente de 51)
local PAGES = {
    jutsu = {
        { key = "katon",  lab = "ark_jutsu_katon",  w = 98 },
        { key = "raiton", lab = "ark_jutsu_raiton", w = 97 },
        { key = "suiton", lab = "ark_jutsu_suiton", w = 99 },
        { key = "futon",  lab = "ark_jutsu_futon",  w = 95 },
        { key = "doton",  lab = "ark_jutsu_doton",  w = 95 },
    },
    kg = {
        { key = "deiton", lab = "ark_jutsu_deiton", w = 94 }, { key = "taiton", lab = "ark_jutsu_taiton", w = 95 },
        { key = "meiton", lab = "ark_jutsu_meiton", w = 99 }, { key = "hyoton", lab = "ark_jutsu_hyoton", w = 100 },
        { key = "ranton", lab = "ark_jutsu_ranton", w = 100 }, { key = "yoton", lab = "ark_jutsu_yoton", w = 91 },
        { key = "jikuton", lab = "ark_jutsu_jikuton", w = 107 }, { key = "shoton", lab = "ark_jutsu_shoton", w = 99 },
        { key = "shakuton", lab = "ark_jutsu_shakuton", w = 126 }, { key = "bakuton", lab = "ark_jutsu_bakuton", w = 111 },
        { key = "inkuton", lab = "ark_jutsu_inkuton", w = 106 }, { key = "sokuton", lab = "ark_jutsu_sokuton", w = 114 },
        { key = "komyoton", lab = "ark_jutsu_komyoton", w = 132 }, { key = "sakin", lab = "ark_jutsu_sakin", w = 86 },
        { key = "kuton", lab = "ark_jutsu_kuton", w = 95 }, { key = "mokuton", lab = "ark_jutsu_mokuton", w = 117 },
    },
    -- Clans yuta/aburame/hayate/funato/fu retires (v2) : voir gmod/_v2_clans_retires/
    clan = {
        { key = "hyuga", lab = "ark_jutsu_cate_hyuga", w = 91, h = 28 }, { key = "uchiha", lab = "ark_jutsu_cate_uchiha", w = 86, h = 31 },
        { key = "senju", lab = "ark_jutsu_cate_senju", w = 96, h = 27 }, { key = "uzumaki", lab = "ark_jutsu_cate_uzumaki", w = 110, h = 28 },
        { key = "fuma", lab = "ark_jutsu_cate_fuma", w = 81, h = 28 }, { key = "izuno", lab = "ark_jutsu_cate_izuno", w = 67, h = 27 },
        -- Ajouts 2026-08-18 (exports user, h alignee sur les autres labels clan)
        { key = "chinoike", lab = "ark_jutsu_cate_chinoike", w = 123.7, h = 28 },
        { key = "karatachi", lab = "ark_jutsu_cate_karatachi", w = 163, h = 28 },
        { key = "mugen", lab = "ark_jutsu_cate_mugen", w = 100.7, h = 28 },
        { key = "hoshigaki", lab = "ark_jutsu_cate_hoshigaki", w = 162.3, h = 28 },
        { key = "hozuki", lab = "ark_jutsu_cate_hozuki", w = 114.5, h = 28 },
        { key = "kaguya", lab = "ark_jutsu_cate_kaguya", w = 135.7, h = 28 },
        { key = "yamanaka", lab = "ark_jutsu_cate_yamanaka", w = 145.8, h = 28 },
    },
    classe = {
        { key = "combattant", lab = "ark_jutsu_cate_combattant", w = 146, h = 27 },
        { key = "cuirasse", lab = "ark_jutsu_cate_cuirasse", w = 109, h = 27 },
        { key = "eclaireur", lab = "ark_jutsu_cate_eclaireur", w = 111, h = 22 },
        -- "maitrechakra" retire (v2) : voir gmod/_v2_clans_retires/
        { key = "medecin", lab = "ark_jutsu_cate_medecin", w = 104, h = 26 },
    },
    art = {
        { key = "taijutsu", lab = "ark_jutsu_cate_taijutsu", w = 112, h = 27 },
        { key = "taijutsuka", lab = "ark_jutsu_cate_taijutsuka", w = 135, h = 27 },
        { key = "kenjutsu", lab = "ark_jutsu_cate_kenjutsu", w = 119, h = 29 },
        { key = "kenjutsuka", lab = "ark_jutsu_cate_kenjutsuka", w = 141, h = 29 },
        { key = "bukijutsu", lab = "ark_jutsu_cate_bukijutsu", w = 94, h = 29 },
    },
    sub = {
        { key = "ninjutsu", lab = "ark_jutsu_cate_sub_ninjutsu", w = 115 },
        { key = "genjutsu", lab = "ark_jutsu_cate_sub_genjutsu", w = 120 },
        { key = "fuinjutsu", lab = "ark_jutsu_cate_sub_fuinjutsu", w = 123 },
        { key = "invocation", lab = "ark_jutsu_cate_sub_invocation", w = 133 },
        { key = "transformation", lab = "ark_jutsu_cate_sub_transformation", w = 178 },
        { key = "dojutsu", lab = "ark_jutsu_cate_sub_dojutsu", w = 111 },
    },
}

-- Scrollbar : piste (1136.2,208.8) 13.4x374.2, pouce h 25%
local SCROLL = { x = 1136.2, y = 208.8, w = 13.4, h = 374.2, thumbPct = 0.25 }

-- Deck : (439,645) 660x85, 6 slots 85, gap 28, opacite 58%
local DECK = { x = 439, y = 645, w = 660, h = 85, slot = 85, gap = 28 }
local CHANGER = { x = 1120, y = 649 }


return {tabs=TABS,pages=PAGES}

