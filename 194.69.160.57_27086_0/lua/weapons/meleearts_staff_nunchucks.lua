-- oink.industries
-- lua source: lua/weapons/meleearts_staff_nunchucks.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Nunchucks"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1
 


SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_nunchucks.mdl"
SWEP.WorldModel = "models/models/namje/wep/w_nunchucks.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true 
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=7 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=1 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=4 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=2 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_staff_nunchucks"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.05
SWEP.DmgMin = 6
SWEP.DmgMax = 18
SWEP.Delay = 1.2
SWEP.TimeToHit = 0.1
SWEP.Range = 75
SWEP.Punch1 = Angle(-5, 10, 0)
SWEP.Punch2 = Angle(-5, 0, -3)
SWEP.HitFX = "ma2_wack"
SWEP.HitFX2 = ""
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.2
SWEP.DmgMin2 = 2
SWEP.DmgMax2 = 10
SWEP.ThrowModel = "models/models/namje/wep/w_nunchucks.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1300
SWEP.FixedThrowAng = Angle(90,0,0)
SWEP.SpinAng = Vector(0,900,0)

--HOLDTYPES
SWEP.AttackHoldType="melee"
SWEP.Attack2HoldType="knife"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="knife"
SWEP.BlockHoldType="camera"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound="weapons/iceaxe/iceaxe_swing1.wav"
SWEP.ThrowSound="spearthrow.mp3"
SWEP.Hit1Sound="physics/body/body_medium_impact_hard1.wav"
SWEP.Hit2Sound="physics/body/body_medium_impact_hard2.wav"
SWEP.Hit3Sound="physics/body/body_medium_impact_hard3.wav"

SWEP.Impact1Sound="physics/metal/metal_box_impact_soft3.wav"
SWEP.Impact2Sound="physics/metal/metal_box_impact_soft3.wav"

SWEP.ViewModelBoneMods = {
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(-10.851, -2.814, 5.429)
SWEP.StunAng = Vector(-21.81, 4.925, -70)

SWEP.ShovePos = Vector(-10.851, -2.814, 5.429)
SWEP.ShoveAng = Vector(-1.407, 4.925, -70)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(0, 0, 0)

SWEP.WhipPos = Vector(0, -2.613, 3.015)
SWEP.WhipAng = Vector(-24.623, 5.627, -16.885)

SWEP.ThrowPos = Vector(2.21, -10.252, -3.016)
SWEP.ThrowAng = Vector(35.175, -29.549, 0)

SWEP.FanPos = Vector(5.03, -9.046, 0)
SWEP.FanAng = Vector(22.513, 60.502, 8.442)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 1.5
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end
function SWEP:AttackAnimation2()
	self.Weapon.AttackAnimRate = 1.5
	self.Punch1 = Angle(-2, 0, 2)
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER2 )
end
function SWEP:AttackAnimationCOMBO()
	self.Weapon.AttackAnimRate = 1.8
	self.Weapon:SendWeaponAnim( ACT_VM_MISSCENTER )
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
end
function SWEP:AtkExtra()
	self.Owner:EmitSound("physics/metal/metal_box_impact_soft3.wav")
end


SWEP.VElements = {
}
SWEP.WElements = {
}

