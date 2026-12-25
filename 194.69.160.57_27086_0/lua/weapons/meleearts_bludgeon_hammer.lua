-- oink.industries
-- lua source: lua/weapons/meleearts_bludgeon_hammer.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Hammer"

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
SWEP.Speed=4 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=1 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_bludgeon_hammer"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.2
SWEP.DmgMin = 10
SWEP.DmgMax = 25
SWEP.Delay = 0.35
SWEP.TimeToHit = 0.1
SWEP.AttackAnimRate = 0.8
SWEP.Range = 65
SWEP.Punch1 = Angle(-2, 0, 0)
SWEP.Punch2 = Angle(5, 0, -2)
SWEP.HitFX = "bloodsplat"
SWEP.HitFX2 = "ma2_wack"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.2
SWEP.DmgMin2 = 5
SWEP.DmgMax2 = 12
SWEP.ThrowModel = "models/models/namje/wep/w_hamabar.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,-50,-90)
SWEP.SpinAng = Vector(180,0,-180)

--HOLDTYPES
SWEP.AttackHoldType="grenade"
SWEP.Attack2HoldType="knife"
SWEP.ChargeHoldType="melee"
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

SWEP.ThrowPos = Vector(1.62, -4.878, 4.2)
SWEP.ThrowAng = Vector(-11.707, -32.195, 8.78)

SWEP.ShovePos = Vector(-8.78, -1.951, 0)
SWEP.ShoveAng = Vector(-1.951, 48.78, -43.902)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(-11.51, -6.829, -1.951)
SWEP.WhipAng = Vector(19.512, 40.976, -32.195)

SWEP.FanPos = Vector(-11.71, -7.317, -0.75)
SWEP.FanAng = Vector(11.707, -3.902, -36.098)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 1
	self.Weapon:SendWeaponAnim( ACT_VM_SWINGHARD )
end
function SWEP:AttackAnimation2()
	self.Weapon.AttackAnimRate = 1.4
	local die = math.random(1, 2)
	if die == 1 then
		self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	else
		self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
	end
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end

SWEP.VElements = {
	["hammer"] = { type = "Model", model = "models/models/namje/wep/w_hamabar.mdl", bone = "tag_weapon", rel = "", pos = Vector(0.4, 0, 1.3), angle = Angle(-180, 38.491, 104.151), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["hammer"] = { type = "Model", model = "models/models/namje/wep/w_hamabar.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.6, 1.5, -3.031), angle = Angle(4.528, 52.075, 79.245), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}


