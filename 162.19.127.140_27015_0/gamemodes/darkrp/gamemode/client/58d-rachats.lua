-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/58d-rachats.lua








KAVEN.Rachats = KAVEN.Rachats or {}
local R = KAVEN.Rachats
local K = KAVEN.Credits
local N = KAVEN.Net

R.Moi = R.Moi or {}
R.SeuilF4 = 2


N.Recevoir("kvn.rachats.etat", function(d)
	local t = util.JSONToTable(d.json or "", false, true)
	if istable(t) then R.Moi = t end
end)

local derniere = 0


local function plusRachete()
	local V, meilleur, n = KAVEN.VIP, nil, R.SeuilF4 - 1
	for module, r in pairs(R.Moi) do
		if (r.n or 0) > n and not (V and V.A and V.A(LocalPlayer(), module)) then meilleur, n = module, r.n end
	end
	return meilleur
end


function R.LigneF4(kind, item)
	if not istable(item) then return nil end
	local module
	if kind == "gun" then module = K.ModuleDeLarme(item.entity)
	elseif kind == "entity" then module = K.ModuleDuGilet(item.kvnArmure) end
	local r = module and R.Moi[module]
	if not (r and (r.n or 0) >= R.SeuilF4) then return nil end
	local V = KAVEN.VIP
	if V and V.A and V.A(LocalPlayer(), module) then return nil end

	local B = KAVEN.Boutique
	if B and B.Retenir and RealTime() - derniere > 1 and module == plusRachete() then
		derniere = RealTime()
		B.Retenir({ module }, "rachat_f4:" .. module)
	end
	local prix = K.PrixObjet and K.PrixObjet(module)
	return string.format("Racheté %d fois cette semaine : %s.%s", r.n, K.Dollars(r.d), prix and (" Pour toujours : " .. K.Texte(prix) .. " (F7).") or "")
end

