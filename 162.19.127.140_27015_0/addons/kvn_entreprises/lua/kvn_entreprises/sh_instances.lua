-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_instances.lua







KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Instances = E.Instances or {}
local I = E.Instances

I.NET = "kvn_ent_inst"
if SERVER then util.AddNetworkString(I.NET) end





I.OP = { ETAT = 1, FONDU = 2, ACCES = 3, INVITER = 4, RETIRER = 5, CHOIX = 6, ENTRER = 7, CASSE = 8 }



I.ORDRE = { "logistique", "btp", "auto", "hotel", "immo" }
I.NUM = {}
for i, t in ipairs(I.ORDRE) do I.NUM[t] = i end

local function cfg() return E.Config or {} end


function I.Type(t)
	local c = cfg().Instances
	return c and c[t] or nil
end




I.Temoins = I.Temoins or {}
function I.TemoinPresent(nom)
	if not SERVER or not isstring(nom) then return false end
	local v = I.Temoins[nom]
	if v ~= nil then return v end
	local V3 = KAVEN and KAVEN.V3
	local ids = V3 and isfunction(V3.Ids) and V3.Ids({ nom }) or {}
	if not I.EntitesPretes then return false end
	v = false
	for _, id in ipairs(ids) do
		local e = ents.GetMapCreatedEntity(id)
		if IsValid(e) and (not e.GetName or e:GetName() == nom) then v = true break end
	end
	I.Temoins[nom] = v
	return v
end






local GLOBAL_MODULE = "KvnEntModuleInterieurs"
function I.ModuleInterieurs()
	if not SERVER then return isfunction(GetGlobalBool) and GetGlobalBool(GLOBAL_MODULE, false) == true end
	local v = I.Temoins["\0module"]
	if v ~= nil then return v end
	local m = cfg().ModuleInterieurs
	if not (istable(m) and isstring(m.absente) and I.EntitesPretes and isfunction(ents.FindByName)) then return false end
	v = not (isfunction(E.CarteOk) and not E.CarteOk({ carte = m.carte or "entreprises" }))
	if v then

		local t = isstring(m.temoin) and ents.FindByName(m.temoin) or nil
		if istable(t) and IsValid(t[1]) then
			v = true
		else
			local l = ents.FindByName(m.absente)
			v = not (istable(l) and IsValid(l[1]))
		end
	end
	I.Temoins["\0module"] = v
	if isfunction(SetGlobalBool) then SetGlobalBool(GLOBAL_MODULE, v) end
	return v
end



function I.Actif(t)
	local d = I.Type(t)
	if not (d ~= nil and isfunction(E.LieuEnService) and E.LieuEnService(d) == true) then return false end
	if d.temoin ~= nil and not (istable(d.boite) and I.TemoinPresent(d.temoin)) then return false end
	return true
end


function I.PourDomaine(domaine)
	for _, t in ipairs(I.ORDRE) do
		local d = I.Type(t)
		if d and d.domaine == domaine and I.Actif(t) then return t end
	end
	return nil
end


function I.DansBoite(b, p)
	if not (b and p) then return false end
	local mn, mx = b[1], b[2]
	return p.x >= mn.x and p.x <= mx.x and p.y >= mn.y and p.y <= mx.y and p.z >= mn.z and p.z <= mx.z
end



function I.DistanceLimite(b, p)
	local mn, mx = b[1], b[2]
	return math.min(p.x - mn.x, mx.x - p.x, p.y - mn.y, mx.y - p.y)
end


function I.Scelle(d) return d and (d.scelle or d.boite) or nil end

