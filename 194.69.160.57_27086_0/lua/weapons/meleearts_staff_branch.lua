-- oink.industries
-- lua source: lua/weapons/meleearts_staff_branch.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Driftwood"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/vm_me_t9scythe.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=7 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=1 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=2 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=1 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_staff_branch"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.12
SWEP.DmgMin = 6
SWEP.DmgMax = 22
SWEP.Delay = 1.5
SWEP.TimeToHit = 0.2
SWEP.TimeToSound = 0.1
SWEP.Range = 75
SWEP.Punch1 = Angle(-5, 10, 0)
SWEP.Punch2 = Angle(-5, 0, -3)
SWEP.HitFX = "ma2_wack"
SWEP.HitFX2 = ""
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.2
SWEP.DmgMin2 = 6
SWEP.DmgMax2 = 18
SWEP.ThrowModel = "models/props_foliage/driftwood_02a.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 0.1
SWEP.ThrowForce = 1300
SWEP.FixedThrowAng = Angle(0,0,0)
SWEP.SpinAng = Vector(0,0,1500)

--HOLDTYPES
SWEP.AttackHoldType="knife"
SWEP.Attack2HoldType="melee2"
SWEP.ChargeHoldType="knife"
SWEP.IdleHoldType="melee2"
SWEP.BlockHoldType="slam"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound="WeaponFrag.Throw"
SWEP.ThrowSound="spearthrow.mp3"
SWEP.Hit1Sound="hitbat.mp3"
SWEP.Hit2Sound="hitbat2.mp3"
SWEP.Hit3Sound="hitbat3.mp3"

SWEP.Impact1Sound="physics/wood/wood_plank_impact_hard1.wav"
SWEP.Impact2Sound="physics/wood/wood_plank_impact_hard2.wav"

SWEP.ViewModelBoneMods = {
	["j_gun"] = { scale = Vector(0.057, 0.057, 0.057), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(0, 0, 0)
SWEP.StunAng = Vector(-17.561, -3.902, -19.512)

SWEP.ShovePos = Vector(-0.96, 0, 6.36)
SWEP.ShoveAng = Vector(-52.683, -38.049, 59.512)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(0, 0, 0)

SWEP.WhipPos = Vector(1.8, -4.39, -0.01)
SWEP.WhipAng = Vector(14.634, -68.293, 16.585)

SWEP.ThrowPos = Vector(-1.68, 0, 0.08)
SWEP.ThrowAng = Vector(33.171, -31.22, -85.854)

SWEP.FanPos = Vector(0.56, 0, 1.16)
SWEP.FanAng = Vector(0, -24.39, 30.244)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)


function SWEP:Deploy()
	local vm = self.Owner:GetViewModel()
	local anim_time = 0.5
	self:OnDeploy()

	vm:SendViewModelMatchingSequence( 2 )
	self:SetNextPrimaryFire( CurTime() + anim_time )
	self:SetNextSecondaryFire( CurTime() + anim_time )
    self.NextFireShove = CurTime() + anim_time 
    self.NextFireBlock = CurTime() + anim_time 

	self:ChangeHoldType( self.IdleHoldType )	
	return true
end

local combo = 0
function SWEP:AttackAnimation()
	combo = 0
	self.Weapon.TimeToSound = 0.1
	self.Weapon.TimeToHit = 0.2
	self.Weapon.AttackAnimRate = 1
	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( 8 )
end

local anim2=false
function SWEP:AttackAnimation2()
	combo = 0
	self.Weapon.TimeToSound = 0.2
	self.Weapon.TimeToHit = 0.35
	self.Weapon.AttackAnimRate = 1
	local vm = self.Owner:GetViewModel()

	if anim2 then
		vm:SendViewModelMatchingSequence( 6 )
	else
		vm:SendViewModelMatchingSequence( 5 )
	end
	anim2 = not anim2
end
function SWEP:AttackAnimation3()
	combo = 0
	self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
end
function SWEP:AttackAnimationCOMBO()
	self.Weapon.TimeToSound = 0.1
	self.Weapon.AttackAnimRate = 1.4
	self.Weapon.TimeToHit = 0.15
	local vm = self.Owner:GetViewModel()

	if combo == 0 then
		vm:SendViewModelMatchingSequence( 5 )
		combo = 1
	elseif combo == 1 then
		vm:SendViewModelMatchingSequence( 6 )
		combo = 2
	else
		self.Weapon.AttackAnimRate = 2
		vm:SendViewModelMatchingSequence( 3 )
		combo = 0
		self:Attack()
		self.Weapon.TimeToHit = 0.3
		self:SetNextPrimaryFire( self:GetNextPrimaryFire() + 1)
	end
end

SWEP.VElements = {
	["hammer"] = { type = "Model", model = "models/props_foliage/driftwood_02a.mdl", bone = "tag_weapon", rel = "", pos = Vector(3.639, 2.341, 11.517), angle = Angle(78.426, 5.942, -52.71), size = Vector(0.1, 0.1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["hammer"] = { type = "Model", model = "models/props_foliage/driftwood_02a.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.138, 1.813, -11.141), angle = Angle(85.666, -41.09, -34.399), size = Vector(0.1, 0.1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

