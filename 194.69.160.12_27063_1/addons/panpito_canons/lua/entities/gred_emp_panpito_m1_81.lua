-- oink.industries
-- lua source: addons/panpito_canons/lua/entities/gred_emp_panpito_m1_81.lua
-- 81 mm Mortar M1 — généré par forge-simfphys le 2026-10-27. Modifier la fiche TOML, pas ce fichier.
-- Crédit modèle : Modèle et textures : Call to Arms – Panpito: Ostfront (Barbedwire Studios / Digitalmindsoft), extraits pour l'usage du serveur LBDH.
AddCSLuaFile()

ENT.Type           = "anim"
ENT.Base           = "gred_emp_base"
ENT.Category       = "LBDH - Artillerie"
ENT.PrintName      = "[LBDH] 81 mm Mortar M1"
ENT.Author         = "LBDH (forge-simfphys)"
ENT.Spawnable      = true
ENT.AdminSpawnable = true
ENT.NameToPrint    = "M1 Mortar"

-- ===== Gameplay (section [gameplay] de la fiche) =====
ENT.MuzzleEffect   = "muzzleflash_mg42_3p"
ENT.ShotInterval   = 3.33
ENT.IsHowitzer     = false
ENT.AmmunitionTypes = {
	{ Caliber = 81, ShellType = "HE", MuzzleVelocity = 100, Mass = 4, TracerColor = "white" },
	{ Caliber = 81, ShellType = "WP", MuzzleVelocity = 100, Mass = 4, TracerColor = "white" },
	{ Caliber = 81, ShellType = "Smoke", MuzzleVelocity = 100, Mass = 4, TracerColor = "white" },
}
ENT.AddShootAngle  = 0
ENT.MaxUseDistance = 80
ENT.PitchRate      = 20
ENT.YawRate        = 20
ENT.Spread         = 400.00
ENT.Ammo           = -1
ENT.HP             = 200
ENT.MaxRotation    = Angle(90, 23)   -- élévation max, traverse droite
ENT.MinRotation    = Angle(-40, -23)  -- élévation min, traverse gauche

-- ===== Animations (séquences compilées dans le modèle du tube) =====
ENT.ShootAnim       = "shoot"
ENT.AnimPlayTime    = 1
ENT.AnimPauseTime   = 0
ENT.AnimRestartTime = 4.00
ENT.ShellLoadTime   = 1.50
ENT.ShellEjectTime  = 0.2
ENT.ShootSound      = "^gred_emp/common/mortar_fire.wav"
ENT.ATReloadSound   = "medium"

-- ===== Modèles et pivots (geometrie.json de la préparation) =====
ENT.HullModel   = "models/panpito/canons/m1_81/m1_81_affut.mdl"
ENT.TurretModel = "models/panpito/canons/m1_81/m1_81_tube.mdl"
ENT.TurretPos   = Vector(0.000, -0.000, 6.950)   -- tourillons, repère du affût
ENT.HullMass    = 600
ENT.YawMass     = 50
ENT.TurretMass  = 50
ENT.WheelsMass  = 150
ENT.EmplacementType = "Mortar"
ENT.DefaultPitch = 50   -- élévation de repos du tube (pose Panpito, bipied figé dans l'affût)
ENT.ToggleableCarriage = false   -- flèches repliables (séquence « legs » de l'affût)

function ENT:SpawnFunction(ply, tr, ClassName)
	if not tr.Hit then return end
	local ent = ents.Create(ClassName)
	ent:SetPos(tr.HitPos + tr.HitNormal * 1)
	ent.Owner = ply
	ent:Spawn()
	ent:Activate()
	return ent
end

