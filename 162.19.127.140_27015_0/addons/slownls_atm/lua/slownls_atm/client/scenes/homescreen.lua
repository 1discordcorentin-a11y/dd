-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/homescreen.lua
local SCENE = {}

local matLogo = Material("slownls/atm/logo_1.png")

function SCENE:Load(ent)

end

function SCENE:Draw(ent, w, h)
	draw.RoundedBox(0, 0, 0, w, h, SlownLS.ATM:GetColor("primary"))
	draw.RoundedBox(0, 0, 0, w, 70, SlownLS.ATM:GetColor("secondary"))

	local intScale = 1.5
    local intLogoW = 600 / intScale
    local intLogoH = 200 / intScale

	surface.SetDrawColor(color_white)
	surface.SetMaterial(matLogo)
	surface.DrawTexturedRect(w / 2 - intLogoW / 2, h / 2 - intLogoH / 2 - math.sin(CurTime() * 3) * 10, intLogoW, intLogoH)    

    draw.SimpleText(SlownLS.ATM:GetLanguage("open_atm"), "SlownLS:ATM:24", w / 2, h - 60, Color(200, 200, 200), 1, 4)
end

SlownLS.ATM:RegisterScene(SCENE, "homescreen")
