-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_doi_sw1917.lua
AddCSLuaFile()

SWEP.Base = "arc9_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.SubCategory = "Américain"

SWEP.PrintName = "S&W M1917"

SWEP.Class = "Pistol"

SWEP.Trivia = {
    Manufacturer = "Smith and Wesson",
    Calibre = ".45 ACP",
    Mechanism = "Single Action",
    Origin = "United States of America",
    Year = "1917"
}

SWEP.Credits = {
    Author = "Arctic",
    Assets = "New World Interactive",
}

SWEP.Description = [[Single-action revolver.]]

SWEP.ViewModel = "models/weapons/arc9_doi/c_sw1917.mdl"
SWEP.WorldModel = "models/weapons/w_pist_glock18.mdl"

SWEP.ViewModelFOVBase = 60

SWEP.Slot = 1

SWEP.MirrorVMWM = true
SWEP.WorldModelOffset = {
    Pos = Vector(-14, 3.5, -4),
    TPIKPos = Vector(-18, 8, -4),
    Ang = Angle(-5, 0, 180),
    Scale = 1
}
SWEP.NoTPIKVMPos = true
SWEP.TPIKforcenoreload = true

SWEP.DefaultBodygroups = "06000"
SWEP.DefaultSkin = 0

-------------------------- DAMAGE PROFILE

SWEP.DamageMax = 40 -- Damage done at point blank range
SWEP.DamageMin = 15 -- Damage done at maximum range

SWEP.RangeMin = 0
SWEP.RangeMax = 2400

SWEP.ImpactForce = 5 -- Force that bullets apply on hit

SWEP.DamageRand = 0 -- Damage varies randomly per shot by this fraction. 0.1 = +- 10% damage per shot.

SWEP.Penetration = 4 -- Units of wood that can be penetrated by this gun.
SWEP.PenetrationDelta = 0.25 -- The damage multiplier after all penetration distance is spent.

SWEP.RicochetAngleMax = 45 -- Maximum angle at which a ricochet can occur. Between 1 and 90. Angle of 0 is impossible but would theoretically always ricochet.
SWEP.RicochetChance = 0.5 -- If the angle is right, what is the chance that a ricochet can occur?

SWEP.DamageType = DMG_BULLET -- The damage type of the gun.

SWEP.BodyDamageMults = {
    [HITGROUP_HEAD] = 5,
    [HITGROUP_CHEST] = 1.15,
    [HITGROUP_STOMACH] = 1.1,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
    [HITGROUP_LEFTLEG] = 0.75,
    [HITGROUP_RIGHTLEG] = 0.75,
}


-------------------------- PHYS BULLET BALLISTICS

SWEP.PhysBulletMuzzleVelocity = 620 * 12 -- Physical bullet muzzle velocity in Hammer Units/second. 1 HU != 1 inch.

-------------------------- MAGAZINE

SWEP.Ammo = "pistol" -- What ammo type this gun uses.

SWEP.ChamberSize = 0 -- The amount of rounds this gun can chamber.
SWEP.ClipSize = 6 -- Self-explanatory.
SWEP.SupplyLimit = 6 -- Amount of magazines of ammo this gun can take from an ARC9 supply crate.

SWEP.ReloadWhileSprint = true -- This weapon can reload while the user is sprinting.
SWEP.ReloadInSights = false -- This weapon can aim down sights while reloading.

SWEP.BarrelLength = 20

SWEP.DryFireDelay = 0.25
-------------------------- FIREMODES

SWEP.RPM = 60 / 1

SWEP.Firemodes = {
    {
        Mode = 1,
    }
}

SWEP.ShotgunReload = false
SWEP.HybridReload = false

-------------------------- RECOIL

SWEP.Recoil = 1.75

SWEP.RecoilUp = 1 -- Multiplier for vertical recoil
SWEP.RecoilSide = 1 -- Multiplier for vertical recoil

SWEP.RecoilRandomUp = 0.5
SWEP.RecoilRandomSide = 0.5

SWEP.RecoilAutoControl = 1 -- Multiplier for automatic recoil control.

SWEP.RecoilPatternDrift = 60

-------------------------- SPREAD

SWEP.Spread = 0 -- And so it shall be.

-------------------------- HANDLING

SWEP.FreeAimRadius = 7.5
SWEP.FreeAimRadiusMultSights = 0

SWEP.Sway = 1.5
SWEP.SwayMultSights = 0.5
SWEP.SwayMultMove = 1.5

SWEP.AimDownSightsTime = 0.36 -- How long it takes to go from hip fire to aiming down sights.
SWEP.SprintToFireTime = 0.36 -- How long it takes to go from sprinting to being able to fire.

SWEP.SpeedMult = 0.99

-------------------------- SOUNDS

SWEP.ShootVolume = 125
SWEP.ShootVolumeActual = 1
SWEP.ShootPitch = 100
SWEP.ShootPitchVariation = 0.05

SWEP.ShootSound = "weapons/arc9_doi/m1917/m1917_fp.wav"
SWEP.DistantShootSound = "weapons/arc9_doi/m1917/m1917_dist.wav"

SWEP.DryFireSound = "weapons/arc9_doi/m1917/handling/m1917_empty.wav"
SWEP.DryFireSingleAction = false

SWEP.EnterSightsSound = ARC9DOI.AimIn
SWEP.ExitSightsSound = ARC9DOI.AimOut

-------------------------- EFFECTS

SWEP.MuzzleParticle = "muzzleflash_pistol_rbull" -- Used for some muzzle effects.

SWEP.AfterShotEffect = "arc9_aftershoteffect"
SWEP.AfterShotParticle = nil -- Particle to spawn after shooting

SWEP.NoShellEject = true

SWEP.MuzzleEffectQCA = 1 -- QC Attachment that controls muzzle effect.
SWEP.CamQCA = 4
SWEP.CamCoolView = false -- Enable to use procedural camera movement. Set CamQCA to muzzle QCA or something.

-------------------------- POSITIONS

SWEP.IronSights = {
    Pos = Vector(-3.45, 0, 2),
    Ang = Angle(-0.1, -1.5, 5),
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
SWEP.CrouchPos = Vector(0, 0, 1.5)
SWEP.CrouchAng = Angle(0, 0, 0)

-- Position when sprinting or safe
SWEP.RestPos = Vector(0, 0, -12)
SWEP.RestAng = Angle(0, 45, 0)


SWEP.HolsterPos = Vector(0, 0, -5)
SWEP.HolsterAng = Angle(0, -15, 25)

SWEP.SprintMidPoint = {
    Pos = Vector(4, 0, -4),
    Ang = Angle(0, 0, 0)
}

-- Position for customizing
SWEP.CustomizeAng = Angle(90, 0, 0)
SWEP.CustomizePos = Vector(16, 32, 0)

SWEP.CustomizeRotateAnchor = Vector(15, -2.48, -3)

SWEP.CustomizeSnapshotFOV = 90
SWEP.CustomizeSnapshotPos = Vector(0, -2, 4)
SWEP.CustomizeSnapshotAng = Angle(0, 0, 0)
SWEP.CustomizeNoRotate = false

SWEP.BipodPos = Vector(0, 0, 0)
SWEP.BipodAng = Angle(0, 0, 0)

SWEP.PeekPos = Vector(2, 0, -2)
SWEP.PeekAng = Angle(0, 0, 0)

SWEP.HeightOverBore = 1

-------------------------- HoldTypes

SWEP.HoldType = "pistol"
SWEP.HoldTypeSprint = "passive"
SWEP.HoldTypeHolstered = nil
SWEP.HoldTypeSights = "pistol"
SWEP.HoldTypeCustomize = "slam"
SWEP.HoldTypeNPC = "pistol"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_AR2
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_REVOLVER
SWEP.NonTPIKAnimReload = ACT_HL2MP_GESTURE_RELOAD_AR2
SWEP.AnimDraw = false
SWEP.AnimMelee = ACT_GMOD_GESTURE_MELEE_SHOVE_2HAND

local path = "weapons/arc9_doi/m1917/handling/m1917_"

local moonclipinsert = {
    "weapons/arc9_doi/m1917/handling/m1917_moonclip_insert_01.wav",
    "weapons/arc9_doi/m1917/handling/m1917_moonclip_insert_02.wav",
    "weapons/arc9_doi/m1917/handling/m1917_moonclip_insert_03.wav",
}

local dodumprounds = {
    "weapons/arc9_doi/m1917/handling/m1917_dump_rounds_01.wav",
    "weapons/arc9_doi/m1917/handling/m1917_dump_rounds_02.wav",
    "weapons/arc9_doi/m1917/handling/m1917_dump_rounds_03.wav",
}

SWEP.Animations = {
    ["idle"] = { Source = "iron_idle" },
    ["idle_iron"] = { Source = "iron_idle" },
    ["idle_empty"] = { Source = "empty_idle" },
    ["idle_iron_empty"] = { Source = "iron_idle_empty" },
    ["fire"] = { Source = "base_fire", EventTable = {
        {t = 22 / 35, s = path .. "cock_hammer.wav"}
    }  },
    ["fire_iron"] = { Source = "iron_fire_1", EventTable = {
        {t = 22 / 35, s = path .. "cock_hammer.wav"}
    } },
    ["fire_empty"] = { Source = "base_fire_last" },
    ["fire_iron_empty"] = { Source = "iron_fire_last"},
    ["dryfire"] = { Source = "base_dryfire" },
    ["dryfire_iron"] = { Source = "iron_dryfire" },
    ["bash"] = { Source = "base_melee_bash" },
    ["reload"] = { Source = "base_reload_clip", MinProgress = 0.75, MagSwapTime = 2, Mult = 0.9,  EventTable = {
        {t = 24 / 33, s = path .. "open_chamber.wav"},
        {t = 48 / 33, s = dodumprounds},
        {t = 93 / 33, s = moonclipinsert},
        {t = 121 / 33, s = moonclipinsert},
        {t = 145 / 33, s = path .. "close_chamber.wav"},
    } },
    ["reload_empty"] = { Source = "base_reload_clip_empty", MinProgress = 0.75, MagSwapTime = 2, Mult = 0.9,  EventTable = {
        {t = 24 / 33, s = path .. "open_chamber.wav"},
        {t = 48 / 33, s = dodumprounds},
        {t = 93 / 33, s = moonclipinsert},
        {t = 121 / 33, s = moonclipinsert},
        {t = 145 / 33, s = path .. "close_chamber.wav"},
        {t = 163 / 33, s = path .. "cock_hammer.wav"}
    } },
    ["ready"] = { Source = "base_ready", MinProgress = 1, FireASAP = true, EventTable = {
        {t = 0 / 30, s = ARC9DOI.PistolDraw},
        {t = 15 / 30, s = ARC9DOI.LeanIn},
    } },
    ["draw"] = { Source = "base_draw", EventTable = {
        {t = 0, s = ARC9DOI.PistolDraw},
    } },
    ["holster"] = { Source = "base_holster", EventTable = {
        {t = 0, s = ARC9DOI.PistolHolster},
    } },
    ["idle_sprint"] = { Source = "base_sprint" },
}

SWEP.InstantSprintIdle = true

-------------------------- ATTACHMENTS

SWEP.CustomCamoTexture = "vgui/black"
SWEP.CustomCamoScale = 3
SWEP.CustomCamoScale_Priority = 2
SWEP.CustomBlendFactor = 1

SWEP.AttachmentElements = {
    ["camo"] = {
        Skin = 1
    },
}

SWEP.Hook_ModifyBodygroups = function(self, data)
    local mdl = data.model

    local clip1 = self:GetLoadedRounds()
    clip1 = math.min(clip1, 6)

    mdl:SetBodygroup(2, clip1)
end

SWEP.Attachments = {
    {
        PrintName = "BARREL",
        Category = {"doi_perk_bash"},
        Bone = "Weapon",
        Pos = Vector(0, 7, 1),
        Ang = Angle(0, -90, 0)
    },
    {
        PrintName = "AMMO",
        Category = {"doi_perk_hp_bullets", "doi_perk_sc_bullets"},
        Bone = "Weapon",
        Pos = Vector(0, 1.5, 0.5),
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
        Category = "lbdh_skin_sw1917",
        CosmeticOnly = true, -- LBDH : skins des caisses, voir arc9/common/sh_lbdh_finitions.lua
    },
    {
        PrintName = "MARQUAGE",
        Category = "lbdh_marquage_sw1917",
        Bone = "Weapon",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, 0, 0),
        CosmeticOnly = true, -- LBDH : insigne ou poincon des caisses (decalque attache a l'os de la crosse)
    },
}

SWEP.HideBones = {
    "Reload_Round_Dummy",
    "Clip_1_rounds",
    "Clip_2_rounds",
}
