-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/client/cl_draw.lua
local CFG = Aeris.Restaurant.Config
local Shape = Aeris.Restaurant.Mesh

local DRAW_DISTANCE = 1500 ^ 2
local LIGHT_GAIN, LIGHT_MIN = 2.4, 0.25
local STEAM_HEIGHT = Vector(0, 0, 2.5)

local MAT_DISH = CreateMaterial("aeris_restaurant_dish", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$nocull"] = 1
})
local FORK = Shape.Build({
	Shape.Stick(Color(214, 220, 230), 0.32, 5.2, Vector(0, 0, -5.2)),
	Shape.Stick(Color(224, 230, 240), 0.8, 0.9, vector_origin),
	Shape.Stick(Color(224, 230, 240), 0.16, 1.3, Vector(0.32, 0, 0.8)),
	Shape.Stick(Color(224, 230, 240), 0.16, 1.3, Vector(0, 0, 0.8)),
	Shape.Stick(Color(224, 230, 240), 0.16, 1.3, Vector(-0.32, 0, 0.8))
})

local dishes = {}

local function getDish(index)
	if dishes[index] then return dishes[index] end

	local base, food = Aeris.Restaurant.BuildDish[CFG.Dishes[index].classname]()
	dishes[index] = {base = Shape.Build(base), food = {}, morsel = Shape.Build({
		Shape.Ball(CFG.Dishes[index].color, 0.7, Vector(0, 0, 1.7), Vector(1, 0.8, 0.8), nil, 0.5)
	})}
	for i, group in ipairs(food) do dishes[index].food[i] = Shape.Build(group) end

	return dishes[index]
end

local function draw(pos, ang, meshes)
	local light = render.GetLightColor(pos + vector_up) * LIGHT_GAIN
	local matrix = Matrix()
	matrix:SetTranslation(pos)
	matrix:SetAngles(ang)
	MAT_DISH:SetVector("$color", Vector(
		math.Clamp(light.x, LIGHT_MIN, 1),
		math.Clamp(light.y, LIGHT_MIN, 1),
		math.Clamp(light.z, LIGHT_MIN, 1)
	))
	render.SetMaterial(MAT_DISH)
	cam.PushModelMatrix(matrix)
	for _, mesh in ipairs(meshes) do mesh:Draw() end
	cam.PopModelMatrix()
end

function Aeris.Restaurant:DrawDish(pos, ang, index, bites)
	if not CFG.Dishes[index] or EyePos():DistToSqr(pos) > DRAW_DISTANCE then return end

	local dish = getDish(index)
	local total = CFG.Dishes[index].portions * CFG.BitesPerPortion
	local meshes = {dish.base}
	for i = 1, math.ceil(#dish.food * (bites or total) / total) do meshes[#meshes + 1] = dish.food[i] end
	draw(pos, ang, meshes)
end

function Aeris.Restaurant:DrawDishSteam(pos, index, bites)
	local info = CFG.Dishes[index]
	if not info or not info.steam or bites <= 0 then return end

	Aeris.Cafe:DrawSteam(pos + STEAM_HEIGHT, bites / (info.portions * CFG.BitesPerPortion))
end

function Aeris.Restaurant:DrawFork(pos, ang, index, isLoaded)
	draw(pos, ang, {FORK, isLoaded and getDish(index).morsel or nil})
end

