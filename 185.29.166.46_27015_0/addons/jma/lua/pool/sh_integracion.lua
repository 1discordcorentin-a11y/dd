-- oink.industries
-- lua source: addons/jma/lua/pool/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "pool_bar", function()
	DarkRP.createEntity("Pool Table", {
		ent = "pool_mesa",
		model = "models/pool_bar/mesa.mdl",
		price = POOLBAR.Config.DarkRPPrice,
		max = POOLBAR.Config.DarkRPMaxTables,
		cmd = "buypool",
		customCheck = function(ply) return CLIENT or POOLBAR.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Pool Table: there's no room for the table here.",
		spawn = function(ply) return POOLBAR.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "pool_bar", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_pool", nil, false, nil, true)
	ITEM.name = "Pool Table"
	ITEM.description = "Bar pool table for two, with 8-ball, 9-ball and a bot to play against."
	ITEM.model = "models/pool_bar/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 4, 2
	ITEM.price = POOLBAR.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/award_star_gold_1.png",
		OnRun = function(item)
			local mesa = POOLBAR.Poner(item.player)
			if (!mesa) then POOLBAR.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_pool"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then POOLBAR.C.Item() end
end)

