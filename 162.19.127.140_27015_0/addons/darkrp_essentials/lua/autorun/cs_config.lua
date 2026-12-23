-- oink.industries
-- lua source: addons/darkrp_essentials/lua/autorun/cs_config.lua
	CUSTOM_ADDONS = {}

// GENERAL CONFIG
	CUSTOM_ADDONS.CONFIG = {}
	CUSTOM_ADDONS.CONFIG.UseFastDL = false -- Whether to use fastDL or not, do not use this and workshop.
	CUSTOM_ADDONS.CONFIG.UseWorkshop = true -- Whether to use Workshop content or not, do not use this and fastDL.
	CUSTOM_ADDONS.CONFIG.DisableContentMsg = true -- Whether or not to show a chatmsg when the above are both set to false.

	CUSTOM_ADDONS.CONFIG.Enable_HUD = true -- Enable the HUD or not
	CUSTOM_ADDONS.CONFIG.Enable_Leveling = true -- Enable the Leveling or not

	// COlOR THEMES
	CUSTOM_ADDONS.CONFIG.LeftGradient = Color( 253, 86, 86 ) -- DEFAULT: Color( 253, 86, 86 )
	CUSTOM_ADDONS.CONFIG.RightGradient = Color( 252, 139, 86 ) -- DEFAULT: Color( 252, 139, 86 )

// MODULES CONFIG
	CUSTOM_ADDONS.CONFIG.MODULES = {}

	// Leveling System
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys = {}
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.SaveStatsTimer = 60 -- How often a player's stats are saved.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.MaxLevel = 100 -- The max level a person can reach.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.OrignalEXPRequired = 100 -- The experience required to level up from 0 to 1.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EXPRequiredIncrease = 1.375 -- How much the previous experience required to level up is multiplied by.

	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.NPCEXPGain = 15 -- The experience gained when killing an NPC.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EXPServerTime = 900 -- How often should a player be given experience for playing on the server, in seconds.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EXPServerAmount = 50 -- How much experience should be given for playing on the server.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.LockPickEXPGain = 25 -- How much experience should be given for a successful lockpick.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.EnteredLotteryEXPGain = 35 -- How much experience should be given for entering the lottery.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.WonLotteryEXPGain = 100 -- How much experience should be given for winning the lottery.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.HitSuccessEXPGain = 40 -- How much experience should be given for completing a hit.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.FirstJoinEXPGain = 65 -- How much experience should be given for first join.
	--CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.WeaponEquipEXPGain = 2 -- How much experience should be given when a weapon is equipped.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.BankRobberySuccessEXPGain = 100 -- How much experience should be given for a successful bank robbery.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.DepositBoxRobberySuccessEXPGain = 100 -- How much experience should be given for a successful DepositBox robbery.

	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.TeamKillPenalty = 50 -- How much experience should be taken from the player if they team kill.
	CUSTOM_ADDONS.CONFIG.MODULES.LvlSys.TeamKillGroups = { -- Which teams will recieve a penalty when killing each other.
		Police = { TEAM_POLICE, TEAM_PDCHIEF, TEAM_SWATOFFICER  },
		Citizens = { TEAM_CITIZEN, TEAM_CWGUN }
	}

// ENTITY CONFIG
	CUSTOM_ADDONS.CONFIG.ENTS = {}

	CUSTOM_ADDONS.CONFIG.ENTS.HealthStation = {}
	CUSTOM_ADDONS.CONFIG.ENTS.HealthStation.Charge = 255 -- How much health the health station has, after this is used up the station will be removed.
	CUSTOM_ADDONS.CONFIG.ENTS.HealthStation.Delay = 0.05 -- The delay between giving health.

	CUSTOM_ADDONS.CONFIG.ENTS.ArmorStation = {}
	CUSTOM_ADDONS.CONFIG.ENTS.ArmorStation.Charge = 255 -- How much armor the armor station has, after this is used up the station will be removed.
	CUSTOM_ADDONS.CONFIG.ENTS.ArmorStation.Delay = 0.05 -- The delay between giving health.
	CUSTOM_ADDONS.CONFIG.ENTS.ArmorStation.MaxArmor = 255 -- The max amount of armor that the player can get up to with this entity.

	CUSTOM_ADDONS.CONFIG.ENTS.BankVault = {}
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.StartingAmount = 1000 -- The amount that is in the bank vault at the start.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.MaxAmount = 100000 -- The max amount of money that can be in the bank vault.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.Increase = 2500 -- How much money is added per an increase.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.IncreaseTime = 60 -- How often an increase occurs, in seconds.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobbableTeams = { "Citizen", "Hobo" } -- Which jobs can rob the bank.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.RobTime = 80 -- How long it takes to rob the bank.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.MaxDistance = 200 -- The max distance between the player and the bank, otherwise the robbery will fail.
	CUSTOM_ADDONS.CONFIG.ENTS.BankVault.TimeBetweenRobberies = 1200 -- The time between robberies, in seconds.

	CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes = {}
	CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.MoneyReward = 7500 -- The amount that the robber is given on success.
	CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.RobbableTeams = { "Citizen", "Hobo" } -- Which jobs can rob the DepositBox.
	CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.RobTime = 35 -- How long it takes to rob the DepositBox.
	CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.MaxDistance = 200 -- The max distance between the player and the DepositBox, otherwise the robbery will fail.
	CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes.TimeBetweenRobberies = 900 -- The time between robberies, in seconds.

// SWEPs CONFIG
	CUSTOM_ADDONS.CONFIG.SWEPs = {}

	CUSTOM_ADDONS.CONFIG.SWEPs.LockPickTime = 10 -- How long does it take for the Lockpick SWEP to unlock a door.
	CUSTOM_ADDONS.CONFIG.SWEPs.ProLockPickTime = 5 -- How long does it take for the ProLockpick SWEP to unlock a door.

// KAVEN --------------------------------------------------------------------
// Ajoute par tools/lot2.py, apres la configuration livree.
// On eteint le systeme de niveaux et le HUD d'Essentials : le premier ferait
// doublon avec leveling_system (vrondakis), le second avec notre HUD KAVEN.
// On garde les entites : banque, coffre, stations, crochetage.
CUSTOM_ADDONS.CONFIG.Enable_Leveling = false
CUSTOM_ADDONS.CONFIG.Enable_HUD = false

