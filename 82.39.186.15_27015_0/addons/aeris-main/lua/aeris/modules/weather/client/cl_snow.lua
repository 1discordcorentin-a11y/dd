-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/client/cl_snow.lua
local SNOW = Aeris.Weather.Config.SnowCover
local STEP_TIME = 0.5
local TEXTURE_SIZE = 1024
local TEXTURE_KEYS = {"$basetexture", "$basetexture2"}
local NAME_PREFIX = "aerisweathersnow_"

local covers = {}
local nextUpdate = 0

local function createPaint(name, texture)
	return CreateMaterial(name, "UnlitGeneric", {
		["$basetexture"] = texture,
		["$vertexalpha"] = 1,
		["$vertexcolor"] = 1,
		["$translucent"] = 1
	})
end

local snowPaint = createPaint(NAME_PREFIX .. "neige", SNOW.Snow)

local function findUses(texture, name)
	local uses = {}
	for _, path in ipairs(SNOW.Materials) do
		local material = Material(path)
		for _, key in ipairs(TEXTURE_KEYS) do
			local current = material:GetTexture(key)
			local currentName = current and current:GetName()
			if currentName == texture or currentName == name then
				uses[#uses + 1] = {material = material, key = key}
			end
		end
	end

	return uses
end

local function addCover(biome, texture, strength)
	local name = NAME_PREFIX .. texture:gsub("%W", "_")
	local uses = findUses(texture, name)
	if #uses == 0 then return end

	local paint = createPaint(name, texture)
	covers[#covers + 1] = {
		biome = biome,
		name = name,
		strength = strength,
		uses = uses,
		paint = paint,
		original = paint:GetTexture("$basetexture")
	}
end

for biome, textures in pairs(SNOW.Textures) do
	for texture, strength in pairs(textures) do
		addCover(biome, texture, strength)
	end
end

local function setTexture(cover, texture)
	for _, use in ipairs(cover.uses) do
		use.material:SetTexture(use.key, texture)
	end
end

local function drawTexture(paint, alpha)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.SetMaterial(paint)
	surface.DrawTexturedRect(0, 0, TEXTURE_SIZE, TEXTURE_SIZE)
end

local function show(cover)
	cover.target = cover.target or GetRenderTargetEx(cover.name, TEXTURE_SIZE, TEXTURE_SIZE, RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_NONE, 0, CREATERENDERTARGETFLAGS_AUTOMIPMAP, IMAGE_FORMAT_BGRA8888)

	render.PushRenderTarget(cover.target)
	cam.Start2D()
		drawTexture(cover.paint, 255)
		drawTexture(snowPaint, 255 * cover.amount * cover.strength)
	cam.End2D()
	render.PopRenderTarget()

	setTexture(cover, cover.target)
end

local function update(cover)
	local isSnowing = Aeris.Weather.Config.Types[Aeris.Weather.Get(cover.biome)].snow > 0
	local target = isSnowing and 1 or 0
	local before = cover.amount
	cover.amount = before and math.Approach(before, target, STEP_TIME / SNOW.FadeTime) or target

	if cover.amount > 0 then
		show(cover)
	elseif before ~= 0 then
		setTexture(cover, cover.original)
	end
end

hook.Add("PreRender", "aeris/weather/draw-snow-cover", function()
	if RealTime() < nextUpdate then return end

	nextUpdate = RealTime() + STEP_TIME
	for _, cover in ipairs(covers) do
		update(cover)
	end
end)

