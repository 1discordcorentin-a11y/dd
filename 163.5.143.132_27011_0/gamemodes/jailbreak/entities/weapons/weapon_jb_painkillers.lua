-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_painkillers.lua
-- Painkillers bought at the vending machine, by packs of 5. The clip is the number of doses.
-- Left click: one dose, +50 HP spread over 5 seconds. One dose at a time. The weapon goes away at 0.
-- Right click, medic classes only (gamemode/classes: "medecin" for prisoners, "secouriste" for guards): the dose goes to the teammate in front,
-- fewer HP than for himself below class level 10.
AddCSLuaFile()

SWEP.PrintName = "Antidouleurs"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.Slot = 4
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.JBCountOnly = true -- HUD shows the dose count alone

-- Placeholder models (GMod medkit) until real ones exist
SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.WorldModel = "models/weapons/w_medkit.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = 10
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local HEAL_TOTAL = 50
local HEAL_TIME = 5

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:Reload() end

-- Uses one dose on target (the owner himself or a teammate)
function SWEP:Heal(target)
	local owner = self:GetOwner()
	if target.JBHealing or target:Health() >= target:GetMaxHealth() then
		owner:EmitSound("items/medshotno1.wav")
		return false
	end

	self:SetClip1(self:Clip1() - 1)
	target:EmitSound("items/smallmedkit1.wav")

	-- Heal a bit every tick; stops on death or when full (classes/sv_medic.lua)
	local total = target ~= owner and JailBreak:MedicHeal(owner) or HEAL_TOTAL
	JailBreak:HealOverTime(owner, target, total, self.PrintName)

	if self:Clip1() <= 0 then owner:StripWeapon(self:GetClass()) end
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or self:Clip1() <= 0 then return end
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if CLIENT then return end
	if self:Heal(owner) and IsValid(self) then self:SetNextPrimaryFire(CurTime() + HEAL_TIME) end
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or self:Clip1() <= 0 then return end
	self:SetNextSecondaryFire(CurTime() + 0.5)
	if CLIENT then return end
	if not JailBreak:IsMedic(owner) then
		local guard = owner:Team() == TEAM_GUARD
		JailBreak:Notify(owner, guard and "Seul un secouriste peut soigner un autre gardien" or "Seul un médecin peut soigner un autre détenu", NOTIFY_ERROR)
		return
	end
	local target = JailBreak:MedicTarget(owner)
	if not target then return end
	if self:Heal(target) then
		JailBreak:Notify(target, owner:Nick() .. " te soigne", NOTIFY_GENERIC)
	end
end

