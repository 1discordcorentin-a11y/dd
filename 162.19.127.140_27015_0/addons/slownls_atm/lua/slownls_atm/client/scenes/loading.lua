-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/loading.lua
local SCENE = {}

local matLoading = Material("slownls/atm/refresh_128.png")

function SCENE:Load(ent, w, h, str)
    timer.Simple(math.Rand(0, 1.5), function()
        if ( not IsValid(ent) ) then return end
        ent:SetScene(str, true)
    end)
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

	surface.SetDrawColor(color_white)
	surface.SetMaterial(matLoading)
	surface.DrawTexturedRectRotated(ScrW() / 2, ScrH() / 2 - 30, 128, 128, CurTime() * - 100)

    draw.SimpleText(SlownLS.ATM:GetLanguage("loading") .. " ...", "SlownLS:ATM:35", ScrW() / 2, ScrH() / 2 + 125, color_white, 1, 1)    
end

SlownLS.ATM:RegisterScene(SCENE, "loading")
