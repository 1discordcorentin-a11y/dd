-- oink.industries
-- lua source: lua/entities/gmod_contraptioncore.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Contraption Health Core"
ENT.Spawnable = false

ENT.DamageFX = 0
ENT.DestructionFX = 0
ENT.HealthOverride = 0
ENT.FriendlyFire = true

local FLAGS = bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED)

local cvHealthMul = CreateConVar("scd_health_multiplier", "2.25", FLAGS, "The total weight of props in the contraption will be multiplied by this number to get its total health.")
local cvMaxHealth = CreateConVar("scd_max_health", "1000", FLAGS, "Maximum health a contraption can have.")
local cvAllowOverride = CreateConVar("scd_allow_health_override", "1", FLAGS, "If set to 1 players will be able to enter their own amount of health.")
local cvRegenDelay = CreateConVar("scd_regen_delay", "30", FLAGS, "Time in seconds before contraption will start regenerating health after it took damage. Set to -1 to disable regeneration.")
local cvRegenAmount = CreateConVar("scd_regen_amount", "0.05", FLAGS, "Amount of health the contraption will restore per second relative to max health.")
local cvFriendlyFire = CreateConVar("scd_force_friendly_fire", "0", FLAGS, "If set to 1 players will always be able to damage their contraptions.")
local cvDamageEffects = CreateConVar("scd_damage_effects", "1", FLAGS, "If set to 1 contraptions will light up when damaged")

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "CoreHealth")
	self:NetworkVar("Float", 1, "CoreMaxHealth")
end

function ENT:GetOverlayText()
	local txt = string.format("Health: %d/%d", math.ceil(self:GetCoreHealth()), math.ceil(self:GetCoreMaxHealth()))
	if game.SinglePlayer() then return txt end
	local name = self:GetPlayerName()
	if not name or name == "" then return txt end
	return txt .. "\n(" .. name .. ")"
end

properties.Add("ContraptionCore_RecalculateHealth", {
	MenuLabel = "Recalculate Connections & Health",
	MenuIcon = "icon16/arrow_refresh.png",
	StructureField = 1110,
	Filter = function(self, ent, ply)
		if not IsValid(ent) or ent:GetClass() ~= "gmod_contraptioncore" then return false end
		return gamemode.Call("CanProperty", ply, "ContraptionCore_RecalculateHealth", ent) ~= false
	end,
	Action = function(self, ent)
		self:MsgStart()
			net.WriteEntity(ent)
		self:MsgEnd()
	end,
	Receive = function(self, len, ply)
		local ent = net.ReadEntity()
		if not self:Filter(ent, ply) then return end
		ent:ScanConnected()
	end
})

if CLIENT then return end

local IsValid = IsValid
local CurTime = CurTime
local TickCount = engine.TickCount
local math_min = math.min
local math_max = math.max
local math_ceil = math.ceil
local getList = list.GetForEdit or list.Get

local SCAN_DELAY = 5
local REGEN_INTERVAL = 0.5
local IDLE_INTERVAL = 0.5
local FX_PROP_INTERVAL = 0.1
local FX_MAX_PER_TICK = 8

local function onEntityTakeDamage(ent, dmginfo)
	local core = ent._ContraptionCore
	if not IsValid(core) then return end

	if not (core.FriendlyFire or cvFriendlyFire:GetBool()) and dmginfo:GetAttacker() == core:GetPlayer() then return end

	core:ProcessDamage(dmginfo, ent)
end

local activeCores = {}

function ENT:Initialize()
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetCollisionGroup(COLLISION_GROUP_WORLD)

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	self.ConnectedEntities = {}
	self.ConnectedCount = 0
	self.ScannedMass = 0
	self.LastScanned = -math.huge
	self.ResetPending = false
	self.LastDamaged = -math.huge
	self.LastThink = CurTime()
	self.Destroyed = false

	self.DamageTick = -1
	self.DamageByInflictor = {}
	self.FxTimes = {}
	self.FxTick = -1
	self.FxCount = 0

	self.MaxHP = 1000
	self.HP = 1000
	self.ShownHP = 1000
	self:SetCoreMaxHealth(1000)
	self:SetCoreHealth(1000)
	self:SetMaxHealth(1000)
	self:SetHealth(1000)

	if WireLib then
		WireLib.CreateSpecialOutputs(self, { "Health", "MaxHealth" })
		WireLib.CreateSpecialInputs(self, { "SelfDestruct", "RecalculateHealth" })
	end

	if next(activeCores) == nil then
		hook.Add("EntityTakeDamage", "SimpleContraptionDamage", onEntityTakeDamage)
	end
	activeCores[self] = true
end

function ENT:ApplyHealth(hp)
	hp = math.Clamp(hp, 0, self.MaxHP)
	if hp == self.HP then return end
	self.HP = hp

	local shown = math_ceil(hp)
	if shown ~= self.ShownHP then
		self.ShownHP = shown
		self:SetCoreHealth(hp)
		self:SetHealth(shown)
	end
	if WireLib then WireLib.TriggerOutput(self, "Health", hp) end
end

function ENT:ApplyMaxHealth(max)
	max = math_max(max, 1)
	if max ~= self.MaxHP then
		self.MaxHP = max
		self:SetCoreMaxHealth(max)
		self:SetMaxHealth(math_ceil(max))
		if WireLib then WireLib.TriggerOutput(self, "MaxHealth", max) end
	end
	if self.HP > max then self:ApplyHealth(max) end
end

function ENT:UpdateMaxHealth()
	local override = self:GetHealthOverride()
	if override > 0 and cvAllowOverride:GetBool() then
		self:ApplyMaxHealth(override)
	else
		self:ApplyMaxHealth(math_min(self.ScannedMass * cvHealthMul:GetFloat(), cvMaxHealth:GetFloat()))
	end
end

function ENT:ResetHealth()
	self:ApplyHealth(self.MaxHP)
end

function ENT:Think()
	local now = CurTime()
	local dt = math_min(now - self.LastThink, 1)
	self.LastThink = now

	local delay = cvRegenDelay:GetFloat()
	if delay >= 0 and not self.Destroyed and self.HP < self.MaxHP then
		if now - self.LastDamaged >= delay then
			self:ApplyHealth(self.HP + cvRegenAmount:GetFloat() * self.MaxHP * dt)
		end
		self:NextThink(now + REGEN_INTERVAL)
	else
		self:NextThink(now + IDLE_INTERVAL)
	end
	return true
end

local function massOf(ent)
	local phys = ent:GetPhysicsObject()
	return IsValid(phys) and phys:GetMass() or 1
end

function ENT:ReleaseConnected()
	for ent in pairs(self.ConnectedEntities) do
		if IsValid(ent) and ent._ContraptionCore == self then
			ent._ContraptionCore = nil
		end
	end
end

function ENT:ScanConnected(resetHealth)
	if resetHealth then self.ResetPending = true end
	if self.LastScanned > -math.huge then self:UpdateMaxHealth() end

	local name = "scd_scan_" .. tostring(self:GetPlayer())
	if timer.Exists(name) then return end

	timer.Create(name, SCAN_DELAY, 1, function()
		if not IsValid(self) then return end

		self.LastScanned = CurTime()

		self:ReleaseConnected()

		local owner = self:GetPlayer()
		local checkOwner = CPPI ~= nil
		local seen = { [self] = true }
		local connected = {}
		local queue = { self }
		local head, tail = 1, 1
		local mass, count = 0, 0

		local function push(other)
			if other == nil or seen[other] then return end
			seen[other] = true
			if not IsValid(other) or other:IsWorld() then return end
			if checkOwner and other:CPPIGetOwner() ~= owner then return end
			tail = tail + 1
			queue[tail] = other
		end

		while head <= tail do
			local ent = queue[head]
			queue[head] = nil
			head = head + 1

			connected[ent] = true
			count = count + 1
			mass = mass + massOf(ent)
			ent._ContraptionCore = self

			local cons = ent.Constraints
			if cons then
				for i = 1, #cons do
					local con = cons[i]
					if IsValid(con) then
						local c = con:GetTable()
						push(c.Ent1) push(c.Ent2) push(c.Ent3) push(c.Ent4)
					end
				end
			end

			push(ent:GetParent())
			local children = ent:GetChildren()
			for i = 1, #children do push(children[i]) end
		end

		self.ConnectedEntities = connected
		self.ConnectedCount = count
		self.ScannedMass = mass
		self.FxTimes = {}

		self:UpdateMaxHealth()

		if self.ResetPending then
			self.ResetPending = false
			self:ResetHealth()
		end

		local ply = self:GetPlayer()
		if IsValid(ply) then ply:ChatPrint("Contraption Health Core active. Props: " .. self.ConnectedCount - 1 .. " Health: " .. math_ceil(self.MaxHP) .. ".") end
	end)
end

function ENT:OnRemove()
	timer.Remove("scd_scan_" .. self:EntIndex())
	self:ReleaseConnected()

	activeCores[self] = nil
	if next(activeCores) == nil then
		hook.Remove("EntityTakeDamage", "SimpleContraptionDamage")
	end
end

function ENT:HitEffect(ent, frac)
	if not cvDamageEffects:GetBool() then return end

	local tick = TickCount()
	if tick ~= self.FxTick then
		self.FxTick = tick
		self.FxCount = 0
	end
	if self.FxCount >= FX_MAX_PER_TICK then return end

	local now = CurTime()
	local last = self.FxTimes[ent]
	if last and now - last < FX_PROP_INTERVAL then return end

	self.FxTimes[ent] = now
	self.FxCount = self.FxCount + 1

	local ef = EffectData()
	ef:SetOrigin(ent:GetPos())
	ef:SetEntity(ent)
	ef:SetScale(0.5)
	ef:SetMagnitude(frac)
	util.Effect("scd_shield_damaged", ef)
end

function ENT:ProcessDamage(dmginfo, ent)
	if self.Destroyed then return end
	local hp, max = self.HP, self.MaxHP
	if hp <= 0 then return end

	local tick = TickCount()
	if tick ~= self.DamageTick then
		self.DamageTick = tick
		self.DamageByInflictor = {}
	end

	local damage = dmginfo:GetDamage()
	local inflictor = dmginfo:GetInflictor()
	local key = IsValid(inflictor) and inflictor or nil
	local prev = key and self.DamageByInflictor[key] or 0
	local delta = damage - prev

	if delta <= 0 then
		self:HitEffect(ent, hp / max)
		return
	end
	if key then self.DamageByInflictor[key] = damage end

	local newHp = hp - delta
	local frac = hp / max
	local newFrac = newHp / max

	if (frac > 0.66 and newFrac <= 0.66) or (frac > 0.33 and newFrac <= 0.33) then
		local fx = getList("ContraptionCoreDamageFX")[self:GetDamageFX()]
		if fx then fx(self) end
	end

	self:HitEffect(ent, frac)

	self.LastDamaged = CurTime()
	self:ApplyHealth(newHp)

	if newHp <= 0 then
		self:Destroy(dmginfo:GetAttacker())
	end
end

function ENT:TriggerInput(name, value)
	if value ~= 1 then return end
	if name == "SelfDestruct" then
		local dmginfo = DamageInfo()
		dmginfo:SetDamage(self.HP + 1)
		dmginfo:SetAttacker(self)
		dmginfo:SetInflictor(self)
		self:ProcessDamage(dmginfo, self)
	elseif name == "RecalculateHealth" then
		self:ScanConnected()
	end
end

local function killVehicles(set, attacker)
	for ent in pairs(set) do
		if IsValid(ent) and ent:IsVehicle() then
			if ent:IsPlayer() and ent:HasGodMode() then ply:Kill() end
			ent:TakeDamage(1000000, attacker)
		end
	end
end

function ENT:Destroy(attacker)
	if self.Destroyed then return end
	self.Destroyed = true

	local fxId = self:GetDestructionFX()
	if (fxId == 1 or fxId == 2) and (self.ConnectedCount or 0) < 50 then
		fxId = 0
	end	

	local fx = getList("ContraptionCoreDestructionFX")[fxId]
	if fx then fx(self) end

	if not IsValid(attacker) then attacker = self end
	killVehicles(self.ConnectedEntities, attacker)

	local delay = (fxId == 0 or fxId == 2) and 1.5 or 3.5

	timer.Simple(delay, function()
		if not IsValid(self) then return end
		if not IsValid(attacker) then attacker = self end

		local dissolver = ents.Create("env_entity_dissolver")
		if not IsValid(dissolver) then return end
		dissolver:SetPos(self:GetPos())
		dissolver:SetKeyValue("magnitude", "100")
		dissolver:SetKeyValue("dissolvetype", "0")
		dissolver:Spawn()
		dissolver:Activate()

		local name = "scd_dissolve_" .. self:EntIndex()
		killVehicles(self.ConnectedEntities, attacker)
		for ent in pairs(self.ConnectedEntities) do
			if IsValid(ent) then ent:SetName(name) end
		end
		dissolver:Fire("Dissolve", name)

		SafeRemoveEntityDelayed(dissolver, 5)
	end)
end

function ENT:PreEntityCopy()
	if WireLib then
		local info = WireLib.BuildDupeInfo(self)
		if info then duplicator.StoreEntityModifier(self, "WireDupeInfo", info) end
	end
end

function ENT:PostEntityPaste(ply, ent, createdEntities)
	if WireLib and self.EntityMods and self.EntityMods.WireDupeInfo then
		WireLib.ApplyDupeInfo(ply, self, self.EntityMods.WireDupeInfo, function(id) return createdEntities[id] end)
	end

	self:ScanConnected(true)
end

function ENT:SetDamageFX(a) self.DamageFX = tonumber(a) or 0 end
function ENT:GetDamageFX() return self.DamageFX end
function ENT:SetDestructionFX(a) self.DestructionFX = tonumber(a) or 0 end
function ENT:GetDestructionFX() return self.DestructionFX end
function ENT:SetHealthOverride(a) self.HealthOverride = tonumber(a) or 0 end
function ENT:GetHealthOverride() return math_min(self.HealthOverride, cvMaxHealth:GetFloat()) end
function ENT:SetFriendlyFire(a) self.FriendlyFire = tobool(a) end
function ENT:GetFriendlyFire() return self.FriendlyFire end

