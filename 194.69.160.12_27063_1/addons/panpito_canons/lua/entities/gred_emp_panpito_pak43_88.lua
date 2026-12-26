-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_pak43_88.lua
-- 8,8 cm PaK 43/41 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 8,8 cm PaK 43/41"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "PaK 43/41"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast"
ENT.ShotInterval   = 4.80
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 88, ShellType = "HE", MuzzleVelocity = 820, Mass = 11, LinearPenetration = 13, TNTEquivalent = 0.935, TracerColor = "white" },
	{ Caliber = 88, ShellType = "APCBC", MuzzleVelocity = 1000, Mass = 10, TNTEquivalent = 0.108, Normalization = 4, TracerColor = "white" },
	{ Caliber = 88, ShellType = "HEAT", MuzzleVelocity = 600, Mass = 7.6, LinearPenetration = 110, TNTEquivalent = 1.1, TracerColor = "white" },
	{ Caliber = 88, ShellType = "APCR", MuzzleVelocity = 1200, Mass = 7.3, Normalization = 1.5, CoreMass = 19.9, TracerColor = "white" },
	{ Caliber = 88, ShellType = "Smoke", MuzzleVelocity = 820, Mass = 9.4, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 20
ENT.YawRate        = 20
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(38, 56)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -56)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 4.60
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/88mm.wav"
ENT.ATReloadSound   = "big"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/pak43_88/pak43_88_affut_open.mdl"   -- flèches ouvertes ; pak43_88_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/pak43_88/pak43_88_berceau.mdl"
ENT.YawPos      = Vector(4.970, 0.190, 40.370)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/pak43_88/pak43_88_tube.mdl"
ENT.TurretPos   = Vector(-4.970, 0.000, 23.010)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/pak43_88/pak43_88_roues.mdl"
ENT.WheelsPos   = Vector(14.350, 0.000, 31.840)   -- essieu, repère de l'affût
ENT.HullMass    = 1500
ENT.YawMass     = 500
ENT.TurretMass  = 1000
ENT.WheelsMass  = 333
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_02"
ENT.SightPos     = Vector(21.230, 16.320, -0.950)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (64.0 u plus en avant)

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

