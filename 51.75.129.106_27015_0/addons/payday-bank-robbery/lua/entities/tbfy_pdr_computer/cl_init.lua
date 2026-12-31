-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_computer/cl_init.lua
include('shared.lua')
surface.CreateFont("Hack_Text", {
	size = 17, 
	weight = 100, 
	antialias = false,
	shadow = false,	
	font = "default"
})

net.Receive("PBankRB_HackSetup", function() 
    local Entity, Bool, Hacked, HackTime = net.ReadEntity(), net.ReadBool(), net.ReadBool(), net.ReadFloat()
	
	Entity.Hacking = Bool
	Entity.HackTime = HackTime
	Entity.Hacked = Hacked
end)

local OverlayID = PDRobberyConfig.HackingOverlay
local HackOverlay = Material("tobadforyou/hackoverlay" .. OverlayID .. ".png")
local OverlayInfo = {
{BW = -386, BH = 266, BWS = 170, BHS = 19, BColor = Color(199,183,33,255), TW = -302, TH = 325, Percent = false, TColor = Color(235,255,0,255)},
{BW = -375, BH = 308, BWS = 147, BHS = 13, BColor = Color(255,255,255,255), TW = -225, TH = 340, Percent = true, TColor = Color(255,255,255,255)}
}
local LangTbl = PDRobberyConfig.Language[PDRobberyConfig.LanguageToUse]
function ENT:Draw()
	self:DrawModel()

	local pos = self:LocalToWorld(self:OBBMaxs());
	local ang = self:GetAngles();
	pos = pos + self.Entity:GetForward()*-4.02 + self.Entity:GetUp()*17.7 + self.Entity:GetRight()*-18.4
	
    ang:RotateAroundAxis(ang:Up(), 90);
    ang:RotateAroundAxis(ang:Forward(), 85); 	
	
	if self.Hacking then	
		local percent = math.Clamp((CurTime() - self.dt.StartTime) / self.HackTime, 0, 1)
		local HackTimeLeft = math.Round(CurTime() - self.dt.StartTime - self.HackTime)
		local OTbl = OverlayInfo[OverlayID]
		
		local HackText = math.abs(HackTimeLeft*-1) .. " SECONDS"
		if OTbl.Percent then
			HackText = math.Round(percent*100)
		end
			
		cam.Start3D2D( pos, ang, .1);
			surface.SetMaterial( HackOverlay )
			surface.SetDrawColor(255,255,255,255)
			surface.DrawTexturedRect( -395, 199.5, 188, 153)		
			draw.RoundedBox( 0, OTbl.BW, OTbl.BH, math.Round(percent*OTbl.BWS), OTbl.BHS, OTbl.BColor)			
			draw.SimpleText(HackText, 'Hack_Text', OTbl.TW, OTbl.TH, OTbl.TColor, 1, 1);
		cam.End3D2D();		
	else 
	    local Status = LangTbl.DetectOnline
		local RGB = Color(0,255,0,255)
		
		if self.Hacked then
			Status = LangTbl.DetectOffline
			RGB = Color(255,0,0,255)
		end
			
		cam.Start3D2D( pos, ang, .1);
			surface.SetDrawColor(0,0,0,255)
			surface.DrawRect( -395, 199.5, 188, 153)	
            draw.SimpleText(LangTbl.DetectName, 'Hack_Text', -302, 260, Color( 235,255,0, 255 ), 1, 1);			
			draw.SimpleText(Status, 'Hack_Text', -302, 280, RGB, 1, 1);
			if self.TrigAlarm and !self.Hacked then
			    draw.SimpleText(LangTbl.DetectAlarmTrig, 'Hack_Text', -302, 310, Color(50+205*math.abs(math.sin(CurTime() * 3)),0,0,255), 1, 1);
			end
		cam.End3D2D();		
	end
end

function ENT:OnRemove( )
end	

