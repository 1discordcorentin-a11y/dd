-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_pickaxe.lua
-- Pickaxe: breaks rocks (jb_rock) for money. No damage to players. Mining feedback: gamemode/mining/cl_mining.lua.
-- Models from the "Pickaxe SWEP (DarkRP)" addon by Chean, in content/models/weapons and
-- content/materials/models/props_mining (textures reduced to 1024 to make the download lighter).
AddCSLuaFile()

if SERVER then
	resource.AddFile("models/weapons/v_mgs_pickaxe.mdl")
	resource.AddFile("models/weapons/w_mgs_pickaxe.mdl")
	resource.AddFile("materials/models/props_mining/pickaxe01.vmt")
end

SWEP.PrintName = "Pioche"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.Slot = 0
SWEP.SlotPos = 2
SWEP.DrawAmmo = false

SWEP.ViewModel = "models/weapons/v_mgs_pickaxe.mdl" -- old style view model: the arms are inside it
SWEP.WorldModel = "models/weapons/w_mgs_pickaxe.mdl"
SWEP.UseHands = false
SWEP.ViewModelFOV = 62

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local RANGE = 72
local DELAY = 0.8

function SWEP:Initialize()
	self:SetHoldType("melee")
end

function SWEP:Reload() end
-- The model comes from the HL2 crowbar and plays its hit sounds through animation events: mute them
function SWEP:FireAnimationEvent() return true end
function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	self:SetNextPrimaryFire(CurTime() + DELAY)

	owner:LagCompensation(true)
	local start = owner:GetShootPos()
	local tr = util.TraceHull({
		start = start,
		endpos = start + owner:GetAimVector() * RANGE,
		filter = owner,
		mins = Vector(-6, -6, -6),
		maxs = Vector(6, 6, 6),
		mask = MASK_SHOT_HULL,
	})
	owner:LagCompensation(false)

	owner:SetAnimation(PLAYER_ATTACK1)
	self:SendWeaponAnim(tr.Hit and ACT_VM_HITCENTER or ACT_VM_MISSCENTER)

	-- Swing in the air: whoosh (the rock hit sounds are played by JailBreak:MineRock)
	if not tr.Hit and IsFirstTimePredicted() then
		self:EmitSound("weapons/iceaxe/iceaxe_swing1.wav", 65, math.random(92, 108), 0.8)
	end

	-- Only rocks react; players and the rest take no damage
	if CLIENT or not tr.Hit then return end
	local ent = tr.Entity
	if IsValid(ent) and ent:GetClass() == "jb_rock" then
		JailBreak:MineRock(ent, owner, tr.HitPos, tr.HitNormal)
	end
end

