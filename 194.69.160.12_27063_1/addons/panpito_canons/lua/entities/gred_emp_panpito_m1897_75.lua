-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m1897_75.lua
-- 75 mm M1897A4 — généré par forge-simfphys le 2026-10-26. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 75 mm M1897A4"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "75 mm M1897A4"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast"
ENT.ShotInterval   = 6.00
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 75, ShellType = "HE", MuzzleVelocity = 500, Mass = 5.72, LinearPenetration = 10, TNTEquivalent = 0.686, TracerColor = "white" },
	{ Caliber = 75, ShellType = "Smoke", MuzzleVelocity = 500, Mass = 6.5, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 20
ENT.YawRate        = 20
ENT.Spread         = 0.10
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(45, 60)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-10, -60)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1.3
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 3.90
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/75mm.wav"
ENT.ATReloadSound   = "medium"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/m1897_75/m1897_75_affut_open.mdl"   -- flèches ouvertes ; m1897_75_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/panpito/canons/m1897_75/m1897_75_berceau.mdl"
ENT.YawPos      = Vector(13.270, 0.000, 35.630)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/panpito/canons/m1897_75/m1897_75_tube.mdl"
ENT.TurretPos   = Vector(-13.270, 0.000, 22.310)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/panpito/canons/m1897_75/m1897_75_roues.mdl"
ENT.WheelsPos   = Vector(16.890, 0.000, 29.580)   -- essieu, repère de l'affût
ENT.HullMass    = 675
ENT.YawMass     = 225
ENT.TurretMass  = 450
ENT.WheelsMass  = 150
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos     = Vector(15.910, 11.940, 4.230)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (20.0 u plus en avant)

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

