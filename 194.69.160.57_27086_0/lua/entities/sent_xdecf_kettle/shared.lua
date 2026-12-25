-- oink.industries
-- lua source: lua/entities/sent_xdecf_kettle/shared.lua
local AMOUNT = 1000

ENT.PrintName 		= "#xdecf.E9"
ENT.Category 		= "#xdecf.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
if CLIENT then
	ENT.NextEmit 	= 0
	ENT.Emitter 	= nil
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
else
	ENT.SVNext 		= 0
	ENT.NextHot 	= 0
	ENT.SVSnd 		= nil
	ENT.SVSnd2 		= nil
	ENT.SVPour 		= 0
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "On")
	self:NetworkVar("Bool", 1, "Coffee")
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Float", 0, "Hot")
	self:NetworkVar("Float", 1, "No1")
	if CLIENT then return end
	self:NetworkVarNotify("On", function(_, name, old, new)
		if old == new then return end
		if new then
			self:EmitSound("Weapon_IRifle.Empty")
			if self.SVSnd then self.SVSnd:Stop() end
			self.SVSnd = CreateSound(self, Sound("ambient/machines/turbine_loop_1.wav"))
			self.SVSnd:SetSoundLevel(65) self.SVSnd:Play()
			self.SVSnd:ChangeVolume(0) self.SVSnd:ChangePitch(30)
			self.SVSnd:ChangeVolume(0.3, 0.5)
		else
			self:EmitSound("Weapon_Shotgun.Empty")
			if self.SVSnd then self.SVSnd:FadeOut(1) end
		end
		self:SetNo1(CurTime() + 0.25)
	end)
	self:NetworkVarNotify("Amount", function(_, name, old, new)
		if old == new then return end
		if self:GetCoffee() and new <= 0 then self:SetCoffee(false) end
	end)
end
function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft")
	end
end
function ENT:Think()
	if CLIENT then
		local ply = LocalPlayer()  if not IsValid(ply) or not ply:Alive() then return end
		local seen = self:BeingLookedAtByLocalPlayer()
		if self.CLSeen ~= seen then
			self.CLSeen = seen  self.CLLerp = SysTime() + 0.3
		end
	else
		local now = CurTime()
		self:NextThink(now + 0.1)
		local ang, wl, cof = self:GetAngles(), self:WaterLevel(), self:GetCoffee()
		if self:GetOn() then
			if self:GetAmount() > 0 and self:GetHot() <= 99 and wl < 3 then
				self:SetHot(math.Clamp(self:GetHot() + math.Rand(0, 1)*(1 - 0.5*self:GetAmount()/AMOUNT), 20, 100))
			else self:SetOn(false) end
		end
		local down = (math.Round(math.sqrt(ang.pitch^2 + math.Round(ang.roll)^2)) >= 45)
		if down and self:GetAmount() > 0 and (cof or wl < 3) then
			if self.SVPour ~= 1 then
				if self.SVSnd2 then self.SVSnd2:Stop() self.SVSnd2 = nil end
				self.SVSnd2 = CreateSound(self, Sound("ambient/water/water_flow_loop1.wav"))
				self.SVSnd2:SetSoundLevel(65) self.SVSnd2:Play()
				self.SVSnd2:ChangeVolume(0.3)
				self.SVSnd2:ChangePitch(160 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*80, 0)
				self.SVPour = 1
			end
		elseif wl >= 3 and self:GetAmount() < AMOUNT and not cof then
			if self.SVPour ~= 2 then
				if self.SVSnd2 then self.SVSnd2:Stop() self.SVSnd2 = nil end
				self.SVSnd2 = CreateSound(self, Sound("ambient/water/leak_1.wav"))
				self.SVSnd2:SetSoundLevel(65) self.SVSnd2:Play()
				self.SVSnd2:ChangeVolume(0.3)
				self.SVSnd2:ChangePitch(80 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*160, 0)
				self.SVPour = 2
			end
		elseif self.SVPour > 0 then
			if self.SVSnd2 then self.SVSnd2:FadeOut(0.5) end self.SVPour = 0
		end
		if self.SVPour > 0 then
			if self.SVPour == 2 then
				self:SetHot(math.Clamp((self:GetHot()*self:GetAmount() + 20*30)/(self:GetAmount() + 30), 20, 100))
			end
			if self.SVPour == 1 then
				self.SVSnd2:ChangePitch(160 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*80, 0.25)
				local pos = (self:WorldSpaceCenter() + self:GetRight()*4 + self:GetUp()*6 + VectorRand():GetNormalized()/2)
				local liq = ents.Create("sent_xdecf_liquid")
				liq:SetPos(pos) liq:SetAngles(VectorRand():Angle())
				liq:SetOwner(self) liq:Spawn() liq:Activate() liq:SetHot(self:GetHot()) liq:SetCoffee(cof)
				liq:GetPhysicsObject():SetVelocity(ang:Up()*math.random(128, 256) + VectorRand():GetNormalized()*32)
				SafeRemoveEntityDelayed(liq, 2) if cof then liq:SetAmount(30) end
			else
				self.SVSnd2:ChangePitch(80 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*160, 0.25)
			end
			self:SetAmount(math.Clamp(self:GetAmount() + (self.SVPour == 1 and -30 or 30), 0, AMOUNT))
		end
		if self:IsOnFire() and self.NextHot <= now then self.NextHot = now + 0.5
			self:SetHot(math.min(100, self:GetHot() - wl + math.Rand(1, 2)*(1 - math.Clamp(self:GetAmount()/AMOUNT, 0, 0.8))))
		elseif self:GetHot() > 20 and self.NextHot <= now then self.NextHot = now + 1
			self:SetHot(math.max(20, self:GetHot() - wl/2 - (self:GetAmount() > 0 and math.Rand(0, 0.5) or 2)*(1 - math.Clamp(self:GetAmount()/AMOUNT, 0, 0.8))))
		end
	end
	return true
end
function ENT:OnRemove()
	if self.SVSnd then self.SVSnd:Stop() end if self.SVSnd2 then self.SVSnd2:Stop() end
end

if SERVER then return end

local COL_RED, COL_GREEN, COL_YELLOW = Color(255, 0, 0, 192), Color(0, 255, 0, 192), Color(255, 255, 0, 192)

function ENT:Draw() local now, st, amt, hotv, wsc, up, rgt = CurTime(), SysTime(), self:GetAmount(), self:GetHot(), self:WorldSpaceCenter(), self:GetUp(), self:GetRight()
	self:DrawModel()
	if halo.RenderedEntity() == self then return end
	render.SetMaterial(xdecf_mats["light"])
	if self:GetNo1() <= now then
		local col = (amt <= 0 or hotv >= 90 or self:WaterLevel() >= 3) and COL_RED or COL_GREEN
		if self:GetOn() then col = COL_YELLOW end
		local fwd = self:GetForward()*3.5
		render.DrawSprite(wsc + up*2.1 - fwd + rgt*0.6, 4, 4, col)
		render.DrawSprite(wsc + up*2.1 + fwd + rgt*0.6, 4, 4, col)
	end
	if (self.CLSeen or self.CLLerp > st) then
		local ler = math.Clamp((self.CLLerp - st)/0.25, 0, 1)
		if self.CLSeen then ler = 1 - ler end
		local pp = self:LocalToWorld(Vector(-1.11, 0, 10 + ler + math.sin(st*5)/20))
		cam.Start3D2D(pp, Angle(0, (EyePos() - self:GetPos()):Angle().yaw + 90, 90), 0.015)
		cam.IgnoreZ(true)
		draw.SimpleTextOutlined(self.PrintName, "xdecf_Font1", 0, -32*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		surface.SetFont("xdecf_Font1")  local xx, yy = surface.GetTextSize(self.PrintName)
		surface.SetDrawColor(0, 0, 0, ler*192) surface.DrawRect(-(xx*0.5*ler - 4), -19*10, xx*ler, 2*10)
		surface.SetDrawColor(255, 255, 255, ler*255) surface.DrawRect(-xx*0.5*ler, -19.5*10, xx*ler, 2*10)
		surface.SetDrawColor(0, 0, 0, ler*192)
		surface.SetMaterial(xdecf_mats[self:GetCoffee() and "coffee" or "water"]) xdecf_Circle(24*10, 0, 16*10, 12)
		surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(-24*10, 0, 16*10, 12)
		surface.SetDrawColor(255, 255, 255, ler*255)
		surface.SetMaterial(xdecf_mats[self:GetCoffee() and "coffee" or "water"]) xdecf_Circle(24*10, 0, 15*10, 100, math.Clamp(amt/AMOUNT, 0, 1))
		surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(-24*10, 0, 15*10, 100, math.Clamp(hotv/100, 0, 1))
		draw.SimpleTextOutlined(math.Round(hotv, 1).."℃", "xdecf_Font2", -28*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		draw.SimpleTextOutlined(amt.."ml", "xdecf_Font2", 20*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.IgnoreZ(false)
		cam.End3D2D()
	end
	if not IsValid(self.Emitter) then self.Emitter = ParticleEmitter(wsc)
		self:CallOnRemove("XDEEmitter", function(self) if self.Emitter and IsValid(self.Emitter) then self.Emitter:Finish() self.Emitter = nil end end)
	elseif self.NextEmit <= now then self.NextEmit = now + 0.1
		self.Emitter:SetPos(wsc)
		if hotv >= 50 then local hot = math.Clamp(hotv/100 - 0.25, 0, 1)
			local particle = self.Emitter:Add("particle/particle_smokegrenade", wsc + rgt*4 + up*6 + VectorRand():GetNormalized()/2)
			if particle then
				particle:SetLifeTime(0)
				particle:SetDieTime(math.Rand(1, 2))
				particle:SetStartAlpha(64*hot)
				particle:SetEndAlpha(0)
				local Size = math.Rand(1.5, 3)/2
				particle:SetStartSize(Size)
				particle:SetEndSize(Size)
				particle:SetRoll(math.random(0, 360))
				particle:SetRollDelta(math.Rand(-1, 1))
				particle:SetAirResistance(128)
				particle:SetGravity((VectorRand():GetNormalized()*4 + Vector(0, 0, 16))*hot)
				particle:SetColor(255, 255, 255)
				particle:SetCollide(false)
				particle:SetBounce(0)
				particle:SetLighting(false)
			end
		end
	end
end

