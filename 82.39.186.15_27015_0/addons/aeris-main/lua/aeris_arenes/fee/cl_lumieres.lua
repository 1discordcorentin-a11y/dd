-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/fee/cl_lumieres.lua
local CONFIG = include("aeris_arenes/fee/sh_epreuve.lua")

local SPOTS = {
	{pos = Vector(10662.8, -3184, -10670), target = Vector(10683, -3176, -11006)},
	{pos = Vector(10656.8, -3340.9, -10666), target = Vector(10559.3, -3286.3, -11006)},
	{pos = Vector(10651.2, -3049.9, -10666), target = Vector(10472.4, -3120.9, -11006)},
}
local COLOR = Color(193, 154, 237)
local BRIGHTNESS = 5
local FOV = 38
local FAR_Z = 700
local TEXTURE = "effects/flashlight001"
local OUT_OF_HOUSING = 0.08

local lights = {}

local function removeLights()
	for _, light in ipairs(lights) do
		if IsValid(light) then light:Remove() end
	end
	lights = {}
end

local function createLights()
	removeLights()

	for i, spot in ipairs(SPOTS) do
		local light = ProjectedTexture()
		light:SetTexture(TEXTURE)
		light:SetColor(COLOR)
		light:SetBrightness(BRIGHTNESS)
		light:SetFOV(FOV)
		light:SetFarZ(FAR_Z)
		light:SetEnableShadows(true)
		local direction = spot.target - spot.pos
		light:SetPos(spot.pos + direction * OUT_OF_HOUSING)
		light:SetAngles(direction:Angle())
		light:Update()
		lights[i] = light
	end
end

timer.Create("aeris/arenes/fee/stage-lights", 0.5, 0, function()
	local inside = AerisArenes.CurrentZone == "fee"
	if inside and not IsValid(lights[1]) then createLights() end
	if not inside and IsValid(lights[1]) then removeLights() end
end)

