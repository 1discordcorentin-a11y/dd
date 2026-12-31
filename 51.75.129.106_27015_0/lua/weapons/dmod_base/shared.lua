-- oink.industries
-- lua source: lua/weapons/dmod_base/shared.lua
if SERVER then
	include("smokesystem_functions.lua")
else
	include("smokesystem_effects.lua")
end
include("smokesystem_config.lua")
SWEP.Spawnable = false
SWEP.Author = "Dark Cocaine"
SWEP.Instructions = "Left click to get high, right click to pass."
SWEP.Slot = 3
SWEP.SlotPos = 5
SWEP.ViewModelFOV = 70
SWEP.DrawCrosshair = false
SWEP.HoldType = "normal"
SWEP.BobScale = .5
SWEP.SwayScale = .5
SWEP.Spawnable = false
SWEP.UseHands = true
SWEP.PrimaryAmmo = ""
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
game.AddParticles("particles/lighter.pcf")
PrecacheParticleSystem("lighter_flame")
function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Lit")
	self:NetworkVar("Bool", 1, "HotFix")
	self:NetworkVar("Int", 0, "WeedType")
	self:NetworkVar("Int", 1, "WeedAmount")
	self:NetworkVar("Int", 2, "Stage")
end
function SWEP:Initialize()
	self:SetStage(self:GetClass() == "dmod_cigarettes" and 0 or 1)
	self:SetWeedAmount(100)
	self:SetWeedType(self.DrugType)
	self:SetLit(false)
	self.PredictedFuncs = {}
	self.CigHotFix = nil
	self:SetHotFix(false)
	util.PrecacheModel(self.litmodel)
end
function SWEP:PredictedDelay(id, time, func)
	self.PredictedFuncs[id] = {CurTime()+time, func}
end
function SWEP:Think()
	if !IsValid(self.Owner) or !IsValid(self) then return end
	if self.Owner:Alive() and self.Owner:WaterLevel() > 2 and self:GetLit() then
		self.Owner:ConCommand("lastinv")
	end
	if SERVER and self:GetLit() and self.NextAmmoTick < CurTime() then
		self:SetWeedAmount(self:GetWeedAmount()-1)
		self.NextAmmoTick = CurTime()+2
		if self:GetWeedAmount() < 1 then
			self.Owner:StripWeapon(self:GetClass())
		end
	end
	if CLIENT then
		if self.Owner == LocalPlayer() and GetViewEntity() == LocalPlayer() and self.JointModel != nil then
			self.JointModel:Remove()
			self.JointModel = nil
		end
	end
	for k,v in pairs(self.PredictedFuncs) do
		if v[1] <= CurTime() then v[2](); self.PredictedFuncs[k] = nil end
	end
end
function SWEP:Deploy()
	self:SetWeedAmount(Either(self:GetWeedAmount() != 100, self:GetWeedAmount(), 100))
	self:SetStage(Either(self:GetStage() > 1, self:GetStage(), Either(self:GetClass() == "dmod_cigarettes", 0, 1)))
	self:SetLit(Either(self:GetLit(), self:GetLit(), false))
	self:SetWeedType(self.DrugType)
	self:SetHoldType("normal")
	self.NextAmmoTick = CurTime()
	self.PredictedFuncs = {}
	self:SendWeaponAnim(self.Anims["drawwep"])
	self:SetNextPrimaryFire(CurTime()+1)
	return true
end
function SWEP:Holster()
	if !IsValid(self) or !IsValid(self.Owner) then return end
	if self.JointModel != nil then
		self.JointModel:Remove()
		self.JointModel = nil
	end
	if !self:GetLit() then
		self:SetStage(Either(self:GetClass() == "dmod_cigarettes", 0, 1))
		self.PredictedFuncs = {}
	else
		if CLIENT then
			self:FlickButt()
		else
			timer.Simple(.05, function()
				if !IsValid(self) or !IsValid(self.Owner) or !self.Owner:Alive() then return end
				self.Owner:StripWeapon(self:GetClass())
			end)
		end
	end
	return true
end
function SWEP:OnDrop()
	self:SetStage(Either(self:GetClass() == "dmod_cigarettes", 0, 1))
	self:SetLit(false)
	if self.JointModel != nil then
		self.JointModel:Remove()
		self.JointModel = nil
	end
end
function SWEP:OnRemove()
	if self.JointModel != nil then
		self.JointModel:Remove()
		self.JointModel = nil
	end
end
function SWEP:PrimaryAttack()
	if !IsValid(self) or !IsValid(self.Owner) then return end
	if self:GetStage() == 0 then
		self:SendWeaponAnim(self.Anims["cigs"])
		self:SetNextPrimaryFire(CurTime()+self.waitTime["cigsbox"])
		self:PredictedDelay("getcigsout", self.waitTime["cigs"], function()
			if IsValid(self) then
				self:SetStage(1)
			end
		end)
	elseif self:GetStage() == 1 then
		self:SendWeaponAnim(self.Anims["light"])
		self:SetNextPrimaryFire(CurTime() + self.waitTime["light"])
		self:PredictedDelay("setlit", self.waitTime["setlit"], function()
			if IsValid(self) then
				self:SetLit(true)
				self:SetStage(2)
				self.CigHotFix2 = true
			end
		end)
		if CLIENT and IsFirstTimePredicted() then
			self:PredictedDelay("openlighter", self.waitTime["lightopen"], function()
				surface.PlaySound("drugsmokeables/zippo_open.wav")
			end)
			self:PredictedDelay("lightlighter", self.waitTime["lightlight"], function()
				if !IsValid(self) or !IsValid(self.Owner) then return end
				if GetViewEntity() == LocalPlayer() and SmokeCFG.EnableLighterFlame then
					ParticleEffectAttach("lighter_flame", PATTACH_POINT_FOLLOW, self.Owner:GetViewModel(), 2)
				end
				surface.PlaySound("drugsmokeables/flick"..math.random(1,4)..".wav")
				local effectdata = EffectData()
				effectdata:SetOrigin(LocalPlayer():GetViewModel():GetAttachment(2).Pos)
				effectdata:SetScale(.01)
				effectdata:SetRadius(.05)
				effectdata:SetMagnitude(.01)
				effectdata:SetNormal(Vector(0, 0, 1))
				util.Effect("Sparks", effectdata)
			end)
			self:PredictedDelay("closelighter", self.waitTime["closelighter"], function()
				surface.PlaySound("drugsmokeables/zippo_close.wav")
			end)
			self:PredictedDelay("bypassshit", self.waitTime["turnlighteroff"], function()
				if IsValid(self) and IsValid(self.Owner) then
					self.Owner:GetViewModel():StopParticleEmission()
					self.CigHotFix2 = false
				end
			end)
		end
	elseif self:GetStage() == 2 then
		self:DoHotFix(false)
		self:SendWeaponAnim(self.Anims["drag"])
		self.BobScale = .1
		self.SwayScale = .1
		self:PredictedDelay("stopsmoking", self.waitTime["stopsmoking"], function()
			if !IsValid(self) then return end
			self:SendWeaponAnim(self.Anims["stopsmoking"])
			self.BobScale = .5
			self.SwayScale = .5
		end)
		self:PredictedDelay("exhale", self.waitTime["exhalesmoke"], function()
			if !IsValid(self) or !IsValid(self.Owner) then return end
			self:EmitSound("player/suit_sprint.wav", 100, 60)
			local ply = self.Owner
			local weedtype = self:GetWeedType()
			local smokeeffect = EffectData()
			smokeeffect:SetOrigin(ply:GetShootPos())
			smokeeffect:SetEntity(self)
			smokeeffect:SetStart(ply:GetShootPos())
			smokeeffect:SetNormal(ply:GetAimVector())
			smokeeffect:SetAttachment(1)
			util.Effect("dmod_lungsmoke", smokeeffect)
			self:SetWeedAmount(self:GetWeedAmount()-5)
			if SERVER then
				SmokeSystemServerEffect(self:GetWeedType(), ply)
			end
			if ply.SmokeSystemEffects == nil or table.Count(ply.SmokeSystemEffects) < 1 then
				ply.SmokeSystemEffects = {}
			end
			if ply.SmokeSystemEffects[weedtype] == nil or !timer.Exists(ply:SteamID64().."drugend"..weedtype) then
				ply.SmokeSystemEffects[weedtype] = {CurTime(), 1}
				timer.Create(ply:SteamID64().."drugend"..weedtype, Either(SmokeCFG.GlobalEffectTimeEnabled, SmokeCFG.GlobalEffectTime, SmokeCFG.StrainDurations[weedtype]), 1, function()
					AdjustSmokeSystemTimers(ply, weedtype)
				end)
			else
				ply.SmokeSystemEffects[weedtype][2] = ply.SmokeSystemEffects[weedtype][2]+1
				timer.Adjust(ply:SteamID64().."drugend"..weedtype, timer.TimeLeft(ply:SteamID64().."drugend"..weedtype)+Either(SmokeCFG.GlobalEffectTimeEnabled, SmokeCFG.GlobalEffectTime, SmokeCFG.StrainDurations[weedtype]), 1, function()
					AdjustSmokeSystemTimers(ply, weedtype)
				end)
			end
		end)
		self:PredictedDelay("cighotfix1", .3, function()
			if IsValid(self) then
				self.CigHotFix = true
			end
		end)
		self:PredictedDelay("cighotfix2", 6.13, function()
			if IsValid(self) then
				self.CigHotFix = false
			end
		end)
		self:PredictedDelay("coughmaybe", self.waitTime["cough"], function()
			if !IsValid(self) then return end
			if math.random(1,3) == 2 then
				self:EmitSound("ambient/voices/cough"..math.random(1,4)..".wav", 100, 100)
			end
		end)
		self:SetNextPrimaryFire(CurTime()+self.waitTime["postexhale"])
	end
end
function AdjustSmokeSystemTimers(ply, weedtype)
	if !IsValid(ply) or ply.SmokeSystemEffects == nil or ply.SmokeSystemEffects[weedtype] == nil or table.Count(ply.SmokeSystemEffects) < 1 then return end
	if CLIENT then
		ply:SetDSP(1)
		SmokeSystemClientEffect(weedtype, ply.SmokeSystemEffects[weedtype][2])
	end
	ply.SmokeSystemEffects[weedtype] = nil
end	
function SWEP:SecondaryAttack()
	if CLIENT then return end
	local lookatent = self.Owner:GetEyeTrace().Entity
	if !IsValid(self.Owner) or !IsValid(lookatent) or !lookatent:IsPlayer() or self.Owner:GetPos():Distance(lookatent:GetPos()) > 78 or lookatent:GetActiveWeapon().Category == self.Category then return end
	self.Owner:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_GIVE, true)
	local wep = self:GetClass()
	lookatent:Give(wep)
	lookatent:SelectWeapon(wep)
	local otherwep = lookatent:GetActiveWeapon()
	if !IsValid(otherwep) then return end
	otherwep:SetTheShit(self:GetWeedAmount(), self:GetWeedType(), self:GetLit(), self:GetStage())
	if self:GetLit() then
		otherwep:DoHotFix(true)
	end
	self.Owner:StripWeapon(wep)
end
function SWEP:SetTheShit(am, typ, lit, stage)
	self:SetWeedAmount(am)
	self:SetWeedType(typ)
	self:SetLit(lit)
	self:SetStage(stage)
	timer.Simple(.8, function()
		if SERVER then
			net.Start("smokesystem_updateswep")
			net.WriteEntity(self)
			net.WriteFloat(am)
			net.WriteFloat(typ)
			net.WriteBool(lit)
			net.WriteFloat(stage)
			net.Broadcast()
		end
	end)
end
function SWEP:DoHotFix(bool)
	if !IsValid(self) then return end
	self:SetHotFix(bool)
end
function SWEP:FlickButt()
	if SERVER or !IsFirstTimePredicted() then return end
	local prop = ents.CreateClientProp()
	prop:SetModel(self.litmodel)
	prop:SetPos(self.Owner:EyePos() + self.Owner:EyeAngles():Forward()*5)
	prop:Spawn()
	prop:PhysicsInit(SOLID_VPHYSICS)
	prop:SetSolid(SOLID_VPHYSICS)
	local phys = prop:GetPhysicsObject()
	if IsValid(phys) then
		phys:Wake()
		phys:AddVelocity(LocalPlayer():GetVelocity() + self.Owner:EyeAngles():Forward()*200)
		phys:AddAngleVelocity(Vector(200, 200, 50))
	end
	prop:SetMoveType(MOVETYPE_VPHYSICS)
	prop:SetColor(Color(185, 185, 185))
	timer.Simple(10, function()
		if IsValid(prop) then
			prop:Remove()
		end
	end)
end
function SWEP:DrawWorldModel()
	if !IsValid(self) or !IsValid(self.Owner) or self.Owner:GetModel() == "models/error.mdl" then return end
	local model = self.JointModel or self:CreateJoint()
	if !IsValid(model) then return end
	if self:GetLit() then
		model:SetModel(self.litmodel)
	end
	local pos, ang = self:GetMouthStuff()
	model:SetPos(pos)
	model:SetAngles(ang)
	model:DrawModel()
end
function SWEP:GetMouthStuff()
	if !IsValid(self) or !IsValid(self.Owner) then return end
	local ply = self.Owner
	local check = ply:LookupAttachment("mouth")
	if check == 0 or check == nil then return end
	local stuff = ply:GetAttachment(check)
	local pos, ang = stuff["Pos"], stuff["Ang"]
	pos = pos + ang:Forward()*.12
	local head = ply:LookupBone("ValveBiped.Bip01_Head1")
	if head == nil or !head then return end
	headpos, headang = ply:GetBonePosition(head)
	headang:RotateAroundAxis(self:GetUp(), 90)
	return pos, headang
end
function SWEP:CreateJoint()
	if !IsValid(self) or self.JointModel != nil then return end
	local model = ClientsideModel(self:GetLit() and self.litmodel or self:GetModel(), RENDER_GROUP_VIEW_MODEL_OPAQUE)
	if IsValid(model) then
		model:SetPos(self:GetPos())
		model:SetAngles(self:GetAngles())
		model:SetParent(self)
		model:SetModelScale(.65)
	else
		model = nil
	end
	self.JointModel = model
	return model
end
