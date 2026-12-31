-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/tbfy_pdrobbery/sh_pdrobbery_config.lua

--[[
Money bags may now be merged by throwing them into each other
Diplay item information on the HUD when looking at an entity
Format money text
Added/update some language strings

Config changes
.AllowMergeBags added

Todo
Refactor interaction
Add keycard and EMP to PD Equipment
]]
PDRobberyConfig = PDRobberyConfig or {}

--Contact me on gmodstore for help to translate
--Languages available:
--[[
Chinese
English
French
German
Slovak
Spanish
]]
PDRobberyConfig.LanguageToUse = "English"

//How often camera should update screen, raise this to increase performance, but lower the cameras FPS
PDRobberyConfig.CamRefreshRate = 0.2
//How far away should they draw
PDRobberyConfig.CamDrawRange = 300
//How long before the cameras respawn if they are destroyed
PDRobberyConfig.CamRespawnTime = 300
//Should cameras scan players for illegal weapons?
PDRobberyConfig.EnableCCTVScanWeapons = true
//Max Detection Range, 1 = 150 units
PDRobberyConfig.CCTVMaxDetectionRange = 5
//How often should cameras check for weapons?
//NOTE: Lowering this can have a negative impact on performance
PDRobberyConfig.CCTVWeaponCheckRate = 1
//How long a player should be wanted after being detected
PDRobberyConfig.CCTVWantedTime = 120
//Legal "weapons" - everything not in this list will trigger the detector and cameras scanner system
PDRobberyConfig.IllegalWeaponWhitelist = {
["gmod_tool"] = true,
["weapon_keypadchecker"] = true,
["vc_wrench"] = true,
["vc_jerrycan"] = true,
["vc_spikestrip_wep"] = true,
["laserpointer"] = true,
["remotecontroller"] = true,
["idcard"] = true,
["pickpocket"] = true,
["keys"] = true,
["pocket"] = true,
["driving_license"] = true,
["firearms_license"] = true,
["weapon_physcannon"] = true,
["gmod_camera"] = true,
["weapon_physgun"] = true,
["weapon_r_restrained"] = true,
["tbfy_surrendered"] = true,
["weapon_r_cuffed"] = true,
["collections_bag"] = true,
["weapon_fists"] = true,
["weapon_arc_atmcard"] = true,
["itemstore_pickup"] = true,
["weapon_checker"] = true,
["driving_license_checker"] = true,
["fine_list"] = true,
["weapon_r_handcuffs"] = true,
["door_ram"] = true,
["med_kit"] = true,
["stunstick"] = true,
["arrest_stick"] = true,
["unarrest_stick"] = true,
["weaponchecker"] = true,
["tbfy_manager"] = true,
["bricks_server_invpickup"] = true,
}

//Who can access admin commands etc
PDRobberyConfig.AdminAccessCustomCheck = function(Player) return Player:IsSuperAdmin() end

//Time it takes to lockpick a cache
PDRobberyConfig.CacheLockpickTime = 15

//Randomizes weapon from this table to give for cache
PDRobberyConfig.CacheWeapons = {"weapon_ak472", "weapon_mp52", "weapon_m42"}

//Cooldown before the cache resets and can be raided again
PDRobberyConfig.CacheResetCD = 300

//Time in seconds it takes to lockpick a depositbox
PDRobberyConfig.DepositboxLockpickTime = 25
//Cooldown before depositbox can be raided again
PDRobberyConfig.DepositboxRaidCD = 300

PDRobberyConfig.SafeContents = {
--[[
Name = The name of the item
Model = Model path to item
Skin = Skin for model (default is 0)
ModelScale = Rescales the model, set 1 for default
Value = Randomizes a value between the numbers
SpawnChance = The chance of this item being spawned
VectorAdj = Adjust spawnpos of item

Skins for the default cash stack
0 = Swedish Kronor
1 = Dollars
2 = Euros
3 = Pounds
]]
{Name = "Cash", Model = "models/tobadforyou/cash_stack.mdl", Skin = 0, ModelScale = 2.5, Value = {1000,2000}, SpawnChance = 80, VectorAdj = Vector(0,0,11.5)},
{Name = "Weapon Supplies", Model = "models/Items/item_item_crate.mdl", Skin = 0, ModelScale = 0.85, Value = {2500,3500}, SpawnChance = 25, VectorAdj = Vector(0,0,2)},
{Name = "Gold", Model = "models/okxapack/valuables/valuable_bar_small_stack_double.mdl", Skin = 0, ModelScale = 1, Value = {4000,6000}, SpawnChance = 10, VectorAdj = Vector(0,0,3)},
{Name = "Silver", Model = "models/okxapack/valuables/valuable_bar_small_stack_double.mdl", Skin = 2, ModelScale = 1, Value = {3500,4500}, SpawnChance = 10, VectorAdj = Vector(0,0,3)},
{Name = "Platinum", Model = "models/okxapack/valuables/valuable_bar_small_stack_double.mdl", Skin = 1, ModelScale = 1, Value = {2500,3500}, SpawnChance = 10, VectorAdj = Vector(0,0,3)},
{Name = "Super Secret Intel", Model = "models/props_c17/BriefCase001a.mdl", Skin = 0, ModelScale = 1, Value = {10000,15000}, SpawnChance = 1, VectorAdj = Vector(0,0,11)},
}

PDRobberyConfig.DepositboxContents = {
--[[
Name = The name of the item
Model = Model path to item
Skin = Skin for model (default is 0)
ModelScale = Rescales the model, set 1 for default
Value = Randomizes a value between the numbers
SpawnChance = The chance of this item being spawned
VectorAdj = Adjust spawnpos of item

Skins for the default cash stack
0 = Swedish Kronor
1 = Dollars
2 = Euros
3 = Pounds
]]
{Name = "Cash", Model = "models/tobadforyou/cash_stack.mdl", Skin = 0, ModelScale = 1, Value = {250,750}, SpawnChance = 80, VectorAdj = Vector(0,0,0)},
{Name = "Gold Bar", Model = "models/okxapack/valuables/valuable_bar_small.mdl", Skin = 0, ModelScale = 1.3, Value = {500,750}, SpawnChance = 25, VectorAdj = Vector(0,0,-4.5)},
{Name = "Silver Bar", Model = "models/okxapack/valuables/valuable_bar_small.mdl", Skin = 2, ModelScale = 1.3, Value = {450,600}, SpawnChance = 25, VectorAdj = Vector(0,0,-4.5)},
{Name = "Platinum Bar", Model = "models/okxapack/valuables/valuable_bar_small.mdl", Skin = 1, ModelScale = 1.3, Value = {350,450}, SpawnChance = 25, VectorAdj = Vector(0,0,-4.5)},
{Name = "Medicine", Model = "models/props_lab/jar01b.mdl", Skin = 0, ModelScale = 0.7, Value = {500,1000}, SpawnChance = 25, VectorAdj = Vector(0,0,0)},
{Name = "Database", Model = "models/props_lab/reciever01a.mdl", Skin = 0, ModelScale = 0.6, Value = {1000,1500}, SpawnChance = 10, VectorAdj = Vector(0,0,-2)},
}

//Cooldown before safe can be drilled again
PDRobberyConfig.SafeDrillCD = 300

//HP For health, set to 0 to disable health
PDRobberyConfig.SafeHealth = 25000

//Should drilling trigger nearby alarms?
PDRobberyConfig.DrillTriggerNearbyAlarms = true
//The trigger range for drills
PDRobberyConfig.DrillTriggerRange = 800

//Randomizes a number between them for each drill
PDRobberyConfig.DrillMaxTime = 180
PDRobberyConfig.DrillMinTime = 120

//How long it takes to fix the drill
PDRobberyConfig.DrillFixJamTime = 6
//Percent chance for it to jam
PDRobberyConfig.DrillJamChance = 10
//Checks if it jams or not every 10 seconds
PDRobberyConfig.DrillJamCheck = 10
//Should drills be picked up like explosives and require to be placed by a key instead of
//pushing the drill on the safe with gravity gun? Hold E on safe to put drill.
PDRobberyConfig.DrillAsEquipment = true
--[[
1 = always draws
2 = only draws for jobs that are in the criminal config
3 = only draws if you have one or more drills on you
]]
PDRobberyConfig.DrillHUD = 3

//Randomizes a number between them for each Hacking session
PDRobberyConfig.HackMaxTime = 60
PDRobberyConfig.HackMinTime = 30

//Reward for returning cache to drop-off
PDRobberyConfig.PoliceCacheReward = 250

//How many seconds the EMP keeps detectors offline
PDRobberyConfig.EMPTime = 5

//How long before the door respawns after an explosive has been used
PDRobberyConfig.DoorRespawnTimer = 300
//Should the door auto close after X seconds?
PDRobberyConfig.DoorShouldAutoClose = true
//How long before the security door automaticly closes?
PDRobberyConfig.DoorCloseTimer = 60
//Remove explosives if you change job
PDRobberyConfig.ExplosiveRemovedOnJobSwitch = false
//How long it takes for explosives to explode
PDRobberyConfig.ExplosiveTime = 4
//Should you be able to put C4 on safes?
PDRobberyConfig.ExplosivesSafes = true
--[[
1 = always draws
2 = only draws for jobs that are in the criminal config
3 = only draws if you have one or more explosives on you
]]
PDRobberyConfig.ExplosiveHUD = 3
//Should the explosives trigger nearby alarms when used?
PDRobberyConfig.ExplosivesTriggerNearbyAlarms = true
//The trigger range for alarms
PDRobberyConfig.ExplosivesTriggerRange = 800
//Amount of seconds it takes to grab a bag
PDRobberyConfig.BagGrabTime = 2
//Range for grabbing bags
PDRobberyConfig.BagGrabRange = 100
//Bag throw distance
PDRobberyConfig.BagGrabThrowDistance = 800

// Can bags be merged by throwing them into each other? (only money bags)
PDRobberyConfig.AllowMergeBags = true

//Should it display on "entity owner" who carried it first? (Will allow to interact with systems that require ownership)
PDRobberyConfig.ShowLastCarriedBag = true

//Should it move around?
PDRobberyConfig.VanMovesAround = true

//How often does it switch location
PDRobberyConfig.VanMovingTimer = 3000

--Currently there are two different types, 1 and 2.
//Drill overlay
PDRobberyConfig.DrillOverlay = 1
//Hacking overlay
PDRobberyConfig.HackingOverlay = 1

//Key for dropping the bag
//All keys can be found here -> https://wiki.garrysmod.com/page/Enums/KEY
PDRobberyConfig.DropBagKey = KEY_B
//Text for the HUD
PDRobberyConfig.DropBagKeyText = "B"
//Key for setting explosives
PDRobberyConfig.SetExplosivesKey = KEY_N

//NOTE: The scale system is only for CPs and the others requirements will STILL be active
//Should the requirement scale depending on criminal jobs instead of having a set requirement?
PDRobberyConfig.RequirementScale = false
//Scale value -> Criminals/2 = CPs required, for example 4 Criminals = 2 CPs required etc
PDRobberyConfig.RequirementScaleValue = 2
//CPs required to enable system
PDRobberyConfig.RequiredCPs = 1

//For which entities should the required police/government restriction apply
PDRobberyConfig.CPsRestriction = {
	["safe"] = true,
	["depositbox"] = true,
	["weaponcache"] = true,
	["other"] = true
}

//Players required to enable system
PDRobberyConfig.RequiredPlayers = 2
//For which entities should the required players restriction apply
PDRobberyConfig.PlayersRestriction = {
	["safe"] = true,
	["depositbox"] = true,
	["weaponcache"] = true,
	["other"] = true
}

//Amount of players in the other jobs required
PDRobberyConfig.RequiredBankers = 0
//Are bankers allowed to use the security door without a card?
PDRobberyConfig.BankersSecurityDoor = true
//For which entities should the required bankers restriction apply
PDRobberyConfig.BankersRestriction = {
	["safe"] = true,
	["depositbox"] = true,
	["weaponcache"] = true,
	["other"] = true
}

//Send a notification to all cops when alarm goes off?
PDRobberyConfig.AlarmNotifyCops = true
//What location they're told are getting robbed
PDRobberyConfig.AlarmLocationText = "Bank"
//How far away the sound can be heard: Set lower for lower distance and higher for higher distance
PDRobberyConfig.AlarmSoundLevel = 110

//Should the system automaticly reboot?
PDRobberyConfig.DetectorRestart = true
//How long before the system reboots?
PDRobberyConfig.DetectorRestartTimer = 300
//Should player be wanted by the detector?
PDRobberyConfig.DetectorWanted = true
//How long should he be wanted?
PDRobberyConfig.DetectorWantedTime = 600
--[[
1 = Detect everyone
2 = Detect all except government
3 = Detect only criminals
4 = Disabled
]]
PDRobberyConfig.DetectModeWeapon = 2
--[[
1 = Detect everyone
2 = Detect all except government
3 = Detect only criminals
4 = Disabled
]]
PDRobberyConfig.DetectModeJob = 3

//Should the alarm automaticly turn off?
PDRobberyConfig.AlarmTurnOff = true
//How long before it turns off
PDRobberyConfig.AlarmTurnOffTimer = 180

//Restrict grabbing bags to certain teams
PDRobberyConfig.RestrictBagGrab = true

//How much % of the money from the bag should the player receive (cops only)
PDRobberyConfig.PolicePercentAmount = .10
//How long before the keycard is removed if not picked up
PDRobberyConfig.KeycardDespawnTimer = 60
//Should the keycard be removed if player switches job?
PDRobberyConfig.KeycardRemoveOnJobSwitch = true

//Models
PDRobberyConfig.WeaponCacheModel = "models/freeman/guncase.mdl"
PDRobberyConfig.MoneyBagModel = "models/tobadforyou/duffel_bag.mdl"
//Color for the bag model
PDRobberyConfig.MoneyBagColor = Color(0,0,0,255)

//Sounds
PDRobberyConfig.DrillStartSound = "npc/dog/dog_servo8.wav"
PDRobberyConfig.DrillSound = "npc/dog/dog_servo2.wav"
PDRobberyConfig.DrillJammedSound = "ambient/energy/spark1.wav"
PDRobberyConfig.DrillFirstJammedSound = "buttons/weapon_cant_buy.wav"
PDRobberyConfig.DrillDestroyedSound = "physics/metalmetal_box_break1.wav"
PDRobberyConfig.AlarmSound = "ambient/alarms/alarm1.wav"
PDRobberyConfig.DetectorRed = "buttons/weapon_cant_buy.wav"
PDRobberyConfig.DetectorGreen = "buttons/button14.wav"

//This seems to cause issues to some when set to true, if you have issues set this to false
PDRobberyConfig.RespawnAfterCleanUp = true

function PDR_InitJobsConfig()
timer.Simple(3, function()
	//Since so many forget to remove this job if they don't own the DLC
	TEAM_PD_BANKER = TEAM_PD_BANKER or -1
	//Banker jobs
	PDRobberyConfig.BankerJobs = {
	[TEAM_PD_BANKER] = true,
	}
	//Used for tracking amount of CPs and those here can return bags to police drop-off
	PDRobberyConfig.GovernmentJobs = {
	[TEAM_POLICE] = true,
	[TEAM_CHIEF] = true,
	}
	//Restricted teams if RestrictBagGrab is true
	PDRobberyConfig.BagGrabWhiteListed = {
	[TEAM_POLICE] = true,
	[TEAM_CHIEF] = true,
	[TEAM_PD_BANKER] = true,
	[TEAM_GANG] = true,
	[TEAM_MOB] = true,
	}
	//Criminal jobs, those who can return bags to van and interact with cache, safe, detector system etc
	PDRobberyConfig.CriminalJobs = {
	[TEAM_GANG] = true,
	[TEAM_MOB] = true,
	}
	//Teams that drop keycards on death
	PDRobberyConfig.KeycardHolders = {
	[TEAM_MAYOR] = true,
	[TEAM_CHIEF] = true,
	}

	DarkRP.createEntity("EMP", {
		ent = "tbfy_pdr_emp",
		model = "models/alyx_emptool_prop.mdl",
		price = 150,
		max = 5,
		cmd = "buybankrobberyemp",
		allowed = {TEAM_GANG, TEAM_MOB},
	})

	DarkRP.createEntity("Drill", {
		ent = "tbfy_pdr_drill",
		model = "models/moonbasealpha/welder.mdl",
		price = 250,
		max = 5,
		cmd = "buybankrobberydrill",
		allowed = {TEAM_GANG, TEAM_MOB},
	})
	DarkRP.createEntity("Explosives", {
		ent = "tbfy_pdr_explosives",
		model = "models/weapons/w_c4_planted.mdl",
		price = 750,
		max = 5,
		cmd = "buybankrobberyexplosives",
		allowed = {TEAM_GANG, TEAM_MOB},
	})
end)
end

hook.Add("DarkRPFinishedLoading", "PDR_InitJobConfigs", function()
    if ezJobs then
        hook.Add("ezJobsLoaded", "PDR_InitJobConfigs", PDR_InitJobsConfig)
    else
        hook.Add("loadCustomDarkRPItems", "PDR_InitJobConfigs", PDR_InitJobsConfig)
    end
end)

