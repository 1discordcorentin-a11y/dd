-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_button/cl_init.lua
include("shared.lua")

local RAIDKEY, LANG = false, false

function ENT:Draw()
	self:DrawModel()

	if (LocalPlayer():GetPos():Distance(self:GetPos())<120) then
		if !RAIDKEY then RAIDKEY = string.upper(input.GetKeyName(UBS_GLOBAL.Cfg.RaidKey)) end
		if !LANG then LANG = UBS_GLOBAL["Lang"] end

		if LocalPlayer():UBS_IsConveyor() then
			self.Text = "[USE] "..LANG["storeBriefcase"]
		elseif LocalPlayer():UBS_IsRaider() && RAIDKEY then
			self.Text = "["..RAIDKEY.."] "..LANG["startRobbery"]
		end

		if self.Text then
			self.Pos = self:GetPos()
			self.Pos = self.Pos + (self:GetForward()*8)  + (self:GetRight()*7) 

			self.Ang = self:GetAngles()
			self.Ang:RotateAroundAxis(self.Ang:Up(), 90)

			cam.Start3D2D(self.Pos, self.Ang + Angle(-90, 0, 0), .064)
				draw.SimpleText(self.Text, "UBS.32", (10 * math.sin(CurTime()*6)), 0, Color(0, 0, 0, 240), 0, 1)
			cam.End3D2D()
		end
	end
end
