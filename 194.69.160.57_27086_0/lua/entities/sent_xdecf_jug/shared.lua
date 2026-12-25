-- oink.industries
-- lua source: lua/entities/sent_xdecf_jug/shared.lua
local AMOUNT = 1600

ENT.PrintName 		= "#xdecf.E5"
ENT.Category 		= "#xdecf.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT
if CLIENT then
	ENT.CLVelX 		= 0
	ENT.CLVelY 		= 0
	ENT.CLVelX2 	= 0
	ENT.CLVelY2 	= 0
	ENT.CLAmount 	= 0
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
else
	ENT.SVSnd 		= nil
	ENT.SVPour 		= 0
	ENT.SVNext 		= 0
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
end
function ENT:OnRemove() if self.SVSnd then self.SVSnd:Stop() end end
function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "GlassBottle.ImpactHard" or "GlassBottle.ImpactSoft")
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
		self:NextThink(CurTime() + 0.1)
		local ang, wl = self:GetAngles(), self:WaterLevel() local up = ang:Up()
		local down = (math.Round(math.sqrt(ang.pitch^2 + math.Round(ang.roll)^2)) >= 45)
		if down and self:GetAmount() > 0 and wl < 3 then
			if self.SVPour ~= 1 then
				if self.SVSnd then self.SVSnd:Stop() self.SVSnd = nil end
				self.SVSnd = CreateSound(self, Sound("ambient/water/water_flow_loop1.wav"))
				self.SVSnd:SetSoundLevel(65) self.SVSnd:Play()
				self.SVSnd:ChangeVolume(0.3)
				self.SVSnd:ChangePitch(160 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*80, 0)
				self.SVPour = 1
			end
		elseif wl >= 3 and self:GetAmount() < AMOUNT then
			if self.SVPour ~= 2 then
				if self.SVSnd then self.SVSnd:Stop() self.SVSnd = nil end
				self.SVSnd = CreateSound(self, Sound("ambient/water/leak_1.wav"))
				self.SVSnd:SetSoundLevel(65) self.SVSnd:Play()
				self.SVSnd:ChangeVolume(0.3)
				self.SVSnd:ChangePitch(80 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*160, 0)
				self.SVPour = 2
			end
		elseif self.SVPour > 0 then
			if self.SVSnd then self.SVSnd:FadeOut(0.5) end self.SVPour = 0
		end
		if self.SVPour > 0 then
			self:SetAmount(math.Clamp(self:GetAmount() + (self.SVPour == 1 and -50 or 100), 0, AMOUNT))
			if self.SVPour == 1 then
				self.SVSnd:ChangePitch(160 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*80, 0.25)
				local pos = self:GetPos() + up*10
				local liq = ents.Create("sent_xdecf_liquid")
				liq:SetPos(pos) liq:SetAngles(VectorRand():Angle())
				liq:SetOwner(self) liq:Spawn() liq:Activate()
				liq:GetPhysicsObject():SetVelocity(up*math.random(128, 256) + VectorRand():GetNormalized()*32)
				SafeRemoveEntityDelayed(liq, 2)
			else
				self.SVSnd:ChangePitch(80 + math.Clamp(self:GetAmount()/AMOUNT, 0, 1)*160, 0.25)
			end
		end
	end
	return true
end

if SERVER then return end

local wtlv = { { 0, 38 }, { 0.2, 48 }, { 0.55, 47 }, { 1, 29 } }
function ENT:Draw() local st, amt, epos, par = SysTime(), self:GetAmount(), self:GetPos(), self:GetParent()
	self:DrawModel()
	if halo.RenderedEntity() == self then return end
	if self.CLSeen or self.CLLerp > st then
		local ler = math.Clamp((self.CLLerp - st)/0.25, 0, 1)
		if self.CLSeen then ler = 1 - ler end
		local pp = self:LocalToWorld(Vector(0, 0, 22 + ler + math.sin(st*5)/20))
		cam.Start3D2D(pp, Angle(0, (EyePos() - epos):Angle().yaw + 90, 90), 0.015)
		cam.IgnoreZ(true)
		draw.SimpleTextOutlined(self.PrintName, "xdecf_Font1",  0, -32*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		surface.SetFont("xdecf_Font1")  local xx, yy = surface.GetTextSize(self.PrintName)
		surface.SetDrawColor(0, 0, 0, ler*192) surface.DrawRect(-(xx*0.5*ler - 4), -19*10, xx*ler, 2*10)
		surface.SetDrawColor(255, 255, 255, ler*255) surface.DrawRect(-xx*0.5*ler, -19.5*10, xx*ler, 2*10)
		surface.SetMaterial(xdecf_mats["water"])
		surface.SetDrawColor(0, 0, 0, ler*192) xdecf_Circle(0, 0, 16*10, 12*10)
		surface.SetDrawColor(255, 255, 255, ler*255) xdecf_Circle(0, 0, 15*10, 100, math.Clamp(amt/AMOUNT, 0, 1))
		draw.SimpleTextOutlined(amt.."ml", "xdecf_Font2",  -4*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.IgnoreZ(false)
		cam.End3D2D()
	end
	self.CLAmount = math.Clamp(Lerp(0.2, self.CLAmount, amt), 0, AMOUNT)
	if amt > 0 then
		local vell = IsValid(par) and par:WorldToLocal(par:GetVelocity() + par:GetPos())
		or self:WorldToLocal(self:GetVelocity() + epos)
		self.CLVelX = Lerp(0.2, self.CLVelX, vell.x)/360
		self.CLVelX2 = self.CLVelX2 + self.CLVelX
		self.CLVelY = Lerp(0.2, self.CLVelY, vell.y)/360
		self.CLVelY2 = self.CLVelY2 + self.CLVelY
		local pp, aa = LocalToWorld(Vector(0, 0, 0.5 + 16*self.CLAmount/AMOUNT), Angle(math.sin(st + self.CLVelX2)*math.Clamp(1 + self.CLVelX*100, -5, 5), 0,
		math.cos(st + self.CLVelY2)*math.Clamp(1 + self.CLVelY*100, -5, 5)), epos, self:GetAngles())
		local siz = 29
		for k, v in pairs(wtlv) do local ppp = (self.CLAmount/AMOUNT)
			if ppp <= v[1] then
				local per = ((ppp - wtlv[k - 1][1])/(v[1] - wtlv[k - 1][1]))
				siz = wtlv[k - 1][2]*(1 - per) + v[2]*per
				break
			end
		end
		cam.Start3D2D(pp, aa, 0.1)
			surface.SetMaterial(xdecf_mats["liquid"]) surface.SetDrawColor(212, 242, 231, 64)
			xdecf_Circle(0, 0, siz, 24)
		cam.End3D2D()
		cam.Start3D2D(pp, Angle(aa.pitch, aa.yaw, 180 + aa.roll), 0.1)
			surface.SetMaterial(xdecf_mats["liquid"]) surface.SetDrawColor(0, 0, 0, 64)
			xdecf_Circle(0, 0, siz, 24)
		cam.End3D2D()
	end
end

