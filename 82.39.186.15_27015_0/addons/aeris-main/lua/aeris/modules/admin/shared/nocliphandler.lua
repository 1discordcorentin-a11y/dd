-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/shared/nocliphandler.lua
hook.Add("Move", "Aeris.Admin:NoclipSpeed", function(pPlayer, CMoveData)
	if not Aeris.Admin.OnDuty[pPlayer] then return end
	if pPlayer:GetMoveType() ~= MOVETYPE_NOCLIP then return end

	local iNoclipSpeed = (pPlayer.iNoclipSpeed and pPlayer.iNoclipSpeed * 200) or 500

	local iSpeedMultiplier = CMoveData:KeyDown(IN_SPEED) and 3 or 1
	if CMoveData:KeyDown(IN_DUCK) then
		iSpeedMultiplier = iSpeedMultiplier / 10
	end

	if CMoveData:KeyDown(IN_JUMP) then
		CMoveData:SetUpSpeed(10000)
	end

	local iForwardSpeed = CMoveData:GetForwardSpeed()
	local iSideSpeed = CMoveData:GetSideSpeed()
	local iUpSpeed = CMoveData:GetUpSpeed()

	if math.abs(iForwardSpeed) + math.abs(iSideSpeed) + math.abs(iUpSpeed) == 0 then
		CMoveData:SetVelocity(vector_origin)
	else
		local aAngles = CMoveData:GetMoveAngles()
		local vPos = CMoveData:GetOrigin()
		local vVelocity = CMoveData:GetVelocity()

		vVelocity = aAngles:Forward() * iForwardSpeed + aAngles:Right() * iSideSpeed + aAngles:Up() * iUpSpeed
		vVelocity:Normalize()
		vVelocity:Mul(iNoclipSpeed * iSpeedMultiplier)
		CMoveData:SetVelocity(vVelocity)

		vPos = vPos + vVelocity * FrameTime()
		CMoveData:SetOrigin(vPos)
	end

	return true
end)
