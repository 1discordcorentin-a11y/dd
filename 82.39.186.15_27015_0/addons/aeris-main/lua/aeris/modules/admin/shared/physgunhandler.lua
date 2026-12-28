-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/shared/physgunhandler.lua
local PHYSGUN_PERMISSION = "can_physgun_players"

local function CanCarryPlayers(pPlayer)
	return Aeris.Admin.OnDuty[pPlayer] == true
		and Aeris.Admin.Config.DutyPhysgunRanks[pPlayer:GetUserGroup()] == true
end

hook.Add("Initialize", "aeris/admin/wrap-sam-physgun", function()
	local PLAYER = FindMetaTable("Player")
	local fnHasPermission = PLAYER.HasPermission
	if not fnHasPermission then return end

	function PLAYER:HasPermission(sPermission, ...)
		if sPermission == PHYSGUN_PERMISSION and CanCarryPlayers(self) then return true end

		return fnHasPermission(self, sPermission, ...)
	end
end)

