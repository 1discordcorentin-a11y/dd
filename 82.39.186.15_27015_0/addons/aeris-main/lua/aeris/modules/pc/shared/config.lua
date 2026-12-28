-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pc/shared/config.lua
Aeris.PC.Config = Aeris.PC.Config or {}

Aeris.PC.Config.InteractDistance = 150

Aeris.PC.Config.PCPositions = {
    -- {
        -- pos = Vector(-4596.4277, -11472.3271, 8241.6836),
        -- ang = Angle(0, -181.188, 0)
    -- },
    -- {
        -- pos = Vector(-4132.7578, -11472.0273, 8243.1924),
        -- ang = Angle(0, 180, 0)
    -- },
    {
        pos = Vector(-1092.3967, 6455.3354, 148.8495),
        ang = Angle(0, 0, 0)
    },
    {
        pos = Vector(-4769.127, -7893.4155, 140.8425),
        ang = Angle(0, -180, 0)
    },
    {
        pos = Vector(-5234.606, -7893.4531, 140.8574),
        ang = Angle(0, 180, 0)
    },
    {
        pos = Vector(-629.1018, 6455.6177, 149.4692),
        ang = Angle(0, 0, 0)
    },
    {
        pos = Vector(15440.4072, -3365.1316, -5829.4424),
        ang = Angle(0, 269.0057, 0)
    },
    {
        pos = Vector(15440.4072, -3830.8528, -5827.4702),
        ang = Angle(0, 267.6279, 0)
    },
    {
        pos = Vector(504.1371, 8048.4077, -5830.5459),
        ang = Angle(0, 388.4243, 0)
    },
    {
        pos = Vector(8620.707, -9806.7334, 145.8274),
        ang = Angle(0, 0, 0)
    },
    {
        pos = Vector(9081.7207, -9806.3125, 146.0056),
        ang = Angle(0, 0, 0)
    },
    {
        pos = Vector(99.941, 7819.397, -5832.0073),
        ang = Angle(0, 389.9351, 0)
    }
}

Aeris.PC.Config.PCPositionsByMap = {
	["rp_aeris_v1"] = {
		{pos = Vector(210, 9178, -7670.7), ang = Angle(0, 0, 0)},
		{pos = Vector(294, 9178, -7670.7), ang = Angle(0, 0, 0)},
		{pos = Vector(8510, -3222, -7720.7), ang = Angle(0, 0, 0)},
		{pos = Vector(8594, -3222, -7720.7), ang = Angle(0, 0, 0)},
		{pos = Vector(-8090, -1922, -8020.7), ang = Angle(0, 0, 0)},
		{pos = Vector(-8006, -1922, -8020.7), ang = Angle(0, 0, 0)},
		{pos = Vector(-2390, 6778, -2526.7), ang = Angle(0, 0, 0)},
		{pos = Vector(-2306, 6778, -2526.7), ang = Angle(0, 0, 0)},
		{pos = Vector(8210, -2922, -2676.7), ang = Angle(0, 0, 0)},
		{pos = Vector(8294, -2922, -2676.7), ang = Angle(0, 0, 0)},
		{pos = Vector(-8090, -2322, -2896.7), ang = Angle(0, 0, 0)},
		{pos = Vector(-8006, -2322, -2896.7), ang = Angle(0, 0, 0)},
		-- {pos = Vector(-7336, -4759, 10582), ang = Angle(0, 270, 0)},
		-- {pos = Vector(-7764, -4759, 10582), ang = Angle(0, 90, 0)},
		-- {pos = Vector(-934, 7829, 11839), ang = Angle(0, 90, 0)},
		-- {pos = Vector(-506, 7829, 11839), ang = Angle(0, 270, 0)},
		-- {pos = Vector(6529, -3836, 10918), ang = Angle(0, 0, 0)},
		-- {pos = Vector(6529, -4264, 10918), ang = Angle(0, 180, 0)},
	},
}

local positionsByMap = Aeris.PC.Config.PCPositionsByMap
positionsByMap.rp_aeris_v2 = AerisArenes.ForMap(positionsByMap.rp_aeris_v1, "Computers")

Aeris.PC.Config.UnlockLevels = {
    [1] = {
        pokemons = Aeris.CharacterCreator.Config.StarterPokemonIDs,
    },
    [2] = {
        pokemons = {
            "aspicot",
            "coxy",
            "chenipotte",
            "cheniti",
            "ratentif",
            "picassaut",
        },
    },
    [3] = {
        pokemons = {
            "roucool",
            "rattata",
            "piafabec",
            "sapereau",
            "manglouton",
            "rongourmand",
            "gourmelet",
            "tissenboule",
        },
    },
    [4] = {
        pokemons = {
            "fouinette",
            "crikzik",
            "chacripan",
            "lepidonille",
            "minisange",
            "lilliterelle",
        },
    },
    [5] = {
        pokemons = {
            "abo",
            "hoothoot",
            "etourmi",
            "passerouge",
            "poichigeon",
        },
    },
    [6] = {
        pokemons = {
            "mimigal",
            "medhyena",
            "zigzaton",
            "larvibule",
            "larvadar",
            "olivini",
        },
    },
    [7] = {
        pokemons = {
            "goupix",
            "pichu",
            "goupilou",
        },
    },
    [8] = {
        pokemons = {
            "melo",
            "toudoudou",
            "togepi",
            "grainipiot",
            "nirondelle",
            "helionceau",
        },
    },
    [9] = {
        pokemons = {
            "sabelette",
            "lixy",
            "bombydou",
            "moumouton",
            "tapatoes",
        },
    },
    [10] = {
        pokemons = {
            "nidoran",
            "goelise",
            "apitrini",
            "nodulithe",
            "tournicoton",
            "patachiot",
        },
    },
    [11] = {
        pokemons = {
            "loupio",
            "nenupiot",
            "rozbouton",
            "flabebe",
        },
    },
    [12] = {
        pokemons = {
            "pachirisu",
            "feuillajou",
            "flamajou",
            "flotajou",
            "crabagarre",
            "charbambin",
        },
    },
    [13] = {
        pokemons = {
            "mimitoss",
            "cabriolaine",
            "froussardine",
            "voltoutou",
        },
    },
    [14] = {
        pokemons = {
            "wattouat",
            "balignon",
            "mustebouee",
            "charbi",
            "zapetrel",
        },
    },
    [15] = {
        pokemons = {
            "arakdo",
            "lilia",
            "anorith",
            "kranidos",
            "dinoclier",
        },
    },
    [16] = {
        pokemons = {
            "taupiqueur",
            "manzai",
            "pijako",
            "rocabot",
            "pimito",
        },
    },
    [17] = {
        pokemons = {
            "cornebre",
            "feuforeve",
            "parecool",
            "rototaupe",
            "araqua",
            "compagnol",
        },
    },
    [18] = {
        pokemons = {
            "miaouss",
            "azurill",
            "gloupti",
            "larveyette",
            "psystigri",
            "toxizap",
        },
    },
    [19] = {
        pokemons = {
            "natu",
            "chaglam",
            "fluvetin",
            "sucroquin",
            "grondogue",
            "toutombe",
        },
    },
    [20] = {
        pokemons = {
            "abra",
            "skitty",
            "couafarel",
            "cremy",
            "caninos",
        },
    },
    [21] = {
        pokemons = {
            "elekid",
            "magby",
            "tarsal",
            "vorasterie",
            "tiboudet",
            "gribouraigne",
        },
    },
    [22] = {
        pokemons = {
            "tournegrin",
            "chuchmur",
            "ceribou",
            "tritox",
            "terracool",
        },
    },
    [23] = {
        pokemons = {
            "chetiflor",
            "sancoki",
            "pandespiegle",
            "mimantis",
            "dunaja",
        },
    },
    [24] = {
        pokemons = {
            "doduo",
            "stari",
            "granivol",
            "posipi",
            "negapi",
            "ptiravi",
        },
    },
    [25] = {
        pokemons = {
            "ferosinge",
            "capumain",
            "laporeille",
            "dofin",
            "khelocrok",
        },
    },
    [26] = {
        pokemons = {
            "ptitard",
            "coquiperl",
            "munna",
            "venipatte",
            "croquine",
        },
    },
    [27] = {
        pokemons = {
            "ponyta",
            "scorplane",
            "flingouste",
            "sovkipou",
            "tetampoule",
        },
    },
    [28] = {
        pokemons = {
            "racaillou",
            "dedenne",
            "spododo",
            "embrochet",
            "taupikeau",
        },
    },
    [29] = {
        pokemons = {
            "yanma",
            "axoloto",
            "ecayon",
            "funecire",
        },
    },
    [30] = {
        pokemons = {
            "pomdepik",
            "ningale",
            "lovdisc",
            "poulpaf",
            "leboulerou",
        },
    },
    [31] = {
        pokemons = {
            "machoc",
            "spoink",
            "charpenti",
            "dodoala",
            "vrombi",
        },
    },
    [32] = {
        pokemons = {
            "amonita",
            "kabuto",
            "carapagos",
            "arkeapti",
            "virovent",
        },
    },
    [33] = {
        pokemons = {
            "cerfrousse",
            "chovsourir",
            "chinchidou",
            "vivaldaim",
            "blizzi",
        },
    },
    [34] = {
        pokemons = {
            "magneti",
            "qwilfish",
            "muciole",
            "lumivole",
            "statitik",
            "opermine",
        },
    },
    [35] = {
        pokemons = {
            "kokiyas",
            "galekid",
            "wailmer",
            "bargantua",
            "emolga",
            "wattapik",
        },
    },
    [36] = {
        pokemons = {
            "saquedeneu",
            "dynavolt",
            "baudrive",
            "tritonde",
            "doudouvet",
        },
    },
    [37] = {
        pokemons = {
            "smogo",
            "moufouette",
            "carabing",
            "escargaume",
            "grillepattes",
        },
    },
    [38] = {
        pokemons = {
            "insolourdo",
            "caratroc",
            "obalie",
            "miamiasme",
            "ptyranidur",
            "amagara",
        },
    },
    [39] = {
        pokemons = {
            "debugant",
            "lippouti",
            "crabicoque",
            "sorbebe",
            "concombaffe",
        },
    },
    [40] = {
        pokemons = {
            "hypotrempe",
            "teddiursa",
            "phanpy",
            "tic",
            "anchwatt",
            "mucuscule",
        },
    },
    [41] = {
        pokemons = {
            "canarticho",
            "seleroc",
            "solaroc",
            "mamanbo",
            "togedemaru",
            "nigirigon",
        },
    },
    [42] = {
        pokemons = {
            "otaria",
            "limagma",
            "makuhita",
            "kraknoix",
            "mascaiman",
            "frissonille",
            "morpeko",
        },
    },
    [43] = {
        pokemons = {
            "barloche",
            "korillon",
            "couaneton",
            "polarhume",
            "wimessir",
        },
    },
    [44] = {
        pokemons = {
            "krabby",
            "okeoke",
            "nounourson",
            "lestombaile",
        },
    },
    [45] = {
        pokemons = {
            "carvanha",
            "chamallot",
            "tutafeh",
            "lewsor",
        },
    },
    [46] = {
        pokemons = {
            "tadmorv",
            "tarinor",
            "chlorobule",
        },
    },
    [47] = {
        pokemons = {
            "baggiguane",
            "scalpion",
            "galvaran",
            "charibari",
        },
    },
    [48] = {
        pokemons = {
            "trousselin",
            "guerilande",
            "verpom",
        },
    },
    [49] = {
        pokemons = {
            "ecrapince",
            "zebibron",
        },
    },
    [50] = {
        pokemons = {
            "balbuto",
            "cradopaud",
            "furaiglon",
            "vostourno",
        },
    },
    [51] = {
        pokemons = {
            "girafarig",
            "hippopotas",
        },
    },
    [52] = {
        pokemons = {
            "mangriff",
            "seviper",
            "theffroi",
            "poltchageist",
        },
    },
    [53] = {
        pokemons = {
            "soporifik",
            "tropius",
            "trompignon",
        },
    },
    [54] = {
        pokemons = {
            "grindur",
            "bacabouh",
            "grimalin",
        },
    },
    [55] = {
        pokemons = {
            "judokrak",
            "karaclee",
            "meteno",
        },
    },
    [56] = {
        pokemons = {
            "tauros",
            "farfuret",
            "grelacon",
        },
    },
    [57] = {
        pokemons = {
            "onix",
            "relicanth",
            "limonde",
        },
    },
    [58] = {
        pokemons = {
            "voltorbe",
            "stalgamin",
            "kungfouine",
        },
    },
    [59] = {
        pokemons = {
            "noeunoeuf",
            "osselait",
            "maracachi",
        },
    },
    [60] = {
        pokemons = {
            "snubbull",
            "zorua",
            "denticrisse",
        },
    },
    [61] = {
        pokemons = {
            "corayon",
            "remoraid",
            "bekaglacon",
        },
    },
    [62] = {
        pokemons = {
            "spinda",
            "scrutella",
            "motorizard",
        },
    },
    [63] = {
        pokemons = {
            "porygon",
            "cacnea",
            "hexagel",
        },
    },
    [64] = {
        pokemons = {
            "frison",
            "ferdeter",
        },
    },
    [65] = {
        pokemons = {
            "nanmeouie",
            "nucleos",
            "drakkarmin",
            "forgerette",
        },
    },
    [66] = {
        pokemons = {
            "ptera",
            "babimanta",
        },
    },
    [67] = {
        pokemons = {
            "cadoizo",
            "darumarond",
        },
    },
    [68] = {
        pokemons = {
            "vortente",
            "aflamanoir",
            "fermite",
        },
    },
    [69] = {
        pokemons = {
            "rhinocorne",
            "kecleon",
            "viskuse",
        },
    },
    [70] = {
        pokemons = {
            "scarabrute",
            "morpheo",
        },
    },
    [71] = {
        pokemons = {
            "galvagla",
            "hydragon",
            "hydragla",
        },
    },
    [72] = {
        pokemons = {
            "spiritomb",
            "germeclat",
        },
    },
    [73] = {
        pokemons = {
            "kangourex",
            "cryptero",
        },
    },
    [74] = {
        pokemons = {
            "brocelome",
            "pitrouille",
        },
    },
    [75] = {
        pokemons = {
            "gouroutan",
            "quartermac",
        },
    },
    [76] = {
        pokemons = {
            "malosse",
            "craparoi",
        },
    },
    [77] = {
        pokemons = {
            "brutalibre",
            "delestin",
        },
    },
    [78] = {
        pokemons = {
            "skelenox",
            "boumata",
        },
    },
    [79] = {
        pokemons = {
            "airmure",
        },
    },
    [80] = {
        pokemons = {
            "lokhlass",
        },
    },
    [81] = {
        pokemons = {
            "queulorior",
            "absol",
        },
    },
    [82] = {
        pokemons = {
            "rapion",
            "strassie",
        },
    },
    [83] = {
        pokemons = {
            "draieul",
            "oyacata",
        },
    },
    [84] = {
        pokemons = {
            "scarhino",
            "dolman",
        },
    },
    [85] = {
        pokemons = {
            "ecremeuh",
            "motisma",
        },
    },
    [86] = {
        pokemons = {
            "excelangue",
            "meditikka",
        },
    },
    [87] = {
        pokemons = {
            "venalgue",
            "mimiqui",
        },
    },
    [88] = {
        pokemons = {
            "bebecaille",
        },
    },
    [89] = {
        pokemons = {
            "archeomire",
            "sinistrail",
        },
    },
    [90] = {
        pokemons = {
            "tenefix",
            "riolu",
        },
    },
    [91] = {
        pokemons = {
            "mysdibule",
        },
    },
    [92] = {
        pokemons = {
            "metamorph",
        },
    },
    [93] = {
        pokemons = {
            "embrylex",
            "bibichut",
        },
    },
    [94] = {
        pokemons = {
            "draby",
            "duralugon",
        },
    },
    [95] = {
        pokemons = {
            "terhal",
            "griknot",
        },
    },
    [96] = {
        pokemons = {
            "hexadron",
            "mordudor",
        },
    },
    [97] = {
        pokemons = {
            "sonistrelle",
            "nigosier",
        },
    },
    [98] = {
        pokemons = {
            "pyronille",
            "monorpale",
        },
    },
    [99] = {
        pokemons = {
            "coupenotte",
        },
    },
    [100] = {
        pokemons = {
            "fantyrm",
        },
    },
}

