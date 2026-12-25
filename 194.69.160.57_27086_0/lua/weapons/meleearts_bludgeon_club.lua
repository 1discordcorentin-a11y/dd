-- oink.industries
-- lua source: lua/weapons/meleearts_bludgeon_club.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Golf Club"

SWEP.Purpose = "A man chooses. A slave obeys"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_crovel.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"

SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=3 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=4 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=2 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=2 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_bludgeon_club"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.3
SWEP.DmgMin = 13
SWEP.DmgMax = 38
SWEP.Delay = 0.6
SWEP.TimeToHit = 0.2
SWEP.TimeToSound = 0.12
SWEP.AttackAnimRate = 0.8
SWEP.Range = 75
SWEP.Punch1 = Angle(-2, 0, 0)
SWEP.Punch2 = Angle(5, 0, -2)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.3
SWEP.DmgMin2 = 8
SWEP.DmgMax2 = 25
SWEP.ThrowModel = "models/models/namje/wep/bw_wpn_clb_golf.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200

--HOLDTYPES
SWEP.AttackHoldType="grenade"
SWEP.Attack2HoldType="melee2"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="melee2"
SWEP.BlockHoldType="slam"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"
--SOUNDS
SWEP.SwingSound="weapons/iceaxe/iceaxe_swing1.wav"
SWEP.ThrowSound="axethrow.mp3"
SWEP.Hit1Sound="ambient/machines/slicer3.wav"
SWEP.Hit2Sound="ambient/machines/slicer3.wav"
SWEP.Hit3Sound="ambient/machines/slicer2.wav"

SWEP.Impact1Sound="physics/metal/metal_solid_impact_hard1.wav"
SWEP.Impact2Sound="physics/metal/metal_solid_impact_hard4.wav"

SWEP.ViewModelBoneMods = {
	["RW_Weapon"] = { scale = Vector(0.026, 0.026, 0.026), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["RightHandIndex1_1stP"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -20.377, 0) },
	["RightHandMiddle1_1stP"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -9.057, 0) },
	["RightHandPinky1_1stP"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -27.17, -2.264) },
	["RightHandRing1_1stP"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -15.849, 0) },
	["RightHandThumb1_1stP"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(9.057, -11.321, -4.528) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(0,0,0)
SWEP.StunAng = Vector(-26.341, -8.78, -17.561)

SWEP.ThrowPos = Vector(0.976, -3.415, 3.415)
SWEP.ThrowAng = Vector(53.659, 4.878, -16.585)

SWEP.ShovePos = Vector(-8.78, -1.951, 0)
SWEP.ShoveAng = Vector(-1.951, 48.78, -43.902)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(5.6, 0, -2.16)
SWEP.WhipAng = Vector(31.22, -12.683, -9.756)

SWEP.FanPos = Vector(5.1, -0.488, 2.6)
SWEP.FanAng = Vector(27.317, -6.829, 23.415)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:AttackAnimation()
	self.TimeToHit = 0.25
	self.Weapon.AttackAnimRate = 2
	self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
end
anim2 = false
function SWEP:AttackAnimation2()
	self.TimeToHit = 0.2
	self.Weapon.AttackAnimRate = 1.3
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
	["bat"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_clb_golf.mdl", bone = "RW_Weapon", rel = "", pos = Vector(0, 0, -15), angle = Angle(0, -95.094, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["bat"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_clb_golf.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.528, 1.168, 2.329), angle = Angle(180, 88.302, 4.528), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
