-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/shared/sh_net.lua
--[[ LD Homecoming · net channel names ]]
LD_Homecoming = LD_Homecoming or {}
LD_Homecoming.NET = {
	OPEN_REQ = "ld_hc_open",
	OPEN_OK = "ld_hc_open_ok",
	CLAIM_REQ = "ld_hc_claim",
	CLAIM_RES = "ld_hc_claim_res",
	CLOSE = "ld_hc_close",
	AUTO_SKIP = "ld_hc_auto_skip",
}

if SERVER then
	for _, name in pairs(LD_Homecoming.NET) do
		util.AddNetworkString(name)
	end
end

if CLIENT then
	LD_Homecoming._autoPending = true
	net.Receive(LD_Homecoming.NET.AUTO_SKIP, function()
		LD_Homecoming._autoPending = false
		hook.Run("LD_Homecoming.AutoSkipped")
	end)
end

