-- oink.industries
-- lua source: lua/entities/sent_cupnoodle_kettle/shared.lua
ENT.PrintName 		= "#xdecn.Kettle"
ENT.Category 		= "#xdecn.Category"
ENT.Author 			= "wsxfk1918 & LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
if CLIENT then
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
	ENT.CLTemp 		= 0
	ENT.CLWater 	= 0
	ENT.CLEmitter 	= nil
	ENT.CLEmit 		= 0
	ENT.CLEmit2 	= 0
else
	ENT.SVPour 		= 0
	ENT.SVSnd 		= nil
	ENT.SVSnd2 		= nil
	ENT.SVHot 		= 0
	ENT.SVHarm 		= 0
	ENT.SVHurt 		= 0
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Pour") -- 倾倒特效
	self:NetworkVar("Float", 0, "Temp") -- 温度
	self:NetworkVar("Float", 1, "Water") -- 水分
end

function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft")
	end
end

local POUR_MINS, POUR_MAXS = Vector(-6, -6, -6), Vector(6, 6, 6)

function ENT:OnRemove()
	if self.SVSnd then self.SVSnd:Stop() end
	if self.SVSnd2 then self.SVSnd2:Stop() end
end

local function Smooth(cur, target, ft)
	if math.abs(target - cur) < 0.01 then return target end
	return Lerp(ft, cur, target)
end

function ENT:Think()
	if CLIENT then
		local ply = LocalPlayer()  if not IsValid(ply) or not ply:Alive() then return end
		local seen, st = self:BeingLookedAtByLocalPlayer(), SysTime()
		if self.CLSeen ~= seen then
			self.CLSeen = seen
			self.CLLerp = st + 0.2
		end
		if outline and (self.CLSeen or self.CLLerp > st) then
			local ler = math.Clamp((self.CLLerp - st)/0.2, 0, 1)
			if self.CLSeen then ler = 1 - ler end
			outline.Add(self, Color(255*ler, 255*ler, 255*ler), OUTLINE_MODE_NOTVISIBLE)
		end
		local ft = FrameTime()*10
		self.CLTemp = Smooth(self.CLTemp, self:GetTemp(), ft)
		self.CLWater = Smooth(self.CLWater, self:GetWater(), ft)
	else
		local now = CurTime()
		self:NextThink(now + 0.1)
		local ang, wl = self:GetAngles(), self:WaterLevel()
		local down = (math.Round(math.sqrt(ang.pitch^2 + math.Round(ang.roll)^2)) >= 45)
		if down and self:GetWater() > 0 and wl < 3 then
			if self.SVPour ~= 1 then
				if self.SVSnd2 then self.SVSnd2:Stop() self.SVSnd2 = nil end
				self.SVSnd2 = CreateSound(self, Sound("ambient/water/water_flow_loop1.wav"))
				self.SVSnd2:SetSoundLevel(70) self.SVSnd2:Play()
				self.SVSnd2:ChangeVolume(0.3)
				self.SVSnd2:ChangePitch(160 + math.Clamp(self:GetWater()/100, 0, 1)*80, 0)
				self.SVPour = 1
			end
		elseif wl >= 3 and self:GetWater() < 100 then
			if self.SVPour ~= 2 then
				if self.SVSnd2 then self.SVSnd2:Stop() self.SVSnd2 = nil end
				self.SVSnd2 = CreateSound(self, Sound("ambient/water/leak_1.wav"))
				self.SVSnd2:SetSoundLevel(70) self.SVSnd2:Play()
				self.SVSnd2:ChangeVolume(0.3)
				self.SVSnd2:ChangePitch(80 + math.Clamp(self:GetWater()/100, 0, 1)*160, 0)
				self.SVPour = 2
			end
		elseif self.SVPour > 0 then
			if self.SVSnd2 then self.SVSnd2:FadeOut(0.5) end self.SVPour = 0
		end
		if self.SVPour > 0 then
			if self.SVPour == 2 then
				self:SetTemp(math.Clamp(self:GetTemp() - math.random(1, 4), 0, 200))
			end
			if self.SVPour == 1 then
				self.SVSnd2:ChangePitch(160 + math.Clamp(self:GetWater()/100, 0, 1)*80, 0.25)
			else
				self.SVSnd2:ChangePitch(80 + math.Clamp(self:GetWater()/100, 0, 1)*160, 0.25)
			end
			self:SetWater(math.Clamp(self:GetWater() + (self.SVPour == 1 and -1 or wl), 0, 100))
		end

		local pou = (self.SVPour == 1)
		if self:GetPour() ~= pou then
			self:SetPour(pou)
		end
		if pou then
			local pp = self:LocalToWorld(Vector(0, -6, 1))
			local fis, pen, ext, vel = { self }, 16, true, VectorRand():GetNormalized()*4
			local trd = { start = pp, endpos = pp + self:GetRight()*24 + vel, mask = MASK_SHOT_HULL, filter = fis, mins = POUR_MINS, maxs = POUR_MAXS }
			while pen > 0 do
				local tr = util.TraceHull(trd)
				local ent = tr.Entity

				if ext then -- 灭火
					ext = false
					debugoverlay.Box(tr.HitPos, Vector(-8, -8, -8), Vector(8, 8, 8), 0.2, Color(32, 32, 32, 128))
					for k, v in pairs(ents.FindInSphere(tr.HitPos, 24)) do
						local cls = v:GetClass()
						if cls == "env_fire" or cls == "sent_she_gas" then
							v:Remove()
							continue
						end
						if cls == "sent_cupnoodle_stove" and v:GetOn() and v:GetFire() <= now then
							v:SetOn(false)
						end
						if v:IsOnFire() then
							v:Extinguish()
						end
					end
					if tr.Hit and not tr.HitSky then
						xdecn_BroadEffect("watersplash", { Origin = tr.HitPos - Vector(0, 0, 6), Scale = 2 })
						if self:GetTemp() > 100 then
							local dmg = DamageInfo()
							dmg:SetDamage(math.ceil(self:GetTemp()/20))
							dmg:SetAttacker(IsValid(self:GetPhysicsAttacker()) and self:GetPhysicsAttacker() or self)
							dmg:SetInflictor(self)
							dmg:SetDamageType(bit.bor(DMG_PREVENT_PHYSICS_FORCE, DMG_SLOWBURN))
							dmg:SetDamageForce(Vector(0, 0, 1))
							dmg:SetDamagePosition(self:GetPos())
							util.BlastDamageInfo(dmg, tr.HitPos, 16)
							xdecn_BroadEffect("xdecn_pour", { Origin = tr.HitPos, Start = Vector(255, 255, 255), Scale = 1, Radius = 0 })
						end
					end
				end

				if IsValid(ent) then
					table.insert(fis, ent)
				end
				if not tr.Hit or tr.HitWorld or (IsValid(ent) and (ent:GetClass() == "sent_cupnoodle_base" or (isstring(ent.Base) and ent.Base == "sent_cupnoodle_base"))) then
					if IsValid(ent) then
						ent:SetWater(math.Clamp(ent:GetWater() + 1, 0, 200))
						ent:SetTemp(math.Clamp((self:GetTemp()*1 + ent:GetTemp()*ent:GetWater())/(1 + ent:GetWater()), 0, 200))
						ent.SVProcess = now + 1
					end
					break
				end
				pen = pen - 1
			end
		end

		local emp = (wl > 0 or self:GetWater() <= 0)
		if self:IsOnFire() and self.SVHot <= now then
			self.SVHot = now + (emp and 0.5 or 1)
			self:SetTemp(math.Clamp(self:GetTemp() - wl + math.random(0, 3), 0, 200))
			if self:GetTemp() > 100 then
				self:SetWater(math.Clamp(self:GetWater() - math.Rand(0, self:GetTemp()/800), 0, 100))
			end
		elseif self:GetTemp() > 0 and self.SVHot <= now then
			self.SVHot = now + (emp and 0.5 or 1)
			self:SetTemp(math.Clamp(self:GetTemp() - wl - math.random(0, 1), 0, 200))
			if self:GetTemp() > 100 then
				self:SetWater(math.Clamp(self:GetWater() - math.Rand(0, self:GetTemp()/800), 0, 100))
			end
		end
	end
	return true
end

if SERVER then return end

local txts = {
	"Temp",
	"Water",
}

local COL_TEMP, COL_WATER = Color(255, 191, 0), Color(0, 161, 255)
local SPOUT = Vector(0, -6, 1)

function ENT:Draw()
	self:DrawModel()
	if halo.RenderedEntity() == self or (outline and outline.RenderedEntity() == self) then return end
	local now, st, wsc = CurTime(), SysTime(), self:WorldSpaceCenter()
	local pp

	if (self.CLSeen or self.CLLerp > st) then
		local ler = math.Clamp((self.CLLerp - st)/0.2, 0, 1)
		if self.CLSeen then ler = 1 - ler end local pp = (wsc + Vector(0, 0, 8)):ToScreen()
		pp.x, pp.y = math.Round(pp.x - 32), math.Round(pp.y - 32*ler)

		local vas = { self.CLTemp, self.CLWater }

		cam.Start2D()
			for i=1, #txts do
				local per = math.Clamp(math.Round(vas[i]), 0, i == 1 and 200 or 100)
				local shi, pe2 = st*10 + i*5, 0
				shi = (shi - math.floor(shi/20)*20)/20

				draw.SimpleTextOutlined(language.GetPhrase("xdecn."..txts[i]), "xdecn_Font1", pp.x, pp.y + 26*(i - 1), Color(255, 255, 255, ler*255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))

				surface.SetDrawColor(0, 0, 0, ler*255)
				surface.DrawOutlinedRect(pp.x + 4, pp.y + 26*(i - 1) - 8, 121, 21, 2)
				surface.SetDrawColor(255, 255, 255, ler*255)
				surface.DrawOutlinedRect(pp.x + 4, pp.y + 26*(i - 1) - 8, 120, 20, 1)

				local col = i == 1 and COL_TEMP or COL_WATER
				surface.SetDrawColor(col.r, col.g, col.b, ler*255)
				if i == 1 and per > 100 then
					pe2 = 1
					surface.DrawRect(pp.x + 6, pp.y + 26*(i - 1) - 6, 116, 16)
					surface.SetDrawColor(255, 0, 97, ler*255)
					surface.DrawRect(pp.x + 6, pp.y + 26*(i - 1) - 6, 116*((per - 100)/100), 16)
				else
					pe2 = per/100
					surface.DrawRect(pp.x + 6, pp.y + 26*(i - 1) - 6, 116*(per/100), 16)
				end

				render.SetScissorRect(pp.x + 6, pp.y + 26*(i - 1) - 6, pp.x + 6 + 116*pe2, pp.y + 26*(i - 1) + 10, true)

				surface.SetMaterial(xdecn_mats["grad"])
				surface.SetDrawColor(255, 255, 255, ler*32)
				surface.DrawTexturedRect(pp.x + 6 - 116 + 116*2*shi, pp.y + 26*(i - 1) - 6, 122, 16)

				render.SetScissorRect(0, 0, 0, 0, false)

				draw.SimpleTextOutlined(per.."%", "xdecn_Font5", pp.x + 64, pp.y + 26*(i - 1) + 2, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
			end
		cam.End2D()
	end

	local tmp = self:GetTemp()
	if tmp >= 50 and self:GetWater() > 0 then
		local alp = math.Clamp((tmp - 50)/150, 0, 1)
		if not self.CLEmitter or not IsValid(self.CLEmitter) then
			self.CLEmitter = ParticleEmitter(wsc)
			self:CallOnRemove("XDEEmitter", function(self) if self.CLEmitter and IsValid(self.CLEmitter) then self.CLEmitter:Finish() self.CLEmitter = nil end end)
		elseif not isnumber(self.CLEmit2) or self.CLEmit2 <= now then
			self.CLEmit2 = now + 0.02 + 0.1*(1 - alp)
			self.CLEmitter:SetPos(wsc)
			pp = pp or self:LocalToWorld(SPOUT)
			local particle = self.CLEmitter:Add("particle/smokesprites_000"..math.random(1, 9), pp)
			if particle then
				particle:SetVelocity((self:GetRight()*8 + self:GetUp()*8)*alp + VectorRand():GetNormalized()*2)
				particle:SetDieTime(math.Rand(0.45, 0.9))
				particle:SetStartAlpha(64*alp)
				particle:SetEndAlpha(0)
				local Size = math.Rand(1.5, 3)/2
				particle:SetStartSize(Size)
				particle:SetEndSize(Size*2)
				particle:SetRoll(math.random(0, 360))
				particle:SetRollDelta(math.Rand(-2, 2))
				particle:SetAirResistance(96)
				particle:SetGravity(Vector(0, 0, 16))
				particle:SetColor(255, 255, 255)
				particle:SetCollide(false)
				particle:SetLighting(false)
			end

			local particle = self.CLEmitter:Add("particle/smokestack", pp + VectorRand():GetNormalized()*2)
			if particle then
				particle:SetVelocity(VectorRand():GetNormalized()*4)
				particle:SetDieTime(math.Rand(0.5, 1))
				particle:SetStartAlpha(32*alp)
				particle:SetEndAlpha(0)
				local Size = math.Rand(1, 3)/2
				particle:SetStartSize(Size)
				particle:SetEndSize(Size*4)
				particle:SetRoll(math.random(0, 360))
				particle:SetRollDelta(math.Rand(-2, 2))
				particle:SetAirResistance(128)
				particle:SetGravity(Vector(0, 0, 16))
				particle:SetColor(161, 255, 255)
				particle:SetCollide(false)
				particle:SetLighting(false)
			end
		end
	end

	if self:GetPour() then
		if not self.CLEmitter or not IsValid(self.CLEmitter) then
			self.CLEmitter = ParticleEmitter(wsc)
			self:CallOnRemove("XDEEmitter", function(self) if self.CLEmitter and IsValid(self.CLEmitter) then self.CLEmitter:Finish() self.CLEmitter = nil end end)
		elseif not isnumber(self.CLEmit) or self.CLEmit <= now then
			self.CLEmit = now + 0.02
			self.CLEmitter:SetPos(wsc)
			pp = pp or self:LocalToWorld(SPOUT)
			local rgt = self:GetRight()
			local particle = self.CLEmitter:Add("effects/splash2", pp)
			if particle then
				particle:SetVelocity(rgt*32 + self:GetUp()*16 + VectorRand():GetNormalized())
				particle:SetDieTime(math.Rand(0.25, 0.5))
				particle:SetStartAlpha(64)
				particle:SetEndAlpha(0)
				local Size = math.Rand(1, 3)/2
				particle:SetStartSize(Size)
				particle:SetEndSize(Size*2)
				particle:SetRoll(math.random(0, 360))
				particle:SetRollDelta(math.Rand(-2, 2))
				particle:SetAirResistance(128)
				particle:SetGravity(Vector(0, 0, -128))
				particle:SetColor(255, 255, 255)
				particle:SetCollide(false)
				particle:SetLighting(false)
			end

			local particle = self.CLEmitter:Add("particle/smokestack", pp)
			if particle then
				particle:SetVelocity(rgt*8 + VectorRand():GetNormalized()*8)
				particle:SetDieTime(math.Rand(1, 2))
				particle:SetStartAlpha(0)
				particle:SetEndAlpha(0)
				local Size = math.Rand(1, 3)/2
				particle:SetStartSize(Size)
				particle:SetEndSize(Size*4)
				particle:SetRoll(math.random(0, 360))
				particle:SetRollDelta(math.Rand(-2, 2))
				particle:SetAirResistance(128)
				particle:SetGravity(Vector(0, 0, 16))
				particle:SetColor(161, 255, 255)
				particle:SetCollide(false)
				particle:SetLighting(false)
			end
		end
	end
end

