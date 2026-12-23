-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_conveyor_npc/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.tW = 0
	self.tH = 0
end

function ENT:Draw()
	self:DrawModel()

	local dist = LocalPlayer():GetPos():DistToSqr(self:GetPos())

	if (dist<(200^2)) then
		self.tS = (self.tS || string.upper(UBS_GLOBAL.Lang["conveyorNPC"]))

		if !self.tW || (self.tW == 0) then
			surface.SetFont("UBS.32")
			self.tW, self.tH = surface.GetTextSize(self.tS)
		end

		self.Pos = self:GetPos()

		self.TextPos = (self.Pos + (self:GetUp()*78))
		self.lAng = (self.lAng || 160)

		self.Pos = self.Pos + (self:GetUp()*60) + (self:GetForward()*8) - (self:GetRight()*-15)

		self.Ang = self:GetAngles()
		self.Ang:RotateAroundAxis(self.Ang:Up(), 90)
		self.Ang:RotateAroundAxis(self.Ang:Forward(), self.lAng)

		if self.Pos then
			cam.Start3D2D(self.TextPos, Angle(0, LocalPlayer():EyeAngles().y-90, 90), .06)
    		    surface.SetDrawColor(color_white)
        	    surface.DrawRect(-(self.tW*.5), -(self.tH*.6) - (self.tH*.1), self.tW, (self.tH*.1))
        		surface.DrawRect(-(self.tW*.5), (self.tH*.6), self.tW, (self.tH*.1))

				draw.SimpleText(self.tS, "UBS.32", 0, 0, color_white, 1, 1)
			cam.End3D2D()

			if LocalPlayer():UBS_IsConveyor() then
				self.lPos = (self.lPos || (self.Pos-(self:GetUp()*80)))

				if !IsValid(self.GUI) then
					UBS_GLOBAL:NPC_GUI(self)
				else
					vgui.Start3D2D(self.lPos, self.Ang, .064)
						self.GUI:Paint3D2D()
					vgui.End3D2D()
				end

				if (dist<(80^2)) then
					self.lPos = LerpVector(RealFrameTime()*5, self.lPos, self.Pos)
					self.lAng = Lerp(RealFrameTime()*5, self.lAng, 80)
				else
					self.lPos = LerpVector(RealFrameTime()*5, self.lPos, self.Pos - (self:GetUp()*68) + (self:GetForward()*40))
					self.lAng = Lerp(RealFrameTime()*5, self.lAng, 180)
				end
			end
		end
	else
		if IsValid(self.GUI) then
			self.GUI:Remove()
			self.GUI = nil
		end
	end
end
