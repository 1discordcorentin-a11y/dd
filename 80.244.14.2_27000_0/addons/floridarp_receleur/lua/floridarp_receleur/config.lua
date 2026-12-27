-- oink.industries
-- lua source: addons/floridarp_receleur/lua/floridarp_receleur/config.lua
FloridaRPReceleur = FloridaRPReceleur or {}

FloridaRPReceleur.Config = {
    JobCommand = "voleur",

    DefaultPrice = 0,

    ModelPrices = {
        -- Citroen
        ["models/tdmcars/cit_2cv.mdl"] = 3000,
        ["models/tdmcars/citroen_c1.mdl"] = 5000,

        -- Renault
        ["models/azok30/renault_megane_4_sedan.mdl"] = 10000,

        -- Peugeot
        ["models/crsk_autos/peugeot/508_2011.mdl"] = 7500,

        -- Dacia
        ["models/lonewolfie/dacia_duster.mdl"] = 5000,

        -- Audi
        ["models/tdmcars/s5.mdl"] = 20000,
        ["models/tdmcars/audi_r8_plus.mdl"] = 30000,
        ["models/crsk_autos/audi/rs6_avant_2016.mdl"] = 50000,
        ["models/crsk_autos/audi/rs6_avant_2016_black.mdl"] = 60000,

        -- BMW
        ["models/dannio/x3.mdl"] = 25000,

        -- Mercedes
        ["models/lonewolfie/merc_sprinter_boxtruck.mdl"] = 10000,
        ["models/tdmcars/mercedes_c32.mdl"] = 15000,
        ["models/tdmcars/mer_slr.mdl"] = 175000,

        -- Ford
        ["models/tdmcars/for_f100.mdl"] = 6000,
        ["models/tdmcars/ford_coupe_40.mdl"] = 5000,
        ["models/tdmcars/for_mustanggt.mdl"] = 25000,
        ["models/tdmcars/for_raptor.mdl"] = 30000,

        -- Toyota
        ["models/tdmcars/toy_mr2gt.mdl"] = 100000,
        ["models/tdmcars/supra.mdl"] = 70000,

        -- Voitures de luxe
        ["models/crsk_autos/aston_martin/db11_2017.mdl"] = 100000,
        ["models/crsk_autos/apollo/intensa_emozione.mdl"] = 200000,
        ["models/crsk_autos/w_motors/fenyr_supersport.mdl"] = 225000,

        -- Moto
        ["models/azok30/victor_moto.mdl"] = 5000,
    },

    UseDistance = 150,
    VehicleDistance = 550,
    TheftLifetime = 1800,
    OfferLifetime = 20,
    ThiefCooldown = 300,
    OwnerCooldown = 600,

    UseCPPIFallback = true,

    VehicleClasses = {
        ["prop_vehicle_jeep"] = true,
        ["prop_vehicle_jeep_old"] = true,
    },

    BlockedModels = {},

    NPCModel = "models/Humans/Group03/male_07.mdl",
    NotifyOwner = true,
    LogSales = true,
}
