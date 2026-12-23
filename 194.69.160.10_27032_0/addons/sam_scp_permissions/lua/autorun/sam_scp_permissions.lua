-- oink.industries
-- lua source: addons/sam_scp_permissions/lua/autorun/sam_scp_permissions.lua
--[[
	Shared bootstrap : tente d'inclure les modules SCP apres SAM.
]]

local function try_include()
	if not (_G.sam and _G.sam.command and _G.sam.command.new) then return false end
	if _G.sam.command.get_command("scpkc") then return true end

	if file.Exists("sam/modules/sh_ld_scp.lua", "LUA") then
		include("sam/modules/sh_ld_scp.lua")
	elseif file.Exists("sam/modules/scp.lua", "LUA") then
		include("sam/modules/scp.lua")
	end

	return _G.sam.command.get_command("scpkc") ~= nil
end

if not try_include() then
	local n = 0
	timer.Create("LD_SAM_SCP_Include", 0.5, 40, function()
		n = n + 1
		if try_include() or n >= 40 then
			timer.Remove("LD_SAM_SCP_Include")
		end
	end)
end

hook.Add("PostGamemodeLoaded", "LD_SAM_SCP_Include", try_include)

