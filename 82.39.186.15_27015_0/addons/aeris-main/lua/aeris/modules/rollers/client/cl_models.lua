-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/client/cl_models.lua
local tConfig = Aeris.Rollers.Config

local SIDES = {"left", "right"}
local SIDE_SIGN = {left = -1, right = 1}

local tModels = {}
local tBones = {}

local function removeModels(ply)
	local tPair = tModels[ply]
	if not tPair then return end

	for _, eModel in pairs(tPair) do
		if IsValid(eModel) then
			eModel:Remove()
		end
	end

	tModels[ply] = nil
end

local function createModels(ply)
	local tPair = {}
	tModels[ply] = tPair

	for _, sSide in ipairs(SIDES) do
		local eModel = ClientsideModel(tConfig.Models[sSide], RENDERGROUP_OPAQUE)
		if not IsValid(eModel) then
			removeModels(ply)
			return
		end

		eModel:SetNoDraw(true)
		tPair[sSide] = eModel
	end

	return tPair
end

local function findBone(ply, tNames, sSide)
	for _, sName in ipairs(tNames) do
		local iBone = ply:LookupBone(sName)
		if iBone then return iBone end
	end

	local sLetter = sSide == "left" and "l" or "r"
	for iBone = 0, ply:GetBoneCount() - 1 do
		local sName = (ply:GetBoneName(iBone) or ""):lower()
		if sName:find("foot", 1, true) and not sName:find("toe", 1, true)
			and (sName:find("_" .. sLetter .. "_", 1, true) or sName:find("^" .. sLetter .. "foot")
			or sName:find(sSide, 1, true)) then
			return iBone
		end
	end
end

local function getBones(ply)
	local sModel = ply:GetModel()
	local tCache = tBones[ply]
	if tCache and tCache.model == sModel then return tCache end

	tCache = {
		model = sModel,
		left = findBone(ply, tConfig.FootBones.left, "left"),
		right = findBone(ply, tConfig.FootBones.right, "right")
	}
	tBones[ply] = tCache

	return tCache
end

local cvFwd = CreateClientConVar("aeris_rollers_fwd", tostring(tConfig.BoneOffset.x), true, false)
local cvRight = CreateClientConVar("aeris_rollers_right", tostring(tConfig.BoneOffset.y), true, false)
local cvUp = CreateClientConVar("aeris_rollers_up", "0", true, false)
local cvYaw = CreateClientConVar("aeris_rollers_yaw", "0", true, false)
local cvScale = CreateClientConVar("aeris_rollers_scale", "1", true, false)

local function placeModel(ply, eModel, iBone, sSide, angBase)
	local vPos
	if iBone then
		local matBone = ply:GetBoneMatrix(iBone)
		if matBone then
			vPos = matBone:GetTranslation()
		end
	end

	if vPos then
		vPos.z = ply:GetPos().z
		vPos = vPos + angBase:Forward() * cvFwd:GetFloat() + angBase:Right() * cvRight:GetFloat() + angBase:Up() * cvUp:GetFloat()
	else
		vPos = ply:GetPos() + angBase:Right() * tConfig.FallbackSideOffset * SIDE_SIGN[sSide]
	end

	local angModel = angBase + tConfig.AngleOffset
	angModel:RotateAroundAxis(angModel:Up(), cvYaw:GetFloat())

	eModel:SetModelScale(cvScale:GetFloat(), 0)
	eModel:SetPos(vPos)
	eModel:SetAngles(angModel)

	if Aeris.VeloSeller then
		Aeris.VeloSeller.PushSkin(eModel)
		eModel:DrawModel()
		Aeris.VeloSeller.PopSkin(eModel)
	else
		eModel:DrawModel()
	end
end

concommand.Add("aeris_rollers_debug", function()
	local ply = LocalPlayer()
	local tIds = getBones(ply)
	print("[Rollers] modèle :", ply:GetModel(), "échelle :", ply:GetModelScale(), "os :", ply:GetBoneCount())
	print("[Rollers] os gauche :", tIds.left, tIds.left and ply:GetBoneName(tIds.left))
	print("[Rollers] os droit  :", tIds.right, tIds.right and ply:GetBoneName(tIds.right))
	print("[Rollers] pos joueur :", ply:GetPos())
	ply:SetupBones()
	local matL = tIds.left and ply:GetBoneMatrix(tIds.left)
	local matR = tIds.right and ply:GetBoneMatrix(tIds.right)
	print("[Rollers] matrice os gauche :", matL and matL:GetTranslation())
	print("[Rollers] matrice os droit  :", matR and matR:GetTranslation())
	for i = 0, math.min(ply:GetBoneCount() - 1, 80) do
		print("[Rollers] os", i, ply:GetBoneName(i))
	end
end)

hook.Add("PostPlayerDraw", "Aeris.Rollers:Draw", function(ply)
	if Aeris.Rollers:IsActive(ply) == false then
		removeModels(ply)
		return
	end

	local tPair = tModels[ply] or createModels(ply)
	if not tPair then return end

	local sMat = Aeris.Rollers:GetSkinMaterial(ply)
	if tPair.material ~= sMat then
		for _, sSide in ipairs(SIDES) do
			if Aeris.VeloSeller then
				Aeris.VeloSeller:SetSkin(tPair[sSide], sMat ~= "" and {[0] = sMat} or nil)
			end
		end

		tPair.material = sMat
	end

	local tBoneIds = getBones(ply)
	local angBase = Angle(0, ply:GetRenderAngles().y, 0)

	for _, sSide in ipairs(SIDES) do
		placeModel(ply, tPair[sSide], tBoneIds[sSide], sSide, angBase)
	end
end)

local function cleanup(ply)
	removeModels(ply)
	tBones[ply] = nil
end

hook.Add("NotifyShouldTransmit", "Aeris.Rollers:Cleanup", function(ent, bShouldTransmit)
	if bShouldTransmit or not tModels[ent] then return end

	cleanup(ent)
end)

hook.Add("EntityRemoved", "Aeris.Rollers:Cleanup", function(ent)
	if not tModels[ent] and not tBones[ent] then return end

	cleanup(ent)
end)

timer.Create("Aeris.Rollers:ClientCleanup", 1, 0, function()
	for ply in pairs(tModels) do
		if not IsValid(ply) or ply:IsDormant() or Aeris.Rollers:IsActive(ply) == false then
			cleanup(ply)
		end
	end
end)

