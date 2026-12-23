-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/arc9_go_deagle.lua
AddCSLuaFile()

SWEP.Base = "arc9_go_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - GS:R"
SWEP.SubCategory = ARC9:GetPhrase("csgo_category_slot_1")

SWEP.PrintName = ARC9:GetPhrase("csgo_weapon_deagle")

SWEP.Class = ARC9:GetPhrase("csgo_class_weapon_pistol")

SWEP.Trivia = {
    [ARC9:GetPhrase("csgo_trivia_country")] = ARC9:GetPhrase("csgo_trivia_country_israel_and_us"),
    [ARC9:GetPhrase("csgo_trivia_caliber")] = ARC9:GetPhrase("csgo_caliber_50ae"),
    [ARC9:GetPhrase("csgo_trivia_weight")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_val"), 2, 2 * 2.20),
    [ARC9:GetPhrase("csgo_trivia_weight_projectile")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_projectile_val"), 300 ),


}

SWEP.Credits = {
    [ARC9:GetPhrase("csgo_trivia_authors")] = "Twilight Sparkle/SlogoKolt/Arctic/TheOnly8Z/Matsilagi/CturiX",
    [ARC9:GetPhrase("csgo_trivia_assets")] = "Valve/New World Interactive"
}

SWEP.Description = ARC9:GetPhrase("csgo_description_deagle")

SWEP.ViewModel = "models/weapons/csgo/c_pist_deagle.mdl"
SWEP.WorldModel = "models/weapons/w_pist_deagle.mdl"
SWEP.DefaultBodygroups = "00000"

SWEP.Slot = 1

SWEP.MirrorVMWM = true
SWEP.NoTPIKVMPos = true
SWEP.WorldModelMirror = "models/weapons/csgo/c_pist_deagle.mdl"
SWEP.WorldModelOffset = {
    Pos = Vector(-12.5, 3.5, -1.25),
    Ang = Angle(-12.5, -5, 180),
    Scale = 1,
    TPIKPos = Vector(-17, 6, -4),
    TPIKAng = Angle(-7.5, 5, 175)
}



SWEP.DamageMax = 53
SWEP.DamageMin = 13

SWEP.DamageRand = 0.1

SWEP.RangeMin = 500
SWEP.RangeMax = 3500

SWEP.Penetration = 10

SWEP.ImpactForce = 11



SWEP.PhysBulletMuzzleVelocity = 1542 * 12
SWEP.PhysBulletGravity = 1.5
SWEP.PhysBulletDrag = 1.5



SWEP.Ammo = "357"

SWEP.ChamberSize = 1
SWEP.ClipSize = 7
SWEP.SupplyLimit = 6
SWEP.SecondarySupplyLimit = 6

SWEP.ReloadInSights = false
SWEP.DrawCrosshair = true
SWEP.Crosshair = true



SWEP.RPM = 267

SWEP.Firemodes = {
    {
        Mode = 1,

    }
}



SWEP.Recoil = 1.75

SWEP.RecoilSeed = 1454


SWEP.RecoilUp = 1
SWEP.RecoilSide = 0.6



SWEP.RecoilRandomUp = 0.3
SWEP.RecoilRandomSide = 0.3

SWEP.RecoilPerShot = 0.5
SWEP.RecoilMax = 1

SWEP.RecoilDissipationRate = 2
SWEP.RecoilResetTime = 0

SWEP.RecoilAutoControl = 2
SWEP.RecoilAutoControlShooting = 0.5

SWEP.RecoilKick = 2

SWEP.RecoilMultCrouch = 0.7
SWEP.RecoilMultHipFire = 1
SWEP.RecoilMultSights = .85

SWEP.UseVisualRecoil = true
SWEP.VisualRecoilPunch = 0.5
SWEP.VisualRecoilUp = 10
SWEP.VisualRecoilSide = .25
SWEP.VisualRecoilRoll = 1
SWEP.VisualRecoilUpSights = 2
SWEP.VisualRecoilSideSights = .2

SWEP.VisualRecoilPositionBump = .5
SWEP.VisualRecoilPositionBumpUp = .75
SWEP.VisualRecoilPositionBumpUpSights = 0
SWEP.VisualRecoilMultCrouch = .8
SWEP.VisualRecoilMultSights = .5

SWEP.VisualRecoilDampingConst = 120
SWEP.VisualRecoilSpringPunchDamping = 8



SWEP.Spread = 0

SWEP.SpreadAddRecoil = 0.06

SWEP.SpreadAddMove = 0.045
SWEP.SpreadAddMidAir = 0.03
SWEP.SpreadAddHipFire = 0

SWEP.RecoilModifierCapSights = 0.3



SWEP.AimDownSightsTime = 0.2
SWEP.SprintToFireTime = 0.2



SWEP.SwayAddSights = 0.2



SWEP.Bash = true
SWEP.PrimaryBash = false
SWEP.PreBashTime = 0.19
SWEP.PostBashTime = 0.7



SWEP.TracerNum = 1
SWEP.TracerColor = Color(255, 255, 155)



SWEP.IronSights = {
    Pos = Vector(-3.74, -3, 0.31),
    Ang = Angle(0.34, 0.825, 0),
    Magnification = 1.1,
    ViewModelFOV = 56,
}

SWEP.ViewModelFOVBase = 56

SWEP.SprintPos = Vector(0, -1, 0)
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
SWEP.CustomizePos = Vector(19, 32.5, 4)

SWEP.CustomizeRotateAnchor = Vector(19, -3.75, -4)

SWEP.CustomizeSnapshotFOV = 60
SWEP.CustomizeSnapshotPos = Vector(0, 5, 0)
SWEP.CustomizeSnapshotAng = Angle(0, 0, 0)
SWEP.CustomizeNoRotate = false

SWEP.PeekMaxFOV = 56

SWEP.PeekPos = Vector(0, 0, -5)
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



SWEP.MuzzleParticle = "weapon_muzzle_flash_magnum"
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
SWEP.ShellScale = 0.12
SWEP.ShellPhysBox = Vector(0.5, 0.5, 2)

SWEP.ShouldDropMag = true
SWEP.DropMagazineModel = "models/weapons/csgo/mags/w_pist_deagle_mag.mdl"
SWEP.DropMagazineSounds = {"physics/metal/weapon_impact_soft1.wav", "physics/metal/weapon_impact_soft2.wav", "physics/metal/weapon_impact_soft3.wav"}
SWEP.DropMagazineAmount = 1
SWEP.DropMagazineTime = 0.3
SWEP.DropMagazineQCA = 3



local path = "weapons/csgo/deagle/"
local speclook = "deagle_special_lookat_f"

SWEP.ShootSound = "CSGO.Deagle.Fire"
SWEP.ShootSoundSilenced = "CSGO.Deagle.Fire_Silenced"
SWEP.DistantShootSound = "CSGO.Deagle.Fire.Distance"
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
    },
    ["fire_alt"] = {
        Source = "shoot_alt",
    },
    ["fire_sights"] = {
        Source = "shoot1_ads",
    },
    ["reload"] = {
        Source = "reload_short",
		RefillProgress = 0.75,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "de_clipout.wav", t = 8/30},
            {s = path .. "de_clipin.wav", t = 19/30},
        },
    },  
	["1_reload"] = {
        Source = "reload_short_tacticool",
		RefillProgress = 0.75,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "de_clipout.wav", t = 15/30},
            {s = path .. "de_clipin.wav", t = 32/30},
        },
    },
    ["reload_empty"] = {
        Source = "reload",
		RefillProgress = 0.8,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "de_clipout.wav", t = 8/30},
            {s = path .. "de_clipin.wav", t = 19/30},
            {s = path .. "de_slideback.wav", t = 41/30},
            {s = path .. "de_slideforward.wav", t = 47/30},
        },
    },   
	["1_reload_empty"] = {
        Source = "reload_tacticool",
		RefillProgress = 0.8,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "de_clipout.wav", t = 15/30},
            {s = path .. "de_clipin.wav", t = 32/30},
            {s = path .. "de_slideback.wav", t = 52/30},
            {s = path .. "de_slideforward.wav", t = 58/30},
        },
    },
    ["2_reload"] = {
        Source = "reload_short_alt",
		RefillProgress = 0.6,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "de_clipout.wav", t = 10/30},
            {s = path .. "de_clipin.wav", t = 25/30},
        },
    },
    ["3_reload_empty"] = {
        Source = "reload_alt",
		RefillProgress = 0.8,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "de_clipout.wav", t = 10/30},
            {s = path .. "de_clipin.wav", t = 25/30},

            {s = path .. "de_slideforward.wav", t = 47/30},
        },
    },
    ["ready"] = {
        Source = "draw",
        EventTable = {
            {s = path .. "de_draw.wav", t = 0/30},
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
        Time = 1,
    },
    ["inspect"] = {
        Source = "lookat01",
        MinProgress = 0.9,
        FireASAP = true,
        EventTable = {
            {s = "CSGO.Item.Movement", t = 2/30},
            {s = "CSGO.Item.Movement", t = 38/30},
			{s = "CSGO.Item.Movement", t = 43/30},
			{s = "CSGO.Item.Movement", t = 131/30},
			{s = "CSGO.Item.Movement", t = 137/30},
        },
    },
    ["1_inspect"] = {
        Source = "lookat01_alt",
        MinProgress = 0.9,
        FireASAP = true,
        EventTable = {
            {s = path .. speclook .. "009.wav", t = 09/30},
            {s = path .. speclook .. "036.wav", t = 36/30},
            {s = path .. speclook .. "057.wav", t = 57/30},
            {s = path .. speclook .. "081.wav", t = 81/30},
            {s = path .. speclook .. "111.wav", t = 111/30},
            {s = path .. speclook .. "133.wav", t = 133/30},
            {s = path .. speclook .. "166.wav", t = 166/30},
            {s = path .. speclook .. "193.wav", t = 193/30},
            {s = path .. speclook .. "228.wav", t = 228/30},
        },
    },
    ["bash"] = {
        Source = {"melee", "melee2", "melee3"}
    },
}

SWEP.Hook_Think	= ARC9.CSGO.BlendEmpty



SWEP.AttachmentElements = {
    ["csgo_deagle_mag_extend"] = { Bodygroups = { { 1, 1 } } },
    ["csgo_deagle_c"] = { Bodygroups = { { 2, 1 } } },
    ["csgo_deagle_c_2"] = { Bodygroups = { { 2, 2 } } },
    ["csgo_deagle_barrel"] = { Bodygroups = { { 2, 3 } } },
}

SWEP.HookP_NameChange = function(self, name)
	local att = self:GetElements()


	local skin = "moka_csgo_skin_deagle_"

    local function GetSkinNames( skintable, skinname )
		for activeskin,skintable in pairs(skintable) do
			if att[skin .. activeskin] then
				name = name .. " | " .. ARC9:GetPhrase(skin .. activeskin .. ".printname")
			end
		end
    end

    GetSkinNames( 
	{

		etched = "Heirloom",
		handcannon = "Hand Cannon",
		pilot = "Pilot",
		constable = "Directive",
		corinthian = "Corinthian",
		naga = "Naga",
		kumichodragon = "Kumicho Dragon",


		printstream = "Printstream",
		trigger_discipline = "Trigger Discipline",
		aureus = "Conspiracy",
		kitch = "Ocean Drive",
		replica = "Blue Ply",
		corroden = "Oxide Blaze",


		fennec = "Fennec Fox",
		aggressor = "Code Red",
		exo = "Light Rail",
		mecha = "Mecha Industries",
	})

	if att["csgo_skin_deagle_admin"] then
		name = name .. " | Administrator"
	end

	if att["arc9_stat_stattrak"] then
		name = "StatTrak™ " .. name
	end

    return name
end

SWEP.Attachments = {
    {
        PrintName = ARC9:GetPhrase("csgo_category_slide"),
		Bone = "v_weapon.deagle_parent",
        Category = "go_deagle_long_slide",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(-0.025, -3.1, 7.5),
        Ang = Angle(90, 0, -90),
		Scale = 0.8,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_muzzle"),
        DefaultAttName = "Standard Muzzle",
        Category = {"muzzle","muzzle_pistols","muzzle_sil_pist","muzzle_pist_d"},
		ExcludeElements = {
			"csgo_deagle_c",
			"csgo_deagle_c_2"
		},
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(-0.025, -3.1, 8.74),
        Ang = Angle(90, 0, -90),
		Scale = 0.8,
    },









    {
        PrintName = ARC9:GetPhrase("csgo_category_optics"),
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, -3.4, 5),
        Ang = Angle(90, 0, -90),
        Category = {"csgo_optics_pistols"},

		ExcludeElements = {"csgo_rail_optic_pistols"},
        CorrectiveAng = Angle(1, 0.4, 0),
		Scale = 1,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_tactical"),
        DefaultAttName = "Default",
        Category = {"csgo_tac","csgo_tac_pistols"},
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, -1.75, 4.5),
        Ang = Angle(90, 180, 90),
		Scale = 1,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_mag"),
		Bone = "v_weapon.deagle_clip",
        Category = "go_deagle_mag",
        Pos = Vector(0, -2.5, 0.25),
        Ang = Angle(0, 0, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_ammo"),
        Bone = "v_weapon.deagle_clip",
        Category = "go_ammo",
        Pos = Vector(0, -1, 0),
        Ang = Angle(0, 0, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_perk"),
        Category = "go_perk",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, 2.5, 4),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_skins"),

        Category = "go_skins_deagle",
		InstalledElements = {"skins"},
		ExcludeElements = {"camos"},
		CosmeticOnly = true,
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, 2.5, 4),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_camo"),
        Category = {"universal_camo"},
		InstalledElements = {"camos"},
		ExcludeElements = {"skins"},
        CosmeticOnly = true,
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, 2.5, 3),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_deagle_decal_a.mdl",
        Category = "stickers",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, -0.75, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_deagle_decal_b.mdl",
        Category = "stickers",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, -2.8, 1),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_deagle_decal_c.mdl",
        Category = "stickers",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, -2.8, 3),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_deagle_decal_d.mdl",
        Category = "stickers",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, -2.8, 6.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_charm"),
        Category = "charm",
        Bone = "v_weapon.deagle_slide",
        Pos = Vector(0.5, 0, 5),
        Ang = Angle(90, 0, -90),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_view"),
        Category = "go_pistols_view3",
        Bone = "v_weapon.deagle_parent",
        Pos = Vector(0, 2.5, 3),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_stats"),
        Category = "killcounter",

        Bone = "v_weapon.deagle_slide",

        Pos = Vector(0.55, 0.3, 3),
        Ang = Angle(90, -90, 0),
		CosmeticOnly = true,
    },
}
