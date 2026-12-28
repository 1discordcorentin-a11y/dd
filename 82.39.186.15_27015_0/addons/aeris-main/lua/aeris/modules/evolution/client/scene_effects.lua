-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/client/scene_effects.lua
local SCENE = Aeris.Evolution.Scene
local CFG = SCENE.Config
local smooth = SCENE.Smooth

local GRID_CELLS, GRID_REACH, GRID_LIFT = 10, 2.6, 3
local GROUND_STEP, GROUND_DROP = 50, 70
local SWITCH_STEP = 20
local RIBBON_POINTS, FAR_RIBBON_POINTS, RIBBON_TAIL = 24, 10, 0.42
local MAX_RIBBONS = 16
local AURA = {{1.02, 0.42}, {1.06, 0.3}, {1.11, 0.19}, {1.18, 0.1}}
local CORE_TINT, CORE_LIGHT, RIM_LIGHT = 0.26, 0.95, 0.85
local BOX_NORMALS = {
	[0] = Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1),
}
local NOISE_SCALE = 2.5
local EDGE_WIDTH = 0.07
local LIGHT_KEY = 5890
local DIM_COLOR = Color(6, 10, 34)
local UP = Vector(0, 0, 1)

local Rand, Clamp, sin, cos, pi = math.Rand, math.Clamp, math.sin, math.cos, math.pi

local images, coat, edge
local emitter

local function createGlow(sName, sFlags)
	local material = CreateMaterial("aeris_evolution_" .. sName, "UnlitGeneric", {
		["$basetexture"] = "color/white",
		["$additive"] = 1,
		["$translucent"] = 1,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$nocull"] = 1,
	})
	local image = Material(CFG.ImageFolder .. sName .. ".png", sFlags)
	material:SetTexture("$basetexture", image:GetTexture("$basetexture"))

	return material
end

local function createCoat(sName)
	local material = CreateMaterial("aeris_evolution_" .. sName, "VertexLitGeneric", {
		["$basetexture"] = "color/white",
		["$alphatest"] = 1,
		["$alphatestreference"] = 0.5,
		["$nocull"] = 1,
		["$model"] = 1,
	})
	local noise = Material(CFG.ImageFolder .. "bruit.png", "noclamp smooth mips")
	local scale = Matrix()
	scale:SetScale(Vector(NOISE_SCALE, NOISE_SCALE, 1))
	material:SetTexture("$basetexture", noise:GetTexture("$basetexture"))
	material:SetMatrix("$basetexturetransform", scale)

	return material
end

local function loadImages()
	if images then return end

	images = {}
	for _, sName in ipairs(CFG.Images) do
		images[sName] = createGlow(sName, sName == "ruban" and "noclamp smooth mips" or "smooth mips")
	end
	coat, edge = createCoat("enveloppe"), createCoat("lisiere")
	images.plein = CreateMaterial("aeris_evolution_plein", "VertexLitGeneric", {
		["$basetexture"] = "color/white",
		["$model"] = 1,
	})
	images.aura = CreateMaterial("aeris_evolution_aura", "VertexLitGeneric", {
		["$basetexture"] = "color/white",
		["$model"] = 1,
		["$additive"] = 1,
		["$translucent"] = 1,
	})
end

local function findGround(scene, x, y)
	local spot = scene.pos + Vector(x, y, 0)
	if scene.isFloating then return {pos = spot, isFound = true} end

	local trace = util.TraceLine({
		start = spot + UP * GROUND_STEP,
		endpos = spot - UP * GROUND_DROP,
		mask = MASK_NPCWORLDSTATIC,
	})

	local isObstacle = trace.StartSolid or trace.HitPos.z > spot.z + SWITCH_STEP
	if isObstacle and scene.cfg == SCENE.Switch then return {pos = spot + UP * GRID_LIFT, isFound = true} end

	return {pos = trace.HitPos + UP * GRID_LIFT, isFound = trace.Hit and trace.StartSolid == false}
end

local function buildGrid(scene)
	local reach = scene.cfg == SCENE.Switch and math.max(scene.oldReach, scene.newReach) or scene.newReach
	local half = reach * GRID_REACH
	local grid = {cell = half * 2 / GRID_CELLS}
	for ix = 0, GRID_CELLS do
		grid[ix] = {}
		for iy = 0, GRID_CELLS do
			local x, y = ix * grid.cell - half, iy * grid.cell - half
			local point = findGround(scene, x, y)
			point.x, point.y = x, y
			grid[ix][iy] = point
		end
	end

	return grid
end

function SCENE:PrepareEffects(scene)
	loadImages()
	scene.grid = buildGrid(scene)
	scene.gridHeight = scene.pos.z
end

local quads = {}

local function addVertex(point, scale, turnX, turnY, color, alpha, lift)
	local u, v = point.x * turnX - point.y * turnY, point.x * turnY + point.y * turnX
	mesh.Position(lift ~= 0 and point.pos + Vector(0, 0, lift) or point.pos)
	mesh.TexCoord(0, u * scale + 0.5, v * scale + 0.5)
	mesh.Color(color.r, color.g, color.b, alpha)
	mesh.AdvanceVertex()
end

local function drawOnGround(scene, sImage, radius, angle, color, alpha)
	if alpha < 2 or radius < 1 then return end

	local grid, count = scene.grid, 0
	local limit = (radius + grid.cell * 0.75) ^ 2
	for ix = 0, GRID_CELLS - 1 do
		for iy = 0, GRID_CELLS - 1 do
			local a, b, c, d = grid[ix][iy], grid[ix + 1][iy], grid[ix + 1][iy + 1], grid[ix][iy + 1]
			local x, y = a.x + grid.cell * 0.5, a.y + grid.cell * 0.5
			if x * x + y * y < limit and a.isFound and b.isFound and c.isFound and d.isFound then
				quads[count + 1], quads[count + 2], quads[count + 3], quads[count + 4] = a, b, c, d
				count = count + 4
			end
		end
	end
	if count == 0 then return end

	local scale, turnX, turnY = 0.5 / radius, cos(angle), sin(angle)
	local lift = scene.isFloating and scene.pos.z - scene.gridHeight or 0
	render.SetMaterial(images[sImage])
	mesh.Begin(MATERIAL_QUADS, count / 4)
	for i = 1, count do
		addVertex(quads[i], scale, turnX, turnY, color, alpha, lift)
	end
	mesh.End()
end

local function drawSwitchCircle(scene, state)
	local color, radius = scene.colors[1], state.reach * 1.15
	local open = math.ease.OutCubic(Clamp(state.age / 0.5, 0, 1))
	local alpha = smooth(0, 0.3, state.age) * (1 - smooth(0, 0.6, state.after))
	drawOnGround(scene, "sceau", radius * open, state.age * 1.4, color, 255 * alpha)
	drawOnGround(scene, "halo", radius * 1.4 * open, 0, color, 90 * alpha)
	if not state.isBurst then return end

	local part = Clamp(state.after / 0.7, 0, 1)
	local reach = scene.newReach * Lerp(math.ease.OutCubic(part), 0.6, 1.9)
	drawOnGround(scene, "onde", reach, 0, color, 170 * (1 - part) ^ 1.4)
end

local function drawCircles(scene, state)
	local first, second = scene.colors[1], scene.colors[2]
	local age, base = state.age, state.reach * 1.25
	local open = math.ease.OutBack(Clamp(age / 0.8, 0, 1))
	local alpha = 255 * smooth(0, 0.5, age) * (1 - smooth(0.1, 0.9, state.after))
	local beat = 1 + 0.03 * sin(age * 7) * state.power
	local spin = age * 0.5 + 1.6 * smooth(CFG.Coat, CFG.Burst, age) ^ 2 * age * 0.4

	drawOnGround(scene, "cercle", base * open * beat + state.after * 160, spin, first, alpha)
	drawOnGround(scene, "sceau", base * 0.74 * open, -spin * 1.3, second, alpha * 0.8)
	drawOnGround(scene, "halo", base * 1.6 * open, 0, first, alpha * (0.3 + 0.3 * state.power))
	if not state.isBurst then return end

	local full = scene.newReach * GRID_REACH
	for wave = 0, 2 do
		local part = Clamp((state.after - wave * 0.16) / 0.95, 0, 1)
		local reach = full * math.ease.OutCubic(part)
		drawOnGround(scene, "onde", reach, wave * 2, wave == 1 and second or color_white, 255 * (1 - part) ^ 1.4)
	end
	drawOnGround(scene, "halo", full, 0, first, 150 * state.fade * smooth(0, 0.1, state.after) * (1 - state.after / 4.6))
end

local function setCoatLight(center, eye, core, rim)
	local view = (eye - center):GetNormalized()
	for side = 0, 5 do
		local facing = smooth(-0.1, 1, BOX_NORMALS[side]:Dot(view))
		local power = Lerp(facing, RIM_LIGHT, CORE_LIGHT) / 255
		render.SetModelLighting(
			side,
			Lerp(facing, rim.r, core.r) * power,
			Lerp(facing, rim.g, core.g) * power,
			Lerp(facing, rim.b, core.b) * power
		)
	end
end

local function drawCoat(ent, amount, center, eye, colors)
	if amount <= 0 then return end

	local core = color_white:Lerp(colors[1], CORE_TINT)
	render.SuppressEngineLighting(true)
	if amount >= 1 then
		setCoatLight(center, eye, core, colors[1])
		render.MaterialOverride(images.plein)
		ent:DrawModel()
	else
		local reference = 1 - amount
		edge:SetFloat("$alphatestreference", math.max(reference - EDGE_WIDTH, 0.01))
		coat:SetFloat("$alphatestreference", math.max(reference, 0.01))
		setCoatLight(center, eye, colors[1], colors[2])
		render.MaterialOverride(edge)
		ent:DrawModel()
		setCoatLight(center, eye, core, colors[1])
		render.MaterialOverride(coat)
		ent:DrawModel()
	end
	render.MaterialOverride()
	render.SuppressEngineLighting(false)
end

local function drawAura(scene, state, scale, colors)
	local strength = state.isBurst and state.coat or state.coat * (0.55 + 0.45 * state.morph)
	strength = strength * scene.cfg.Effects.Aura
	if strength <= 0.02 then return end

	local ent = state.form.ent
	local pulse = 1 + 0.25 * sin(state.age * 11)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(colors[1].r / 255, colors[1].g / 255, colors[1].b / 255)
	render.MaterialOverride(images.aura)
	render.CullMode(MATERIAL_CULLMODE_CW)
	render.OverrideDepthEnable(true, false)
	for _, layer in ipairs(AURA) do
		local grow = 1 + (layer[1] - 1) * pulse
		ent:SetModelScale(scale * grow, 0)
		ent:SetPos(scene.pos - UP * state.height * 0.5 * (grow - 1))
		ent:SetupBones()
		render.SetBlend(layer[2] * strength)
		ent:DrawModel()
	end
	render.SetBlend(1)
	render.OverrideDepthEnable(false, false)
	render.CullMode(MATERIAL_CULLMODE_CCW)
	render.MaterialOverride()
	render.SuppressEngineLighting(false)
	ent:SetPos(scene.pos)
	ent:SetModelScale(scale, 0)
	ent:SetupBones()
end

local function drawForm(scene, state, eye)
	local form = state.isBurst and scene.new or state.form
	local ent, scale = form.ent, state.isBurst and 1 or state.scale
	local center = scene.pos + UP * state.height * 0.5
	ent:SetModelScale(scale, 0)
	ent:SetupBones()
	if state.coat < 1 then ent:DrawModel() end
	drawCoat(ent, state.coat, center, eye, scene.colors)
	if scene.isDetailed then drawAura(scene, state, scale, scene.colors) end
end

local function drawBillboard(sImage, center, size, angle, color, alpha)
	if alpha < 2 then return end

	render.SetMaterial(images[sImage])
	render.DrawQuadEasy(center, (EyePos() - center):GetNormalized(), size, size, ColorAlpha(color, alpha), angle)
end

local function drawSwitchGlow(scene, state, eye)
	local size = math.max(state.height, state.radius * 1.6)
	local center = scene.pos + scene.sway + UP * state.height * 0.5
	local behind = center + (center - eye):GetNormalized() * state.radius * 1.1
	local shine = state.isBurst and 1 - smooth(0, 0.6, state.after) or state.power * (0.4 + 0.6 * state.morph)
	drawBillboard("halo", behind, size * 2.3, 0, scene.colors[1], 130 * shine)
end

local function drawBackLight(scene, state, eye)
	local size = math.max(state.height, state.radius * 1.6)
	local center = scene.pos + scene.sway + UP * state.height * 0.5
	local behind = center + (center - eye):GetNormalized() * state.radius * 1.1
	local glow = state.power * smooth(CFG.Coat, CFG.Morph, state.age)
	local shine = state.isBurst and (1 - smooth(0, 2.4, state.after)) * state.fade or glow * (0.35 + 0.65 * state.morph)
	local reach = size * (2.4 + 1.8 * state.morph) + 200 * math.ease.OutQuad(Clamp(state.after / 0.5, 0, 1))

	cam.IgnoreZ(SCENE:HasCameraOn(scene) and scene.surface == nil)
	drawBillboard("halo", behind, reach * 1.2, 0, scene.colors[1], 230 * shine)
	drawBillboard("rayons", behind, reach, state.age * 14, scene.colors[1], 200 * shine)
	drawBillboard("rayons", behind, reach * 0.8, 70 - state.age * 21, color_white, 150 * shine)
	cam.IgnoreZ(false)
end

local function drawFlash(scene, state)
	if not state.isBurst or state.after > 0.7 then return end

	local center = scene.pos + UP * state.height * 0.5
	local part = 1 - state.after / 0.7
	local size = math.max(state.height, state.radius) * (4 + 5 * math.ease.OutCubic(1 - part))
	drawBillboard("halo", center, size, 0, color_white, 255 * part ^ 1.5)
	drawBillboard("etoile", center, size * 1.3, 0, color_white, 255 * part ^ 3)

	render.SetMaterial(images.ruban)
	local top = scene.pos + UP * state.height * 7
	local width = state.radius * 2.6 * part ^ 0.7
	local scroll = -state.age * 2
	render.DrawBeam(scene.pos, top, width, scroll, scroll + 2, ColorAlpha(scene.colors[1], 255 * part))
	render.DrawBeam(scene.pos, top, width * 0.45, scroll * 1.7, scroll * 1.7 + 2, ColorAlpha(color_white, 255 * part))
end

local function addRibbon(scene, now, isOutward)
	if #scene.ribbons >= MAX_RIBBONS then return end

	scene.ribbons[#scene.ribbons + 1] = {
		start = now,
		life = (isOutward and Rand(0.55, 0.95) or Rand(0.95, 1.5)) * scene.cfg.Effects.RibbonLife,
		angle = Rand(0, 2 * pi),
		turns = (math.random(2) == 1 and 1 or -1) * (isOutward and Rand(0.15, 0.45) or Rand(0.8, 1.5)),
		wide = Rand(1.1, 1.9),
		close = Rand(0.35, 0.85),
		top = isOutward and Rand(-0.4, 1.3) or Rand(0.75, 1.25),
		lean = Angle(Rand(-16, 16), 0, Rand(-16, 16)),
		width = Rand(0.06, 0.15),
		color = scene.colors[math.random(2)],
		isOutward = isOutward,
	}
end

local function getRibbonPoint(ribbon, part, height, radius)
	local angle = ribbon.angle + ribbon.turns * 2 * pi * part
	local reach, z
	if ribbon.isOutward then
		reach = radius * (0.4 + 3.4 * math.ease.OutQuad(part))
		z = height * (0.5 + ribbon.top * part - 0.9 * part * part)
	else
		reach = radius * Lerp(math.ease.OutQuad(part), ribbon.wide, ribbon.close) + radius * 0.35 * sin(pi * part)
		z = height * ribbon.top * part ^ 1.25
	end
	local offset = Vector(cos(angle) * reach, sin(angle) * reach, z)
	offset:Rotate(ribbon.lean)

	return offset
end

local function drawRibbons(scene, state, now)
	local effects = scene.cfg.Effects
	local height, radius = state.height, math.max(state.radius, state.height * 0.3)
	local reach, wide = radius * effects.RibbonReach, (height + radius) * effects.RibbonWidth
	local points = scene.isDetailed and RIBBON_POINTS or FAR_RIBBON_POINTS
	render.SetMaterial(images.ruban)
	for _, ribbon in ipairs(scene.ribbons) do
		local head = (now - ribbon.start) / ribbon.life * (1 + RIBBON_TAIL)
		local width = ribbon.width * wide * (ribbon.isOutward and 1.3 or 1)
		render.StartBeam(points)
		for i = 0, points - 1 do
			local along = i / (points - 1)
			local part = Clamp(head - RIBBON_TAIL * along, 0, 1)
			local taper = sin(pi * along ^ 0.6) * smooth(0, 0.12, part) * (1 - smooth(0.82, 1, part))
			local point = scene.pos + getRibbonPoint(ribbon, part, height, reach)
			local color = ColorAlpha(ribbon.color, 255 * taper)
			render.AddBeam(point, width * (0.25 + 0.75 * taper), along * 1.2 - now * 1.6, color)
		end
		render.EndBeam()
	end
end

local function countDue(scene, key, rate)
	local due = (scene.due[key] or 0) + rate * FrameTime()
	scene.due[key] = due % 1

	return math.floor(due)
end

local function addParticle(sImage, position, velocity, life, size, color, gravity)
	local particle = emitter:Add(images[sImage], position)
	if not particle then return end

	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartAlpha(255)
	particle:SetEndAlpha(0)
	particle:SetStartSize(size)
	particle:SetEndSize(0)
	particle:SetRoll(Rand(0, 360))
	particle:SetGravity(Vector(0, 0, gravity))
	particle:SetColor(color.r, color.g, color.b)

	return particle
end

local function gather(scene, state, detail)
	local height, radius = state.height, math.max(state.radius, state.height * 0.35)
	local target, effects = scene.pos + UP * height * 0.5, scene.cfg.Effects
	for _ = 1, countDue(scene, "gather", effects.Gather * state.power * detail) do
		local angle, life = Rand(0, 2 * pi), Rand(0.5, 1)
		local reach = radius * Rand(1.8, 3.2)
		local from = scene.pos + Vector(cos(angle) * reach, sin(angle) * reach, Rand(0, height * 1.2))
		local pull = (target - from) / life
		local spin = pull:Cross(UP) * 0.35
		addParticle(math.random(4) == 1 and "etoile" or "halo", from, pull + spin, life, height * Rand(0.02, 0.05),
			scene.colors[math.random(2)], 0)
	end
	for _ = 1, countDue(scene, "rise", effects.Rise * state.power * detail) do
		local angle, reach = Rand(0, 2 * pi), state.reach * 1.2 * math.sqrt(Rand(0, 1))
		local from = scene.pos + Vector(cos(angle) * reach, sin(angle) * reach, 2)
		local lift, size = UP * height * Rand(0.5, 1.5), height * Rand(0.015, 0.04)
		addParticle("halo", from, lift, Rand(0.6, 1.2), size, scene.colors[1], 0)
	end
end

local function sparkle(scene, state, detail)
	local radius, height = state.radius, state.height
	for _ = 1, countDue(scene, "sparkle", scene.cfg.Effects.Sparkle * state.fade * detail) do
		local angle, reach = Rand(0, 2 * pi), radius * Rand(0.5, 1.5)
		local from = scene.pos + Vector(cos(angle) * reach, sin(angle) * reach, Rand(0, height * 1.1))
		local star = addParticle("etoile", from, UP * Rand(4, 22), Rand(0.35, 0.8), height * Rand(0.05, 0.12), color_white, 0)
		if star then star:SetRoll(0) end
	end
end

function SCENE:BurstEffects(scene)
	if scene.distance > CFG.ViewDistance then return end

	emitter = emitter or ParticleEmitter(scene.pos)
	emitter:SetNoDraw(true)
	scene.ribbons = {}
	local now, height, radius = CurTime(), scene.new.size.height, scene.new.size.radius
	local center, force = scene.pos + UP * height * 0.5, math.max(height, radius)
	local detail, effects = scene.isDetailed and 1 or 0.3, scene.cfg.Effects
	for _ = 1, effects.BurstRibbons * detail do
		addRibbon(scene, now, true)
	end
	for _ = 1, effects.Sparks * detail do
		local way = VectorRand():GetNormalized()
		way.z = math.abs(way.z) * 1.2 - 0.15
		local spark = addParticle(math.random(3) == 1 and "etoile" or "halo", center + way * radius * 0.6,
			way * force * Rand(1.5, 6) * effects.SparkForce, Rand(0.7, 1.7), height * Rand(0.03, 0.1),
			scene.colors[math.random(2)], -force * 2)
		if spark then
			spark:SetAirResistance(60)
			spark:SetCollide(true)
			spark:SetBounce(0.35)
		end
	end
	for _ = 1, effects.Petals * detail do
		local way = VectorRand() * radius * 2.4
		local from = center + Vector(way.x, way.y, height * Rand(0.2, 1.1))
		local petal = addParticle("etoile", from, way * 0.4 + UP * height * 0.3, Rand(1.8, 3),
			height * Rand(0.04, 0.09), color_white, -height * 0.35)
		if petal then
			petal:SetAirResistance(40)
			petal:SetRollDelta(Rand(-2, 2))
		end
	end
	if scene.cfg == SCENE.Switch then return end

	util.ScreenShake(scene.pos, 5, 9, 0.8, force * 8)
end

local function light(scene, state)
	local source = DynamicLight(LIGHT_KEY + scene.ply:EntIndex())
	if not source then return end

	local color = scene.colors[1]
	local flash = state.isBurst and 5 * (1 - smooth(0, 0.8, state.after)) + 1.2 * state.fade or 0
	source.pos = scene.pos + UP * state.height * 0.7
	source.r, source.g, source.b = color.r, color.g, color.b
	source.brightness = 2.4 * state.power + flash
	source.size = (state.reach * 5 + 120) * (0.6 + 0.4 * state.power + 0.4 * math.min(flash, 1))
	source.decay = 1000
	source.dietime = CurTime() + 0.2
end

function SCENE:UpdateEffects(scene, state, now)
	for i = #scene.ribbons, 1, -1 do
		if now - scene.ribbons[i].start > scene.ribbons[i].life then table.remove(scene.ribbons, i) end
	end
	if scene.distance > CFG.ViewDistance or FrameTime() <= 0 then return end

	emitter = emitter or ParticleEmitter(scene.pos)
	emitter:SetNoDraw(true)
	local detail = scene.isDetailed and 1 or 0.3
	if state.isBurst then
		sparkle(scene, state, detail)
	else
		gather(scene, state, detail)
		local rate, begin = scene.cfg.Effects.Ribbons, scene.cfg.Effects.RibbonStart
		local ribbons = Lerp(state.morph, rate[1], rate[2]) * smooth(begin[1], begin[2], state.age)
		for _ = 1, countDue(scene, "ribbon", ribbons * detail) do
			addRibbon(scene, now)
		end
	end
	if scene.isDetailed and scene.cfg == CFG then light(scene, state) end
end

function SCENE:StopEffects()
	if not emitter then return end

	emitter:Finish()
	emitter = nil
end

local function dim(amount)
	if amount <= 0 or render.GetRenderTarget() then return end

	cam.Start2D()
		surface.SetDrawColor(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 255 * amount)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
end

local function drawScene(scene, now, eye)
	local state, isSwitch = SCENE:GetState(scene, now), scene.cfg == SCENE.Switch
	local drawGround = isSwitch and drawSwitchCircle or drawCircles
	local drawBehind = isSwitch and drawSwitchGlow or drawBackLight
	drawGround(scene, state)
	if not scene.released then
		drawBehind(scene, state, eye)
		drawForm(scene, state, eye)
	end
	drawRibbons(scene, state, now)
	if not isSwitch then drawFlash(scene, state) end
end

hook.Add("PostDrawTranslucentRenderables", "aeris/evolution/draw-scenes", function(isDepth, isSkybox, isSkybox3D)
	if next(SCENE.List) == nil or isDepth or isSkybox or isSkybox3D then return end

	local now, eye = CurTime(), EyePos()
	dim(SCENE:GetDim(now))
	for _, scene in pairs(SCENE.List) do
		if IsValid(scene.ply) and scene.pos:DistToSqr(eye) < CFG.ViewDistance ^ 2 then drawScene(scene, now, eye) end
	end
	if emitter then emitter:Draw() end
end)

