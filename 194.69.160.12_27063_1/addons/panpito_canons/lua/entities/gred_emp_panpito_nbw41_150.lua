-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_nbw41_150.lua
-- 15 cm Nebelwerfer 41 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 15 cm Nebelwerfer 41"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "Nebelwerfer"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "ins_weapon_at4_frontblast"
ENT.ShotInterval   = 1.00
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 150, ShellType = "HE", Entity = "gb_rocket_nebel", TracerColor = "white" },
	{ Caliber = 150, ShellType = "Smoke", Entity = "gb_rocket_nebel", TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 30
ENT.YawRate        = 30
ENT.Spread         = 0.10
ENT.Ammo           = 6   -- salve (une roquette par bouche), rechargée d'un bloc après ReloadTime
ENT.IsRocketLauncher = true
ENT.Sequential     = true   -- les bouches muzzle, muzzle2… tirent à tour de rôle
ENT.AddShootAngle  = 4
ENT.HP             = 200
ENT.MaxRotation    = Angle(45, 27)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -27)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 4.00
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/empty.wav"
ENT.ATReloadSound   = "medium"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/nbw41_150/nbw41_150_affut_open.mdl"   -- flèches ouvertes ; nbw41_150_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/nbw41_150/nbw41_150_berceau.mdl"
ENT.YawPos      = Vector(2.730, 2.390, 30.600)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/nbw41_150/nbw41_150_tube.mdl"
ENT.TurretPos   = Vector(-2.730, -2.390, 8.830)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/nbw41_150/nbw41_150_roues.mdl"
ENT.WheelsPos   = Vector(2.670, 0.000, 16.440)   -- essieu, repère de l'affût
ENT.HullMass    = 600
ENT.YawMass     = 81
ENT.TurretMass  = 162
ENT.WheelsMass  = 150
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.SmokeExploSNDs = {
	"gred_emp/nebelwerfer/artillery_strike_smoke_close_01.wav",
	"gred_emp/nebelwerfer/artillery_strike_smoke_close_02.wav",
	"gred_emp/nebelwerfer/artillery_strike_smoke_close_03.wav",
	"gred_emp/nebelwerfer/artillery_strike_smoke_close_04.wav",
}
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_02"
ENT.SightPos     = Vector(-4.320, 21.150, 7.110)   -- repère du tube ; position de la préparation, déjà dégagée

function ENT:SpawnFunction(ply, tr, ClassName)
	if not tr.Hit then return end
	local ent = ents.Create(ClassName)
	ent:SetPos(tr.HitPos + tr.HitNormal * 36)
	ent.Owner = ply
	ent:Spawn()
	ent:Activate()
	return ent
end

function ENT:AddDataTables()
	self:NetworkVar("Float", 11, "MaxRange", { KeyName = "MaxRange", Edit = { type = "Float", order = 0, min = 0, max = 5, category = "Ammo" } })
	self:NetworkVar("Float", 12, "ReloadTime", { KeyName = "ReloadTime", Edit = { type = "Float", order = 0, min = 0, max = 300, category = "Ammo" } })
	self:NetworkVar("Bool", 10, "AutoFire", { KeyName = "AutoFire", Edit = { type = "Boolean", order = 0, category = "Ammo" } })
	self:SetMaxRange(2)
	self:SetReloadTime(10)
end

function ENT:OnTick(ct, ply, botmode, IsShooting, canShoot, ammo, IsReloading, shouldSetAngles)
	if canShoot or not shouldSetAngles then
		if self:GetAutoFire() then
			self.AutoFire = true
		end
	end
	if not IsShooting and self.AutoFire then
		if self:CanShoot(ammo, ct, ply, IsReloading) then
			self:PreFire(ammo, ct, ply)
		end
		if self:GetAmmo() <= 0 then self.AutoFire = false end
	end
end

function ENT:OnThinkCL(ct, ply, canShoot, ammo, IsReloading, IsAttacking)
	ammo = ammo or self:GetAmmo()
	IsReloading = IsReloading or self:GetIsReloading()
	self:OnTick(ct, ply, self:GetBotMode(), nil, canShoot or self:CanShoot(ammo, ct, ply, IsReloading), ammo, IsReloading, IsAttacking)
end

function ENT:PlayAnim()
	self:SetIsReloading(true)
	timer.Simple(self:GetReloadTime(), function()
		if not IsValid(self) then return end
		self:SetAmmo(self.Ammo)
		self:SetIsReloading(false)
	end)
end


function ENT:ViewCalc(ply, pos, angles, fov)
	if self:GetViewMode() == 1 then
		return { origin = self:LocalToWorld(self.SightPos), angles = self:GetAngles(), fov = 20, drawviewer = false }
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

