-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surnom/client/cl_main.lua
local askSurnom

function askSurnom(sText)
	local sCurrent = LocalPlayer():GetSurnom()

	Aeris.Modals:CreateModal({
		title = "Surnom",
		content = Aeris.Surnom:GetLengthText() .. ". Laissez vide pour ne plus avoir de surnom.",
		type = "textentry",
		placeholder = "Votre surnom",
		value = sText or sCurrent,
		confirm = "Valider",
		callback = function(_, tData)
			local sEntry = string.Trim(tData.entry_value)
			if sEntry == sCurrent then return end

			local bValid, sError = sEntry == "", nil
			if not bValid then bValid, sError = Aeris.Surnom:Validate(sEntry) end
			if not bValid then
				notification.AddLegacy(sError, NOTIFY_ERROR, 5)
				return askSurnom(sEntry)
			end

			net.Start("Aeris.Surnom:Set")
			net.WriteString(sEntry)
			net.SendToServer()
		end
	})
end

function Aeris.Surnom:OpenMenu()
	askSurnom()
end

net.Receive("Aeris.Surnom:Open", function()
	Aeris.Surnom:OpenMenu()
end)

