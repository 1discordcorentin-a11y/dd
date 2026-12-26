-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m1a1_90.lua
-- 90 mm Gun M1A1 — DCA lourde / antichar US (90 mm), forge-simfphys pour LBDH.
AddCSLuaFile()

ENT.Type               = "anim"
ENT.Base               = "gred_emp_base"
ENT.Category           = "LBDH - Artillerie"
ENT.PrintName          = "[LBDH] 90 mm Gun M1A1"
ENT.Author             = "LBDH (forge-simfphys)"
ENT.Spawnable          = true
ENT.AdminSpawnable     = true
ENT.NameToPrint        = "90 mm Gun M1A1"

-- ===== Gameplay DCA lourde 90 mm =====
ENT.EmplacementType    = "Cannon"
ENT.IsAAA              = true
ENT.IsHowitzer         = false
ENT.MuzzleEffect       = "gred_arti_muzzle_blast"
ENT.ShotInterval       = 4.50
ENT.AmmunitionTypes    = {
	{ Caliber = 90, ShellType = "HE", MuzzleVelocity = 823, Mass = 10.6, LinearPenetration = 14, TNTEquivalent = 0.95, TracerColor = "white" },
	{ Caliber = 90, ShellType = "APCBC", MuzzleVelocity = 853, Mass = 10.9, TNTEquivalent = 0.14, Normalization = 4, TracerColor = "white" },
	{ Caliber = 90, ShellType = "APCR", MuzzleVelocity = 1020, Mass = 7.6, Normalization = 1.5, CoreMass = 18.5, TracerColor = "white" },
	{ Caliber = 90, ShellType = "Smoke", MuzzleVelocity = 823, Mass = 10.7, TracerColor = "white" },
}
ENT.AddShootAngle      = 0
ENT.MaxUseDistance     = 110
ENT.PitchRate          = 25
ENT.YawRate            = 25
ENT.Spread             = 0.10
ENT.Ammo               = -1
ENT.HP                 = 350
ENT.MaxRotation        = Angle(80, 180)
ENT.MinRotation        = Angle(-5, -180)

-- ===== Animations et sons =====
ENT.ShootAnim          = "shoot"
ENT.AnimPlayTime       = 1.3
ENT.AnimPauseTime      = 0
ENT.AnimRestartTime    = 3.90
ENT.ShellLoadTime      = 1.50
ENT.ShellEjectTime     = 0.2
ENT.ShootSound         = "^gred_emp/common/88mm.wav"
ENT.ATReloadSound      = "big"

-- ===== Modeles et pivots =====
ENT.HullModel          = "models/panpito/canons/m1a1_90/m1a1_90_affut.mdl"
ENT.YawModel           = "models/panpito/canons/m1a1_90/m1a1_90_berceau.mdl"
ENT.YawPos             = Vector(21.250, 0.000, 25.660)
ENT.TurretModel        = "models/panpito/canons/m1a1_90/m1a1_90_tube.mdl"
ENT.TurretPos          = Vector(-21.250, 0.000, 38.820)
ENT.HullMass           = 1500
ENT.YawMass            = 500
ENT.TurretMass         = 1000
ENT.ToggleableCarriage = false

-- ===== Siege rotatif et visee =====
ENT.Seatable           = true
ENT.SeatPos            = Vector(14.000, 38.000, 30.000)
ENT.ViewPos            = Vector(0.000, 0.000, 38.000)
ENT.MaxViewModes       = 1
ENT.SightTexture       = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos           = Vector(22.700, 0.000, 20.500)

function ENT:SpawnFunction(ply, tr, ClassName)
	if not tr.Hit then return end
	local ent = ents.Create(ClassName)
	ent:SetPos(tr.HitPos + tr.HitNormal * 24)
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
			fov = 20,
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

