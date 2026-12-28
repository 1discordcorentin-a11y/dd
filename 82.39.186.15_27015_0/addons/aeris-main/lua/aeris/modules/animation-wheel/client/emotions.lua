-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/animation-wheel/client/emotions.lua
local CFG = Aeris.AnimationWheel.Config

local INDEX_BITS = 8
local PIXELS_PER_UNIT = 10
local APPEAR_TIME = 0.18
local APPEAR_SCALE = 0.7
local FLOAT_SPEED = 2.5
local FLOAT_RATIO = 0.04
local FADE_TIME = 0.4
local SIZE_RATIO = 0.35
local MIN_SIZE = 18
local MAX_SIZE = 160
local LEVEL_BADGE_HEIGHT = 12
local TOP_MARGIN = 5
local TOP_MARGIN_RATIO = 0.06
local DRAW_DISTANCE_SQR = CFG.EmotionDistance ^ 2

local activeEmotions = {}

net.Receive("Aeris:AnimationWheel:Emotion", function()
	local ply = net.ReadPlayer()
	local emotion = CFG.Emotions[net.ReadUInt(INDEX_BITS)]
	if IsValid(ply) == false or not emotion then return end

	activeEmotions[ply] = {start = CurTime(), material = emotion.material}
end)

function Aeris.AnimationWheel:IsOverheadHidden(ply)
	if ply:IsDormant() or ply:GetNoDraw() or not ply:Alive() then return true end
	if ply:GetPos():DistToSqr(EyePos()) > DRAW_DISTANCE_SQR then return true end

	return Aeris.PokemonCatch:ShouldHideOverhead(ply)
end

local function getHitboxTop(ply)
	local top = ply:GetPos().z
	for i = 0, ply:GetHitBoxCount(0) - 1 do
		local matrix = ply:GetBoneMatrix(ply:GetHitBoxBone(i, 0))
		if not matrix then continue end

		local mins, maxs = ply:GetHitBoxBounds(i, 0)
		local center = matrix * ((mins + maxs) / 2)
		local extents = (maxs - mins) / 2
		local height = math.abs(matrix:GetForward().z * extents.x)
			+ math.abs(matrix:GetRight().z * extents.y)
			+ math.abs(matrix:GetUp().z * extents.z)
		top = math.max(top, center.z + height)
	end

	return top
end

function Aeris.AnimationWheel:GetAnchor(ply, cache)
	local pos = Aeris.Bones:GetOverheadPos(ply, 0)
	cache.headHeight = cache.headHeight or math.max(getHitboxTop(ply) - pos.z, 0)
	pos.z = pos.z + cache.headHeight
	pos.z = pos.z + TOP_MARGIN + (pos.z - ply:GetPos().z) * TOP_MARGIN_RATIO
	if ply == LocalPlayer() then return pos end

	pos.z = math.max(pos.z, Aeris.Bones:GetDisplayOverheadPos(ply).z + LEVEL_BADGE_HEIGHT)

	return pos
end

local function drawEmotion(ply, emotion, elapsed, angle)
	local pos = Aeris.AnimationWheel:GetAnchor(ply, emotion)
	local size = math.Clamp((pos.z - ply:GetPos().z) * SIZE_RATIO, MIN_SIZE, MAX_SIZE)
	local appear = math.ease.OutCubic(math.min(elapsed / APPEAR_TIME, 1))
	local fade = math.min((CFG.EmotionDuration - elapsed) / FADE_TIME, 1)
	local pixels = size * PIXELS_PER_UNIT
	local side = pixels * Lerp(appear, APPEAR_SCALE, 1)
	local float = math.sin(elapsed * FLOAT_SPEED) * FLOAT_RATIO * pixels

	pos.z = pos.z + size / 2

	cam.Start3D2D(pos, angle, 1 / PIXELS_PER_UNIT)
		surface.SetMaterial(emotion.material)
		surface.SetDrawColor(255, 255, 255, 255 * appear * fade)
		surface.DrawTexturedRectRotated(0, (pixels - side) / 2 + float, side, side, 0)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "aeris/animation-wheel/draw-emotions", function(isDepth, isSkybox)
	if isDepth or isSkybox or not next(activeEmotions) then return end
	if not Aeris.HUD.ShouldDraw() then return end

	local angle = Angle(0, EyeAngles().y - 90, 90)
	for ply, emotion in pairs(activeEmotions) do
		local elapsed = CurTime() - emotion.start
		if IsValid(ply) == false or elapsed >= CFG.EmotionDuration then
			activeEmotions[ply] = nil
		elseif not Aeris.AnimationWheel:IsOverheadHidden(ply) then
			drawEmotion(ply, emotion, elapsed, angle)
		end
	end
end)

