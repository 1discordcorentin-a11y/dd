-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_manager_npc/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.tW = 0
	self.tH = 0
end

function ENT:Draw()
	self:DrawModel()

--    if !LocalPlayer():UBS_IsConveyor() then return end

	if (LocalPlayer():GetPos():Distance(self:GetPos())<200) then
        if !self.Text then self.Text = string.upper(UBS_GLOBAL["Lang"]["manager"]) end

		if self.Text then
    		if !self.tW || (self.tW == 0) then
	    		surface.SetFont("UBS.32")
		    	self.tW, self.tH = surface.GetTextSize(self.Text)
    		end

	    	self.Pos = self:GetPos() + (self:GetUp()*78)

    		cam.Start3D2D(self.Pos, Angle(0, LocalPlayer():EyeAngles().y-90, 90), .06)
    	    	surface.SetDrawColor(color_white)
        	    surface.DrawRect(-(self.tW*.5), -(self.tH*.6) - (self.tH*.1), self.tW, (self.tH*.1))
        		surface.DrawRect(-(self.tW*.5), (self.tH*.6), self.tW, (self.tH*.1))

    			draw.SimpleText(self.Text, "UBS.32", 0, 0, color_white, 1, 1)
	    	cam.End3D2D()
     	end
    end
end
