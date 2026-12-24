-- oink.industries
-- lua source: lua/entities/scp-012.lua
AddCSLuaFile()

DEFINE_BASECLASS("base_anim")

ENT.PrintName = "SCP-012"
ENT.Author = "c4sual"
ENT.Information = "A Bad Composition"
ENT.Category = "SCP"

ENT.Editable = false
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Sound = nil

local textureindex = 1
local used = false

function ENT:Initialize()

	if CLIENT then return end

	self:SetModel("models/scp012comp/scp012comp.mdl")
	self:SetSkin(1)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	
	local phys = self:GetPhysicsObject()
	if (phys:IsValid()) then

		phys:Wake()

	end
		
end

function ENT:Draw()

	if (SERVER) then return end

	self:DrawModel()

end

function ENT:Think()

	if self:GetPos():WithinAABox(Vector(-350,-250,-150),Vector(-300,-200,-100)) then return end 

	for k, ply in pairs (ents.FindInSphere(self:GetPos(), 123)) do
	
		if ((ply:IsPlayer() == true) and not (ply:Team() == TEAM_SCP) and not (ply:Team() == TEAM_SPEC) and not ply:HasGodMode()) then 

			ply:SetEyeAngles((self:GetPos() - ply:GetShootPos()):Angle())
			ply:SetHealth(ply:Health() - 3)
			ply:EmitSound("scp012/Speech1.wav" ,30 , 100, 1, CHAN_VOICE)
			if ((ply:Health() <= 0) and (SERVER) and ply:Alive()) then

				ply:Kill()

			end

			if (used == false) then

				textureindex = textureindex + 1
				used = true
				timer.Simple(1, function() 
					used = false 
				end)

			end

			if (textureindex == 5) then

				textureindex = 1

			end

			self:SetSkin(textureindex)

			if (CLIENT) then

				self:DrawModel()

			end

		end

	end
	
end
