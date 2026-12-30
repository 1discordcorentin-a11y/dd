-- oink.industries
-- lua source: lua/zarev/data/za0188.lua
local E = ...
E["ew0188_impact__moya"] = function()
	return {
		name = "moya",
		eset = "ew0188_impact",
		F = {
			Emission = {
				IsOneTime = 1,
				IsWorldGravity = 0,
				IsEmitDistEnabled = 0,
				IsWorldOrientedVelocity = 0,
				Start = 0,
				Timing = 60,
				Duration = 10,
				Rate = 7.0,
				RateRandom = 0,
				Interval = 3,
				IntervalRandom = 2,
				PositionRandom = 0.0,
				GravityScale = 0.0,
				GravityDirX = 0.0,
				GravityDirY = -1.0,
				GravityDirZ = 0.0,
				EmitterDistUnit = 0.01,
				EmitterDistMin = 0.0,
				EmitterDistMax = 0.09999999,
				EmitterDistMarg = 0.0,
				EmitterDistParticlesMax = 100
			},
			EmitterInfo = {
				IsParticleDraw = 1,
				SortType = 3,
				CalcType = 1,
				FollowType = 2,
				IsFadeEmit = 1,
				IsFadeAlphaFade = 0,
				IsScaleFade = 1,
				RandomSeedType = 0,
				IsUpdateMatrixByEmit = 0,
				TestAlways = 0,
				InterpolateEmissionAmount = 0,
				IsAlphaFadeIn = 0,
				IsScaleFadeIn = 0,
				Padding1 = 0,
				Padding2 = 0,
				Padding3 = 0,
				RandomSeed = 1,
				DrawPath = 0,
				AlphaFadeTime = 20,
				FadeInTime = 20,
				TransX = 0.0,
				TransY = 0.0,
				TransZ = -0.2,
				TransRandX = 0.0,
				TransRandY = 0.0,
				TransRandZ = 0.0,
				RotateX = 1.570796,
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
				BillboardType = 6,
				RotType = 6,
				OffsetType = 0,
				RotRevRandX = 0,
				RotRevRandY = 0,
				RotRevRandZ = 0,
				IsRotateX = 0,
				IsRotateY = 1,
				IsRotateZ = 0,
				PrimitiveScaleType = 0,
				IsTextureCommonRandom = 0,
				ConnectPtclScaleAndZOffset = 0,
				EnableAvoidZFighting = 0,
				Reserved0 = 0,
				Life = 26,
				LifeRandom = 60,
				MomentumRandom = 0.1,
				PrimitiveVertexInfoFlags = 19,
				PrimitiveID = 2257386192,
				PrimitiveExID = 18446744073709551615,
				LoopColor0 = 0,
				LoopAlpha0 = 0,
				LoopColor1 = 0,
				LoopAlpha1 = 0,
				ScaleLoop = 0,
				LoopRandomColor0 = 0,
				LoopRandomAlpha0 = 0,
				LoopRandomColor1 = 0,
				LoopRandomAlpha1 = 0,
				ScaleLoopRandom = 0,
				PrimFlag1 = 0,
				PrimFlag2 = 0,
				Color0LoopRate = 100,
				Alpha0LoopRate = 100,
				Color1LoopRate = 100,
				Alpha1LoopRate = 100,
				ScaleLoopRate = 200
			},
			ShapeInfo = {
				VolumeType = 2,
				SweepStartRandom = 0,
				ArcType = 1,
				IsVolumeLatitudeEnabled = 0,
				VolumeTblIndex = 0,
				VolumeTblIndex64 = 4,
				VolumeLatitudeDir = 2,
				IsGpuEmitter = 1,
				SweepLongitude = 6.283185,
				SweepLatitude = 2.356194,
				SweepStart = 0.0,
				VolumeSurfacePosRand = 0.5235988,
				CaliberRatio = 1.0,
				LineCenter = 0.0,
				LineLength = 0.15,
				VolumeRadiusX = 0.02,
				VolumeRadiusY = 0.02,
				VolumeRadiusZ = 0.02,
				VolumeFormScaleX = 1.0,
				VolumeFormScaleY = 1.0,
				VolumeFormScaleZ = 1.0,
				PrimEmitType = 0,
				PrimitiveIndex = 18446744073709551615,
				NumDivideCircle = 5,
				NumDivideCircleRandom = 0,
				NumDivideLine = 4,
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
				AllDirection = 0.04,
				DesignatedDirScale = 0.08,
				DesignatedDirX = 0.0,
				DesignatedDirY = 1.0,
				DesignatedDirZ = 0.0,
				DiffusionDirAngle = 0.0,
				XZDiffusion = 0.01,
				DiffusionX = 0.0,
				DiffusionY = 0.0,
				DiffusionZ = 0.0,
				VelRandom = 33.0,
				EmVelInherit = 0.0
			},
			ParticleScale = {
				ScaleX = 2.0,
				ScaleY = 0.825,
				ScaleZ = 1.2,
				ScaleRandomX = 30.0,
				ScaleRandomY = 0.0,
				ScaleRandomZ = 30.0,
				EnableScalingByCameraDistNear = 0,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 0,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 50.0,
				ScaleMax = 50.0
			},
			EmitterStatic = {
				AirRes = 0.85
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{2.8757927175402186e+20, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.1519732093189447e-19, 3.6734198463196485e-40, 0.0, 0.0},
			{2.802596928649634e-45, 2.802596928649634e-45, 2.802596928649634e-45, 2.802596928649634e-45},
			{5.605193857299268e-45, 5.605193857299268e-45, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, -1.0, 0.0, 0.0},
			{0.8500000238418579, 0.0, 0.0, 0.0},
			{0.0, 0.5, -0.019999999552965164, 0.0},
			{1.0, 1.0, 40.0, 40.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{8.0, 4.0, 1.0, 1.0},
			{0.0, 1.401298464324817e-45, 2.802596928649634e-45, 4.203895392974451e-45},
			{5.605193857299268e-45, 7.006492321624085e-45, 8.407790785948902e-45, 9.80908925027372e-45},
			{1.1210387714598537e-44, 0.0, 0.0, 0.0},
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
			{0.0, 2.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 8.0, 1.0},
			{0.0, -0.009999999776482582, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{1.5, 0.5, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, -0.009999999776482582, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{2.0, 0.5, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.4126983880996704, 0.0, 0.15598079562187195, 0.6299999952316284},
			{1.0, -4.0, 0.9500036239624023, 1.0},
			{1.0, -4.0, 0.9500036239624023, 3.0},
			{1.0, -4.0, 0.9500036239624023, 4.0},
			{1.0, -4.0, 0.9500036239624023, 5.0},
			{1.0, -4.0, 0.9500036239624023, 6.0},
			{1.0, -4.0, 0.9500036239624023, 7.0},
			{1.0, -4.0, 0.9500036239624023, 8.0},
			{1.0, 1.0, 1.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.08736704289913177, 0.006424793042242527, 0.13492070138454437, 0.2199999988079071},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 1.0},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 3.0},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 4.0},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 5.0},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 6.0},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 7.0},
			{0.21262019872665405, 0.020660119131207466, 0.3253968060016632, 8.0},
			{0.800000011920929, 1.0, 1.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.0, 100.0, 0.0, 1.0},
			{10.0, 30.0, 80.0, 100.0},
			{1.0, 0.0, 0.5, 0.0},
			{0.30000001192092896, 0.0, 0.0, 0.0},
			{0.75, 0.75, 0.75, 0.0},
			{1.190000057220459, 1.190000057220459, 1.190000057220459, 0.27000001072883606},
			{1.5499999523162842, 1.5499999523162842, 1.5499999523162842, 0.6100000143051147},
			{1.6299999952316284, 1.6299999952316284, 1.6299999952316284, 1.0},
			{1.6299999952316284, 1.6299999952316284, 1.6299999952316284, 5.0},
			{1.6299999952316284, 1.6299999952316284, 1.6299999952316284, 6.0},
			{1.6299999952316284, 1.6299999952316284, 1.6299999952316284, 7.0},
			{1.6299999952316284, 1.6299999952316284, 1.6299999952316284, 8.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.5600000023841858, 0.8399999737739563, 0.0, 0.20999999344348907},
			{0.9200000166893005, 0.949999988079071, 0.0, 0.4300000071525574},
			{1.0, 0.9900000095367432, 0.0, 1.0},
			{1.0, 0.9900000095367432, 0.0, 5.0},
			{1.0, 0.9900000095367432, 0.0, 6.0},
			{1.0, 0.9900000095367432, 0.0, 7.0},
			{1.0, 0.9900000095367432, 0.0, 8.0},
			{0.0, 1.5707963705062866, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{50.0, 50.0, 0.0, 0.0}
		},
		staticInt = {
			{0, 0, 0, 0},
			{1635348333, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{537395265, 262144, 0, 0},
			{2, 2, 2, 2},
			{4, 4, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, -1082130432, 0, 0},
			{1062836634, 0, 0, 0},
			{0, 1056964608, -1130113270, 0},
			{1065353216, 1065353216, 1109393408, 1109393408},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1090519040, 1082130432, 1065353216, 1065353216},
			{0, 1, 2, 3},
			{4, 5, 6, 7},
			{8, 0, 0, 0},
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
			{0, 1073741824, 0, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1090519040, 1065353216},
			{0, -1138501878, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1069547520, 1056964608, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, -1138501878, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1073741824, 1056964608, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 0, 0, 0},
			{1054035252, 0, 1042266478, 1059145646},
			{1065353216, -1065353216, 1064514416, 1065353216},
			{1065353216, -1065353216, 1064514416, 1077936128},
			{1065353216, -1065353216, 1064514416, 1082130432},
			{1065353216, -1065353216, 1064514416, 1084227584},
			{1065353216, -1065353216, 1064514416, 1086324736},
			{1065353216, -1065353216, 1064514416, 1088421888},
			{1065353216, -1065353216, 1064514416, 1090519040},
			{1065353216, 1065353216, 1065353216, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{1035136382, 1003652882, 1040853159, 1046562734},
			{1046067484, 1017724777, 1051105897, 1065353216},
			{1046067484, 1017724777, 1051105897, 1077936128},
			{1046067484, 1017724777, 1051105897, 1082130432},
			{1046067484, 1017724777, 1051105897, 1084227584},
			{1046067484, 1017724777, 1051105897, 1086324736},
			{1046067484, 1017724777, 1051105897, 1088421888},
			{1046067484, 1017724777, 1051105897, 1090519040},
			{1061997773, 1065353216, 1065353216, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{0, 1120403456, 0, 1065353216},
			{1092616192, 1106247680, 1117782016, 1120403456},
			{1065353216, 0, 1056964608, 0},
			{1050253722, 0, 0, 0},
			{1061158912, 1061158912, 1061158912, 0},
			{1066947052, 1066947052, 1066947052, 1049247089},
			{1069966950, 1069966950, 1069966950, 1058810102},
			{1070638039, 1070638039, 1070638039, 1065353216},
			{1070638039, 1070638039, 1070638039, 1084227584},
			{1070638039, 1070638039, 1070638039, 1086324736},
			{1070638039, 1070638039, 1070638039, 1088421888},
			{1070638039, 1070638039, 1070638039, 1090519040},
			{0, 0, 0, 0},
			{1057971241, 1062668861, 0, 1045891645},
			{1064011039, 1064514355, 0, 1054615798},
			{1065353216, 1065185444, 0, 1065353216},
			{1065353216, 1065185444, 0, 1084227584},
			{1065353216, 1065185444, 0, 1086324736},
			{1065353216, 1065185444, 0, 1088421888},
			{1065353216, 1065185444, 0, 1090519040},
			{0, 1070141403, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 0},
			{1112014848, 1112014848, 0, 0}
		},
		ea = {
			EAOV = {
				Enable = 1,
				Loop = 0,
				RandomStart = 0,
				Pad = 0,
				NumKeys = 2,
				LoopCount = 0,
				keys = {{0.04, 0.0, 0.0, 0.0}, {0.1, 0.0, 0.0, 8.0}}
			}
		},
		geo = {
			verts = {
				{
					pos = {-0.257324, -0.292969, 0.413574},
					uv = {1.0, 0.835294},
					nrm = {0.614481, -0.101761, 0.782779}
				},
				{
					pos = {-0.287354, -0.437012, 0.413574},
					uv = {1.0, 1.0},
					nrm = {0.610568, -0.127202, 0.780822}
				},
				{
					pos = {-0.179321, -0.464111, 0.324707},
					uv = {0.858824, 1.0},
					nrm = {0.722114, -0.150685, 0.675147}
				},
				{
					pos = {-0.147583, -0.311035, 0.324707},
					uv = {0.858824, 0.835294},
					nrm = {0.727984, -0.119374, 0.675147}
				},
				{
					pos = {-0.101562, -0.483398, 0.207153},
					uv = {0.713725, 1.0},
					nrm = {0.88454, -0.183953, 0.430528}
				},
				{
					pos = {-0.23938, -0.146973, 0.413574},
					uv = {1.0, 0.666667},
					nrm = {0.622309, -0.050881, 0.782779}
				},
				{
					pos = {-0.068542, -0.324219, 0.207153},
					uv = {0.713725, 0.835294},
					nrm = {0.890411, -0.146771, 0.430528}
				},
				{
					pos = {-0.060883, -0.493652, 0.071167},
					uv = {0.572549, 1.0},
					nrm = {0.968689, -0.201566, 0.146771}
				},
				{
					pos = {-0.12854, -0.156006, 0.324707},
					uv = {0.858824, 0.666667},
					nrm = {0.735812, -0.060665, 0.675147}
				},
				{
					pos = {-0.233398, 0.0, 0.413574},
					uv = {1.0, 0.501961},
					nrm = {0.624266, 0.0, 0.782779}
				},
				{
					pos = {-0.027145, -0.331055, 0.071167},
					uv = {0.572549, 0.835294},
					nrm = {0.976517, -0.16047, 0.146771}
				},
				{
					pos = {-0.060883, -0.493652, -0.071167},
					uv = {0.427451, 1.0},
					nrm = {0.968689, -0.201566, -0.146771}
				},
				{
					pos = {-0.048615, -0.162598, 0.207153},
					uv = {0.713725, 0.666667},
					nrm = {0.900196, -0.074364, 0.430528}
				},
				{
					pos = {-0.122131, 0.0, 0.324707},
					uv = {0.858824, 0.501961},
					nrm = {0.737769, 0.0, 0.675147}
				},
				{
					pos = {-0.23938, 0.146973, 0.413574},
					uv = {1.0, 0.333333},
					nrm = {0.622309, 0.050881, 0.782779}
				},
				{
					pos = {-0.027145, -0.331055, -0.071167},
					uv = {0.427451, 0.835294},
					nrm = {0.976517, -0.16047, -0.146771}
				},
				{
					pos = {-0.101562, -0.483398, -0.207153},
					uv = {0.286275, 1.0},
					nrm = {0.88454, -0.183953, -0.430528}
				},
				{
					pos = {-0.12854, 0.156006, 0.324707},
					uv = {0.858824, 0.333333},
					nrm = {0.735812, 0.060665, 0.675147}
				},
				{
					pos = {-0.257324, 0.292969, 0.413574},
					uv = {1.0, 0.164706},
					nrm = {0.614481, 0.101761, 0.782779}
				},
				{
					pos = {-0.041962, 0.0, 0.207153},
					uv = {0.713725, 0.501961},
					nrm = {0.902153, 0.0, 0.430528}
				},
				{
					pos = {-0.006798, -0.166016, 0.071167},
					uv = {0.572549, 0.666667},
					nrm = {0.986301, -0.080235, 0.146771}
				},
				{
					pos = {-0.147583, 0.311035, 0.324707},
					uv = {0.858824, 0.164706},
					nrm = {0.727984, 0.119374, 0.675147}
				},
				{
					pos = {-0.287354, 0.437012, 0.413574},
					uv = {1.0, 0.0},
					nrm = {0.610568, 0.127202, 0.780822}
				},
				{
					pos = {-0.179321, 0.464111, 0.324707},
					uv = {0.858824, 0.0},
					nrm = {0.722114, 0.150685, 0.675147}
				},
				{
					pos = {-0.048615, 0.162598, 0.207153},
					uv = {0.713725, 0.333333},
					nrm = {0.900196, 0.074364, 0.430528}
				},
				{
					pos = {-0.068542, 0.324219, 0.207153},
					uv = {0.713725, 0.164706},
					nrm = {0.890411, 0.146771, 0.430528}
				},
				{
					pos = {-0.101562, 0.483398, 0.207153},
					uv = {0.713725, 0.0},
					nrm = {0.88454, 0.183953, 0.430528}
				},
				{
					pos = {0.0, 0.0, 0.071167},
					uv = {0.572549, 0.501961},
					nrm = {0.988258, 0.0, 0.146771}
				},
				{
					pos = {-0.006798, 0.166016, 0.071167},
					uv = {0.572549, 0.333333},
					nrm = {0.986301, 0.080235, 0.146771}
				},
				{
					pos = {-0.027145, 0.331055, 0.071167},
					uv = {0.572549, 0.164706},
					nrm = {0.976517, 0.16047, 0.146771}
				},
				{
					pos = {-0.060883, 0.493652, 0.071167},
					uv = {0.572549, 0.0},
					nrm = {0.968689, 0.201566, 0.146771}
				},
				{
					pos = {-0.006798, -0.166016, -0.071167},
					uv = {0.427451, 0.666667},
					nrm = {0.986301, -0.080235, -0.146771}
				},
				{
					pos = {-0.027145, 0.331055, -0.071167},
					uv = {0.427451, 0.164706},
					nrm = {0.976517, 0.16047, -0.146771}
				},
				{
					pos = {-0.060883, 0.493652, -0.071167},
					uv = {0.427451, 0.0},
					nrm = {0.968689, 0.201566, -0.146771}
				},
				{
					pos = {-0.006798, 0.166016, -0.071167},
					uv = {0.427451, 0.333333},
					nrm = {0.986301, 0.080235, -0.146771}
				},
				{
					pos = {0.0, 0.0, -0.071167},
					uv = {0.427451, 0.501961},
					nrm = {0.988258, 0.0, -0.146771}
				},
				{
					pos = {-0.068542, 0.324219, -0.207153},
					uv = {0.286275, 0.164706},
					nrm = {0.890411, 0.146771, -0.430528}
				},
				{
					pos = {-0.101562, 0.483398, -0.207153},
					uv = {0.286275, 0.0},
					nrm = {0.88454, 0.183953, -0.430528}
				},
				{
					pos = {-0.048615, 0.162598, -0.207153},
					uv = {0.286275, 0.333333},
					nrm = {0.900196, 0.074364, -0.430528}
				},
				{
					pos = {-0.041962, 0.0, -0.207153},
					uv = {0.286275, 0.501961},
					nrm = {0.902153, 0.0, -0.430528}
				},
				{
					pos = {-0.147583, 0.311035, -0.324707},
					uv = {0.141176, 0.164706},
					nrm = {0.727984, 0.119374, -0.675147}
				},
				{
					pos = {-0.179321, 0.464111, -0.324707},
					uv = {0.141176, 0.0},
					nrm = {0.722114, 0.150685, -0.675147}
				},
				{
					pos = {-0.12854, 0.156006, -0.324707},
					uv = {0.141176, 0.333333},
					nrm = {0.735812, 0.060665, -0.675147}
				},
				{
					pos = {-0.287354, 0.437012, -0.413574},
					uv = {0.0, 0.0},
					nrm = {0.610568, 0.127202, -0.780822}
				},
				{
					pos = {-0.257324, 0.292969, -0.413574},
					uv = {0.0, 0.164706},
					nrm = {0.614481, 0.101761, -0.782779}
				},
				{
					pos = {-0.23938, 0.146973, -0.413574},
					uv = {0.0, 0.333333},
					nrm = {0.622309, 0.050881, -0.782779}
				},
				{
					pos = {-0.233398, 0.0, -0.413574},
					uv = {0.0, 0.501961},
					nrm = {0.624266, 0.0, -0.782779}
				},
				{
					pos = {-0.122131, 0.0, -0.324707},
					uv = {0.141176, 0.501961},
					nrm = {0.737769, 0.0, -0.675147}
				},
				{
					pos = {-0.23938, -0.146973, -0.413574},
					uv = {0.0, 0.666667},
					nrm = {0.622309, -0.050881, -0.782779}
				},
				{
					pos = {-0.12854, -0.156006, -0.324707},
					uv = {0.141176, 0.666667},
					nrm = {0.735812, -0.060665, -0.675147}
				},
				{
					pos = {-0.257324, -0.292969, -0.413574},
					uv = {0.0, 0.835294},
					nrm = {0.614481, -0.101761, -0.782779}
				},
				{
					pos = {-0.048615, -0.162598, -0.207153},
					uv = {0.286275, 0.666667},
					nrm = {0.900196, -0.074364, -0.430528}
				},
				{
					pos = {-0.147583, -0.311035, -0.324707},
					uv = {0.141176, 0.835294},
					nrm = {0.727984, -0.119374, -0.675147}
				},
				{
					pos = {-0.287354, -0.437012, -0.413574},
					uv = {0.0, 1.0},
					nrm = {0.610568, -0.127202, -0.780822}
				},
				{
					pos = {-0.179321, -0.464111, -0.324707},
					uv = {0.141176, 1.0},
					nrm = {0.722114, -0.150685, -0.675147}
				},
				{
					pos = {-0.068542, -0.324219, -0.207153},
					uv = {0.286275, 0.835294},
					nrm = {0.890411, -0.146771, -0.430528}
				}
			},
			idx = {
				0,
				1,
				2,
				3,
				0,
				2,
				3,
				2,
				4,
				5,
				0,
				3,
				6,
				3,
				4,
				6,
				4,
				7,
				8,
				5,
				3,
				8,
				3,
				6,
				9,
				5,
				8,
				10,
				6,
				7,
				10,
				7,
				11,
				12,
				8,
				6,
				12,
				6,
				10,
				13,
				9,
				8,
				13,
				8,
				12,
				14,
				9,
				13,
				15,
				10,
				11,
				15,
				11,
				16,
				17,
				14,
				13,
				18,
				14,
				17,
				19,
				13,
				12,
				17,
				13,
				19,
				20,
				12,
				10,
				19,
				12,
				20,
				20,
				10,
				15,
				21,
				18,
				17,
				22,
				18,
				21,
				23,
				22,
				21,
				24,
				17,
				19,
				21,
				17,
				24,
				23,
				21,
				25,
				25,
				21,
				24,
				26,
				23,
				25,
				24,
				19,
				27,
				27,
				19,
				20,
				25,
				24,
				28,
				28,
				24,
				27,
				26,
				25,
				29,
				29,
				25,
				28,
				30,
				26,
				29,
				27,
				20,
				31,
				31,
				20,
				15,
				30,
				29,
				32,
				33,
				30,
				32,
				29,
				28,
				34,
				32,
				29,
				34,
				28,
				27,
				35,
				34,
				28,
				35,
				35,
				27,
				31,
				33,
				32,
				36,
				37,
				33,
				36,
				32,
				34,
				38,
				36,
				32,
				38,
				34,
				35,
				39,
				38,
				34,
				39,
				37,
				36,
				40,
				41,
				37,
				40,
				36,
				38,
				42,
				40,
				36,
				42,
				43,
				41,
				44,
				41,
				40,
				44,
				44,
				40,
				45,
				40,
				42,
				45,
				45,
				42,
				46,
				42,
				38,
				47,
				42,
				47,
				46,
				38,
				39,
				47,
				46,
				47,
				48,
				47,
				49,
				48,
				47,
				39,
				49,
				48,
				49,
				50,
				39,
				51,
				49,
				39,
				35,
				51,
				35,
				31,
				51,
				49,
				52,
				50,
				49,
				51,
				52,
				50,
				52,
				53,
				52,
				54,
				53,
				51,
				31,
				55,
				51,
				55,
				52,
				52,
				55,
				54,
				31,
				15,
				55,
				55,
				16,
				54,
				55,
				15,
				16
			}
		},
		bake = {
			mode = "uv",
			material = "zarev/za0188/ew0188_impact__moya_822f30ab",
			blend = "alphatest",
			alpharef = 0.5,
			grid = {8, 4},
			cell = {128, 128},
			frames = 16,
			variants = 2,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = "rnd.x+rnd.z : variante k = floor(rnd.x * 2) ; cuite avec RandomAttr = variant_rnd[k]",
			uv_range = {0.0, 0.0, 1.0, 1.0},
			empty = {{15, 0}},
			notes = "Découpe : RGBA droit (Custom2.y = 0 supposé), alpha = alpha du FS avant le test. Couleur affichée = tonemapping du jeu (ACES + courbe Cg + sRGB + saturation 1,1, NOTES_render.md §6) appliqué par particule (APPROCHÉ : le jeu l'applique à l'image finale). Sans fondu d'émetteur (EmtDynamic[3] = 1) ni couleur de set : le runtime multiplie par $color/alpha.",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 26.0,
			variant_rnd = {{0.25, 0.5, 0.4861, 0.5}, {0.75, 0.5, 0.9861, 0.5}},
			vtf_bytes = 699248
		},
		vsFile = "lua/zarev/vs/za0188/ew0188_impact__moya.lua"
	}
end

return {
	key = "za0188",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_hit_strong = {"back", "line_big", "ring", "line", "main_back", "main_front", "main_impact"},
		cmn_ready_foot_tp03_01 = {"main", "light", "bukubuku"},
		ew0188_1_bullet = {"splash_m", "splash_m_Copy1", "main_s_Copy1", "JustOne", "tubu_hosoi", "tubu_boto", "splash"},
		ew0188_bullet = {"main", "splash_Copy1", "splash_Copy1_Copy1_Copy1", "tips", "nokori", "main_Copy1"},
		ew0188_charge = {"tubu_hosoi", "main_base", "main_s", "splash", "splash_last"},
		ew0188_hit = {"main_s", "splash_m", "splash_m_Copy1", "splash_s", "splash_01", "tubu_hosoi", "smoke", "particle_chip", "bashi"},
		ew0188_impact = {"glow", "splash_01", "fire_Copy1", "fire_Copy1_Copy1", "particle_chip", "moya"}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0188",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew01ew0188ew0188.trtml/f670ee5547ede19a.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 32,
			end_s = 2.1833,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 15,
				attackLoopFrame = 20,
				impactMotionSpeed = 1.0,
				spawnOrigin = 0,
				spawnLocator = "eff_rangeattack02",
				bulletCorrectScale = 1.0
			},
			holds = {
				{
					after_frame = 10,
					seconds = 0.15,
					cmd = "Title/Character/WazaChargeFrame"
				},
				{
					after_frame = 20,
					seconds = 0.3167,
					cmd = "Title/Character/WazaWaitForImpactTiming"
				},
				{
					after_frame = 22,
					seconds = 0.65,
					cmd = "Title/Character/WazaAttackLoopFrame"
				}
			},
			character = {
				{
					cmd = "Title/Character/PlayVirtualAnimation",
					frame = 10,
					s = 0.4833,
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
					s = 0.7833,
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
					s = 1.1667,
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
					s = 0.4833,
					end_frame = 11,
					args = {}
				},
				{
					cmd = "Title/Character/LockonTarget",
					frame = 0,
					s = 0.0,
					end_frame = 22,
					args = {}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 0,
					s = 0.0,
					end_frame = 7,
					args = {
						Color = {0.5, 0.0, 1.0},
						Alpha = 1.0,
						RimPower = 6.0,
						Intensity = 8.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 10,
					s = 0.4833,
					end_frame = 11,
					args = {
						Color = {0.5, 0.0, 1.0},
						Alpha = 1.0,
						RimPower = 6.0,
						Intensity = 8.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/ResetRim",
					frame = 20,
					s = 1.1333,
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
				}
			},
			effects = {
				{
					object = "ready",
					template = "world/ik_obj_template/effect/battle/cmn/ready/cmn_ready_foot_tp03_01_/cmn_ready_foot_tp03_01.trsot",
					ptcl = "ik_effect/data/battle/cmn/ready/cmn_ready_foot_tp03_01.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnreadycmn_ready_foot_tp16_00.ptcl/d822964b5e3bbc0f.bin",
					eset = {"cmn_ready_foot_tp03_01"},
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
					audio = {"START_EW_CMN_READY_03", "STOP_EW_CMN_READY_03"},
					stop_frame = 20,
					stop_s = 1.1333,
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
						s = {0.0, 1.1333}
					}
				},
				{
					object = "ew0188_charge",
					template = "world/ik_obj_template/effect/battle/ew01/ew0188_/ew0188.trsot",
					ptcl = "ik_effect/data/battle/ew01/ew0188/ew0188_charge.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew01ew0188ew0188.trtml/56909b8f960cae85.bin",
					eset = {"ew0188_charge"},
					start_frame = 10,
					start_s = 0.4833,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {"PLAY_EW0188_01"},
					stop_frame = 20,
					stop_s = 1.1333,
					stop_type = "fondu",
					natural_vfx_frames = 126,
					natural_end_s = 2.5833,
					adjust_scale_from = "ATK",
					attach = {
						mode = "suivi",
						who = "ATK",
						node = "eff_rangeattack02",
						inherit_srt = true,
						propagate_state = 4,
						frames = {10, 21},
						s = {0.4833, 1.1667}
					}
				},
				{
					object = "ew0188_impact",
					template = "world/ik_obj_template/effect/battle/ew01/ew0188_/ew0188.trsot",
					ptcl = "ik_effect/data/battle/ew01/ew0188/ew0188_impact.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew01ew0188ew0188.trtml/eeda2cdbc2d1096f.bin",
					eset = {"ew0188_impact"},
					start_frame = 20,
					start_s = 1.1333,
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
					natural_vfx_frames = 103,
					natural_end_s = 2.85,
					adjust_scale_from = "ATK",
					attach = {
						mode = "pose unique",
						who = "ATK",
						node = "eff_rangeattack02",
						offset = {0.0, 0.0, 0.0},
						raycast = false,
						frame = 20
					},
					orient_lockon = {
						to_lockon_of = "ATK",
						rot_x = false,
						rot_y = false,
						offset = {0.0, 0.0, 0.0},
						frames = {20, 21},
						s = {1.1333, 1.1667}
					}
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 1.1333,
					bullet_id = 136,
					from_node = "eff_rangeattack02",
					offset = {0.0, 0.0, 0.0},
					toward_target = true,
					count = 1,
					velocity = 11.0,
					max_distance = 50.0,
					max_flight_s = 4.5455,
					homing = {
						type = 0,
						power = 0
					},
					move_type = 2,
					hit_radius = 0.4,
					correct_attacker_size = true,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/ew01/ew0188_bullet_/ew0188_bullet.trsot",
					visual = {
						{
							object = "bullet",
							ptcl = "ik_effect/data/battle/ew01/ew0188/ew0188_bullet.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew01ew0188ew0188.trtml/d978c75dd49f55d9.bin",
							eset = {"ew0188_bullet"},
							natural_vfx_frames = nil,
							audio = {"START_EW0188_02", "STOP_EW0188_02"},
							template_srt = {
								scale = {0.8, 0.8, 0.8},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						}
					},
					impact = {
						{
							when = "contact",
							target_tag = "Water",
							object = "impact",
							ptcl = "ik_effect/data/battle/cmn/impact/cmn_impact_suimen_00.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnimpactcmn_pokeball_dummy_00.ptcl/74f3ef0d26056b13.bin",
							eset = {"cmn_impact_suimen_00"},
							natural_vfx_frames = 111,
							emit_point = 1,
							emit_direction = 1,
							multiple = true,
							template_srt = {
								scale = {1.0, 1.0, 1.0},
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
						["1.5"] = 0.1364,
						["3.0"] = 0.2727
					},
					parabola_angle = 35.0,
					landing = {
						bullet_id = 379,
						on_hit_target = true,
						life_time = 0.5,
						hit_radius = 2.5,
						correct_attacker_size = true,
						template = "world/ik_obj_template/effect/battle/ew01/ew0188_1_bullet_/ew0188_1_bullet.trsot",
						visual = {
							{
								object = "bullet",
								ptcl = "ik_effect/data/battle/ew01/ew0188_1/ew0188_1_bullet.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew01ew0188_1ew0188_1.trtml/a0b594482e4e4ff1.bin",
								eset = {"ew0188_1_bullet"},
								natural_vfx_frames = 163,
								audio = {"PLAY_EW0188_03"},
								template_srt = {
									scale = {1.5, 1.5, 1.5},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							}
						}
					}
				}
			}
		}
	end,
	scale = nil
}

