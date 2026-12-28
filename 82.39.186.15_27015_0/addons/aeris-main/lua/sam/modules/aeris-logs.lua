-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-logs.lua
if SAM_LOADED then return end

local command = sam.command

command.set_category("Aeris")

command.new("logs")
	:SetPermission("logs", "animateur")

	:Help("Ouvre le journal des actions du serveur (staff).")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		if not Aeris.Logs:CanView(ply) then
			ply:sam_send_message("Réservé au staff.")

			return
		end

		Aeris.Logs:OpenMenu(ply)
	end)
:End()

sam.permissions.add("logs", "Commands - Aeris", "moderateur")

