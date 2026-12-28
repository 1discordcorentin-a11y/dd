-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/config.lua
Aeris.CharacterCreator.Config = Aeris.CharacterCreator.Config or {}

Aeris.CharacterCreator.Config.MaxSlots = 3

Aeris.CharacterCreator.Config.Anim = {
    Slot = 4,
    Lifetime = 24 * 60 * 60,
    Ranks = {
        ["superadmin"] = true,
        ["animateur"] = true,
    },
    BlockedNet = {
        ["Aeris:Inventory:Drop"] = true,
        ["Aeris:Inventory:Give"] = true,
        ["Aeris:HDV:AddListing"] = true,
        ["Aeris:HDV:BuyListing"] = true,
        ["Aeris:Houses:Rent"] = true,
        ["Aeris:Houses:Extend"] = true,
        ["Aeris:Houses:AddRoommate"] = true,
        ["Aeris.Rewards:Claim"] = true,
        ["Aeris.Shop:BuyPack"] = true,
        ["Aeris.Shop:BuyChest"] = true,
        ["Aeris.Shop:OpenOwnedPack"] = true,
        ["Aeris.Shop:SendGift"] = true,
        ["Aeris.Shop:SetCreatorCode"] = true,
        ["Aeris.Shop:RerollNature"] = true,
        ["Aeris.Shop:RerollIV"] = true,
        ["Aeris.Shop:ResetEV"] = true,
        ["Aeris.PokemonCatch:ApplyItem"] = true,
        ["Aeris.PokemonCatch:EquipHeldItem"] = true
    },
    BlockedChatCommands = {
        ["give"] = true,
        ["dropmoney"] = true,
        ["moneydrop"] = true,
        ["cheque"] = true,
        ["check"] = true,
        ["drop"] = true,
        ["dropweapon"] = true,
        ["weapondrop"] = true
    }
}

Aeris.CharacterCreator.Config.WaitingZone = {
    Pos = Vector(-508.344757, 5671.223145, -14035.96875),
    Spacing = 80,
    MaxRings = 12,
    HeightTolerance = 72,
}

Aeris.CharacterCreator.Config.NPCClass = "ent_aeris_npc_character"
Aeris.CharacterCreator.Config.NPCModel = "models/aeris/animateur/employee_bureau.mdl"
Aeris.CharacterCreator.Config.NPCMaxDistance = 200

Aeris.CharacterCreator.Config.StarterPokemonIDs = {
    "carapuce",
    "salameche",
    "bulbizarre",
    "germignon",
    "hericendre",
    "kaiminus",
    "arcko",
    "poussifeu",
    "gobou",
    "tortipouss",
    "ouisticram",
    "tiplouf",
    "vipelierre",
    "gruikui",
    "moustillon",
    "marisson",
    "feunnec",
    "grenousse",
    "brindibou",
    "flamiaou",
    "otaquin",
    "ouistempo",
    "flambino",
    "larmeleon",
    "poussacha",
    "chochodile",
    "coiffeton",
}

Aeris.CharacterCreator.Config.Trainer = {
    DefaultAge = 18,
    MinAge = 10,
    MaxAge = 99,
    DefaultHeight = 181,
    MaxNameLength = 8,
    MinNameLength = 2,
    RenamePrice = 1000,

    Face = {
        HairColors = {
            Color(140, 90, 60),
            Color(170, 120, 80),
            Color(190, 150, 110),
            Color(210, 190, 160),
            Color(180, 40, 40),
            Color(120, 30, 30),
            Color(220, 60, 50),
            Color(200, 100, 60),
            Color(180, 140, 80),
            Color(220, 180, 100),
            Color(240, 220, 140),
            Color(200, 200, 200),
            Color(160, 160, 170),
            Color(100, 100, 110),
            Color(60, 50, 45),
            Color(40, 35, 30),
            Color(80, 60, 100),
            Color(100, 80, 140),
            Color(60, 100, 160),
            Color(50, 130, 90),
        },
        SkinTones = {
            Color(255, 220, 190),
            Color(230, 185, 150),
            Color(195, 145, 105),
            Color(140, 95, 65),
        },
    },
}

Aeris.CharacterCreator.Config.Choicer = {
    Materials = {
        background = "aeris/character_creator/choicer/background.png",
        trainer = "aeris/character_creator/choicer/trainer.png",
        pokemon = "aeris/character_creator/choicer/pokemon.png",
        pokemonIcon = "aeris/character_creator/choicer/pokemon_icon.png",
    },

    Icons = {
        pokeball = "aeris/character_creator/choicer/pokeball_icon.png",
        pokemon = "aeris/character_creator/choicer/pokemon_icon.png",
    },

    Colors = {
        accent1 = Color(28, 184, 247),
        accent2 = Color(19, 113, 220),
        subtitle = Color(25, 104, 246),
        cardBorder = Color(27, 104, 248),
        cardTop = Color(246, 249, 252),
        cardBottom = Color(220, 234, 248),
        cardPanel = color_white,
        description = Color(127, 137, 150),
        buttonTop = Color(29, 108, 251),
        buttonBottom = Color(3, 79, 215),
        buttonHoverTop = Color(47, 126, 255),
        buttonHoverBottom = Color(21, 97, 235),
        tipTop = Color(31, 131, 245),
        tipBottom = Color(3, 108, 233),
        iconBadge = Color(27, 106, 248),
    },

    Tip = "Vous pourrez personnaliser votre apparance et vos détails après avoir choisi votre type",

    Types = {
        {
            id = "trainer",
            title = "DRESSEUR",
            description = "Incarner un dresseur et partez\na l'aventure dans le monde.",
            illustration = "trainer",
            icon = "pokeball",
        },
        {
            id = "pokemon",
            title = "POKÉMON",
            description = "Incarner un Pokémon et vivez le monde\nd'une manière unique.",
            illustration = "pokemon",
            icon = "pokemon",
        },
    },
}

