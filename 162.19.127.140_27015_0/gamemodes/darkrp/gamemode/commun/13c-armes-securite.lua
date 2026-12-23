-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/13c-armes-securite.lua















KAVEN.ArmesSecurite = KAVEN.ArmesSecurite or {}
local AS = KAVEN.ArmesSecurite


AS.Baissee = {
	ar2 = "passive", shotgun = "passive", smg = "passive", crossbow = "passive", rpg = "passive", physgun = "passive",
	pistol = "normal", revolver = "normal", duel = "normal",
}


function AS.Tenue(t)
	if not istable(t) then return nil end
	return AS.Baissee[t.HoldTypeHolstered or t.HoldTypeSprint or t.HoldType or ""] or AS.Baissee[t.HoldType or ""]
end

AS.ParClasse = AS.ParClasse or {}


function AS.TenueClasse(classe)
	local v = AS.ParClasse[classe]
	if v == nil then
		local t = weapons.Get(classe)
		v = istable(t) and t.ARC9 == true and AS.Tenue(t) or false
		AS.ParClasse[classe] = v
	end
	return v or nil
end


function AS.Poser()
	local n = 0
	AS.ParClasse = {}
	for _, t in ipairs(weapons.GetList()) do
		local classe = t.ClassName
		local tenue = classe and AS.TenueClasse(classe)
		local stocke = tenue and weapons.GetStored(classe)
		if stocke and stocke.HoldTypeHolstered ~= tenue then
			stocke.HoldTypeHolstered = tenue
			n = n + 1
		end
	end
	return n
end


function AS.PoserArme(w)
	if not (IsValid(w) and w.ARC9) then return end
	local tenue = AS.TenueClasse(w:GetClass())
	if not tenue or w.HoldTypeHolstered == tenue then return end
	w.HoldTypeHolstered = tenue
	if isfunction(w.InvalidateCache) then w:InvalidateCache() end
end

hook.Add("InitPostEntity", "kaven_armes_securite", function()
	AS.Poser()
	for _, w in ipairs(ents.GetAll()) do if w:IsWeapon() then AS.PoserArme(w) end end
end)
hook.Add("OnEntityCreated", "kaven_armes_securite", function(e)
	if not (IsValid(e) and e:IsWeapon()) then return end
	timer.Simple(0, function() AS.PoserArme(e) end)
end)


if CLIENT then
	hook.Add("ARC9_Hook_BlockTPIK", "kaven_armes_securite", function(arme)
		if IsValid(arme) and isfunction(arme.GetSafe) and arme:GetSafe() then return true end
	end)
end

