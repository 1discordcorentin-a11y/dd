-- oink.industries
-- lua source: addons/kvn_bucheron/lua/weapons/fw_tool_base/shared.lua







local FW = ForestWorks

SWEP.PrintName = FW.L("wep_base")
SWEP.Category = FW.L("category")
SWEP.Author = "ForestWorks"

SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.DisableDuplicator = true

SWEP.Slot = 0
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 1


SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = FW.Config.ViewModels.World
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.HoldKind = "melee2"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.IsForestWorksTool = true
SWEP.ToolKey = "Axe"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "CycleStart")
	self:NetworkVar("Float", 1, "ZoneCenter")
	self:NetworkVar("Float", 2, "Heat")
	self:NetworkVar("Float", 3, "HeatTime")
	self:NetworkVar("Float", 4, "RunUntil")
	self:NetworkVar("Float", 5, "ResultTime")
	self:NetworkVar("Float", 6, "SwingAt")
	self:NetworkVar("Bool", 0, "Overheated")
	self:NetworkVar("Bool", 1, "Unusable")
	self:NetworkVar("Bool", 2, "ResultCritical")
	self:NetworkVar("Int", 0, "Tier")
	self:NetworkVar("Int", 1, "LastSide")
	self:NetworkVar("Bool", 3, "EngineOn")
	self:NetworkVar("Float", 7, "PullAt")
	self:NetworkVar("Float", 8, "CutAt")
	self:NetworkVar("Int", 2, "Pulls")
	self:NetworkVar("Float", 9, "SwingDelay")
	self:NetworkVar("Int", 4, "SwingKind")
	self:NetworkVar("Int", 3, "Streak")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldKind)

	if SERVER then self:NewCycle() end
end

function SWEP:ToolConfig()
	return FW.Config.Tools[self.ToolKey]
end

function SWEP:Profile()
	if CLIENT then return FW.Local end

	return FW.Data.Get(self:GetOwner())
end

function SWEP:CurrentHeat()
	local cool = self:ToolConfig().CoolPerSecond
	if not cool then return 0 end

	return math.max(0, self:GetHeat() - math.max(0, CurTime() - self:GetHeatTime()) * cool)
end

function SWEP:AttackDelay()
	local profile = self:Profile()
	local speed = 0

	if profile then
		speed = FW.SkillValue(profile, "cutting") + FW.ToolBonus(profile, self.ToolKey == "Chainsaw" and "saw" or "axe", "speed")
	end

	return self:ToolConfig().Cooldown * math.max(0.5, 1 - speed)
end



function SWEP:NextKind(owner, side)
	local start = owner:GetShootPos()
	local tr = util.TraceLine({
		start = start, endpos = start + owner:GetAimVector() * FW.Config.Harvest.HitRange,
		filter = FW.CutFilter(owner), mask = MASK_SHOT_HULL,
	})

	if IsValid(tr.Entity) and tr.Entity:GetClass() == "fw_fallen_tree" or owner:EyeAngles().p > 38 then return 3 end
	if side == 2 then return 2 end

	return self:GetSwingKind() == 1 and 4 or 1
end

function SWEP:CanSwing()
	return true
end





function SWEP:Strike(side)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local wait = self:AttackDelay()
	local delay = CurTime() + wait
	self:SetNextPrimaryFire(delay)
	self:SetNextSecondaryFire(delay)

	if FW.IsCarrying(owner) or FW.IsPlanting(owner) then return end

	if not self:CanSwing() then
		if SERVER then self:ExplainRefusal(owner) end

		return
	end

	self.FWSide = side
	self:SetSwingKind(self:NextKind(owner, side))
	self:SetSwingDelay(wait)
	self:SetSwingAt(CurTime())

	if CLIENT then return end


	local impact = wait * math.Clamp(FW.Config.Chopping.ImpactAt or 0, 0, 0.9)

	if impact <= 0 then
		SuppressHostEvents(NULL)
		self:OnSwing(owner)

		return self:Land(owner, side)
	end

	self.FWImpactAt, self.FWImpactSide, self.FWImpactOwner = CurTime() + impact, side, owner

	timer.Simple(impact * 0.42, function()
		if IsValid(self) and IsValid(owner) and self.FWImpactAt then self:OnSwing(owner) end
	end)
end


function SWEP:Land(owner, side)

	SuppressHostEvents(NULL)

	local hit, critical = FW.Harvest.Swing(owner, self, side)

	if IsValid(self) and hit then
		self:SetResultCritical(critical == true)
		self:SetResultTime(CurTime())
		self:OnHit(owner, critical)
	end
end

function SWEP:PrimaryAttack()
	self:Strike(1)
end

function SWEP:SecondaryAttack()
	self:Strike(2)
end
function SWEP:Reload()
end

function SWEP:Deploy()
	if SERVER then
		self:NewCycle()
		self:DeployServer()
	end

	return true
end

function SWEP:ShouldDropOnDie()
	return false
end

