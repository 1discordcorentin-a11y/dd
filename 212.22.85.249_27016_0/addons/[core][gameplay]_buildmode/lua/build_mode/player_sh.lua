-- oink.industries
-- lua source: addons/[core][gameplay]_buildmode/lua/build_mode/player_sh.lua
---@class Player
---@field GetBuildModeState fun(self: Player): boolean
---@field SetBuildModeState fun(self: Player, state: boolean)
local PLAYER = FindMetaTable("Player")

---@return boolean
function PLAYER:IsInBuild()
	return self:GetBuildModeState()
end

---@return boolean
function PLAYER:IsInPvP()
	return not self:GetBuildModeState()
end

---@param ply Player
hook.Add("PvpPlayerSetupDataTables", "BuildMode_SetupVar", function(ply)
	ply:NetworkVar("Bool", "BuildModeState")

	if CLIENT then
		ply:NetworkVarNotify("BuildModeState", function(ply_, _, _, toBuildMode)
			hook.Run("BuildModePlayerSwitch", ply_, ply_, toBuildMode)
		end)
	else -- SERVER
		ply:SetBuildModeState(false)
	end
end)

