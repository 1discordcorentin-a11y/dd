-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_longtom_155.lua
-- 155 mm Gun M1A1 « Long Tom » — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 155 mm Gun M1A1 « Long Tom »"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "Long Tom"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 10.00
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 155, ShellType = "HE", MuzzleVelocity = 500, Mass = 37.84, LinearPenetration = 20.6, TNTEquivalent = 6.055, TracerColor = "white" },
	{ Caliber = 155, ShellType = "Smoke", MuzzleVelocity = 500, Mass = 43, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 280
ENT.PitchRate      = 25
ENT.YawRate        = 25
ENT.Spread         = 0.30
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(65, 30)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-2, -30)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1
ENT.AnimPauseTime   = 1
ENT.AnimRestartTime = 6.00
ENT.ShellLoadTime   = 2.40
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/155mm.wav"
ENT.ATReloadSound   = "big"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/longtom_155/longtom_155_affut_open.mdl"   -- flèches ouvertes ; longtom_155_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/longtom_155/longtom_155_berceau.mdl"
ENT.YawPos      = Vector(0.000, 0.000, 33.390)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/longtom_155/longtom_155_tube.mdl"
ENT.TurretPos   = Vector(0.000, 0.000, 43.600)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/longtom_155/longtom_155_roues.mdl"
ENT.WheelsPos   = Vector(80.090, 0.000, 33.390)   -- essieu, repère de l'affût
ENT.HullMass    = 1500
ENT.YawMass     = 500
ENT.TurretMass  = 1000
ENT.WheelsMass  = 333
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos     = Vector(4.210, 24.740, 5.080)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (25.8 u plus en avant, 10.8 u plus à gauche)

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

