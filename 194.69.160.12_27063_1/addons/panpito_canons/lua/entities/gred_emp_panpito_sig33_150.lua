-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_sig33_150.lua
-- 15 cm sIG 33 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 15 cm sIG 33"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "15 cm sIG 33"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 6.00
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 150, ShellType = "HE", MuzzleVelocity = 500, Mass = 37.84, LinearPenetration = 20, TNTEquivalent = 5.488, TracerColor = "white" },
	{ Caliber = 150, ShellType = "Smoke", MuzzleVelocity = 500, Mass = 43, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 110
ENT.PitchRate      = 20
ENT.YawRate        = 20
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(75, 11)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-4, -11)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 3.90
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/152mm.wav"
ENT.ATReloadSound   = "big"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/sig33_150/sig33_150_affut.mdl"
ENT.TurretModel = "models/panpito/canons/sig33_150/sig33_150_tube.mdl"
ENT.TurretPos   = Vector(0.000, 1.710, 49.110)   -- tourillons, repère du affût
ENT.WheelsModel = "models/panpito/canons/sig33_150/sig33_150_roues.mdl"
ENT.WheelsPos   = Vector(14.700, 0.000, 23.430)   -- essieu, repère de l'affût
ENT.HullMass    = 759
ENT.YawMass     = 253
ENT.TurretMass  = 506
ENT.WheelsMass  = 168
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = false   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_01"
ENT.SightPos     = Vector(28.050, 11.710, 6.500)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (10.0 u plus en avant)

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

