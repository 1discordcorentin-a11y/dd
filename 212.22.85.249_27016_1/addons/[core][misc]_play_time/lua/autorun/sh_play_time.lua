-- oink.industries
-- lua source: addons/[core][misc]_play_time/lua/autorun/sh_play_time.lua
---@diagnostic disable-next-line: duplicate-type
---@class Player
---@field GetSavedPlayTime fun(self: Player): integer
---@field SetSavedPlayTime fun(self: Player, t: integer)
---@field GetCalcPlayTimeFrom fun(self: Player): integer
---@field SetCalcPlayTimeFrom fun(self: Player, t: integer)
local PLAYER = FindMetaTable("Player")

---@return integer
function PLAYER:GetTotalPlayTime()
	local savedTime = self:GetSavedPlayTime()
	local calcAddTimeFrom = self:GetCalcPlayTimeFrom()

	if calcAddTimeFrom ~= 0 then
		savedTime = savedTime + (os.time() - calcAddTimeFrom) --[[@as integer]]
	end

    return savedTime
end

---@param ply Player
hook.Add("PvpPlayerSetupDataTables", "PlayTime_SetupVar", function(ply)
	ply:NetworkVar("Int", "SavedPlayTime")
	ply:NetworkVar("Int", "CalcPlayTimeFrom")
end)

