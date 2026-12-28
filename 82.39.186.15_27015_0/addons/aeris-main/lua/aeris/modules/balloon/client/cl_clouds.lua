-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/client/cl_clouds.lua
local STATES = Aeris.Balloon.States

local BALLOON_CLASS = "ent_aeris_balloon"
local SPHERE_LIFT = Vector(0, 0, 250)
local SPHERE_RADIUS = 520
local SPHERE_STEPS = 24
local RIDE_PUFFS = 44
local RIDE_HEIGHT = 700
local RIDE_SPEED = 260
local RIDE_SCALE = 1.9
local PLUME_PUFFS = 26
local PLUME_SIZE = 460
local PLUME_REACH = 230
local PLUME_HEIGHT = 560
local PLUME_OPACITY = 0.95
local PLUME_FRONT = 340

local puffPlace, puffFront = Vector(), Vector()
local FLAT = CreateMaterial("aeris_balloon_fog", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$translucent"] = 1,
	["$nocull"] = 1
})

local tint = Color(255, 255, 255)
local base = Color(255, 255, 255)
local ridePuffs, plumePuffs = {}, {}

for index = 1, RIDE_PUFFS do
	local angle = index * 2.4
	local radius = 210 + (index * 37) % 190
	ridePuffs[index] = {
		x = math.cos(angle) * radius,
		y = math.sin(angle) * radius,
		phase = (index * 0.618) % 1,
		size = 260 + (index * 53) % 200,
		picture = index
	}
end

for index = 1, PLUME_PUFFS do
	local angle = index * 2.4
	local height = index / PLUME_PUFFS
	local reach = (1 - height * 0.6) * PLUME_REACH
	plumePuffs[index] = {
		x = math.cos(angle) * reach,
		y = math.sin(angle) * reach,
		height = height,
		size = PLUME_SIZE * (0.75 + (index * 0.37) % 0.5),
		picture = index
	}
end

local function setTint(alpha)
	local color = Aeris.Balloon.GetCloudColor()
	tint:SetUnpacked(255 * color.x, 255 * color.y, 255 * color.z, 255 * alpha)
	base:SetUnpacked(214 * color.x, 226 * color.y, 240 * color.z, 255 * alpha)
end

local function drawRide(balloon, amount)
	local pos = balloon:GetPos()
	setTint(amount)
	render.SetMaterial(FLAT)
	render.CullMode(MATERIAL_CULLMODE_CW)
	render.DrawSphere(pos + SPHERE_LIFT, SPHERE_RADIUS, SPHERE_STEPS, SPHERE_STEPS, base)
	render.CullMode(MATERIAL_CULLMODE_CCW)

	local direction = Aeris.Balloon.IsRising(balloon) and -1 or 1
	for _, puff in ipairs(ridePuffs) do
		local phase = (puff.phase + direction * CurTime() * RIDE_SPEED / RIDE_HEIGHT) % 1
		setTint(amount * math.sin(phase * math.pi))
		render.SetMaterial(Aeris.Balloon.GetPuffMaterial(puff.picture))
		render.DrawSprite(
			pos + Vector(puff.x, puff.y, phase * RIDE_HEIGHT - RIDE_HEIGHT * 0.4), puff.size * RIDE_SCALE, puff.size * RIDE_SCALE, tint
		)
	end
end

local function drawPlume(dock, near, eye)
	local pos = Aeris.Balloon.GetTransferPos(dock)
	local low = dock.layerZ and dock.layerZ - pos.z or 0
	local rise = math.ease.OutQuad(near)
	setTint(math.min(near * 1.8, 1) * PLUME_OPACITY)
	for _, puff in ipairs(plumePuffs) do
		local lift = Lerp(puff.height * rise, low, PLUME_HEIGHT)
		local size = puff.size * (0.6 + 0.4 * rise)
		render.SetMaterial(Aeris.Balloon.GetPuffMaterial(puff.picture))
		puffPlace:SetUnpacked(puff.x, puff.y, lift)
		puffPlace:Add(pos)
		puffFront:Set(eye)
		puffFront:Sub(puffPlace)
		puffFront:Normalize()
		puffFront:Mul(PLUME_FRONT)
		puffPlace:Add(puffFront)
		render.DrawSprite(puffPlace, size, size, tint)
	end
end

local function drawPlumes(balloon, near, eye)
	local docks = Aeris.Balloon.GetMap().Lines[balloon:GetLine()]
	for _, dock in ipairs(docks) do drawPlume(dock, near, eye) end
end

hook.Add("PostDrawTranslucentRenderables", "aeris/balloon/draw-clouds", function(isDepth, isSkybox)
	local map = Aeris.Balloon.GetMap()
	if isDepth or isSkybox or not map then return end

	local eye = EyePos()
	for _, crater in ipairs(map.Craters) do Aeris.Balloon.DrawLayer(crater, eye) end

	local ride = Aeris.Balloon.GetRide(LocalPlayer())
	for _, balloon in ipairs(Aeris.GetByClass(BALLOON_CLASS)) do
		if not IsValid(balloon) or balloon:GetState() ~= STATES.FLYING then continue end

		local amount, near = Aeris.Balloon.GetCloud(balloon)
		local isInside = balloon == ride and eye:DistToSqr(balloon:GetPos() + SPHERE_LIFT) < SPHERE_RADIUS ^ 2
		if isInside and amount > 0 then
			drawRide(balloon, amount)
		elseif not isInside and near > 0 then
			drawPlumes(balloon, near, eye)
		end
	end
end)

