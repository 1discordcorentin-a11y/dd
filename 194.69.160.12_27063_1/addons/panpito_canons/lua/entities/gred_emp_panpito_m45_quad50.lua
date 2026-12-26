-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m45_quad50.lua
-- M45 Quadmount — DCA quadritube US (4 x 12,7 mm M2HB), forge-simfphys pour LBDH.
AddCSLuaFile()

ENT.Type               = "anim"
ENT.Base               = "gred_emp_base"
ENT.Category           = "LBDH - Artillerie"
ENT.PrintName          = "[LBDH] M45 Quadmount"
ENT.Author             = "LBDH (forge-simfphys)"
ENT.Spawnable          = true
ENT.AdminSpawnable     = true
ENT.NameToPrint        = "M45 Quadmount"

-- ===== Gameplay DCA quadritube .50 =====
ENT.EmplacementType    = "MG"
ENT.IsAAA              = true
ENT.Sequential         = true
ENT.MuzzleEffect       = "muzzleflash_bar_3p"
ENT.AmmunitionType     = "wac_base_12mm"
ENT.ShotInterval       = 0.032
ENT.TracerColor        = "Red"
ENT.ShootSound         = "gred_emp/m2/shoot.wav"
ENT.StopShootSound     = "gred_emp/m2/stop.wav"
ENT.ShootAnim          = "shoot"

ENT.MaxUseDistance     = 90
ENT.PitchRate          = 70
ENT.YawRate            = 75
ENT.Spread             = 0.45
ENT.Ammo               = -1
ENT.HP                 = 250
ENT.MaxRotation        = Angle(88, 180)
ENT.MinRotation        = Angle(-10, -180)

-- ===== Modeles et pivots =====
ENT.HullModel          = "models/panpito/canons/m45_quad50/m45_quad50_affut.mdl"
ENT.YawModel           = "models/panpito/canons/m45_quad50/m45_quad50_berceau.mdl"
ENT.YawPos             = Vector(2.460, -0.110, 21.780)
ENT.TurretModel        = "models/panpito/canons/m45_quad50/m45_quad50_tube.mdl"
ENT.TurretPos          = Vector(-2.460, -13.510, 22.830)
ENT.HullMass           = 600
ENT.YawMass            = 163
ENT.TurretMass         = 326
ENT.ToggleableCarriage = false

-- ===== Siege rotatif et visee =====
ENT.Seatable           = true
ENT.SeatPos            = Vector(-6.000, 0.000, 2.000)
ENT.ViewPos            = Vector(0.000, 0.000, 34.000)
ENT.MaxViewModes       = 1
ENT.SightTexture       = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos           = Vector(17.700, 12.400, 6.200)

function ENT:SpawnFunction(ply, tr, ClassName)
	if not tr.Hit then return end
	local ent = ents.Create(ClassName)
	ent:SetPos(tr.HitPos + tr.HitNormal * 16)
	ent.Owner = ply
	ent.Spawner = ply
	ent:Spawn()
	ent:Activate()
	return ent
end

function ENT:CanUse(ply)
	if self.TempPlayer then return false end
	if SERVER and LBDH_DCA and LBDH_DCA.HasBrevet and not LBDH_DCA.HasBrevet(ply) then
		return false
	end
	return true
end

function ENT:CreateSeat(ply)
	local yaw = self:GetYaw()
	if not IsValid(yaw) then return end

	local seat = ents.Create("prop_vehicle_prisoner_pod")
	if not IsValid(seat) then return end

	local ang = yaw:GetAngles()
	ang:RotateAroundAxis(ang:Up(), -90)

	seat:SetAngles(ang)
	seat:SetPos(yaw:LocalToWorld(self.SeatPos))
	seat:SetModel("models/nova/airboat_seat.mdl")
	seat:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
	seat:SetKeyValue("limitview", "0")
	seat:Spawn()
	seat:Activate()
	seat:PhysicsInit(SOLID_NONE)
	seat:SetRenderMode(RENDERMODE_NONE)
	seat:SetSolid(SOLID_NONE)
	seat:SetCollisionGroup(COLLISION_GROUP_WORLD)
	seat:SetParent(yaw)
	self:SetSeat(seat)

	ply:EnterVehicle(seat)
	ply:CrosshairEnable()
end

function ENT:ViewCalc(ply, pos, angles, fov)
	local seat = self:GetSeat()
	local seatValid = IsValid(seat)
	if not seatValid and GetConVar("gred_sv_enable_seats"):GetInt() == 1 then return end

	if self:GetViewMode() == 1 then
		return {
			origin = self:LocalToWorld(self.SightPos),
			angles = self:GetAngles(),
			fov = 25,
			drawviewer = false,
		}
	elseif seatValid then
		local viewAngles = ply:EyeAngles()
		viewAngles.r = self:GetAngles().r
		return {
			origin = seat:LocalToWorld(self.ViewPos),
			angles = viewAngles,
			fov = fov,
			drawviewer = false,
		}
	end
end

function ENT:HUDPaint(ply, viewmode)
	if viewmode == 1 then
		local w, h = ScrW(), ScrH()
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetTexture(surface.GetTextureID(self.SightTexture))
		surface.DrawTexturedRect(-(w * 1.25 - w) * 0.5, -(w * 1.25 - h) * 0.5, w * 1.25, w * 1.25)
		return w, h
	end
end

