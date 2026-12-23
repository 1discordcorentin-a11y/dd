-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_titres.lua










local E = KvnEntreprises
E.TitresTab = E.TitresTab or {}
local T = E.TitresTab

T.Palace = "Client du palace"


T.Couleurs = { palace = "#F5C34A", p_bronze = "#E3A46F", p_argent = "#DCE7EE", p_or = "#FFD36E", p_x = "#FFD36E", n1 = "#FFD166", niveau = "#7FE8DC" }
T.Effets = { p_x = "reflet" }


function T.Titre(p)
	if not IsValid(p) then return nil end
	if p:GetNWFloat("kvn_hot_sejour", 0) > CurTime() then return T.Palace, T.Couleurs.palace end
	local t = p:GetNWString("kvn_ent_titre", "")
	if t == "" then return nil end
	local g = p:GetNWString("kvn_ent_titre_g", "")
	return t, T.Couleurs[g] or T.Couleurs.niveau, T.Effets[g]
end

hook.Add("KvnTab_Titre", "KvnEnt_Titre", function(p)
	local t, c, e = T.Titre(p)
	if t then return t, c, e end
end)

