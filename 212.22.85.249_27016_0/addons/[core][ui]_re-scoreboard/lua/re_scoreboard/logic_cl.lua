-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/logic_cl.lua
local function init()
	function GAMEMODE:ScoreboardShow()
		ReScoreboard:open()
	end

	function GAMEMODE:ScoreboardHide()
		ReScoreboard:close()
	end
end

if GAMEMODE then
	init()
else
	hook.Add("Initialize", "ReScoreboard", init)
end

