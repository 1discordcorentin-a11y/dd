-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/sh_integracion.lua
local COMANDO = {navidad = "christmas", clasica = "classic", egipto = "egypt", piratas = "pirates", zombies = "zombies"}

hook.Add("loadCustomDarkRPItems", "tragamonedas_casino", function()
	for _, tema in ipairs(TRAGA.TEMAS) do
		local clase = "traga_" .. tema.id

		DarkRP.createEntity("Slot Machine: " .. tema.nombre, {
			ent = clase,
			model = "models/tragamonedas_casino/maquina.mdl",
			price = TRAGA.Config.DarkRPPrice,
			max = TRAGA.Config.DarkRPMaxMachines,
			cmd = "buyslot" .. COMANDO[tema.id],
			customCheck = function(ply) return CLIENT or TRAGA.Cabe(ply) != nil end,
			CustomCheckFailMsg = "Slot Machine: there's no room for it here.",
			spawn = function(ply) return TRAGA.Poner(ply, clase) end
		})
	end
end)

hook.Add("InitializedPlugins", "tragamonedas_casino", function()
	if (!ix or !ix.item) then return end

	for _, tema in ipairs(TRAGA.TEMAS) do
		local clase = "traga_" .. tema.id
		local ITEM = ix.item.Register(clase, nil, false, nil, true)
		ITEM.name = "Slot Machine: " .. tema.nombre
		ITEM.description = tema.desc .. " with five reels, a lever and free spins."
		ITEM.model = "models/tragamonedas_casino/maquina.mdl"
		ITEM.skin = tema.piel
		ITEM.category = "Games"
		ITEM.width, ITEM.height = 2, 3
		ITEM.price = TRAGA.Config.HelixPrice
		ITEM.functions.Armar = {
			name = "Set up the machine",
			tip = "Sets up the machine in front of you.",
			icon = "icon16/house.png",
			OnRun = function(item)
				local mesa = TRAGA.Poner(item.player, clase)
				if (!mesa) then TRAGA.Avisa(item.player, "nolugar") return false end

				mesa.item = clase
			end,
			OnCanRun = function(item) return !IsValid(item.entity) end
		}
	end
	if (CLIENT) then TRAGA.C.Item() end
end)

