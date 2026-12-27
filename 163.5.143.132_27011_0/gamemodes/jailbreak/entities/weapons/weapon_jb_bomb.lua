-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_bomb.lua
-- Bomb: hold left click on an obstacle (bars, fence, plate or the main gate), up close, to plant it.
-- Alone it takes EscapeConfig.bombPlantTime seconds. A teammate who holds E on the same obstacle brings the
-- speed to bombPlantTimeDuo; he can join or leave at any time, the progress already made is kept.
-- It explodes after EscapeConfig.bombTimer seconds (entity jb_bomb). One use. Placeholder model (HL2 SLAM).
-- Progress is shown by the HUD tool bar of both players (hud/cl_hud.lua, kind "bomb").
AddCSLuaFile()

SWEP.PrintName = "Bombe"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 5
SWEP.DrawAmmo = false

SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/weapons/w_slam.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local REACH = 80

-- Results shown by the HUD bar (only results younger than 1 s are played)
SWEP.RESULT_NONE, SWEP.RESULT_PLANTED, SWEP.RESULT_RELEASED = 0, 1, 2

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "PlantTarget")
	self:NetworkVar("Entity", 1, "Helper")
	self:NetworkVar("Float", 0, "PlantBase")  -- progress (0 to 1) at PlantSince, when the speed last changed
	self:NetworkVar("Float", 1, "PlantSince")
	self:NetworkVar("Float", 2, "ResultAt")
	self:NetworkVar("Int", 0, "Result")
end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:Reload() end
function SWEP:SecondaryAttack() end

local function AimTrace(ply, reach, filter)
	return util.TraceLine({
		start = ply:GetShootPos(),
		endpos = ply:GetShootPos() + ply:GetAimVector() * reach,
		filter = filter or ply,
	})
end

local function Plantable(ent)
	return IsValid(ent) and ent:GetClass() == "jb_breakable" and not ent:GetNW2Bool("broken")
end

-- Seconds for a full planting at the current speed
function SWEP:PlantDuration()
	local cfg = JailBreak.EscapeConfig
	return IsValid(self:GetHelper()) and cfg.bombPlantTimeDuo or JailBreak:BombPlantTime(self:GetOwner()) -- bomb maker class: faster alone
end

function SWEP:PlantProgress()
	return math.Clamp(self:GetPlantBase() + (CurTime() - self:GetPlantSince()) / self:PlantDuration(), 0, 1)
end

-- Prisoners and escaped are on the same side
local function Side(ply)
	local t = ply:Team()
	if t == TEAM_GUARD then return "guard" end
	if t == TEAM_PRISONER or t == TEAM_ESCAPED then return "prisoner" end
end

-- Is this player well placed to help? Shared: the client uses it to show "hold E".
-- The planter is ignored by the trace, he often stands in the way.
function SWEP:CanHelp(ply)
	local owner, target = self:GetOwner(), self:GetPlantTarget()
	if not IsValid(owner) or not IsValid(target) or not IsValid(ply) or ply == owner or not ply:Alive() then return false end
	local side = Side(ply)
	if not side or side ~= Side(owner) then return false end
	if JailBreak.OnDuty and JailBreak:OnDuty(ply) then return false end
	return AimTrace(ply, JailBreak.EscapeConfig.bombHelpRange, { ply, owner }).Entity == target
end

if SERVER then
	function SWEP:EndPlant(result)
		self:SetPlantTarget(NULL)
		self:SetHelper(NULL)
		self:SetPlantBase(0)
		self:SetPlantSince(0)
		self:SetResult(result)
		self:SetResultAt(CurTime())
	end

	-- Keeps the current helper while he holds E, otherwise takes the first teammate who does
	function SWEP:UpdateHelper()
		local current, helper = self:GetHelper(), NULL
		if IsValid(current) and current:KeyDown(IN_USE) and self:CanHelp(current) then return end
		for _, ply in ipairs(player.GetAll()) do
			if ply:KeyDown(IN_USE) and self:CanHelp(ply) then helper = ply break end
		end
		if not IsValid(helper) and not IsValid(current) then return end
		-- the speed changes: store the progress made so far at the old speed first
		self:SetPlantBase(self:PlantProgress())
		self:SetPlantSince(CurTime())
		self:SetHelper(helper)
	end

	function SWEP:Plant(tr)
		local owner, target, helper = self:GetOwner(), self:GetPlantTarget(), self:GetHelper()

		-- Stuck flat on the surface that was hit
		local bomb = ents.Create("jb_bomb")
		bomb:SetPos(tr.HitPos + tr.HitNormal * 1.5)
		local ang = tr.HitNormal:Angle()
		ang:RotateAroundAxis(ang:Right(), -90)
		bomb:SetAngles(ang)
		bomb.Target = target
		bomb.Planter = owner
		bomb:Spawn()
		bomb:EmitSound("weapons/slam/mine_mode.wav")

		self.Used = true -- can't plant again, even if it is dropped before it is removed
		self:EndPlant(self.RESULT_PLANTED)
		hook.Run("JailBreak:BombPlanted", owner, bomb, target, IsValid(helper) and helper or nil) -- logs

		-- Removed a bit later: the HUD plays the result, and the click still held doesn't fire the next weapon
		timer.Simple(1, function()
			if not IsValid(self) then return end
			local holder = self:GetOwner()
			if IsValid(holder) and holder:IsPlayer() then holder:StripWeapon(self:GetClass()) else self:Remove() end
		end)
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.2)
	if CLIENT or self.Used or IsValid(self:GetPlantTarget()) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local target = AimTrace(owner, REACH).Entity
	if not Plantable(target) then
		if CurTime() > (self.NextHint or 0) then -- the button may stay down: no spam
			self.NextHint = CurTime() + 2
			JailBreak:Notify(owner, "Pose la bombe sur des barreaux, un grillage, une plaque ou la grande porte", NOTIFY_ERROR)
		end
		return
	end
	self:SetPlantTarget(target)
	self:SetHelper(NULL)
	self:SetPlantBase(0)
	self:SetPlantSince(CurTime())
	self:SetResult(self.RESULT_NONE)
	self.NextClick = 0
end

function SWEP:Think()
	if CLIENT then return end
	local target = self:GetPlantTarget()
	if target == NULL then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local tr = AimTrace(owner, REACH)
	if not owner:Alive() or not owner:KeyDown(IN_ATTACK) or tr.Entity ~= target or not Plantable(target) then
		self:EndPlant(self.RESULT_RELEASED)
		return
	end

	self:UpdateHelper()
	if CurTime() >= self.NextClick then
		self.NextClick = CurTime() + (IsValid(self:GetHelper()) and 0.25 or 0.5)
		owner:EmitSound("weapons/slam/buttonclick.wav", 60, math.random(95, 110))
	end
	if self:PlantProgress() >= 1 then self:Plant(tr) end
end

function SWEP:Holster()
	if SERVER and IsValid(self:GetPlantTarget()) then self:EndPlant(self.RESULT_RELEASED) end
	return true
end

function SWEP:OnDrop()
	if IsValid(self:GetPlantTarget()) then self:EndPlant(self.RESULT_NONE) end
end

