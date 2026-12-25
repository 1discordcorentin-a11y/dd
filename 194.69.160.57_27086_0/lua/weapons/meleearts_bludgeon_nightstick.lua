-- oink.industries
-- lua source: lua/weapons/meleearts_bludgeon_nightstick.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Baton"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_machete.mdl"
SWEP.WorldModel = "models/weapons/w_stunbaton.mdl"

SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=3 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=1 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=5 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=2 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_bludgeon_nightstick"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.3
SWEP.DmgMin = 8
SWEP.DmgMax = 20
SWEP.Delay = 0.3
SWEP.TimeToHit = 0.1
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
SWEP.DmgMin2 = 5
SWEP.DmgMax2 = 12
SWEP.ThrowModel = "models/models/namje/wep/w_tonfa.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,0,0)
SWEP.SpinAng = Vector(0,1000,0)

--HOLDTYPES
SWEP.AttackHoldType="knife"
SWEP.Attack2HoldType="melee"
SWEP.ChargeHoldType="fist"
SWEP.IdleHoldType="knife"
SWEP.BlockHoldType="camera"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"
--SOUNDS
SWEP.SwingSound="bladeswing1.mp3"
SWEP.ThrowSound="axethrow.mp3"
SWEP.Hit1Sound="hitbat.mp3"
SWEP.Hit2Sound="hitbat2.mp3"
SWEP.Hit3Sound="hitbat3.mp3"

SWEP.Impact1Sound="physics/metal/weapon_impact_hard1.wav"
SWEP.Impact2Sound="physics/metal/weapon_impact_hard2.wav"

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(52.075, -22.642, -47.547) },
	["j_gun"] = { scale = Vector(0.026, 0.026, 0.026), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(3.46, -4.39, 2.32)
SWEP.StunAng = Vector(-11.707, -32.195, 18.537)

SWEP.ThrowPos = Vector(1.62, -4.878, 4.2)
SWEP.ThrowAng = Vector(-11.707, -32.195, 8.78)

SWEP.ShovePos = Vector(-8.78, -1.951, 0)
SWEP.ShoveAng = Vector(-1.951, 48.78, -43.902)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(6.341, -2.439, 0)
SWEP.WhipAng = Vector(0.976, -15.61, 13.659)

SWEP.FanPos = Vector(-2.03, -5.366, -1.42)
SWEP.FanAng = Vector(-3.902, 47.805, -32.195)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 1
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end
function SWEP:AttackAnimation2()
	self.Weapon.AttackAnimRate = 1.4
	local die = math.random(1, 3)
	if die == 1 then
		self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	elseif die == 2 then
		self.Weapon:SendWeaponAnim( ACT_VM_SWINGHARD )
	else
		self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
	end
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end

SWEP.VElements = {
	["knife"] = { type = "Model", model = "models/models/namje/wep/w_tonfa.mdl", bone = "j_gun", rel = "", pos = Vector(-1, 2, 2), angle = Angle(-167.547, 22.642, -31.698), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["knife1"] = { type = "Model", model = "models/models/namje/wep/w_tonfa.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(6.631, 1, 0.5), angle = Angle(72.453, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

