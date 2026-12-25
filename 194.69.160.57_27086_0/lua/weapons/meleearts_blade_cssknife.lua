-- oink.industries
-- lua source: lua/weapons/meleearts_blade_cssknife.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Knife"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1
 


SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/cstrike/c_knife_t.mdl"
SWEP.WorldModel = "models/weapons/w_knife_t.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=1 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=3 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=4 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=2 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_blade_cssknife"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.3
SWEP.DmgMin = 10
SWEP.DmgMax = 30
SWEP.Delay = 0.35
SWEP.TimeToHit = 0.1
SWEP.AttackAnimRate = 1.2
SWEP.Range = 55
SWEP.Punch1 = Angle(0, 5, 0)
SWEP.Punch2 = Angle(0, -5, 5)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.5
SWEP.DmgMin2 = 12
SWEP.DmgMax2 = 50
SWEP.ThrowModel = "models/weapons/w_knife_t.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,0,0)
SWEP.SpinAng = Vector(0,1500,0)

--HOLDTYPES
SWEP.AttackHoldType="melee"
SWEP.Attack2HoldType="knife"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="knife"
SWEP.BlockHoldType="camera"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound={"knifeswing1.mp3", "knifeswing2.mp3"}
SWEP.ThrowSound="knifethrow.mp3"
SWEP.Hit1Sound="slash1.mp3"
SWEP.Hit2Sound="slash2.mp3"
SWEP.Hit3Sound="slash3.mp3"

SWEP.FollySound = ""

SWEP.Impact1Sound="bladebounce.mp3"
SWEP.Impact2Sound="bladebounce.mp3"

SWEP.ViewModelBoneMods = {}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(0,0,0)
SWEP.StunAng = Vector(-11.61, -3.415, 9.56)

SWEP.ShovePos = Vector(-1.951, -10.537, -3.708)
SWEP.ShoveAng = Vector(0, 47.805, -55.318)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(0, 0, 0)
SWEP.WhipAng = Vector(-11.256, -21.107, 35.879)

SWEP.ThrowPos = Vector(11.659, -2.412, 0)
SWEP.ThrowAng = Vector(4.925, -37.286, 43.618)

SWEP.FanPos = Vector(-0.801, -7.237, -0.76)
SWEP.FanAng = Vector(2.813, 14.774, -41.508)

SWEP.WallPos = Vector(-0.601, -11.056, -9.65)
SWEP.WallAng = Vector(42.915, 0, 0)

function SWEP:AttackAnimation()
	self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
end

function SWEP:AttackAnimation2()
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
function SWEP:AttackAnimation3()
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end


SWEP.VElements = {}
SWEP.WElements = {}

