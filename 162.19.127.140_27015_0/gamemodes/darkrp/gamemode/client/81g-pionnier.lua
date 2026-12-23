-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81g-pionnier.lua





local COULEUR = "#FFD166"

hook.Add("KvnTab_Titre", "kaven_pionnier", function(p)
	if not IsValid(p) or not p:GetNWBool("kvn_pionnier", false) then return end
	local T = KvnEntreprises and KvnEntreprises.TitresTab
	if T and T.Titre and T.Titre(p) then return end
	return "Pionnier", COULEUR
end)

