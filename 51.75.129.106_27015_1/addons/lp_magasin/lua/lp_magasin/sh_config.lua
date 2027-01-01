-- oink.industries
-- lua source: addons/lp_magasin/lua/lp_magasin/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_magasin : configuration (partagée). Prix et montants PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPMagasin.Config = {
    Nom        = "Supérette",                              -- nom par défaut d'un PNJ (lp_magasin_poser [nom])
    Sous       = "Vendeur général",
    Modele     = "models/Humans/Group01/male_07.mdl",      -- citoyen de HL2 : a les animations de peur
    Distance   = 160,       -- E / achat : distance maximale au vendeur
    DelaiAchat = 0.6,       -- s entre deux achats
    Carte      = true,      -- paiement par carte (lp_economie, Blue's ATM)

    Rubriques = {
        { id = "outils", nom = "Outils" },
        { id = "melee",  nom = "Mêlée" },
        { id = "special", nom = "Spécial" },
    },
    -- { classe (arme), nom affiché (nil = nom de l'arme), prix, rubrique, description, [serflex = true], [modele = "…mdl" pour l'aperçu],
    --   [delai = secondes entre deux achats de cet article par un même joueur] }
    Catalogue = {
        { "lp_jerrican",        "Jerrican (20 L, vide)",  60,   "outils",  "Se remplit à la pompe, se vide dans un réservoir." },
        { "lp_kit_crevaison",   "Kit anti-crevaison",     250,  "outils",  "Répare une roue crevée, véhicule à l'arrêt." },
        { "jewelry_robbery_hammer",       "Marteau",                 250, "outils", "Un bon vieux marteau." },          -- 1.0.1 (lp_bijouterie)
        { "advancedrobbery_robbery_bag",  "Sac de sport (30 kg)",    400, "outils", "Grand sac à dos à porter sur soi." },
        { "tfa_nmrih_wrench",   "Clé à molette",          120,  "melee",   "Outil lourd, utile en dernier recours." },
        { "tfa_nmrih_bat",      "Batte de baseball",      150,  "melee",   "Pour le sport. Officiellement." },
        { "tfa_nmrih_spade",    "Pelle",                  150,  "melee",   "Jardinage et chantiers." },
        { "tfa_nmrih_bcd",      nil,                      150,  "melee",   "Arme de mêlée." },
        { "tfa_nmrih_crowbar",  "Pied-de-biche",          200,  "melee",   "Ouvre les caisses récalcitrantes." },
        { "tfa_nmrih_kknife",   "Couteau de cuisine",     200,  "melee",   "Lame de cuisine." },
        { "tfa_nmrih_cleaver",  "Couperet",               250,  "melee",   "Lame lourde de boucher." },
        { "tfa_nmrih_hatchet",  "Hachette",               300,  "melee",   "Petite hache à une main." },
        { "tfa_nmrih_machete",  "Machette",               400,  "melee",   "Longue lame." },
        { "tfa_nmrih_asaw",     "Scie à disque",          1200, "melee",   "Scie thermique à disque abrasif." },
        { "tfa_nmrih_chainsaw", "Tronçonneuse",           1500, "melee",   "Bruyante, et efficace." },
        { "lp_serflex",         "Serflex (lot de 3)",     300,  "special", "Liens de serrage : attacher les poignets.", serflex = true },
        -- 1.0.9 (28/12) : 800 → 1 500 € et un achat toutes les 5 min par joueur (les mortiers étaient achetés en rafale)
        { "lp_chandelle",       "Mortier d'artifice",     1500, "special", "15 comètes tirées une à une. Bruyant : la police n'aime pas.", delai = 300 },   -- 1.0.2 (lp_artifice)
        { "weapon_zspray_picker", "Bombe de peinture",    150,  "special", "Toutes les couleurs (touche C pour choisir). Clic droit : chiffon. Les tags s'effacent au bout de 5 min.",
            modele = "models/props/graffiti-swep-1.mdl" },   -- 1.0.6 / 1.0.7 : bombe à couleur choisie (addon Workshop 3840542346, encadré par lp_spray)
        -- 1.0.8 (06/12) : paquet de 20 cigarettes (lp_cigarettes) ; prix lu dans sa configuration
        { "lp_cigarettes", "Paquet de cigarettes", (LPCig and LPCig.Config and LPCig.Config.Prix) or 150, "special",
            "20 cigarettes et un briquet. Clic droit : en offrir une.", cigarettes = true, modele = "models/customhq/cig_w.mdl" },
        -- 1.0.3 : les tickets à gratter (lp_grattage) sont ajoutés en fin de liste, rubrique « Jeux » (voir plus bas)
    },

    -- caisse de chaque magasin (en mémoire, remise à Depart au redémarrage) : le butin d'un braquage
    Caisse = {
        -- 1.0.5 (21/11) : butin ≈ 10 000 € (avant 3 000) ; vidée par un braquage, pleine à nouveau en 20 min (= DelaiMagasin)
        Depart  = 10000,    -- au démarrage du serveur
        Recharge = 2500,    -- € ajoutés toutes les Intervalle s…
        Intervalle = 300,
        Plafond = 10000,    -- … jusqu'à ce plafond
        PartVentes = 0.10,  -- part de chaque vente versée dans la caisse (plafond respecté)
    },

    Braquage = {
        Metiers   = { ["Citoyen"] = true, ["Citoyen VIP"] = true },   -- noms exacts (jobs.lua) — décision du 28/10
        PoliceMin = 2,          -- agents en service (lp_police)
        Duree     = 60,         -- s à tenir
        Rayon     = 450,        -- le braqueur doit rester à moins de ~8,5 m du vendeur
        Minimum   = 300,        -- caisse minimale pour qu'un braquage vaille le coup
        DelaiMagasin = 1200,    -- s : un magasin ne peut plus être braqué pendant ce délai (après réussite ou échec)
        DelaiBraqueur = 1800,   -- s entre deux braquages d'un même joueur
        Confirmation = 6,       -- s pour confirmer (2ᵉ appui sur E)
        Alarme    = "ambient/alarms/alarm1.wav",
        SacModele = "models/freeman/money_sack.mdl",              -- contenu Workshop 915891086 (déclaré par l'addon)
        SacSecours = "models/props_junk/garbage_bag001a.mdl",    -- si le modèle ci-dessus est absent
        SacDuree  = 600,        -- s : un sac non ramassé retourne dans la caisse
    },
}

-- 1.0.3 : tickets à gratter de lp_grattage (chargé avant lp_magasin : ordre alphabétique), rubrique « Jeux ».
-- Nom et prix viennent de la configuration de lp_grattage (une seule source). Sans lp_grattage : rien n'est ajouté.
if LPGrattage and LPGrattage.Config and LPGrattage.Config.Tickets then
    local cfgM = LPMagasin.Config
    cfgM.Rubriques[#cfgM.Rubriques + 1] = { id = "jeux", nom = "Jeux" }
    for _, t in ipairs(LPGrattage.Config.Tickets) do
        cfgM.Catalogue[#cfgM.Catalogue + 1] = { "lp_grattage_" .. t.id, t.nom, t.prix, "jeux", t.accroche, ticket = t.id }
    end
end

