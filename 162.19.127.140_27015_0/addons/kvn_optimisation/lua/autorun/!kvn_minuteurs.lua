-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/!kvn_minuteurs.lua













if SERVER then
	AddCSLuaFile()
	return
end

KVN_MINUTEURS = KVN_MINUTEURS or {}
local VOULUS = { KavenCapital_Chargements = true, KvnUrssaf_Scelles = true }
local vrai = timer.Create
local enveloppe = function(nom, delai, reps, fn, ...)
	if VOULUS[nom] and isfunction(fn) then
		KVN_MINUTEURS[nom] = { delai = delai, reps = reps, fn = fn }
	end
	return vrai(nom, delai, reps, fn, ...)
end
timer.Create = enveloppe
hook.Add("InitPostEntity", "kvn_minuteurs", function()
	if timer.Create == enveloppe then timer.Create = vrai end
end)







function OnModelLoaded() end

