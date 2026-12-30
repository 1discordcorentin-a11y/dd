-- oink.industries
-- lua source: lua/zarev/data/za0556.lua
local E = ...
E["ew0556_sign__trail"] = function()
	return {
		name = "trail",
		eset = "ew0556_sign",
		F = {
			Emission = {
				IsOneTime = 1,
				IsWorldGravity = 0,
				IsEmitDistEnabled = 0,
				IsWorldOrientedVelocity = 0,
				Start = 0,
				Timing = 0,
				Duration = 20,
				Rate = 1.0,
				RateRandom = 0,
				Interval = 99,
				IntervalRandom = 0,
				PositionRandom = 0.0,
				GravityScale = 3e-05,
				GravityDirX = 0.0,
				GravityDirY = 1.0,
				GravityDirZ = 0.0,
				EmitterDistUnit = 0.01,
				EmitterDistMin = 0.0,
				EmitterDistMax = 0.09999999,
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
				DrawPath = 1,
				AlphaFadeTime = 10,
				FadeInTime = 10,
				TransX = 0.0,
				TransY = 0.0,
				TransZ = 0.0,
				TransRandX = 0.0,
				TransRandY = 0.0,
				TransRandZ = 0.0,
				RotateX = 3.141593,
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
				BillboardType = 2,
				RotType = 4,
				OffsetType = 1,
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
				Life = 70,
				LifeRandom = 15,
				MomentumRandom = 0.005,
				PrimitiveVertexInfoFlags = 19,
				PrimitiveID = 1777630123,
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
				VolumeType = 0,
				SweepStartRandom = 0,
				ArcType = 1,
				IsVolumeLatitudeEnabled = 0,
				VolumeTblIndex = 0,
				VolumeTblIndex64 = 4,
				VolumeLatitudeDir = 2,
				IsGpuEmitter = 1,
				SweepLongitude = 1.570796,
				SweepLatitude = 1.745329,
				SweepStart = 1.570796,
				VolumeSurfacePosRand = 0.0,
				CaliberRatio = 0.0,
				LineCenter = 0.0,
				LineLength = 1.0,
				VolumeRadiusX = 0.175,
				VolumeRadiusY = 0.175,
				VolumeRadiusZ = 0.175,
				VolumeFormScaleX = 1.0,
				VolumeFormScaleY = 1.0,
				VolumeFormScaleZ = 1.0,
				PrimEmitType = 1,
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
				VelRandom = 50.0,
				EmVelInherit = 0.0
			},
			ParticleScale = {
				ScaleX = 0.4,
				ScaleY = 10.0,
				ScaleZ = 1.0,
				ScaleRandomX = 20.0,
				ScaleRandomY = 20.0,
				ScaleRandomZ = 20.0,
				EnableScalingByCameraDistNear = 0,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 0,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 50.0,
				ScaleMax = 100.0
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
				VelocityRate = 0.001,
				ScaleRate = 1.0
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{1.7034299938415703e+25, 1.5134023414708024e-43, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{2.000000238418579, 1.8367099231598242e-40, 0.0, 0.0},
			{5.605193857299268e-45, 7.006492321624085e-45, 1.401298464324817e-45, 2.802596928649634e-45},
			{4.203895392974451e-45, 1.401298464324817e-45, 0.0, 0.0},
			{0.0, 0.0, 200.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 1.0, 0.0, 2.9999999242136255e-05},
			{1.0, 0.0, 0.0, 0.0},
			{0.0, -0.10000000149011612, -0.10000000149011612, 0.0},
			{1.0, 1.0, 20.0, 20.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{2.0, 1.0, 4.0, 1.0},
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
			{0.0, 0.0, 0.0, -0.11999999731779099},
			{0.0, 0.0, 0.0, 0.0},
			{0.5, 0.699999988079071, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0010000000474974513, 0.0, 0.0},
			{2.0, 1.25, 0.0, 0.0},
			{6.0, 3.25, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0020000000949949026, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{1.5, 5.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.100000023841858, 0.0, 0.0, 0.0},
			{0.550000011920929, 0.8649998903274536, 1.0, 0.0},
			{0.38999998569488525, 0.8169999122619629, 1.0, 0.14000000059604645},
			{0.38999998569488525, 0.8169999122619629, 1.0, 0.7900000214576721},
			{0.550000011920929, 0.8649998903274536, 1.0, 1.0},
			{0.550000011920929, 0.8649998903274536, 1.0, 5.0},
			{0.550000011920929, 0.8649998903274536, 1.0, 6.0},
			{0.550000011920929, 0.8649998903274536, 1.0, 7.0},
			{0.550000011920929, 0.8649998903274536, 1.0, 8.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.75, 0.75, 0.75, 0.30000001192092896},
			{0.699999988079071, 0.699999988079071, 0.699999988079071, 0.4699999988079071},
			{0.15438589453697205, 0.15438589453697205, 0.15438589453697205, 0.7599999904632568},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 0.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 1.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 2.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 3.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 4.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 5.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 6.0},
			{0.46768710017204285, 0.6429775953292847, 0.785714328289032, 7.0},
			{0.07000000029802322, 0.07000000029802322, 0.07000000029802322, 0.2800000011920929},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.0, 0.5, 0.0, 1.0},
			{0.5, 1.0, 80.0, 100.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.800000011920929, 0.009999999776482582, 1.0, 0.10000000149011612},
			{0.953499972820282, 1.0, 0.23251000046730042, 0.7900000214576721},
			{1.0, 1.1100000143051147, 0.0, 1.0},
			{1.0, 1.1100000143051147, 0.0, 4.0},
			{1.0, 1.1100000143051147, 0.0, 5.0},
			{1.0, 1.1100000143051147, 0.0, 6.0},
			{1.0, 1.1100000143051147, 0.0, 7.0},
			{1.0, 1.1100000143051147, 0.0, 8.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 2.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{50.0, 100.0, 0.0, 0.0}
		},
		staticInt = {
			{0, 0, 0, 0},
			{1767993972, 108, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1073741825, 131072, 0, 0},
			{4, 5, 1, 2},
			{3, 1, 0, 0},
			{0, 0, 1128792064, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 1065353216, 0, 939239554},
			{1065353216, 0, 0, 0},
			{0, -1110651699, -1110651699, 0},
			{1065353216, 1065353216, 1101004800, 1101004800},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1073741824, 1065353216, 1082130432, 1065353216},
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
			{0, 0, 0, -1107967345},
			{0, 0, 0, 0},
			{1056964608, 1060320051, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 981668463, 0, 0},
			{1073741824, 1067450368, 0, 0},
			{1086324736, 1078984704, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 990057071, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1069547520, 1084227584, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1066192077, 0, 0, 0},
			{1057803469, 1063088290, 1065353216, 0},
			{1053273620, 1062282984, 1065353216, 1041194025},
			{1053273620, 1062282984, 1065353216, 1061830001},
			{1057803469, 1063088290, 1065353216, 1065353216},
			{1057803469, 1063088290, 1065353216, 1084227584},
			{1057803469, 1063088290, 1065353216, 1086324736},
			{1057803469, 1063088290, 1065353216, 1088421888},
			{1057803469, 1063088290, 1065353216, 1090519040},
			{0, 0, 0, 0},
			{1061158912, 1061158912, 1061158912, 1050253722},
			{1060320051, 1060320051, 1060320051, 1055957975},
			{1042159446, 1042159446, 1042159446, 1061326684},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{1055880367, 1059363374, 1061758099, 0},
			{1055880367, 1059363374, 1061758099, 1065353216},
			{1055880367, 1059363374, 1061758099, 1073741824},
			{1055880367, 1059363374, 1061758099, 1077936128},
			{1055880367, 1059363374, 1061758099, 1082130432},
			{1055880367, 1059363374, 1061758099, 1084227584},
			{1055880367, 1059363374, 1061758099, 1086324736},
			{1055880367, 1059363374, 1061758099, 1088421888},
			{1032805417, 1032805417, 1032805417, 1049582633},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{0, 1056964608, 0, 1065353216},
			{1056964608, 1065353216, 1117782016, 1120403456},
			{1065353216, 0, 0, 0},
			{0, 0, 0, 0},
			{1061997773, 1008981770, 1065353216, 1036831949},
			{1064573075, 1065353216, 1047402266, 1061830001},
			{1065353216, 1066275963, 0, 1065353216},
			{1065353216, 1066275963, 0, 1082130432},
			{1065353216, 1066275963, 0, 1084227584},
			{1065353216, 1066275963, 0, 1086324736},
			{1065353216, 1066275963, 0, 1088421888},
			{1065353216, 1066275963, 0, 1090519040},
			{0, 0, 0, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1073741824},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 0},
			{1112014848, 1120403456, 0, 0}
		},
		parent = "rock",
		geo = {
			verts = {
				{
					pos = {-0.807361, 0.0, 0.0},
					uv = {0.0, 1.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.403681, 0.0, 0.0},
					uv = {0.25098, 1.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.685462, 0.166194, 0.0},
					uv = {0.0, 0.87451},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.342731, 0.166194, 0.0},
					uv = {0.25098, 0.87451},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.571826, 0.332389, 0.0},
					uv = {0.0, 0.74902},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.0, 0.0},
					uv = {0.501961, 1.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.285913, 0.332389, 0.0},
					uv = {0.25098, 0.74902},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.474721, 0.498583, 0.0},
					uv = {0.0, 0.623529},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.166194, 0.0},
					uv = {0.501961, 0.87451},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.23736, 0.498583, 0.0},
					uv = {0.25098, 0.623529},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.392297, 0.664778, 0.0},
					uv = {0.0, 0.501961},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.332389, 0.0},
					uv = {0.501961, 0.74902},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.342731, 0.166194, 0.0},
					uv = {0.74902, 0.87451},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.403681, 0.0, 0.0},
					uv = {0.74902, 1.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.807361, 0.0, 0.0},
					uv = {1.0, 1.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.685462, 0.166194, 0.0},
					uv = {1.0, 0.87451},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.571826, 0.332389, 0.0},
					uv = {1.0, 0.74902},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.285913, 0.332389, 0.0},
					uv = {0.74902, 0.74902},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.474721, 0.498583, 0.0},
					uv = {1.0, 0.623529},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.23736, 0.498583, 0.0},
					uv = {0.74902, 0.623529},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.392297, 0.664778, 0.0},
					uv = {1.0, 0.501961},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.498583, 0.0},
					uv = {0.501961, 0.623529},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.196149, 0.664778, 0.0},
					uv = {0.74902, 0.501961},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.322708, 0.830972, 0.0},
					uv = {1.0, 0.376471},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.196149, 0.664778, 0.0},
					uv = {0.25098, 0.501961},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.322708, 0.830972, 0.0},
					uv = {0.0, 0.376471},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.664778, 0.0},
					uv = {0.501961, 0.501961},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.161354, 0.830972, 0.0},
					uv = {0.74902, 0.376471},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.268662, 0.997167, 0.0},
					uv = {1.0, 0.25098},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.161354, 0.830972, 0.0},
					uv = {0.25098, 0.376471},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.268662, 0.997167, 0.0},
					uv = {0.0, 0.25098},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.830972, 0.0},
					uv = {0.501961, 0.376471},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.134331, 0.997167, 0.0},
					uv = {0.74902, 0.25098},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.232866, 1.163361, 0.0},
					uv = {1.0, 0.12549},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.134331, 0.997167, 0.0},
					uv = {0.25098, 0.25098},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.232866, 1.163361, 0.0},
					uv = {0.0, 0.12549},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 0.997167, 0.0},
					uv = {0.501961, 0.25098},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.116433, 1.163361, 0.0},
					uv = {0.74902, 0.12549},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.206195, 1.329556, 0.0},
					uv = {1.0, 0.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.103098, 1.329556, 0.0},
					uv = {0.74902, 0.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.116433, 1.163361, 0.0},
					uv = {0.25098, 0.12549},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.206195, 1.329556, 0.0},
					uv = {0.0, 0.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {-0.103098, 1.329556, 0.0},
					uv = {0.25098, 0.0},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 1.163361, 0.0},
					uv = {0.501961, 0.12549},
					nrm = {0.0, 0.0, 1.0}
				},
				{
					pos = {0.0, 1.329556, 0.0},
					uv = {0.501961, 0.0},
					nrm = {0.0, 0.0, 1.0}
				}
			},
			idx = {
				0,
				1,
				2,
				1,
				3,
				2,
				2,
				3,
				4,
				1,
				5,
				3,
				3,
				6,
				4,
				4,
				6,
				7,
				5,
				8,
				3,
				3,
				8,
				6,
				6,
				9,
				7,
				7,
				9,
				10,
				8,
				11,
				6,
				6,
				11,
				9,
				8,
				5,
				12,
				5,
				13,
				12,
				13,
				14,
				15,
				12,
				13,
				15,
				15,
				16,
				12,
				12,
				17,
				8,
				16,
				17,
				12,
				17,
				11,
				8,
				17,
				16,
				18,
				19,
				17,
				18,
				11,
				17,
				19,
				18,
				20,
				19,
				21,
				11,
				19,
				11,
				21,
				9,
				20,
				22,
				19,
				19,
				22,
				21,
				22,
				20,
				23,
				9,
				21,
				24,
				9,
				24,
				10,
				10,
				24,
				25,
				22,
				26,
				21,
				21,
				26,
				24,
				27,
				22,
				23,
				26,
				22,
				27,
				23,
				28,
				27,
				24,
				29,
				25,
				24,
				26,
				29,
				25,
				29,
				30,
				31,
				26,
				27,
				26,
				31,
				29,
				28,
				32,
				27,
				27,
				32,
				31,
				32,
				28,
				33,
				29,
				34,
				30,
				29,
				31,
				34,
				30,
				34,
				35,
				32,
				36,
				31,
				31,
				36,
				34,
				37,
				32,
				33,
				36,
				32,
				37,
				33,
				38,
				37,
				38,
				39,
				37,
				34,
				40,
				35,
				34,
				36,
				40,
				35,
				40,
				41,
				40,
				42,
				41,
				43,
				36,
				37,
				36,
				43,
				40,
				37,
				39,
				43,
				40,
				43,
				42,
				39,
				44,
				43,
				43,
				44,
				42
			}
		},
		bake = {
			mode = "uv",
			material = "zarev/za0556/ew0556_sign__trail_59491566",
			blend = "translucent",
			alpharef = nil,
			grid = {8, 4},
			cell = {128, 128},
			frames = 32,
			variants = 1,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = nil,
			uv_range = {0.0, 0.0, 1.0, 1.0},
			empty = {{0, 0}, {1, 0}, {2, 0}, {22, 0}, {23, 0}, {24, 0}, {25, 0}, {26, 0}, {27, 0}, {28, 0}, {29, 0}, {30, 0}, {31, 0}},
			notes = "Couleur affichée = tonemapping du jeu (ACES + courbe Cg + sRGB + saturation 1,1, NOTES_render.md §6) appliqué par particule (APPROCHÉ : le jeu l'applique à l'image finale) ; translucide (premult) : RGB prémultiplié = tonemap de la sortie prémultipliée du FS moins TM(0), borné [0, 1] ; alpha du FS ; mélange ONE, ONE_MINUS_SRC_ALPHA au runtime. Sans fondu d'émetteur (EmtDynamic[3] = 1) ni couleur de set : le runtime multiplie par $color/alpha.",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 70.0,
			premult = true,
			vtf_bytes = 699248
		},
		vsFile = "lua/zarev/vs/za0556/ew0556_sign__trail.lua"
	}
end

return {
	key = "za0556",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_ready_foot_tp14_01 = {"main", "uni", "light", "uni_Copy1"},
		ew0556_bullet = {"pillar", "rock", "glow", "debris", "snow_muzzle", "rock_muzzle"},
		ew0556_end = {"ice_1", "ice_2", "ice_3"},
		ew0556_impact = {"glow", "tubu_col", "shock01", "tubu"},
		ew0556_sign = {"rock", "pillar", "rock_child_01", "rock_child_02", "rock_child_03", "rock_child_04"}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0556",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0556ew0556.trtml/2e684884f50be7b4.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 32,
			end_s = 2.6833,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 20,
				attackLoopFrame = 30,
				impactMotionSpeed = 1.0,
				spawnOrigin = 1,
				spawnLocator = "eff_center01",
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
					seconds = 0.9833,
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
					cmd = "Title/Character/WazaChargeFrame",
					frame = 9,
					s = 0.3,
					end_frame = 10,
					args = {
						AwaitableSecond = 30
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
					end_frame = 20,
					args = {}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 0,
					s = 0.0,
					end_frame = 7,
					args = {
						Color = {0.0, 0.619, 1.0},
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
					s = 0.65,
					end_frame = 11,
					args = {
						Color = {0.0, 0.619, 1.0},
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
					template = "world/ik_obj_template/effect/battle/cmn/ready/cmn_ready_foot_tp14_01_/cmn_ready_foot_tp14_01.trsot",
					ptcl = "ik_effect/data/battle/cmn/ready/cmn_ready_foot_tp14_01.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnreadycmn_ready_foot_tp16_00.ptcl/4c55ac947190795b.bin",
					eset = {"cmn_ready_foot_tp14_01"},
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
					audio = {"START_EW_CMN_READY_14", "STOP_EW_CMN_READY_14"},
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
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 1.3,
					bullet_id = 358,
					from_node = "eff_rangeattack02",
					offset = {0.0, 0.0, 0.0},
					toward_target = true,
					count = 1,
					velocity = 0,
					max_distance = 0,
					max_flight_s = nil,
					homing = {
						type = 0,
						power = 0
					},
					move_type = 0,
					hit_radius = 0,
					correct_attacker_size = true,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/ew05/ew0556_bullet_/ew0556_bullet.trsot",
					visual = {
						{
							object = "bullet",
							ptcl = "ik_effect/data/battle/ew05/ew0556/ew0556_sign.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0556ew0556.trtml/d5aba3b7f8c0d498.bin",
							eset = {"ew0556_sign"},
							natural_vfx_frames = nil,
							audio = {"PLAY_EW0556_01"},
							template_srt = {
								scale = {1.0, 1.0, 1.0},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, 0.0, 0.0}
							}
						}
					},
					impact = {},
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
					flight_s_at = nil,
					child = {
						bullet_id = 1699,
						interval = 0.3,
						immediately = false,
						velocity = 20.0,
						max_distance = 7.0,
						move_type = 0,
						homing = {
							type = 0,
							power = 0
						},
						hit_radius = 1.0,
						correct_attacker_size = true,
						destroy_type = 1,
						life_time = 1.0,
						template = "world/ik_obj_template/effect/battle/ew05/ew0556_2_bullet_/ew0556_2_bullet.trsot",
						visual = {
							{
								object = "bullet",
								ptcl = "ik_effect/data/battle/ew05/ew0556/ew0556_bullet.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0556ew0556.trtml/ff8ae51fda1f2edb.bin",
								eset = {"ew0556_bullet"},
								natural_vfx_frames = nil,
								audio = nil,
								template_srt = {
									scale = {1.5, 1.5, 1.5},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, 0.0}
								}
							},
							{
								object = "end",
								ptcl = "ik_effect/data/battle/ew05/ew0556/ew0556_end.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0556ew0556.trtml/77447303b499ae58.bin",
								eset = {"ew0556_end"},
								natural_vfx_frames = 81,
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
								ptcl = "ik_effect/data/battle/ew05/ew0556/ew0556_impact.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0556ew0556.trtml/4a98ed2976fd02d1.bin",
								eset = {"ew0556_impact"},
								natural_vfx_frames = 141,
								emit_point = 2,
								emit_direction = 3,
								multiple = 0,
								template_srt = {
									scale = {1.0, 1.0, 1.0},
									rotate = {0.0, 0.0, 0.0},
									translate = {0.0, 0.0, -0.75}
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
						fall = 0.0
					},
					life_time = 0.4,
					hit_height = 0,
					hit_shape_type = 0,
					correct_bullet_dir = 2,
					shoot_angle_limit = 360.0,
					fall = 7.0
				}
			}
		}
	end,
	children = {
		ew0556_bullet = {
			pillar = {"smoke", "snow"}
		},
		ew0556_sign = {
			rock = {"smoke00", "snow00", "snow01", "rock01", "trail"}
		}
	},
	scale = nil
}

