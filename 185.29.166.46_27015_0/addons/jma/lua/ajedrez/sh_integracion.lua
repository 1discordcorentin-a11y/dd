-- oink.industries
-- lua source: addons/jma/lua/ajedrez/sh_integracion.lua
hook.Add("loadCustomDarkRPItems", "ajedrez_clasico", function()
	DarkRP.createEntity("Chess", {
		ent = "ajedrez_mesa",
		model = "models/ajedrez_clasico/mesa.mdl",
		price = AJEDREZ.Config.DarkRPPrice,
		max = AJEDREZ.Config.DarkRPMaxTables,
		cmd = "buychess",
		customCheck = function(ply) return CLIENT or AJEDREZ.Cabe(ply) != nil end,
		CustomCheckFailMsg = "Chess: there's no room for the table here.",
		spawn = function(ply) return AJEDREZ.Poner(ply) end
	})
end)

hook.Add("InitializedPlugins", "ajedrez_clasico", function()
	if (!ix or !ix.item) then return end

	local ITEM = ix.item.Register("mesa_ajedrez", nil, false, nil, true)
	ITEM.name = "Chess"
	ITEM.description = "Wooden chess table for two, with a clock and a bot to play against."
	ITEM.model = "models/ajedrez_clasico/mesa.mdl"
	ITEM.category = "Games"
	ITEM.width, ITEM.height = 3, 2
	ITEM.price = AJEDREZ.Config.HelixPrice
	ITEM.functions.Armar = {
		name = "Set up the table",
		tip = "Sets up the table in front of you.",
		icon = "icon16/award_star_gold_1.png",
		OnRun = function(item)
			local mesa = AJEDREZ.Poner(item.player)
			if (!mesa) then AJEDREZ.Avisa(item.player, "nolugar") return false end

			mesa.item = "mesa_ajedrez"
		end,
		OnCanRun = function(item) return !IsValid(item.entity) end
	}
	if (CLIENT) then AJEDREZ.C.Item() end
end)

