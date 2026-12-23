-- oink.industries
-- lua source: lua/entities/scp_513_backward/cl_init.lua
-- SCP-513, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2025 MrMarrant.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

include("shared.lua")

function ENT:Initialize()
	self:RebuildPhysics()
	self:RebuildPhysics()
	self:SetModel("models/props_c17/FurnitureChair001a.mdl")
end

-- Intialise the physic of the entity
function ENT:RebuildPhysics( )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetRenderMode( RENDERMODE_NORMAL )
	self:PhysWake()
end

function ENT:StartSound(soundName, ply, duration)
	self.PlayerAffected = ply
	self.SoundPlayed = soundName
	self:EmitSound(soundName)

	timer.Create("SCP_513_RemoveBackWardSound_" .. ply:EntIndex(), duration, 1, function()
		if (not IsValid(ply)) then return end
		if (IsValid(self)) then self:Remove() end
	end)
end

function ENT:Think()
	if (IsValid(self.PlayerAffected)) then
		self:SetPos(self.PlayerAffected:GetPos() + self.PlayerAffected:GetForward() * - 200)
	end
end

function ENT:OnRemove()
	self:StopSound(self.SoundPlayed)
end

function ENT:Draw()
	self:SetNoDraw( true )
end
