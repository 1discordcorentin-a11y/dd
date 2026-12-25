-- oink.industries
-- lua source: lua/melon_commander/server/ai/default/vanilla.lua
local defaultAI = MelonCommander.AI.GetProvider(MelonCommander.AI.DefaultProvider)

defaultAI.BuildOrders[MelonCommander.Expansions.Base.Faction.Vanilla] = {
  defaultAI.CreateBuildOrderEntry("1", "Base:WaterWell", Vector(140.47190856934, -15.370304107666, -7.91796875), Angle(88.208023071289, -178.20930480957, 0), true, false),
  defaultAI.CreateBuildOrderEntry("2", "Base:WaterWell", Vector(7.1478576660156, 140.84643554688, -7.91796875), Angle(82.752075195313, -88.185165405273, 0), true, false),
  defaultAI.CreateBuildOrderEntry("3", "Base:WaterWell", Vector(-140.751953125, -14.407241821289, -7.91796875), Angle(80.507995605469, 1.8828407526016, 0), true, false),
  defaultAI.CreateBuildOrderEntry("4", "Base:Wall", Vector(-188.24588012695, -16.078567504883, -7.91796875), Angle(81.739959716797, 1.6628413200378, 0), true, false),
  defaultAI.CreateBuildOrderEntry("5", "Base:Wall", Vector(-193.05554199219, 149.60154724121, -7.91796875), Angle(81.739959716797, 1.6628413200378, 0), true, false),
  defaultAI.CreateBuildOrderEntry("6", "Base:Wall", Vector(-114.37036895752, 230.54110717773, -7.91796875), Angle(78.880027770996, -89.153091430664, 0), true, false),
  defaultAI.CreateBuildOrderEntry("7", "Base:Wall", Vector(50.211074829102, 231.49801635742, -7.91796875), Angle(78.792030334473, -89.285087585449, 0), true, false),
  defaultAI.CreateBuildOrderEntry("8", "Base:Wall", Vector(163.5987701416, 157.40390014648, -7.91796875), Angle(74.568046569824, -159.06953430176, 0), true, false),
  defaultAI.CreateBuildOrderEntry("9", "Base:Wall", Vector(192.08377075195, -3.3861961364746, -7.91796875), Angle(72.984085083008, 179.94242858887, 0), true, false),
  defaultAI.CreateBuildOrderEntry("10", "Base:Wall", Vector(111.50080871582, -89.207336425781, -7.91796875), Angle(72.324089050293, 89.25830078125, 0), true, false),
  defaultAI.CreateBuildOrderEntry("11", "Base:Wall", Vector(-54.964729309082, -89.806762695313, -7.91796875), Angle(72.50008392334, 90.754257202148, 0), true, false),
  defaultAI.CreateBuildOrderEntry("12", "Base:HalfWall", Vector(-149.77694702148, -93.144172668457, -7.91796875), Angle(72.852073669434, 93.966186523438, 0), true, false),
  defaultAI.CreateBuildOrderEntry("13", "Base:Scout", Vector(-24.016994476318, 778.18200683594, -7.91796875), Angle(33.252223968506, 90.490165710449, 0), true, false),
  defaultAI.CreateBuildOrderEntry("14", "Base:Scout", Vector(769.27648925781, 74.133728027344, -7.91796875), Angle(41.392265319824, 52.298175811768, 0), true, false),
  defaultAI.CreateBuildOrderEntry("15", "Base:Scout", Vector(-28.862121582031, -771.52014160156, -7.91796875), Angle(81.740249633789, 96.870147705078, 0), true, false),
  defaultAI.CreateBuildOrderEntry("16", "Base:Scout", Vector(-774.78173828125, -46.342407226563, -7.91796875), Angle(43.768260955811, 130.79414367676, 0), true, false),
  defaultAI.CreateBuildOrderEntry("17", "Base:Turret", Vector(-189.97915649414, 79.288543701172, 98.11328125), Angle(40.556232452393, 94.318008422852, 0), true, false),
  defaultAI.CreateBuildOrderEntry("18", "Base:Turret", Vector(192.05551147461, 88.470840454102, 98.11328125), Angle(42.58020401001, 91.942016601563, 0), true, false),
  defaultAI.CreateBuildOrderEntry("EarlyMarines", "Base:MarineFactory", Vector(57.474731445313, -122.49452209473, -7.91796875), Angle(85.788139343262, -105.16984558105, 0), true, false),
  defaultAI.CreateBuildOrderEntry("EarlyMedics", "Base:MedicFactory", Vector(-19.054790496826, -123.45261383057, -7.91796875), Angle(85.260154724121, -71.553955078125, 0), true, false),
  defaultAI.CreateBuildOrderEntry("21", "Base:HalfWall", Vector(-227.40356445313, -95.018508911133, -7.91796875), Angle(76.2841796875, -88.273918151855, 0), true, false),
  defaultAI.CreateBuildOrderEntry("22", "Base:Wall", Vector(-266.79248046875, -14.468509674072, -7.91796875), Angle(82.796112060547, 1.1699465513229, 0), true, false),
  defaultAI.CreateBuildOrderEntry("23", "Base:HalfWall", Vector(-229.78057861328, 65.119316101074, -7.91796875), Angle(80.772178649902, -89.645980834961, 0), true, false),
  defaultAI.CreateBuildOrderEntry("24", "Base:Radar", Vector(-228.2940826416, -21.050415039063, -7.91796875), Angle(73.028182983398, -89.25, 0), true, false),
  defaultAI.CreateBuildOrderEntry("25", "Base:HalfWall", Vector(-240.04516601563, 230.41995239258, -7.91796875), Angle(52.084217071533, 90.622039794922, 0), true, false),
  defaultAI.CreateBuildOrderEntry("26", "Base:Wall", Vector(-274.22583007813, 148.10060119629, -7.91796875), Angle(67.704284667969, 2.0060393810272, 0), true, false),
  defaultAI.CreateBuildOrderEntry("EarlyJetpacks", "Base:JetpackFactory", Vector(-229.59167480469, 148.26712036133, -7.91796875), Angle(77.428329467773, 1.9180396795273, 0), true, false),
  defaultAI.CreateBuildOrderEntry("28", "Base:Mortar", Vector(-227.77169799805, 27.609512329102, -7.91796875), Angle(75.932395935059, 26.470054626465, 0), true, true),
  defaultAI.CreateBuildOrderEntry("29", "Base:Wall", Vector(277.36740112305, -90.957855224609, -7.91796875), Angle(76.81224822998, 88.861976623535, 0), true, false),
  defaultAI.CreateBuildOrderEntry("30", "Base:Wall", Vector(358.8659362793, -11.368034362793, -7.91796875), Angle(74.96418762207, 179.9859161377, 0), true, false),
  defaultAI.CreateBuildOrderEntry("31", "Base:Wall", Vector(358.90658569336, 155.1319732666, -7.91796875), Angle(74.96418762207, 179.9859161377, 0), true, false),
  defaultAI.CreateBuildOrderEntry("32", "Base:Wall", Vector(278.77694702148, 233.65621948242, -7.91796875), Angle(73.336143493652, -88.449897766113, 0), true, false),
  defaultAI.CreateBuildOrderEntry("33", "Base:HalfWall", Vector(157.85806274414, 234.74627685547, -7.91796875), Angle(72.016181945801, -91.133964538574, 0), true, false),
  defaultAI.CreateBuildOrderEntry("34", "Base:Turret", Vector(358.56460571289, -86.785583496094, 98.11328125), Angle(55.472232818604, -93.290000915527, 0), true, false),
  defaultAI.CreateBuildOrderEntry("35", "Base:Turret", Vector(361.47738647461, 234.88507080078, 98.11328125), Angle(75.40421295166, -97.866035461426, 0), true, false),
  defaultAI.CreateBuildOrderEntry("36", "Base:Turret", Vector(-172.55706787109, -94.607025146484, 98.11328125), Angle(42.668437957764, 91.025886535645, 0), true, false),
  defaultAI.CreateBuildOrderEntry("37", "Base:Turret", Vector(-207.91741943359, 227.52398681641, 98.11328125), Angle(39.588512420654, 81.301795959473, 0), true, false),
  defaultAI.CreateBuildOrderEntry("38", "Base:WaterWell", Vector(282.22146606445, 5.9730834960938, -7.91796875), Angle(72.148490905762, 179.99388122559, 0), true, false),
  defaultAI.CreateBuildOrderEntry("39", "Base:WaterWell", Vector(263.16003417969, 166.14318847656, -7.91796875), Angle(82.928573608398, -89.278007507324, 0), true, false),
  defaultAI.CreateBuildOrderEntry("40", "Base:WaterPump", Vector(7.2428665161133, 362.39068603516, -7.91796875), Angle(76.284637451172, -89.366386413574, 0), true, false),
  defaultAI.CreateBuildOrderEntry("41", "Base:Wall", Vector(155.53622436523, 316.29217529297, -7.91796875), Angle(75.844596862793, 177.66181945801, 0), true, false),
  defaultAI.CreateBuildOrderEntry("42", "Base:Wall", Vector(94.950592041016, 449.69055175781, -7.91796875), Angle(67.572692871094, -129.09770202637, 0), true, false),
  defaultAI.CreateBuildOrderEntry("43", "Base:Wall", Vector(-45.170745849609, 474.63092041016, -7.91796875), Angle(69.068702697754, -71.281692504883, 0), true, false),
  defaultAI.CreateBuildOrderEntry("44", "Base:Wall", Vector(-127.00886535645, 367.5576171875, -7.91796875), Angle(69.816635131836, -3.7416954040527, 0), true, false),
  defaultAI.CreateBuildOrderEntry("45", "Base:HalfWall", Vector(-156.96765136719, 260.98159790039, -7.91796875), Angle(66.824630737305, -38.193748474121, 0), true, false),
  defaultAI.CreateBuildOrderEntry("46", "Base:Turret", Vector(29.32299041748, 499.08447265625, 98.11328125), Angle(67.264602661133, -30.09778213501, 0), true, false),
  defaultAI.CreateBuildOrderEntry("47", "Base:Mortar", Vector(-69.44189453125, 262.58898925781, -7.91796875), Angle(65.196662902832, 0.39420160651207, 0), true, true),
  defaultAI.CreateBuildOrderEntry("48", "Base:WaterPump", Vector(286.98812866211, 385.03961181641, -7.91796875), Angle(63.568664550781, -85.097709655762, 0), true, false),
  defaultAI.CreateBuildOrderEntry("49", "Base:Wall", Vector(174.78291320801, 487.99078369141, -7.91796875), Angle(70.960762023926, -47.389705657959, 0), true, false),
  defaultAI.CreateBuildOrderEntry("50", "Base:Wall", Vector(312.02047729492, 517.80938720703, -7.91796875), Angle(69.860794067383, -107.22970581055, 0), true, false),
  defaultAI.CreateBuildOrderEntry("51", "Base:Wall", Vector(398.07009887695, 412.70584106445, -7.91796875), Angle(67.924812316895, -176.88241577148, 0), true, false),
  defaultAI.CreateBuildOrderEntry("52", "Base:Wall", Vector(390.63842773438, 251.6520690918, -7.91796875), Angle(71.444763183594, 171.58979797363, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MidGunners", "Base:GunnerFactory", Vector(314.2712097168, -149.41441345215, -7.91796875), Angle(73.11653137207, -90.686256408691, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MidMissiles", "Base:MissileFactory", Vector(239.34735107422, -151.60797119141, -7.91796875), Angle(72.764541625977, -90.378265380859, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MidSnipers", "Base:SniperFactory", Vector(172.34614562988, -148.97019958496, -7.91796875), Angle(72.984535217285, -90.202270507813, 0), true, false),
  defaultAI.CreateBuildOrderEntry("56", "Base:WaterPump", Vector(-247.90270996094, 381.03082275391, -7.91796875), Angle(66.252578735352, -109.25406646729, 0), true, false),
  defaultAI.CreateBuildOrderEntry("57", "Base:Wall", Vector(-182.69770812988, 502.77563476563, -7.91796875), Angle(76.724594116211, -132.39823913574, 0), true, false),
  defaultAI.CreateBuildOrderEntry("58", "Base:Wall", Vector(-303.79669189453, 501.66595458984, -7.91796875), Angle(77.120613098145, -47.258228302002, 0), true, false),
  defaultAI.CreateBuildOrderEntry("59", "Base:Wall", Vector(-359.49960327148, 366.32531738281, -7.91796875), Angle(74.656646728516, 1.5817704200745, 0), true, false),
  defaultAI.CreateBuildOrderEntry("60", "Base:HalfWall", Vector(-316.04937744141, 260.52673339844, -7.91796875), Angle(71.576698303223, 55.437698364258, 0), true, false),
  defaultAI.CreateBuildOrderEntry("61", "Base:Turret", Vector(-246.52471923828, 552.99523925781, 98.11328125), Angle(63.348701477051, 3.2976939678192, 0), true, false),
  defaultAI.CreateBuildOrderEntry("62", "Base:Turret", Vector(283.75732421875, 524.39270019531, 98.11328125), Angle(49.488697052002, -3.1703054904938, 0), true, false),
  defaultAI.CreateBuildOrderEntry("63", "Base:Wall", Vector(-352.58163452148, -95.005493164063, -7.91796875), Angle(76.636764526367, 89.450500488281, 0), true, false),
  defaultAI.CreateBuildOrderEntry("64", "Base:Wall", Vector(-434.32693481445, -12.502826690674, -7.91796875), Angle(76.944847106934, 0.17448905110359, 0), true, false),
  defaultAI.CreateBuildOrderEntry("65", "Base:Wall", Vector(-434.83792114258, 155.4965057373, -7.91796875), Angle(76.944847106934, 0.17448905110359, 0), true, false),
  defaultAI.CreateBuildOrderEntry("66", "Base:HalfWall", Vector(-380.08535766602, 240.17053222656, -7.91796875), Angle(63.788940429688, -53.021472930908, 0), true, false),
  defaultAI.CreateBuildOrderEntry("67", "Base:Shotgunner", Vector(-402.34756469727, 266.84872436523, -7.91796875), Angle(76.856956481934, -173.2653503418, 0), true, true),
  defaultAI.CreateBuildOrderEntry("MidFighters01", "Base:FighterFactory", Vector(-339.86029052734, 185.86293029785, -7.91796875), Angle(88.164848327637, -160.72523498535, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MidFighters02", "Base:FighterFactory", Vector(-334.56436157227, 37.357368469238, -7.91796875), Angle(83.984962463379, -173.88143920898, 0), true, false),
  defaultAI.CreateBuildOrderEntry("70", "Base:Turret", Vector(-429.14880371094, -90.073699951172, 95.529296875), Angle(67.177001953125, -137.22926330566, 0), true, false),
  defaultAI.CreateBuildOrderEntry("71", "Base:Mortar", Vector(-344.84811401367, 93.512130737305, -7.91796875), Angle(65.725036621094, -9.021333694458, 0), true, true),
  defaultAI.CreateBuildOrderEntry("72", "Base:Wall", Vector(445.89315795898, -93.128402709961, -7.91796875), Angle(74.173049926758, 89.582695007324, 0), true, false),
  defaultAI.CreateBuildOrderEntry("73", "Base:Wall", Vector(559.76831054688, -16.048461914063, -7.91796875), Angle(65.240997314453, 155.58280944824, 0), true, false),
  defaultAI.CreateBuildOrderEntry("74", "Base:Wall", Vector(588.47033691406, 140.60810852051, -7.91796875), Angle(67.748870849609, -176.52131652832, 0), true, false),
  defaultAI.CreateBuildOrderEntry("75", "Base:Wall", Vector(532.82385253906, 283.41543579102, -7.91796875), Angle(73.116821289063, -141.40928649902, 0), true, false),
  defaultAI.CreateBuildOrderEntry("76", "Base:HalfWall", Vector(445.60562133789, 349.71105957031, -7.91796875), Angle(67.616798400879, -92.921226501465, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MidBombers01", "Base:BomberFactory", Vector(438.20037841797, 65.187347412109, -7.91796875), Angle(66.384796142578, -110.65314483643, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MidBombers02", "Base:BomberFactory", Vector(453.94021606445, 240.12518310547, -7.91796875), Angle(74.920845031738, -120.86116790771, 0), true, false),
  defaultAI.CreateBuildOrderEntry("79", "Base:Flak", Vector(212.07974243164, -8.511962890625, -7.91796875), Angle(65.372863769531, -89.709197998047, 0), true, true),
  defaultAI.CreateBuildOrderEntry("80", "Base:Flak", Vector(-298.12701416016, 33.326629638672, -7.91796875), Angle(55.252868652344, -91.645179748535, 0), true, true),
  defaultAI.CreateBuildOrderEntry("81", "Base:Flak", Vector(-106.67504882813, 274.29241943359, -7.91796875), Angle(69.640930175781, -85.573196411133, 0), true, true),
  defaultAI.CreateBuildOrderEntry("82", "Base:Flak", Vector(204.91854858398, 252.56018066406, -7.91796875), Angle(72.764976501465, -60.449169158936, 0), true, true),
  defaultAI.CreateBuildOrderEntry("83", "Base:Flak", Vector(490.17819213867, 267.59951782227, -7.91796875), Angle(65.549011230469, -33.829166412354, 0), true, true),
  defaultAI.CreateBuildOrderEntry("84", "Base:Wall", Vector(-523.203125, 246.26547241211, -7.91796875), Angle(63.569023132324, -97.452850341797, 0), true, false),
  defaultAI.CreateBuildOrderEntry("85", "Base:Wall", Vector(-443.46975708008, 463.20642089844, -7.91796875), Angle(74.701011657715, -102.33686828613, 0), true, false),
  defaultAI.CreateBuildOrderEntry("86", "Base:Wall", Vector(-597.02331542969, 445.04821777344, -7.91796875), Angle(72.853012084961, -63.484817504883, 0), true, false),
  defaultAI.CreateBuildOrderEntry("87", "Base:WaterPump", Vector(-501.34191894531, 356.53619384766, -7.91796875), Angle(59.3450050354, 5.0231804847717, 0), true, false),
  defaultAI.CreateBuildOrderEntry("88", "Base:Wall", Vector(-638.85314941406, 332.47619628906, -7.91796875), Angle(67.793045043945, 21.259174346924, 0), true, false),
  defaultAI.CreateBuildOrderEntry("89", "Base:WaterPump", Vector(104.30104064941, 602.90234375, -7.91796875), Angle(60.621109008789, -107.26486968994, 0), true, false),
  defaultAI.CreateBuildOrderEntry("90", "Base:Wall", Vector(239.99002075195, 621.82562255859, -7.91796875), Angle(62.645099639893, 176.2190246582, 0), true, false),
  defaultAI.CreateBuildOrderEntry("91", "Base:Wall", Vector(165.68530273438, 722.81427001953, -7.91796875), Angle(69.773147583008, -104.40480804443, 0), true, false),
  defaultAI.CreateBuildOrderEntry("92", "Base:Wall", Vector(22.156845092773, 693.09271240234, -7.91796875), Angle(64.757095336914, -51.252876281738, 0), true, false),
  defaultAI.CreateBuildOrderEntry("93", "Base:Wall", Vector(-21.340454101563, 571.556640625, -7.91796875), Angle(64.185081481934, 13.163129806519, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateMarines01", "Base:MarineFactory", Vector(-325.07565307617, -153.69915771484, -7.91796875), Angle(74.613067626953, -50.59285736084, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateMarines02", "Base:MarineFactory", Vector(-362.87023925781, -185.00787353516, -7.91796875), Angle(74.569068908691, -49.360893249512, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateMarines03", "Base:MortarFactory", Vector(-413.88726806641, -220.75787353516, -7.91796875), Angle(75.141082763672, -50.108882904053, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateMissiles", "Base:MissileFactory", Vector(-243.80088806152, -142.14559936523, -7.91796875), Angle(83.061080932617, -86.54093170166, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateMedics", "Base:MedicFactory", Vector(-168.7798614502, -168.30706787109, -7.91796875), Angle(81.917091369629, -117.38491821289, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateSnipers", "Base:SniperFactory", Vector(-128.7785949707, -177.69041442871, -7.91796875), Angle(73.997032165527, -117.2529296875, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateShotgunners01", "Base:ShotgunnerFactory", Vector(-578.20568847656, -62.703765869141, -7.91796875), Angle(77.913017272949, -150.73695373535, 0), true, false),
  defaultAI.CreateBuildOrderEntry("LateShotgunners02", "Base:ShotgunnerFactory", Vector(-622.19934082031, 15.810806274414, -7.91796875), Angle(77.913017272949, -150.73695373535, 0), true, false),
  defaultAI.CreateBuildOrderEntry("102", "Base:Wall", Vector(-580.42639160156, 176.21179199219, -7.91796875), Angle(84.425018310547, -160.94512939453, 0), true, false),
  defaultAI.CreateBuildOrderEntry("103", "Base:Wall", Vector(-495.11697387695, 40.435897827148, -7.91796875), Angle(86.184997558594, -134.41300964355, 0), true, false),
  defaultAI.CreateBuildOrderEntry("104", "Base:Mortar", Vector(-504.49963378906, 154.82241821289, -7.91796875), Angle(86.712997436523, -177.18103027344, 0), true, true),
  defaultAI.CreateBuildOrderEntry("105", "Base:Turret", Vector(-572.16186523438, 153.64543151855, 98.11328125), Angle(77.692970275879, -178.41291809082, 0), true, false),
  defaultAI.CreateBuildOrderEntry("106", "Base:Turret", Vector(-539.52075195313, 473.75402832031, 98.11328125), Angle(57.804973602295, -59.524864196777, 0), true, false),
  defaultAI.CreateBuildOrderEntry("107", "Base:Turret", Vector(237.53897094727, 708.70947265625, 95.2763671875), Angle(30.964977264404, -51.384872436523, 0), true, false),
  defaultAI.CreateBuildOrderEntry("108", "Base:Turret", Vector(593.54333496094, 80.856506347656, 98.11328125), Angle(38.752983093262, -86.496887207031, 0), true, false),
  defaultAI.CreateBuildOrderEntry("MeloniumRocket", "Base:MeloniumRocket", Vector(-159.58010864258, 671.67895507813, 39.58203125), Angle(49.709045410156, 3.2191686630249, 0), true, false),
  defaultAI.CreateBuildOrderEntry("110", "Base:Wall", Vector(-278.97528076172, 634.54248046875, -7.91796875), Angle(61.457057952881, 21.7431640625, 0), true, false),
  defaultAI.CreateBuildOrderEntry("111", "Base:Wall", Vector(-228.7424621582, 744.03521728516, -7.91796875), Angle(64.933029174805, -67.664825439453, 0), true, false),
  defaultAI.CreateBuildOrderEntry("112", "Base:Wall", Vector(-80.89176940918, 724.55792236328, -7.91796875), Angle(61.369075775146, -126.09686279297, 0), true, false),
  defaultAI.CreateBuildOrderEntry("113", "Base:Radar", Vector(-62.577362060547, 535.33813476563, -7.91796875), Angle(61.677059173584, -9.3648309707642, 0), true, false),
  defaultAI.CreateBuildOrderEntry("114", "Base:Mortar", Vector(-115.31866455078, 503.24389648438, -7.91796875), Angle(65.10905456543, -17.900831222534, 0), true, true),
  defaultAI.CreateBuildOrderEntry("115", "Base:Flak", Vector(-133.63432312012, 548.1904296875, -7.91796875), Angle(67.441047668457, -9.1008348464966, 0), true, true),
}

defaultAI.ArmyTeams[MelonCommander.Expansions.Base.Faction.Vanilla] = {
  EarlySquad = {
    "EarlyMarines",
    "EarlyMedics"
  },
  EarlyJetpacks = {
    "EarlyJetpacks"
  },
  MidSquad = {
    "MidGunners",
    "MidMissiles",
    "MidSnipers"
  },
  MidFightersSquad = {
    "MidFighters01",
    "MidFighters02"
  },
  MidBombersSquad = {
    "MidBombers01",
    "MidBombers02"
  },
  LateSquad = {
    "LateMarines01",
    "LateMarines02",
    "LateMarines03",
    "LateMissiles",
    "LateMedics",
    "LateSnipers",
  },
  LateShotgunnersSquad = {
    "LateShotgunners01",
    "LateShotgunners02"
  }
}

defaultAI.SpecialInteractions[MelonCommander.Expansions.Base.Faction.Vanilla] = {
  ["MeloniumRocket"] = defaultAI.UseSuperWeaponOnBiggestIncomeEnemyBase
}

