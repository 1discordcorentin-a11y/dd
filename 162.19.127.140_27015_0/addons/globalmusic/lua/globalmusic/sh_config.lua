-- oink.industries
-- lua source: addons/globalmusic/lua/globalmusic/sh_config.lua
-- =====================================================================
--  GlobalMusic - CONFIGURATION
--  Tu peux modifier librement ce fichier.
-- =====================================================================

GlobalMusic.Config = {
    -- Groupes autorisés à ouvrir le menu et à lancer/arrêter la musique
    -- (compatible ULX, SAM, ServerGuard, sAdmin... via GetUserGroup)
    AllowedGroups = {
        ["superadmin"] = true,
        ["admin"]      = true,
    },

    -- Commandes chat pour ouvrir le menu (avec ! ou /)
    MenuChatCommands = { "music", "musique", "radio" },

    -- Commandes chat rapides pour couper la musique (admins uniquement)
    StopChatCommands = { "stopmusic", "stopmusique" },

    -- Commande console pour ouvrir le menu (ex: bind F6 "globalmusic_menu")
    MenuConsoleCommand = "globalmusic_menu",

    -- Volume global par défaut (0 à 1)
    DefaultVolume = 0.5,

    -- Délai minimum (en secondes) entre deux lancements de musique
    Cooldown = 3,

    -- Annoncer dans le chat qui a lancé une musique
    AnnounceInChat = true,

    -- Afficher le petit "En cours de lecture" en haut de l'écran
    ShowNowPlayingHUD = true,

    -- Nombre d'URLs gardées dans l'historique du panneau
    HistorySize = 15,
}

