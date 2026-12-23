-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/38-fadmin.lua







local function liberer()
	hook.Remove("ScoreboardShow", "FAdmin_scoreboard")
	hook.Remove("ScoreboardHide", "FAdmin_scoreboard")
end
liberer()
hook.Add("InitPostEntity", "kaven_fadmin", function() liberer() end)

