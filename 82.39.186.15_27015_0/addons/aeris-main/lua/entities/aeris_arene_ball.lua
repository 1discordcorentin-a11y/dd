-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_arene_ball.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Poké Ball (épreuve Feu)"
ENT.Spawnable = false

local CONFIG = include("aeris_arenes/feu/sh_epreuve.lua")
local MIN_RADIUS = 4
local SHAKES = 3
local SHAKE_INTERVAL = 0.8
local SHAKE_ANGLE = 25
local SHAKE_DURATION = 0.35

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Thrower")
	self:NetworkVar("Float", 0, "ShakeTime")
end

function ENT:Initialize()
	self:SetModel(CONFIG.BALL_MODEL)
	if CLIENT then return end

	self.radius = math.max(MIN_RADIUS, (self:OBBMaxs() - self:OBBMins()):Length() / 3.4 * CONFIG.BALL_SCALE)
	self:SetModelScale(CONFIG.BALL_SCALE)
	self:PhysicsInitSphere(self.radius, "metal_bouncy")
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end
	self.dieAt = CurTime() + 3
end

if SERVER then
	local TOUCH_RADIUS = 36
	local FREED_POP = 0.5
	local BOUNCE_MIN_SPEED = 120
	local SOUND_BOUNCE = "pokemon/motostoke_feu/rebond.wav"
	local SOUND_SHAKE = "pokemon/motostoke_feu/rebond.wav"
	local SOUND_ENTER = "pokemon/motostoke_feu/capture.wav"
	local SOUND_CAUGHT = "pokemon/motostoke_feu/capture_ok.wav"
	local SOUND_FREED = "pokemon/motostoke_feu/lancer.wav"
	local SOUND_LEVEL = 75

	function ENT:PhysicsCollide(data)
		if data.Speed > BOUNCE_MIN_SPEED then self:EmitSound(SOUND_BOUNCE, SOUND_LEVEL) end
	end

	function ENT:Catch(pokemon)
		self.pokemon = pokemon
		self.shakes = 0
		self.nextShake = CurTime() + SHAKE_INTERVAL
		pokemon:EnterBall()
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end
		local spot = pokemon:GetPos()
		self:SetPos(Vector(spot.x, spot.y, pokemon.floorZ + self.radius))
		self:EmitSound(SOUND_ENTER, SOUND_LEVEL)
	end

	function ENT:Shake(now)
		local pokemon = self.pokemon
		if not IsValid(pokemon) then return self:Remove() end
		if now < self.nextShake then return end

		if self.shakes < SHAKES then
			self.shakes = self.shakes + 1
			self.nextShake = now + SHAKE_INTERVAL
			self:SetShakeTime(now)
			self:EmitSound(SOUND_SHAKE, SOUND_LEVEL)

			return
		end

		local lost = CONFIG.POKEMON_HP - pokemon:GetHP()
		if math.random() < CONFIG.CATCH_BASE + CONFIG.CATCH_PER_HP * lost then
			self:EmitSound(SOUND_CAUGHT, SOUND_LEVEL)
			pokemon:Captured()
		else
			self:EmitSound(SOUND_FREED, SOUND_LEVEL)
			pokemon:BreakFree()
		end
		self.pokemon = nil
		SafeRemoveEntityDelayed(self, FREED_POP)
	end

	function ENT:Seek()
		local thrower = self:GetThrower()
		local pos = self:GetPos()
		for _, ent in ipairs(ents.FindByClass("aeris_arene_pokemon")) do
			local close = ent:WorldSpaceCenter():DistToSqr(pos) < TOUCH_RADIUS * TOUCH_RADIUS
			if close and ent:GetTrainer() == thrower and ent:CanBeHit() then return self:Catch(ent) end
		end
	end

	function ENT:Think()
		local now = CurTime()
		self:NextThink(now)
		if self.pokemon then
			self:Shake(now)

			return true
		end
		if self.shakes then return true end

		self:Seek()
		if not self.pokemon and now > self.dieAt then self:Remove() end

		return true
	end

	function ENT:OnRemove()
		if IsValid(self.pokemon) then self.pokemon:BreakFree() end
	end

	return
end

function ENT:Draw()
	local since = CurTime() - self:GetShakeTime()
	if since < SHAKE_DURATION then
		local angles = self:GetAngles()
		angles:RotateAroundAxis(angles:Forward(), math.sin(since / SHAKE_DURATION * math.pi * 2) * SHAKE_ANGLE)
		self:SetRenderAngles(angles)
	else
		self:SetRenderAngles(self:GetAngles())
	end
	self:DrawModel()
end

