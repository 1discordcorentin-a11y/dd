-- oink.industries
-- lua source: lua/entities/scp_513_1/cl_init.lua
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
	self:SetModel( "models/scp_513/scp_513_1.mdl" )
	self:RebuildPhysics()
	self:ResetSequence( "idle" )
	self:SetCycle(0)
	hook.Add("Think", "SCP_513:UpdateClientsideAnim_" .. self:EntIndex(), function()
		if not IsValid(self) then
			hook.Remove("Think", "SCP_513:UpdateClientsideAnim_" .. self:EntIndex())
			return
		end
		self:FrameAdvance(FrameTime())
	end)
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	self:StopSound("scp_513/respiration.wav")
end
