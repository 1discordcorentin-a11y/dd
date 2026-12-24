-- oink.industries
-- lua source: lua/weapons/dishonored2_sword.lua
AddCSLuaFile()

if CLIENT then
	killicon.Add( "dishonored2_sword", "vgui/entities/dishonored2_killicon")
   	SWEP.WepSelectIcon = surface.GetTextureID("vgui/entities/dishonored2_wepselect")
end

SWEP.Author= "Reffi"
--SWEP.Instructions= ""
SWEP.DrawWeaponInfoBox = false
SWEP.Category = "DISHONORED 2"
SWEP.Spawnable= true
SWEP.UseHands= true
SWEP.ViewModel = "models/weapons/dh2_sword.mdl"
SWEP.WorldModel = "models/weapons/w_dh2_sword.mdl"
SWEP.ViewModelFOV= 80
SWEP.ViewModelFlip = false;
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = true
SWEP.PrintName= "DH2 Folding Blade"
SWEP.Slot= 1
SWEP.DrawCrosshair= true
SWEP.DisableDuplicator = true
SWEP.BounceWeaponIcon = false
SWEP.m_bPlayPickupSound = false
SWEP.Primary.Automatic = false
SWEP.Primary.ClipSize= -1
SWEP.Primary.DefaultClip= -1
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Automatic = false
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.HitDistance = 100
SWEP.Throw = CurTime()
SWEP.PrimaryThrow = true

local attacking = false

local chargeMax = 100
local chargeAdd = 1
local currentCharge = 0

local startSprint = false

local swingSounds = {
	"dh2_swing1.wav",
	"dh2_swing2.wav",
	"dh2_swing3.wav",
	"dh2_swing4.wav"
}

local lungeSounds = {
	"dh2_lunge1.wav",
	"dh2_lunge2.wav",
	"dh2_lunge3.wav",
	"dh2_lunge4.wav",
	"dh2_lunge5.wav"
}

local hitSounds = {
	"weapons/knife/knife_hit1.wav",
	"weapons/knife/knife_hit2.wav",
	"weapons/knife/knife_hit3.wav",
	"weapons/knife/knife_hit4.wav"
}

function SWEP:Initialize()
	self:SetHoldType("knife")
end

function SWEP:SetupDataTables()
	self:NetworkVar( "Float", 0, "AnimationTime" )
	self:NetworkVar( "Float", 1, "NextMeleeAttack" )
	self:NetworkVar( "Int", 1, "AnimPriority" )
	self:NetworkVar( "String", 0, "CurrentAnim" )
	self:NetworkVar( "Bool", 0, "LastGroundState" )
end

function SWEP:SetAnim(anim, forceplay, animpriority)

    --Set the default arguments
    if (forceplay == nil) then
        forceplay = false
    end
    if (animpriority == nil) then
        animpriority = 0
    end
    
    if (self:IsIdle() || (forceplay && self:GetAnimPriority() <= animpriority)) then
        local vm = self.Owner:GetViewModel()
        self:SetCurrentAnim(anim)
        vm:SendViewModelMatchingSequence(vm:LookupSequence(anim))
        self:SetAnimationTime(CurTime() + vm:SequenceDuration()/vm:GetPlaybackRate())
        self:SetAnimPriority(animpriority)
    end
end

function SWEP:IsIdle()
    return 
	anim != "dh2_lunge" && 
	anim != "dh2_attack1" &&
	anim != "dh2_attackC1" &&
	anim != "dh2_attack2" &&
	anim != "ddh2_attackC2" && 
	anim != "dh2_attack3" &&
	anim != "dh2_attack4" &&
	anim != "dh2_block_loop" && 
	anim != "dh2_block1" && 
	anim != "dh2_block2" && 
	(self:GetCurrentAnim() == "dh2_idle" || self:GetAnimationTime() < CurTime()) 
end

function SWEP:HandleAnimations()
    if (self:GetAnimationTime() != 0 && self:GetAnimationTime() < CurTime()) then
        self:SetAnimationTime(0)
        self:SetAnimPriority(0)
    end
end

function SWEP:Holster()
	self.Owner.dh_block = false
	return true
end

function SWEP:Deploy()
	self.Owner.dh_block = false
	if IsValid(self.Owner) then
        local prev = self.Owner:GetActiveWeapon()
        if IsValid(prev) and prev ~= self then
            self.PreviousWeapon = prev
        end
    end
	local speed = GetConVarNumber( "sv_defaultdeployspeed" )
	local vm = self.Owner:GetViewModel()
	self:SetHoldType("knife")
	vm:SetPlaybackRate(speed)
	self:SetNextPrimaryFire( CurTime() + vm:SequenceDuration() / speed )
	self:SetNextSecondaryFire( CurTime() + vm:SequenceDuration() / speed )
    if self.Owner:Crouching() then
        self:SetAnim("dh2_crouch_draw", true, 1)
    else
        self:SetAnim("dh2_draw", true, 1)
    end
	return true
end

function SWEP:PrimaryAttack()
	if self.Owner.dh_block then return end
	attacking = true
	if self.Owner:WaterLevel() < 3 then 
		if  (self:GetCurrentAnim() != "dh2_lungestart")  then
            self:SetAnim("dh2_lungestart", true, 1)
		end
	end
end 

function SWEP:SecondaryAttack()
	if !self.Owner.dh_block then
		self.Owner.dh_block = true
		if  (self:GetCurrentAnim() != "dh2_block_start") && !(self.Owner:KeyDown(IN_DUCK)) then
			self:SetAnim("dh2_block_start", true, 1) 
			self.Owner:ViewPunch(Angle(-2, 0, 3))
		end

		if  (self:GetCurrentAnim() != "dh2_block_cstart") && (self.Owner:KeyDown(IN_DUCK)) then
			self:SetAnim("dh2_block_cstart", true, 1) 
		end

		timer.Simple(0.4, function()
			if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end
			if  (self:GetCurrentAnim() != "dh2_block_loop" && self.Owner.dh_block)  then
				self:SetAnim("dh2_block_loop", true, 1) 
			end
		end)
	end
end

function SWEP:DefaultAttack(attacking)
	if self.Owner:WaterLevel() < 3 && attacking then 
		if  currentCharge >= 25 then 
			if (self:GetCurrentAnim() != "dh2_lunge") then
		self.Owner:EmitSound( lungeSounds[math.floor(math.random(5))] )  
                self:SetAnim("dh2_lunge", true, 1) 
		timer.Simple(0.1, function()
			if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end
			self.Owner:ViewPunch(Angle(0, 0, 4))
		end)
		timer.Simple(0.2, function()
			if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end			
			self.Owner:ViewPunch(Angle(0, 0, -8))
		end) 
		    end
		else
			r = math.random(1,4)
			if r == 1  then 
if (self:GetCurrentAnim() != "dh2_attack1") && !(self.Owner:KeyDown(IN_DUCK))  then
	self.Owner:ViewPunch(Angle(-0.5, -0.5, 0.5))
	timer.Simple(0.2, function()
		if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end
		self.Owner:ViewPunch(Angle(0.5, 0.5, -1.5))
		end) 
	self:SetAnim("dh2_attack1", true, 1) 
	self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
	end
		if (self:GetCurrentAnim() != "dh2_attackC1") && (self.Owner:KeyDown(IN_DUCK))  then
			self.Owner:ViewPunch(Angle(-1, 3, 1))
			self:SetAnim("dh2_attackC1", true, 1) 
			self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
			end
elseif r == 2  then
if (self:GetCurrentAnim() != "dh2_attack2") && !(self.Owner:KeyDown(IN_DUCK))  then
	self.Owner:ViewPunch(Angle(-1, -1, 0))
		timer.Simple(0.2, function()
		if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end
		self.Owner:ViewPunch(Angle(0, 2, -1))
		end) 
	self:SetAnim("dh2_attack2", true, 1) 
	self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
	end
		if (self:GetCurrentAnim() != "dh2_attackC2") && (self.Owner:KeyDown(IN_DUCK))  then
			self.Owner:ViewPunch(Angle(0, 4, 2))
			self:SetAnim("dh2_attackC2", true, 1) 
			self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
			end
elseif r == 3  then
if (self:GetCurrentAnim() != "dh2_attack3") && !(self.Owner:KeyDown(IN_DUCK))  then
	self.Owner:ViewPunch(Angle(-1, 1, -3))
	timer.Simple(0.2, function()
		if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end
		self.Owner:ViewPunch(Angle(1, -2, 1))
		end) 
	self:SetAnim("dh2_attack3", true, 1) 
	self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
	end
		if (self:GetCurrentAnim() != "dh2_attackC1") && (self.Owner:KeyDown(IN_DUCK))  then
			self.Owner:ViewPunch(Angle(0, 4, 2))
			self:SetAnim("dh2_attackC1", true, 1) 
			self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
			end
elseif r == 4  then
if (self:GetCurrentAnim() != "dh2_attack4") && !(self.Owner:KeyDown(IN_DUCK))  then
	self.Owner:ViewPunch(Angle(2, 2, -2))
	timer.Simple(0.2, function()
		if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then return end	
		self.Owner:ViewPunch(Angle(-1, -2, 1))
		end) 
	self:SetAnim("dh2_attack4", true, 1) 
	self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
	end
		if (self:GetCurrentAnim() != "dh2_attackC2") && (self.Owner:KeyDown(IN_DUCK))  then
			self.Owner:ViewPunch(Angle(0, 4, 2))
			self:SetAnim("dh2_attackC2", true, 1) 
			self.Owner:EmitSound( swingSounds[math.floor(math.random(4))] )
			end
end
end
        self:SetNextMeleeAttack( CurTime() + 0.15 )
		self:SetNextPrimaryFire( CurTime() + 0.4 )
		self:SetNextSecondaryFire( CurTime() + 0.4 )	
	else
		return
	end
end

local phys_pushscale = GetConVar( "phys_pushscale" )
function SWEP:DealDamage()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local vm = owner:GetViewModel()
    if not IsValid(vm) then return end
    local anim = vm:GetSequenceName(vm:GetSequence())

    owner:LagCompensation(true)
    owner:SetAnimation(PLAYER_ATTACK1)

	local tr = util.TraceLine( {
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
		filter = self.Owner,
		mask = MASK_SHOT_HULL
	} )

	if ( !IsValid( tr.Entity ) ) then
		tr = util.TraceHull( {
			start = self.Owner:GetShootPos(),
			endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
			filter = self.Owner,
			mins = Vector( 1,1,1 ),
			maxs = Vector( 1,1,1 ),
			mask = MASK_SHOT_HULL
		} )
	end

	if (tr.Hit && (SERVER || !(game.SinglePlayer() && CLIENT))) then
        if (tr.HitWorld) then
			self:EmitSound("weapons/knife/knife_hitwall1.wav")
        elseif (tr.MatType == MAT_FLESH) then
			self:EmitSound( hitSounds[math.floor(math.random(4))] )
        else
			self:EmitSound("weapons/knife/knife_hitwall1.wav")
        end
    end

	local hit = false
	local scale = phys_pushscale:GetFloat()

	if ( SERVER && IsValid( tr.Entity ) && ( tr.Entity:IsNPC() || tr.Entity:IsRagdoll() || tr.Entity:IsPlayer() || tr.Entity:Health() > 0 ) ) then
		if IsFirstTimePredicted() then
            bullet = {}
            
            bullet.Num    = 1
            bullet.Src    = self.Owner:GetShootPos()
            bullet.Dir    = self.Owner:EyeAngles():Forward()
			bullet.DamageType = DMG_CLUB 
            bullet.Spread = Vector(0, 0, 0)
            bullet.Tracer = 0
            bullet.Force  = 20
            bullet.HullSize = 20
            bullet.Distance = self.HitDistance
            bullet.Damage = 35 + currentCharge
            
            bullet.Callback = function(ply, trace, damageinfo)

                if trace.Entity:IsNPC() or trace.Entity:IsPlayer() then
                    trace.Entity:SetVelocity(Vector(self.Owner:GetForward().x, self.Owner:GetForward().y, 0) * 250)
                end
                
                util.ScreenShake( trace.HitPos, 0.5, 10, 0.5, 250 )
            end
            
            self.Owner:FireBullets(bullet, false) 
        end
	end

	if ( IsValid( tr.Entity ) ) then
		local phys = tr.Entity:GetPhysicsObject()
		if ( IsValid( phys ) ) then
			phys:ApplyForceOffset( self.Owner:GetAimVector() * 180 * phys:GetMass() * scale, tr.HitPos )
		end
	end
	currentCharge = 0
	self.Owner:LagCompensation( false )
end

function SWEP:IsMoving()
    return ((self.Owner:KeyDown(IN_FORWARD) || 
    self.Owner:KeyDown(IN_BACK) || 
    self.Owner:KeyDown(IN_MOVELEFT) || 
    self.Owner:KeyDown(IN_MOVERIGHT)))
end

function SWEP:IsOccupied()
    local owner = self:GetOwner()
    if not IsValid(owner) then return false end
    local vm = owner:GetViewModel()
    if not IsValid(vm) then return false end
    local anim = vm:GetSequenceName(vm:GetSequence())

    return (
        anim == "dh2_holster" ||
        self:GetCurrentAnim() == "dh2_block_loop" ||
        self:GetCurrentAnim() == "dh2_block1" ||
        self:GetCurrentAnim() == "dh2_block2" ||
        self:GetCurrentAnim() == "dh2_lungestart" ||
        self:GetCurrentAnim() == "dh2_block_start"
    )
end

function SWEP:Reload()
	if (attacking) then
		self:SetAnim("dh2_idle", true, 1)
		currentCharge = 0
		attacking = false
	end
end

function SWEP:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local vm = owner:GetViewModel()
    if not IsValid(vm) then return end
    local anim = vm:GetSequenceName(vm:GetSequence())

    local plyvel = Vector(self.Owner:GetVelocity().x, self.Owner:GetVelocity().y, 0):Length()
    self:HandleAnimations()

    local meleetime = self:GetNextMeleeAttack()

	if ( meleetime > 0 && CurTime() > meleetime ) then
		self:DealDamage()
		self:SetNextMeleeAttack( 0 )
	end

	if self.Owner:KeyDown( IN_ATTACK ) then	
		if ( currentCharge < chargeMax ) then
			currentCharge = currentCharge + chargeAdd
		end
	end

	if ( self.Owner:KeyReleased( IN_ATTACK ) ) && ( self:GetNextPrimaryFire() <= CurTime() ) then
		self:DefaultAttack(attacking)
		attacking = false
	end

	if ( self.Owner:KeyReleased( IN_ATTACK2 ) )  then
		if self.Owner.dh_block then
			self.Owner.dh_block = false
			if (self:GetCurrentAnim() != "dh2_block_end") && !(self.Owner:KeyDown(IN_DUCK)) then
				self:SetAnim("dh2_block_end", true, 1)
				self.Owner:ViewPunch(Angle(0, 0, -2))
			end

			if (self:GetCurrentAnim() != "dh2_block_cend") && (self.Owner:KeyDown(IN_DUCK)) then
				self:SetAnim("dh2_block_cend", true, 1)
			end
		end
	end

    --Handle jumping animations
    if (self.Owner:KeyPressed(IN_JUMP) && 
	self:GetLastGroundState() == true && 
	!self.Owner:OnGround() && 
	!self:IsOccupied()) then
		if !self:IsOccupied() then
            self:SetAnim("dh2_jump", true, 1)
			self.Owner:ViewPunch(Angle(1, 0, 0))
        end
    end

    if (self.Owner:KeyPressed(IN_JUMP) && self.Owner:KeyDown(IN_DUCK) &&
	self:GetLastGroundState() == true && 
	!self.Owner:OnGround() && 
	!self:IsOccupied()) then
		if (self:GetCurrentAnim() != "dh2_cjump" && !self:IsOccupied()) then
            self:SetAnim("dh2_cjump", true, 1)
			self.Owner:ViewPunch(Angle(1, 0, 0))
        end
    end

	if (self.Owner:KeyPressed(IN_DUCK) && 
	self.Owner:OnGround() && 
	!self:IsOccupied()) then
		if (self:GetCurrentAnim() != "dh2_crouch_start" && !self:IsOccupied()) then
            self:SetAnim("dh2_crouch_start", true, 1)
			self.Owner:ViewPunch(Angle(-1, 0, -1))
        end
    end

	if (self.Owner:KeyReleased(IN_DUCK) && 
	self.Owner:OnGround() && 
	!self:IsOccupied()) then
		if (self:GetCurrentAnim() != "dh2_crouch_end" && !self:IsOccupied()) then
            self:SetAnim("dh2_crouch_end", true, 1)
			self.Owner:ViewPunch(Angle(1, 0, 1))
        end
    end

    if (self.Owner:KeyDown(IN_FORWARD) and self.Owner:KeyDown(IN_SPEED) && 
	self.Owner:OnGround() && 
	!self.Owner:Crouching() && 
	self.Owner:WaterLevel() < 2 && 
    plyvel > self.Owner:GetRunSpeed() * 0.9 - 150 && 
    plyvel < self.Owner:GetRunSpeed() * 0.9 - 100 && 
    !startSprint && 
	(self:GetCurrentAnim() != "dh2_run_loop" && 
	!self:IsOccupied())) then
        startSprint = true
        if (self:GetCurrentAnim() != "dh2_run_start" && !self:IsOccupied()) then
            self:SetAnim("dh2_run_start", true, 1)
        end
    end
    
-- Still sprinting
if (self:IsMoving() &&
    self.Owner:OnGround() &&
    !self.Owner:Crouching() &&
    self.Owner:WaterLevel() < 2 &&
    plyvel > self.Owner:GetRunSpeed() * 0.9) then

    startSprint = false

    if (self:GetCurrentAnim() != "dh2_run_loop" &&
        !self:IsOccupied()) then
        self:SetAnim("dh2_run_loop", true)
    end

elseif (self:GetCurrentAnim() == "dh2_run_loop" &&
        !self:IsOccupied()) then

    self:SetAnim("dh2_run_end", true, 1, function()

        if !IsValid(self) then return end

        if self.Owner:Crouching() then
            self:SetAnim("dh2_crouch_idle", true)
        elseif self:IsMoving() then
            -- Replace with walk animation later if desired
            self:SetAnim("dh2_walk", true)
        else
            self:SetAnim("dh2_walk", true)
        end

    end)

elseif (self:IsMoving() &&
    self.Owner:OnGround() &&
    self.Owner:WaterLevel() < 2 &&
    (plyvel > self.Owner:GetWalkSpeed() * 0.9 ||
    (self.Owner:Crouching() &&
     plyvel > self.Owner:GetCrouchedWalkSpeed() * 0.9))) then

    startSprint = false

    if (self.Owner:Crouching() &&
        self:GetCurrentAnim() != "dh2_crouch_walk" &&
        !self:IsOccupied()) then

        self:SetAnim("dh2_crouch_walk", true)

    elseif (!self.Owner:Crouching() &&
            self:GetCurrentAnim() != "dh2_walk" &&
            !self:IsOccupied()) then

        self:SetAnim("dh2_walk", true)
    end

else
    local force = false

    if ((self:GetCurrentAnim() == "dh2_run_loop" ||
         self:GetCurrentAnim() == "dh2_idle" ||
         self:GetCurrentAnim() == "dh2_crouch_idle") &&
         !self:IsOccupied()) then
        force = true
    end

    if (self.Owner:Crouching() && self.Owner:OnGround()) then

        if (self:GetCurrentAnim() != "dh2_crouch_idle" &&
            !self:IsOccupied()) then

            self:SetAnim("dh2_crouch_idle", true)

        end

    elseif (self:GetCurrentAnim() != "dh2_idle" &&
            !self:IsOccupied()) then

        self:SetAnim("dh2_idle", force)

    end
end

    self:SetLastGroundState(self.Owner:OnGround())
end

if SERVER then
	hook.Add("EntityTakeDamage", "DHSWORDTakeDamage", function(ent, dmginfo)
		if ent.dh_block then
			if !dmginfo:IsDamageType( DMG_FALL ) and
				!dmginfo:IsDamageType( DMG_BURN ) and
				!dmginfo:IsDamageType( DMG_DROWN ) and
				!dmginfo:IsDamageType( DMG_POISON ) and
				!dmginfo:IsDamageType( DMG_SLOWBURN ) and
				!dmginfo:IsDamageType( DMG_DROWNRECOVER ) then

				dmginfo:SetDamage(dmginfo:GetDamage() - math.ceil((dmginfo:GetDamage() / 100) * 70))
				
				r = math.random(1,2)
				if r == 1  then 
					ent:GetViewModel():SendViewModelMatchingSequence( ent:GetViewModel():LookupSequence( "dh2_block1" ) )
					ent:ViewPunch(Angle(0, 5, 0))
				elseif r == 2  then
					ent:GetViewModel():SendViewModelMatchingSequence( ent:GetViewModel():LookupSequence( "dh2_block2" ) )
					ent:ViewPunch(Angle(0, -5, 0))
				end

				ent:EmitSound( 'weapons/crowbar/crowbar_impact'..math.random(1,2)..'.wav' )

				timer.Simple(ent:GetViewModel():SequenceDuration(), function()
					if !ent.dh_block then return end
					
					ent:GetViewModel():SendViewModelMatchingSequence( ent:GetViewModel():LookupSequence( "dh2_block_loop" ) )
				end )			
			end
		end
	end)
end

sound.Add(
{
    name = "DH2_Blade.Equip",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_draw_1.wav",
        "dh2_draw_2.wav",
        "dh2_draw_3.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.EquipC",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_drawc_1.wav",
        "dh2_drawc_2.wav",
        "dh2_drawc_3.wav",
        "dh2_drawc_4.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.Holster",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_holster_1.wav",
        "dh2_holster_2.wav",
        "dh2_holster_3.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.CStart",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_cs_1.wav",
        "dh2_cs_2.wav",
        "dh2_cs_3.wav",
        "dh2_cs_4.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.CEnd",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_ce_1.wav",
        "dh2_ce_2.wav",
        "dh2_ce_3.wav",
        "dh2_ce_4.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.Jump",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_jump1.wav",
        "dh2_jump2.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.BlockStart",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_block1.wav",
        "dh2_block2.wav"
    }
})

sound.Add(
{
    name = "DH2_Blade.BlockStartC",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_block3.wav",
    }
})

sound.Add(
{
    name = "DH2_Blade.LungeStart",
	channel	= CHAN_STATIC,
	volume = 1.0,
	soundlevel = SNDLVL_NORM,
	pitch = {95, 105},
    sound = {
        "dh2_lungestart1.wav",
        "dh2_lungestart2.wav",
        "dh2_lungestart3.wav"
    }
})
