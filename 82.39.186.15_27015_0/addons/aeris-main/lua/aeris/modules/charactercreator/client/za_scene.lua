-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/za_scene.lua
Aeris.ZA.Scene = Aeris.ZA.Scene or {}

local Scene = Aeris.ZA.Scene
local Corps = Aeris.ZA.Corps
local CONFIG = Aeris.ZA.Config
local FOV = 30
local MOVE_SPEED = 6
local TURN_SPEED = 9
local ZOOM_MIN, ZOOM_MAX = 0.55, 1.5
local ZOOM_STEP = 0.1
local WALK_TIME = 0.75
local KEY_LIGHT = Vector(0.56, 0.54, 0.51)
local SIDE_LIGHT = Vector(0.3, 0.34, 0.42)
local BACK_LIGHT = Vector(0.5, 0.52, 0.56)
local AMBIENT = Vector(0.4, 0.41, 0.44)
local SHADOW_COLOR = Color(8, 20, 40, 120)
local SHADOW_SIZE = 30
local POKEMON_HEIGHT, POKEMON_WIDTH = 72, 46
local MAT_SHADOW = Material("decals/simpleshadow")

local VIEWS = Aeris.ZA.VIEWS

function Scene.GetSpot()
	return CONFIG.Scenes[game.GetMap()] or {pos = LocalPlayer():GetPos(), yaw = LocalPlayer():EyeAngles().y}
end

function Scene.Open()
	if Scene.isOpen then return end

	local spot = Scene.GetSpot()
	Scene.isOpen = true
	Scene.pos, Scene.yaw = spot.pos, spot.yaw
	Scene.actors = {}
	Scene.zoom, Scene.shift, Scene.turn = 1, 0, 0
	Scene.focus = nil
	Scene.view = "groupe"
	Scene.camera = nil
end

function Scene.Clear()
	for _, actor in ipairs(Scene.actors or {}) do
		Corps.Clear(actor.ent)
		actor.ent:Remove()
	end
	Scene.actors = {}
end

function Scene.Close()
	if not Scene.isOpen then return end

	Scene.Clear()
	Scene.isOpen = false
end

local function hide(ent)
	ent:SetNoDraw(true)
	for _, part in pairs(ent.ZaParts) do part:SetNoDraw(true) end
end

function Scene.AddActor(fiche, offset, slot)
	local ent = Corps.CreatePreview(fiche, Scene.pos, Angle(0, Scene.yaw, 0))
	local actor = {ent = ent, offset = offset or 0, yaw = 0, goalYaw = 0, slot = slot}
	Scene.actors[#Scene.actors + 1] = actor
	Corps.Apply(ent, fiche)
	Corps.SetSlot(ent, slot)
	ent:SetCycle(math.Rand(0, 1))
	hide(ent)

	return actor
end

function Scene.AddPokemon(path, offset)
	local ent = ClientsideModel(path, RENDERGROUP_OPAQUE)
	local mins, maxs = ent:GetRenderBounds()
	local size = maxs - mins
	ent:SetModelScale(math.min(1, POKEMON_HEIGHT / size.z, POKEMON_WIDTH / math.max(size.x, size.y)))
	ent:SetNoDraw(true)
	ent.ZaParts = {}
	Aeris.ModelView:SetupEntitySequence(ent)
	local actor = {ent = ent, offset = offset, yaw = 0, goalYaw = 0, ground = mins.z < 0 and -mins.z * ent:GetModelScale() or 0}
	Scene.actors[#Scene.actors + 1] = actor

	return actor
end

function Scene.Refresh(actor, fiche)
	Corps.UpdatePreview(actor.ent, fiche)
	hide(actor.ent)
end

function Scene.SetView(name, isInstant)
	Scene.view = VIEWS[name] and name or "corps"
	Scene.zoom = 1
	local view = VIEWS[Scene.view]
	if Scene.focus and view.yaw then Scene.focus.goalYaw = view.yaw end
	if Scene.focus and not view.yaw and Scene.hasTurned then Scene.focus.goalYaw = 0 end
	Scene.hasTurned = view.yaw ~= nil
	if isInstant then Scene.camera = nil end
end

function Scene.Zoom(delta)
	Scene.zoom = math.Clamp(Scene.zoom - delta * ZOOM_STEP, ZOOM_MIN, ZOOM_MAX)
end

function Scene.Play(actor, animation)
	actor.isOnce = animation.once
	Corps.SetAnimation(actor.ent, animation.key)
end

local function getTarget(actor, view)
	local ent = actor.ent
	if not view.bone then return Scene.pos + Vector(0, 0, view.up) end

	local matrix = ent:GetBoneMatrix(ent:LookupBone(view.bone) or 0)
	if not matrix then return ent:GetPos() + Vector(0, 0, 40) end

	local pos = matrix:GetTranslation()
	local base = ent:GetPos()
	if not view.yaw then pos = Vector(base.x, base.y, pos.z) end

	return pos + Vector(0, 0, view.up)
end

local function getGoal()
	local view = VIEWS[Scene.view]
	local actor = Scene.focus or Scene.actors[1]
	local target = actor and getTarget(actor, view) or Scene.pos + Vector(0, 0, view.up)
	local distance = view.distance * Scene.zoom
	local angles = Angle(view.pitch, Scene.yaw + 180, 0)
	local origin = target - angles:Forward() * distance
	local width = math.tan(math.rad(FOV / 2)) * distance * 2 * ScrW() / ScrH()
	origin = origin - angles:Right() * width * Scene.shift

	return origin, angles
end

local function updateCamera(delta)
	local origin, angles = getGoal()
	local camera = Scene.camera
	if not camera then
		Scene.camera = {origin = origin, angles = angles}

		return
	end
	local amount = 1 - math.exp(-delta * MOVE_SPEED)
	camera.origin = LerpVector(amount, camera.origin, origin)
	camera.angles = LerpAngle(amount, camera.angles, angles)
end

local function updateActor(actor, delta)
	local ent = actor.ent
	actor.yaw = Lerp(1 - math.exp(-delta * TURN_SPEED), actor.yaw, actor.goalYaw)
	local right = Angle(0, Scene.yaw, 0):Right()
	ent:SetPos(Scene.pos - right * actor.offset + vector_up * (actor.ground or 0))
	ent:SetAngles(Angle(0, Scene.yaw + actor.yaw, 0))
	ent:FrameAdvance(delta)
	if actor.isOnce and ent:GetCycle() >= 0.98 then
		actor.isOnce = false
		Corps.SetAnimation(ent, "za_idle")
	end
end

local function getVerticalFov()
	return math.deg(2 * math.atan(math.tan(math.rad(FOV / 2)) * ScrW() / ScrH()))
end

hook.Add("RenderScene", "aeris/charactercreator/za-render-scene", function()
	if not Scene.isOpen or Scene.isRendering then return end
	if not IsValid(Scene.owner) then return Scene.Close() end

	local delta = math.min(RealFrameTime(), 0.05)
	for _, actor in ipairs(Scene.actors) do updateActor(actor, delta) end
	updateCamera(delta)
	Scene.isRendering = true
	render.RenderView({
		origin = Scene.camera.origin,
		angles = Scene.camera.angles,
		x = 0, y = 0, w = ScrW(), h = ScrH(),
		fov = getVerticalFov(),
		drawviewmodel = false,
		drawhud = false,
		dopostprocess = false,
		bloomtone = false,
		znear = 3
	})
	Scene.isRendering = false

	return true
end)

local function drawActor(actor)
	local ent = actor.ent
	local forward = Angle(0, Scene.yaw, 0)
	render.SetLightingOrigin(ent:GetPos() + Vector(0, 0, 40))
	render.ResetModelLighting(AMBIENT.x, AMBIENT.y, AMBIENT.z)
	render.SetLocalModelLights({
		{type = MATERIAL_LIGHT_DIRECTIONAL, color = KEY_LIGHT, dir = (-forward:Forward() - forward:Right() * 0.7
			- vector_up * 0.7):GetNormalized()},
		{type = MATERIAL_LIGHT_DIRECTIONAL, color = SIDE_LIGHT, dir = (-forward:Forward() * 0.5 + forward:Right()
			- vector_up * 0.1):GetNormalized()},
		{type = MATERIAL_LIGHT_DIRECTIONAL, color = BACK_LIGHT, dir = (forward:Forward() - vector_up * 0.5):GetNormalized()}
	})
	ent:SetupBones()
	ent:DrawModel()
	for _, part in pairs(ent.ZaParts) do
		part:SetupBones()
		part:DrawModel()
	end
end

hook.Add("PostDrawOpaqueRenderables", "aeris/charactercreator/za-draw-actors", function(isDepth, isSky, isSky3D)
	if not Scene.isRendering or isDepth or isSky or isSky3D then return end

	render.SetMaterial(MAT_SHADOW)
	for _, actor in ipairs(Scene.actors) do
		render.DrawQuadEasy(actor.ent:GetPos() + Vector(0, 0, 0.4), vector_up, SHADOW_SIZE, SHADOW_SIZE, SHADOW_COLOR)
	end
	render.SuppressEngineLighting(true)
	for _, actor in ipairs(Scene.actors) do
		if not actor.isHidden then drawActor(actor) end
	end
	render.SuppressEngineLighting(false)
end)

hook.Add("PrePlayerDraw", "aeris/charactercreator/za-hide-players", function()
	if Scene.isRendering then return true end
end)

hook.Add("HUDShouldDraw", "aeris/charactercreator/za-hide-hud", function()
	if Scene.isOpen then return false end
end)

hook.Add("PreDrawHUD", "aeris/charactercreator/za-hide-hud", function()
	if Scene.isOpen then return true end
end)

function Scene.ToScreen(actor, height)
	local camera = Scene.camera
	if not camera then return 0, 0 end

	local offset = actor.ent:GetPos() + Vector(0, 0, height) - camera.origin
	local depth = offset:Dot(camera.angles:Forward())
	local scale = ScrH() / 2 / math.tan(math.rad(FOV / 2)) / math.max(depth, 1)

	return ScrW() / 2 + offset:Dot(camera.angles:Right()) * scale, ScrH() / 2 - offset:Dot(camera.angles:Up()) * scale
end

