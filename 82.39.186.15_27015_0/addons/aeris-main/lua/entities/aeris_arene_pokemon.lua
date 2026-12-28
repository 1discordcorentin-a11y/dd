-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_arene_pokemon.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pokémon sauvage (épreuve Feu)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

local CONFIG = include("aeris_arenes/feu/sh_epreuve.lua")
local FALLBACK_MODEL = "models/pokemon/turffield/yamper.mdl"
local APPEAR_TIME = 0.6
local APPEAR_DEPTH = 40
local STUN_TIME = 0.4
local FAINT_TIME = 1
local ESCAPE_SPEED_BONUS = 1.4
local CHASE_RANGE = 450
local TURN_RATE = 220
local WANDER_MIN, WANDER_MAX = 1.5, 3.5
local PAUSE_MIN, PAUSE_MAX = 1, 2.5
local WANDER_ANGLE = 70
local RUN_NAMES = {"run", "walk", "move"}
local IDLE_NAMES = {"idle", "wait", "stand"}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "HP")
	self:NetworkVar("Bool", 0, "Hidden")
	self:NetworkVar("Float", 0, "HitTime")
	self:NetworkVar("Float", 1, "FaintTime")
	self:NetworkVar("Entity", 0, "Trainer")
end

function ENT:Initialize()
	self:SetSolid(SOLID_NONE)
	self:SetMoveType(MOVETYPE_NONE)
	if CLIENT then return end

	local pick = CONFIG.POKEMON_MODELS[math.random(#CONFIG.POKEMON_MODELS)]
	self:SetModel(file.Exists(pick.model, "GAME") and pick.model or FALLBACK_MODEL)
	self:SetModelScale(pick.scale)
	self.lift = -self:OBBMins().z * pick.scale
	self:SetHP(CONFIG.POKEMON_HP)
	self.floorZ = self:GetPos().z
	self.bornAt = CurTime()
	self.escapeAt = CurTime() + CONFIG.POKEMON_LIFETIME
	self.speed = CONFIG.POKEMON_SPEED
	self.heading = self:GetAngles().y
	self.wantedHeading = self.heading
	self.lastThink = CurTime()
	self:SetPos(self:GetPos() + Vector(0, 0, self.lift - APPEAR_DEPTH))
	self.runSequence = self:FindSequence(RUN_NAMES)
	self.idleSequence = self:FindSequence(IDLE_NAMES)
	self:PlaySequence(self.runSequence)
end

function ENT:FindSequence(words)
	local list = self:GetSequenceList() or {}
	for _, word in ipairs(words) do
		for id, name in pairs(list) do
			if string.find(string.lower(name), word, 1, true) then return id end
		end
	end
end

function ENT:PlaySequence(sequence)
	if not sequence or self:GetSequence() == sequence then return end

	self:ResetSequence(sequence)
	self:SetPlaybackRate(1)
end

function ENT:CanBeHit()
	local fresh = CurTime() - self.bornAt < APPEAR_TIME

	return not self:GetHidden() and self:GetFaintTime() == 0 and not fresh
end

if SERVER then
	local SOUND_HIT = "pokemon/motostoke_feu/coup.wav"
	local SOUND_HIDE = "pokemon/motostoke_feu/herbe_sortie.wav"
	local SOUND_LEVEL = 75

	function ENT:End(result)
		if self.ended then return end

		self.ended = true
		hook.Run("aeris/arenes/feu/encounter-ended", self:GetTrainer(), self, result)
	end

	function ENT:TakeHit()
		self:SetHP(self:GetHP() - 1)
		self:SetHitTime(CurTime())
		self.stunnedUntil = CurTime() + STUN_TIME
		sound.Play(SOUND_HIT, self:GetPos(), SOUND_LEVEL)
		if self:GetHP() > 0 then return end

		self:SetFaintTime(CurTime())
		timer.Simple(FAINT_TIME, function()
			if not IsValid(self) then return end

			self:End("ko")
			self:Remove()
		end)
	end

	function ENT:EnterBall()
		self:SetHidden(true)
	end

	function ENT:Captured()
		self:End("capture")
		self:Remove()
	end

	function ENT:BreakFree()
		self:SetHidden(false)
		self.speed = CONFIG.POKEMON_SPEED * ESCAPE_SPEED_BONUS
	end

	function ENT:Steer(now)
		local toTrainer = self:GetTrainer():GetPos() - self:GetPos()
		toTrainer.z = 0
		if toTrainer:Length2DSqr() < CHASE_RANGE * CHASE_RANGE then
			self.wantedHeading = (-toTrainer):Angle().y
			self.pauseUntil, self.wanderUntil = nil, nil

			return true
		end
		if self.pauseUntil and now < self.pauseUntil then
			self.wantedHeading = toTrainer:Angle().y

			return false
		end
		if not self.wanderUntil then
			self.pauseUntil = nil
			self.wanderUntil = now + math.Rand(WANDER_MIN, WANDER_MAX)
			self.wantedHeading = self.heading + math.Rand(-WANDER_ANGLE, WANDER_ANGLE)

			return true
		end
		if now < self.wanderUntil then return true end

		self.wanderUntil = nil
		self.pauseUntil = now + math.Rand(PAUSE_MIN, PAUSE_MAX)

		return false
	end

	function ENT:Move(dt, walking)
		self.heading = math.ApproachAngle(self.heading, self.wantedHeading, TURN_RATE * dt)
		self:SetAngles(Angle(0, self.heading, 0))
		if not walking then return end

		local turning = math.abs(math.AngleDifference(self.heading, self.wantedHeading))
		local pace = math.max(0, math.cos(math.rad(turning)))
		local dir = Angle(0, self.heading, 0):Forward()
		local center = CONFIG.FIELD_CENTER
		local pos = self:GetPos() + dir * self.speed * pace * dt
		local flat = Vector(pos.x - center.x, pos.y - center.y, 0)
		if flat:Length2DSqr() > CONFIG.FIELD_RADIUS * CONFIG.FIELD_RADIUS then
			flat = flat:GetNormalized() * CONFIG.FIELD_RADIUS
			pos = Vector(center.x + flat.x, center.y + flat.y, pos.z)
			local tangent = Vector(-flat.y, flat.x, 0)
			if tangent:Dot(dir) < 0 then tangent = -tangent end
			self.wantedHeading = tangent:Angle().y
		end
		pos.z = self.floorZ + self.lift
		self:SetPos(pos)
	end

	function ENT:Think()
		local now = CurTime()
		local dt = now - self.lastThink
		self.lastThink = now
		self:NextThink(now)
		local trainer = self:GetTrainer()
		if not IsValid(trainer) or trainer:GetNWInt("AerisAreneFeuScene", 0) ~= CONFIG.SCENE.PLAY then
			self:Remove()

			return true
		end

		local age = now - self.bornAt
		if age < APPEAR_TIME then
			local rise = self.floorZ + self.lift - APPEAR_DEPTH * (1 - age / APPEAR_TIME)
			self:SetPos(Vector(self:GetPos().x, self:GetPos().y, rise))

			return true
		end
		if self:GetHidden() or self:GetFaintTime() > 0 then return true end
		if self.stunnedUntil and now < self.stunnedUntil then
			self:PlaySequence(self.idleSequence)

			return true
		end
		if now > self.escapeAt then
			sound.Play(SOUND_HIDE, self:GetPos(), SOUND_LEVEL)
			self:End("escape")
			self:Remove()

			return true
		end

		local walking = self:Steer(now)
		self:PlaySequence(walking and self.runSequence or self.idleSequence)
		self:Move(dt, walking)

		return true
	end

	function ENT:OnRemove()
		self:End("escape")
	end

	return
end

local HIT_FLASH = 0.25
local BAR_WIDTH = 60
local BAR_HEIGHT = 8
local BAR_ABOVE = 18
local BAR_SCALE = 0.25
local COLOR_BAR_BACK = Color(30, 30, 30, 220)
local COLOR_BAR_HP = Color(80, 220, 90)
local COLOR_BAR_LOW = Color(240, 70, 50)

function ENT:Draw()
	if self:GetHidden() then return end

	local faint = self:GetFaintTime()
	local now = CurTime()
	local angles = self:GetAngles()
	if faint > 0 then
		angles:RotateAroundAxis(angles:Right(), math.min(1, (now - faint) / FAINT_TIME) * 90)
	end
	self:SetRenderAngles(angles)
	local flash = now - self:GetHitTime() < HIT_FLASH
	if flash then render.SetColorModulation(1, 0.2, 0.2) end
	self:DrawModel()
	if flash then render.SetColorModulation(1, 1, 1) end
end

function ENT:DrawTranslucent()
	if self:GetHidden() or self:GetFaintTime() > 0 then return end

	local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z * self:GetModelScale() + BAR_ABOVE)
	local angles = Angle(0, EyeAngles().y - 90, 90)
	local ratio = self:GetHP() / CONFIG.POKEMON_HP
	cam.Start3D2D(pos, angles, BAR_SCALE)
		draw.RoundedBox(4, -BAR_WIDTH * 2, 0, BAR_WIDTH * 4, BAR_HEIGHT * 4, COLOR_BAR_BACK)
		draw.RoundedBox(4, -BAR_WIDTH * 2 + 4, 4, (BAR_WIDTH * 4 - 8) * ratio, BAR_HEIGHT * 4 - 8,
			ratio > 0.4 and COLOR_BAR_HP or COLOR_BAR_LOW)
	cam.End3D2D()
end

