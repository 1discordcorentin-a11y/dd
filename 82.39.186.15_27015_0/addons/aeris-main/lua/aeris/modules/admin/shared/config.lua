-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/shared/config.lua
Aeris.Admin.Config = {}

Aeris.Admin.Config.MaxTicketCaracters = 200
Aeris.Admin.Config.DutyNoclipRanks = {
	["moderateur"] = true,
	["animateur"] = true,
}
Aeris.Admin.Config.DutyPhysgunRanks = {
	["animateur"] = true,
}
Aeris.Admin.Config.SpawnRanks = {
	["superadmin"] = true,
	["animateur"] = true,
}
Aeris.Admin.Config.StaffCountExcludedRanks = {
	["animateur"] = true,
}
Aeris.Admin.Config.TicketAlertCooldown = 15
Aeris.Admin.Config.TicketAlertDuration = 6
Aeris.Admin.Config.TicketDetailDuration = 10
Aeris.Admin.Config.TicketState = {
	NONE = 0,
	WAITING = 1,
	TAKEN = 2,
	CLOSED = 3
}

