-- oink.industries
-- lua source: addons/ark_promo/lua/ark_promo/sh_config.lua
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

ARK_PROMO.Config = {

    AnimationDuration = 0.5,
    ShopURL = "https://arkaia-community.com/",
    OpenSound = "slayn/arkaia/arkaia_x/ui_luckdraw_003.wav",

    ScreenW = 1920,
    ScreenH = 1080,

    BaseWidth = 562,
    BaseHeight = 375,

    Materials = {
        Behind = { path = "ark_promo/ark_promo_behind.png", w = 756, h = 502 },
        Mid    = { path = "ark_promo/ark_promo_mid.png",    w = 550, h = 260 },
        Close  = { path = "ark_promo/ark_promo_croix.png",  w = 43,  h = 43   },
        Use    = { path = "ark_promo/ark_promo_use.png",    w = 123,  h = 30  }
    },

    Positions = {
        Behind = { x = 573, y = 301 },
        Mid    = { x = 641, y = 382 },
        Close  = { x = 1303, y = 298 },
        Use    = { x = 1050, y = 602 }
    },

    TextOffsets = {
        Arkaia   = { x = 0, y = -70 },
        Sub      = { x = 0, y = -30 },
        Exclu    = { x = -10, y = 25},
        Body     = { x = -110, y = 55 },
        Date     = { x = -20, y = 180 },
        CouponSide = { x = -260, y = -13 }
    },

    TextSizes = {
        Arkaia   = 40,
        Sub      = 35,
        Exclu    = 25,
        Body     = 18,
        Coupon   = 25,
        Button   = 25
    },

    ShowDelay = 2,
}

