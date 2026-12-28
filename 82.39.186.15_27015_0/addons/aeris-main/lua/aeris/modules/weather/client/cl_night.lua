-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_night.lua
local CONFIG = Aeris.Weather.Config.Night
local State = Aeris.Weather.State

local VIEW_REFLECTION, VIEW_REFRACTION = 3, 4
local AREA_NEAR, AREA_FAR = 1, 2
local STENCIL_BITS = 255
local SKY_DEPTH = 1 - 1e-6
local EMPTY_DISTANCE = 100
local PLANE_SCALE = 4
local WATER_DELAY = 1
local MAX_VERTICES = 30000
local INTERIOR_REACH = 1500

local MASK_MATERIAL = CreateMaterial("AerisWeatherMask", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$nocull"] = 1,
	["$nofog"] = 1
})

local MOONLIGHT_MATERIAL = CreateMaterial("AerisWeatherMoonlight", "UnlitGeneric", {
	["$basetexture"] = "_rt_FullFrameFB",
	["$ignorez"] = 1,
	["$nofog"] = 1
})

local skyMeshes
local interiors = {}

local function BuildSky()
	local vertices = {}
	skyMeshes = {}

	local function Flush()
		if #vertices == 0 then return end

		local built = Mesh()
		built:BuildFromTriangles(vertices)
		skyMeshes[#skyMeshes + 1] = built
		vertices = {}
	end

	for _, surface in ipairs(game.GetWorld():GetBrushSurfaces()) do
		if not surface:IsSky() then continue end

		local corners = surface:GetVertices()
		for i = 3, #corners do
			for _, corner in ipairs({corners[1], corners[i - 1], corners[i]}) do
				vertices[#vertices + 1] = {pos = corner, u = 0, v = 0}
			end
		end
		if #vertices > MAX_VERTICES then Flush() end
	end

	Flush()
end

local function BuildInteriors()
	interiors = {}

	local props = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", CONFIG.Interiors)
	for _, prop in ipairs(props or {}) do
		for _, box in ipairs(prop.model) do
			interiors[#interiors + 1] = {pos = prop.pos, ang = prop.ang, mins = box[1], maxs = box[2]}
		end
	end

	local margin = Vector(1, 1, 1) * CONFIG.InteriorMargin
	for _, building in ipairs(AerisArenes.CITY and AerisArenes.CITY.Buildings or {}) do
		for _, box in ipairs(building.inside or {}) do
			local pos, ang = LocalToWorld(box[3] or vector_origin, Angle(0, box[4] or 0, 0), building.pos,
				Angle(0, building.yaw, 0))
			interiors[#interiors + 1] = {pos = pos, ang = ang, mins = box[1] - margin, maxs = box[2] + margin}
		end
	end
end

function Aeris.Weather.IsIndoors(eye)
	for _, box in ipairs(interiors) do
		if box.pos:DistToSqr(eye) > INTERIOR_REACH ^ 2 then continue end
		if WorldToLocal(eye, angle_zero, box.pos, box.ang):WithinAABox(box.mins, box.maxs) then return true end
	end

	return false
end

function Aeris.Weather.GetNight()
	if not State.eye then return 0 end

	local arenes, height = AerisArenes, State.eye.z
	if height < CONFIG.LowestOutdoorZ or height > CONFIG.HighestOutdoorZ or arenes.ZoneAt(State.eye) then return 0 end

	return (1 - State.daylight) * (1 - (arenes.BiomeWeights and arenes.BiomeWeights.grotte or 0))
end

local pull = Matrix()

function Aeris.Weather.PushPull(eye, scale)
	pull:Identity()
	pull:SetTranslation(eye * (1 - scale))
	pull:SetScale(Vector(scale, scale, scale))
	cam.PushModelMatrix(pull)
end

local function MaskInteriors(eye)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetColorMaterial()

	for _, box in ipairs(interiors) do
		if box.pos:DistToSqr(eye) > CONFIG.InteriorDistance ^ 2 then continue end

		render.SetStencilZFailOperation(STENCIL_INCR)
		render.CullMode(MATERIAL_CULLMODE_CW)
		render.DrawBox(box.pos, box.ang, box.mins, box.maxs, color_white)
		render.SetStencilZFailOperation(STENCIL_DECR)
		render.CullMode(MATERIAL_CULLMODE_CCW)
		render.DrawBox(box.pos, box.ang, box.mins, box.maxs, color_white)
	end

	render.SetStencilZFailOperation(STENCIL_KEEP)
end

local function DrawPlane(distance)
	local angles = EyeAngles()
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	local center = EyePos() + forward * distance
	local side = right * distance * PLANE_SCALE
	local top = up * distance * PLANE_SCALE

	render.DrawQuad(center - side + top, center + side + top, center + side - top, center - side - top)
end

local function MaskDistance(isFar)
	render.SetStencilPassOperation(isFar and STENCIL_KEEP or STENCIL_REPLACE)
	render.SetStencilZFailOperation(isFar and STENCIL_REPLACE or STENCIL_KEEP)
	render.SetMaterial(MASK_MATERIAL)
	DrawPlane(CONFIG.EffectDistance)
	render.SetStencilZFailOperation(STENCIL_KEEP)
end

local function MaskSky()
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetMaterial(MASK_MATERIAL)
	render.DepthRange(1, 1)
	DrawPlane(EMPTY_DISTANCE)
	render.DepthRange(0, SKY_DEPTH)
	for _, built in ipairs(skyMeshes) do
		built:Draw()
	end
	render.DepthRange(0, 1)
end

local function BeginMask()
	render.SetStencilWriteMask(STENCIL_BITS)
	render.SetStencilTestMask(STENCIL_BITS)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	MaskInteriors(EyePos())
end

local function EndMask()
	render.OverrideDepthEnable(false, false)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilReferenceValue(0)
	render.SetStencilPassOperation(STENCIL_KEEP)
end

function Aeris.Weather.SkipInteriors()
	BeginMask()
	EndMask()
end

local function Multiply(night)
	local tint = CONFIG.Tint

	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
	cam.Start2D()
		surface.SetDrawColor(Lerp(night, 255, tint.r), Lerp(night, 255, tint.g), Lerp(night, 255, tint.b))
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
	render.OverrideBlend(false)
end

local moonColor = Vector()

local function AddMoonlight(amount)
	local moon = Aeris.Weather.Config.Moon
	local light = moon.Light
	moonColor:SetUnpacked(light.r * amount / 255, light.g * amount / 255, light.b * amount / 255)
	MOONLIGHT_MATERIAL:SetVector("$color", moonColor)
	MOONLIGHT_MATERIAL:SetVector("$color2", Vector(1, 1, 1) * moon.LightStrength)
	render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
	render.SetMaterial(MOONLIGHT_MATERIAL)
	render.DrawScreenQuad()
	render.OverrideBlend(false)
end

local function Darken(night, area)
	local moonlight = render.GetRenderTarget() and 0 or Aeris.Weather.GetMoonlight()
	if moonlight > 0 then render.UpdateScreenEffectTexture() end

	BeginMask()
	MaskSky()
	if area then MaskDistance(area == AREA_FAR) end
	EndMask()
	Multiply(night)
	if moonlight > 0 then AddMoonlight(moonlight) end
	render.SetStencilEnable(false)
end

local function GetVisibleNight()
	if not skyMeshes then return end

	local night = Aeris.Weather.GetNight()
	if night <= 0 then return end

	local view = render.GetViewSetup()
	if view.viewid == VIEW_REFLECTION or view.viewid == VIEW_REFRACTION then return end

	return night, view
end

hook.Add("PreDrawTranslucentRenderables", "Aeris.Weather.NightNear", function(isDepth, _, isSkybox3D)
	if isDepth then return end

	local night = GetVisibleNight()
	if not night then return end
	Darken(night, not isSkybox3D and AREA_NEAR)
end)

hook.Add("PostDrawTranslucentRenderables", "Aeris.Weather.NightFar", function(isDepth, _, isSkybox3D)
	if isDepth or isSkybox3D then return end

	local night, view = GetVisibleNight()
	if not night then return end

	Darken(night, AREA_FAR)
	Aeris.Weather.DrawGlows(view, night)
end)

local waters = {}

for _, path in ipairs(CONFIG.Waters) do
	local material = Material(path)
	if not material:IsError() then waters[#waters + 1] = material end
end

local glasses = {}

for path, reflection in pairs(CONFIG.Glass) do
	local material = Material(path)
	if not material:IsError() then glasses[#glasses + 1] = {material = material, reflection = reflection} end
end

local shownNight = 0

timer.Create("Aeris.Weather.Waters", WATER_DELAY, 0, function()
	local night = math.Round(Aeris.Weather.GetNight(), 2)
	if night == shownNight then return end

	shownNight = night
	local tint = CONFIG.Tint
	local color = Vector(Lerp(night, 1, tint.r / 255), Lerp(night, 1, tint.g / 255), Lerp(night, 1, tint.b / 255))
	for _, material in ipairs(waters) do
		material:SetVector("$color2", color)
	end
	for _, glass in ipairs(glasses) do
		glass.material:SetVector("$color2", color)
		glass.material:SetVector("$envmaptint", color * glass.reflection)
	end
end)

local function Prepare()
	BuildSky()
	BuildInteriors()
	Aeris.Weather.PrepareLights()
end

hook.Add("InitPostEntity", "Aeris.Weather.Night", Prepare)
if IsValid(LocalPlayer()) then timer.Simple(0, Prepare) end

