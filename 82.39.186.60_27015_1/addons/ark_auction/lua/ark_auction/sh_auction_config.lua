-- oink.industries
-- lua source: addons/ark_auction/lua/ark_auction/sh_auction_config.lua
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

--
-- ark_auction — Tableau d'enchères live.
-- Une entité posable dans le monde : un joueur (l'hôte) met un objet de
-- son inventaire aux enchères avec une durée et un prix de départ. Les
-- joueurs proches voient l'état en direct sur le tableau (3D2D) et misent
-- leurs ryōs via un panel réactif (touche E). L'objet + les fonds sont mis
-- sous séquestre ; les surenchérisseurs sont remboursés automatiquement ;
-- à la fin le gagnant reçoit l'objet et l'hôte reçoit les ryōs.
--
-- Aucune commande, tout est interactif et serveur-autoritaire.

ARK_AUCTION = ARK_AUCTION or {}

ARK_AUCTION.Config = {
    -- Modèle du tableau (posable via le menu Q > Entités > Arkaïa).
    -- Plaque plate présente dans tout GMod ; remplacer par un modèle arkaia
    -- de type panneau/tableau si disponible. Physgun pour le déplacer/tourner
    -- (le mettre vertical = vrai tableau), slider de taille dans le panel hôte.
    MODEL       = "models/hunter/plates/plate2x2.mdl",
    MODEL_SCALE = 1.0,

    -- Redimensionnement libre par l'hôte (SetModelScale + 3D2D qui suit).
    SCALE_MIN = 0.3,
    SCALE_MAX = 8.0,

    -- Boîte de collision / d'interaction (demi-dimensions à l'échelle 1, HU).
    -- La largeur suit maintenant BoardWidth (titre) ; ces valeurs servent de
    -- repli / hauteur. Le centre du board = +HITBOX_HALF_H au-dessus de l'origine.
    HITBOX_HALF_W = 54,   -- repli largeur/profondeur
    HITBOX_HALF_H = 46,   -- hauteur

    -- Titre personnalisable par l'hôte + largeur dynamique du tableau
    -- (unités locales 3D2D ; largeur monde = /10 × taille).
    TITLE_MAX_LEN        = 28,
    BOARD_HEIGHT         = 860,
    BOARD_MIN_WIDTH      = 900,
    BOARD_MAX_WIDTH      = 2000,
    BOARD_WIDTH_BASE     = 300,   -- marges
    BOARD_WIDTH_PER_CHAR = 64,    -- ~largeur par caractère de titre

    -- Paddle / inscription (touches — reconfigurables)
    PADDLE_ENABLED   = true,
    BID_KEY          = KEY_R,   -- miser (+incrément min)
    CUSTOM_KEY       = KEY_F,   -- ouvrir le panneau (montant précis)
    QUIT_KEY         = KEY_X,   -- quitter l'enchère
    BID_MAX_DISTANCE = 4500,    -- au-delà : désinscription auto

    -- Interaction
    USE_DISTANCE = 340,    -- portée d'interaction (E) + re-validation serveur (HU)
    VIEW_DISTANCE = 4500,  -- distance à laquelle l'écran 3D2D reste visible (HU)
    PROMPT_DISTANCE = 340, -- portée du prompt [E] (= USE_DISTANCE pour cohérence)

    -- Bornes de prix (restent < cap sécurité ryōs 10M et < UInt32)
    MIN_START_PRICE = 100,
    MAX_START_PRICE = 10000000,
    MAX_BID         = 10000000,

    -- Incrément minimal entre deux mises
    MIN_INCREMENT     = 50,
    MAX_INCREMENT     = 1000000,
    DEFAULT_INCREMENT = 100,

    -- Frais prélevés à l'hôte sur la vente finale (0.05 = 5%). Puits de ryōs.
    FEE_RATE = 0.05,

    -- Frais de mise en enchère (non remboursables). 0 = gratuit.
    LISTING_FEE = 0,

    -- Anti-abus
    MAX_BOARDS_PER_PLAYER = 2,   -- tableaux physiques posés simultanément
    -- (une seule enchère live par tableau, garanti par la logique)

    -- Phase d'inscription (avant l'ouverture des mises)
    REG_DURATION = 30,     -- secondes pour s'inscrire
    MAX_PARTICIPANTS = 24, -- inscrits max affichés / autorisés

    -- Anti-snipe : une mise dans les N dernières secondes prolonge l'enchère
    ANTI_SNIPE_WINDOW = 12,
    ANTI_SNIPE_EXTEND = 12,

    -- Durée d'affichage du résultat sur le tableau après clôture (s)
    RESULT_DISPLAY = 9,

    -- Durées d'enchère sélectionnables par l'hôte
    Durations = {
        { label = "1 min",  secs = 60 },
        { label = "2 min",  secs = 120 },
        { label = "5 min",  secs = 300 },
        { label = "10 min", secs = 600 },
        { label = "30 min", secs = 1800 },
    },
}

-- États réseau (NetworkVar "State")
ARK_AUCTION.STATE_IDLE     = 0
ARK_AUCTION.STATE_LIVE     = 1
ARK_AUCTION.STATE_RESULT   = 2
ARK_AUCTION.STATE_REGISTER = 3   -- fenêtre d'inscription (avant les mises)

-- Titre affiché (celui de l'hôte, sinon défaut).
function ARK_AUCTION.DisplayTitle(title)
    if title and title ~= "" then return title end
    return "HÔTEL DES VENTES"
end

-- Assainit un titre saisi par l'hôte.
function ARK_AUCTION.SanitizeTitle(title)
    title = tostring(title or "")
    title = string.gsub(title, "[%c]", "")           -- pas de caractères de contrôle
    title = string.sub(title, 1, ARK_AUCTION.Config.TITLE_MAX_LEN or 28)
    return title
end

-- Largeur locale 3D2D du tableau, fonction du titre (déterministe, 2 realms).
function ARK_AUCTION.ComputeBoardWidth(title)
    local shown = ARK_AUCTION.DisplayTitle(title)
    local n = #shown
    local c = ARK_AUCTION.Config
    local w = (c.BOARD_WIDTH_BASE or 300) + n * (c.BOARD_WIDTH_PER_CHAR or 64)
    return math.Clamp(math.floor(w), c.BOARD_MIN_WIDTH or 900, c.BOARD_MAX_WIDTH or 2000)
end

-- Renvoie l'entrée de durée par index (1-based), avec fallback.
function ARK_AUCTION.GetDuration(idx)
    idx = tonumber(idx)
    local d = ARK_AUCTION.Config.Durations
    if idx and d[idx] then return d[idx] end
    return d[1]
end

-- Formatage prix "1 234 567" (repris de la convention HDV).
function ARK_AUCTION.FormatPrice(amount)
    local formatted = tostring(math.floor(tonumber(amount) or 0))
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1 %2")
        if k == 0 then break end
    end
    return formatted
end

-- Formatage compte à rebours "mm:ss" / "h:mm:ss".
function ARK_AUCTION.FormatClock(seconds)
    seconds = math.max(0, math.floor(tonumber(seconds) or 0))
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60
    if h > 0 then
        return string.format("%d:%02d:%02d", h, m, s)
    end
    return string.format("%02d:%02d", m, s)
end

