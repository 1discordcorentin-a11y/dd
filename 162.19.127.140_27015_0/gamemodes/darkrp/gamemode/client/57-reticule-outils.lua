-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/57-reticule-outils.lua


















local SANS = { weapon_vape = true }
local AVEC = { kvn_menottes = true, weapon_kidnapper = true }

local function sansReticule(arme)
	local classe = arme:GetClass()
	if AVEC[classe] then return false end
	if arme.ARC9 or arme.IsTFAWeapon or arme.DrawCrosshair == false then return true end
	for debut in pairs(SANS) do
		if string.StartWith(classe, debut) then return true end
	end
	return false
end

local cvEnable, cvMult, cvDot, cvProng, cvR, cvG, cvB, cvA
local cvTPCroix
local function reglages()
	cvEnable = GetConVar("arc9_cross_enable")
	cvMult, cvDot, cvProng = GetConVar("arc9_cross_size_mult"), GetConVar("arc9_cross_size_dot"), GetConVar("arc9_cross_size_prong")
	cvR, cvG, cvB, cvA = GetConVar("arc9_cross_r"), GetConVar("arc9_cross_g"), GetConVar("arc9_cross_b"), GetConVar("arc9_cross_a")
	cvTPCroix = GetConVar("simple_thirdperson_enable_custom_crosshair")
end

local function nombre(cv, defaut) return cv and cv:GetFloat() or defaut end


local function trait(x, y, w, h, r, g, b, a)
	surface.SetDrawColor(r, g, b, a)
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(0, 0, 0, a * 100 / 150)
	surface.DrawOutlinedRect(x - 1, y - 1, w + 2, h + 2)
end



hook.Add("HUDPaint", "kaven_reticule_outils", function()
	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:Alive()) or ply:InVehicle() then return end
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or sansReticule(arme) then return end


	if hook.Run("HUDShouldDraw", "CHudCrosshair") ~= false then return end

	if not cvEnable then reglages() end
	if cvEnable and not cvEnable:GetBool() then return end

	local x, y = ScrW() / 2, ScrH() / 2
	if ply:ShouldDrawLocalPlayer() then

		if cvTPCroix and cvTPCroix:GetBool() then return end
		local p = ply:GetEyeTrace().HitPos:ToScreen()
		x, y = p.x, p.y
	end

	local echelle = ARC9 and ARC9.ScreenScale or ScreenScale
	local m, branche = nombre(cvMult, 1), nombre(cvProng, 1)
	local point = echelle(1) * m * nombre(cvDot, 1)
	local prong = echelle(4) * m * branche
	local ecart = echelle(4)
	local r, g, b, a = nombre(cvR, 255), nombre(cvG, 255), nombre(cvB, 255), nombre(cvA, 255)
	local d = point / 2

	trait(x - d, y - d, point, point, r, g, b, a)
	trait(x - d - ecart - prong, y - d, prong, point, r, g, b, a)
	trait(x + d + ecart, y - d, prong, point, r, g, b, a)
	trait(x - d, y + d + ecart, point, prong, r, g, b, a)
	trait(x - d, y - d - ecart - prong, point, prong, r, g, b, a)
end)

