-- oink.industries
-- lua source: lua/zarev/data/za0232.lua
local E = ...
E["ew0232_claw__light"] = function()
	return {
		name = "light",
		eset = "ew0232_claw",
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
				Interval = 9,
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
				IsFadeEmit = 0,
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
				DrawPath = 3,
				AlphaFadeTime = 10,
				FadeInTime = 10,
				TransX = -1.0,
				TransY = 0.01,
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
				RotRevRandZ = 0,
				IsRotateX = 0,
				IsRotateY = 0,
				IsRotateZ = 0,
				PrimitiveScaleType = 0,
				IsTextureCommonRandom = 0,
				ConnectPtclScaleAndZOffset = 0,
				EnableAvoidZFighting = 0,
				Reserved0 = 0,
				Life = 23,
				LifeRandom = 0,
				MomentumRandom = 0.0,
				PrimitiveVertexInfoFlags = 0,
				PrimitiveID = 18446744073709551615,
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
				ScaleX = 0.0,
				ScaleY = 0.0,
				ScaleZ = 0.0,
				ScaleRandomX = 0.0,
				ScaleRandomY = 0.0,
				ScaleRandomZ = 0.0,
				EnableScalingByCameraDistNear = 0,
				EnableScalingByCameraDistFar = 0,
				EnableAddScaleY = 0,
				EnableLinkFovyToScaleValue = 0,
				ScaleMin = 50.0,
				ScaleMax = 100.0
			},
			EmitterStatic = {
				AirRes = 1.0
			}
		},
		static = {
			{0.0, 0.0, 0.0, 0.0},
			{4.3712453915631346e+24, 1.6255062186167878e-43, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.401298464324817e-45, 1.8367099231598242e-40, 0.0, 0.0},
			{0.0, 1.401298464324817e-45, 0.0, 1.401298464324817e-45},
			{1.401298464324817e-45, 1.401298464324817e-45, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, -1.0, 0.0, 0.0},
			{1.0, 0.0, 0.0, 0.0},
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
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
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
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{0.0, 0.0, 0.0, 0.0},
			{1.0, 1.0, 1.0, 0.0},
			{1.0, 1.0, 1.0, 1.0},
			{1.0, 1.0, 1.0, 2.0},
			{1.0, 1.0, 1.0, 3.0},
			{1.0, 1.0, 1.0, 4.0},
			{1.0, 1.0, 1.0, 5.0},
			{1.0, 1.0, 1.0, 6.0},
			{1.0, 1.0, 1.0, 7.0},
			{0.0, 0.5, 0.0, 1.0},
			{10.0, 30.0, 80.0, 100.0},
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
			{1751607660, 116, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1, 131072, 0, 0},
			{0, 1, 0, 1},
			{1, 1, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, -1082130432, 0, 0},
			{1065353216, 0, 0, 0},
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
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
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
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{0, 0, 0, 0},
			{1065353216, 1065353216, 1065353216, 0},
			{1065353216, 1065353216, 1065353216, 1065353216},
			{1065353216, 1065353216, 1065353216, 1073741824},
			{1065353216, 1065353216, 1065353216, 1077936128},
			{1065353216, 1065353216, 1065353216, 1082130432},
			{1065353216, 1065353216, 1065353216, 1084227584},
			{1065353216, 1065353216, 1065353216, 1086324736},
			{1065353216, 1065353216, 1065353216, 1088421888},
			{0, 1056964608, 0, 1065353216},
			{1092616192, 1106247680, 1117782016, 1120403456},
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
		bake = {
			mode = "light",
			material = nil,
			blend = nil,
			alpharef = nil,
			grid = nil,
			cell = nil,
			frames = 0,
			variants = 0,
			ages = "age_i = (i + 0.5) / N * life (frames 60 Hz)",
			variant_of = nil,
			uv_range = nil,
			empty = {},
			notes = "Échelle 0 : lumière ponctuelle sans dessin. lumière décodée (FUN_01050f30/FUN_01050000, NOTES_render.md).",
			cell_map = "pixel (u, v) de la cellule, v vers le bas de l'image : quad u = x + 0.5, v = y + 0.5 (x, y coins du VS) ; uv u = (U - u0)/(u1 - u0), v = (V - v0)/(v1 - v0)",
			life = 23.0,
			light = {
				version = 64,
				type = "Point",
				color_source = "cudp",
				color = {
					loop = 0,
					loop_frames = 100,
					keys = {{0.65988, 0.648, 0.675, 0.0}}
				},
				intensity = {
					loop = 0,
					loop_frames = 36,
					keys = {{0.0, 0.0, 0.0, 0.0}, {20.0, 20.0, 20.0, 0.11}, {0.0, 0.0, 0.0, 1.0}}
				},
				radius = {
					loop = 0,
					loop_frames = 100,
					keys = {{2.7, 2.7, 2.7, 0.0}}
				},
				cull = -1.0,
				source_radius = {
					loop = 0,
					loop_frames = 100,
					keys = {{1.0, 1.0, 1.0, 0.0}}
				}
			}
		},
		vsFile = "lua/zarev/vs/za0232/ew0232_claw__light.lua"
	}
end

return {
	key = "za0232",
	sets = {
		cmn_hit_medium = {"back", "front", "line"},
		cmn_impact_tp08_00 = {"shock", "shock02", "grain", "grain_stone", "glow"},
		cmn_ready_foot_tp08_01 = {"main", "light", "uni_Copy1"},
		ew0232_claw = {"slash_main", "grain_0", "grain_1", "grain_2", "sub_0", "sub_1", "sub_2", "light"}
	},
	emitters = E,
	seq = function()
		return {
			key = "za0232",
			timeline = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew02ew0232ew0232.trtml/7909c9b020ae70eb.bin",
			timeline_fps = 30.0,
			timeline_fps_field = nil,
			length_frames = 32,
			end_s = 1.7167,
			vfx_fps_assumed = 60.0,
			waza_param = {
				chargeFrame = 10,
				attackLoopFrame = 20,
				impactMotionSpeed = 1.0,
				spawnOrigin = 0,
				spawnLocator = "eff_front01",
				bulletCorrectScale = 1.0
			},
			holds = {
				{
					after_frame = 10,
					seconds = 0.0,
					cmd = "Title/Character/WazaChargeFrame"
				},
				{
					after_frame = 20,
					seconds = 0.0,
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
					s = 0.3333,
					end_frame = 11,
					args = {
						VirtualAnimationID = 42,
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
					s = 0.6333,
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
					s = 0.7,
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
					s = 0.3333,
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
					s = 0.3333,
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
					s = 0.6667,
					end_frame = 32,
					args = {
						EasingType = 0,
						NotUseMediator = false
					}
				},
				{
					cmd = "Title/AI/AddTag",
					frame = 10,
					s = 0.3333,
					end_frame = 32,
					args = {
						TagName = "Armor_NoKnockback",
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
					stop_s = 0.6667,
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
						s = {0.0, 0.6667}
					}
				}
			},
			projectiles = {
				{
					frame = 20,
					s = 0.6667,
					bullet_id = 2058,
					from_node = "eff_attack03",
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
					hit_radius = 1.5,
					correct_attacker_size = false,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/cmn/empty_bullet_/empty_bullet.trsot",
					visual = {},
					impact = {
						{
							when = "contact",
							target_tag = nil,
							object = "impact",
							ptcl = "ik_effect/data/battle/cmn/impact/cmn_impact_tp08_00.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnimpactcmn_pokeball_dummy_00.ptcl/f65176c5c0be52ce.bin",
							eset = {"cmn_impact_tp08_00"},
							natural_vfx_frames = 118,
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
					},
					flight_s_at = nil,
					life_time = 0.5,
					hit_height = 0.4,
					hit_shape_type = 1,
					correct_bullet_dir = 2,
					shoot_angle_limit = 180.0
				},
				{
					frame = 20,
					s = 0.6667,
					bullet_id = 159,
					from_node = "eff_attack03",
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
					hit_radius = 1.5,
					correct_attacker_size = true,
					destroy_type = 1,
					template = "world/ik_obj_template/effect/battle/ew02/ew0232_bullet_/ew0232_bullet.trsot",
					visual = {
						{
							object = "bullet",
							ptcl = "ik_effect/data/battle/ew02/ew0232/ew0232_claw.ptcl",
							file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattleew02ew0232ew0232.trtml/7fd922641605c8b9.bin",
							eset = {"ew0232_claw"},
							natural_vfx_frames = 112,
							audio = {"PLAY_EW0232_01"},
							template_srt = {
								scale = {1.75, 1.75, 1.75},
								rotate = {0.5236, 1.5708, 0.0},
								translate = {0.0, 0.0, -0.8}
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
						bullet_id = 2058,
						interval = 5.0,
						immediately = false,
						velocity = 0,
						max_distance = 0,
						move_type = 0,
						homing = {
							type = 0,
							power = 0
						},
						hit_radius = 1.5,
						correct_attacker_size = 0,
						destroy_type = 1,
						life_time = 0.5,
						template = "world/ik_obj_template/effect/battle/cmn/empty_bullet_/empty_bullet.trsot",
						visual = {},
						impact = {
							{
								when = "contact",
								target_tag = nil,
								object = "impact",
								ptcl = "ik_effect/data/battle/cmn/impact/cmn_impact_tp08_00.ptcl",
								file = "/home/atsuko/Documents/pza_202/files/ik_effectdatabattlecmnimpactcmn_pokeball_dummy_00.ptcl/f65176c5c0be52ce.bin",
								eset = {"cmn_impact_tp08_00"},
								natural_vfx_frames = 118,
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
					life_time = 0.5,
					hit_height = 0.4,
					hit_shape_type = 1,
					correct_bullet_dir = 4,
					shoot_angle_limit = 90.0,
					flat = true
				}
			}
		}
	end,
	scale = nil
}

