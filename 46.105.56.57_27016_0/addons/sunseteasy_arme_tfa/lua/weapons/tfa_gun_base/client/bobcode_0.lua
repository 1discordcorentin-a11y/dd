-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/bobcode.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

SWEP.ti = 0
SWEP.LastCalcBob = 0
SWEP.tiView = 0
SWEP.LastCalcViewBob = 0
local TAU = math.pi * 2
local rateScaleFac = 2
local rate_up = 6 * rateScaleFac
local scale_up = 0.5
local rate_right = 3 * rateScaleFac
local scale_right = -0.5
local rate_forward_view = 3 * rateScaleFac
local scale_forward_view = 0.35
local rate_right_view = 3 * rateScaleFac
local scale_right_view = -1
local rate_p = 6 * rateScaleFac
local scale_p = 3
local rate_y = 3 * rateScaleFac
local scale_y = 6
local rate_r = 3 * rateScaleFac
local scale_r = -6
local pist_rate = 3 * rateScaleFac
local pist_scale = 9
local rate_clamp = 2 * rateScaleFac
local walkIntensitySmooth, breathIntensitySmooth = 0, 0
local walkRate = 160 / 60 * TAU / 1.085 / 2 * rateScaleFac --steps are at 160bpm at default velocity, then divide that by 60 for per-second, multiply by TAU for trig, divided by default walk rate
local zVelocitySmooth = 0
local xVelocity, xVelocitySmooth = 0, 0
local gunbob_intensity_cvar = GetConVar("cl_tfa_gunbob_intensity")
local gunbob_intensity = 0
SWEP.VMOffsetWalk = Vector(0.5, -0.5, -0.5)
SWEP.footstepTotal = 0
SWEP.footstepTotalTarget = 0

local function l_Lerp(t, a, b)
	if t <= 0 then return a end
	if t >= 1 then return b end
	return a + (b - a) * t
end

local sin, cos, sqrt, abs, min, max = math.sin, math.cos, math.sqrt, math.abs, math.min, math.max
local gauche = math.pi / 3
-- WalkPos et WalkPosLagged de l'original
local wpx, wpy, wlx, wly = 0, 0, 0, 0

-- SUNSET PERF 22/12/2026 : balancement de la respiration, de la marche et du saut, en nombres (voir client/viewmodel.lua). La pose
-- est dans le repere de l'arme : x = droite, y = avant, z = haut, donc « pos + droite * n » est « x + n ».
function SWEP:SunsetWalkBob(self2, owner, px, py, pz, ax, ay, az, breathIntensity, walkIntensity, rate, delta, vx, vy, vz, v2d)
	rate = min(rate or 0.5, rate_clamp)
	gunbob_intensity = gunbob_intensity_cvar:GetFloat()

	local flip_v = self2.ViewModelFlip and -1 or 1
	local ti = self2.ti + delta * rate
	self2.ti = ti

	if self2.SprintStyle == nil then
		if self2.GetStatL(self, "SprintViewModelAngle") and self2.GetStatL(self, "SprintViewModelAngle").x > 5 then
			self2.SprintStyle = 1
		else
			self2.SprintStyle = 0
		end
	end

	--preceding calcs
	walkIntensitySmooth = l_Lerp(delta * 10 * rateScaleFac, walkIntensitySmooth, walkIntensity)
	breathIntensitySmooth = l_Lerp(delta * 10 * rateScaleFac, breathIntensitySmooth, breathIntensity)
	if walkIntensity == 0 and walkIntensitySmooth < 0.000001 then walkIntensitySmooth = 0 end

	zVelocitySmooth = l_Lerp(delta * 7 * rateScaleFac, zVelocitySmooth, vz)
	if vz == 0 and abs(zVelocitySmooth) < 0.01 then zVelocitySmooth = 0 end

	-- vitesse vers la droite de la vue, a plat
	xVelocity = 0

	if v2d > 0 then
		local ep, ey, er = owner:EyeAngles():Unpack()
		local _, _, _, lx, ly = self2.SunsetAxes(ep, ey, er)
		local n = sqrt(lx * lx + ly * ly)
		if n > 0 then xVelocity = -(vx * lx + vy * ly) / n end
	end

	xVelocitySmooth = l_Lerp(delta * 5 * rateScaleFac, xVelocitySmooth, xVelocity)

	--multipliers
	breathIntensity = breathIntensitySmooth * gunbob_intensity * 1.5
	walkIntensity = walkIntensitySmooth * gunbob_intensity * 1.5

	--breathing / walking while ADS
	local breatheMult2 = math.Clamp((self2.IronSightsProgressUnpredicted2 or self2.GetIronSightsProgress(self)), 0, 1)
	local breatheMult1 = 1 - breatheMult2

	local phase = ti * walkRate
	local s = sin(phase)

	px = px + ((s - cos(phase)) * 0.2 * breatheMult1 + cos(phase / 2) * 0.6 * breatheMult2) * flip_v * breathIntensity
	pz = pz + s * (0.5 * breatheMult1 + 0.3 * breatheMult2) * breathIntensity

	--walk anims, danny method because i just can't
	local k = delta * 5 * rateScaleFac

	if walkIntensity ~= 0 then
		local n = gunbob_intensity * walkIntensity

		wpx = l_Lerp(k, wpx, -sin(phase * 0.5) * n)
		wpy = l_Lerp(k, wpy, s / 1.5 * n)
		wlx = l_Lerp(k, wlx, -sin(phase * 0.5 + gauche) * n)
		wly = l_Lerp(k, wly, sin(phase + gauche) / 1.5 * n)
	elseif abs(wpx) + abs(wpy) + abs(wlx) + abs(wly) > 0.00001 then
		wpx, wpy, wlx, wly = l_Lerp(k, wpx, 0), l_Lerp(k, wpy, 0), l_Lerp(k, wlx, 0), l_Lerp(k, wly, 0)
	else
		wpx, wpy, wlx, wly = 0, 0, 0, 0
	end

	px = px + wpx * 0.33
	pz = pz + wpy * 0.25

	--constant offset
	if walkIntensitySmooth ~= 0 then
		local mx, my, mz = self2.VMOffsetWalk:Unpack()
		px = px + mx * walkIntensitySmooth * flip_v
		py = py + my * walkIntensitySmooth
		pz = pz + mz * walkIntensitySmooth
	end

	local tourne = wpx ~= 0 or wlx ~= 0 or wly ~= 0
	local roulis = 0

	if tourne or zVelocitySmooth ~= 0 then
		local fx, fy, fz, lx, ly, lz, ux, uy, uz = self2.SunsetAxes(ax, ay, az)

		--jumping
		if zVelocitySmooth ~= 0 then
			local trigX = -math.Clamp(zVelocitySmooth / 200, -1, 1) * math.pi / 2
			local jumpIntensity = (3 + math.Clamp(abs(zVelocitySmooth) - 100, 0, 200) / 200 * 4) * (1 - (self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self)) * 0.8)
			local saut = sin(trigX) * scale_r * jumpIntensity * 0.4
			local droite, bas = saut * 0.1 * flip_v, saut * 0.1

			px = px - lx * droite - ux * bas
			py = py - ly * droite - uy * bas
			pz = pz - lz * droite - uz * bas
			roulis = saut * flip_v
		end

		-- trois rotations autour des axes de depart (droite, haut, avant) : les memes, prises dans l'ordre inverse autour des axes
		-- de l'arme
		if tourne then
			lx, ly, lz, ux, uy, uz = self2.SunsetTourneAvant(lx, ly, lz, ux, uy, uz, wpx)
			fx, fy, fz, lx, ly, lz = self2.SunsetTourneHaut(fx, fy, fz, lx, ly, lz, wlx)
			fx, fy, fz, ux, uy, uz = self2.SunsetTourneDroite(fx, fy, fz, ux, uy, uz, -wly)
			ax, ay, az = self2.SunsetAngles(fx, fy, fz, lx, ly, lz, uz)
		end
	end

	--rolling with horizontal motion
	local xVelocityClamped = xVelocitySmooth

	if abs(xVelocityClamped) > 200 then
		local sign = (xVelocityClamped < 0) and -1 or 1
		xVelocityClamped = (sqrt((abs(xVelocityClamped) - 200) / 50) * 50 + 200) * sign
	end

	-- tourner autour de son propre axe avant = ajouter au roulis
	return px, py, pz, ax, ay, az + roulis + xVelocityClamped * 0.04 * flip_v
end

-- rien dans la base n'appelle plus les deux fonctions suivantes : gardees pour une arme qui les appellerait
function SWEP:WalkBob(pos, ang, breathIntensity, walkIntensity, rate, ftv)
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end

	local owner = ENTITY.GetOwner(self)
	local vx, vy, vz = owner:GetVelocity():Unpack()
	local px, py, pz = pos:Unpack()
	local ax, ay, az = ang:Unpack()

	px, py, pz, ax, ay, az = self2.SunsetWalkBob(self, self2, owner, px, py, pz, ax, ay, az, breathIntensity, walkIntensity, rate, ftv, vx, vy, vz, sqrt(vx * vx + vy * vy))
	pos:SetUnpacked(px, py, pz)
	ang:SetUnpacked(ax, ay, az)

	return pos, ang
end

function SWEP:SprintBob(pos, ang, intensity, origPos, origAng)
	local self2 = GetTable(self)
	if not IsValid(ENTITY.GetOwner(self)) or not gunbob_intensity then return pos, ang end
	local flip_v = self2.ViewModelFlip and -1 or 1

	-- SUNSET PERF 30/10/2026 : appelee 2 fois par image (GetViewModelPosition) : EyeAngles, les 3 axes
	-- de ang et les 3 axes de la vue (jamais lus) faisaient 7 objets par appel, meme sans sprint.
	-- Les axes de ang et la vue ne sont lus que dans la branche "else" ci-dessous, avant toute
	-- modification de ang : lus au debut de cette branche (memes valeurs). Les 3 axes de la vue
	-- (playerUp/Right/Forward) n'etaient lus nulle part : retires.
	local eyeAngles, localUp, localRight, localForward

	intensity = intensity * gunbob_intensity * 1.5
	gunbob_intensity = gunbob_intensity_cvar:GetFloat()

	if intensity > 0.005 then
		if self2.SprintStyle == 1 then
			local intensity3 = math.max(intensity - 0.3, 0) / (1 - 0.3)
			ang:RotateAroundAxis(ang:Up(), math.sin(self2.ti * pist_rate) * pist_scale * intensity3 * 0.33 * 0.75)
			ang:RotateAroundAxis(ang:Forward(), math.sin(self2.ti * pist_rate) * pist_scale * intensity3 * 0.33 * -0.25)
			pos:Add(ang:Forward() * math.sin(self2.ti * pist_rate * 2 + math.pi) * pist_scale * -0.1 * intensity3 * 0.4)
			pos:Add(ang:Right() * math.sin(self2.ti * pist_rate) * pist_scale * 0.15 * intensity3 * 0.33 * 0.2)
		else
			eyeAngles = ENTITY.GetOwner(self):EyeAngles()
			localUp = ang:Up()
			localRight = ang:Right()
			localForward = ang:Forward()

			pos:Add(localUp * math.sin(self2.ti * rate_up + math.pi) * scale_up * intensity * 0.33)
			pos:Add(localRight * math.sin(self2.ti * rate_right) * scale_right * intensity * flip_v * 0.33)
			pos:Add(eyeAngles:Forward() * math.max(math.sin(self2.ti * rate_forward_view), 0) * scale_forward_view * intensity * 0.33)
			pos:Add(eyeAngles:Right() * math.sin(self2.ti * rate_right_view) * scale_right_view * intensity * flip_v * 0.33)

			ang:RotateAroundAxis(localRight, math.sin(self2.ti * rate_p + math.pi) * scale_p * intensity * 0.33)
			pos:Add(-localUp * math.sin(self2.ti * rate_p + math.pi) * scale_p * 0.1 * intensity * 0.33)

			ang:RotateAroundAxis(localUp, math.sin(self2.ti * rate_y) * scale_y * intensity * flip_v * 0.33)
			pos:Add(localRight * math.sin(self2.ti * rate_y) * scale_y * 0.1 * intensity * flip_v * 0.33)

			ang:RotateAroundAxis(localForward, math.sin(self2.ti * rate_r) * scale_r * intensity * flip_v * 0.33)
			pos:Add(localRight * math.sin(self2.ti * rate_r) * scale_r * 0.05 * intensity * flip_v * 0.33)
			pos:Add(localUp * math.sin(self2.ti * rate_r) * scale_r * 0.1 * intensity * 0.33)
		end
	end

	return pos, ang
end

local cv_customgunbob = GetConVar("cl_tfa_gunbob_custom")
local fac, bscale

function SWEP:UpdateEngineBob()
	local self2 = GetTable(self)

	if cv_customgunbob:GetBool() then
		self2.BobScale = 0
		self2.SwayScale = 0

		return
	end

	local isp = self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self)
	local wpr = self2.WalkProgressUnpredicted or self2.GetWalkProgress(self)
	local spr = self2.GetSprintProgress(self)

	fac = gunbob_intensity_cvar:GetFloat() * ((1 - isp) * 0.85 + 0.15)
	bscale = fac

	if spr > 0.005 then
		bscale = bscale * l_Lerp(spr, 1, self2.SprintBobMult)
	elseif wpr > 0.005 then
		bscale = bscale * l_Lerp(wpr, 1, l_Lerp(isp, self2.WalkBobMult, self2.WalkBobMult_Iron or self2.WalkBobMult))
	end

	self2.BobScale = bscale
	self2.SwayScale = fac
end

