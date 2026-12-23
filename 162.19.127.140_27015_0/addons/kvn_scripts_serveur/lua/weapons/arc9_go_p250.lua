-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/arc9_go_p250.lua
AddCSLuaFile()

SWEP.Base = "arc9_go_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - GS:R"
SWEP.SubCategory = ARC9:GetPhrase("csgo_category_slot_1")

SWEP.PrintName = ARC9:GetPhrase("csgo_weapon_p250")

SWEP.Class = ARC9:GetPhrase("csgo_class_weapon_pistol")

SWEP.Trivia = {
    [ARC9:GetPhrase("csgo_trivia_country")] = ARC9:GetPhrase("csgo_trivia_country_usa"),
    [ARC9:GetPhrase("csgo_trivia_caliber")] = ARC9:GetPhrase("csgo_caliber_357sig"),
    [ARC9:GetPhrase("csgo_trivia_weight")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_val"), 0.720, 0.72 * 2.20),
    [ARC9:GetPhrase("csgo_trivia_weight_projectile")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_projectile_val"), 115 ),


}

SWEP.Credits = {
    [ARC9:GetPhrase("csgo_trivia_authors")] = "Twilight Sparkle/SlogoKolt/Arctic/TheOnly8Z/Matsilagi/CturiX",
    [ARC9:GetPhrase("csgo_trivia_assets")] = "Valve/New World Interactive"
}

SWEP.Description = ARC9:GetPhrase("csgo_description_p250")

SWEP.ViewModel = "models/weapons/csgo/c_pist_p250.mdl"
SWEP.WorldModel = "models/weapons/w_pist_p228.mdl"
SWEP.DefaultBodygroups = "0000000"

SWEP.Slot = 1

SWEP.MirrorVMWM = true
SWEP.NoTPIKVMPos = true
SWEP.WorldModelMirror = "models/weapons/csgo/c_pist_p250.mdl"
SWEP.WorldModelOffset = {
    Pos = Vector(-12.5, 2.25, -1.75),
    Ang = Angle(-12.5, -5, 180),
    Scale = 1,
    TPIKPos = Vector(-16, 4, -4),
    TPIKAng = Angle(-7.5, 5, 175)
}



SWEP.DamageMax = 28
SWEP.DamageMin = 8

SWEP.DamageRand = 0.1

SWEP.RangeMin = 600
SWEP.RangeMax = 4000

SWEP.Penetration = 10

SWEP.ImpactForce = 8



SWEP.PhysBulletMuzzleVelocity = 1100 * 12
SWEP.PhysBulletGravity = 1.5
SWEP.PhysBulletDrag = 1.15



SWEP.Ammo = "pistol"

SWEP.ChamberSize = 1
SWEP.ClipSize = 13
SWEP.SupplyLimit = 6
SWEP.SecondarySupplyLimit = 6

SWEP.ReloadInSights = false
SWEP.DrawCrosshair = true
SWEP.Crosshair = true



SWEP.RPM = 400

SWEP.Firemodes = {
    {
        Mode = 1,

    }
}



SWEP.Recoil = 1.3

SWEP.RecoilSeed = 9788


SWEP.RecoilUp = 0.5
SWEP.RecoilSide = 0.6



SWEP.RecoilRandomUp = 0.3
SWEP.RecoilRandomSide = 0.3

SWEP.RecoilPerShot = 0.33
SWEP.RecoilMax = 1

SWEP.RecoilDissipationRate = 3
SWEP.RecoilResetTime = 0

SWEP.RecoilAutoControl = 3
SWEP.RecoilAutoControlShooting = 0.5

SWEP.RecoilKick = 1

SWEP.RecoilMultCrouch = 0.7
SWEP.RecoilMultHipFire = 1
SWEP.RecoilMultSights = 1

SWEP.UseVisualRecoil = true
SWEP.VisualRecoilPunch = 0.5
SWEP.VisualRecoilUp = 2
SWEP.VisualRecoilUpSights = 3
SWEP.VisualRecoilSide = .5
SWEP.VisualRecoilSideSights = .05
SWEP.VisualRecoilRoll = 1

SWEP.VisualRecoilPositionBump = 1
SWEP.VisualRecoilPositionBumpUp = 1
SWEP.VisualRecoilPositionBumpUpSights = 0.35
SWEP.VisualRecoilMultCrouch = .8
SWEP.VisualRecoilMultSights = 1

SWEP.VisualRecoilDampingConst = 200
SWEP.VisualRecoilSpringPunchDamping = 12



SWEP.Spread = 0

SWEP.SpreadAddRecoil = 0.055

SWEP.SpreadAddMove = 0.03
SWEP.SpreadAddMidAir = 0.03
SWEP.SpreadAddHipFire = 0

SWEP.RecoilModifierCapSights = 0.2



SWEP.AimDownSightsTime = 0.2
SWEP.SprintToFireTime = 0.2



SWEP.SwayAddSights = 0.2



SWEP.Bash = true
SWEP.PrimaryBash = false
SWEP.PreBashTime = 0.13
SWEP.PostBashTime = 0.6



SWEP.TracerNum = 1
SWEP.TracerColor = Color(255, 255, 155)



SWEP.IronSights = {
    Pos = Vector(-2.5, -3, 1),
    Ang = Angle(0.26, 1.2, 0),
    Magnification = 1.1,
    ViewModelFOV = 56,
}

SWEP.ViewModelFOVBase = 56

SWEP.SprintPos = Vector(-1, 2, 0)
SWEP.SprintAng = Angle(0, 0, 0)

SWEP.SprintMidPoint = {
    Pos = Vector(-0.5, -2.5, 0),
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
SWEP.CustomizePos = Vector(17.5, 35, 4.5)

SWEP.CustomizeRotateAnchor = Vector(17.5, -2.75, -4)

SWEP.CustomizeSnapshotFOV = 60
SWEP.CustomizeSnapshotPos = Vector(0, 5, 0)
SWEP.CustomizeSnapshotAng = Angle(0, 0, 0)
SWEP.CustomizeNoRotate = false

SWEP.PeekMaxFOV = 56

SWEP.PeekPos = Vector(-1, 0, -5)
SWEP.PeekAng = Angle(0, 0, -50)



SWEP.HoldType = "revolver"
SWEP.HoldTypeSprint = "revolver"
SWEP.HoldTypeHolstered = "revolver"
SWEP.HoldTypeSights = "revolver"
SWEP.HoldTypeCustomize = "slam"
SWEP.HoldTypeBlindfire = "pistol"
SWEP.HoldTypeNPC = "pistol"

SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_AR2
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_MAGIC
SWEP.AnimDraw = false



SWEP.MuzzleParticle = "weapon_muzzle_flash_pistol"
SWEP.AfterShotParticle = "muzzle_smoke_trace"
SWEP.MuzzleEffectQCA = 1
SWEP.ProceduralViewQCA = 1

SWEP.CamQCA = 1
SWEP.CamQCA_Mult = 1
SWEP.CamCoolView = true

SWEP.ShouldDropMag = true
SWEP.ShouldDropMagEmpty = true

SWEP.ShellModel = "models/models/weapons/shared/shell_9mm_hr.mdl"
SWEP.ShellSounds = ARC9.PistolShellSoundsTable
SWEP.ShellCorrectAng = Angle(0, 0, 0)
SWEP.ShellScale = 0.09
SWEP.ShellPhysBox = Vector(0.5, 0.5, 2)

SWEP.ShouldDropMag = true
SWEP.DropMagazineModel = "models/weapons/csgo/mags/w_pist_p250_mag.mdl"
SWEP.DropMagazineSounds = {"physics/metal/weapon_impact_soft1.wav", "physics/metal/weapon_impact_soft2.wav", "physics/metal/weapon_impact_soft3.wav"}
SWEP.DropMagazineAmount = 1
SWEP.DropMagazineTime = 0.45
SWEP.DropMagazineQCA = 3



local path = "weapons/csgo/p250/"

SWEP.ShootSound = "CSGO.P250.Fire"
SWEP.ShootSoundSilenced = "CSGO.P250.Silenced_Fire"
SWEP.DistantShootSound = "CSGO.P250.Distance_Fire"
SWEP.DryFireSound = "weapons/clipempty_rifle.wav"

SWEP.FiremodeSound = "weapons/csgo/auto_semiauto_switch.wav"

SWEP.HideBones = {
}

SWEP.HideBonesSilenced = {}

SWEP.ReloadHideBoneTables = {
}

SWEP.Animations = {
    ["fire"] = {
        Source = {"shoot1", "shoot2", "shoot3"},
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
    ["fire_alt"] = {
        Source = {"shoot1_ads"},
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
    ["fire_sights"] = {
        Source = {"shoot1_ads"},
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
    },
    ["reload"] = {
        Source = "reload_short",
		RefillProgress = 0.6,
		MinProgress = 0.925,
		FireASAP = true,
        IKTimeLine = {
            {t = 0,	lhik = 1, rhik = 0},
            {t = 0.2, lhik = 0, rhik = 0},
            {t = 0.65, lhik = 0, rhik = 0},
            {t = 1, lhik = 1, rhik = 1},
        },			
        EventTable = {
            {s = path .. "p250_clipout.wav", t = 12/30},
            {s = path .. "p250_clipin.wav", t = 25/30},
        },
    },
    ["reload_empty"] = {
        Source = "reload",
		RefillProgress = 0.8,
		MinProgress = 0.975,
		FireASAP = true,
        IKTimeLine = {
            {t = 0,	lhik = 1, rhik = 0 },
            {t = 0.2, lhik = 0, rhik = 0},
            {t = 0.65, lhik = 0, rhik = 0 },
            {t = 1, lhik = 1, rhik = 1 },
        },			
        EventTable = {
            {s = path .. "p250_clipout.wav", t = 12/30},
            {s = path .. "p250_clipin.wav", t = 25/30},

            {s = path .. "p250_sliderelease.wav", t = 45/30},
        },
    },
    ["ready"] = {
        Source = "draw",
        IKTimeLine = {
            {t = 0,	lhik = 1, rhik = 0 },
            {t = 0.2, lhik = 0, rhik = 0},
            {t = 0.5, lhik = 0, rhik = 0 },
            {t = 0.8, lhik = 1, rhik = 1 },
        },				
        EventTable = {
            {s = path .. "p250_draw.wav", t = 0/30},
            {s = path .. "p250_slideback.wav", t = 8/30},
            {s = path .. "p250_sliderelease.wav", t = 14/30},
        },
    },
    ["draw"] = {
        Source = "draw_short",
    },
    ["holster"] = {
        Source = "holster",
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
        EventTable = {
            {s = "CSGO.Item.Movement", t = 0/30},
        },
    },
    ["idle"] = {
        Source = "idle",
    },
    ["idle_sprint"] = {
        Source = "sprint",
        Time = 0.525,
    },
    ["exit_sprint"] = {
        Source = "sprint_out",
        Time = 1,
    },
    ["enter_sprint"] = {
        Source = "sprint_in",
        IKTimeLine = {{t = 0, lhik = 1, rhik = 1}},
        Time = 1,
    },
    ["inspect"] = {
        Source = "lookat01",
        MinProgress = 0.9,
        FireASAP = true,
        IKTimeLine = {
            {t = 0,	lhik = 1, rhik = 0 },
            {t = 0.1, lhik = 0, rhik = 0},
            {t = 0.75, lhik = 0, rhik = 0},
            {t = 1, lhik = 1, rhik = 1},
        },	
        EventTable = {
            {s = "CSGO.Item.Movement", t = 2/30},
            {s = "CSGO.Item.Movement", t = 175/30},
			{s = "CSGO.Item.Movement", t = 175/30},
        },
    },
    ["bash"] = {
        Source = {"melee", "melee2", "melee3"},
        IKTimeLine = {
            {
                t = 0,
                lhik = 1,
                rhik = 1
            },
            {
                t = 0.2,
                lhik = 0,
                rhik = 0
            },
            {
                t = 0.35,
                lhik = 0,
                rhik = 0
            },
            {
                t = 1,
                lhik = 1,
                rhik = 1
            },
        },
    },
}

SWEP.Hook_Think	= ARC9.CSGO.BlendEmpty










































SWEP.AttachmentElements = {
    ["csgo_p250_mag_20"] = { Bodygroups = { { 1, 1 } } },
    ["csgo_p250_slide_long"] = { Bodygroups = { { 0, 1 }, { 2, 1 } } },
    ["csgo_p250_slide_short"] = { Bodygroups = { { 0, 2 }, { 2, 2 } } },
    ["csgo_p250_slide_flux"] = { Bodygroups = { { 0, 3 }, { 2, 1 } } },
}

SWEP.HookP_NameChange = function(self, name)
	local att = self:GetElements()


	local skin = "moka_csgo_skin_p250_"

    local function GetSkinNames( skintable, skinname )
		for activeskin,skintable in pairs(skintable) do
			if att[skin .. activeskin] then
				name = name .. " | " .. ARC9:GetPhrase(skin .. activeskin .. ".printname")
			end
		end
    end

    GetSkinNames( 
	{

		contour = "",
		verdigris = "",
		cartel = "",


		xray = "",
		asiimov = "",
		axiom = "",
		casette = "",
		cybercroc = "",
		infect = "",
		mandala = "",
		orange_gun_refined = "",
		rebuilt = "",


		apep = "",
		checker = "",
		cybershell = "",
		inferno = "",
		visions = "",
	})

	if att["arc9_stat_stattrak"] then
		name = "StatTrak™ " .. name
	end

    return name
end

SWEP.Attachments = {
    {
        PrintName = ARC9:GetPhrase("csgo_category_slide"),
		DefaultAttName = "Standard",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(-0.025, -2.6, 2),
        Ang = Angle(90, 0, -90),		
        Category = "go_p250_slide",
		CorrectiveAng = Angle(0.67, 0.65, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_muzzle"),
        DefaultAttName = "Standard Muzzle",
        Category = {"muzzle","muzzle_pistols"},
        Bone = "v_weapon.glock_parent",
        Pos = Vector(-0.025, -2.6, 6.2),
        Ang = Angle(90, 0, -90),
        Scale = 0.9,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_top"),
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, -0.5, 4),
        Ang = Angle(90, 0, -90),
		ExcludeElements = {"slide_flux"},
        Category = {"csgo_rail_optic_pistols",},
		Scale = 1,
		CorrectiveAng = Angle(0.67, 0.65, 0),
    },










    {
        PrintName = ARC9:GetPhrase("csgo_category_tactical"),
        DefaultAttName = "Default",
        Category = {"csgo_tac","csgo_tac_pistols"},
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, -1.4, 5),
        Ang = Angle(90, 180, 90),
		Scale = 1.1,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_mag"),
		Bone = "v_weapon.glock_magazine",
        Category = "go_p250_mag",
        Pos = Vector(0, -0.75, -0.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_ammo"),
        Bone = "v_weapon.glock_magazine",
        Category = "go_ammo",
        Pos = Vector(0, 0.5, -0.3),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_perk"),
        Category = "go_perk",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, 2.5, 3.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_skins"),

        Category = "go_skins_p250",
		InstalledElements = {"skins"},
		ExcludeElements = {"camos"},
		CosmeticOnly = true,
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, 2.5, 3.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_camo"),
        Category = {"universal_camo"},
		InstalledElements = {"camos"},
		ExcludeElements = {"skins"},
        CosmeticOnly = true,
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, 2.5, 2.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/p255_a.mdl",
        Category = "stickers",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, -2.5, -0.15),
		ExcludeElements = {"slide_flux"},
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/p255_b.mdl",
        Category = "stickers",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, -2.5, 2.25),
		ExcludeElements = {"slide_flux"},
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/p255_c.mdl",
        Category = "stickers",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, -2.5, 4.35),
		ExcludeElements = {"slide_flux"},
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/p255_d.mdl",
        Category = "stickers",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, 1, -0.75),
		ExcludeElements = {"slide_flux"},
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_charm"),
        Category = "charm",
        Bone = "v_weapon.glock_slide",
        Pos = Vector(0.55, -0.5, 5),
        Ang = Angle(90, 0, -80),
	},
    {
        PrintName = ARC9:GetPhrase("csgo_category_view"),
        Category = "go_pistols_view",
        Bone = "v_weapon.glock_parent",
        Pos = Vector(0, 2.5, 2.5),
		ExcludeElements = {"slide_flux"},
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_stats"),
        Category = "killcounter",
        Bone = "v_weapon.stattrack",
        Pos = Vector(0, -0.1, 0.4),
        Ang = Angle(0, -90, 0),
		CosmeticOnly = true,
    },
}
