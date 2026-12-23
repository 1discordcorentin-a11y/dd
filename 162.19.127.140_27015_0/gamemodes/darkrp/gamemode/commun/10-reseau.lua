-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/10-reseau.lua



















KAVEN.Net = KAVEN.Net or {}

local N = KAVEN.Net

N.Messages = N.Messages or {}

N.CHAINE_MAX_DEFAUT = 64
N.DISTANCE_MAX_DEFAUT = 150
N.CADENCE_DEFAUT = 5
N.ENVOI_MAX = 32 * 1024


















function N.Declarer(nom, spec)
	if N.Messages[nom] then
		ErrorNoHalt("[KAVEN] message declare deux fois : " .. nom .. "\n")
		return
	end

	spec = spec or {}
	spec.cadence = spec.cadence or N.CADENCE_DEFAUT
	spec.champs = spec.champs or {}



	for i, champ in ipairs(spec.champs) do
		if not champ.nom then
			ErrorNoHalt(string.format(
				"[KAVEN] %s : le champ n%d n'a pas de nom.\n", nom, i))
			return
		end
		if champ.nom == "steamid" or champ.nom == "steamid64" then



			ErrorNoHalt(string.format(
				"[KAVEN] %s : un message ne transporte JAMAIS de SteamID. " ..
				"L'identite vient du joueur qui l'envoie.\n", nom))
			return
		end
	end

	N.Messages[nom] = { spec = spec, handler = nil }



	if SERVER then util.AddNetworkString(nom) end

	return spec
end

function N.Spec(nom)
	local m = N.Messages[nom]
	return m and m.spec or nil
end






function N.EcrireChamp(champ, valeur)
	local t = champ.type

	if t == "entier" or t == "reel" then




		net.WriteDouble(tonumber(valeur) or 0)

	elseif t == "booleen" then
		net.WriteBool(valeur and true or false)

	elseif t == "chaine" then
		local s = tostring(valeur or "")
		local max = champ.max or N.CHAINE_MAX_DEFAUT



		if #s > max then s = string.sub(s, 1, max) end
		net.WriteString(s)

	elseif t == "entite" or t == "joueur" then
		net.WriteEntity(valeur)

	else
		ErrorNoHalt("[KAVEN] type de champ inconnu a l'ecriture : " .. tostring(t) .. "\n")
		net.WriteDouble(0)
	end
end


function N.EcrireChamps(spec, donnees)
	donnees = donnees or {}
	for _, champ in ipairs(spec.champs) do
		N.EcrireChamp(champ, donnees[champ.nom])
	end
end

