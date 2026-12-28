-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bind/client/cl_hooks.lua
Aeris.Bind.Actions = Aeris.Bind.Actions or {
	["thirdperson_toggle"] = function()
		RunConsoleCommand("aeris_thirdperson_cycle")
	end,
}

function Aeris.Bind:RegisterAction(sActionID, fnCallback)
	self.Actions[sActionID] = fnCallback
end

hook.Add("PlayerButtonDown", "Aeris.Bind:OpenMenus", function(ply, button)
	if not IsFirstTimePredicted() then return end
	if ply ~= LocalPlayer() then return end
	
	if button == KEY_NONE then return end

	local sCharacter = ply:GetCharacterType()

	for _, bindConfig in ipairs(Aeris.Bind.Constants["binds"] or {}) do
		if not Aeris.Bind:IsForCharacter(bindConfig, sCharacter) then continue end

		local sSecondary = Aeris.Bind:GetSecondaryConVar(bindConfig.convar_name)
		local iPrimary = Aeris.Bind:GetBindCode(bindConfig.convar_name, bindConfig.default_key)
		local iSecondary = Aeris.Bind:GetBindCode(sSecondary, bindConfig.default_key_secondary)

		if button == iPrimary or button == iSecondary then
			local fnAction = Aeris.Bind.Actions[bindConfig.action_id]
			if fnAction then
				fnAction()
			end

			break
		end
	end
end)
