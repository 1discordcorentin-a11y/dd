-- oink.industries
-- lua source: addons/floridarp_laboratoire/lua/floridarp_laboratoire/config.lua
FloridaRPLabo = FloridaRPLabo or {}
FloridaRPLabo.Config = {
    Category = "Laboratoire clandestin",
    Class = "ent_floridarp_labo_station",
    Jobs = {
        {name="Gérant du laboratoire", command="frl_gerant", max=1, salary=0, vip=true},
        {name="Producteur du laboratoire", command="frl_producteur", max=10, salary=0, vip=false},
        {name="Revendeur du laboratoire", command="frl_revendeur", max=4, salary=0, vip=false},
    },
   VIPGroups = {vip=true, vipwhitelist=true, modo=true, moderator=true, admin=true, superadmin=true},
    -- Métiers pouvant effectuer une saisie RP du coffre sans crocheteur.
    PoliceCommands = {
        policemunicipale=true, policenationale=true, police=true, crs=true,
        bst=true, bac=true, bri=true, commissaire=true, responsablegeneral=true,
        eris=true, asvp=false,
    },
    PoliceNames = {
        ["police municipale"]=true, ["police nationale"]=true,
        ["crs"]=true, ["bst"]=true, ["brigade specialisee de terrain (bst)"]=true,
        ["brigade spécialisée de terrain (bst)"]=true,
        ["brigade anticriminalite (bac)"]=true, ["brigade anticriminalité (bac)"]=true,
        ["bri"]=true, ["brigade de recherche et d'intervention (bri)"]=true,
        ["commissaire"]=true, ["responsable general"]=true, ["responsable général"]=true,
        ["eris"]=true,
    },

    -- Uniquement économie et ressources FICTIVES de Garry's Mod.
    SupplyPack = 10,
    SupplyPackPrice = 50000,
    SupplyCapacity = 100,
    ProductCapacity = 60,
    Products = {
        [2] = {name="Cannabis RP", key="cannabis", cycle=75, sale=100000, producerPay=15000},
        [3] = {name="Méthamphétamine RP", key="meth", cycle=100, sale=150000, producerPay=20000},
    },
    -- Cargaison de 5 lots ; au moins 500 000 € versés AU COFFRE par envoi.
    CargoCapacity = 5,
    MinShipmentValue = 500000,
    ResellerCommissionPercent = 10, -- bonus séparé du montant versé au coffre
    SaleCooldown = 30,
    TreasuryCapacity = 1000000000,

    UseDistance = 165,
    WorkDistance = 600,
    MaxStations = 40,
    VaultRaidSeconds = 30,
    MinimumPoliceForRobbery = 4, -- comme le coffre de banque ; 0 pour les tests
    AlertPoliceOnRobbery = false, -- aucun signalement automatique à la police
    VaultRaidCooldown = 300,
    PoliceSeizureToWallet = true,
    LogTransactions = true,
}

