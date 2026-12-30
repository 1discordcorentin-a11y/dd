-- oink.industries
-- lua source: lua/zarev/data/za0443.lua
local E = ...
E["ew0443_bullet__blink_rim"] = function()
	return {
		name = "blink_rim",
		eset = "ew0443_bullet",
		F = {
			Emission = {
				IsOneTime = 1,
				IsWorldGravity = 0,
				IsEmitDistEnabled = 0,
				IsWorldOrientedVelocity = 0,
				Start = 0,
				Timing = 0,
				Duration = 1,
				Rate = 1.0,
				RateRandom = 0,
				Interval = 99,
				IntervalRandom = 0,
				PositionRandom = 0.0,
				GravityScale = 0.0,
				GravityDirX = 0.0,
				GravityDirY = -1.0,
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
				IsFadeAlphaFade = 1,
				IsScaleFade = 0,
				RandomSeedType = 1,
				IsUpdateMatrixByEmit = 0,
				TestAlways = 0,
				InterpolateEmissionAmount = 0,
				IsAlphaFadeIn = 0,
				IsScaleFadeIn = 0,
				Padding1 = 0,
				Padding2 = 0,
				Padding3 = 0,
				RandomSeed = 1,
				DrawPath = 3,
				AlphaFadeTime = 10,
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
				InfiniteLife = 1,
				IsTriming = 0,
				BillboardType = 0,
				RotType = 4,
				OffsetType = 0,
				RotRevRandX = 0,
				RotRevRandY = 0,
				RotRevRandZ = 0,
				IsRotateX = 0,
				IsRotateY = 0,
				IsRotateZ = 0,
				PrimitiveScaleType = 0,
				IsTextureCommonRandom = 0,
				ConnectPtclScaleAndZOffset = 0,
				EnableAvoidZFighting = 0,
				Reserved0 = 0,
				Life = 50,
				LifeRandom = 0,
				MomentumRandom = 0.0,
				PrimitiveVertexInfoFlags = 19,
				PrimitiveID = 881596708,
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
				ScaleLoopRate = 100
			},
			ShapeInfo = {
				VolumeType = 0,
				SweepStartRandom = 0,
				ArcType = 0,
				IsVolumeLatitudeEnabled = 0,
				VolumeTblIndex = 0,
				VolumeTblIndex64 = 4,
				VolumeLatitudeDir = 2,
				IsGpuEmitter = 1,
				SweepLongitude = 6.283185,
				SweepLatitude = 3.141593,
				SweepStart = 0.0,
				VolumeSurfacePosRand = 0.0,
				CaliberRatio = 1.0,
				LineCenter = 0.0,
				LineLength = 1.0,
				VolumeRadiusX = 1.0,
				VolumeRadiusY = 1.0,
				VolumeRadiusZ = 1.0,
				VolumeFormScaleX = 1.0,
				VolumeFormScaleY = 1.0,
				VolumeFormScaleZ = 1.0,
				PrimEmitType = 0,
				PrimitiveIndex = 18446744073709551615,
				NumDivideCircle = 1,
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
				AllDirection = 0.0,
				DesignatedDirScale = 0.0,
				DesignatedDirX = 0.0,
				DesignatedDirY = 1.0,
				DesignatedDirZ = 0.0,
				DiffusionDirAngle = 0.0,
				XZDiffusion = 0.0,
				DiffusionX = 0.0,
				DiffusionY = 0.0,
				DiffusionZ = 0.0,
				VelRandom = 0.0,
				EmVelInherit = 0.0
			},
			ParticleScale = {
				ScaleX = 0.159,
				ScaleY = 0.159,
				ScaleZ = 0.159,
				ScaleRandomX = 0.0,
				ScaleRandomY = 0.0,
				ScaleRandomZ = 0.0,
				EnableScalingByCameraDistNear = 0,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 0,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 0.5,
				ScaleMax = 1.0
			},
			EmitterStatic = {
				AirRes = 1.0
			},
			ChildInheritance = {
				Velocity = 0,
				Scale = 0,
				Rotate = 0,
				ColorScale = 0,
				Color0 = 0,
				Color1 = 0,
				Alpha0 = 0,
				Alpha1 = 0,
				DrawPath = 1,
				PreDraw = 0,
				Alpha0EachFrame = 0,
				Alpha1EachFrame = 0,
				EnableEmitterParticle = 1,
				Padding1 = 0,
				Padding2 = 0,
				Padding3 = 0,
				VelocityRate = 1.0,
				ScaleRate = 1.0
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{1.8060258517201776e+28, 1.8313165435264298e+25, 1.5274153261140506e-43, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0842023017324751e-19, 1.8367099231598242e-40, 0.0, 0.0},
			{1.401298464324817e-45, 4.203895392974451e-45, 0.0, 1.401298464324817e-45},
			{1.401298464324817e-45, 2.802596928649634e-45, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, -1.0, 0.0, 0.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, -0.029999999329447746, 0.0},
			{0.949999988079071, 1.0, 25.0, 20.0},
			{1.0, 0.0, 0.0, 0.0},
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
			{2.0, 1.0, 1.0, 1.0},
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
			{0.6499999761581421, 0.6499999761581421, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.5, 0.5, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{10.0, 0.0, 0.0, 0.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 0.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 1.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 2.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 3.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 4.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 5.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 6.0},
			{1.5499999523162842, 0.3471224009990692, 0.13484999537467957, 7.0},
			{0.2939999997615814, 1.0, 1.0, 0.17000000178813934},
			{0.3582090139389038, 0.3582090139389038, 0.3582090139389038, 0.46000000834465027},
			{0.0, 0.0, 0.0, 0.7799999713897705},
			{0.0, 0.0, 0.0, 3.7799999713897705},
			{0.0, 0.0, 0.0, 4.779999732971191},
			{0.0, 0.0, 0.0, 5.779999732971191},
			{0.0, 0.0, 0.0, 6.779999732971191},
			{0.0, 0.0, 0.0, 7.779999732971191},
			{1.0, 1.0, 1.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.6000000238418579, 1.0, 1.0, 0.0},
			{0.6000000238418579, 1.0, 1.0, 1.0},
			{0.6000000238418579, 1.0, 1.0, 2.0},
			{0.6000000238418579, 1.0, 1.0, 3.0},
			{0.6000000238418579, 1.0, 1.0, 4.0},
			{0.6000000238418579, 1.0, 1.0, 5.0},
			{0.6000000238418579, 1.0, 1.0, 6.0},
			{0.6000000238418579, 1.0, 1.0, 7.0},
			{0.0, 0.5, 1.100000023841858, 0.0},
			{1.0, 3.0, 80.0, 100.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 1.0, 1.0, 2.0},
			{1.0, 1.0, 1.0, 3.0},
			{1.0, 1.0, 1.0, 4.0},
			{1.0, 1.0, 1.0, 5.0},
			{1.0, 1.0, 1.0, 6.0},
			{1.0, 1.0, 1.0, 7.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.5, 1.0, 0.0, 0.0}
		},
		staticInt = {
			{0, 0, 0, 0},
			{1852402786, 1769103211, 109, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{536870913, 131072, 0, 0},
			{1, 3, 0, 1},
			{1, 2, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, -1082130432, 0, 0},
			{1065353216, 0, 0, 0},
			{0, 0, -1124744561, 0},
			{1064514355, 1065353216, 1103626240, 1101004800},
			{1065353216, 0, 0, 0},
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
			{1073741824, 1065353216, 1065353216, 1065353216},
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
			{1059481190, 1059481190, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1056964608, 1056964608, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1092616192, 0, 0, 0},
			{1069966950, 1051834887, 1040848414, 0},
			{1069966950, 1051834887, 1040848414, 1065353216},
			{1069966950, 1051834887, 1040848414, 1073741824},
			{1069966950, 1051834887, 1040848414, 1077936128},
			{1069966950, 1051834887, 1040848414, 1082130432},
			{1069966950, 1051834887, 1040848414, 1084227584},
			{1069966950, 1051834887, 1040848414, 1086324736},
			{1069966950, 1051834887, 1040848414, 1088421888},
			{1050052395, 1065353216, 1065353216, 1043207291},
			{1052206892, 1052206892, 1052206892, 1055622431},
			{0, 0, 0, 1061662228},
			{0, 0, 0, 1081207685},
			{0, 0, 0, 1083766210},
			{0, 0, 0, 1085863362},
			{0, 0, 0, 1087960514},
			{0, 0, 0, 1090057666},
			{1065353216, 1065353216, 1065353216, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1058642330, 1065353216, 1065353216, 0},
			{1058642330, 1065353216, 1065353216, 1065353216},
			{1058642330, 1065353216, 1065353216, 1073741824},
			{1058642330, 1065353216, 1065353216, 1077936128},
			{1058642330, 1065353216, 1065353216, 1082130432},
			{1058642330, 1065353216, 1065353216, 1084227584},
			{1058642330, 1065353216, 1065353216, 1086324736},
			{1058642330, 1065353216, 1065353216, 1088421888},
			{0, 1056964608, 1066192077, 0},
			{1065353216, 1077936128, 1117782016, 1120403456},
			{1065353216, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 1065353216, 1065353216, 1073741824},
			{1065353216, 1065353216, 1065353216, 1077936128},
			{1065353216, 1065353216, 1065353216, 1082130432},
			{1065353216, 1065353216, 1065353216, 1084227584},
			{1065353216, 1065353216, 1065353216, 1086324736},
			{1065353216, 1065353216, 1065353216, 1088421888},
			{0, 0, 0, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 0},
			{1056964608, 1065353216, 0, 0}
		},
		parent = "ball",
		geo = {
			verts = {
				{
					pos = {0.216942, -0.900969, -0.375754},
					uv = {0.082353, 0.858824},
					nrm = {0.273973, -0.835616, -0.475538}
				},
				{
					pos = {0.375754, -0.900969, -0.216942},
					uv = {0.0, 0.858824},
					nrm = {0.475538, -0.835616, -0.273973}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.043137, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.677086, -0.62349, -0.390916},
					uv = {0.0, 0.713725},
					nrm = {0.710372, -0.571429, -0.410959}
				},
				{
					pos = {0.390916, -0.62349, -0.677086},
					uv = {0.082353, 0.713725},
					nrm = {0.410959, -0.571429, -0.710372}
				},
				{
					pos = {0.844312, -0.222521, -0.487464},
					uv = {0.0, 0.572549},
					nrm = {0.847358, -0.203523, -0.489237}
				},
				{
					pos = {0.0, -0.900969, -0.433884},
					uv = {0.168627, 0.858824},
					nrm = {0.0, -0.835616, -0.547945}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.12549, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.487464, -0.222521, -0.844312},
					uv = {0.082353, 0.572549},
					nrm = {0.489237, -0.203523, -0.847358}
				},
				{
					pos = {0.844312, 0.222521, -0.487464},
					uv = {0.0, 0.427451},
					nrm = {0.847358, 0.203523, -0.489237}
				},
				{
					pos = {0.0, -0.62349, -0.781832},
					uv = {0.168627, 0.713725},
					nrm = {0.0, -0.571429, -0.819961}
				},
				{
					pos = {-0.216942, -0.900969, -0.375754},
					uv = {0.25098, 0.858824},
					nrm = {-0.273973, -0.835616, -0.475538}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.207843, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.487464, 0.222521, -0.844312},
					uv = {0.082353, 0.427451},
					nrm = {0.489237, 0.203523, -0.847358}
				},
				{
					pos = {0.677086, 0.62349, -0.390916},
					uv = {0.0, 0.286275},
					nrm = {0.710372, 0.571429, -0.410959}
				},
				{
					pos = {0.0, -0.222521, -0.974928},
					uv = {0.168627, 0.572549},
					nrm = {0.0, -0.203523, -0.978474}
				},
				{
					pos = {-0.390916, -0.62349, -0.677086},
					uv = {0.25098, 0.713725},
					nrm = {-0.410959, -0.571429, -0.710372}
				},
				{
					pos = {-0.375754, -0.900969, -0.216942},
					uv = {0.333333, 0.858824},
					nrm = {-0.475538, -0.835616, -0.273973}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.290196, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.390916, 0.62349, -0.677086},
					uv = {0.082353, 0.286275},
					nrm = {0.410959, 0.571429, -0.710372}
				},
				{
					pos = {0.375754, 0.900969, -0.216942},
					uv = {0.0, 0.141176},
					nrm = {0.475538, 0.835616, -0.273973}
				},
				{
					pos = {0.0, 0.222521, -0.974928},
					uv = {0.168627, 0.427451},
					nrm = {0.0, 0.203523, -0.978474}
				},
				{
					pos = {0.216942, 0.900969, -0.375754},
					uv = {0.082353, 0.141176},
					nrm = {0.273973, 0.835616, -0.475538}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.043137, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.487464, -0.222521, -0.844312},
					uv = {0.25098, 0.572549},
					nrm = {-0.489237, -0.203523, -0.847358}
				},
				{
					pos = {0.0, 0.62349, -0.781832},
					uv = {0.168627, 0.286275},
					nrm = {0.0, 0.571429, -0.819961}
				},
				{
					pos = {-0.487464, 0.222521, -0.844312},
					uv = {0.25098, 0.427451},
					nrm = {-0.489237, 0.203523, -0.847358}
				},
				{
					pos = {-0.677086, -0.62349, -0.390916},
					uv = {0.333333, 0.713725},
					nrm = {-0.710372, -0.571429, -0.410959}
				},
				{
					pos = {-0.844312, -0.222521, -0.487464},
					uv = {0.333333, 0.572549},
					nrm = {-0.847358, -0.203523, -0.489237}
				},
				{
					pos = {-0.433884, -0.900969, 0.0},
					uv = {0.415686, 0.858824},
					nrm = {-0.547945, -0.835616, 0.0}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.376471, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {-0.781832, -0.62349, 0.0},
					uv = {0.415686, 0.713725},
					nrm = {-0.819961, -0.571429, 0.0}
				},
				{
					pos = {-0.375754, -0.900969, 0.216942},
					uv = {0.501961, 0.858824},
					nrm = {-0.475538, -0.835616, 0.273973}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.458824, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {-0.216942, -0.900969, 0.375754},
					uv = {0.584314, 0.858824},
					nrm = {-0.273973, -0.835616, 0.475538}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.541176, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {-0.677086, -0.62349, 0.390916},
					uv = {0.501961, 0.713725},
					nrm = {-0.710372, -0.571429, 0.410959}
				},
				{
					pos = {-0.974928, -0.222521, 0.0},
					uv = {0.415686, 0.572549},
					nrm = {-0.978474, -0.203523, 0.0}
				},
				{
					pos = {-0.844312, 0.222521, -0.487464},
					uv = {0.333333, 0.427451},
					nrm = {-0.847358, 0.203523, -0.489237}
				},
				{
					pos = {-0.844312, -0.222521, 0.487464},
					uv = {0.501961, 0.572549},
					nrm = {-0.847358, -0.203523, 0.489237}
				},
				{
					pos = {-0.390916, 0.62349, -0.677086},
					uv = {0.25098, 0.286275},
					nrm = {-0.410959, 0.571429, -0.710372}
				},
				{
					pos = {-0.974928, 0.222521, 0.0},
					uv = {0.415686, 0.427451},
					nrm = {-0.978474, 0.203523, 0.0}
				},
				{
					pos = {-0.677086, 0.62349, -0.390916},
					uv = {0.333333, 0.286275},
					nrm = {-0.710372, 0.571429, -0.410959}
				},
				{
					pos = {0.0, 0.900969, -0.433884},
					uv = {0.168627, 0.141176},
					nrm = {0.0, 0.835616, -0.547945}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.12549, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.216942, 0.900969, -0.375754},
					uv = {0.25098, 0.141176},
					nrm = {-0.273973, 0.835616, -0.475538}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.207843, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.375754, 0.900969, -0.216942},
					uv = {0.333333, 0.141176},
					nrm = {-0.475538, 0.835616, -0.273973}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.290196, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.781832, 0.62349, 0.0},
					uv = {0.415686, 0.286275},
					nrm = {-0.819961, 0.571429, 0.0}
				},
				{
					pos = {-0.433884, 0.900969, 0.0},
					uv = {0.415686, 0.141176},
					nrm = {-0.547945, 0.835616, 0.0}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.376471, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.844312, 0.222521, 0.487464},
					uv = {0.501961, 0.427451},
					nrm = {-0.847358, 0.203523, 0.489237}
				},
				{
					pos = {-0.677086, 0.62349, 0.390916},
					uv = {0.501961, 0.286275},
					nrm = {-0.710372, 0.571429, 0.410959}
				},
				{
					pos = {-0.375754, 0.900969, 0.216942},
					uv = {0.501961, 0.141176},
					nrm = {-0.475538, 0.835616, 0.273973}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.458824, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.487464, -0.222521, 0.844312},
					uv = {0.584314, 0.572549},
					nrm = {-0.489237, -0.203523, 0.847358}
				},
				{
					pos = {-0.487464, 0.222521, 0.844312},
					uv = {0.584314, 0.427451},
					nrm = {-0.489237, 0.203523, 0.847358}
				},
				{
					pos = {-0.390916, 0.62349, 0.677086},
					uv = {0.584314, 0.286275},
					nrm = {-0.410959, 0.571429, 0.710372}
				},
				{
					pos = {-0.216942, 0.900969, 0.375754},
					uv = {0.584314, 0.141176},
					nrm = {-0.273973, 0.835616, 0.475538}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.541176, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {-0.390916, -0.62349, 0.677086},
					uv = {0.584314, 0.713725},
					nrm = {-0.410959, -0.571429, 0.710372}
				},
				{
					pos = {0.0, -0.900969, 0.433884},
					uv = {0.666667, 0.858824},
					nrm = {0.0, -0.835616, 0.547945}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.623529, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.0, -0.62349, 0.781832},
					uv = {0.666667, 0.713725},
					nrm = {0.0, -0.571429, 0.819961}
				},
				{
					pos = {0.216942, -0.900969, 0.375754},
					uv = {0.74902, 0.858824},
					nrm = {0.273973, -0.835616, 0.475538}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.709804, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.0, -0.222521, 0.974928},
					uv = {0.666667, 0.572549},
					nrm = {0.0, -0.203523, 0.978474}
				},
				{
					pos = {0.390916, -0.62349, 0.677086},
					uv = {0.74902, 0.713725},
					nrm = {0.410959, -0.571429, 0.710372}
				},
				{
					pos = {0.375754, -0.900969, 0.216942},
					uv = {0.831373, 0.858824},
					nrm = {0.475538, -0.835616, 0.273973}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.792157, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.0, 0.222521, 0.974928},
					uv = {0.666667, 0.427451},
					nrm = {0.0, 0.203523, 0.978474}
				},
				{
					pos = {0.487464, -0.222521, 0.844312},
					uv = {0.74902, 0.572549},
					nrm = {0.489237, -0.203523, 0.847358}
				},
				{
					pos = {0.677086, -0.62349, 0.390916},
					uv = {0.831373, 0.713725},
					nrm = {0.710372, -0.571429, 0.410959}
				},
				{
					pos = {0.433884, -0.900969, 0.0},
					uv = {0.917647, 0.858824},
					nrm = {0.547945, -0.835616, 0.0}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.87451, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.375754, -0.900969, -0.216942},
					uv = {1.0, 0.858824},
					nrm = {0.475538, -0.835616, -0.273973}
				},
				{
					pos = {0.0, -1.0, 0.0},
					uv = {0.956863, 1.0},
					nrm = {0.0, -1.0, 0.0}
				},
				{
					pos = {0.781832, -0.62349, 0.0},
					uv = {0.917647, 0.713725},
					nrm = {0.819961, -0.571429, 0.0}
				},
				{
					pos = {0.677086, -0.62349, -0.390916},
					uv = {1.0, 0.713725},
					nrm = {0.710372, -0.571429, -0.410959}
				},
				{
					pos = {0.844312, -0.222521, 0.487464},
					uv = {0.831373, 0.572549},
					nrm = {0.847358, -0.203523, 0.489237}
				},
				{
					pos = {0.974928, -0.222521, 0.0},
					uv = {0.917647, 0.572549},
					nrm = {0.978474, -0.203523, 0.0}
				},
				{
					pos = {0.844312, -0.222521, -0.487464},
					uv = {1.0, 0.572549},
					nrm = {0.847358, -0.203523, -0.489237}
				},
				{
					pos = {0.487464, 0.222521, 0.844312},
					uv = {0.74902, 0.427451},
					nrm = {0.489237, 0.203523, 0.847358}
				},
				{
					pos = {0.844312, 0.222521, 0.487464},
					uv = {0.831373, 0.427451},
					nrm = {0.847358, 0.203523, 0.489237}
				},
				{
					pos = {0.974928, 0.222521, 0.0},
					uv = {0.917647, 0.427451},
					nrm = {0.978474, 0.203523, 0.0}
				},
				{
					pos = {0.844312, 0.222521, -0.487464},
					uv = {1.0, 0.427451},
					nrm = {0.847358, 0.203523, -0.489237}
				},
				{
					pos = {0.0, 0.62349, 0.781832},
					uv = {0.666667, 0.286275},
					nrm = {0.0, 0.571429, 0.819961}
				},
				{
					pos = {0.390916, 0.62349, 0.677086},
					uv = {0.74902, 0.286275},
					nrm = {0.410959, 0.571429, 0.710372}
				},
				{
					pos = {0.0, 0.900969, 0.433884},
					uv = {0.666667, 0.141176},
					nrm = {0.0, 0.835616, 0.547945}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.623529, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {0.216942, 0.900969, 0.375754},
					uv = {0.74902, 0.141176},
					nrm = {0.273973, 0.835616, 0.475538}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.709804, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {0.677086, 0.62349, 0.390916},
					uv = {0.831373, 0.286275},
					nrm = {0.710372, 0.571429, 0.410959}
				},
				{
					pos = {0.375754, 0.900969, 0.216942},
					uv = {0.831373, 0.141176},
					nrm = {0.475538, 0.835616, 0.273973}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.792157, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {0.781832, 0.62349, 0.0},
					uv = {0.917647, 0.286275},
					nrm = {0.819961, 0.571429, 0.0}
				},
				{
					pos = {0.677086, 0.62349, -0.390916},
					uv = {1.0, 0.286275},
					nrm = {0.710372, 0.571429, -0.410959}
				},
				{
					pos = {0.433884, 0.900969, 0.0},
					uv = {0.917647, 0.141176},
					nrm = {0.547945, 0.835616, 0.0}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.87451, 0.0},
					nrm = {0.0, 1.0, 0.0}
				},
				{
					pos = {0.375754, 0.900969, -0.216942},
					uv = {1.0, 0.141176},
					nrm = {0.475538, 0.835616, -0.273973}
				},
				{
					pos = {0.0, 1.0, 0.0},
					uv = {0.956863, 0.0},
					nrm = {0.0, 1.0, 0.0}
				}
			},
			idx = {
				0,
				1,
				2,
				1,
				0,
				3,
				0,
				4,
				3,
				3,
				4,
				5,
				6,
				0,
				7,
				0,
				6,
				4,
				4,
				8,
				5,
				5,
				8,
				9,
				6,
				10,
				4,
				4,
				10,
				8,
				11,
				6,
				12,
				6,
				11,
				10,
				8,
				13,
				9,
				9,
				13,
				14,
				10,
				15,
				8,
				8,
				15,
				13,
				11,
				16,
				10,
				10,
				16,
				15,
				17,
				11,
				18,
				11,
				17,
				16,
				13,
				19,
				14,
				14,
				19,
				20,
				15,
				21,
				13,
				13,
				21,
				19,
				20,
				22,
				23,
				19,
				22,
				20,
				15,
				24,
				21,
				16,
				24,
				15,
				21,
				25,
				19,
				19,
				25,
				22,
				24,
				26,
				21,
				21,
				26,
				25,
				16,
				27,
				24,
				17,
				27,
				16,
				24,
				28,
				26,
				27,
				28,
				24,
				29,
				17,
				30,
				17,
				29,
				27,
				27,
				31,
				28,
				29,
				31,
				27,
				32,
				29,
				33,
				29,
				32,
				31,
				34,
				32,
				35,
				32,
				36,
				31,
				32,
				34,
				36,
				31,
				37,
				28,
				31,
				36,
				37,
				28,
				37,
				38,
				28,
				38,
				26,
				36,
				39,
				37,
				26,
				38,
				40,
				26,
				40,
				25,
				37,
				41,
				38,
				37,
				39,
				41,
				38,
				42,
				40,
				38,
				41,
				42,
				25,
				40,
				43,
				25,
				43,
				22,
				22,
				43,
				44,
				40,
				45,
				43,
				43,
				45,
				46,
				40,
				42,
				45,
				45,
				47,
				48,
				42,
				47,
				45,
				42,
				49,
				47,
				41,
				49,
				42,
				47,
				50,
				51,
				49,
				50,
				47,
				41,
				52,
				49,
				39,
				52,
				41,
				49,
				53,
				50,
				52,
				53,
				49,
				50,
				54,
				55,
				53,
				54,
				50,
				39,
				56,
				52,
				52,
				57,
				53,
				56,
				57,
				52,
				53,
				58,
				54,
				57,
				58,
				53,
				54,
				59,
				60,
				58,
				59,
				54,
				61,
				56,
				39,
				36,
				61,
				39,
				34,
				61,
				36,
				62,
				34,
				63,
				34,
				62,
				61,
				61,
				64,
				56,
				62,
				64,
				61,
				65,
				62,
				66,
				62,
				65,
				64,
				64,
				67,
				56,
				56,
				67,
				57,
				65,
				68,
				64,
				64,
				68,
				67,
				69,
				65,
				70,
				65,
				69,
				68,
				67,
				71,
				57,
				57,
				71,
				58,
				68,
				72,
				67,
				67,
				72,
				71,
				69,
				73,
				68,
				68,
				73,
				72,
				74,
				69,
				75,
				69,
				74,
				73,
				76,
				74,
				77,
				74,
				76,
				78,
				74,
				78,
				73,
				76,
				79,
				78,
				73,
				78,
				80,
				73,
				80,
				72,
				78,
				79,
				81,
				78,
				81,
				80,
				79,
				82,
				81,
				72,
				80,
				83,
				72,
				83,
				71,
				80,
				81,
				84,
				80,
				84,
				83,
				81,
				82,
				85,
				81,
				85,
				84,
				82,
				86,
				85,
				71,
				83,
				87,
				71,
				87,
				58,
				58,
				87,
				59,
				83,
				88,
				87,
				83,
				84,
				88,
				87,
				89,
				59,
				59,
				89,
				90,
				87,
				88,
				89,
				89,
				91,
				92,
				88,
				91,
				89,
				84,
				93,
				88,
				88,
				93,
				91,
				84,
				85,
				93,
				91,
				94,
				95,
				93,
				94,
				91,
				85,
				96,
				93,
				93,
				96,
				94,
				85,
				86,
				96,
				86,
				97,
				96,
				96,
				98,
				94,
				96,
				97,
				98,
				94,
				98,
				99,
				97,
				100,
				98,
				98,
				100,
				101
			}
		},
		bake = {
			mode = "uv",
			material = "zarev/za0443/ew0443_bullet__blink_rim_62aed029",
			blend = "additive",
			alpharef = nil,
			grid = {1, 1},
			cell = {128, 128},
			frames = 1,
			variants = 1,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = nil,
			uv_range = nil,
			empty = {},
			notes = "Primitive sans UV (uv0 constant) : le VS calcule la coordonnée de tex0 (out_attr1.xy, placage sphérique dépendant de la vue). Cuit dans l'espace de tex0 : cellule (u, v) = FS avec out_attr1.xy = (u, v), autres sorties du VS au sommet constant ; le runtime prend la cellule depuis cette sortie du VS par sommet (uv_attr). BlendType 0 mais le FS sort alpha = 0 (rgb, 0) : additif de fait (ONE, ONE_MINUS_SRC_ALPHA). Allègement mesuré : 32 -> 1 frames, cellule 128 -> 128 px (écart visible <= 3/255 sur les pixels couverts). Sortie HDR jusqu'à 15.44 (linéaire). Couleur affichée = tonemapping du jeu (ACES + courbe Cg + sRGB + saturation 1,1, NOTES_render.md §6) appliqué par particule (APPROCHÉ : le jeu l'applique à l'image finale), moins TM(0) en additif. Terme de vue (fresnel / camera_relative) cuit avec l'œil sur l'axe de billboard de la primitive (+Z à distance frame()) : exact pour une primitive orientée caméra au parallaxe près. Sans fondu d'émetteur (EmtDynamic[3] = 1) ni couleur de set : le runtime multiplie par $color/alpha.",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 50.0,
			uv_attr = {"out_attr1", 1, 2},
			bloom = {
				mean = {{2.63907, 0.5914, 0.22865}},
				peak_lum = {6.7986},
				tm = {
					{
						0.0404,
						0.0051,
						0.0,
						0.0584,
						0.0092,
						0.0,
						0.079,
						0.0161,
						0.0,
						0.107,
						0.026,
						0.0018,
						0.1429,
						0.0404,
						0.01,
						0.1818,
						0.0619,
						0.0225,
						0.2316,
						0.0882,
						0.0387,
						0.2999,
						0.1211,
						0.0596,
						0.3945,
						0.1638,
						0.085,
						0.505,
						0.2193,
						0.1162,
						0.6451,
						0.2942,
						0.1593,
						0.7999,
						0.4034,
						0.22,
						0.9449,
						0.5386,
						0.306,
						1.0,
						0.6944,
						0.4273,
						1.0,
						0.844,
						0.5723,
						1.0,
						0.947,
						0.7327,
						1.0,
						0.9835,
						0.8755,
						1.0,
						0.993,
						0.9524,
						0.9998,
						0.996,
						0.9763,
						0.9996,
						0.9971,
						0.983,
						0.9996,
						0.9976,
						0.9853,
						0.9995,
						0.9978,
						0.9861,
						0.9995,
						0.9979,
						0.9864,
						0.9995,
						0.9979,
						0.9866
					}
				},
				note = "moyenne sur la cellule de la contribution linéaire à l'écran (variante 0 ; translucide : sortie prémultipliée du FS, Custom2.y = 1), bornée à >= 0 par pixel comme le sous-échantillonnage du bloom, et luminance max (NOTES_render.md §8)"
			},
			vtf_bytes = 11160
		},
		vsFile = "lua/zarev/vs/za0443/ew0443_bullet__blink_rim.lua"
	}
end

return {
	key = "za0443",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_impact_suimen_00 = {"shock_burst", "ring"},
		cmn_ready_foot_tp08_01 = {"main", "light", "uni_Copy1"},
		ew0443_1_bullet = {"light", "shock_core", "smoke_core", "flash_core", "around_par"},
		ew0443_bullet = {"ball", "light", "glow", "steam", "spark"},
		ew0443_muzzle = {"core", "flash", "ring", "grain"}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0443",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0443ew0443.trtml/946d3c1708a3f2bd.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 32,
			end_s = 2.35,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 20,
				attackLoopFrame = 20,
				impactMotionSpeed = 1.0,
				spawnOrigin = 0,
				spawnLocator = "eff_rangeattack02",
				bulletCorrectScale = 1.0
			},
			holds = {
				{
					after_frame = 10,
					seconds = 0.3167,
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
					s = 0.65,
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
					s = 0.95,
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
					s = 1.3333,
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
					s = 0.65,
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
						Color = {0.3, 0.325, 1.0},
						Alpha = 0.8,
						RimPower = 6.0,
						Intensity = 7.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 10,
					s = 0.65,
					end_frame = 11,
					args = {
						Color = {0.3, 0.325, 1.0},
						Alpha = 0.8,
						RimPower = 6.0,
						Intensity = 7.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/ResetRim",
					frame = 20,
					s = 1.3,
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
					template = "world/ik_obj_template/effect/battle/cmn/ready/cmn_ready_foot_tp08_01_/cmn_ready_foot_tp08_01.trsot",
					ptcl = "ik_effect/data/battle/cmn/ready/cmn_ready_foot_tp08_01.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnreadycmn_ready_foot_tp16_00.ptcl/f93eeffc9f09fc7a.bin",
					eset = {"cmn_ready_foot_tp08_01"},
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
					audio = {"START_EW_CMN_READY_08", "STOP_EW_CMN_READY_08"},
					stop_frame = 20,
					stop_s = 1.3,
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
						s = {0.0, 1.3}
					}
				},
				{
					object = "ew0443_muzzle",
					template = "world/ik_obj_template/effect/battle/ew04/ew0443_/ew0443.trsot",
					ptcl = "ik_effect/data/battle/ew04/ew0443/ew0443_muzzle.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0443ew0443.trtml/834848f6b12c0d3d.bin",
					eset = {"ew0443_muzzle"},
					start_frame = 20,
					start_s = 1.3,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {"PLAY_EW0443_01"},
					stop_frame = nil,
					stop_s = nil,
					stop_type = "fin naturelle",
					natural_vfx_frames = 141,
					natural_end_s = 3.65,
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
						s = {1.3, 1.3333}
					}
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 1.3,
					bullet_id = 2744,
					from_node = "eff_rangeattack02",
					offset = {0.0, 0.0, 0.0},
					toward_target = true,
					count = 1,
					velocity = 3.0,
					max_distance = 50.0,
					max_flight_s = 16.6667,
					homing = {
						type = 2,
						power = 0.9
					},
					move_type = 5,
					hit_radius = 0.4,
					correct_attacker_size = true,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/ew04/ew0443_bullet_/ew0443_bullet.trsot",
					visual = {
						{
							object = "bullet",
							ptcl = "ik_effect/data/battle/ew04/ew0443/ew0443_bullet.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0443ew0443.trtml/d4b1d8cddaee8d3e.bin",
							eset = {"ew0443_bullet"},
							natural_vfx_frames = nil,
							audio = {"START_EW0443_02", "STOP_EW0443_02"},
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
						["1.5"] = 0.5,
						["3.0"] = 1.0
					},
					landing = {
						bullet_id = 2848,
						on_hit_target = true,
						life_time = 0.5,
						hit_radius = 2.5,
						correct_attacker_size = true,
						template = "world/ik_obj_template/effect/battle/ew04/ew0443_1_bullet_/ew0443_1_bullet.trsot",
						visual = {
							{
								object = "bullet",
								ptcl = "ik_effect/data/battle/ew04/ew0443_1/ew0443_1_bullet.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0443_1ew0443_1_bullet.ptcl",
								eset = {"ew0443_1_bullet"},
								natural_vfx_frames = 146.0,
								audio = {"PLAY_EW0443_03"},
								template_srt = {
									scale = {1.0, 1.0, 1.0},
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
	children = {
		ew0443_1_bullet = {
			around_par = {"shock", "flash", "smoke", "piece", "grain_00", "grain_01"}
		},
		ew0443_bullet = {
			ball = {"base", "base_rim", "blink_rim"}
		}
	},
	scale = nil
}

