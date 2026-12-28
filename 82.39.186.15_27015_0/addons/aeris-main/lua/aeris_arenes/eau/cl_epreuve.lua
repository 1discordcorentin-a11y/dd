-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/eau/cl_epreuve.lua
local CONFIG = include("aeris_arenes/eau/sh_epreuve.lua")

local DOOR_MODELS = {
	left = "models/pokemon/hulbury_eau/porte_g.mdl",
	right = "models/pokemon/hulbury_eau/porte_d.mdl",
}
local DOOR_OPEN_RATE = 0.8
local SOUND_FINISH = "pokemon/hulbury_eau/arrivee.wav"
local SCENE = CONFIG.SCENE

local doors = {}
local doorOpening = 0

local function createDoors()
	for side, model in pairs(DOOR_MODELS) do
		if IsValid(doors[side]) then continue end

		local door = ClientsideModel(model, RENDERGROUP_OPAQUE)
		door:SetPos(CONFIG.DOOR)
		door:SetAngles(Angle(0, 0, 0))
		doors[side] = door
	end
end

hook.Add("InitPostEntity", "aeris/arenes/eau/create-doors", function()
	if game.GetMap() == CONFIG.MAP then createDoors() end
end)

hook.Add("Think", "aeris/arenes/eau/move-doors", function()
	if not IsValid(doors.left) then return end

	local scene = LocalPlayer():GetNWInt("AerisAreneEauScene", SCENE.NONE)
	local open = scene == SCENE.WALK_OUT or scene == SCENE.HOLD and doorOpening > 0
	doorOpening = math.Approach(doorOpening, open and 1 or 0, FrameTime() * DOOR_OPEN_RATE)
	local slide = doorOpening * CONFIG.DOOR_WIDTH
	doors.left:SetPos(CONFIG.DOOR - Vector(0, slide, 0))
	doors.right:SetPos(CONFIG.DOOR + Vector(0, slide, 0))
end)

net.Receive("aeris/arenes/eau/epreuve/finish", function()
	surface.PlaySound(SOUND_FINISH)
end)

