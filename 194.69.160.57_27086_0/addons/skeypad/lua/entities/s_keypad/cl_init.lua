-- oink.industries
-- lua source: addons/skeypad/lua/entities/s_keypad/cl_init.lua
include("shared.lua")

local logo_col = Color(200,200,200)

local function drawHandeling(ent)
	if !sKeypad then return end
	
	if ent:GetBodygroup(2) == 0 then
		sKeypad.DrawKeypad(ent)
	end
	
	sKeypad.DrawScreen(ent)
end

function ENT:GetHoveredElement()
	return false
end

function ENT:Draw()
	if util.IsValidModel("models/sterling/stromic_skeypad.mdl") then
		self:DrawModel()
	else
		local pos, ang, mins, maxs = self:GetPos(), self:GetAngles(), self:OBBMins(), self:OBBMaxs()
		if !pos or !ang or !mins or !maxs then return end
		render.DrawBox(pos, ang, mins, maxs - Vector(.25,0,0), color_white)
	end

	drawHandeling(self)
end
