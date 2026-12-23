-- oink.industries
-- lua source: addons/kvn_inventaire/lua/kvn_inventaire/sh_config.lua


KvnInv.Config = {
    Cases = 10,
    CasesBonus = {},
    PileMax = 10,

    RemplacerPoche = true,

    DistanceRamasser = 130,
    MasseMax = 100,
    TailleMax = 100,
    DistanceDonner = 150,





    Police = false,
    FlouFond = true,



    ArmesInterdites = {
        weapon_physgun = true, weapon_physcannon = true, gmod_tool = true, gmod_camera = true,
        keys = true, pocket = true, arrest_stick = true, unarrest_stick = true, stunstick = true,
        door_ram = true, weaponchecker = true, weapon_keypadchecker = true, med_kit = true,
        weapon_fists = true, kaven_tablette = true, kaven_cuffs = true, dsr_keys = true,
    },





    Coffre = {
        Cases = 15,
        CasesBonus = {},
        PorteeOuvrir = 160,
        PorteeGarder = 240,
    },



    SansPile = {},


    ClassesInterdites = {
        spawned_money = true, spawned_shipment = true, money_printer = true, drug_lab = true,
        gunlab = true, microwave = true, darkrp_billboard = true, darkrp_laws = true, darkrp_tip_jar = true,
        letter = true, fadmin_jail = true, meteor = true, kcap_caisse = true, worldspawn = true,



        rust_throwable = true,
    },
    MotifsInterdits = {
        "printer", "bitminer", "shipment", "vehicle", "door", "keypad", "atm", "npc", "textscreen",
        "billboard", "vault", "casino", "prop_", "func_", "gmod_", "env_", "info_", "point_", "trigger_",
        "path_", "beam",
    },
}

