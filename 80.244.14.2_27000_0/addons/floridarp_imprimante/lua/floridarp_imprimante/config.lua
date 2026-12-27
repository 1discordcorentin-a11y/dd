-- oink.industries
-- lua source: addons/floridarp_imprimante/lua/floridarp_imprimante/config.lua
FloridaRPBankPrinter = FloridaRPBankPrinter or {}
FloridaRPBankPrinter.Config = {
    -- Métier autorisé : nom exact ou commande DarkRP (insensible à la casse).
    JobNames = { ["habitant"] = true },
    JobCommands = { ["habitant"] = true },
    Name = "Imprimante bancaire",
    Category = "Imprimantes Florida RP",
    EntityClass = "ent_floridarp_bankprinter",

    -- Économie RP, entièrement modifiable.
    PurchasePrice = 12000,
    MaxPrinters = 1,
    CashPerCycle = 500,
    CycleSeconds = 45,
    StorageCapacity = 15000,

    -- Unités fictives de consommables, chaque cycle consomme une unité.
    PaperCapacity = 25,
    InkCapacity = 40,
    BatteryCapacity = 30,
    PaperCost = 750,
    InkCost = 1000,
    BatteryCost = 600,

    -- Entretien, température et durée de maintenance.
    WearPerCycle = 2,
    MaintenanceCost = 1200,
    ServiceSeconds = 5,
    JamChance = 0.02,
    AmbientTemperature = 25,
    HeatPerCycle = 10,
    OverheatLimit = 85,
    ResumeTemperature = 45,
    CoolingPerSecond = 2,

    MaxHealth = 200,
    UseDistance = 150,
    -- Pour éviter la production hors ligne, l'imprimante est retirée à la déconnexion.
    PauseWhenOwnerDead = true,
    PauseWhenOwnerArrested = true,
    -- L'apparence en jeu est créée par le rendu 3D original de l'addon.
    -- Ce modèle HL2 sert à la miniature standard F4 et au moteur physique.
    PreviewModel = "models/props_c17/consolebox01a.mdl",
}

