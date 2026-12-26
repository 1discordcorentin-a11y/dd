-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_doi_garand_scoped.lua
AddCSLuaFile()

SWEP.Base = "arc9_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Américain"

SWEP.PrintName = "M1 Garand Scoped"

SWEP.Class = "Rifle"

SWEP.Trivia = {
    Manufacturer = "Springfield Armory",
    Calibre = ".30-06 Springfield",
    Mechanism = "Gas-operated, rotating bolt",
    Origin = "United States of America",
    Year = "1936",
}

SWEP.Credits = {
    Author = "Arctic",
    Assets = "New World Interactive",
}

SWEP.Description = [[The greatest battle implement ever devised.]]

SWEP.ViewModel = "models/weapons/arc9_doi/c_garand.mdl"
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"

SWEP.ViewModelFOVBase = 60

SWEP.Slot = 3

SWEP.MirrorVMWM = true
SWEP.WorldModelOffset = {
    Pos = Vector(-5, 4, -6),
    TPIKPos = Vector(-5, 4, -6),
    Ang = Angle(-5, 0, 180),
    Scale = 1
}
SWEP.NoTPIKVMPos = true

SWEP.DefaultBodygroups = "0800000000000000000000"
SWEP.DefaultSkin = 1

-------------------------- DAMAGE PROFILE

SWEP.DamageMax = 60 -- Damage done at point blank range
SWEP.DamageMin = 40 -- Damage done at maximum range

SWEP.RangeMin = 0
SWEP.RangeMax = 9000

SWEP.ImpactForce = 8 -- Force that bullets apply on hit

SWEP.DamageRand = 0 -- Damage varies randomly per shot by this fraction. 0.1 = +- 10% damage per shot.

SWEP.Penetration = 17 -- Units of wood that can be penetrated by this gun.
SWEP.PenetrationDelta = 0.25 -- The damage multiplier after all penetration distance is spent.

SWEP.RicochetAngleMax = 45 -- Maximum angle at which a ricochet can occur. Between 1 and 90. Angle of 0 is impossible but would theoretically always ricochet.
SWEP.RicochetChance = 0.5 -- If the angle is right, what is the chance that a ricochet can occur?

SWEP.DamageType = DMG_BULLET -- The damage type of the gun.

SWEP.BodyDamageMults = {
    [HITGROUP_HEAD] = 2.5,
    [HITGROUP_CHEST] = 1.15,
    [HITGROUP_STOMACH] = 1.1,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
    [HITGROUP_LEFTLEG] = 0.75,
    [HITGROUP_RIGHTLEG] = 0.75,
}

-------------------------- PHYS BULLET BALLISTICS

SWEP.PhysBulletMuzzleVelocity = 2400 * 12 -- Physical bullet muzzle velocity in Hammer Units/second. 1 HU != 1 inch.

-------------------------- MAGAZINE

SWEP.Ammo = "ar2" -- What ammo type this gun uses.

SWEP.ChamberSize = 0 -- The amount of rounds this gun can chamber.
SWEP.ClipSize = 8 -- Self-explanatory.
SWEP.SupplyLimit = 6 -- Amount of magazines of ammo this gun can take from an ARC9 supply crate.

SWEP.ReloadWhileSprint = true -- This weapon can reload while the user is sprinting.
SWEP.ReloadInSights = false -- This weapon can aim down sights while reloading.

SWEP.BarrelLength = 32

SWEP.DryFireDelay = 0.25
-------------------------- FIREMODES

SWEP.RPM = 500

SWEP.Firemodes = {
    {
        Mode = 1,
    }
}

SWEP.TriggerDelay = true
SWEP.TriggerDelayTime = 60 / 750 / 2
SWEP.TriggerDelayCancellable = false
SWEP.TriggerDelayRepeat = true
SWEP.TriggerStartFireAnim = true

-------------------------- RECOIL

SWEP.Recoil = 2

SWEP.RecoilUp = 1 -- Multiplier for vertical recoil
SWEP.RecoilSide = 0.75 -- Multiplier for vertical recoil

SWEP.RecoilRandomUp = 0.25
SWEP.RecoilRandomSide = 0.25

SWEP.RecoilAutoControl = 1 -- Multiplier for automatic recoil control.

SWEP.RecoilPatternDrift = 60

-------------------------- SPREAD

SWEP.Spread = 0 -- And so it shall be.

-------------------------- HANDLING

SWEP.FreeAimRadius = 15
SWEP.FreeAimRadiusMultSights = 0

SWEP.Sway = 0.75
SWEP.SwayMultSights = 0.1
SWEP.SwayMultMove = 1.5

SWEP.AimDownSightsTime = 0.42 -- How long it takes to go from hip fire to aiming down sights.
SWEP.SprintToFireTime = 0.42 -- How long it takes to go from sprinting to being able to fire.

SWEP.SpeedMult = 0.92

-------------------------- SOUNDS

SWEP.ShootVolume = 125
SWEP.ShootVolumeActual = 1
SWEP.ShootPitch = 100
SWEP.ShootPitchVariation = 0.05

SWEP.ShootSound = "weapons/arc9_doi/garand/garand_fp.wav"
SWEP.DistantShootSound = "weapons/arc9_doi/garand/garand_dist.wav"
SWEP.ShootSoundUBGL = "weapons/arc9_doi/garand/garand_gl_fp.wav"

SWEP.DryFireSound = "weapons/arc9_doi/garand/handling/garand_empty.wav"
SWEP.DryFireSingleAction = false

SWEP.EnterSightsSound = ARC9DOI.AimIn
SWEP.ExitSightsSound = ARC9DOI.AimOut

-------------------------- EFFECTS

SWEP.MuzzleParticle = "muzzleflash_1" -- Used for some muzzle effects.

SWEP.AfterShotEffect = "arc9_aftershoteffect"
SWEP.AfterShotParticle = nil -- Particle to spawn after shooting

SWEP.ShellModel = "models/weapons/arc9_doi/shells/762x51.mdl"
SWEP.ShellScale = 1.3

SWEP.ShellSmoke = true

SWEP.MuzzleEffectQCA = 1 -- QC Attachment that controls muzzle effect.
SWEP.CaseEffectQCA = 2 -- QC Attachment for shell ejection.
SWEP.CamQCA = 4
SWEP.CamCoolView = false -- Enable to use procedural camera movement. Set CamQCA to muzzle QCA or something.

SWEP.BulletBones = {
    [0] = "Bullet_1",
    [1] = "Bullet_1",
    [2] = "Bullets",
}

-------------------------- POSITIONS

SWEP.IronSights = {
    Pos = Vector(-3.2, -5, 1.475),
    Ang = Angle(0, -0.5, 0),
    Magnification = 1,
    ViewModelFOV = 60
}

SWEP.SightMidPoint = { -- Where the gun should be at the middle of it's irons
    Pos = Vector(0, 0, 0),
    Ang = Angle(0, 0, 15),
}

SWEP.ActivePos = Vector(0, 0, 0)
SWEP.ActiveAng = Angle(0, 0, 0)

SWEP.MovingPos = Vector(0, -2, 0)
SWEP.MovingAng = Angle(0, 0, 0)

-- Position when crouching
SWEP.CrouchPos = Vector(-1, 0, 1.5)
SWEP.CrouchAng = Angle(0, 0, 0)

-- Position when sprinting or safe
SWEP.RestPos = Vector(5, 2, 1)
SWEP.RestAng = Angle(45, -15, 0)


SWEP.HolsterPos = Vector(0, 0, -5)
SWEP.HolsterAng = Angle(0, -15, 25)

SWEP.SprintMidPoint = {
    Pos = Vector(4, 0, -4),
    Ang = Angle(0, 0, 0)
}

-- Position for customizing
SWEP.CustomizeAng = Angle(90, 0, 0)
SWEP.CustomizePos = Vector(20, 42, 4)
SWEP.CustomizeRotateAnchor = Vector(15, -3.01, -3)

SWEP.CustomizeSnapshotFOV = 90
SWEP.CustomizeSnapshotPos = Vector(0, 8, 4)
SWEP.CustomizeSnapshotAng = Angle(0, 0, 0)
SWEP.CustomizeNoRotate = false

SWEP.BipodPos = Vector(0, 0, 0)
SWEP.BipodAng = Angle(0, 0, 0)

SWEP.PeekPos = Vector(2, 0, -2)
SWEP.PeekAng = Angle(0, 0, 0)

SWEP.HeightOverBore = 1

-------------------------- HoldTypes

SWEP.HoldType = "ar2"
SWEP.HoldTypeSprint = "passive"
SWEP.HoldTypeHolstered = nil
SWEP.HoldTypeSights = "ar2"
SWEP.HoldTypeCustomize = "slam"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_AR2
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_MAGIC
SWEP.NonTPIKAnimReload = ACT_HL2MP_GESTURE_RELOAD_AR2
SWEP.AnimDraw = false
SWEP.AnimMelee = ACT_GMOD_GESTURE_MELEE_SHOVE_2HAND

local path = "weapons/arc9_doi/garand/handling/garand_"

local ping = {
    path .. "ping_01.wav",
    path .. "ping_02.wav",
    path .. "ping_03.wav",
    path .. "ping_04.wav",
    path .. "ping_05.wav",
}

SWEP.HideBones = {
    "Clip_GL",
    "Clip_GL_Round",
    "Clip",
    "Menu_Bullets",
    "GL_Round"
}

SWEP.Animations = {
    ["idle"] = { Source = "base_idle" },
    ["idle_empty"] = { Source = "empty_idle" },
    ["fire"] = { Mult = 0.667, Source = {
        "base_fire_1",
        "base_fire_2",
    } },
    ["fire_iron"] = { Mult = 0.667, Source = {
        "iron_fire_1",
        "iron_fire_2",
        "iron_fire_3",
    } },
    ["fire_empty"] = { Mult = 1, Source = "base_fire_last", EventTable = {
        {t = 0, s = ping}
    } },
    ["fire_iron_empty"] = { Mult = 1, Source = "iron_fire_last", EventTable = {
        {t = 0, s = ping}
    } },
    ["dryfire"] = { Source = "base_dryfire" },
    ["dryfire_iron"] = { Source = "iron_dryfire" },
    ["bash"] = { Source = "base_melee_end" },
    ["bash_empty"] = { Source = "base_melee_end_empty" },
    ["reload"] = { Source = "base_reloadfull", MinProgress = 0.75, MagSwapTime = 2, EventTable = {
        {t = 18 / 31.5, s = path .. "magrelease.wav"},
        {t = 32 / 31.5, s = path .. "boltback.wav"},
        {t = 35 / 31.5, s = path .. "magout.wav"},
        {t = 50 / 31.5, s = path .. "magfetch.wav"},
        {t = 93 / 31.5, s = path .. "magin.wav"},
        {t = 110 / 31.5, s = path .. "maghit.wav"},
        {t = 120 / 31.5, s = path .. "boltrelease.wav"},
        {t = 137 / 31.5, s = path .. "rattle.wav"},
    } },
    ["reload_empty"] = { Source = "base_reloadempty", MinProgress = 0.75, MagSwapTime = 0, EventTable = {
        {t = 1 / 31.5, s = path .. "magfetch.wav"},
        {t = 47 / 31.5, s = path .. "magin.wav"},
        {t = 65 / 31.5, s = path .. "maghit.wav"},
        {t = 72 / 31.5, s = path .. "boltrelease.wav"},
        {t = 92 / 31.5, s = path .. "rattle.wav"},
    } },
    ["draw"] = { Source = "base_draw", EventTable = {
        {t = 0, s = ARC9DOI.Draw},
    } },
    ["holster"] = { Source = "base_holster", EventTable = {
        {t = 0, s = ARC9DOI.Holster},
    } },
    ["draw_empty"] = { Source = "base_draw_empty", EventTable = {
        {t = 0, s = ARC9DOI.Draw},
    } },
    ["holster_empty"] = { Source = "base_holster_empty", EventTable = {
        {t = 0, s = ARC9DOI.Holster},
    } },
    ["fire_ubgl"] = { Source = "glsetup_fire" },
    ["fire_iron_ubgl"] = { Source = "glsetup_iron_fire" },
    ["enter_ubgl"] = { Source = "glsetup_in", RestoreAmmo = 1, EventTable = {
        {t = 18 / 33.5, s = path .. "magrelease.wav"},
        {t = 32 / 33.5, s = path .. "boltback.wav"},
        {t = 35 / 33.5, s = path .. "magout.wav"},
        {t = 50 / 33.5, s = path .. "magfetch.wav"},
        {t = 94 / 33.5, s = path .. "magin.wav"},
        {t = 110 / 33.5, s = path .. "maghit.wav"},
        {t = 121 / 33.5, s = path .. "boltrelease.wav"},
        {t = 153 / 33.5, s = path .. "rattle.wav"},
        {t = 194 / 33.5, s = path .. "gl_load1.wav"},
        {t = 204 / 33.5, s = path .. "gl_load2.wav"},
        {t = 245 / 33.5, s = path .. "shoulder.wav"},
    } },
    ["exit_ubgl"] = { Source = "glsetup_out", EventTable = {
        {t = 12 / 33.5, s = path .. "rattle.wav"},
        {t = 36 / 33.5, s = path .. "gl_remove.wav"},
        {t = 81 / 33.5, s = path .. "rattle.wav"},
        {t = 108 / 33.5, s = path .. "shoulder.wav"},
    } },
    ["exit_ubgl_glempty"] = { Source = "glsetup_out_empty", EventTable = {
        {t = 19 / 30.5, s = path .. "boltrelease.wav"},
        {t = 21 / 30.5, s = path .. "boltback.wav"},
        {t = 28 / 30.5, s = path .. "boltforward.wav"},
        {t = 32 / 30.5, s = path .. "boltlatch.wav"},
    } },
    ["idle_ubgl"] = { Source = "glsetup_idle" },
    ["idle_ubgl_glempty"] = { Source = "glsetup_idle_empty" },
    ["reload_ubgl"] = { Source = "glsetup_reload", EventTable = {
        {t = 17 / 33.5, s = path .. "rattle.wav"},
        {t = 54 / 33.5, s = path .. "gl_load1.wav"},
        {t = 63 / 33.5, s = path .. "gl_load2.wav"},
        {t = 166 / 33.5, s = path .. "rattle.wav"},
        {t = 113 / 33.5, s = path .. "shoulder.wav"},
    }  },
}

-------------------------- ATTACHMENTS

SWEP.CustomCamoTexture = "vgui/black"
SWEP.CustomCamoScale = 1
SWEP.CustomCamoScale_Priority = 2
SWEP.CustomBlendFactor = 1

SWEP.AttachmentElements = {
    ["camo"] = {
        Skin = 1
    },
    ["doi_perk_sling"] = {
        Bodygroups = {
            {4, 1}
        }
    },
    ["doi_perk_gl"] = {
        Bodygroups = {
            {3, 1}
        }
    },
    ["doi_perk_bayonet"] = {
        Bodygroups = {
            {2, 1}
        }
    }
}

SWEP.Hook_ModifyBodygroups = function(self, data)
    local mdl = data.model

    if self:HasElement("camo") then
        mdl:SetSkin(5)
        if self:HasElement("doi_perk_reload") then
            mdl:SetSkin(4)
        end
    else
        if self:HasElement("doi_perk_stock") then
            if self:HasElement("doi_perk_reload") then
                mdl:SetSkin(0)
            else
                mdl:SetSkin(2)
            end
        else
            if self:HasElement("doi_perk_reload") then
                mdl:SetSkin(3)
            else
                mdl:SetSkin(1)
            end
        end
    end

    local clip1 = self:GetLoadedRounds()
    clip1 = math.min(clip1, 8)

    mdl:SetBodygroup(1, clip1)
end

SWEP.Attachments = {
    {
        PrintName = "OPTIC",
        Category = "doi_optic_garand",
        Bone = "Weapon",
        Pos = Vector(0, -9, 3.65),
        Ang = Angle(0, -90, 0),
        KeepBaseIrons = true,
        ExcludeElements = {"doi_perk_gl"}
    },
    {
        PrintName = "BARREL",
        Category = {"doi_perk_bayonet"},
        Bone = "Weapon",
        Pos = Vector(0, 20, 3),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "AMMO",
        Category = {"doi_perk_sc_bullets", "doi_perk_he_bullets"},
        Bone = "Weapon",
        Pos = Vector(0, -6, 1),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "RECEIVER",
        Category = {"doi_perk_reload", "doi_perk_recoil"},
        Bone = "Weapon",
        Pos = Vector(0, -3, 3),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "REAR",
        Category = {"doi_perk_sling", "doi_perk_stock"},
        Bone = "Weapon",
        Pos = Vector(0, -20, -1),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "CHARM",
        Hidden = true, -- LBDH : accessoires hors RP retires du catalogue
        Category = "charm",
        Bone = "Weapon",
        Pos = Vector(1.05, -5, 1.5),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "FINITION",
        Category = {"lbdh_finition_fusil", "lbdh_skin_garand"},
        CosmeticOnly = true, -- LBDH : reserve Platinum, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "PEINTURE",
        Category = "universal_camo",
        InstalledElements = {"camo"},
        CosmeticOnly = true, -- LBDH : reserve Platinum, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "CAMOUFLAGE",
        Category = "lbdh_feuillage_garand",
        Bone = "Weapon",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : feuillage 3D des caisses (modele attache a l'os du bois)
    },
    {
        PrintName = "MARQUAGE",
        Category = "lbdh_marquage_garand",
        Bone = "Weapon",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : insigne ou poincon des caisses (decalque attache a l'os de la crosse)
    },
}
