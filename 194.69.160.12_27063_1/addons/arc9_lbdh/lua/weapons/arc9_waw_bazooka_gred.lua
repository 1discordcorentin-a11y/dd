-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_waw_bazooka_gred.lua
AddCSLuaFile()

SWEP.Base = "arc9_waw_bazooka"
SWEP.Spawnable = true
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Américain"
SWEP.PrintName = "M9A1 \"Bazooka\" [Gredwitch]"
SWEP.Description = [[M9A1 Bazooka compatible Gredwitch Base - Dégâts sur véhicules simfphys et chars Gredwitch.]]

-- Désactiver le projectile ARC9 par défaut
SWEP.ShootEnt = false
SWEP.ShootEntForce = 0
SWEP.NoShootEnt = true

-- Configuration obus Gredwitch (M9A1 Bazooka - roquette M6A3 de 60mm, charge creuse)
SWEP.GredShell = {
    Caliber = 60,
    ShellType = "APCBC",
    MuzzleVelocity = 100,            -- 82 m/s historique
    Mass = 1.6,                      -- 1.6 kg
    TNTEquivalent = 0.31,            -- ~310 g de pentolite
    LinearPenetration = 100,         -- ~100 mm de pénétration
    TracerColor = "white",
}

SWEP.GredCooldown = 1                -- garde-fou anti double tir, en secondes

function SWEP:ShootGredShell()
    if CLIENT then return end
    if not gred or not gred.CreateShell then
        print("[Gredwitch Compat] ERREUR: Gredwitch Base non installé!")
        return
    end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    -- Position et angle de tir depuis le canon
    local pos = owner:EyePos() + owner:EyeAngles():Forward() * 40
    local ang = owner:EyeAngles()

    -- Créer l'obus Gredwitch
    local shell = gred.CreateShell(
        pos,                                 -- Position
        ang,                                 -- Angle
        owner,                               -- Attacker
        {self, owner},                       -- Entities (pour NoCollide)
        self.GredShell.Caliber,              -- Caliber
        self.GredShell.ShellType,            -- ShellType
        self.GredShell.MuzzleVelocity,       -- MuzzleVelocity
        self.GredShell.Mass,                 -- Mass
        self.GredShell.TracerColor,          -- TracerColor
        nil,                                 -- CustomDamage
        nil,                                 -- CallBack
        self.GredShell.TNTEquivalent,        -- TNTEquivalent
        nil,                                 -- ExplosiveMass
        self.GredShell.LinearPenetration,    -- LinearPenetration
        nil,                                 -- Normalization
        nil                                  -- CoreMass
    )

    if IsValid(shell) then
        shell:Launch()
    end
end

-- Override PrimaryAttack pour tirer l'obus Gredwitch
function SWEP:PrimaryAttack()
    -- Vérifier si on a des munitions
    if self:Clip1() <= 0 then return end

    -- Cooldown pour éviter les tirs multiples
    if self.NextGredShot and CurTime() < self.NextGredShot then return end
    self.NextGredShot = CurTime() + self.GredCooldown

    -- Appeler la fonction de base pour les animations/sons
    self.BaseClass.PrimaryAttack(self)

    -- Tirer l'obus Gredwitch (une seule fois)
    self:ShootGredShell()
end

-- Bloquer le projectile ARC9
function SWEP:ShootRocket()
    return
end

function SWEP:FireRocket()
    return
end

function SWEP:DoProjectileAttack()
    return
end

