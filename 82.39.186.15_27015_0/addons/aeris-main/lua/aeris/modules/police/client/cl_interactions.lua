-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_interactions.lua
local UI = Aeris.Police.UI

local ICON_SIZE = {20, 20}

local function isTrainer(pTarget)
	return pTarget:IsPlayer() and pTarget:GetCharacterType() == "trainer"
end

local function closeAnd(fnAction)
	return function(pTarget)
		Aeris.Interaction:CloseMenu()
		fnAction(pTarget)
	end
end

table.Add(Aeris.Interaction.Config.Interactions, {
	{
		name = "Présenter mon badge",
		icon = UI.Icons.badge,
		action = "police_badge",
		sizeIcon = ICON_SIZE,
		condition = function(ply, pTarget)
			return Aeris.Police.IsOfficer(ply) and isTrainer(pTarget)
		end,
		function_callback = closeAnd(function(pTarget)
			Aeris.Police.Request("badge", {target = pTarget:EntIndex()})
		end),
	},
	{
		name = "Dresser une amende",
		icon = UI.Icons.fine,
		action = "police_fine",
		sizeIcon = ICON_SIZE,
		condition = function(ply, pTarget)
			return Aeris.Police.IsOnDuty(ply) and isTrainer(pTarget)
		end,
		function_callback = closeAnd(function(pTarget)
			UI.OpenFine(pTarget)
		end),
	},
	{
		name = "Mettre en cellule",
		icon = UI.Icons.jail,
		action = "police_jail",
		sizeIcon = ICON_SIZE,
		condition = function(ply, pTarget)
			return Aeris.Police.IsOnDuty(ply) and isTrainer(pTarget) and Aeris.Interaction.IsCuffed(pTarget)
		end,
		function_callback = closeAnd(function(pTarget)
			UI.OpenJail(pTarget)
		end),
	},
})

hook.Add("Aeris:Loaded", "aeris/police/register-backup-bind", function()
	Aeris.Bind:RegisterAction("aeris_police_backup", function()
		if Aeris.Police.IsOnDuty(LocalPlayer()) then Aeris.Police.Request("backup") end
	end)
end)

