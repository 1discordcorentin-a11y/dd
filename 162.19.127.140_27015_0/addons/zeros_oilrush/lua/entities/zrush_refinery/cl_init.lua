-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_refinery/cl_init.lua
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

local Ability_refining_Icon = Material("materials/zerochain/zrush/ui/zrush_refining_icon.png", "smooth")

function ENT:Draw()
	self:DrawModel()

	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 500)then
		self:Draw_MainInfo()
	end
end

// This creates the looped effect
function ENT:CreateLoopVFX(particle)
	ParticleEffectAttach( particle, PATTACH_POINT_FOLLOW , self, self:LookupAttachment("effect01") )
end

// This returns if and what effect we should have
function ENT:ReturnLoopVFX()
	local ExpectedLoopedParticle = false
	local state = self:GetState()

	if(state == "REFINING")then
		ExpectedLoopedParticle = "zrush_burner"
	elseif(state == "OVERHEAT")then
		ExpectedLoopedParticle = "zrush_refinery_overheat"
	end

	return ExpectedLoopedParticle
end


local time = 0
local progress = 0

function ENT:Draw_MainInfo(col)
	local lColor = zrush.Fuel[self:GetFuelTypeID()].color
	local nAng = self:GetAngles()
	nAng:RotateAroundAxis(self:GetForward(),90)

	local nPosA = self:GetPos() + self:GetForward()*-0.1 + self:GetRight()*24.4 + self:GetUp()*69.5

	if(time > 100)then
		time = 0
	else
		local boostBoni = zrush.f.zrush_ReturnBoostValue(self.MachineID,"SpeedBoost",self)
		time = time + (0.7 - (0.2 *boostBoni))
		progress = (1 / 100) * time
	end

	local state = self:GetState()

	cam.Start3D2D(nPosA , nAng, 0.1)
		draw.RoundedBox( 0, -53, -50, 108, 108, Color(lColor.r*0.25,lColor.g*0.25,lColor.b*0.25,lColor.a*0.95) )
		if(state == "REFINING")then
			surface.SetDrawColor( lColor )
			surface.SetMaterial( Ability_refining_Icon )
			surface.DrawTexturedRectRotated( 0, 0, 100, 100 ,  Lerp(progress, 360 ,0) )
		end
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Initialize()
	local maxSpeed = zrush.config.Machine[self.MachineID].Speed * 2
	local current_Speed = zrush.config.Machine[self.MachineID].Speed * ( 1 + self:GetSpeedBoost() )
	self.SoundPitch = math.Clamp( ( (140/maxSpeed) * current_Speed), 0,140)
	self.SoundChange = false
end

// This Updates some of the Sound Info
function ENT:UpdateSoundInfo()
	local maxSpeed = zrush.config.Machine[self.MachineID].Speed * 2
	local current_Speed = zrush.config.Machine[self.MachineID].Speed * ( 1 + self:GetSpeedBoost() )
	self.SoundPitch = math.Clamp( ( (200/maxSpeed) * current_Speed), 0,200)
	self.SoundChange = true
end

// The Sound of the machine when its working
function ENT:WorkSound()
	local currentState = self:GetState()
	local MoveSound =  kvnSon(self, "zrush_sfx_refine")

	if self.SoundObj_OverHeat ~= nil then
		if self.SoundObj_OverHeat:IsPlaying() then
			self.SoundObj_OverHeat:Stop()
		end
	end

	if (currentState == "REFINING" || self.SoundChange == true) then
		if self.SoundObj == nil then self.SoundObj = MoveSound end
		if self.SoundObj:IsPlaying() == false || self.SoundChange == true then
			self.SoundObj:Play()
			self.SoundObj:ChangeVolume(0,0)
			self.SoundObj:ChangeVolume(1,1)
			self.SoundObj:ChangePitch( self.SoundPitch, 1 )
		end
		self.SoundChange = false
	else
		if self.SoundObj == nil then self.SoundObj = MoveSound end
		if self.SoundObj:IsPlaying() == true then
			self.SoundObj:ChangeVolume(0,0.3)
			self.SoundObj:Stop()
		end
	end
end

// The Sound of the Machine when its Jammed
function ENT:OverHeatSound()
	local currentState = self:GetState()
	local MoveSound =  kvnSon(self, "zrush_sfx_overheat_loop")

	if self.SoundObj ~= nil then
		if self.SoundObj:IsPlaying() then
			self.SoundObj:Stop()
		end
	end

	if (currentState == "OVERHEAT") then
		if self.SoundObj_OverHeat == nil then self.SoundObj_OverHeat = MoveSound end
		if self.SoundObj_OverHeat:IsPlaying() == false then
			self.SoundObj_OverHeat:Play()
			self.SoundObj_OverHeat:ChangeVolume(0,0)
			self.SoundObj_OverHeat:ChangeVolume(1,0.1)
			self.SoundObj_OverHeat:ChangePitch( 70, 0.3)
		end
	else
		if self.SoundObj_OverHeat == nil then self.SoundObj_OverHeat = MoveSound end
		if self.SoundObj_OverHeat:IsPlaying() == true then
			self.SoundObj_OverHeat:ChangeVolume(0,0.3)
			self.SoundObj_OverHeat:Stop()
		end
	end
end

// This switches between Work and Event Sound
function ENT:SoundSwitch()
	if(self:GetOverHeat())then
		self:OverHeatSound()
	else
		self:WorkSound()
	end
end

function ENT:Think()
	self:SoundSwitch()
	self:SetNextClientThink( CurTime())
    return true
end

function ENT:OnRemove()
	if self.SoundObj_OverHeat then self.SoundObj_OverHeat:Stop() end
	if self.SoundObj then self.SoundObj:Stop() end
end

