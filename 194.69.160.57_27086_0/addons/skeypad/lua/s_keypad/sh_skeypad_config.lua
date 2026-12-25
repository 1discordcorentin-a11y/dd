-- oink.industries
-- lua source: addons/skeypad/lua/s_keypad/sh_skeypad_config.lua
sKeypad = sKeypad or {}
sKeypad.config = sKeypad.config or {}

--  _______       _          _______              ___ _       
-- (_______)     (_)        (_______)            / __|_)      
--  _  _  _ _____ _ ____     _       ___  ____ _| |__ _  ____ 
-- | ||_|| (____ | |  _ \   | |     / _ \|  _ (_   __) |/ _  |
-- | |   | / ___ | | | | |  | |____| |_| | | | || |  | ( (_| |
-- |_|   |_\_____|_|_| |_|   \______)___/|_| |_||_|  |_|\___ |
--                                                     (_____|

sKeypad.config.Language = "en"

if CLIENT then
	sKeypad.config.UI = { -- This can only be edited in this file.
	["accentcolor"] = Color(66, 179, 245),
	["maincolor"] = Color(36, 36, 36),
	["textcolor"] = Color(255,255,255),
	["BGBlur"] = false
}

    sKeypad.config.FrameSize = {x = 330, y = 380}
end

sKeypad.config.FadeCollisionGroup = COLLISION_GROUP_VEHICLE_CLIP

sKeypad.config.AllowKeypadCracking = true

sKeypad.config.DigitalTextFontType = 1 -- (1 = Digital Dream, 2 = Digital Display)

sKeypad.config.MaxDistance = 7500

sKeypad.config.MaxKeypads = 16 -- This is the max amout of keypads per user, 0 disables this!

sKeypad.config.MaxPerDoor = 4 -- This is the max amout of keypads per entity, 0 disables this!

sKeypad.config.BlacklistedModels = { -- Add models that you dont want people to place keypads on!
	["models/props_c17/lampshade001a.mdl"] = true
}

sKeypad.config.ShockDamageRange = {min = 10, max = 25}

sKeypad.config.BypassGroups = {
	["superadmin"] = true
}

sKeypad.config.DisabledModes = { -- If you want to disable any modes you can do so in here. (code or fingerprint)
	["code"] = false,
	["fingerprint"] = false
}

sKeypad.config.Prefix = "[sKeypad] "

sKeypad.config.KeypressSound = "skeypad/beep.wav"

sKeypad.config.ShockSound = "buttons/jizz.wav"

sKeypad.config.GrantedSound = "buttons/button2.wav"

sKeypad.config.DeniedSound = "buttons/button8.wav"

sKeypad.config.AlarmSound = "ambient/alarms/city_firebell_loop1.wav"

sKeypad.config.FadeMaterial = "models/props_combine/portalball001_sheet"

sKeypad.config.AllowCustomFadingMaterial = true -- If enabled people can select a material from the list below.

sKeypad.config.CustomFadingMaterials = {
	"sprites/heatwave",
	"models/wireframe",
	"debug/env_cubemap_model",
	"models/shadertest/shader3",
	"models/shadertest/shader4",
	"models/shadertest/shader5",
	"models/shiny",
	"models/debug/debugwhite",
	"Models/effects/comball_sphere",
	"Models/effects/comball_tape",
	"Models/effects/splodearc_sheet",
	"Models/effects/vol_light001"
}

sKeypad.config.DoorObscuredSound = "buttons/blip1.wav"

sKeypad.config.EnableKeypadPreview = true

sKeypad.config.AllowDoorLinking = true

sKeypad.config.EnableHalos = true

sKeypad.config.HaloColor = Color(66, 179, 245)

sKeypad.config.EnableLinkBeam = true

sKeypad.config.BeamColor = Color(66, 179, 245)

sKeypad.config.BeamMat = Material("cable/cable2")

sKeypad.config.DeniedTimeout = 2.5

sKeypad.config.GrantedDelay = {min = 3, max = 15}

sKeypad.config.GrantedDelayBypass = {
	["superadmin"] = true
}

sKeypad.config.breakable = true

sKeypad.config.brokenTimeout = {min = 3, max = 5} -- This is the time it will be glitchy for if it takes too much damage before it recovers! PS: It works with a hard defined number aswell!

sKeypad.config.alarmTimer = 5

sKeypad.config.alarmNotify = true


--  _     _                             _            
-- (_)   (_)                           | |           
--  _     _ ____   ____  ____ _____  __| |_____  ___ 
-- | |   | |  _ \ / _  |/ ___|____ |/ _  | ___ |/___)
-- | |___| | |_| ( (_| | |   / ___ ( (_| | ____|___ |
--  \_____/|  __/ \___ |_|   \_____|\____|_____|___/ 
--         |_|   (_____|                             

sKeypad.config.Upgrades = { -- Make a value into -1 to disable upgrade!
    ["shock"] = {
		sortOrder = 1,
		icon = "skeypad/shock.png",
		groups = {}
	},
    ["alarm"] = {
		sortOrder = 2,
		icon = "skeypad/alarm.png",
		groups = {}
	},
    ["armor"] = {
		sortOrder = 3,
		icon = "skeypad/armor.png",
		groups = {}
	}
}

sKeypad.config.WhitelistedEnts = {
    ["prop_physics"] = true,
	["ffv_gate"] = true
}


--  _     _                             _                            _                     
-- (_)   | |                           | |                          | |                    
--  _____| |_____ _   _ ____  _____  __| |    ____  ____ _____  ____| |  _ _____  ____ ___ 
-- |  _   _) ___ | | | |  _ \(____ |/ _  |   / ___)/ ___|____ |/ ___) |_/ ) ___ |/ ___)___)
-- | |  \ \| ____| |_| | |_| / ___ ( (_| |  ( (___| |   / ___ ( (___|  _ (| ____| |  |___ |
-- |_|   \_)_____)\__  |  __/\_____|\____|   \____)_|   \_____|\____)_| \_)_____)_|  (___/ 
--               (____/|_|                                                                 

sKeypad.config.keypads = {
    ["Keypad Cracker"] = {
		classname = "regular_keypad_cracker",
		cracktime = 15,
		destructonopen = true,
		deployable = true,
		cracksound = Sound("buttons/blip2.wav"),
		maxdistance = 50,
		pickupOnDrop = false, -- If the keypad is dropped aka finished or shot down, it will be returned to the owner of the keypad.
		fov = 60,
		v_mdl = "models/weapons/v_c4.mdl",
		w_mdl = "models/weapons/w_c4.mdl"
	},

    ["Pro Keypad Cracker"] = {
		classname = "pro_keypad_cracker",
		cracktime = 10,
		cracksound = Sound("buttons/blip2.wav"),
		maxdistance = 50,
		fov = 60,
		pickupOnDrop = false,
		v_mdl = "models/weapons/v_c4.mdl",
		w_mdl = "models/weapons/w_c4.mdl"
	}
}
