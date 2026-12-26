-- oink.industries
-- lua source: addons/lbdh_boutique/lua/autorun/lbdh_boutique_loader.lua
--[[---------------------------------------------------------------------------
    LBDH - Boutique Tebex in-game
    Chargeur principal.

    Affiche le catalogue de la boutique Tebex directement en jeu, avec les
    composants de LimuleLib v3. Le serveur interroge l'API Headless de Tebex
    (https://headless.tebex.io) toutes les X minutes avec le TOKEN PUBLIC de la
    boutique, met le catalogue en cache et le réplique aux clients.

    Le paiement ne se fait JAMAIS dans GMod : le bouton "Acheter" ouvre la page
    du pack dans l'overlay Steam, où Tebex gère l'auth et le paiement.

    Ordre de chargement (sh_config d'abord : il définit LBDH_BOUTIQUE.Config,
    lu au scope des autres fichiers) :

        sh_config.lua    Configuration (token public, URL, timers, popup au spawn)
        sv_tebex.lua     Appel HTTP à l'API Headless, parsing, cache, réplication
        sv_boutique.lua  Notifications, popup au spawn, commande !boutique
        sv_annonces.lua  Annonce des achats de grade dans le chat
        cl_images.lua    Téléchargement + cache des visuels de packs
        cl_commun.lua    Outils des écrans : lib v3 prête ?, notifications, dessin, Échap
        cl_fenetres.lua  Fenêtres « Avantages » et « Finaliser l'achat »
        cl_menu.lua      La page de la boutique (vitrine, catégories, cartes)
        cl_etiquette.lua Étiquette au-dessus du PNJ
        cl_annonces.lua  Annonce des achats de grade dans le chat

    10/11 : l'addon n'appelle plus LimuleLib v2. Il n'en garde qu'une chose :
    StreamNet (ChrononLabsStreamNet), livré dans le dossier limulelibv2, qui
    porte le catalogue du serveur aux clients (plus de 64 Ko possibles, joueurs
    arrivés plus tard servis). L'interface, elle, demande LimuleLib v3 au moment
    d'ouvrir ; sans elle, la commande répond dans le chat.

    IMPORTANT — pourquoi PAS le hook "Initialize" :
    le dossier lbdh_boutique trie AVANT "limulelibv2" dans l'ordre alphabétique
    des addons : au scope autorun, StreamNet n'existe pas encore. On ne peut
    donc pas charger tout de suite.

    On ne peut pas non plus différer au hook "Initialize" : les AddCSLuaFile qui
    y sont appelés ne sont PAS inscrits de façon fiable dans la liste des fichiers
    envoyés au client → le client ne reçoit jamais cl_menu.lua, son include échoue
    en silence, et ni la commande !boutique ni le net.Receive du PNJ ne
    s'enregistrent (le serveur, lui, include directement, d'où un serveur OK mais
    un client muet).

    Le bon pattern (identique à limule_kits, qui marche) : charger dès que
    StreamNet est là — immédiatement s'il l'est déjà, sinon au hook
    "LimuleLib.Ready" émis EN FIN d'autorun de limulelibv2 (donc toujours
    pendant la phase de chargement des fichiers, quand AddCSLuaFile est valide).
-----------------------------------------------------------------------------]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}

local BASE = "lbdh_boutique/"
local CLIENT_FILES = {
    "sh_config.lua",
    "cl_images.lua",
    "cl_commun.lua",
    "cl_fenetres.lua",
    "cl_menu.lua",
    "cl_etiquette.lua",
    "cl_annonces.lua",
}

local charge = false

local function StreamNetPret()
    return istable(ChrononLabsStreamNet)
end

local function Load()
    if charge then return end

    if not StreamNetPret() then
        ErrorNoHalt("[LBDH Boutique] StreamNet (dossier limulelibv2) introuvable — addon non chargé.\n")
        return
    end
    charge = true

    if SERVER then
        for _, fichier in ipairs(CLIENT_FILES) do AddCSLuaFile(BASE .. fichier) end

        include(BASE .. "sh_config.lua")
        include(BASE .. "sv_tebex.lua")
        include(BASE .. "sv_boutique.lua")
        include(BASE .. "sv_annonces.lua")

        print("[LBDH Boutique] Addon chargé (serveur).")
    else
        for _, fichier in ipairs(CLIENT_FILES) do include(BASE .. fichier) end

        print("[LBDH Boutique] Addon chargé (client).")
    end
end

-- Charge dès que StreamNet est là. S'il l'est déjà (cet addon a trié après
-- limulelibv2), on charge tout de suite ; sinon on attend son signal de fin d'autorun.
if StreamNetPret() then
    Load()
else
    hook.Add("LimuleLib.Ready", "LBDH_Boutique_Load", Load)
end

-- StreamNet n'est jamais arrivé (limulelibv2 retiré ou en erreur) : le dire en
-- console au lieu de rester muet.
hook.Add("Initialize", "LBDH_Boutique_Verif", function()
    if not charge then
        ErrorNoHalt("[LBDH Boutique] StreamNet (dossier limulelibv2) introuvable — addon non chargé.\n")
    end
end)

