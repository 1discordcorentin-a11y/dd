-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m1_57.lua
-- 57 mm Gun M1 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 57 mm Gun M1"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "6pdr"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 4.50
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 57, ShellType = "HE", MuzzleVelocity = 807, Mass = 3, LinearPenetration = 4, TNTEquivalent = 0.153, TracerColor = "white" },
	{ Caliber = 57, ShellType = "AP", MuzzleVelocity = 853, Mass = 2.8, Normalization = -1, TracerColor = "white" },
	{ Caliber = 57, ShellType = "APC", MuzzleVelocity = 853, Mass = 2.87, Normalization = -1, TracerColor = "white" },
	{ Caliber = 57, ShellType = "APCBC", MuzzleVelocity = 801, Mass = 3.23, Normalization = 4, TracerColor = "white" },
	{ Caliber = 57, ShellType = "Smoke", MuzzleVelocity = 820, Mass = 3, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 50
ENT.YawRate        = 50
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(15, 90)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -90)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1
ENT.AnimPauseTime   = 0.3
ENT.AnimRestartTime = 2.00
ENT.ShellLoadTime   = 1.90
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/6pdr.wav"
ENT.ATReloadSound   = "small"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/m1_57/m1_57_affut_open.mdl"   -- flèches ouvertes ; m1_57_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/m1_57/m1_57_berceau.mdl"
ENT.YawPos      = Vector(-0.760, 0.000, 16.830)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/m1_57/m1_57_tube.mdl"
ENT.TurretPos   = Vector(0.760, 0.000, 17.020)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/m1_57/m1_57_roues.mdl"
ENT.WheelsPos   = Vector(4.730, 0.000, 17.110)   -- essieu, repère de l'affût
ENT.HullMass    = 600
ENT.YawMass     = 182
ENT.TurretMass  = 364
ENT.WheelsMass  = 150
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_british_canonsight_01"
ENT.SightPos     = Vector(7.600, 11.820, 4.130)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (28.0 u plus en avant)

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

