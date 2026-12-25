-- oink.industries
-- lua source: lua/weapons/meleearts_syringe.lua
SWEP.Base = "dangumeleebase"

SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Syringe"

SWEP.Spawnable = true
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.Category = "Melee Arts 2"
SWEP.SlotPos = 1

SWEP.Purpose = "Filled with the fun stuff"

SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/models/namje/vm/c_machete.mdl"
SWEP.WorldModel = "models/weapons/w_knife_t.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false
SWEP.UseHands = true

--STAT RATING (1-6)
SWEP.Type=8 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear
SWEP.Strength=20 -- 1-2: Small Weapons, 3-4: Medium Weapons (e.g crowbar), 5-6: Heavy Weapons (e.g Sledgehammers and Greatswords). Strength affects throwing distance and force
SWEP.Speed=1 -- 1-2: Slow, 3-4: Decent, 5-6: Fast
SWEP.Tier=5 -- General rating based on how good/doodoo the weapon is

--SWEPs are dumb (or I am) so we must state the weapon name again
SWEP.WepName="meleearts_syringe"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.Charge = 0
SWEP.ChargeSpeed = 1
SWEP.DmgMin = 0
SWEP.DmgMax = 1
SWEP.Delay = 1.5
SWEP.TimeToHit = 0.3
SWEP.AttackAnimRate = 1.2
SWEP.Range = 40
SWEP.Punch1 = Angle(0, 0, 0)
SWEP.Punch2 = Angle(0, 0, 0)
SWEP.HitFX = ""
SWEP.HitFX2 = ""
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 1
SWEP.DmgMin2 = 0
SWEP.DmgMax2 = 1
SWEP.ThrowModel = "models/models/namje/wep/w_syringe.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1200
SWEP.FixedThrowAng = Angle(0,0,90)
SWEP.SpinAng = Vector(0,0,1500)

--HOLDTYPES
SWEP.AttackHoldType="knife"
SWEP.Attack2HoldType="knife"
SWEP.ChargeHoldType="knife"
SWEP.IdleHoldType="knife"
SWEP.BlockHoldType="camera"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound=""
SWEP.ThrowSound="knifethrow.mp3"
SWEP.Hit1Sound="slash1.mp3"
SWEP.Hit2Sound="slash1.mp3"
SWEP.Hit3Sound="slash1.mp3"

SWEP.Impact1Sound=""
SWEP.Impact2Sound=""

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

SWEP.ThrowPos = Vector(0,0,0)
SWEP.ThrowAng = Vector(0,0,0)

SWEP.ShovePos = Vector(-8.78, -1.951, 0)
SWEP.ShoveAng = Vector(-1.951, 48.78, -43.902)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(-33.065, 0, 0)

SWEP.WhipPos = Vector(0,0,0)
SWEP.WhipAng = Vector(0,0,0)

SWEP.FanPos = Vector(9.76, -6.341, -0.49)
SWEP.FanAng = Vector(5.854, -47.805, 50.732)

SWEP.WallPos = Vector(0,0,0)
SWEP.WallAng = Vector(0,0,0)

function SWEP:AttackAnimation()
	self.Weapon.AttackAnimRate = 0.7
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end
function SWEP:AttackAnimation2()
	self.Weapon.AttackAnimRate = 0.7
	self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
end
function SWEP:AttackAnimation3()
	self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
function SWEP:AtkExtra()
	local tr = util.TraceLine( { --shamelessly copied from the fist weapon (i edited it tho so that's a dub)
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * (self.Range * 1.5),
		filter = self.Owner,
		mask = MASK_SHOT_HULL
	} )
	if ( !IsValid( tr.Entity ) ) then
		tr = util.TraceHull( {
			start = self.Owner:GetShootPos(),
			endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * (self.Range * 1.5),
			filter = self.Owner,
			mins = Vector( -1,-1,0 ),
			maxs = Vector( 1,1,0 ),
			mask = MASK_SHOT_HULL
		} )
	end
	local ply = self.Owner
	local hit = false
	local pos = ply:GetEyeTrace()
	local target = tr.Entity
	if ( SERVER && IsValid( target ) && ( target:IsNPC() || target:IsPlayer()) ) then
		if target:IsPlayer() then
			if target.build or ply.build then
				ply:EmitSound("common/wpn_denyselect.wav")
				return
			end
			target:ScreenFade( SCREENFADE.IN, Color( 0,0,0, 255 ), 10, 0 )
			util.ScreenShake( target:GetPos(), 500, 500, 10, 40 )
			target:EmitSound("player/pl_drown3.wav")
		end
		MAWoundage:AddStatus(target, ply, "cripple", 7, 8)
		MAWoundage:AddStatus(target, ply, "bleed", 35)
		hit = true
	end
end

SWEP.VElements = {
	["knife"] = { type = "Model", model = "models/models/namje/wep/w_syringe.mdl", bone = "j_gun", rel = "", pos = Vector(0, 2.031, 1.031), angle = Angle(-160.755, 92.83, 86.038), size = Vector(1, 1.1, 1.1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
SWEP.WElements = {
	["knife"] = { type = "Model", model = "models/models/namje/wep/w_syringe.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.5, 1.3, -1.3), angle = Angle(0, -4.528, 90.566), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
