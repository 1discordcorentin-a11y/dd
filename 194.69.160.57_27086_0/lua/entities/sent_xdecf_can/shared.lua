-- oink.industries
-- lua source: lua/entities/sent_xdecf_can/shared.lua
local AMOUNT = 200
local LPos = Vector(4, -2.5, -2)
local LAng = Angle(180, 210, 20)

ENT.PrintName 		= "#xdecf.E7"
ENT.Category 		= "#xdecf.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
if CLIENT then
	ENT.NextEmit 	= 0
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
else
	ENT.NextHot 	= 0
	ENT.SVNext 		= 0
	ENT.SVKill 		= false
	ENT.SVBoom 		= false
	ENT.ShadowParams= {}
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Float", 0, "Hot")
	self:NetworkVar("Bool", 0, "Dummy")
	self:NetworkVar("Bool", 1, "Opened")
	self:NetworkVar("Entity", 0, "User")
	if CLIENT then return end
	self:NetworkVarNotify("Dummy", function(_, name, old, new)
		if old == new then return end self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)
		if new then self:StartMotionController() self:SetNotSolid(true)
		else self:StopMotionController() self:SetNotSolid(false) end
	end)
	self:NetworkVarNotify("Opened", function(_, name, old, new)
		if old == new then return end
		self:SetModel(new and "models/nita/ph_resortmadness/can02_open.mdl" or "models/nita/ph_resortmadness/can02.mdl")
	end)
	self:NetworkVarNotify("Amount", function(_, name, old, new)
		if old == new then return end
		if new <= 0 and not self:GetDummy() then SafeRemoveEntityDelayed(self, 10) end
	end)
end
function ENT:PhysicsCollide(dat, phy) if self:GetDummy() then return end
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "Popcan.ImpactHard" or "Popcan.ImpactSoft")
	end
end
function ENT:Think()
	if self:GetDummy() then
		local held = IsValid(self:GetUser())
		if SERVER then
			if not held then self:Remove() end
		elseif held and not xdecf_held[self] then
			xdecf_held[self] = true
			hook.Add("RenderScene", "xdecf_rs", xdecf_RenderHeld)
		end
		return
	end
	if CLIENT then
		local ply = LocalPlayer()  if not IsValid(ply) or not ply:Alive() then return end
		local seen = self:BeingLookedAtByLocalPlayer()
		if self.CLSeen ~= seen then
			self.CLSeen = seen  self.CLLerp = SysTime() + 0.3
		end
	else
		local now = CurTime()
		self:NextThink(now + 0.1)
		local ang, wl = self:GetAngles(), self:WaterLevel()
		if self:GetAmount() > 0 and self:GetOpened() then
			local down = (math.Round(math.sqrt(ang.pitch^2 + math.Round(ang.roll)^2)) >= 60 or wl >= 3)
			if down then
				local pos = self:WorldSpaceCenter() + self:GetUp()*5
				self:EmitSound("ambient/water/water_spray1.wav", 70, math.random(95, 105), 0.75, CHAN_ITEM)
				local liq = ents.Create("sent_xdecf_liquid")
				liq:SetPos(pos) liq:SetAngles(VectorRand():Angle())
				liq:SetOwner(self) liq:Spawn() liq:Activate()
				liq:GetPhysicsObject():SetVelocity(ang:Up()*math.random(96, 128) + VectorRand():GetNormalized()*math.random(16, 32))
				SafeRemoveEntityDelayed(liq, 2) liq:SetCoffee(true)
				liq:SetAmount(self:GetAmount() > 20 and 20 or self:GetAmount()) liq:SetHot(self:GetHot())
				self:SetAmount(math.max(self:GetAmount() - 20, 0))
			end
		end
		if self:GetHot() >= 90 and not self:GetOpened() and math.random(1, 64) == 1 and not self.SVKill then self:Explode() end
		if self:IsOnFire() and self.NextHot <= now then self.NextHot = now + 0.5
			self:SetHot(math.min(100, self:GetHot() - wl + math.Rand(2, 4)*(1 - math.Clamp(self:GetAmount()/AMOUNT, 0, 0.8))))
		elseif self:GetHot() > 20 and self.NextHot <= now then self.NextHot = now + 1
			self:SetHot(math.max(20, self:GetHot() - wl - (self:GetAmount() > 0 and math.Rand(0, 2) or 4)*(1 - math.Clamp(self:GetAmount()/AMOUNT, 0, 0.8))))
		end
	end
	return true
end
function ENT:PhysicsSimulate(phys, delt) phys:Wake() local own = self:GetUser()
	if not IsValid(own) or not own:IsPlayer() then return end
	local bone = own:LookupBone("ValveBiped.Bip01_R_Hand") if not bone then return end
	local CPos, CAng = own:GetBonePosition(bone) if not CPos or not CAng then return end
	local NPos, NAng = LocalToWorld(LPos, LAng, CPos, CAng)
	self.ShadowParams.secondstoarrive = 0.0001  self.ShadowParams.pos = NPos
	self.ShadowParams.angle = NAng  self.ShadowParams.maxangular = 0
	self.ShadowParams.maxangulardamp = 1  self.ShadowParams.maxspeed = 1
	self.ShadowParams.maxspeeddamp = 1  self.ShadowParams.dampfactor = 0.999
	self.ShadowParams.teleportdistance = 1  self.ShadowParams.deltatime = delt
	phys:ComputeShadowControl(self.ShadowParams)
end

if SERVER then return end

local RISE, SMOKE_COL = Vector(0, 0, 1.5), Color(255, 255, 255)

function ENT:RSMove() local own = self:GetUser()
	if not IsValid(own) or not own:IsPlayer() then return end
	local bone = own:LookupBone("ValveBiped.Bip01_R_Hand") if not bone then return end
	local CPos, CAng = own:GetBonePosition(bone) if not CPos or not CAng then return end local ler, le2 = 0, 0
	local wep = own:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == "weapon_xdecf_can" then
		ler = math.Clamp((wep:GetAim() - CurTime())/0.3, 0, 1)
		if wep:GetDrink() then ler = 1 - ler end
		le2 = math.Clamp(1 - wep:GetAmount()/200, 0, 1)
	end
	local NPos, NAng = LocalToWorld(LPos + Vector(0, 0, 2*ler*le2), LAng + Angle(-60*ler*le2, 0, -30*ler), CPos, CAng)
	own:SetupBones() own:InvalidateBoneCache() self:InvalidateBoneCache()
	self:SetPos(NPos) self:SetAngles(NAng)
end
function ENT:Draw() local now, st, amt, hotv, usr = CurTime(), SysTime(), self:GetAmount(), self:GetHot(), self:GetUser()
	self.Particles = self.Particles or {}
	if self:GetDummy() and not IsValid(usr) then return end
	if IsValid(usr) and usr == LocalPlayer() and not LocalPlayer():ShouldDrawLocalPlayer() then return end
	self:DrawModel()
	if halo.RenderedEntity() == self then return end
	if (self.CLSeen or self.CLLerp > st) and not self:GetDummy() and amt > 0 then
		local ler = math.Clamp((self.CLLerp - st)/0.25, 0, 1)
		if self.CLSeen then ler = 1 - ler end
		local pp = self:WorldSpaceCenter() + self:GetUp()*(8 + ler + math.sin(st*5)/20)
		cam.Start3D2D(pp, Angle(0, (EyePos() - self:GetPos()):Angle().yaw + 90, 90), 0.015)
		cam.IgnoreZ(true)
		draw.SimpleTextOutlined(self.PrintName, "xdecf_Font1", 0, -32*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		surface.SetFont("xdecf_Font1")  local xx, yy = surface.GetTextSize(self.PrintName)
		surface.SetDrawColor(0, 0, 0, ler*192) surface.DrawRect(-(xx*0.5*ler - 4), -19*10, xx*ler, 2*10)
		surface.SetDrawColor(255, 255, 255, ler*255) surface.DrawRect(-xx*0.5*ler, -19.5*10, xx*ler, 2*10)
		surface.SetDrawColor(0, 0, 0, ler*192)
		surface.SetMaterial(xdecf_mats["coffee"]) xdecf_Circle(24*10, 0, 16*10, 12)
		surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(-24*10, 0, 16*10, 12)
		surface.SetDrawColor(255, 255, 255, ler*255)
		surface.SetMaterial(xdecf_mats["coffee"]) xdecf_Circle(24*10, 0, 15*10, 100, math.Clamp(amt/AMOUNT, 0, 1))
		surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(-24*10, 0, 15*10, 100, math.Clamp(hotv/100, 0, 1))
		draw.SimpleTextOutlined(math.Round(hotv, 1).."℃", "xdecf_Font2", -28*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		draw.SimpleTextOutlined(amt.."ml", "xdecf_Font2", 20*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.IgnoreZ(false)
		cam.End3D2D()
	end
	if amt > 0 and self:GetOpened() then
		if hotv >= 40 then local hot = math.Clamp(hotv/100 - 0.25, 0, 1)
			if self.NextEmit <= now then self.NextEmit = now + 0.01 + 0.1*(1 - hot)
				local dt, sz, vl = math.Rand(0.5, 1.5), math.Rand(2, 4), VectorRand():GetNormalized()/2
				table.insert(self.Particles, { dt, sz, now + dt, self:WorldSpaceCenter() + self:GetUp()*3 + Vector(vl.x, vl.y, 0), hot })
			end
		end
	end
	render.SetMaterial(xdecf_mats["smoke"])
	local ft = FrameTime()
	for n = #self.Particles, 1, -1 do local v = self.Particles[n]
		if v[3] <= now then table.remove(self.Particles, n) else
			local dt = math.Clamp((v[3] - now)/v[1], 0, 1)
			local d = VectorRand()
			d:Normalize()
			d:Mul(0.5)
			d:Add(RISE)
			d:Mul(ft*v[5])
			v[4]:Add(d)
			SMOKE_COL.a = 32*dt*v[5]
			render.DrawSprite(v[4], v[2]*(0.25 + 0.75*dt), v[2]*(0.25 + 0.75*dt), SMOKE_COL)
		end
	end
end

