-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/current/client/cl_leaves.lua
local Current = Aeris.Current
local CONFIG = Current.Config
local UP = Vector(0, 0, 1)
local HEIGHT = 1.5
local SPREAD = 0.75
local MIN_LIFE, MAX_LIFE = 6, 12
local MIN_LENGTH, MAX_LENGTH = 9, 17
local WIDTH_PART = 0.28
local MAX_SPIN = 40
local MIN_LIGHT, MAX_LIGHT = 0.15, 1
local COLORS = {Color(246, 150, 186), Color(255, 205, 222), Color(150, 190, 70), Color(214, 178, 62)}

local leaves = {}
local color = Color(255, 255, 255)
local front, back, left, right = Vector(), Vector(), Vector(), Vector()

local function reset(leaf, river)
	local index = math.random(#river.path - 1)
	local from, to, part = river.path[index], river.path[index + 1], math.Rand(0, 1)
	local reach = Lerp(part, from.width, to.width) * SPREAD
	leaf.pos:SetUnpacked(
		Lerp(part, from.x, to.x) + math.Rand(-reach, reach),
		Lerp(part, from.y, to.y) + math.Rand(-reach, reach),
		river.level + HEIGHT
	)
	leaf.born, leaf.life = CurTime(), math.Rand(MIN_LIFE, MAX_LIFE)
	leaf.length, leaf.yaw = math.Rand(MIN_LENGTH, MAX_LENGTH), math.Rand(0, 360)
	leaf.spin, leaf.color = math.Rand(-MAX_SPIN, MAX_SPIN), COLORS[math.random(#COLORS)]

	local light = render.ComputeLighting(leaf.pos, UP)
	leaf.light = math.Clamp((light.x + light.y + light.z) / 3, MIN_LIGHT, MAX_LIGHT)
end

local function drawLeaf(leaf)
	local yaw = math.rad(leaf.yaw + leaf.spin * (CurTime() - leaf.born))
	local x, y = math.cos(yaw) * leaf.length, math.sin(yaw) * leaf.length
	local pos = leaf.pos
	front:SetUnpacked(pos.x + x, pos.y + y, pos.z)
	back:SetUnpacked(pos.x - x, pos.y - y, pos.z)
	left:SetUnpacked(pos.x - y * WIDTH_PART, pos.y + x * WIDTH_PART, pos.z)
	right:SetUnpacked(pos.x + y * WIDTH_PART, pos.y - x * WIDTH_PART, pos.z)

	local tint, light = leaf.color, leaf.light
	color:SetUnpacked(tint.r * light, tint.g * light, tint.b * light, color.a)
	render.DrawQuad(front, right, back, left, color)
end

local function updateLeaf(leaf, river, eye, frame)
	local age = (CurTime() - leaf.born) / leaf.life
	if age >= 1 then return reset(leaf, river) end
	if leaf.pos:DistToSqr(eye) > CONFIG.LeavesDistance * CONFIG.LeavesDistance then return end

	local x, y, z = leaf.pos:Unpack()
	local flowX, flowY = Current:GetFlow(x, y, z)
	if not flowX then return reset(leaf, river) end

	leaf.pos:SetUnpacked(x + flowX * frame, y + flowY * frame, z)

	color.a = math.min(math.sin(age * math.pi) * 4, 1) * 255
	drawLeaf(leaf)
end

local function isNearRiver(river, eye)
	for _, point in ipairs(river.path) do
		local x, y, reach = point.x - eye.x, point.y - eye.y, CONFIG.LeavesDistance + point.width * 2
		if x * x + y * y < reach * reach then return true end
	end

	return false
end

hook.Add("PostDrawTranslucentRenderables", "aeris/current/draw-leaves", function(isDepth, isSkybox, isSkybox3D)
	local river = Current:GetRiver()
	if not river or isDepth or isSkybox or isSkybox3D then return end

	local eye = EyePos()
	if math.abs(eye.z - river.level) > CONFIG.LeavesDistance or not isNearRiver(river, eye) then return end

	render.SetColorMaterial()
	for i = 1, CONFIG.LeavesCount do
		leaves[i] = leaves[i] or {pos = Vector(), born = 0, life = 0}
		updateLeaf(leaves[i], river, eye, FrameTime())
	end
end)

