-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/83-spectateur.lua

















KAVEN.Spectateur = KAVEN.Spectateur or {}
local S = KAVEN.Spectateur

local NOM = "fspectate"



local BITS_SANS_ENTITE = 1

function S.Envelopper(orig)
	return function(len, ply, ...)
		if not len or len > BITS_SANS_ENTITE then return orig(len, ply, ...) end


		local lire = net.ReadEntity
		net.ReadEntity = function() return NULL end
		local ok, err = pcall(orig, len, ply, ...)
		net.ReadEntity = lire
		if not ok then ErrorNoHalt("[KAVEN] spectateur : " .. tostring(err) .. "\n") end
	end
end

function S.Poser()
	local actuel = net.Receivers and net.Receivers[NOM]
	if not isfunction(actuel) then return false end
	if actuel == S.Enveloppe then return true end


	S.Origine = actuel
	S.Enveloppe = S.Envelopper(actuel)
	net.Receivers[NOM] = S.Enveloppe
	return true
end



S.Poser()
hook.Add("InitPostEntity", "kaven_spectateur", function() S.Poser() end)

