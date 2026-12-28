-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/client/main.lua
local function VectorOffset(pos, offset, ang)
	local newpos = Vector()
	newpos:Set(pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z)

	return newpos
end

local function AngleOffset(ang, offset)
	local newang = Angle()
	newang:Set(ang)
	newang:RotateAroundAxis(newang:Up(), offset.y)
	newang:RotateAroundAxis(newang:Right(), offset.p)
	newang:RotateAroundAxis(newang:Forward(), offset.r)

	return newang
end

local function removeModels(pPlayer)
	for _, tAcc in pairs(pPlayer.AccessoriesModel or {}) do
		if IsValid(tAcc.csentity) then
			tAcc.csentity:Remove()
		end
	end

	pPlayer.AccessoriesModel = {}
end

hook.Add("EntityRemoved", "aeris/accessory/remove-models", function(eRemoved, bFullUpdate)
	if bFullUpdate or not eRemoved:IsPlayer() then return end

	removeModels(eRemoved)
end)

function Aeris.ACC:ReloadPlayerAccessories(pPlayer)
	pPlayer.Accessories = pPlayer.Accessories or {}
	removeModels(pPlayer)

	for _, tAcc in ipairs(pPlayer.Accessories) do
		local sAccID = tAcc.accessoryid
		local tAccConf = Aeris.ACC.Config.Accessories[sAccID]
		if not tAccConf or not tAccConf.model then continue end

		local bAutoBonemerge = Aeris.ACC:IsAutoBonemergeAccessory(sAccID)
		local eAcc = ClientsideModel(tAccConf.model, RENDERGROUP_OPAQUE)
		if not IsValid(eAcc) then continue end

		if bAutoBonemerge then
			eAcc:SetParent(pPlayer)
			eAcc:AddEffects(EF_BONEMERGE)
			eAcc:SetNoDraw(false)
		else
			eAcc:SetNoDraw(true)
			eAcc:SetParent(pPlayer)
		end

		table.insert(pPlayer.AccessoriesModel, {
			id = sAccID,
			csentity = eAcc,
			posoffset = tAcc.posoffset,
			angleoffset = tAcc.angleoffset,
			sizeoffset = tAcc.sizeoffset,
			boneindex = tAcc.boneindex or 1,
			autobonemerge = bAutoBonemerge
		})
	end
end

function Aeris.ACC:DrawPlayerAccessories(pPlayer, eTarget)
	if not IsValid(pPlayer) or not IsValid(eTarget) then return end
	if not pPlayer:Alive() then return end
	if pPlayer:GetNoDraw() then return end
	if pPlayer:GetNWBool("Aeris:HideAccessories", false) then return end

	self:DrawInventoryBag(pPlayer, eTarget)
	if not pPlayer.AccessoriesModel then return end

	for _, tAcc in pairs(pPlayer.AccessoriesModel) do
		if not IsValid(tAcc.csentity) then continue end
		if tAcc.autobonemerge then continue end

		local eAcc = tAcc.csentity
		local tItem = Aeris.Items and Aeris.Items[tAcc.id]
		if tItem and tItem.equipment then
			local tEquipment = tItem.equipment
			local eWeapon = pPlayer:GetActiveWeapon()
			if not IsValid(eWeapon) then continue end
			if eWeapon:GetClass() == tEquipment.related_swep then continue end
		end

		local iBoneIndex = tAcc.boneindex
		local bPokemon = Aeris.ACC:IsPokemon(pPlayer)
		if iBoneIndex == nil then
			iBoneIndex = Aeris.ACC:GetDefaultBoneIndex(pPlayer)
		end

		local boneid = Aeris.ACC:ResolveAccessoryBoneId(eTarget, iBoneIndex, bPokemon)
		if not boneid then continue end

		local matBone = eTarget:GetBoneMatrix(boneid)
		if not matBone then continue end

		local pos, ang = matBone:GetTranslation(), matBone:GetAngles()
		local newpos = VectorOffset(pos, tAcc.posoffset, ang)
		local newang = AngleOffset(ang, tAcc.angleoffset)

		local matScale = Matrix()
		matScale:Scale(tAcc.sizeoffset)
		eAcc:EnableMatrix("RenderMultiply", matScale)

		eAcc:SetPos(newpos)
		eAcc:SetAngles(newang)
		eAcc:SetRenderOrigin(newpos)
		eAcc:SetRenderAngles(newang)
		eAcc:DrawModel()
	end
end

hook.Add("PostDrawTranslucentRenderables", "Aeris:ACC:DrawAccessoriesRagdoll", function()
	for _, pPlayer in player.Iterator() do
		if pPlayer:Alive() then continue end

		local ragdoll = pPlayer:GetRagdollEntity()
		if not IsValid(ragdoll) then continue end

		Aeris.ACC:DrawPlayerAccessories(pPlayer, ragdoll)
	end
end)

hook.Add("PostPlayerDraw", "Aeris:ACC:DrawAccessories", function(pPlayer)
	if not pPlayer:Alive() then return end

	Aeris.ACC:DrawPlayerAccessories(pPlayer, pPlayer)
end)

net.Receive("Aeris:ACC:EquipAccessory", function()
	local pPlayer = net.ReadPlayer()
	local tAccTable = net.ReadTable()
	local bForceSave = net.ReadBool()

	if not IsValid(pPlayer) or not istable(tAccTable) then return end

	pPlayer.Accessories = pPlayer.Accessories or {}
	table.insert(pPlayer.Accessories, tAccTable)
	Aeris.ACC:ReloadPlayerAccessories(pPlayer)

	if pPlayer == LocalPlayer()
		and Aeris.ACC:CanUseAccessories(pPlayer)
		and not Aeris.ACC:IsAutoBonemergeAccessory(tAccTable.accessoryid)
		and Aeris.ACC.OpenInterface
	then
		Aeris.ACC:OpenInterface(tAccTable.accessoryid, bForceSave)
	end
end)

net.Receive("Aeris:ACC:SendMultipleAccessories", function()
	local pPlayer = net.ReadPlayer()
	local iCount = net.ReadUInt(8)

	if not IsValid(pPlayer) then return end

	pPlayer.Accessories = pPlayer.Accessories or {}

	for _ = 1, iCount do
		local tAccTable = {
			accessoryid = net.ReadString(),
			posoffset = net.ReadVector(),
			angleoffset = net.ReadAngle(),
			sizeoffset = net.ReadVector(),
			boneindex = net.ReadUInt(8)
		}

		if not Aeris.ACC:HasAccessory(pPlayer, tAccTable.accessoryid) then
			table.insert(pPlayer.Accessories, tAccTable)
		end
	end

	Aeris.ACC:ReloadPlayerAccessories(pPlayer)
end)

net.Receive("Aeris:ACC:ChangeAccessoryOffsets", function()
	local pPlayer = net.ReadPlayer()
	local tAccTable = net.ReadTable()

	if not IsValid(pPlayer) or not istable(tAccTable) then return end

	pPlayer.Accessories = pPlayer.Accessories or {}

	for iAccIndex, tAcc in ipairs(pPlayer.Accessories) do
		if tAcc.accessoryid ~= tAccTable.accessoryid then continue end

		pPlayer.Accessories[iAccIndex] = tAccTable
	end

	Aeris.ACC:ReloadPlayerAccessories(pPlayer)
end)

net.Receive("Aeris:ACC:UnequipAccessory", function()
	local pPlayer = net.ReadPlayer()
	local sAccessoryID = net.ReadString()

	if not IsValid(pPlayer) then return end

	pPlayer.Accessories = pPlayer.Accessories or {}

	for iIndex, tAcc in ipairs(pPlayer.Accessories) do
		if tAcc.accessoryid == sAccessoryID then
			table.remove(pPlayer.Accessories, iIndex)
			break
		end
	end

	Aeris.ACC:ReloadPlayerAccessories(pPlayer)
end)

net.Receive("Aeris:ACC:RemoveAccessory", function()
	local pPlayer = net.ReadPlayer()
	if not IsValid(pPlayer) then return end

	pPlayer.Accessories = {}

	if pPlayer.AccessoriesModel then
		for _, tAcc in pairs(pPlayer.AccessoriesModel) do
			if IsValid(tAcc.csentity) then
				tAcc.csentity:Remove()
			end
		end

		pPlayer.AccessoriesModel = {}
	end
end)

