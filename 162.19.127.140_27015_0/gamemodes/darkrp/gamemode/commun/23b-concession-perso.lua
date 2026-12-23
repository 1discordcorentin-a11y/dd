-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/23b-concession-perso.lua


























KAVEN.ConcessionPerso = KAVEN.ConcessionPerso or {}
local C = KAVEN.ConcessionPerso




local function entier(x, max)
	return math.Clamp(math.floor(tonumber(x) or 0), 0, max)
end

local function couleur(c)
	if not istable(c) then return nil end
	return { r = entier(c.r, 255), g = entier(c.g, 255), b = entier(c.b, 255) }
end



function C.Demande(perso)
	perso = istable(perso) and perso or {}
	local pieces = {}
	if istable(perso.vehicleBodygroups) then
		for k, v in pairs(perso.vehicleBodygroups) do
			local id = tonumber(k)
			if id then pieces[entier(id, 255)] = entier(v, 255) end
		end
	end
	return {
		vehicleSkin = entier(perso.vehicleSkin, 255),
		vehicleNitro = entier(perso.vehicleNitro, 3),
		vehicleColor = couleur(perso.vehicleColor),
		vehicleUnderglow = couleur(perso.vehicleUnderglow),
		vehicleBodygroups = pieces,
	}
end



function C.Actuelle(options, perso, demande)
	options = istable(options) and options or {}
	perso = istable(perso) and perso or {}
	local pieces = {}
	if istable(perso.vehicleBodygroups) then
		for k, v in pairs(perso.vehicleBodygroups) do
			local id = tonumber(k)
			if id then pieces[id] = tonumber(v) end
		end
	end
	for id in pairs(demande.vehicleBodygroups) do
		if pieces[id] == nil then pieces[id] = 0 end
	end
	return {
		vehicleSkin = tonumber(perso.vehicleSkin) or tonumber(options.skin) or 0,
		vehicleNitro = tonumber(perso.vehicleNitro) or 0,
		vehicleColor = couleur(perso.vehicleColor) or couleur(options.defaultColor) or { r = 255, g = 255, b = 255 },
		vehicleUnderglow = couleur(perso.vehicleUnderglow),
		vehicleBodygroups = pieces,
	}
end


function C.Prix(origine, options, ancienne, nouvelle)
	local demande = C.Demande(nouvelle)
	return origine(options, C.Actuelle(options, ancienne, demande), demande)
end



function C.Poser()
	if not (istable(RCD) and isfunction(RCD.GetPriceCustomization)) then return false end
	if RCD.GetPriceCustomization == C.Enveloppe then return true end
	C.Origine = RCD.GetPriceCustomization
	C.Enveloppe = function(options, ancienne, nouvelle)
		return C.Prix(C.Origine, options, ancienne, nouvelle)
	end
	RCD.GetPriceCustomization = C.Enveloppe
	return true
end





function C.Detacher(panier)
	if not istable(panier) then return end
	if istable(panier.vehicleBodygroups) then panier.vehicleBodygroups = table.Copy(panier.vehicleBodygroups) end
	for _, cle in ipairs({ "vehicleColor", "vehicleUnderglow" }) do
		local c = panier[cle]
		if istable(c) then panier[cle] = Color(c.r or 255, c.g or 255, c.b or 255, c.a or 255) end
	end
end


function C.PrixAffiche()
	local T = istable(RCD) and RCD.ClientTable
	if not (istable(T) and T.customize and IsValid(RCDMainFrame)) then return end
	local choisie = T.vehicleSelected
	local achetee = istable(T.vehiclesBought) and T.vehiclesBought[T.vehicleId]
	if not (istable(choisie) and istable(achetee) and istable(RCD.customization)) then return end
	return RCD.GetPriceCustomization(choisie.options, achetee.customization or {}, RCD.customization)
end

if CLIENT then


	function C.PoserMenu()
		local cfg = istable(RCD) and istable(RCD.ParametersConfig) and RCD.ParametersConfig.customizationBodygroups
		local case = istable(cfg) and istable(cfg[1]) and cfg[1][1]
		if not (istable(case) and isfunction(case.func)) then return false end
		if case.func == C.MenuEnveloppe then return true end
		C.MenuOrigine = case.func
		C.MenuEnveloppe = function(...)
			local ok, err = pcall(C.MenuOrigine, ...)
			C.Detacher(RCD.customization)
			if not ok then error(err, 0) end
		end
		case.func = C.MenuEnveloppe
		return true
	end




	local prochain = 0
	hook.Add("Think", "kaven_concession_prix", function()
		if not (RCD and RCD.ClientTable and RCD.ClientTable.customize) then return end
		local maintenant = RealTime()
		if maintenant < prochain then return end
		prochain = maintenant + 0.1
		local prix = C.PrixAffiche()
		if prix then RCD.ClientTable.priceCustomization = prix end
	end)
end

local function poserTout()
	local ok = C.Poser()
	if CLIENT then ok = C.PoserMenu() and ok end
	return ok
end


if not poserTout() then
	hook.Add("InitPostEntity", "kaven_concession_perso", function()
		if not poserTout() then timer.Simple(5, poserTout) end
	end)
end

