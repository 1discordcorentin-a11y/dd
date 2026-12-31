-- oink.industries
-- lua source: addons/lp_bijouterie/lua/lp_bijouterie/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_bijouterie : configuration (partagée). Montants PROVISOIRES.
---------------------------------------------------------------------------]]
LPBij.Config = {
    Metiers       = { "Citoyen", "Citoyen VIP" },   -- braqueurs (noms exacts, jobs.lua) — décision du 28/10
    PoliceMin     = 3,
    DelaiBraquages = 1800,     -- s entre deux braquages de la bijouterie (addon : 1800)
    DureeMax      = 360,       -- s avant que tout se remette en place (addon : 360)
    AlarmeCassee  = 60,        -- s de répit quand le braqueur casse une alarme (addon : 60)

    -- bijoux : sac de 30 kg. 1.0.7 (10/11, décision de l'utilisateur : « le risque le justifie ») :
    -- valeur au kg ≈ 830-1 000 € → sac plein ≈ 25 000 à 30 000 € (1.0.5 : 8 000 à 10 500 € ; 1.0.6 : 16 000 à 21 000 €)
    -- 1.0.8 (21/12, « monte le gain de la bijouterie ») : prix × 2 → valeur au kg ≈ 1 670-2 000 €, sac plein ≈ 50 000 à 60 000 €
    -- (gain réel = valeur × part négociée avec le receleur : à 60 %, ≈ 30 000 à 36 000 € par sac)
    Bijoux = {
        ["models/sterling/ajr_stand_watch.mdl"]    = { nom = "Montre",          prix = 2000, poids = 1 },
        ["models/sterling/ajr_stand_necklace.mdl"] = { nom = "Collier",         prix = 3400, poids = 2 },
        ["models/sterling/ajr_ringbox.mdl"]        = { nom = "Écrin de bague",  prix = 5000, poids = 3 },
    },
    -- armes qui cassent les vitrines (motifs Lua), en plus du marteau de l'addon
    Armes = { "tfa_[%w_]*" },

    -- receleur (PNJ de l'addon, positions posées avec son outil)
    Numero      = "0947315268",          -- préfixe 09 : jamais attribué à un joueur
    NomContact  = "Receleur de bijoux",
    Attente     = 120,                   -- s pendant lesquelles le receleur attend (addon : 120)
    DelaiAppel  = 360,                   -- s entre deux venues du receleur (addon : 360)
    PartMin     = 10, PartMax = 100,     -- part demandée par le braqueur (négociation de l'addon)
    PrimePolice = 0,                     -- part de la valeur d'un sac saisi versée au policier (0 = rien ; l'addon visait 10 %)
    Distance    = 150,                   -- distance max pour ramasser un bijou, prendre un sac, parler au receleur
}

