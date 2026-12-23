-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/background.lua
local SCENE = {}


function SCENE:Load(ent)

end

function SCENE:Draw(ent, w, h)
	draw.RoundedBox(0, 0, 0, w, h, SlownLS.ATM:GetColor("primary"))
	draw.RoundedBox(0, 0, 0, w, 50, SlownLS.ATM:GetColor("secondary"))

    draw.SimpleText(SlownLS.ATM:GetLanguage("logged_in_as") .. " : " .. LocalPlayer():Nick(), "SlownLS:ATM:20", 10, 50 / 2, color_white, 0, 1)
end

SlownLS.ATM:RegisterScene(SCENE, "background")
