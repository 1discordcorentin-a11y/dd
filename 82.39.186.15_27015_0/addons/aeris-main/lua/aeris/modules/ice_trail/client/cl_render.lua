-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ice_trail/client/cl_render.lua
local IceTrail = Aeris.IceTrail
local CONFIG = IceTrail.Config
local CELL_SIZE = CONFIG.CellSize
local LIFT = CONFIG.SurfaceLift

local ICE = Material("aeris/ice_trail/ice")
local CRACKS = {
	Material("aeris/ice_trail/cracks1"),
	Material("aeris/ice_trail/cracks2"),
	(Material("aeris/ice_trail/cracks3")),
}
local FROST = Material("aeris/ice_trail/frost")
local SHADOW = Material("aeris/ice_trail/shadow")
local TEXTURE_SIZE = 256
local NEIGHBOR_REACH = 2
local BEVEL = 1.6
local BEVEL_DROP = 1.2
local THICKNESS = 8
local HALO_WIDTH = 13
local HALO_HEIGHT = 0.8
local HALO_ALPHA = 215
local SHADOW_SIZE = 42
local SHADOW_COLOR = Color(255, 255, 255, 190)
local SHADOW_HEIGHT = 0.3
local SHADOW_FADE_HEIGHT = 60
local MIN_LIGHT, MAX_LIGHT, LIGHT_GAMMA = 0.12, 1, 1 / 2.2
local SHADE_VARIATION = 0.14
local TOP_COLOR = {214, 236, 248}
local RIM_COLOR = {255, 255, 255}
local SIDE_COLOR = {96, 160, 205}
local SHADE_SEED, DELAY_SEED, TILT_SEED, SPIN_SEED = 211, 307, 401, 503

local GROW_TIME = 0.22
local GROW_SPREAD = 0.0018
local GROW_RISE = 7
local GROW_OVERSHOOT = 1.4
local CRACK_TIME = 1.5
local MELT_SPREAD = 0.45
local MELT_SINK = 7
local MELT_TILT = 14
local MELT_BOB, MELT_BOB_SPEED = 0.7, 5
local DRAW_DISTANCE_SQR = 4500 * 4500
local CLEAN_INTERVAL = 0.15
local UP = Vector(0, 0, 1)

local cells = IceTrail.Cells
local clamp, sin, min, max = math.Clamp, math.sin, math.min, math.max
local deg, atan = math.deg, math.atan
local pushMatrix, popMatrix = cam.PushModelMatrix, cam.PopModelMatrix
local polygons = {}
local polygonCount = 0
local MAX_POLYGONS = 6000

local function clipPolygon(points, nx, ny, limit)
	local clipped = {}
	local previous = points[#points]
	local previousSide = previous[1] * nx + previous[2] * ny - limit
	for _, point in ipairs(points) do
		local side = point[1] * nx + point[2] * ny - limit
		if side < 0 ~= (previousSide < 0) then
			local fraction = previousSide / (previousSide - side)
			clipped[#clipped + 1] = {
				previous[1] + (point[1] - previous[1]) * fraction,
				previous[2] + (point[2] - previous[2]) * fraction,
			}
		end
		if side < 0 then clipped[#clipped + 1] = point end

		previous, previousSide = point, side
	end

	return clipped
end

local function buildPolygon(cell)
	local size = CELL_SIZE * 2
	local points = {{size, size}, {size, -size}, {-size, -size}, {-size, size}}
	for cx = cell.cx - NEIGHBOR_REACH, cell.cx + NEIGHBOR_REACH do
		for cy = cell.cy - NEIGHBOR_REACH, cell.cy + NEIGHBOR_REACH do
			if cx == cell.cx and cy == cell.cy then continue end

			local x, y = IceTrail.GetSite(cx, cy)
			local dx, dy = x - cell.x, y - cell.y
			points = clipPolygon(points, dx, dy, (dx * dx + dy * dy) * 0.5)
		end
	end

	return points
end

local function getPolygon(cell)
	local points = polygons[cell.key]
	if points then return points end

	if polygonCount >= MAX_POLYGONS then polygons, polygonCount = {}, 0 end

	points = buildPolygon(cell)
	polygons[cell.key] = points
	polygonCount = polygonCount + 1

	return points
end

local function getLight(cell)
	local light = render.ComputeLighting(Vector(cell.x, cell.y, cell.z + CONFIG.StepDepth), UP)
	local function channel(value)
		return clamp(max(value, 0) ^ LIGHT_GAMMA, MIN_LIGHT, MAX_LIGHT)
	end

	return channel(light.x), channel(light.y), channel(light.z)
end

local function buildMesh(cell)
	local points = getPolygon(cell)
	local lightR, lightG, lightB = getLight(cell)
	local shade = 1 - IceTrail.Hash(cell.cx, cell.cy, SHADE_SEED) * SHADE_VARIATION
	local position = Vector()
	local offsetU, offsetV = cell.x / TEXTURE_SIZE, cell.y / TEXTURE_SIZE
	local function vertex(point, scale, z, color, slide)
		local x, y = point[1] * scale, point[2] * scale
		position:SetUnpacked(cell.x + x, cell.y + y, cell.z + LIFT + z)
		mesh.Position(position)
		mesh.Normal(UP)
		mesh.TexCoord(0, x / TEXTURE_SIZE + offsetU, y / TEXTURE_SIZE + offsetV + slide)
		mesh.Color(color[1] * shade * lightR, color[2] * shade * lightG, color[3] * shade * lightB, 255)
		mesh.AdvanceVertex()
	end

	local count = #points
	local plate = Mesh()
	mesh.Begin(plate, MATERIAL_TRIANGLES, count * 6)
	for i = 1, count do
		local a, b = points[i], points[i % count + 1]
		local scaleA = 1 - BEVEL / math.sqrt(a[1] * a[1] + a[2] * a[2])
		local scaleB = 1 - BEVEL / math.sqrt(b[1] * b[1] + b[2] * b[2])
		vertex(vector_origin, 0, 0, TOP_COLOR, 0)
		vertex(a, scaleA, 0, TOP_COLOR, 0)
		vertex(b, scaleB, 0, TOP_COLOR, 0)

		vertex(a, scaleA, 0, RIM_COLOR, 0)
		vertex(a, 1, -BEVEL_DROP, RIM_COLOR, 0)
		vertex(b, 1, -BEVEL_DROP, RIM_COLOR, 0)
		vertex(a, scaleA, 0, RIM_COLOR, 0)
		vertex(b, 1, -BEVEL_DROP, RIM_COLOR, 0)
		vertex(b, scaleB, 0, RIM_COLOR, 0)

		vertex(vector_origin, 0, -THICKNESS, SIDE_COLOR, 0)
		vertex(b, 1, -THICKNESS, SIDE_COLOR, 0)
		vertex(a, 1, -THICKNESS, SIDE_COLOR, 0)

		local slide = THICKNESS / TEXTURE_SIZE
		vertex(a, 1, -BEVEL_DROP, RIM_COLOR, 0)
		vertex(a, 1, -THICKNESS, SIDE_COLOR, slide)
		vertex(b, 1, -THICKNESS, SIDE_COLOR, slide)
		vertex(a, 1, -BEVEL_DROP, RIM_COLOR, 0)
		vertex(b, 1, -THICKNESS, SIDE_COLOR, slide)
		vertex(b, 1, -BEVEL_DROP, RIM_COLOR, 0)
	end
	mesh.End()

	return plate
end

local function buildHalo(cell)
	local points = getPolygon(cell)
	local lightR, lightG, lightB = getLight(cell)
	local position = Vector()
	local function vertex(point, isOuter)
		local scale = isOuter and 1 + HALO_WIDTH / math.sqrt(point[1] * point[1] + point[2] * point[2]) or 1
		local x, y = point[1] * scale, point[2] * scale
		position:SetUnpacked(cell.x + x, cell.y + y, cell.z + HALO_HEIGHT)
		mesh.Position(position)
		mesh.TexCoord(0, (x + cell.x) / TEXTURE_SIZE, (y + cell.y) / TEXTURE_SIZE)
		mesh.Color(255 * lightR, 255 * lightG, 255 * lightB, isOuter and 0 or HALO_ALPHA)
		mesh.AdvanceVertex()
	end

	local count = #points
	local halo = Mesh()
	mesh.Begin(halo, MATERIAL_TRIANGLES, count * 2)
	for i = 1, count do
		local a, b = points[i], points[i % count + 1]
		vertex(a, false)
		vertex(a, true)
		vertex(b, true)
		vertex(a, false)
		vertex(b, true)
		vertex(b, false)
	end
	mesh.End()

	return halo
end

local function getGrowth(cell, now)
	local progress = clamp((now - cell.born) / GROW_TIME, 0, 1)
	local eased = progress - 1

	return 1 + eased * eased * ((GROW_OVERSHOOT + 1) * eased + GROW_OVERSHOOT)
end

local function getMelt(cell, now)
	return clamp((now - cell.fade - cell.delay) / (CONFIG.MeltTime - MELT_SPREAD), 0, 1)
end

function IceTrail:OnCellFrozen(cell, distSqr)
	local now = UnPredictedCurTime()
	if not cell.plate then
		cell.plate = buildMesh(cell)
		cell.matrix = Matrix()
		cell.origin = Vector(cell.x, cell.y, cell.z + LIFT)
		cell.toCenter = -cell.origin
		cell.angles = Angle()
		cell.delay = self.Hash(cell.cx, cell.cy, DELAY_SEED) * MELT_SPREAD
		cell.tilt = (self.Hash(cell.cx, cell.cy, TILT_SEED) * 2 - 1) * MELT_TILT
		cell.spin = (self.Hash(cell.cx, cell.cy, SPIN_SEED) * 2 - 1) * MELT_TILT
		cell.born = now + math.sqrt(distSqr) * GROW_SPREAD
		self:OnCellAppeared(cell)
	elseif getMelt(cell, now) > 0 then
		cell.born = now - (1 - getMelt(cell, now)) * GROW_TIME * 0.5
	end

	cell.fade = now + CONFIG.Life
	cell.hasMelted = false
	cell.isStill = false
	cell.isEdge = true
end

function IceTrail:OnCellPurged(cell)
	cell.fade = min(cell.fade, UnPredictedCurTime() + cell.delay)
	cell.isStill = false
end

function IceTrail:OnCellRemoved(cell)
	if cell.plate then cell.plate:Destroy() end
	if cell.halo then cell.halo:Destroy() end
end

local function placeCell(cell, now)
	local growth, melt = getGrowth(cell, now), getMelt(cell, now)
	local scale = growth * (1 - melt * melt)
	if scale <= 0.01 then return false end

	local origin, angles, matrix = cell.origin, cell.angles, cell.matrix
	local wobble = melt > 0 and sin(now * MELT_BOB_SPEED + cell.delay * 40) or 0
	origin.z = cell.z + LIFT - max(1 - growth, 0) * GROW_RISE - melt * MELT_SINK + wobble * MELT_BOB * (1 - melt)
	local lift, slopeX, slopeY = 0, 0, 0
	if Aeris.Waves then lift, slopeX, slopeY = Aeris.Waves.GetPlane(cell.x, cell.y, cell.z) end
	origin.z = origin.z + lift
	angles:SetUnpacked(
		cell.tilt * melt - deg(atan(slopeX)),
		cell.spin * melt,
		cell.spin * melt * wobble + deg(atan(slopeY))
	)
	matrix:Identity()
	matrix:SetTranslation(origin)
	matrix:SetAngles(angles)
	matrix:SetScale(Vector(scale, scale, 1))
	matrix:Translate(cell.toCenter)
	cell.isStill = growth == 1 and now > cell.born + GROW_TIME and melt == 0 and lift == 0

	return true
end

local function drawMesh(cell, target)
	if cell.isStill then return target:Draw() end

	pushMatrix(cell.matrix, true)
	target:Draw()
	popMatrix()
end

local crackQueues = {{}, {}, {}}
local haloQueue = {}

local function drawQueue(queue, material, field)
	if #queue == 0 then return end

	render.SetMaterial(material)
	for i, cell in ipairs(queue) do
		drawMesh(cell, cell[field])
		queue[i] = nil
	end
end

local function drawCells(eye, forward)
	local now = UnPredictedCurTime()
	render.SetMaterial(ICE)
	for _, cell in pairs(cells) do
		local dx, dy, dz = cell.x - eye.x, cell.y - eye.y, cell.z - eye.z
		local ahead = dx * forward.x + dy * forward.y + dz * forward.z
		if ahead < -CELL_SIZE or dx * dx + dy * dy > DRAW_DISTANCE_SQR then continue end
		if cell.isStill and now < cell.fade or placeCell(cell, now) then
			drawMesh(cell, cell.plate)

			local age = (now - cell.fade - cell.delay + CRACK_TIME) / CRACK_TIME
			if age > 0 then
				local queue = crackQueues[min(math.ceil(age * #CRACKS), #CRACKS)]
				queue[#queue + 1] = cell
			end
			if cell.isEdge then
				cell.halo = cell.halo or buildHalo(cell)
				haloQueue[#haloQueue + 1] = cell
			end
		end
	end
end

local function drawShadows()
	render.SetMaterial(SHADOW)
	for _, ply in player.Iterator() do
		if ply:IsDormant() or ply:Alive() == false or ply:GetNoDraw() then continue end

		local pos = ply:GetPos()
		local surface = IceTrail:GetCellSurface(pos)
		if not surface then continue end

		local height = pos.z - surface - LIFT
		if height < -LIFT or height > SHADOW_FADE_HEIGHT then continue end

		SHADOW_COLOR.a = 190 * (1 - height / SHADOW_FADE_HEIGHT)
		pos.z = surface + LIFT + SHADOW_HEIGHT + (Aeris.Waves and Aeris.Waves.GetPlane(pos.x, pos.y, surface) or 0)
		render.DrawQuadEasy(pos, UP, SHADOW_SIZE, SHADOW_SIZE, SHADOW_COLOR, 0)
	end
end

hook.Add("PostDrawOpaqueRenderables", "aeris/ice-trail/draw-ice", function(isDepth, isSkybox)
	if isDepth or isSkybox or next(cells) == nil then return end

	drawCells(EyePos(), EyeVector())
	for stage, queue in ipairs(crackQueues) do drawQueue(queue, CRACKS[stage], "plate") end
	drawQueue(haloQueue, FROST, "halo")
	drawShadows()
end)

local function isEdge(cell, now)
	for cx = cell.cx - 1, cell.cx + 1 do
		for cy = cell.cy - 1, cell.cy + 1 do
			local neighbor = cells[IceTrail.GetKey(cx, cy)]
			if not neighbor or now > neighbor.fade then return true end
		end
	end

	return false
end

timer.Create("aeris/ice-trail/clean-cells", CLEAN_INTERVAL, 0, function()
	local now = UnPredictedCurTime()
	for key, cell in pairs(cells) do
		cell.isEdge = isEdge(cell, now)
		if not cell.hasMelted and now > cell.fade + cell.delay then
			cell.hasMelted = true
			IceTrail:OnCellMelting(cell)
		end
		if now > cell.fade + CONFIG.MeltTime then IceTrail:RemoveCell(key) end
	end
end)

hook.Add("PostCleanupMap", "aeris/ice-trail/clear-cells", function()
	for key in pairs(cells) do IceTrail:RemoveCell(key) end
end)

