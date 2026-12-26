-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m5_m6_76.lua
-- 3-inch Gun M5 (affût M6) — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 3-inch Gun M5 (affût M6)"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "M5"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 5.60
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 76, ShellType = "HE", MuzzleVelocity = 800, Mass = 5.8, LinearPenetration = 7, TNTEquivalent = 0.39, TracerColor = "white" },
	{ Caliber = 76, ShellType = "AP", MuzzleVelocity = 792, Mass = 6.8, Normalization = -1, TracerColor = "white" },
	{ Caliber = 76, ShellType = "APCBC", MuzzleVelocity = 792, Mass = 7, TNTEquivalent = 0.0637, Normalization = 4, TracerColor = "white" },
	{ Caliber = 76, ShellType = "Smoke", MuzzleVelocity = 274, Mass = 3.4, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 40
ENT.YawRate        = 40
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(66, 56)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-5, -56)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 4.00
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/76mm.wav"
ENT.ATReloadSound   = "medium"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/m5_m6_76/m5_m6_76_affut_open.mdl"   -- flèches ouvertes ; m5_m6_76_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/m5_m6_76/m5_m6_76_berceau.mdl"
ENT.YawPos      = Vector(11.760, -0.020, 22.780)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/m5_m6_76/m5_m6_76_tube.mdl"
ENT.TurretPos   = Vector(-11.760, 6.800, 18.670)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/m5_m6_76/m5_m6_76_roues.mdl"
ENT.WheelsPos   = Vector(16.020, 0.000, 22.770)   -- essieu, repère de l'affût
ENT.HullMass    = 994
ENT.YawMass     = 331
ENT.TurretMass  = 663
ENT.WheelsMass  = 221
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos     = Vector(32.810, 5.160, 10.880)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (46.0 u plus en avant)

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

