-- oink.industries
-- lua source: lua/entities/modulus_hoverboard/shared.lua

ENT.Type = "vehicle"
ENT.Base = "base_anim"
ENT.PrintName = "Hoverboard"
ENT.Spawnable = false

ENT.BoostRate = 10

ENT.ThrusterPoints = {
	{ Pos = Vector(-24, 13, 24) },
	{ Pos = Vector(24, 13, 20) }, -- was 24 on z
	{ Pos = Vector(-24, -13, 24) },
	{ Pos = Vector(24, -13, 20) }, -- was 24 on z

	{ Pos = Vector(-48, 0, 24), Diff = 24, Spring = 3 }, -- was 0 on z
}

Hoverboard_HookGroups = Hoverboard_HookGroups or {}

local function GetHookGroup(group)
	local g = Hoverboard_HookGroups[group]
	if not g then
		g = { hooks = {}, enabled = false }
		Hoverboard_HookGroups[group] = g
	end
	return g
end

function Hoverboard_GroupHook(group, event, name, func)
	local g = GetHookGroup(group)
	g.hooks[event .. "|" .. name] = { event, name, func }
	if g.enabled then hook.Add(event, name, func) end
end

function Hoverboard_SetGroupEnabled(group, enabled)
	local g = GetHookGroup(group)
	if g.enabled == enabled then return end
	g.enabled = enabled
	for _, h in pairs(g.hooks) do
		if enabled then hook.Add(h[1], h[2], h[3]) else hook.Remove(h[1], h[2]) end
	end
end

function ENT:SetupDataTables()
	self:NetworkVar("Float", 2, "TrailScale")
	self:NetworkVar("Float", 3, "BoardRotation")
	self:NetworkVar("Float", 4, "HoverHeight")
	self:NetworkVar("Float", 6, "BoostTime")

	self:NetworkVar("Bool", 0, "BoostShake")
	self:NetworkVar("Bool", 1, "GrindState")
	self:NetworkVar("Bool", 2, "BoostActive")
	self:NetworkVar("Bool", 3, "Scraping")

	self:NetworkVar("Vector", 0, "TrailColor")
	self:NetworkVar("Vector", 1, "TrailBoostColor")
	self:NetworkVar("Vector", 2, "TrailRechargeColor")
end

function ENT:GetDriver()
	return self:GetOwner()
end

function ENT:IsGrinding()
	return self:GetGrindState()
end

function ENT:Boost()
	local left = (self:GetBoostTime() - CurTime()) * self.BoostRate
	if self:GetBoostActive() then return math.Clamp(left, 0, 100) end

	return math.Clamp(100 - left, 0, 100)
end

function ENT:IsBoosting()
	return self:GetBoostActive()
end

function ENT:GetThruster(index)
	local pos = self:LocalToWorld(self.ThrusterPoints[index].Pos)

	-- get distance and dir
	local dist = (self:GetPos() - pos):Length()
	local dir = (pos - self:GetPos()):GetNormalized()

	-- rotate
	dir = dir:Angle()
	dir:RotateAroundAxis(self:GetUp(), self:GetBoardRotation())
	dir = dir:Forward()

	-- return
	return self:GetPos() + dir * dist
end

Hoverboard_GroupHook("riding", "Move", "Hoverboard_Move", function(ply, mv)
	-- get the scripted vehicle
	local board = ply:GetNWEntity("ScriptedVehicle")

	-- make sure they are using the hoverboard
	if not IsValid(board) or board:GetClass() ~= "modulus_hoverboard" then return end

	-- set their origin
	mv:SetOrigin(board:GetPos())

	-- prevent their movement
	return true
end)

Hoverboard_GroupHook("riding", "PlayerNoClip", "Hoverboard_DisallowOnboardNoclip", function(ply, desiredState)
	local board = ply:GetNWEntity("ScriptedVehicle")
	if not IsValid(board) or board:GetClass() ~= "modulus_hoverboard" then return end

	-- Do not allow to disable noclip on the board
	-- Other mods will probably mess this up, but its no big deal
	return false
end)

