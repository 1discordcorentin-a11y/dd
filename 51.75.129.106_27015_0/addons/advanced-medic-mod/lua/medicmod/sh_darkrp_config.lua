-- oink.industries
-- lua source: addons/advanced-medic-mod/lua/medicmod/sh_darkrp_config.lua
-- Les autoruns peuvent être inclus plusieurs fois. Vérifier le registre
-- au moment de la création, une fois les autres addons chargés.
local function enregistrer(nom, definition)
    for _, existante in pairs(DarkRPEntities or {}) do
        if existante.cmd == definition.cmd then
            if existante.ent ~= definition.ent then
                print("[MedicMod] Commande " .. definition.cmd .. " déjà utilisée par " .. tostring(existante.ent)
                    .. ". Entrée ignorée : " .. definition.ent)
            end
            return
        end
    end
    DarkRP.createEntity(nom, definition)
end

timer.Simple(0, function()
    -- Chez Liberty Paris, la boutique !secours remplace ces quatre entrées F4.
    if LPSecours and LPSecours.Config and LPSecours.Config.Medic then return end
    if not DarkRP or not DarkRP.createEntity then return end

	enregistrer("Beaker", {
		ent = "beaker_medicmod",
		model = "models/medicmod/beaker/beaker.mdl",
		price = 30,
		max = 2,
		cmd = "buybeaker",
		allowed = ConfigurationMedicMod.MedicTeams,
	})

	enregistrer("Drug pot", {
		ent = "drug_medicmod",
		model = "models/medicmod/drug/drug.mdl",
		price = 10,
		max = 2,
		cmd = "buydrugpot",
		allowed = ConfigurationMedicMod.MedicTeams,
	})

	enregistrer("Blood bag", {
		ent = "bloodbag_medicmod",
		model = "models/medicmod/bloodbag/bloodbag.mdl",
		price = 10,
		max = 2,
		cmd = "buybloodbag",
		allowed = ConfigurationMedicMod.MedicTeams,
	})

	enregistrer("Drip", {
		ent = "drip_medicmod",
		model = "models/medicmod/medical_stand/medical_stand.mdl",
		price = 100,
		max = 2,
		cmd = "buydrip",
		allowed = ConfigurationMedicMod.MedicTeams,
	})

end)

