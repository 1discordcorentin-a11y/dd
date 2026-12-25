-- oink.industries
-- lua source: lua/melon_commander/server/ai/default/void.lua
local defaultAI = MelonCommander.AI.GetProvider(MelonCommander.AI.DefaultProvider)

defaultAI.BuildOrders[MelonCommander.Expansions.Base.Faction.Void] = {
  defaultAI.CreateBuildOrderEntry("1", "Base:StealthScout", Vector(-11.057739257813, -783.37646484375, -7.91796875), Angle(38.122188568115, -92.25658416748, 0), true, false),
  defaultAI.CreateBuildOrderEntry("2", "Base:StealthScout", Vector(-781.16320800781, 4.19970703125, -7.91796875), Angle(47.054214477539, -129.92073059082, 0), true, false),
  defaultAI.CreateBuildOrderEntry("3", "Base:StealthScout", Vector(766.70141601563, -117.9775390625, -7.91796875), Angle(46.614242553711, -57.892673492432, 0), true, false),
  defaultAI.CreateBuildOrderEntry("4", "Base:StealthScout", Vector(50.177612304688, 787.89208984375, -7.91796875), Angle(81.066192626953, -92.432678222656, 0), true, false),
  defaultAI.CreateBuildOrderEntry("5", "Base:WaterWell", Vector(134.80651855469, -3.47265625, -7.91796875), Angle(56.602096557617, -176.07662963867, 0), true, false),
  defaultAI.CreateBuildOrderEntry("6", "Base:WaterWell", Vector(20.269775390625, 107.9541015625, -7.91796875), Angle(60.166088104248, -86.184616088867, 0), true, false),
  defaultAI.CreateBuildOrderEntry("7", "Base:WaterWell", Vector(-91.82080078125, -4.263671875, -7.91796875), Angle(55.76611328125, 4.8954186439514, 0), true, false),
  defaultAI.CreateBuildOrderEntry("8", "Base:Wall", Vector(-161.43469238281, -12.55712890625, -7.91796875), Angle(58.318088531494, 4.2794170379639, 0), true, false),
  defaultAI.CreateBuildOrderEntry("9", "Base:Wall", Vector(-74.368774414063, -96.27490234375, -7.91796875), Angle(59.682079315186, 89.419509887695, 0), true, false),
  defaultAI.CreateBuildOrderEntry("10", "Base:Wall", Vector(92.555297851563, -97.603515625, -7.91796875), Angle(59.682079315186, 89.595504760742, 0), true, false),
  defaultAI.CreateBuildOrderEntry("11", "Base:Wall", Vector(183.6279296875, -15.62109375, -7.91796875), Angle(61.486042022705, 177.11170959473, 0), true, false),
  defaultAI.CreateBuildOrderEntry("12", "Base:Wall", Vector(149.48303222656, 135.79931640625, -7.91796875), Angle(60.562046051025, -152.39605712891, 0), true, false),
  defaultAI.CreateBuildOrderEntry("13", "Base:Wall", Vector(30.8984375, 210.72412109375, -7.91796875), Angle(61.133995056152, -93.304046630859, 0), true, false),
  defaultAI.CreateBuildOrderEntry("14", "Base:Wall", Vector(-109.84216308594, 141.1865234375, -7.91796875), Angle(60.473972320557, -38.744079589844, 0), true, false),
  defaultAI.CreateBuildOrderEntry("15", "Base:Turret", Vector(185.1533203125, 68.99560546875, 98.11328125), Angle(52.729965209961, -94.844131469727, 0), true, false),
  defaultAI.CreateBuildOrderEntry("16", "Base:Turret", Vector(-163.45471191406, 69.72802734375, 93.2080078125), Angle(46.349952697754, -104.39218902588, 0), true, false),
  defaultAI.CreateBuildOrderEntry("VoidCharges01", "Base:VoidChargeFactory", Vector(149.06628417969, -143.77001953125, -7.91796875), Angle(78.60188293457, -90.620208740234, 0), true, false),
  defaultAI.CreateBuildOrderEntry("VoidCharges02", "Base:VoidChargeFactory", Vector(-117.90698242188, -147.017578125, -7.91796875), Angle(70.769859313965, -89.564300537109, 0), true, false),
  defaultAI.CreateBuildOrderEntry("19", "Base:HalfWall", Vector(224.79797363281, -89.9033203125, -7.91796875), Angle(65.357803344727, -90.796226501465, 0), true, false),
  defaultAI.CreateBuildOrderEntry("20", "Base:HalfWall", Vector(225.78576660156, 62.66748046875, -7.91796875), Angle(83.44172668457, -91.94019317627, 0), true, false),
  defaultAI.CreateBuildOrderEntry("21", "Base:Wall", Vector(269.31970214844, -13.8525390625, -7.91796875), Angle(74.817687988281, 177.8152923584, 0), true, false),
  defaultAI.CreateBuildOrderEntry("22", "Base:Radar", Vector(228.13879394531, -43.0927734375, -7.91796875), Angle(71.077545166016, -91.588417053223, 0), true, false),
  defaultAI.CreateBuildOrderEntry("23", "Base:GasMortar", Vector(229.81176757813, 13.85693359375, -7.91796875), Angle(76.75341796875, -95.064605712891, 0), true, true),
  defaultAI.CreateBuildOrderEntry("24", "Base:Wall", Vector(-119.30932617188, 261.828125, -7.91796875), Angle(77.501350402832, -126.12863922119, 0), true, false),
  defaultAI.CreateBuildOrderEntry("25", "Base:WaterWell", Vector(-195.05908203125, 193.56640625, -7.91796875), Angle(68.217407226563, -36.192573547363, 0), true, false),
  defaultAI.CreateBuildOrderEntry("26", "Base:WaterWell", Vector(220.82849121094, 180.60009765625, -7.91796875), Angle(60.297397613525, -153.54098510742, 0), true, false),
  defaultAI.CreateBuildOrderEntry("27", "Base:Wall", Vector(155.34912109375, 280.43603515625, -7.91796875), Angle(65.093376159668, 151.15090942383, 0), true, false),
  defaultAI.CreateBuildOrderEntry("28", "Base:Wall", Vector(252.279296875, 289.25830078125, -7.91796875), Angle(72.485366821289, -136.20503234863, 0), true, false),
  defaultAI.CreateBuildOrderEntry("29", "Base:Wall", Vector(292.59045410156, 147.79736328125, -7.91796875), Angle(72.661331176758, 167.16667175293, 0), true, false),
  defaultAI.CreateBuildOrderEntry("30", "Base:Wall", Vector(-255.61987304688, 270.4306640625, -7.91796875), Angle(61.30931854248, -60.085350036621, 0), true, false),
  defaultAI.CreateBuildOrderEntry("31", "Base:Wall", Vector(-291.55261230469, 155.58740234375, -7.91796875), Angle(64.521301269531, 25.450639724731, 0), true, false),
  defaultAI.CreateBuildOrderEntry("32", "Base:HalfWall", Vector(-214.95141601563, 72.423828125, -7.91796875), Angle(62.585330963135, 74.686630249023, 0), true, false),
  defaultAI.CreateBuildOrderEntry("33", "Base:Turret", Vector(-322.69067382813, 224.72021484375, 98.11328125), Angle(55.85334777832, 59.726589202881, 0), true, false),
  defaultAI.CreateBuildOrderEntry("34", "Base:Turret", Vector(196.52612304688, 350.55615234375, 98.11328125), Angle(51.761318206787, 26.990608215332, 0), true, false),
  defaultAI.CreateBuildOrderEntry("HEBombs01", "Base:HighExplosiveBombFactory", Vector(28.467651367188, -156.849609375, -7.91796875), Angle(75.609283447266, -90.093414306641, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Shotgunners01", "Base:CombatShotgunnerFactory", Vector(-332.58532714844, 58.06884765625, -7.91796875), Angle(76.973213195801, -119.26545715332, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Medics01", "Base:BattleMedicFactory", Vector(-264.11535644531, 7.03759765625, -7.91796875), Angle(76.44522857666, -129.9575958252, 0), true, false),
  defaultAI.CreateBuildOrderEntry("38", "Base:Wall", Vector(-149.74157714844, 390.822265625, -7.91796875), Angle(80.405258178711, -22.509481430054, 0), true, false),
  defaultAI.CreateBuildOrderEntry("39", "Base:Wall", Vector(-390.12841796875, 271.41796875, -7.91796875), Angle(81.769256591797, 56.646518707275, 0), true, false),
  defaultAI.CreateBuildOrderEntry("40", "Base:Wall", Vector(242.564453125, 418.494140625, -7.91796875), Angle(76.445175170898, -32.893501281738, 0), true, false),
  defaultAI.CreateBuildOrderEntry("41", "Base:Wall", Vector(398.44873046875, 218.22265625, -7.91796875), Angle(65.489067077637, -100.12554168701, 0), true, false),
  defaultAI.CreateBuildOrderEntry("42", "Base:Wall", Vector(523.90991210938, 278.98291015625, -7.91796875), Angle(70.197021484375, -27.437564849854, 0), true, false),
  defaultAI.CreateBuildOrderEntry("43", "Base:Wall", Vector(526.71136474609, 429.86376953125, -7.91796875), Angle(70.945037841797, 25.758419036865, 0), true, false),
  defaultAI.CreateBuildOrderEntry("44", "Base:Wall", Vector(401.70690917969, 503.154296875, -7.91796875), Angle(74.289009094238, 91.318511962891, 0), true, false),
  defaultAI.CreateBuildOrderEntry("45", "Base:HalfWall", Vector(300.40209960938, 491.7822265625, -7.91796875), Angle(74.200996398926, 112.83453369141, 0), true, false),
  defaultAI.CreateBuildOrderEntry("46", "Base:Wall", Vector(443.44140625, 577.8505859375, -7.91796875), Angle(73.144920349121, 32.798580169678, 0), true, false),
  defaultAI.CreateBuildOrderEntry("47", "Base:Wall", Vector(316.88671875, 682.46630859375, -7.91796875), Angle(74.068893432617, 67.382606506348, 0), true, false),
  defaultAI.CreateBuildOrderEntry("48", "Base:Wall", Vector(156.30712890625, 730.04052734375, -7.91796875), Angle(73.62890625, 80.450592041016, 0), true, false),
  defaultAI.CreateBuildOrderEntry("49", "Base:Wall", Vector(-10.751342773438, 743.67431640625, -7.91796875), Angle(73.144920349121, 90.878601074219, 0), true, false),
  defaultAI.CreateBuildOrderEntry("50", "Base:Wall", Vector(-136.009765625, 546.3056640625, -7.91796875), Angle(74.024925231934, -167.48127746582, 0), true, false),
  defaultAI.CreateBuildOrderEntry("51", "Base:Fence", Vector(-122.927734375, 681.99609375, -7.91796875), Angle(75.212890625, 151.86242675781, 0), true, false),
  defaultAI.CreateBuildOrderEntry("52", "Base:WaterPump", Vector(403.08605957031, 367.92578125, -7.91796875), Angle(78.116928100586, -96.861557006836, 0), true, false),
  defaultAI.CreateBuildOrderEntry("53", "Base:WaterPump", Vector(14.214599609375, 337.55810546875, -7.91796875), Angle(70.460975646973, -111.73362731934, 0), true, false),
  defaultAI.CreateBuildOrderEntry("54", "Base:Wall", Vector(-41.265747070313, 486.36376953125, -7.91796875), Angle(76.225021362305, -94.265602111816, 0), true, false),
  defaultAI.CreateBuildOrderEntry("55", "Base:Wall", Vector(122.61804199219, 451.08984375, -7.91796875), Angle(74.949058532715, -110.36968994141, 0), true, false),
  defaultAI.CreateBuildOrderEntry("56", "Base:HalfWall", Vector(234.822265625, 450.8037109375, -7.91796875), Angle(74.421051025391, -50.661651611328, 0), true, false),
  defaultAI.CreateBuildOrderEntry("57", "Base:WaterPump", Vector(177.00305175781, 595.2646484375, -7.91796875), Angle(80.581069946289, -54.709651947021, 0), true, false),
  defaultAI.CreateBuildOrderEntry("58", "Base:GasMortar", Vector(274.75061035156, 341.3388671875, -7.91796875), Angle(70.461112976074, -62.981632232666, 0), true, true),
  defaultAI.CreateBuildOrderEntry("59", "Base:GasMortar", Vector(19.091186523438, 545.869140625, -7.91796875), Angle(80.229148864746, -90.305625915527, 0), true, true),
  defaultAI.CreateBuildOrderEntry("60", "Base:Turret", Vector(560.12182617188, 356.84375, 98.11328125), Angle(70.54906463623, -88.061668395996, 0), true, false),
  defaultAI.CreateBuildOrderEntry("61", "Base:Turret", Vector(-117.10192871094, 492.5361328125, 98.11328125), Angle(64.43310546875, -121.89768218994, 0), true, false),
  defaultAI.CreateBuildOrderEntry("62", "Base:Turret", Vector(402.48107910156, 640.8046875, 98.11328125), Angle(78.601104736328, -84.365692138672, 0), true, false),
  defaultAI.CreateBuildOrderEntry("63", "Base:Wall", Vector(-232.46374511719, 598.82080078125, -7.91796875), Angle(79.085205078125, -72.793670654297, 0), true, false),
  defaultAI.CreateBuildOrderEntry("64", "Base:Wall", Vector(-359.79174804688, 510.6103515625, -7.91796875), Angle(74.421249389648, -37.68168258667, 0), true, false),
  defaultAI.CreateBuildOrderEntry("65", "Base:Fence", Vector(-433.45690917969, 379.09765625, -7.91796875), Angle(71.51725769043, -22.98567199707, 0), true, false),
  defaultAI.CreateBuildOrderEntry("66", "Base:WaterPump", Vector(-259.41748046875, 427.599609375, -7.91796875), Angle(63.201217651367, -8.5536651611328, 0), true, false),
  defaultAI.CreateBuildOrderEntry("67", "Base:GasMortar", Vector(-318.89221191406, 310.65625, -7.91796875), Angle(65.445220947266, -3.6256675720215, 0), true, true),
  defaultAI.CreateBuildOrderEntry("68", "Base:Turret", Vector(-303.49450683594, 578.72705078125, 98.11328125), Angle(61.837219238281, -2.7896664142609, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Mammoths01", "Base:MammothFactory", Vector(321.35571289063, -55.39599609375, -7.91796875), Angle(63.333213806152, -75.389579772949, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Mammoths02", "Base:MammothFactory", Vector(415.40069580078, -40.75732421875, -7.91796875), Angle(62.76123046875, -96.509620666504, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Mammoths03", "Base:MammothFactory", Vector(521.43511962891, -86.392578125, -7.91796875), Angle(62.10124206543, -123.5256729126, 0), true, false),
  defaultAI.CreateBuildOrderEntry("StealthGenerator", "Base:StealthGenerator", Vector(403.29113769531, -193.22998046875, -7.91796875), Angle(58.097259521484, -98.357612609863, 0), true, false),
  defaultAI.CreateBuildOrderEntry("73", "Base:Wall", Vector(-403.62268066406, 180.14453125, -7.91796875), Angle(67.777305603027, -65.313537597656, 0), true, false),
  defaultAI.CreateBuildOrderEntry("74", "Base:Wall", Vector(-562.48522949219, 133.16015625, -7.91796875), Angle(67.953300476074, -81.857582092285, 0), true, false),
  defaultAI.CreateBuildOrderEntry("75", "Base:Wall", Vector(-497.05517578125, 448.80322265625, -7.91796875), Angle(79.48127746582, -99.457565307617, 0), true, false),
  defaultAI.CreateBuildOrderEntry("76", "Base:Wall", Vector(-625.07824707031, 396.037109375, -7.91796875), Angle(79.701240539551, -39.045589447021, 0), true, false),
  defaultAI.CreateBuildOrderEntry("77", "Base:Wall", Vector(-662.61291503906, 247.453125, -7.91796875), Angle(78.997261047363, 12.654407501221, 0), true, false),
  defaultAI.CreateBuildOrderEntry("78", "Base:HalfWall", Vector(-646.00012207031, 158.49169921875, -7.91796875), Angle(75.389335632324, 5.0864067077637, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Infection01", "Base:Infection", Vector(-541.41076660156, 365.8564453125, -7.91796875), Angle(55.061252593994, 33.290405273438, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Infection02", "Base:Infection", Vector(-506.79052734375, 231.6767578125, -7.91796875), Angle(55.19327545166, -15.637578964233, 0), true, false),
  defaultAI.CreateBuildOrderEntry("81", "Base:WaterPump", Vector(622.26159667969, 202.0810546875, -7.91796875), Angle(58.405284881592, 49.702404022217, 0), true, false),
  defaultAI.CreateBuildOrderEntry("82", "Base:Wall", Vector(516.57244873047, 127.84765625, -7.91796875), Angle(65.225250244141, 24.314424514771, 0), true, false),
  defaultAI.CreateBuildOrderEntry("83", "Base:Wall", Vector(633.06518554688, 28.56982421875, -7.91796875), Angle(62.365287780762, 73.8583984375, 0), true, false),
  defaultAI.CreateBuildOrderEntry("84", "Base:Wall", Vector(742.43078613281, 83.33154296875, -7.91796875), Angle(59.813285827637, 162.12231445313, 0), true, false),
  defaultAI.CreateBuildOrderEntry("85", "Base:Wall", Vector(750.35620117188, 245.90673828125, -7.91796875), Angle(58.493286132813, -167.12158203125, 0), true, false),
  defaultAI.CreateBuildOrderEntry("86", "Base:Wall", Vector(639.63977050781, 338.12939453125, -7.91796875), Angle(53.961265563965, -98.305603027344, 0), true, false),
  defaultAI.CreateBuildOrderEntry("87", "Base:Turret", Vector(713.59155273438, 9.53515625, 92.01171875), Angle(47.097278594971, -84.533645629883, 0), true, false),
  defaultAI.CreateBuildOrderEntry("88", "Base:Turret", Vector(-583.45141601563, 445.99365234375, 98.11328125), Angle(55.325229644775, -150.66569519043, 0), true, false),
  defaultAI.CreateBuildOrderEntry("89", "Base:Turret", Vector(-639.15637207031, 120.71337890625, 98.11328125), Angle(50.705215454102, -116.30169677734, 0), true, false),
  defaultAI.CreateBuildOrderEntry("90", "Base:GasMortar", Vector(-460.5986328125, 201.36572265625, -7.91796875), Angle(61.573219299316, -99.62565612793, 0), true, true),
  defaultAI.CreateBuildOrderEntry("91", "Base:Flak", Vector(-627.52746582031, 292.69091796875, -7.91796875), Angle(63.157230377197, -116.96166992188, 0), true, true),
  defaultAI.CreateBuildOrderEntry("92", "Base:Flak", Vector(689.40832519531, 63.28564453125, -7.91796875), Angle(65.665229797363, -117.22570800781, 0), true, true),
  defaultAI.CreateBuildOrderEntry("93", "Base:Flak", Vector(-102.33081054688, 103.02734375, -7.91796875), Angle(63.113231658936, -114.49774932861, 0), true, true),
  defaultAI.CreateBuildOrderEntry("94", "Base:Flak", Vector(-101.03283691406, 339.9755859375, -7.91796875), Angle(68.745246887207, -79.473754882813, 0), true, true),
  defaultAI.CreateBuildOrderEntry("95", "Base:Flak", Vector(469.32305908203, 232.310546875, -7.91796875), Angle(71.297241210938, -33.229824066162, 0), true, true),
  defaultAI.CreateBuildOrderEntry("96", "Base:Flak", Vector(341.369140625, 602.72265625, -7.91796875), Angle(86.873245239258, -94.961791992188, 0), true, true),
  defaultAI.CreateBuildOrderEntry("GasMortars01", "Base:GasMortarFactory", Vector(-495.4140625, 57.26806640625, -7.91796875), Angle(69.097206115723, -69.793670654297, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Missiles02", "Base:MissileFactory", Vector(-578.70703125, 23.65380859375, -7.91796875), Angle(68.921211242676, -68.341705322266, 0), true, false),
  defaultAI.CreateBuildOrderEntry("CombatShotgunners03", "Base:CombatShotgunnerFactory", Vector(-658.41564941406, -11.7802734375, -7.91796875), Angle(68.701217651367, -67.813720703125, 0), true, false),
}

defaultAI.ArmyTeams[MelonCommander.Expansions.Base.Faction.Void] = {
  VoidChargesSquad = {
    "VoidCharges01",
    "VoidCharges02"
  },
  HEBombsSquad = {
    "HEBombs01"
  },
  MidSquad = {
    "Shotgunners01",
    "Medics01"
  },
  MammothsSquad = {
    "Mammoths01",
    "Mammoths02",
    "Mammoths03"
  },
  LateSquad = {
    "GasMortars01",
    "Missiles02",
    "CombatShotgunners03"
  }
}

defaultAI.SpecialInteractions[MelonCommander.Expansions.Base.Faction.Void] = {
  ["Infection01"] = defaultAI.UseSuperWeaponOnMostSpammedUnit,
  ["Infection02"] = defaultAI.UseSuperWeaponOnMostSpammedUnit,
  ["StealthGenerator"] = function(ply, plyIdentifier, unitEnt, aiState)
    local curTime = CurTime()
    if curTime < unitEnt:GetUnitNextUse() then return end

    local stealthGeneratorComponent = MelonCommander.Components[MelonCommander.Expansions.Base.Component.StealthGenerator]
    if stealthGeneratorComponent == nil then return end

    local stealthGeneratorState = unitEnt:GetComponentState(MelonCommander.Expansions.Base.Component.StealthGenerator)
    if stealthGeneratorState == nil then return end

    local affectedUnits = stealthGeneratorComponent.GatherAffectedUnits(unitEnt, stealthGeneratorState)
    if #affectedUnits >= 3 then
      unitEnt:CallComponents("ServerUse")
    end
  end
}

