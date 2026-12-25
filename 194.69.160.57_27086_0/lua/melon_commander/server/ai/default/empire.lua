-- oink.industries
-- lua source: lua/melon_commander/server/ai/default/empire.lua
local defaultAI = MelonCommander.AI.GetProvider(MelonCommander.AI.DefaultProvider)

defaultAI.BuildOrders[MelonCommander.Expansions.Base.Faction.Empire] = {
  defaultAI.CreateBuildOrderEntry("1", "Base:WaterWell", Vector(4.548828125, 114.15698242188, -69.1416015625), Angle(71.047714233398, -89.139572143555, 0), true, false),
  defaultAI.CreateBuildOrderEntry("2", "Base:WaterWell", Vector(138.1376953125, -1.7490234375, -69.1416015625), Angle(78.439567565918, -176.91949462891, 0), true, false),
  defaultAI.CreateBuildOrderEntry("3", "Base:WaterWell", Vector(-113.31884765625, -15.936767578125, -69.1416015625), Angle(76.723617553711, -177.53558349609, 0), true, false),
  defaultAI.CreateBuildOrderEntry("4", "Base:WaterWell", Vector(20.54443359375, -131.18041992188, -69.1416015625), Angle(78.571571350098, -88.083541870117, 0), true, false),
  defaultAI.CreateBuildOrderEntry("5", "Base:Wall", Vector(7.62255859375, 181.33056640625, -69.1416015625), Angle(83.060157775879, -89.183547973633, 0), true, false),
  defaultAI.CreateBuildOrderEntry("6", "Base:Wall", Vector(-133.07763671875, 134.7138671875, -69.1416015625), Angle(81.212173461914, -53.279567718506, 0), true, false),
  defaultAI.CreateBuildOrderEntry("7", "Base:Wall", Vector(-196.07275390625, 1.954345703125, -69.1416015625), Angle(81.608169555664, 2.9084157943726, 0), true, false),
  defaultAI.CreateBuildOrderEntry("8", "Base:Wall", Vector(-138.89208984375, -145.8564453125, -69.1416015625), Angle(79.584228515625, 39.956367492676, 0), true, false),
  defaultAI.CreateBuildOrderEntry("9", "Base:Wall", Vector(-0.76904296875, -208.35888671875, -69.1416015625), Angle(77.208221435547, 91.744552612305, 0), true, false),
  defaultAI.CreateBuildOrderEntry("10", "Base:Wall", Vector(149.6337890625, -155.51245117188, -69.1416015625), Angle(75.888244628906, 127.86860656738, 0), true, false),
  defaultAI.CreateBuildOrderEntry("11", "Base:Wall", Vector(213.884765625, -18.845703125, -69.1416015625), Angle(74.348281860352, -177.74673461914, 0), true, false),
  defaultAI.CreateBuildOrderEntry("12", "Base:Wall", Vector(152.52001953125, 126.2900390625, -69.1416015625), Angle(71.224334716797, -135.72624206543, 0), true, false),
  defaultAI.CreateBuildOrderEntry("13", "Base:Sentry", Vector(212.93408203125, -6.174072265625, 36.8896484375), Angle(78.792045593262, 3.9295568466187, 0), true, false),
  defaultAI.CreateBuildOrderEntry("14", "Base:Sentry", Vector(0.3994140625, -206.74951171875, 36.8896484375), Angle(64.272117614746, -87.634414672852, 0), true, false),
  defaultAI.CreateBuildOrderEntry("15", "Base:Sentry", Vector(-194.34912109375, -5.5498046875, 36.8896484375), Angle(63.964111328125, -172.95028686523, 0), true, false),
  defaultAI.CreateBuildOrderEntry("16", "Base:Sentry", Vector(4.56005859375, 181.27124023438, 36.8896484375), Angle(59.740158081055, 90.293792724609, 0), true, false),
  defaultAI.CreateBuildOrderEntry("17", "Base:FireBase", Vector(-106.4013671875, 91.892578125, -69.1416015625), Angle(84.204170227051, 128.96946716309, 0), true, false),
  defaultAI.CreateBuildOrderEntry("18", "Base:FireBase", Vector(113.58349609375, 108.10131835938, -69.1416015625), Angle(78.264183044434, 45.853488922119, 0), true, false),
  defaultAI.CreateBuildOrderEntry("19", "Base:FireBase", Vector(128.94775390625, -109.63623046875, -69.1416015625), Angle(84.292091369629, -39.858493804932, 0), true, false),
  defaultAI.CreateBuildOrderEntry("20", "Base:FireBase", Vector(-86.048828125, -129.02319335938, -69.1416015625), Angle(83.940071105957, -123.67840576172, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LightMortars", "Base:LightMortarFactory", Vector(55.56689453125, -245.38330078125, -69.1416015625), Angle(80.551795959473, -88.214492797852, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Missiles", "Base:MissileFactory", Vector(-40.90869140625, -267.265625, -69.1416015625), Angle(72.763771057129, -87.378532409668, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Medics01", "Base:MedicFactory", Vector(120.59521484375, -258.1611328125, -69.1416015625), Angle(68.319686889648, -94.066566467285, 0), true, false),
  defaultAI.CreateBuildOrderEntry("24", "Base:Wall", Vector(304.30419921875, -105.95288085938, -69.1416015625), Angle(72.675575256348, -90.986625671387, 0), true, false),
  defaultAI.CreateBuildOrderEntry("25", "Base:Wall", Vector(301.453125, 56.358642578125, -69.1416015625), Angle(77.603576660156, -91.822601318359, 0), true, false),
  defaultAI.CreateBuildOrderEntry("26", "Base:Wall", Vector(388.9091796875, -27.1875, -69.1416015625), Angle(79.803588867188, -178.85461425781, 0), true, false),
  defaultAI.CreateBuildOrderEntry("27", "Base:WaterWell", Vector(305.3759765625, -18.76123046875, -69.1416015625), Angle(81.871528625488, -90.458534240723, 0), true, false),
  defaultAI.CreateBuildOrderEntry("28", "Base:Wall", Vector(148.23291015625, 249.86352539063, -69.1416015625), Angle(82.575546264648, 143.04144287109, 0), true, false),
  defaultAI.CreateBuildOrderEntry("29", "Base:Wall", Vector(261.1328125, 266.9951171875, -69.1416015625), Angle(82.355514526367, 54.337451934814, 0), true, false),
  defaultAI.CreateBuildOrderEntry("30", "Base:Wall", Vector(357.2890625, 138.46459960938, -69.1416015625), Angle(82.179504394531, 19.973480224609, 0), true, false),
  defaultAI.CreateBuildOrderEntry("31", "Base:WaterWell", Vector(224.93115234375, 171.42041015625, -69.1416015625), Angle(85.875541687012, 39.597469329834, 0), true, false),
  defaultAI.CreateBuildOrderEntry("32", "Base:Wall", Vector(115.59326171875, 338.95239257813, -69.1416015625), Angle(80.11157989502, 71.805526733398, 0), true, false),
  defaultAI.CreateBuildOrderEntry("33", "Base:Wall", Vector(-41.1298828125, 328.23583984375, -69.1416015625), Angle(80.155578613281, 115.36556243896, 0), true, false),
  defaultAI.CreateBuildOrderEntry("34", "Base:Wall", Vector(-128.05126953125, 211.9580078125, -69.1416015625), Angle(81.167549133301, 168.91319274902, 0), true, false),
  defaultAI.CreateBuildOrderEntry("35", "Base:ForcefieldGenerator", Vector(26.01220703125, 265.01293945313, -69.1416015625), Angle(85.611534118652, 101.24105072021, 0), true, false),
  defaultAI.CreateBuildOrderEntry("36", "Base:HealingStation", Vector(232.765625, -210.361328125, -69.1416015625), Angle(72.015525817871, -124.5588760376, 0), true, false),
  defaultAI.CreateBuildOrderEntry("37", "Base:Wall", Vector(381.42529296875, -192.4443359375, -69.1416015625), Angle(82.619430541992, 175.42500305176, 0), true, false),
  defaultAI.CreateBuildOrderEntry("38", "Base:Wall", Vector(296.37158203125, -285.87255859375, -69.1416015625), Angle(80.111457824707, 100.09692382813, 0), true, false),
  defaultAI.CreateBuildOrderEntry("39", "Base:Wall", Vector(166.38232421875, -244.3671875, -69.1416015625), Angle(79.803504943848, 42.808940887451, 0), true, false),
  defaultAI.CreateBuildOrderEntry("40", "Base:HeavyMortar", Vector(328.470703125, -169.54711914063, -69.1416015625), Angle(70.343536376953, 33.744956970215, 0), true, true),
  defaultAI.CreateBuildOrderEntry("41", "Base:HeavyMortar", Vector(-81.1318359375, 248.6689453125, -69.1416015625), Angle(66.119575500488, 77.74494934082, 0), true, true),
  defaultAI.CreateBuildOrderEntry("42", "Base:Earthshaker", Vector(293.35302734375, -138.80786132813, -69.1416015625), Angle(69.639701843262, 56.228916168213, 0), true, true),
  defaultAI.CreateBuildOrderEntry("43", "Base:AdvancedFlak", Vector(305.17626953125, 148.1591796875, -69.1416015625), Angle(59.563705444336, 70.308883666992, 0), true, true),
  defaultAI.CreateBuildOrderEntry("44", "Base:AdvancedFlak", Vector(-60.05810546875, 295.73559570313, -69.1416015625), Angle(54.327739715576, 91.692947387695, 0), true, true),
  defaultAI.CreateBuildOrderEntry("45", "Base:AdvancedFlak", Vector(-38.02734375, 22.51806640625, -69.1416015625), Angle(66.603713989258, 88.436882019043, 0), true, true),
  defaultAI.CreateBuildOrderEntry("46", "Base:Wall", Vector(-195.9111328125, 277.8701171875, -69.1416015625), Angle(55.82373046875, 101.19686889648, 0), true, false),
  defaultAI.CreateBuildOrderEntry("47", "Base:Wall", Vector(-332.89013671875, 195.62280273438, -69.1416015625), Angle(58.507709503174, 138.37701416016, 0), true, false),
  defaultAI.CreateBuildOrderEntry("48", "Base:Wall", Vector(-165.32958984375, -217.94213867188, -69.1416015625), Angle(72.411750793457, -86.982795715332, 0), true, false),
  defaultAI.CreateBuildOrderEntry("49", "Base:Wall", Vector(-327.21923828125, -199.59643554688, -69.1416015625), Angle(72.279754638672, -108.36685943604, 0), true, false),
  defaultAI.CreateBuildOrderEntry("50", "Base:Wall", Vector(-471.92626953125, -121.74291992188, -69.1416015625), Angle(72.191757202148, -129.79479980469, 0), true, false),
  defaultAI.CreateBuildOrderEntry("51", "Base:Wall", Vector(-461.6806640625, 98.24658203125, -69.1416015625), Angle(74.919731140137, 114.35300445557, 0), true, false),
  defaultAI.CreateBuildOrderEntry("52", "Base:Wall", Vector(-541.53857421875, -6.843505859375, -69.1416015625), Angle(75.84375, 179.20933532715, 0), true, false),
  defaultAI.CreateBuildOrderEntry("53", "Base:WaterPump", Vector(-398.052734375, -6.214111328125, -69.1416015625), Angle(79.671875, 157.86964416504, 0), true, false),
  defaultAI.CreateBuildOrderEntry("54", "Base:Radar", Vector(-205.333984375, -152.78344726563, -69.1416015625), Angle(72.895874023438, 63.489612579346, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Guardians01", "Base:GuardianFactory", Vector(349.24658203125, -325.17333984375, -69.1416015625), Angle(78.087715148926, -77.830101013184, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Guardians02", "Base:GuardianFactory", Vector(275.4462890625, -341.0869140625, -69.1416015625), Angle(78.087715148926, -78.094093322754, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Medics02", "Base:MedicFactory", Vector(223.43994140625, -356.42236328125, -69.1416015625), Angle(77.779724121094, -71.142097473145, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Earthshakers01", "Base:EarthshakerFactory", Vector(-496.44677734375, -177.64697265625, -69.1416015625), Angle(79.979644775391, -131.81806945801, 0), true, false),
  defaultAI.CreateBuildOrderEntry("HeavyMortars01", "Base:HeavyMortarFactory", Vector(-344.63232421875, -252.54541015625, -69.1416015625), Angle(79.759651184082, -108.98203277588, 0), true, false),
  defaultAI.CreateBuildOrderEntry("HeavyMortars02", "Base:HeavyMortarFactory", Vector(-259.52490234375, -281.81884765625, -69.1416015625), Angle(79.759651184082, -108.98203277588, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Flaks01", "Base:AdvancedFlakFactory", Vector(-156.57568359375, -272.41455078125, -69.1416015625), Angle(72.67569732666, -86.586006164551, 0), true, false),
  defaultAI.CreateBuildOrderEntry("62", "Base:Wall", Vector(-617.037109375, -56.016845703125, -69.1416015625), Angle(76.6357421875, -106.87003326416, 0), true, false),
  defaultAI.CreateBuildOrderEntry("63", "Base:Wall", Vector(-714.28955078125, 45.666748046875, -69.1416015625), Angle(78.703674316406, -166.79786682129, 0), true, false),
  defaultAI.CreateBuildOrderEntry("64", "Base:Wall", Vector(-692.79565429688, 197.17626953125, -69.1416015625), Angle(78.967666625977, 150.78633117676, 0), true, false),
  defaultAI.CreateBuildOrderEntry("65", "Base:Wall", Vector(-22.48486328125, 418.04248046875, -69.1416015625), Angle(75.931648254395, 51.478290557861, 0), true, false),
  defaultAI.CreateBuildOrderEntry("66", "Base:Wall", Vector(-169.4912109375, 481.54052734375, -69.1416015625), Angle(76.06364440918, 79.550308227539, 0), true, false),
  defaultAI.CreateBuildOrderEntry("67", "Base:Wall", Vector(-329.54736328125, 472.37280273438, -69.1416015625), Angle(76.019645690918, 107.75434112549, 0), true, false),
  defaultAI.CreateBuildOrderEntry("68", "Base:Wall", Vector(-484.27783203125, 413.53076171875, -69.1416015625), Angle(75.403648376465, 114.44232940674, 0), true, false),
  defaultAI.CreateBuildOrderEntry("69", "Base:Wall", Vector(-614.02783203125, 314.04833984375, -69.1416015625), Angle(75.227607727051, 142.24990844727, 0), true, false),
  defaultAI.CreateBuildOrderEntry("70", "Base:WaterPump", Vector(-292.03662109375, 370.8857421875, -69.1416015625), Angle(79.01163482666, 113.29784393311, 0), true, false),
  defaultAI.CreateBuildOrderEntry("71", "Base:WaterPump", Vector(-544.033203125, 207.8515625, -69.1416015625), Angle(75.711669921875, 164.16195678711, 0), true, false),
  defaultAI.CreateBuildOrderEntry("72", "Base:Sentry", Vector(-694.078125, -33.091796875, 36.8896484375), Angle(65.987678527832, 175.99783325195, 0), true, false),
  defaultAI.CreateBuildOrderEntry("73", "Base:Sentry", Vector(-515.61572265625, 401.07763671875, 36.8896484375), Angle(64.799652099609, 136.13391113281, 0), true, false),
  defaultAI.CreateBuildOrderEntry("74", "Base:Sentry", Vector(-82.78955078125, 470.396484375, 36.8896484375), Angle(71.267669677734, 84.78589630127, 0), true, false),
  defaultAI.CreateBuildOrderEntry("75", "Base:Sentry", Vector(-388.869140625, 131.82055664063, 36.8896484375), Angle(77.119674682617, 153.99795532227, 0), true, false),
  defaultAI.CreateBuildOrderEntry("76", "Base:FireBase", Vector(-648.55346679688, 7.8896484375, -69.1416015625), Angle(71.971694946289, 141.10591125488, 0), true, false),
  defaultAI.CreateBuildOrderEntry("77", "Base:FireBase", Vector(-110.4306640625, 395.74096679688, -69.1416015625), Angle(67.35173034668, 101.3299407959, 0), true, false),
  defaultAI.CreateBuildOrderEntry("78", "Base:FireBase", Vector(-489.20703125, 360.95629882813, -69.1416015625), Angle(63.831726074219, 115.62998199463, 0), true, false),
  defaultAI.CreateBuildOrderEntry("79", "Base:FireBase", Vector(-310.5068359375, -117.13891601563, -69.1416015625), Angle(79.187835693359, 71.673950195313, 0), true, false),
  defaultAI.CreateBuildOrderEntry("80", "Base:Earthshaker", Vector(-242.7529296875, 178.95922851563, -69.1416015625), Angle(66.251800537109, 74.753997802734, 0), true, true),
  defaultAI.CreateBuildOrderEntry("81", "Base:Wall", Vector(-36.42041015625, 538.541015625, -69.1416015625), Angle(62.423767089844, 143.21809387207, 0), true, false),
  defaultAI.CreateBuildOrderEntry("82", "Base:Wall", Vector(102.12744140625, 611.28002929688, -69.1416015625), Angle(66.163780212402, 93.893951416016, 0), true, false),
  defaultAI.CreateBuildOrderEntry("83", "Base:Wall", Vector(466.65380859375, -157.95166015625, -69.1416015625), Angle(72.455825805664, -72.558090209961, 0), true, false),
  defaultAI.CreateBuildOrderEntry("84", "Base:Wall", Vector(614.84814453125, -89.51171875, -69.1416015625), Angle(72.411819458008, -56.762084960938, 0), true, false),
  defaultAI.CreateBuildOrderEntry("85", "Base:Wall", Vector(705.67333984375, 35.60498046875, -69.1416015625), Angle(73.423774719238, -16.062082290649, 0), true, false),
  defaultAI.CreateBuildOrderEntry("86", "Base:Wall", Vector(702.310546875, 196.5166015625, -69.1416015625), Angle(74.039756774902, 15.881911277771, 0), true, false),
  defaultAI.CreateBuildOrderEntry("87", "Base:Wall", Vector(631.79736328125, 348.3251953125, -69.1416015625), Angle(74.083740234375, 33.833904266357, 0), true, false),
  defaultAI.CreateBuildOrderEntry("88", "Base:Wall", Vector(525.2763671875, 476.95678710938, -69.1416015625), Angle(73.599754333496, 45.009895324707, 0), true, false),
  defaultAI.CreateBuildOrderEntry("89", "Base:Wall", Vector(398.388671875, 582.2197265625, -69.1416015625), Angle(73.599754333496, 54.689861297607, 0), true, false),
  defaultAI.CreateBuildOrderEntry("90", "Base:Wall", Vector(250.2841796875, 622.37915039063, -69.1416015625), Angle(74.919738769531, 97.765953063965, 0), true, false),
  defaultAI.CreateBuildOrderEntry("91", "Base:Wall", Vector(107.62744140625, 664.19311523438, -69.1416015625), Angle(69.33179473877, 51.917922973633, 0), true, false),
  defaultAI.CreateBuildOrderEntry("92", "Base:Wall", Vector(-36.37158203125, 740.24267578125, -69.1416015625), Angle(69.59578704834, 69.297904968262, 0), true, false),
  defaultAI.CreateBuildOrderEntry("93", "Base:Wall", Vector(-185.91259765625, 725.56591796875, -69.1416015625), Angle(72.631736755371, 115.89393615723, 0), true, false),
  defaultAI.CreateBuildOrderEntry("94", "Base:Wall", Vector(-305.8916015625, 615.22216796875, -69.1416015625), Angle(74.567680358887, 146.69386291504, 0), true, false),
  defaultAI.CreateBuildOrderEntry("95", "Base:HalfWall", Vector(-356.74072265625, 506.2451171875, -69.1416015625), Angle(71.927772521973, -10.026083946228, 0), true, false),
  defaultAI.CreateBuildOrderEntry("96", "Base:WaterPump", Vector(-150.92138671875, 601.07495117188, -69.1416015625), Angle(66.163764953613, 6.0779137611389, 0), true, false),
  defaultAI.CreateBuildOrderEntry("97", "Base:WaterPump", Vector(-470.52685546875, 546.37451171875, -69.1416015625), Angle(68.231796264648, 55.225944519043, 0), true, false),
  defaultAI.CreateBuildOrderEntry("98", "Base:Wall", Vector(-573.58251953125, 459.22143554688, -69.1416015625), Angle(74.567855834961, 7.1339583396912, 0), true, false),
  defaultAI.CreateBuildOrderEntry("99", "Base:Wall", Vector(-520.34228515625, 593.44067382813, -69.1416015625), Angle(73.863929748535, -51.034069061279, 0), true, false),
  defaultAI.CreateBuildOrderEntry("100", "Base:Wall", Vector(-386.1865234375, 628.88891601563, -69.1416015625), Angle(71.619934082031, -100.66607666016, 0), true, false),
  defaultAI.CreateBuildOrderEntry("101", "Base:Sentry", Vector(-410.103515625, 631.78735351563, 36.8896484375), Angle(65.32788848877, 146.64978027344, 0), true, false),
  defaultAI.CreateBuildOrderEntry("102", "Base:Sentry", Vector(-105.50244140625, 763.51196289063, 36.8896484375), Angle(65.767837524414, 115.71780395508, 0), true, false),
  defaultAI.CreateBuildOrderEntry("103", "Base:Sentry", Vector(334.314453125, 628.1865234375, 36.8896484375), Angle(68.143867492676, 55.129802703857, 0), true, false),
  defaultAI.CreateBuildOrderEntry("104", "Base:Sentry", Vector(626.6953125, 349.375, 36.8896484375), Angle(62.907825469971, 29.169813156128, 0), true, false),
  defaultAI.CreateBuildOrderEntry("105", "Base:Sentry", Vector(721.2001953125, 124.28588867188, 36.8896484375), Angle(61.147834777832, -0.090187907218933, 0), true, false),
  defaultAI.CreateBuildOrderEntry("106", "Base:Sentry", Vector(554.83447265625, -129.1923828125, 36.8896484375), Angle(67.175842285156, -44.794174194336, 0), true, false),
  defaultAI.CreateBuildOrderEntry("107", "Base:FireBase", Vector(463.783203125, -114.60034179688, -69.1416015625), Angle(70.871887207031, -27.194175720215, 0), true, false),
  defaultAI.CreateBuildOrderEntry("108", "Base:FireBase", Vector(675.33056640625, 129.68359375, -69.1416015625), Angle(61.895919799805, 9.9858150482178, 0), true, false),
  defaultAI.CreateBuildOrderEntry("109", "Base:FireBase", Vector(296.97216796875, 595.408203125, -69.1416015625), Angle(59.563915252686, 76.513824462891, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Tremor01", "Base:Tremor", Vector(535.53564453125, 128.56640625, -69.1416015625), Angle(68.627899169922, 20.281837463379, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Tremor02", "Base:Tremor", Vector(456.8720703125, 303.76123046875, -69.1416015625), Angle(67.351921081543, 44.833824157715, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Tremor03", "Base:Tremor", Vector(317.32373046875, 426.19555664063, -69.1416015625), Angle(66.295951843262, 67.273826599121, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Tremor04", "Base:Tremor", Vector(121.37353515625, 493.44677734375, -69.1416015625), Angle(65.019981384277, 90.945854187012, 0), true, false),
  defaultAI.CreateBuildOrderEntry("114", "Base:ForcefieldGenerator", Vector(549.9599609375, -1.884033203125, -69.1416015625), Angle(61.676044464111, -167.14985656738, 0), true, false),
}

defaultAI.ArmyTeams[MelonCommander.Expansions.Base.Faction.Empire] = {
  EarlySquad = {
    "LightMortars",
    "Missiles",
    "Medics01"
  },
  MidSquad = {
    "Guardians01",
    "Guardians02",
    "Medics02"
  },
  MidArtillerySquad = {
    "Earthshakers01",
    "HeavyMortars01",
    "HeavyMortars02",
    "Flaks01"
  }
}

defaultAI.SpecialInteractions[MelonCommander.Expansions.Base.Faction.Empire] = {
  ["Tremor01"] = defaultAI.UseSuperWeaponOnBiggestIncomeEnemyBase,
  ["Tremor02"] = defaultAI.UseSuperWeaponOnBiggestIncomeEnemyBase,
  ["Tremor03"] = defaultAI.UseSuperWeaponOnBiggestIncomeEnemyBase,
  ["Tremor04"] = defaultAI.UseSuperWeaponOnBiggestIncomeEnemyBase
}

