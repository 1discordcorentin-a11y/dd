-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/sh_config.lua
--[[ LBDH Boutique — configuration.
     Le seul fichier à éditer pour brancher la boutique. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}

LBDH_BOUTIQUE.Config = {
    -- ------------------------------------------------------------------
    -- À REMPLIR (voir README.md)
    -- ------------------------------------------------------------------

    -- Token PUBLIC de la boutique (panel Tebex → Webstore → API Keys → Public Token).
    -- Ce n'est PAS une clé secrète : il est déjà exposé sur les pages de ta boutique
    -- et ne donne accès qu'à la lecture du catalogue. Ne mets JAMAIS la clé privée ici,
    -- elle partirait au client.
    PublicToken = "13o2n-33cc5c26353cc89dbff4ac3b721edb6bddb1e732",

    -- URL publique de la boutique, sans slash final.
    -- Sert à construire les liens d'achat : <StoreURL>/package/<id>
    StoreURL = "https://la-bataille-des-haies.tebex.io",

    -- ------------------------------------------------------------------
    -- Comportement
    -- ------------------------------------------------------------------

    -- Intervalle de rafraîchissement du catalogue, en secondes.
    -- 600 = 10 min. Inutile de descendre plus bas : le catalogue bouge rarement.
    RefreshInterval = 600,

    -- Ouvrir le menu automatiquement au premier spawn du joueur.
    -- Une seule fois par session : les respawns suivants n'ouvrent rien.
    -- Désactivé : la boutique ne s'ouvre plus qu'avec !boutique ou via le PNJ.
    OpenOnSpawn = false,

    -- Délai avant l'ouverture auto, en secondes. Laisse au joueur le temps de charger.
    OpenOnSpawnDelay = 8,

    -- Ne pas ouvrir la popup auto pour un joueur revenu depuis moins de X secondes
    -- (évite de la relancer après un simple crash / reconnexion).
    OpenOnSpawnCooldown = 3600,

    -- Couleur d'accent du menu. Par défaut : le doré LimuleLib.
    Accent = Color(210, 160, 50),

    -- Titre affiché en haut du menu et sur le PNJ.
    Title = "Boutique",

    -- Pack mis en avant dans la vitrine du menu (08/11) : un bout de son nom sur Tebex, sans tenir compte
    -- de la casse. Vide ou introuvable : le pack le plus cher du catalogue prend la vitrine.
    PackVedette = "Premium · 1 mois",

    -- ------------------------------------------------------------------
    -- Visuels (posings)
    -- ------------------------------------------------------------------
    -- Les images sont téléchargées par le client au moment d'ouvrir le menu, par
    -- le même chemin que les visuels de packs (cl_images.lua) : PAS de FastDL à
    -- configurer, rien à mettre dans le content pack. Il suffit d'une URL publique.
    --
    -- ⚠️ PNG ou JPG uniquement — GMod ne sait afficher ni WebP, ni GIF, ni SVG.
    --    Une URL invalide n'est pas une erreur : l'élément est simplement omis.
    --
    -- Où héberger : le plus simple est d'uploader le posing sur Tebex (panel →
    -- une image de pack) et de copier l'URL du CDN. N'importe quel hébergeur
    -- direct fait l'affaire, tant que le lien pointe sur le fichier lui-même.

    --[[ Posings du bandeau d'en-tête. Liste vide = pas de bandeau, le menu garde
         sa disposition sans en-tête. Plusieurs entrées = fondu enchaîné entre
         elles ; en ajouter une est une ligne, rien d'autre à toucher.

         `focusY` choisit la bande gardée au recadrage : 0 = le haut de l'image,
         0.5 = le centre, 1 = le bas. Il est PAR IMAGE parce que le bandeau fait
         environ 4,5:1 — une capture 16:9 y perd les deux tiers de sa hauteur, et
         la bonne bande n'est pas au même endroit selon le posing. Le réglage se
         voit tout de suite en jeu : ajuste de 0.05 en 0.05.

         ⚠️ Le `imw`/`imh` des URL Steam est volontairement à 1400, pas à 5000.
         Le bandeau fait ~1050 px de large en 1080p et ~1400 en 1440p : réduire
         une image de 1920 px à cette taille hachure les dégradés lisses (le ciel
         sort en alternance ligne à ligne). Le CDN, lui, redimensionne proprement.
         Bonus, l'image pèse 136 Ko au lieu de 232. Garde 1400 si tu changes de
         posing — inutile de monter plus haut. ]]
    Banners = {
        -- Silhouettes sur ciel dégradé — 0.36 garde les casques et un peu de ciel.
        {
            url = "https://images.steamusercontent.com/ugc/18176299063324770896/6F58E72CF3770CF6F40206A353F6244C24B8F742/?imw=1400&imh=1400&ima=fit&impolicy=Letterbox&imcolor=%23000000&letterbox=false",
            focusY = 0.36,
        },
        -- Escouade en position — 0.30, plus bas ça décapite les tireurs debout.
        {
            url = "https://images.steamusercontent.com/ugc/12737256683028496175/46ABE5E0D3745F7A610B5A8006CFEDB3CE8D10CB/?imw=1400&imh=1400&ima=fit&impolicy=Letterbox&imcolor=%23000000&letterbox=false",
            focusY = 0.30,
        },
    },

    -- Secondes d'affichage de chaque posing avant le fondu vers le suivant.
    BannerCycle = 9,

    -- Texte posé sur le bandeau (ignoré si Banners est vide).
    BannerTitle    = "La Bataille des Haies",
    BannerSubtitle = "Soutiens le serveur et rejoins les rangs",

    -- Visuel de repli pour les packs qui n'ont pas d'image sur Tebex.
    -- Vide = le cartouche doré. Aujourd'hui tous tes packs ont un visuel, donc
    -- ce repli ne se déclenche jamais — il sert de filet si tu en ajoutes un
    -- sans image.
    FallbackImageURL = "",

    -- ------------------------------------------------------------------
    -- Annonce des achats de grade dans le chat de tous les joueurs
    -- ------------------------------------------------------------------
    --[[ Tebex lance, à l'achat d'un grade (pas au renouvellement) :
             lbdh_boutique_annonce {steamid} <pack>
         <pack> = une clé de AnnoncePacks ci-dessous. Si l'acheteur n'est pas
         en jeu, l'annonce attend sa prochaine connexion (data/lbdh_boutique_
         annonces.json), pour qu'elle tombe quand il est là. ]]
    AnnonceActive = true,

    -- Libellé et couleur des badges du TAB (ww2_scoreboard, CFG.SubRanks).
    AnnoncePacks = {
        essential_7j  = { grade = "ESSENTIAL", duree = "7 jours",   col = Color(198, 205, 215) },
        premium_24h   = { grade = "PREMIUM",   duree = "24 heures", col = Color(255, 205, 70) },
        premium_mois  = { grade = "PREMIUM",   duree = "1 mois",    col = Color(255, 205, 70) },
        platinum_mois = { grade = "PLATINUM",  duree = "1 mois",    col = Color(140, 225, 245) },
    },

    -- Une annonce en attente plus vieille que ça est abandonnée (secondes).
    AnnonceAttenteMax = 30 * 24 * 3600,

    -- Délai après l'arrivée du joueur avant l'annonce en attente (secondes) :
    -- laisse le temps au chargement, sinon il ne verrait pas sa propre annonce.
    AnnonceDelaiConnexion = 20,
}

