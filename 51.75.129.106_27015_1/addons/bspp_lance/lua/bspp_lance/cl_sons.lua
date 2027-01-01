-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_sons.lua
local FONDU = 0.15
local FONDU_ARRET = 0.5

function BsppLance.ReglerSon(porteur, cle, ent, reglage, volume, hauteur)
	local sons = porteur.sons or {}
	porteur.sons = sons

	local son = sons[cle]

	if volume <= 0.01 then
		if son then son:FadeOut(FONDU_ARRET) end
		sons[cle] = nil

		return
	end

	if not son then
		son = CreateSound(ent, reglage.fichier)
		son:SetSoundLevel(reglage.niveau)
		son:PlayEx(0.02, hauteur)
		sons[cle] = son
	end

	son:ChangeVolume(math.min(volume * reglage.volume, 1), FONDU)
	son:ChangePitch(math.Clamp(hauteur, 40, 200), FONDU)
end

function BsppLance.CouperSons(porteur)
	for cle, son in pairs(porteur.sons or {}) do
		son:FadeOut(FONDU_ARRET)
		porteur.sons[cle] = nil
	end
end

