-- oink.industries
-- lua source: lua/entities/modulus_hoverboard_avatar/cl_init.lua

include("shared.lua")

function ENT:Draw(flags)
	local board = self:GetParent()
	if not IsValid(board) then return end

	local ply = board:GetDriver()
	if not IsValid(ply) then return end

	self.GetPlayerColor = function()
		if IsValid(ply) and ply.GetPlayerColor then
			return ply:GetPlayerColor()
		else
			return Vector(1, 1, 1)
		end
	end

	self:DrawModel(flags)
end

function ENT:DrawTranslucent(flags)
	self:Draw(flags)
end

