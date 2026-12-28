-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/visibility.lua
local cvHudVisible = CreateClientConVar("aeris_hud_visible", "1", true, false, "Affiche ou masque le HUD Aeris")

function Aeris.HUD.ShouldDraw()
	return cvHudVisible:GetBool() and not Aeris.HUD.Hidden
end

function Aeris.HUD.SetVisible(bVisible)
	RunConsoleCommand("aeris_hud_visible", bVisible and "1" or "0")
end

function Aeris.HUD.ToggleVisible()
	Aeris.HUD.SetVisible(not Aeris.HUD.ShouldDraw())
end

concommand.Add("aeris_toggle_hud", function()
	Aeris.HUD.ToggleVisible()

	local bVisible = Aeris.HUD.ShouldDraw()
	chat.AddText(
		Aeris:Color(69, 113, 208), "[Aeris] ",
		color_white, "HUD ",
		bVisible and Aeris:Color(92, 245, 143) or Aeris:Color(210, 106, 106),
		bVisible and "affiché" or "masqué"
	)
end)

