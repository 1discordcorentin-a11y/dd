-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_medkit.lua
-- Medkit of the medic classes, prisoner and guard (user 2026-12-26), given at each spawn (classes/sv_medic.lua).
-- Left click: heals the hurt teammate in front, over 5 seconds, then recharges for ClassConfig.medkitWait seconds.
-- Cannot heal its owner, be thrown, given or taken from him: painkillers do the first, JBKeep prevents the others.
AddCSLuaFile()

SWEP.PrintName = "Trousse de soin"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = false
SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.JBKeep = true -- never dropped: G key, death, handcuffs (loadout/sh_weapon_drop.lua)

SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.WorldModel = "models/weapons/w_medkit.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ReadyAt") -- read by the hint under the crosshair (loadout/cl_weapon_drop.lua)
end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:Equip(owner)
	self:SetReadyAt(JailBreak:MedkitReadyAt(owner))
end

function SWEP:OnDrop() self:Remove() end
function SWEP:Reload() end
function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if CLIENT then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or not JailBreak:IsMedic(owner) then return end

	local left = self:GetReadyAt() - CurTime()
	if left > 0 then
		owner:EmitSound("items/medshotno1.wav")
		return JailBreak:Notify(owner, "Trousse prête dans " .. math.ceil(left) .. " s", NOTIFY_ERROR)
	end
	local target = JailBreak:MedicTarget(owner)
	if not target then return JailBreak:Notify(owner, "Vise un allié blessé, tout près de toi", NOTIFY_ERROR) end
	if target.JBHealing then
		owner:EmitSound("items/medshotno1.wav")
		return JailBreak:Notify(owner, target:Nick() .. " est déjà en train d'être soigné", NOTIFY_ERROR)
	end
	self:SetReadyAt(JailBreak:MedkitUsed(owner))
	owner:SetAnimation(PLAYER_ATTACK1)
	target:EmitSound("items/smallmedkit1.wav")
	JailBreak:HealOverTime(owner, target, JailBreak:MedicHeal(owner), self.PrintName)
	JailBreak:Notify(target, owner:Nick() .. " te soigne", NOTIFY_GENERIC)
end

