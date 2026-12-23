-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_drillhole/cl_init.lua
-- KAVEN (perf, 23/09/2026) : un son cree une seule fois par entite et par nom,
-- au lieu d'un objet son moteur cree puis jete a chaque image.
local function kvnSon(ent, nom)
	local c = ent.KvnSons
	if not c then c = {} ent.KvnSons = c end
	local s = c[nom]
	if not s then s = CreateSound(ent, nom) c[nom] = s end
	return s
end

include("shared.lua")


//----------------------------//
function ENT:Draw()
	self:DrawModel()
end
function ENT:DrawTranslucent()
	self:Draw()
end
function ENT:Think()
	self:GasSound()
	self:SetNextClientThink( CurTime())
    return true
end

// The Sound of the gas
function ENT:GasSound()

	local currentState = self:GetState()
	local MoveSound =  kvnSon(self, "zrush_sfx_butangas")

	if (currentState == "NEED_BURNER" ) then
		if self.SoundObj == nil then self.SoundObj = MoveSound end
		if self.SoundObj:IsPlaying() == false || self.SoundChange == true then
			self.SoundObj:Play()
			self.SoundObj:ChangeVolume(0.6,0)
		end
		self.SoundChange = false
	else
		if self.SoundObj == nil then self.SoundObj = MoveSound end
		if self.SoundObj:IsPlaying() == true then
			self.SoundObj:ChangeVolume(0,0)
			self.SoundObj:Stop()
		end
	end
end



// This creates the looped effect
function ENT:CreateLoopVFX(particle)
	ParticleEffect( particle, self:GetPos() + self:GetUp()*10, self:GetAngles(), self )
end

// This returns if and what effect we should have
function ENT:ReturnLoopVFX()
	local ExpectedLoopedParticle = false
	if(self:GetState() == "NEED_BURNER")then
		ExpectedLoopedParticle = "zrush_butangas"
	end
	return ExpectedLoopedParticle
end

