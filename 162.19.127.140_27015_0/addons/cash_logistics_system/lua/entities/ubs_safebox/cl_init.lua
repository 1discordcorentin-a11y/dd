-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_safebox/cl_init.lua
local COLORS = false
local RAIDKEY = false

include("shared.lua")

function ENT:Initialize()
	UBS_GLOBAL.SafeboxEntity = self

	self.StoredCash = {[1] = 0, [2] = 0, [3] = 0, [4] = 0}
end

function ENT:SetStoredCash(t)
	self.StoredCash = {}
	self.StoredCash[1] = t[4]
	self.StoredCash[2] = t[3]
	self.StoredCash[3] = t[2]
	self.StoredCash[4] = t[1]
end

function ENT:Draw()
	self:DrawModel()

	local dist = LocalPlayer():GetPos():Distance(self:GetPos())

	if !COLORS then COLORS = UBS_GLOBAL["Cfg"]["Colors"] end

	if (dist<200) then	
		if !RAIDKEY then RAIDKEY = string.upper(input.GetKeyName(UBS_GLOBAL.Cfg.RaidKey)) end

		if LocalPlayer():UBS_IsRaider() && RAIDKEY then
			self.Text, self.Text2 = "["..RAIDKEY.."] UNLOCK", "[USE] TAKE BRIEFCASE"
		else
			self.Text, self.Text2 = "[USE] OPEN/CLOSE", nil
		end

		self.Pos = self:GetPos()
		self.Pos = self.Pos + (self:GetUp()*32) + (self:GetForward()*20) 

		self.Ang = self:GetAngles()
		self.Ang:RotateAroundAxis(self.Ang:Up(), 90)
		self.Ang:RotateAroundAxis(self.Ang:Forward(), 90)

		if (LocalPlayer():UBS_IsRaider() || LocalPlayer():UBS_IsConveyor()) then
			cam.Start3D2D(self.Pos + (self:GetForward()*5) + (self:GetUp()*17), self.Ang, .05)
				if self.Text2 then
					draw.SimpleText(self.Text, "UBS.48", 0, 0, COLORS[1], 1, 4)
					draw.SimpleText(self.Text2, "UBS.48", 0, 0, COLORS[1], 1, 3)
				else
					draw.SimpleText(self.Text, "UBS.48", 0, 0, COLORS[1], 1, 1)
				end
			cam.End3D2D()
		end

		if self.StoredCash && (self:GetSequence() ~= 3) then
			cam.Start3D2D(self.Pos + Vector(0, 0, TimedSin(1, 0, 1, 0)), self.Ang, .05)
				for k, v in ipairs(self.StoredCash) do
					if (v>0) then
						draw.SimpleText(DarkRP.formatMoney(v), "UBS.32", 0, k*410 - 410, COLORS[7], 1, 1)
					end
				end
			cam.End3D2D()
		end
	end
end

-- hook.Add("UBS.RefreshSafeMoney", "UBS_RefreshSafeMoney", function(ent, int)
-- 	if IsValid(ent) then
-- 		ent.StoredCash = int
-- 	end
-- end)
