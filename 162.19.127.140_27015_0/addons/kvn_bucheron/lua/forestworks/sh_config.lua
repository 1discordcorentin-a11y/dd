-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_config.lua











local FW = ForestWorks

FW.Config = {}
local C = FW.Config




C.Debug = false

C.DarkRP = {
	Enabled = true,


	AutoCreateJob = false,
	TeamGlobal = "TEAM_BUCHERON",
	Job = {
		Name = "Bûcheron",
		Command = "bucheron",
		Category = "Farm légal",
		Color = { 150, 92, 45 },
		Salary = 45,
		Max = 6,

		Models = { "models/player/group01/male_07.mdl", "models/player/group01/male_02.mdl", "models/player/group01/male_04.mdl", "models/player/group01/female_02.mdl" },
	},
}

C.Access = {
	RestrictTools = true,
	RestrictStations = true,
	AllowPaidOthers = false,
	StationFee = 75,
	StationPassTime = 600,
}






C.TestMode = {
	Enabled = false,
	Money = 1000000,
}

C.Standalone = {
	StartMoney = 250,
	MaxMoney = 100000000,
}

C.Keys = {


	Menu = 0,
	Drop = KEY_G,
}




C.Models = {

	Axe = "models/forestworks/tools/axe.mdl",
	LogCart = "models/forestworks/props/log_cart.mdl",
	Sawmill = "models/forestworks/machines/sawmill.mdl",
	Workbench = "models/forestworks/machines/workbench.mdl",
	SaplingStation = "models/forestworks/props/sapling_station.mdl",
	Log = "models/forestworks/resources/log.mdl",
	PlankBundle = "models/forestworks/resources/plank_bundle.mdl",


	AxeIron = "models/forestworks/tools/axe_iron.mdl",
	AxeSteel = "models/forestworks/tools/axe_steel.mdl",
	AxeReinforced = "models/forestworks/tools/axe_reinforced.mdl",
	AxeMaster = "models/forestworks/tools/axe_master.mdl",
	AxeLegend = "models/forestworks/tools/axe_legend.mdl",
	LogCartUpgraded = "models/forestworks/props/log_cart_upgraded.mdl",


	WoodBuyer = "models/forestworks/props/wood_buyer.mdl",
	Sapling = "models/forestworks/props/sapling.mdl",
	CutMark = "models/forestworks/resources/cut_mark.mdl",
	TreeBirch = "models/forestworks/trees/birch.mdl",
	TreeOak = "models/forestworks/trees/oak.mdl",
	TreeWalnut = "models/forestworks/trees/walnut.mdl",
	TreePoplar = "models/forestworks/trees/poplar.mdl",
	TreeEbony = "models/forestworks/trees/ebony.mdl",
	TreeMaple = "models/forestworks/trees/maple.mdl",
	TreeCherry = "models/forestworks/trees/cherry.mdl",


	ProductPallet = "models/forestworks/products/pallet.mdl",
	ProductCrate = "models/forestworks/products/crate.mdl",
	ProductBarricade = "models/forestworks/products/barricade.mdl",
	ProductChair = "models/forestworks/products/chair.mdl",
	ProductTable = "models/forestworks/products/table.mdl",
	ProductHandle = "models/forestworks/products/tool_handle.mdl",
	ProductKit = "models/forestworks/products/repair_kit.mdl",
	ProductBench = "models/forestworks/products/bench.mdl",
	ProductDoor = "models/forestworks/products/door.mdl",
	ProductBookshelf = "models/forestworks/products/bookshelf.mdl",
	ProductDresser = "models/forestworks/products/dresser.mdl",
	ProductBed = "models/forestworks/products/bed.mdl",
	ProductWardrobe = "models/forestworks/products/wardrobe.mdl",
	ProductCabinet = "models/forestworks/products/cabinet.mdl",


	Generator = "models/forestworks/machines/generator.mdl",
	Refiner = "models/forestworks/machines/refiner.mdl",
	RefinerRoller = "models/forestworks/machines/refiner_roller.mdl",
	Conveyor = "models/forestworks/machines/conveyor.mdl",
	ConveyorRoller = "models/forestworks/machines/conveyor_roller.mdl",
	Planter = "models/forestworks/props/planter.mdl",
	PlankRefined = "models/forestworks/resources/plank_refined.mdl",
	Trailer = "models/forestworks/trailer/trailer.mdl",
	TrailerHeavy = "models/forestworks/trailer/trailer_heavy.mdl",


	Stump = "models/forestworks/resources/stump.mdl",
	Notch = "models/forestworks/resources/notch.mdl",
	WoodChip = "models/forestworks/resources/wood_chip.mdl",

	WoodSplinter = "models/forestworks/resources/wood_splinter.mdl",
	BarkFlake = "models/forestworks/resources/bark_flake.mdl",
	ChipLitter = "models/forestworks/resources/chip_litter.mdl",

	PlanterGrass = "models/forestworks/props/planter_lawn.mdl",
	PlanterSwardA = "models/forestworks/props/planter_sward_a.mdl",
	PlanterSwardB = "models/forestworks/props/planter_sward_b.mdl",
	PlanterSwardC = "models/forestworks/props/planter_sward_c.mdl",
	PlanterSwardD = "models/forestworks/props/planter_sward_d.mdl",
	PlanterFar = "models/forestworks/props/planter_far.mdl",
	PlanterBorder = "models/forestworks/props/planter_border.mdl",

	SproutStem = "models/forestworks/resources/sprout_stem.mdl",
	SproutLeaf = "models/forestworks/resources/sprout_leaf.mdl",
	SproutTrue = "models/forestworks/resources/sprout_true.mdl",
	SproutNeedle = "models/forestworks/resources/sprout_needle.mdl",
	SeedAcorn = "models/forestworks/resources/seed_acorn.mdl",
	SeedNut = "models/forestworks/resources/seed_nut.mdl",
	SeedSamara = "models/forestworks/resources/seed_samara.mdl",
	SeedPit = "models/forestworks/resources/seed_pit.mdl",
	PlantPit = "models/forestworks/resources/plant_pit.mdl",
	PlantPile = "models/forestworks/resources/plant_pile.mdl",
	PlantMound = "models/forestworks/resources/plant_mound.mdl",
	SoilClod = "models/forestworks/resources/soil_clod.mdl",
	PlantStake = "models/forestworks/resources/plant_stake.mdl",
	PlanterIrrigationGrass = "models/forestworks/props/planter_irrigation_grass.mdl",
	LumberjackHat = "models/forestworks/npc/lumberjack_hat.mdl",
	Hammer = "models/forestworks/props/hammer.mdl",
	BenchSaw = "models/forestworks/props/bench_saw.mdl",
	BenchPlane = "models/forestworks/props/bench_plane.mdl",

	BenchSquare = "models/forestworks/props/bench_square.mdl",
	BenchPencil = "models/forestworks/props/bench_pencil.mdl",
	BenchNail = "models/forestworks/props/bench_nail.mdl",
	BenchRag = "models/forestworks/props/bench_rag.mdl",
	BenchOil = "models/forestworks/props/bench_oil.mdl",
	BenchCurl = "models/forestworks/props/bench_curl.mdl",
	BenchBuildBarricade = "models/forestworks/products/build_barricade.mdl",
	BenchBuildBed = "models/forestworks/products/build_bed.mdl",
	BenchBuildBench = "models/forestworks/products/build_bench.mdl",
	BenchBuildBookshelf = "models/forestworks/products/build_bookshelf.mdl",
	BenchBuildCabinet = "models/forestworks/products/build_cabinet.mdl",
	BenchBuildChair = "models/forestworks/products/build_chair.mdl",
	BenchBuildCrate = "models/forestworks/products/build_crate.mdl",
	BenchBuildDoor = "models/forestworks/products/build_door.mdl",
	BenchBuildDresser = "models/forestworks/products/build_dresser.mdl",
	BenchBuildHandle = "models/forestworks/products/build_handle.mdl",
	BenchBuildKit = "models/forestworks/products/build_kit.mdl",
	BenchBuildPallet = "models/forestworks/products/build_pallet.mdl",
	BenchBuildTable = "models/forestworks/products/build_table.mdl",
	BenchBuildWardrobe = "models/forestworks/products/build_wardrobe.mdl",


	PlanterRoots = "models/forestworks/props/planter_roots.mdl",
	PlanterIrrigation = "models/forestworks/props/planter_irrigation.mdl",
	SprinklerNozzle = "models/forestworks/props/sprinkler_nozzle.mdl",


	LogBuyer = "models/forestworks/props/log_buyer.mdl",
	LogDeck = "models/forestworks/machines/log_deck.mdl",
	SawLine = "models/forestworks/machines/sawline.mdl",
	SawLineHead = "models/forestworks/machines/sawline_head.mdl",
	SawLineBlade = "models/forestworks/machines/sawline_blade.mdl",

	SawLineCutter = "models/forestworks/machines/sawline_cutter.mdl",
	SawDust = "models/forestworks/machines/sawdust_pile.mdl",
	SawLineStrapper = "models/forestworks/machines/sawline_strapper.mdl",
	SawLineLift = "models/forestworks/machines/sawline_lift.mdl",
	SawLineStacker = "models/forestworks/machines/sawline_stacker.mdl",
	PlankBoard = "models/forestworks/resources/plank_board.mdl",

	SawLineTier1 = "models/forestworks/machines/sawline_tier1.mdl",
	SawLineTier2 = "models/forestworks/machines/sawline_tier2.mdl",
	SawLineTier3 = "models/forestworks/machines/sawline_tier3.mdl",
	SawLineTier4 = "models/forestworks/machines/sawline_tier4.mdl",
	SawLineTier5 = "models/forestworks/machines/sawline_tier5.mdl",
	SawLineGlass4 = "models/forestworks/machines/sawline_glass4.mdl",
	SawLineGlass5 = "models/forestworks/machines/sawline_glass5.mdl",
	SawLineGear = "models/forestworks/machines/sawline_gear.mdl",
	LogDeckKit3 = "models/forestworks/machines/log_deck_kit3.mdl",
	LogDeckKit4 = "models/forestworks/machines/log_deck_kit4.mdl",
	LogDeckKit5 = "models/forestworks/machines/log_deck_kit5.mdl",


	SawmillKit3 = "models/forestworks/machines/sawmill_kit3.mdl",
	SawmillKit4 = "models/forestworks/machines/sawmill_kit4.mdl",
	SawmillKit5 = "models/forestworks/machines/sawmill_kit5.mdl",
	RefinerKit3 = "models/forestworks/machines/refiner_kit3.mdl",
	RefinerKit4 = "models/forestworks/machines/refiner_kit4.mdl",
	RefinerKit5 = "models/forestworks/machines/refiner_kit5.mdl",
	ConveyorKit3 = "models/forestworks/machines/conveyor_kit3.mdl",
	ConveyorKit4 = "models/forestworks/machines/conveyor_kit4.mdl",
	ConveyorKit5 = "models/forestworks/machines/conveyor_kit5.mdl",
	HardHat = "models/forestworks/npc/hard_hat.mdl",
}











local SAWLINE_LEVELS = { 1, 5, 2, 3, 4 }

C.ModelSetup = {
	Axe = { scale = 1, angle = Angle(0, 0, 0) },
	Chainsaw = { scale = 1, angle = Angle(0, 0, 0) },
	LogCart = { scale = 1, angle = Angle(0, 0, 0), shadow = true, parts = {} },
	LogCartUpgraded = { shadow = true, parts = {} },
	Sawmill = {
		scale = 1, angle = Angle(0, 0, 0), shadow = true, levels = true,
		parts = {
			{ model = "models/forestworks/machines/sawmill_blade.mdl", pos = Vector(0, 0, 40), spin = Angle(0, 0, 620) },
			{ model = "models/forestworks/machines/sawmill_roller.mdl", pos = Vector(4, -52, 36.2), spin = Angle(0, 0, 260) },
			{ model = "models/forestworks/machines/sawmill_roller.mdl", pos = Vector(4, -30, 36.2), spin = Angle(0, 0, 260) },
			{ model = "models/forestworks/machines/sawmill_roller.mdl", pos = Vector(4, 30, 36.2), spin = Angle(0, 0, 260) },
			{ model = "models/forestworks/machines/sawmill_roller.mdl", pos = Vector(4, 52, 36.2), spin = Angle(0, 0, 260) },
		},
	},
	Workbench = { scale = 1, angle = Angle(0, 0, 0), shadow = true },
	SaplingStation = { scale = 1, angle = Angle(0, 0, 0), shadow = true },
	WoodBuyer = { shadow = true },
	Log = { scale = 1, angle = Angle(0, 0, 0), skins = true },
	PlankBundle = { scale = 1, angle = Angle(0, 0, 0), skins = true },
	Sapling = { origin = true },
	TreeBirch = { origin = true },
	TreeOak = { origin = true },
	TreeWalnut = { origin = true },
	TreePoplar = { origin = true },
	TreeEbony = { origin = true },
	TreeMaple = { origin = true },
	TreeCherry = { origin = true },
	ProductPallet = { shadow = true },
	ProductCrate = { shadow = true },
	ProductBarricade = { shadow = true },
	ProductChair = { shadow = true },
	ProductTable = { shadow = true },
	ProductBench = { shadow = true }, ProductDoor = { shadow = true }, ProductBookshelf = { shadow = true },
	ProductDresser = { shadow = true }, ProductBed = { shadow = true }, ProductWardrobe = { shadow = true }, ProductCabinet = { shadow = true },
	Generator = { shadow = true },
	Refiner = {
		shadow = true, levels = true,
		parts = {
			{ model = "models/forestworks/machines/refiner_roller.mdl", pos = Vector(0, -9, 33), spin = Angle(0, 0, 540) },
			{ model = "models/forestworks/machines/refiner_roller.mdl", pos = Vector(0, 9, 33), spin = Angle(0, 0, -540) },
		},
	},
	Conveyor = { shadow = true, levels = true, parts = {} },
	Planter = { shadow = true },
	PlankRefined = { skins = true },
	Stump = { origin = true, skins = true },
	Notch = { origin = true, skins = true },
	CutMark = { origin = true },
	WoodChip = { origin = true, skins = true },
	WoodSplinter = { origin = true, skins = true },
	BarkFlake = { origin = true, skins = true },
	ChipLitter = { origin = true, skins = true },
	PlanterGrass = { origin = true },
	PlanterSwardA = { origin = true },
	PlanterSwardB = { origin = true },
	PlanterSwardC = { origin = true },
	PlanterSwardD = { origin = true },
	PlanterFar = { origin = true },
	PlanterBorder = { origin = true },
	SproutStem = { origin = true },
	SproutLeaf = { origin = true },
	SproutTrue = { origin = true },
	SproutNeedle = { origin = true },
	SeedAcorn = { origin = true },
	SeedNut = { origin = true },
	SeedSamara = { origin = true },
	SeedPit = { origin = true },
	PlantPit = { origin = true },
	PlantPile = { origin = true },
	PlantMound = { origin = true },
	SoilClod = { origin = true },
	PlantStake = { origin = true },
	PlanterIrrigationGrass = { origin = true },
	LumberjackHat = { origin = true },
	Hammer = { origin = true },
	BenchSaw = { origin = true },
	BenchPlane = { origin = true },
	BenchSquare = { origin = true },
	BenchPencil = { origin = true },
	BenchNail = { origin = true },
	BenchRag = { origin = true },
	BenchOil = { origin = true },
	BenchCurl = { origin = true },
	BenchBuildBarricade = { origin = true },
	BenchBuildBed = { origin = true },
	BenchBuildBench = { origin = true },
	BenchBuildBookshelf = { origin = true },
	BenchBuildCabinet = { origin = true },
	BenchBuildChair = { origin = true },
	BenchBuildCrate = { origin = true },
	BenchBuildDoor = { origin = true },
	BenchBuildDresser = { origin = true },
	BenchBuildHandle = { origin = true },
	BenchBuildKit = { origin = true },
	BenchBuildPallet = { origin = true },
	BenchBuildTable = { origin = true },
	BenchBuildWardrobe = { origin = true },
	PlanterRoots = { origin = true },
	PlanterIrrigation = { origin = true },
	SprinklerNozzle = { origin = true },
	LogBuyer = { shadow = true },
	LogDeck = { shadow = true, levels = true },
	SawLine = { shadow = true, levels = SAWLINE_LEVELS, parts = {} },
	SawLineHead = { origin = true, levels = SAWLINE_LEVELS },
	SawLineStrapper = { origin = true, levels = SAWLINE_LEVELS },
	SawLineBlade = { levels = SAWLINE_LEVELS },
	SawLineCutter = { origin = true, levels = SAWLINE_LEVELS },
	SawDust = { origin = true },
	SawLineLift = { origin = true, levels = SAWLINE_LEVELS },
	SawLineStacker = { origin = true, levels = SAWLINE_LEVELS },
	PlankBoard = { origin = true, skins = true },
	SawLineTier1 = { origin = true },
	SawLineTier2 = { origin = true },
	SawLineTier3 = { origin = true },
	SawLineTier4 = { origin = true },
	SawLineTier5 = { origin = true },
	SawLineGlass4 = { origin = true },
	SawLineGlass5 = { origin = true },
	SawLineGear = { origin = true },
	LogDeckKit3 = { origin = true },
	LogDeckKit4 = { origin = true },
	LogDeckKit5 = { origin = true },
	SawmillKit3 = { origin = true },
	SawmillKit4 = { origin = true },
	SawmillKit5 = { origin = true },
	RefinerKit3 = { origin = true },
	RefinerKit4 = { origin = true },
	RefinerKit5 = { origin = true },
	ConveyorKit3 = { origin = true },
	ConveyorKit4 = { origin = true },
	ConveyorKit5 = { origin = true },
	HardHat = { origin = true },

	Trailer = { origin = true, shadow = true, parts = {} },
	TrailerHeavy = { origin = true, shadow = true, parts = {} },
}

for _, key in ipairs({ "Trailer", "TrailerHeavy" }) do
	for _, x in ipairs({ -24, 24 }) do
		for _, y in ipairs({ -54, 54 }) do
			table.insert(C.ModelSetup[key].parts, { model = "models/forestworks/trailer/trailer_wheel.mdl", pos = Vector(x, y, 12.6), roll = true })
		end
	end
end


for key, wheel in pairs({ LogCart = "cart_wheel", LogCartUpgraded = "cart_wheel_upgraded" }) do
	for _, x in ipairs({ -22, 27 }) do
		for _, y in ipairs({ -19.3, 19.3 }) do
			table.insert(C.ModelSetup[key].parts, { model = "models/forestworks/props/" .. wheel .. ".mdl", pos = Vector(x, y, 9.1), roll = true })
		end
	end
end


for index = 0, 8 do
	table.insert(C.ModelSetup.SawLine.parts, { model = "models/forestworks/machines/conveyor_roller.mdl", pos = Vector(-22 + index * 9, 0, 31.4), spin = Angle(480, 0, 0) })
end

for _, x in ipairs({ 54, 92 }) do
	table.insert(C.ModelSetup.SawLine.parts, { model = "models/forestworks/machines/conveyor_roller.mdl", pos = Vector(x, 0, 39.4), spin = Angle(-480, 0, 0) })
end


for index = 0, 8 do
	table.insert(C.ModelSetup.Conveyor.parts, { model = "models/forestworks/machines/conveyor_roller.mdl", pos = Vector(-50 + index * 12.5, 0, 27.4), spin = Angle(480, 0, 0) })
end







C.Fallbacks = {
	Axe = {
		{ model = "models/props_forest/axe.mdl", angle = Angle(0, 0, -90) },
		{ model = "models/props_mining/pickaxe01.mdl", scale = 0.8 },
		{ model = "models/props_junk/shovel01a.mdl", scale = 0.55, angle = Angle(0, 0, 180) },
	},
	Chainsaw = {
		{
			model = "models/props_junk/gascan001a.mdl", scale = Vector(0.7, 0.45, 0.45), color = { 255, 120, 60 },
			parts = {
				{ model = "models/props_debris/wood_board04a.mdl", pos = Vector(0, 0, 26), angle = Angle(0, 90, 0), scale = Vector(0.5, 0.55, 0.42), color = { 80, 82, 88 }, material = "models/debug/debugwhite" },
				{ model = "models/props_c17/trappropeller_engine.mdl", pos = Vector(0, 0, 10), scale = 0.22 },
			},
		},
	},
	LogCart = {
		{ model = "models/props_junk/pushcart01a.mdl" },
		{ model = "models/props_wasteland/laundry_cart001.mdl", scale = 0.8 },
	},
	Sawmill = {
		{
			model = "models/props_wasteland/cafeteria_table001a.mdl", scale = Vector(1.25, 1, 1.05), color = { 190, 175, 160 },
			parts = {
				{ model = "models/props_junk/sawblade001a.mdl", pos = Vector(0, 0, 40), angle = Angle(90, 0, 0), scale = 0.85, spin = Angle(0, 620, 0) },
				{ model = "models/props_pipes/pipe02_straight01_short.mdl", pos = Vector(8, -30, 36), angle = Angle(0, 90, 0), scale = Vector(0.7, 1, 0.7), spin = Angle(260, 0, 0) },
				{ model = "models/props_pipes/pipe02_straight01_short.mdl", pos = Vector(8, 26, 36), angle = Angle(0, 90, 0), scale = Vector(0.7, 1, 0.7), spin = Angle(260, 0, 0) },
				{ model = "models/props_c17/trappropeller_engine.mdl", pos = Vector(-8, -52, 46), scale = 0.7 },
			},
		},
	},
	Workbench = {
		{
			model = "models/props_c17/furnituretable002a.mdl",
			parts = {
				{ model = "models/props_c17/tools_wrench01a.mdl", pos = Vector(6, -14, 38), angle = Angle(0, 30, 0) },
				{ model = "models/props_debris/wood_board04a.mdl", pos = Vector(-8, 4, 38.6), angle = Angle(90, 90, 0), scale = Vector(1, 1, 0.7) },
				{ model = "models/props_junk/cardboard_box003a.mdl", pos = Vector(-4, 22, 43), scale = 0.7 },
			},
		},
	},
	SaplingStation = {
		{
			model = "models/props_junk/wood_crate002a.mdl", scale = Vector(1, 1, 0.65),
			parts = {
				{ model = "models/props_junk/terracotta01.mdl", pos = Vector(2, -20, 32) },
				{ model = "models/props_foliage/shrub_01a.mdl", pos = Vector(2, -20, 48), scale = 0.32 },
				{ model = "models/props_junk/terracotta01.mdl", pos = Vector(-4, 4, 31), scale = 0.8 },
				{ model = "models/props_foliage/shrub_01a.mdl", pos = Vector(-4, 4, 44), scale = 0.25 },
				{ model = "models/props_junk/metalbucket01a.mdl", pos = Vector(4, 24, 32), scale = 0.6 },
			},
		},
	},
	WoodBuyer = {
		{
			model = "models/props_wasteland/controlroom_desk001b.mdl",
			parts = {
				{ model = "models/props_lab/clipboard.mdl", pos = Vector(4, -24, 34.8), angle = Angle(0, 20, 0) },
				{ model = "models/props_junk/wood_pallet001a.mdl", pos = Vector(-24, 0, 38), angle = Angle(90, 0, 0) },
				{ model = "models/props_junk/cardboard_box003a.mdl", pos = Vector(-4, 30, 41) },
			},
		},
	},
	Log = {
		{ model = "models/props_forest/forest_log01.mdl", scale = Vector(0.113, 0.45, 0.45) },
		{ model = "models/props_docks/dock01_pole01a_128.mdl", scale = Vector(0.9, 0.9, 0.5), angle = Angle(90, 0, 0) },
	},
	PlankBundle = {
		{
			model = "models/props_phx/construct/wood/wood_boardx2.mdl", scale = Vector(0.625, 2.3, 1.25),
			parts = {
				{ model = "models/props_phx/construct/wood/wood_boardx2.mdl", pos = Vector(0, 0, 6.9), scale = Vector(0.6, 2.1, 1.2), color = { 235, 215, 190 } },
				{ model = "models/props_phx/construct/wood/wood_boardx2.mdl", pos = Vector(0, 0, 11.6), scale = Vector(0.57, 1.9, 1.2) },
			},
		},
		{ model = "models/props_junk/wood_pallet001a.mdl", scale = Vector(0.3, 0.8, 1.7), angle = Angle(0, 90, 0) },
	},
	TreePine = {
		{ model = "models/props_foliage/tree_pine04.mdl", scale = 0.78, origin = true },
		{ model = "models/props_foliage/tree_pine06.mdl", origin = true },
		{ model = "models/forestworks/trees/pine.mdl", origin = true },
		{ model = "models/props_foliage/tree_poplar_01.mdl", scale = 0.4, origin = true },
	},
	TreeBirch = {
		{ model = "models/props_foliage/tree_springers_01a.mdl", origin = true, color = { 255, 255, 235 } },
		{ model = "models/props_foliage/tree_deciduous_01a.mdl", origin = true },
	},
	TreeOak = {
		{ model = "models/props_foliage/tree_deciduous_01a.mdl", scale = Vector(1.55, 1.55, 1.2), origin = true, color = { 215, 235, 190 } },
	},
	TreeWalnut = {
		{ model = "models/props_foliage/tree_deciduous_03a.mdl", scale = Vector(1.6, 1.6, 1.7), origin = true, color = { 170, 145, 125 } },
	},
	TreePoplar = {
		{ model = "models/props_foliage/tree_poplar_01.mdl", scale = 0.45, origin = true },
		{ model = "models/props_foliage/tree_springers_01a.mdl", origin = true },
	},
	TreeEbony = {
		{ model = "models/props_foliage/tree_deciduous_01a.mdl", scale = Vector(1.4, 1.4, 1.3), origin = true, color = { 90, 80, 75 } },
	},
	TreeMaple = {
		{ model = "models/props_foliage/tree_deciduous_02a.mdl", scale = Vector(1.3, 1.3, 1.25), origin = true, color = { 255, 175, 120 } },
		{ model = "models/props_foliage/tree_deciduous_01a.mdl", scale = Vector(1.3, 1.3, 1.2), origin = true, color = { 255, 175, 120 } },
	},
	TreeCherry = {
		{ model = "models/props_foliage/tree_deciduous_01a.mdl", scale = Vector(1.2, 1.2, 1.1), origin = true, color = { 255, 205, 215 } },
	},
	Sapling = {
		{ model = "models/props_foliage/shrub_01a.mdl", origin = true },
	},
	LogBuyer = {
		{
			model = "models/props_wasteland/controlroom_desk001b.mdl",
			parts = { { model = "models/props_forest/forest_log01.mdl", pos = Vector(-6, 52, 10), scale = Vector(0.1, 0.4, 0.4) } },
		},
	},
	ProductPallet = { { model = "models/props_junk/wood_pallet001a.mdl" } },
	ProductCrate = { { model = "models/props_junk/wood_crate001a.mdl" } },
	ProductBarricade = { { model = "models/props_wasteland/barricade002a.mdl" } },
	ProductChair = { { model = "models/props_c17/furniturechair001a.mdl" } },
	ProductTable = { { model = "models/props_c17/furnituretable001a.mdl" } },
	ProductBench = { { model = "models/props_c17/bench01a.mdl" } },
	ProductDoor = { { model = "models/props_c17/door01_left.mdl" } },
	ProductBookshelf = { { model = "models/props_c17/furnitureshelf001a.mdl" } },
	ProductDresser = { { model = "models/props_c17/furnituredrawer001a.mdl" } },
	ProductBed = { { model = "models/props_c17/furniturebed001a.mdl" } },
	ProductWardrobe = { { model = "models/props_c17/furniturecupboard001a.mdl" } },
	ProductCabinet = { { model = "models/props_c17/furniturecupboard001a.mdl" } },
	ProductHandle = { { model = "models/props_junk/shovel01a.mdl", scale = 0.5 } },
	ProductKit = { { model = "models/props_junk/cardboard_box003a.mdl" } },
	Generator = {
		{
			model = "models/props_c17/trappropeller_engine.mdl", scale = 1.1,
			parts = { { model = "models/props_lab/monitor01b.mdl", pos = Vector(0, 0, 40), scale = 0.5 } },
		},
	},
	Refiner = { { model = "models/props_wasteland/laundry_washer003.mdl", scale = 0.7 } },
	RefinerRoller = { { model = "models/props_pipes/pipe02_straight01_short.mdl", angle = Angle(0, 90, 0), scale = 0.5 } },
	Conveyor = { { model = "models/props_phx/construct/metal_plate1x2.mdl", scale = Vector(0.9, 0.5, 1), color = { 90, 90, 95 } } },
	SawLine = { { model = "models/props_phx/construct/metal_plate1x2.mdl", scale = Vector(3.3, 1.1, 1), color = { 80, 82, 88 } } },
	SawLineHead = { { model = "models/props_c17/trappropeller_engine.mdl", scale = 0.45, origin = true } },
	SawLineBlade = { { model = "models/props_junk/sawblade001a.mdl", angle = Angle(0, 0, 90), scale = 0.8 } },
	LogDeck = {
		{
			model = "models/props_phx/construct/metal_plate1x2.mdl", scale = Vector(1.2, 0.6, 1), color = { 90, 90, 95 },
			parts = {
				{ model = "models/props_docks/dock01_pole01a_128.mdl", pos = Vector(-70, -22, 28), angle = Angle(0, 0, 0), scale = Vector(0.5, 0.5, 0.4) },
				{ model = "models/props_docks/dock01_pole01a_128.mdl", pos = Vector(-70, 22, 28), angle = Angle(0, 0, 0), scale = Vector(0.5, 0.5, 0.4) },
			},
		},
	},
	ConveyorRoller = { { model = "models/props_pipes/pipe02_straight01_short.mdl", angle = Angle(0, 90, 0), scale = 0.4 } },
	Planter = { { model = "models/props_junk/wood_pallet001a.mdl", scale = Vector(6.6, 5, 1) } },
	PlankRefined = { { model = "models/props_phx/construct/wood/wood_boardx2.mdl", scale = Vector(0.6, 2.2, 1.1), color = { 245, 225, 195 } } },
	Trailer = { { model = "models/props_wasteland/cargo_container01.mdl", scale = Vector(0.5, 0.42, 0.2) } },
	TrailerHeavy = { { model = "models/props_wasteland/cargo_container01.mdl", scale = Vector(0.5, 0.42, 0.24) } },
}


for _, key in ipairs({ "AxeIron", "AxeSteel", "AxeReinforced", "AxeMaster", "AxeLegend" }) do C.Fallbacks[key] = table.Copy(C.Fallbacks.Axe) end
C.Fallbacks.ChainsawMaster = table.Copy(C.Fallbacks.Chainsaw)
C.Fallbacks.LogCartUpgraded = table.Copy(C.Fallbacks.LogCart)


C.EmergencyModel = "models/props_junk/wood_crate001a.mdl"


C.Bounds = {
	Log = Vector(64, 16, 16),
	PlankBundle = Vector(60, 20, 14),
	LogCart = Vector(81, 46, 42),
	Sawmill = Vector(54, 132, 56),
	Workbench = Vector(40, 68, 40),
	SaplingStation = Vector(40, 68, 34),
	WoodBuyer = Vector(60, 132, 118),
	LogBuyer = Vector(70, 150, 118),
	Generator = Vector(44, 64, 66),
	Refiner = Vector(46, 92, 48),
	Conveyor = Vector(112, 48, 34),
	LogDeck = Vector(150, 60, 44),
	SawLine = Vector(316, 100, 56),
	Planter = Vector(480, 480, 12),
	PlanterGrass = Vector(480, 480, 6),
	LogBuyer = Vector(64, 132, 84),
	Trailer = Vector(200, 100, 40),
	TrailerHeavy = Vector(200, 100, 40),
}








C.ToolMount = {
	Axe = {
		world = Vector(3.1, -1.8, 6), angle = Angle(0, 0, 180),
		view = Vector(4.5, -0.4, 7.8), viewAngle = Angle(0, -52, 167),
		viewOffset = Vector(5, -4.5, -2.5), viewTilt = Angle(0, 0, 0), fov = 60,
	},
	Chainsaw = {
		world = Vector(0.5, -1.2, 1), angle = Angle(90, 0, 0),
		view = Vector(1.5, -1.5, 1), viewAngle = Angle(90, 0, 0),
		viewOffset = Vector(6, -15.5, -6.5), viewTilt = Angle(-7, 27, -12), fov = 64,
	},
}


C.ViewModels = {
	View = "models/weapons/c_crowbar.mdl",
	World = "models/weapons/w_crowbar.mdl",
	ChainsawView = "models/weapons/c_smg1.mdl",
	ChainsawWorld = "models/weapons/w_smg1.mdl",
}


C.Icons = { Path = "forestworks/icons/" }



C.Resources = {
	Send = false,
	Folders = { "models/forestworks", "materials/models/forestworks", "materials/forestworks", "sound/forestworks" },
}




C.Sounds = {
	BenchHit = { "physics/wood/wood_box_impact_hard4.wav", "physics/wood/wood_box_impact_hard5.wav" },
	BenchPart = { "physics/wood/wood_plank_impact_soft1.wav", "physics/wood/wood_plank_impact_soft2.wav", "physics/wood/wood_plank_impact_soft3.wav" },
	BenchOffcut = { "physics/wood/wood_solid_impact_soft1.wav", "physics/wood/wood_solid_impact_soft2.wav", "physics/wood/wood_solid_impact_soft3.wav" },
	BenchSaw = { "forestworks/bench/saw_1.wav", "forestworks/bench/saw_2.wav" },
	BenchPlane = { "forestworks/bench/plane_1.wav", "forestworks/bench/plane_2.wav" },
	CartGrab = { "physics/wood/wood_plank_impact_soft1.wav", "physics/metal/metal_solid_impact_soft1.wav" },
	CartRoll = { "physics/wood/wood_plank_impact_soft2.wav", "physics/wood/wood_box_impact_soft3.wav" },


	ChopPull = {},
	Swing = { "forestworks/axe/whoosh_1.wav", "forestworks/axe/whoosh_2.wav", "forestworks/axe/whoosh_3.wav" },
	Chop = { "forestworks/axe/hit_1.wav", "forestworks/axe/hit_2.wav", "forestworks/axe/hit_3.wav", "forestworks/axe/hit_4.wav", "forestworks/axe/hit_5.wav" },
	Critical = { "forestworks/axe/clean_1.wav", "forestworks/axe/clean_2.wav", "forestworks/axe/clean_3.wav", "forestworks/axe/clean_4.wav" },

	ChopBite = {},
	Saw = { "npc/manhack/grind1.wav", "npc/manhack/grind2.wav", "npc/manhack/grind3.wav" },
	TreeCrack = { "forestworks/axe/creak_1.wav", "forestworks/axe/creak_2.wav", "forestworks/axe/creak_3.wav" },
	TreeStrain = { "physics/wood/wood_strain2.wav", "physics/wood/wood_strain3.wav", "physics/wood/wood_strain4.wav" },
	TreeFell = { "forestworks/axe/fell.wav" },
	TreeLand = { "physics/wood/wood_crate_break3.wav", "physics/wood/wood_box_break1.wav" },
	LogSplit = { "physics/wood/wood_plank_break3.wav", "physics/wood/wood_plank_break4.wav" },

	CarryBend = { "npc/combine_soldier/gear1.wav", "npc/combine_soldier/gear2.wav" },
	CarryGrab = { "physics/wood/wood_solid_impact_soft1.wav", "physics/wood/wood_solid_impact_soft2.wav", "physics/wood/wood_solid_impact_soft3.wav" },
	CarryGrabPlank = { "physics/wood/wood_plank_impact_soft1.wav", "physics/wood/wood_plank_impact_soft2.wav", "physics/wood/wood_plank_impact_soft3.wav" },
	CarrySettle = { "physics/body/body_medium_impact_soft1.wav", "physics/body/body_medium_impact_soft2.wav", "physics/body/body_medium_impact_soft5.wav" },
	Pickup = { "physics/wood/wood_box_impact_soft1.wav", "physics/wood/wood_box_impact_soft2.wav" },
	Drop = { "physics/wood/wood_plank_impact_soft1.wav", "physics/wood/wood_plank_impact_soft2.wav" },
	MachineLoop = { "ambient/machines/engine1.wav" },
	MachineDone = { "ambient/machines/spindown.wav" },
	Craft = { "physics/wood/wood_box_impact_hard1.wav", "physics/wood/wood_box_impact_hard2.wav" },
	Plant = { "player/footsteps/dirt1.wav", "player/footsteps/dirt3.wav" },

	PlantMark = { "physics/wood/wood_plank_impact_hard1.wav", "physics/wood/wood_plank_impact_hard2.wav" },
	PlantDig = { "player/footsteps/dirt2.wav", "player/footsteps/dirt4.wav" },
	PlantSeed = { "physics/wood/wood_plank_impact_soft3.wav" },
	PlantCover = { "player/footsteps/sand1.wav", "player/footsteps/sand2.wav" },
	PlantPat = { "player/footsteps/dirt1.wav", "player/footsteps/dirt3.wav" },
	Water = { "ambient/water/water_splash1.wav", "ambient/water/water_splash2.wav" },
	Money = { "items/ammo_pickup.wav" },
	LevelUp = { "garrysmod/save_load1.wav" },
	Notify = { "ui/buttonclickrelease.wav" },
	Error = { "buttons/button10.wav" },
	GeneratorLoop = { "vehicles/diesel_loop2.wav" },
	GeneratorStart = { "vehicles/airboat/fan_motor_start1.wav" },
	GeneratorStop = { "vehicles/airboat/fan_motor_shut_off1.wav" },
	RefinerLoop = { "ambient/machines/spin_loop.wav" },
	ConveyorLoop = { "vehicles/crane/crane_turn_loop2.wav" },
	Buy = { "items/ammo_pickup.wav" },
	Upgrade = { "forestworks/upgrade_axe.wav" },
}





C.Ambient = {
	Enabled = true,
	Radius = 1400,
	MinTrees = 3,
	Gap = { 9, 24 },
	Volume = 0.3,
	Sets = {
		{ weight = 4, level = 60, pitch = { 92, 108 }, sounds = { "ambient/wind/wind_snippet1.wav", "ambient/wind/wind_snippet2.wav", "ambient/wind/wind_snippet3.wav", "ambient/wind/wind_snippet4.wav", "ambient/wind/wind_snippet5.wav" } },
		{ weight = 4, level = 62, pitch = { 96, 112 }, sounds = { "ambient/levels/coast/coastbird1.wav", "ambient/levels/coast/coastbird2.wav", "ambient/levels/coast/coastbird3.wav", "ambient/levels/coast/coastbird4.wav", "ambient/levels/coast/coastbird5.wav", "ambient/levels/coast/coastbird6.wav", "ambient/levels/coast/coastbird7.wav" } },
		{ weight = 1, level = 64, pitch = { 90, 105 }, sounds = { "npc/crow/idle1.wav", "npc/crow/idle2.wav", "npc/crow/idle3.wav", "npc/crow/idle4.wav" } },
		{ weight = 2, level = 58, pitch = { 70, 90 }, sounds = { "physics/wood/wood_strain2.wav", "physics/wood/wood_strain3.wav", "physics/wood/wood_strain4.wav" } },
	},
}

C.Effects = {
	ChipMaterials = { "effects/fleck_wood1", "effects/fleck_wood2" },
	Chips = 9,
	CriticalChips = 16,
	BiteSplinters = 4,
	BiteSplintersStrong = 7,
	MaxDistance = 1500,
	WoodChips = 4, WoodChipsStrong = 7, WoodChipsSplit = 14,
	Litter = true,
	WoodChipMax = 90, WoodChipLife = 20,
	LeafMaterials = { "effects/fleck_cement1", "effects/fleck_cement2" },
	DustMaterial = "particle/particle_smokegrenade",
	LeafColors = {
		pine = { 70, 105, 55 }, birch = { 150, 185, 85 }, oak = { 95, 135, 60 },
		walnut = { 105, 130, 55 }, poplar = { 160, 190, 100 }, ebony = { 45, 80, 45 },
		maple = { 205, 95, 40 }, cherry = { 235, 160, 180 },
	},
	FallImpactAt = 0.84,

	GroundChips = 2,
	GroundChipLife = 75,
	GroundChipMax = 240,
}





C.SpeciesOrder = { "pine", "birch", "oak", "walnut", "poplar", "ebony", "maple", "cherry" }

C.SpeciesMenuOrder = { "poplar", "pine", "birch", "maple", "oak", "cherry", "walnut", "ebony" }








C.Species = {
	pine = {
		Health = 135, LogHealth = 36, Yield = 3, MaxYield = 4, Weight = 28, Rarity = 46,
		LogPrice = 24, PlankPrice = 10.8, Planks = 3, SeedPrice = 160, RefinedPrice = 35.4,
		Regrow = 240, Growth = 75, XPMultiplier = 1,
		Model = "TreePine", BarkRadius = 14, TrunkRadius = 16, Height = 450, FallenLength = 200, Color = { 205, 165, 110 },
	},
	birch = {
		Health = 160, LogHealth = 40, Yield = 3, MaxYield = 4, Weight = 24, Rarity = 30,
		LogPrice = 40, PlankPrice = 16.4, Planks = 3, SeedPrice = 200, RefinedPrice = 44.7,
		Regrow = 270, Growth = 120, XPMultiplier = 1.1,
		Model = "TreeBirch", BarkRadius = 8.5, TrunkRadius = 12, Height = 435, FallenLength = 190, Color = { 235, 225, 200 },
	},
	oak = {
		Health = 245, LogHealth = 60, Yield = 4, MaxYield = 5, Weight = 46, Rarity = 18,
		LogPrice = 92, PlankPrice = 29.2, Planks = 4, SeedPrice = 320, RefinedPrice = 35.7,
		Regrow = 420, Growth = 180, XPMultiplier = 1.4,
		Model = "TreeOak", BarkRadius = 15, TrunkRadius = 17, Height = 520, FallenLength = 220, Color = { 170, 125, 75 },
	},
	walnut = {
		Health = 350, LogHealth = 76, Yield = 3, MaxYield = 4, Weight = 54, Rarity = 6,
		LogPrice = 164, PlankPrice = 51.2, Planks = 4, SeedPrice = 505, RefinedPrice = 74.8,
		Regrow = 600, Growth = 270, XPMultiplier = 1.8,
		Model = "TreeWalnut", BarkRadius = 12, TrunkRadius = 15, Height = 425, FallenLength = 190, Color = { 120, 78, 52 },
	},

	poplar = {
		Health = 110, LogHealth = 32, Yield = 3, MaxYield = 4, Weight = 20, Rarity = 40,
		LogPrice = 20, PlankPrice = 8.8, Planks = 3, SeedPrice = 95, RefinedPrice = 21.4,
		Regrow = 180, Growth = 60, XPMultiplier = 0.8,
		Model = "TreePoplar", BarkRadius = 9, TrunkRadius = 11, Height = 530, FallenLength = 215, Color = { 214, 205, 170 },
	},

	ebony = {
		Health = 430, LogHealth = 90, Yield = 3, MaxYield = 3, Weight = 62, Rarity = 3,
		LogPrice = 244, PlankPrice = 76.4, Planks = 4, SeedPrice = 1200, RefinedPrice = 178.1,
		Regrow = 900, Growth = 420, XPMultiplier = 2.5,
		Model = "TreeEbony", BarkRadius = 13, TrunkRadius = 15, Height = 420, FallenLength = 190, Color = { 58, 40, 30 },
	},

	maple = {
		Health = 200, LogHealth = 50, Yield = 3, MaxYield = 4, Weight = 38, Rarity = 22,
		LogPrice = 64, PlankPrice = 20.4, Planks = 4, SeedPrice = 240, RefinedPrice = 35.6,
		Regrow = 330, Growth = 135, XPMultiplier = 1.25,
		Model = "TreeMaple", BarkRadius = 12, TrunkRadius = 14, Height = 470, FallenLength = 200, Color = { 222, 178, 128 },
	},

	cherry = {
		Health = 295, LogHealth = 68, Yield = 3, MaxYield = 4, Weight = 48, Rarity = 10,
		LogPrice = 116, PlankPrice = 36, Planks = 4, SeedPrice = 400, RefinedPrice = 59.2,
		Regrow = 500, Growth = 210, XPMultiplier = 1.6,
		Model = "TreeCherry", BarkRadius = 11, TrunkRadius = 13, Height = 430, FallenLength = 185, Color = { 176, 98, 70 },
	},
}




C.Harvest = {
	QualityMin = 60,
	QualityMax = 100,
	HitRange = 105,
	TrunkHeight = 140,
	DamagedBelow = 0.7,
	CriticalBelow = 0.3,
	ClaimTime = 25,
	LogZones = 3,
	BonusLogScore = 86,
	PrecisionQuality = 8,
	HaloDistance = 350,
	InfoDistance = 160,


	SpotHeight = 40,
	SpotHalf = 14,
	SpotHalfFallen = 11,
	OffSpotMultiplier = 0.5,


	DefectChance = 0.12,
	Defects = { knot = 0.7, split = 0.55 },
}

C.Minigame = {
	Period = 1.5,
	ZoneWidth = 0.22,
	Tolerance = 0.015,
}










C.Felling = {



	Simple = true,

	FreeAim = true,

	Marks = true,
	NotchShare = 0.4,
	NotchArc = 75,
	BackArc = 105,
	BackLift = 0,
	CreakAt = { 0.55, 0.85 },
}







C.Chopping = {

	ImpactAt = 0.44,
	Rhythm = { Window = 0.6, Bonus = 0.04, Max = 5 },

	PitchByDepth = 3,
	SpeciesPitch = { poplar = -3, pine = -2, birch = 0, maple = 1, oak = 1, cherry = 1, walnut = 2, ebony = 3 },
	PitchRandom = 3,

	LocalImpact = true,
	CreakAt = { 0.5, 0.7, 0.86 },
	WoundDistance = 1600,
}

C.Tools = {
	Axe = {
		Damage = 20, CriticalMultiplier = 1.8, MissMultiplier = 0.65,
		Cooldown = 0.65, WearHit = 0.25, WearMiss = 0.6,
		BrokenMultiplier = 0.35,
		Recoil = 1.6,
	},





	Chainsaw = {
		Damage = 52, CriticalMultiplier = 1.5, MissMultiplier = 0.35,
		Cooldown = 0.1, Tick = 0.1, WearHit = 0.6, WearMiss = 1.6,
		FuelPerSecond = 1.4, IdleFuelPerSecond = 0.05,
		HeatPerSecond = 6, HeatOffLine = 15, CoolPerSecond = 9, HeatResume = 35,
		PullChance = 0.4, PullStep = 0.3, PullDelay = 0.7,
		Recoil = 0.25, LoopTime = 1.5,

		DullBelow = 60, DullMin = 0.6,
		FuelPerHit = 0.14, HeatHit = 0.6, HeatMiss = 1.5,
	},
}




C.Fall = {
	Duration = 2.6,
	PlayerDamage = false,
	Damage = 15,
	DamageRadius = 34,
}




C.Carry = {


	Everywhere = true,

	Bundles = true,

	ByHand = false,



	PlotByHand = true,
	ReleaseTime = 0.75,
	UseRange = 110,
	SpeedLossPerKg = 0.0075,
	MinSpeed = 0.5,
	NoSprintWeight = 42,
	DropDistance = 50,


	StoredRange = 1000,
}

C.Cart = {
	BaseCount = 6, BaseWeight = 260,
	UpgradeCount = 10, UpgradeWeight = 440,
	LockedByDefault = true,
	LoadRadius = 190,
	Follow = 82,
	BreakDistance = 190,
	StepHeight = 22,
	Speed = 420,
	PullSpeed = 0.78,
	SummonDistance = 95,
	StoreLoaded = false,
	PlankWeight = 1.2,
	UnloadDelay = 0.3,
	RequirePurchase = true,
}




C.Sawmill = {
	QueueTotal = 12,
	QueuePerPlayer = 6,
	Time = 75,
	QualityTime = 90,
	LogRadius = 170,
	QualityMinimum = 75,
	QualityYield = 0.75,
	QualityBonus = 5,
	QualityPriceMultiplier = 1.7,
	RequireFuel = false,
	RequirePower = false,
	FuelPerLog = 4,
	ConditionPerLog = 1,
	PoorCondition = 40,
	LossChance = 0.08,
	MaintenanceCost = 60,
	OutputLimit = 150,
}


C.Storage = {
	Auto = true,
	WoodInInventory = false,
}

C.Workbench = {
	SharpenPrice = 60,
	BundleRadius = 220,
	QualityPlank = 90,
	QueueTotal = 16,
	QueuePerPlayer = 8,
	OutputLimit = 20,
}






C.Recipes = {


	{ id = "pallet", icon = "item_pallet", planks = 6, quality = false, species = "any", time = 8, level = 1, price = 970, xp = 16, model = "ProductPallet", place = true, size = Vector(66, 75, 8) },
	{ id = "crate", icon = "item_crate", planks = 8, quality = false, species = "any", time = 10, level = 2, price = 1290, xp = 20, model = "ProductCrate", place = true, size = Vector(40, 40, 40) },
	{ id = "handle", icon = "item_tool_handle", planks = 3, quality = true, species = "any", time = 6, level = 3, price = 95, xp = 14, model = "ProductHandle", use = "handle", hidden = true },
	{ id = "repair_kit", icon = "item_repair_kit", planks = 5, quality = false, species = "any", money = 25, time = 8, level = 4, price = 125, xp = 16, model = "ProductKit", use = "kit" },
	{ id = "barricade", icon = "item_barricade", planks = 12, quality = false, species = "any", time = 14, level = 6, price = 1930, xp = 30, model = "ProductBarricade", place = true, size = Vector(64, 34, 64) },
	{ id = "bench", icon = "item_bench", planks = 12, quality = false, species = "any", time = 14, level = 8, price = 1930, xp = 30, model = "ProductBench", place = true, size = Vector(60, 18, 22) },
	{ id = "door_pine", icon = "item_door", planks = 10, quality = true, species = "pine", time = 14, level = 10, price = 1950, xp = 32, model = "ProductDoor", place = true, size = Vector(4, 40, 82) },
	{ id = "bookshelf", icon = "item_bookshelf", planks = 22, quality = false, species = "any", time = 24, level = 12, price = 3540, xp = 52, model = "ProductBookshelf", place = true, size = Vector(16, 44, 72) },
	{ id = "chair_oak", icon = "item_chair", planks = 10, quality = true, species = "oak", time = 16, level = 15, price = 5260, xp = 40, model = "ProductChair", place = true, size = Vector(20, 20, 34) },
	{ id = "dresser_maple", icon = "item_dresser", planks = 24, quality = true, species = "maple", time = 28, level = 16, price = 8800, xp = 62, model = "ProductDresser", place = true, size = Vector(20, 44, 34) },
	{ id = "bed_oak", icon = "item_bed", planks = 26, quality = true, species = "oak", time = 32, level = 18, price = 13700, xp = 70, model = "ProductBed", place = true, size = Vector(80, 44, 30) },
	{ id = "chair", icon = "item_chair", planks = 10, quality = false, species = "any", time = 14, level = 20, price = 1610, xp = 30, model = "ProductChair", place = true, size = Vector(20, 20, 34) },
	{ id = "table", icon = "item_table", planks = 18, quality = false, species = "any", time = 20, level = 20, price = 2900, xp = 48, model = "ProductTable", place = true, size = Vector(48, 48, 36) },
	{ id = "table_walnut", icon = "item_table", planks = 18, quality = true, species = "walnut", time = 26, level = 22, price = 16500, xp = 80, model = "ProductTable", place = true, size = Vector(48, 48, 36) },
	{ id = "wardrobe_cherry", icon = "item_wardrobe", planks = 30, quality = true, species = "cherry", time = 36, level = 24, price = 19200, xp = 95, model = "ProductWardrobe", place = true, size = Vector(24, 48, 80) },
	{ id = "cabinet_ebony", icon = "item_cabinet", planks = 20, quality = true, species = "ebony", time = 34, level = 28, price = 27500, xp = 110, model = "ProductCabinet", place = true, size = Vector(18, 36, 56) },
}




C.Planting = {


	Free = false,
	Persistent = true,
	RequireNaturalGround = true,
	Range = 190,
	Spacing = 100,
	PerPlayer = 5,
	PerZone = 14,
	PerMap = 150,
	DefaultZoneRadius = 600,
	ModeTime = 60,
	Stages = 4,
	WaterCooldown = 90,
	WaterBoost = 0.1,
	AbandonAfter = 259200,
	MatureLifetime = 1209600,
	CleanupInterval = 600,
}

C.Ecology = {


	Start = 100,
	Felled = -2.7,
	Planted = 0.5,
	Matured = 3,
	Natural = 0.5,
	NaturalInterval = 600,
	LowBelow = 25,
	HighAbove = 75,
	LowQuality = -8,
	HighQuality = 4,
	LowYield = 0.8,
	RegrowAtZero = 2.2,
	RegrowAtFull = 0.9,

}

C.Regrow = {
	RetryTime = 12,
	BlockMargin = 22,
}




C.Levels = {
	Max = 30,




	XPBase = 300,
	XPLinear = 112.5,
	XPQuadratic = 3.75,
	PointEvery = 3,
	Unlocks = { Cart = 5, Sawmill = 15, Advanced = 20, Durability = 25, Master = 30 },

	Perks = {
		transport = { level = 8, value = 0.12 },
		cutting = { level = 10, value = 0.05 },
		quality = { level = 12, value = 3 },
	},
	SawmillBonus = 0.15,
	DurabilityMultiplier = 0.7,
}







C.AxeProgress = {
	Max = 25,
	XPBase = 375,
	XPLinear = 137.5,
	PointsPerDamage = 0.15,
	CriticalBonus = 1.2,
	DamagePerLevel = 0.025,
	ChainsawLevel = 99,
	MasterChainsawLevel = 30,


	Tiers = {
		{ id = "worn", level = 1, model = "Axe", icon = "item_axe_worn", wear = 1 },
		{ id = "iron", level = 5, model = "AxeIron", icon = "item_axe_iron", wear = 0.9 },
		{ id = "steel", level = 10, model = "AxeSteel", icon = "item_axe_steel", wear = 0.8 },
		{ id = "reinforced", level = 15, model = "AxeReinforced", icon = "item_axe_reinforced", wear = 0.7 },
		{ id = "master", level = 20, model = "AxeMaster", icon = "item_axe_master", wear = 0.6 },
		{ id = "legend", level = 25, model = "AxeLegend", icon = "item_axe_legend", wear = 0.5 },
	},

	ChainsawTiers = {
		{ model = "Chainsaw", icon = "item_chainsaw_orange" },
		{ model = "ChainsawMaster", icon = "item_chainsaw_master" },
	},


	LegacyPointsPerTree = 43,
	LegacyPlayerLevel = 10,
}




C.SawProgress = {
	Max = 20,
	XPBase = 2000,
	XPLinear = 600,
	PointsPerDamage = 0.1,
	CriticalBonus = 1.2,
	DamagePerLevel = 0.02,
}





C.UpgradeOrder = {}

C.Upgrades = {
	axe_edge = { tool = "axe", stat = "damage", per = 0.06, icon = "ui_axe", levels = { 2, 6, 11, 16, 21 }, costs = { 250, 600, 1200, 2200, 4000 } },
	axe_handle = { tool = "axe", stat = "speed", per = 0.03, icon = "ui_bolt", levels = { 3, 7, 12, 17, 22 }, costs = { 200, 500, 1000, 1900, 3500 } },
	axe_steel = { tool = "axe", stat = "wear", per = 0.08, icon = "ui_hammer", levels = { 4, 8, 13, 18, 23 }, costs = { 200, 450, 900, 1700, 3000 } },
	saw_chain = { tool = "saw", stat = "damage", per = 0.07, icon = "ui_saw", levels = { 2, 5, 9, 13, 17 }, costs = { 600, 1200, 2200, 3600, 6000 } },
	saw_engine = { tool = "saw", stat = "heat", per = 0.09, icon = "ui_bolt", levels = { 3, 6, 10, 14, 18 }, costs = { 500, 1000, 1900, 3200, 5200 } },
	saw_tank = { tool = "saw", stat = "fuel", per = 0.08, icon = "ui_fuel", levels = { 4, 7, 11, 15, 19 }, costs = { 400, 900, 1600, 2800, 4600 } },
}


C.SkillOrder = {}

C.Skills = {
	cutting = { Max = 5, PerRank = 0.02 },
	transport = { Max = 5, PerRank = 0.04 },
	fuel = { Max = 5, PerRank = 0.04 },
	quality = { Max = 5, PerRank = 1 },
}

C.XP = {
	Felled = 16,
	Log = 9,
	Sawn = 8,
	Planted = 4,
	Matured = 40,
	Refined = 6,
}




C.Economy = {
	PriceFloor = 0.8,
	PriceCeiling = 1.2,
	DemandMin = 0.92,
	DemandMax = 1.18,
	DemandInterval = 1200,
	SupplyImpact = 0.0016,
	SupplyMaxImpact = 0.3,
	RecoveryInterval = 60,
	RecoveryFactor = 0.93,
	QualityBase = 0.6,
	QualityDivisor = 250,
	SellBatch = 50,
	TransactionDays = 30,
}

C.Shop = {
	FuelCanPrice = 35,
	FuelCanAmount = 100,
	SawmillFuelAmount = 100,
	RepairPrice = 80,
	KitRepair = 60,
	BuyBatch = 10,



	SeedLimit = 25,




	SellProducts = true,
	ProductMarkup = 1.5,
	ResaleShare = 0.5,
	QuickSellShare = 0.5,
	QuickSell = false,
}









C.Equipment = {

	F4 = false,
	Category = "Bûcheronnage",


	CategoryColor = { 255, 209, 102 },
	CategoryOrder = 26,
	SellShare = 0.5,
	SpawnDistance = 60,
	RemoveOnDisconnect = true,





	Items = {

		{ id = "generator", class = "fw_generator", price = 1200, max = 2, level = 1, model = "Generator", icon = "item_generator", retired = true },

		{ id = "sawline", class = "fw_sawline", price = 25000, max = 1, level = 1, model = "SawLine", icon = "item_sawline" },

		{ id = "log_deck", class = "fw_log_deck", price = 1500, max = 2, level = 1, model = "LogDeck", icon = "item_log_deck", retired = true },
		{ id = "sawmill", class = "fw_sawmill", price = 1800, max = 2, level = 1, model = "Sawmill", icon = "item_sawmill", retired = true },
		{ id = "conveyor", class = "fw_conveyor", price = 650, max = 3, level = 1, model = "Conveyor", icon = "item_conveyor", retired = true },
		{ id = "refiner", class = "fw_refiner", price = 2400, max = 2, level = 1, model = "Refiner", icon = "item_refiner", retired = true },

		{ id = "workbench", class = "fw_workbench", price = 2500, max = 1, level = 1, model = "Workbench", icon = "item_workbench" },
		{ id = "planter", class = "fw_planter", price = 1250, max = 2, level = 1, model = "Planter", icon = "item_planter" },

		{ id = "cart", class = "fw_log_cart", price = 300, max = 2, level = 1, model = "LogCart", icon = "item_log_cart" },

		{ id = "trailer", class = "fw_trailer", price = 9000, max = 1, level = 1, model = "Trailer", icon = "item_log_trailer" },
		{ id = "trailer_heavy", class = "fw_trailer", price = 15000, max = 1, level = 1, vip = true, model = "TrailerHeavy", icon = "item_log_trailer_heavy" },
	},
}








C.VIP = {
	KavenModule = "farm",
	Groups = { "vip", "vip+", "premium", "donator", "donateur" },
	Admins = true,
}






C.MachineUpgrades = {
	Order = { "level" },
	level = {
		Ranks = 4,
		VIPFrom = 4,


		PerRank = 0.18333,
		MinSpeed = 0.2667,
		YieldPerRank = 0.06,
		Prices = { 1500, 4000, 9000, 20000 },
		Machines = { fw_sawmill = true, fw_refiner = true, fw_conveyor = true, fw_log_deck = true, fw_sawline = true },
		Skins = { 1, 0, 2, 3, 4 },
	},
}


C.Power = {
	RequireForBought = true,
	Radius = 650,
	MaxMachines = 10,
	AutoConnect = false,
	Interval = 1,

	Classes = { fw_sawmill = true, fw_refiner = true, fw_conveyor = true },
}

C.Generator = {
	Tank = 100,
	IdlePerMinute = 1,
	WorkPerMinute = 4,
	CanAmount = 100,
	CableDistance = 1600,
	TabletDistance = 300,
}


C.Refiner = {
	DropBundles = true,
	Exit = Vector(0, 64, 30),
	Input = 4,
	Output = 3,
	Time = 90,
	QualityBonus = 8,
	PriceMultiplier = 2,
	QueueTotal = 6,
	QueuePerPlayer = 6,
	OutputLimit = 120,
}










C.LogDeck = {
	Capacity = { 12, 16, 20, 26, 32 },
	Range = 18,
	Travel = 4,
	DropOff = false,
	Interval = 1,
	UnloadRadius = 320,
	UnloadDelay = 0.35,
}






C.SawLine = {
	Capacity = { 10, 12, 14, 16, 18 },
	Travel = 3,
	PlaneTime = 60,










	SawTimes = { 43, 33, 27, 23, 20 },
	SawCut = 10,
	PlaneCut = 7,
	BeltTime = 1,
	PackBuffer = 2,
	Range = 18,
	DropOff = false,
	Interval = 0.25,
	UnloadRadius = 380,
	UnloadDelay = 0.35,

	Tank = 100,
	FuelPerLog = 5,
	FuelPrice = 7,
	StrapTime = 0.4,
	DustPile = 30,
}




C.StatusLights = {
	fw_sawmill = Vector(-25, 63, 47.5),
	fw_refiner = Vector(-21, 38, 43.5),
	fw_conveyor = Vector(46, -27, 31.5),
	fw_log_deck = Vector(46, -31, 36.5),
	fw_sawline = Vector(14, -48, 51.5),
}

C.Beacons = {
	fw_sawmill = Vector(-24, -58, 75.4),
	fw_refiner = Vector(-16, 16, 61),
	fw_conveyor = Vector(-40, 24, 44.4),
	fw_log_deck = Vector(-73, 24, 73.2),
	fw_sawline = Vector(-153, 24, 77.4),
}


C.LevelPreviews = { fw_sawline = "item_sawline_level" }

C.Conveyor = {
	Capacity = 8,
	Range = 18,
	Travel = 6,
	DropOff = true,
	Spacing = 12.5,
	Interval = 1,
}





C.Tutorial = {
	Enabled = false,
	MaxLevel = 30,





	Steps = { "plot", "plant", "water", "fell", "carry", "line", "store", "refine", "load", "sell" },
	FreePlot = true,
	Seeds = 2,
}







C.Chain = {
	SnapDistance = 52,
	SnapAngle = 60,
	Search = 260,
	Ports = {
		fw_conveyor = { { pos = Vector(-56, 0, 0), dir = 0, kind = "in" }, { pos = Vector(56, 0, 0), dir = 0, kind = "out" } },
		fw_log_deck = { { pos = Vector(75, 0, 0), dir = 0, kind = "out" } },
		fw_sawmill = { { pos = Vector(4, -66, 0), dir = 90, kind = "in" }, { pos = Vector(4, 66, 0), dir = 90, kind = "out" } },
		fw_refiner = { { pos = Vector(0, -46, 0), dir = 90, kind = "in" } },
	},
}


C.Planter = {


	Look = "grass",


	ByHand = true,
	MarkTime = 300,
	PlantReach = 72,
	PlantTime = 3.66,
	Border = true,
	Wildlife = true,
	GrassNear = 900,
	GrassFar = 3200,
	Slots = 4,
	Spacing = 240,


	Growth = { poplar = 60, pine = 75, birch = 120, maple = 135, oak = 180, cherry = 210, walnut = 270, ebony = 420 },

	Rarity = { poplar = 1, pine = 1, birch = 2, maple = 2, oak = 3, cherry = 3, walnut = 4, ebony = 5 },
	RarityColors = { { 170, 176, 168 }, { 108, 196, 112 }, { 84, 160, 236 }, { 182, 116, 232 }, { 240, 186, 64 } },
	WaterCooldown = 30,
	FallenLifetime = 60,
	WaterBoost = 0.1,
	OwnerOnly = true,
	VIPAutoWater = true,
	VIPBoostEvery = 60,

}









C.Contracts = {
	Offers = 3,
	RefreshInterval = 900,
	AmountPerLevel = 0.07,
	BonusBase = 2,
	BonusPerLevel = 0.06,
	DurationBase = 1800,
	DurationPerLevel = 180,
	FailShare = 0.5,
	XPPerUnit = 3,
	RefinedBonusMax = 1.8,
	Recent = 6,







	Pay = {







		MinutesBase = 16, MinutesPerLevel = 1.5,




		PerMinuteMin = 150.75, PerMinuteMax = 5025, MaxLevel = 30,







		Paliers = {
			{ 1, 50000 }, { 5, 75000 }, { 10, 125000 }, { 15, 160000 }, { 20, 200000 }, { 25, 250000, 300000 },
		},
		MaxReward = 300000,
		AnySpecies = "oak",
		RefinedPerMinute = 2.5, PlanksPerMinute = 2.5,
		Quantite = 0.8,
		FromLine = true,
		LineBonus = 0.05,
		TimeFactor = 2.2, MinDuration = 1200,
		Spread = 0.08,
		QualityBonus = 0.004,


		SpecialChance = 0.1,
		SpecialReward = 1.4,
		SpecialTime = 0.75,
		SpecialQuality = 15,
	},

	Ranks = {
		{ id = "apprentice", level = 1, templates = {
			{ kind = "plank_refined", min = 1, max = 1, quality = 60, species = { "poplar", "pine" } },
		} },
		{ id = "companion", level = 5, templates = {
			{ kind = "plank_refined", min = 1, max = 1, quality = 65, species = { "pine", "birch", "maple" } },
		} },
		{ id = "logger", level = 10, templates = {
			{ kind = "plank_refined", min = 1, max = 1, quality = 70, species = { "birch", "maple", "oak" } },
		} },
		{ id = "foreman", level = 15, templates = {
			{ kind = "plank_refined", min = 1, max = 1, quality = 75, species = { "oak", "maple", "cherry" } },
		} },
		{ id = "expert", level = 20, templates = {
			{ kind = "plank_refined", min = 1, max = 1, quality = 80, species = { "cherry", "walnut", "oak" } },
		} },
		{ id = "master", level = 25, templates = {
			{ kind = "plank_refined", min = 1, max = 1, quality = 80, species = { "walnut", "ebony", "cherry" } },
		} },
	},
	Products = true,
}




C.LogContracts = {
	Offers = 3,
	RefreshInterval = 900,
	AmountPerLevel = 0.05,
	BonusBase = 1.7,
	BonusPerLevel = 0.05,
	DurationBase = 1500,
	DurationPerLevel = 150,
	FailShare = 0.5,
	XPPerUnit = 4,
	Ranks = {
		{ id = "apprentice", level = 1, templates = {
			{ kind = "log", min = 8, max = 12, quality = 0, species = { "poplar", "pine" } },
		} },
		{ id = "companion", level = 5, templates = {
			{ kind = "log", min = 10, max = 14, quality = 60, species = { "pine", "birch", "maple" } },
		} },
		{ id = "logger", level = 10, templates = {
			{ kind = "log", min = 12, max = 16, quality = 65, species = { "birch", "maple", "oak" } },
		} },
		{ id = "foreman", level = 15, templates = {
			{ kind = "log", min = 14, max = 18, quality = 70, species = { "oak", "cherry" } },
		} },
		{ id = "expert", level = 20, templates = {
			{ kind = "log", min = 14, max = 20, quality = 75, species = { "cherry", "walnut" } },
		} },
		{ id = "master", level = 25, templates = {
			{ kind = "log", min = 16, max = 22, quality = 75, species = { "walnut", "ebony" } },
		} },
	},
}


C.Trailer = {
	AcceptLogs = false,

	LockInDarkRP = false,


	OwnVehicleOnly = true,
	Count = 16, Weight = 900,
	HeavyCount = 28, HeavyWeight = 1600,
	HitchRange = 170,
	Length = 168,
	EyeHeight = 18.5,
	BreakDistance = 420,
	LoadRadius = 260,
	SellRadius = 420,
	CarSpeed = 950,
	TruckSpeed = 1400,
	TruckMass = 2000,
	LoadSlowdown = 0.25,







	Loose = {
		Enabled = true,
		MinSpeed = 140, Cooldown = 2.5,
		PerSecond = 0.02, Speed = 0.04, FullSpeed = 900,
		Turn = 0.25, FullTurn = 45,
		Bump = 0.15, FullBump = 60,
		Brake = 0.2, FullBrake = 700,
	},
}


C.BuyerNPC = {
	Models = { "models/player/group01/male_07.mdl", "models/humans/group02/male_02.mdl" },
	Pos = Vector(-14, 0, 0),
	Sequence = "idle_all_01",

	Outfit = {
		players_sheet = "models/forestworks/shared/fw_lumberjack_sheet",
		mike_facemap = "models/forestworks/shared/fw_lumberjack_face",
	},
	OutfitModel = "models/player/group01/male_07.mdl",

	HatBone = "ValveBiped.Bip01_Head1",
	HatPos = Vector(1.49, -0.47, 0),
	HatAngle = Angle(0, -80.1, -90),
	HatScale = Vector(0.966, 0.733, 0.663),
}






C.CordBuyer = {
	ZoneMin = Vector(70, -120, -40),
	ZoneMax = Vector(400, 120, 80),
	MaxSpeed = 25,


	StackPrice = 10937.5,


	BelowTop = 0.95,
	PriceMultiplier = 1.3,
	Bonuses = { 0.1, 0.06, 0.03 },
	BonusInterval = 3600,
	DumpTime = 2.6,
}


C.LogBuyerNPC = {
	Models = { "models/player/group01/male_07.mdl", "models/humans/group02/male_02.mdl" },
	Pos = Vector(-16, -18, 0),
	Sequence = "idle_all_01",
}





C.LumberjackLook = {
	Enabled = true,
	Outfit = true,
	Hat = true,

	NoHatModels = { "models/player/chicas/" },
}




C.Limits = {
	FallenPerPlayer = 3,
	LogsPerPlayer = 20,
	BundlesPerPlayer = 24,
	BundleSize = 24,
	ProductsPerPlayer = 6,
	Inventory = 2000,
	StoredLogs = 64,
	TreesPerMap = 250,
	NodesPerMap = 400,
	FallenLifetime = 120,
	LogLifetime = 600,
	BundleLifetime = 900,
	OwnerLock = 120,
	InteractRange = 170,
	ActionCooldown = 0.2,
}

C.Network = {
	GlobalRate = 20,
	GlobalBurst = 30,
}

C.Persistence = {
	SaveDelay = 4,
	BackupNodes = true,
}




C.UI = {
	LevelBanners = false,




	Messages = "few",
	MessageKeys = {

		cart_by_hand = true, planter_locked = true, trailer_tow_only = true, equip_drop_blocked = true, not_owner = true, bundle_held = true,
		cord_sold = true, sold = true, bought = true, seed_limit = true, equip_bought = true, equip_sold = true, not_enough_money = true,
		contract_done = true, contract_failed = true, contract_dropped = true, chain_sharpened = true, repaired_paid = true,
		sawline_refueled = true, generator_refueled_paid = true, data_error = true, not_loaded = true, test_money = true,
	},
	PanelDistance = 420,
	PanelScale = 0.13,
	XPBarTime = 4,
	NotifyTime = 5,
	MaxNotifications = 5,
	ShowNodesTime = 30,
}



C.Colors = {
	Background = { 10, 31, 38 },
	Sidebar = { 11, 26, 32 },
	Panel = { 19, 48, 58 },
	PanelLight = { 27, 61, 72 },
	Hover = { 36, 78, 90 },
	Wood = { 226, 176, 118 },
	WoodDark = { 22, 60, 72 },
	Forest = { 155, 225, 93 },
	Accent = { 34, 201, 190 },
	White = { 255, 255, 255 },
	Text = { 244, 247, 243 },
	Muted = { 160, 178, 178 },
	Good = { 155, 225, 93 },
	Bad = { 240, 106, 90 },
	Gold = { 255, 209, 102 },
	Water = { 110, 186, 240 },
	Shadow = { 6, 24, 30 },
	KeyShadow = { 143, 163, 166 },
}


C.Complete = true

