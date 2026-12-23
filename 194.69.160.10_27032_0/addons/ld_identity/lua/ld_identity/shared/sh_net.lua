-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/shared/sh_net.lua
-- LD_Identity - net message names
LD_Identity = LD_Identity or {}
LD_Identity.Net = {
	Open = "LD_Identity.Open",
	Submit = "LD_Identity.Submit",
	Ack = "LD_Identity.Ack",
	Reject = "LD_Identity.Reject",
	AckRead = "LD_Identity.AckRead",
}

if SERVER then
	for _, name in pairs(LD_Identity.Net) do
		util.AddNetworkString(name)
	end
end

