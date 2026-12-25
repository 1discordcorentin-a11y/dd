-- oink.industries
-- lua source: lua/weapons/meleearts_spear_stick.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Sharp Stick"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1
 


SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_pitchfork.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=4 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=1 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=3 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=1 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_spear_stick"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.2
SWEP.DmgMin = 8
SWEP.DmgMax = 23
SWEP.Delay = .6
SWEP.TimeToHit = 0.2
SWEP.TimeToSound = 0.1
SWEP.AttackAnimRate = 1.5
SWEP.Range = 70
SWEP.Punch1 = Angle(-2, 0, 2)
SWEP.Punch2 = Angle(2, 0, 0)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.5
SWEP.DmgMin2 = 8
SWEP.DmgMax2 = 35
SWEP.ThrowModel = "models/props_debris/wood_chunk01c.mdl"
SWEP.ThrowMaterial = "models/props_docks/canal_docks01a"
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,90,-90)
SWEP.SpinAng = Vector(0,0,1500)

--HOLDTYPES
SWEP.AttackHoldType="slam"
SWEP.Attack2HoldType="slam"
SWEP.ChargeHoldType="shotgun"
SWEP.IdleHoldType="slam"
SWEP.BlockHoldType="fist"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound="WeaponFrag.Throw"
SWEP.ThrowSound="spearthrow.mp3"
SWEP.Hit1Sound="slash1.mp3"
SWEP.Hit2Sound="slash1.mp3"
SWEP.Hit3Sound="slash1.mp3"

SWEP.Impact1Sound="physics/wood/wood_plank_impact_hard1.wav"
SWEP.Impact2Sound="physics/wood/wood_plank_impact_hard2.wav"
SWEP.ViewModelBoneMods = {
	["tag_weapon"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}
SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(0, 0, 0)
SWEP.StunAng = Vector(-10.732, 0, 16.585)

SWEP.ShovePos = Vector(1.46, -5.366, -0.49)
SWEP.ShoveAng = Vector(-4.878, -55.61, 38.049)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(14.76, -12.195, -0.976)
SWEP.WhipAng = Vector(44.878, 75.122, 54.634)

SWEP.ThrowPos = Vector(0.98, -27.805, -0.98)
SWEP.ThrowAng = Vector(-86.829, 20.488, -69.268)

SWEP.FanPos = Vector(0, -3.902, 0)
SWEP.FanAng = Vector(10.732, -18.537, 37.073)

SWEP.WallPos = Vector(-0.601, -11.056, -9.65)
SWEP.WallAng = Vector(42.915, 0, 0)

function SWEP:AttackAnimation()
	self.AttackAnimRate = 0.8
	self.TimeToHit = 0.3
	self.TimeToSound = 0.15
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
function SWEP:AttackAnimation2()
	self.AttackAnimRate = 1.2
	self.TimeToHit = 0.2
	self.TimeToSound = 0.05
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
end

SWEP.VElements = {
	["spear"] = { type = "Model", model = "models/props_docks/channelmarker02b_chunk01d.mdl", bone = "tag_weapon", rel = "", pos = Vector(0, 0.6, 10), angle = Angle(0, 0, 0), size = Vector(0.25, 0.25, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "models/props_docks/canal_docks01a", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["spear"] = { type = "Model", model = "models/props_docks/channelmarker02b_chunk01d.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(15.951, -0.3, -4), angle = Angle(72.84, 1.901, -175.827), size = Vector(0.3, 0.3, 0.65), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "models/props_docks/canal_docks01a", skin = 0, bodygroup = {} }
}
