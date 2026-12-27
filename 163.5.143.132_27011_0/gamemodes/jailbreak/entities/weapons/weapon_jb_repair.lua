-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_repair.lua
-- Repair tool (guards), bought at the vending machine (shop/sh_shop.lua, id "wrench"). Hold left click on a broken obstacle (bars, fence, plate, gate) up close
-- to rebuild it in JailBreak:RepairTime(player) seconds (technician class: faster). Replaces the old "hold E" repair.
-- It breaks after JailBreak:RepairObstacles(player) obstacles, one for everybody but the technicians (user 2026-12-26).
-- An obstacle can be repaired repairDelay seconds after it broke, or right away with a repair kit
-- (vending machine, one kit used per early repair). Progress bar in the HUD (hud/cl_hud.lua, kind "repair").
-- Placeholder model (HL2 crowbar) until a real wrench model exists.
AddCSLuaFile()

SWEP.PrintName = "Clé de réparation"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 4
SWEP.DrawAmmo = false

SWEP.ViewModel = "models/weapons/c_crowbar.mdl" -- placeholder
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true
SWEP.HoldType = "melee"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Reach = 100       -- units from the eyes, same as the old E repair
SWEP.HitEvery = 0.6    -- seconds between two "work" swings while repairing

-- Results shown by the HUD bar (only results younger than 1 s are played)
SWEP.RESULT_NONE, SWEP.RESULT_DONE, SWEP.RESULT_KIT, SWEP.RESULT_RELEASED, SWEP.RESULT_BLOCKED, SWEP.RESULT_WAIT, SWEP.RESULT_BROKEN =
	0, 1, 2, 3, 4, 5, 6

local WORK_SOUNDS = {
	"physics/metal/metal_solid_impact_hard1.wav",
	"physics/metal/metal_solid_impact_hard4.wav",
	"physics/metal/metal_solid_impact_hard5.wav",
}

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "RepairTarget")
	self:NetworkVar("Float", 0, "RepairStart")
	self:NetworkVar("Float", 1, "ResultAt")
	self:NetworkVar("Float", 2, "ReadyAt")  -- RESULT_WAIT: when the aimed obstacle becomes repairable
	self:NetworkVar("Int", 0, "Result")
	self:NetworkVar("Int", 1, "Repairs") -- obstacles already rebuilt with it
	self:NetworkVar("Bool", 0, "UsingKit")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	if SERVER and IsValid(self:GetRepairTarget()) then self:EndRepair(self.RESULT_RELEASED) end
	return true
end

function SWEP:Reload() end
function SWEP:PrimaryAttack() end -- everything happens in Think while the button is held
function SWEP:SecondaryAttack() end

-- Obstacle under the crosshair (escape/sh_breakables.lua)
function SWEP:AimedObstacle()
	return JailBreak:AimedObstacle(self:GetOwner(), self.Reach)
end

local function Repairable(ent)
	local list = JailBreak.EscapeConfig.repairable
	return not list or list[ent:GetNW2String("btype")] == true
end

if SERVER then
	function SWEP:EndRepair(result)
		self:SetRepairTarget(NULL)
		self:SetRepairStart(0)
		self:SetUsingKit(false)
		self:SetResult(result)
		self:SetResultAt(CurTime())
	end

	function SWEP:FinishRepair(ent)
		local owner = self:GetOwner()
		if not ent:Repair() then -- someone stands inside
			self:SetNextPrimaryFire(CurTime() + 1) -- or a held button starts again at once and hides the message
			return self:EndRepair(self.RESULT_BLOCKED)
		end
		local kit = self:GetUsingKit()
		if kit then JailBreak:SetRepairKits(owner, JailBreak:RepairKits(owner) - 1) end
		self:SendWeaponAnim(ACT_VM_HITCENTER)
		hook.Run("JailBreak:ObstacleRepaired", owner, ent, kit) -- quests, logs
		self:SetNextPrimaryFire(CurTime() + 0.8)
		self:SetRepairs(self:GetRepairs() + 1)
		-- A map where no machine sells it gives it at spawn: it never breaks there, he could not get another one
		if self:GetRepairs() < JailBreak:RepairObstacles(owner) or not JailBreak:GuardsCanBuy("wrench") then
			return self:EndRepair(kit and self.RESULT_KIT or self.RESULT_DONE)
		end
		-- Broken: the HUD plays the result first
		self:EndRepair(self.RESULT_BROKEN)
		owner:EmitSound("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", 60, 160)
		self.Broken = true
		timer.Simple(1.3, function()
			if IsValid(self) and IsValid(owner) and self:GetOwner() == owner then owner:StripWeapon(self:GetClass()) end
		end)
	end

	-- One swing + metal sound while working
	function SWEP:WorkSwing(ent)
		if CurTime() < (self.NextSwing or 0) then return end
		self.NextSwing = CurTime() + self.HitEvery
		self:SendWeaponAnim(ACT_VM_HITCENTER)
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
		ent:EmitSound(WORK_SOUNDS[math.random(#WORK_SOUNDS)], 70, math.random(95, 110))
	end
end

function SWEP:Think()
	if CLIENT or self.Broken then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local cfg = JailBreak.EscapeConfig
	local current = self:GetRepairTarget()

	if IsValid(current) then
		if not owner:KeyDown(IN_ATTACK) or self:AimedObstacle() ~= current then return self:EndRepair(self.RESULT_RELEASED) end
		if not current:GetNW2Bool("broken") then return self:EndRepair(self.RESULT_NONE) end -- repaired by someone else / new round
		self:WorkSwing(current)
		if CurTime() - self:GetRepairStart() >= JailBreak:RepairTime(owner) then self:FinishRepair(current) end
		return
	end

	if not owner:KeyDown(IN_ATTACK) or CurTime() < self:GetNextPrimaryFire() then return end
	if owner:Team() ~= TEAM_GUARD then return end
	local ent = self:AimedObstacle()
	if not ent or not ent:GetNW2Bool("broken") or not Repairable(ent) then return end

	local readyAt = (ent.BrokenAt or 0) + cfg.repairDelay
	local kit = false
	if CurTime() < readyAt then
		-- Repair kit bought at a vending machine: no waiting, the kit is used when the repair succeeds
		if not (JailBreak.RepairKits and JailBreak:RepairKits(owner) > 0) then
			self:SetReadyAt(readyAt)
			self:EndRepair(self.RESULT_WAIT)
			self:SetNextPrimaryFire(CurTime() + 0.5) -- no result spam while the button stays down
			return
		end
		kit = true
	end

	self:SetRepairTarget(ent)
	self:SetRepairStart(CurTime())
	self:SetUsingKit(kit)
	self:SetResult(self.RESULT_NONE)
	self.NextSwing = 0
end

