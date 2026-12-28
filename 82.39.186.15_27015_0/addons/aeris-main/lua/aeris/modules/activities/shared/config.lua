-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/activities/shared/config.lua
Aeris.Activities.Config = {
	MaxLevel = 20,
	XPStep = 300,
	SaveInterval = 60,

	MiningXP = 10,
	FishingXP = {common = 10, rare = 15, epic = 25, legendary = 50},

	Order = {"mining", "fishing", "cooking"},
	List = {
		mining = {
			name = "Minage",
			bonusPerLevel = 0.01,
			bonusText = "+%d %% de minerai",
			weapon = "aeris_pickaxe"
		},
		fishing = {
			name = "Pêche",
			bonusPerLevel = 0.02,
			bonusText = "+%d %% de prises rares",
			weapon = "aeris_fishingrod"
		},
		cooking = {
			name = "Cuisine",
			bonusPerLevel = 0.02,
			bonusText = "+%d %% de doubles portions"
		}
	}
}

