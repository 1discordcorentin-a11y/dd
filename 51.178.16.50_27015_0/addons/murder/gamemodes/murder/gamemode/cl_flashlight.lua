-- oink.industries
-- lua source: addons/murder/gamemodes/murder/gamemode/cl_flashlight.lua

function GM:GetFlashlightCharge()
	return self.FlashlightCharge or 1
end

net.Receive("flashlight_charge", function (len)
	GAMEMODE.FlashlightCharge = net.ReadFloat()
end)
