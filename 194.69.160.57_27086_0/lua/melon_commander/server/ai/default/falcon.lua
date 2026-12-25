-- oink.industries
-- lua source: lua/melon_commander/server/ai/default/falcon.lua
local defaultAI = MelonCommander.AI.GetProvider(MelonCommander.AI.DefaultProvider)

defaultAI.BuildOrders[MelonCommander.Expansions.Base.Faction.Falcon] = {
  defaultAI.CreateBuildOrderEntry("1", "Base:WaterWell", Vector(141.3583984375, 1.2705078125, -7.91796875), Angle(66.660369873047, -171.9002532959, 0), true, false),
  defaultAI.CreateBuildOrderEntry("2", "Base:WaterWell", Vector(-117.3583984375, -38.044555664063, -7.91796875), Angle(75.152374267578, 7.2596864700317, 0), true, false),
  defaultAI.CreateBuildOrderEntry("3", "Base:WaterWell", Vector(-8.0498046875, 108.97229003906, -7.91796875), Angle(71.412391662598, 97.635520935059, 0), true, false),
  defaultAI.CreateBuildOrderEntry("4", "Base:Wall", Vector(-70.15234375, -139.91845703125, -7.91796875), Angle(81.488349914551, 97.635536193848, 0), true, false),
  defaultAI.CreateBuildOrderEntry("5", "Base:Wall", Vector(96.357421875, -117.595703125, -7.91796875), Angle(81.488349914551, 97.635536193848, 0), true, false),
  defaultAI.CreateBuildOrderEntry("6", "Base:Wall", Vector(229.5205078125, -43.42919921875, -7.91796875), Angle(78.848388671875, 140.93144226074, 0), true, false),
  defaultAI.CreateBuildOrderEntry("7", "Base:Wall", Vector(233.92724609375, 89.956787109375, -7.91796875), Angle(78.584373474121, -147.39210510254, 0), true, false),
  defaultAI.CreateBuildOrderEntry("8", "Base:Wall", Vector(107.416015625, 165.93029785156, -7.91796875), Angle(76.516426086426, -95.691864013672, 0), true, false),
  defaultAI.CreateBuildOrderEntry("9", "Base:Wall", Vector(-56.5986328125, 164.19091796875, -7.91796875), Angle(76.428428649902, -82.491928100586, 0), true, false),
  defaultAI.CreateBuildOrderEntry("10", "Base:Wall", Vector(-187.91015625, 88.003540039063, -7.91796875), Angle(76.25244140625, -37.3479347229, 0), true, false),
  defaultAI.CreateBuildOrderEntry("11", "Base:Wall", Vector(-209.4326171875, -53.7470703125, -7.91796875), Angle(76.956420898438, 19.940050125122, 0), true, false),
  defaultAI.CreateBuildOrderEntry("12", "Base:HalfWall", Vector(-166.15673828125, -142.22253417969, -7.91796875), Angle(76.164428710938, 56.988006591797, 0), true, false),
  defaultAI.CreateBuildOrderEntry("13", "Base:Turret", Vector(-222.962890625, 43.775146484375, 98.11328125), Angle(59.312435150146, 56.548034667969, 0), true, false),
  defaultAI.CreateBuildOrderEntry("14", "Base:Turret", Vector(239.13427734375, 74.895874023438, 98.11328125), Angle(46.508365631104, 106.70798492432, 0), true, false),
  defaultAI.CreateBuildOrderEntry("15", "Base:LaserScout", Vector(785.796875, 67.845825195313, -7.91796875), Angle(47.432346343994, 64.071990966797, 0), true, false),
  defaultAI.CreateBuildOrderEntry("16", "Base:LaserScout", Vector(-115.22607421875, 771.26904296875, -7.91796875), Angle(38.896373748779, 95.575996398926, 0), true, false),
  defaultAI.CreateBuildOrderEntry("17", "Base:LaserScout", Vector(-778.81982421875, -97.459838867188, -7.91796875), Angle(48.400371551514, 124.66004180908, 0), true, false),
  defaultAI.CreateBuildOrderEntry("18", "Base:LaserScout", Vector(100.7626953125, -778.98217773438, -7.91796875), Angle(71.456359863281, 89.195983886719, 0), true, false),
  defaultAI.CreateBuildOrderEntry("19", "Base:Radar", Vector(-250.84130859375, -94.2119140625, -7.91796875), Angle(65.956275939941, 106.92786407471, 0), true, false),
  defaultAI.CreateBuildOrderEntry("20", "Base:HalfWall", Vector(-240.08056640625, -138.63525390625, -7.91796875), Angle(69.168251037598, 107.49989318848, 0), true, false),
  defaultAI.CreateBuildOrderEntry("21", "Base:HalfWall", Vector(-281.81787109375, 8.8670654296875, -7.91796875), Angle(58.960266113281, 106.79591369629, 0), true, false),
  defaultAI.CreateBuildOrderEntry("22", "Base:Wall", Vector(-304.5, -79.212280273438, -7.91796875), Angle(70.576202392578, 16.375873565674, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Jetpacks01", "Base:AssaultJetpackFactory", Vector(299.23974609375, 127.43176269531, -7.91796875), Angle(66.748107910156, 123.69200134277, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Jetpacks02", "Base:AssaultJetpackFactory", Vector(-245.3486328125, 121.73718261719, -7.91796875), Angle(70.795974731445, 49.243831634521, 0), true, false),
  defaultAI.CreateBuildOrderEntry("25", "Base:Wall", Vector(-347.7646484375, 76.41162109375, -7.91796875), Angle(77.043907165527, 14.043827056885, 0), true, false),
  defaultAI.CreateBuildOrderEntry("26", "Base:Wall", Vector(-293.876953125, 193.39099121094, -7.91796875), Angle(76.427909851074, -62.824100494385, 0), true, false),
  defaultAI.CreateBuildOrderEntry("27", "Base:Wall", Vector(-145.634765625, 200.85375976563, -7.91796875), Angle(74.403907775879, -114.787940979, 0), true, false),
  defaultAI.CreateBuildOrderEntry("28", "Base:Wall", Vector(262.470703125, 199.25427246094, -7.91796875), Angle(72.775947570801, -59.303874969482, 0), true, false),
  defaultAI.CreateBuildOrderEntry("29", "Base:Wall", Vector(373.259765625, 166.91467285156, -7.91796875), Angle(78.099792480469, -151.00012207031, 0), true, false),
  defaultAI.CreateBuildOrderEntry("30", "Base:Wall", Vector(343.75439453125, 51.802001953125, -7.91796875), Angle(75.371765136719, 122.4517364502, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Rangers", "Base:RangerFactory", Vector(155.37646484375, -335.02282714844, -7.91796875), Angle(67.979545593262, -82.403884887695, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Medics", "Base:MedicFactory", Vector(89.8505859375, -341.26721191406, -7.91796875), Angle(68.067543029785, -78.927932739258, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Snipers", "Base:LaserSniperFactory", Vector(47.6376953125, -350.74658203125, -7.91796875), Angle(67.979545593262, -80.819892883301, 0), true, false),
  defaultAI.CreateBuildOrderEntry("34", "Base:Wall", Vector(-113.5810546875, -236.51586914063, -7.91796875), Angle(72.379539489746, -165.34382629395, 0), true, false),
  defaultAI.CreateBuildOrderEntry("35", "Base:Wall", Vector(201.875, -188.88977050781, -7.91796875), Angle(78.451515197754, 12.812173843384, 0), true, false),
  defaultAI.CreateBuildOrderEntry("36", "Base:Wall", Vector(138.9638671875, -276.55200195313, -7.91796875), Angle(80.431488037109, -83.767723083496, 0), true, false),
  defaultAI.CreateBuildOrderEntry("37", "Base:Wall", Vector(-18.85546875, -298.66149902344, -7.91796875), Angle(80.519485473633, -76.991836547852, 0), true, false),
  defaultAI.CreateBuildOrderEntry("38", "Base:WaterWell", Vector(130.11669921875, 244.43286132813, -7.91796875), Angle(81.223419189453, -97.759910583496, 0), true, false),
  defaultAI.CreateBuildOrderEntry("39", "Base:WaterWell", Vector(-103.826171875, 273.90203857422, -7.91796875), Angle(79.903450012207, -116.37206268311, 0), true, false),
  defaultAI.CreateBuildOrderEntry("40", "Base:Wall", Vector(-226.01220703125, 311.52587890625, -7.91796875), Angle(75.283493041992, 3.1759555339813, 0), true, false),
  defaultAI.CreateBuildOrderEntry("41", "Base:Wall", Vector(-147.50439453125, 391.38525390625, -7.91796875), Angle(71.631500244141, -88.784118652344, 0), true, false),
  defaultAI.CreateBuildOrderEntry("42", "Base:Wall", Vector(16.9912109375, 371.20422363281, -7.91796875), Angle(70.355537414551, -104.84405517578, 0), true, false),
  defaultAI.CreateBuildOrderEntry("43", "Base:Wall", Vector(179.2216796875, 327.23675537109, -7.91796875), Angle(70.267539978027, -105.46001434326, 0), true, false),
  defaultAI.CreateBuildOrderEntry("44", "Base:HalfWall", Vector(290.3115234375, 272.83868408203, -7.91796875), Angle(65.779541015625, -132.69590759277, 0), true, false),
  defaultAI.CreateBuildOrderEntry("45", "Base:Turret", Vector(62.63916015625, 361.45153808594, 98.11328125), Angle(56.583507537842, -112.23592376709, 0), true, false),
  defaultAI.CreateBuildOrderEntry("46", "Base:Turret", Vector(335.7705078125, 241.23883056641, 98.11328125), Angle(55.9674949646, -104.2719039917, 0), true, false),
  defaultAI.CreateBuildOrderEntry("47", "Base:Turret", Vector(-227.0029296875, 310.17230224609, 98.11328125), Angle(47.431491851807, -114.74402618408, 0), true, false),
  defaultAI.CreateBuildOrderEntry("48", "Base:Turret", Vector(211.978515625, -264.41333007813, 96.404296875), Angle(47.827503204346, -77.564025878906, 0), true, false),
  defaultAI.CreateBuildOrderEntry("49", "Base:Turret", Vector(-87.49755859375, -313.93408203125, 98.11328125), Angle(43.735591888428, -97.672035217285, 0), true, false),
  defaultAI.CreateBuildOrderEntry("KingFighters01", "Base:KingFighterFactory", Vector(108.99462890625, -181.09692382813, -7.91796875), Angle(75.327507019043, -75.672004699707, 0), true, false),
  defaultAI.CreateBuildOrderEntry("KingFighters02", "Base:KingFighterFactory", Vector(-35.857421875, -202.88830566406, -7.91796875), Angle(75.371505737305, -83.680046081543, 0), true, false),
  defaultAI.CreateBuildOrderEntry("52", "Base:Wall", Vector(-428.994140625, 217.21813964844, -7.91796875), Angle(80.519561767578, 44.976020812988, 0), true, false),
  defaultAI.CreateBuildOrderEntry("53", "Base:WaterPump", Vector(-354.275390625, 324.67767333984, -7.91796875), Angle(75.283615112305, 48.716011047363, 0), true, false),
  defaultAI.CreateBuildOrderEntry("54", "Base:Wall", Vector(-465.52978515625, 351.50756835938, -7.91796875), Angle(77.571670532227, -16.579984664917, 0), true, false),
  defaultAI.CreateBuildOrderEntry("55", "Base:Wall", Vector(-360.50341796875, 434.82421875, -7.91796875), Angle(73.655685424805, -86.187965393066, 0), true, false),
  defaultAI.CreateBuildOrderEntry("56", "Base:HalfWall", Vector(-243.994140625, 418.26965332031, -7.91796875), Angle(70.751762390137, -125.78798675537, 0), true, false),
  defaultAI.CreateBuildOrderEntry("57", "Base:WaterPump", Vector(212.5322265625, 449.28625488281, -7.91796875), Angle(71.631698608398, -63.527988433838, 0), true, false),
  defaultAI.CreateBuildOrderEntry("58", "Base:Wall", Vector(75.57080078125, 441.24645996094, -7.91796875), Angle(75.679664611816, -18.823999404907, 0), true, false),
  defaultAI.CreateBuildOrderEntry("59", "Base:Wall", Vector(172.92578125, 554.05914306641, -7.91796875), Angle(73.699722290039, -63.616073608398, 0), true, false),
  defaultAI.CreateBuildOrderEntry("60", "Base:Wall", Vector(294.3603515625, 524.36987304688, -7.91796875), Angle(70.487747192383, -146.86447143555, 0), true, false),
  defaultAI.CreateBuildOrderEntry("61", "Base:Wall", Vector(296.29443359375, 382.65850830078, -7.91796875), Angle(68.199714660645, 146.25579833984, 0), true, false),
  defaultAI.CreateBuildOrderEntry("62", "Base:WaterPump", Vector(-150.62890625, 538.57220458984, -7.91796875), Angle(68.463760375977, -112.06003570557, 0), true, false),
  defaultAI.CreateBuildOrderEntry("63", "Base:Wall", Vector(-280.7744140625, 523.77270507813, -7.91796875), Angle(68.243789672852, -13.412015914917, 0), true, false),
  defaultAI.CreateBuildOrderEntry("64", "Base:Wall", Vector(-193.0927734375, 646.37548828125, -7.91796875), Angle(63.359752655029, -60.492042541504, 0), true, false),
  defaultAI.CreateBuildOrderEntry("65", "Base:Wall", Vector(-68.72900390625, 623.22521972656, -7.91796875), Angle(57.595764160156, -141.49591064453, 0), true, false),
  defaultAI.CreateBuildOrderEntry("66", "Base:Wall", Vector(-38.705078125, 478.21936035156, -7.91796875), Angle(59.663753509521, 165.57192993164, 0), true, false),
  defaultAI.CreateBuildOrderEntry("67", "Base:Turret", Vector(252.55712890625, 589.76428222656, 98.11328125), Angle(68.023780822754, -170.66798400879, 0), true, false),
  defaultAI.CreateBuildOrderEntry("68", "Base:Turret", Vector(-120.2001953125, 682.21911621094, 98.11328125), Angle(52.799808502197, 178.33195495605, 0), true, false),
  defaultAI.CreateBuildOrderEntry("69", "Base:Turret", Vector(-438.3349609375, 427.732421875, 98.11328125), Angle(49.059814453125, -163.97988891602, 0), true, false),
  defaultAI.CreateBuildOrderEntry("70", "Base:ForcefieldGenerator", Vector(8.3935546875, 229.38043212891, -7.91796875), Angle(60.631744384766, -103.17186737061, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Missiles01", "Base:MissileFactory", Vector(384.60791015625, 6.288818359375, -7.91796875), Angle(72.511795043945, -57.675640106201, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Missiles02", "Base:MissileFactory", Vector(272.431640625, -140.84191894531, -7.91796875), Angle(73.303764343262, -13.367654800415, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Motherships01", "Base:MothershipFactory", Vector(-404.59716796875, 81.86669921875, -7.91796875), Angle(79.199882507324, -77.255683898926, 0), true, false),
  defaultAI.CreateBuildOrderEntry("74", "Base:Wall", Vector(-361.435546875, -176.80004882813, -7.91796875), Angle(69.21183013916, -78.88370513916, 0), true, false),
  defaultAI.CreateBuildOrderEntry("75", "Base:Wall", Vector(-513.6416015625, -143.888671875, -7.91796875), Angle(73.171821594238, -125.69976806641, 0), true, false),
  defaultAI.CreateBuildOrderEntry("76", "Base:Wall", Vector(-628.95947265625, -27.352294921875, -7.91796875), Angle(72.995803833008, -148.09573364258, 0), true, false),
  defaultAI.CreateBuildOrderEntry("77", "Base:Wall", Vector(-640.75048828125, 119.16674804688, -7.91796875), Angle(75.811752319336, 156.77241516113, 0), true, false),
  defaultAI.CreateBuildOrderEntry("78", "Base:Wall", Vector(-558.79296875, 232.83068847656, -7.91796875), Angle(76.031761169434, 127.46839141846, 0), true, false),
  defaultAI.CreateBuildOrderEntry("79", "Base:Turret", Vector(-617.09423828125, 187.07873535156, 98.11328125), Angle(74.183769226074, 142.34045410156, 0), true, false),
  defaultAI.CreateBuildOrderEntry("80", "Base:Turret", Vector(-545.50439453125, -118.63647460938, 98.11328125), Angle(78.715789794922, -140.52757263184, 0), true, false),
  defaultAI.CreateBuildOrderEntry("81", "Base:WaterPump", Vector(-391.70947265625, 574.79699707031, -7.91796875), Angle(71.103782653809, 120.07639312744, 0), true, false),
  defaultAI.CreateBuildOrderEntry("82", "Base:Wall", Vector(-514.20458984375, 481.1240234375, -7.91796875), Angle(76.119720458984, 52.360359191895, 0), true, false),
  defaultAI.CreateBuildOrderEntry("83", "Base:Wall", Vector(-523.91015625, 585.185546875, -7.91796875), Angle(70.663749694824, -44.747673034668, 0), true, false),
  defaultAI.CreateBuildOrderEntry("84", "Base:Wall", Vector(-386.4873046875, 672.78747558594, -7.91796875), Angle(68.991775512695, -71.763671875, 0), true, false),
  defaultAI.CreateBuildOrderEntry("85", "Base:Wall", Vector(-230.4287109375, 687.09521484375, -7.91796875), Angle(70.355743408203, -99.263687133789, 0), true, false),
  defaultAI.CreateBuildOrderEntry("86", "Base:Turret", Vector(-461.3740234375, 648.14624023438, 98.11328125), Angle(63.755725860596, -82.587585449219, 0), true, false),
  defaultAI.CreateBuildOrderEntry("87", "Base:WaterPump", Vector(63.0380859375, 664.44055175781, -7.91796875), Angle(61.995697021484, -96.53564453125, 0), true, false),
  defaultAI.CreateBuildOrderEntry("88", "Base:Wall", Vector(-49.6337890625, 732.67797851563, -7.91796875), Angle(66.395729064941, -55.263637542725, 0), true, false),
  defaultAI.CreateBuildOrderEntry("89", "Base:Wall", Vector(96.376953125, 767.5849609375, -7.91796875), Angle(68.067726135254, -100.84758758545, 0), true, false),
  defaultAI.CreateBuildOrderEntry("90", "Base:Wall", Vector(213.1318359375, 675.71734619141, -7.91796875), Angle(68.199699401855, -153.99954223633, 0), true, false),
  defaultAI.CreateBuildOrderEntry("91", "Base:Turret", Vector(115.8349609375, 766.45562744141, 98.11328125), Angle(64.635673522949, -149.11544799805, 0), true, false),
  defaultAI.CreateBuildOrderEntry("92", "Base:Wall", Vector(430.84912109375, 451.48303222656, -7.91796875), Angle(75.547668457031, -92.795372009277, 0), true, false),
  defaultAI.CreateBuildOrderEntry("93", "Base:Wall", Vector(566.64892578125, 384.17114257813, -7.91796875), Angle(74.931686401367, -139.61143493652, 0), true, false),
  defaultAI.CreateBuildOrderEntry("94", "Base:Wall", Vector(602.33056640625, 241.37292480469, -7.91796875), Angle(73.831672668457, 166.7964630127, 0), true, false),
  defaultAI.CreateBuildOrderEntry("95", "Base:Wall", Vector(499.1630859375, 129.32153320313, -7.91796875), Angle(71.191711425781, 111.40048980713, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Bombers01", "Base:SupersonicBomberFactory", Vector(443.7412109375, 360.49737548828, -7.91796875), Angle(65.867698669434, 116.28451538086, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Bombers02", "Base:SupersonicBomberFactory", Vector(513.4638671875, 250.1337890625, -7.91796875), Angle(71.455688476563, 114.26052856445, 0), true, false),
  defaultAI.CreateBuildOrderEntry("98", "Base:Turret", Vector(573.59814453125, 153.837890625, 91.7734375), Angle(73.655700683594, 112.50050354004, 0), true, false),
  defaultAI.CreateBuildOrderEntry("99", "Base:Turret", Vector(493.47509765625, 443.95434570313, 86.75390625), Angle(62.391731262207, 109.37655639648, 0), true, false),
  defaultAI.CreateBuildOrderEntry("100", "Base:Wall", Vector(531.4892578125, 528.02752685547, -7.91796875), Angle(74.887664794922, 163.23287963867, 0), true, false),
  defaultAI.CreateBuildOrderEntry("101", "Base:Wall", Vector(475.47900390625, 632.44274902344, -7.91796875), Angle(72.951721191406, -118.00701141357, 0), true, false),
  defaultAI.CreateBuildOrderEntry("102", "Base:Wall", Vector(320.3125, 684.37847900391, -7.91796875), Angle(71.76375579834, -99.922950744629, 0), true, false),
  defaultAI.CreateBuildOrderEntry("103", "Base:HalfWall", Vector(211.546875, 722.03533935547, -7.91796875), Angle(71.983726501465, -124.65088653564, 0), true, false),
  defaultAI.CreateBuildOrderEntry("IonCannon", "Base:IonCannon", Vector(414.81201171875, 537.89776611328, -7.91796875), Angle(69.915771484375, -95.654777526855, 0), true, false),
  defaultAI.CreateBuildOrderEntry("105", "Base:Turret", Vector(542.873046875, 566.3359375, 98.11328125), Angle(71.895790100098, -101.90272521973, 0), true, false),
  defaultAI.CreateBuildOrderEntry("106", "Base:Turret", Vector(326.85302734375, 682.99987792969, 98.11328125), Angle(70.135810852051, -133.67068481445, 0), true, false),
  defaultAI.CreateBuildOrderEntry("Motherships02", "Base:MothershipFactory", Vector(-607.21044921875, 380.90118408203, -7.91796875), Angle(55.791759490967, 13.765303611755, 0), true, false),
  defaultAI.CreateBuildOrderEntry("108", "Base:Wall", Vector(-657.69873046875, 254.28454589844, -7.91796875), Angle(61.291748046875, 27.845306396484, 0), true, false),
  defaultAI.CreateBuildOrderEntry("109", "Base:Wall", Vector(-667.63720703125, 404.57000732422, -7.91796875), Angle(65.207763671875, -24.03071975708, 0), true, false),
  defaultAI.CreateBuildOrderEntry("110", "Base:HalfWall", Vector(-610.07666015625, 504.24438476563, -7.91796875), Angle(67.055732727051, -50.606731414795, 0), true, false),
  defaultAI.CreateBuildOrderEntry("111", "Base:Turret", Vector(-632.7138671875, 483.24517822266, 98.11328125), Angle(62.523742675781, -43.698741912842, 0), true, false),
  defaultAI.CreateBuildOrderEntry("112", "Base:Turret", Vector(-667.21044921875, 273.66064453125, 98.11328125), Angle(50.599742889404, -46.646728515625, 0), true, false),
}

defaultAI.ArmyTeams[MelonCommander.Expansions.Base.Faction.Falcon] = {
  EarlyJetpacksSquad = {
    "Jetpacks01",
    "Jetpacks02"
  },
  MidSquad = {
    "Rangers",
    "Medics",
    "Snipers"
  },
  MidFightersSquad = {
    "KingFighters01",
    "KingFighters02"
  },
  LateMissiles = {
    "Missiles01",
    "Missiles02"
  },
  LateMotherships = {
    "Motherships01"
  },
  LateBombers = {
    "Bombers01",
    "Bombers02"
  },
  SuperLateMotherships = {
    "Motherships02"
  }
}

defaultAI.SpecialInteractions[MelonCommander.Expansions.Base.Faction.Falcon] = {
  ["IonCannon"] = defaultAI.UseSuperWeaponOnMostSpammedUnit
}

