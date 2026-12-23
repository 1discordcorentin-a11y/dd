-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/arc9_go_usp.lua
AddCSLuaFile()

SWEP.Base = "arc9_go_base"

SWEP.Spawnable = true
SWEP.Category = "ARC9 - GS:R"
SWEP.SubCategory = ARC9:GetPhrase("csgo_category_slot_1")

SWEP.PrintName = ARC9:GetPhrase("csgo_weapon_usp")

SWEP.Class = ARC9:GetPhrase("csgo_class_weapon_pistol")

SWEP.Trivia = {
    [ARC9:GetPhrase("csgo_trivia_country")] = ARC9:GetPhrase("csgo_trivia_country_germany"),
    [ARC9:GetPhrase("csgo_trivia_caliber")] = ARC9:GetPhrase("csgo_caliber_45acp"),
    [ARC9:GetPhrase("csgo_trivia_weight")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_val"), 1, 1 * 2.20),
    [ARC9:GetPhrase("csgo_trivia_weight_projectile")] = string.format( ARC9:GetPhrase("csgo_trivia_weight_projectile_val"), 230 ),


}

SWEP.Credits = {
    [ARC9:GetPhrase("csgo_trivia_authors")] = "Twilight Sparkle/SlogoKolt/Arctic/TheOnly8Z/Matsilagi/CturiX",
    [ARC9:GetPhrase("csgo_trivia_assets")] = "Valve/New World Interactive"
}

SWEP.Description = ARC9:GetPhrase("csgo_description_usp")

SWEP.ViewModel = "models/weapons/csgo/c_pist_usp.mdl"
SWEP.WorldModel = "models/weapons/w_pist_usp.mdl"
SWEP.DefaultBodygroups = "00000"

SWEP.Slot = 1

SWEP.MirrorVMWM = true
SWEP.NoTPIKVMPos = true
SWEP.WorldModelMirror = "models/weapons/csgo/c_pist_usp.mdl"
SWEP.WorldModelOffset = {
    Pos = Vector(-12.5, 2.25, -1.75),
    Ang = Angle(-12.5, -5, 180),
    Scale = 1,
    TPIKPos = Vector(-16, 6, -4),
    TPIKAng = Angle(-7.5, 5, 175)
}



SWEP.DamageMax = 27
SWEP.DamageMin = 15

SWEP.DamageRand = 0.1

SWEP.RangeMin = 600
SWEP.RangeMax = 4000

SWEP.Penetration = 8

SWEP.ImpactForce = 8



SWEP.PhysBulletMuzzleVelocity = 1100 * 12
SWEP.PhysBulletGravity = 1.5
SWEP.PhysBulletDrag = 1.15



SWEP.Ammo = "pistol"

SWEP.ChamberSize = 1
SWEP.ClipSize = 12
SWEP.SupplyLimit = 6
SWEP.SecondarySupplyLimit = 6

SWEP.ReloadInSights = false
SWEP.DrawCrosshair = true
SWEP.Crosshair = true



SWEP.RPM = 352

SWEP.Firemodes = {
    {
        Mode = 1,
        PrintName = ARC9:GetPhrase("hud.firemode.single") .. "-S",
        Silencer = true,

    },
    {
        Mode = 1,

        Silencer = false,
        AfterShotQCA = 1,
        MuzzleEffectQCA = 1,
        IgnoreMuzzleDevice = true,
        MuzzleParticleOverride = "weapon_muzzle_flash_pistol",
        MuzzleParticleOverride_Priority = 100,
        Hook_TranslateAnimation = function(swep, anim)
            return anim .. "_silenced"
        end,

        DamageMaxAdd = 3,
        DamageMinAdd = 3,
    }
}
SWEP.FiremodeAnimLock = true




SWEP.Recoil = 0.8

SWEP.RecoilSeed = 5426


SWEP.RecoilUp = 0.5
SWEP.RecoilSide = 0.6



SWEP.RecoilRandomUp = 0.3
SWEP.RecoilRandomSide = 0.3

SWEP.RecoilMultRecoil = 1.66

SWEP.RecoilPerShot = 0.5
SWEP.RecoilMax = 1

SWEP.RecoilDissipationRate = 3
SWEP.RecoilResetTime = 0

SWEP.RecoilAutoControl = 3
SWEP.RecoilAutoControlShooting = 0.25

SWEP.RecoilKick = 1

SWEP.RecoilMultCrouch = 0.7

SWEP.UseVisualRecoil = true
SWEP.VisualRecoilPunch = 0.5
SWEP.VisualRecoilUp = 2
SWEP.VisualRecoilSide = .5
SWEP.VisualRecoilRoll = 1

SWEP.VisualRecoilPositionBump = 1
SWEP.VisualRecoilPositionBumpUp = 1
SWEP.VisualRecoilPositionBumpUpSights = 0
SWEP.VisualRecoilMultCrouch = .8


SWEP.VisualRecoilUpSights = 0
SWEP.VisualRecoilSideSights = 0
SWEP.VisualRecoilPositionBumpUpSights = 0

SWEP.VisualRecoilMultSights = 1

SWEP.VisualRecoilDampingConst = 200
SWEP.VisualRecoilSpringPunchDamping = 12



SWEP.Spread = 0

SWEP.SpreadAddRecoil = 0.045

SWEP.SpreadAddMove = 0.03
SWEP.SpreadAddMidAir = 0.03
SWEP.SpreadAddHipFire = 0

SWEP.RecoilModifierCapSights = 0.15



SWEP.AimDownSightsTime = 0.2
SWEP.SprintToFireTime = 0.2



SWEP.SwayAddSights = 0.2



SWEP.Bash = true
SWEP.PrimaryBash = false
SWEP.PreBashTime = 0.1
SWEP.PostBashTime = 0.7



SWEP.TracerNum = 1
SWEP.TracerColor = Color(255, 255, 155)



SWEP.IronSights = {
    Pos = Vector(-2.84, -2, 1.2),
    Ang = Angle(0, 0.6, 0),
    Magnification = 1.1,
    ViewModelFOV = 56,
        CrosshairInSights = false
}

SWEP.ViewModelFOVBase = 56

SWEP.SprintPos = Vector(5, 3, 1)
SWEP.SprintAng = Angle(-5, 0, 10)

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
SWEP.CustomizePos = Vector(21.5, 35, 4)

SWEP.CustomizeRotateAnchor = Vector(21.5, -2.75, -4)

SWEP.CustomizeSnapshotFOV = 60
SWEP.CustomizeSnapshotPos = Vector(0, 10, 0)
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
SWEP.MuzzleParticleSilenced = "weapon_muzzle_flash_assaultrifle_silenced"
SWEP.AfterShotParticle = "muzzle_smoke_trace"
SWEP.MuzzleEffectQCA = 3
SWEP.CaseEffectQCA = 2
SWEP.ProceduralViewQCA = 1

SWEP.CamQCA = 1
SWEP.CamQCA_Mult = 1
SWEP.CamCoolView = true

SWEP.ShouldDropMag = true
SWEP.ShouldDropMagEmpty = true

SWEP.ShellModel = "models/models/weapons/shared/shell_9mm_hr.mdl"
SWEP.ShellSounds = ARC9.PistolShellSoundsTable
SWEP.ShellCorrectAng = Angle(0, 0, 0)
SWEP.ShellScale = 0.11
SWEP.ShellPhysBox = Vector(0.5, 0.5, 2)

SWEP.ShouldDropMag = true
SWEP.DropMagazineModel = "models/weapons/csgo/mags/w_pist_usp_mag.mdl"
SWEP.DropMagazineSounds = {"physics/metal/weapon_impact_soft1.wav", "physics/metal/weapon_impact_soft2.wav", "physics/metal/weapon_impact_soft3.wav"}
SWEP.DropMagazineAmount = 1
SWEP.DropMagazineTime = 0.5
SWEP.DropMagazineQCA = 4



local path = "weapons/csgo/usp/"

SWEP.ShootSound = "CSGO.USP.Fire"
SWEP.ShootSoundSilenced = "CSGO.USP.Silenced_Fire"
SWEP.DistantShootSound = "CSGO.USP.Distance_Fire"
SWEP.DryFireSound = "weapons/clipempty_rifle.wav"

SWEP.FiremodeSound = ""

SWEP.HideBones = {
}

SWEP.HideBonesSilenced = {}

SWEP.ReloadHideBoneTables = {
}













SWEP.Animations = {
    ["fire"] = {
        Source = "shoot1",
    },
    ["fire_sights"] = {
        Source = "shoot1_ads",
    },
    ["reload"] = {
        Source = "reload_short",
		RefillProgress = 0.6,
		MinProgress = 0.925,
		FireASAP = true,
        EventTable = {
            {s = path .. "usp_clipout.wav", t = 8/30},
            {s = path .. "usp_clipin.wav", t = 20/30},
        },
    },
    ["reload_empty"] = {
        Source = "reload",
		RefillProgress = 0.85,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "usp_clipout.wav", t = 8/30},
            {s = path .. "usp_clipin.wav", t = 20/30},
            {s = path .. "usp_slideback.wav", t = 40/30},
            {s = path .. "usp_sliderelease.wav", t = 46/30},
        },
    },
    ["ready"] = {
        Source = "draw",
        EventTable = {
            {s = path .. "usp_draw.wav", t = 0/30},
            {s = path .. "usp_slideback.wav", t = 8/30},
            {s = path .. "usp_sliderelease.wav", t = 14/30},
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
        Time = 2,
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
            {s = "weapons/csgo/movement1.wav", t = 2/30},
            {s = "weapons/csgo/movement2.wav", t = 175/30},
        },
    },
    ["firemode_2"] = {
        Source = "attach",
        MinProgress = 0.9,
        FireASAP = false,
        EventTable = {
            {s = "weapons/csgo/movement1.wav", t = 2/30},
            {s = path .. "usp_silencer_screw_on_start.wav", t = 32/30},
            {s = path .. "usp_silencer_screw1.wav", t = 55/30},
            {s = path .. "usp_silencer_screw2.wav", t = 69/30},
            {s = path .. "usp_silencer_screw3.wav", t = 80/30},
            {s = path .. "usp_silencer_screw4.wav", t = 91/30},
            {s = path .. "usp_silencer_screw5.wav", t = 99/30},
            {s = "weapons/csgo/movement3.wav", t = 112/30},
        },
    },
    ["firemode_1"] = {
        Source = "detach",
        MinProgress = 0.9,
        FireASAP = false,
        HideBoneIndex = 0,
        EventTable = {
            {s = "weapons/csgo/movement1.wav", t = 9/30},
            {s = path .. "usp_silencer_screw1.wav", t = 28/30},
            {s = path .. "usp_silencer_screw2.wav", t = 48/30},
            {s = path .. "usp_silencer_screw3.wav", t = 60/30},
            {s = path .. "usp_silencer_screw4.wav", t = 70/30},
            {s = path .. "usp_silencer_screw5.wav", t = 80/30},
            {s = path .. "usp_silencer_screw_off_end.wav", t = 93/30},
            {s = "weapons/csgo/movement3.wav", t = 114/30},
        },
    },
    ["bash"] = {
        Source = "melee",
    },

    ["idle_silenced"] = {
        Source = "idle_silenced",
        HideBoneIndex = 1,
    },
    ["enter_sights_silenced"] = {
        Source = "idle_silenced",
        HideBoneIndex = 1,
    },
    ["fire_silenced"] = {
        Source = "shoot1_silenced",
        HideBoneIndex = 1,
    },
    ["fire_sights_silenced"] = {
        Source = "shoot1_ads_silenced",
    },
    ["reload_silenced"] = {
        Source = "reload_short_silenced",
        HideBoneIndex = 1,
		RefillProgress = 0.6,
		MinProgress = 0.925,
		FireASAP = true,
        EventTable = {
            {s = path .. "usp_clipout.wav", t = 8/30},
            {s = path .. "usp_clipin.wav", t = 20/30},
        },
    },
    ["reload_empty_silenced"] = {
        Source = "reload_silenced",
        HideBoneIndex = 1,
		RefillProgress = 0.85,
		MinProgress = 0.975,
		FireASAP = true,
        EventTable = {
            {s = path .. "usp_clipout.wav", t = 8/30},
            {s = path .. "usp_clipin.wav", t = 20/30},
            {s = path .. "usp_slideback.wav", t = 40/30},
            {s = path .. "usp_sliderelease.wav", t = 46/30},
        },
    },
    ["ready_silenced"] = {
        Source = "draw_silenced",
        HideBoneIndex = 1,
        EventTable = {
            {s = path .. "usp_draw.wav", t = 0/30},
            {s = path .. "usp_slideback.wav", t = 8/30},
            {s = path .. "usp_sliderelease.wav", t = 14/30},
        },
    },
    ["draw_silenced"] = {
        Source = "draw_short_silenced",
        HideBoneIndex = 1,
    },
    ["holster_silenced"] = {
        Source = "holster_silenced",
        HideBoneIndex = 1,
        EventTable = {
            {s = "CSGO.Item.Movement", t = 0/30},
        },
    },
    ["idle_sprint_silenced"] = {
        Source = "sprint_silenced",
        HideBoneIndex = 1,
    },
    ["exit_sprint_silenced"] = {
        Source = "sprint_out_silenced",
        Time = 1,
        HideBoneIndex = 1,
    },
    ["enter_sprint_silenced"] = {
        Source = "sprint_in_silenced",
        Time = 1,
        HideBoneIndex = 1,
    },
    ["inspect_silenced"] = {
        Source = "lookat01_silenced",
        HideBoneIndex = 1,
        MinProgress = 0.9,
        FireASAP = true,
        EventTable = {
            {s = "weapons/csgo/movement1.wav", t = 2/30},
            {s = "weapons/csgo/movement2.wav", t = 175/30},
        },
    },
    ["bash_silenced"] = {
        Source = "melee_silenced",
    },
}

SWEP.Hook_Think	= ARC9.CSGO.BlendEmpty



SWEP.AttachmentElements = {
    ["csgo_usp_slide_long"] = { Bodygroups = { { 3, 1 }, { 1, 1 } } },
    ["csgo_usp_slide_short"] = { Bodygroups = { { 0, 1 }, { 1, 2 }, { 3, 2 } } },
    ["csgo_usp_mag_18"] = { Bodygroups = { { 2, 1 } } },
	
    ["rocket_usb"] = { Bodygroups = { { 1, 3 } } },
}

SWEP.Hook_ModifyBodygroups = function(wep, data)  
    local model = data.model
    if wep:HasElement("rocket_usb") then model:SetBodygroup(1,3) end
    if wep:HasElement("silencer_none") then model:SetBodygroup(1,4) end
end

SWEP.HookP_NameChange = function(self, name)
	local att = self:GetElements()


	local skin = "moka_csgo_skin_usp_"

    local function GetSkinNames( skintable, skinname )
		for activeskin,skintable in pairs(skintable) do
			if att[skin .. activeskin] then
				name = name .. " | " .. ARC9:GetPhrase(skin .. activeskin .. ".printname")
			end
		end
    end

    GetSkinNames( 
	{

		silver = "",


		luggage = "",
		sandpapered = "",
		spitfire = "",
		black_lotus = "",
		cut = "",
		cyrex = "",
		flashback = "",
		kaiman = "",
		kill_confirmed = "",
		krokos = "",
		printstream = "",
		to_hell = "",
		blueprint = "",
		ct_elegant = "",
		noir = "",
		progressiv = "",


		tactical_camo = "",
		voltage = "",
		hangedman = "",
	})

	if att["csgo_skin_usp_nostalgia"] then
		name = name .. " | " .. ARC9:GetPhrase("csgo_skin_usp_nostalgia.printname")
	end

	if att["arc9_stat_stattrak"] then
		name = "StatTrak™ " .. name
	end

    return name
end

SWEP.Attachments = {
    {
        PrintName = ARC9:GetPhrase("csgo_category_slide"),
        InstalledElements = {"silencer"},
        Category = {"go_usp_slide", "csgo_why_usp"},
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, -2.75, 3.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_muzzle"),
        DefaultAttName = "Default",
        Category = {"silencers"},
        Bone = "v_weapon.silencer",
        InstalledElements = {"silencer_none"},
		RejectAttachments = {["go_supp_233"] = true},
        Pos = Vector(0, -0.8, 0),
        Ang = Angle(0, -90, 0),
        Scale = 0.9,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_top"),
        Bone = "v_weapon.223_parent",
        Pos = Vector(-0.02, -0.9, 5),
        Ang = Angle(90, 0, -90),
        Category = {"csgo_rail_optic_pistols",},
        Scale = 1,
        CorrectiveAng = Angle(0.67, 0.65, 0),
    },









    {
        PrintName = ARC9:GetPhrase("csgo_category_tactical"),
        DefaultAttName = "Default",
        Category = {"csgo_tac","csgo_tac_pistols"},
        Bone = "v_weapon.223_parent",
        Pos = Vector(-0.02, -1.75, 5.6),
        Ang = Angle(90, 180, 90),
        Scale = 1.15,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_mag"),
        Bone = "v_weapon.Clip",
        Category = "go_usp_mag",
        Pos = Vector(0, -1.5, -0.25),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_ammo"),
        Bone = "v_weapon.Clip",
        Category = "go_ammo",
        Pos = Vector(0, -0.25, 0),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_perk"),
        Category = "go_perk",
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, 2, 6),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_skins"),

        Category = "go_skins_usp",
		InstalledElements = {"skins"},
		ExcludeElements = {"camos"},
        CosmeticOnly = true,
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, 2, 6),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_223_decal_a.mdl",
        Category = "stickers",
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, 0.75, -0.25),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_223_decal_b.mdl",
        Category = "stickers",
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, -2.75, 0.1),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_223_decal_c.mdl",
        Category = "stickers",
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, -2.75, 2.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_sticker"),
        StickerModel = "models/weapons/stickers/v_models/pist_223_decal_d.mdl",
        Category = "stickers",
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, -3.25, 5.5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_camo"),
        Category = {"universal_camo"},
		InstalledElements = {"camos"},
		ExcludeElements = {"skins"},
        CosmeticOnly = true,
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, 2, 5),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_charm"),
        Category = "charm",
        Bone = "v_weapon.slide",
        Pos = Vector(0.6, 0, 1.75),
        Ang = Angle(90, 0, -85),
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_view"),
        Category = "go_pistols_view",
        Bone = "v_weapon.223_parent",
        Pos = Vector(0, 2, 5),
		CosmeticOnly = false,
    },
    {
        PrintName = ARC9:GetPhrase("csgo_category_stats"),
        Category = "killcounter",
        Bone = "v_weapon.stattrack",
        Pos = Vector(0, 0, 0),
        Ang = Angle(0, -90, 0),
        CosmeticOnly = true,
    },
}

SWEP.CustomizePosHook = function(wep, vec)
	local s1, s2, s3 = wep:HasElement("go_supp_233"), wep:HasElement("go_supp_m4"), wep:HasElement("go_supp_pbs01")
	local s4, s5, s6, s7 = wep:HasElement("go_supp_shit9"), wep:HasElement("go_supp_tirant45"), wep:HasElement("go_supp_clothwrapped"), wep:HasElement("go_supp_kriss")
	local s8 = wep:HasElement("go_supp_m110")
	
	if s1 or s2 or s3 or s4 or s5 or s6 or s7 or s8 then
		return vec - Vector(3.5, 4, 0)
	end

end

SWEP.CustomizeRotateAnchorHook = function(wep, vec)
	local s1, s2, s3 = wep:HasElement("go_supp_233"), wep:HasElement("go_supp_m4"), wep:HasElement("go_supp_pbs01")
	local s4, s5, s6, s7 = wep:HasElement("go_supp_shit9"), wep:HasElement("go_supp_tirant45"), wep:HasElement("go_supp_clothwrapped"), wep:HasElement("go_supp_kriss")
	local s8 = wep:HasElement("go_supp_m110")
	
	if s1 or s2 or s3 or s4 or s5 or s6 or s7 or s8 then
		return vec - Vector(3.5, 0, 0)
	end

end

