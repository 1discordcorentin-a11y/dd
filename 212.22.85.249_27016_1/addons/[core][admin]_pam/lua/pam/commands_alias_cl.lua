-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/commands_alias_cl.lua
local ALIASES = { "xadmin", "ulx", "sam" }

for _, alias in ipairs(ALIASES) do
	concommand.Add(alias, function(ply, _, _, argStr)
		ply:ConCommand("pam_sv " .. argStr)
	end)
end

