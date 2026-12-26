-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_pak36_37.lua
-- 3,7 cm PaK 36 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 3,7 cm PaK 36"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "3,7 cm PaK 36"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast"
ENT.ShotInterval   = 6.00
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 37, ShellType = "HE", MuzzleVelocity = 500, Mass = 0.62, LinearPenetration = 4.9, TNTEquivalent = 0.082, TracerColor = "white" },
	{ Caliber = 37, ShellType = "Smoke", MuzzleVelocity = 500, Mass = 0.7, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 20
ENT.YawRate        = 20
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(25, 60)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -60)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 3.90
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/50mm.wav"
ENT.ATReloadSound   = "small"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/pak36_37/pak36_37_affut_open.mdl"   -- flèches ouvertes ; pak36_37_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/pak36_37/pak36_37_berceau.mdl"
ENT.YawPos      = Vector(0.290, 0.280, 21.390)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/pak36_37/pak36_37_tube.mdl"
ENT.TurretPos   = Vector(-0.290, 0.000, 3.130)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/pak36_37/pak36_37_roues.mdl"
ENT.WheelsPos   = Vector(1.990, 0.000, 18.000)   -- essieu, repère de l'affût
ENT.HullMass    = 600
ENT.YawMass     = 64
ENT.TurretMass  = 129
ENT.WheelsMass  = 150
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_01"
ENT.SightPos     = Vector(5.410, 11.120, 8.410)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (22.0 u plus en avant)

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

