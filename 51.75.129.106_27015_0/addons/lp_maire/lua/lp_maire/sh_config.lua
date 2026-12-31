-- oink.industries
-- lua source: addons/lp_maire/lua/lp_maire/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_maire : réglages (partagés) — 28/10/2026
    Montants de base PROVISOIRES ; le plafond du maire est multiplié par l'indice économique du vendeur d'armes.
---------------------------------------------------------------------------]]
LPMaire.Config = {
    ---------------------------------------------------------------- métiers (noms EXACTS de jobs.lua)
    MetierMaire = "Maire",
    MetierGarde = "Garde du maire",

    ---------------------------------------------------------------- trésor de la ville
    TresorDepart    = 5000,     -- premier démarrage seulement (ensuite : valeur enregistrée en base)
    TresorMaxDepart = 25000,
    Sauvegarde      = 30,       -- s entre deux enregistrements du trésor (s'il a changé)

    ---------------------------------------------------------------- pouvoirs du maire
    PlafondHeure = 3000,        -- 1.0.6 (07/11) : 5 000 → 3 000 ;       -- € que le maire peut prendre pour lui par heure (glissante) × indice économique
    Confirmation = 20,          -- s pour refaire un retrait au-delà du plafond (= passer en dictature)
    ImpotMax     = 50,          -- % maximum par métier (décision du 28/10)
    Primes       = { 100, 3000 },  -- prime à un policier : minimum, maximum (pris dans le trésor)
    PrimeDelai   = 120,         -- s entre deux primes
    RenvoiPolice = false,       -- le maire ne peut pas renvoyer un policier (métiers sous whitelist / carrière)
    SansImpot    = { ["Staff en service"] = true, ["Maire"] = true },

    ---------------------------------------------------------------- braquage du coffre de la mairie
    Braquage = {
        Metiers   = { ["Citoyen"] = true, ["Citoyen VIP"] = true },   -- comme le braquage de banque
        PoliceMin = 4,
        Duree     = 40,         -- s de E maintenu pour forcer le coffre
        Portee    = 120,        -- u entre le braqueur et le coffre
        Part      = 0.30,       -- part du trésor que les braqueurs peuvent emporter
        Fenetre   = 180,        -- s pendant lesquelles le coffre reste ouvert aux braqueurs
        Delai     = 7200,       -- s entre deux braquages du coffre
        TresorMin = 2000,       -- en dessous, le coffre ne vaut pas le risque
    },

    ---------------------------------------------------------------- élections (DLC)
    Elections = {
        Inscriptions = 180,     -- s (45 d'origine)
        Vote         = 120,     -- s (45 d'origine)
        Prix         = 2000,    -- € pour se présenter (500 d'origine)
        MaxCandidats = 5,
        Delai        = 10,      -- s après la fin d'un mandat avant l'ouverture automatique des inscriptions
        Interdits    = { ["Staff en service"] = true },
        -- partis fictifs (aucun parti réel)
        Partis = {
            { name = "Sans étiquette",       color = Color(110, 112, 120) },
            { name = "Renouveau parisien",   color = Color(41, 128, 185) },
            { name = "Union citoyenne",      color = Color(192, 57, 43) },
            { name = "Paris écologie",       color = Color(39, 174, 96) },
            { name = "Ordre et sécurité",    color = Color(44, 62, 80) },
        },
    },

    ---------------------------------------------------------------- améliorations (achetées avec le trésor)
    -- remplacent celles d'origine (AR2, lance-roquettes, gilet 200, 150 PV : incompatibles avec la dotation police)
    Pompiers = { ["Sapeur Pompier Professionnel WL"] = true, ["Chef Sapeur Pompier WL"] = true, ["Sapeur Pompier Volontaire"] = true },   -- 1.0.5 : volontaires
}

