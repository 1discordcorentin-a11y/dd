-- oink.industries
-- lua source: lua/weapons/meleearts_blade_dadao.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Dadao"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1
 


SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/v_knife_p23.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=1 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=5 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=3 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=3 -- tier is only cosmetic. better = higher tier

-- state the name again for throwables
SWEP.WepName="meleearts_blade_dadao"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.35
SWEP.DmgMin = 13
SWEP.DmgMax = 42
SWEP.Delay = 0.5
SWEP.TimeToHit = 0.2
SWEP.TimeToSound = 0.05
SWEP.AttackAnimRate = 1
SWEP.Range = 70
SWEP.Punch1 = Angle(0, 5, 0)
SWEP.Punch2 = Angle(0, -5, 5)
SWEP.HitFX = "bloodsplat"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.3
SWEP.DmgMin2 = 10
SWEP.DmgMax2 = 30
SWEP.ThrowModel = "models/models/namje/wep/w_ww2_broadsword.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200

--HOLDTYPES
SWEP.AttackHoldType="grenade"
SWEP.Attack2HoldType="melee2"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="knife"
SWEP.BlockHoldType="slam"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound={"bladeslash1.ogg","bladeslash2.ogg","bladeslash3.ogg","bladeslash4.ogg"}
SWEP.ThrowSound="axethrow.mp3"
SWEP.Hit1Sound="slash1.mp3"
SWEP.Hit2Sound="slash2.mp3"
SWEP.Hit3Sound="slash3.mp3"

SWEP.Impact1Sound="bladebounce.mp3"
SWEP.Impact2Sound="bladebounce.mp3"
SWEP.ViewModelBoneMods = {
	["j_gun"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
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

SWEP.WhipPos = Vector(4.878, -2.439, -3.415)
SWEP.WhipAng = Vector(8.78, -40, 21.463)

SWEP.ThrowPos = Vector(4.878, -2.439, -3.415)
SWEP.ThrowAng = Vector(8.78, -40, 21.463)

SWEP.FanPos = Vector(-5.85, -6.829, -6.34)
SWEP.FanAng = Vector(25.366, 20.488, -27.317)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:Deploy()
	local vm = self.Owner:GetViewModel()
	local anim_time = 0.8
	self:OnDeploy()

	vm:SendViewModelMatchingSequence( 3 )
	self:SetNextPrimaryFire( CurTime() + anim_time )
	self:SetNextSecondaryFire( CurTime() + anim_time )
    self.NextFireShove = CurTime() + anim_time 
    self.NextFireBlock = CurTime() + anim_time 

	self:ChangeHoldType( self.IdleHoldType )	
	return true
end

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 1
	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( 6 )
end

anim2=false
function SWEP:AttackAnimation2()
	self.Weapon.AttackAnimRate = 0.8
	local vm = self.Owner:GetViewModel()

	if anim2 then
		vm:SendViewModelMatchingSequence( 4 )
	else
		vm:SendViewModelMatchingSequence( 5 )
	end
	anim2 = not anim2
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_HITRIGHT )
end

SWEP.VElements = {
	["blade"] = { type = "Model", model = "models/models/namje/wep/w_ww2_broadsword.mdl", bone = "j_gun", rel = "", pos = Vector(0, 0, -1.9), angle = Angle(0, -11.321, 0), size = Vector(0.7, 0.7, 0.7), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["blade"] = { type = "Model", model = "models/models/namje/wep/w_ww2_broadsword.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.031, 1.5, 3), angle = Angle(-180, -180, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}


