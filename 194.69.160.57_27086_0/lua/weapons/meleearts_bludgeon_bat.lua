-- oink.industries
-- lua source: lua/weapons/meleearts_bludgeon_bat.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Bat"
SWEP.Author = "namje"
SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1
 
SWEP.Purpose = "The switch is OFF"

SWEP.ViewModelFOV = 75
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_bat.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=3 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=2 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=4 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=3 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_bludgeon_bat"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.4
SWEP.DmgMin = 15
SWEP.DmgMax = 35
SWEP.Delay = 0.5
SWEP.TimeToHit = 0.2
SWEP.AttackAnimRate = 0.8
SWEP.Range = 65
SWEP.Punch1 = Angle(-2, 0, 0)
SWEP.Punch2 = Angle(5, 0, -2)
SWEP.HitFX = ""
SWEP.HitFX2 = "ma2_wack"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.2
SWEP.DmgMin2 = 6
SWEP.DmgMax2 = 18
SWEP.ThrowModel = "models/models/namje/wep/bw_wpn_clb_baseball.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1100

--HOLDTYPES
SWEP.AttackHoldType="grenade"
SWEP.Attack2HoldType="melee2"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="melee2"
SWEP.BlockHoldType="physgun"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound="WeaponFrag.Throw"
SWEP.ThrowSound="axethrow.mp3"
SWEP.Hit1Sound="hitbat.mp3"
SWEP.Hit2Sound="hitbat2.mp3"
SWEP.Hit3Sound="hitbat3.mp3"

SWEP.Impact1Sound="physics/wood/wood_plank_impact_hard1.wav"
SWEP.Impact2Sound="physics/wood/wood_plank_impact_hard2.wav"
SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_Spine4"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, -3), angle = Angle(0, 0, 0) },
	["tag_weapon"] = { scale = Vector(0.088, 0.088, 0.088), pos = Vector(0, 0, -3), angle = Angle(0, 0, 0) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(0,0,0)
SWEP.StunAng = Vector(-62.439, 5.854, -7.805)

SWEP.ShovePos = Vector(-3.902, -1.463, 0)
SWEP.ShoveAng = Vector(-11.707, 37.073, -40)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.ThrowPos = Vector(-2.927, -11.22, 3.86)
SWEP.ThrowAng = Vector(62.439, -6.829, -7.805)

SWEP.WhipPos = Vector(0, -6.341, 0)
SWEP.WhipAng = Vector(28.293, -13.659, 7.805)

SWEP.FanPos = Vector(-2.73, -3.415, -0.77)
SWEP.FanAng = Vector(0, 41.951, 32.195)

SWEP.WallPos = Vector(-0.601, -11.056, -9.65)
SWEP.WallAng = Vector(42.915, 0, 0)

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 1.6
	self.Punch1 = Angle(-20, 10, 0)
	self.TimeToHit = 0.2
	self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
end
anim2 = false
function SWEP:AttackAnimation2()
	self.TimeToHit = 0.2
	self.Weapon.AttackAnimRate = 1.4
	if anim2 then  
		self.Punch1 = Angle(0, -15, 0)
		self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
	else
		self.Punch1 = Angle(5, 10, 0)
		self.Weapon:SendWeaponAnim( ACT_VM_HITLEFT )
	end
	anim2 = not anim2
end
function SWEP:AttackAnimation3()
self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end
SWEP.VElements = {
	["bat"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_clb_baseball.mdl", bone = "tag_weapon", rel = "", pos = Vector(0, 0, -12), angle = Angle(2.264, -95.094, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["bat"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_clb_baseball.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.528, 1.168, 2.329), angle = Angle(175.765, 0, 4.528), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
