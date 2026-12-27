-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_handcuffs.lua
-- Handcuffs (guards). Left click on a prisoner or escaped up close: his tools are confiscated,
-- his weapons and resources stay on him (user 2026-12-26, police/sv_police.lua). Models: "Handcuffs SWEP" Workshop addon (3040801173).
-- They only work in the hands of a guard: the guards have the keys (user 2026-12-27). Dropping them changes nothing.
AddCSLuaFile()

SWEP.PrintName = "Menottes"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.JBLayFlat = true -- on the floor: JailBreak:PlaceFrozen (police/sv_police.lua)

SWEP.ViewModel = "models/chara/simplehandcuffs/v_handcuffs.mdl"
SWEP.WorldModel = "models/chara/simplehandcuffs/w_handcuffs.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- Cuffing takes time: hold left click on the target for JailBreak:CuffTime(guard) seconds, instant if he is tased.
-- Jailer class: instant on JailBreak:CuffStreak(guard) prisoners, one after the other, then ClassConfig.cuffRecharge seconds of wait.
-- These networked values feed the HUD bar (gamemode/hud/cl_hud.lua).
SWEP.RESULT_NONE, SWEP.RESULT_DONE, SWEP.RESULT_FAST, SWEP.RESULT_RELEASED, SWEP.RESULT_FAR, SWEP.RESULT_STREAK = 0, 1, 2, 3, 4, 5

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "CuffTarget")
	self:NetworkVar("Float", 0, "CuffStart")
	self:NetworkVar("Float", 1, "ResultAt")
	self:NetworkVar("Int", 0, "Result")
	self:NetworkVar("Int", 1, "Streak")     -- jailer: instant cuffs already used...
	self:NetworkVar("Float", 2, "StreakAt") -- ...and when the last one was
end

-- Unusable for whoever holds them: prisoner or escaped (shared: HUD, weapon selector, pickup message)
function SWEP:GetBroken()
	local owner = self:GetOwner()
	return IsValid(owner) and owner:IsPlayer() and owner:Team() ~= TEAM_GUARD
end

function SWEP:OnDrop()
	if IsValid(self:GetCuffTarget()) then self:EndCuff(self.RESULT_RELEASED) end
end

-- Jailer: instant cuffs left, how many he has, seconds before they all come back (shared: the HUD shows them)
function SWEP:StreakState(owner)
	local max = JailBreak:CuffStreak(owner)
	local wait = self:GetStreak() > 0 and math.max(0, self:GetStreakAt() + JailBreak.ClassConfig.cuffRecharge - CurTime()) or 0
	return wait > 0 and math.max(0, max - self:GetStreak()) or max, max, wait
end

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	if SERVER and IsValid(self:GetCuffTarget()) then self:EndCuff(self.RESULT_RELEASED) end
	return true
end

function SWEP:Reload() end

local FLOOR_REACH = 40 -- a tased player lies on the floor: he is further from the eyes of the guard

local function Target(self)
	local owner = self:GetOwner()
	local range = JailBreak.PoliceConfig.cuffRange
	local tr = util.TraceLine({
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * (range + FLOOR_REACH),
		filter = owner,
	})
	local ply = JailBreak:PlayerOf(tr.Entity)
	if not ply or not ply:Alive() then return end
	if ply == tr.Entity and tr.HitPos:Distance(tr.StartPos) > range then return end -- standing: normal reach
	return ply
end

local function CanBeCuffed(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:Alive()
		and (ply:Team() == TEAM_PRISONER or ply:Team() == TEAM_ESCAPED)
		and not JailBreak:StaffImmune(ply) -- server only, like every caller
end

local function IsStunned(ply)
	return CurTime() < ply:GetNW2Float("jb_stunned_until", 0)
end

-- Start / end are server side only; the client just reads the network vars
function SWEP:EndCuff(result)
	self:SetCuffTarget(NULL)
	self:SetCuffStart(0)
	self:SetResult(result)
	self:SetResultAt(CurTime())
end

function SWEP:FinishCuff(ply, result)
	local owner = self:GetOwner()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	local dropped = JailBreak:Disarm(ply, owner)
	JailBreak:Notify(owner, ply:Nick() .. (dropped > 1 and " : " .. dropped .. " outils confisqués" or dropped == 1 and " : 1 outil confisqué" or " n'avait pas d'outil"), NOTIFY_GENERIC)
	self:EndCuff(result)
	self.JBRelease = true -- one click, one prisoner: a button kept down would cuff him again
	self:SetNextPrimaryFire(CurTime() + (result == self.RESULT_STREAK and JailBreak.ClassConfig.cuffStreakGap or 1))
end

function SWEP:PrimaryAttack() end -- everything happens in Think while the button is held

function SWEP:Think()
	if CLIENT then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local cfg = JailBreak.PoliceConfig
	local current = self:GetCuffTarget()

	if IsValid(current) then
		if not owner:KeyDown(IN_ATTACK) then return self:EndCuff(self.RESULT_RELEASED) end
		if not CanBeCuffed(current) then return self:EndCuff(self.RESULT_FAR) end
		-- some slack on distance so a small aim drift does not cancel
		if owner:GetShootPos():Distance(current:WorldSpaceCenter()) > cfg.cuffRange + 30 then
			return self:EndCuff(self.RESULT_FAR)
		end
		if IsStunned(current) then return self:FinishCuff(current, self.RESULT_FAST) end
		if CurTime() - self:GetCuffStart() >= JailBreak:CuffTime(owner) then return self:FinishCuff(current, self.RESULT_DONE) end
		return
	end

	if not owner:KeyDown(IN_ATTACK) then self.JBRelease = nil return end
	if self.JBRelease or CurTime() < self:GetNextPrimaryFire() then return end
	if self:GetBroken() then
		self.JBRelease = true -- one message per click
		JailBreak:Notify(owner, "Seuls les gardiens ont les clés des menottes", NOTIFY_ERROR)
		return
	end
	local ply = Target(self)
	if not CanBeCuffed(ply) then return end
	if IsStunned(ply) then return self:FinishCuff(ply, self.RESULT_FAST) end
	local left, max = self:StreakState(owner)
	if left > 0 then
		self:SetStreak(max - left + 1)
		self:SetStreakAt(CurTime())
		return self:FinishCuff(ply, self.RESULT_STREAK)
	end
	self:SetCuffTarget(ply)
	self:SetCuffStart(CurTime())
	self:SetResult(self.RESULT_NONE)
end

function SWEP:SecondaryAttack() end

