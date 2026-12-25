-- oink.industries
-- lua source: lua/zph/cl_worldhold.lua
-- Телефон у чужих руках. Поза тіла (тип утримання passive) тримає руку перед грудьми, але долонею вбік,
-- тому кисть і пальці доповертаємо: долоня дивиться на обличчя, а пальці обхоплюють край телефона.
-- Кути ставить кожен клієнт сам перед малюванням гравця, по мережі нічого не йде.
-- Кути підібрані автотестом: кисть за 12 вперед і 4 праворуч від очей, на 16 нижче, екран дивиться в очі.
local B = "ValveBiped.Bip01_"
ZPH.WorldHold = {
	[B .. "R_UpperArm"] = Angle(0, -15, 0),
	[B .. "R_Forearm"] = Angle(30, 0, 0),
	[B .. "R_Hand"] = Angle(40.648, -10.034, 48.328),
	[B .. "L_Forearm"] = Angle(0, 40, 0),
	-- у моделей гравців лише вказівний і спільний для решти палець: розгинаємо їх за спинку телефона
	[B .. "R_Finger1"] = Angle(0, 13.5, 0),
	[B .. "R_Finger11"] = Angle(0, 16.5, 0),
	[B .. "R_Finger2"] = Angle(0, 24.3, 0),
	[B .. "R_Finger21"] = Angle(0, 29.7, 0),
}

-- Кути живуть за номерами кісток, а Outfitter міняє модель лише на клієнті (і повертає її, коли гравець
-- знову з'являється поруч). У новій моделі ті самі номери - інші кістки, тож знімаємо кути за старими
-- номерами і ставимо наново за назвами.
local function Clear(ply)
	for b in pairs(ply.ZPH_HoldIdx or {}) do
		ply:ManipulateBoneAngles(b, angle_zero)
	end
	ply.ZPH_HoldBones, ply.ZPH_HoldIdx, ply.ZPH_HoldModel = nil, nil, nil
end

hook.Add("PrePlayerDraw", "ZPH_WorldHold", function(ply)
	local wep = ply:GetActiveWeapon()
	local holding = IsValid(wep) and wep:GetClass() == "zph_phone" and not ply:GetNW2Bool("zph_cam")
	if not holding then
		if ply.ZPH_HoldBones then Clear(ply) end
		return
	end
	local mdl = ply:GetModel()
	if ply.ZPH_HoldBones ~= ZPH.WorldHold or ply.ZPH_HoldModel ~= mdl then
		if ply.ZPH_HoldBones then Clear(ply) end
		ply.ZPH_HoldBones, ply.ZPH_HoldModel, ply.ZPH_HoldIdx = ZPH.WorldHold, mdl, {}
		for name, ang in pairs(ZPH.WorldHold) do
			local b = ply:LookupBone(name)
			if b then
				ply:ManipulateBoneAngles(b, ang)
				ply.ZPH_HoldIdx[b] = true
			end
		end
	end
end)

