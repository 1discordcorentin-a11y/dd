-- oink.industries
-- lua source: lua/weapons/meleearts_blade_switchblade.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Switchblade"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_machete.mdl"
SWEP.WorldModel = "models/weapons/w_knife_t.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=1 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=2 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=3 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=1 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_blade_switchblade"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.4
SWEP.DmgMin = 7
SWEP.DmgMax = 20
SWEP.Delay = 0.3
SWEP.TimeToHit = 0.1
SWEP.AttackAnimRate = 1.2
SWEP.Range = 50
SWEP.Punch1 = Angle(0, 5, 0)
SWEP.Punch2 = Angle(0, -5, 5)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.2
SWEP.DmgMin2 = 4
SWEP.DmgMax2 = 15
SWEP.ThrowModel = "models/models/namje/wep/bw_wpn_dgr_switchblade.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200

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
SWEP.Hit2Sound="slash1.mp3"
SWEP.Hit3Sound="slash1.mp3"

SWEP.Impact1Sound="physics/metal/weapon_impact_hard1.wav"
SWEP.Impact2Sound="physics/metal/weapon_impact_hard2.wav"

SWEP.ViewModelBoneMods = {
	["j_gun"] = { scale = Vector(0.026, 0.026, 0.026), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(7.8, -2.927, -1.52)
SWEP.StunAng = Vector(11.707, -21.463, 36.098)

SWEP.ShovePos = Vector(-6.829, -0.488, 1.463)
SWEP.ShoveAng = Vector(0, 42.927, -29.268)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(0, 0, 0)

SWEP.WhipPos = Vector(-11.51, -6.829, -1.951)
SWEP.WhipAng = Vector(19.512, 40.976, -32.195)

SWEP.ThrowPos = Vector(4.878, -2.439, -3.415)
SWEP.ThrowAng = Vector(8.78, -40, 21.463)

SWEP.FanPos = Vector(-5.85, -6.829, -6.34)
SWEP.FanAng = Vector(25.366, 20.488, -27.317)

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
	["knife"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_dgr_switchblade.mdl", bone = "j_gun", rel = "", pos = Vector(0.3, -0.3, -1.5), angle = Angle(-2.264, -79.245, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["knife"] = { type = "Model", model = "models/models/namje/wep/bw_wpn_dgr_switchblade.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3, 1, 0.8), angle = Angle(6.792, -2.264, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
