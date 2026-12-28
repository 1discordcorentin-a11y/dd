-- oink.industries
-- lua source: addons/aeris-main/lua/entities/egg_projectile/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Oeuf explosif"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminSpawnable = false

local DEFAULT_MODEL = "models/aeris/combat/oeuf/oeuf.mdl"
local DEFAULT_MATERIAL = "models/debug/debugwhite"
local DEFAULT_SCALE = 1.25

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "ThrowStart")
	self:NetworkVar("Vector", 1, "ThrowEnd")
	self:NetworkVar("Float", 0, "ThrowTime")
	self:NetworkVar("Float", 1, "ThrowDuration")
	self:NetworkVar("Float", 2, "ArcHeight")
	self:NetworkVar("Float", 3, "SpinSpeed")
	self:NetworkVar("Bool", 0, "Flying")
end

function ENT:CalcArcPosition(flT)
	local vecStart = self:GetThrowStart()
	local vecEnd = self:GetThrowEnd()
	local flHeight = self:GetArcHeight()

	local vecPos = LerpVector(flT, vecStart, vecEnd)
	vecPos.z = vecPos.z + (4 * flT * (1 - flT) * flHeight)

	return vecPos
end

function ENT:CalcArcAngles(flT, flSpin)
	local flPrev = math.Clamp(flT - 0.02, 0, 1)
	local flNext = math.Clamp(flT + 0.02, 0, 1)
	local vecPrev = self:CalcArcPosition(flPrev)
	local vecNext = self:CalcArcPosition(flNext)
	local vecDir = vecNext - vecPrev

	if vecDir:LengthSqr() < 1 then
		vecDir = self:GetThrowEnd() - self:GetThrowStart()
	end

	if vecDir:LengthSqr() < 1 then
		return Angle(-90, 0, flSpin)
	end

	-- Model authored upright (long axis = Up). Tip follows the arc tangent.
	local angRot = vecDir:GetNormalized():Angle()
	angRot:RotateAroundAxis(angRot:Right(), -90)
	angRot:RotateAroundAxis(angRot:Up(), flSpin)

	return angRot
end

function ENT:ApplyAppearance()
	self:SetModel(self.EggModel or DEFAULT_MODEL)
	self:SetModelScale(self.EggScale or DEFAULT_SCALE, 0)
	self:SetMaterial(self.EggMaterial or DEFAULT_MATERIAL)
end

