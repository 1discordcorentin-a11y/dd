-- oink.industries
-- lua source: addons/jma/lua/last_card/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "last_card", function()
	DarkRP.createEntity("Last Card", {
		ent = "lastcard_mesa",
		model = "models/last_card/mesa.mdl",
		price = LASTCARD.Config.DarkRPPrice,
		max = LASTCARD.Config.DarkRPMaxTables,
		cmd = "buylastcard",
		customCheck = function(ply) return CLIENT or LASTCARD.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Last Card: there's no room for the table here.",
		spawn = function(ply) return LASTCARD.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "last_card", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_lastcard", nil, false, nil, true)
	ITEM.name = "Last Card"
	ITEM.description = "Card game for eight: match colours and numbers, and shout before your last card."
	ITEM.model = "models/last_card/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = LASTCARD.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/cards.png",
		OnRun = function(item)
			local mesa = LASTCARD.Poner(item.player)
			if (!mesa) then LASTCARD.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_lastcard"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then LASTCARD.C.Item() end
end)

