-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/weapons/gmod_tool/stools/securitydoor.lua
TOOL.Category		= "ToBadForYou" 
TOOL.Name		= "#Security Door" 
TOOL.Command		= nil 
TOOL.ConfigName		= ""

TOOL.Information = {
	{name = "left", stage = 0},
	{name = "left_door", stage = 1},
	{name = "left_scanner1", stage = 2},
	{name = "left_scanner2", stage = 3},
	{name = "right_cancel", stage = 1},
	{name = "right_cancel", stage = 2},
	{name = "right_cancel", stage = 3}
};

TOOL.ClientConVar[ "skin" ] = "12"

if CLIENT then 
	language.Add( "Tool.securitydoor.name", "Security Doors")
	language.Add( "Tool.securitydoor.desc", "Setup security doors for the vault area or any other important location")
	language.Add("Tool.securitydoor.left", "Start setting up")
	language.Add("Tool.securitydoor.left_door", "Select a door position")
	language.Add("Tool.securitydoor.left_scanner1", "Now select the first keycard scanner location")
	language.Add("Tool.securitydoor.left_scanner2", "Now select the second keycard scanner location")
	language.Add("Tool.securitydoor.right_cancel", "Cancel/Remove Last placed")
	language.Add("Tool.securitydoor.skin", "Skin")	
end 

function TOOL:LeftClick( trace ) 
	if trace.Entity && trace.Entity:IsPlayer() then return false end 
	//Stupid workaround for client calling twice instead of once every click
	if self.Callonce and self.Callonce > CurTime() then return false end
	self.Callonce = CurTime()+0.2
	
	local Player = self:GetOwner()
	local SSkin = self:GetClientInfo("skin")
	
	if self:GetStage() == 0 then
		self:SetStage(1)
		if CLIENT then
			self:CreateGhostEnt("models/props_c17/door01_left.mdl", SSkin, Angle(0,0,0))
		end	
	elseif self:GetStage() == 1 then
		self:SetStage(2)
		if CLIENT then
			if IsValid(self.GhostEnt) then
				self.GhostEnt:Remove()
			end
			self:CreateGhostEnt("models/cryptic/accessUnit.mdl", 1, Angle(0,90,0))
		elseif SERVER then
			local Door = ents.Create("prop_door_rotating")
			Door:SetModel("models/props_c17/door01_left.mdl")
			Door:SetNWBool("keycardreq", true)
			Door.keycardreq = true
			
			local BBMin = Door:OBBMins()
			local pos = Vector(trace.HitPos.X,trace.HitPos.Y,trace.HitPos.Z - (trace.HitNormal.z * BBMin.z) )
			local ang = Player:GetAimVector():Angle()
			
			Door:SetSkin(SSkin)
			Door:SetPos(pos)
			Door:SetAngles(Angle(0, ang.Yaw, 0))
			Door:SetKeyValue("returndelay", "-1")
			Door:SetKeyValue("spawnflags", "32768")
			Door:setKeysNonOwnable(true)
			Door:Fire("lock", "", 0)
			Door:Spawn()
			Door:Activate()	
			self.CDoor = Door
		end
	elseif self:GetStage() == 2 then
	    self:SetStage(3)
		if CLIENT then
			if IsValid(self.GhostEnt) then
				self.GhostEnt:Remove()
			end
			self:CreateGhostEnt("models/cryptic/accessUnit.mdl", 1, Angle(0,90,0))
		elseif SERVER then
			local Scanner1 = ents.Create("tbfy_pdr_keycardscanner")
			
			local Trace = Player:GetEyeTrace()
			local Pos, Ang = Trace.HitPos, Trace.HitNormal:Angle()
			Ang:RotateAroundAxis(Ang:Up(), -90)
			
			Scanner1:SetPos(Pos)
			Scanner1:SetAngles(Ang)

			Scanner1:Spawn()
			Scanner1:Activate()		

			Scanner1.Door = self.CDoor
			self.CDoor.Scanner1 = Scanner1
		end
	elseif self:GetStage() == 3 then
	    self:SetStage(0)
		if CLIENT then
			if IsValid(self.GhostEnt) then
				self.GhostEnt:Remove()
			end		
		elseif SERVER then
			local Scanner2 = ents.Create("tbfy_pdr_keycardscanner")
			
			local Trace = Player:GetEyeTrace()
			local Pos, Ang = Trace.HitPos, Trace.HitNormal:Angle()
			Ang:RotateAroundAxis(Ang:Up(), -90)
			
			Scanner2:SetPos(Pos)
			Scanner2:SetAngles(Ang)

			Scanner2:Spawn()
			Scanner2:Activate()	

			Scanner2.Door = self.CDoor
			self.CDoor.Scanner2 = Scanner2
			self.CDoor.OnRemove = function() 
				if IsValid(self.CDoor.Scanner1) then
					self.CDoor.Scanner1:Remove()
				end
				if IsValid(self.CDoor.Scanner2) then
					self.CDoor.Scanner2:Remove()
				end	
			end
		end
    end	 
	return true
end 
  
function TOOL:RightClick( trace ) 

	if trace.Entity && trace.Entity:IsPlayer() then return false end 

	local Player = self:GetOwner()	
	
	self:SetStage(0)
	if CLIENT then
		if IsValid(self.GhostEnt) then
			self.GhostEnt:Remove()
		end	
	end
	if IsValid(self.CDoor) then
		if IsValid(self.CDoor.Scanner1) then
			self.CDoor.Scanner1:Remove()
		end
		if IsValid(self.CDoor.Scanner2) then
			self.CDoor.Scanner2:Remove()
		end
		self.CDoor:Remove()
	end
end 
  
function TOOL.BuildCPanel(CPanel)  
	CPanel:AddControl("Header", {Text = "#Tool.securitydoor.name", Description	= "#Tool.securitydoor.desc"}) 
	CPanel:AddControl("Slider", {Label = "#Tool.securitydoor.skin", Max = 13, Command = "securitydoor_skin"})
end 

function TOOL:Deploy()
end

function TOOL:Holster()
	if CLIENT then
		if IsValid(self.GhostEnt) then
			self.GhostEnt:Remove()
		end	
	end
end


function TOOL:CreateGhostEnt(model, skin, ang)	
	self.GhostEnt =  ClientsideModel(model, RENDERGROUP_OPAQUE)

	self.GhostEnt:SetModel(model)
	self.GhostEnt:SetSkin(skin)
	self.GhostEnt:SetPos(Vector(0,0,0))
	self.GhostEnt:SetAngles(Angle(0,0,0))
	self.GhostEnt:Spawn()
	self.GhostEnt.Ang = ang

	self.GhostEnt:SetRenderMode(RENDERMODE_TRANSALPHA)
	self.GhostEnt:SetColor(Color( 255, 255, 255, 150))
end

function TOOL:UpdateGhostEnt()
	if !IsValid(self.GhostEnt) then return end
	
	local Player = self:GetOwner()
	local tr = util.GetPlayerTrace(Player)
	local trace = util.TraceLine(tr)

	if (!trace.Hit) then return end
	
	local Pos, Ang
	
	if self:GetStage() == 1 then
		local ang = Player:GetAimVector():Angle() 
		local BBMin = self.GhostEnt:OBBMins()
		Pos = Vector(trace.HitPos.X, trace.HitPos.Y, trace.HitPos.Z - (trace.HitNormal.z * BBMin.z))
		Ang = Angle(0, ang.Yaw, 0) + self.GhostEnt.Ang
	else
		local Trace = Player:GetEyeTrace()
		Pos, Ang = Trace.HitPos, Trace.HitNormal:Angle()
		Ang:RotateAroundAxis(Ang:Up(), -90)		
	end

	self.GhostEnt:SetPos(Pos)
	self.GhostEnt:SetAngles(Ang)
	self.GhostEnt:SetNoDraw(false)
end


function TOOL:Think()
	if IsValid(self.GhostEnt) then
		self:UpdateGhostEnt()
	end
end
