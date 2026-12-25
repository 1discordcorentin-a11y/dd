-- oink.industries
-- lua source: lua/entities/sligwolf_wagons_freight.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local addonName = "wagons"

DEFINE_BASECLASS("sligwolf_base")

-- Tell the user something is wrong ("Broken") with the addons in case they see the usually hidden placeholder node.
-- This item is moved to a different custom build category if everything is fine and the "Broken" one is hidden.
ENT.Category				= "SligWolf's Addons (Broken)"

ENT.PrintName 				= "Wagon Freight"
ENT.Spawnable				= false
ENT.AdminOnly				= false
ENT.RenderGroup 			= RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance 	= true
ENT.DoNotDuplicate 			= true


if not SligWolf_Addons then return end
if not SligWolf_Addons.HasLoadedAddon then return end
if not SligWolf_Addons.HasLoadedAddon(addonName) then return end

ENT.Spawnable 				= true
ENT.DoNotDuplicate 			= false

ENT.FallbackModel = "models/sligwolf/wagons/freight/container_small.mdl"

local CONSTANTS = SligWolf_Addons.Constants

local LIBConstraints = SligWolf_Addons.Constraints
local LIBPosition = SligWolf_Addons.Position

local g_freightAtt = "freight"

function ENT:Initialize()
	self:SetAddonID(addonName)

	BaseClass.Initialize(self)
end

function ENT:InitializePhysics()
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetCollisionGroup(COLLISION_GROUP_NONE)
end

function ENT:FindTrainCar()
	local entities = ents.FindInSphere(self:GetPos(), 10)

	for i, v in ipairs(entities) do
		if not IsValid(v) then
			continue
		end

		if not v.sligwolf_vehicle then
			continue
		end

		local attID = v:LookupAttachment(g_freightAtt)
		if attID == 0 then
			continue
		end

		return v
	end

	return nil
end

function ENT:AttachDetachToTrainCar()
	local traincar = self:FindTrainCar()
	local weld = self._weldObj

	if not IsValid(traincar) then
		return
	end

	if not IsValid(weld) then
		weld = constraint.Find(self, traincar, "Weld", 0, 0)

		if IsValid(weld) then
			self._weldObj = weld
			self:EmitSound(CONSTANTS.sndVehicleFreeze)

			return
		end
	end

	if IsValid(weld) then
		weld:Remove()

		self._weldObj = nil
		self:EmitSound(CONSTANTS.sndVehicleUnfreeze)

		return
	end

	self._weldObj = nil

	LIBPosition.SetEntAngPosViaAttachment(traincar, self, g_freightAtt, "self_freightobject")

	local newWeld = LIBConstraints.Weld(self, traincar, {nocollide = true})
	if IsValid(newWeld) then
		self._weldObj = newWeld
		newWeld.DoNotDuplicate = false
	end

	self:EmitSound(CONSTANTS.sndVehicleFreeze)
end

function ENT:PostInitialize()
	BaseClass.PostInitialize(self)

	if SERVER then
		self:AttachDetachToTrainCar()
	end
end

function ENT:Use(activator, caller, useType, value)
	if CLIENT then return end

	self:AttachDetachToTrainCar()
end


