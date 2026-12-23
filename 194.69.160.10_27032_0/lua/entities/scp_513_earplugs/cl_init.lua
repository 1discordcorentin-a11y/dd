-- oink.industries
-- lua source: lua/entities/scp_513_earplugs/cl_init.lua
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

local MaxDistanceText = 300 ^ 2

function ENT:Draw()
    self:DrawModel()

    if (EyePos():DistToSqr(self:GetPos()) > MaxDistanceText) then return end

    local pos = self:WorldSpaceCenter() + Vector(0, 0, self:BoundingRadius() + 2)
    local ang = Angle(0, EyeAngles().y - 90, 90) --? Always face the player

    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleTextOutlined(self:GetEarplugs(), "DermaLarge", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
    cam.End3D2D()
end

