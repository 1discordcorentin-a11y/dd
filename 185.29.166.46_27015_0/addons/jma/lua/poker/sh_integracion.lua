-- oink.industries
-- lua source: addons/jma/lua/poker/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "poker_texas", function()
	DarkRP.createEntity("Texas Hold'em", {
		ent = "poker_mesa",
		model = "models/poker_texas/mesa.mdl",
		price = 5000,
		max = 1,
		cmd = "buypoker",
		customCheck = function(ply) return CLIENT or POKER.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Texas Hold'em: there's no room for the table here.",
		spawn = function(ply) return POKER.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "poker_texas", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_poker", nil, false, nil, true)
	ITEM.name = "Texas Hold'em"
	ITEM.description = "Poker table for eight, with chips, cards and a dealer."
	ITEM.model = "models/poker_texas/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = 5000
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/house.png",
		OnRun = function(item)
			local mesa = POKER.Poner(item.player)
			if (!mesa) then POKER.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_poker"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then POKER.C.Item() end
end)

