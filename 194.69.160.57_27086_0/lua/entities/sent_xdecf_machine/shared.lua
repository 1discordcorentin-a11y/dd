-- oink.industries
-- lua source: lua/entities/sent_xdecf_machine/shared.lua
local AMOUNT1 = 800
local AMOUNT2 = 200
local AMOUNT3 = 800

ENT.PrintName 		= "#xdecf.E1"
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
	ENT.SVSnd 		= nil
	ENT.SVHolding 	= nil
	ENT.SVNext 		= 0
	ENT.SVHot 		= 0
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "On")
	self:NetworkVar("Bool", 1, "Pour")
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Int", 1, "Water")
	self:NetworkVar("Int", 2, "Beans")
	self:NetworkVar("Float", 0, "No1")
	self:NetworkVar("Float", 1, "No2")
	self:NetworkVar("Float", 2, "No3")
	self:NetworkVar("Float", 3, "No4")
	self:NetworkVar("Float", 4, "Hot")
	if CLIENT then return end
	self:NetworkVarNotify("On", function(_, name, old, new)
		if old == new then return end
		if new then self:SetPour(false)
			self:EmitSound("Buttons.snd1")
			timer.Remove("["..self:EntIndex().."]coffeefinish")
			if self.SVSnd then self.SVSnd:Stop() end
			self.SVSnd = CreateSound(self, Sound("ambient/machines/air_conditioner_loop_1.wav"))
			self.SVSnd:SetSoundLevel(65) self.SVSnd:Play()
			self.SVSnd:ChangeVolume(0) self.SVSnd:ChangePitch(150)
			self.SVSnd:ChangeVolume(0.3, 0.5)
		else
			self:EmitSound("Buttons.snd6")
			if self.SVSnd then self.SVSnd:FadeOut(1) end
		end
		self:SetNo3(CurTime() + 0.25)
	end)
	self:NetworkVarNotify("Pour", function(_, name, old, new)
		if old == new then return end
		if new then
			if self.SVSnd then self.SVSnd:Stop() end
			self.SVSnd = CreateSound(self, Sound("ambient/water/leak_1.wav"))
			self.SVSnd:SetSoundLevel(60) self.SVSnd:Play()
			self.SVSnd:ChangeVolume(0.3)  self.SVSnd:ChangePitch(160, 0)
		else if self.SVSnd then self.SVSnd:FadeOut(0.5) end end
		self:SetNo4(CurTime() + 0.25)
	end)
end
function ENT:OnRemove()
	if self.SVSnd then self.SVSnd:Stop() end
	if IsValid(self.SVHolding) then self.SVHolding:Remove() end
	timer.Remove("["..self:EntIndex().."]coffeefinish")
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
		if self:GetOn() then
			self:NextThink(now + 1)
			if self:GetWater() > 0 and self:GetBeans() > 0 and self:GetAmount() < AMOUNT3 then
				local mor = math.min(10, self:GetWater(), (AMOUNT3 - self:GetAmount()))
				self:SetAmount(self:GetAmount() + mor)
				self:SetWater(self:GetWater() - mor)
				self:SetBeans(self:GetBeans() - 1)
				self:SetHot(math.Clamp(self:GetHot() + math.Rand(2, 5), 20, 96))
			else self:SetOn(false)
				if self:GetAmount() >= AMOUNT3 then
					local timername = "["..self:EntIndex().."]coffeefinish"
					timer.Create(timername, 1, 5, function()
						if IsValid(self) and not self:GetOn() then
							self:EmitSound("ui/blitz_timer.wav", 75, 110, 1, CHAN_WEAPON)
						else timer.Remove(timername) end
					end)
				end
			end
		else
			self:NextThink(now + 0.1)
			if self:GetHot() > 20 and self.SVHot <= now then self.SVHot = now + 1
				self:SetHot(math.max(20, self:GetHot() - self:WaterLevel() - (self:GetAmount() > 0 and math.Rand(0, 2) or 4)*(1 - math.Clamp(self:GetAmount()/AMOUNT3, 0, 0.8))))
			end
			if IsValid(self.SVHolding) then local hol = self.SVHolding
				if self:GetAmount() > 0 and ((hol:GetClass() == "sent_xdecf_mug" and hol:GetAmount() < 200)
				or (hol:GetClass() == "sent_xdecf_pot" and hol:GetAmount() < 800)) and (hol:GetAmount() <= 0 or hol:GetCoffee()) then
					if not self:GetPour() then self:SetPour(true) end
					local maax = hol:GetClass() == "sent_xdecf_pot" and 800 or 200
					if hol:GetAmount() <= 0 then hol:SetCoffee(true) end
					if self.SVSnd then self.SVSnd:ChangePitch(160 + math.Clamp(hol:GetAmount()/maax, 0, 1)*80, 0.5) end
					local amo = math.min(10, self:GetAmount(), maax - hol:GetAmount())
					hol:SetHot(math.Clamp((hol:GetHot()*hol:GetAmount() + self:GetHot()*amo)/(hol:GetAmount() + amo), 20, 100))
					self:SetAmount(self:GetAmount() - amo) hol:SetAmount(hol:GetAmount() + amo)
				elseif self:GetPour() then self:SetPour(false) end
			elseif self:GetPour() then self:SetPour(false) end
		end
	end
	return true
end

if SERVER then return end

local COL_RED, COL_GREEN, COL_YELLOW = Color(255, 0, 0, 192), Color(0, 255, 0, 192), Color(255, 255, 0, 192)
local OFS_LIGHTS, OFS_SPOUT = Vector(0, -11.8, 7.2), Vector(0, -5.35, 2)

function ENT:Draw() local now, st, amt, hotv, wsc, ang, fwd, wat, bns = CurTime(), SysTime(), self:GetAmount(), self:GetHot(), self:WorldSpaceCenter(), self:GetAngles(), self:GetForward(), self:GetWater(), self:GetBeans()
	self:DrawModel()
	if halo.RenderedEntity() == self then return end
	local pp = LocalToWorld(OFS_LIGHTS, angle_zero, wsc, ang)
	render.SetMaterial(xdecf_mats["light"])
	if self:GetNo1() <= now then
		render.DrawSprite(pp - fwd*1.55, 4, 4, wat <= 0 and COL_RED or COL_GREEN)
	end
	if self:GetNo2() <= now then
		render.DrawSprite(pp - fwd*0.45, 4, 4, bns <= 0 and COL_RED or COL_GREEN)
	end
	if self:GetNo3() <= now then
		local col = (wat <= 0 or bns <= 0 or amt >= AMOUNT3) and COL_RED or COL_GREEN
		if self:GetOn() then col = COL_YELLOW end
		render.DrawSprite(pp + fwd*0.65, 4, 4, col)
	end
	if self:GetNo4() <= now then
		local col = (amt < 1 and COL_RED or COL_GREEN)
		if amt >= AMOUNT3 then col = COL_YELLOW end
		render.DrawSprite(pp + fwd*1.75, 4, 4, col)
	end
	if self.CLSeen or self.CLLerp > st then
		local ler = math.Clamp((self.CLLerp - st)/0.25, 0, 1)
		if self.CLSeen then ler = 1 - ler end
		local pp = wsc + ang:Up()*(16 + ler + math.sin(st*5)/20)
		cam.Start3D2D(pp, Angle(0, (EyePos() - wsc):Angle().yaw + 90, 90), 0.015)
		cam.IgnoreZ(true)
		draw.SimpleTextOutlined(self.PrintName, "xdecf_Font1", 0, -32*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		surface.SetFont("xdecf_Font1")  local xx, yy = surface.GetTextSize(self.PrintName)
		surface.SetDrawColor(0, 0, 0, ler*192) surface.DrawRect(-(xx*0.5*ler - 4), -19*10, xx*ler, 2*10)
		surface.SetDrawColor(255, 255, 255, ler*255) surface.DrawRect(-xx*0.5*ler, -19.5*10, xx*ler, 2*10)
		surface.SetDrawColor(0, 0, 0, ler*192)
		surface.SetMaterial(xdecf_mats["water"]) xdecf_Circle(-32*2*10, 0, 16*10, 12)
		surface.SetMaterial(xdecf_mats["beans"]) xdecf_Circle(-22*10, 0, 16*10, 12)
		surface.SetMaterial(xdecf_mats["coffee"]) xdecf_Circle(22*10, 0, 16*10, 12)
		surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(32*2*10, 0, 16*10, 12)
		surface.SetDrawColor(255, 255, 255, ler*255)
		surface.SetMaterial(xdecf_mats["water"]) xdecf_Circle(-32*2*10, 0, 15*10, 100, math.Clamp(wat/AMOUNT1, 0, 1))
		surface.SetMaterial(xdecf_mats["beans"]) xdecf_Circle(-22*10, 0, 15*10, 100, math.Clamp(bns/AMOUNT2, 0, 1))
		surface.SetMaterial(xdecf_mats["coffee"]) xdecf_Circle(22*10, 0, 15*10, 100, math.Clamp(amt/AMOUNT3, 0, 1))
		surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(32*2*10, 0, 16*10, 12, math.Clamp(hotv/100, 0, 1))
		draw.SimpleTextOutlined(wat.."ml", "xdecf_Font2", -(32*2 + 4)*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		draw.SimpleTextOutlined(bns.."g", "xdecf_Font2", -(22 + 4)*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		draw.SimpleTextOutlined(amt.."ml", "xdecf_Font2", (22 - 4)*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		draw.SimpleTextOutlined(math.Round(hotv, 1).."℃", "xdecf_Font2", (32*2 - 4)*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.IgnoreZ(false)
		cam.End3D2D()
	end
	local pp = LocalToWorld(OFS_SPOUT, angle_zero, wsc, ang)
	if not IsValid(self.Emitter) then self.Emitter = ParticleEmitter(pp)
		self:CallOnRemove("XDEEmitter", function(self) if self.Emitter and IsValid(self.Emitter) then self.Emitter:Finish() self.Emitter = nil end end)
	elseif self.NextEmit <= now then self.NextEmit = now + 0.1
		self.Emitter:SetPos(wsc)
		if self:GetPour() then
			local particle = self.Emitter:Add("particle/water/waterdrop_001a", pp)
			particle:SetVelocity(Vector(0, 0, VectorRand():GetNormalized()*math.random(0, 1)))
			particle:SetLifeTime(0)
			particle:SetDieTime(0.5)
			particle:SetStartAlpha(255)
			particle:SetEndAlpha(255)
			local Size = math.Rand(3, 5)
			particle:SetStartSize(Size)
			particle:SetEndSize(Size/2)
			particle:SetStartLength(Size)
			particle:SetEndLength(Size)
			particle:SetRoll(math.random(0, 360))
			particle:SetAirResistance(128)
			particle:SetGravity(Vector(0, 0, -64))
			particle:SetColor(139, 69, 19)
			particle:SetCollide(true)
			particle:SetBounce(1)
			particle:SetLighting(false)
			local particle = self.Emitter:Add("particle/particle_smokegrenade", pp - self:GetUp()*4 + VectorRand():GetNormalized()*2)
			particle:SetVelocity(Vector(0, 0, VectorRand():GetNormalized()*math.random(0, 1)))
			particle:SetLifeTime(0)
			particle:SetDieTime(math.Rand(1, 3))
			particle:SetStartAlpha(16)
			particle:SetEndAlpha(0)
			local Size = math.Rand(3, 5)
			particle:SetStartSize(Size/2)
			particle:SetEndSize(Size)
			particle:SetRoll(math.random(0, 360))
			particle:SetAirResistance(32)
			particle:SetGravity(VectorRand():GetNormalized()*4)
			particle:SetColor(255, 255, 255)
			particle:SetCollide(true)
			particle:SetBounce(1)
			particle:SetLighting(false)
		end
		if hotv >= 50 then local hot = math.Clamp(hotv/100 - 0.25, 0, 1)
			local particle = self.Emitter:Add("particle/particle_smokegrenade", wsc + self:GetRight()*6 + self:GetUp()*10 + VectorRand():GetNormalized()*2)
			if particle then
				particle:SetLifeTime(0)
				particle:SetDieTime(math.Rand(1, 2))
				particle:SetStartAlpha(64*hot)
				particle:SetEndAlpha(0)
				local Size = math.Rand(2, 4)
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

