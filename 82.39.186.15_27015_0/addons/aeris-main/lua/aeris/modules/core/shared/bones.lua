-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/bones.lua


Aeris.Bones = Aeris.Bones or {}


Aeris.Bones.OverheadOffset = 40
Aeris.Bones.OverheadPokemonOffsets = {
	["amphinobi"] = 65
}

local MIN_BONE_DIST_SQR = 16

local HEAD_CANDIDATES = {
	"head",
	"Head",
	"Head1",
	"head_01",
	"head_a",
	"HeadA",
	"head_b",
	"ValveBiped.Bip01_Head1",
	"neck",
	"Neck",
	"Neck1",
	"neck_01",
	"ValveBiped.Bip01_Neck1"
}

local LEFT_EYE_CANDIDATES = {
	"left_eyeball",
	"left_eyeball_01",
	"left_eye",
	"LeftEye",
	"LEye",
	"eye_l",
	"Eye_L",
	"ValveBiped.Bip01_L_Eye"
}

local RIGHT_EYE_CANDIDATES = {
	"right_eyeball",
	"right_eyeball_01",
	"right_eye",
	"RightEye",
	"REye",
	"eye_r",
	"Eye_R",
	"ValveBiped.Bip01_R_Eye"
}

local SINGLE_EYE_CANDIDATES = {
	"eyeball",
	"eye",
	"Eye",
	"RootEye",
	"root_eyeball"
}

local MOUTH_CANDIDATES = {
	"mouth",
	"Mouth",
	"mouth_01",
	"Mouth1",
	"center_jaw",
	"center_upper_jaw",
	"center_lower_jaw",
	"jaw",
	"Jaw",
	"Jaw1",
	"jaw_01",
	"JawA",
	"jaw_a",
	"nose",
	"Nose",
	"nose_01",
	"nose_a",
	"UpperBeak",
	"LowerBeak",
	"snout",
	"Snout"
}

local SPINE_CANDIDATES = {
	"spine",
	"Spine",
	"Spine1",
	"Spine2",
	"spine_01",
	"spine_02",
	"ValveBiped.Bip01_Spine4",
	"ValveBiped.Bip01_Spine2",
	"ValveBiped.Bip01_Spine1",
	"ValveBiped.Bip01_Pelvis",
	"root",
	"Root"
}

local tHeadCache = {}
local tLeftEyeCache = {}
local tRightEyeCache = {}
local tSingleEyeCache = {}
local tMouthCache = {}
local tSpineCache = {}

local function IsHeadBoneName(sName)
	local sLower = string.lower(sName)
	if not string.find(sLower, "head", 1, true) then
		return false
	end

	if string.find(sLower, "eyebrow", 1, true) then return false end
	if string.find(sLower, "eyelid", 1, true) then return false end
	if string.find(sLower, "eyelash", 1, true) then return false end
	if string.find(sLower, "eyeball", 1, true) then return false end
	if string.find(sLower, "root_head", 1, true) then return false end
	if string.find(sLower, "head_sub", 1, true) then return false end

	return true
end

local function IsMouthBoneName(sName)
	local sLower = string.lower(sName)
	if string.find(sLower, "left", 1, true) or string.find(sLower, "right", 1, true) then
		return false
	end

	if string.find(sLower, "mouth", 1, true) then return true end
	if string.find(sLower, "snout", 1, true) then return true end
	if string.find(sLower, "jaw", 1, true) then
		return not string.find(sLower, "sub", 1, true)
	end

	if string.find(sLower, "nose", 1, true) then
		return not string.find(sLower, "root_nose", 1, true)
	end

	if string.find(sLower, "beak", 1, true) then
		local sFirst = string.sub(sName, 1, 1)

		return sFirst ~= "L" and sFirst ~= "R"
	end

	return false
end

local function IsSpineBoneName(sName)
	local sLower = string.lower(sName)
	if string.find(sLower, "spine", 1, true) then return true end
	if sLower == "root" then return true end
	if string.find(sLower, "pelvis", 1, true) then return true end
	if string.find(sLower, "waist", 1, true) then return true end

	return false
end

local function HasEyeToken(sLower)
	if string.find(sLower, "eyebrow", 1, true) then return false end
	if string.find(sLower, "eyelid", 1, true) then return false end
	if string.find(sLower, "eyelash", 1, true) then return false end
	if string.find(sLower, "root_eyeball", 1, true) then return false end

	return string.find(sLower, "eyeball", 1, true) ~= nil
		or string.find(sLower, "eye", 1, true) ~= nil
end

local function IsLeftEyeBoneName(sName)
	local sLower = string.lower(sName)
	if not HasEyeToken(sLower) then return false end
	if string.find(sLower, "left", 1, true) then return true end
	if string.match(sLower, "_l%d*$") then return true end
	if string.match(sLower, "^l_") then return true end

	return false
end

local function IsRightEyeBoneName(sName)
	local sLower = string.lower(sName)
	if not HasEyeToken(sLower) then return false end
	if string.find(sLower, "right", 1, true) then return true end
	if string.match(sLower, "_r%d*$") then return true end
	if string.match(sLower, "^r_") then return true end

	return false
end

local function IsSingleEyeBoneName(sName)
	local sLower = string.lower(sName)
	if string.find(sLower, "left", 1, true) or string.find(sLower, "right", 1, true) then
		return false
	end

	if string.find(sLower, "eyebrow", 1, true) then return false end
	if string.find(sLower, "eyelid", 1, true) then return false end
	if string.find(sLower, "eyelash", 1, true) then return false end
	if string.find(sLower, "root_eyeball", 1, true) then return false end
	if string.sub(sName, 1, 1) == "L" or string.sub(sName, 1, 1) == "R" then
		return false
	end

	if string.find(sLower, "eyeball", 1, true) then return true end

	return sLower == "eye" or sLower == "rooteye"
end

function Aeris.Bones:GetBoneWorldPos(eEnt, iBoneId)
	if not IsValid(eEnt) or not iBoneId then return end

	local mMatrix = eEnt:GetBoneMatrix(iBoneId)
	if not mMatrix then
		if eEnt.SetupBones then
			eEnt:SetupBones()
		end

		mMatrix = eEnt:GetBoneMatrix(iBoneId)
	end

	if not mMatrix then
		local vPos = eEnt:GetBonePosition(iBoneId)
		if isvector(vPos) then return vPos end

		return
	end

	return mMatrix:GetTranslation()
end

local function ResolveBoneFromList(eEnt, tCandidates, tCache, fnMatchName)
	local sModel = eEnt:GetModel() or ""
	local cached = tCache[sModel]
	if cached ~= nil then
		return cached ~= false and cached or nil
	end

	if eEnt.SetupBones then
		eEnt:SetupBones()
	end

	for _, sBone in ipairs(tCandidates) do
		local iBone = eEnt:LookupBone(sBone)
		if iBone then
			tCache[sModel] = iBone

			return iBone
		end
	end

	local iBest
	local fBestZ = -math.huge
	local iCount = eEnt:GetBoneCount() or 0

	for iBoneId = 0, iCount - 1 do
		local sName = eEnt:GetBoneName(iBoneId)
		if not sName or sName == "" or sName == "__INVALIDBONE__" then continue end
		if not fnMatchName(sName) then continue end

		local vPos = Aeris.Bones:GetBoneWorldPos(eEnt, iBoneId)
		if not vPos or vPos.z <= fBestZ then continue end

		fBestZ = vPos.z
		iBest = iBoneId
	end

	tCache[sModel] = iBest or false

	return iBest
end

function Aeris.Bones:IsPokemon(eEnt)
	if not IsValid(eEnt) or not eEnt.GetCharacterType then return false end

	return eEnt:GetCharacterType() == "pokemon"
end

function Aeris.Bones:ResolveHeadBone(eEnt)
	if not IsValid(eEnt) then return end

	return ResolveBoneFromList(eEnt, HEAD_CANDIDATES, tHeadCache, IsHeadBoneName)
end

function Aeris.Bones:ResolveLeftEyeBone(eEnt)
	if not IsValid(eEnt) then return end

	return ResolveBoneFromList(eEnt, LEFT_EYE_CANDIDATES, tLeftEyeCache, IsLeftEyeBoneName)
end

function Aeris.Bones:ResolveRightEyeBone(eEnt)
	if not IsValid(eEnt) then return end

	return ResolveBoneFromList(eEnt, RIGHT_EYE_CANDIDATES, tRightEyeCache, IsRightEyeBoneName)
end

function Aeris.Bones:ResolveSingleEyeBone(eEnt)
	if not IsValid(eEnt) then return end

	return ResolveBoneFromList(eEnt, SINGLE_EYE_CANDIDATES, tSingleEyeCache, IsSingleEyeBoneName)
end

function Aeris.Bones:ResolveMouthBone(eEnt)
	if not IsValid(eEnt) then return end

	return ResolveBoneFromList(eEnt, MOUTH_CANDIDATES, tMouthCache, IsMouthBoneName)
end

function Aeris.Bones:ResolveSpineBone(eEnt)
	if not IsValid(eEnt) then return end

	return ResolveBoneFromList(eEnt, SPINE_CANDIDATES, tSpineCache, IsSpineBoneName)
end

local function IsUsableBonePos(eEnt, vPos)
	return vPos and vPos:DistToSqr(eEnt:GetPos()) >= MIN_BONE_DIST_SQR
end

local function ApplyOffsetZ(vPos, fOffsetZ)
	if fOffsetZ == 0 then return vPos end

	return vPos + Vector(0, 0, fOffsetZ)
end

function Aeris.Bones:GetHeadPos(eEnt, fOffsetZ)
	fOffsetZ = fOffsetZ or 0
	if not self:IsPokemon(eEnt) then return end

	local iBone = self:ResolveHeadBone(eEnt)
	if not iBone then return end

	local vPos = self:GetBoneWorldPos(eEnt, iBone)
	if not IsUsableBonePos(eEnt, vPos) then return end

	return ApplyOffsetZ(vPos, fOffsetZ)
end

function Aeris.Bones:GetEyesPos(eEnt, fOffsetZ)
	fOffsetZ = fOffsetZ or 0
	if not self:IsPokemon(eEnt) then return end

	local iLeft = self:ResolveLeftEyeBone(eEnt)
	local iRight = self:ResolveRightEyeBone(eEnt)
	local vLeft = iLeft and self:GetBoneWorldPos(eEnt, iLeft)
	local vRight = iRight and self:GetBoneWorldPos(eEnt, iRight)
	local leftOk = IsUsableBonePos(eEnt, vLeft)
	local rightOk = IsUsableBonePos(eEnt, vRight)

	if leftOk and rightOk then
		return ApplyOffsetZ((vLeft + vRight) * 0.5, fOffsetZ)
	end

	if leftOk then return ApplyOffsetZ(vLeft, fOffsetZ) end
	if rightOk then return ApplyOffsetZ(vRight, fOffsetZ) end

	local iSingle = self:ResolveSingleEyeBone(eEnt)
	if iSingle then
		local vSingle = self:GetBoneWorldPos(eEnt, iSingle)
		if IsUsableBonePos(eEnt, vSingle) then
			return ApplyOffsetZ(vSingle, fOffsetZ)
		end
	end

	return self:GetHeadPos(eEnt, fOffsetZ)
end

function Aeris.Bones:GetMouthPos(eEnt, fOffsetZ)
	fOffsetZ = fOffsetZ or 0
	if not self:IsPokemon(eEnt) then return end

	local iBone = self:ResolveMouthBone(eEnt)
	if not iBone then return end

	local vPos = self:GetBoneWorldPos(eEnt, iBone)
	if not IsUsableBonePos(eEnt, vPos) then return end
	if fOffsetZ == 0 then return vPos end

	return vPos + Vector(0, 0, fOffsetZ)
end

function Aeris.Bones:GetBreathPos(eEnt, fOffsetZ)
	local vMouth = self:GetMouthPos(eEnt, fOffsetZ)
	if vMouth then return vMouth end

	return self:GetHeadPos(eEnt, fOffsetZ)
end

function Aeris.Bones:GetBodyPos(eEnt, fOffsetZ)
	fOffsetZ = fOffsetZ or 0
	if not self:IsPokemon(eEnt) then return end

	local iBone = self:ResolveSpineBone(eEnt)
	if iBone then
		local vPos = self:GetBoneWorldPos(eEnt, iBone)
		if IsUsableBonePos(eEnt, vPos) then
			if fOffsetZ == 0 then return vPos end

			return vPos + Vector(0, 0, fOffsetZ)
		end
	end

	local vHead = self:GetHeadPos(eEnt)
	if not vHead then return end

	local vMid = LerpVector(0.5, eEnt:GetPos(), vHead)
	if fOffsetZ == 0 then return vMid end

	return vMid + Vector(0, 0, fOffsetZ)
end

function Aeris.Bones:GetTallFallbackPos(eEnt, fExtraZ)
	fExtraZ = fExtraZ or 8

	local obbMax, obbMin = eEnt:OBBMaxs(), eEnt:OBBMins()
	if self:IsPokemon(eEnt) and eEnt.GetCharacterPokemon then
		local tPokemon = eEnt:GetCharacterPokemon()
		if tPokemon and tPokemon.tall then
			return eEnt:GetPos() + Vector(0, 0, obbMin.z + tPokemon.tall * 100 + fExtraZ)
		end
	end

	local modelHeight = obbMax.z - obbMin.z
	local offset = math.max(12, modelHeight * 0.08)

	return eEnt:GetPos() + Vector(0, 0, obbMax.z + offset)
end

function Aeris.Bones:GetOverheadPos(eEnt, fOffsetZ)
	fOffsetZ = fOffsetZ or 10

	if self:IsPokemon(eEnt) then
		local vHead = self:GetHeadPos(eEnt, fOffsetZ)
		if vHead then return vHead end
	end

	return self:GetTallFallbackPos(eEnt, fOffsetZ)
end

function Aeris.Bones:GetOverheadOffset(eEnt)
	if self:IsPokemon(eEnt) and eEnt.GetCharacterID then
		local sId = eEnt:GetCharacterID()
		local tOverrides = self.OverheadPokemonOffsets
		if sId and tOverrides and tOverrides[sId] ~= nil then
			return tOverrides[sId]
		end
	end

	return self.OverheadOffset or 40
end


function Aeris.Bones:GetDisplayOverheadPos(eEnt)
	return self:GetOverheadPos(eEnt, self:GetOverheadOffset(eEnt))
end

function Aeris.Bones:GetCenterPos(eEnt, fOffsetZ)
	fOffsetZ = fOffsetZ or 0

	if self:IsPokemon(eEnt) then
		local vBody = self:GetBodyPos(eEnt, fOffsetZ)
		if vBody then return vBody end
	end

	return eEnt:LocalToWorld(eEnt:OBBCenter()) + Vector(0, 0, fOffsetZ)
end

function Aeris.Bones:WorldToParentLocal(eParent, vWorld)
	if not IsValid(eParent) or not vWorld then return vector_origin end

	return eParent:WorldToLocal(vWorld)
end

