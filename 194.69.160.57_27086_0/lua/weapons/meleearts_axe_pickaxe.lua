-- oink.industries
-- lua source: lua/weapons/meleearts_axe_pickaxe.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Pickaxe"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SubCategory = "Axes"
SWEP.SlotPos = 1

SWEP.Purpose = "ROCK AND STONE"

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_sledgehammer.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=2 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=4 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=1 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=2 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_axe_pickaxe"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.3
SWEP.DmgMin = 12
SWEP.DmgMax = 45
SWEP.Delay = 1
SWEP.TimeToHit = 0.3
SWEP.TimeToSound = 0.15
SWEP.AttackAnimRate = 1
SWEP.Range = 70
SWEP.Punch1 = Angle(-2, 0, 0)
SWEP.Punch2 = Angle(-15, 0, -2)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.15
SWEP.DmgMin2 = 12
SWEP.DmgMax2 = 28
SWEP.ThrowModel = "models/models/namje/wep/bw_wpn_shp_pickaxe.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,0,0)

--HOLDTYPES
SWEP.AttackHoldType="grenade"
SWEP.Attack2HoldType="melee2"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="melee2"
SWEP.BlockHoldType="slam"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound="WeaponFrag.Throw"
SWEP.ThrowSound="axethrow.mp3"
SWEP.Hit1Sound="slash2.mp3"
SWEP.Hit2Sound="slash1.mp3"
SWEP.Hit3Sound="slash1.mp3"

SWEP.Impact1Sound="physics/metal/metal_solid_impact_hard1.wav"
SWEP.Impact2Sound="physics/metal/metal_solid_impact_hard4.wav"

SWEP.ViewModelBoneMods = {
	["tag_weapon"] = { scale = Vector(0.026, 0.026, 0.026), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(0,0,0)
SWEP.StunAng = Vector(-20.403, -7.035, 3.517)

SWEP.ShovePos = Vector(0.56, 0, -1.6)
SWEP.ShoveAng = Vector(-4.878, -41.951, 40.976)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.ThrowPos = Vector(0, 0, 0)
SWEP.ThrowAng = Vector(0.976, -29.268, -28.293)

SWEP.WhipPos = Vector(0, 0, 0)
SWEP.WhipAng = Vector(0.976, -29.268, -28.293)

SWEP.FanPos = Vector(-0.91, -10.244, -6.03)
SWEP.FanAng = Vector(40.976, -23.415, 23.415)

SWEP.WallPos = Vector(-0.601, -11.056, -9.65)
SWEP.WallAng = Vector(42.915, 0, 0)

function SWEP:AttackAnimation()
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
anim2 = false
function SWEP:AttackAnimation2()
	if anim2 then  
		self.Punch1 = Angle(0, -8, 0)
		self.Weapon:SendWeaponAnim( ACT_VM_SWINGHARD )
		anim2 = not anim2
	else
		self.Punch1 = Angle(5, 5, 0)
		self.Weapon:SendWeaponAnim( ACT_VM_HITLEFT )
		anim2 = not anim2
	end
end
function SWEP:AttackAnimation3()
self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end
SWEP.VElements = {
	["hammer"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_shp_pickaxe.mdl", bone = "tag_weapon", rel = "", pos = Vector(0, 0.1, -6.031), angle = Angle(-2.264, 0, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["hammer"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_shp_pickaxe.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(2.8, 1.1, 2), angle = Angle(180, 0, 4.528), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
