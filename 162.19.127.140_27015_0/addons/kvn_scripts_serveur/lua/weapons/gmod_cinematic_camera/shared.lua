-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/gmod_cinematic_camera/shared.lua
SWEP.Author			= "Ramzes"
SWEP.Purpose		= "This is NOT a recording tool!"
SWEP.Instructions	= "Use secondary attack to zoom in and zoom out. More options are available in the Options/Cinematic Camera section."

SWEP.HoldType		= "rpg"

SWEP.ViewModel		= ""
SWEP.WorldModel		= "models/weapons/w_camera.mdl"

SWEP.Primary.ClipSize	= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic	= false
SWEP.Primary.Ammo	= "none"

SWEP.Secondary.ClipSize	= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo	= "none"

function SWEP:Initialize()
	self:SetWeaponHoldType(self.HoldType)
	ZoomLevel = 0
	self.CCResettingFOV = false
end

function SWEP:Precache()
	util.PrecacheModel( SWEP.WorldModel )
	util.PrecacheSound( "cc/zoom-in1.wav" )
	util.PrecacheSound( "cc/zoom-in2.wav" )
	util.PrecacheSound( "cc/zoom-out.wav" )
end

function SWEP:Reload()
	if not IsFirstTimePredicted() then return end
	if self.CCResettingFOV then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local defaultlens = owner:GetInfo("gmod_cinematic_camera_defaultfov")

	if SERVER then
		owner:SetFOV( defaultlens, 0.25 )
	end

	ZoomLevel = 0
	self.CCResettingFOV = true
	return true
end

function SWEP:PrimaryAttack()
   return false
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local pitcher = math.random( 90, 105 )
	local defaultlens = owner:GetInfo("gmod_cinematic_camera_defaultfov")
	local zoom1lens = owner:GetInfo("gmod_cinematic_camera_zoom1fov")
	local zoom2lens = owner:GetInfo("gmod_cinematic_camera_zoom2fov")
	local zoomspeed = owner:GetInfo("gmod_cinematic_camera_zoomspeed")
	local shouldPlaySound = owner:GetInfoNum("gmod_cinematic_camera_sounds", 0) >= 1

	local function PlayZoomSound(soundPath)
		if not shouldPlaySound then return end

		if CLIENT then
			if not IsFirstTimePredicted() then return end
			self:EmitSound( soundPath, 35, pitcher, 1, CHAN_WEAPON )
			return
		end

		if game.SinglePlayer() then
			self:EmitSound( soundPath, 35, pitcher, 1, CHAN_WEAPON )
		end
	end

	if(ZoomLevel == 0) then
 		if(SERVER) then
			owner:SetFOV( zoom1lens, zoomspeed )
		end
		PlayZoomSound( "cc/zoom-in1.wav" )
		ZoomLevel = 1
	else if(ZoomLevel == 1) then
 		if(SERVER) then
			owner:SetFOV( zoom2lens, zoomspeed )
		end
		PlayZoomSound( "cc/zoom-in2.wav" )
		ZoomLevel = 2
 	else
		if(SERVER) then
			owner:SetFOV( defaultlens, zoomspeed )
		end
		PlayZoomSound( "cc/zoom-out.wav" )
		ZoomLevel = 0
 		end
	end
end

function SWEP:Think()
	local owner = self:GetOwner()

	if self.CCResettingFOV and (not IsValid(owner) or not owner:KeyDown(IN_RELOAD)) then
		self.CCResettingFOV = false
	end

	if not IsValid(owner) then return end

	local amount = owner:GetInfo("gmod_cinematic_camera_shake")
	if owner:IsBot() then local amount = 1 else
	owner:ViewPunch( Angle( math.Rand(-amount*0.02,amount*0.02), math.Rand(-amount*0.02,amount*0.02), math.Rand(-amount*0.02,amount*0.02)  ) )
	end
	local extraShake = owner:GetInfoNum("gmod_cinematic_camera_additional_shakiness", 0) >= 1
	if extraShake then



		if owner:KeyDown(IN_FORWARD) then
			owner:ViewPunch( Angle( math.Rand(0,0.2), math.Rand(-0.2,0.2), 0 ) )
		if owner:KeyDown(IN_SPEED) then
			owner:ViewPunch( Angle( math.Rand(0,1.5), math.Rand(-0.2,0.2), math.Rand(-0.2,0.2) ) )
			end
		end

		if owner:KeyDown(IN_MOVELEFT) then
			owner:ViewPunch( Angle( math.Rand(0,0.2), math.Rand(-0.2,0.2), math.Rand(0,-0.3) ) )
		if owner:KeyDown(IN_SPEED) then
			owner:ViewPunch( Angle( math.Rand(0,0.5), math.Rand(-0.2,0.2), math.Rand(0,-0.6) ) )
			end
		end

		if owner:KeyDown(IN_MOVERIGHT) then
			owner:ViewPunch( Angle( math.Rand(0,0.2), math.Rand(-0.2,0.2), math.Rand(0,0.3) ) )
		if owner:KeyDown(IN_SPEED) then
			owner:ViewPunch( Angle( math.Rand(0,0.5), math.Rand(-0.2,0.2), math.Rand(0,0.6) ) )
			end
		end

		if owner:KeyDown(IN_BACK) then
			owner:ViewPunch( Angle( math.Rand(-0.2,0.2), math.Rand(-0.2,0.2), 0 ) )
		if owner:KeyDown(IN_SPEED) then
			owner:ViewPunch( Angle( math.Rand(-0.5,0.5), math.Rand(-0.2,0.2), math.Rand(-0.2,0.2) ) )
			end
		end

		if owner:KeyDown(IN_JUMP) then
			if self.JumpKick == 0 then
				self.JumpKick = 1
				owner:ViewPunch( Angle( math.Rand(-15,15), math.Rand(-15,15), math.Rand(-3,3) ) )
				timer.Create( "wallop", 0.1, 3, function()
					if IsValid(owner) then
						owner:ViewPunch( Angle( math.Rand(-15,15), math.Rand(-15,15), math.Rand(-3,3) ) )
					end
				end)
			end
		end



		self.LastThink = self.LastThink or 0
		local fDelta = (CurTime() - self.LastThink)
		self.LastThink = CurTime()

		if owner:OnGround() then
			if !owner:KeyDown(IN_JUMP) then
				self.JumpKick = 0
			end
			else
			owner:ViewPunch( Angle( math.Rand(-0.5,0.5), math.Rand(-0.2,0.2), math.Rand(-0.2,0.2) ) )
			end
		end
end

function SWEP:HUDShouldDraw( name )
	if (name == "CHudHealth") then return false end
	if (name == "CHudSuitPower") then return false end
	if (name == "CHudBattery") then return false end
	if (name == "CHudCrosshair") then return false end
	if (name == "CHudAmmo") then return false end
	if (name == "CHudSecondaryAmmo") then return false end
	if (name == "CHudChat") then return false end
	if (name == "CHudDeathNotice") then return false end
	if (name == "CHudTrain") then return false end
	if (name == "CHudMessage") then return false end
	if (name == "CHudVoiceStatus") then return false end
	if (name == "CHudVoiceSelfStatus") then return false end
	if (name == "CHudDamageIndicator") then return false end
	if (name == "CAchievementNotificationPanel") then return false end
	if (name == "CHudSquadStatus") then return false end
	if (name == "CTargetID") then return false end
	return true
end

function SWEP:AdjustMouseSensitivity()

	local owner = self:GetOwner()
	if not IsValid(owner) then return 1 end
	return owner:GetFOV() / 75
end

function SWEP:Holster()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsPlayer() then
		owner:SetFOV( 0, 0.15 )
		owner:SetCanZoom( true )
		ZoomLevel = 0
	end
	self.CCResettingFOV = false
	return true
end

function SWEP:OnRemove()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsPlayer() then
		owner:SetFOV( 0, 0.15 )
		owner:SetCanZoom( true )
		ZoomLevel = 0
	end
	self.CCResettingFOV = false
	return true
end

