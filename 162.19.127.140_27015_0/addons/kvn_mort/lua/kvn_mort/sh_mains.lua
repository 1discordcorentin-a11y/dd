-- oink.industries
-- lua source: addons/kvn_mort/lua/kvn_mort/sh_mains.lua







local C = KvnMort.Config
local MAINS = "models/weapons/c_arms_citizen.mdl"

local function poserMains()
	for modele, peau in pairs(C.Ambulanciers) do
		local nom = player_manager.TranslateToPlayerModelName(modele)
		if nom == "kleiner" then

			nom = "kaven_" .. string.gsub(string.GetFileFromFilename(modele), "%.mdl$", "")
			player_manager.AddValidModel(nom, modele)
		end
		player_manager.AddValidHands(nom, MAINS, peau, "0000000")
	end
end
poserMains()

hook.Add("InitPostEntity", "kvn_mort_mains", function() poserMains() end)

if SERVER then return end


local MANCHE = CreateMaterial("kvn_mort_manche_ambulancier", "VertexLitGeneric", {
	["$basetexture"] = "models/weapons/c_arms_citizen/c_arms_citizen_sleeves",
	["$bumpmap"] = "models/weapons/c_arms_citizen/c_arms_citizen_sleeves_normal",
	["$phong"] = "1",
	["$phongboost"] = "1",
	["$phongexponent"] = "4",
	["$phongfresnelranges"] = "[0.2 0.5 0.7]",
	["$phongexponenttexture"] = "models/weapons/c_arms_citizen/c_arms_citizen_sleeves_normal",
	["$phongtint"] = "[0.45 0.45 0.45]",
	["$rimlight"] = "1",
	["$rimlightboost"] = "1",
	["$rimlightexponent"] = "6",
	["$rimmask"] = "1",
	["$blendtintbybasealpha"] = "1",
	["$blendtintcoloroverbase"] = "0",
	["$color2"] = C.MancheAmbulancier,
})


local dernierModele, ambulancier = nil, false
local posee = false
hook.Add("PreDrawPlayerHands", "kvn_mort_mains", function(mains, vm, ply)
	if not IsValid(ply) or not IsValid(mains) then return end
	local modele = ply:GetModel()
	if modele ~= dernierModele then
		dernierModele = modele
		ambulancier = C.Ambulanciers[string.lower(modele or "")] ~= nil
	end
	if ambulancier and mains:GetModel() == MAINS then
		render.MaterialOverrideByIndex(0, MANCHE)
		posee = true
	end
end)
hook.Add("PostDrawPlayerHands", "kvn_mort_mains", function()
	if posee then
		render.MaterialOverrideByIndex(0, nil)
		posee = false
	end
end)

