-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_doi_m1919.lua
AddCSLuaFile()

SWEP.Base = "arc9_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Américain"

SWEP.PrintName = "M1919"

SWEP.Class = "Machine Gun"

SWEP.Trivia = {
    Manufacturer = "Buffalo Arms Corporation",
    Calibre = ".30-06 Winchester",
    Mechanism = "Recoil-Operated Short Recoil, Closed-Bolt",
    Origin = "United States of America",
    Year = "1919"
}

SWEP.Credits = {
    Author = "Arctic",
    Assets = "New World Interactive",
}

SWEP.Description = [[Heavy, but provides a good base of sustained firepower.

Very inaccurate unless bipod is deployed.]]

SWEP.ViewModel = "models/weapons/arc9_doi/c_m1919.mdl"
SWEP.WorldModel = "models/weapons/w_mach_m249para.mdl"

SWEP.ViewModelFOVBase = 60

SWEP.Slot = 3

SWEP.MirrorVMWM = true
SWEP.WorldModelOffset = {
    Pos = Vector(-7, 4, -7),
    TPIKPos = Vector(-7, 4, -7),
    Ang = Angle(-5, 0, 180),
    Scale = 1
}
SWEP.NoTPIKVMPos = true

SWEP.DefaultBodygroups = "0000000000000000000000"
SWEP.DefaultSkin = 0

-------------------------- DAMAGE PROFILE

SWEP.DamageMax = 55 -- Damage done at point blank range
SWEP.DamageMin = 40 -- Damage done at maximum range

SWEP.RangeMin = 0
SWEP.RangeMax = 6500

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

SWEP.PhysBulletMuzzleVelocity = 2510 * 12 -- Physical bullet muzzle velocity in Hammer Units/second. 1 HU != 1 inch.

-------------------------- MAGAZINE

SWEP.Ammo = "ar2" -- What ammo type this gun uses.

SWEP.ChamberSize = 0 -- The amount of rounds this gun can chamber.
SWEP.ClipSize = 150 -- Self-explanatory.
SWEP.SupplyLimit = 2 -- Amount of magazines of ammo this gun can take from an ARC9 supply crate.

SWEP.ReloadWhileSprint = true -- This weapon can reload while the user is sprinting.
SWEP.ReloadInSights = false -- This weapon can aim down sights while reloading.

SWEP.BarrelLength = 32

SWEP.DryFireDelay = 0.25
-------------------------- FIREMODES

SWEP.RPM = 500

SWEP.Firemodes = {
    {
        Mode = -1,
    },
}

SWEP.TriggerDelay = true
SWEP.TriggerDelayTime = 0.1
SWEP.TriggerDelayCancellable = true
SWEP.TriggerDelayRepeat = false
SWEP.TriggerStartFireAnim = false

-------------------------- RECOIL

SWEP.Recoil = 3

SWEP.RecoilUp = 1 -- Multiplier for vertical recoil
SWEP.RecoilSide = 0.5 -- Multiplier for horizontal recoil (reduit : moins de gauche/droite)

SWEP.RecoilRandomUp = 0.75
SWEP.RecoilRandomSide = 0.4

SWEP.RecoilAutoControl = 1 -- Multiplier for automatic recoil control.

SWEP.RecoilPatternDrift = 30

-------------------------- SPREAD

SWEP.Spread = math.rad(4 / 37.5)
SWEP.SpreadMultBipod = 0.1
SWEP.LBDH_BipodRecoilMult = 0.1

-------------------------- HANDLING

SWEP.FreeAimRadius = 15
SWEP.FreeAimRadiusMultSights = 0

SWEP.Sway = 2.5
SWEP.SwayMultSights = 0.1
SWEP.SwayMultMove = 1.5

SWEP.AimDownSightsTime = 0.55 -- How long it takes to go from hip fire to aiming down sights.
SWEP.SprintToFireTime = 0.55 -- How long it takes to go from sprinting to being able to fire.

SWEP.SpeedMult = 0.85

-------------------------- SOUNDS

SWEP.ShootVolume = 125
SWEP.ShootVolumeActual = 1
SWEP.ShootPitch = 100
SWEP.ShootPitchVariation = 0.05

SWEP.ShootSound = "weapons/arc9_doi/m1919/m1919_fp.wav"
SWEP.DistantShootSound = "weapons/arc9_doi/m1919/m1919_dist.wav"

SWEP.DryFireSound = "weapons/arc9_doi/m1919/handling/m1919_empty.wav"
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

SWEP.MuzzleParticle = "muzzleflash_minimi" -- Used for some muzzle effects.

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
    Pos = Vector(-3.85, -5, 1.65),
    Ang = Angle(0, 0.1, 0),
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
SWEP.CustomizeRotateAnchor = Vector(21.5, -3.165, -3)

SWEP.CustomizeSnapshotFOV = 90
SWEP.CustomizeSnapshotPos = Vector(0, 8, 4)
SWEP.CustomizeSnapshotAng = Angle(0, 0, 0)
SWEP.CustomizeNoRotate = false

SWEP.BipodPos = Vector(0, 0, 0)
SWEP.BipodAng = Angle(0, 0, 0)

SWEP.PeekPos = Vector(2, 0, -2)
SWEP.PeekAng = Angle(0, 0, 0)

SWEP.HeightOverBore = 1

SWEP.BulletBones = {
    [0] = "m1919_BELT_MASTER",
    [1] = "m1919_ROUND_01",
    [2]  = "m1919_ROUND_02",
    [3]  = "m1919_ROUND_03",
    [4]  = "m1919_ROUND_04",
    [5]  = "m1919_ROUND_05",
    [6]  = "m1919_ROUND_06",
    [7]  = "m1919_ROUND_07",
    [8]  = "m1919_ROUND_08",
    [9]  = "m1919_ROUND_09",
    [10]  = "m1919_ROUND_10",
    [11] = "m1919_ROUND_11",
    [12] = "m1919_ROUND_12",
    [13] = "m1919_ROUND_13",
    [14] = "m1919_ROUND_14",
    [15] = "m1919_ROUND_15",
    [16] = "m1919_ROUND_16",
    [17] = "m1919_ROUND_17",
    [18] = "m1919_ROUND_18",
    [19] = "m1919_ROUND_19",
}

SWEP.HideBones = {
    "M1919_AMMO_MENU"
}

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

local path = "weapons/arc9_doi/m1919/handling/m1919_"

SWEP.Animations = {
    ["idle"] = { Source = "base_idle", RareSource = "base_idle_fidget" },
    ["idle_iron"] = { Source = "base_idle", Time = math.huge },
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
    ["reload"] = { Source = "base_reload", MinProgress = 0.75, MagSwapTime = 3.6, EventTable = {
        {t = 18 / 36.8, s = path .. "foley.wav"},
        {t = 35 / 36.8, s = path .. "lidopen.wav"},
        {t = 75 / 36.8, s = path .. "linkrattle.wav"},
        {t = 81 / 36.8, s = path .. "fetchmag.wav"},
        {t = 140 / 36.8, s = path .. "beltjingle.wav"},
        {t = 150 / 36.8, s = path .. "beltalign.wav"},
        {t = 203 / 36.8, s = path .. "lidclose.wav"},
        {t = 238 / 36.8, s = path .. "rattle.wav"},
        {t = 264 / 36.8, s = path .. "shoulder_weapon.wav"},
    } },
    ["reload_empty"] = { Source = "base_reload_empty", MinProgress = 0.75, MagSwapTime = 2.5, EventTable = {
        {t = 18 / 36.8, s = path .. "foley.wav"},
        {t = 35 / 36.8, s = path .. "lidopen.wav"},
        {t = 70 / 36.8, s = path .. "fetchmag.wav"},
        {t = 110 / 36.8, s = path .. "beltjingle.wav"},
        {t = 120 / 36.8, s = path .. "beltalign.wav"},
        {t = 160 / 36.8, s = path .. "lidclose.wav"},
        {t = 200 / 36.8, s = path .. "rattle.wav"},
        {t = 210 / 36.8, s = path .. "foley.wav"},
        {t = 234 / 36.8, s = path .. "boltback.wav"},
        {t = 245 / 36.8, s = path .. "boltrelease.wav"},
        {t = 272 / 36.8, s = path .. "rattle.wav"},
        {t = 294 / 36.8, s = path .. "shoulder_weapon.wav"},
    } },
    ["ready"] = { Source = "base_ready", MinProgress = 0.75, FireASAP = true, EventTable = {
        {t = 0 / 34.2, s = ARC9DOI.Draw},
        {t = 0 / 34.2, s = path .. "foley.wav"},
        {t = 30 / 34.2, s = path .. "boltback.wav"},
        {t = 42 / 34.2, s = path .. "boltrelease.wav"},
    } },
    ["draw"] = { Source = "base_draw", EventTable = {
        {t = 0, s = ARC9DOI.Draw},
    } },
    ["holster"] = { Source = "base_holster", EventTable = {
        {t = 0, s = ARC9DOI.Holster},
    } },
    ["enter_bipod"] = { Source = "deployed_in", EventTable = {
        {t = 19 / 36, s = path .. "deploygroundhit.wav"},
        {t = 46 / 36, s = path .. "rattle.wav"},
        {t = 65 / 36, s = path .. "shoulder_weapon.wav"},
    } },
    ["exit_bipod"] = { Source = "deployed_out", EventTable = {
        {t = 25 / 36, s = path .. "rattle.wav"},
        {t = 39 / 36, s = path .. "shoulder_weapon.wav"},
    } },
    ["idle_bipod"] = { Source = "deployed_idle" },
    ["idle_iron_bipod"] = { Source = "deployed_iron_idle" },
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
    ["reload_bipod"] = { Source = "deployed_reload", MinProgress = 0.75, MagSwapTime = 2.5, EventTable = {
        {t = 18 / 36.8, s = path .. "foley.wav"},
        {t = 35 / 36.8, s = path .. "lidopen.wav"},
        {t = 75 / 36.8, s = path .. "linkrattle.wav"},
        {t = 81 / 36.8, s = path .. "fetchmag.wav"},
        {t = 140 / 36.8, s = path .. "beltjingle.wav"},
        {t = 150 / 36.8, s = path .. "beltalign.wav"},
        {t = 203 / 36.8, s = path .. "lidclose.wav"},
        {t = 238 / 36.8, s = path .. "rattle.wav"},
        {t = 264 / 36.8, s = path .. "shoulder_weapon.wav"},
    } },
    ["reload_bipod_empty"] = { Source = "deployed_reload_empty", MinProgress = 0.75, MagSwapTime = 2.5, EventTable = {
        {t = 18 / 36.8, s = path .. "foley.wav"},
        {t = 35 / 36.8, s = path .. "lidopen.wav"},
        {t = 70 / 36.8, s = path .. "fetchmag.wav"},
        {t = 110 / 36.8, s = path .. "beltjingle.wav"},
        {t = 120 / 36.8, s = path .. "beltalign.wav"},
        {t = 160 / 36.8, s = path .. "lidclose.wav"},
        {t = 200 / 36.8, s = path .. "rattle.wav"},
        {t = 210 / 36.8, s = path .. "foley.wav"},
        {t = 234 / 36.8, s = path .. "boltback.wav"},
        {t = 245 / 36.8, s = path .. "boltrelease.wav"},
        {t = 272 / 36.8, s = path .. "rattle.wav"},
        {t = 294 / 36.8, s = path .. "shoulder_weapon.wav"},
    } },
}

-------------------------- ATTACHMENTS

SWEP.CustomCamoTexture = "models/weapons/arc9_doi/mg34/weapon_mg34_dm"
SWEP.CustomCamoScale = 4
SWEP.CustomCamoScale_Priority = 2
SWEP.CustomBlendFactor = 1

SWEP.DefaultElements = {"belt"}

SWEP.AttachmentElements = {
    ["camo"] = {
        Skin = 1
    },
    ["doi_perk_mag"] = {
        ClipSize = 250
    },
    ["belt"] = {
        Bodygroups = {
            {1, 19}
        }
    }
}

SWEP.Attachments = {
    {
        PrintName = "BARREL",
        Category = {"doi_perk_bash"},
        Bone = "m1919",
        Pos = Vector(0, 16, 0),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "AMMO",
        Category = {"doi_perk_he_bullets", "doi_perk_sc_bullets"},
        Bone = "m1919",
        Pos = Vector(0, 3, 1),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "PEINTURE",
        Hidden = true, -- LBDH : peinture invisible sur ce modele (camo = texture normale, alpha faible)
        Category = "universal_camo",
        InstalledElements = {"camo"},
        CosmeticOnly = true, -- LBDH : reserve Platinum, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "FINITION",
        Category = "lbdh_skin_m1919",
        CosmeticOnly = true, -- LBDH : skins des caisses, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "MARQUAGE",
        Category = "lbdh_marquage_m1919",
        Bone = "M1919",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : insigne ou poincon des caisses (decalque attache a l'os de la crosse)
    },
}
