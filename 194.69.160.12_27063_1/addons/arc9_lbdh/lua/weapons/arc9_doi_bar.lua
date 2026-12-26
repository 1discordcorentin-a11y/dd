-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_doi_bar.lua
AddCSLuaFile()

SWEP.Base = "arc9_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Américain"

SWEP.PrintName = "BAR"

SWEP.Class = "Rifles"

SWEP.Trivia = {
    Manufacturer = "Colt's Patent Firearms Manufacturing Company",
    Calibre = ".30-06 Springfield",
    Mechanism = "Gas-operated, Rising Bolt Lock",
    Origin = "United States",
    Year = "1917"
}

SWEP.Credits = {
    Author = "Arctic",
    Assets = "New World Interactive",
}

SWEP.Description = [[Automatic rifle used by American forces with a dual fire rate feature.]]

SWEP.ViewModel = "models/weapons/arc9_doi/c_bar.mdl"
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"

SWEP.ViewModelFOVBase = 60

SWEP.Slot = 3

SWEP.MirrorVMWM = true
SWEP.WorldModelOffset = {
    Pos = Vector(-3, 3.5, -7),
    TPIKPos = Vector(-3, 3.5, -7),
    Ang = Angle(-5, 0, 180),
    Scale = 1
}
SWEP.NoTPIKVMPos = true

SWEP.DefaultBodygroups = "0000000000000000000000"
SWEP.DefaultSkin = 0

-------------------------- DAMAGE PROFILE

SWEP.DamageMax = 58 -- Damage done at point blank range
SWEP.DamageMin = 40 -- Damage done at maximum range

SWEP.RangeMin = 0
SWEP.RangeMax = 4750

SWEP.ImpactForce = 8 -- Force that bullets apply on hit

SWEP.DamageRand = 0 -- Damage varies randomly per shot by this fraction. 0.1 = +- 10% damage per shot.

SWEP.Penetration = 20 -- Units of wood that can be penetrated by this gun.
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

SWEP.PhysBulletMuzzleVelocity = 2822 * 12 -- Physical bullet muzzle velocity in Hammer Units/second. 1 HU != 1 inch.

-------------------------- MAGAZINE

SWEP.Ammo = "ar2" -- What ammo type this gun uses.

SWEP.ChamberSize = 0 -- The amount of rounds this gun can chamber.
SWEP.ClipSize = 20 -- Self-explanatory.
SWEP.SupplyLimit = 6 -- Amount of magazines of ammo this gun can take from an ARC9 supply crate.

SWEP.ReloadWhileSprint = true -- This weapon can reload while the user is sprinting.
SWEP.ReloadInSights = false -- This weapon can aim down sights while reloading.

SWEP.BarrelLength = 32

SWEP.DryFireDelay = 0.25
-------------------------- FIREMODES

SWEP.RPM = 640

SWEP.Firemodes = {
    {
        Mode = -1,
        PrintName = "FAST"
    },
    {
        Mode = -1,
        RPM = 300,
        PrintName = "SLOW",
        DamageMult = 1.25
    },
}

-------------------------- RECOIL

SWEP.Recoil = 2.5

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

SWEP.AimDownSightsTime = 0.40 -- How long it takes to go from hip fire to aiming down sights.
SWEP.SprintToFireTime = 0.45 -- How long it takes to go from sprinting to being able to fire.

SWEP.SpeedMult = 0.9

-------------------------- SOUNDS

SWEP.ShootVolume = 125
SWEP.ShootVolumeActual = 1
SWEP.ShootPitch = 100
SWEP.ShootPitchVariation = 0.05

SWEP.ShootSound = "weapons/arc9_doi/bar/bar_fp.wav"
SWEP.DistantShootSound = "weapons/arc9_doi/bar/bar_dist.wav"

SWEP.DryFireSound = "weapons/arc9_doi/bar/handling/bar_empty.wav"
SWEP.DryFireSingleAction = false

SWEP.EnterSightsSound = ARC9DOI.AimIn
SWEP.ExitSightsSound = ARC9DOI.AimOut

SWEP.HookP_TranslateSound = function(self, data)
    if data.name == "shootsound" then
        data.channel = CHAN_AUTO
    end

    return data
end

-------------------------- EFFECTS

SWEP.MuzzleParticle = "muzzleflash_1" -- Used for some muzzle effects.

SWEP.AfterShotEffect = "arc9_aftershoteffect"
SWEP.AfterShotParticle = nil -- Particle to spawn after shooting

SWEP.ShellModel = "models/weapons/arc9_doi/shells/762x51.mdl"
SWEP.ShellScale = 1.3

SWEP.ShellSmoke = true

SWEP.MuzzleEffectQCA = 1 -- QC Attachment that controls muzzle effect.
SWEP.CaseEffectQCA = 2 -- QC Attachment for shell ejection.
SWEP.CamQCA = 5
SWEP.CamCoolView = false -- Enable to use procedural camera movement. Set CamQCA to muzzle QCA or something.

-------------------------- POSITIONS

SWEP.IronSights = {
    Pos = Vector(-2.125, 0, 1.45) * 1.3,
    Ang = Angle(0, -0.25, 0),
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

-------------------------- Bipod

SWEP.Bipod = true
SWEP.RecoilUpMultBipod = 0.1
SWEP.SwayMultBipod = 0.1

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

local path = "weapons/arc9_doi/bar/handling/bar_"

SWEP.Animations = {
    ["idle"] = { Source = "base_idle", Time = 1.9 },
    ["idle_iron"] = { Source = "base_idle" },
    ["idle_empty"] = { Source = "empty_idle", Time = 1.9 },
    ["idle_iron_empty"] = { Source = "iron_idle_empty" },
    ["fire"] = { Source = {
        "base_fire_1",
        "base_fire_2"
    } },
    ["fire_iron"] = { Source = {
        "iron_fire_1",
        "iron_fire_2"
    } },
    ["dryfire"] = { Source = "base_dryfire" },
    ["dryfire_iron"] = { Source = "iron_dryfire" },
    ["trigger"] = { Source = "base_dryfire", EventTable = {
        {t = 0, s = path .. "empty.wav"}
    } },
    ["trigger_iron"] = { Source = "iron_dryfire", EventTable = {
        {t = 0, s = path .. "empty.wav"}
    } },
    ["bash"] = { Source = "base_melee_bash" },
    ["firemode"] = { Source = "base_fireselect" },
    ["reload"] = { Source = "base_reloadfull", MinProgress = 0.75, MagSwapTime = 2, EventTable = {
        {t = 17 / 33, s = path .. "magrelease.wav"},
        {t = 30 / 33, s = path .. "magout.wav"},
        {t = 35 / 33, s = path .. "fetchmag.wav"},
        {t = 91 / 33, s = path .. "magin.wav"},
        {t = 116 / 33, s = path .. "mag_hit.wav"},
        {t = 134 / 33, s = path .. "rattle.wav"},
    } },
    ["reload_empty"] = { Source = "base_reloadempty", MinProgress = 0.75, MagSwapTime = 2, EventTable = {
        {t = 28 / 33, s = path .. "boltback.wav"},
        {t = 39 / 33, s = path .. "boltrelease.wav"},
        {t = 62 / 33, s = path .. "magrelease.wav"},
        {t = 74 / 33, s = path .. "magout.wav"},
        {t = 79 / 33, s = path .. "fetchmag.wav"},
        {t = 133 / 33, s = path .. "magin.wav"},
        {t = 161 / 33, s = path .. "mag_hit.wav"},
        {t = 179 / 33, s = path .. "rattle.wav"},
    } },
    ["ready"] = { Source = "base_ready", MinProgress = 0.75, FireASAP = true, EventTable = {
        {t = 0 / 31, s = ARC9DOI.Draw},
        {t = 28 / 31, s = path .. "boltback.wav"},
        {t = 38 / 31, s = path .. "boltrelease.wav"},
        {t = 59 / 31, s = path .. "rattle.wav"},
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
    ["enter_bipod"] = { Source = "deployed_in", EventTable = {
        {t = 8 / 36, s = path .. "deploygroundhit.wav"},
        {t = 46 / 36, s = path .. "rattle.wav"},
        {t = 65 / 36, s = path .. "shoulder_weapon.wav"},
    } },
    ["exit_bipod"] = { Source = "deployed_out", EventTable = {
        {t = 25 / 36, s = path .. "rattle.wav"},
        {t = 39 / 36, s = path .. "shoulder_weapon.wav"},
    } },
    ["enter_bipod_empty"] = { Source = "deployed_in_empty", EventTable = {
        {t = 8 / 36, s = path .. "deploygroundhit.wav"},
        {t = 46 / 36, s = path .. "rattle.wav"},
        {t = 65 / 36, s = path .. "shoulder_weapon.wav"},
    } },
    ["exit_bipod_empty"] = { Source = "deployed_out_empty", EventTable = {
        {t = 25 / 36, s = path .. "rattle.wav"},
        {t = 39 / 36, s = path .. "shoulder_weapon.wav"},
    } },
    ["idle_bipod"] = { Source = "deployed_idle" },
    ["idle_iron_bipod"] = { Source = "deployed_iron_idle" },
    ["idle_bipod_empty"] = { Source = "deployed_idle_empty" },
    ["idle_iron_bipod_empty"] = { Source = "deployed_iron_idle_empty" },
    ["fire_bipod"] = { Source = {
        "deployed_fire_1",
        "deployed_fire_2"
    } },
    ["fire_iron_bipod"] = { Source = {
        "deployed_iron_fire_1",
        "deployed_iron_fire_2"
    } },
    ["dryfire_bipod"] = { Source = "deployed_dryfire" },
    ["dryfire_iron_bipod"] = { Source = "deployed_iron_dryfire" },
    ["firemode_bipod"] = { Source = "deployed_fireselect" },
    ["trigger_bipod"] = { Source = "deployed_dryfire", EventTable = {
        {t = 0, s = path .. "empty.wav"}
    } },
    ["trigger_iron_bipod"] = { Source = "deployed_iron_dryfire", EventTable = {
        {t = 0, s = path .. "empty.wav"}
    } },
    ["reload_bipod"] = { Source = "deployed_reload", MinProgress = 0.75, MagSwapTime = 2, EventTable = {
        {t = 17 / 33, s = path .. "magrelease.wav"},
        {t = 30 / 33, s = path .. "magout.wav"},
        {t = 35 / 33, s = path .. "fetchmag.wav"},
        {t = 91 / 33, s = path .. "magin.wav"},
        {t = 116 / 33, s = path .. "mag_hit.wav"},
        {t = 134 / 33, s = path .. "rattle.wav"},
    } },
    ["reload_bipod_empty"] = { Source = "deployed_reload_empty", MinProgress = 0.75, MagSwapTime = 2, EventTable = {
        {t = 28 / 33, s = path .. "boltback.wav"},
        {t = 39 / 33, s = path .. "boltrelease.wav"},
        {t = 62 / 33, s = path .. "magrelease.wav"},
        {t = 74 / 33, s = path .. "magout.wav"},
        {t = 79 / 33, s = path .. "fetchmag.wav"},
        {t = 133 / 33, s = path .. "magin.wav"},
        {t = 161 / 33, s = path .. "mag_hit.wav"},
        {t = 179 / 33, s = path .. "rattle.wav"},
    } },
}

-------------------------- ATTACHMENTS

SWEP.CustomCamoTexture = "vgui/black"
SWEP.CustomCamoScale = 3
SWEP.CustomCamoScale_Priority = 2
SWEP.CustomBlendFactor = 1

SWEP.AttachmentElements = {
    ["camo"] = {
        Skin = 1
    },
    ["doi_perk_sling"] = {
        Bodygroups = {
            {2, 1}
        }
    }
}

SWEP.Attachments = {
    {
        PrintName = "BARREL",
        Category = {"doi_perk_bash"},
        Bone = "BAR",
        Pos = Vector(0, 20, 0.5) * 1.3,
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "AMMO",
        Category = {"doi_perk_sc_bullets", "doi_perk_hv_bullets"},
        Bone = "BAR",
        Pos = Vector(0, -2, -2) * 1.3,
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "REAR",
        Category = {"doi_perk_sling"},
        Bone = "BAR",
        Pos = Vector(0, -14, -2) * 1.3,
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "PEINTURE",
        Category = "universal_camo",
        InstalledElements = {"camo"},
        CosmeticOnly = true, -- LBDH : reserve Platinum, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "FINITION",
        Category = "lbdh_skin_bar",
        CosmeticOnly = true, -- LBDH : skins des caisses, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "CAMOUFLAGE",
        Category = "lbdh_feuillage_bar",
        Bone = "BAR",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : feuillage 3D des caisses (modele attache a l'os du bois)
    },
    {
        PrintName = "MARQUAGE",
        Category = "lbdh_marquage_bar",
        Bone = "BAR",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : insigne ou poincon des caisses (decalque attache a l'os de la crosse)
    },
}
