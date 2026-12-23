-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_briefcase/cl_init.lua
include("shared.lua")

local LANG, COLORS, RAIDKEY, BANKPOS, RAID_DIST = false, false, false, false, false

function ENT:SetStoredCash(int)
	self.StoredCash = int
end

function ENT:Draw()
	self:DrawModel()

	if (LocalPlayer():GetPos():DistToSqr(self:GetPos())<(120^2)) then
		if !LANG then LANG = UBS_GLOBAL["Lang"] end
		if !COLORS then COLORS = UBS_GLOBAL["Cfg"]["Colors"] end
		if !RAIDKEY then RAIDKEY = string.upper(input.GetKeyName(UBS_GLOBAL.Cfg.RaidKey)) end
		if !BANKPOS && UBS_GLOBAL["Cfg"]["SafeBoxes"][1] then BANKPOS = UBS_GLOBAL["Cfg"]["SafeBoxes"][1].pos end
		if !RAID_DIST then RAID_DIST = UBS_GLOBAL["Cfg"]["RaidDistance"] end

		if !self.Col then self.Col = COLORS[7] end

		if LocalPlayer():UBS_IsCop() then
			local trace = LocalPlayer():GetEyeTrace()

			if IsValid(trace.Entity) && (trace.Entity==self) then
				self.Text = "["..RAIDKEY.."] "..LANG["secureBriefcase"]
			end

		elseif LocalPlayer():UBS_IsRaider() then
			if BANKPOS then
				local dist = self:GetPos():Distance(BANKPOS)

				if (dist<=RAID_DIST) then
					self.Text = string.format(LANG["tooCloseToOpen"], math.Round((RAID_DIST-dist)/60).."m")
					self.Col = COLORS[6]
				else
					self.Col = COLORS[7]

					if (self:Health()>=150) then
						self.Text = LANG["damageToOpen"]
					else
						self.Text = "[USE] "..LANG["takeMoney"]
					end
				end
			else
				if self.Text then self.Text = nil end
			end
		else
			if self.Text then self.Text = nil end
		end

		self.Pos = self:GetPos()
		self.Pos = self.Pos + Vector(0, 0, 30 + TimedSin(1, 0, 2, 0))

		self.Ang = self:GetAngles()
		self.Ang:RotateAroundAxis(self.Ang:Up(), 90)
		
		cam.Start3D2D(self.Pos, Angle(0, LocalPlayer():EyeAngles().y-90, 90), .1)
			if self.StoredCash then
				draw.SimpleTextOutlined(DarkRP.formatMoney(self.StoredCash), "UBS.48", 0, 0, self.Col, 1, 1, 1, COLORS[4])
			end
			
			if self.Text then
				draw.SimpleTextOutlined(self.Text, "UBS.32", 0, -50, COLORS[1], 1, 1, 1, COLORS[4])
			end
		cam.End3D2D()
	end
end
