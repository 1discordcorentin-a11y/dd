-- oink.industries
-- lua source: addons/[core][gameplay]_buildmode/lua/build_mode/features/dont_render_opposite_mode_cl.lua
BuildMode.ru_dont_render_opposite_mode = CreateClientConVar("ru_dont_render_opposite_mode", "0", true)

local LocalPlayer = LocalPlayer
local ru_dont_render_opposite_mode = BuildMode.ru_dont_render_opposite_mode

local SMOKE_MAX_DISTANCE = 500 ^ 2
local SMOKE_WIDTH = 32 -- about the width of a player
local SMOKE_HEIGHT = 80 -- from the feet to just above the head
local SMOKE_LAYERS = 7
local SMOKE_DIE_TIME = 5 -- particles never die because their lifetime is reset every frame
local SMOKE_ALPHA = 200
local SMOKE_GRAY = 35
local SMOKE_SWIRL = 5 -- how far every layer sways away from the column axis
local SMOKE_BOB = 4 -- how far every layer bobs up and down
local SMOKE_PULSE = 0.12 -- how much every layer breathes in size and alpha
local SMOKE_FADE_TIME = 2 -- seconds to fade in and out
local SMOKE_TRAIL_DISTANCE = 80 -- how far a layer may lag behind before it fades out to SMOKE_TRAIL_MIN_ALPHA
local SMOKE_TELEPORT_DISTANCE = 200 -- lag beyond this means the player teleported, layers snap instead of trailing
local SMOKE_FOLLOW_MIN = 3 -- catch-up rate of the slowest layer, per second
local SMOKE_FOLLOW_MAX = 8 -- catch-up rate of the fastest layer, per second
local SMOKE_TRAIL_STEP = 8 -- how far the player has to walk to leave a puff behind
local SMOKE_TRAIL_DIE_TIME = 0.9 -- how long a left behind puff lives
local SMOKE_TRAIL_SIZE_START = 14
local SMOKE_TRAIL_SIZE_END = 36
local SMOKE_TRAIL_ALPHA = 130
local SMOKE_TRAIL_MIN_ALPHA = 0.3 -- a lagging layer never fades out completely, it is still a smoke column

---@type string[] # The first mounted texture is used
local SMOKE_TEXTURES = {
	"particle/particle_smokegrenade_thick",
	"particle/particle_smokegrenade1",
	"particle/screenspace_fog",
}

---@type IMaterial
local smokeMaterial

---@return IMaterial
local function getSmokeMaterial()
	if smokeMaterial then
		return smokeMaterial
	end

	for _, texture in ipairs(SMOKE_TEXTURES) do
		if file.Exists("materials/" .. texture .. ".vtf", "GAME") then
			smokeMaterial = CreateMaterial("ru_buildmode_smoke", "UnlitGeneric", {
				["$basetexture"] = texture,
				["$vertexcolor"] = "1",
				["$vertexalpha"] = "1",
				["$translucent"] = "1",
			})

			return smokeMaterial
		end
	end

	smokeMaterial = Material("vgui/white")

	return smokeMaterial
end

---@class BuildMode.SmokeLayer
---@field particle CLuaParticle
---@field offset Vector # Base position relative to the player origin
---@field position Vector # Where the layer currently is, lags behind the player
---@field follow number # How fast the layer catches up to the player, per second
---@field phase number # Where the layer starts in its sway cycle
---@field speed number # Radians per second of the sway cycle
---@field swirl number # Multiplier of the sway radius
---@field size number # Base sprite size
---@field alpha number # Base sprite alpha

---@class BuildMode.SmokeColumn
---@field emitter CLuaEmitter
---@field material IMaterial
---@field layers BuildMode.SmokeLayer[]
---@field fade number # 0 when invisible, 1 when fully faded in
---@field lastTrailPos Vector # Where the player was when a puff was last left behind

---@type { [Player]: BuildMode.SmokeColumn }
local smokeByPlayer = setmetatable({}, { __mode = "k" })

---@param ply Player
---@return BuildMode.SmokeColumn
local function createSmoke(ply)
	local material = getSmokeMaterial()
	local origin = ply:GetPos()
	local emitter = ParticleEmitter(origin, false)

	---@type BuildMode.SmokeColumn
	local column = { emitter = emitter, material = material, layers = {}, fade = 0, lastTrailPos = origin }

	for layer = 1, SMOKE_LAYERS do
		local height = (layer - 1) / (SMOKE_LAYERS - 1)
		local taper = 1 - math.abs(height - 0.5) * 0.6 -- thinner and fainter at the ends
		local offset =
			Vector(math.Rand(-SMOKE_SWIRL, SMOKE_SWIRL), math.Rand(-SMOKE_SWIRL, SMOKE_SWIRL), height * SMOKE_HEIGHT)

		--- Can be also IMaterial
		---@diagnostic disable-next-line: param-type-mismatch
		local particle = emitter:Add(material, origin + offset)

		particle:SetDieTime(SMOKE_DIE_TIME)
		particle:SetStartSize(SMOKE_WIDTH * taper)
		particle:SetEndSize(SMOKE_WIDTH * taper)
		particle:SetStartAlpha(SMOKE_ALPHA * taper)
		particle:SetEndAlpha(SMOKE_ALPHA * taper)
		particle:SetColor(SMOKE_GRAY, SMOKE_GRAY, SMOKE_GRAY)
		particle:SetLighting(false)
		particle:SetCollide(false)
		particle:SetVelocity(vector_origin)
		particle:SetGravity(vector_origin)
		particle:SetRoll(math.Rand(0, 360))
		particle:SetRollDelta(math.Rand(-0.4, 0.4))

		---@type BuildMode.SmokeLayer
		local smokeLayer = {
			particle = particle,
			offset = offset,
			position = origin + offset,
			follow = math.Rand(SMOKE_FOLLOW_MIN, SMOKE_FOLLOW_MAX),
			phase = math.Rand(0, math.pi * 2),
			speed = math.Rand(0.5, 1.4),
			swirl = math.Rand(0.5, 1),
			size = SMOKE_WIDTH * taper,
			alpha = SMOKE_ALPHA * taper,
		}

		column.layers[layer] = smokeLayer
	end

	return column
end

---@param column BuildMode.SmokeColumn
---@param origin Vector
local function emitTrailPuff(column, origin)
	local smokeLayer = column.layers[math.random(#column.layers)]

	--- Can be also IMaterial
	---@diagnostic disable-next-line: param-type-mismatch
	local particle = column.emitter:Add(column.material, origin + smokeLayer.offset)

	-- no lifetime reset, this one is meant to die and evaporate behind the player
	particle:SetDieTime(SMOKE_TRAIL_DIE_TIME)
	particle:SetStartSize(SMOKE_TRAIL_SIZE_START)
	particle:SetEndSize(SMOKE_TRAIL_SIZE_END)
	particle:SetStartAlpha(SMOKE_TRAIL_ALPHA * column.fade)
	particle:SetEndAlpha(0)
	particle:SetColor(SMOKE_GRAY, SMOKE_GRAY, SMOKE_GRAY)
	particle:SetLighting(false)
	particle:SetCollide(false)
	particle:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(4, 12)))
	particle:SetGravity(vector_origin)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetRollDelta(math.Rand(-0.6, 0.6))
end

---@param ply Player
---@param column BuildMode.SmokeColumn
---@param dt number
local function updateSmoke(ply, column, dt)
	local origin = ply:GetPos()
	local time = CurTime()

	column.emitter:SetPos(origin)

	for _, smokeLayer in ipairs(column.layers) do
		local cycle = time * smokeLayer.speed + smokeLayer.phase
		local sway = Vector(math.cos(cycle), math.sin(cycle), 0) * SMOKE_SWIRL * smokeLayer.swirl
		local bob = math.sin(cycle * 1.7) * SMOKE_BOB
		local target = origin + smokeLayer.offset + sway + Vector(0, 0, bob)

		if smokeLayer.position:Distance(target) > SMOKE_TELEPORT_DISTANCE then
			-- teleported or respawned, catch up at once instead of trailing halfway across the map
			smokeLayer.position = target
		else
			smokeLayer.position = LerpVector(1 - math.exp(-smokeLayer.follow * dt), smokeLayer.position, target)
		end

		local pulse = 1 + SMOKE_PULSE * math.sin(cycle * 2.3)
		local lag = smokeLayer.position:Distance(target)
		local evaporation = math.Clamp(1 - lag / SMOKE_TRAIL_DISTANCE, SMOKE_TRAIL_MIN_ALPHA, 1)
		local alpha = smokeLayer.alpha / pulse * column.fade * evaporation
		local particle = smokeLayer.particle

		particle:SetPos(smokeLayer.position)
		particle:SetStartSize(smokeLayer.size * pulse)
		particle:SetEndSize(smokeLayer.size * pulse)
		particle:SetStartAlpha(alpha)
		particle:SetEndAlpha(alpha)
		particle:SetLifeTime(0)
	end

	if column.lastTrailPos:DistToSqr(origin) >= SMOKE_TRAIL_STEP * SMOKE_TRAIL_STEP then
		column.lastTrailPos = origin

		emitTrailPuff(column, origin)
	end
end

---@param column BuildMode.SmokeColumn
---@param target number # 1 to fade in, 0 to fade out
---@param dt number
---@return boolean # false once the column has fully faded out
local function stepFade(column, target, dt)
	if column.fade < target then
		column.fade = math.min(column.fade + dt / SMOKE_FADE_TIME, target)
	else
		column.fade = math.max(column.fade - dt / SMOKE_FADE_TIME, target)
	end

	return column.fade > 0
end

---@param ply Player
local function removeSmoke(ply)
	local column = smokeByPlayer[ply]

	if not column then
		return
	end

	for _, smokeLayer in ipairs(column.layers) do
		smokeLayer.particle:SetLifeTime(SMOKE_DIE_TIME)
	end

	column.emitter:Finish()

	smokeByPlayer[ply] = nil
end

---@param ply Player
hook.Add("PrePlayerDraw", "BuildMode_Behavior_DontRenderOppositeMode", function(ply)
	if not ru_dont_render_opposite_mode:GetBool() then
		return
	end

	local lp = LocalPlayer()

	if not IsValid(lp) or lp == ply then
		return
	end

	local column = smokeByPlayer[ply]
	local dt = FrameTime()

	if not ply:Alive() or ply:GetBuildModeState() == lp:GetBuildModeState() then
		if column then
			if stepFade(column, 0, dt) then
				updateSmoke(ply, column, dt)
			else
				removeSmoke(ply)
			end
		end

		return
	end

	local inRange = EyePos():DistToSqr(ply:GetPos()) <= SMOKE_MAX_DISTANCE

	if not column then
		if not inRange then
			return true
		end

		column = createSmoke(ply)
		smokeByPlayer[ply] = column
	end

	if not stepFade(column, inRange and 1 or 0, dt) then
		removeSmoke(ply)

		return true
	end

	updateSmoke(ply, column, dt)

	return true
end)

hook.Add("DrawPhysgunBeam", "BuildMode_Behavior_DontRenderOppositeMode", function(ply)
	if not ru_dont_render_opposite_mode:GetBool() then
		return
	end

	local lp = LocalPlayer()

	if not IsValid(lp) or lp == ply then
		return
	end

	if not ply:Alive() or ply:GetBuildModeState() == lp:GetBuildModeState() then
		return
	end

	return false
end)

-- pac3 support
if file.Exists("autorun/pac_init.lua", "LUA") then
	local function init()
		pac._BuildMode_DontRenderOppositeMode_oRenderOverride = pac._BuildMode_DontRenderOppositeMode_oRenderOverride
			or pac.RenderOverride

		---@param ent Entity
		---@param kind "update"|"update_legacy_bones"|"opaque"|"translucent"|"viewmodel"|"hands"
		function pac.RenderOverride(ent, kind)
			if ru_dont_render_opposite_mode:GetBool() then
				local lp = LocalPlayer()

				if
					kind ~= "update"
					and IsValid(lp)
					and lp ~= ent
					and ent:IsPlayer()
					and ent--[[@as Player]]:GetBuildModeState() ~= lp:GetBuildModeState()
				then
					return
				end
			end

			return pac._BuildMode_DontRenderOppositeMode_oRenderOverride(ent, kind)
		end
	end

	if pac then
		init()
	else
		hook.Add("pac_Initialized", "BuildMode_Behavior_DontRenderOppositeMode", init)
	end
end

