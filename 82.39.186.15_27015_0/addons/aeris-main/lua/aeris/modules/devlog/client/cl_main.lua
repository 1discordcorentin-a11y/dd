-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/devlog/client/cl_main.lua
local COOKIE_SEEN = "aeris_devlog_seen"
local PAGES = Aeris.Devlog.Config.Pages

function Aeris.Devlog:CountNew()
	local sSeen = cookie.GetString(COOKIE_SEEN, "")
	for iPage, tPage in ipairs(PAGES) do
		if tPage.file == sSeen then return iPage - 1 end
	end

	return #PAGES
end

function Aeris.Devlog:MarkSeen()
	cookie.Set(COOKIE_SEEN, PAGES[1].file)
end

concommand.Add("aeris_devlog", function()
	Aeris.Devlog:OpenMenu()
end)

