-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_flak37_37.lua
-- 3,7 cm Flak 37 — DCA moyenne automatique (37 mm), forge-simfphys pour LBDH.
AddCSLuaFile()

ENT.Type               = "anim"
ENT.Base               = "gred_emp_base"
ENT.Category           = "LBDH - Artillerie"
ENT.PrintName          = "[LBDH] 3,7 cm Flak 37"
ENT.Author             = "LBDH (forge-simfphys)"
ENT.Spawnable          = true
ENT.AdminSpawnable     = true
ENT.NameToPrint        = "3,7 cm Flak 37"

-- ===== Gameplay DCA automatique 37 mm =====
ENT.EmplacementType    = "MG"
ENT.IsAAA              = true
ENT.CanSwitchTimeFuse  = true
ENT.OnlyShootSound     = true
ENT.MuzzleEffect       = "ins_weapon_rpg_frontblast"
ENT.ShotInterval       = 0.38
ENT.TracerColor        = "Yellow"
ENT.ShootSound         = "gred_emp/bofors/shoot.wav"
ENT.ShootAnim          = "shoot"
ENT.AmmunitionTypes    = {
	{ "Direct Hit", "wac_base_40mm" },
	{ "Time-fused", "wac_base_40mm" },
}

ENT.MaxUseDistance     = 90
ENT.PitchRate          = 45
ENT.YawRate            = 50
ENT.Spread             = 0.50
ENT.Ammo               = -1
ENT.HP                 = 275
ENT.MaxRotation        = Angle(85, 180)
ENT.MinRotation        = Angle(-8, -180)

-- ===== Modeles et pivots =====
ENT.HullModel          = "models/panpito/canons/flak37_37/flak37_37_affut.mdl"
ENT.YawModel           = "models/panpito/canons/flak37_37/flak37_37_berceau.mdl"
ENT.YawPos             = Vector(4.230, -1.560, 11.070)
ENT.TurretModel        = "models/panpito/canons/flak37_37/flak37_37_tube.mdl"
ENT.TurretPos          = Vector(-4.230, 7.040, 24.540)
ENT.HullMass           = 697
ENT.YawMass            = 232
ENT.TurretMass         = 465
ENT.ToggleableCarriage = false

-- ===== Siege rotatif et visee =====
ENT.Seatable           = true
ENT.SeatPos            = Vector(-25.000, -22.300, 12.000)
ENT.ViewPos            = Vector(0.000, 0.000, 38.000)
ENT.MaxViewModes       = 1
ENT.SightTexture       = "gredwitch/overlay_german_canonsight_01"
ENT.SightPos           = Vector(44.000, -5.500, 10.000)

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
			fov = 22,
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

