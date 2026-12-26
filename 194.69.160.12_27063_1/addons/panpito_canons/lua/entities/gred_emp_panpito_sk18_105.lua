-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_sk18_105.lua
-- 10 cm sK 18 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 10 cm sK 18"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "10 cm sK 18"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 6.00
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 105, ShellType = "HE", MuzzleVelocity = 500, Mass = 13.2, LinearPenetration = 14, TNTEquivalent = 1.882, TracerColor = "white" },
	{ Caliber = 105, ShellType = "Smoke", MuzzleVelocity = 500, Mass = 15, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 110
ENT.PitchRate      = 20
ENT.YawRate        = 20
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(48, 64)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(0, -64)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 3.90
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/105mm_axis.wav"
ENT.ATReloadSound   = "big"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/sk18_105/sk18_105_affut_open.mdl"   -- flèches ouvertes ; sk18_105_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/sk18_105/sk18_105_berceau.mdl"
ENT.YawPos      = Vector(6.200, 0.330, 47.200)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/sk18_105/sk18_105_tube.mdl"
ENT.TurretPos   = Vector(-6.200, 0.000, 22.290)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/sk18_105/sk18_105_roues.mdl"
ENT.WheelsPos   = Vector(19.690, 0.000, 38.430)   -- essieu, repère de l'affût
ENT.HullMass    = 1500
ENT.YawMass     = 499
ENT.TurretMass  = 999
ENT.WheelsMass  = 333
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_01"
ENT.SightPos     = Vector(-5.250, 20.220, 4.610)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (2.6 u plus en avant, 7.9 u plus à gauche)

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

