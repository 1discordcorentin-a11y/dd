-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/sh_main.lua



hook.Add("SV_Enabled", "SV_PrintConsole", function()
	if SERVER then
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon enabled server-side.")
	else
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon enabled client-side.")
	end
end)

hook.Add("SV_Disabled", "SV_PrintConsole", function()
	if SERVER then
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon disabled server-side.")
	else
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon disabled client-side.")
	end
end)







function SVMOD:GetAddonState()
	if SERVER then

		return self.CFG.IsEnabled
	else

		return self.IsEnabled
	end
end
