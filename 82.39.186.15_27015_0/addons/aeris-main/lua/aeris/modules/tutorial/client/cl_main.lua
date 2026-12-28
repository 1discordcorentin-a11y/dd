-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tutorial/client/cl_main.lua
local Tutorial = Aeris.Tutorial
local CFG = Tutorial.Config
local STATES = Tutorial.STATES
local STEP_VOLUME = 0.4

Tutorial.States = Tutorial.States or {}
Tutorial.ReadTime = 0

local ENGINE_KEYS = {
	MOUSE1 = "CLIC GAUCHE",
	MOUSE2 = "CLIC DROIT",
	SHIFT = "MAJ",
	SPACE = "ESPACE",
}

function Tutorial:GetKeyLabel(sBind)
	if string.StartsWith(sBind, "+") then
		local sKey = string.upper(input.LookupBinding(sBind) or "?")

		return ENGINE_KEYS[sKey] or sKey
	end

	local sPrimary = Aeris.Bind:GetBindValue(sBind)
	if sPrimary ~= "" then return sPrimary end

	local sSecondary = Aeris.Bind:GetBindValue(Aeris.Bind:GetSecondaryConVar(sBind))

	return sSecondary ~= "" and sSecondary or "NON RÉGLÉE"
end

function Tutorial:GetCurrent()
	if not self.Kind then return end

	for iStep, sStep in ipairs(CFG.Order[self.Kind]) do
		if self.States[iStep] == STATES.Todo then return iStep, CFG.List[sStep] end
	end
end

function Tutorial:SendAction(iAction, iStep)
	net.Start("Aeris.Tutorial:Action")
	net.WriteUInt(iAction, 2)
	if iStep then net.WriteUInt(iStep, 4) end
	net.SendToServer()
end

local function setTarget(vTarget)
	local vWaypoint = Aeris.HUD.vWaypoint
	if not vWaypoint or vWaypoint == Tutorial.vTarget then Aeris.HUD.vWaypoint = vTarget end
	Tutorial.vTarget = vTarget
end

local function readState()
	local sKind = net.ReadBool() and "pokemon" or "trainer"
	local tOld = Tutorial.Kind == sKind and Tutorial.States or {}
	local tStates = {}
	for iStep in ipairs(CFG.Order[sKind]) do
		tStates[iStep] = net.ReadUInt(2)
		if tStates[iStep] == STATES.Done and tOld[iStep] == STATES.Todo then
			Tutorial.Success = {step = iStep, at = RealTime()}
			Aeris:PlaySound("common_item_count", STEP_VOLUME)
		end
	end
	Tutorial.Kind = sKind
	Tutorial.States = tStates
	Tutorial.ReadTime = 0
	setTarget(net.ReadBool() and net.ReadVector() or nil)
end

net.Receive("Aeris.Tutorial:Sync", function()
	Tutorial.Ending = nil
	if net.ReadBool() then return readState() end

	Tutorial.Kind = nil
	Tutorial.Success = nil
	setTarget(nil)
end)

net.Receive("Aeris.Tutorial:Finished", function()
	Tutorial.Ending = {
		list = CFG.Discoveries[net.ReadBool() and "pokemon" or "trainer"],
		reward = net.ReadUInt(16),
		shown = 0,
	}
	Aeris:PlaySound("case_reward", STEP_VOLUME)
end)

concommand.Add("aeris_tutoriel", function()
	Tutorial:OpenMenu()
end)

hook.Add("Aeris:Loaded", "aeris/tutorial/register-bind", function()
	Aeris.Bind:RegisterAction("aeris_tutorial_menu", function()
		Tutorial:OpenMenu()
	end)
end)

