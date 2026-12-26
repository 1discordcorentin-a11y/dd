-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_doi_panzerschreck_gred.lua
AddCSLuaFile()

SWEP.Base = "arc9_doi_panzerschreck"
SWEP.Spawnable = true
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Allemand"
SWEP.PrintName = "Panzerschreck [Gredwitch]"
SWEP.Description = [[Panzerschreck compatible Gredwitch Base - Dégâts sur véhicules simfphys et chars Gredwitch.]]

-- Désactiver le projectile ARC9 par défaut
SWEP.ShootEnt = false
SWEP.ShootEntForce = 0
SWEP.NoShootEnt = true

-- Configuration obus Gredwitch (RPzB 54 Panzerschreck - 88mm HEAT)
SWEP.GredShell = {
    Caliber = 88,
    ShellType = "HEAT",
    MuzzleVelocity = 110,           -- 110 m/s historique
    Mass = 3.3,                      -- 3.3 kg
    TNTEquivalent = 1.7,           -- 660g de charge creuse
    LinearPenetration = 160,         -- 160mm de pénétration
    TracerColor = "white",
}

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
        {self},                              -- Entities (pour NoCollide)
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
    self.NextGredShot = CurTime() + 1
    
    -- Appeler la fonction de base pour les animations/sons
    self.BaseClass.PrimaryAttack(self)
    
    -- Tirer l'obus Gredwitch (une seule fois)
    self:ShootGredShell()
end

-- Bloquer le projectile ARC9
function SWEP:ShootRocket()
    -- Ne rien faire - on utilise ShootGredShell à la place
    return
end

function SWEP:FireRocket()
    -- Ne rien faire - on utilise ShootGredShell à la place
    return
end

function SWEP:DoProjectileAttack()
    -- Ne rien faire - on utilise ShootGredShell à la place
    return
end

