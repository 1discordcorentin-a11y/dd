-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/16-bras-modele.lua

















KAVEN = KAVEN or {}
KAVEN.Bras = KAVEN.Bras or {}
local B = KAVEN.Bras



local cv = CreateClientConVar("kvn_bras_modele", "0", true, false, "Bras de la vue tires du modele du joueur : 1 oui, 0 les mains de repli.", 0, 1)


local REPLI = {
	["models/weapons/c_arms_dod.mdl"] = true,
	["models/weapons/c_arms_citizen.mdl"] = true,
	["models/weapons/c_arms_refugee.mdl"] = true,
}

local OS_REQUIS = { "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Finger1", "ValveBiped.Bip01_L_Finger1",
	"ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_UpperArm" }
local RACINES = { ["ValveBiped.Bip01_R_UpperArm"] = true, ["ValveBiped.Bip01_L_UpperArm"] = true }
local DOIGTS = { "ValveBiped.Bip01_R_Finger1", "ValveBiped.Bip01_L_Finger1", "ValveBiped.Bip01_R_Finger0", "ValveBiped.Bip01_L_Finger0" }

CreateMaterial("kvn_bras_rien", "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$no_draw"] = "1", ["$translucent"] = "1", ["$alpha"] = "0" })
local RIEN = "!kvn_bras_rien"


local brasDe = {}
local function osDesBras(ent)
	local m = ent:GetModel()
	local t = brasDe[m]
	if t ~= nil then return t or nil end
	for _, n in ipairs(OS_REQUIS) do
		if not ent:LookupBone(n) then brasDe[m] = false return nil end
	end



	for _, n in ipairs(DOIGTS) do
		local b = ent:LookupBone(n)
		if not (b and ent:BoneHasFlag(b, BONE_USED_BY_VERTEX_LOD0)) then brasDe[m] = false return nil end
	end



	t = {}
	local n = 0
	for i = 0, ent:GetBoneCount() - 1 do
		local j, garde = i, 0
		while j and j >= 0 and garde < 64 do
			if RACINES[ent:GetBoneName(j)] then t[i] = true n = n + 1 break end
			j = ent:GetBoneParent(j)
			garde = garde + 1
		end
	end
	if n < 8 then return nil end
	brasDe[m] = t
	return t
end


local function signature(ply)
	local s = { ply:GetModel(), ply:GetSkin() }
	for i = 0, ply:GetNumBodyGroups() - 1 do s[#s + 1] = ply:GetBodygroup(i) end
	for i = 0, #(ply:GetMaterials() or {}) - 1 do s[#s + 1] = ply:GetSubMaterial(i) end
	return table.concat(s, "|")
end
local function preparer(ply)
	local sig = signature(ply)
	if IsValid(B.ent) and B.sig == sig then return B.ent end
	if IsValid(B.ent) then B.ent:Remove() end
	local e = ClientsideModel(ply:GetModel(), RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	e:SetSkin(ply:GetSkin())
	for i = 0, ply:GetNumBodyGroups() - 1 do e:SetBodygroup(i, ply:GetBodygroup(i)) end
	for i = 0, #(ply:GetMaterials() or {}) - 1 do
		local sm = ply:GetSubMaterial(i)
		if sm ~= "" then e:SetSubMaterial(i, sm) end
	end
	e.GetPlayerColor = function() return IsValid(ply) and ply:GetPlayerColor() or Vector(1, 1, 1) end
	e:SetLOD(0)







	e:AddCallback("BuildBonePositions", function(ent, n)
		local bras, vm = B.os, IsValid(ply) and ply:GetViewModel()
		if not bras or not IsValid(vm) then return end
		local sv = vm:LookupBone("ValveBiped.Bip01_Spine4")
		local mv = sv and vm:GetBoneMatrix(sv)
		local p = mv and mv:GetTranslation() or (EyePos() - EyeAngles():Forward() * 40)
		for i = 0, n - 1 do
			if not bras[i] and ent:BoneHasFlag(i, BONE_USED_BY_ANYTHING) then
				local m = ent:GetBoneMatrix(i)
				if m then
					m:SetTranslation(p)
					m:Scale(Vector(0, 0, 0))
					ent:SetBoneMatrix(i, m)
				end
			end
		end
	end)
	B.ent, B.sig = e, sig
	B.os = osDesBras(e)
	return e
end


function B.Actifs(ply, h)
	if not cv:GetBool() or not IsValid(ply) or ply ~= LocalPlayer() or not IsValid(h) then return false end
	if not REPLI[string.lower(h:GetModel() or "")] then return false end
	return osDesBras(ply) ~= nil
end


local cachees = { idx = {} }
local function rendreMains()
	if IsValid(cachees.ent) then

		local anciens, t = {}, {}
		for i, ancien in pairs(cachees.idx) do
			local a = cachees.ent:GetSubMaterial(i)
			if a == RIEN or a == "" then anciens[i] = ancien end
		end
		do
			for i = 0, #(cachees.ent:GetMaterials() or {}) - 1 do t[i] = anciens[i] or cachees.ent:GetSubMaterial(i) or "" end
			cachees.ent:SetSubMaterial()
			for i, a in pairs(t) do if a ~= "" then cachees.ent:SetSubMaterial(i, a) end end
		end
	end
	cachees = { idx = {} }
end
local function cacherMains(h)
	if cachees.ent == h and cachees.modele == h:GetModel() then
		for i in pairs(cachees.idx) do if h:GetSubMaterial(i) ~= RIEN then h:SetSubMaterial(i, RIEN) end end
		return
	end
	rendreMains()
	cachees = { ent = h, modele = h:GetModel(), idx = {} }
	for i = 0, math.min(#(h:GetMaterials() or {}) - 1, 31) do
		local a = h:GetSubMaterial(i)
		cachees.idx[i] = (a == RIEN or a == "!kvn_gants_rien") and "" or a
		h:SetSubMaterial(i, RIEN)
	end
end


function B.Dessiner(h, vm, ply)
	if not B.Actifs(ply, h) then
		if cachees.ent then rendreMains() end
		return h
	end
	local e = preparer(ply)
	B.os = B.os or osDesBras(e)
	if not IsValid(e) or not B.os then
		if cachees.ent then rendreMains() end
		return h
	end
	cacherMains(h)
	if e:GetParent() ~= vm then
		e:SetParent(vm)
		e:SetPos(vm:GetPos())
		e:AddEffects(EF_BONEMERGE)
	end
	local nor = ply:GetAimVector()
	local ancien = render.EnableClipping(true)
	render.PushCustomClipPlane(nor, nor:Dot(EyePos() - nor * 5))



	local gant = KAVEN.Gants and KAVEN.Gants.Porte and KAVEN.Gants.Porte(ply)
	if gant and KvnCosm and KvnCosm.GantsBoxeAuxMains and KvnCosm.GantsBoxeAuxMains(ply) then gant = nil end
	if KAVEN.Gants and KAVEN.Gants.ReduireMain then KAVEN.Gants.ReduireMain(e, gant and true or false) end
	render.SetLightingOrigin(EyePos())
	e:DrawModel()
	render.PopCustomClipPlane()
	render.EnableClipping(ancien)
	return e
end




hook.Add("PostDrawPlayerHands", "KvnBrasModele", function(h, vm, ply, arme)
	B.Dessiner(h, vm, ply)
	if KAVEN.Gants and KAVEN.Gants.DessinerVue then KAVEN.Gants.DessinerVue(h, ply) end
end)

timer.Create("KvnBrasModele_Menage", 5, 0, function()
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local h = p:GetHands()
	if not B.Actifs(p, h) then
		if cachees.ent then rendreMains() end
		if IsValid(B.ent) then B.ent:Remove() B.ent, B.sig, B.os = nil, nil, nil end
	end
end)

