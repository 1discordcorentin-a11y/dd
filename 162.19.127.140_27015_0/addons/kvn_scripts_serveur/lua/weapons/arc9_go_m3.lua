-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/arc9_go_m3.lua
AddCSLuaFile()

SWEP.Base = "arc9_go_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - GS:R"
SWEP.SubCategory = ARC9:GetPhrase("csgo_category_slot_2")

SWEP.PrintName = ARC9:GetPhrase("csgo_weapon_m3")

SWEP.Class = ARC9:GetPhrase("csgo_class_weapon_shotgun")

SWEP.Trivia = {
    [ARC9:GetPhrase("csgo_trivia_country")] = ARC9:GetPhrase("csgo_trivia_country_italy"),
    [ARC9:GetPhrase("csgo_trivia_caliber")] = ARC9:GetPhrase("csgo_caliber_12gauge"),
    [ARC9:GetPhrase("csgo_trivia_weight")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_val"), 3.27, 3.27 * 2.20),
    [ARC9:GetPhrase("csgo_trivia_weight_projectile")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_projectile_val"), 493 ),


}

SWEP.Credits = {
    [ARC9:GetPhrase("csgo_trivia_authors")] = "Twilight Sparkle/SlogoKolt/Arctic/TheOnly8Z/Matsilagi/CturiX",
    [ARC9:GetPhrase("csgo_trivia_assets")] = "Valve/New World Interactive"
}

SWEP.Description = ARC9:GetPhrase("csgo_description_m3")

SWEP.ViewModel = "models/weapons/csgo/c_shot_m3.mdl"
SWEP.WorldModel = "models/weapons/w_shot_m3super90.mdl"

SWEP.Slot = 3

SWEP.MirrorVMWM = true
SWEP.NoTPIKVMPos = true
SWEP.WorldModelMirror = "models/weapons/csgo/c_shot_m3_tp.mdl"
SWEP.WorldModelOffset = {
    Pos = Vector(-8, 5.2, -3.5),
    Ang = Angle(-15, 0, 180),
    Scale = 1,
    TPIKPos = Vector(-10, 6, -4),
    TPIKAng = Angle(-12.5, -1.5, 175)
}



SWEP.DamageMax = 16
SWEP.DamageMin = 5

SWEP.Num = 10

SWEP.DamageRand = 0.1

SWEP.RangeMin = 700
SWEP.RangeMax = 2500

SWEP.Penetration = 2

SWEP.ImpactForce = 8



SWEP.PhysBulletMuzzleVelocity = 1410.76 * 12
SWEP.PhysBulletGravity = 2
SWEP.PhysBulletDrag = 3

SWEP.RicochetChance = 0



SWEP.Ammo = "buckshot"

SWEP.ChamberSize = 1
SWEP.ClipSize = 5
SWEP.SupplyLimit = 6
SWEP.SecondarySupplyLimit = 6

SWEP.ReloadInSights = false
SWEP.DrawCrosshair = true
SWEP.Crosshair = true



SWEP.RPM = 200

SWEP.Firemodes = {
    {
        Mode = 1,
        PrintName = ARC9:GetPhrase("csgo_firemode_pump")
    },
}




SWEP.Recoil = 5

SWEP.RecoilSeed = 7763


SWEP.RecoilUp = 1
SWEP.RecoilSide = 0.7



SWEP.RecoilRandomUp = 0.3
SWEP.RecoilRandomSide = 0.3

SWEP.RecoilDissipationRate = 2
SWEP.RecoilResetTime = 0

SWEP.RecoilAutoControl = 4

SWEP.RecoilKick = 2










SWEP.RecoilMultCrouch = 0.85
SWEP.RecoilMultHipFire = 1
SWEP.RecoilMultSights = 1
SWEP.RecoilAutoControlMultHipFire = 0.9

SWEP.UseVisualRecoil = true
SWEP.VisualRecoilPunch = 1
SWEP.VisualRecoilPunchSights = 5
SWEP.VisualRecoilUp = -1
SWEP.VisualRecoilUpSights = 1
SWEP.VisualRecoilSide = 0.5
SWEP.VisualRecoilSideSights = 0.05
SWEP.VisualRecoilRoll = 1

SWEP.VisualRecoilPositionBump = 1.5
SWEP.VisualRecoilPositionBumpUp = .15
SWEP.VisualRecoilPositionBumpUpSights = 1
SWEP.VisualRecoilMultCrouch = .8
SWEP.VisualRecoilMultSights = 1

SWEP.VisualRecoilDampingConst = 60
SWEP.VisualRecoilSpringPunchDamping = 8









SWEP.Spread = 0.035

SWEP.SpreadAddRecoil = 0.05

SWEP.SpreadAddSights = 0.005
SWEP.SpreadAddMove = 0.035
SWEP.SpreadAddMidAir = 0.03
SWEP.SpreadAddHipFire = 0.015
SWEP.SpreadAddCrouch = 0



SWEP.AimDownSightsTime = 0.3
SWEP.SprintToFireTime = 0.3

SWEP.ManualAction = true
SWEP.NoLastCycle = true



SWEP.SwayAddSights = 0.2



SWEP.Bash = true
SWEP.PrimaryBash = false

SWEP.PreBashTime = 0.13
SWEP.PostBashTime = 0.65



SWEP.TracerNum = 1
SWEP.TracerColor = Color(255, 255, 155)



SWEP.IronSights = {
    Pos = Vector(-4.325, -7, 1.7),
    Ang = Angle(0, -0.5, -0),
    Magnification = 1.1,
    ViewModelFOV = 56,
}

SWEP.ViewModelFOVBase = 56

SWEP.SprintPos = Vector(0, 2, 0)
SWEP.SprintAng = Angle(-5, 0, 5)

SWEP.SprintMidPoint = {
    Pos = Vector(0, -1, 0),
    Ang = Angle(-2.5, 0, 2.5)
}

SWEP.ActivePos = Vector(0, 0, 0)
SWEP.ActiveAng = Angle(0, 0, 0)

SWEP.MovingMidPoint = {
    Pos = Vector(0, -0.5, -0.5),
    Ang = Angle(0, 0, 0)
}

SWEP.MovingPos = Vector(0, -1, -1)
SWEP.MovingAng = Angle(0, 0, 0)

SWEP.CrouchPos = Vector(-0.5, -0, -1)
SWEP.CrouchAng = Angle(0, 0, 0)

SWEP.CustomizeAng = Angle(90, 0, 0)
SWEP.CustomizePos = Vector(17, 45, 4)

SWEP.CustomizeRotateAnchor = Vector(17, -4, -4)

SWEP.CustomizeSnapshotFOV = 60
SWEP.CustomizeSnapshotPos = Vector(0, 30, 2)
SWEP.CustomizeNoRotate = false

SWEP.PeekMaxFOV = 56

SWEP.PeekPos = Vector(-1, 3, -4)
SWEP.PeekAng = Angle(0, 0, -30)



SWEP.HoldType = "ar2"
SWEP.HoldTypeSprint = "ar2"
SWEP.HoldTypeHolstered = "ar2"
SWEP.HoldTypeSights = "ar2"
SWEP.HoldTypeCustomize = "slam"
SWEP.HoldTypeBlindfire = "pistol"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_SHOTGUN
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_MAGIC
SWEP.AnimDraw = false



SWEP.MuzzleParticle = "weapon_muzzle_flash_autoshotgun"
SWEP.AfterShotParticle = "weapon_muzzle_smoke"
SWEP.MuzzleEffectQCA = 1
SWEP.ProceduralViewQCA = 1

SWEP.CamQCA = 3
SWEP.CamQCA_Mult = 0.5

SWEP.ShellModel = "models/models/weapons/shared/shell_shotgun.mdl"
SWEP.ShellSounds = ARC9.ShotgunShellSoundsTable
SWEP.ShellCorrectAng = Angle(0, 180, 0)
SWEP.ShellScale = 2
SWEP.ShellPhysBox = Vector(0.5, 0.5, 2)

SWEP.ShouldDropMag = false
SWEP.ShouldDropMagEmpty = false

SWEP.EjectDelay = 0.1

SWEP.ShotgunReload = true



local path = "weapons/csgo/nova/"

SWEP.ShootSound = "CSGO.NOVA.Fire"
SWEP.ShootSoundSilenced = "CSGO.xm1014.Fire_Silenced"
SWEP.DistantShootSound = "CSGO.NOVA.Fire.Distance"
SWEP.DryFireSound = "weapons/clipempty_rifle.wav"

SWEP.FiremodeSound = "weapons/csgo/auto_semiauto_switch.wav"

SWEP.HideBones = { "v_weapon.m3_SHELL" }

SWEP.HideBonesSilenced = {}

SWEP.ReloadHideBoneTables = {
}

SWEP.Animations = {
    ["fire"] = {
        Source = {"shoot1"},
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
    ["cycle"] = {
        Source = {"pump"},
        EventTable = {
            {s = path .. "nova_pump.wav", t = 0/30},
        },
    },
    ["reload_start"] = {
        Source = "reload_start",
        IKTimeLine = {
            {
                t = 0,
                lhik = 1,
                rhik = 1
            },
            {
                t = 1,
                lhik = 0,
                rhik = 1
            },
        },
    },
    ["reload_insert"] = {
        Source = "reload_loop",
        IKTimeLine = {
            {
                t = 0,
                lhik = 0,
                rhik = 1
            },
            {
                t = 1,
                lhik = 0,
                rhik = 1
            },
        },
        EventTable = {
            {s = "CSGO.Nova.Shell_Insert", t = 5/30},
        },
    },
    ["reload_finish"] = {
        Source = "reload_end",
        IKTimeLine = {
            {
                t = 0,
                lhik = 0,
                rhik = 1
            },
            {
                t = 0.4,
                lhik = 1,
                rhik = 1
            },
            {
                t = 1,
                lhik = 1,
                rhik = 1
            },
        },
    },
    ["reload_finish_empty"] = {
        Source = "reload_end_empty",
        IKTimeLine = {
            {
                t = 0,
                lhik = 0,
                rhik = 1
            },
            {
                t = 0.5,
                lhik = 1,
                rhik = 1
            },
            {
                t = 1,
                lhik = 1,
                rhik = 1
            },
        },
        EventTable = {
            {s = path .. "nova_pump.wav", t = 10/30},
        },
    },
    ["ready"] = {
        Source = {"draw"},
        IKTimeLine = {
            {
                t = 0,
                lhik = 0,
                rhik = 1
            },
            {
                t = 0.25,
                lhik = 0,
                rhik = 1
            },
            {
                t = 0.75,
                lhik = 1,
                rhik = 1
            },
        },
        EventTable = {
            {s = path .. "nova_draw.wav", t = 0/30},
            {s = path .. "nova_pump.wav", t = 19/30},
        },
    },
    ["draw"] = {
        Source = "draw_short",
    },
    ["holster"] = {
        Source = "holster",
        EventTable = {
            {s = "CSGO.Item.Movement", t = 0/30},
        },
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
    ["idle"] = {
        Source = "idle",
    },
    ["idle_sprint"] = {
        Source = "sprint",
        Time = 0.5,
    },
    ["exit_sprint"] = {
        Source = "sprint_out",
        Time = 0.7,
    },
    ["enter_sprint"] = {
        Source = "sprint_in",
        Time = 0.7,
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
    ["inspect"] = {
        Source = "lookat01",
        MinProgress = 0.9,
        FireASAP = true,
        IKTimeLine = {
            {
                t = 0,
                lhik = 1,
                rhik = 1
            },
            {
                t = 0.25,
                lhik = 1,
                rhik = 1
            },
            {
                t = 0.5,
                lhik = 0,
                rhik = 1
            },
            {
                t = 0.9,
                lhik = 0,
                rhik = 1
            },
            {
                t = 1,
                lhik = 1,
                rhik = 1
            },
        },
        EventTable = {
            {s = "weapons/csgo/movement1.wav", t = 2/30},
            {s = "weapons/csgo/movement2.wav", t = 44/30},
            {s = "weapons/csgo/movement3.wav", t = 117/30},
        },
    },
    ["bash"] = {
        Source = {"melee", "melee2", "melee3", "melee4"},
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
}

SWEP.Hook_Think	= ARC9.CSGO.BlendSights



SWEP.DefaultBodygroups = "000000000"
















SWEP.AttachmentElements = {
    ["pistolgrip"] = { Bodygroups = { { 1, 1 } } },
    ["csgo_m3_mag_7"] = { Bodygroups = { { 2, 1 } } },
    ["csgo_m3_mag_4"] = { Bodygroups = { { 2, 2 } } },
    ["csgo_m3_barrel_long"] = { Bodygroups = { { 3, 1 } } },
    ["csgo_m3_barrel_short"] = { Bodygroups = { { 3, 2 } } },
}

SWEP.Attachments = {
    {
        PrintName = ARC9:GetPhrase("csgo_category_top"),
        Bone = "v_weapon.M3_PARENT",
        Pos = Vector(0, -1.35, 8.35),
        Ang = Angle(90, 0, -90),
        Category = {"csgo_rail_optic_alt"},
        CorrectiveAng = Angle(0, 0, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_barrel"),
        Bone = "v_weapon.M3_PARENT",
        Category = "go_m3_barrel",
        Pos = Vector(0, -1.8, 21),
        Icon_Offset = Vector(0, 0, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_muzzle"),
        DefaultAttName = "Standard Muzzle",
        Category = {"muzzle_shotgun","muzzle"},
        Bone = "v_weapon.m3_Parent",
        Pos = Vector(0, -1.8, 25.3),
        Ang = Angle(90, 0, -90),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_side"),
        DefaultAttName = "Default",
        Category = "csgo_rail_tac",
        Bone = "v_weapon.M3_PUMP",
        Pos = Vector(-1.4, -0.3, 3.5),
        Ang = Angle(90, 0, 90),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_underbarrel"),
        DefaultAttName = "Default",
        Category = "csgo_rail_ub",
        Bone = "v_weapon.M3_PUMP",
        Pos = Vector(-0.3, 1, 2),
        Ang = Angle(90, 0, 90),
        Scale = 1,
        CorrectiveAng = Angle(-0.7, -0.8, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_mag"),
        Bone = "v_weapon.m3_Parent",
        Category = "go_m3_mag",
		Pos = Vector(0, -0.5, 22),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_pistolgrip"),
        Bone = "v_weapon.m3_Parent",
        Category = "go_m3_stock",
        InstalledElements = {"pistolgrip"},
        Ang = Angle(90, 0, 90),
        Pos = Vector(0, 1.02, 2.05),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_ammo"),
        Bone = "v_weapon.M3_LOADER",
        Category = "go_ammo_sg",
		Pos = Vector(0, 0.5, 2),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_perk"),
        Category = {"go_perk","go_perk_bolt"},
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, 3, 10),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_skins"),

        Category = "go_skins_m3",
		InstalledElements = {"skins"},
		ExcludeElements = {"camos"},
		CosmeticOnly = true,
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, 3, 10),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/m3_a.mdl",
        Category = "stickers",
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, -1, 4),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/m3_b.mdl",
        Category = "stickers",
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, -1, 6.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/m3_c.mdl",
        Category = "stickers",
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, -1, 8.75),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/m3_d.mdl",
        Category = "stickers",
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, -1, 17),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_camo"),
        Category = {"universal_camo"},
		InstalledElements = {"camos"},
		ExcludeElements = {"skins"},
        CosmeticOnly = true,
		Bone = "v_weapon.M3_PARENT",
		Pos = Vector(0, 3, 8.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_charm"),
        Category = "charm",
        Bone = "v_weapon.m3_Parent",
        Pos = Vector(0.625, -1, 2.5),
        Ang = Angle(90, 0, -90),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_stats"),
        Category = "killcounter",
        Bone = "v_weapon.m3_Parent",
        Ang = Angle(90, 0, -90),
        Pos = Vector(0.45, -2.35, 4.6),
		CosmeticOnly = true,
    },
}

SWEP.GripPoseParam = 4
SWEP.GripPoseParam2 = 1
