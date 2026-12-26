-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m1_155.lua
-- 155 mm Howitzer M1 (M114) — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 155 mm Howitzer M1 (M114)"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "M1 155"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 8.00
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 155, ShellType = "HE", MuzzleVelocity = 500, Mass = 37.84, LinearPenetration = 20.6, TNTEquivalent = 6.055, TracerColor = "white" },
	{ Caliber = 155, ShellType = "Smoke", MuzzleVelocity = 500, Mass = 43, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 220
ENT.PitchRate      = 30
ENT.YawRate        = 30
ENT.Spread         = 0.40
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(63, 25)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-2, -25)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1
ENT.AnimPauseTime   = 1
ENT.AnimRestartTime = 5.00
ENT.ShellLoadTime   = 2.00
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/155mm.wav"
ENT.ATReloadSound   = "big"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/m1_155/m1_155_affut_open.mdl"   -- flèches ouvertes ; m1_155_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/m1_155/m1_155_berceau.mdl"
ENT.YawPos      = Vector(24.790, -0.000, 46.810)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/m1_155/m1_155_tube.mdl"
ENT.TurretPos   = Vector(-24.790, 10.020, 22.920)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/m1_155/m1_155_roues.mdl"
ENT.WheelsPos   = Vector(24.650, 0.000, 38.760)   -- essieu, repère de l'affût
ENT.HullMass    = 1500
ENT.YawMass     = 500
ENT.TurretMass  = 1000
ENT.WheelsMass  = 333
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos     = Vector(26.180, 6.210, 4.000)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (40.0 u plus en avant, 2.1 u plus à gauche)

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

