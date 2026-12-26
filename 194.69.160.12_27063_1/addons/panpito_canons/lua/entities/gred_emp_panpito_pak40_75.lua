-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_pak40_75.lua
-- 7,5 cm PaK 40 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 7,5 cm PaK 40"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "PaK 40"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast"
ENT.ShotInterval   = 5.90
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 75, ShellType = "HE", MuzzleVelocity = 550, Mass = 5.7, LinearPenetration = 10, TNTEquivalent = 0.686, TracerColor = "white" },
	{ Caliber = 75, ShellType = "APCBC", MuzzleVelocity = 790, Mass = 6.8, TNTEquivalent = 0.0289, Normalization = 4, TracerColor = "white" },
	{ Caliber = 75, ShellType = "APCR", MuzzleVelocity = 990, Mass = 4.2, Normalization = 1.5, CoreMass = 12.7, TracerColor = "white" },
	{ Caliber = 75, ShellType = "HEAT", MuzzleVelocity = 450, Mass = 4.4, LinearPenetration = 80, TNTEquivalent = 0.8721, TracerColor = "white" },
	{ Caliber = 75, ShellType = "Smoke", MuzzleVelocity = 423, Mass = 6.8, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 40
ENT.YawRate        = 40
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(22, 65)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -65)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 3.50
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/75mm_axis.wav"
ENT.ATReloadSound   = "medium"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/pak40_75/pak40_75_affut_open.mdl"   -- flèches ouvertes ; pak40_75_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/pak40_75/pak40_75_berceau.mdl"
ENT.YawPos      = Vector(-4.250, -0.020, 29.200)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/pak40_75/pak40_75_tube.mdl"
ENT.TurretPos   = Vector(4.250, 0.020, 18.250)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/pak40_75/pak40_75_roues.mdl"
ENT.WheelsPos   = Vector(12.700, 0.000, 25.750)   -- essieu, repère de l'affût
ENT.HullMass    = 641
ENT.YawMass     = 213
ENT.TurretMass  = 427
ENT.WheelsMass  = 150
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_german_canonsight_02"
ENT.SightPos     = Vector(10.950, 15.110, 4.110)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (26.0 u plus en avant)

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

