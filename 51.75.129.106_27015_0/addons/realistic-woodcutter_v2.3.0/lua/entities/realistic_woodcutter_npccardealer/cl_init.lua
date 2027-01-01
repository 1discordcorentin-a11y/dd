-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/entities/realistic_woodcutter_npccardealer/cl_init.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

include('shared.lua')
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009

function ENT:Draw()
	self:DrawModel()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 0)
	ang:RotateAroundAxis(ang:Forward(), 85)	
	if LocalPlayer():GetPos():Distance(self:GetPos()) < 500 then
		cam.Start3D2D(pos + ang:Up()*0, Angle(0, LocalPlayer():EyeAngles().y-90, 90), 0.025)
		if (self:GetDTInt(1) == 0) then
			draw.SimpleTextOutlined(Realistic_Woodcutter.NameCarDealer, "rps_font_11", 0, -3050, Realistic_Woodcutter.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0, Realistic_Woodcutter.Colors["overhead_color"]);		
		end
		cam.End3D2D()
	end 
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

