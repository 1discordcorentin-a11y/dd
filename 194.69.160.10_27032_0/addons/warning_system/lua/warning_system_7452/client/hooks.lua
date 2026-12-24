-- oink.industries
-- lua source: addons/warning_system/lua/warning_system_7452/client/hooks.lua
hook.Add("OnScreenSizeChanged", "WarningSystem7452em:OnScreenSizeChanged", function()
	local menu = WarningSystem7452em.Menu
	if not IsValid(menu) then return end
	-- Embedded hub panel: let LD_Hub/LDUI handle resize
	if menu._hubEmbedded or menu._embedded then return end
	if IsValid(menu._ldFrame) then
		-- Frame shell already listens to OnScreenSizeChanged
		return
	end
	menu:Remove()
end)

