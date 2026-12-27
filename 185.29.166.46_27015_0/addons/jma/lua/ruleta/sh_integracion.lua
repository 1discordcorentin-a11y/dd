-- oink.industries
-- lua source: addons/jma/lua/ruleta/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "ruleta_casino", function()
	DarkRP.createEntity("Roulette", {
		ent = "ruleta_mesa",
		model = "models/ruleta_casino/mesa.mdl",
		price = RULETA.Config.DarkRPPrice,
		max = RULETA.Config.DarkRPMaxTables,
		cmd = "buyroulette",
		customCheck = function(ply) return CLIENT or RULETA.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Roulette: there's no room for the table here.",
		spawn = function(ply) return RULETA.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "ruleta_casino", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_ruleta", nil, false, nil, true)
	ITEM.name = "Roulette"
	ITEM.description = "Roulette table for eight, with a spinning wheel, chips and a croupier."
	ITEM.model = "models/ruleta_casino/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = RULETA.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/house.png",
		OnRun = function(item)
			local mesa = RULETA.Poner(item.player)
			if (!mesa) then RULETA.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_ruleta"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then RULETA.C.Item() end
end)

