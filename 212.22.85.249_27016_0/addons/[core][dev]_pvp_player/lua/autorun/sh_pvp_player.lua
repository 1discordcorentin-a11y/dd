-- oink.industries
-- lua source: addons/[core][dev]_pvp_player/lua/autorun/sh_pvp_player.lua
---@class PvpPlayer : PLAYER
---@field Player Player
local PLAYER = {}

PLAYER.StartArmor = 100

function PLAYER:SetupDataTables()
	hook.Run("PvpPlayerSetupDataTables", self.Player)
end

timer.Simple(0, function()
	player_manager.RegisterClass("PvpPlayer", PLAYER, "player_sandbox")

	if SERVER then
		local gamemode_base = baseclass.Get("gamemode_base") --[[@as GM]]

		function GAMEMODE:PlayerSpawn(ply, transition)
			player_manager.SetPlayerClass(ply, "PvpPlayer")

			gamemode_base.PlayerSpawn(self, ply, transition)
		end
	end
end)

