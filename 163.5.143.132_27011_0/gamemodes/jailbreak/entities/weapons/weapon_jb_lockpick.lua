-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_lockpick.lua
-- Lockpick: hold left click on a red door, up close, for a few seconds to open it.
-- Breaks after each door it opens (user rule 2026-12-15), after two for the lockpicker class (user 2026-12-26). Several lockpicks are separate weapons
-- (copies weapon_jb_lockpick_2/_3, 3 tools max, see loadout/sh_weapon_slots.lua).
-- Drawing and model fallback in weapon_jb_model_base.lua.
-- Progress is shown by the HUD tool bar, no chat notifications.
AddCSLuaFile()

SWEP.Base = "weapon_jb_model_base"
SWEP.PrintName = "Crochet"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 4
SWEP.DrawAmmo = false

-- Workshop 1187245172, models only: own view model with hands (SLAM animations)
SWEP.ViewModel = "models/weapons/c_crochet.mdl"
SWEP.WorldModel = "models/weapons/w_crochet.mdl"
-- Drawn by hand in third person: half of the mesh follows a "Weapon_bone" that some playermodels move elsewhere
SWEP.HandProp = {
	model = "models/weapons/w_crochet.mdl",
	pos = Vector(3.45, -0.59, -4.36), ang = Angle(6, 0.06, 8.73), scale = 1, -- the pose of the model itself
	world = true,
}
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

-- Networked pick state feeds the HUD bar (gamemode/hud/cl_hud.lua)
SWEP.RESULT_NONE, SWEP.RESULT_OPEN, SWEP.RESULT_BROKEN, SWEP.RESULT_RELEASED, SWEP.RESULT_WRONG = 0, 1, 2, 3, 4

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "PickDoor")
	self:NetworkVar("Float", 0, "PickStart")
	self:NetworkVar("Float", 1, "ResultAt")
	self:NetworkVar("Int", 0, "Result")
	self:NetworkVar("Int", 1, "Doors") -- already opened with it, whoever did: it stays with the lockpick when it changes hands
end

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

-- The view model has no ACT_VM_DRAW / ACT_VM_IDLE: this pose holds the lockpick
function SWEP:Deploy()
	if not self.JBViewMissing then self:SendWeaponAnim(ACT_SLAM_STICKWALL_IDLE) end
	return true
end

-- That view model was made turned a quarter to the side (its author's weapon turns it back the same way)
function SWEP:GetViewModelPosition(pos, ang)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if IsValid(vm) and vm:GetModel() == "models/weapons/c_crochet.mdl" then ang:RotateAroundAxis(ang:Up(), -90) end
	return pos, ang
end

function SWEP:Reload() end
function SWEP:SecondaryAttack() end

local function AimedDoor(owner)
	local tr = util.TraceLine({
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * REACH,
		filter = owner,
	})
	local door = tr.Entity
	if IsValid(door) and door.JBDoor then door = door.JBDoor end -- second leaf of a double door
	if IsValid(door) and door.ForceOpen then return door end
end

-- Server side only; the client just reads the network vars
function SWEP:EndPick(result)
	local door, owner = self:GetPickDoor(), self:GetOwner()
	if result == self.RESULT_RELEASED and IsValid(door) and IsValid(owner) then -- logs
		local why = not owner:Alive() and "Mort" or not owner:KeyDown(IN_ATTACK) and "Clic relâché" or door.open and "Porte déjà ouverte"
			or self.JBSwitching and "Arme changée" or "Porte quittée des yeux"
		hook.Run("JailBreak:LockpickFailed", owner, door, why, CurTime() - self:GetPickStart())
	end
	self:SetPickDoor(NULL)
	self:SetPickStart(0)
	self:SetResult(result)
	self:SetResultAt(CurTime())
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.2)
	if CLIENT or self.Broken or IsValid(self:GetPickDoor()) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local door = AimedDoor(owner)
	if not door or door.open then return end
	if not JailBreak:CanLockpickOpen(door.type) then
		if CurTime() > (self.NextHint or 0) then
			self.NextHint = CurTime() + 2
			self:EndPick(self.RESULT_WRONG)
			hook.Run("JailBreak:LockpickFailed", owner, door, "Mauvaise porte", 0) -- logs
		end
		return
	end
	self:SetPickDoor(door)
	self:SetPickStart(CurTime())
	self:SetResult(self.RESULT_NONE)
	self.NextClick = 0
end

function SWEP:Think()
	if CLIENT then return end
	local door = self:GetPickDoor()
	if not IsValid(door) then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:Alive() or not owner:KeyDown(IN_ATTACK) or AimedDoor(owner) ~= door or door.open then
		self:EndPick(self.RESULT_RELEASED)
		return
	end
	if CurTime() >= self.NextClick then
		self.NextClick = CurTime() + 0.5
		owner:EmitSound("weapons/357/357_reload" .. math.random(1, 4) .. ".wav", 55, 140)
	end
	if CurTime() - self:GetPickStart() >= JailBreak:LockpickTime(owner) then
		door:ForceOpen()
		hook.Run("JailBreak:DoorPicked", owner, door) -- quests
		owner:EmitSound("doors/door_latch3.wav")
		self:SetDoors(self:GetDoors() + 1)
		if self:GetDoors() < JailBreak:LockpickDoors(owner) then return self:EndPick(self.RESULT_OPEN) end
		-- Broken: the HUD plays the result first
		self:EndPick(self.RESULT_BROKEN)
		owner:EmitSound("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", 60, 160)
		self.Broken = true
		local class = self:GetClass()
		timer.Simple(1.3, function()
			if IsValid(owner) and owner:HasWeapon(class) and owner:GetWeapon(class) == self then owner:StripWeapon(class) end
		end)
	end
end

function SWEP:Holster()
	self.JBSwitching = true
	if SERVER and IsValid(self:GetPickDoor()) then self:EndPick(self.RESULT_RELEASED) end
	self.JBSwitching = nil
	self:ClearToolModel()
	return true
end

