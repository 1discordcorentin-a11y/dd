-- oink.industries
-- lua source: lua/weapons/dangumeleebase/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.ThrowCompat = false
end

SWEP.Base = "weapon_base"
SWEP.AdminSpawnable = true

SWEP.AutoSwitchTo = false
SWEP.Slot = 0
SWEP.PrintName = "Base"

SWEP.Spawnable = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 5
SWEP.DrawCrosshair = false

SWEP.Category = "Melee Arts 2"
SWEP.SubCategory = "Base Weapons"
SWEP.SlotPos = 1
SWEP.Instructions = "LMB - Attack (Hold to charge) | RMB - Block | R - Shove | Walk - Throw (Hold to charge)"
SWEP.ViewModelFOV = 50
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"


SWEP.UseHands = true
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true

--STAT RATING (1-6)
SWEP.Type=3 --1: Blade, 2: Axe, 3:Bludgeon, 4: Spear 7: Staff 8: Generic (No unique effect)
SWEP.Strength=3 -- externally called 'severity'. affects the unique effect of the weapon type. e.g higher severity = more bleed damage on blades
SWEP.Speed=4 -- speed is cosmetic. base it off of charge rate and attack rate
SWEP.Tier=3 -- tier is only cosmetic. better = higher tier
SWEP.JokeWep=false

-- state the name again for throwables
SWEP.WepName="dangumeleebase"

--Stamina Costs
SWEP.PriAtkStamina=5
SWEP.ThrowStamina=5
SWEP.BlockStamina=5
SWEP.ShoveStamina=5

--Primary Attack Charge Values
SWEP.chargeBar = ""
SWEP.Charge = 0
SWEP.ChargeSpeed = 0.5
SWEP.DmgMin = 12
SWEP.DmgMax = 45
SWEP.Delay = 0.5
SWEP.TimeToHit = 0.1
SWEP.TimeToSound = 0
SWEP.AttackAnimRate = 0.8
SWEP.Range = 50
SWEP.Punch1 = Angle(-2, 0, 0)
SWEP.Punch2 = Angle(-2, 0, 0)
SWEP.HitFX = "bloodsplat"
SWEP.HitFX2 = "ma2_slice"
SWEP.IdleAfter = true
--Throwing Attack Charge Values
SWEP.CanThrow = true
SWEP.Charge2 = 0
SWEP.ChargeSpeed2 = 0.3
SWEP.DmgMin2 = 5
SWEP.DmgMax2 = 20
SWEP.ThrowModel = "models/weapons/w_crowbar.mdl"
SWEP.ThrowMaterial = ""
SWEP.ThrowScale = 1
SWEP.ThrowForce = 1500
SWEP.FixedThrowAng = Angle(0,0,0)
SWEP.SpinAng = Vector(0,1500,0)

--HOLDTYPES
SWEP.AttackHoldType="melee"
SWEP.Attack2HoldType="knife"
SWEP.ChargeHoldType="melee"
SWEP.IdleHoldType="melee2"
SWEP.BlockHoldType="slam"
SWEP.ShoveHoldType="fist"
SWEP.ThrowHoldType="grenade"

--SOUNDS
SWEP.SwingSound="WeaponFrag.Throw"
SWEP.ThrowSound="bladeswing1.mp3"
SWEP.Hit1Sound="slash2.mp3"
SWEP.Hit2Sound="slash2.mp3"
SWEP.Hit3Sound="slash1.mp3"

SWEP.FollySound={"folly/folly1.wav","folly/folly2.wav","folly/folly3.wav","folly/folly4.wav"}

SWEP.Impact1Sound="weapons/crowbar/crowbar_impact1.wav"
SWEP.Impact2Sound="weapons/crowbar/crowbar_impact2.wav"

SWEP.ViewModelBoneMods = {

}

SWEP.NextFireShove = 0
SWEP.NextFireBlock = 0
SWEP.NextStun = 0
SWEP.NextAttack = 0
SWEP.NextSound = 0
SWEP.NextIdle = 0
SWEP.NextSequenceReset = 0

SWEP.Attacking = false
SWEP.Sound = false

SWEP.DefSwayScale 	= 1.0
SWEP.DefBobScale 	= 1.0

SWEP.StunPos = Vector(-3.921, 0, 3.72)
SWEP.StunAng = Vector(-18.292, -0.704, -31.659)

SWEP.ShovePos = Vector(-8.36, -17.688, -1.92)
SWEP.ShoveAng = Vector(0, 90, -70)

SWEP.RollPos = Vector(0,0,0)
SWEP.RollAng = Vector(0, 0, 0)

SWEP.WhipPos = Vector(-0.19, -28, -1.92)
SWEP.WhipAng = Vector(61.206, 14.069, 7.034)

SWEP.ThrowPos = Vector(-0.19, -28, -1.92)
SWEP.ThrowAng = Vector(61.206, 14.069, 7.034)

SWEP.FanPos = Vector(-20, -8.443, 8.239)
SWEP.FanAng = Vector(16.884, 0, -70)

SWEP.WallPos = Vector(-0.601, -11.056, -9.65)
SWEP.WallAng = Vector(0, 0, 0)

SWEP.BlockEffect = 0

SWEP.VElements = {}
SWEP.WElements = {}

SWEP.Secondary.Ammo = "none"
SWEP.Primary.Ammo = "none"
SWEP.Primary.ClipSize = 0
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Spread = 0
SWEP.Primary.NumberofShots = 0

function SWEP:Deploy()
	self:OnDeploy()
	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetNextPrimaryFire( CurTime() + self:SequenceDuration() )
    self:SetNextSecondaryFire( CurTime() + (self:SequenceDuration() - (self:SequenceDuration()*0.3)) )
    self.NextFireShove = CurTime() + (self:SequenceDuration() - (self:SequenceDuration()*0.3))
    self.NextFireBlock = CurTime() + (self:SequenceDuration() - (self:SequenceDuration()*0.3))
	self:ChangeHoldType( self.IdleHoldType )	
	return true
end

function SWEP:OnDeploy() end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end

local walk_bound, next_bind_check = false, 0

function SWEP:Think()
    local tab = self:GetTable()
    local ply = self.Owner
    local wep = self

    -- throwing compatability
    if CLIENT then
        if tab.CanThrow == false or MA2_CV.togglethrowing:GetFloat() == 0 then
            return
        end
        local alt_down = input.IsKeyDown( KEY_LALT )
        if RealTime() >= next_bind_check then
            walk_bound = input.LookupBinding("walk") ~= nil
            next_bind_check = RealTime() + 1
        end
        if alt_down and not walk_bound and not ply:GetNW2Bool("MeleeArtAttacking2") then
            if not tab.ThrowCompat then
                tab.ThrowCompat = true
                net.Start("ma2_throwcompat")
                net.WriteBool(true)
			    net.SendToServer(ply)
            end
        else
            if tab.ThrowCompat then
                tab.ThrowCompat = false
                net.Start("ma2_throwcompat")
                net.WriteBool(false)
			    net.SendToServer(ply)
            end
        end
    end

    if not IsValid(ply) or not IsValid(wep) then
        return
    end

    if not SERVER then
        return
    end

    local now = CurTime()

    if now > tab.NextAttack then 
        if tab.Attacking then
            tab.Attacking = false
            self:Attack()
            tab.Charge = 0
            tab.NextAttack = 0
            self:RemoveAllGestures()
        end
        ply:SetNW2Bool("MeleeArtAttacking2", false)
    end

    if now > tab.NextSound and tab.Attacking and not tab.Sound then
        tab.Sound = true
		if IsFirstTimePredicted() then
            if type(tab.SwingSound) == "table" then
                ply:EmitSound(tab.SwingSound[math.random(1, #tab.SwingSound)])
            else
                ply:EmitSound(tab.SwingSound)
            end
        end
    end

	if now > tab.NextSequenceReset then
		if IsValid(wep) and tab.IdleAfter == true then
			if wep:GetActivity()!=ACT_VM_IDLE and ply:Alive() and ply:GetCycle() < 1 and ply:GetNW2Bool("MeleeArtAttacking2") == false and wep:GetNextPrimaryFire() < now then
				self:SendWeaponAnim(ACT_VM_IDLE)
			end
		end
    end

    if now < tab.NextStun then
        ply:SetNW2Bool("MeleeArtStunned", true)
    elseif ply:GetNW2Bool("MeleeArtStunned") then
        timer.Simple(0, function()
            ply:DoCustomAnimEvent(PLAYERANIMEVENT_ATTACK_GRENADE, 3)
        end)
        ply:SetNW2Bool("MeleeArtStunned", false)
        wep:SetNextPrimaryFire(now + 0.2)
        wep:SetNextSecondaryFire(now + 0.2)
        tab.NextFireShove = now + 0.2
        tab.NextFireBlock = now + 0.1
    end

    local stunned = now < tab.NextStun

    if stunned then
        if SERVER then
            self:ChangeHoldType("rpg")
        end
        ply:SetNW2Bool("MeleeArtAttacking2", false)
        ply:SetNW2Bool("MeleeArtAttacking", false)
    else
        if wep:GetHoldType() ~= tab.IdleHoldType and tab.NextIdle < now and
            ply:GetNW2Bool("MAGuardening") == false and ply:GetNW2Bool("MeleeArtAttacking") == false and
            ply:GetNW2Bool("MeleeArtAttacking2") == false and ply:GetNW2Bool("MeleeArtThrowing") == false then
            self:ChangeHoldType(tab.IdleHoldType)
        end
    end

    if ply:KeyDown(IN_ATTACK2) then -- Blocking
        if now < tab.NextFireBlock + 0.35 or stunned then
            return
        end
        if tab.Type == 5 then
            tab.Charge = 0
            tab.Charge2 = 0
            ply:SetNW2Bool("MeleeArtAttacking", false)
            ply:SetNW2Bool("MeleeArtThrowing", false)
            return
        end
        tab.Charge = 0
        tab.Charge2 = 0
        ply:SetNW2Bool("MeleeArtAttacking", false)
        ply:SetNW2Bool("MeleeArtThrowing", false)
        ply:SetNW2Bool("MAGuardening", true)
        --[[ply:SetRunSpeed(self.WalkSpeed)
        ply:SetJumpPower(self.JumpPower/2)]]
        if SERVER then
            self:ChangeHoldType(tab.BlockHoldType)
        end
		if wep:GetActivity()!=ACT_VM_IDLE then
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
        wep:SetNextPrimaryFire(now + 0.2)
        wep:SetNextSecondaryFire(now + 0.2)
        tab.NextFireShove = now + 0.2
        return true

    elseif ply:KeyReleased(IN_ATTACK2) then
        ply:SetNW2Bool("MAGuardening", false)
        -- Blocking Fin

    elseif ply:KeyDown(IN_ATTACK) and not ply:IsNPC() then -- Primary Attack
        --if ply:GetNW2Int( 'MeleeArts2Stamina' )<=self.PriAtkStamina then return end
        if stunned or ply:GetNW2Bool("MeleeArtThrowing") == true then
            return
        end
        if ply:GetNW2Bool("MeleeArtAttacking2") or tab.Attacking then
            return
        end
        tab.Charge2 = 0
        if wep:GetNextPrimaryFire() < now then
            ply:SetNW2Bool("MeleeArtAttacking", true)
            if tab.Type == 7 then
                tab.Charge = math.Clamp(tab.Charge + (tab.ChargeSpeed * MA2_CV.chargemultiplier:GetFloat() * (1 + ((wep:GetNW2Int("QSChain") / 8) * tab.Speed))), tab.DmgMin, tab.DmgMax)
            else
                tab.Charge = math.Clamp(tab.Charge + (tab.ChargeSpeed * MA2_CV.chargemultiplier:GetFloat()), tab.DmgMin, tab.DmgMax)
            end
            self:ChangeHoldType(tab.ChargeHoldType)
            wep:SetNextSecondaryFire(now + tab.Delay)
        else
            ply:SetNW2Bool("MeleeArtAttacking", false)
        end
        return true

    elseif tab.Charge > 0 and ply:KeyReleased(IN_ATTACK) then

        if ply:GetNW2Bool("MeleeArtAttacking2") then
            return
        end

		if tab.Attacking then
			return
		end

		if tab.NextAttack != 0 then 
			print("noreg: too fast")
			tab.NextAttack = 0
            tab.Charge = 0
			return
		end

		tab.Attacking = true

        if tab.Charge > tab.DmgMax / 1.3 then
            self:ChangeHoldType(tab.AttackHoldType)
        else
            self:ChangeHoldType(tab.Attack2HoldType)
        end

        if tab.Charge > tab.DmgMax / 1.3 then
            self:AttackAnimation()
            ply:ViewPunch((tab.Punch2))
        else
            if tab.Type ~= 7 then
                self:AttackAnimation2()
            else
                if wep:GetNW2Int("QSChain") > 1 then
                    self:AttackAnimationCOMBO()
                else
                    self:AttackAnimation2()
                end
            end
            ply:ViewPunch((tab.Punch1))
        end

        if SERVER then
            ply:GetViewModel():SetPlaybackRate(tab.AttackAnimRate)
        end
    
        ply:SetNW2Bool("MeleeArtAttacking2", true)
        ply:SetNW2Bool("MeleeArtAttacking", false)

        tab.NextFireBlock = now + tab.Delay / 2
        tab.NextFireShove = now + (tab.Delay * 2)
        if ply:Alive() and IsValid(ply) then
            --timer.Simple(0, function()
            if IsFirstTimePredicted() then
                if type(tab.FollySound) == "table" then
                    ply:EmitSound(tab.FollySound[math.random(1, #tab.FollySound)])
                else
                    ply:EmitSound(tab.FollySound)
                end
                if ply:Alive() and IsValid(ply) then
                    timer.Simple(0, function()
                        if not IsValid(ply) then
                            return
                        end
                        ply:SetAnimation(PLAYER_ATTACK1)
                    end)
                end
            end
            --end)
            tab.NextAttack = now + tab.TimeToHit
            tab.NextSound = now + tab.TimeToSound
            tab.NextIdle = now + (tab.TimeToHit + .1)
            tab.Sound = false
        end
        -- Primary Attack Fin

    elseif ply:KeyDown(IN_WALK) or ply:GetNW2Bool("MA2ThrowCompat") then -- Throwing
        --if ply:GetNW2Int( 'MeleeArts2Stamina' )<=self.ThrowStamina then return end
        if tab.CanThrow == false or MA2_CV.togglethrowing:GetFloat() == 0 then
            return
        end
        if stunned then
            return
        end
        if wep:GetNextSecondaryFire() < now then
            ply:SetNW2Bool("MeleeArtThrowing", true)
            tab.Charge2 = math.Clamp(tab.Charge2 + (tab.ChargeSpeed2 * MA2_CV.chargemultiplier:GetFloat()), tab.DmgMin2, tab.DmgMax2)
            self:NextThink(now + 1)
            if SERVER then
                self:ChangeHoldType(tab.ThrowHoldType)
            end
            local charge_amount = (tab.Charge2 - tab.DmgMin2) / (tab.DmgMax2 - tab.DmgMin2)
        end
        wep:SetNextPrimaryFire(now + tab.Delay / 4)
        return true

    elseif tab.Charge2 > 0 and (ply:KeyReleased(IN_WALK) or not ply:GetNW2Bool("MA2ThrowCompat")) then
        if stunned then
            return
        end
        self:AttackAnimation3()
        ply:SetNW2Bool("MeleeArtThrowing", false)
        if SERVER then
            ply:EmitSound(tab.ThrowSound)
        end
        --ply:SetNW2Int( 'MeleeArts2Stamina', math.floor(ply:GetNW2Int( 'MeleeArts2Stamina' )-(self.ThrowStamina+self.Charge2/2)) )
        tab.NextFireBlock = now + tab.Delay
        tab.NextFireShove = now + tab.Delay
        local pos = ply:GetShootPos()
        local ang = ply:GetAimVector():Angle()
        pos = pos + ang:Forward()

        local ent = ents.Create("meleeartsthrowable")
        ent:SetModel(tab.ThrowModel)
        if tab.ThrowMaterial ~= "" then
            ent:SetMaterial(tab.ThrowMaterial)
        end
        ent:SetModelScale(tab.ThrowScale)
        ent:SetAngles(ply:GetAimVector():Angle())
        ent:SetOwner(wep:GetOwner())
        ent.WeaponName   = tab.WepName
        ent.ThrowDamage  = math.floor(tab.Charge2)
        ent.Impact1Sound = tab.Impact1Sound
        ent.Impact2Sound = tab.Impact2Sound
        ent.Hit1Sound    = tab.Hit1Sound
        ent.Hit2Sound    = tab.Hit2Sound
        ent.Hit3Sound    = tab.Hit3Sound
        ent.AngleFix     = tab.FixedThrowAng
        ent.SpinVector   = tab.SpinAng
        ent:SetPos(pos)
        ent:Spawn()
        ent:Activate()
        local f = ply:EyeAngles()
        local ph = ent:GetPhysicsObject()
        if IsValid(ph) then
            ph:SetVelocity(ply:GetAimVector() * (math.max(tab.ThrowForce * .5, tab.ThrowForce * (tab.Charge2 - tab.DmgMin2) / (tab.DmgMax2 - tab.DmgMin2))))
        end
        tab.Charge2 = 0
        if IsValid(ply) then
            if MA2_CV.toggleinfthrowing:GetFloat() == 1 then
                self:SendWeaponAnim( ACT_VM_DRAW )
                self:SetNextPrimaryFire( now + self:SequenceDuration() )
                self:SetNextSecondaryFire( now + (self:SequenceDuration() - (self:SequenceDuration()*0.3)) )
                tab.NextFireShove = now + (self:SequenceDuration() - (self:SequenceDuration()*0.3))
                tab.NextFireBlock = now + (self:SequenceDuration() - (self:SequenceDuration()*0.3))
            else
                if SERVER then
                    if ply:HasWeapon("meleearts_fists") then
                        ply:SelectWeapon("meleearts_fists")
                    end
                end
                ply:StripWeapon(tab.WepName)
            end
        end
    end
end

function SWEP:Reload()
    self:Shove()
end

function SWEP:ChangeHoldType(holdtype)
	local wep = self.Weapon
	local old_type = wep:GetHoldType()
	if old_type ~= holdtype then
		wep:SetHoldType(holdtype)
	end
end

--file includes
local function AddFile(File, dir)
    local fileSide = string.lower(string.Left(File, 3))
    if SERVER and fileSide == "sv_" then
        include(dir..File)
    elseif fileSide == "sh_" then
        if SERVER then 
            AddCSLuaFile(dir..File)
        end
        include(dir..File)
    elseif fileSide == "cl_" then
        if SERVER then 
            AddCSLuaFile(dir..File)
        else
            include(dir..File)
        end
    end
end

local function IncludeDir(dir)
    dir = dir .. "/"
    local File, Directory = file.Find(dir.."*", "LUA")

    for k, v in ipairs(File) do
        if string.EndsWith(v, ".lua") then
            AddFile(v, dir)
        end
    end
    
    for k, v in ipairs(Directory) do
        IncludeDir(dir..v)
    end
end

IncludeDir("weapons/dangumeleebase")
