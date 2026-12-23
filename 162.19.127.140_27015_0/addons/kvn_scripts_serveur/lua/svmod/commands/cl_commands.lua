-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/commands/cl_commands.lua
local commands = {
	["!Svmod"] = true,
	["!svmod"] = true,
	["/Svmod"] = true,
	["/svmod"] = true
}

hook.Add("OnPlayerChat", "SV_OpenMenu", function(ply, text)
	if commands[text] then
		if ply == LocalPlayer() then
			RunConsoleCommand("svmod")
		end

		return true
	end
end)
