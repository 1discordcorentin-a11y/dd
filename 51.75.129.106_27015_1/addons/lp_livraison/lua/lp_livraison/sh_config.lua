-- oink.industries
-- lua source: addons/lp_livraison/lua/lp_livraison/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_livraison : configuration (partagée avec les joueurs : rien de secret ici).
    Valeurs de paie provisoires, calées sur l'échelle « travail légal ≈ 4 000 €/h » (à ajuster après la bêta).
---------------------------------------------------------------------------]]
LPLivraison.Config = {
    -- noms EXACTS des métiers DarkRP autorisés (jobs.lua)
    Metiers = { ["Livreur"] = true },

    -- sac « Liberty Eats » porté sur le dos (modèle du pack Workshop lp_livraison_contenu)
    -- Placement par rapport à l'os Spine2, calculé sur le modèle male_07 (citoyen HL2 et tenues dérivées).
    -- Réglage en jeu (client) : lp_livraison_sac x y z tangage lacet roulis ; la console affiche la ligne à recopier ici.
    Sac = {
        Modele = "models/lp_livraison/sac.mdl",
        Os = "ValveBiped.Bip01_Spine2",
        Pos = Vector(2.15, -2.7, 0),          -- 1.2.1 : remonté de 3,5 (vu en jeu : trop bas)
        Ang = Angle(-90, -179.16, 0),         -- 1.2.1 : tourné de 90° (vu en jeu : la poche était sur le côté droit)
        Echelle = 1,
        Distance = 3000,              -- u : au-delà, le sac n'est pas dessiné
        -- n° Workshop du pack « Liberty Paris - Livraison (sac Liberty Eats) » : envoyé à tous les joueurs à la connexion
        -- (sinon seuls ceux qui ont déjà le pack voient le sac). Exemple : Workshop = "3841234567"
        Workshop = "",
    },

    -- PNJ des restaurants (posés par le staff) : vus seulement par ces métiers (les autres ne les reçoivent pas et les traversent)
    VoirPnj = { ["Livreur"] = true, ["Staff en service"] = true },
    ModelePnj = "models/ecott/chefcitizen.mdl",
    ModelePnjSecours = "models/Humans/Group01/Male_07.mdl",

    -- commandes
    DistanceMin = 1200,               -- u : restaurant → adresse, au minimum
    DistanceMax = 9000,               -- u : on préfère une adresse à moins de cette distance du restaurant
    -- 1.3.0 (15/11) : adresses ALÉATOIRES : en plus des adresses posées par le staff, chaque porte d'entrée de la carte
    -- donnant sur la rue devient une adresse possible (calculé au démarrage, sv_adresses.lua).
    AdressesAuto = {
        Actif = true,
        Classes = { prop_door_rotating = true, func_door_rotating = true, func_door = true },
        Proprietes = true,      -- seulement les portes qu'on peut acheter (maisons, appartements, commerces) ; false = toutes
        Fusion = 160,           -- u : portes plus proches que ça = une seule adresse (portes doubles)
        Max = 900,              -- adresses automatiques au plus
        Recul = 46,             -- u : point de livraison devant la porte, côté rue
        Recentes = 15,          -- les N dernières adresses données (tous livreurs) ne reviennent pas tout de suite
    },
    RestosProches = 3,                -- commande prise au téléphone : restaurant tiré parmi les N plus proches du livreur
    Rayon = { Resto = 140, Adresse = 110 },   -- u : distance pour récupérer / livrer (à pied)
    Delai = { Base = 60, Vitesse = 350 },     -- s accordées : Base + distance totale / Vitesse
    Retard = 120,                     -- s après l'heure prévue : la commande expire (0 €)
    Paie = {
        Base = 60,                    -- €
        ParUnite = 0.01,              -- € par unité restaurant → adresse
        Max = 300,                    -- € (avant pourboire)
        BonusRapide = 0.20,           -- +20 % si livré en moins de 60 % du temps accordé
        PartRapide = 0.60,
        ChancePourboire = 0.5,
        Pourboire = { 10, 50 },       -- €
        PartRetard = 0.5,             -- livré en retard : 50 % de la paie, pas de bonus ni de pourboire
    },

    -- offres sur le téléphone : le livreur disponible sans commande en reçoit une, à accepter ou refuser dans l'appli
    Offres = {
        Duree = 25,                   -- s pour répondre
        Premiere = 8,                 -- s après la prise du métier
        ApresRefus = 15,              -- s avant l'offre suivante après un refus
        ApresIgnoree = 20,            -- s après une offre sans réponse
        Ignorees = 3,                 -- offres sans réponse d'affilée → mis en pause (à réactiver dans l'appli)
    },

    -- anti-abus
    ParHeure = 30,                    -- livraisons payées par heure glissante et par joueur
    VitesseMax = 1400,                -- u/s : restaurant → adresse plus vite que ça = refusé (téléportation, noclip)
    PauseAnnulation = 30,             -- s avant de reprendre une commande après une annulation
    PauseCommande = 3,                -- s entre deux commandes

    Couleurs = { Resto = { 232, 176, 52 }, Adresse = { 90, 220, 120 } },
    Sons = { Prise = "buttons/button14.wav", Recup = "buttons/button17.wav", Livre = "buttons/bell1.wav", Echec = "buttons/button10.wav" },
}

-- le joueur exerce-t-il un métier de livreur ?
function LPLivraison.EstLivreur(ply)
    if not IsValid(ply) then return false end
    return LPLivraison.Config.Metiers[team.GetName(ply:Team()) or ""] == true
end

function LPLivraison.VoitPnj(ply)
    if not IsValid(ply) then return false end
    return LPLivraison.Config.VoirPnj[team.GetName(ply:Team()) or ""] == true
end

function LPLivraison.Metres(u) return math.floor((u or 0) * 0.01905 + 0.5) end

