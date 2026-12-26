-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_flakvierling38_20.lua
-- 2 cm Flakvierling 38 — DCA quadritube (4 x 20 mm), forge-simfphys pour LBDH.
AddCSLuaFile()

ENT.Type               = "anim"
ENT.Base               = "gred_emp_base"
ENT.Category           = "LBDH - Artillerie"
ENT.PrintName          = "[LBDH] 2 cm Flakvierling 38"
ENT.Author             = "LBDH (forge-simfphys)"
ENT.Spawnable          = true
ENT.AdminSpawnable     = true
ENT.NameToPrint        = "Flakvierling 38"

-- ===== Gameplay DCA quadritube =====
ENT.EmplacementType    = "MG"
ENT.IsAAA              = true
ENT.CanSwitchTimeFuse  = true
ENT.Sequential         = true
ENT.OnlyShootSound     = true
ENT.MuzzleEffect       = "muzzleflash_bar_3p"
ENT.ShotInterval       = 0.0535
ENT.TracerColor        = "Yellow"
ENT.ShootSound         = "gred_emp/common/20mm_02.wav"
ENT.ShootAnim          = "shoot"
ENT.AmmunitionTypes    = {
	{ "Direct Hit", "wac_base_20mm" },
	{ "Time-fused", "wac_base_20mm" },
}

ENT.MaxUseDistance     = 90
ENT.PitchRate          = 60
ENT.YawRate            = 65
ENT.Spread             = 0.45
ENT.Ammo               = -1
ENT.HP                 = 250
ENT.MaxRotation        = Angle(88, 180)
ENT.MinRotation        = Angle(-10, -180)

-- ===== Modeles et pivots =====
ENT.HullModel          = "models/panpito/canons/flakvierling38_20/flakvierling38_20_affut.mdl"
ENT.YawModel           = "models/panpito/canons/flakvierling38_20/flakvierling38_20_berceau.mdl"
ENT.YawPos             = Vector(0.490, 0.000, 18.270)
ENT.TurretModel        = "models/panpito/canons/flakvierling38_20/flakvierling38_20_tube.mdl"
ENT.TurretPos          = Vector(-0.490, 0.000, 22.190)
ENT.HullMass           = 675
ENT.YawMass            = 225
ENT.TurretMass         = 450
ENT.ToggleableCarriage = false

-- ===== Siege rotatif et visee =====
ENT.Seatable           = true
ENT.SeatPos            = Vector(-35.100, 0.000, 9.100)
ENT.ViewPos            = Vector(-6.000, 0.000, 36.000)
ENT.MaxViewModes       = 1
ENT.SightTexture       = "gredwitch/overlay_german_canonsight_01"
ENT.SightPos           = Vector(30.000, 0.000, 12.000)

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

