-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/shared/config.lua
Aeris = Aeris or {}
Aeris.Evolution = Aeris.Evolution or {}

local FIRST_EVOLUTION_LEVEL = 30
local SECOND_EVOLUTION_LEVEL = 70

local CFG = {}

CFG.Evolutions = {
	["bulbizarre"] = {
		{ to = "herbizarre", level = FIRST_EVOLUTION_LEVEL }
	},

	["herbizarre"] = {
		{ to = "florizarre", level = SECOND_EVOLUTION_LEVEL }
	},

	["salameche"] = {
		{ to = "reptincel", level = FIRST_EVOLUTION_LEVEL }
	},

	["reptincel"] = {
		{ to = "dracaufeu", level = SECOND_EVOLUTION_LEVEL }
	},

	["carapuce"] = {
		{ to = "carabaffe", level = FIRST_EVOLUTION_LEVEL }
	},

	["carabaffe"] = {
		{ to = "tortank", level = SECOND_EVOLUTION_LEVEL }
	},

	["germignon"] = {
		{ to = "macronium", level = FIRST_EVOLUTION_LEVEL }
	},

	["macronium"] = {
		{ to = "meganium", level = SECOND_EVOLUTION_LEVEL }
	},

	["hericendre"] = {
		{ to = "feurisson", level = FIRST_EVOLUTION_LEVEL }
	},

	["feurisson"] = {
		{ to = "typhlosion", level = SECOND_EVOLUTION_LEVEL }
	},

	["kaiminus"] = {
		{ to = "crocrodil", level = FIRST_EVOLUTION_LEVEL }
	},

	["crocrodil"] = {
		{ to = "aligatueur", level = SECOND_EVOLUTION_LEVEL }
	},

	["arcko"] = {
		{ to = "massko", level = FIRST_EVOLUTION_LEVEL }
	},

	["massko"] = {
		{ to = "jungko", level = SECOND_EVOLUTION_LEVEL }
	},

	["poussifeu"] = {
		{ to = "galifeu", level = FIRST_EVOLUTION_LEVEL }
	},

	["galifeu"] = {
		{ to = "brasegali", level = SECOND_EVOLUTION_LEVEL }
	},

	["gobou"] = {
		{ to = "flobio", level = FIRST_EVOLUTION_LEVEL }
	},

	["flobio"] = {
		{ to = "laggron", level = SECOND_EVOLUTION_LEVEL }
	},

	["tortipouss"] = {
		{ to = "boskara", level = FIRST_EVOLUTION_LEVEL }
	},

	["boskara"] = {
		{ to = "torterra", level = SECOND_EVOLUTION_LEVEL }
	},

	["ouisticram"] = {
		{ to = "chimpenfeu", level = FIRST_EVOLUTION_LEVEL }
	},

	["chimpenfeu"] = {
		{ to = "simiabraz", level = SECOND_EVOLUTION_LEVEL }
	},

	["tiplouf"] = {
		{ to = "prinplouf", level = FIRST_EVOLUTION_LEVEL }
	},

	["prinplouf"] = {
		{ to = "pingoleon", level = SECOND_EVOLUTION_LEVEL }
	},

	["vipelierre"] = {
		{ to = "lianaja", level = FIRST_EVOLUTION_LEVEL }
	},

	["lianaja"] = {
		{ to = "majaspic", level = SECOND_EVOLUTION_LEVEL }
	},

	["gruikui"] = {
		{ to = "grotichon", level = FIRST_EVOLUTION_LEVEL }
	},

	["grotichon"] = {
		{ to = "roitiflam", level = SECOND_EVOLUTION_LEVEL }
	},

	["moustillon"] = {
		{ to = "mateloutre", level = FIRST_EVOLUTION_LEVEL }
	},

	["mateloutre"] = {
		{ to = "clamiral", level = SECOND_EVOLUTION_LEVEL }
	},

	["marisson"] = {
		{ to = "boguerisse", level = FIRST_EVOLUTION_LEVEL }
	},

	["boguerisse"] = {
		{ to = "blindepique", level = SECOND_EVOLUTION_LEVEL }
	},

	["feunnec"] = {
		{ to = "roussil", level = FIRST_EVOLUTION_LEVEL }
	},

	["roussil"] = {
		{ to = "goupelin", level = SECOND_EVOLUTION_LEVEL }
	},

	["grenousse"] = {
		{ to = "croaporal", level = FIRST_EVOLUTION_LEVEL }
	},

	["croaporal"] = {
		{ to = "amphinobi", level = SECOND_EVOLUTION_LEVEL }
	},

	["brindibou"] = {
		{ to = "effleche", level = FIRST_EVOLUTION_LEVEL }
	},

	["effleche"] = {
		{ to = "archeduc", level = SECOND_EVOLUTION_LEVEL }
	},

	["flamiaou"] = {
		{ to = "matoufeu", level = FIRST_EVOLUTION_LEVEL }
	},

	["matoufeu"] = {
		{ to = "felinferno", level = SECOND_EVOLUTION_LEVEL }
	},

	["otaquin"] = {
		{ to = "otarlette", level = FIRST_EVOLUTION_LEVEL }
	},

	["otarlette"] = {
		{ to = "oratoria", level = SECOND_EVOLUTION_LEVEL }
	},

	["ouistempo"] = {
		{ to = "badabouin", level = FIRST_EVOLUTION_LEVEL }
	},

	["badabouin"] = {
		{ to = "gorythmic", level = SECOND_EVOLUTION_LEVEL }
	},

	["flambino"] = {
		{ to = "lapyro", level = FIRST_EVOLUTION_LEVEL }
	},

	["lapyro"] = {
		{ to = "pyrobut", level = SECOND_EVOLUTION_LEVEL }
	},

	["larmeleon"] = {
		{ to = "arrozard", level = FIRST_EVOLUTION_LEVEL }
	},

	["arrozard"] = {
		{ to = "lezargus", level = SECOND_EVOLUTION_LEVEL }
	},

	["poussacha"] = {
		{ to = "matourgeon", level = FIRST_EVOLUTION_LEVEL }
	},

	["matourgeon"] = {
		{ to = "miascarade", level = SECOND_EVOLUTION_LEVEL }
	},

	["chochodile"] = {
		{ to = "crocogril", level = FIRST_EVOLUTION_LEVEL }
	},

	["crocogril"] = {
		{ to = "flamigator", level = SECOND_EVOLUTION_LEVEL }
	},

	["coiffeton"] = {
		{ to = "canarbello", level = FIRST_EVOLUTION_LEVEL }
	},

	["canarbello"] = {
		{ to = "palmaval", level = SECOND_EVOLUTION_LEVEL }
	},

	["chenipan"] = {
		{ to = "chrysacier", level = FIRST_EVOLUTION_LEVEL }
	},

	["aspicot"] = {
		{ to = "coconfort", level = FIRST_EVOLUTION_LEVEL }
	},

	["roucool"] = {
		{ to = "roucoups", level = FIRST_EVOLUTION_LEVEL }
	},

	["rattata"] = {
		{ to = "rattatac", level = FIRST_EVOLUTION_LEVEL }
	},

	["piafabec"] = {
		{ to = "rapasdepic", level = FIRST_EVOLUTION_LEVEL }
	},

	["abo"] = {
		{ to = "arbok", level = FIRST_EVOLUTION_LEVEL }
	},

	["sabelette"] = {
		{ to = "sablaireau", level = FIRST_EVOLUTION_LEVEL }
	},

	["nidoran"] = {
		{ to = "nidorina", level = FIRST_EVOLUTION_LEVEL },
		{ to = "nidorino", level = FIRST_EVOLUTION_LEVEL }
	},

	["goupix"] = {
		{ to = "feunard", item = "fire_stone" }
	},

	["nosferapti"] = {
		{ to = "nosferalto", level = FIRST_EVOLUTION_LEVEL }
	},

	["mystherbe"] = {
		{ to = "ortide", level = FIRST_EVOLUTION_LEVEL }
	},

	["paras"] = {
		{ to = "parasect", level = FIRST_EVOLUTION_LEVEL }
	},

	["mimitoss"] = {
		{ to = "aeromite", level = FIRST_EVOLUTION_LEVEL }
	},

	["taupiqueur"] = {
		{ to = "triopikeur", level = FIRST_EVOLUTION_LEVEL }
	},

	["psykokwak"] = {
		{ to = "akwakwak", item = "water_stone" }
	},

	["ptitard"] = {
		{ to = "tetarte", level = FIRST_EVOLUTION_LEVEL }
	},

	["abra"] = {
		{ to = "kadabra", level = FIRST_EVOLUTION_LEVEL }
	},

	["machoc"] = {
		{ to = "machopeur", level = FIRST_EVOLUTION_LEVEL }
	},

	["chetiflor"] = {
		{ to = "boustiflor", level = FIRST_EVOLUTION_LEVEL }
	},

	["tentacool"] = {
		{ to = "tentacruel", level = FIRST_EVOLUTION_LEVEL }
	},

	["racaillou"] = {
		{ to = "gravalanch", level = FIRST_EVOLUTION_LEVEL }
	},

	["ponyta"] = {
		{ to = "galopa", level = FIRST_EVOLUTION_LEVEL }
	},

	["ramoloss"] = {
		{ to = "flagadoss", level = FIRST_EVOLUTION_LEVEL },
		{ to = "roigada", item = "kings_rock" }
	},

	["magneti"] = {
		{ to = "magneton", level = FIRST_EVOLUTION_LEVEL }
	},

	["canarticho"] = {
		{ to = "palarticho", level = FIRST_EVOLUTION_LEVEL }
	},

	["doduo"] = {
		{ to = "dodrio", level = FIRST_EVOLUTION_LEVEL }
	},

	["otaria"] = {
		{ to = "lamantine", level = FIRST_EVOLUTION_LEVEL }
	},

	["tadmorv"] = {
		{ to = "grotadmorv", level = FIRST_EVOLUTION_LEVEL }
	},

	["kokiyas"] = {
		{ to = "crustabri", item = "water_stone" }
	},

	["fantominus"] = {
		{ to = "spectrum", level = FIRST_EVOLUTION_LEVEL }
	},

	["onix"] = {
		{ to = "steelix", level = FIRST_EVOLUTION_LEVEL }
	},

	["soporifik"] = {
		{ to = "hypnomade", level = FIRST_EVOLUTION_LEVEL }
	},

	["krabby"] = {
		{ to = "krabboss", level = FIRST_EVOLUTION_LEVEL }
	},

	["voltorbe"] = {
		{ to = "electrode", level = FIRST_EVOLUTION_LEVEL }
	},

	["noeunoeuf"] = {
		{ to = "noadkoko", item = "leaf_stone" }
	},

	["osselait"] = {
		{ to = "ossatueur", level = FIRST_EVOLUTION_LEVEL }
	},

	["excelangue"] = {
		{ to = "coudlangue", level = FIRST_EVOLUTION_LEVEL }
	},

	["smogo"] = {
		{ to = "smogogo", level = FIRST_EVOLUTION_LEVEL }
	},

	["rhinocorne"] = {
		{ to = "rhinoferos", level = FIRST_EVOLUTION_LEVEL }
	},

	["saquedeneu"] = {
		{ to = "bouldeneu", level = FIRST_EVOLUTION_LEVEL }
	},

	["hypotrempe"] = {
		{ to = "hypocean", level = FIRST_EVOLUTION_LEVEL }
	},

	["stari"] = {
		{ to = "staross", item = "water_stone" }
	},

	["insecateur"] = {
		{ to = "cizayox", level = FIRST_EVOLUTION_LEVEL },
		{ to = "hachecateur", level = FIRST_EVOLUTION_LEVEL }
	},

	["magicarpe"] = {
		{ to = "leviator", level = FIRST_EVOLUTION_LEVEL }
	},

	["evoli"] = {
		{ to = "mentali", level = FIRST_EVOLUTION_LEVEL },
		{ to = "noctali", level = FIRST_EVOLUTION_LEVEL },
		{ to = "nymphali", level = FIRST_EVOLUTION_LEVEL },
		{ to = "aquali", item = "water_stone" },
		{ to = "pyroli", item = "fire_stone" },
		{ to = "voltali", item = "thunder_stone" },
		{ to = "phyllali", item = "leaf_stone" },
		{ to = "givrali", item = "ice_stone" }
	},

	["porygon"] = {
		{ to = "porygon2", item = "up_grade" }
	},

	["amonita"] = {
		{ to = "amonistar", level = FIRST_EVOLUTION_LEVEL }
	},

	["kabuto"] = {
		{ to = "kabutops", level = FIRST_EVOLUTION_LEVEL }
	},

	["minidraco"] = {
		{ to = "draco", level = FIRST_EVOLUTION_LEVEL }
	},

	["fouinette"] = {
		{ to = "fouinar", level = FIRST_EVOLUTION_LEVEL }
	},

	["hoothoot"] = {
		{ to = "noarfang", level = FIRST_EVOLUTION_LEVEL }
	},

	["coxy"] = {
		{ to = "coxyclaque", level = FIRST_EVOLUTION_LEVEL }
	},

	["mimigal"] = {
		{ to = "migalos", level = FIRST_EVOLUTION_LEVEL }
	},

	["loupio"] = {
		{ to = "lanturn", level = FIRST_EVOLUTION_LEVEL }
	},

	["pichu"] = {
		{ to = "pikachu", level = FIRST_EVOLUTION_LEVEL }
	},

	["melo"] = {
		{ to = "melofee", level = FIRST_EVOLUTION_LEVEL }
	},

	["togepi"] = {
		{ to = "togetic", level = FIRST_EVOLUTION_LEVEL }
	},

	["natu"] = {
		{ to = "xatu", level = FIRST_EVOLUTION_LEVEL }
	},

	["wattouat"] = {
		{ to = "lainergie", level = FIRST_EVOLUTION_LEVEL }
	},

	["granivol"] = {
		{ to = "floravol", level = FIRST_EVOLUTION_LEVEL }
	},

	["capumain"] = {
		{ to = "capidextre", level = FIRST_EVOLUTION_LEVEL }
	},

	["tournegrin"] = {
		{ to = "heliatronc", item = "sun_stone" }
	},

	["yanma"] = {
		{ to = "yanmega", level = FIRST_EVOLUTION_LEVEL }
	},

	["axoloto"] = {
		{ to = "maraiste", level = FIRST_EVOLUTION_LEVEL },
		{ to = "terraiste", level = FIRST_EVOLUTION_LEVEL }
	},

	["cornebre"] = {
		{ to = "corboss", item = "dusk_stone" }
	},

	["feuforeve"] = {
		{ to = "magireve", item = "dusk_stone" }
	},

	["girafarig"] = {
		{ to = "farigiraf", level = FIRST_EVOLUTION_LEVEL }
	},

	["pomdepik"] = {
		{ to = "foretress", level = FIRST_EVOLUTION_LEVEL }
	},

	["insolourdo"] = {
		{ to = "deusolourdo", level = FIRST_EVOLUTION_LEVEL }
	},

	["scorplane"] = {
		{ to = "scorvol", item = "razor_fang" }
	},

	["snubbull"] = {
		{ to = "granbull", level = FIRST_EVOLUTION_LEVEL }
	},

	["qwilfish"] = {
		{ to = "qwilpik", level = FIRST_EVOLUTION_LEVEL }
	},

	["farfuret"] = {
		{ to = "dimoret", item = "razor_claw" }
	},

	["teddiursa"] = {
		{ to = "ursaring", level = FIRST_EVOLUTION_LEVEL }
	},

	["limagma"] = {
		{ to = "volcaropod", level = FIRST_EVOLUTION_LEVEL }
	},

	["marcacrin"] = {
		{ to = "cochignon", level = FIRST_EVOLUTION_LEVEL }
	},

	["remoraid"] = {
		{ to = "octillery", level = FIRST_EVOLUTION_LEVEL }
	},

	["malosse"] = {
		{ to = "demolosse", level = FIRST_EVOLUTION_LEVEL }
	},

	["phanpy"] = {
		{ to = "donphan", level = FIRST_EVOLUTION_LEVEL }
	},

	["cerfrousse"] = {
		{ to = "cerbyllin", level = FIRST_EVOLUTION_LEVEL }
	},

	["debugant"] = {
		{ to = "kicklee", level = FIRST_EVOLUTION_LEVEL },
		{ to = "tygnon", level = FIRST_EVOLUTION_LEVEL },
		{ to = "kapoera", level = FIRST_EVOLUTION_LEVEL }
	},

	["lippouti"] = {
		{ to = "lippoutou", level = FIRST_EVOLUTION_LEVEL }
	},

	["magby"] = {
		{ to = "magmar", level = FIRST_EVOLUTION_LEVEL }
	},

	["embrylex"] = {
		{ to = "ymphect", level = FIRST_EVOLUTION_LEVEL }
	},

	["medhyena"] = {
		{ to = "grahyena", level = FIRST_EVOLUTION_LEVEL }
	},

	["zigzaton"] = {
		{ to = "lineon", level = FIRST_EVOLUTION_LEVEL }
	},

	["chenipotte"] = {
		{ to = "armulys", level = FIRST_EVOLUTION_LEVEL },
		{ to = "blindalys", level = FIRST_EVOLUTION_LEVEL }
	},

	["nenupiot"] = {
		{ to = "lombre", level = FIRST_EVOLUTION_LEVEL }
	},

	["grainipiot"] = {
		{ to = "pifeuil", level = FIRST_EVOLUTION_LEVEL }
	},

	["nirondelle"] = {
		{ to = "heledelle", level = FIRST_EVOLUTION_LEVEL }
	},

	["goelise"] = {
		{ to = "bekipan", level = FIRST_EVOLUTION_LEVEL }
	},

	["tarsal"] = {
		{ to = "kirlia", level = FIRST_EVOLUTION_LEVEL }
	},

	["arakdo"] = {
		{ to = "maskadra", level = FIRST_EVOLUTION_LEVEL }
	},

	["balignon"] = {
		{ to = "chapignon", level = FIRST_EVOLUTION_LEVEL }
	},

	["parecool"] = {
		{ to = "vigoroth", level = FIRST_EVOLUTION_LEVEL }
	},

	["ningale"] = {
		{ to = "ninjask", level = FIRST_EVOLUTION_LEVEL },
		{ to = "munja", level = FIRST_EVOLUTION_LEVEL }
	},

	["chuchmur"] = {
		{ to = "ramboum", level = FIRST_EVOLUTION_LEVEL }
	},

	["makuhita"] = {
		{ to = "hariyama", level = FIRST_EVOLUTION_LEVEL }
	},

	["azurill"] = {
		{ to = "marill", level = FIRST_EVOLUTION_LEVEL }
	},

	["tarinor"] = {
		{ to = "tarinorme", item = "thunder_stone" }
	},

	["skitty"] = {
		{ to = "delcatty", item = "moon_stone" }
	},

	["galekid"] = {
		{ to = "galegon", level = FIRST_EVOLUTION_LEVEL }
	},

	["meditikka"] = {
		{ to = "charmina", level = FIRST_EVOLUTION_LEVEL }
	},

	["dynavolt"] = {
		{ to = "elecsprint", level = FIRST_EVOLUTION_LEVEL }
	},

	["carvanha"] = {
		{ to = "sharpedo", level = FIRST_EVOLUTION_LEVEL }
	},

	["wailmer"] = {
		{ to = "wailord", level = FIRST_EVOLUTION_LEVEL }
	},

	["spoink"] = {
		{ to = "groret", level = FIRST_EVOLUTION_LEVEL }
	},

	["kraknoix"] = {
		{ to = "vibraninf", level = FIRST_EVOLUTION_LEVEL }
	},

	["cacnea"] = {
		{ to = "cacturne", level = FIRST_EVOLUTION_LEVEL }
	},

	["tylton"] = {
		{ to = "altaria", level = FIRST_EVOLUTION_LEVEL }
	},

	["barloche"] = {
		{ to = "barbicha", level = FIRST_EVOLUTION_LEVEL }
	},

	["ecrapince"] = {
		{ to = "colhomard", level = FIRST_EVOLUTION_LEVEL }
	},

	["balbuto"] = {
		{ to = "kaorine", level = FIRST_EVOLUTION_LEVEL }
	},

	["lilia"] = {
		{ to = "vacilys", level = FIRST_EVOLUTION_LEVEL }
	},

	["anorith"] = {
		{ to = "armaldo", level = FIRST_EVOLUTION_LEVEL }
	},

	["barpau"] = {
		{ to = "milobellus", level = FIRST_EVOLUTION_LEVEL }
	},

	["polichombr"] = {
		{ to = "branette", level = FIRST_EVOLUTION_LEVEL }
	},

	["skelenox"] = {
		{ to = "teraclope", level = FIRST_EVOLUTION_LEVEL }
	},

	["okeoke"] = {
		{ to = "qulbutoke", level = FIRST_EVOLUTION_LEVEL }
	},

	["stalgamin"] = {
		{ to = "oniglali", level = FIRST_EVOLUTION_LEVEL },
		{ to = "momartik", item = "dawn_stone" }
	},

	["obalie"] = {
		{ to = "phogleur", level = FIRST_EVOLUTION_LEVEL }
	},

	["coquiperl"] = {
		{ to = "rosabyss", item = "deep_sea_scale" },
		{ to = "serpang", item = "deep_sea_tooth" }
	},

	["draby"] = {
		{ to = "drackhaus", level = FIRST_EVOLUTION_LEVEL }
	},

	["terhal"] = {
		{ to = "metang", level = FIRST_EVOLUTION_LEVEL }
	},

	["etourmi"] = {
		{ to = "etourvol", level = FIRST_EVOLUTION_LEVEL }
	},

	["keunotor"] = {
		{ to = "castorno", level = FIRST_EVOLUTION_LEVEL }
	},

	["crikzik"] = {
		{ to = "melokrik", level = FIRST_EVOLUTION_LEVEL }
	},

	["lixy"] = {
		{ to = "luxio", level = FIRST_EVOLUTION_LEVEL }
	},

	["rozbouton"] = {
		{ to = "roselia", level = FIRST_EVOLUTION_LEVEL }
	},

	["kranidos"] = {
		{ to = "charkos", level = FIRST_EVOLUTION_LEVEL }
	},

	["dinoclier"] = {
		{ to = "bastiodon", level = FIRST_EVOLUTION_LEVEL }
	},

	["cheniti"] = {
		{ to = "cheniselle", level = FIRST_EVOLUTION_LEVEL },
		{ to = "papilord", level = FIRST_EVOLUTION_LEVEL }
	},

	["apitrini"] = {
		{ to = "apireine", level = FIRST_EVOLUTION_LEVEL }
	},

	["mustebouee"] = {
		{ to = "musteflott", level = FIRST_EVOLUTION_LEVEL }
	},

	["ceribou"] = {
		{ to = "ceriflor", level = FIRST_EVOLUTION_LEVEL }
	},

	["sancoki"] = {
		{ to = "tritosor", level = FIRST_EVOLUTION_LEVEL }
	},

	["baudrive"] = {
		{ to = "grodrive", level = FIRST_EVOLUTION_LEVEL }
	},

	["chaglam"] = {
		{ to = "chaffreux", level = FIRST_EVOLUTION_LEVEL }
	},

	["korillon"] = {
		{ to = "eoko", level = FIRST_EVOLUTION_LEVEL }
	},

	["moufouette"] = {
		{ to = "moufflair", level = FIRST_EVOLUTION_LEVEL }
	},

	["archeomire"] = {
		{ to = "archeodong", level = FIRST_EVOLUTION_LEVEL }
	},

	["manzai"] = {
		{ to = "simularbre", level = FIRST_EVOLUTION_LEVEL }
	},

	["ptiravi"] = {
		{ to = "leveinard", level = FIRST_EVOLUTION_LEVEL }
	},

	["griknot"] = {
		{ to = "carmache", level = FIRST_EVOLUTION_LEVEL }
	},

	["goinfrex"] = {
		{ to = "ronflex", level = FIRST_EVOLUTION_LEVEL }
	},

	["riolu"] = {
		{ to = "lucario", level = FIRST_EVOLUTION_LEVEL }
	},

	["hippopotas"] = {
		{ to = "hippodocus", level = FIRST_EVOLUTION_LEVEL }
	},

	["rapion"] = {
		{ to = "drascore", level = FIRST_EVOLUTION_LEVEL }
	},

	["cradopaud"] = {
		{ to = "coatox", level = FIRST_EVOLUTION_LEVEL }
	},

	["ecayon"] = {
		{ to = "lumineon", level = FIRST_EVOLUTION_LEVEL }
	},

	["babimanta"] = {
		{ to = "demanta", level = FIRST_EVOLUTION_LEVEL }
	},

	["ratentif"] = {
		{ to = "miradar", level = FIRST_EVOLUTION_LEVEL }
	},

	["ponchiot"] = {
		{ to = "ponchien", level = FIRST_EVOLUTION_LEVEL }
	},

	["chacripan"] = {
		{ to = "leopardus", level = FIRST_EVOLUTION_LEVEL }
	},

	["feuillajou"] = {
		{ to = "feuiloutan", item = "leaf_stone" }
	},

	["flamajou"] = {
		{ to = "flamoutan", item = "fire_stone" }
	},

	["flotajou"] = {
		{ to = "flotoutan", item = "water_stone" }
	},

	["munna"] = {
		{ to = "mushana", item = "moon_stone" }
	},

	["zebibron"] = {
		{ to = "zeblitz", level = FIRST_EVOLUTION_LEVEL }
	},

	["nodulithe"] = {
		{ to = "geolithe", level = FIRST_EVOLUTION_LEVEL }
	},

	["chovsourir"] = {
		{ to = "rhinolove", level = FIRST_EVOLUTION_LEVEL }
	},

	["rototaupe"] = {
		{ to = "minotaupe", level = FIRST_EVOLUTION_LEVEL }
	},

	["charpenti"] = {
		{ to = "ouvrifier", level = FIRST_EVOLUTION_LEVEL }
	},

	["tritonde"] = {
		{ to = "batracne", level = FIRST_EVOLUTION_LEVEL }
	},

	["larveyette"] = {
		{ to = "couverdure", level = FIRST_EVOLUTION_LEVEL }
	},

	["venipatte"] = {
		{ to = "scobolide", level = FIRST_EVOLUTION_LEVEL }
	},

	["doudouvet"] = {
		{ to = "farfaduvet", item = "sun_stone" }
	},

	["chlorobule"] = {
		{ to = "fragilady", item = "sun_stone" }
	},

	["bargantua"] = {
		{ to = "paragruel", level = FIRST_EVOLUTION_LEVEL }
	},

	["mascaiman"] = {
		{ to = "escroco", level = FIRST_EVOLUTION_LEVEL }
	},

	["darumarond"] = {
		{ to = "darumacho", level = FIRST_EVOLUTION_LEVEL }
	},

	["crabicoque"] = {
		{ to = "crabaraque", level = FIRST_EVOLUTION_LEVEL }
	},

	["baggiguane"] = {
		{ to = "baggaid", level = FIRST_EVOLUTION_LEVEL }
	},

	["tutafeh"] = {
		{ to = "tutankafer", level = FIRST_EVOLUTION_LEVEL },
		{ to = "tutetekri", level = FIRST_EVOLUTION_LEVEL }
	},

	["carapagos"] = {
		{ to = "megapagos", level = FIRST_EVOLUTION_LEVEL }
	},

	["arkeapti"] = {
		{ to = "aeropteryx", level = FIRST_EVOLUTION_LEVEL }
	},

	["miamiasme"] = {
		{ to = "miasmax", level = FIRST_EVOLUTION_LEVEL }
	},

	["zorua"] = {
		{ to = "zoroark", level = FIRST_EVOLUTION_LEVEL }
	},

	["chinchidou"] = {
		{ to = "pashmilla", item = "shiny_stone" }
	},

	["scrutella"] = {
		{ to = "mesmerella", level = FIRST_EVOLUTION_LEVEL }
	},

	["nucleos"] = {
		{ to = "meios", level = FIRST_EVOLUTION_LEVEL }
	},

	["meios"] = {
		{ to = "symbios", level = SECOND_EVOLUTION_LEVEL }
	},

	["couaneton"] = {
		{ to = "lakmecygne", level = FIRST_EVOLUTION_LEVEL }
	},

	["sorbebe"] = {
		{ to = "sorboul", level = FIRST_EVOLUTION_LEVEL }
	},

	["vivaldaim"] = {
		{ to = "haydaim", level = FIRST_EVOLUTION_LEVEL }
	},

	["carabing"] = {
		{ to = "lancargot", level = FIRST_EVOLUTION_LEVEL }
	},

	["trompignon"] = {
		{ to = "gaulet", level = FIRST_EVOLUTION_LEVEL }
	},

	["viskuse"] = {
		{ to = "moyade", level = FIRST_EVOLUTION_LEVEL }
	},

	["statitik"] = {
		{ to = "mygavolt", level = FIRST_EVOLUTION_LEVEL }
	},

	["grindur"] = {
		{ to = "noacier", level = FIRST_EVOLUTION_LEVEL }
	},

	["tic"] = {
		{ to = "clic", level = FIRST_EVOLUTION_LEVEL }
	},

	["anchwatt"] = {
		{ to = "lamperoie", level = FIRST_EVOLUTION_LEVEL }
	},

	["lewsor"] = {
		{ to = "neitram", level = FIRST_EVOLUTION_LEVEL }
	},

	["funecire"] = {
		{ to = "melancolux", level = FIRST_EVOLUTION_LEVEL }
	},

	["coupenotte"] = {
		{ to = "incisache", level = FIRST_EVOLUTION_LEVEL }
	},

	["polarhume"] = {
		{ to = "polagriffe", level = FIRST_EVOLUTION_LEVEL }
	},

	["escargaume"] = {
		{ to = "limaspeed", level = FIRST_EVOLUTION_LEVEL }
	},

	["kungfouine"] = {
		{ to = "shaofouine", level = FIRST_EVOLUTION_LEVEL }
	},

	["gringolem"] = {
		{ to = "golemastoc", level = FIRST_EVOLUTION_LEVEL }
	},

	["scalpion"] = {
		{ to = "scalproie", level = FIRST_EVOLUTION_LEVEL }
	},

	["furaiglon"] = {
		{ to = "gueriaigle", level = FIRST_EVOLUTION_LEVEL }
	},

	["vostourno"] = {
		{ to = "vaututrice", level = FIRST_EVOLUTION_LEVEL }
	},

	["solochi"] = {
		{ to = "diamat", level = FIRST_EVOLUTION_LEVEL }
	},

	["pyronille"] = {
		{ to = "pyrax", level = FIRST_EVOLUTION_LEVEL }
	},

	["sapereau"] = {
		{ to = "excavarenne", level = FIRST_EVOLUTION_LEVEL }
	},

	["passerouge"] = {
		{ to = "braisillon", level = FIRST_EVOLUTION_LEVEL }
	},

	["helionceau"] = {
		{ to = "nemelios", level = FIRST_EVOLUTION_LEVEL }
	},

	["flabebe"] = {
		{ to = "floette", level = FIRST_EVOLUTION_LEVEL }
	},

	["cabriolaine"] = {
		{ to = "chevroum", level = FIRST_EVOLUTION_LEVEL }
	},

	["pandespiegle"] = {
		{ to = "pandarbare", level = FIRST_EVOLUTION_LEVEL }
	},

	["psystigri"] = {
		{ to = "mistigrix", level = FIRST_EVOLUTION_LEVEL }
	},

	["monorpale"] = {
		{ to = "dimocles", level = FIRST_EVOLUTION_LEVEL }
	},

	["fluvetin"] = {
		{ to = "cocotine", item = "sachet" }
	},

	["sucroquin"] = {
		{ to = "cupcanaille", level = FIRST_EVOLUTION_LEVEL }
	},

	["sepiatop"] = {
		{ to = "sepiatroce", level = FIRST_EVOLUTION_LEVEL }
	},

	["opermine"] = {
		{ to = "golgopathe", level = FIRST_EVOLUTION_LEVEL }
	},

	["venalgue"] = {
		{ to = "kravarech", level = FIRST_EVOLUTION_LEVEL }
	},

	["flingouste"] = {
		{ to = "gamblast", level = FIRST_EVOLUTION_LEVEL }
	},

	["galvaran"] = {
		{ to = "iguolta", item = "sun_stone" }
	},

	["ptyranidur"] = {
		{ to = "rexillius", level = FIRST_EVOLUTION_LEVEL }
	},

	["amagara"] = {
		{ to = "dragmara", level = FIRST_EVOLUTION_LEVEL }
	},

	["mucuscule"] = {
		{ to = "colimucus", level = FIRST_EVOLUTION_LEVEL }
	},

	["brocelome"] = {
		{ to = "desseliande", level = FIRST_EVOLUTION_LEVEL }
	},

	["pitrouille"] = {
		{ to = "banshitrouye", level = FIRST_EVOLUTION_LEVEL }
	},

	["grelacon"] = {
		{ to = "seracrawl", level = FIRST_EVOLUTION_LEVEL }
	},

	["sonistrelle"] = {
		{ to = "bruyverne", level = FIRST_EVOLUTION_LEVEL }
	},

	["picassaut"] = {
		{ to = "piclairon", level = FIRST_EVOLUTION_LEVEL }
	},

	["manglouton"] = {
		{ to = "argouste", level = FIRST_EVOLUTION_LEVEL }
	},

	["larvibule"] = {
		{ to = "chrysapile", level = FIRST_EVOLUTION_LEVEL }
	},

	["crabagarre"] = {
		{ to = "crabominable", item = "ice_stone" }
	},

	["bombydou"] = {
		{ to = "rubombelle", level = FIRST_EVOLUTION_LEVEL }
	},

	["rocabot"] = {
		{ to = "lougaroc", level = FIRST_EVOLUTION_LEVEL }
	},

	["tiboudet"] = {
		{ to = "bourrinos", level = FIRST_EVOLUTION_LEVEL }
	},

	["araqua"] = {
		{ to = "tarenbulle", level = FIRST_EVOLUTION_LEVEL }
	},

	["mimantis"] = {
		{ to = "floramantis", level = FIRST_EVOLUTION_LEVEL }
	},

	["spododo"] = {
		{ to = "lampignon", level = FIRST_EVOLUTION_LEVEL }
	},

	["tritox"] = {
		{ to = "malamandre", level = FIRST_EVOLUTION_LEVEL }
	},

	["nounourson"] = {
		{ to = "chelours", level = FIRST_EVOLUTION_LEVEL }
	},

	["croquine"] = {
		{ to = "candine", level = FIRST_EVOLUTION_LEVEL }
	},

	["sovkipou"] = {
		{ to = "sarmurai", level = FIRST_EVOLUTION_LEVEL }
	},

	["bacabouh"] = {
		{ to = "trepassable", level = FIRST_EVOLUTION_LEVEL }
	},

	["bebecaille"] = {
		{ to = "ecaid", level = FIRST_EVOLUTION_LEVEL }
	},

	["rongourmand"] = {
		{ to = "rongrigou", level = FIRST_EVOLUTION_LEVEL }
	},

	["larvadar"] = {
		{ to = "coleodome", level = FIRST_EVOLUTION_LEVEL }
	},

	["goupilou"] = {
		{ to = "roublenard", level = FIRST_EVOLUTION_LEVEL }
	},

	["tournicoton"] = {
		{ to = "blancoton", level = FIRST_EVOLUTION_LEVEL }
	},

	["moumouton"] = {
		{ to = "moumouflon", level = FIRST_EVOLUTION_LEVEL }
	},

	["voltoutou"] = {
		{ to = "fulgudog", level = FIRST_EVOLUTION_LEVEL }
	},

	["charbi"] = {
		{ to = "wagomine", level = FIRST_EVOLUTION_LEVEL }
	},

	["verpom"] = {
		{ to = "pomdrapi", item = "tart_apple" },
		{ to = "pomdramour", level = FIRST_EVOLUTION_LEVEL }
	},

	["dunaja"] = {
		{ to = "dunaconda", level = FIRST_EVOLUTION_LEVEL }
	},

	["embrochet"] = {
		{ to = "hastacuda", level = FIRST_EVOLUTION_LEVEL }
	},

	["toxizap"] = {
		{ to = "salarsen", level = FIRST_EVOLUTION_LEVEL }
	},

	["grillepattes"] = {
		{ to = "scolocendre", level = FIRST_EVOLUTION_LEVEL }
	},

	["poulpaf"] = {
		{ to = "krakos", level = FIRST_EVOLUTION_LEVEL }
	},

	["theffroi"] = {
		{ to = "polthegeist", item = "chipped_pot" }
	},

	["bibichut"] = {
		{ to = "chapotus", level = FIRST_EVOLUTION_LEVEL }
	},

	["grimalin"] = {
		{ to = "fourbelin", level = FIRST_EVOLUTION_LEVEL }
	},

	["cremy"] = {
		{ to = "charmilly", level = FIRST_EVOLUTION_LEVEL }
	},

	["frissonille"] = {
		{ to = "beldeneige", level = FIRST_EVOLUTION_LEVEL }
	},

	["fantyrm"] = {
		{ to = "dispareptil", level = FIRST_EVOLUTION_LEVEL }
	},

	["gourmelet"] = {
		{ to = "fragroin", level = FIRST_EVOLUTION_LEVEL }
	},

	["tissenboule"] = {
		{ to = "filentrappe", level = FIRST_EVOLUTION_LEVEL }
	},

	["lilliterelle"] = {
		{ to = "gambex", level = FIRST_EVOLUTION_LEVEL }
	},

	["compagnol"] = {
		{ to = "famignol", level = FIRST_EVOLUTION_LEVEL }
	},

	["olivini"] = {
		{ to = "olivado", level = FIRST_EVOLUTION_LEVEL }
	},

	["charbambin"] = {
		{ to = "carmadura", level = FIRST_EVOLUTION_LEVEL },
		{ to = "malvalame", level = FIRST_EVOLUTION_LEVEL }
	},

	["zapetrel"] = {
		{ to = "fulgulairo", level = FIRST_EVOLUTION_LEVEL }
	},

	["grondogue"] = {
		{ to = "dogrino", level = FIRST_EVOLUTION_LEVEL }
	},

	["gribouraigne"] = {
		{ to = "tagtag", level = FIRST_EVOLUTION_LEVEL }
	},

	["virovent"] = {
		{ to = "virevorreur", level = FIRST_EVOLUTION_LEVEL }
	},

	["terracool"] = {
		{ to = "terracruel", level = FIRST_EVOLUTION_LEVEL }
	},

	["pimito"] = {
		{ to = "scovilain", item = "fire_stone" }
	},

	["leboulerou"] = {
		{ to = "berasca", level = FIRST_EVOLUTION_LEVEL }
	},

	["forgerette"] = {
		{ to = "forgella", level = FIRST_EVOLUTION_LEVEL }
	},

	["taupikeau"] = {
		{ to = "triopikeau", level = FIRST_EVOLUTION_LEVEL }
	},

	["dofin"] = {
		{ to = "superdofin", level = FIRST_EVOLUTION_LEVEL }
	},

	["vrombi"] = {
		{ to = "vrombotor", level = FIRST_EVOLUTION_LEVEL }
	},

	["germeclat"] = {
		{ to = "floreclat", level = FIRST_EVOLUTION_LEVEL }
	},

	["toutombe"] = {
		{ to = "tomberro", level = FIRST_EVOLUTION_LEVEL }
	},

	["mordudor"] = {
		{ to = "gromago", level = FIRST_EVOLUTION_LEVEL }
	},

	["chrysacier"] = {
		{ to = "papilusion", level = SECOND_EVOLUTION_LEVEL }
	},

	["coconfort"] = {
		{ to = "dardargnan", level = SECOND_EVOLUTION_LEVEL }
	},

	["roucoups"] = {
		{ to = "roucarnage", level = SECOND_EVOLUTION_LEVEL }
	},

	["pikachu"] = {
		{ to = "raichu", item = "thunder_stone" }
	},

	["nidorina"] = {
		{ to = "nidoqueen", item = "moon_stone" }
	},

	["nidorino"] = {
		{ to = "nidoking", item = "moon_stone" }
	},

	["melofee"] = {
		{ to = "melodelfe", item = "moon_stone" }
	},

	["nosferalto"] = {
		{ to = "nostenfer", level = SECOND_EVOLUTION_LEVEL }
	},

	["ortide"] = {
		{ to = "rafflesia", item = "leaf_stone" },
		{ to = "joliflor", item = "sun_stone" }
	},

	["tetarte"] = {
		{ to = "tartard", item = "water_stone" },
		{ to = "tarpaud", item = "kings_rock" }
	},

	["kadabra"] = {
		{ to = "alakazam", level = SECOND_EVOLUTION_LEVEL }
	},

	["machopeur"] = {
		{ to = "mackogneur", level = SECOND_EVOLUTION_LEVEL }
	},

	["boustiflor"] = {
		{ to = "empiflor", item = "leaf_stone" }
	},

	["gravalanch"] = {
		{ to = "grolem", level = SECOND_EVOLUTION_LEVEL }
	},

	["magneton"] = {
		{ to = "magnezone", item = "thunder_stone" }
	},

	["spectrum"] = {
		{ to = "ectoplasma", level = SECOND_EVOLUTION_LEVEL }
	},

	["rhinoferos"] = {
		{ to = "rhinastoc", item = "protector" }
	},

	["leveinard"] = {
		{ to = "leuphorie", item = "oval_stone" }
	},

	["hypocean"] = {
		{ to = "hyporoi", item = "dragon_scale" }
	},

	["magmar"] = {
		{ to = "maganon", item = "magmarizer" }
	},

	["draco"] = {
		{ to = "dracolosse", level = SECOND_EVOLUTION_LEVEL }
	},

	["togetic"] = {
		{ to = "togekiss", item = "shiny_stone" }
	},

	["lainergie"] = {
		{ to = "pharamp", level = SECOND_EVOLUTION_LEVEL }
	},

	["marill"] = {
		{ to = "azumarill", level = SECOND_EVOLUTION_LEVEL }
	},

	["floravol"] = {
		{ to = "cotovol", level = SECOND_EVOLUTION_LEVEL }
	},

	["ursaring"] = {
		{ to = "ursaking", level = SECOND_EVOLUTION_LEVEL }
	},

	["cochignon"] = {
		{ to = "mammochon", level = SECOND_EVOLUTION_LEVEL }
	},

	["porygon2"] = {
		{ to = "porygonz", item = "dubious_disc" }
	},

	["ymphect"] = {
		{ to = "tyranocif", level = SECOND_EVOLUTION_LEVEL }
	},

	["lineon"] = {
		{ to = "ixon", level = SECOND_EVOLUTION_LEVEL }
	},

	["armulys"] = {
		{ to = "charmillon", level = SECOND_EVOLUTION_LEVEL }
	},

	["blindalys"] = {
		{ to = "papinox", level = SECOND_EVOLUTION_LEVEL }
	},

	["lombre"] = {
		{ to = "ludicolo", item = "water_stone" }
	},

	["pifeuil"] = {
		{ to = "tengalice", item = "leaf_stone" }
	},

	["kirlia"] = {
		{ to = "gardevoir", level = SECOND_EVOLUTION_LEVEL },
		{ to = "gallame", item = "dawn_stone" }
	},

	["vigoroth"] = {
		{ to = "monaflemit", level = SECOND_EVOLUTION_LEVEL }
	},

	["ramboum"] = {
		{ to = "brouhabam", level = SECOND_EVOLUTION_LEVEL }
	},

	["galegon"] = {
		{ to = "galeking", level = SECOND_EVOLUTION_LEVEL }
	},

	["roselia"] = {
		{ to = "roserade", item = "shiny_stone" }
	},

	["vibraninf"] = {
		{ to = "libegon", level = SECOND_EVOLUTION_LEVEL }
	},

	["teraclope"] = {
		{ to = "noctunoir", item = "reaper_cloth" }
	},

	["phogleur"] = {
		{ to = "kaimorse", level = SECOND_EVOLUTION_LEVEL }
	},

	["drackhaus"] = {
		{ to = "drattak", level = SECOND_EVOLUTION_LEVEL }
	},

	["metang"] = {
		{ to = "metalosse", level = SECOND_EVOLUTION_LEVEL }
	},

	["etourvol"] = {
		{ to = "etouraptor", level = SECOND_EVOLUTION_LEVEL }
	},

	["luxio"] = {
		{ to = "luxray", level = SECOND_EVOLUTION_LEVEL }
	},

	["carmache"] = {
		{ to = "carchacrok", level = SECOND_EVOLUTION_LEVEL }
	},

	["ponchien"] = {
		{ to = "mastouffe", level = SECOND_EVOLUTION_LEVEL }
	},

	["colombeau"] = {
		{ to = "deflaisan", level = SECOND_EVOLUTION_LEVEL }
	},

	["geolithe"] = {
		{ to = "gigalithe", level = SECOND_EVOLUTION_LEVEL }
	},

	["ouvrifier"] = {
		{ to = "betochef", level = SECOND_EVOLUTION_LEVEL }
	},

	["batracne"] = {
		{ to = "crapustule", level = SECOND_EVOLUTION_LEVEL }
	},

	["couverdure"] = {
		{ to = "manternel", item = "leaf_stone" }
	},

	["scobolide"] = {
		{ to = "brutapode", level = SECOND_EVOLUTION_LEVEL }
	},

	["escroco"] = {
		{ to = "crocorible", level = SECOND_EVOLUTION_LEVEL }
	},

	["mesmerella"] = {
		{ to = "siderella", level = SECOND_EVOLUTION_LEVEL }
	},

	["sorboul"] = {
		{ to = "sorbouboul", level = SECOND_EVOLUTION_LEVEL }
	},

	["clic"] = {
		{ to = "cliticlic", level = SECOND_EVOLUTION_LEVEL }
	},

	["lamperoie"] = {
		{ to = "ohmassacre", item = "thunder_stone" }
	},

	["melancolux"] = {
		{ to = "lugulabre", item = "dusk_stone" }
	},

	["incisache"] = {
		{ to = "tranchodon", level = SECOND_EVOLUTION_LEVEL }
	},

	["scalproie"] = {
		{ to = "scalpereur", level = SECOND_EVOLUTION_LEVEL }
	},

	["diamat"] = {
		{ to = "trioxhydre", level = SECOND_EVOLUTION_LEVEL }
	},

	["braisillon"] = {
		{ to = "flambusard", level = SECOND_EVOLUTION_LEVEL }
	},

	["floette"] = {
		{ to = "florges", item = "shiny_stone" }
	},

	["dimocles"] = {
		{ to = "exagide", item = "dusk_stone" }
	},

	["colimucus"] = {
		{ to = "muplodocus", level = SECOND_EVOLUTION_LEVEL }
	},

	["piclairon"] = {
		{ to = "bazoucan", level = SECOND_EVOLUTION_LEVEL }
	},

	["chrysapile"] = {
		{ to = "lucanon", item = "thunder_stone" }
	},

	["candine"] = {
		{ to = "sucreine", level = SECOND_EVOLUTION_LEVEL }
	},

	["ecaid"] = {
		{ to = "ekaiser", level = SECOND_EVOLUTION_LEVEL }
	},

	["coleodome"] = {
		{ to = "astronelle", level = SECOND_EVOLUTION_LEVEL }
	},

	["wagomine"] = {
		{ to = "monthracite", level = SECOND_EVOLUTION_LEVEL }
	},

	["chapotus"] = {
		{ to = "sorcilence", level = SECOND_EVOLUTION_LEVEL }
	},

	["fourbelin"] = {
		{ to = "angoliath", level = SECOND_EVOLUTION_LEVEL }
	},

	["dispareptil"] = {
		{ to = "lanssorien", level = SECOND_EVOLUTION_LEVEL }
	},

	["olivado"] = {
		{ to = "arboliva", level = SECOND_EVOLUTION_LEVEL }
	},

	["forgella"] = {
		{ to = "forgelina", level = SECOND_EVOLUTION_LEVEL }
	},

	["pomdramour"] = {
		{ to = "pomdorochi", level = SECOND_EVOLUTION_LEVEL }
	},

	["minisange"] = {
		{ to = "bleuseille", level = FIRST_EVOLUTION_LEVEL }
	},

	["bleuseille"] = {
		{ to = "corvaillus", level = SECOND_EVOLUTION_LEVEL }
	},

	["caninos"] = {
		{ to = "arcanin", item = "fire_stone" }
	},

	["blizzi"] = {
		{ to = "blizzaroi", level = FIRST_EVOLUTION_LEVEL }
	},

	["poichigeon"] = {
		{ to = "colombeau", level = FIRST_EVOLUTION_LEVEL }
	},

	["type0"] = {
		{ to = "silvallie", level = SECOND_EVOLUTION_LEVEL }
	},

	["cosmog"] = {
		{ to = "cosmovum", level = FIRST_EVOLUTION_LEVEL }
	},

	["cosmovum"] = {
		{ to = "solgaleo", level = SECOND_EVOLUTION_LEVEL },
		{ to = "lunala", level = SECOND_EVOLUTION_LEVEL }
	},

	["khelocrok"] = {
		{ to = "torgamord", level = FIRST_EVOLUTION_LEVEL }
	},

	["charibari"] = {
		{ to = "pachyradjah", level = FIRST_EVOLUTION_LEVEL }
	},

	["duralugon"] = {
		{ to = "pondralugon", level = SECOND_EVOLUTION_LEVEL }
	}
}

Aeris.Evolution.Config = CFG

