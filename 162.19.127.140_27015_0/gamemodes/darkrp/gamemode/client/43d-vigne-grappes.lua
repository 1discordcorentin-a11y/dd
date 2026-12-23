-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/43d-vigne-grappes.lua














local function reposer(cep)
	local grappes = cep.tCSFruits
	if not grappes then return end
	local plafond, echelle = cep:GetPos().z + 100, nil
	for _, g in pairs(grappes) do
		if IsValid(g) and g.iPosZ and g.iMaxZ then
			local p = g:GetPos()
			if p.z > plafond then
				echelle = echelle or math.Round((cep.GetGrowth and cep:GetGrowth() or 100) * .01, 2)
				g:SetPos(Vector(p.x, p.y, g.iPosZ - (g.iMaxZ - g.iMaxZ * echelle)))
			end
		end
	end
end

local function brancher()
	local stored = scripted_ents.GetStored("wms_tree")
	local ENT = stored and stored.t
	if not ENT or ENT.KavenGrappes or not isfunction(ENT.Think) then return end
	ENT.KavenGrappes = true
	local penser = ENT.Think
	ENT.Think = function(self, ...)
		local r = penser(self, ...)
		reposer(self)
		return r
	end
end

brancher()
hook.Add("InitPostEntity", "kaven_vigne_grappes", function() brancher() end)

local ceps, prochaineListe = {}, 0

hook.Add("PreDrawOpaqueRenderables", "kaven_vigne_grappes", function()
	local t = RealTime()
	if t >= prochaineListe then
		prochaineListe = t + 0.5
		ceps = ents.FindByClass("wms_tree")
	end
	for i = 1, #ceps do
		local cep = ceps[i]
		if IsValid(cep) and cep.tCSFruits then reposer(cep) end
	end
end)

