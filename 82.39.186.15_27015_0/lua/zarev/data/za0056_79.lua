-- oink.industries
-- lua source: lua/zarev/data/za0056.lua
local E = ...
E["ew0056_wind__smoke_00"] = function()
	return {
		name = "smoke_00",
		eset = "ew0056_wind",
		F = {
			Emission = {
				IsOneTime = 0,
				IsWorldGravity = 0,
				IsEmitDistEnabled = 0,
				IsWorldOrientedVelocity = 0,
				Start = 0,
				Timing = 0,
				Duration = 45,
				Rate = 1.0,
				RateRandom = 0,
				Interval = 4,
				IntervalRandom = 0,
				PositionRandom = 0.0,
				GravityScale = 0.0015,
				GravityDirX = 0.0,
				GravityDirY = 1.0,
				GravityDirZ = 0.0,
				EmitterDistUnit = 1.0,
				EmitterDistMin = 0.0,
				EmitterDistMax = 10.0,
				EmitterDistMarg = 0.0,
				EmitterDistParticlesMax = 100
			},
			EmitterInfo = {
				IsParticleDraw = 1,
				SortType = 0,
				CalcType = 1,
				FollowType = 0,
				IsFadeEmit = 1,
				IsFadeAlphaFade = 0,
				IsScaleFade = 0,
				RandomSeedType = 2,
				IsUpdateMatrixByEmit = 0,
				TestAlways = 0,
				InterpolateEmissionAmount = 0,
				IsAlphaFadeIn = 0,
				IsScaleFadeIn = 0,
				Padding1 = 0,
				Padding2 = 0,
				Padding3 = 0,
				RandomSeed = 4,
				DrawPath = 1,
				AlphaFadeTime = 0,
				FadeInTime = 10,
				TransX = 0.0,
				TransY = 0.0,
				TransZ = 0.0,
				TransRandX = 0.0,
				TransRandY = 0.0,
				TransRandZ = 0.0,
				RotateX = 0.0,
				RotateY = 0.0,
				RotateZ = 0.0,
				RotateRandX = 0.0,
				RotateRandY = 0.0,
				RotateRandZ = 0.0,
				ScaleX = 1.0,
				ScaleY = 1.0,
				ScaleZ = 1.0,
				Color0R = 1.0,
				Color0G = 1.0,
				Color0B = 1.0,
				Color0A = 1.0,
				Color1R = 1.0,
				Color1G = 1.0,
				Color1B = 1.0,
				Color1A = 1.0,
				EmissionRangeNear = 0.0,
				EmissionRangeFar = -1.0,
				EmissionRatioFar = 0.0
			},
			ParticleData = {
				InfiniteLife = 0,
				IsTriming = 0,
				BillboardType = 0,
				RotType = 4,
				OffsetType = 2,
				RotRevRandX = 0,
				RotRevRandY = 0,
				RotRevRandZ = 1,
				IsRotateX = 0,
				IsRotateY = 0,
				IsRotateZ = 0,
				PrimitiveScaleType = 0,
				IsTextureCommonRandom = 0,
				ConnectPtclScaleAndZOffset = 0,
				EnableAvoidZFighting = 0,
				Reserved0 = 0,
				Life = 35,
				LifeRandom = 0,
				MomentumRandom = 0.0,
				PrimitiveVertexInfoFlags = 0,
				PrimitiveID = 18446744073709551615,
				PrimitiveExID = 18446744073709551615,
				LoopColor0 = 0,
				LoopAlpha0 = 0,
				LoopColor1 = 1,
				LoopAlpha1 = 0,
				ScaleLoop = 0,
				LoopRandomColor0 = 0,
				LoopRandomAlpha0 = 0,
				LoopRandomColor1 = 0,
				LoopRandomAlpha1 = 0,
				ScaleLoopRandom = 0,
				PrimFlag1 = 0,
				PrimFlag2 = 0,
				Color0LoopRate = 200,
				Alpha0LoopRate = 100,
				Color1LoopRate = 200,
				Alpha1LoopRate = 100,
				ScaleLoopRate = 100
			},
			ShapeInfo = {
				VolumeType = 2,
				SweepStartRandom = 0,
				ArcType = 0,
				IsVolumeLatitudeEnabled = 0,
				VolumeTblIndex = 0,
				VolumeTblIndex64 = 4,
				VolumeLatitudeDir = 2,
				IsGpuEmitter = 1,
				SweepLongitude = 1.047198,
				SweepLatitude = 3.141593,
				SweepStart = 3.141593,
				VolumeSurfacePosRand = 0.1745329,
				CaliberRatio = 1.0,
				LineCenter = 0.0,
				LineLength = 1.5,
				VolumeRadiusX = 1.0,
				VolumeRadiusY = 1.0,
				VolumeRadiusZ = 1.0,
				VolumeFormScaleX = 1.0,
				VolumeFormScaleY = 1.0,
				VolumeFormScaleZ = 1.0,
				PrimEmitType = 0,
				PrimitiveIndex = 18446744073709551615,
				NumDivideCircle = 2,
				NumDivideCircleRandom = 0,
				NumDivideLine = 1,
				NumDivideLineRandom = 0,
				IsOnAnotherBinaryVolumePrimitive = 0,
				Reserved0_0 = 0,
				Reserved0_1 = 0,
				Reserved0_2 = 0,
				Reserved0_3 = 0,
				Reserved0_4 = 0,
				Reserved0_5 = 0,
				Reserved0_6 = 0
			},
			ParticleVelocity = {
				AllDirection = 0.12,
				DesignatedDirScale = 0.1,
				DesignatedDirX = 0.0,
				DesignatedDirY = 0.0,
				DesignatedDirZ = -1.0,
				DiffusionDirAngle = 0.0,
				XZDiffusion = 0.0,
				DiffusionX = 0.0,
				DiffusionY = 0.0,
				DiffusionZ = 0.0,
				VelRandom = 0.0,
				EmVelInherit = 0.0
			},
			ParticleScale = {
				ScaleX = 4.0,
				ScaleY = 3.0,
				ScaleZ = 4.0,
				ScaleRandomX = 0.0,
				ScaleRandomY = 0.0,
				ScaleRandomZ = 0.0,
				EnableScalingByCameraDistNear = 0,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 1,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 50.0,
				ScaleMax = 100.0
			},
			EmitterStatic = {
				AirRes = 0.99
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{2.8945013021009764e+26, 6.4163990787236e-10, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{8.375397810128184e-38, 1.8367099231598242e-40, 0.0, 0.0},
			{5.605193857299268e-45, 5.605193857299268e-45, 0.0, 4.203895392974451e-45},
			{7.006492321624085e-45, 5.605193857299268e-45, 0.0, 0.0},
			{0.0, 0.0, 200.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 1.0, 0.0, 0.001500000013038516},
			{0.9900000095367432, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 20.0, 20.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.05000000074505806, 0.05000000074505806, 0.0, 0.0},
			{2.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{2.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{2.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.009999999776482582, -0.004999999888241291, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, -0.009999999776482582, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.5, 0.5, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 6.2831854820251465, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.7301586866378784, 1.0, 0.8690090775489807, 0.0},
			{0.6043714284896851, 0.7104741930961609, 0.7539681792259216, 0.14000000059604645},
			{0.6550769209861755, 0.7227656245231628, 0.7936508059501648, 0.7900000214576721},
			{0.7698413133621216, 1.0, 0.8882725238800049, 1.0},
			{0.7698413133621216, 1.0, 0.8882725238800049, 5.0},
			{0.7698413133621216, 1.0, 0.8882725238800049, 6.0},
			{0.7698413133621216, 1.0, 0.8882725238800049, 7.0},
			{0.7698413133621216, 1.0, 0.8882725238800049, 8.0},
			{0.5634921193122864, 0.5634921193122864, 0.5634921193122864, 0.0},
			{0.0, 0.0, 0.0, 0.20000000298023224},
			{0.5400000214576721, 0.5400000214576721, 0.5400000214576721, 0.699999988079071},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 1.0, 1.0, 5.0},
			{1.0, 1.0, 1.0, 6.0},
			{1.0, 1.0, 1.0, 7.0},
			{1.0, 1.0, 1.0, 8.0},
			{0.2708491086959839, 0.2924708127975464, 0.34126991033554077, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.25, 0.25, 0.25, 0.28999999165534973},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.0, 0.5, 0.0, 1.0},
			{2.0, 10.0, 80.0, 100.0},
			{1.0, 0.0, 0.0, 0.0},
			{20.0, 1.0, 0.0, 0.0},
			{0.20999999344348907, 0.20000000298023224, 0.20999999344348907, 0.0},
			{0.20999999344348907, 0.20999999344348907, 0.20999999344348907, 0.2199999988079071},
			{0.5199999809265137, 0.5199999809265137, 0.5199999809265137, 0.5199999809265137},
			{0.8100000023841858, 0.8100000023841858, 0.8100000023841858, 0.7599999904632568},
			{1.2200000286102295, 1.2200000286102295, 1.2200000286102295, 1.0},
			{1.2200000286102295, 1.2200000286102295, 1.2200000286102295, 6.0},
			{1.2200000286102295, 1.2200000286102295, 1.2200000286102295, 7.0},
			{1.2200000286102295, 1.2200000286102295, 1.2200000286102295, 8.0},
			{1.0, 1.0, 1.0, 0.0},
			{1.0, 1.0, 1.0, 0.3199999928474426},
			{0.5, 0.5, 0.5, 0.75},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{50.0, 100.0, 0.0, 0.0}
		},
		staticInt = {
			{0, 0, 0, 0},
			{1802464627, 808476517, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{31719425, 131072, 0, 0},
			{4, 4, 0, 3},
			{5, 4, 0, 0},
			{0, 0, 1128792064, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 1065353216, 0, 985963430},
			{1065185444, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1101004800, 1101004800},
			{0, 0, 0, 0},
			{1028443341, 1028443341, 0, 0},
			{1073741824, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1073741824, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1073741824, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1008981770, -1146890486, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, -1138501878, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1056964608, 1056964608, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 1086918619, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 0, 0, 0},
			{1060826030, 1065353216, 1063155553, 0},
			{1058715670, 1060495779, 1061225487, 1041194025},
			{1059566367, 1060701995, 1061891251, 1061830001},
			{1061491794, 1065353216, 1063478740, 1065353216},
			{1061491794, 1065353216, 1063478740, 1084227584},
			{1061491794, 1065353216, 1063478740, 1086324736},
			{1061491794, 1065353216, 1063478740, 1088421888},
			{1061491794, 1065353216, 1063478740, 1090519040},
			{1058029829, 1058029829, 1058029829, 0},
			{0, 0, 0, 1045220557},
			{1057635697, 1057635697, 1057635697, 1060320051},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 1065353216, 1065353216, 1084227584},
			{1065353216, 1065353216, 1065353216, 1086324736},
			{1065353216, 1065353216, 1065353216, 1088421888},
			{1065353216, 1065353216, 1065353216, 1090519040},
			{1049275580, 1050001084, 1051638510, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1048576000, 1048576000, 1048576000, 1049918177},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{0, 1056964608, 0, 1065353216},
			{1073741824, 1092616192, 1117782016, 1120403456},
			{1065353216, 0, 0, 0},
			{1101004800, 1065353216, 0, 0},
			{1045891645, 1045220557, 1045891645, 0},
			{1045891645, 1045891645, 1045891645, 1046562734},
			{1057300152, 1057300152, 1057300152, 1057300152},
			{1062165545, 1062165545, 1062165545, 1061326684},
			{1067198710, 1067198710, 1067198710, 1065353216},
			{1067198710, 1067198710, 1067198710, 1086324736},
			{1067198710, 1067198710, 1067198710, 1088421888},
			{1067198710, 1067198710, 1067198710, 1090519040},
			{1065353216, 1065353216, 1065353216, 0},
			{1065353216, 1065353216, 1065353216, 1050924810},
			{1056964608, 1056964608, 1056964608, 1061158912},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 0},
			{1112014848, 1120403456, 0, 0}
		},
		bake = {
			mode = "quad",
			material = "zarev/za0056/ew0056_wind__smoke_00_4560b59f",
			blend = "translucent",
			alpharef = nil,
			grid = {8, 4},
			cell = {64, 64},
			frames = 16,
			variants = 2,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = "rnd.y+rnd.z+rnd.w : variante k = floor(rnd.y * 2) ; cuite avec RandomAttr = variant_rnd[k]",
			uv_range = nil,
			empty = {{15, 0}, {14, 1}, {15, 1}},
			notes = "Allègement mesuré : 16 -> 16 frames, cellule 128 -> 64 px (écart visible <= 3/255 sur les pixels couverts). Couleur affichée = tonemapping du jeu (ACES + courbe Cg + sRGB + saturation 1,1, NOTES_render.md §6) appliqué par particule (APPROCHÉ : le jeu l'applique à l'image finale) ; translucide (premult) : RGB prémultiplié = tonemap de la sortie prémultipliée du FS moins TM(0), borné [0, 1] ; alpha du FS ; mélange ONE, ONE_MINUS_SRC_ALPHA au runtime. Fondu soft-particle (profondeur) non cuit : profondeur scène = loin. Sans fondu d'émetteur (EmtDynamic[3] = 1) ni couleur de set : le runtime multiplie par $color/alpha.",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 35.0,
			premult = true,
			variant_rnd = {{0.5, 0.868, 0.4861, 0.1041}, {0.5, 0.368, 0.9861, 0.6041}},
			soft_dist = 1.0,
			vtf_bytes = 174960
		},
		vsFile = "lua/zarev/vs/za0056/ew0056_wind__smoke_00.lua"
	}
end

return {
	key = "za0056",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_ready_foot_tp10_01 = {"main", "uni", "light"},
		ew0056_beam = {"core", "core_ura", "dust_base", "core2", "denki", "sentan"},
		ew0056_charge = {"core", "move_01", "glow", "trail", "trail_n_4", "trail_n_2", "charge_2", "charge_4", "charge_w2", "charge_3"},
		ew0056_end = {"core", "core_ura", "core_Copy1", "dust", "denki", "add"},
		ew0056_impact = {"glow", "smoke_burst", "shock01", "dust", "wind", "splash_s", "splash_s2", "dist"},
		ew0056_impact_hit = {"wind_02", "wind_01", "hit_03", "hit_01", "shock", "sen", "rock", "grain", "light", "splash_01", "splash_02", "dust"},
		ew0056_muzzle = {"muzzle", "glow", "fire_masked", "wind2", "wind", "dust", "splash", "splash_wind"},
		ew0056_u_beam = {"core", "core_ura", "dust_base", "core_Copy", "wave", "sentan"},
		ew0056_u_end = {"core", "core_Copy1", "dust", "denki", "add"},
		ew0056_u_impact_hit = {"wind_02", "wind_01", "hit_03", "hit_01", "shock", "sen", "rock", "grain", "light", "splash_01", "splash_02", "dust"},
		ew0056_wind = {"smoke_00"}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0056",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/4edbe1e5580ed7f5.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 46,
			end_s = 4.8167,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 50,
				attackLoopFrame = 50,
				impactMotionSpeed = 1.0,
				spawnOrigin = 0,
				spawnLocator = "eff_rangeattack02",
				bulletCorrectScale = 1.0
			},
			holds = {
				{
					after_frame = 10,
					seconds = 1.3167,
					cmd = "Title/Character/WazaChargeFrame"
				},
				{
					after_frame = 20,
					seconds = 0.3167,
					cmd = "Title/Character/WazaWaitForImpactTiming"
				},
				{
					after_frame = 22,
					seconds = 1.65,
					cmd = "Title/Character/WazaAttackLoopFrame"
				}
			},
			character = {
				{
					cmd = "Title/Character/PlayVirtualAnimation",
					frame = 10,
					s = 1.65,
					end_frame = 11,
					args = {
						VirtualAnimationID = 47,
						ResetAnimationType = 1,
						UseToImpactFrame = true,
						ViranimParamPriority = -1,
						PlayResetType = 0
					}
				},
				{
					cmd = "Title/Character/PlayVirtualAnimation",
					frame = 0,
					s = 0.0,
					end_frame = 1,
					args = {
						VirtualAnimationID = 81,
						ResetAnimationType = 1,
						UseToImpactFrame = false,
						ViranimParamPriority = -1,
						PlayResetType = 0
					}
				},
				{
					cmd = "Title/Character/WazaWaitForImpactTiming",
					frame = 19,
					s = 1.95,
					end_frame = 20,
					args = {
						ImpactFrameInAttackMotion = 40
					}
				},
				{
					cmd = "Title/Character/WazaChargeFrame",
					frame = 9,
					s = 0.3,
					end_frame = 10,
					args = {
						AwaitableSecond = 30
					}
				},
				{
					cmd = "Title/Character/WazaAttackLoopFrame",
					frame = 21,
					s = 2.3333,
					end_frame = 22,
					args = {
						AwaitableSecond = 30
					}
				},
				{
					cmd = "Title/Message/WazaMessageDisp",
					frame = 0,
					s = 0.0,
					end_frame = 1,
					args = {}
				},
				{
					cmd = "Title/Message/WazaMessageDisp",
					frame = 10,
					s = 1.65,
					end_frame = 11,
					args = {}
				},
				{
					cmd = "Title/Character/LockonTarget",
					frame = 0,
					s = 0.0,
					end_frame = 20,
					args = {}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 0,
					s = 0.0,
					end_frame = 7,
					args = {
						Color = {0.199, 0.413, 1.0},
						Alpha = 2.0,
						RimPower = 5.0,
						Intensity = 5.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 10,
					s = 1.65,
					end_frame = 11,
					args = {
						Color = {0.199, 0.413, 1.0},
						Alpha = 2.0,
						RimPower = 5.0,
						Intensity = 5.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/ResetRim",
					frame = 20,
					s = 2.3,
					end_frame = 32,
					args = {
						EasingType = 0,
						NotUseMediator = false
					}
				},
				{
					cmd = "Title/PokeVoice/OverwriteVoiceProbability",
					frame = 1,
					s = 0.0333,
					end_frame = 2,
					args = {
						Probability = 0,
						OverwriteType = 1,
						RemainTime = 0.0
					}
				},
				{
					cmd = "Label",
					frame = 32,
					s = 4.35,
					end_frame = 46,
					args = {}
				}
			},
			effects = {
				{
					object = "ready",
					template = "world/ik_obj_template/effect/battle/cmn/ready/cmn_ready_foot_tp10_01_/cmn_ready_foot_tp10_01.trsot",
					ptcl = "ik_effect/data/battle/cmn/ready/cmn_ready_foot_tp10_01.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnreadycmn_ready_foot_tp16_00.ptcl/a50d708d81fe4c7f.bin",
					eset = {"cmn_ready_foot_tp10_01"},
					start_frame = 0,
					start_s = 0.0,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {"START_EW_CMN_READY_10", "STOP_EW_CMN_READY_10"},
					stop_frame = 20,
					stop_s = 2.3,
					stop_type = "fondu",
					natural_vfx_frames = nil,
					natural_end_s = nil,
					adjust_scale_from = "ATK",
					attach = {
						mode = "suivi",
						who = "ATK",
						node = "origin",
						inherit_srt = true,
						propagate_state = 2,
						frames = {0, 20},
						s = {0.0, 2.3}
					}
				},
				{
					object = "ew0056_charge",
					template = "world/ik_obj_template/effect/battle/ew00/ew0056_/ew0056.trsot",
					ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_charge.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/72fe0691041ba66e.bin",
					eset = {"ew0056_charge"},
					start_frame = 10,
					start_s = 1.65,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {"PLAY_EW0056_02"},
					stop_frame = nil,
					stop_s = nil,
					stop_type = "fin naturelle",
					natural_vfx_frames = 87,
					natural_end_s = 3.1,
					adjust_scale_from = "ATK",
					attach = {
						mode = "suivi",
						who = "ATK",
						node = "eff_rangeattack02",
						inherit_srt = true,
						propagate_state = 4,
						frames = {10, 21},
						s = {1.65, 2.3333}
					}
				},
				{
					object = "ew0056_wind",
					template = "world/ik_obj_template/effect/battle/ew00/ew0056_/ew0056.trsot",
					ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_wind.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/9effa911518d6ba0.bin",
					eset = {"ew0056_wind"},
					start_frame = 20,
					start_s = 2.3,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = nil,
					stop_frame = 22,
					stop_s = 4.0167,
					stop_type = "fondu",
					natural_vfx_frames = nil,
					natural_end_s = nil,
					adjust_scale_from = "ATK",
					attach = {
						mode = "suivi",
						who = "ATK",
						node = "origin",
						inherit_srt = true,
						propagate_state = 4,
						frames = {20, 23},
						s = {2.3, 4.05}
					}
				},
				{
					object = "ew0056_impact",
					template = "world/ik_obj_template/effect/battle/ew00/ew0056_/ew0056.trsot",
					ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_impact.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/a7f319fa6c7dcc50.bin",
					eset = {"ew0056_impact"},
					start_frame = 20,
					start_s = 2.3,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = nil,
					stop_frame = nil,
					stop_s = nil,
					stop_type = "fin naturelle",
					natural_vfx_frames = 111,
					natural_end_s = 4.15,
					adjust_scale_from = "ATK",
					attach = {
						mode = "suivi",
						who = "BulletWeakHandle",
						node = "",
						inherit_srt = true,
						propagate_state = 4,
						frames = {20, 23},
						s = {2.3, 4.05}
					}
				},
				{
					object = "ew0056_muzzle",
					template = "world/ik_obj_template/effect/battle/ew00/ew0056_/ew0056.trsot",
					ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_muzzle.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/729362d1fafb7a75.bin",
					eset = {"ew0056_muzzle"},
					start_frame = 20,
					start_s = 2.3,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {"PLAY_EW0056_03"},
					stop_frame = 22,
					stop_s = 4.0167,
					stop_type = "fondu",
					natural_vfx_frames = nil,
					natural_end_s = nil,
					adjust_scale_from = "ATK",
					attach = {
						mode = "suivi",
						who = "BulletWeakHandle",
						node = "",
						inherit_srt = true,
						propagate_state = 4,
						frames = {20, 23},
						s = {2.3, 4.05}
					}
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 2.3,
					bullet_id = 79,
					from_node = "eff_rangeattack01",
					offset = {0.0, 0.0, 0.0},
					toward_target = true,
					count = 1,
					velocity = 100.0,
					max_distance = 0,
					max_flight_s = 0.0,
					homing = {
						type = 0,
						power = 0
					},
					move_type = 4,
					hit_radius = 0.7,
					correct_attacker_size = true,
					destroy_type = 2,
					template = "world/ik_obj_template/effect/battle/ew00/ew0056_bullet_/ew0056_bullet.trsot",
					visual = {
						{
							object = "bullet",
							ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_beam.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/e3ce395496757877.bin",
							eset = {"ew0056_beam"},
							natural_vfx_frames = nil,
							audio = {"START_EW0056_04", "STOP_EW0056_04"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						},
						{
							object = "end",
							ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_end.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/b816b5f3bb4e6037.bin",
							eset = {"ew0056_end"},
							natural_vfx_frames = 33,
							audio = nil,
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						}
					},
					impact = {
						{
							when = "contact",
							target_tag = nil,
							object = "impact",
							ptcl = "ik_effect/data/battle/ew00/ew0056/ew0056_impact_hit.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056ew0056.trtml/a86a2f304f924e5a.bin",
							eset = {"ew0056_impact_hit"},
							natural_vfx_frames = 162,
							emit_point = 1,
							emit_direction = 3,
							multiple = 0,
							template_srt = {
								scale = {1.5, 1.5, 1.5},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						}
					},
					hit = {
						normal = {
							tag = "HitNormal",
							effect_tag = "NormalHitEffect",
							template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_medium_/cmn_hit_medium.trsot",
							not_attach = true,
							object = "hit",
							ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_medium.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/84402f2c965be62c.bin",
							eset = {"cmn_hit_medium"},
							natural_vfx_frames = 83,
							audio = {"PLAY_BA_SYS_HIT_M"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						},
						critical = {
							tag = "HitCritical",
							effect_tag = "CriticalHitEffect",
							template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_kyusho_/cmn_hit_kyusho.trsot",
							not_attach = true,
							object = "hit",
							ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_kyusho.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/f18fea69c0bf16e2.bin",
							eset = {"cmn_hit_kyusho"},
							natural_vfx_frames = 153,
							audio = {"PLAY_CMN_HIT_KYUSHO"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						},
						super = {
							tag = "HitBatsugun",
							effect_tag = "BatsugunHitEffect",
							template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_strong_/cmn_hit_strong.trsot",
							not_attach = true,
							object = "hit",
							ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_strong.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/af2a287a740e8aac.bin",
							eset = {"cmn_hit_strong"},
							natural_vfx_frames = 89,
							audio = {"PLAY_BA_SYS_HIT_H"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						},
						weak = {
							tag = "HitImahitotsu",
							effect_tag = "ImahitotsuHitEffect",
							template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_weak_/cmn_hit_weak.trsot",
							not_attach = true,
							object = "hit",
							ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_weak.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/d69b1cec57fc72cd.bin",
							eset = {"cmn_hit_weak"},
							natural_vfx_frames = 19,
							audio = {"PLAY_BA_SYS_HIT_L"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						},
						none = {
							tag = "HitNoAffect",
							effect_tag = "NoAffectHitEffect",
							template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_none_/cmn_hit_none.trsot",
							not_attach = true,
							object = "hit",
							ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_none.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/2c8eeb5385a848eb.bin",
							eset = {"cmn_hit_none"},
							natural_vfx_frames = 15,
							audio = {"PLAY_CMN_HIT_NONE"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						}
					},
					flight_s_at = {
						["1.5"] = 0.015,
						["3.0"] = 0.03
					},
					child = {
						bullet_id = 1961,
						interval = 100.0,
						immediately = false,
						velocity = 100.0,
						max_distance = 0,
						move_type = 4,
						homing = {
							type = 0,
							power = 0
						},
						hit_radius = 0.7,
						correct_attacker_size = true,
						destroy_type = 1,
						life_time = 0.05,
						template = "world/ik_obj_template/effect/battle/ew00/ew0056_u_bullet_/ew0056_u_bullet.trsot",
						visual = {
							{
								object = "bullet",
								ptcl = "ik_effect/data/battle/ew00/ew0056_u/ew0056_u_beam.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056_uew0056_u.trtml/d596c6d2fabdb4f3.bin",
								eset = {"ew0056_u_beam"},
								natural_vfx_frames = nil,
								audio = {"START_EW0056_04", "STOP_EW0056_04"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							},
							{
								object = "end",
								ptcl = "ik_effect/data/battle/ew00/ew0056_u/ew0056_u_end.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056_uew0056_u.trtml/2d692e3fe17cd263.bin",
								eset = {"ew0056_u_end"},
								natural_vfx_frames = 33,
								audio = nil,
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							}
						},
						impact = {
							{
								when = "contact",
								target_tag = nil,
								object = "impact",
								ptcl = "ik_effect/data/battle/ew00/ew0056_u/ew0056_u_impact_hit.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew00ew0056_uew0056_u.trtml/da92d9b27dbdaf06.bin",
								eset = {"ew0056_u_impact_hit"},
								natural_vfx_frames = 162,
								emit_point = 1,
								emit_direction = 3,
								multiple = 0,
								template_srt = {
									scale = {1.5, 1.5, 1.5},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							}
						},
						hit = {
							normal = {
								tag = "HitNormal",
								effect_tag = "NormalHitEffect",
								template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_medium_/cmn_hit_medium.trsot",
								not_attach = true,
								object = "hit",
								ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_medium.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/84402f2c965be62c.bin",
								eset = {"cmn_hit_medium"},
								natural_vfx_frames = 83,
								audio = {"PLAY_BA_SYS_HIT_M"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							},
							critical = {
								tag = "HitCritical",
								effect_tag = "CriticalHitEffect",
								template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_kyusho_/cmn_hit_kyusho.trsot",
								not_attach = true,
								object = "hit",
								ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_kyusho.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/f18fea69c0bf16e2.bin",
								eset = {"cmn_hit_kyusho"},
								natural_vfx_frames = 153,
								audio = {"PLAY_CMN_HIT_KYUSHO"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							},
							super = {
								tag = "HitBatsugun",
								effect_tag = "BatsugunHitEffect",
								template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_strong_/cmn_hit_strong.trsot",
								not_attach = true,
								object = "hit",
								ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_strong.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/af2a287a740e8aac.bin",
								eset = {"cmn_hit_strong"},
								natural_vfx_frames = 89,
								audio = {"PLAY_BA_SYS_HIT_H"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							},
							weak = {
								tag = "HitImahitotsu",
								effect_tag = "ImahitotsuHitEffect",
								template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_weak_/cmn_hit_weak.trsot",
								not_attach = true,
								object = "hit",
								ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_weak.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/d69b1cec57fc72cd.bin",
								eset = {"cmn_hit_weak"},
								natural_vfx_frames = 19,
								audio = {"PLAY_BA_SYS_HIT_L"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							},
							none = {
								tag = "HitNoAffect",
								effect_tag = "NoAffectHitEffect",
								template = "world/ik_obj_template/effect/battle/cmn/hit/cmn_hit_none_/cmn_hit_none.trsot",
								not_attach = true,
								object = "hit",
								ptcl = "ik_effect/data/battle/cmn/hit/cmn_hit_none.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnhitcmn_hit_none.ptcl/2c8eeb5385a848eb.bin",
								eset = {"cmn_hit_none"},
								natural_vfx_frames = 15,
								audio = {"PLAY_CMN_HIT_NONE"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							}
						}
					},
					life_time = 0.05,
					hit_height = 20.0,
					hit_shape_type = 1,
					correct_bullet_dir = 2,
					shoot_angle_limit = 120.0,
					life_time_motion_end_s = 4.0167
				}
			}
		}
	end,
	scale = nil
}

