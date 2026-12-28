-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/epreuve/shared/config.lua
Aeris.Epreuve.Config = {
	NonTrialZones = {
		["stade"] = true,
	},

	NoJumpSprintZones = {
		["glace"] = true,
		["roche"] = true,
	},

	AllowedPopupModules = {
		["charactercreator"] = true,
		["chatbox"] = true,
		["escape"] = true,
		["modals"] = true,
		["precache"] = true,
		["titlescreen"] = true,
		["transition"] = true,
	},

	DungeonPopupModules = {
		["animation-wheel"] = true,
		["core"] = true,
		["inventory"] = true,
		["phone"] = true,
		["scoreboard"] = true,
	},

	RemovedHooks = {
		{"PlayerButtonDown", "Aeris:MainFrameOpenF4", dungeon = true},
		{"PlayerButtonDown", "Aeris.Inventory:OpenMenu", dungeon = true},
		{"PlayerButtonDown", "Aeris.Musique:ToggleOnN"},
		{"PlayerButtonDown", "AnimationWheel.Click", dungeon = true},
		{"PlayerButtonDown", "Aeris.Rollers:Toggle"},
		{"OnContextMenuOpen", "Aeris:Interaction:OnContextMenuOpen"},
		{"ScoreboardShow", "Aeris:Scoreboard:OpenScoreboard", dungeon = true},
		{"HUDPaint", "Aeris.HUD.Minimap"},
		{"HUDPaint", "aeris/hud/key-reminder"},
		{"Think", "Aeris.HUD.Minimap.Update"},
	},
}

