-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/tfa_panzerfaust3_killicon.lua
local hudcolor = Color(255, 255, 255, 255)

if killicon and killicon.Add then
	killicon.Add("tfa_panzerfaust3_rocket", "marnal/armes/vgui/hud/tfa_ins2_panzerfaust3", hudcolor)
                killicon.Add("tfa_ins2_panzerfaust3", "marnal/armes/vgui/hud/tfa_ins2_panzerfaust3", hudcolor)
end
