-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_doi_tommy_maxed.lua
AddCSLuaFile()

SWEP.Base = "arc9_base"

SWEP.Spawnable = file.Exists("materials/models/weapons/arc9_doi/thompson/weapon_thompson_dm.vmt", "GAME")
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Américain"

SWEP.PrintName = "Tommy Gun 50 rnd"

SWEP.Class = "Submachine Gun"

SWEP.Trivia = {
    Manufacturer = "Auto-Ordnance Company",
    Calibre = ".45 ACP",
    Mechanism = "Blowback",
    Origin = "United States",
    Year = "1928",
}

SWEP.Credits = {
    Author = "Arctic",
    Assets = "New World Interactive",
}

SWEP.Description = [[The Thompson M1928 was used by the US military in limited numbers and sent to British troops as aid.]]

SWEP.ViewModel = "models/weapons/arc9_doi/c_thompson.mdl"
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"

SWEP.ViewModelFOVBase = 60

SWEP.Slot = 3

SWEP.MirrorVMWM = true
SWEP.WorldModelOffset = {
    Pos = Vector(-9, 4, -5),
    TPIKPos = Vector(-9, 4, -5),
    Ang = Angle(-5, 0, 180),
    Scale = 1
}
SWEP.NoTPIKVMPos = true

SWEP.DefaultBodygroups = "0000000000000000000000"
SWEP.DefaultSkin = 0

-------------------------- DAMAGE PROFILE

SWEP.DamageMax = 40 -- Damage done at point blank range
SWEP.DamageMin = 15 -- Damage done at maximum range

SWEP.RangeMin = 0
SWEP.RangeMax = 4250

SWEP.ImpactForce = 5 -- Force that bullets apply on hit

SWEP.DamageRand = 0 -- Damage varies randomly per shot by this fraction. 0.1 = +- 10% damage per shot.

SWEP.Penetration = 4 -- Units of wood that can be penetrated by this gun.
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

SWEP.PhysBulletMuzzleVelocity = 935 * 12 -- Physical bullet muzzle velocity in Hammer Units/second. 1 HU != 1 inch.

-------------------------- MAGAZINE

SWEP.Ammo = "pistol" -- What ammo type this gun uses.

SWEP.ChamberSize = 0 -- The amount of rounds this gun can chamber.
SWEP.ClipSize = 30 -- Self-explanatory.
SWEP.SupplyLimit = 6 -- Amount of magazines of ammo this gun can take from an ARC9 supply crate.

SWEP.ReloadWhileSprint = true -- This weapon can reload while the user is sprinting.
SWEP.ReloadInSights = false -- This weapon can aim down sights while reloading.

SWEP.BarrelLength = 32

SWEP.DryFireDelay = 0.25
-------------------------- FIREMODES

SWEP.RPM = 600

SWEP.Firemodes = {
    {
        Mode = -1,
    },
    {
        Mode = 1,
        RPMMult = 0.75,
        DamageMult = 1.25
    },
}

-------------------------- RECOIL

SWEP.Recoil = 1

SWEP.RecoilUp = 0.75 -- Multiplier for vertical recoil
SWEP.RecoilSide = 1.25 -- Multiplier for vertical recoil

SWEP.RecoilRandomUp = 0.25
SWEP.RecoilRandomSide = 0.25

SWEP.RecoilAutoControl = 1 -- Multiplier for automatic recoil control.

SWEP.RecoilPatternDrift = 60

-------------------------- SPREAD

SWEP.Spread = 0 -- And so it shall be.

-------------------------- HANDLING

SWEP.FreeAimRadius = 7.5
SWEP.FreeAimRadiusMultSights = 0

SWEP.Sway = 0.5
SWEP.SwayMultSights = 0.1
SWEP.SwayMultMove = 1.25

SWEP.AimDownSightsTime = 0.38 -- How long it takes to go from hip fire to aiming down sights.
SWEP.SprintToFireTime = 0.45 -- How long it takes to go from sprinting to being able to fire.

SWEP.SpeedMult = 0.95

-------------------------- SOUNDS

SWEP.ShootVolume = 125
SWEP.ShootVolumeActual = 1
SWEP.ShootPitch = 95
SWEP.ShootPitchVariation = 0.05

SWEP.ShootSound = "weapons/arc9_doi/m1928a1/m1928a1_fp.wav"
SWEP.DistantShootSound = "weapons/arc9_doi/m1928a1/m1928a1_dist.wav"

SWEP.DryFireSound = "weapons/arc9_doi/m1928a1/handling/m1928a1_empty.wav"
SWEP.DryFireSingleAction = false

SWEP.EnterSightsSound = ARC9DOI.AimIn
SWEP.ExitSightsSound = ARC9DOI.AimOut

-------------------------- EFFECTS

SWEP.MuzzleParticle = "muzzleflash_smg" -- Used for some muzzle effects.

SWEP.AfterShotEffect = "arc9_aftershoteffect"
SWEP.AfterShotParticle = nil -- Particle to spawn after shooting

SWEP.ShellModel = "models/weapons/arc9_doi/shells/9x19.mdl"
SWEP.ShellScale = 1.3

SWEP.ShellSmoke = true

SWEP.MuzzleEffectQCA = 1 -- QC Attachment that controls muzzle effect.
SWEP.CaseEffectQCA = 2 -- QC Attachment for shell ejection.
SWEP.CamQCA = 4
SWEP.CamCoolView = false -- Enable to use procedural camera movement. Set CamQCA to muzzle QCA or something.

-------------------------- POSITIONS

SWEP.IronSights = {
    Pos = Vector(-2.92, -5, 1.35),
    Ang = Angle(0, 0, 0),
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
SWEP.CustomizePos = Vector(16, 36, 4)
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

SWEP.HoldType = "smg"
SWEP.HoldTypeSprint = "passive"
SWEP.HoldTypeHolstered = nil
SWEP.HoldTypeSights = "smg"
SWEP.HoldTypeCustomize = "slam"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_AR2
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_MAGIC
SWEP.NonTPIKAnimReload = ACT_HL2MP_GESTURE_RELOAD_AR2
SWEP.AnimDraw = false
SWEP.AnimMelee = ACT_GMOD_GESTURE_MELEE_SHOVE_2HAND

local path = "weapons/arc9_doi/m1928a1/handling/m1928a1_"

SWEP.Animations = {
    ["idle"] = { Source = "foregrip_idle" },
    ["fire"] = { Mult = 0.9, Source = {
        "foregrip_fire_1",
        "foregrip_fire_2",
    } },
    ["fire_iron"] = { Mult = 0.9, Source = {
        "foregrip_iron_fire_1",
        "foregrip_iron_fire_2",
        "foregrip_iron_fire_3",
    } },
    ["fire_empty"] = { Mult = 0.9, Source = "foregrip_fire_last"},
    ["fire_empty_iron"] = { Mult = 0.9, Source = "foregrip_iron_fire_last"},
    ["dryfire"] = { Source = "foregrip_dryfire" },
    ["dryfire_iron"] = { Source = "foregrip_iron_dryfire" },
    ["bash"] = { Source = "foregrip_melee" },
    ["idle_empty_drum"] = { Source = "foregrip_empty_idle_drum" },
    ["fire_empty_drum"] = { Mult = 0.9, Source = "foregrip_fire_last_drum" },
    ["fire_iron_empty_drum"] = { Mult = 0.9, Source = "foregrip_iron_fire_last_drum"},
    ["dryfire_drum"] = { Source = "foregrip_dryfire_drum" },
    ["dryfire_iron_drum"] = { Source = "foregrip_iron_dryfire_drum" },
    ["bash_empty_drum"] = { Source = "foregrip_melee_empty_drum" },
    ["reload"] = { Source = "foregrip_reload", MinProgress = 0.75, Mult = 0.9, EventTable = {
        {t = 13 / 31.5, s = path .. "magrelease.wav"},
        {t = 20 / 31.5, s = path .. "magout.wav"},
        {t = 27 / 31.5, s = path .. "magout_rattle.wav"},
        {t = 65 / 31.5, s = path .. "magin.wav"},
        {t = 76 / 31.5, s = path .. "maghit.wav"},
        {t = 93 / 31.5, s = path .. "rattle.wav"},
    } },
    ["reload_empty"] = { Source = "foregrip_reloadempty", MinProgress = 0.75, Mult = 0.9, EventTable = {
        {t = 13 / 31.5, s = path .. "magrelease.wav"},
        {t = 20 / 31.5, s = path .. "magout.wav"},
        {t = 27 / 31.5, s = path .. "magout_rattle.wav"},
        {t = 83 / 31.5, s = path .. "magtap.wav"},
        {t = 104 / 31.5, s = path .. "maghit.wav"},
        {t = 118 / 31.5, s = path .. "magin.wav"},
        {t = 141 / 31.5, s = path .. "rattle.wav"},
    } },
    ["reload_drum"] = { Source = "foregrip_reload_drum", MinProgress = 0.75, Mult = 0.9, EventTable = {
        {t = 19 / 32.5, s = path .. "magrelease.wav"},
        {t = 35 / 32.5, s = path .. "drum_magout.wav"},
        {t = 40 / 32.5, s = path .. "drum_magout_rattle.wav"},
        {t = 42 / 32.5, s = path .. "drum_mag_fetch.wav"},
        {t = 112 / 32.5, s = path .. "drum_magin.wav"},
        {t = 140 / 32.5, s = path .. "drum_maghit.wav"},
        {t = 159 / 32.5, s = path .. "rattle.wav"},
    } },
    ["reload_empty_drum"] = { Source = "foregrip_reloadempty_drum", MinProgress = 0.75, Mult = 0.9, EventTable = {
        {t = 28 / 32.5, s = path .. "boltrelease.wav"},
        {t = 69 / 32.5, s = path .. "magrelease.wav"},
        {t = 83 / 32.5, s = path .. "drum_magout.wav"},
        {t = 90 / 32.5, s = path .. "drum_magout_rattle.wav"},
        {t = 92 / 32.5, s = path .. "drum_mag_fetch.wav"},
        {t = 167 / 32.5, s = path .. "drum_magin.wav"},
        {t = 188 / 32.5, s = path .. "drum_maghit.wav"},
        {t = 212 / 32.5, s = path .. "rattle.wav"},
    } },
    ["ready"] = { Source = "foregrip_ready", MinProgress = 0.75, FireASAP = true, EventTable = {
        {t = 0 / 30, s = ARC9DOI.Draw},
        {t = 32 / 30, s = path .. "boltback.wav"},
        {t = 43 / 30, s = path .. "boltrelease.wav"},
        {t = 62 / 30, s = path .. "rattle.wav"},
        {t = 80 / 30, s = path .. "shoulder_weapon.wav"},
    } },
    ["draw"] = { Source = "foregrip_draw", EventTable = {
        {t = 0, s = ARC9DOI.Draw},
    } },
    ["holster"] = { Source = "foregrip_holster", EventTable = {
        {t = 0, s = ARC9DOI.Holster},
    } },
    ["draw_empty"] = { Source = "foregrip_draw", EventTable = {
        {t = 0, s = ARC9DOI.Draw},
    } },
    ["holster_empty"] = { Source = "foregrip_holster", EventTable = {
        {t = 0, s = ARC9DOI.Holster},
    } },
    ["draw_empty_drum"] = { Source = "foregrip_draw_empty_drum", EventTable = {
        {t = 0, s = ARC9DOI.Draw},
    } },
    ["holster_empty_drum"] = { Source = "foregrip_holster_empty_drum", EventTable = {
        {t = 0, s = ARC9DOI.Holster},
    } },
    ["firemode"] = { Source = "foregrip_fireselect" },
    ["firemode_iron"] = { Source = "foregrip_iron_fireselect" },
    ["firemode_empty"] = { Source = "foregrip_fireselect" },
    ["firemode_iron_empty"] = { Source = "foregrip_fireselect" },
    ["firemode_empty_drum"] = { Source = "foregrip_fireselect_empty_drum" },
    ["firemode_iron_empty_drum"] = { Source = "foregrip_iron_fireselect_empty_drum" },
}

-------------------------- ATTACHMENTS

SWEP.CustomCamoTexture = "vgui/black"
SWEP.CustomCamoScale = 2
SWEP.CustomCamoScale_Priority = 2
SWEP.CustomBlendFactor = 1

SWEP.AttachmentElements = {
    ["camo"] = {
        Skin = 1
    },
    ["doi_perk_mag"] = {
        Bodygroups = {
            {1, 1}
        },
        ClipSize = 50,
        Hook_TranslateAnimation = function(self, anim)
            return anim .. "_drum"
        end
    },
}

SWEP.Attachments = {
    {
        PrintName = "BARREL",
        Category = {"doi_perk_bash"},
        Bone = "M1928A1",
        Pos = Vector(0, 17, 1.5),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "AMMO",
        Category = {"doi_perk_sc_bullets"},
        Bone = "M1928A1",
        Pos = Vector(0, 4.5, -2),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "RECEIVER",
        Category = {"doi_perk_mag", "doi_perk_reload"},
        Bone = "M1928A1",
        Pos = Vector(0, 0, 1),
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
        Category = "lbdh_skin_tommy",
        CosmeticOnly = true, -- LBDH : skins des caisses, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "CAMOUFLAGE",
        Category = "lbdh_feuillage_tommy",
        Bone = "M1928A1",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : feuillage 3D des caisses (modele attache a l'os du bois)
    },
    {
        PrintName = "MARQUAGE",
        Category = "lbdh_marquage_tommy",
        Bone = "M1928A1",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : insigne ou poincon des caisses (decalque attache a l'os de la crosse)
    },
}
