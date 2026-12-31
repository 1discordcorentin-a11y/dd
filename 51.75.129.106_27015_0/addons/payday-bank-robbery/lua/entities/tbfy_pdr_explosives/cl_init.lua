-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_explosives/cl_init.lua
include('shared.lua')

net.Receive("PBankRB_SendExplosiveTimer", function()
	local Ent, TimeS = net.ReadEntity(), net.ReadFloat()
	
	Ent.Timer = TimeS + PDRobberyConfig.ExplosiveTime
	Ent.Started = true
end)

surface.CreateFont( "paydayr_c4text", {
	font = "Verdana",
	size = 20,
	weight = 100,
	antialias = true,
})

local function TimeToString(Time)
	local s = Time % 60
	Time = math.floor( Time / 60 )
	local m = Time % 60
	Time = math.floor( Time / 60 )

	return string.format("%02i:%02i", m, s)
end

function ENT:Initialize()
	self.Timer = 0
	self.Started = false
end

function ENT:Draw()
	self:DrawModel()	

	if self.Started then
		local pos = self:LocalToWorld(self:OBBMaxs());
		local ang = self:GetAngles();
		pos = pos + self.Entity:GetForward() * -3.7 + self.Entity:GetRight() * 14.8 + self.Entity:GetUp() * -0.8
		
		ang:RotateAroundAxis(ang:Up(), -90);
		
		local TimeLeft = math.Round(self.Timer - CurTime())
		cam.Start3D2D(pos, ang, .1)
			draw.SimpleText(TimeToString(TimeLeft), "paydayr_c4text", 0, 0, Color(255,0,0,255), TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
		cam.End3D2D()	
	end
end

local LangTbl = PDRobberyConfig.Language[PDRobberyConfig.LanguageToUse]
function ENT:DrawHUD(x, y)
	if !self.Started then
		draw.SimpleTextOutlined(LangTbl.Explosive, "paydayr_text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
	end
end
