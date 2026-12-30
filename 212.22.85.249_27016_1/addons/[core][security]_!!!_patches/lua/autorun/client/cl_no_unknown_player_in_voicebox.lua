-- oink.industries
-- lua source: addons/[core][security]_!!!_patches/lua/autorun/client/cl_no_unknown_player_in_voicebox.lua
-- rubat boy fuck you

timer.Simple(0, function()
	local PANEL = vgui.GetControlTable("VoiceNotify") --[[@as PANEL]]

	PANEL.__UnknownPlayerFix_oldUpdatePlayerInfo = PANEL.__UnknownPlayerFix_oldUpdatePlayerInfo
		or PANEL.UpdatePlayerInfo

	function PANEL:UpdatePlayerInfo(...)
		if not IsValid(self.ply) then
			return self:Remove()
		end

		self:__UnknownPlayerFix_oldUpdatePlayerInfo(...)
	end

	local _, PlayerVoicePanels = debug.getupvalue(GAMEMODE.PlayerEndVoice, 1)

	for k, panel in pairs(PlayerVoicePanels) do
		panel:Remove()

		PlayerVoicePanels[k] = nil
	end
end)

