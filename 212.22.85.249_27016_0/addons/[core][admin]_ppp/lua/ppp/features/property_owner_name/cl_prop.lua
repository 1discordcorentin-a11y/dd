-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/property_owner_name/cl_prop.lua
---@param owner string?
---@param option DMenuOption
local function setOwnerName(owner, option)
	timer.Remove("PPP_LoadOwner")

	option:SetEnabled(owner ~= nil)

	if not owner then
		option:SetText("Владелец: нет")
	else
		local ply = player.GetBySteamID64(owner)

		if IsValid(ply) then
			---@cast ply Player

			option:SetText("Владелец: " .. ply:Nick())
		else
			option:SetText("Владелец: " .. owner)
		end

		---@diagnostic disable-next-line: undefined-field, unused
		function option:DoClick()
			SetClipboardText(owner)
		end
	end
end

properties.Add("ppp_owner_name", {
	MenuLabel = "Владелец",
	MenuIcon = "icon16/user.png",
	Order = 10010,

	Filter = function()
		return true
	end,

	Action = function() end,

	---@param option DMenuOption
	---@param ent Entity
	MenuOpen = function(_, option, ent)
		local query = PPP:QueryOwner(ent)

		if not query then
			setOwnerName(nil, option)
		elseif query ~= CPPI.CPPI_DEFER then
			setOwnerName(query.SteamId64, option)
		else
			timer.Create("PPP_LoadOwner", 0.1, 0, function()
				if not IsValid(option) then
					return timer.Remove("PPP_LoadOwner")
				end

				query = PPP:QueryOwner(ent)

				if query == CPPI.CPPI_DEFER then
					option:SetEnabled(false)
					option:SetText("Владелец: " .. string.rep(".", 1 + (CurTime() % 3)) .. string.rep(" ", 20))
				else
					setOwnerName(query.SteamId64, option)

					timer.Remove("PPP_LoadOwner")
				end
			end)
		end
	end,
})

