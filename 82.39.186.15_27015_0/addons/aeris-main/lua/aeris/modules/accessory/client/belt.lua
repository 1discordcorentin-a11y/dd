-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/client/belt.lua
local eBall

local BONE = "ValveBiped.Bip01_Pelvis"
local BODY_BONES = {"Pelvis", "Spine", "Thigh"}
local BODY_SLOTS = {"haut", "bas", "tenue", "uniforme"}
local PART_FLAGS = 0
local frames = {}
local widths = {}

local function getBonePos(mPelvis, tPoses, eBody, sBone)
	local mBone = Aeris.ACC:GetBonePose(tPoses, eBody, sBone)

	return mBone and mPelvis * mBone:GetInverseTR():GetTranslation()
end

local function measureFrame(eTarget)
	local _, tPoses = util.GetModelMeshes(eTarget:GetModel())
	local mPelvis = tPoses and Aeris.ACC:GetBonePose(tPoses, eTarget, BONE)
	if not mPelvis then return end

	local vLeft = getBonePos(mPelvis, tPoses, eTarget, "ValveBiped.Bip01_L_Thigh")
	local vRight = getBonePos(mPelvis, tPoses, eTarget, "ValveBiped.Bip01_R_Thigh")
	local vNeck = getBonePos(mPelvis, tPoses, eTarget, "ValveBiped.Bip01_Neck1")
	if not vLeft or not vRight or not vNeck then return end

	local tConfig = Aeris.ACC.Config.Belt
	local vHips = (vLeft + vRight) / 2
	local vSide = (vRight - vLeft):GetNormalized()
	local vUp = vNeck - vHips
	local flTorso = vUp:Length()
	vUp = (vUp - vSide * vUp:Dot(vSide)):GetNormalized()
	local vFront = vUp:Cross(vSide)

	local tFrame = {origin = vHips + vUp * flTorso * tConfig.height, up = vUp, balls = {}}
	for iSlot, flAngle in ipairs(tConfig.angles) do
		local flRad = math.rad(flAngle)
		local vDir = vFront * math.cos(flRad) + vSide * math.sin(flRad)
		tFrame.balls[iSlot] = {dir = vDir, ang = vDir:AngleEx(vUp)}
	end

	return tFrame
end

local function widen(tWidths, tFrame, vPos, flRadius)
	local vOffset = vPos - tFrame.origin
	local flUp = vOffset:Dot(tFrame.up)
	if math.abs(flUp) > flRadius then return end

	vOffset = vOffset - tFrame.up * flUp
	for iSlot, tBall in ipairs(tFrame.balls) do
		local flOut = vOffset:Dot(tBall.dir)
		local bInside = flOut > tWidths[iSlot] and (vOffset - tBall.dir * flOut):Length() < flRadius
		if bInside then tWidths[iSlot] = flOut end
	end
end

local function measureWidths(eBody, tFrame)
	eBody:SetupBones()
	local tWidths = {}
	for iSlot in ipairs(tFrame.balls) do tWidths[iSlot] = 0 end

	local tMeshes, tPoses = util.GetModelMeshes(eBody:GetModel())
	local mPelvis = tMeshes and Aeris.ACC:GetBonePose(tPoses, eBody, BONE)
	if not mPelvis then return tWidths end

	local tBones = Aeris.ACC:FindBones(eBody, BODY_BONES)
	for _, tMesh in ipairs(tMeshes) do
		for _, tVertex in ipairs(tMesh.triangles) do
			if tBones[Aeris.ACC:GetMainBone(tVertex)] then
				widen(tWidths, tFrame, mPelvis * tVertex.pos, Aeris.ACC.Config.Belt.radius)
			end
		end
	end

	return tWidths
end

local function getWidths(eBody, tFrame)
	local sModel = eBody:GetModel()
	widths[sModel] = widths[sModel] or measureWidths(eBody, tFrame)

	return widths[sModel]
end

local function getWidth(pPlayer, tFrame, iSlot)
	local tParts = pPlayer.ZaParts
	if not tParts then return getWidths(pPlayer, tFrame)[iSlot] end

	local flWidth = 0
	for _, sSlot in ipairs(BODY_SLOTS) do
		local ePart = tParts[sSlot]
		if IsValid(ePart) then flWidth = math.max(flWidth, getWidths(ePart, tFrame)[iSlot]) end
	end

	return flWidth
end

local function getBall()
	if IsValid(eBall) then return eBall end

	eBall = ClientsideModel(Aeris.PokemonCatch.Deploy.HandModel, RENDERGROUP_OPAQUE)
	if not IsValid(eBall) then return end

	eBall:SetNoDraw(true)

	return eBall
end

local function getBallsShown(pPlayer)
	if not pPlayer:Alive() or pPlayer:GetNoDraw() or not Aeris.ACC:IsTrainerCharacter(pPlayer) then return 0 end
	if pPlayer:GetNWBool("Aeris:HideAccessories", false) then return 0 end
	if pPlayer:GetPos():DistToSqr(EyePos()) > Aeris.ACC.Config.Belt.distance ^ 2 then return 0 end

	return pPlayer:GetNWInt("Aeris:PokemonCatch:Belt", 0)
end

local function drawBelt(pPlayer, iBalls)
	local sModel = pPlayer:GetModel()
	if frames[sModel] == nil then frames[sModel] = measureFrame(pPlayer) or false end

	local tFrame = frames[sModel]
	local iBone = pPlayer:LookupBone(BONE)
	local mBone = tFrame and iBone and pPlayer:GetBoneMatrix(iBone)
	if not mBone or not getBall() then return end

	local tConfig = Aeris.ACC.Config.Belt
	local flScale = pPlayer:GetModelScale()
	local vBone, aBone = mBone:GetTranslation(), mBone:GetAngles()
	eBall:SetModelScale(tConfig.radius / eBall:GetModelRadius() * flScale)
	for iSlot, tBall in ipairs(tFrame.balls) do
		if bit.band(iBalls, bit.lshift(1, iSlot - 1)) == 0 then continue end

		local flWidth = getWidth(pPlayer, tFrame, iSlot)
		local vLocal = tFrame.origin + tBall.dir * (flWidth + tConfig.radius * tConfig.outside)
		local vPos, aAng = LocalToWorld(vLocal * flScale, tBall.ang, vBone, aBone)
		eBall:SetRenderOrigin(vPos)
		eBall:SetRenderAngles(aAng)
		eBall:SetupBones()
		eBall:DrawModel()
	end
end

hook.Add("PostPlayerDraw", "aeris/accessory/belt", function(pPlayer, iFlags)
	if iFlags == PART_FLAGS then return end

	local iBalls = getBallsShown(pPlayer)
	if iBalls ~= 0 then drawBelt(pPlayer, iBalls) end
end)

