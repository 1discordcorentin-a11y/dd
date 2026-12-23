-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/cl_victime.lua





KvnHacker = KvnHacker or {}
local K = KvnHacker
local C = K.Config
local OP = K.OP
local U = K.UI

U.Recevoir[OP.VIBRATION] = function()
	local v = Entity(net.ReadUInt(8))
	if not IsValid(v) then return end
	local moi = LocalPlayer()
	if v == moi then
		if U.Son then U.Son("vibration") end
		util.ScreenShake(moi:GetPos(), 1.2, 22, 1.1, 64)
	elseif U.Son3D then
		U.Son3D("vibration", v:GetPos() + Vector(0, 0, 36), 90, C.VibrationRayon)
	end
end

