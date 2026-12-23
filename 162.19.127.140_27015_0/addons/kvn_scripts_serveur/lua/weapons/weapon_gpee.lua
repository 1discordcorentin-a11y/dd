-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/weapon_gpee.lua





SWEP.Author 			= "Buzzofwar"
SWEP.Contact 			= "Buzzofwar"
SWEP.base 				= "weapon_base"
SWEP.ViewModel 			= "models/weapons/c_arms_citizen.mdl"
SWEP.WorldModel 		= ""
SWEP.HoldType 			= "normal"
SWEP.PrintName 			= "GMod Pee"
SWEP.Category 			= "Gmod Roleplay"
SWEP.ReloadSound 		= ""
SWEP.Instructions 		= "Pee with left click"
SWEP.Purpose 			= "Sometimes you just got to go"
SWEP.AdminSpawnable 	= true
SWEP.ViewModelFlip 		= true
SWEP.UseHands			= false
SWEP.AutoSwitchTo 		= true
SWEP.Spawnable 			= true
SWEP.AutoSwitchFrom 	= true
SWEP.FiresUnderwater 	= true
SWEP.DrawCrosshair 		= false
SWEP.DrawAmmo 			= false
SWEP.ViewModelFOV 		= 50
SWEP.Weight 			= 0
SWEP.SlotPos 			= 0
SWEP.Slot 				= 0
SWEP.SwayScale			= 0
SWEP.BobScale			= 0


SWEP.Base						= "weapon_base"
SWEP.Primary.Ammo         		= "none"
SWEP.Primary.Sound 				= "npc/roller/mine/rmine_explode_shock1.wav" 
SWEP.Primary.TakeAmmo 			= 0
SWEP.Primary.Recoil				= 0
SWEP.Primary.Spread 			= 0  
SWEP.Primary.Damage				= 0
SWEP.Primary.ClipSize			= -1
SWEP.Primary.DefaultClip		= -1
SWEP.Primary.NumberofShots 		= 0
SWEP.Primary.Delay 				= .03
SWEP.Primary.Force 				= 0
SWEP.Primary.Automatic   		= true							
SWEP.Primary.BulletShot 		= true

SWEP.Secondary.ClipSize			= -1
SWEP.Secondary.DefaultClip		= -1
SWEP.Secondary.Automatic		= false
SWEP.Secondary.Ammo				= "none"
SWEP.Secondary.Delay 			= 8


local ShootSound = Sound ("piss/piss.wav");
local ShootSound2 = Sound ("vo/npc/Barney/ba_hereitcomes.wav");
local unzip = Sound ("piss/zipperdown.wav");
local zip = Sound ("piss/zipperup.wav");

function SWEP:Initialize()  
self:SetWeaponHoldType( self.HoldType )
util.PrecacheSound(self.Primary.Sound) 
 self.Weapon:EmitSound (unzip);
end 
function SWEP:OnRemove()
 self.Weapon:EmitSound (zip);
return true 
end
function SWEP:Deploy()
 self.Weapon:EmitSound (unzip);
end
function SWEP:Holster()
self.Weapon:EmitSound (zip);
return true
end
function SWEP:Think()
	if self.Weapon:Clip1() > self.Primary.ClipSize then
	   self.Weapon:SetClip1(self.Primary.ClipSize)
	end

			if self.Weapon:GetNetworkedBool( "reloading") == true then
			if self.Weapon:GetNetworkedInt( "reloadtimer") < CurTime() then
			if self.unavailable then return end

			if ( self.Weapon:Clip1() >= self.Primary.ClipSize || self.Owner:GetAmmoCount( self.Primary.Ammo ) <= 0 ) then
				self.Weapon:SetNextPrimaryFire(CurTime() + 0.5)
				self.Weapon:SetNextSecondaryFire(CurTime() + 0.5)
				self.Weapon:SetNetworkedBool( "reloading", false)
			else
			
				self.Weapon:SetNetworkedInt( "reloadtimer", CurTime() + 3 )
				self.Weapon:SendWeaponAnim( ACT_VM_RELOAD )
				self.Owner:RemoveAmmo( 1, self.Primary.Ammo, false )
				self.Weapon:SetClip1(  self.Weapon:Clip1() + 1 )
				self.Owner:SetAnimation( PLAYER_RELOAD )
				self.Weapon:SetNextPrimaryFire(CurTime() + 0.5)
				self.Weapon:SetNextSecondaryFire(CurTime() + 0.5)
			
				
		   if ( self.Weapon:Clip1() >= self.Primary.ClipSize || self.Owner:GetAmmoCount( self.Primary.Ammo ) <= 0) then
			    self.Weapon:SetNextPrimaryFire(CurTime() + .5)
				self.Weapon:SetNextSecondaryFire(CurTime() + .5)
			else
				self.Weapon:SetNextPrimaryFire(CurTime() + 0.5)
				self.Weapon:SetNextSecondaryFire(CurTime() + 0.5)
			end
			end
			end
			end

	if self.Owner:KeyPressed(IN_ATTACK) and (self.Weapon:GetNWBool("reloading", true)) then
		self.Weapon:SetNextPrimaryFire(CurTime() + 0.5)
		self.Weapon:SetNextPrimaryFire(CurTime() + 0.5)
		self.Weapon:SetNetworkedBool( "reloading", false)
		
	end
	end

function SWEP:throw_attack(range)
        self.Weapon:EmitSound (ShootSound);
		local boneIndex = self.Owner:LookupBone( "ValveBiped.Bip01_Pelvis" )
		local pos, ang = self.Owner:GetBonePosition( boneIndex )
        local ent = ents.Create ("ent_pee");
		ent:SetPos(pos + self.Owner:GetUp() * 0)
		ent:SetOwner(self.Owner)
        ent:Spawn()
		
		local phys = ent:GetPhysicsObject();



		if IsValid(phys) then
		phys:ApplyForceCenter(self.Owner:GetForward() *500 +ent:GetUp() * 500)
		phys:AddAngleVelocity(Vector(0,0,0))
	end
		
end

function SWEP:PrimaryAttack()
self:throw_attack (75);
self.Weapon:SetNextPrimaryFire( CurTime() + 0.9 )
self.Owner:ViewPunch( Angle( 0, 0, 0 ) )
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
end

function SWEP:SecondaryAttack()
self.Weapon:EmitSound (ShootSound2);
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
end

