-- oink.industries
-- lua source: lua/entities/sent_xdecf_liquid/shared.lua
ENT.PrintName 		= "#xdecf.E6"
ENT.Category 		= "#xdecf.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= false
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT
if CLIENT then
	ENT.Emitter 	= nil
	ENT.NextEmit 	= 0
	ENT.NextHot 	= 0
else
	ENT.SVVel 		= Vector(0, 0, 0)
	ENT.SVTouch 	= false
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Coffee")
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Float", 0, "Hot")
end
function ENT:Initialize()
	if not SERVER then self:SetRenderBounds(Vector(-64, -64, -64), Vector(64, 64, 64)) return end
	self:SetModel("models/props_junk/watermelon01_chunk02a.mdl")
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:DrawShadow(false)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)
	self:PhysicsInitSphere(4, "slipperyslime")
	self:SetTrigger(true)
	local phys = self:GetPhysicsObject()
	phys:AddGameFlag(FVPHYSICS_NO_IMPACT_DMG)
	phys:AddGameFlag(FVPHYSICS_NO_NPC_IMPACT_DMG)
	phys:AddGameFlag(FVPHYSICS_NO_PLAYER_PICKUP)
	phys:AddGameFlag(FVPHYSICS_WAS_THROWN)
	phys:SetMass(1) phys:Wake()
	self:SetHot(20)
end
function ENT:PhysicsCollide(dat)
	if not self.SVTouch and self:WaterLevel() <= 0 then
		if not IsValid(dat.HitEntity) or dat.HitEntity:GetClass() ~= self:GetClass() then
			self:PlaceWater(dat.HitPos - dat.HitNormal, dat.HitEntity, -dat.HitNormal)
		end
	end
end
function ENT:Think()
	if CLIENT or self.SVTouch then return true end
	if self:WaterLevel() > 0 then self.SVTouch = true
		self:PlaceWater(self:GetPos(), nil, Vector(0, 0, 1))
	end
	if self:IsOnFire() then self:Extinguish() end
	self.SVVel = self:GetPhysicsObject():GetVelocity()
	if self:GetHot() > 20 then
		self:SetHot(math.max(20, self:GetHot() - math.Rand(0, 1)*0.1))
	end
	self:NextThink(CurTime() + 0.1)
	return true
end
function ENT:PlaceWater(pos, ent, nor) local hotv, cof = self:GetHot(), self:GetCoffee() local cls = IsValid(ent) and ent:GetClass()
	if not SERVER then return end self.SVTouch = true
	SafeRemoveEntityDelayed(self, 0.05)
	xdecf_BroadEffect("xdecf_splash", { Origin = pos, Normal = nor, Magnitude = (cof and 2 or 1) })
	if IsValid(ent) and
	((cls == "sent_xdecf_mug" and ent:GetAmount() < 200)
	or (cls == "sent_xdecf_pot" and ent:GetAmount() < 800)
	or (cls == "sent_xdecf_jug" and ent:GetAmount() < 1600 and not cof))
	and self:GetAmount() > 0 and (ent:GetAmount() <= 0 or cof == ent:GetCoffee()) then
		local maax = cls == "sent_xdecf_pot" and 800 or cls == "sent_xdecf_jug" and 1600 or 200
		local amo = math.min(self:GetAmount(), maax - ent:GetAmount())
		if ent:GetAmount() <= 0 then ent:SetCoffee(cof) end
		if cls ~= "sent_xdecf_jug" then
			ent:SetHot(math.Clamp((ent:GetHot()*ent:GetAmount() + hotv*amo)/(ent:GetAmount() + amo), 20, 100))
		end
		ent:SetAmount(ent:GetAmount() + amo)
	end
	for k, v in pairs(ents.FindInSphere(pos, 16)) do
		if self:WaterLevel() > 0 then break end
		if hotv < 80 then
			if v:GetClass() == "env_fire" or v:GetClass() == "sent_she_gas" then v:Remove() continue end
			if v:IsOnFire() then v:Extinguish() end
		end
		if xdegd and v:GetClass() == "sent_she_tray" then
			v:SetXDE_Water(math.Clamp(v:GetXDE_Water() + math.Rand(1, 2), 0, 100))
		end
		if xdegd and v:GetClass() == "sent_she_xdegd" and v:GetNWString("XDE_Recipe") ~= "" then
			xdegd.CookAdd(v, "_")
		end
		v:RemoveAllDecals()
	end
	if hotv >= 60 then
		local dmg = DamageInfo()
		dmg:SetDamage(math.ceil(hotv/10))
		dmg:SetDamageType(DMG_BURN)
		dmg:SetAttacker(IsValid(self:GetPhysicsAttacker()) and self:GetPhysicsAttacker() or self)
		dmg:SetInflictor(self)
		util.BlastDamageInfo(dmg, pos, 32)
	end
end

if SERVER then return end

local COL_COFFEE, COL_WATER = Color(68, 34, 9, 192), Color(255, 255, 255, 32)

function ENT:Draw() local now, pos, cof = CurTime(), self:GetPos(), self:GetCoffee()
	local col = cof and COL_COFFEE or COL_WATER
	render.SetMaterial(xdecf_mats["effect"])
	render.DrawSprite(pos, 8, 8, col)
	if not IsValid(xdecf_liqEmitter) then xdecf_liqEmitter = ParticleEmitter(pos) end
	self.Emitter = xdecf_liqEmitter
	if self.NextEmit <= now then
		self.Emitter:SetPos(pos)
		self.NextEmit = now + 0.03
		local particle = self.Emitter:Add("effects/splash2", pos)
		if particle then
			particle:SetVelocity(VectorRand():GetNormalized()*math.Rand(0, 8))
			particle:SetDieTime(math.Rand(0.25, 0.5))
			particle:SetStartAlpha(cof and 128 or 16)
			particle:SetEndAlpha(0)
			local Siz = math.Rand(4, 6)
			particle:SetStartSize(Siz)
			particle:SetEndSize(Siz/2)
			particle:SetRoll(math.random(0, 360))
			particle:SetGravity(VectorRand():GetNormalized()*math.random(-8, 8))
			particle:SetColor(col.r, col.g, col.b)
			particle:SetAirResistance(32)
			particle:SetLighting(false)
			particle:SetCollide(true)
			particle:SetBounce(0.1)
		end
		if self:GetHot() >= 50 and self.NextHot <= now then local hot = math.Clamp(self:GetHot()/100 - 0.25, 0, 1)
			self.NextHot = now + 0.01 + 0.1*(1 - hot)
			local particle = self.Emitter:Add("particle/particle_smokegrenade", pos + VectorRand():GetNormalized()*2)
			if particle then
				particle:SetDieTime(math.Rand(2, 4))
				particle:SetStartAlpha(hot*16)
				particle:SetEndAlpha(0)
				local Size = math.Rand(4, 6)
				particle:SetStartSize(Size)
				particle:SetEndSize(Size)
				particle:SetRoll(math.random(0, 360))
				particle:SetRollDelta(math.Rand(-1, 1))
				particle:SetAirResistance(128)
				particle:SetGravity(VectorRand():GetNormalized()*4 + Vector(0, 0, 16))
				particle:SetColor(255, 255, 255)
				particle:SetCollide(false)
				particle:SetLighting(false)
			end
		end
	end
end

