-- oink.industries
-- lua source: lua/weapons/zck_snowballswep.lua
AddCSLuaFile()

SWEP.PrintName = "Snowball"
SWEP.Author = "Zerochain"
SWEP.Instructions = "Left click: throw snowball. Right click: pick up snow."
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Category = "Zeros Snowball Swep"
SWEP.Spawnable = true
SWEP.AdminSpawnable = false
SWEP.Base = "weapon_base"

SWEP.ViewModelFOV = 45
SWEP.ViewModel = "models/zerochain/props_christmas/snowballswep/zck_c_snowballswep.mdl"
SWEP.WorldModel = "models/zerochain/props_christmas/snowballswep/zck_w_snowballswep.mdl"
SWEP.UseHands = true
SWEP.HoldType = "grenade"

SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = true
SWEP.FiresUnderwater = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.DisableDuplicator = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Primary.Delay = 1

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Delay = 0.4

local MAT_SNOW = 74
local maxAmmo = GetConVar("zck_snowball_maxammo"):GetInt()
cvars.AddChangeCallback("zck_snowball_maxammo", function(_, _, new)
	maxAmmo = math.floor(tonumber(new) or maxAmmo)
end)

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "SnowballCount")

	if SERVER then
		self:SetSnowballCount(30)
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
end

function SWEP:Holster()
	if CLIENT then
		self:SendWeaponAnim(ACT_VM_HOLSTER)
	end

	return true
end

-- Returns true if the owner is aiming at snow close enough to scoop it up
function SWEP:IsAimingAtSnow(tr)
	return tr.Hit and tr.HitWorld and tr.MatType == MAT_SNOW and self:GetOwner():GetPos():Distance(tr.HitPos) < 300
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	local count = self:GetSnowballCount()

	if count <= 0 then
		self:EmitSound("common/wpn_denyselect.wav")
		self:SetNextPrimaryFire(CurTime() + 0.3)
		return
	end

	if CLIENT then
		self:SendWeaponAnim(ACT_VM_THROW)
		owner:SetAnimation(PLAYER_ATTACK1)
		timer.Simple(0.5, function()
			if IsValid(self) then self:SendWeaponAnim(ACT_VM_DRAW) end
		end)
		return
	end

	self:SendWeaponAnim(ACT_VM_THROW)
	owner:SetAnimation(PLAYER_ATTACK1)

	local ent = ents.Create("zck_snowball")
	if not IsValid(ent) then return end
	ent:SetPos(owner:EyePos() + owner:GetAimVector() * 25)
	ent:SetAngles(owner:EyeAngles())
	ent:SetOwner(owner)
	ent:Spawn()

	local phys = ent:GetPhysicsObject()
	if not IsValid(phys) then
		ent:Remove()
		return
	end

	phys:ApplyForceCenter(owner:GetAimVector() * phys:GetMass() * 2000 + VectorRand() * 10)
	cleanup.Add(owner, "snowball", ent)

	timer.Simple(0.5, function()
		if IsValid(self) then self:SendWeaponAnim(ACT_VM_DRAW) end
	end)

	self:SetSnowballCount(count - 1)
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
	owner:SetAnimation(PLAYER_ATTACK1)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)

	local tr = owner:GetEyeTrace()
	local count = self:GetSnowballCount()
	if count >= maxAmmo then return end

	if CLIENT then
		if self:IsAimingAtSnow(tr) then
			owner:EmitSound("zck_snowball_pickup")
			ParticleEffect("zck_snowball_pickup", tr.HitPos, angle_zero, NULL)
		end
		return
	end

	if self:IsAimingAtSnow(tr) then
		self:SetSnowballCount(count + 1)
	elseif IsValid(tr.Entity) and tr.Entity:GetClass() == "zck_snowballcrate" and owner:GetPos():Distance(tr.HitPos) < 100 then
		self:SetSnowballCount(math.min(count + 5, maxAmmo))
		tr.Entity:TakeSnowBall()
	end
end

if SERVER then
	function SWEP:Equip()
		self:SendWeaponAnim(ACT_VM_DRAW)
		self:GetOwner():SetAnimation(PLAYER_IDLE)
	end

	function SWEP:ShouldDropOnDie()
		return false
	end
else
	local snowball_icon = Material("materials/zerochain/zck/ui/zck_snowball.png", "smooth")
	local iconColor = Color(255, 255, 255)
	local textColor = Color(0, 0, 0, 125)

	function SWEP:DrawHUD()
		local wMod, hMod = ScrW() / 1920, ScrH() / 1080

		surface.SetDrawColor(iconColor)
		surface.SetMaterial(snowball_icon)
		surface.DrawTexturedRect(850 * wMod, 880 * hMod, 200 * wMod, 200 * hMod)

		draw.DrawText(self:GetSnowballCount(), "zck_font01", 950 * wMod, 910 * hMod, textColor, TEXT_ALIGN_CENTER)
	end
end

