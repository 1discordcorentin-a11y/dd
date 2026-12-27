-- oink.industries
-- lua source: addons/marnal_armes/lua/weapons/tfa_inss_wpn_m110sass.lua
if CLIENT then
    SWEP.BounceWeaponIcon = false
    SWEP.DrawWeaponInfoBox = false
    SWEP.WepSelectIcon = surface.GetTextureID( "marnal/armes/vgui/inss_icons/tfa_inss_wpn_m110sass" )
    killicon.Add( "tfa_inss_wpn_m110sass", "marnal/armes/vgui/inss_icons/tfa_inss_wpn_m110sass", Color( 255, 255, 255, 255 ) )
end

SWEP.TFADataVersion             = 1

----------------- Basic Garry's Mod SWEP structure stats / TFA Base properties
SWEP.Base                       = "tfa_gun_base"
SWEP.Category                   = "TFA Insurgency" -- The category.
SWEP.Manufacturer               = "Knight’s Armament Company" -- Gun Manufactrer (e.g. Hoeckler and Koch)
SWEP.Spawnable                  = true -- Can you, as a normal user, spawn this?
SWEP.AdminSpawnable             = false -- Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair              = true      -- Draw the crosshair?

-- AKA DrawCrosshairIS
SWEP.DrawCrosshairIronSights    = false -- Draw the crosshair in ironsights?
SWEP.PrintName                  = "M110 SASS"       -- Weapon name (Shown on HUD)
SWEP.Slot                       = 3             -- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos                    = 1            -- Position in the slot
SWEP.AutoSwitchTo               = true      -- Auto switch to if we pick it up
SWEP.AutoSwitchFrom             = true      -- Auto switch from if you pick up a better weapon
SWEP.Weight                     = 30            -- This controls how "good" the weapon is for autopickup.
SWEP.Type                       = "Sniper Rifle" -- Weapon type. Autodetected, but in some cases needs to be set manually. PLEASE MAKE SURE THE TYPE IS SET PROPERLY so that autodetection code won't make funky stuff.ers"
SWEP.Type_Displayed             = "Sniper Rifle" -- Weapon type override for displaying in the inspection menu. If you want to add wacky text below the gun name, DO IT HERE AND NOT IN THE ACTUAL TYPE FIELD!
-- Recognized generic types: "Pistol", "Machine Pistol", "Revolver", "Sub-Machine Gun", "Rifle", "Carbine", "Light Machine Gun", "Shotgun", "Designated Marksman Rifle", "Sniper Rifle", "Grenade", "Launcher"; "Dual Pistols", "Dual Revolvers", "Dual Sub-Machine Guns" and "Dual Guns".

----------------- The Most basic weapon stats
SWEP.Primary.RPM                = 480 -- This is in Rounds Per Minute / RPM
SWEP.Primary.NumShots           = 1 -- The number of shots the weapon fires
SWEP.Primary.HullSize           = 0 -- Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.Primary.Automatic          = false -- Automatic/Semi Auto

-- If your gun is bullet based
SWEP.Primary.Damage             = 57 -- Damage, in standard damage points.
SWEP.Primary.Force              = nil -- Force value, leave nil to autocalc

-- AKA FiresUnderwater
SWEP.Primary.FiresUnderwater    = false -- Whenever this weapon can fire underwater

----------------- TFA Base Basic sound handling
SWEP.Primary.Sound                  = Sound("TFA_INSS_M110SASS.Fire") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.SilencedSound          = Sound("TFA_INSS_M110SASS.Silenced") -- This is the sound of the weapon, when silenced.
SWEP.IronInSound 				    = Sound("TFA_INSS_UNI.ADSIn")
SWEP.IronOutSound				    = Sound("TFA_INSS_UNI.ADSOut")

-- LOW AMMO
SWEP.FireSoundAffectedByClipSize = true -- Play low ammo and last shot sounds? Controlled by "Enable nearly-empty sounds" server option.

----------------- Jamming mechanics
SWEP.CanJam                     = true -- whenever weapon cam jam
SWEP.JamChance = 0.01
SWEP.JamFactor = 0.02

----------------- Silencing
SWEP.CanBeSilenced                = false -- Can we silence?  Requires animations.
SWEP.Silenced                     = false -- Silenced by default?

----------------- Selective Fire Stuff
SWEP.SelectiveFire                = false -- Allow selecting your firemode?
SWEP.DisableBurstFire             = true -- Only auto/single?
SWEP.OnlyBurstFire                = false -- No auto, only burst/single?

----------------- Ammo Related
SWEP.Primary.ClipSize           = 20 -- This is the size of a clip
SWEP.Primary.DefaultClip        = 80 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo               = "SniperPenetratedRound" -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption    = 1 -- Ammo consumed per shot
SWEP.Primary.DisableChambering  = false -- Disable round-in-the-chamber

-- Recoil Related
SWEP.Primary.KickUp             = 0.357 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown           = 0.121 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal     = 0.054 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.4-- Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.

----------------- Spread stats
-- Firing Cone Related
SWEP.Primary.Spread             = .03 -- This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.SpreadMultiplierMax = 3.6-- How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement     = 1/2.7                        -- What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery      = 2.7                        -- How much the spread recovers, per second. Example val: 3
SWEP.Primary.IronAccuracy       = .0035 -- Ironsight accuracy, should be the same for shotguns
SWEP.CrouchAccuracyMultiplier   = 0.7

----------------- Recoil related things
SWEP.ViewModelPunchPitchMultiplier               = 0.5 -- Default value is 0.5
SWEP.ViewModelPunchPitchMultiplier_IronSights    = 0 -- Default value is 0.09
SWEP.ViewModelPunch_MaxVertialOffset             = 2.6 -- Default value is 3
SWEP.ViewModelPunch_MaxVertialOffset_IronSights  = 0 -- Default value is 1.95
SWEP.ViewModelPunch_VertialMultiplier            = 1.1 -- Default value is 1
SWEP.ViewModelPunch_VertialMultiplier_IronSights = 0 -- Default value is 0.25
SWEP.ViewModelPunchYawMultiplier                 = 0.4 -- Default value is 0.6
SWEP.ViewModelPunchYawMultiplier_IronSights      = 0 -- Default value is 0.25

-- AKA IronRecoilMultiplier
SWEP.Primary.IronRecoilMultiplier               = 0.6 -- Multiply recoil by this factor when we're in ironsights. This is proportional, not inversely.
SWEP.RegularMoveSpeedMultiplier         = 0.8 -- Defaults to 1

----------------- ViewModel related
SWEP.ViewModel          = "models/marnal/armes/inss_wpns/m110sass/v_m14.mdl" -- Viewmodel path

----------------- Attachments
SWEP.Attachments = {
	[1] = { offset = { 0, 0 }, atts = {"tfa_inss_scope_m110", "ins2_si_eotech", "ins2_si_kobra", "ins2_si_rds", "ins2_si_2xrds", "ins2_si_c79"}, order = 1 },
    [2] = { offset = { 0, 0 }, atts = {"ins2_br_supp", "ins2_eft_aac", "ins2_eft_osprey"}, order = 2 },
	[3] = { offset = { 0, 0 }, atts = {"ins2_ub_laser", "ins2_ub_flashlight", "ins2_eft_lastac2", "ins2_laser_anpeq15_black", "ins2_laser_anpeq15_tan"}, order = 3},
    [4] = { offset = { 0, 0 }, atts = {"tfa_tactical_point_shooting"}, order = 4 },
    [5] = { offset = { 0, 0 }, atts = {"ins2_br_heavy"}, order = 5 },
	[7] = { offset = { 0, 0 }, atts = {"am_match", "am_magnum"}, order = 7 }
}

SWEP.AttachmentDependencies = {
    ["tfa_tactical_point_shooting"] = { "ins2_ub_laser", "ins2_laser_anpeq15_black", "ins2_laser_anpeq15_tan", "ins2_ub_flashlight", "ins2_eft_lastac2", "ins2_laser_flashlight_x400", "tfa_inss_overbarrel_laser"},
}

SWEP.ViewModelElements = {
	["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_eotech.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, .3), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true  },
	["sight_eotech_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,
	["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_kobra.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, .5), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,
	["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil,
	["sight_thermal"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 1), angle = Angle(-90, 90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["sight_thermal_lens"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal_lens.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 1), angle = Angle(-90, 90, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },

    ["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
    ["scope_acog"] = { type = "Model", model = "models/ins_sandstorm/upgrades/a_trijicon_acog.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
    ["scope_red_ring"] = { type = "Model", model = "models/ins_sandstorm/upgrades/a_red_ring_scope.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 1), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false  },
    ["scope_dos"] = { type = "Model", model = "models/marnal/armes/upgrades/0698ee8a/a_optic_dos.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },

    ["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_suppressor_sec.mdl", bone = "a_suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.7, 0.7, 0.7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false  },
	["suppressor_aac"] = { type = "Model", model = "models/marnal/armes/upgrades/d22ffe1c/v_aac.mdl", bone = "a_suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1.4, 1.4, 1.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["suppressor_osprey"] = { type = "Model", model = "models/marnal/armes/upgrades/d22ffe1c/v_osprey.mdl", bone = "a_suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1.3, 1.3, 1.3), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["suppressor_cloth"] = { type = "Model", model = "models/ins_sandstorm/upgrades/a_suppressor_ins.mdl", bone = "A_Suppressor", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.7, 0.7, 0.7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false  },

	["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_flashlight_rail.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(1.3, 0, 0), angle = Angle(0, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_rail.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(1.27, 0, 0), angle = Angle(0, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(0, -1.2, 0), angle = Angle(0, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["laser_anpeq15_black"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_rail.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(0, .9, 0), angle = Angle(0, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["laser_beam_anpeq15_black"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "b_wpn", rel = "laser_anpeq15_black", pos = Vector(3, .6, -1.9), angle = Angle(0, 0, 0), size = Vector(.7, .7, .7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["laser_anpeq15_tan"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_rail_tan.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(0, .9, 0), angle = Angle(0, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["laser_beam_anpeq15_tan"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "ValveBiped.Bip01", rel = "laser_anpeq15_tan", pos = Vector(3, .6, -1.9), angle = Angle(0, 0, 0), size = Vector(.7, .7, .7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["flashlight_lastac"] = { type = "Model", model = "models/marnal/armes/upgrades/d22ffe1c/v_lastac.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(0, -0.36, 0), angle = Angle(-90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	["laser_tac"] = { type = "Model", model = "models/ins_sandstorm/upgrades/a_flashlight_rail.mdl", bone = "a_laserflashlight", rel = "", pos = Vector(1.27, 0, 0), angle = Angle(0, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
    ["laser_tac_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "ValveBiped.Bip01", rel = "laser_tac", pos = Vector(0, 1.5, -1.2), angle = Angle(0, 0, 0), size = Vector(.7, .7, .7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
}

SWEP.WorldModelElements = {
	["laser_anpeq15_black"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(1.080, 0.690, 1.138), angle = Angle(0, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["laser_anpeq15_tan"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_anpeq15_tan.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(1.080, 0.690, 1.138), angle = Angle(0, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
    ["sight_eotech"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_eotech.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["sight_kobra"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_kobra.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["sight_rds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimpoint.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["scope_2xrds"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_aimp2x.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["sight_thermal"] = { type = "Model", model = "models/weapons/attachments/thermal/c_iw4_thermal.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["scope_acog"] = { type = "Model", model = "models/ins_sandstorm/upgrades/w_trijicon_acog.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
    ["scope_red_ring"] = { type = "Model", model = "models/ins_sandstorm/upgrades/w_red_ring_scope.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
    ["scope_c79"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_optic_elcan.mdl", bone = "ATTACH_ModKit", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["scope_dos"] = { type = "Model", model = "models/marnal/armes/upgrades/0698ee8a/w_scope_dos.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(90, 90, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },

	["suppressor"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_suppressor_sec.mdl", bone = "ATTACH_Muzzle", rel = "", pos = Vector(-0, 0, 0), angle = Angle(0, 0, -90), size = Vector(.7, .7, .7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false  },
    ["suppressor_cloth"] = { type = "Model", model = "models/ins_sandstorm/upgrades/a_suppressor_ins.mdl", bone = "ATTACH_Muzzle", rel = "", pos = Vector(-0.5, 0, 0), angle = Angle(90, -90, 0), size = Vector(0.7, 0.7, 0.7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },

    ["flashlight"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_flashlight_band.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
    ["laser"] = { type = "Model", model = "models/marnal/armes/upgrades/e6880aa4/a_laser_band.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false },
	["laser_tac"] = { type = "Model", model = "models/ins_sandstorm/upgrades/a_flashlight_rail.mdl", bone = "ATTACH_Laser", rel = "", pos = Vector(-6,1.2,.125), angle = Angle(0, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
}

SWEP.IronSightsPos_EOTech = Vector(-3.07, -2, .5)
SWEP.IronSightsAng_EOTech = Vector(0, 0, 0)

SWEP.IronSightsPos_Kobra = Vector(-3.07, -1, .74)
SWEP.IronSightsAng_Kobra = Vector(0, 0, 0)

SWEP.IronSightsPos_RDS = Vector(-3.07, -3, .5)
SWEP.IronSightsAng_RDS = Vector(0, 0, 0)

SWEP.IronSightsPos_2XRDS = Vector(-3.066, -2, .493)
SWEP.IronSightsAng_2XRDS = Vector(0, 0, 0)

SWEP.IronSightsPos_ACOG = Vector(-3.078, -3, .513)
SWEP.IronSightsAng_ACOG = Vector(0, 0, 0)

SWEP.IronSightsPos_Red_Ring = Vector(-3.07, -3, .5)
SWEP.IronSightsAng_Red_Ring = Vector(0, 0, 0)

SWEP.IronSightsPos_DOS = Vector(-3.066, -2, .715)
SWEP.IronSightsAng_DOS = Vector(0, 0, 0)

SWEP.IronSightsPos_C79 = Vector(-3.068, -1, .075)
SWEP.IronSightsAng_C79 = Vector(0, 0, 0)
SWEP.RTScopeFOV_C79 = 55

SWEP.IronSightsPosition = Vector(-3.07, -1, 1.45)
SWEP.IronSightsAngle = Vector(0.2, 0.019, 0)

SWEP.InspectPos = Vector(3.96, 0, 1.929)
SWEP.InspectAng = Vector(4.925, 26.733, 9.145)

SWEP.SafetyPos = Vector(5, -2, -2.2)
SWEP.SafetyAng = Vector(-15, 45, -25)

SWEP.IronSightsPos_Point_Shooting = Vector(-5, 0, -1)
SWEP.IronSightsAng_Point_Shooting = Vector(0, 0, -30)
SWEP.Secondary.Point_Shooting_FOV = 75

SWEP.IronSightsPos_Thermal = Vector(-2.44, -5, -9)
SWEP.IronSightsAng_Thermal = Vector(0, 0, 0)
SWEP.Secondary.IronFOV_Thermal = 50

SWEP.ViewModelFOV       = 70        -- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip      = false     -- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands           = true -- Use gmod c_arms system.

----------------- Iron sights related
SWEP.Secondary.IronSightsEnabled    = true
SWEP.Secondary.OwnerFOV             = 75
SWEP.Secondary.ViewModelFOV         = 65 -- Defaults to 65. Target viewmodel FOV when aiming down the sights.

----------------- Worldmodel related
SWEP.WorldModel                 = "models/marnal/armes/inss_wpns/m110sass/w_m14.mdl" -- Weapon world model path
SWEP.WorldModelOffset = {
	Pos = {
		Up = -.7,
		Right = 1.2,
		Forward = 4.6
	},
	Ang = {
		Up = -1,
		Right = -2,
		Forward = 178
	},
	Scale = 1
}

SWEP.HoldType                   = "ar2"
SWEP.IronSightHoldTypeOverride  = "rpg" -- ADS
SWEP.SprintHoldTypeOverride     = "passive" -- Sprinting, holster and safety/passive hold
SWEP.ReloadHoldTypeOverride     = "slam" -- Reloading
SWEP.CrouchHoldTypeOverride     = "ar2" -- Crouching

----------------- Scopes related
SWEP.IronSightsSensitivity = 1 -- Useful for a RT scope.  Change this to 0.25 for 25% sensitivity.  This is if normal FOV compenstaion isn't your thing for whatever reason, so don't change it for normal scopes.
SWEP.BoltAction = false -- Unscope/sight after you shoot?
SWEP.Scoped = false -- Draw a scope overlay?

----------------- Animation stuff / procedural ones (Lua animated)
SWEP.StatusLengthOverride = {
    ["base_reload"] = 97 / 36,
    ["base_reloadempty"] = 138 / 34
}

SWEP.SprintAnimation = {
    ["loop"] = {
        ["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
        ["value"] = "base_sprint", --Number for act, String/Number for sequence
        ["value_empty"] = "base_sprint_empty", --Number for act, String/Number for sequence
        ["is_idle"] = true
    }
}

SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.SprintBobMult = 0
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation

-- ViewModel custom blowback
SWEP.BlowbackEnabled        = false -- Enable Blowback?

-- Attachments
SWEP.MuzzleAttachment           = "muzzle" -- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment            = "shell" -- Should be "2" for CSS models or "shell" for hl2 models
SWEP.MuzzleFlashEnabled         = true -- Enable muzzle flash
SWEP.MuzzleAttachmentRaw        = nil -- This will override whatever string you gave. This is the raw attachment NUMBER. This is overridden or created when a gun makes a muzzle event.
SWEP.AutoDetectMuzzleAttachment = false -- For multi-barrel weapons, detect the proper attachment?
SWEP.MuzzleFlashEffect          = "tfa_muzzleflash_sniper" -- Change to a string of your muzzle flash effect.  Copy/paste one of the existing from the base.
SWEP.SmokeParticle              = nil -- Smoke particle (ID within the PCF), defaults to something else based on holdtype; "" to disable
SWEP.EjectionSmokeEnabled       = false -- Disable automatic ejection smoke

-- Shell eject override
SWEP.LuaShellEject      = true -- Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0 -- The delay to actually eject things
SWEP.LuaShellEffect 	= "RifleShellEject" --The effect used for shell ejection; Defaults to that used for blowback
SWEP.LuaShellModel      = "models/tfa/rifleshell.mdl" -- The model to use for ejected shells
SWEP.LuaShellScale      = 0.8 -- The model scale to use for ejected shells
SWEP.LuaShellYaw        = nil -- The model yaw rotation ( relative ) to use for ejected shells

SWEP.TracerCount        = 1     -- 0 disables, otherwise, 1 in X chance
SWEP.LaserSightModAttachment      = 1
SWEP.LaserSightModAttachmentWorld = 1

-- In third person the beam starts from the lens of the fitted laser
SWEP.AttachmentTableOverride = SWEP.AttachmentTableOverride or {}
SWEP.AttachmentTableOverride.ins2_ub_laser = {LaserSight_WElement = "laser", LaserSightAttachmentWorldName = "Laser"}
SWEP.AttachmentTableOverride.ins2_laser_anpeq15_black = {LaserSight_WElement = "laser_anpeq15_black", LaserSightAttachmentWorldName = "Laser", WorldModelElements = {laser = {active = false}, laser_anpeq15_black = {active = true}}}
SWEP.AttachmentTableOverride.ins2_laser_anpeq15_tan = {LaserSight_WElement = "laser_anpeq15_tan", LaserSightAttachmentWorldName = "Laser", WorldModelElements = {laser = {active = false}, laser_anpeq15_tan = {active = true}}}

SWEP.LaserDotISMovement           = true

SWEP.ViewModelBoneMods = {
	["b_ch_r_upperarm"] = { scale = Vector(0.85, 0.85, 0.85), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["b_ch_l_upperarm"] = { scale = Vector(0.85, 0.85, 0.85), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
}

DEFINE_BASECLASS(SWEP.Base)

-- MARNAL MENU BEGIN
SWEP.Category = "Armes boutique"
SWEP.SubCategory = "Fusils de precision semi-auto"
-- MARNAL MENU END

