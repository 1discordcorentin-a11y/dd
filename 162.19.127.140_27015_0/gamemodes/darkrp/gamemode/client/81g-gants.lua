-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81g-gants.lua

















local G = KAVEN.Gants
local DIST = 2500 * 2500


CreateMaterial("kvn_gants_rien", "VertexLitGeneric", {
	["$basetexture"] = "color/white", ["$no_draw"] = "1", ["$translucent"] = "1", ["$alpha"] = "0",
})
local RIEN = "!kvn_gants_rien"






function G.RemettreSousMatieres(ent, anciens)
	if not IsValid(ent) then return end
	local t = {}
	for i = 0, #(ent:GetMaterials() or {}) - 1 do
		local a = anciens[i]
		if a == nil then a = ent:GetSubMaterial(i) end
		t[i] = a or ""
	end
	ent:SetSubMaterial()
	for i, a in pairs(t) do if a ~= "" then ent:SetSubMaterial(i, a) end end
end

local function boxe(ply)
	return KvnCosm and KvnCosm.GantsBoxeAuxMains and KvnCosm.GantsBoxeAuxMains(ply) or false
end






local refs, liens = {}, {}
local function references(g)
	local m = g:GetModel()
	if refs[m] then return refs[m] end
	g:SetupBones()
	local r = { parent = {}, loc = {} }
	for i = 0, g:GetBoneCount() - 1 do
		local pi = g:GetBoneParent(i)
		r.parent[i] = pi
		local mi, mp = g:GetBoneMatrix(i), pi >= 0 and g:GetBoneMatrix(pi)
		if pi >= 0 then
			if not (mi and mp) then return nil end
			r.loc[i] = mp:GetInverseTR() * mi
		end
	end
	refs[m] = r
	return r
end












local SD_MARABUNTA = {
	R = { a = { Finger0 = 2.8, Finger01 = 11.8, Finger02 = 1.3, Finger1 = 10.8, Finger11 = -36.0, Finger12 = -17.3, Finger2 = 4.7, Finger21 = -36.0, Finger22 = -17.3, Finger3 = 4.9, Finger31 = -36.0, Finger32 = -17.3, Finger4 = -11.2, Finger41 = -36.0, Finger42 = -17.3 },
		d = Vector(0.01, 0.31, -0.03), e = 1.000 },
	L = { a = { Finger0 = -3.1, Finger01 = 18.0, Finger02 = 8.4, Finger1 = 13.3, Finger11 = -23.0, Finger12 = -21.3, Finger2 = 6.5, Finger21 = -23.0, Finger22 = -21.3, Finger3 = 4.8, Finger31 = -23.0, Finger32 = -21.3, Finger4 = -13.8, Finger41 = -23.0, Finger42 = -21.3 },
		d = Vector(-0.02, 0.30, -0.02), e = 1.001 },
}
local SD_MARABUNTA_2 = {
	R = { a = { Finger0 = 2.6, Finger01 = 14.6, Finger02 = 5.3, Finger1 = 13.1, Finger11 = -38.8, Finger12 = -16.7, Finger2 = 7.2, Finger21 = -38.8, Finger22 = -16.7, Finger3 = 8.8, Finger31 = -38.8, Finger32 = -16.7, Finger4 = -5.5, Finger41 = -38.8, Finger42 = -16.7 },
		d = Vector(0.01, 0.22, -0.08), e = 1.000 },
	L = { a = { Finger0 = 0.1, Finger01 = 19.9, Finger02 = 2.1, Finger1 = 8.4, Finger11 = -15.4, Finger12 = -21.7, Finger2 = 1.4, Finger21 = -15.4, Finger22 = -21.7, Finger3 = 2.2, Finger31 = -15.4, Finger32 = -21.7, Finger4 = -17.4, Finger41 = -15.4, Finger42 = -21.7 },
		d = Vector(-0.02, 0.15, 0.15), e = 1.000 },
}
local SD_MARABUNTA_3 = {
	R = { a = { Finger0 = 6.6, Finger01 = 2.2, Finger02 = 3.8, Finger1 = 12.6, Finger11 = -23.2, Finger12 = -11.1, Finger2 = 12.3, Finger21 = -23.2, Finger22 = -11.1, Finger3 = 3.6, Finger31 = -23.2, Finger32 = -11.1, Finger4 = -7.5, Finger41 = -23.2, Finger42 = -11.1 },
		d = Vector(-0.00, -0.14, -0.00), e = 1.001 },
	L = { a = { Finger0 = 0.2, Finger01 = 15.6, Finger02 = -3.8, Finger1 = 8.0, Finger11 = -8.1, Finger12 = -19.0, Finger2 = 10.6, Finger21 = -8.1, Finger22 = -19.0, Finger3 = 3.5, Finger31 = -8.1, Finger32 = -19.0, Finger4 = -13.5, Finger41 = -8.1, Finger42 = -19.0 },
		d = Vector(-0.01, -0.14, -0.00), e = 1.006 },
}
local SD_MARABUNTA_CHEF = {
	R = { a = { Finger0 = 4.7, Finger01 = 8.7, Finger02 = 1.2, Finger1 = 10.0, Finger11 = -29.9, Finger12 = -1.1, Finger2 = 0.3, Finger21 = -29.9, Finger22 = -1.1, Finger3 = -7.9, Finger31 = -29.9, Finger32 = -1.1, Finger4 = -20.2, Finger41 = -29.9, Finger42 = -1.1 },
		d = Vector(-0.01, -0.03, -0.01), e = 1.010 },
	L = { a = { Finger0 = -1.5, Finger01 = 15.7, Finger02 = 3.1, Finger1 = 3.5, Finger11 = -24.6, Finger12 = -22.4, Finger2 = -12.1, Finger21 = -24.6, Finger22 = -22.4, Finger3 = -1.3, Finger31 = -24.6, Finger32 = -22.4, Finger4 = -39.0, Finger41 = -24.6, Finger42 = -22.4 },
		d = Vector(-0.03, -0.00, 0.01), e = 1.003 },
}
local SD_DEPANNEUR = {
	R = { a = { Finger0 = -2.4, Finger01 = 0.9, Finger02 = 53.4, Finger1 = 23.3, Finger11 = 0.6, Finger12 = 8.1, Finger2 = 9.4, Finger21 = 0.6, Finger22 = 8.1, Finger3 = 15.4, Finger31 = 0.6, Finger32 = 8.1, Finger4 = 15.1, Finger41 = 0.6, Finger42 = 8.1 },
		d = Vector(0.35, 0.15, -0.15), e = 1.099 },
	L = { a = { Finger0 = -20.6, Finger01 = 16.9, Finger02 = 23.5, Finger1 = -9.9, Finger11 = 56.9, Finger12 = -3.7, Finger2 = -34.2, Finger21 = 56.9, Finger22 = -3.7, Finger3 = -22.6, Finger31 = 56.9, Finger32 = -3.7, Finger4 = -43.6, Finger41 = 56.9, Finger42 = -3.7 },
		d = Vector(0.01, 0.13, -0.15), e = 1.105 },
}
G.SansDoigts = {
	["models/sentry/gtav/salvagang/salgoon1pm.mdl"] = SD_MARABUNTA,
	["models/sentry/gtav/salvagang/salgoon2pm.mdl"] = SD_MARABUNTA_2,
	["models/sentry/gtav/salvagang/salgoon3pm.mdl"] = SD_MARABUNTA_3,
	["models/sentry/gtav/salvagang/salbosspm.mdl"] = SD_MARABUNTA_CHEF,
	["models/player/mechanic.mdl"] = SD_DEPANNEUR,
}
G.SansDoigtsDefaut = SD_MARABUNTA

local function matriceFlexion(deg)
	local r = math.rad(deg)
	local c, s = math.cos(r), math.sin(r)
	return Matrix({ { c, -s, 0, 0 }, { s, c, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } })
end


local function plier(g, cible, l)
	if cible:LookupBone("ValveBiped.Bip01_R_Finger1") or cible:LookupBone("ValveBiped.Bip01_L_Finger1") then return end
	local reg = G.SansDoigts[string.lower(cible:GetModel() or "")] or G.SansDoigtsDefaut
	local r = g.KvnRefs
	if not (reg and r) then return end
	l.plie, l.recale = {}, {}
	for i = 0, g:GetBoneCount() - 1 do
		local cote, nomOs = string.match(g:GetBoneName(i), "^ValveBiped%.Bip01_([RL])_(.+)$")
		local rc = cote and reg[cote]
		if rc and nomOs == "Hand" and l[i] then
			local e, d = rc.e or 1, rc.d or Vector(0, 0, 0)
			l.recale[i] = Matrix({ { e, 0, 0, d.x }, { 0, e, 0, d.y }, { 0, 0, e, d.z }, { 0, 0, 0, 1 } })
		elseif rc and rc.a and rc.a[nomOs] and not l[i] and r.loc[i] then
			l.plie[i] = r.loc[i] * matriceFlexion(rc.a[nomOs])
		end
	end
end










G.MoufleEchelle = 1.12
local function moufle(g, cible, l)
	local r = g.KvnRefs
	if not r then return end

	local W = {}
	local function monde(i)
		local m = W[i]
		if m then return m end
		local pi = r.parent[i]
		if pi and pi >= 0 and r.loc[i] then m = monde(pi) * r.loc[i] else m = Matrix() end
		W[i] = m
		return m
	end
	for _, cote in ipairs({ "R", "L" }) do
		local pre = "ValveBiped.Bip01_" .. cote .. "_"
		if cible:LookupBone(pre .. "Finger2") and not cible:LookupBone(pre .. "Finger3") and not cible:LookupBone(pre .. "Finger4") then
			local e = G.MoufleEchelle or 1
			local S = Matrix({ { e, 0, 0, 0 }, { 0, e, 0, 0 }, { 0, 0, e, 0 }, { 0, 0, 0, 1 } })
			l.recale = l.recale or {}
			for i = 0, g:GetBoneCount() - 1 do
				local nom = g:GetBoneName(i)
				local nomOs = string.StartWith(nom, pre) and string.sub(nom, #pre + 1) or ""
				if l[i] and (nomOs == "Hand" or string.StartWith(nomOs, "Finger")) then
					l.recale[i] = S
				elseif not l[i] and string.match(nomOs, "^Finger[34]%d?$") then
					local nv = pre .. "Finger2" .. string.sub(nomOs, 8)
					local b, gi = cible:LookupBone(nv), g:LookupBone(nv)
					if b and gi then
						l[i] = b
						l.recale[i] = S * monde(gi):GetInverseTR() * monde(i)
					end
				end
			end
		end
	end
end

local function lien(g, cible)
	local cle = g:GetModel() .. "|" .. tostring(cible:GetModel())
	local l = liens[cle]
	if l then return l end
	l = {}
	for i = 0, g:GetBoneCount() - 1 do l[i] = cible:LookupBone(g:GetBoneName(i)) or false end
	moufle(g, cible, l)
	plier(g, cible, l)
	liens[cle] = l
	return l
end


local function echelleUn(m)
	local f, d, h = m:GetForward(), m:GetRight(), m:GetUp()
	if f:LengthSqr() > 0.98 and f:LengthSqr() < 1.02 and h:LengthSqr() > 0.98 and h:LengthSqr() < 1.02 then return m end
	if f:LengthSqr() < 1e-8 or d:LengthSqr() < 1e-8 or h:LengthSqr() < 1e-8 then return m end
	local c = Matrix()
	c:Set(m)
	m = c
	f:Normalize() d:Normalize() h:Normalize()
	m:SetForward(f) m:SetRight(d) m:SetUp(h)
	return m
end
local function suivre(ent, n)
	local cible, r = ent.KvnCible, ent.KvnRefs
	if not (IsValid(cible) and r) then return end
	local l, fin = lien(ent, cible), {}
	local plie, recale = l.plie, l.recale
	for i = 0, n - 1 do
		local m = l[i] and cible:GetBoneMatrix(l[i])
		if m then
			m = echelleUn(m)
			if recale and recale[i] then m = m * recale[i] end
		end
		if not m then
			local pi = r.parent[i]
			local loc = plie and plie[i] or r.loc[i]
			if pi and pi >= 0 and fin[pi] and loc then m = fin[pi] * loc end
		end
		if m then
			fin[i] = m
			if ent:BoneHasFlag(i, BONE_USED_BY_ANYTHING) then ent:SetBoneMatrix(i, m) end
		end
	end
end


local function creer(id)
	local v = G.Var[id]
	if not v then return nil end
	local g = ClientsideModel(v.modele, RENDERGROUP_OPAQUE)
	if not IsValid(g) then return nil end
	g:SetNoDraw(true)
	g:SetSkin(v.peau or 0)
	g:SetRenderBounds(Vector(-120, -120, -120), Vector(120, 120, 120))
	g.KvnRefs = references(g)
	g:AddCallback("BuildBonePositions", suivre)
	g.KvnGant = id
	return g
end



local function habiller(g, cible, lumiere)
	g.KvnRefs = g.KvnRefs or references(g)
	g.KvnCible = cible
	g:SetPos(lumiere or cible:GetPos())
end


G.Creer, G.Habiller = creer, habiller


local mains = {}
local function indicesMain(ent)
	local m = ent:GetModel()
	if not m then return {} end
	local t = mains[m]
	if t then return t end
	t = {}
	for i, nom in ipairs(ent:GetMaterials()) do


		local f = string.lower(string.GetFileFromFilename(nom))




		if (string.find(f, "hand", 1, true) or string.find(f, "glove", 1, true)) and not string.find(f, "sleeve", 1, true)
			and not string.StartWith(f, "c_arms_citizen_hands") and i - 1 <= 31 then
			t[#t + 1] = i - 1
		end
	end
	mains[m] = t
	return t
end









local OS_MAIN = {}
for _, c in ipairs({ "L", "R" }) do
	OS_MAIN[#OS_MAIN + 1] = "ValveBiped.Bip01_" .. c .. "_Hand"
	for k = 0, 4 do
		for _, s in ipairs({ "", "1", "2" }) do OS_MAIN[#OS_MAIN + 1] = "ValveBiped.Bip01_" .. c .. "_Finger" .. k .. s end
	end
end
local PETIT, UN = Vector(0.02, 0.02, 0.02), Vector(1, 1, 1)
function G.ReduireMain(ent, oui)
	if not IsValid(ent) then return end
	local m = ent:GetModel()
	if ent.KvnMainReduite and ent.KvnMainReduite ~= m then


		for i = 0, ent:GetBoneCount() - 1 do
			if ent:GetManipulateBoneScale(i) == PETIT and ent:BoneHasFlag(i, BONE_USED_BY_ANYTHING) then ent:ManipulateBoneScale(i, UN) end
		end
		ent.KvnMainReduite = nil
	end
	if (ent.KvnMainReduite ~= nil) == oui then
		if not oui or FrameNumber() % 10 ~= 0 then return end
	end
	for _, nom in ipairs(OS_MAIN) do
		local b = ent:LookupBone(nom)

		if b and ent:BoneHasFlag(b, BONE_USED_BY_ANYTHING) then
			local v = oui and PETIT or UN
			if ent:GetManipulateBoneScale(b) ~= v then ent:ManipulateBoneScale(b, v) end
		end
	end
	ent.KvnMainReduite = oui and m or nil
end







local vue = { idx = {} }
local function rendreVue()
	if IsValid(vue.ent) then
		local meme = vue.ent:GetModel() == vue.modele


		local anciens = {}
		for i, ancien in pairs(vue.idx) do
			local a = vue.ent:GetSubMaterial(i)
			if a == RIEN or a == "" then anciens[i] = meme and ancien or "" end
		end
		G.RemettreSousMatieres(vue.ent, anciens)
	end
	vue = { idx = {} }
end
local function effacerVue(h)
	if vue.ent == h and vue.modele == h:GetModel() then
		for i in pairs(vue.idx) do if h:GetSubMaterial(i) ~= RIEN then h:SetSubMaterial(i, RIEN) end end
		return
	end
	rendreVue()
	vue = { ent = h, modele = h:GetModel(), idx = {} }
	for _, i in ipairs(indicesMain(h)) do
		local ancien = h:GetSubMaterial(i)

		vue.idx[i] = (ancien == RIEN or ancien == "!kvn_bras_rien") and "" or ancien
		h:SetSubMaterial(i, RIEN)
	end
end



local reduite
local function rendreMain()
	if IsValid(reduite) then G.ReduireMain(reduite, false) end
	reduite = nil
end
function G.DessinerVue(h, ply)
	local id = G.Porte(ply)
	if not id or boxe(ply) then
		if vue.ent then rendreVue() end
		if reduite then rendreMain() end
		if IsValid(G.vue) and not id then G.vue:Remove() G.vue = nil end
		return
	end
	effacerVue(h)
	if reduite ~= h then rendreMain() end
	G.ReduireMain(h, true)
	reduite = h
	local g = G.vue
	if not IsValid(g) or g.KvnGant ~= id then
		if IsValid(g) then g:Remove() end
		g = creer(id)
		G.vue = g
		if not g then return end
	end
	habiller(g, h, EyePos())


	render.SetLightingOrigin(EyePos())
	g:DrawModel()
end








hook.Add("PreDrawViewModel", "KvnGants_MainsNues", function(vm, ply, arme)
	if not (reduite or vue.ent) then return end
	if not (IsValid(arme) and arme:IsScripted() and not arme.UseHands) then return end
	rendreMain()
	if vue.ent then rendreVue() end
end)





G.Corps = G.Corps or {}
local efface = {}
local function visible(ply)
	return G.Porte(ply) and not boxe(ply) and ply:GetPos():DistToSqr(EyePos()) < DIST
end







local MAINS_VIDES = { kvn_mains = true, keys = true, weapon_fists = true, surrender = true }
local function mainsVides(ply)
	local w = ply:GetActiveWeapon()
	return not IsValid(w) or MAINS_VIDES[w:GetClass()] == true
end
local osCorps = {}
local function reduireCorps(ent, n)
	if not ent.KvnGantsMainReduite then return end
	local m = ent:GetModel()
	if not m then return end
	local l = osCorps[m]
	if not l then
		l = {}
		for _, nom in ipairs(OS_MAIN) do
			local b = ent:LookupBone(nom)
			if b then l[#l + 1] = b end
		end

		if #l > 0 then osCorps[m] = l end
	end
	for _, b in ipairs(l) do
		if b < n then
			local mat = ent:GetBoneMatrix(b)
			if mat then
				mat:Scale(PETIT)
				ent:SetBoneMatrix(b, mat)
			end
		end
	end
end

hook.Add("PrePlayerDraw", "KvnGants", function(ply)
	local vu = visible(ply)
	ply.KvnGantsMainReduite = vu and mainsVides(ply) or nil
	if not vu then return end
	if not ply.KvnGantsRappel then ply.KvnGantsRappel = ply:AddCallback("BuildBonePositions", reduireCorps) end
	local t = {}
	for _, i in ipairs(indicesMain(ply)) do
		t[i] = ply:GetSubMaterial(i)
		ply:SetSubMaterial(i, RIEN)
	end
	efface[ply] = t
end)
hook.Add("PostPlayerDraw", "KvnGants", function(ply)
	local t = efface[ply]
	if t then
		G.RemettreSousMatieres(ply, t)
		efface[ply] = nil
	end
	if not visible(ply) then return end
	local id = G.Porte(ply)
	local g = G.Corps[ply]
	if not IsValid(g) or g.KvnGant ~= id then
		if IsValid(g) then g:Remove() end
		g = creer(id)
		G.Corps[ply] = g
		if not g then return end
	end
	habiller(g, ply, ply:WorldSpaceCenter())

	render.SetLightingOrigin(ply:WorldSpaceCenter())
	g:DrawModel()
end)


hook.Add("CreateClientsideRagdoll", "KvnGants", function(ent, rag)
	if not (IsValid(ent) and ent:IsPlayer() and IsValid(rag)) then return end
	if boxe(ent) or (KvnCosm and KvnCosm.Porte and KvnCosm.Porte(ent, "gants_boxe")) then return end
	local id = G.Porte(ent)
	if not id then return end
	local g = creer(id)
	if not g then return end
	g:SetNoDraw(false)
	habiller(g, rag)
	g:SetParent(rag)


	rag:CallOnRemove("kvn_gants", function() if IsValid(g) then g:Remove() end end)
end)


timer.Create("KvnGants_Menage", 5, 0, function()
	for ply, g in pairs(G.Corps) do
		if not IsValid(ply) or not G.Porte(ply) then
			if IsValid(g) then g:Remove() end
			G.Corps[ply] = nil
		end
	end
	if not G.Porte(LocalPlayer()) then
		if IsValid(G.vue) then G.vue:Remove() G.vue = nil end
		if vue.ent then rendreVue() end
		if reduite then rendreMain() end
	end
end)

