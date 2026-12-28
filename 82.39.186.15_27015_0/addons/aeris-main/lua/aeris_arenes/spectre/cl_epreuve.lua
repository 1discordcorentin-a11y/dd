-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/spectre/cl_epreuve.lua
local CONFIG = include("aeris_arenes/spectre/sh_epreuve.lua")

local PHASE = CONFIG.PHASE
local BARREL_MODEL = "models/pokemon/stow_spectre/epreuve/epreuve_tonneau.mdl"
local GLOVE_MODEL = "models/pokemon/stow_spectre/epreuve/gant.mdl"
local GLOVE_UP = Vector(0, 0, CONFIG.GLOVE_HEIGHT)

local barrel
local gloves = {}
local states = {}

local function setupModels()
	if IsValid(barrel) then barrel:Remove() end
	barrel = ClientsideModel(BARREL_MODEL)
	barrel:SetPos(CONFIG.BARREL_POS)
	for i, glove in ipairs(CONFIG.GLOVES) do
		if IsValid(gloves[i]) then gloves[i]:Remove() end
		local model = ClientsideModel(GLOVE_MODEL)
		model:SetAngles(glove.dir:Angle())
		model:SetPos(glove.wall + glove.dir * CONFIG.HAND_OUT + GLOVE_UP)
		gloves[i] = model
		states[i] = states[i] or {phase = PHASE.IDLE, start = 0}
	end
end

hook.Add("InitPostEntity", "aeris/arenes/spectre/epreuve-models", function()
	if game.GetMap() == CONFIG.MAP then setupModels() end
end)

if IsValid(LocalPlayer()) and game.GetMap() == CONFIG.MAP then setupModels() end

net.Receive("aeris/arenes/spectre/epreuve/glove", function()
	local index = net.ReadUInt(5)
	local phase = net.ReadUInt(2)
	local start = net.ReadFloat()
	states[index] = {phase = phase, start = start}
end)

local function handDistance(glove, state, now)
	local elapsed = now - state.start
	local travel = glove.reach - CONFIG.HAND_OUT
	if state.phase == PHASE.PUNCH then
		return CONFIG.HAND_OUT + travel * math.Clamp(elapsed / CONFIG.PUNCH_TIME, 0, 1)
	end
	if state.phase == PHASE.HOLD then return glove.reach end
	if state.phase == PHASE.RETRACT then
		return glove.reach - travel * math.Clamp(elapsed / CONFIG.RETRACT_TIME, 0, 1)
	end

	return CONFIG.HAND_OUT
end

hook.Add("Think", "aeris/arenes/spectre/epreuve-animate", function()
	if AerisArenes.CurrentZone ~= "spectre" or not IsValid(barrel) then return end
	local now = CurTime()
	barrel:SetAngles(Angle(0, 0, now * CONFIG.BARREL_SPEED % 360))
	for i, model in ipairs(gloves) do
		local glove = CONFIG.GLOVES[i]
		model:SetPos(glove.wall + glove.dir * handDistance(glove, states[i], now) + GLOVE_UP)
	end
end)

