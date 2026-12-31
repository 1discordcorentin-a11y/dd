-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_alarm/cl_init.lua
include('shared.lua')

net.Receive("PBankRB_Alarm", function() 
    local Entity, Computer, Bool = net.ReadEntity(), net.ReadEntity(), net.ReadBool()
	
	if !Entity or !IsValid(Entity) then return end
	Entity.Alarm = Bool
	
	if Bool then
		if Entity.AlarmSound then 
       		Entity.AlarmSound:Play()
		else	
			Entity.AlarmSound = CreateSound(Entity, PDRobberyConfig.AlarmSound)
			Entity.AlarmSound:SetSoundLevel(PDRobberyConfig.AlarmSoundLevel)
			Entity.AlarmSound:Play()
    	end	
		Computer.TrigAlarm = true
    else
	    if Entity.AlarmSound then
		    Entity.AlarmSound:Stop()
		end
		Computer.TrigAlarm = false
    end	
end)

function ENT:Think()
end

function ENT:Initialize ( )
	self.pv = util.GetPixelVisibleHandle();
	self.Alarm = false
end

local matLight = Material( "sprites/light_ignorez" )
function ENT:Draw()
	if self.Alarm then
		local truePos = self:LocalToWorld(Vector(0, 0, -12));

		local ViewNormal = truePos - EyePos()
		local Distance = ViewNormal:Length()
		ViewNormal:Normalize()
		local LightPos = truePos + ViewNormal * -6

		render.SetMaterial( matLight )
			
		local Visibile	= util.PixelVisible(LightPos, 16, self.pv)	
		if (!Visibile) then return end
				
		local Size = math.Clamp(Distance * Visibile * 2, 0, 70)
				
		Distance = math.Clamp(Distance, 32, 800);
		local Alpha = math.Clamp((1000 - Distance) * Visibile, 0, 100);
			
		local Col = Color(255, 0, 0, Alpha);
				
		render.DrawSprite(LightPos, Size, Size, Col, Visibile)
		render.DrawSprite(LightPos, Size * 0.4, Size * 0.4, Col, Visibile);
	end
	
	self:DrawModel();
end


function ENT:OnRemove( )
    if self.AlarmSound then
        self.AlarmSound:Stop()
    end
end	

