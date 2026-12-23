-- oink.industries
-- lua source: addons/kvn_pnj/lua/kvn_pnj/sh_pnj.lua



local C = KvnPnj.Config


function KvnPnj.Prix(n)
	local s = tostring(math.floor(math.abs(tonumber(n) or 0)))
	local groupes = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	groupes = string.Trim(groupes)
	return ((tonumber(n) or 0) < 0 and "-" or "") .. groupes .. " $"
end



function KvnPnj.NombreMedecins(sauf)
	if KvnMort and isfunction(KvnMort.NombreMedecins) then return KvnMort.NombreMedecins(sauf) end
	local n = 0
	for _, p in ipairs(player.GetAll()) do
		if p ~= sauf and p.getJobTable then
			local job = p:getJobTable()
			if istable(job) and job.medic == true then n = n + 1 end
		end
	end
	return n
end


function KvnPnj.Vendeurs()
	if not isnumber(TEAM_GUN) then return 0, nil end
	local n, premier = 0, nil
	for _, p in ipairs(player.GetAll()) do
		if p:Team() == TEAM_GUN then
			n = n + 1
			premier = premier or p
		end
	end
	return n, premier
end



function KvnPnj.Entrave(ply)
	if not IsValid(ply) then return true end
	if KvnPolice and KvnPolice.EstMenotte and KvnPolice.EstMenotte(ply) then return true end
	if ply.IsHandcuffed and ply:IsHandcuffed() then return true end
	return ply.isArrested ~= nil and ply:isArrested() == true
end

function KvnPnj.Argent(ply)
	return IsValid(ply) and tonumber(ply:getDarkRPVar("money")) or 0
end







local catalogue, parClasse

local function article(fam, genre, classe, nom, base, modele)
	return {
		classe = classe,
		nom = nom,
		genre = genre,
		categorie = fam.f.categorie,
		famille = fam.f.singulier,
		titre = fam.f.titre,
		colonne = fam.f.colonne,
		rang = fam.rang,
		modele = isstring(modele) and modele or nil,
		note = C.Notes and C.Notes[genre] or nil,
		prixVendeur = base,
		prix = math.floor(base * C.Majoration + 0.5),
	}
end

function KvnPnj.Catalogue()
	if catalogue then return catalogue, parClasse end
	local familles = {}
	for rang, f in ipairs(C.Familles) do familles[f.categorie] = { rang = rang, f = f } end
	local liste, vus = {}, {}
	for _, s in ipairs(CustomShipments or {}) do
		local fam = istable(s) and familles[s.category]



		if fam and istable(s.allowed) and #s.allowed > 0 and not (TEAM_GUN and table.HasValue(s.allowed, TEAM_GUN)) then fam = nil end
		local genre = fam and (fam.f.armes or (not fam.f.objets and "arme") or nil)
		local base = genre and (tonumber(s.pricesep) or tonumber(s.price))
		if base and base > 0 and isstring(s.entity) and isstring(s.name) and not vus[s.entity] and weapons.GetStored(s.entity) then
			vus[s.entity] = true
			liste[#liste + 1] = article(fam, genre, s.entity, s.name, base, s.model)
		end
	end

	for _, e in ipairs(DarkRPEntities or {}) do
		local fam = istable(e) and familles[e.category]
		local genre = fam and fam.f.objets
		local base = genre and tonumber(e.price)
		if base and base > 0 and isstring(e.ent) and isstring(e.name) and not vus[e.ent] and scripted_ents.GetStored(e.ent) then
			vus[e.ent] = true
			local a = article(fam, genre, e.ent, e.name, base, e.model)
			a.armure = tonumber(e.kvnArmure)
			a.item = e
			liste[#liste + 1] = a
		end
	end
	table.sort(liste, function(a, b)
		if a.rang ~= b.rang then return a.rang < b.rang end
		if a.prix ~= b.prix then return a.prix < b.prix end
		return a.nom < b.nom
	end)
	local index = {}
	for _, a in ipairs(liste) do index[a.classe] = a end
	if #liste > 0 then catalogue, parClasse = liste, index end
	return liste, index
end


hook.Add("loadCustomDarkRPItems", "kvn_pnj", function() catalogue, parClasse = nil, nil end)
hook.Add("OnReloaded", "kvn_pnj", function() catalogue, parClasse = nil, nil end)

