-- oink.industries
-- lua source: lua/autorun/client/cl_gestures_and_commands.lua
if not CLIENT then return end

local tag = "gmc"

local gmcActTable = {
	{
		{act = "dance", name = "Normal Dance"},
		{act = "muscle", name = "Sexy Dance"},
		{act = "robot", name = "Robot Dance / Imitation"},
	},
	{
		{act = "wave", name = "Wave"},
		{act = "salute", name = "Salute"},
		{act = "bow", name = "Bow"},
		{act = "becon", name = "Beckon"},
	},
	{
		{act = "laugh", name = "Laugh"},
		{act = "pers", name = "Lion pose"},
		{act = "cheer", name = "Cheer"},
	},
	{
		{act = "agree", name = "Thumbs up (agree)"},
		{act = "disagree", name = "Disagree"},
	},
	{
		{act = "zombie", name = "Zombie Imitation"},
		{act = "robot", name = "Robot Dance / Imitation"},
	},
	{
		{act = "halt", name = "Squad - Halt"},
		{act = "group", name = "Squad - Group"},
		{act = "forward", name = "Squad - Forward"},
	},
}

gmc = {}

	gmc.nextLoop = ""
	gmc.loopEnabled = false

hook.Add("PopulateMenuBar", tag .. ".menu", function(menuBar)
	gmc.Menu = menuBar:AddOrGetMenu("Gestures")
	for _, group in SortedPairs(gmcActTable) do
		for _, data in SortedPairs(group) do
			gmc.Menu:AddOption(data.name, function()
				gmc.nextLoop = data.act
				if loopEnabled then return end
				RunConsoleCommand("act", data.act)
			end)
		end

		gmc.Menu:AddSpacer()
	end

	gmc.Menu:AddSpacer()

	gmc.Menu.ToggleLoopButton = gmc.Menu:AddOption("Loop Gestures", function(self)
		gmc.loopEnabled = not gmc.loopEnabled
		self:RefreshState()
	end)
	function gmc.Menu.ToggleLoopButton:RefreshState()
		self:SetImage(gmc.loopEnabled and "icon16/tick.png" or "icon16/cross.png")
	end
	gmc.Menu.ToggleLoopButton:RefreshState()
end)

timer.Create(tag .. ".loopAct", 1, 0, function()
	if gmc.loopEnabled then
		RunConsoleCommand("act", gmc.nextLoop)
	end
end)

hook.Add("OnPlayerChat", tag .. ".chatCommand", function(ply, txt)
	local prefix = txt:sub(0, 1)
	if ply == LocalPlayer() and (prefix == "!" or prefix == "/") then
		local args = txt:sub(2):Split(" ")
		for _, group in pairs(gmcActTable) do
			for _, data in pairs(group) do
				if "g_" .. data.act == args[1]:lower() or "gmc_" .. data.act == args[1]:lower() then
					RunConsoleCommand("act", data.act)
					if prefix == "/" then return true else return false end
				end
			end
		end

		if args[1]:lower() == "g_toggleloop" or args[1]:lower() == "gmc_toggleloop" then
			gmc.loopEnabled = not gmc.loopEnabled
			gmc.Menu.ToggleLoopButton:RefreshState()
			if prefix == "/" then return true else return false end
		end
	end
end)
