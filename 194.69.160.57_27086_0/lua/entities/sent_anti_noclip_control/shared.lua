-- oink.industries
-- lua source: lua/entities/sent_anti_noclip_control/shared.lua
local IsValid = IsValid
local Vector = Vector
local CurTime = CurTime
local util = util
local bit = bit
local pairs = pairs
local game = game

ENT.Type			= "anim"
ENT.Base			= "base_anim"
ENT.PrintName		= "Anti-Noclip Field Controller"
ENT.Author			= "Meoowe and Grocel"

ENT.Spawnable		= false
ENT.AdminOnly		= true
ENT.RenderGroup		= RENDERGROUP_OPAQUE

local ANCF = ANCF or {}

function ENT:Initialize()
	self.InsideEntities = {}
	self.SizeVector = Vector()

	if (SERVER) then
		self:ServerInitialize()
	else
		self:ClientInitialize()
	end
end

function ENT:SetupDataTables()
	-- String

	-- Bool
	self:NetworkVar("Bool", 0, "DisabledBool")
	self:NetworkVar("Bool", 1, "AffectOwnerBool")
	self:NetworkVar("Bool", 2, "AffectAdminBool")
	self:NetworkVar("Bool", 3, "DrawBordersBool")
	self:NetworkVar("Bool", 4, "NoOwner")

	-- Float

	-- Int
	self:NetworkVar("Int", 0, "SizeInt")
	self:NetworkVar("Int", 1, "ShapeInt")
	self:NetworkVar("Int", 2, "FlagsInt")
	-- Vector

	-- Angle

	-- Entity
	self:NetworkVar("Entity", 0, "OwnerEnt")
	self:NetworkVar("Entity", 1, "FieldEnt")
end

function ENT:IsVecInField(pos)
	if self:GetDisabledBool() then return false end

	if not self.SearchRadiusSqr then return false end

	return (pos - self:GetPos()):LengthSqr() < self.SearchRadiusSqr
end

function ENT:OnFieldEnter(ent)

	local IsNear = self:IsVecInField(ent:GetPos())

	if IsNear then
		ent:ANCF_SetInField(true)
		self.InsideEntities[ent] = true
	else
		self:OnFieldLeave(ent)
	end
end

function ENT:OnFieldLeave(ent)

	ent:ANCF_SetInField(nil)
	self.InsideEntities[ent] = nil

end

function ENT:OnField(ent)
	if not self.GetFieldEnt then return end

	local InField = ent:ANCF_GetInField()
	local Field = self:GetFieldEnt()

	if not self:IsVecInField(ent:GetPos()) then
		return
	end

	if not InField then
		if IsValid(Field) then
			Field:StartTouch(ent)
		end

		return
	end

	if ent:IsPlayer() then -- Player in Field
		local ply = ent
		if not self:IsPlyValidRange(ply) then return end

		if self:GetDisableNoclipBool() and ply:GetMoveType(MOVETYPE_NOCLIP) then
			ply:SetMoveType(MOVETYPE_WALK)
		end

		if not self:IsValidAdminOwner() then return end

		end
	end

function ENT:Think()
	if not self.GetSizeInt then return end
	if not self.GetFieldEnt then return end

	local Size = self:GetSizeInt()
	if self.oldsize ~= Size then
		self.SizeChanged = true
		self.oldsize = Size
	else
		self.SizeChanged = nil
	end

	local Shape = self:GetShapeInt()
	if self.oldshape ~= Shape then
		self.ShapeChanged = true
		self.oldshape = Shape
	else
		self.ShapeChanged = nil
	end

	local Draw = self:GetDrawBordersBool()
	if self.olddraw ~= Draw then
		self.DrawChanged = true
		self.olddraw = Draw
	else
		self.DrawChanged = nil
	end

	local Disabled = self:GetDisabledBool()
	if self.olddisabled ~= Disabled then
		self.DisabledChanged = true
		self.olddisabled = Disabled
	else
		self.DisabledChanged = nil
	end

	if CLIENT then
		self:ClientThink()
	else
		self:ServerThink()
	end

	local Field = self:GetFieldEnt()
	if not IsValid(Field) then return end

	if self.ShapeChanged then
		Field.OriginalPhysmesh = nil
	end

	if self.SizeChanged or self.ShapeChanged then
		Field:UpdateShape()

		local Size = self:GetSizeInt()

		self.SizeVector.x = Size
		self.SizeVector.y = Size
		self.SizeVector.z = Size

		self.SearchRadiusSqr = self.SizeVector:LengthSqr() -- cube
		local Shape = self:GetShapeInt()

		if Shape == 1 then -- sphere
			self.SearchRadiusSqr = Size^2
		end

		if Shape == 2 then -- cylinder
			self.SizeVector.x = 0
			self.SearchRadiusSqr = self.SizeVector:LengthSqr()
		end

		if Shape == 3 then -- pyramid
			self.SizeVector.z = 0
			self.SearchRadiusSqr = self.SizeVector:LengthSqr()
		end

		if Shape == 4 then -- cone
			self.SearchRadiusSqr = Size^2
		end
	end

	if self.DrawChanged then
		Field:SetNoDraw(not Draw)
	end

	Field:ANCF_SetInField(not Disabled)
	self:ANCF_SetInField(not Disabled)

	if (CLIENT) then
		self:SetNextClientThink(CurTime() + ANCF.GetRecheckTime())
	else
		self:NextThink(CurTime() + ANCF.GetRecheckTime())
	end
	return true
end

function ENT:IsPlyValid(ply)

	if self:GetDisabledBool() then
		return false
	end

	if not IsValid(ply) or not ply:IsPlayer() then
		return false
	end

	if util.tobool(ply:GetInfo("anti_noclip_control_force")) then
		return true
	end

	if ply:IsSuperAdmin() and not ANCF.IsBlockingSuperAdmin() then
		return false
	end

	if ANCF.IsAdminOnly() and not self:IsValidAdminOwner() then
		return false
	end

	local noowner = self:GetNoOwner()
	if noowner then return true end

	local owner = self:GetOwnerEnt()
	if IsValid(owner) then
		if not self:GetAffectOwnerBool() and ply == owner then
			return false
		end

		if ply:IsAdmin() and (not self:GetAffectAdminBool() or not owner:IsAdmin()) and not ANCF.IsFreeForAll() then
			return false
		end
	end

	return true
end

function ENT:IsPlyValidRange(ply)
	if not self:IsPlyValid(ply) then
		return false
	end

	if not ply:ANCF_GetInField() or not self:IsVecInField(ply:GetPos()) then
		return false
	end

	return true
end

function ENT:GetFlag(bitdigit)
	local BIT = 2^bitdigit
	local flags = bit.tobit(self:GetFlagsInt())

	return bit.band(flags, BIT) == BIT
end

function ENT:GetAdminMode()
	return self:GetFlag(0)
end

for index, setting in pairs(ANCF.SettingsNames or {}) do
	ENT["GetDisable" .. setting.funcname .. "Bool"] = function(self)
		return self:GetFlag(index + 1)
	end
end

function ENT:IsValidAdminOwner()
	if game.SinglePlayer() then return true end
	if ANCF.IsFreeForAll() then return true end

	local noowner = self:GetNoOwner()
	if noowner then return true end

	local owner = self:GetOwnerEnt()
	if not IsValid(owner) then
		return self:GetAdminMode() -- from a disconnected player
	end

	local admin = owner:IsAdmin()
	if SERVER then
		self:SetAdminMode(admin)
	end
	return admin
end

