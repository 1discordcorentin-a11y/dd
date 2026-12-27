-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_windturbine/cl_init.lua
include( "shared.lua" )

local CH_Bitminers_WindSounds = {
    "ambient/wind/wind_snippet1.wav",
    "ambient/wind/wind_hit1.wav",
    "ambient/wind/wind_med1.wav"
}

function ENT:Initialize()
	self.CurrentSpinSpeed = 0
	
	self.SpinPosition = -1
	
	self.SoundPath = CH_Bitminers_WindSounds[ math.random( #CH_Bitminers_WindSounds ) ]
	
	self.WindSound = CreateSound( self, self.SoundPath )
    self.LastWindLevel = 0
    self.NextGustSound = 0
end

function ENT:DrawTranslucent()
	self:DrawModel()

	local ply = LocalPlayer()
	local pos = self:GetPos()
	
	-- Distance check
	if ply:GetPos():DistToSqr( pos ) >= CH_Bitminers.Config.DistanceTo3D2D or not CH_Bitminers.Config.PowerSources["WindTurbine"].Draw3D2DText then
		return
	end

	pos = pos + self:GetUp() * 48 + self:GetForward() * 2.6
	local ang = self:GetAngles()

	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), -90 )

	-- Perf : surface 3D2D visible uniquement de face ; rien à construire vu de dos.
	local to_eye = EyePos()
	to_eye:Sub( pos )
	if to_eye:Dot( ang:Up() ) <= 0 then
		return
	end

	cam.Start3D2D( pos, ang, 0.02 )
		draw.SimpleTextOutlined( "Wind: ".. self:GetWindLevel() .."%", "CH_Bitminers_Font_Size85", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	cam.End3D2D()
end

function ENT:Think()
    local wind_level = self:GetWindLevel() or 0
    local frame_time = FrameTime()
	local cur_time = CurTime()
	local lerp_multiplier = 0.5
	local is_outside = self:SkyTrace()
	
    if is_outside and wind_level > 0 then
        -- Map wind level (0–100) to target spin speed
        local target_spin_speed = ( wind_level / 100 ) * CH_Bitminers.Config.PowerSources["WindTurbine"].TurbineSpinSpeed

        -- Smoothly approach target speed
        self.CurrentSpinSpeed = Lerp( frame_time * lerp_multiplier, self.CurrentSpinSpeed, target_spin_speed )
    else
        -- Smoothly reduce spin speed to 0
        self.CurrentSpinSpeed = Lerp( frame_time * lerp_multiplier, self.CurrentSpinSpeed, 0 )
    end

    -- Increment spin position based on current speed
    self.SpinPosition = self.SpinPosition + self.CurrentSpinSpeed * frame_time

    -- Wrap SpinPosition between -1 and 1
    if self.SpinPosition > 1 then
        self.SpinPosition = -1 + ( self.SpinPosition - 1 )
    elseif self.SpinPosition < -1 then
        self.SpinPosition = 1 - ( -1 - self.SpinPosition )
    end

    -- Update pose anim
    self:SetPoseParameter( "spin", self.SpinPosition )

    self:InvalidateBoneCache()
	
	-- Wind sound system.
	if CH_Bitminers.Config.PowerSources["WindTurbine"].WindTurbineSounds then
		-- Smooth transition in perceived wind
		self.LastWindLevel = Lerp( frame_time * 1.5, self.LastWindLevel, wind_level )

		if self.LastWindLevel > 0 and is_outside and wind_level > 20 then
			if not self.WindSoundPlaying then
				self.WindSound:PlayEx( 0, 100 )
				self.WindSoundPlaying = true

				-- Schedule to reset after sound duration
				timer.Simple( SoundDuration( self.SoundPath ), function()
					if IsValid( self ) then
						self.WindSoundPlaying = false
					end
				end )
			end

			-- Volume + pitch scale with wind
			local vol = math.Clamp( self.LastWindLevel / 100, 0.1, 1 )
			local pitch = 80 + ( self.LastWindLevel * 0.4 )

			-- Apply all sound adjustments
			self.WindSound:ChangeVolume( vol, 0.1 )
			self.WindSound:ChangePitch( pitch, 0.1 )
			self.WindSound:SetSoundLevel( 50 )
			self.WindSound:SetDSP( 1 )

			-- Occasional strong gust "whoosh"
			if CH_Bitminers.Config.PowerSources["WindTurbine"].WindGustSounds and cur_time >= self.NextGustSound and self.LastWindLevel >= 80 then
				self.NextGustSound = cur_time + math.Rand( 20, 30 )
				
				sound.Play( "ambient/wind/windgust.wav", self:GetPos(), 50, 80 + math.random( -10, 10 ), 0.5 )
			end
		else
			if self.WindSound:IsPlaying() then
				self.WindSound:FadeOut( 1 )
			end
		end
	end
end

function ENT:OnRemove()
    if self.WindSound then
        self.WindSound:Stop()
    end
end
