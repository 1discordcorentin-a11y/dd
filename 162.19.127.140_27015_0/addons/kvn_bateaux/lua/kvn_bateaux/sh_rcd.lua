-- oink.industries
-- lua source: addons/kvn_bateaux/lua/kvn_bateaux/sh_rcd.lua







local B = KvnBateaux
local C = B.Config

B.LISTE = "kvn_bateaux"
B.TYPE = "glide"


local KMH = 0.09144

function B.EstBateau(classe)
	return isstring(classe) and C.Bateaux[classe] ~= nil
end

function B.Info(classe)
	return isstring(classe) and C.Bateaux[classe] or nil
end



for classe, b in pairs(C.Bateaux) do
	list.Set(B.LISTE, classe, {
		Name = b.nom, Class = classe, Model = b.modele, Category = "Bateaux",
		KvnVitesse = math.Round((b.vitesse or 1000) * KMH),
		KvnPlaces = b.places,
		KvnLongueur = math.Round(b.longueur * 0.0254, 1),
	})
end


local PHRASES = {
	fr = { kvnPlaces = "Places à bord", kvnLongueur = "Longueur (m)" },
	en = { kvnPlaces = "Seats", kvnLongueur = "Length (m)" },
}



function B.BrancherRCD()
	if not (RCD and istable(RCD.VehiclesListNames) and isfunction(RCD.GetVehicleAddon)) then return false end

	if not table.HasValue(RCD.VehiclesListNames, B.LISTE) then
		table.insert(RCD.VehiclesListNames, B.LISTE)
	end



	if not B.TypeBranche then
		local origine = RCD.GetVehicleAddon
		RCD.GetVehicleAddon = function(classe, ...)
			if B.EstBateau(classe) then return B.TYPE end
			return origine(classe, ...)
		end
		B.TypeBranche = true
	end



	if not B.IsVehicleBranche and isfunction(RCD.IsVehicle) then
		local origine = RCD.IsVehicle
		RCD.IsVehicle = function(ent, ...)
			if IsValid(ent) and ent.IsGlideVehicle then return true end
			return origine(ent, ...)
		end
		B.IsVehicleBranche = true
	end


	if istable(RCD.SettingsSlider) and not RCD.SettingsSlider[B.TYPE] then
		RCD.SettingsSlider[B.TYPE] = {
			{ name = "maxSpeed", max = 150, func = function(t) return t.KvnVitesse or 0 end },
			{ name = "kvnPlaces", max = 10, func = function(t) return t.KvnPlaces or 0 end },
			{ name = "kvnLongueur", max = 20, func = function(t) return t.KvnLongueur or 0 end },
		}
	end

	if istable(RCD.Language) then
		for langue, phrases in pairs(PHRASES) do
			RCD.Language[langue] = RCD.Language[langue] or {}
			for cle, texte in pairs(phrases) do
				if RCD.Language[langue][cle] == nil then RCD.Language[langue][cle] = texte end
			end
		end
	end

	return true
end




B.BrancherRCD()
hook.Add("Initialize", "kvn_bateaux_rcd", function() B.BrancherRCD() end)
timer.Simple(0, function() B.BrancherRCD() end)

