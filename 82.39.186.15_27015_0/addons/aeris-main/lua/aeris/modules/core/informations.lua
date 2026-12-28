-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/informations.lua
local tModule = {}

tModule["Name"] = "Core"
tModule["Author"] = "atsuko"

tModule["FilePriority"] = {
	{ path = "client/smooth_scroll.lua", realm = "cl" }
}

Aeris.Main = {}

Aeris.HUD = Aeris.HUD or {}

if CLIENT then
	function Aeris.HUD.ShouldDraw()
		local cv = GetConVar("aeris_hud_visible")
		if cv then return cv:GetBool() end

		return true
	end
end

return tModule
