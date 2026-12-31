-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_safe/cl_init.lua
include('shared.lua')

surface.CreateFont("Drill_Text", {
	size = 13, 
	weight = 100, 
	antialias = false,
	shadow = false,	
	font = "default"
})

net.Receive("PBankRB_DrillSetup", function() 
    local Entity, Bool, DrillTime = net.ReadEntity(), net.ReadBool(), net.ReadFloat()
	
	if IsValid(Entity) then
		Entity.DrillOn = Bool
		Entity.DrillTime = DrillTime

		if !Bool then
			Entity.NewDrillTime = nil
			Entity.LastPercent = nil
			Entity.Jammed = false
		end
	end
end)

net.Receive("PBankRB_UpdateDrill", function()
	local Entity, Jammed, NewTime, LastDTime = net.ReadEntity(), net.ReadBool(), net.ReadFloat(), net.ReadFloat()
	
	if IsValid(Entity) then
		local SpawnT = Entity:GetSpawnTime() or CurTime()
		
		if Jammed then
			if Entity.NewDrillTime then
				Entity.LastPercent = math.Clamp((LastDTime - SpawnT+(Entity.DrillTime-Entity.NewDrillTime)) / Entity.DrillTime, 0, 1)
			else
				Entity.LastPercent = math.Clamp((LastDTime - SpawnT) / Entity.DrillTime, 0, 1)
			end
		else
			Entity.LastPercent = nil
			Entity.NewDrillTime = NewTime
		end
		
		Entity.Jammed = Jammed
	end
end)

function ENT:Initialize()
	self.SafeHealth = PDRobberyConfig.SafeHealth
	self.DrillTime = self.DrillTime or 0
end

function ENT:Think ()		
	if self.DrillOn then
		if ( !self.DrillPlate || !self.DrillPlate:IsValid() ) then		
			self.DrillPlate = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl", RENDERGROUP_STATIC);
			self.DrillPlate:PhysicsInit( SOLID_NONE )
			self.DrillPlate:SetMoveType( MOVETYPE_NONE )
			self.DrillPlate:SetSolid( SOLID_NONE )
			self.DrillPlate:SetNoDraw(true)
			
			local mat = Matrix()
			mat:Scale(Vector(0.1,0.8,1.5))
			self.DrillPlate:EnableMatrix("RenderMultiply", mat)			
		end		

    else
        if IsValid(self.DrillPlate) then
		    self.DrillPlate:Remove()	
        end		
	end

	if (IsValid(self.DrillPlate)) then
	    local ang = self.Entity:GetAngles()
	    ang:RotateAroundAxis(ang:Up(),180)
		self.DrillPlate:SetAngles( ang + Angle(20,0,90) )
		self.DrillPlate:SetPos( self.Entity:GetPos()+self.Entity:GetUp()*18.8 +self.Entity:GetForward()*32 + self.Entity:GetRight()*-2.5 )
		self.DrillPlate:SetParent(self.Entity)
	end		
end

local OverlayID = PDRobberyConfig.DrillOverlay
local DrillOverlay = Material("tobadforyou/drilloverlay" .. OverlayID .. ".png")
local OverlayInfo = {
{BW = -387, BH = 240, BWS = 160, BHS = 11, BColor = Color(199,183,33,255), TW = -305, TH = 277, StatusH = 224, Percent = false, TColor = Color(191,185,75,255)},
{BW = -350, BH = 242, BWS = 89, BHS = 7, BColor = Color(199,183,33,255), TW = -305, TH = 265, StatusH = 50, Percent = true, TColor = Color(191,185,75,255)}
}
function ENT:Draw()
	self:DrawModel()

	if (IsValid(self.DrillPlate)) then
		self.DrillPlate:DrawModel()
	end

	local pos = self:GetPos();
	local ang = self:GetAngles();	
	pos = pos + self.Entity:GetUp() *39.8 + self.Entity:GetForward() *21
	
    ang:RotateAroundAxis(ang:Up(), 90);
    ang:RotateAroundAxis(ang:Forward(), 90); 	
	
	local MaxHealth = self.SafeHealth
	if MaxHealth != 0 then
		local Health = self:GetNWInt("SafeHealth",0)
		if Health > 0 then
			cam.Start3D2D( pos, ang, .1);	
				draw.SimpleText(Health .. "/" .. MaxHealth, 'Drill_Text', 5,5, Color(255,255,255,255), 1, 1);
			cam.End3D2D();
		end
	end	
	
	if !self.DrillOn then return end
	
	pos = self:LocalToWorld(self:OBBMaxs());
	ang = self:GetAngles();
	pos = pos + self.Entity:GetForward() *-11.2
	
    ang:RotateAroundAxis(ang:Up(), 90);
    ang:RotateAroundAxis(ang:Forward(), 70); 	
	
	local DrillTime = self.DrillTime
	if self.NewDrillTime then
		DrillTime = self.NewDrillTime
	end
	local DrillSTime = self:GetSpawnTime()
	local DrillTimeLeft = math.Round(CurTime() - DrillSTime - DrillTime)
	local percent = self.LastPercent or math.Clamp((CurTime() - DrillSTime) / self.DrillTime, 0, 1)
	if self.NewDrillTime then
		percent = self.LastPercent or math.Clamp((CurTime() - DrillSTime+(self.DrillTime-self.NewDrillTime)) / self.DrillTime, 0, 1)
	end
	
	local OTbl = OverlayInfo[OverlayID]
	
	local Status = "DRILLING IN PROGRESS"
	local DColor = OTbl.TColor
	local BColor = OTbl.BColor
	local OColor = Color(255,255,255,255)
	
	local DrillText = math.abs(DrillTimeLeft*-1) .. " SECONDS"
	if OTbl.Percent then
		DrillText = math.Round(percent*100) .. "%"
	end

	if self.Jammed then
		Status = "// DRILL JAMMED //"
		DrillText = "// ERROR //"
		DColor = Color(200,0,0,255)
		BColor = Color(200,0,0,255)
		OColor = Color(200,25,25, 255)
	end
		
	cam.Start3D2D( pos, ang, .1);
		surface.SetMaterial( DrillOverlay )
		surface.SetDrawColor(OColor)
		surface.DrawTexturedRect( -395, 199.5, 176, 93.5)		
        draw.RoundedBox( 0, OTbl.BW, OTbl.BH, math.Round(percent*OTbl.BWS), OTbl.BHS, BColor)
		draw.SimpleText(Status, 'Drill_Text', OTbl.TW, OTbl.StatusH, DColor, 1, 1);
		draw.SimpleText(DrillText, 'Drill_Text', OTbl.TW, OTbl.TH, DColor, 1, 1);
	cam.End3D2D();		
end

function ENT:OnRemove( )
    if IsValid(self.DrillPlate) then
		self.DrillPlate:Remove()	
    end		
	if self.DrillSound then
	    self.DrillSound:Stop()
	end
end	

