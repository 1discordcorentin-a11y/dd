-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/10-reseau.lua














local N = KAVEN.Net
local C = KAVEN.Charte




local dernierEnvoi = {}




function N.Envoyer(nom, donnees)
	local spec = N.Spec(nom)
	if not spec then
		ErrorNoHalt(string.format(
			"[KAVEN] %s n'est pas declare. Ajoute-le dans commun/ avec " ..
			"KAVEN.Net.Declarer.\n", nom))
		return false
	end



	local minimum = 1 / spec.cadence
	local maintenant = SysTime()
	if dernierEnvoi[nom] and (maintenant - dernierEnvoi[nom]) < minimum then
		return false
	end
	dernierEnvoi[nom] = maintenant

	net.Start(nom)
	N.EcrireChamps(spec, donnees)
	net.SendToServer()
	return true
end





function N.Recevoir(nom, handler)
	local spec = N.Spec(nom)
	if not spec then
		ErrorNoHalt("[KAVEN] reception d'un message non declare : " .. nom .. "\n")
		return
	end

	net.Receive(nom, function()
		local donnees = {}
		for _, champ in ipairs(spec.champs) do
			local t = champ.type
			if t == "entier" or t == "reel" then donnees[champ.nom] = net.ReadDouble()
			elseif t == "booleen" then donnees[champ.nom] = net.ReadBool()
			elseif t == "chaine" then donnees[champ.nom] = net.ReadString()
			elseif t == "entite" or t == "joueur" then donnees[champ.nom] = net.ReadEntity()
			end
		end




		local ok, err = pcall(handler, donnees)
		if not ok then
			ErrorNoHalt("[KAVEN] " .. nom .. " : " .. tostring(err) .. "\n")
		end
	end)
end



function N.RecevoirBrut(nom, handler)
	net.Receive(nom, function(longueur)
		local ok, err = pcall(handler, longueur)
		if not ok then ErrorNoHalt("[KAVEN] " .. nom .. " : " .. tostring(err) .. "\n") end
	end)
end

MsgC(C.Turquoise, "[KAVEN] reseau cote joueur pret.\n")

