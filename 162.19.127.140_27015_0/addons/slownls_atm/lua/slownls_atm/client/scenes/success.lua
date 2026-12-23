-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/success.lua
local SCENE = {}

local matIcon = Material("slownls/atm/success_128.png")

function SCENE:Load(ent, w, h, str)
	timer.Simple(2, function()
		if ( not IsValid(ent) ) then return end
		ent:LastPage()
	end)
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

	surface.SetDrawColor(Color(255,255,255,200))
	surface.SetMaterial(matIcon)
    surface.DrawTexturedRect(ScrW() / 2 - 128 / 2, ScrH() / 2 - 128 / 2 - 20, 128, 128)

    draw.SimpleText(SlownLS.ATM:GetLanguage("success"), "SlownLS:ATM:35", ScrW() / 2, ScrH() / 2 + 125, color_white, 1, 1)    
end

SlownLS.ATM:RegisterScene(SCENE, "success")
