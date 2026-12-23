-- oink.industries
-- lua source: addons/scp_radio/lua/sam/modules/sh_scpr.lua
-- SAM · scp_radio (configurateur canaux)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("SCPR_Admin")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("SCPR_Admin", "SCP", "admin")
	end
end

command.set_category("SCP")

if command.get_command("radio_config") then return end

command.new("scpr")
	:Aliases("radio_config", "scpr_config", "ld_radio")
	:SetPermission("SCPR_Admin", "admin")
	:Help("Ouvre le configurateur radio SCP (canaux / jobs)")
	:DisallowConsole()
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		if SCPR and SCPR.OpenEditor then
			SCPR.OpenEditor(ply)
		else
			local fn = concommand.GetTable()["scpr_config"]
			if fn then fn(ply) end
		end
	end)
:End()

