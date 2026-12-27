-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_tool_base.lua
-- Base of the escape tools that break obstacles (crowbar, cutter, hammer).
-- Left click on the obstacle its tool is made for (JailBreak.Breakables[type].tool), up close.
-- Models: HL2 crowbar unless the tool sets its own (drawing and fallback in weapon_jb_model_base.lua).
-- SWEP.MaxUses = number of obstacles broken before the tool is destroyed (set in the tool's file).
-- The wear is an internal networked counter (Uses), not ammo: nothing shows in the HUD ammo box,
-- the weapon selector draws it as pips. A dropped tool keeps what it has left.
AddCSLuaFile()

SWEP.Base = "weapon_jb_model_base"
SWEP.PrintName = "Outil"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = false
SWEP.Slot = 0
SWEP.SlotPos = 3
SWEP.DrawAmmo = false

SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true
SWEP.HoldType = "melee"
-- Animations of the view model; a tool with its own view model sets SwingAnim (used for both)
SWEP.HitAnim = ACT_VM_HITCENTER
SWEP.MissAnim = ACT_VM_MISSCENTER

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Delay = 0.8
SWEP.Reach = 80
SWEP.MaxUses = 3

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Uses")
	self:NetworkVar("Int", 1, "Cap") -- uses it had when new: MaxUses, one more with the handyman class (classes/sv_classes.lua)
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then
		self:SetUses(self.MaxUses)
		self:SetCap(self.MaxUses)
	end
end

function SWEP:Reload() end
function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	self:SetNextPrimaryFire(CurTime() + self.Delay)

	owner:LagCompensation(true)
	local tr = util.TraceHull({
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * self.Reach,
		filter = owner,
		mins = Vector(-4, -4, -4),
		maxs = Vector(4, 4, 4),
	})
	owner:LagCompensation(false)

	owner:SetAnimation(PLAYER_ATTACK1)
	local swing = not self.JBViewMissing and self.SwingAnim -- not in the fallback crowbar
	self:SendWeaponAnim(swing or tr.Hit and self.HitAnim or self.MissAnim)
	if CLIENT or not tr.Hit then return end

	local ent = tr.Entity
	if not IsValid(ent) or ent:GetClass() ~= "jb_breakable" or ent:GetNW2Bool("broken") then return end

	local cfg = ent:Config()
	if cfg.tool ~= (self.JBToolClass or self:GetClass()) then -- copies (_2, _3) count as their tool
		-- wrong tool: say which one works (not more than every 2 s)
		if CurTime() > (self.NextHint or 0) then
			self.NextHint = CurTime() + 2
			local need = cfg.tool and weapons.Get(cfg.tool) and weapons.Get(cfg.tool).PrintName or "une bombe"
			JailBreak:Notify(owner, cfg.name .. " : il faut " .. need, NOTIFY_ERROR)
		end
		return
	end

	if ent:Hit(owner) then
		JailBreak:Notify(owner, cfg.name .. " cassé(e) !", NOTIFY_GENERIC)
		-- One use less per obstacle destroyed (not per hit); the tool is gone at 0
		self:SetUses(self:GetUses() - 1)
		if self:GetUses() <= 0 then
			owner:EmitSound("physics/metal/metal_box_break1.wav")
			JailBreak:Notify(owner, self.PrintName .. " est hors d'usage", NOTIFY_ERROR)
			owner:StripWeapon(self:GetClass())
		end
	end
end

