-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_helicopter_caracal_armed/cl_init.lua
include("shared.lua")

function ENT:DamageFX()
	self.nextDFX = self.nextDFX or 0

	if self.nextDFX < CurTime() then
		self.nextDFX = CurTime() + 0.05

		local HP = self:GetHP()
		local MaxHP = self:GetMaxHP()

		if HP > MaxHP * 0.25 then return end

		local effectdata = EffectData()
			effectdata:SetOrigin( self:LocalToWorld( Vector(-10,0,80) ) )
			effectdata:SetNormal( self:GetUp() )
			effectdata:SetMagnitude( math.Rand(0.5,1.5) )
			effectdata:SetEntity( self )
		util.Effect( "lvs_exhaust_fire", effectdata )
	end
end

function ENT:OnFrame()
	self:AnimRotor()
	self:AnimRearHatch()
	self:DamageFX()
end

function ENT:AnimRotor()
	local RPM = self:GetThrottle() * 2500

	self.RPM = self.RPM and (self.RPM + RPM * RealFrameTime() * 0.5) or 0

	self:SetPoseParameter("rotor_spin", self.RPM )
	self:InvalidateBoneCache()
end

-- ManipulateBone* copy their argument: 4 scratch values instead of 10 userdata per frame.
local hatchOpen, hatchFold, hatchDown, hatchUp = Angle(), Angle(), Vector(), Vector()
function ENT:AnimRearHatch()
	local Tval = self:GetRearHatch() and 32 or 0
	local Rate = 50 * RealFrameTime()
	
	self.smRH = self.smRH and self.smRH + math.Clamp(Tval - self.smRH,-Rate,Rate) or 0

	hatchOpen:SetUnpacked( 0, 0, self.smRH*2.6 )
	hatchFold:SetUnpacked( 0, 0, -self.smRH*3 )
	hatchDown:SetUnpacked( 0, 0, -self.smRH*0.8 )
	hatchUp:SetUnpacked( 0, 0, self.smRH*0.8 )

	self:ManipulateBoneAngles( 13, hatchOpen )
	self:ManipulateBoneAngles( 14, hatchFold )
	self:ManipulateBoneAngles( 15, hatchOpen )
	self:ManipulateBoneAngles( 16, hatchFold )
	self:ManipulateBoneAngles( 17, hatchOpen )
	self:ManipulateBoneAngles( 18, hatchFold )

	self:ManipulateBonePosition( 19, hatchDown )
	self:ManipulateBonePosition( 20, hatchUp )
	self:ManipulateBonePosition( 21, hatchDown )
	self:ManipulateBonePosition( 22, hatchUp )

end

MarnalHeliHUD.Install(ENT)



