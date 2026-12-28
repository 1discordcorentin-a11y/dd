-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/shared/utils.lua
function Aeris.ACC:IsAutoBonemergeAccessory(sAccessoryID)
	local tAccConf = Aeris.ACC.Config.Accessories[sAccessoryID]
	if not tAccConf or not tAccConf.model then return false end

	return string.find(tAccConf.model, "/cape/", 1, true) ~= nil
end

function Aeris.ACC:CanUseAccessories(pPlayer)
	if not IsValid(pPlayer) or not pPlayer.GetCharacterType then return false end

	local sType = pPlayer:GetCharacterType()

	return sType == "trainer" or sType == "pokemon"
end

function Aeris.ACC:IsPokemon(pPlayer)
	return IsValid(pPlayer) and pPlayer.GetCharacterType and pPlayer:GetCharacterType() == "pokemon"
end

function Aeris.ACC:IsTrainerCharacter(pPlayer)
	return IsValid(pPlayer) and pPlayer.GetCharacterType and pPlayer:GetCharacterType() == "trainer"
end

function Aeris.ACC:IsTrainer(pPlayer)
	return self:CanUseAccessories(pPlayer)
end

function Aeris.ACC:HasAccessory(pPlayer, sAccessoryID)
	for iAccIndex, tAcc in ipairs(pPlayer.Accessories or {}) do
		if tAcc.accessoryid == sAccessoryID then
			return iAccIndex
		end
	end

	return false
end

function Aeris.ACC:GetDefaultBoneIndex(pPlayer)
	if self:IsPokemon(pPlayer) then
		return 0
	end

	return 1
end

function Aeris.ACC:GetBonesForPlayer(pPlayer)
	if not IsValid(pPlayer) then
		return Aeris.ACC.Config.Bones or {}
	end

	if not self:IsPokemon(pPlayer) then
		return Aeris.ACC.Config.Bones or {}
	end

	local tBones = {}
	local iCount = pPlayer:GetBoneCount() or 0

	for iBoneId = 0, iCount - 1 do
		local sName = pPlayer:GetBoneName(iBoneId)
		if not sName or sName == "" or sName == "__INVALIDBONE__" then continue end

		tBones[#tBones + 1] = {
			name = Aeris.ACC.GetBoneDisplayName and Aeris.ACC:GetBoneDisplayName(sName) or sName,
			bone = sName,
			id = iBoneId
		}
	end

	return tBones
end

function Aeris.ACC:FindBoneListIndex(tBones, iBoneIndex)
	if not tBones then return 1 end

	for i, tBone in ipairs(tBones) do
		if tBone.id ~= nil then
			if tBone.id == iBoneIndex then
				return i
			end
		elseif i == iBoneIndex then
			return i
		end
	end

	return 1
end

function Aeris.ACC:ResolveAccessoryBoneId(eTarget, iBoneIndex, bPokemon)
	if not IsValid(eTarget) then return nil end

	if bPokemon then
		local iBoneId = tonumber(iBoneIndex) or 0
		local iCount = eTarget:GetBoneCount() or 0
		if iBoneId < 0 or iBoneId >= iCount then
			iBoneId = 0
		end

		local sName = eTarget:GetBoneName(iBoneId)
		if sName and sName ~= "" and sName ~= "__INVALIDBONE__" then
			return iBoneId
		end

		for i = 0, iCount - 1 do
			local sFallback = eTarget:GetBoneName(i)
			if sFallback and sFallback ~= "" and sFallback ~= "__INVALIDBONE__" then
				return i
			end
		end

		return nil
	end

	local tBone = Aeris.ACC.Config.Bones[iBoneIndex or 1]
	local sBoneName = tBone and tBone.bone or "ValveBiped.Bip01_Head1"
	local boneid = eTarget:LookupBone(sBoneName)
	if boneid then return boneid end

	return eTarget:LookupBone("ValveBiped.Bip01_Head1")
end

function Aeris.ACC:IsValidBoneIndex(pPlayer, iBoneIndex)
	if self:IsPokemon(pPlayer) then
		iBoneIndex = tonumber(iBoneIndex)
		if not iBoneIndex then return false end

		return iBoneIndex >= 0 and iBoneIndex <= 255
	end

	return Aeris.ACC.Config.Bones[iBoneIndex] ~= nil
end

