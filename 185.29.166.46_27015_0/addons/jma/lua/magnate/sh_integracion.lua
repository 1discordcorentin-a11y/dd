-- oink.industries
-- lua source: addons/jma/lua/magnate/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "magnate_juego", function()
	DarkRP.createEntity("Magnate", {
		ent = "magnate_mesa",
		model = "models/magnate_juego/mesa.mdl",
		price = MAGNATE.Config.DarkRPPrice,
		max = MAGNATE.Config.DarkRPMaxTables,
		cmd = "buymagnate",
		customCheck = function(ply) return CLIENT or MAGNATE.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Magnate: there's no room for the table here.",
		spawn = function(ply) return MAGNATE.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "magnate_juego", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_magnate", nil, false, nil, true)
	ITEM.name = "Magnate"
	ITEM.description = "Property board game for eight, with dice, banknotes, cards, houses and hotels."
	ITEM.model = "models/magnate_juego/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = MAGNATE.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/house.png",
		OnRun = function(item)
			local mesa = MAGNATE.Poner(item.player)
			if (!mesa) then MAGNATE.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_magnate"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then MAGNATE.C.Item() end
end)

