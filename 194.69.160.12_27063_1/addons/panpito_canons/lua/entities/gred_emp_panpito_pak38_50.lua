-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_pak38_50.lua
-- 5 cm PaK 38 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 5 cm PaK 38"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "PaK 38"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast"
ENT.ShotInterval   = 5.50
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 50, ShellType = "HE", MuzzleVelocity = 550, Mass = 1.8, LinearPenetration = 5, TNTEquivalent = 0.17, TracerColor = "white" },
	{ Caliber = 50, ShellType = "AP", MuzzleVelocity = 835, Mass = 2.06, TNTEquivalent = 0.0459, Normalization = 4, TracerColor = "white" },
	{ Caliber = 50, ShellType = "APC", MuzzleVelocity = 835, Mass = 2.1, TNTEquivalent = 0.0459, Normalization = -1, TracerColor = "white" },
	{ Caliber = 50, ShellType = "APCR", MuzzleVelocity = 1180, Mass = 0.93, Normalization = 1.5, CoreMass = 4.26, TracerColor = "white" },
	{ Caliber = 50, ShellType = "Smoke", MuzzleVelocity = 550, Mass = 1, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 50
ENT.YawRate        = 50
ENT.Spread         = 0.20
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(27, 65)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-8, -65)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 4.60
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/50mm.wav"
ENT.ATReloadSound   = "small"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/pak38_50/pak38_50_affut_open.mdl"   -- flèches ouvertes ; pak38_50_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/pak38_50/pak38_50_berceau.mdl"
ENT.YawPos      = Vector(6.090, -0.400, 22.440)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/pak38_50/pak38_50_tube.mdl"
ENT.TurretPos   = Vector(-6.090, 3.150, 12.460)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/pak38_50/pak38_50_roues.mdl"
ENT.WheelsPos   = Vector(19.530, 0.000, 18.900)   -- essieu, repère de l'affût
ENT.HullMass    = 600
ENT.YawMass     = 124
ENT.TurretMass  = 249
ENT.WheelsMass  = 150
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_02"
ENT.SightPos     = Vector(17.460, 10.720, 7.770)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (20.0 u plus en avant)

function ENT:SpawnFunction(ply, tr, ClassName)
	if not tr.Hit then return end
	local ent = ents.Create(ClassName)
	ent:SetPos(tr.HitPos + tr.HitNormal * 36)
	ent.Owner = ply
	ent:Spawn()
	ent:Activate()
	return ent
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

