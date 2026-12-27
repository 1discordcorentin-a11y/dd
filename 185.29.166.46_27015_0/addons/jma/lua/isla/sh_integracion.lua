-- oink.industries
-- lua source: addons/jma/lua/isla/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "isla_brava", function()
	DarkRP.createEntity("Embershore", {
		ent = "isla_mesa",
		model = "models/isla_brava/mesa.mdl",
		price = ISLA.Config.DarkRPPrice,
		max = ISLA.Config.DarkRPMaxTables,
		cmd = "buyembershore",
		customCheck = function(ply) return CLIENT or ISLA.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Embershore: there's no room for the table here.",
		spawn = function(ply) return ISLA.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "isla_brava", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_isla", nil, false, nil, true)
	ITEM.name = "Embershore"
	ITEM.description = "Island building board game for four: gather, trade, build and watch out for the thief."
	ITEM.model = "models/isla_brava/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = ISLA.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/world.png",
		OnRun = function(item)
			local mesa = ISLA.Poner(item.player)
			if (!mesa) then ISLA.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_isla"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then ISLA.C.Item() end
end)

