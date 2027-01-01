-- oink.industries
-- lua source: addons/lp_votes/lua/lp_votes/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_votes : configuration (partagée avec les joueurs : rien de secret ici).
    Le jeton Top-Serveurs n'est PAS ici : il est dans lua/lp_votes/sv_jeton.lua (serveur seulement).
---------------------------------------------------------------------------]]
LPVotes.Config = {
    PointsParVote = 1,     -- 11/11 : un vote = un point (prix du catalogue divisés par 10)

    -- page publique de vote du serveur (ouverte par le bouton « Voter »)
    URLVote = "https://top-serveurs.net/garrys-mod/vote/liberty-paris-rp-semi-serious",

    -- délai minimal entre deux votes comptés pour un même compte Steam (Top-Serveurs : un vote toutes les 2 h)
    Intervalle = 2 * 3600,

    Verification = {
        ApresArrivee = 20,        -- s après l'arrivée du joueur : première vérification
        Periode      = 5 * 60,    -- s entre deux vérifications automatiques d'un même joueur
        Cadence      = 3,         -- s entre deux requêtes (une seule à la fois, pour étaler la charge)
        ApresClic    = { 45, 120, 240 },   -- s après le clic sur « Voter » : vérifications rapprochées
    },

    -- annonce dans le chat quand quelqu'un vote (pseudo Steam, jamais le nom RP)
    Annonce = true,

    -- fenêtre ouverte automatiquement à l'arrivée (une fois en jeu, aucun autre menu ouvert)
    OuvrirArrivee = true,

    -- métiers qui ne peuvent pas acheter d'armes (noms de commande DarkRP, ex. "police"), vide = personne
    ArmesInterditesMetiers = {},

    --[[ Catalogue. Champs :
        type = "argent" (montant) | "arme" (classe) | "entite" (classe posée aux pieds du joueur)
        prix = points ; nom ; desc ; section = titre de la rubrique dans la fenêtre
        L'ordre compte : c'est le numéro envoyé par le client (ne pas réordonner pendant que le serveur tourne). ]]
    --[[ Catalogue. Champs :
        type = "argent" (montant) | "arme" (classe) | "entite" (classe posée aux pieds du joueur)
        prix = points ; nom ; desc ; section = rubrique de la fenêtre (dans l'ordre d'apparition)
        icone (facultatif) = "pistolet" | "pm" | "fusil" | "gilet" | "gilet_lourd" (sinon choisie selon la rubrique)
        L'ordre compte : c'est le numéro envoyé par le client (ne pas réordonner pendant que le serveur tourne). ]]
    Catalogue = {
        -- 24/11 (1.5.3) : armes baissées d'environ 45 % (« trop élevé ») ; argent et gilets inchangés
        -- 13/11 (1.5.1) : prix en points relevés d'environ 80-90 % au total (deux hausses demandées) (montants et articles inchangés)
        { section = "Argent", type = "argent", montant = 1000,  prix = 3,  nom = "1 000 €",  desc = "Versés en liquide." },
        { section = "Argent", type = "argent", montant = 5000,  prix = 7,  nom = "5 000 €",  desc = "Versés en liquide." },
        { section = "Argent", type = "argent", montant = 15000, prix = 15, nom = "15 000 €", desc = "Versés en liquide." },

        -- entités de lp_inventaire : E pour l'enfiler, ou à ranger dans le sac
        { section = "Gilets pare-balles", type = "entite", classe = "lp_gilet_moyen", prix = 8,  nom = "Gilet moyen", desc = "50 de protection · posé à tes pieds", },
        { section = "Gilets pare-balles", type = "entite", classe = "lp_gilet_lourd", prix = 13, nom = "Gilet lourd", desc = "100 de protection · posé à tes pieds", },

        { section = "Pistolets", type = "arme", classe = "fas2_glock20",       prix = 8, nom = "Glock 20",     desc = "Pistolet semi-automatique" },
        { section = "Pistolets", type = "arme", classe = "fas2_m1911",         prix = 8, nom = "M1911",        desc = "Pistolet semi-automatique" },
        { section = "Pistolets", type = "arme", classe = "fas2_ots33",         prix = 11, nom = "OTs-33 Pernach", desc = "Pistolet semi-automatique" },
        { section = "Pistolets", type = "arme", classe = "fas2_deagle",        prix = 15, nom = "Desert Eagle", desc = "Gros calibre" },

        { section = "Pistolets-mitrailleurs", type = "arme", classe = "fas2_uzi",     prix = 25, nom = "Uzi", desc = "Tir automatique" },
        { section = "Pistolets-mitrailleurs", type = "arme", classe = "fas2_mac11",   prix = 28, nom = "M11A1",    desc = "Tir automatique" },

        { section = "Fusils d'assaut", type = "arme", classe = "fas2_ak47",    prix = 55, nom = "AK-47",  desc = "Fusil d'assaut" },
        { section = "Fusils d'assaut", type = "arme", classe = "fas2_ak12",    prix = 70, nom = "AK-12",  desc = "Fusil d'assaut" },
    },

    -- API Top-Serveurs (documentation officielle 1.0.4, fournie le 11/11) : « claim » réclame un vote fait dans les 2 dernières
    -- heures ; réponse { claimed = 0 introuvable | 1 réclamé maintenant | 2 déjà réclamé }. Un vote n'est réclamable qu'une fois.
    -- Essais par SteamID64, puis par pseudo Steam prérempli dans le lien de vote.
    -- Repères : {jeton} {steam64} {steam32} {ip} {pseudo}
    API = {
        Methodes = {
            { nom = "Steam",  url = "https://api.top-serveurs.net/v1/votes/claim-steam?server_token={jeton}&steam_id={steam64}" },
            { nom = "pseudo", url = "https://api.top-serveurs.net/v1/votes/claim-username?server_token={jeton}&playername={pseudo}" },
        },
        Delai = 10,               -- s avant d'abandonner une requête
    },

    Couleurs = {
        Fond    = Color(11, 20, 40),
        Panneau = Color(19, 30, 54),
        Carte   = Color(27, 41, 66),
        Survol  = Color(27, 41, 66),
        Ivoire  = Color(243, 239, 227),
        Gris    = Color(155, 164, 185),
        Or      = Color(198, 163, 94),
        Vert    = Color(92, 186, 128),
        Rouge   = Color(214, 92, 84),
    },
}

-- Même encodage pour le lien de vote et la vérification côté serveur.
function LPVotes.Encoder(t)
    return (string.gsub(tostring(t or ""), "[^a-zA-Z0-9%-%._~]", function(ch)
        return string.format("%%%02X", string.byte(ch))
    end))
end

