-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/arc9_go_nade_flashbang.lua
SWEP.CustomSelectIcon = Material("vgui/hud/arc9_go_nade_decoy")

SWEP.Base = "arc9_base_nade"
SWEP.Category = "ARC9 - GS:R"
SWEP.SubCategory = ARC9:GetPhrase("csgo_category_slot_6")
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.NoDynamicKillIcon = true
SWEP.NotForNPCs = true
SWEP.NoAimAssist = true

SWEP.PrintName = ARC9:GetPhrase("csgo_weapon_nade_flashbang")
SWEP.Class = ARC9:GetPhrase("csgo_class_weapon_grenade")
SWEP.Description = ARC9:GetPhrase("csgo_description_nade_flashbang")

SWEP.Trivia = {
    [ARC9:GetPhrase("csgo_trivia_country")] = ARC9:GetPhrase("csgo_trivia_country_usa"),
}

SWEP.Credits = {
    [ARC9:GetPhrase("csgo_trivia_authors")] = "Twilight Sparkle/SlogoKolt/Arctic/TheOnly8Z/Matsilagi/CturiX",
    [ARC9:GetPhrase("csgo_trivia_assets")] = "Valve"
}

SWEP.Slot = 4

SWEP.Firemodes = {
    {
        Mode = 1,
        PrintName = ARC9:GetPhrase("csgo_firemode_throwable")

    },
}

SWEP.UseHands = true

SWEP.ViewModel = "models/weapons/csgo/v_eq_flashbang.mdl"
SWEP.WorldModel = "models/weapons/csgo/w_eq_flashbang.mdl"
SWEP.MirrorVMWM = false
SWEP.WorldModelOffset = {
    Pos        =    Vector(-3, 5, -7.5),
    Ang        =    Angle(5, 7, 180),
    Bone    =    "ValveBiped.Bip01_R_Hand",
    TPIKPos = Vector(-7, 1, -0),
    TPIKAng = Angle(0, 0, 180),
    Scale = 1,
}

SWEP.BottomlessClip = true
SWEP.ChamberSize = 0
SWEP.ClipSize = 1
SWEP.SupplyLimit = 3
SWEP.SecondarySupplyLimit = 0
SWEP.Crosshair = true

SWEP.FreeAimRadius = 0
SWEP.Sway = 0

SWEP.ShootEnt = "arc9_gsr_thrownflash"
SWEP.Ammo = "grenade"

SWEP.Throwable = true
SWEP.Tossable = true
SWEP.ThrowAnimSpeed = 1

SWEP.FuseTimer = -1

SWEP.ThrowForceMin = 500
SWEP.ThrowForceMax = 1000
SWEP.TossForce = 250

SWEP.ThrowChargeTime = 1

SWEP.ThrowTumble = true
SWEP.Disposable = true 

SWEP.QuickSwapTo = true
SWEP.NoHolsterOnPrimed = true
SWEP.CanLean = false
SWEP.CantSafety = true 
SWEP.IsQuickGrenade = true



SWEP.HasSights = false

SWEP.ViewModelFOVBase = 56

SWEP.SprintPos = Vector(0, -1, -0.3)
SWEP.SprintAng = Angle(3, -5, 0)

SWEP.SprintMidPoint = {
    Pos = Vector(0, -1.5, -0.15),
    Ang = Angle(0, 0, 0)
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

SWEP.CustomizeAng = Angle(0, 5, 7.5)
SWEP.CustomizePos = Vector(-4.25, 7, 4)

SWEP.CustomizeSnapshotAng = Angle(90, 0, 0)
SWEP.CustomizeSnapshotPos = Vector(-13, 10, 3)
SWEP.CustomizeSnapshotFOV = 90
SWEP.CustomizeNoRotate = false



SWEP.HoldType = "slam"
SWEP.HoldTypeSprint = "slam"
SWEP.HoldTypeHolstered = "slam"
SWEP.HoldTypeSights = "slam"
SWEP.HoldTypeCustomize = "slam"
SWEP.HoldTypeBlindfire = "pistol"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_AR2
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_MAGIC
SWEP.AnimDraw = false


SWEP.Animations = {
    ["idle"] = {
        Source = "idle",
    },
    ["idle_primed"] = {
        Source = "idle_primed"
    },
    ["draw"] = {
        Source = "deploy",
    },
    ["holster"] = {
        Source = "holster",
		Mult = 0.5,
        EventTable = {
            {s = "CSGO.Item.Movement", t = 0/30},
        },
    },
    ["pullpin"] = {
        Source = "pullpin",
        MinProgress = 0.666,
        FireASAP = true,
        EventTable = {
            {s = "weapons/csgo/hegrenade/pinpull_start.wav", t = 0},
            {s = "weapons/csgo/hegrenade/pinpull.wav", t = 10/30},
        },
    },
    ["throw"] = {
        Source = "throw",
        EventTable = {
            {s = "weapons/csgo/hegrenade/grenade_throw.wav", t = 0},
        },
        MinProgress = 0.3
    },
    ["toss"] = {
        Source = "underhand",
        EventTable = {
            {s = "weapons/csgo/hegrenade/grenade_throw.wav", t = 0},
        },
        MinProgress = 0.3
    },
    ["idle_sprint"] = {
        Source = "sprint",
    },
    ["enter_sprint"] = {
        Source = "sprint_in",
    },
    ["exit_sprint"] = {
        Source = "sprint_out",
    },
    ["quicknade"] = {
        Source = "pullpin",
        MinProgress = 0.666,
        FireASAP = true,
        EventTable = {
            {s = "weapons/csgo/hegrenade/pinpull_start.wav", t = 0},
            {s = "weapons/csgo/hegrenade/pinpull.wav", t = 10/30},
        },
    },
}



SWEP.Attachments = {
    {
        PrintName = ARC9:GetPhrase("csgo_category_functions"),
        Category = {"go_nade_type"},
    },
}
