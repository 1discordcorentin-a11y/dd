-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m2a1_105.lua
-- 105 mm Howitzer M2A1 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 105 mm Howitzer M2A1"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "M2A1"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 5.30
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 105, ShellType = "HE", MuzzleVelocity = 472, Mass = 15, LinearPenetration = 26, TNTEquivalent = 2.18, TracerColor = "white" },
	{ Caliber = 105, ShellType = "HEAT", MuzzleVelocity = 381, Mass = 13, LinearPenetration = 130, TNTEquivalent = 1.61, TracerColor = "white" },
	{ Caliber = 105, ShellType = "WP", MuzzleVelocity = 472, Mass = 18.3, TracerColor = "white" },
	{ Caliber = 105, ShellType = "Smoke", MuzzleVelocity = 472, Mass = 18.3, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 30
ENT.YawRate        = 30
ENT.Spread         = 0.40
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(66, 56)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -56)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.6
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 4.40
ENT.ShellLoadTime   = 1.30
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/105mm.wav"
ENT.ATReloadSound   = "big"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/m2a1_105/m2a1_105_affut_open.mdl"   -- flèches ouvertes ; m2a1_105_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/m2a1_105/m2a1_105_berceau.mdl"
ENT.YawPos      = Vector(12.940, 0.000, 31.940)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/m2a1_105/m2a1_105_tube.mdl"
ENT.TurretPos   = Vector(-12.940, 7.300, 16.440)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/m2a1_105/m2a1_105_roues.mdl"
ENT.WheelsPos   = Vector(17.280, 0.000, 30.870)   -- essieu, repère de l'affût
ENT.HullMass    = 1017
ENT.YawMass     = 339
ENT.TurretMass  = 678
ENT.WheelsMass  = 226
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos     = Vector(37.300, 5.040, 10.880)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (34.0 u plus en avant)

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

