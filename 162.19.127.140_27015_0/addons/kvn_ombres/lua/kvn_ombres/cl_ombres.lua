-- oink.industries
-- lua source: addons/kvn_ombres/lua/kvn_ombres/cl_ombres.lua





















local O = KvnOmbres
local C = O.Config

local SuppressEngineLighting = render.SuppressEngineLighting
local ResetModelLighting = render.ResetModelLighting
local SetLocalModelLights = render.SetLocalModelLights

local niveau = O.NiveauBorne(C.Niveau) / 100

local dessin

dessin = function(self, flags)


	if self.KvnOmbreDessin ~= dessin then
		if self.RenderOverride == dessin then self.RenderOverride = nil end
		self:DrawModel(flags)
		return
	end
	SuppressEngineLighting(true)
	ResetModelLighting(niveau, niveau, niveau)
	SetLocalModelLights()
	self:DrawModel(flags)
	SuppressEngineLighting(false)
end

local function appliquer(ent, actif)
	if actif then
		local ancien = ent.KvnOmbreDessin
		ent.KvnOmbreDessin = dessin



		local ro = ent.RenderOverride
		if ro == nil or (ancien ~= nil and ro == ancien) then ent.RenderOverride = dessin end
	elseif ent.KvnOmbreDessin then
		if ent.RenderOverride == ent.KvnOmbreDessin then ent.RenderOverride = nil end
		ent.KvnOmbreDessin = nil
	end
end

local function revoir(ent)
	if IsValid(ent) and C.Classes[ent:GetClass()] then
		appliquer(ent, ent:GetNW2Bool(C.Variable, false))
	end
end


hook.Add("EntityNetworkedVarChanged", "kvn_ombres", function(ent, nom, _, nouveau)
	if nom ~= C.Variable then return end
	if IsValid(ent) and C.Classes[ent:GetClass()] then appliquer(ent, nouveau == true) end
end)


local recents, nbRecents = {}, 0
hook.Add("NetworkEntityCreated", "kvn_ombres", function(ent)
	if nbRecents < 4096 and IsValid(ent) and C.Classes[ent:GetClass()] then
		nbRecents = nbRecents + 1
		recents[nbRecents] = ent
	end
end)

local TRANCHE = 250
local liste, curseur = {}, 1

timer.Create("kvn_ombres", 0.5, 0, function()
	niveau = O.NiveauBorne(GetGlobal2Int(C.Global, C.Niveau)) / 100

	for i = 1, nbRecents do
		revoir(recents[i])
		recents[i] = nil
	end
	nbRecents = 0


	if curseur > #liste then
		liste, curseur = ents.FindByClass("prop_physics*"), 1
	end
	local fin = math.min(curseur + TRANCHE - 1, #liste)
	for i = curseur, fin do revoir(liste[i]) end
	curseur = fin + 1
end)

