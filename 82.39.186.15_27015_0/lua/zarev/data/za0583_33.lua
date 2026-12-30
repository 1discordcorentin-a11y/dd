-- oink.industries
-- lua source: lua/zarev/data/za0583.lua
local E = ...
E["ew0583_warp_main__rock"] = function()
	return {
		name = "rock",
		eset = "ew0583_warp_main",
		F = {
			Emission = {
				IsOneTime = 1,
				IsWorldGravity = 1,
				IsEmitDistEnabled = 0,
				IsWorldOrientedVelocity = 0,
				Start = 18,
				Timing = 0,
				Duration = 4,
				Rate = 10.0,
				RateRandom = 0,
				Interval = 0,
				IntervalRandom = 0,
				PositionRandom = 0.2,
				GravityScale = 0.0025,
				GravityDirX = 0.0,
				GravityDirY = -1.0,
				GravityDirZ = 0.0,
				EmitterDistUnit = 0.4,
				EmitterDistMin = 0.0,
				EmitterDistMax = 1.0,
				EmitterDistMarg = 0.0,
				EmitterDistParticlesMax = 30
			},
			EmitterInfo = {
				IsParticleDraw = 1,
				SortType = 2,
				CalcType = 1,
				FollowType = 1,
				IsFadeEmit = 1,
				IsFadeAlphaFade = 0,
				IsScaleFade = 0,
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
				AlphaFadeTime = 10,
				FadeInTime = 10,
				TransX = 0.0,
				TransY = -0.1,
				TransZ = -0.3,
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
				BillboardType = 6,
				RotType = 4,
				OffsetType = 0,
				RotRevRandX = 0,
				RotRevRandY = 0,
				RotRevRandZ = 0,
				IsRotateX = 0,
				IsRotateY = 0,
				IsRotateZ = 1,
				PrimitiveScaleType = 0,
				IsTextureCommonRandom = 0,
				ConnectPtclScaleAndZOffset = 0,
				EnableAvoidZFighting = 0,
				Reserved0 = 0,
				Life = 45,
				LifeRandom = 30,
				MomentumRandom = 0.0,
				PrimitiveVertexInfoFlags = 27,
				PrimitiveID = 2819078161,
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
				VolumeType = 1,
				SweepStartRandom = 0,
				ArcType = 0,
				IsVolumeLatitudeEnabled = 0,
				VolumeTblIndex = 0,
				VolumeTblIndex64 = 4,
				VolumeLatitudeDir = 2,
				IsGpuEmitter = 1,
				SweepLongitude = 3.839724,
				SweepLatitude = 3.141593,
				SweepStart = 3.141593,
				VolumeSurfacePosRand = 0.0,
				CaliberRatio = 1.0,
				LineCenter = 0.0,
				LineLength = 2.0,
				VolumeRadiusX = 1.0,
				VolumeRadiusY = 1.0,
				VolumeRadiusZ = 1.0,
				VolumeFormScaleX = 1.0,
				VolumeFormScaleY = 1.0,
				VolumeFormScaleZ = 1.0,
				PrimEmitType = 1,
				PrimitiveIndex = 18446744073709551615,
				NumDivideCircle = 3,
				NumDivideCircleRandom = 0,
				NumDivideLine = 2,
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
				AllDirection = 0.02,
				DesignatedDirScale = 0.11,
				DesignatedDirX = 0.0,
				DesignatedDirY = 1.0,
				DesignatedDirZ = -0.8,
				DiffusionDirAngle = 10.0,
				XZDiffusion = 0.015,
				DiffusionX = 0.0,
				DiffusionY = 0.02,
				DiffusionZ = 0.0,
				VelRandom = 60.0,
				EmVelInherit = 0.0
			},
			ParticleScale = {
				ScaleX = 0.11,
				ScaleY = 0.11,
				ScaleZ = 0.11,
				ScaleRandomX = 70.0,
				ScaleRandomY = 70.0,
				ScaleRandomZ = 70.0,
				EnableScalingByCameraDistNear = 1,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 1,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 0.5,
				ScaleMax = 100.0
			},
			EmitterStatic = {
				AirRes = 0.98
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{2.7495244666094376e+26, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0842033357082408e-19, 7.346839692639297e-40, 0.0, 0.0},
			{2.802596928649634e-45, 1.401298464324817e-45, 0.0, 1.401298464324817e-45},
			{5.605193857299268e-45, 1.401298464324817e-45, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, -1.0, 0.0, 0.0024999999441206455},
			{0.9800000190734863, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 20.0, 20.0},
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
			{1.0, 2.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.190476194024086, 0.1869530975818634, 0.1783825010061264, 0.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 0.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 2.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 3.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 4.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 5.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 6.0},
			{0.07142859697341919, 0.06027374044060707, 0.04251702129840851, 7.0},
			{1.0, 1.0, 1.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 1.0, 1.0, 2.0},
			{1.0, 1.0, 1.0, 3.0},
			{1.0, 1.0, 1.0, 4.0},
			{1.0, 1.0, 1.0, 5.0},
			{1.0, 1.0, 1.0, 6.0},
			{1.0, 1.0, 1.0, 7.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 1.0, 1.0, 0.0},
			{0.0, 1.0, 1.0, 1.0},
			{0.0, 1.0, 1.0, 2.0},
			{0.0, 1.0, 1.0, 3.0},
			{0.0, 1.0, 1.0, 4.0},
			{0.0, 1.0, 1.0, 5.0},
			{0.0, 1.0, 1.0, 6.0},
			{0.0, 1.0, 1.0, 7.0},
			{0.0, 0.5, 0.0, 1.0},
			{0.5, 1.0, 80.0, 100.0},
			{1.0, 0.0, 0.5, 0.0},
			{0.30000001192092896, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.9943699836730957, 0.9943699836730957, 0.9943699836730957, 0.12999999523162842},
			{0.9943699836730957, 0.9943699836730957, 0.9943699836730957, 0.3100000023841858},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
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
			{0.0, 0.0, 0.1745329201221466, 0.9950000047683716},
			{0.0, 0.0, 0.0872664600610733, 0.0},
			{0.5, 100.0, 0.0, 0.0}
		},
		staticInt = {
			{0, 0, 0, 0},
			{1801678706, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{536870921, 524288, 0, 0},
			{2, 1, 0, 1},
			{4, 1, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, -1082130432, 0, 992204554},
			{1065017672, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1101004800, 1101004800},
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
			{1065353216, 1073741824, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 0, 0, 0},
			{1044581425, 1044344994, 1043769831, 0},
			{1032997160, 1031201177, 1026434644, 0},
			{1032997160, 1031201177, 1026434644, 1073741824},
			{1032997160, 1031201177, 1026434644, 1077936128},
			{1032997160, 1031201177, 1026434644, 1082130432},
			{1032997160, 1031201177, 1026434644, 1084227584},
			{1032997160, 1031201177, 1026434644, 1086324736},
			{1032997160, 1031201177, 1026434644, 1088421888},
			{1065353216, 1065353216, 1065353216, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 1065353216, 1065353216, 1073741824},
			{1065353216, 1065353216, 1065353216, 1077936128},
			{1065353216, 1065353216, 1065353216, 1082130432},
			{1065353216, 1065353216, 1065353216, 1084227584},
			{1065353216, 1065353216, 1065353216, 1086324736},
			{1065353216, 1065353216, 1065353216, 1088421888},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 1065353216, 1065353216, 0},
			{0, 1065353216, 1065353216, 1065353216},
			{0, 1065353216, 1065353216, 1073741824},
			{0, 1065353216, 1065353216, 1077936128},
			{0, 1065353216, 1065353216, 1082130432},
			{0, 1065353216, 1065353216, 1084227584},
			{0, 1065353216, 1065353216, 1086324736},
			{0, 1065353216, 1065353216, 1088421888},
			{0, 1056964608, 0, 1065353216},
			{1056964608, 1065353216, 1117782016, 1120403456},
			{1065353216, 0, 1056964608, 0},
			{1050253722, 0, 0, 0},
			{0, 0, 0, 0},
			{1065258760, 1065258760, 1065258760, 1040522936},
			{1065258760, 1065258760, 1065258760, 1050589266},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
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
			{0, 0, 1043511490, 1065269330},
			{0, 0, 1035122882, 0},
			{1056964608, 1120403456, 0, 0}
		},
		geo = {
			verts = {
				{
					pos = {-0.295898, -0.437744, -0.074158},
					uv = {0.736294, 0.25832},
					nrm = {0.21135, -0.972603, 0.091977}
				},
				{
					pos = {-0.082764, -0.42627, -0.233276},
					uv = {0.826886, 0.137072},
					nrm = {0.21135, -0.972603, 0.091977}
				},
				{
					pos = {-0.099304, -0.405273, 0.027817},
					uv = {0.677852, 0.145266},
					nrm = {0.21135, -0.972603, 0.091977}
				},
				{
					pos = {0.099487, -0.352295, -0.079102},
					uv = {0.736675, 0.027268},
					nrm = {0.21135, -0.972603, 0.091977}
				},
				{
					pos = {0.07196, -0.263672, 0.212646},
					uv = {0.835706, 0.612757},
					nrm = {0.489237, -0.819961, 0.295499}
				},
				{
					pos = {-0.099304, -0.405273, 0.027817},
					uv = {0.863798, 0.774685},
					nrm = {0.489237, -0.819961, 0.295499}
				},
				{
					pos = {0.136475, -0.275146, -0.000972},
					uv = {0.956619, 0.651804},
					nrm = {0.489237, -0.819961, 0.295499}
				},
				{
					pos = {0.099487, -0.352295, -0.079102},
					uv = {0.980468, 0.713252},
					nrm = {0.489237, -0.819961, 0.295499}
				},
				{
					pos = {0.291992, -0.131226, -0.086914},
					uv = {0.859998, 0.367224},
					nrm = {0.990215, -0.144814, -0.019569}
				},
				{
					pos = {0.313965, 0.039673, -0.239014},
					uv = {0.932143, 0.258198},
					nrm = {0.996086, 0.088063, -0.013699}
				},
				{
					pos = {0.319336, 0.032043, 0.105957},
					uv = {0.738308, 0.289143},
					nrm = {1.0, 0.009785, -0.015656}
				},
				{
					pos = {0.275879, 0.211304, -0.202271},
					uv = {0.898116, 0.161929},
					nrm = {0.976517, 0.219178, -0.009785}
				},
				{
					pos = {-0.317383, -0.345459, 0.113037},
					uv = {0.506554, 0.401541},
					nrm = {0.015656, -0.800391, 0.598826}
				},
				{
					pos = {-0.295898, -0.437744, -0.074158},
					uv = {0.528389, 0.518853},
					nrm = {0.015656, -0.800391, 0.598826}
				},
				{
					pos = {-0.099304, -0.405273, 0.027817},
					uv = {0.635203, 0.449653},
					nrm = {0.0, -0.772994, 0.636008}
				},
				{
					pos = {-0.1875, -0.129272, 0.335938},
					uv = {0.56553, 0.219409},
					nrm = {-0.017613, -0.735812, 0.675147}
				},
				{
					pos = {0.07196, -0.263672, 0.212646},
					uv = {0.72163, 0.309865},
					nrm = {-0.031311, -0.708415, 0.704501}
				},
				{
					pos = {0.008003, -0.10675, 0.33252},
					uv = {0.675959, 0.201022},
					nrm = {-0.031311, -0.708415, 0.704501}
				},
				{
					pos = {-0.266357, 0.28418, 0.136597},
					uv = {0.658976, 0.154284},
					nrm = {0.168297, 0.469667, 0.866928}
				},
				{
					pos = {0.008003, -0.10675, 0.33252},
					uv = {0.365484, 0.15671},
					nrm = {0.144814, 0.475538, 0.866928}
				},
				{
					pos = {0.166748, -0.000736, 0.258301},
					uv = {0.380117, 0.272206},
					nrm = {0.078278, 0.489237, 0.868885}
				},
				{
					pos = {-0.271973, 0.02858, 0.331787},
					uv = {0.507668, 0.051575},
					nrm = {0.219178, 0.457926, 0.861057}
				},
				{
					pos = {-0.1875, -0.129272, 0.335938},
					uv = {0.405844, 0.052293},
					nrm = {0.219178, 0.457926, 0.861057}
				},
				{
					pos = {0.12085, 0.339844, -0.187134},
					uv = {0.337224, 0.357321},
					nrm = {0.291585, 0.786693, 0.545988}
				},
				{
					pos = {0.319336, 0.032043, 0.105957},
					uv = {0.10396, 0.486885},
					nrm = {0.410959, 0.753425, 0.51272}
				},
				{
					pos = {0.275879, 0.211304, -0.202271},
					uv = {0.307378, 0.468254},
					nrm = {0.622309, 0.712329, 0.324853}
				},
				{
					pos = {0.166748, -0.000736, 0.258301},
					uv = {0.019532, 0.395926},
					nrm = {0.344423, 0.780822, 0.520548}
				},
				{
					pos = {-0.118713, 0.396973, -0.183472},
					uv = {0.349523, 0.217777},
					nrm = {0.318982, 0.798434, 0.51272}
				},
				{
					pos = {-0.297852, 0.341797, 0.061127},
					uv = {0.21297, 0.107897},
					nrm = {0.389432, 0.796477, 0.46184}
				},
				{
					pos = {-0.266357, 0.28418, 0.136597},
					uv = {0.159411, 0.127398},
					nrm = {0.403131, 0.800391, 0.444227}
				},
				{
					pos = {0.099487, -0.352295, -0.079102},
					uv = {0.86424, 0.520485},
					nrm = {0.540117, -0.831703, 0.131115}
				},
				{
					pos = {-0.082764, -0.42627, -0.233276},
					uv = {0.889128, 0.376486},
					nrm = {0.475538, -0.872798, 0.103718}
				},
				{
					pos = {0.092102, -0.377197, -0.252441},
					uv = {0.810727, 0.442374},
					nrm = {0.58317, -0.812133, 0.023483}
				},
				{
					pos = {0.174561, -0.272461, -0.120117},
					uv = {0.79762, 0.540291},
					nrm = {0.714286, -0.69863, 0.027397}
				},
				{
					pos = {0.136475, -0.275146, -0.000972},
					uv = {0.85449, 0.585138},
					nrm = {0.745597, -0.626223, 0.225049}
				},
				{
					pos = {0.174316, -0.224243, -0.286133},
					uv = {0.717388, 0.471366},
					nrm = {0.837573, -0.481409, -0.254403}
				},
				{
					pos = {0.214111, -0.203247, -0.043945},
					uv = {0.790799, 0.602136},
					nrm = {0.741683, -0.643836, 0.187867}
				},
				{
					pos = {0.249634, -0.192505, -0.161133},
					uv = {0.734569, 0.55874},
					nrm = {0.847358, -0.499022, -0.18591}
				},
				{
					pos = {0.21936, -0.096863, -0.368408},
					uv = {0.627634, 0.48452},
					nrm = {0.863014, -0.401174, -0.311155}
				},
				{
					pos = {0.291992, -0.131226, -0.086914},
					uv = {0.727382, 0.618433},
					nrm = {0.870841, -0.485323, -0.076321}
				},
				{
					pos = {0.313965, 0.039673, -0.239014},
					uv = {0.597238, 0.601572},
					nrm = {0.868885, -0.391389, -0.30137}
				},
				{
					pos = {0.092102, -0.377197, -0.252441},
					uv = {0.182086, 0.924605},
					nrm = {0.058708, -0.299413, -0.953033}
				},
				{
					pos = {0.073914, -0.364746, -0.257568},
					uv = {0.182086, 0.924605},
					nrm = {-0.072407, -0.109589, -0.992172}
				},
				{
					pos = {0.174316, -0.224243, -0.286133},
					uv = {0.110124, 0.840558},
					nrm = {0.088063, -0.258317, -0.962818}
				},
				{
					pos = {-0.082764, -0.42627, -0.233276},
					uv = {0.276051, 0.966659},
					nrm = {-0.227006, -0.524462, -0.819961}
				},
				{
					pos = {0.15332, -0.217163, -0.289795},
					uv = {0.110124, 0.840558},
					nrm = {-0.23092, -0.181996, -0.956947}
				},
				{
					pos = {-0.094849, -0.412109, -0.238892},
					uv = {0.276051, 0.966659},
					nrm = {-0.473581, -0.103718, -0.874755}
				},
				{
					pos = {-0.295898, -0.437744, -0.074158},
					uv = {0.414557, 0.980468},
					nrm = {-0.786693, -0.514677, -0.340509}
				},
				{
					pos = {-0.104309, -0.214966, -0.262207},
					uv = {0.253727, 0.834791},
					nrm = {-0.332681, -0.068493, -0.941292}
				},
				{
					pos = {-0.123962, -0.122742, -0.244751},
					uv = {0.294652, 0.780041},
					nrm = {-0.479452, -0.082192, -0.872798}
				},
				{
					pos = {-0.300537, -0.42334, -0.085388},
					uv = {0.414557, 0.980468},
					nrm = {-0.835616, 0.050881, -0.545988}
				},
				{
					pos = {-0.04953, 0.027954, -0.276123},
					uv = {0.241886, 0.703471},
					nrm = {-0.483366, -0.064579, -0.872798}
				},
				{
					pos = {-0.198486, -0.122131, -0.1427},
					uv = {0.365255, 0.798383},
					nrm = {-0.827789, 0.103718, -0.551859}
				},
				{
					pos = {-0.321045, -0.334229, 0.095276},
					uv = {0.521233, 0.929397},
					nrm = {-0.988258, 0.086106, -0.125245}
				},
				{
					pos = {-0.317383, -0.345459, 0.113037},
					uv = {0.521233, 0.929397},
					nrm = {-0.958904, 0.091977, 0.266145}
				},
				{
					pos = {-0.275879, -0.12915, -0.006901},
					uv = {0.457984, 0.805615},
					nrm = {-0.911937, 0.125245, -0.389432}
				},
				{
					pos = {-0.195923, -0.125488, 0.310547},
					uv = {0.67805, 0.810468},
					nrm = {-0.767123, -0.242661, 0.594912}
				},
				{
					pos = {-0.1875, -0.129272, 0.335938},
					uv = {0.67805, 0.810468},
					nrm = {-0.947162, -0.131115, 0.291585}
				},
				{
					pos = {-0.271973, 0.02858, 0.331787},
					uv = {0.649683, 0.709651},
					nrm = {-0.962818, -0.16047, 0.217221}
				},
				{
					pos = {-0.277344, 0.026779, 0.306396},
					uv = {0.649683, 0.709651},
					nrm = {-0.978474, -0.003914, 0.205479}
				},
				{
					pos = {-0.266357, 0.28418, 0.136597},
					uv = {0.535119, 0.560433},
					nrm = {-0.966732, 0.131115, 0.217221}
				},
				{
					pos = {-0.285645, 0.139526, 0.072144},
					uv = {0.506874, 0.641154},
					nrm = {-0.986301, 0.039139, -0.158513}
				},
				{
					pos = {-0.271973, 0.273438, 0.118042},
					uv = {0.535119, 0.560433},
					nrm = {-0.984344, 0.056751, 0.166341}
				},
				{
					pos = {-0.297852, 0.341797, 0.061127},
					uv = {0.491752, 0.522881},
					nrm = {-0.874755, 0.46771, -0.125245}
				},
				{
					pos = {-0.237183, 0.119629, -0.013756},
					uv = {0.447196, 0.652827},
					nrm = {-0.866928, 0.058708, -0.493151}
				},
				{
					pos = {-0.30249, 0.329102, 0.045135},
					uv = {0.492805, 0.523095},
					nrm = {-0.937378, 0.076321, -0.342466}
				},
				{
					pos = {-0.118713, 0.396973, -0.183472},
					uv = {0.309789, 0.48838},
					nrm = {-0.328767, 0.606654, -0.72407}
				},
				{
					pos = {-0.172852, 0.203247, -0.092712},
					uv = {0.385, 0.60145},
					nrm = {-0.863014, 0.076321, -0.499022}
				},
				{
					pos = {-0.089172, 0.24231, -0.25708},
					uv = {0.270848, 0.576501},
					nrm = {-0.636008, 0.027397, -0.771037}
				},
				{
					pos = {-0.13501, 0.281006, -0.144287},
					uv = {0.344091, 0.55523},
					nrm = {-0.870841, 0.019569, -0.491194}
				},
				{
					pos = {-0.129517, 0.38208, -0.190918},
					uv = {0.309789, 0.48838},
					nrm = {-0.682975, 0.30137, -0.665362}
				},
				{
					pos = {0.101685, 0.327148, -0.194458},
					uv = {0.151034, 0.501869},
					nrm = {0.320939, 0.430528, -0.843444}
				},
				{
					pos = {0.12085, 0.339844, -0.187134},
					uv = {0.151034, 0.501869},
					nrm = {0.135029, 0.332681, -0.933464}
				},
				{
					pos = {-0.077576, 0.323975, -0.27124},
					uv = {0.262699, 0.532479},
					nrm = {-0.103718, 0.362035, -0.925636}
				},
				{
					pos = {0.251221, 0.203003, -0.208984},
					uv = {0.050568, 0.576532},
					nrm = {0.34638, 0.37182, -0.861057}
				},
				{
					pos = {0.275879, 0.211304, -0.202271},
					uv = {0.050568, 0.576532},
					nrm = {0.170254, 0.268102, -0.947162}
				},
				{
					pos = {0.313965, 0.039673, -0.239014},
					uv = {0.019532, 0.676875},
					nrm = {0.156556, 0.39726, -0.90411}
				},
				{
					pos = {0.196655, -0.094299, -0.369385},
					uv = {0.07628, 0.767224},
					nrm = {-0.09589, 0.027397, -0.994129}
				},
				{
					pos = {0.174316, -0.224243, -0.286133},
					uv = {0.110124, 0.840558},
					nrm = {-0.02544, -0.536204, -0.843444}
				},
				{
					pos = {0.21936, -0.096863, -0.368408},
					uv = {0.070726, 0.767086},
					nrm = {0.07045, 0.262231, -0.962818}
				},
				{
					pos = {0.287842, 0.037476, -0.244507},
					uv = {0.019532, 0.676875},
					nrm = {0.340509, 0.401174, -0.849315}
				},
				{
					pos = {0.319336, 0.032043, 0.105957},
					uv = {0.815991, 0.766995},
					nrm = {0.757339, -0.520548, 0.395303}
				},
				{
					pos = {0.195679, -0.115845, 0.159302},
					uv = {0.776333, 0.873686},
					nrm = {0.729941, -0.481409, 0.485323}
				},
				{
					pos = {0.291992, -0.131226, -0.086914},
					uv = {0.926406, 0.860166},
					nrm = {0.763209, -0.553816, 0.332681}
				},
				{
					pos = {0.166748, -0.000736, 0.258301},
					uv = {0.704997, 0.822202},
					nrm = {0.643836, -0.350294, 0.681018}
				},
				{
					pos = {0.214111, -0.203247, -0.043945},
					uv = {0.895003, 0.917037},
					nrm = {0.765166, -0.563601, 0.315068}
				},
				{
					pos = {0.008003, -0.10675, 0.33252},
					uv = {0.637537, 0.916976},
					nrm = {0.626223, -0.34638, 0.696673}
				},
				{
					pos = {0.136475, -0.275146, -0.000972},
					uv = {0.863676, 0.973922},
					nrm = {0.765166, -0.575342, 0.289628}
				},
				{
					pos = {0.07196, -0.263672, 0.212646},
					uv = {0.736904, 0.980468},
					nrm = {0.708415, -0.46184, 0.53229}
				}
			},
			idx = {
				0,
				1,
				2,
				1,
				3,
				2,
				4,
				5,
				6,
				5,
				7,
				6,
				8,
				9,
				10,
				10,
				9,
				11,
				12,
				13,
				14,
				15,
				12,
				14,
				15,
				14,
				16,
				17,
				15,
				16,
				18,
				19,
				20,
				19,
				18,
				21,
				22,
				19,
				21,
				23,
				24,
				25,
				23,
				26,
				24,
				27,
				26,
				23,
				27,
				28,
				26,
				26,
				28,
				29,
				30,
				31,
				32,
				33,
				30,
				32,
				34,
				30,
				33,
				33,
				32,
				35,
				36,
				34,
				33,
				37,
				33,
				35,
				36,
				33,
				37,
				37,
				35,
				38,
				39,
				36,
				37,
				40,
				37,
				38,
				40,
				39,
				37,
				41,
				42,
				43,
				41,
				44,
				42,
				42,
				45,
				43,
				44,
				46,
				42,
				44,
				47,
				46,
				45,
				42,
				48,
				48,
				42,
				46,
				49,
				45,
				48,
				47,
				50,
				46,
				45,
				49,
				51,
				46,
				52,
				48,
				48,
				52,
				49,
				46,
				50,
				52,
				51,
				49,
				52,
				53,
				50,
				47,
				54,
				53,
				47,
				52,
				50,
				55,
				50,
				53,
				55,
				56,
				53,
				54,
				57,
				56,
				54,
				57,
				58,
				56,
				58,
				59,
				56,
				56,
				59,
				53,
				58,
				60,
				59,
				53,
				61,
				55,
				53,
				59,
				61,
				60,
				62,
				59,
				59,
				62,
				61,
				60,
				63,
				62,
				61,
				64,
				55,
				55,
				64,
				52,
				62,
				65,
				61,
				63,
				65,
				62,
				64,
				61,
				65,
				63,
				66,
				65,
				64,
				67,
				52,
				67,
				64,
				65,
				52,
				67,
				68,
				68,
				51,
				52,
				65,
				69,
				67,
				67,
				69,
				68,
				66,
				70,
				65,
				70,
				69,
				65,
				71,
				70,
				66,
				72,
				71,
				66,
				69,
				70,
				73,
				71,
				73,
				70,
				68,
				69,
				73,
				74,
				71,
				72,
				75,
				74,
				72,
				75,
				76,
				74,
				71,
				77,
				73,
				73,
				77,
				68,
				71,
				74,
				77,
				77,
				51,
				68,
				77,
				45,
				51,
				78,
				45,
				77,
				79,
				78,
				77,
				74,
				80,
				77,
				79,
				77,
				80,
				76,
				80,
				74,
				76,
				79,
				80,
				81,
				82,
				83,
				84,
				82,
				81,
				82,
				85,
				83,
				82,
				84,
				86,
				85,
				82,
				87,
				88,
				82,
				86,
				82,
				88,
				87
			}
		},
		bake = {
			mode = "uv",
			material = "zarev/za0583/ew0583_warp_main__rock_04956841",
			blend = "alphatest",
			alpharef = 0.5,
			grid = {1, 1},
			cell = {32, 32},
			frames = 1,
			variants = 1,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = nil,
			uv_range = {0.019532, 0.027268, 0.980468, 0.980468},
			empty = {},
			notes = "Allègement mesuré : 32 -> 1 frames, cellule 128 -> 32 px (écart visible <= 3/255 sur les pixels couverts). Découpe : RGBA droit (Custom2.y = 0 supposé), alpha = alpha du FS avant le test. Couleur affichée = tonemapping du jeu (ACES + courbe Cg + sRGB + saturation 1,1, NOTES_render.md §6) appliqué par particule (APPROCHÉ : le jeu l'applique à l'image finale). Sans fondu d'émetteur (EmtDynamic[3] = 1) ni couleur de set : le runtime multiplie par $color/alpha.",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 45.0,
			vtf_bytes = 1616
		},
		vsFile = "lua/zarev/vs/za0583/ew0583_warp_main__rock.lua"
	}
end

return {
	key = "za0583",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_ready_foot_tp17_01 = {"main", "uni_Copy1", "light"},
		cmn_warp_charge = {"foot_smoke01_Copy1", "foot_smoke02_Copy1"},
		ew0583_bullet_up = {
			"smoke_tex_last",
			"smoke_tex",
			"smoke_tex_out",
			"smoke_deka_parts",
			"smoke_deka_parts_big",
			"smoke_deka_center",
			"smoke_deka",
			"smoke_deka_out",
			"smoke_chibi",
			"star_mi",
			"star_sen",
			"fireball_stripe_top_Copy1"
		},
		ew0583_warp_body = {"line_random", "line_main", "line_main_Copy1"},
		ew0583_warp_main = {
			"C_shockwave01",
			"C_shockwave02",
			"sand01",
			"sand02",
			"firesmoke_Copy1",
			"durt",
			"foot_smoke03_Copy1",
			"foot_smoke04_Copy1",
			"C_shock_main01",
			"C_shock_main02",
			"rock"
		}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0583",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0583ew0583.trtml/c72ab0f573b32164.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 32,
			end_s = 2.35,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 20,
				attackLoopFrame = 20,
				impactMotionSpeed = 1.0,
				spawnOrigin = 2,
				spawnLocator = "origin",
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
						VirtualAnimationID = 46,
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
					end_frame = 20,
					args = {}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 0,
					s = 0.0,
					end_frame = 7,
					args = {
						Color = {0.7, 0.1, 0.3},
						Alpha = 0.4,
						RimPower = 5.0,
						Intensity = 15.0,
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
						Color = {0.7, 0.1, 0.3},
						Alpha = 0.4,
						RimPower = 5.0,
						Intensity = 15.0,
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
					cmd = "Title/AI/AddTag",
					frame = 10,
					s = 0.65,
					end_frame = 32,
					args = {
						TagName = "Armor_NoKnockback",
						DurationActionType = 0,
						EndActionType = 0
					}
				},
				{
					cmd = "Title/AI/AddTag",
					frame = 10,
					s = 0.65,
					end_frame = 32,
					args = {
						TagName = "DisableSRTSync",
						DurationActionType = 0,
						EndActionType = 0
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
					template = "world/ik_obj_template/effect/battle/cmn/ready/cmn_ready_foot_tp17_01_/cmn_ready_foot_tp17_01.trsot",
					ptcl = "ik_effect/data/battle/cmn/ready/cmn_ready_foot_tp17_01.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnreadycmn_ready_foot_tp16_00.ptcl/e3cc66b7e4bc0cde.bin",
					eset = {"cmn_ready_foot_tp17_01"},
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
					audio = {"START_EW_CMN_READY_17", "STOP_EW_CMN_READY_17"},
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
					object = "cmn_warp_charge",
					template = "world/ik_obj_template/effect/battle/ew05/ew0583_/ew0583.trsot",
					ptcl = "ik_effect/data/battle/cmn/warp/cmn_warp_charge.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnwarpcmn_warp_body.ptcl/b65a39978bff1d29.bin",
					eset = {"cmn_warp_charge"},
					start_frame = 10,
					start_s = 0.65,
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
					stop_frame = 20,
					stop_s = 1.3,
					stop_type = "fondu",
					natural_vfx_frames = 36,
					natural_end_s = 1.25,
					adjust_scale_from = "ATK",
					attach = {
						mode = "pose unique",
						who = "ATK",
						node = "origin",
						offset = {0.0, 0.0, 0.0},
						raycast = false,
						frame = 10
					},
					orient = {
						toward_target_of = "ATK",
						offset = {0.0, 0.0, 0.0},
						frame = 10
					}
				},
				{
					object = "ew0583_warp_main",
					template = "world/ik_obj_template/effect/battle/ew05/ew0583_/ew0583.trsot",
					ptcl = "ik_effect/data/battle/ew05/ew0583/ew0583_warp_main.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0583ew0583.trtml/1cb53fd34add7e31.bin",
					eset = {"ew0583_warp_main"},
					start_frame = 18,
					start_s = 0.9167,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {},
					stop_frame = nil,
					stop_s = nil,
					stop_type = "fin naturelle",
					natural_vfx_frames = 109,
					natural_end_s = 2.7334,
					adjust_scale_from = "ATK",
					attach = {
						mode = "pose unique",
						who = "ATK",
						node = "origin",
						offset = {0.0, 0.0, 0.0},
						raycast = false,
						frame = 18
					},
					orient = {
						toward_target_of = "ATK",
						offset = {0.0, 0.0, 0.0},
						frame = 18
					}
				},
				{
					object = "ew0583_warp_body",
					template = "world/ik_obj_template/effect/battle/ew05/ew0583_/ew0583.trsot",
					ptcl = "ik_effect/data/battle/ew05/ew0583/ew0583_warp_body.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0583ew0583.trtml/964c0ea2ae693df2.bin",
					eset = {"ew0583_warp_body"},
					start_frame = 19,
					start_s = 0.95,
					emit_args = {
						Link = true,
						ForceCalcFrame = 0
					},
					template_srt = {
						scale = {1.0, 1.0, 1.0},
						rotate = {0.0, 0.0, 0.0},
						translate = {0.0, 0.0, 0.0}
					},
					audio = {"PLAY_EW0583_01"},
					stop_frame = nil,
					stop_s = nil,
					stop_type = "fin naturelle",
					natural_vfx_frames = 36,
					natural_end_s = 1.55,
					adjust_scale_from = "ATK",
					attach = {
						mode = "pose unique",
						who = "ATK",
						node = "eff_front01",
						offset = {0.0, 0.0, 0.5},
						raycast = false,
						frame = 19
					},
					orient = {
						toward_target_of = "ATK",
						offset = {0.0, 0.0, 0.0},
						frame = 19
					}
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 1.3,
					bullet_id = 280,
					from_node = "eff_rangeattack01",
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
					hit_radius = 5.0,
					correct_attacker_size = true,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/cmn/empty_bullet_/empty_bullet.trsot",
					visual = {},
					impact = {
						{
							when = "contact",
							target_tag = nil,
							object = "impact",
							ptcl = "ik_effect/data/battle/ew05/ew0583/ew0583_bullet_up.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew05ew0583ew0583.trtml/4e6dca404807dee3.bin",
							eset = {"ew0583_bullet_up"},
							natural_vfx_frames = 127,
							emit_point = 2,
							emit_direction = 3,
							multiple = 0,
							template_srt = {
								scale = {1.4, 1.4, 1.4},
								rotate = {0.0, 0.0, 0.0},
								translate = {0.0, -0.5, 0.0}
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
					flight_s_at = nil,
					is_self = true,
					life_time = 1.0,
					hit_height = 1.0,
					hit_shape_type = 1,
					correct_bullet_dir = 2,
					shoot_angle_limit = 90.0
				}
			}
		}
	end,
	scale = nil
}

