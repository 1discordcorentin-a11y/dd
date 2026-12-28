-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/client/bag.lua
local eBag

local TORSO_BONES = {"Spine", "Clavicle", "Neck", "UpperArm", "Pelvis"}
local fits = {}

local function getThickness(tMeshes, mSpine, tTorso, flWidth, flHeight)
	local flBack, flChest = math.huge, -math.huge
	for _, tMesh in ipairs(tMeshes) do
		for _, tVertex in ipairs(tMesh.triangles) do
			local vPos = mSpine * tVertex.pos
			local flSide, flUp = math.abs(vPos.z) / flWidth, vPos.x / flHeight
			if flSide > 1 or flUp < -0.4 or flUp > 0.8 or not tTorso[Aeris.ACC:GetMainBone(tVertex)] then continue end

			if flSide < 0.6 then flBack = math.min(flBack, vPos.y) end
			if flSide > 0.4 and flUp > 0 then flChest = math.max(flChest, vPos.y) end
		end
	end

	return flBack, flChest
end

local function measureBack(eBody, eTarget)
	eBody:SetupBones()
	local tConfig = Aeris.ACC.Config.InventoryBag
	local tMeshes, tPoses = util.GetModelMeshes(eBody:GetModel())
	local _, tTargetPoses = util.GetModelMeshes(eTarget:GetModel())
	if not tMeshes or not tTargetPoses then return end

	local mSpine = Aeris.ACC:GetBonePose(tPoses, eBody, tConfig.bone)
	local mTargetSpine = Aeris.ACC:GetBonePose(tTargetPoses, eTarget, tConfig.bone)
	local mNeck = Aeris.ACC:GetBonePose(tTargetPoses, eTarget, "ValveBiped.Bip01_Neck1")
	local mArm = Aeris.ACC:GetBonePose(tTargetPoses, eTarget, "ValveBiped.Bip01_L_UpperArm")
	if not mSpine or not mTargetSpine or not mNeck or not mArm then return end

	local vNeck = mTargetSpine * mNeck:GetInverseTR():GetTranslation()
	local vArm = mTargetSpine * mArm:GetInverseTR():GetTranslation()
	local flWidth, flHeight = math.abs(vArm.z), vNeck.x
	local flBack, flChest = getThickness(tMeshes, mSpine, Aeris.ACC:FindBones(eBody, TORSO_BONES), flWidth, flHeight)
	if flBack > flChest or -flBack > tConfig.maxBack * flWidth then return end

	local tShape = tConfig.shape
	local flScaleX, flScaleZ = tConfig.width * flWidth, tConfig.height * flHeight
	local flDepth = (flChest - flBack) / (tShape.back - tShape.strap)
	local flScaleY = math.min(flDepth, tConfig.maxDepth * math.max(flScaleX, flScaleZ))
	local flShoulder = vArm.x + tConfig.shoulder * flWidth

	return {
		pos = Vector(flShoulder - tShape.top * flScaleZ, flBack + tShape.back * flScaleY, 0),
		scale = Vector(flScaleX, flScaleY, flScaleZ)
	}
end

local function getFit(eBody, eTarget)
	local sModel = eBody:GetModel()
	local tManual = Aeris.ACC.Config.InventoryBag.models[sModel]
	if tManual then return tManual end
	if fits[sModel] == nil then fits[sModel] = measureBack(eBody, eTarget) or false end

	return fits[sModel]
end

local function getBody(pPlayer, eTarget)
	local tParts = pPlayer.ZaParts
	local ePart = tParts and (tParts.uniforme or tParts.tenue or tParts.haut)

	return IsValid(ePart) and ePart or eTarget
end

local function wearsBag(pPlayer)
	if pPlayer.ZaParts and pPlayer.ZaParts.sac then return true end

	for _, tAcc in ipairs(pPlayer.Accessories or {}) do
		if Aeris.ACC.Config.BagAccessories[tAcc.accessoryid] then return true end
	end

	return false
end

function Aeris.ACC:DrawInventoryBag(pPlayer, eTarget)
	if not pPlayer:GetNWBool("Aeris:ACC:Bag", false) then return end
	if not self:IsTrainerCharacter(pPlayer) or wearsBag(pPlayer) then return end

	local tConfig = self.Config.InventoryBag
	local tFit = getFit(getBody(pPlayer, eTarget), eTarget)
	if not tFit then return end

	local iBone = eTarget:LookupBone(tConfig.bone)
	local mBone = iBone and eTarget:GetBoneMatrix(iBone)
	if not mBone then return end

	if not IsValid(eBag) then
		eBag = ClientsideModel(tConfig.model, RENDERGROUP_OPAQUE)
		if not IsValid(eBag) then return end

		eBag:SetNoDraw(true)
		eBag:SetSkin(tConfig.skin)
	end

	local flScale = eTarget:GetModelScale()
	local vPos, aAng = LocalToWorld(tFit.pos * flScale, tConfig.ang, mBone:GetTranslation(), mBone:GetAngles())
	local mScale = Matrix()
	mScale:Scale(tFit.scale * flScale)
	eBag:EnableMatrix("RenderMultiply", mScale)
	eBag:SetRenderOrigin(vPos)
	eBag:SetRenderAngles(aAng)
	eBag:SetupBones()
	eBag:DrawModel()
end

