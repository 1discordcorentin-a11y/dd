-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/warn/shared/config.lua
Aeris.Warn = Aeris.Warn or {}

Aeris.Warn.Config = {
	Ranks = {
		moderateur = true
	},
	MaxReasonLength = 200,
	ExpireDays = 30,
	HistoryLimit = 50,
	Cooldown = 0.25,
	ChatCommands = {
		["!warn"] = true,
		["/warn"] = true
	},
	QuickReasons = {
		"Freekill",
		"NoRP",
		"Insulte",
		"Spam micro",
		"Capture forcée",
		"Metagaming",
		"Abus de capacité"
	}
}


function Aeris.Warn:CanUse(pPlayer)
	return Aeris:IsAdmin(pPlayer) or Aeris.Warn.Config.Ranks[pPlayer:GetUserGroup()] == true
end

function Aeris.Warn:CanRemove(pPlayer)
	return Aeris:IsAdmin(pPlayer) == true
end

