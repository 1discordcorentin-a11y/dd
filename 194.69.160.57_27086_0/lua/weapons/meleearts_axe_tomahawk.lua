-- oink.industries
-- lua source: lua/weapons/meleearts_axe_tomahawk.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Tomahawk"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SubCategory = "Axes"
SWEP.SlotPos = 1
 


SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_machete.mdl"
SWEP.WorldModel = "models/weapons/w_stunbaton.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=2 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=2 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=5 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=3 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_axe_tomahawk"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.2
SWEP.DmgMin = 8
SWEP.DmgMax = 22
SWEP.Delay = 0.28
SWEP.TimeToHit = 0.1
SWEP.AttackAnimRate = 0.8
SWEP.Range = 50
SWEP.Punch1 = Angle(-2, 0, 0)
SWEP.Punch2 = Angle(5, 0, -2)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.5
SWEP.DmgMin2 = 25
SWEP.DmgMax2 = 60
SWEP.ThrowModel = "models/models/namje/wep/w_tomahawk_thrown.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,0,90)
SWEP.SpinAng = Vector(0,0,-1500)

--HOLDTYPES
SWEP.AttackHoldType="grenade"
SWEP.Attack2HoldType="knife"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="knife"
SWEP.BlockHoldType="slam"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound={"bladeswing1.mp3", "bladeswing2.mp3", "bladeswing3.mp3"}
SWEP.ThrowSound="axethrow.mp3"
SWEP.Hit1Sound="slash1.mp3"
SWEP.Hit2Sound="slash2.mp3"
SWEP.Hit3Sound="slash1.mp3"

SWEP.Impact1Sound="physics/metal/metal_solid_impact_hard1.wav"
SWEP.Impact2Sound="physics/metal/metal_solid_impact_hard4.wav"

SWEP.ViewModelBoneMods = {
	["j_gun"] = { scale = Vector(0.026, 0.026, 0.026), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(3.46, -4.39, 2.32)
SWEP.StunAng = Vector(-11.707, -32.195, 18.537)

SWEP.ThrowPos = Vector(3.902, -5.854, -1.463)
SWEP.ThrowAng = Vector(2.927, -54.634, 23.415)


SWEP.ShovePos = Vector(-8.78, -1.951, 0)
SWEP.ShoveAng = Vector(-1.951, 48.78, -43.902)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(-11.51, -6.829, -1.951)
SWEP.WhipAng = Vector(19.512, 40.976, -32.195)

SWEP.FanPos = Vector(9.76, -6.341, -0.49)
SWEP.FanAng = Vector(5.854, -47.805, 50.732)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 1
	self.Weapon:SendWeaponAnim( ACT_VM_SWINGHARD )
end
function SWEP:AttackAnimation2()
	self.Weapon.AttackAnimRate = 1.4
	local die2 = math.random(1, 2)
	if die2 == 1 then
		self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	else
		self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
	end
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end

SWEP.VElements = {
	["knife"] = { type = "Model", model = "models/models/namje/wep/w_tomahawk_thrown.mdl", bone = "j_gun", rel = "", pos = Vector(0.5, 0, 1), angle = Angle(9.057, -88.302, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["knife"] = { type = "Model", model = "models/models/namje/wep/w_tomahawk_thrown.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(2, 0, -1), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
