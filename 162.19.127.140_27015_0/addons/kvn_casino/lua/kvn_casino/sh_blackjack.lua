-- oink.industries
-- lua source: addons/kvn_casino/lua/kvn_casino/sh_blackjack.lua











local VALEURS = { t = 10, j = 10, q = 10, k = 10 }


function KvnCasino.TotalMain(_, cartes)
	local total, as = 0, false
	for _, carte in pairs(cartes or {}) do
		local v = isstring(carte) and string.sub(carte, 2, 2) or ""
		if v == "a" then
			as = true
			total = total + 1
		else
			total = total + (VALEURS[v] or tonumber(v) or 0)
		end
	end
	if as and total + 10 <= 21 then total = total + 10 end
	return total
end

function KvnCasino.BrancherTotal()
	local cartes = PerfectCasino and PerfectCasino.Cards
	if not cartes or cartes.GetHandValue == KvnCasino.TotalMain then return end
	if isfunction(cartes.GetHandValue) then KvnCasino.TotalOrigine = KvnCasino.TotalOrigine or cartes.GetHandValue end
	cartes.GetHandValue = KvnCasino.TotalMain
end

KvnCasino.BrancherTotal()
hook.Add("Initialize", "KvnCasino_Total", function() KvnCasino.BrancherTotal() end)
hook.Add("InitPostEntity", "KvnCasino_Total", function() KvnCasino.BrancherTotal() end)

