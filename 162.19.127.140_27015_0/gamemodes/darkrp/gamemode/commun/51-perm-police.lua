-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/51-perm-police.lua











local P = KAVEN.Perm




function P.ProtegerDetecteur()
	local W = weapons.GetStored("weaponchecker")
	if not (W and isfunction(W.Succeed)) or W.Succeed == P.DetecteurEnveloppe then return end
	P.DetecteurOrigine = W.Succeed
	P.DetecteurEnveloppe = function(self, ...)
		local proprio = IsValid(self) and self:GetOwner()
		local cible = IsValid(proprio) and proprio:GetEyeTrace().Entity
		local gc = GAMEMODE and GAMEMODE.Config
		local abri = {}
		if IsValid(cible) and cible:IsPlayer() and gc and istable(gc.noStripWeapons) then
			for _, arme in ipairs(cible:GetWeapons()) do
				local classe = arme:GetClass()
				if not gc.noStripWeapons[classe] and P.Possede(cible, classe) then
					gc.noStripWeapons[classe] = true
					abri[#abri + 1] = classe
				end
			end
		end
		local ok, err = pcall(P.DetecteurOrigine, self, ...)
		for _, classe in ipairs(abri) do gc.noStripWeapons[classe] = nil end
		if not ok then ErrorNoHalt(err .. "\n") end
	end
	W.Succeed = P.DetecteurEnveloppe

	for _, w in ipairs(ents.FindByClass("weaponchecker")) do
		if w.Succeed == P.DetecteurOrigine then w.Succeed = P.DetecteurEnveloppe end
	end
end

local function proteger()
	P.ProtegerDetecteur()
end
proteger()
hook.Add("InitPostEntity", "kaven_perm_police", function() timer.Simple(0, proteger) end)

