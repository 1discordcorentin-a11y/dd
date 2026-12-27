-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_anmpq53/shared.lua
local colLockRed, colLockWhite, colLockShadow = Color(255,0,0,255), Color(255,255,255,255), Color(0,0,0,80)
local colRadarGreen, colRadarPing = Color(0,255,0,255), Color(255,255,0,255)
-- The radar disc only depends on the screen layout: build its 65 vertices once, not every frame.
local radarPoly, radarPolyX, radarPolyY, radarPolyScale, radarTexture = {}
local function RadarCircle(radar)
	if radarPolyX ~= radar.x or radarPolyY ~= radar.y or radarPolyScale ~= radar.scale then
		radarPolyX, radarPolyY, radarPolyScale = radar.x, radar.y, radar.scale
		for i=1,65 do
			radarPoly[i] = {
				x = radar.x+radar.scale/2 + math.cos(math.rad((360/64)*i)) * radar.scale/2 * 1,
				y = radar.y+radar.scale/2 + math.sin(math.rad((360/64)*i)) * radar.scale/2 * 1,
				u = 0,
				v = 0,
			}
		end
	end
	radarTexture = radarTexture or surface.GetTextureID("vgui/white")
	return radarPoly
end
local trtab = {}
ENT.VehicleCategory = "Véhicules américains"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive_trailer"

ENT.PrintName = "[LVS] MIM-104"

ENT.Category = "Véhicules américains"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/b9969a79b5b1d9767690cef4.mdl"
ENT.AITEAM = 2

ENT.MaxHealth = 500
ENT.PhysicsWeightScale = 1
ENT.PhysicsMass = 630
ENT.PhysicsInertia = Vector(475,452,162)
ENT.PhysicsDampingSpeed = 4000
ENT.PhysicsDampingForward = false
ENT.PhysicsDampingReverse = false

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "Fold" )
	self:AddDT( "Entity", "ClosestEnt" )
	self:AddDT( "Float", "ClosestDist" )
	self:AddDT( "Bool", "IsLocked" )
	self:AddDT( "Int", "LockTimer" )
	self:AddDT( "Int", "SeekerAngle" )
	self:AddDT( "Int", "SeekerDist" )
	self:AddDT( "String", "LinkCode", { KeyName = "Link code", Edit = { type = "String", order = 1, category = "Misc"}} )
	--self:SetLinkCode(math.random(0,10))
end

function ENT:InitWeapons()
	local missile = {}
	missile.Icon = Material("lvs/weapons/missile.png")
	missile.Ammo = -1
	missile.Delay = 3
	missile.HeatRateUp = 0
	missile.HeatRateDown = 0
	missile.Attack = function( ent )
		if self:GetIsLocked() == true and IsValid(self:GetClosestEnt()) then
			local launcher = self:GetNWEntity("Launcher")
			-- the MIM-104 trailer is removed once destroyed
			if not IsValid(launcher) or launcher:GetAmmo() <= 0 then return end
			if not launcher:CanAttack() then return end
			launcher:GetActiveWeapon().Attack(launcher)
		end
	end
	missile.OnThink = function( ent, active)
		if not active then return end
		local launcher = self:GetNWEntity("Launcher")
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if self:GetAI() then
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), Angles.p, 55*FrameTime() ), -0, 70 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 55*FrameTime() )

			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
	
			if IsValid(launcher) then
				launcher:SetPoseParameter("yaw", Yaw )
				launcher:SetPoseParameter("pitch", Pitch )
			end
		else
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 55*FrameTime() ), -0, 70 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 55*FrameTime() )

			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
	
			if IsValid(launcher) then
				launcher:SetPoseParameter("yaw", Yaw )
				launcher:SetPoseParameter("pitch", Pitch )
			end
		end
		
		if IsValid(launcher) then launcher:SetAITEAM(self:GetAITEAM()) end

		self:Seeker()
	end
	missile.HudPaint = function( ent, X, Y, ply )
		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if Attachment then
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = self:GetCrosshairFilterEnts()
			} )
			local Crosshair = tr.HitPos:ToScreen() 

			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end
		
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
		
			if IsValid(self:GetClosestEnt()) then
				local TarPos = self:GetClosestEnt():GetPos():ToScreen()

				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( TarPos.x, TarPos.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)+1, Shadow )
			else
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)+1, Shadow )
			end

			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )

			local radar = {}
			radar.scale = ScrH()/4 -- 4 is scale
			radar.OffsetX = 16
			radar.OffsetY = ScrH()/3
			radar.x = ScrW()-radar.scale-radar.OffsetX
			radar.y = ScrH()-radar.scale-radar.OffsetY
			radar.radius = 35000
			radar.ping_colour = colRadarGreen
		
			self.NextPing = self.NextPing or 0
			local curtime = CurTime()
			local vertices = RadarCircle(radar)
			surface.SetTexture(radarTexture)
			surface.SetDrawColor(0,100,0,255)
			surface.DrawPoly(vertices)
			draw.RoundedBox( 0, radar.x+radar.scale/2, radar.y, 1, radar.scale, colRadarGreen )
			draw.RoundedBox( 0, radar.x, radar.y+radar.scale/2, radar.scale, 1, colRadarGreen )
		
			local Pings = MarnalWS.RadarPings(self, radar.radius, "air")
		
			local count = table.Count(Pings)
			if ( count > 0 ) then
				for k,v in ipairs(Pings) do
					radar.ping_colour = colRadarPing
		
					local cx = radar.x+radar.scale/2
					local cy = radar.y+radar.scale/2
					local vdiff = v:GetPos()-self:GetPos()
			
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return end
					local px = (vdiff.x/radar.radius)
					local py = (vdiff.y/radar.radius)
					local z = math.sqrt( px*px + py*py )
					local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
					px = math.cos(phi)*z
					py = math.sin(phi)*z
					
					draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
		
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()
							local ID = self:LookupAttachment( "view" )
							local Attachment = self:GetAttachment( ID )
							if not Attachment then return end
							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
							px = math.cos(phi)*z
							py = math.sin(phi)*z		
							if self:GetIsLocked() then
								surface.SetDrawColor( 255, 0, 0, 255 )	
							else
								surface.SetDrawColor( 255, 255, 255, 255 )	
							end
							surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
						end
					end
				end
			end

			self:LVSPaintHitMarker( Crosshair )
		end
		if not Attachment then return end
		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if self:GetIsLocked() then
				if not IsValid(self:GetClosestEnt()) then return end
				local Range = (math.ceil(100*(Attachment.Pos:Distance(self:GetClosestEnt():GetPos())*0.024))/100)
				surface.SetTextColor( 255, 0, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.75) )
				surface.SetFont("sw_digital")
				surface.DrawText( "Distance: "..Range.."m" )
	
				local Mis = self:GetNWEntity("Missile")
	
				if IsValid(Mis) then						
					local MisPos = Mis:GetPos()
					local ImpRange = (math.ceil(100*(MisPos:Distance(self:GetClosestEnt():GetPos())*0.024))/100)
					local ImpSpeed = math.max(math.Round((ImpRange/Mis:GetVelocity():Length())*50)*1,0)
					surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.675) )
					surface.DrawText( "Impact in: "..ImpSpeed.." sec." )
				end
				
				surface.SetTextColor( 255, 0, 0, 255 )
				surface.SetTextPos( (ScrW()*0.485), (ScrH()/1.5) )
				surface.SetFont("sw_digital")
				surface.DrawText( "LOCK!" )
			else
				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 255, 255, 255, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.75) )
				surface.SetFont("sw_digital")
				surface.DrawText( "Distance: "..range )
			end
		end
	end
	self:AddWeapon( missile )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if Attachment then
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = self:GetCrosshairFilterEnts()
			} )
			local Crosshair = tr.HitPos:ToScreen() 

			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end
		
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
		
			if IsValid(self:GetClosestEnt()) then
				local TarPos = self:GetClosestEnt():GetPos():ToScreen()

				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( TarPos.x, TarPos.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)+1, Shadow )
			else
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)+1, Shadow )
			end

			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )

			local radar = {}
			radar.scale = ScrH()/4 -- 4 is scale
			radar.OffsetX = 16
			radar.OffsetY = ScrH()/3
			radar.x = ScrW()-radar.scale-radar.OffsetX
			radar.y = ScrH()-radar.scale-radar.OffsetY
			radar.radius = 35000
			radar.ping_colour = colRadarGreen
		
			self.NextPing = self.NextPing or 0
			local curtime = CurTime()
			local vertices = RadarCircle(radar)
			surface.SetTexture(radarTexture)
			surface.SetDrawColor(0,100,0,255)
			surface.DrawPoly(vertices)
			draw.RoundedBox( 0, radar.x+radar.scale/2, radar.y, 1, radar.scale, colRadarGreen )
			draw.RoundedBox( 0, radar.x, radar.y+radar.scale/2, radar.scale, 1, colRadarGreen )
		
			local Pings = MarnalWS.RadarPings(self, radar.radius, "air")
		
			local count = table.Count(Pings)
			if ( count > 0 ) then
				for k,v in ipairs(Pings) do
					radar.ping_colour = colRadarPing
		
					local cx = radar.x+radar.scale/2
					local cy = radar.y+radar.scale/2
					local vdiff = v:GetPos()-self:GetPos()
			
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return end
					local px = (vdiff.x/radar.radius)
					local py = (vdiff.y/radar.radius)
					local z = math.sqrt( px*px + py*py )
					local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
					px = math.cos(phi)*z
					py = math.sin(phi)*z
					
					draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
		
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()
							local ID = self:LookupAttachment( "view" )
							local Attachment = self:GetAttachment( ID )
							if not Attachment then return end
							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
							px = math.cos(phi)*z
							py = math.sin(phi)*z		
							if self:GetIsLocked() then
								surface.SetDrawColor( 255, 0, 0, 255 )	
							else
								surface.SetDrawColor( 255, 255, 255, 255 )	
							end
							surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
						end
					end
				end
			end

			self:LVSPaintHitMarker( Crosshair )
		end
	end
	self:AddWeapon( weapon )
end

