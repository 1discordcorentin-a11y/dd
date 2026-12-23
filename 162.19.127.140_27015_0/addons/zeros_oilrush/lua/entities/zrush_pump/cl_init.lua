-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_pump/cl_init.lua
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

function ENT:Initialize()
	local basePitch = 100 / (zrush.config.Machine["Pump"].Speed / 4)
	self.SoundPitch = math.Clamp( (basePitch + (100 * self:GetSpeedBoost())), 0,255)

	self.SoundChange = false
end

// This Updates some of the Sound Info
function ENT:UpdateSoundInfo()
	local basePitch = 100 / (zrush.config.Machine["Pump"].Speed / 4)
	self.SoundPitch = math.Clamp( (basePitch + (100 * self:GetSpeedBoost())), 0,255)

	self.SoundChange = true
end

// The Sound of the machine when its working
function ENT:WorkSound()
	local currentState = self:GetState()
	local MoveSound =  kvnSon(self, "zrush_sfx_pump")

	if self.SoundObj_Jammed ~= nil then
		if self.SoundObj_Jammed:IsPlaying() then
			self.SoundObj_Jammed:Stop()
		end
	end

	if (currentState == "PUMPING" || self.SoundChange == true) then
		if self.SoundObj == nil then self.SoundObj = MoveSound end
		if self.SoundObj:IsPlaying() == false || self.SoundChange == true then
			self.SoundObj:Play()
			self.SoundObj:ChangeVolume(0,0)
			self.SoundObj:ChangeVolume(1,1)
			self.SoundObj:ChangePitch( self.SoundPitch, 0 )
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
function ENT:JammedSound()
	local currentState = self:GetState()
	local MoveSound =  kvnSon(self, "zrush_sfx_jammed")

	if self.SoundObj ~= nil then
		if self.SoundObj:IsPlaying() then
			self.SoundObj:Stop()
		end
	end

	if (currentState == "JAMMED") then
		if self.SoundObj_Jammed == nil then self.SoundObj_Jammed = MoveSound end
		if self.SoundObj_Jammed:IsPlaying() == false then
			self.SoundObj_Jammed:Play()
			self.SoundObj_Jammed:ChangeVolume(0,0)
			self.SoundObj_Jammed:ChangeVolume(1,0.1)
			self.SoundObj_Jammed:ChangePitch( 70, 0.3)
		end
	else
		if self.SoundObj_Jammed == nil then self.SoundObj_Jammed = MoveSound end
		if self.SoundObj_Jammed:IsPlaying() == true then
			self.SoundObj_Jammed:ChangeVolume(0,0.3)

			if ( ( self.lastSoundStop or CurTime() ) > CurTime() ) then return end
			self.lastSoundStop = CurTime() + 5

			timer.Simple(2,function()
				if(IsValid(self))then
					self.SoundObj_Jammed:Stop()
				end
			end)
		end
	end
end

// This switches between Work and Event Sound
function ENT:SoundSwitch()
	if(self:GetJammed())then
		self:JammedSound()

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
	if self.SoundObj_Jammed then self.SoundObj_Jammed:Stop() end
	if self.SoundObj then self.SoundObj:Stop() end
end

