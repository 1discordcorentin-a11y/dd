-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/46b-skins-capot.lua
























local CAPOTS = { arc9_go_ak47 = "topcover" }


hook.Add("ARC9_Hook_ModifyBodygroups", "kaven_skins_capot", function(arme, d)
	local groupe = IsValid(arme) and CAPOTS[arme:GetClass()]
	if not groupe or not istable(d) or not IsValid(d.model) then return end
	local el = d.elements
	if not (istable(el) and el.skins) then return end
	local i = d.model:FindBodygroupByName(groupe)
	if i and i >= 0 and d.model:GetBodygroup(i) ~= 0 then d.model:SetBodygroup(i, 0) end
end)

