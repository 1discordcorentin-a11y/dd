-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/networking/cl_net.lua
--[[-------------------------------------------

    Suggestions - give your players a voice!

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

    UI: LockDown LDUI (.cursor/DESIGN.md)

--]]-------------------------------------------
local SUGG

function Suggestions.Client:OpenPanel()
	if not _G.LDUI then return end

	-- Hub path: single window
	if LD_Hub and LD_Hub.Open then
		if LD_Hub.IsOpen() and LD_Hub.GetRoute() == "suggestions" then
			LD_Hub.Close()
			SUGG = nil
			return
		end
		LD_Hub.Open("suggestions")
		-- BuildPanel registers as active menu when route builds
		timer.Simple(0, function()
			local host = LD_Hub.GetHost and LD_Hub.GetHost()
			if not IsValid(host) then return end
			local kids = host:GetChildren()
			SUGG = kids and kids[1] or nil
		end)
		return
	end

	if IsValid(SUGG) then
		SUGG:Close()
		return
	end

	SUGG = Suggestions.Client.OpenMenu()
end

net.Receive("Suggestions.OpenPanel", function()
	Suggestions.Client:OpenPanel()
end)

net.Receive("Suggestions.Notify", function()
	local strMessage = net.ReadString()
	local UI = _G.LDUI
	if UI and UI.Toast then
		UI.Toast(strMessage, "info", 3)
	else
		chat.AddText(Color(194, 59, 59), "[Suggestions] ", color_white, strMessage)
	end
end)

function Suggestions.Client:UpdateData()
	if not IsValid(SUGG) then
		-- Hub may hold the panel without SUGG set yet
		if LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() and LD_Hub.GetRoute and LD_Hub.GetRoute() == "suggestions" then
			local host = LD_Hub.GetHost()
			if IsValid(host) then
				local kids = host:GetChildren()
				SUGG = kids and kids[1] or nil
			end
		else
			return
		end
	end
	if not IsValid(SUGG) then return end
	if SUGG.Refresh then SUGG:Refresh() end
end

net.Receive("Suggestions.Network", function()
	local intSize = net.ReadUInt(32)
	local strCompressed = net.ReadData(intSize)
	local strJSON = util.Decompress(strCompressed)
	local tblData = util.JSONToTable(strJSON)

	for _, v in pairs(tblData) do
		v.tblAttachments = util.JSONToTable(v.strAttachments)
		v.strAttachments = nil
	end

	Suggestions.Client.Data = tblData
	Suggestions.Client:UpdateData()
end)

function Suggestions.Client.GetActiveMenu()
	return SUGG
end

function Suggestions.Client.ClearActiveMenu()
	SUGG = nil
end

function Suggestions.Client.SetActiveMenu(pnl)
	SUGG = pnl
end

