-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_lbdh_long_tom_155.lua
-- 155 mm Long Tom M1 — généré par forge-simfphys le 2026-10-24. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : This work is based on "M59 "Long Tom" 155mm (WARNO)" (https://sketchfab.com/3d-models/m59-long-tom-155mm-warno-d766fdf9971b4c7cbaf9bdae105ee95e) by KojfDiscord (https://sketchfab.com/KojfDiscord) licensed under CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/)
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 155 mm Long Tom M1"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "Long Tom"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "gred_arti_muzzle_blast_alt"
ENT.ShotInterval   = 10.00
ENT.IsHowitzer     = true
ENT.AmmunitionTypes = {
	{ Caliber = 155, ShellType = "HE", MuzzleVelocity = 853, Mass = 43.1, TNTEquivalent = 6.900, LinearPenetration = 54, TracerColor = "white" },
	{ Caliber = 155, ShellType = "Smoke", MuzzleVelocity = 853, Mass = 43.1, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 280
ENT.PitchRate      = 25
ENT.YawRate        = 25
ENT.Spread         = 0.30
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(63, 30)   -- élévation max, traverse droite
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
ENT.HullModel   = "models/lbdh/canons/long_tom_155/long_tom_155_affut_open.mdl"   -- flèches ouvertes ; long_tom_155_affut_closed.mdl = flèches fermées (remorquage)
ENT.YawModel    = "models/lbdh/canons/long_tom_155/long_tom_155_berceau.mdl"
ENT.YawPos      = Vector(20.730, 0.000, 33.490)   -- pivot de traverse, repère de l'affût
ENT.TurretModel = "models/lbdh/canons/long_tom_155/long_tom_155_tube.mdl"
ENT.TurretPos   = Vector(-20.730, 0.000, 43.470)   -- tourillons, repère du berceau
ENT.WheelsModel = "models/lbdh/canons/long_tom_155/long_tom_155_roues.mdl"
ENT.WheelsPos   = Vector(85.130, 0.000, 25.720)   -- essieu, repère de l'affût
ENT.HullMass    = 1500
ENT.YawMass     = 500
ENT.TurretMass  = 1000
ENT.WheelsMass  = 333
ENT.EmplacementType = "Cannon"
ENT.ToggleableCarriage = true   -- flèches repliables (séquence « legs » de l'affût)
ENT.MaxViewModes = 1
ENT.SightTexture = "gredwitch/overlay_american_canonsight_01"
ENT.SightPos     = Vector(12.120, 19.870, 10.200)   -- repère du tube ; placé automatiquement hors de ce qui masquait la vue (40.0 u plus en avant, 6.3 u plus à gauche)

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

