-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_drilltower/cl_init.lua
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

util.PrecacheModel( "models/zerochain/props_oilrush/zor_drillpipe.mdl" )

function ENT:Draw()
	self:DrawModel()
end

function ENT:Initialize()
	self.ReadyForClientUpdates = false
	timer.Simple(0.25,function()
		if(IsValid(self))then
			self.ReadyForClientUpdates = true
		end
	end)

	local maxSpeed = zrush.config.Machine[self.MachineID].Speed * 2
	local current_Speed = zrush.config.Machine[self.MachineID].Speed * ( 1 + self:GetSpeedBoost() )
	self.SoundPitch = math.Clamp( ( (140/maxSpeed) * current_Speed), 0,140)
	self.SoundChange = false
end



// This Updates some of the Sound Info
function ENT:UpdateSoundInfo()
	local maxSpeed = zrush.config.Machine[self.MachineID].Speed * 2
	local current_Speed = zrush.config.Machine[self.MachineID].Speed * ( 1 + self:GetSpeedBoost() )
	self.SoundPitch = math.Clamp( ( (140/maxSpeed) * current_Speed), 0,140)
	self.SoundChange = true
end

// The Sound of the machine when its working
function ENT:WorkSound()

	local currentState = self:GetState()
	local MoveSound =  kvnSon(self, "zrush_sfx_drill")

	if self.SoundObj_Jammed ~= nil then
		if self.SoundObj_Jammed:IsPlaying() then
			self.SoundObj_Jammed:Stop()
		end
	end

	if (currentState == "IS_WORKING" || self.SoundChange == true) then
		if self.SoundObj == nil then self.SoundObj = MoveSound end
		if self.SoundObj:IsPlaying() == false || self.SoundChange == true then
			self.SoundObj:Play()
			self.SoundObj:ChangeVolume(0.7,0)
			self.SoundObj:ChangePitch( self.SoundPitch, 0.1 )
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

net.Receive("zrush_Drill_RebuildPipes_net",function(len,ply)
    local entIndex = net.ReadFloat()
	local ent = Entity(entIndex)
	if(IsValid(ent))then
		ent:Rebuild_ClientPipes()
	end
end)

// This spawns the visual pipes in the tower
function ENT:Rebuild_ClientPipes()

	local PipesInMachine =  zrush.f.zrush_ReturnBoostValue(self.MachineID,"ExtraPipes",self)
	// If the pipecount change then we rebuild the pipes

	if (self.Pipes ~= nil )then
		for i = 1, table.Count(self.Pipes) do
			local pipe = self.Pipes[i]
			if IsValid(pipe) then pipe:Remove() end
		end
	end

	self.Pipes = {}

	for i = 0, PipesInMachine - 1 do
		local pipe = ClientsideModel("models/zerochain/props_oilrush/zor_drillpipe.mdl" ,RENDERMODE_NORMAL )

		pipe:SetPos(self:LocalToWorld(Vector(0,0,50+85*i)))
		pipe:SetAngles(self:LocalToWorldAngles(Angle(-90,0,0)))

		pipe:Spawn()
		pipe:Activate()

		pipe:SetParent(self,self:LookupAttachment("pipe"))

		pipe:SetNoDraw(true)

		table.insert(self.Pipes,pipe)
	end

	// Here we set the Pipes visibility and installed status
	for i = 1, table.Count(self.Pipes) do

		local pipe = self.Pipes[i]
		if IsValid(pipe) then
			if(i <= self:GetPipes())then
				pipe:SetNoDraw(false)
			else
				pipe:SetNoDraw(true)
			end
		end
	end
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Think()
	self:SoundSwitch()
	self:SetNextClientThink( CurTime())
    return true
end

function ENT:OnRemove()
	if self.SoundObj_Jammed then self.SoundObj_Jammed:Stop() end
	if self.SoundObj then self.SoundObj:Stop() end

	if self.Pipes then
		for I = 1, table.Count(self.Pipes) do
			local pipe = self.Pipes[I]
			if(IsValid(pipe))then
				pipe:Remove()
			end
		end
	end
end

