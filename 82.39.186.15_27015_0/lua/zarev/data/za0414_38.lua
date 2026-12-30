-- oink.industries
-- lua source: lua/zarev/data/za0414.lua
local E = ...
E["ew0414_ready__ground_child_02"] = function()
	return {
		name = "ground_child_02",
		eset = "ew0414_ready",
		F = {
			Emission = {
				IsOneTime = 1,
				IsWorldGravity = 0,
				IsEmitDistEnabled = 0,
				IsWorldOrientedVelocity = 0,
				Start = 0,
				Timing = 0,
				Duration = 1,
				Rate = 3.0,
				RateRandom = 0,
				Interval = 4,
				IntervalRandom = 0,
				PositionRandom = 0.1,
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
				SortType = 2,
				CalcType = 1,
				FollowType = 0,
				IsFadeEmit = 1,
				IsFadeAlphaFade = 1,
				IsScaleFade = 0,
				RandomSeedType = 0,
				IsUpdateMatrixByEmit = 0,
				TestAlways = 0,
				InterpolateEmissionAmount = 0,
				IsAlphaFadeIn = 0,
				IsScaleFadeIn = 1,
				Padding1 = 0,
				Padding2 = 0,
				Padding3 = 0,
				RandomSeed = 1,
				DrawPath = 0,
				AlphaFadeTime = 30,
				FadeInTime = 5,
				TransX = 0.0,
				TransY = -0.2,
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
				BillboardType = 3,
				RotType = 6,
				OffsetType = 0,
				RotRevRandX = 1,
				RotRevRandY = 0,
				RotRevRandZ = 0,
				IsRotateX = 1,
				IsRotateY = 1,
				IsRotateZ = 0,
				PrimitiveScaleType = 0,
				IsTextureCommonRandom = 0,
				ConnectPtclScaleAndZOffset = 0,
				EnableAvoidZFighting = 0,
				Reserved0 = 0,
				Life = 100,
				LifeRandom = 0,
				MomentumRandom = 0.2,
				PrimitiveVertexInfoFlags = 59,
				PrimitiveID = 2415793634,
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
				VolumeType = 3,
				SweepStartRandom = 1,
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
				CaliberRatio = 0.8,
				LineCenter = 0.0,
				LineLength = 1.0,
				VolumeRadiusX = 0.1,
				VolumeRadiusY = 0.1,
				VolumeRadiusZ = 0.1,
				VolumeFormScaleX = 1.0,
				VolumeFormScaleY = 1.0,
				VolumeFormScaleZ = 1.0,
				PrimEmitType = 0,
				PrimitiveIndex = 18446744073709551615,
				NumDivideCircle = 25,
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
				DesignatedDirScale = 0.01,
				DesignatedDirX = 0.0,
				DesignatedDirY = 0.9,
				DesignatedDirZ = 0.0,
				DiffusionDirAngle = 0.0,
				XZDiffusion = 0.0,
				DiffusionX = 0.0,
				DiffusionY = 0.0,
				DiffusionZ = 0.0,
				VelRandom = 30.0,
				EmVelInherit = 0.0
			},
			ParticleScale = {
				ScaleX = 1.0,
				ScaleY = 0.8,
				ScaleZ = 1.0,
				ScaleRandomX = 33.0,
				ScaleRandomY = 50.0,
				ScaleRandomZ = 33.0,
				EnableScalingByCameraDistNear = 0,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 0,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 50.0,
				ScaleMax = 100.0
			},
			EmitterStatic = {
				AirRes = 0.88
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
				DrawPath = 0,
				PreDraw = 0,
				Alpha0EachFrame = 0,
				Alpha1EachFrame = 0,
				EnableEmitterParticle = 0,
				Padding1 = 0,
				Padding2 = 0,
				Padding3 = 0,
				VelocityRate = 1.0,
				ScaleRate = 1.0
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{3.035349864222117e+32, 4.120860650088461e+21, 1.7444107688668058e+22, 4.609127086783295e-39},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.2959605385460502e-19, 1.8367099231598242e-40, 0.0, 0.0},
			{0.0, 2.802596928649634e-45, 0.0, 2.802596928649634e-45},
			{1.401298464324817e-45, 1.401298464324817e-45, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, -1.0, 0.0, 0.0},
			{0.8799999952316284, 0.0, 0.0, 0.0},
			{0.0, 0.10000000149011612, 0.0, 0.0},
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
			{2.0, 1.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.5, 0.5, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 0.0, 0.0, 0.0},
			{0.7936508059501648, 0.7259522080421448, 0.6991686224937439, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 0.3199999928474426},
			{0.0, 0.0, 0.0, 1.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.0, 0.0, 0.0, 8.0},
			{0.2619048058986664, 0.17998790740966797, 0.1475812941789627, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 0.10000000149011612},
			{0.75, 0.75, 0.75, 1.0},
			{0.75, 0.75, 0.75, 3.0},
			{0.75, 0.75, 0.75, 4.0},
			{0.75, 0.75, 0.75, 5.0},
			{0.75, 0.75, 0.75, 6.0},
			{0.75, 0.75, 0.75, 7.0},
			{0.75, 0.75, 0.75, 8.0},
			{0.0, 0.5, 0.0, 1.0},
			{0.5, 1.0, 80.0, 100.0},
			{1.0, 0.0, 0.5, 0.0},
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
			{0.0, 0.0, 0.0, 2.0},
			{0.0, 0.0, 0.0, 3.0},
			{0.0, 0.0, 0.0, 4.0},
			{0.0, 0.0, 0.0, 5.0},
			{0.0, 0.0, 0.0, 6.0},
			{0.0, 0.0, 0.0, 7.0},
			{0.1745329201221466, 0.0, 0.0, 0.0},
			{0.0, 6.2831854820251465, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.9900000095367432},
			{0.0, 0.0, 0.0, 0.0},
			{50.0, 100.0, 0.0, 0.0}
		},
		staticInt = {
			{0, 0, 0, 0},
			{1970238055, 1667196014, 1684826472, 3289183},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{538509313, 131072, 0, 0},
			{0, 2, 0, 2},
			{1, 1, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, -1082130432, 0, 0},
			{1063339950, 0, 0, 0},
			{0, 1036831949, 0, 0},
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
			{1073741824, 1065353216, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{1056964608, 1056964608, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 0, 0, 0},
			{1061891251, 1060755457, 1060306103, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1050924810},
			{0, 0, 0, 1065353216},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{0, 0, 0, 1090519040},
			{1048975459, 1043877568, 1041702797, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1036831949},
			{1061158912, 1061158912, 1061158912, 1065353216},
			{1061158912, 1061158912, 1061158912, 1077936128},
			{1061158912, 1061158912, 1061158912, 1082130432},
			{1061158912, 1061158912, 1061158912, 1084227584},
			{1061158912, 1061158912, 1061158912, 1086324736},
			{1061158912, 1061158912, 1061158912, 1088421888},
			{1061158912, 1061158912, 1061158912, 1090519040},
			{0, 1056964608, 0, 1065353216},
			{1056964608, 1065353216, 1117782016, 1120403456},
			{1065353216, 0, 1056964608, 0},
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
			{0, 0, 0, 1073741824},
			{0, 0, 0, 1077936128},
			{0, 0, 0, 1082130432},
			{0, 0, 0, 1084227584},
			{0, 0, 0, 1086324736},
			{0, 0, 0, 1088421888},
			{1043511490, 0, 0, 0},
			{0, 1086918619, 0, 0},
			{0, 0, 0, 1065185444},
			{0, 0, 0, 0},
			{1112014848, 1120403456, 0, 0}
		},
		parent = "oya_in",
		geo = {
			verts = {
				{
					pos = {-0.079029, -0.279093, 0.299412},
					uv = {1.0, 1.0},
					nrm = {-0.150685, -0.334638, 0.92955}
				},
				{
					pos = {0.060719, -0.346271, 0.297809},
					uv = {1.0, 0.0},
					nrm = {-0.150685, -0.334638, 0.92955}
				},
				{
					pos = {0.09658, -0.110848, 0.388255},
					uv = {0.0, 1.0},
					nrm = {-0.150685, -0.334638, 0.92955}
				},
				{
					pos = {0.111381, 0.177605, -0.375054},
					uv = {1.0, 1.0},
					nrm = {-0.375734, 0.37182, -0.849315}
				},
				{
					pos = {0.007492, -0.083888, -0.439352},
					uv = {1.0, 0.0},
					nrm = {-0.375734, 0.37182, -0.849315}
				},
				{
					pos = {0.074621, 0.174992, -0.355882},
					uv = {0.0, 1.0},
					nrm = {-0.375734, 0.37182, -0.849315}
				},
				{
					pos = {-0.108358, -0.005381, -0.358044},
					uv = {0.0, 0.0},
					nrm = {-0.375734, 0.37182, -0.849315}
				},
				{
					pos = {-0.099065, 0.319466, -0.161672},
					uv = {0.0, 0.0},
					nrm = {-0.573386, 0.436399, -0.692759}
				},
				{
					pos = {0.074621, 0.174992, -0.355882},
					uv = {0.0, 1.0},
					nrm = {-0.573386, 0.436399, -0.692759}
				},
				{
					pos = {-0.141267, 0.057777, -0.251024},
					uv = {1.0, 0.0},
					nrm = {-0.573386, 0.436399, -0.692759}
				},
				{
					pos = {-0.108358, -0.005381, -0.358044},
					uv = {1.0, 1.0},
					nrm = {-0.573386, 0.436399, -0.692759}
				},
				{
					pos = {0.159172, -0.136258, -0.174446},
					uv = {0.0, 1.0},
					nrm = {0.980431, 0.04501, -0.191781}
				},
				{
					pos = {0.197858, 0.145559, -0.114145},
					uv = {1.0, 1.0},
					nrm = {0.949119, -0.311155, -0.062622}
				},
				{
					pos = {0.146324, -0.089118, 0.102626},
					uv = {0.0, 0.0},
					nrm = {0.994129, -0.074364, 0.084149}
				},
				{
					pos = {0.142771, 0.070023, 0.135668},
					uv = {1.0, 0.0},
					nrm = {0.964775, -0.240705, 0.103718}
				},
				{
					pos = {0.230565, -0.529344, -0.058587},
					uv = {1.0, 0.0},
					nrm = {-0.250489, -0.806262, -0.536204}
				},
				{
					pos = {-0.095249, -0.344602, -0.177024},
					uv = {0.0, 0.0},
					nrm = {-0.250489, -0.806262, -0.536204}
				},
				{
					pos = {0.272034, -0.428275, -0.223023},
					uv = {1.0, 1.0},
					nrm = {-0.250489, -0.806262, -0.536204}
				},
				{
					pos = {0.052914, -0.258504, -0.381861},
					uv = {0.0, 1.0},
					nrm = {-0.250489, -0.806262, -0.536204}
				},
				{
					pos = {-0.236053, -0.094546, -0.134506},
					uv = {1.0, 1.0},
					nrm = {-0.95499, -0.2818, -0.086106}
				},
				{
					pos = {-0.185772, -0.305804, -0.002409},
					uv = {1.0, 0.0},
					nrm = {-0.933464, -0.330724, 0.135029}
				},
				{
					pos = {-0.310252, 0.086028, 0.096256},
					uv = {0.0, 1.0},
					nrm = {-0.949119, -0.313112, 0.046967}
				},
				{
					pos = {-0.135395, -0.311038, 0.169025},
					uv = {0.0, 0.0},
					nrm = {-0.902153, -0.350294, 0.254403}
				},
				{
					pos = {0.287794, 0.331643, 0.139149},
					uv = {0.0, 1.0},
					nrm = {0.720157, -0.187867, 0.667319}
				},
				{
					pos = {0.168132, 0.310439, 0.262129},
					uv = {1.0, 1.0},
					nrm = {0.819961, -0.150685, 0.551859}
				},
				{
					pos = {0.171248, 0.162792, 0.217098},
					uv = {0.0, 0.0},
					nrm = {0.902153, -0.107632, 0.418787}
				},
				{
					pos = {0.108145, 0.022825, 0.376047},
					uv = {1.0, 0.0},
					nrm = {0.947162, -0.074364, 0.311155}
				},
				{
					pos = {0.141108, -0.140172, 0.194916},
					uv = {1.0, 1.0},
					nrm = {0.992172, -0.041096, 0.125245}
				},
				{
					pos = {0.112642, -0.183206, 0.303213},
					uv = {1.0, 0.0},
					nrm = {0.921722, -0.127202, 0.363992}
				},
				{
					pos = {0.127707, -0.3915, 0.220157},
					uv = {0.0, 1.0},
					nrm = {0.972603, 0.078278, 0.223092}
				},
				{
					pos = {0.065625, -0.339469, 0.288956},
					uv = {0.0, 0.0},
					nrm = {0.88454, -0.127202, 0.448141}
				},
				{
					pos = {0.124548, -0.399767, 0.227073},
					uv = {0.0, 1.0},
					nrm = {0.896282, 0.027397, 0.44227}
				},
				{
					pos = {0.060719, -0.346271, 0.297809},
					uv = {0.0, 0.0},
					nrm = {0.908023, -0.144814, 0.393346}
				},
				{
					pos = {-0.130554, 0.309856, 0.167981},
					uv = {0.0, 0.0},
					nrm = {-0.782779, 0.618395, -0.056751}
				},
				{
					pos = {-0.011524, 0.459435, 0.043547},
					uv = {0.0, 1.0},
					nrm = {-0.782779, 0.618395, -0.056751}
				},
				{
					pos = {-0.099065, 0.319466, -0.161672},
					uv = {0.469047, 1.0},
					nrm = {-0.847358, 0.475538, -0.234834}
				},
				{
					pos = {-0.310252, 0.086028, 0.096256},
					uv = {0.509346, 0.0},
					nrm = {-0.8591, 0.41683, -0.297456}
				},
				{
					pos = {-0.141267, 0.057777, -0.251024},
					uv = {1.0, 1.0},
					nrm = {-0.861057, 0.25636, -0.440313}
				},
				{
					pos = {-0.236053, -0.094546, -0.134506},
					uv = {1.0, 0.0},
					nrm = {-0.861057, 0.25636, -0.440313}
				},
				{
					pos = {0.09658, -0.110848, 0.388255},
					uv = {0.0, 1.0},
					nrm = {0.931507, -0.181996, 0.317025}
				},
				{
					pos = {0.060719, -0.346271, 0.297809},
					uv = {1.0, 0.0},
					nrm = {0.908023, -0.144814, 0.393346}
				},
				{
					pos = {0.100504, -0.110489, 0.376926},
					uv = {0.0, 1.0},
					nrm = {0.962818, -0.097847, 0.254403}
				},
				{
					pos = {0.065625, -0.339469, 0.288956},
					uv = {1.0, 0.0},
					nrm = {0.88454, -0.127202, 0.448141}
				},
				{
					pos = {0.112642, -0.183206, 0.303213},
					uv = {0.0, 0.0},
					nrm = {0.921722, -0.127202, 0.363992}
				},
				{
					pos = {0.141108, -0.140172, 0.194916},
					uv = {0.0, 0.464729},
					nrm = {0.992172, -0.041096, 0.125245}
				},
				{
					pos = {0.100504, -0.110489, 0.376926},
					uv = {1.0, 0.0},
					nrm = {0.962818, -0.097847, 0.254403}
				},
				{
					pos = {0.111753, 0.019526, 0.365053},
					uv = {1.0, 0.455573},
					nrm = {0.982387, -0.101761, 0.16047}
				},
				{
					pos = {0.146324, -0.089118, 0.102626},
					uv = {0.0, 0.648203},
					nrm = {0.994129, -0.074364, 0.084149}
				},
				{
					pos = {0.09658, -0.110848, 0.388255},
					uv = {1.0, 0.0},
					nrm = {0.931507, -0.181996, 0.317025}
				},
				{
					pos = {0.142771, 0.070023, 0.135668},
					uv = {0.0, 1.0},
					nrm = {0.964775, -0.240705, 0.103718}
				},
				{
					pos = {0.108145, 0.022825, 0.376047},
					uv = {1.0, 0.455573},
					nrm = {0.943249, -0.052838, 0.324853}
				},
				{
					pos = {0.173128, 0.155662, 0.210454},
					uv = {1.0, 1.0},
					nrm = {0.92955, -0.354207, 0.103718}
				},
				{
					pos = {0.171248, 0.162792, 0.217098},
					uv = {1.0, 1.0},
					nrm = {0.878669, -0.181996, 0.44227}
				},
				{
					pos = {0.287794, 0.331643, 0.139149},
					uv = {0.0, 0.0},
					nrm = {0.293542, 0.90998, 0.295499}
				},
				{
					pos = {0.287389, 0.360757, -0.01031},
					uv = {0.0, 1.0},
					nrm = {0.336595, 0.923679, 0.180039}
				},
				{
					pos = {-0.011524, 0.459435, 0.043547},
					uv = {1.0, 1.0},
					nrm = {-0.015656, 0.835616, 0.549902}
				},
				{
					pos = {0.168132, 0.310439, 0.262129},
					uv = {0.553841, 0.0},
					nrm = {0.072407, 0.851272, 0.520548}
				},
				{
					pos = {-0.130554, 0.309856, 0.167981},
					uv = {1.0, 0.0},
					nrm = {-0.209393, 0.7182, 0.663405}
				},
				{
					pos = {-0.185772, -0.305804, -0.002409},
					uv = {1.0, 0.0},
					nrm = {-0.798434, -0.303327, -0.520548}
				},
				{
					pos = {-0.236053, -0.094546, -0.134506},
					uv = {1.0, 0.448234},
					nrm = {-0.133072, -0.547945, -0.825832}
				},
				{
					pos = {-0.141267, 0.057777, -0.251024},
					uv = {1.0, 1.0},
					nrm = {-0.92955, -0.123288, -0.348337}
				},
				{
					pos = {-0.108358, -0.005381, -0.358044},
					uv = {0.428717, 1.0},
					nrm = {-0.851272, -0.252446, -0.459883}
				},
				{
					pos = {-0.095249, -0.344602, -0.177024},
					uv = {0.460822, 0.0},
					nrm = {-0.796477, -0.309198, -0.520548}
				},
				{
					pos = {0.007492, -0.083888, -0.439352},
					uv = {0.0, 1.0},
					nrm = {-0.786693, -0.317025, -0.530333}
				},
				{
					pos = {0.052914, -0.258504, -0.381861},
					uv = {0.0, 0.0},
					nrm = {-0.663405, -0.383562, -0.641879}
				},
				{
					pos = {-0.079029, -0.279093, 0.299412},
					uv = {0.765042, 0.0},
					nrm = {-0.645793, 0.027397, 0.763209}
				},
				{
					pos = {-0.310252, 0.086028, 0.096256},
					uv = {1.0, 1.0},
					nrm = {-0.549902, 0.113503, 0.827789}
				},
				{
					pos = {-0.135395, -0.311038, 0.169025},
					uv = {1.0, 0.0},
					nrm = {-0.849315, -0.293542, 0.438356}
				},
				{
					pos = {-0.130554, 0.309856, 0.167981},
					uv = {0.257343, 1.0},
					nrm = {-0.46184, 0.221135, 0.8591}
				},
				{
					pos = {0.09658, -0.110848, 0.388255},
					uv = {0.36643, 0.0},
					nrm = {-0.500978, 0.191781, 0.843444}
				},
				{
					pos = {0.108145, 0.022825, 0.376047},
					uv = {0.0, 0.0},
					nrm = {-0.369863, 0.322896, 0.870841}
				},
				{
					pos = {0.168132, 0.310439, 0.262129},
					uv = {0.0, 1.0},
					nrm = {-0.369863, 0.322896, 0.870841}
				},
				{
					pos = {0.146324, -0.089118, 0.102626},
					uv = {1.0, 1.0},
					nrm = {0.994129, -0.074364, 0.084149}
				},
				{
					pos = {0.141108, -0.140172, 0.194916},
					uv = {1.0, 0.0},
					nrm = {0.992172, -0.041096, 0.125245}
				},
				{
					pos = {0.127707, -0.3915, 0.220157},
					uv = {0.444755, 0.0},
					nrm = {0.972603, 0.078278, 0.223092}
				},
				{
					pos = {0.159172, -0.136258, -0.174446},
					uv = {0.588815, 1.0},
					nrm = {0.980431, 0.04501, -0.191781}
				},
				{
					pos = {0.124548, -0.399767, 0.227073},
					uv = {0.444755, 0.0},
					nrm = {0.896282, 0.027397, 0.44227}
				},
				{
					pos = {0.230565, -0.529344, -0.058587},
					uv = {0.0, 0.0},
					nrm = {0.949119, -0.04501, 0.313112}
				},
				{
					pos = {0.230822, -0.51753, -0.057684},
					uv = {0.0, 0.0},
					nrm = {0.933464, 0.23092, 0.273973}
				},
				{
					pos = {0.271156, -0.419228, -0.21762},
					uv = {0.0, 1.0},
					nrm = {0.947162, 0.307241, -0.09002}
				},
				{
					pos = {0.272034, -0.428275, -0.223023},
					uv = {0.0, 1.0},
					nrm = {0.937378, 0.240705, -0.250489}
				},
				{
					pos = {-0.135395, -0.311038, 0.169025},
					uv = {0.0, 0.0},
					nrm = {-0.017613, -0.996086, 0.093933}
				},
				{
					pos = {-0.185772, -0.305804, -0.002409},
					uv = {0.0, 1.0},
					nrm = {-0.017613, -0.996086, 0.093933}
				},
				{
					pos = {-0.095249, -0.344602, -0.177024},
					uv = {0.478492, 1.0},
					nrm = {-0.444227, -0.880626, 0.16047}
				},
				{
					pos = {-0.079029, -0.279093, 0.299412},
					uv = {0.249958, 0.0},
					nrm = {-0.373777, -0.917808, 0.133072}
				},
				{
					pos = {0.060719, -0.346271, 0.297809},
					uv = {0.638956, 0.0},
					nrm = {-0.46184, -0.874755, 0.148728}
				},
				{
					pos = {0.124548, -0.399767, 0.227073},
					uv = {1.0, 0.0},
					nrm = {-0.526419, -0.831703, 0.172211}
				},
				{
					pos = {0.230565, -0.529344, -0.058587},
					uv = {0.996918, 1.0},
					nrm = {-0.534247, -0.827789, 0.178082}
				},
				{
					pos = {0.173128, 0.155662, 0.210454},
					uv = {0.551568, 0.0},
					nrm = {0.92955, -0.354207, 0.103718}
				},
				{
					pos = {0.142771, 0.070023, 0.135668},
					uv = {0.0, 0.0},
					nrm = {0.964775, -0.240705, 0.103718}
				},
				{
					pos = {0.197858, 0.145559, -0.114145},
					uv = {0.0, 1.0},
					nrm = {0.949119, -0.311155, -0.062622}
				},
				{
					pos = {0.28747, 0.276349, -0.144075},
					uv = {0.638956, 1.0},
					nrm = {0.876712, -0.481409, 0.017613}
				},
				{
					pos = {0.286091, 0.348208, -0.010729},
					uv = {1.0, 1.0},
					nrm = {0.906067, -0.418787, 0.068493}
				},
				{
					pos = {0.288808, 0.286876, -0.147408},
					uv = {0.638956, 1.0},
					nrm = {0.980431, -0.16047, -0.113503}
				},
				{
					pos = {0.287389, 0.360757, -0.01031},
					uv = {1.0, 1.0},
					nrm = {0.994129, -0.103718, 0.013699}
				},
				{
					pos = {0.287794, 0.331643, 0.139149},
					uv = {1.0, 0.0},
					nrm = {0.956947, -0.191781, 0.219178}
				},
				{
					pos = {0.286484, 0.31989, 0.134639},
					uv = {1.0, 0.0},
					nrm = {0.900196, -0.424658, 0.09589}
				},
				{
					pos = {0.171248, 0.162792, 0.217098},
					uv = {0.551568, 0.0},
					nrm = {0.878669, -0.181996, 0.44227}
				},
				{
					pos = {0.236576, 0.2608, -0.290441},
					uv = {0.505715, 1.0},
					nrm = {0.92955, -0.213307, -0.30137}
				},
				{
					pos = {0.288808, 0.286876, -0.147408},
					uv = {0.0, 1.0},
					nrm = {0.980431, -0.16047, -0.113503}
				},
				{
					pos = {0.236668, 0.250987, -0.283193},
					uv = {0.505715, 1.0},
					nrm = {0.894325, -0.311155, -0.320939}
				},
				{
					pos = {0.28747, 0.276349, -0.144075},
					uv = {0.0, 1.0},
					nrm = {0.876712, -0.481409, 0.017613}
				},
				{
					pos = {0.197858, 0.145559, -0.114145},
					uv = {0.0, 0.818067},
					nrm = {0.949119, -0.311155, -0.062622}
				},
				{
					pos = {0.1149, 0.170069, -0.36549},
					uv = {1.0, 1.0},
					nrm = {0.880626, -0.25636, -0.39726}
				},
				{
					pos = {0.236576, 0.2608, -0.290441},
					uv = {0.505715, 1.0},
					nrm = {0.682975, -0.428571, -0.589041}
				},
				{
					pos = {0.111381, 0.177605, -0.375054},
					uv = {1.0, 1.0},
					nrm = {0.682975, -0.428571, -0.589041}
				},
				{
					pos = {0.159172, -0.136258, -0.174446},
					uv = {0.0, 0.404181},
					nrm = {0.980431, 0.04501, -0.191781}
				},
				{
					pos = {0.013854, -0.084267, -0.428028},
					uv = {1.0, 0.350698},
					nrm = {0.835616, 0.019569, -0.547945}
				},
				{
					pos = {0.111381, 0.177605, -0.375054},
					uv = {1.0, 1.0},
					nrm = {0.847358, -0.217221, -0.483366}
				},
				{
					pos = {0.007492, -0.083888, -0.439352},
					uv = {1.0, 0.350698},
					nrm = {0.864971, -0.111546, -0.489237}
				},
				{
					pos = {0.052914, -0.258504, -0.381861},
					uv = {1.0, 0.0},
					nrm = {0.812133, 0.236791, -0.53229}
				},
				{
					pos = {0.058033, -0.254104, -0.37211},
					uv = {1.0, 0.0},
					nrm = {0.78865, 0.258317, -0.555773}
				},
				{
					pos = {0.271156, -0.419228, -0.21762},
					uv = {0.0, 0.0},
					nrm = {0.947162, 0.307241, -0.09002}
				},
				{
					pos = {0.272034, -0.428275, -0.223023},
					uv = {0.0, 0.0},
					nrm = {0.937378, 0.240705, -0.250489}
				},
				{
					pos = {-0.011524, 0.459435, 0.043547},
					uv = {1.0, 0.0},
					nrm = {0.033268, 0.845401, -0.534247}
				},
				{
					pos = {0.287389, 0.360757, -0.01031},
					uv = {0.351965, 0.0},
					nrm = {0.234834, 0.892368, -0.385519}
				},
				{
					pos = {0.205349, 0.285576, -0.232366},
					uv = {0.212863, 0.585473},
					nrm = {0.043053, 0.849315, -0.526419}
				},
				{
					pos = {-0.099065, 0.319466, -0.161672},
					uv = {1.0, 1.0},
					nrm = {-0.046967, 0.808219, -0.585127}
				},
				{
					pos = {0.288808, 0.286876, -0.147408},
					uv = {0.0, 0.0},
					nrm = {0.363992, 0.855186, -0.37182}
				},
				{
					pos = {0.074621, 0.174992, -0.355882},
					uv = {0.552544, 1.0},
					nrm = {-0.072407, 0.816047, -0.573386}
				},
				{
					pos = {0.236576, 0.2608, -0.290441},
					uv = {0.0, 0.505715},
					nrm = {-0.050881, 0.888454, -0.455969}
				},
				{
					pos = {0.111381, 0.177605, -0.375054},
					uv = {0.0, 1.0},
					nrm = {-0.258317, 0.845401, -0.469667}
				}
			},
			idx = {
				0,
				1,
				2,
				3,
				4,
				5,
				4,
				6,
				5,
				7,
				8,
				9,
				8,
				10,
				9,
				11,
				12,
				13,
				12,
				14,
				13,
				15,
				16,
				17,
				16,
				18,
				17,
				19,
				20,
				21,
				21,
				20,
				22,
				23,
				24,
				25,
				25,
				24,
				26,
				27,
				28,
				29,
				28,
				30,
				29,
				31,
				29,
				30,
				32,
				31,
				30,
				33,
				34,
				35,
				36,
				33,
				35,
				36,
				35,
				37,
				38,
				36,
				37,
				39,
				40,
				41,
				40,
				42,
				41,
				41,
				42,
				43,
				43,
				44,
				45,
				44,
				46,
				45,
				46,
				44,
				47,
				48,
				45,
				46,
				47,
				49,
				46,
				50,
				48,
				46,
				49,
				51,
				46,
				50,
				46,
				52,
				46,
				51,
				52,
				53,
				54,
				55,
				53,
				55,
				56,
				56,
				55,
				57,
				58,
				59,
				60,
				58,
				60,
				61,
				58,
				61,
				62,
				61,
				63,
				62,
				62,
				63,
				64,
				65,
				66,
				67,
				65,
				68,
				66,
				69,
				68,
				65,
				69,
				70,
				68,
				70,
				71,
				68,
				72,
				73,
				74,
				75,
				72,
				74,
				76,
				77,
				74,
				74,
				78,
				75,
				77,
				78,
				74,
				75,
				78,
				79,
				77,
				80,
				78,
				80,
				79,
				78,
				81,
				82,
				83,
				84,
				81,
				83,
				84,
				83,
				85,
				85,
				83,
				86,
				86,
				83,
				87,
				88,
				89,
				90,
				91,
				88,
				90,
				88,
				91,
				92,
				92,
				91,
				93,
				94,
				92,
				93,
				94,
				95,
				92,
				96,
				88,
				92,
				95,
				96,
				92,
				97,
				88,
				96,
				95,
				97,
				96,
				98,
				99,
				100,
				99,
				101,
				100,
				102,
				100,
				101,
				103,
				100,
				102,
				104,
				100,
				103,
				105,
				104,
				103,
				106,
				103,
				102,
				107,
				103,
				106,
				108,
				103,
				107,
				109,
				108,
				107,
				109,
				107,
				110,
				107,
				106,
				111,
				107,
				111,
				110,
				106,
				112,
				111,
				110,
				111,
				113,
				111,
				112,
				113,
				114,
				115,
				116,
				114,
				116,
				117,
				116,
				115,
				118,
				116,
				119,
				117,
				120,
				116,
				118,
				119,
				116,
				121,
				116,
				120,
				121
			}
		},
		bake = {
			mode = "uv",
			material = "zarev/za0414/ew0414_ready__ground_child_02_2e96de2d",
			blend = "alphatest",
			alpharef = 0.5,
			grid = {1, 1},
			cell = {32, 32},
			frames = 1,
			variants = 1,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = nil,
			uv_range = {0.0, 0.0, 1.0, 1.0},
			empty = {},
			notes = "Allègement mesuré : 32 -> 1 frames, cellule 128 -> 32 px (écart visible <= 3/255 sur les pixels couverts). Découpe : RGBA droit (Custom2.y = 0 supposé), alpha = alpha du FS avant le test. Couleur affichée = tonemapping du jeu (ACES + courbe Cg + sRGB + saturation 1,1, NOTES_render.md §6) appliqué par particule (APPROCHÉ : le jeu l'applique à l'image finale). Sans fondu d'émetteur (EmtDynamic[3] = 1) ni couleur de set : le runtime multiplie par $color/alpha.",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 100.0,
			vtf_bytes = 1616
		},
		vsFile = "lua/zarev/vs/za0414/ew0414_ready__ground_child_02.lua"
	}
end

return {
	key = "za0414",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_impact_tp04_00 = {"shock", "shock02", "grain", "glow"},
		cmn_ready_foot_tp04_01 = {"main", "light", "uni"},
		ew0414_bullet = {
			"light",
			"smoke_start",
			"smoke_end",
			"hibana01",
			"rock01_M",
			"rock02_S",
			"rock03_L",
			"fire_main01",
			"ground_rock01",
			"ground_rock02",
			"ground_rock03",
			"fire_sub01",
			"ground_center01",
			"ground_start",
			"Emitter1"
		},
		ew0414_ready = {"ground", "oya_out", "oya_in", "light"}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0414",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0414ew0414.trtml/f7df36f98688751d.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 32,
			end_s = 3.1833,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 35,
				attackLoopFrame = 30,
				impactMotionSpeed = 1.0,
				spawnOrigin = 5,
				spawnLocator = "origin",
				bulletCorrectScale = 1.0
			},
			holds = {
				{
					after_frame = 10,
					seconds = 0.8167,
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
					s = 1.15,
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
					s = 1.45,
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
					s = 1.8333,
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
					s = 1.15,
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
						Color = {0.78, 0.27, 0.05},
						Alpha = 0.5,
						RimPower = 2.0,
						Intensity = 5.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/RimBlend",
					frame = 10,
					s = 1.15,
					end_frame = 11,
					args = {
						Color = {0.78, 0.27, 0.05},
						Alpha = 0.5,
						RimPower = 2.0,
						Intensity = 5.0,
						EasingType = 2,
						Priority = 2,
						NotUseMediator = false
					}
				},
				{
					cmd = "BlendColor/ResetRim",
					frame = 20,
					s = 1.8,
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
					template = "world/ik_obj_template/effect/battle/cmn/ready/cmn_ready_foot_tp04_01_/cmn_ready_foot_tp04_01.trsot",
					ptcl = "ik_effect/data/battle/cmn/ready/cmn_ready_foot_tp04_01.ptcl",
					file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnreadycmn_ready_foot_tp16_00.ptcl/90119c48c3382e6e.bin",
					eset = {"cmn_ready_foot_tp04_01"},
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
					audio = {"START_EW_CMN_READY_04", "STOP_EW_CMN_READY_04"},
					stop_frame = 20,
					stop_s = 1.8,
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
						s = {0.0, 1.8}
					}
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 1.8,
					bullet_id = 225,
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
					hit_radius = 0.1,
					correct_attacker_size = true,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/ew04/ew0414_bullet_/ew0414_bullet.trsot",
					visual = {
						{
							object = "bullet",
							ptcl = "ik_effect/data/battle/ew04/ew0414/ew0414_ready.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0414ew0414.trtml/77e8f255207eecf5.bin",
							eset = {"ew0414_ready"},
							natural_vfx_frames = nil,
							audio = {"PLAY_EW0414_01"},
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
						bullet_id = 1832,
						interval = 0.3,
						immediately = false,
						velocity = 0,
						max_distance = 0,
						move_type = 0,
						homing = {
							type = 0,
							power = 0
						},
						hit_radius = 2.4,
						correct_attacker_size = true,
						destroy_type = 1,
						life_time = 1.0,
						template = "world/ik_obj_template/effect/battle/ew04/ew0414_1_bullet_/ew0414_1_bullet.trsot",
						visual = {
							{
								object = "bullet",
								ptcl = "ik_effect/data/battle/ew04/ew0414/ew0414_bullet.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew04ew0414ew0414.trtml/f2cbfe1dd367615e.bin",
								eset = {"ew0414_bullet"},
								natural_vfx_frames = 146,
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
								ptcl = "ik_effect/data/battle/cmn/impact/cmn_impact_tp04_00.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnimpactcmn_pokeball_dummy_00.ptcl/8416fff1dfcaccba.bin",
								eset = {"cmn_impact_tp04_00"},
								natural_vfx_frames = 116,
								emit_point = 1,
								emit_direction = 3,
								multiple = 0,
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
						}
					},
					life_time = 0.4,
					hit_height = 0,
					hit_shape_type = 0,
					correct_bullet_dir = 4,
					shoot_angle_limit = 360.0
				}
			}
		}
	end,
	children = {
		ew0414_bullet = {
			rock01_M = {"fire"}
		},
		ew0414_ready = {
			oya_out = {"core_child", "hibana_child", "smoke_child", "grain_child"},
			oya_in = {"core_child_02", "hibana_child_02", "smoke_child_02", "grain_child_02", "ground_child_02"}
		}
	},
	scale = nil
}

