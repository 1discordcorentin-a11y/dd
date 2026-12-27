-- oink.industries
-- lua source: addons/jma/lua/blackjack/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "blackjack_casino", function()
	DarkRP.createEntity("Blackjack", {
		ent = "blackjack_mesa",
		model = "models/blackjack_casino/mesa.mdl",
		price = BLACKJACK.Config.DarkRPPrice,
		max = BLACKJACK.Config.DarkRPMaxTables,
		cmd = "buyblackjack",
		customCheck = function(ply) return CLIENT or BLACKJACK.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Blackjack: there's no room for the table here.",
		spawn = function(ply) return BLACKJACK.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "blackjack_casino", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_blackjack", nil, false, nil, true)
	ITEM.name = "Blackjack"
	ITEM.description = "Blackjack table for seven, with cards, chips and a croupier."
	ITEM.model = "models/blackjack_casino/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = BLACKJACK.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/house.png",
		OnRun = function(item)
			local mesa = BLACKJACK.Poner(item.player)
			if (!mesa) then BLACKJACK.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_blackjack"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then BLACKJACK.C.Item() end
end)

