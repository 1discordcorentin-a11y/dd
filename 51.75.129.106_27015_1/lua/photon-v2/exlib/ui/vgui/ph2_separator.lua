-- oink.industries
-- lua source: lua/photon-v2/exlib/ui/vgui/ph2_separator.lua
local class = "Photon2UISeparator"
local base = "DPanel"
local description = "A visual separator element."
local PANEL = {}



derma.DefineControl( class, "", PANEL, base )

function PANEL:Paint( w, h )
	
	return false
end
