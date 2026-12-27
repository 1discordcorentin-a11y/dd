-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/viewmodel.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable, GetOwner = ENTITY.GetTable, ENTITY.GetOwner

--[[ POSE DE L'ARME A LA PREMIERE PERSONNE (SUNSET PERF 22/12/2026)
	Avant : une centaine de Vector et d'Angle par image, trois rotations par le moteur pour chaque balancement, une vingtaine de
	reglages (convars) relus un par un avec leurs bornes, et un tir de rayon vers le mur d'en face a chaque image.
	Maintenant :
	- tout le calcul est fait avec des nombres simples (memes formules, dans le meme ordre) ;
	- les reglages de l'arme (positions de visee, de course, de rangement...) sont relus quand une stat change, et toutes les 0,5 s ;
	- les reglages du joueur (convars) sont relus 4 fois par seconde ;
	- le mur d'en face est cherche toutes les 0,05 s tant qu'il est loin, a chaque image des qu'il est pres ;
	- le moteur demande deux fois la meme place par image : la 2e fois, le resultat est redonne tel quel.
]]

local vector_origin = Vector()
local angle_zero = Angle()

local Vector = Vector
local Angle = Angle
local math = math
local LerpVector = LerpVector
local RealTime, FrameNumber = RealTime, FrameNumber

local sin, cos, atan2, sqrt, abs, min, max = math.sin, math.cos, math.atan2, math.sqrt, math.abs, math.min, math.max
local RAD, DEG = math.pi / 180, 180 / math.pi

local sv_cheats = GetConVar("sv_cheats")
local host_timescale = GetConVar("host_timescale")

local cv_fov = GetConVar("fov_desired")
local cl_vm_nearwall = GetConVar("cl_tfa_viewmodel_nearwall")

local cl_tfa_viewmodel_offset_x = GetConVar("cl_tfa_viewmodel_offset_x")
local cl_tfa_viewmodel_offset_y = GetConVar("cl_tfa_viewmodel_offset_y")
local cl_tfa_viewmodel_offset_z = GetConVar("cl_tfa_viewmodel_offset_z")
local cl_tfa_viewmodel_centered = GetConVar("cl_tfa_viewmodel_centered")

local cl_tfa_viewmodel_vp_enabled = GetConVar("cl_tfa_viewmodel_vp_enabled")
local cl_tfa_viewmodel_vp_pitch = GetConVar("cl_tfa_viewmodel_vp_pitch")
local cl_tfa_viewmodel_vp_pitch_is = GetConVar("cl_tfa_viewmodel_vp_pitch_is")
local cl_tfa_viewmodel_vp_vertical = GetConVar("cl_tfa_viewmodel_vp_vertical")
local cl_tfa_viewmodel_vp_vertical_is = GetConVar("cl_tfa_viewmodel_vp_vertical_is")
local cl_tfa_viewmodel_vp_max_vertical = GetConVar("cl_tfa_viewmodel_vp_max_vertical")
local cl_tfa_viewmodel_vp_max_vertical_is = GetConVar("cl_tfa_viewmodel_vp_max_vertical_is")
local cl_tfa_viewmodel_vp_yaw = GetConVar("cl_tfa_viewmodel_vp_yaw")
local cl_tfa_viewmodel_vp_yaw_is = GetConVar("cl_tfa_viewmodel_vp_yaw_is")

local sv_tfa_recoil_legacy = GetConVar("sv_tfa_recoil_legacy")

local cv_customgunbob = GetConVar("cl_tfa_gunbob_custom")
local gunswaycvar = GetConVar("cl_tfa_gunbob_intensity")
local gunswayinvertcvar = GetConVar("cl_tfa_gunbob_invertsway")
local sv_tfa_weapon_weight = GetConVar("sv_tfa_weapon_weight")

local cl_vm_flip_cv = GetConVar("cl_tfa_viewmodel_flip")
local fovmod_add = GetConVar("cl_tfa_viewmodel_offset_fov")
local fovmod_mult = GetConVar("cl_tfa_viewmodel_multiplier_fov")

local function Lerp(t, a, b)
	return a + (b - a) * t
end

local function Clamp(a, b, c)
	if a < b then return b end
	if a > c then return c end
	return a
end

local function Ecart(a, b) -- math.AngleDifference
	return (a - b + 180) % 360 - 180
end

local function GetClampedCVarFloat(cvar)
	return Clamp(cvar:GetFloat(), cvar:GetMin(), cvar:GetMax())
end

-- reglages du joueur
local R = {fin = -1}

local function LireReglages(t)
	R.fin = t + 0.25

	R.bob = cv_customgunbob:GetBool()
	R.centre = cl_tfa_viewmodel_centered:GetBool()
	R.mur = cl_vm_nearwall:GetBool()
	R.retourne = cl_vm_flip_cv:GetBool()

	R.ox = GetClampedCVarFloat(cl_tfa_viewmodel_offset_x)
	R.oy = GetClampedCVarFloat(cl_tfa_viewmodel_offset_y)
	R.oz = GetClampedCVarFloat(cl_tfa_viewmodel_offset_z)
	R.fovPlus = GetClampedCVarFloat(fovmod_add)
	R.fovFois = GetClampedCVarFloat(fovmod_mult)

	R.recul = not sv_tfa_recoil_legacy:GetBool() and cl_tfa_viewmodel_vp_enabled:GetBool()
	R.vpp = GetClampedCVarFloat(cl_tfa_viewmodel_vp_pitch)
	R.vppis = GetClampedCVarFloat(cl_tfa_viewmodel_vp_pitch_is)
	R.vpy = GetClampedCVarFloat(cl_tfa_viewmodel_vp_yaw)
	R.vpyis = GetClampedCVarFloat(cl_tfa_viewmodel_vp_yaw_is)
	R.vpv = GetClampedCVarFloat(cl_tfa_viewmodel_vp_vertical)
	R.vpvis = GetClampedCVarFloat(cl_tfa_viewmodel_vp_vertical_is)
	R.vpm = GetClampedCVarFloat(cl_tfa_viewmodel_vp_max_vertical)
	R.vpmis = GetClampedCVarFloat(cl_tfa_viewmodel_vp_max_vertical_is)

	R.intensite = gunswaycvar:GetFloat()
	R.sway = GetClampedCVarFloat(gunswaycvar) * 3
	if gunswayinvertcvar:GetBool() then R.sway = -R.sway end
	R.poids = sv_tfa_weapon_weight:GetBool()
end

--[[ Rotations en nombres : f = avant, l = gauche, u = haut (les trois axes d'un Angle, comme le moteur). La droite est -l. ]]
local function Axes(p, y, r)
	p, y, r = p * RAD, y * RAD, r * RAD
	local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)

	return cp * cy, cp * sy, -sp,
		sr * sp * cy - cr * sy, sr * sp * sy + cr * cy, sr * cp,
		cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
end

-- ang:RotateAroundAxis(ang:Right(), a) : rend avant et haut
local function TourneDroite(fx, fy, fz, ux, uy, uz, a)
	if a == 0 then return fx, fy, fz, ux, uy, uz end
	local c, s = cos(a * RAD), sin(a * RAD)

	return fx * c + ux * s, fy * c + uy * s, fz * c + uz * s, ux * c - fx * s, uy * c - fy * s, uz * c - fz * s
end

-- ang:RotateAroundAxis(ang:Up(), a) : rend avant et gauche
local function TourneHaut(fx, fy, fz, lx, ly, lz, a)
	if a == 0 then return fx, fy, fz, lx, ly, lz end
	local c, s = cos(a * RAD), sin(a * RAD)

	return fx * c + lx * s, fy * c + ly * s, fz * c + lz * s, lx * c - fx * s, ly * c - fy * s, lz * c - fz * s
end

-- ang:RotateAroundAxis(ang:Forward(), a) : rend gauche et haut
local function TourneAvant(lx, ly, lz, ux, uy, uz, a)
	if a == 0 then return lx, ly, lz, ux, uy, uz end
	local c, s = cos(a * RAD), sin(a * RAD)

	return lx * c + ux * s, ly * c + uy * s, lz * c + uz * s, ux * c - lx * s, uy * c - ly * s, uz * c - lz * s
end

local function Angles(fx, fy, fz, lx, ly, lz, uz)
	local d = sqrt(fx * fx + fy * fy)

	if d > 0.001 then
		return atan2(-fz, d) * DEG, atan2(fy, fx) * DEG, atan2(lz, uz) * DEG
	end

	return atan2(-fz, d) * DEG, atan2(-lx, ly) * DEG, 0
end

SWEP.SunsetAxes, SWEP.SunsetAngles = Axes, Angles -- aussi pour client/bobcode.lua
SWEP.SunsetTourneDroite, SWEP.SunsetTourneHaut, SWEP.SunsetTourneAvant = TourneDroite, TourneHaut, TourneAvant

function SWEP:AirWalkScale()
	return (GetTable(self).OwnerIsValid(self) and GetOwner(self):IsOnGround()) and 1 or 0.2
end

SWEP.OldPos = Vector(0, 0, 0)
SWEP.OldAng = Angle(0, 0, 0)

-- balancement de l'arme quand la vue tourne (calcule une fois par image par SunsetSway)
local eyeP, eyeY, eyeR
local motion, counterMotion = Angle(), Angle()
local motionP, motionY, motionR, counterR = 0, 0, 0, 0
local sway_neg, sway_somme = Angle(), Angle()

-- « Sway » : la partie qui avance avec le temps
function SWEP:SunsetSway(ftv)
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return end

	local t = RealTime()
	if t >= R.fin then LireReglages(t) end

	local owner = GetOwner(self)
	local p, y, r = owner:EyeAngles():Unpack()
	local vp, vy = owner:GetViewPunchAngles():Unpack()
	p, y = p - vp, y - vy

	local ap, ay, ar = eyeP or p, eyeY or y, eyeR or r
	eyeP, eyeY, eyeR = p, y, r

	-- vue immobile et arme deja revenue en place : rien ne bouge
	if p == ap and y == ay and r == ar and motionP == 0 and motionY == 0 and motionR == 0 and counterR == 0 then return end

	local poids = R.poids and self2.GetStatL(self, "RegularMoveSpeedMultiplier") or 1
	local wiggleFactor = (1 - poids) / 0.6 + 0.15
	local swayRate = math.pow(poids, 1.5) * 10
	local rft = Clamp(ftv, 0.001, 1 / 20)
	local k = (1.1 - min((abs(motionP) + abs(motionY) + abs(motionR)) / 20, 1)) / rft / 120

	--calculate motions, based on Juckey's methods
	sway_neg:SetUnpacked(-motionP, -motionY, -motionR)
	counterMotion = LerpAngle(rft * (swayRate * (0.75 + max(0, 0.5 - wiggleFactor))), counterMotion, sway_neg)
	-- si LerpAngle rendait son 3e argument tel quel (fraction > 1), on garde une copie a nous
	if rawequal(counterMotion, sway_neg) then counterMotion = Angle(sway_neg) end

	local cp, cy, cr = counterMotion:Unpack()
	sway_somme:SetUnpacked(Ecart(p, ap) * k + Ecart(motionP, -cp), Ecart(y, ay) * k + Ecart(motionY, -cy), Ecart(r, ar) * k)
	motion = LerpAngle(rft * swayRate, motion, sway_somme)
	if rawequal(motion, sway_somme) then motion = Angle(sway_somme) end

	motionP, motionY, motionR = motion:Unpack()
	counterR = cr

	if abs(motionP) + abs(motionY) + abs(motionR) + abs(cp) + abs(cy) + abs(cr) < 0.00001 then
		motionP, motionY, motionR, counterR = 0, 0, 0, 0
		motion, counterMotion = Angle(), Angle()
	end
end

-- resultat donne au moteur a la derniere demande
local dArme, dPose, dImage, dox, doy, doz, dop, doy2, dor, dis, dspr
local dx, dy, dz, dp, dya, dr

local pist_rate, pist_scale = 6, 9
local rate_up, scale_up, rate_right, scale_right = 12, 0.5, 6, -0.5
local rate_forward_view, scale_forward_view, rate_right_view, scale_right_view = 6, 0.35, 6, -1
local rate_p, scale_p, rate_y, scale_y, rate_r, scale_r = 12, 3, 6, 6, 6, -6

-- place et angle de l'arme a partir de ceux de l'oeil : pose de l'arme, balancement (Sway), course (SprintBob)
local function Placer(self, self2, pose, ox, oy, oz, op, oya, oro, is, spr)
	local fx, fy, fz, lx, ly, lz, ux, uy, uz = Axes(op, oya, oro)

	fx, fy, fz, ux, uy, uz = TourneDroite(fx, fy, fz, ux, uy, uz, pose.p)
	fx, fy, fz, lx, ly, lz = TourneHaut(fx, fy, fz, lx, ly, lz, pose.ya)
	lx, ly, lz, ux, uy, uz = TourneAvant(lx, ly, lz, ux, uy, uz, pose.r)

	local a, b, c = pose.x, pose.y, pose.z
	local x = ox - lx * a + fx * b + ux * c
	local y = oy - ly * a + fy * b + uy * c
	local z = oz - lz * a + fz * b + uz * c

	if R.bob then
		local fac = R.sway * ((1 - is) * 0.85 + 0.15)
		local flip = self2.ViewModelFlip and -1 or 1

		if motionP ~= 0 or motionY ~= 0 or counterR ~= 0 then
			local comp = 0.2 + 0.2 * is

			a = -motionY * comp * 0.66 * fac * flip --compensate position for yaw
			b = -motionP * comp * fac --compensate position for pitch
			x = x - lx * a + ux * b
			y = y - ly * a + uy * b
			z = z - lz * a + uz * b

			fx, fy, fz, ux, uy, uz = TourneDroite(fx, fy, fz, ux, uy, uz, motionP * fac)
			fx, fy, fz, lx, ly, lz = TourneHaut(fx, fy, fz, lx, ly, lz, -motionY * 0.66 * fac * flip)
			lx, ly, lz, ux, uy, uz = TourneAvant(lx, ly, lz, ux, uy, uz, counterR * 0.5 * fac * flip)
		end

		local intensity = spr * self2.SprintBobMult * R.intensite * 1.5

		if intensity > 0.005 and ENTITY.IsValid(GetOwner(self)) then
			local ti = self2.ti

			if self2.SprintStyle == 1 then
				local intensity3 = max(intensity - 0.3, 0) / (1 - 0.3)
				local s = sin(ti * pist_rate) * pist_scale * intensity3

				fx, fy, fz, lx, ly, lz = TourneHaut(fx, fy, fz, lx, ly, lz, s * 0.33 * 0.75)
				lx, ly, lz, ux, uy, uz = TourneAvant(lx, ly, lz, ux, uy, uz, s * 0.33 * -0.25)

				a = sin(ti * pist_rate * 2 + math.pi) * pist_scale * -0.1 * intensity3 * 0.4
				b = s * 0.15 * 0.33 * 0.2
				x = x + fx * a - lx * b
				y = y + fy * a - ly * b
				z = z + fz * a - lz * b
			else
				local ep, ey, er = GetOwner(self):EyeAngles():Unpack()
				local efx, efy, efz, elx, ely, elz = Axes(ep, ey, er)
				local k = intensity * 0.33
				local sp, sy, sr = sin(ti * rate_p + math.pi) * scale_p, sin(ti * rate_y) * scale_y, sin(ti * rate_r) * scale_r

				a = sin(ti * rate_up + math.pi) * scale_up * k - sp * 0.1 * k + sr * 0.1 * k -- vers le haut de l'arme
				b = (sin(ti * rate_right) * scale_right + sy * 0.1 + sr * 0.05) * k * flip -- vers sa droite
				c = max(sin(ti * rate_forward_view), 0) * scale_forward_view * k -- vers l'avant de la vue
				local d = sin(ti * rate_right_view) * scale_right_view * k * flip -- vers la droite de la vue

				x = x + ux * a - lx * b + efx * c - elx * d
				y = y + uy * a - ly * b + efy * c - ely * d
				z = z + uz * a - lz * b + efz * c - elz * d

				-- trois rotations autour des axes de depart (droite, haut, avant) : les memes, prises dans l'ordre inverse autour
				-- des axes de l'arme
				lx, ly, lz, ux, uy, uz = TourneAvant(lx, ly, lz, ux, uy, uz, sr * k * flip)
				fx, fy, fz, lx, ly, lz = TourneHaut(fx, fy, fz, lx, ly, lz, sy * k * flip)
				fx, fy, fz, ux, uy, uz = TourneDroite(fx, fy, fz, ux, uy, uz, sp * k)
			end
		end
	end

	return x, y, z, Angles(fx, fy, fz, lx, ly, lz, uz)
end

function SWEP:GetViewModelPosition(opos, oang, ...)
	local self2 = GetTable(self)
	local pose = self2.SunsetPose

	if not pose then return opos, oang end

	local ox, oy, oz = opos:Unpack()
	local op, oya, oro = oang:Unpack()
	local is = self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self) or 0
	local spr = self2.SprintProgressUnpredicted3 or self2.SprintProgressUnpredicted or self2.GetSprintProgress(self)
	local image = FrameNumber()

	if dPose ~= pose.n or dArme ~= self or dImage ~= image or ox ~= dox or oy ~= doy or oz ~= doz or op ~= dop or oya ~= doy2 or oro ~= dor or is ~= dis or spr ~= dspr then
		dArme, dPose, dImage, dox, doy, doz, dop, doy2, dor, dis, dspr = self, pose.n, image, ox, oy, oz, op, oya, oro, is, spr
		dx, dy, dz, dp, dya, dr = Placer(self, self2, pose, ox, oy, oz, op, oya, oro, is, spr)
	end

	local npos, nang = Vector(dx, dy, dz), Angle(dp, dya, dr)

	local pos = self2.SightsAttPos
	if not pos then return npos, nang end

	-- visee calculee d'apres le modele (ProceduralSight)
	local ang = Angle(self2.SightsAttAng)
	local ofpos, ofang = WorldToLocal(npos, nang, opos, oang)

	self2.OldPos = npos
	self2.OldAng = nang

	if self2.IronSightsProgressUnpredicted > 0.005 then
		local _opos, _oang = opos * 1, oang * 1

		-- tfa base vm offset
		local right, up, fwd = _oang:Right(), _oang:Up(), _oang:Forward()

		_opos = _opos - ofpos.y * right + ofpos.x * fwd + ofpos.z * up
		_oang:RotateAroundAxis(fwd, ofang.r)
		_oang:RotateAroundAxis(right, -ofang.p)
		_oang:RotateAroundAxis(up, ofang.y)

		-- sight offset

		_oang:RotateAroundAxis(_oang:Forward(), -ang.r)
		_oang:RotateAroundAxis(_oang:Right(), ang.p)
		_oang:RotateAroundAxis(_oang:Up(), -ang.y)

		right, up, fwd = _oang:Right(), _oang:Up(), _oang:Forward()

		_opos = _opos - pos.x * fwd + pos.y * right - pos.z * up

		self2.OldPos = LerpVector(self2.IronSightsProgressUnpredicted, npos, _opos)
		self2.OldAng = LerpAngle(self2.IronSightsProgressUnpredicted, nang, _oang)
	end

	return self2.OldPos, self2.OldAng
end

function SWEP:CalculateViewModelFlip()
	local self2 = GetTable(self)

	if self2.ViewModelFlipDefault == nil then
		self2.ViewModelFlipDefault = self2.ViewModelFlip
	end

	local t = RealTime()
	if t >= R.fin then LireReglages(t) end

	local shouldflip = self2.ViewModelFlipDefault

	if R.retourne then
		shouldflip = not self2.ViewModelFlipDefault
	end

	if self2.ViewModelFlip ~= shouldflip then
		self2.ViewModelFlip = shouldflip
	end

	self2.ViewModelFOV_OG = self2.ViewModelFOV_OG or self2.ViewModelFOV

	local ironSightsProgress = TFA.Cosine(self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self))
	local fov = self2.ViewModelFOV_OG

	if ironSightsProgress ~= 0 then
		local cam_fov = self2.LastTranslatedFOV or cv_fov:GetInt() or 90
		local iron_add = cam_fov * (1 - 90 / cam_fov) * max(1 - self2.GetStatL(self, "Secondary.OwnerFOV", 90) / 90, 0)

		self2.ViewModelFOV = Lerp(ironSightsProgress, fov, self2.GetStatL(self, "Secondary.ViewModelFOV", fov)) * R.fovFois + R.fovPlus + iron_add * ironSightsProgress
	else
		self2.ViewModelFOV = fov * R.fovFois + R.fovPlus
	end
end

function SWEP:UpdateWeaponLength()
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	local vm = self2.OwnerViewModel
	local mzpos = self2.GetMuzzlePos(self)
	if not mzpos then return end
	if not mzpos.Pos then return end
	if GetViewEntity and GetViewEntity() ~= GetOwner(self) then return end
	local mzVec = vm:WorldToLocal(mzpos.Pos)
	self2.WeaponLength = abs(mzVec.x)
end

local MUR_PORTEE = 128
local MUR_ATTENTE = 0.05

local nw_res, nw_filtre = {}, {}
local nw_tr = {output = nw_res}

-- arme repoussee par le mur d'en face : ce qu'il faut ajouter a la pose (rien : nil)
local function MurProche(self, self2)
	if not R.mur then return end
	if not self2.OwnerIsValid(self) then return end

	local decal = self2.LastNearWallOffset or 0
	local t = RealTime()

	if decal == 0 and t < (self2.SunsetMurProchain or 0) and t > (self2.SunsetMurProchain or 0) - 1 then return end

	local ply = GetOwner(self)
	local sp = ply:GetShootPos()
	local ep, ey, er = ply:EyeAngles():Unpack()
	local fx, fy, fz, lx, ly, lz, ux, uy, uz = Axes(ep, ey, er)
	local sx, sy, sz = sp:Unpack()
	local fin = Vector(sx + fx * MUR_PORTEE, sy + fy * MUR_PORTEE, sz + fz * MUR_PORTEE)

	nw_filtre[1], nw_filtre[2], nw_filtre[3] = self, ply, nil
	nw_tr.start, nw_tr.endpos, nw_tr.filter = sp, fin, nw_filtre
	util.TraceLine(nw_tr)

	local dist = nw_res.HitPos:Distance(sp)

	if dist < 1 then
		nw_filtre[3] = nw_res.Entity
		util.TraceLine(nw_tr)
		dist = nw_res.HitPos:Distance(sp)
	end

	nw_tr.start, nw_tr.endpos = nil, nil
	nw_filtre[1], nw_filtre[2], nw_filtre[3] = nil, nil, nil

	-- rien dans les 128 unites, et l'arme est deja a sa place
	if decal == 0 and dist > MUR_PORTEE - 0.5 then
		self2.SunsetMurProchain = t + MUR_ATTENTE
		return
	end

	self2.UpdateWeaponLength(self)

	local off = self2.WeaponLength - dist

	if decal == 0 and off <= 0 then
		self2.LastNearWallOffset = 0
		if off < -20 then self2.SunsetMurProchain = t + MUR_ATTENTE end
		return
	end

	local ft = RealFrameTime() * game.GetTimeScale() * (sv_cheats:GetBool() and host_timescale:GetFloat() or 1)

	if off > decal then
		decal = min(decal + max(ft * 66, off * 0.1), off, 34)
	elseif off < decal then
		decal = max(decal - ft * 66, off, 0)
	end

	self2.LastNearWallOffset = decal
	off = TFA.Cosine(decal / 34) * 34
	if off <= 0 then return end

	local is = self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self)
	local nx, ny, nz = self2.NearWallVector:Unpack()
	local mx, my, mz = self2.NearWallVectorADS:Unpack()
	local k = off / 2
	nx, ny, nz = Lerp(is, nx, mx) * k, Lerp(is, ny, my) * k, Lerp(is, nz, mz) * k

	-- de l'arme deplacee au point vise : l'angle a rattraper
	local a = nx * (self2.ViewModelFlip and -1 or 1)
	local hx, hy, hz = nw_res.HitPos:Unpack()
	hx = hx - (sx - lx * a + fx * ny + ux * nz)
	hy = hy - (sy - ly * a + fy * ny + uy * nz)
	hz = hz - (sz - lz * a + fz * ny + uz * nz)

	local p, y

	if hx == 0 and hy == 0 then
		p, y = hz > 0 and 270 or 90, 0
	else
		p, y = atan2(-hz, sqrt(hx * hx + hy * hy)) * DEG, atan2(hy, hx) * DEG
	end

	return nx, ny, nz, -Ecart(p, ep) / 2, Ecart(y, ey) / 2
end

function SWEP:CalculateNearWall(p, a)
	local self2 = GetTable(self)
	local t = RealTime()
	if t >= R.fin then LireReglages(t) end

	local px, py, pz, ax, ay = MurProche(self, self2)

	if px then
		p = p + Vector(px, py, pz)
		a.x = a.x + ax
		a.y = a.y + ay
	end

	return p, a
end

local CalculateNearWallBase = SWEP.CalculateNearWall

-- courbe de Bezier a 9 points (4 fois le depart, le milieu, 4 fois l'arrivee) : poids du depart et du milieu
local function Courbe(t)
	local i = 1 - t
	local i2, t2 = i * i, t * t
	local i4 = i2 * i2

	return i4 * (i4 + 8 * i2 * i * t + 28 * i2 * t2 + 56 * i * t2 * t), 70 * i4 * t2 * t2
end

-- les stats de l'arme qui servent a la pose, en nombres
local tLues = {
	"AdditiveViewModelPosition", "ViewModelPosition", "ViewModelAngle", "CenteredViewModelPosition", "CenteredViewModelAngle",
	"IronSightsPosition", "IronSightsAngle", "SightsPos", "SightsAng", "ProceduralHolsterEnabled", "ProceduralHolsterPosition",
	"ProceduralHolsterAngle", "IsProceduralReloadBased", "Sprint_Mode", "Sights_Mode", "Customize_Mode", "CrouchViewModelPosition",
	"CrouchViewModelAngle", "SprintViewModelPosition", "SprintViewModelAngle", "SafetyPos", "SafetyAng", "BlowbackEnabled",
	"BlowbackVector", "BlowbackAngle", "ViewModelPunchPitchMultiplier", "ViewModelPunchPitchMultiplier_IronSights",
	"ViewModelPunchYawMultiplier", "ViewModelPunchYawMultiplier_IronSights", "ViewModelPunch_MaxVertialOffset",
	"ViewModelPunch_MaxVertialOffset_IronSights", "ViewModelPunch_VertialMultiplier", "ViewModelPunch_VertialMultiplier_IronSights",
	"BreathScale", "IronBobMultWalk"
}

local function Trois(v)
	if v then return v:Unpack() end
end

local function StatsPose(self, self2, t)
	local st = self2.SunsetStPose

	if st and t < st.fin and t > st.fin - 1 and st.gen == self2.SunsetStatsL then return st end

	local L = self2.GetStatL

	if not st then
		st = {}
		self2.SunsetStPose = st
	end

	local ANI = TFA.Enum.LOCOMOTION_ANI

	st.additive = L(self, "AdditiveViewModelPosition")
	st.px, st.py, st.pz = Trois(L(self, "ViewModelPosition"))
	st.ax, st.ay, st.az = Trois(L(self, "ViewModelAngle"))

	st.cx, st.cy, st.cz = Trois(L(self, "CenteredViewModelPosition"))
	st.dx, st.dy, st.dz = Trois(L(self, "CenteredViewModelAngle"))

	st.vx, st.vy, st.vz = Trois(L(self, "IronSightsPosition", self2.SightsPos))
	st.wx, st.wy, st.wz = Trois(L(self, "IronSightsAngle", self2.SightsAng))
	st.v2x, st.v2y, st.v2z = Trois(L(self, "SightsPos", vector_origin))
	st.w2x, st.w2y, st.w2z = Trois(L(self, "SightsAng", vector_origin))

	st.rangement = L(self, "ProceduralHolsterEnabled")
	st.recharge = L(self, "IsProceduralReloadBased")
	st.hx, st.hy, st.hz = Trois(L(self, "ProceduralHolsterPosition"))
	st.ix, st.iy, st.iz = Trois(L(self, "ProceduralHolsterAngle"))

	st.course = L(self, "Sprint_Mode") ~= ANI
	st.visee = L(self, "Sights_Mode") ~= ANI
	st.perso = L(self, "Customize_Mode") ~= ANI

	st.qx, st.qy, st.qz = Trois(L(self, "CrouchViewModelPosition"))
	st.ex, st.ey, st.ez = Trois(L(self, "CrouchViewModelAngle"))

	local sprint_pos, sprint_ang = L(self, "SprintViewModelPosition"), L(self, "SprintViewModelAngle")
	st.sx, st.sy, st.sz = Trois(sprint_pos)
	st.tx, st.ty, st.tz = Trois(sprint_ang)
	st.fx, st.fy, st.fz = Trois(L(self, "SafetyPos", sprint_pos))
	st.gx, st.gy, st.gz = Trois(L(self, "SafetyAng", sprint_ang))

	st.blowback = L(self, "BlowbackEnabled")
	st.bx, st.by, st.bz = Trois(L(self, "BlowbackVector"))
	st.bp, st.bya, st.br = Trois(L(self, "BlowbackAngle") or angle_zero)

	st.vpp, st.vppis = L(self, "ViewModelPunchPitchMultiplier"), L(self, "ViewModelPunchPitchMultiplier_IronSights")
	st.vpy, st.vpyis = L(self, "ViewModelPunchYawMultiplier"), L(self, "ViewModelPunchYawMultiplier_IronSights")
	st.vpm, st.vpmis = L(self, "ViewModelPunch_MaxVertialOffset"), L(self, "ViewModelPunch_MaxVertialOffset_IronSights")
	st.vpv, st.vpvis = L(self, "ViewModelPunch_VertialMultiplier"), L(self, "ViewModelPunch_VertialMultiplier_IronSights")

	st.souffle = L(self, "BreathScale", 0.2)
	st.souffleVise = L(self, "IronBobMultWalk", 0.5)

	-- gardees seulement si toutes ces stats sont fixes (une stat calculee par un accessoire est relue a chaque image)
	local gen, vides = self2.SunsetStatsL, self2.SunsetVidesL
	st.gen, st.fin = gen, t + 0.5

	for i = 1, #tLues do
		local nom = tLues[i]
		if gen[nom] == nil and vides[nom] == nil then st.gen = nil break end
	end

	return st
end

local centered_sprintpos_y, centered_sprintpos_z = -1, 1
local centered_sprintang_x = -15

local nPose = 0

function SWEP:CalculateViewModelOffset(delta)
	local self2 = GetTable(self)
	local t = RealTime()
	if t >= R.fin then LireReglages(t) end

	local st = StatsPose(self, self2, t)
	local Quintic, Cubic = TFA.Quintic, TFA.Cubic
	local flip = self2.ViewModelFlip

	-- place de depart
	local px, py, pz, ax, ay, az

	if st.additive then
		px, py, pz, ax, ay, az = 0, 0, 0, 0, 0, 0
	else
		px, py, pz, ax, ay, az = st.px, st.py, st.pz, st.ax, st.ay, st.az
	end

	-- place « centree » (reglage du joueur, et passage de la hanche a la visee)
	local cx, cy, cz, dax, day, daz

	if st.cx then
		cx, cy, cz, dax, day, daz = st.cx, st.cy, st.cz, st.dx, st.dy, st.dz
	elseif st.vx then
		local v = self2.IronSightsPositionCurrent
		cx, cy, cz = v and v.x or st.vx, py, pz - 3

		if st.wx then
			v = self2.IronSightsAngleCurrent
			dax, day, daz = 0, v and v.y or st.wy, 0
		end
	else
		cx, cy, cz, dax, day, daz = px, py, pz, ax, ay, az
	end

	local stat = self2.GetStatus(self)
	local enRangement = TFA.Enum.HolsterStatus[stat]
	local rechargeProc = TFA.Enum.ReloadStatus[stat] and st.recharge
	local holsterProgress = 0

	if rechargeProc then
		local avance = self2.GetStatusProgress(self)
		holsterProgress = Quintic(Clamp((avance >= 0.5 and (2 - avance * 2) or (avance * 2)), 0, 1))
	elseif st.rangement then
		if TFA.Enum.HolsterStatusFinal[stat] then
			holsterProgress = 1
		elseif enRangement then
			holsterProgress = Quintic(Clamp(self2.GetStatusProgress(self) * 1.1, 0, 1))
		end
	end

	local ironSights = self2.GetIronSights(self)
	local sprintProgress = st.course and Cubic(self2.SprintProgressUnpredicted2 or self2.SprintProgressUnpredicted or self2.GetSprintProgress(self)) or 0
	local safetyProgress = Lerp(sprintProgress, Cubic(self2.SafetyProgressUnpredicted or 0), 0)

	local is = Clamp(
		Lerp(
			max(holsterProgress, sprintProgress, safetyProgress),
			Cubic(self2.IronSightsProgressUnpredicted2 or self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self)),
			0)
		, 0, 1)

	local crouchRatio = Lerp(max(is, holsterProgress, Clamp(sprintProgress * 2, 0, 1), safetyProgress), Quintic(self2.CrouchingRatioUnpredicted or self2.GetCrouchingRatio(self)), 0)

	if crouchRatio > 0.01 then
		px, py, pz = Lerp(crouchRatio, px, st.qx), Lerp(crouchRatio, py, st.qy), Lerp(crouchRatio, pz, st.qz)
		ax, ay, az = Lerp(crouchRatio, ax, st.ex), Lerp(crouchRatio, ay, st.ey), Lerp(crouchRatio, az, st.ez)
	end

	local isCentered = R.centre

	if isCentered then
		px, py, pz = cx, cy, cz
		if dax then ax, ay, az = dax, day, daz end
	end

	if enRangement and st.rangement or rechargeProc then
		local k = flip and -1 or 1

		px, py, pz = Lerp(holsterProgress, px, st.hx * k), Lerp(holsterProgress, py, st.hy), Lerp(holsterProgress, pz, st.hz)
		ax, ay, az = Lerp(holsterProgress, ax, st.ix), Lerp(holsterProgress, ay, st.iy * k), Lerp(holsterProgress, az, st.iz * k)
	end

	if (sprintProgress > 0.01 or safetyProgress > 0.01) and not TFA.Enum.BashStatus[stat] then
		local my, mz, mx = 0, 0, 0
		if isCentered then my, mz, mx = centered_sprintpos_y, centered_sprintpos_z, centered_sprintang_x end

		px, py, pz = Lerp(safetyProgress, px, st.fx), Lerp(safetyProgress, py, st.fy + my), Lerp(safetyProgress, pz, st.fz + mz)
		ax, ay, az = Lerp(safetyProgress, ax, st.gx + mx), Lerp(safetyProgress, ay, st.gy), Lerp(safetyProgress, az, st.gz)

		if st.course then
			px, py, pz = Lerp(sprintProgress, px, st.sx), Lerp(sprintProgress, py, st.sy + my), Lerp(sprintProgress, pz, st.sz + mz)
			ax, ay, az = Lerp(sprintProgress, ax, st.tx + mx), Lerp(sprintProgress, ay, st.ty), Lerp(sprintProgress, az, st.tz)
		end
	end

	if is > 0.02 and st.visee then
		local score = self2.VM_IronPositionScore or 1
		local vx, vy, vz, wx, wy, wz

		if self2.IronSightsPositionCurrent then
			vx, vy, vz = self2.IronSightsPositionCurrent:Unpack()
		elseif st.vx then
			vx, vy, vz = st.vx, st.vy, st.vz
		else
			vx, vy, vz = st.v2x, st.v2y, st.v2z
		end

		if self2.IronSightsAngleCurrent then
			wx, wy, wz = self2.IronSightsAngleCurrent:Unpack()
		elseif st.wx then
			wx, wy, wz = st.wx, st.wy, st.wz
		else
			wx, wy, wz = st.w2x, st.w2y, st.w2z
		end

		if score > 0.04 then
			local a, b = Courbe(is)
			local c = 1 - a - b

			px = px * a + Lerp(score, vx, cx) * b + vx * c
			py = py * a + Lerp(score, vy, cy) * b + vy * c
			pz = pz * a + Lerp(score, vz, cz) * b + vz * c

			if dax then
				local deviate = 30 * score

				if self2.VM_IsScopedIn then
					deviate = -deviate
				end

				if flip then
					deviate = -deviate
				end

				ax = ax * a + dax * score * b + wx * c
				ay = ay * a + day * score * b + wy * c
				az = az * a + (daz * score + deviate) * b + wz * c
			else
				ax, ay, az = Lerp(is, ax, wx), Lerp(is, ay, wy), Lerp(is, az, wz)
			end
		else
			px, py, pz = Lerp(is, px, vx), Lerp(is, py, vy), Lerp(is, pz, vz)
			ax, ay, az = Lerp(is, ax, wx), Lerp(is, ay, wy), Lerp(is, az, wz)
		end
	end

	px = px + R.ox * (1 - is)
	py = py + R.oy * (1 - is)
	pz = pz + R.oz * (1 - is)

	local customizationProgress = Quintic(self2.CustomizingProgressUnpredicted or self2.GetInspectingProgress(self))

	-- SUNSET CUSTOM 24/09/2026 : avec le menu Sunset, la pose vient de client/sunset_custom.lua
	if customizationProgress > 0.01 and st.perso and not (TFA.Sunset and TFA.Sunset.Enabled()) then
		if not self2.InspectPos then
			self2.InspectPos = Vector(self2.InspectPosDef)

			if flip then
				self2.InspectPos.x = self2.InspectPos.x * -1
			end
		end

		if not self2.InspectAng then
			self2.InspectAng = Vector(self2.InspectAngDef)

			if flip then
				self2.InspectAng.y = self2.InspectAngDef.y * -1
				self2.InspectAng.z = self2.InspectAngDef.z * -1
			end
		end

		local x, y, z = self2.GetStatL(self, "InspectPos"):Unpack()
		px, py, pz = Lerp(customizationProgress, px, x), Lerp(customizationProgress, py, y), Lerp(customizationProgress, pz, z)
		x, y, z = self2.GetStatL(self, "InspectAng"):Unpack()
		ax, ay, az = Lerp(customizationProgress, ax, x), Lerp(customizationProgress, ay, y), Lerp(customizationProgress, az, z)
	end

	if self2.CalculateNearWall == CalculateNearWallBase then
		local mx, my, mz, na, nb = MurProche(self, self2)

		if mx then
			px, py, pz = px + mx, py + my, pz + mz
			ax, ay = ax + na, ay + nb
		end
	else
		local p, a = self2.CalculateNearWall(self, Vector(px, py, pz), Vector(ax, ay, az))
		px, py, pz = p:Unpack()
		ax, ay, az = a:Unpack()
	end

	if st.additive then
		px, py, pz = px + st.px, py + st.py, pz + st.pz
		ax, ay, az = ax + st.ax, ay + st.ay, az + st.az
	end

	az = az + -7.5 * (1 - abs(0.5 - is) * 2) * (ironSights and 1 or 0.5) * (flip and 1 or -1) * (self2.VM_IronPositionScore or 1)

	if self2.GetHidden(self) then
		pz = pz - 5
	end

	local recul = self2.BlowbackCurrentRoot

	if st.blowback and recul > 0.01 then
		px, py, pz = px + st.bx * recul, py + st.by * recul, pz + st.bz * recul

		local bp, by, br = self2.BlowbackRandomAngle:Unpack()
		local k = 1 - max(0, is) * .8
		ax = ax + (st.bp + bp * k) * recul
		ay = ay + (st.bya + by * k) * recul
		az = az + (st.br + br * k) * recul
	end

	if R.recul then
		if self2.HasRecoilLUT(self) then
			if not ironSights then
				local p, y = self2.GetRecoilLUTAngle(self):Unpack()

				ax = ax - p / 2 * Lerp(is, st.vpp * R.vpp, st.vppis * R.vppis)
				ay = ay + y / 2 * Lerp(is, st.vpy * R.vpy, st.vpyis * R.vpyis)
			end
		else
			local p, y = self2.GetViewPunchP(self), self2.GetViewPunchY(self)

			if p ~= 0 or y ~= 0 then
				local limite = Lerp(is, st.vpm * R.vpm, st.vpmis * R.vpmis)

				ax = ax - p * Lerp(is, st.vpp * R.vpp, st.vppis * R.vppis)
				ay = ay + y * Lerp(is, st.vpy * R.vpy, st.vpyis * R.vpyis)
				py = py + Clamp(p * Lerp(is, st.vpv * R.vpv, st.vpvis * R.vpvis), -limite, limite)
			end
		end
	end

	local pose = self2.SunsetPose

	if R.bob then
		if not self2.OwnerIsValid(self) then
			self2.SunsetPose = nil
			return
		end

		local owner = GetOwner(self)
		local vx, vy, vz = owner:GetVelocity():Unpack()
		local v2d = sqrt(vx * vx + vy * vy)
		local marche = owner:GetWalkSpeed()

		local intensityWalk = min(v2d / marche, 1) * Lerp(is, self2.WalkBobMult, self2.WalkBobMult_Iron or self2.WalkBobMult)
		local intensityBreath = Lerp(is, st.souffle, st.souffleVise * intensityWalk)
		intensityWalk = (1 - is) * intensityWalk
		local intensityRun = (self2.SprintProgressUnpredicted3 or self2.SprintProgressUnpredicted or self2.GetSprintProgress(self)) * self2.SprintBobMult
		local velocity = max(v2d * self2.AirWalkScale(self) - vz * 0.5, 0)
		local rate = min(max(0.15, sqrt(velocity / owner:GetRunSpeed()) * 1.75), self2.GetSprinting(self) and 5 or 3)

		px, py, pz, ax, ay, az = self2.SunsetWalkBob(self, self2, owner, px, py, pz, ax, ay, az,
			max(intensityBreath - intensityWalk - intensityRun, 0),
			max(intensityWalk - intensityRun, 0), rate, delta, vx, vy, vz, v2d)
	end

	if not pose then
		pose = {}
		self2.SunsetPose = pose
	end

	nPose = nPose + 1
	pose.n = nPose
	pose.x, pose.y, pose.z, pose.p, pose.ya, pose.r = px, py, pz, ax, ay, az
end

-- rien dans la base ne l'appelle plus (SunsetSway et GetViewModelPosition font le travail) : garde pour une arme qui l'appellerait
function SWEP:Sway(pos, ang, ftv)
	local self2 = GetTable(self)
	if not self2.OwnerIsValid(self) then return pos, ang end
	if ftv then self2.SunsetSway(self, ftv) end

	local is = self2.IronSightsProgressUnpredicted or self2.GetIronSightsProgress(self) or 0
	local fac = (R.sway or 0) * ((1 - is) * 0.85 + 0.15)
	local flip = self2.ViewModelFlip and -1 or 1
	local comp = 0.2 + 0.2 * is
	local right = ang:Right()

	pos:Add(right * (-motionY * comp * 0.66 * fac * flip)) --compensate position for yaw
	pos:Add(ang:Up() * (-motionP * comp * fac)) --compensate position for pitch
	ang:RotateAroundAxis(right, motionP * fac)
	ang:RotateAroundAxis(ang:Up(), -motionY * 0.66 * fac * flip)
	ang:RotateAroundAxis(ang:Forward(), counterR * 0.5 * fac * flip)

	return pos, ang
end

local mirror = Matrix()

hook.Add("PostRender", "TFA:CacheSightsPos", function()
	local self = LocalPlayer():GetActiveWeapon()
	if not IsValid(self) then return end
	local self2 = self:GetTable()
	if not self2.IsTFAWeapon then return end
	if not self2.ViewModelFlip then return end

	-- SUNSET PERF 22/12/2026 : tout ce qui suit ne sert qu'a CacheSightsPos (visee procedurale)
	if not self2.GetStat(self, "ProceduralSight", false) then
		self2.SightsAttPos, self2.SightsAttAng = nil, nil
		return
	end

	if not self2.VMIV(self) then return end
	local vm = self2.OwnerViewModel

	self2.SunsetPlanVM = nil -- les accessoires sont reposes sans miroir : plan de dessin a refaire (client/mods.lua)
	self2.ViewModelFlip = false

	vm:SetRenderOrigin(vector_origin)
	vm:SetRenderAngles(angle_zero)

	vm:InvalidateBoneCache()
	vm:SetupBones()

	local ViewModelElements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion)

	if ViewModelElements and self2.HasInitAttachments then
		if not self2.vRenderOrder then
			self:RebuildModsRenderOrder()
		end

		TFA._IncNextSetupBones()

		for index = 1, #self2.vRenderOrder do
			local name = self2.vRenderOrder[index]
			local element = ViewModelElements[name]

			if not element then
				self:RebuildModsRenderOrder()
				break
			end

			if element.type ~= "Model" then goto CONTINUE end

			if element.hide then goto CONTINUE end
			if not element.bone then goto CONTINUE end

			if self2.GetStatL(self, "ViewModelElements." .. name .. ".active") == false then goto CONTINUE end

			local pos, ang = self:GetBoneOrientation(ViewModelElements, element, vm, nil, true)
			if not pos and not element.bonemerge then goto CONTINUE end

			self:PrecacheElement(element, true)

			local model = element.curmodel
			local sprite = element.spritemat

			if IsValid(model) then
				if not element.bonemerge then
					model:SetPos(pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z)
					ang:RotateAroundAxis(ang:Up(), element.angle.y)
					ang:RotateAroundAxis(ang:Right(), element.angle.p)
					ang:RotateAroundAxis(ang:Forward(), element.angle.r)
					model:SetAngles(ang)
					mirror:Identity()
					mirror:Scale(element.size)
					model:EnableMatrix("RenderMultiply", mirror)
				end

				if not self2.VElementsBodygroupsCache[index] then
					self2.VElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
				end

				if self2.VElementsBodygroupsCache[index] then
					for _b = 0, self2.VElementsBodygroupsCache[index] do
						local newbg = self2.GetStatL(self, "ViewModelElements." .. name .. ".bodygroup." .. _b, 0) -- names are not supported, use overridetable

						if model:GetBodygroup(_b) ~= newbg then
							model:SetBodygroup(_b, newbg)
						end
					end
				end

				if element.bonemerge then
					if element.rel and ViewModelElements[element.rel] and IsValid(ViewModelElements[element.rel].curmodel) then
						element.parModel = ViewModelElements[element.rel].curmodel
					else
						element.parModel = self2.OwnerViewModel or self
					end

					if model:GetParent() ~= element.parModel then
						model:SetParent(element.parModel)
					end

					if not model:IsEffectActive(EF_BONEMERGE) then
						model:AddEffects(EF_BONEMERGE)
						model:AddEffects(EF_BONEMERGE_FASTCULL)
						model:SetMoveType(MOVETYPE_NONE)
						model:SetLocalPos(vector_origin)
						model:SetLocalAngles(angle_zero)
					end
				elseif model:IsEffectActive(EF_BONEMERGE) then
					model:RemoveEffects(EF_BONEMERGE)
					model:SetParent(NULL)
				end

				model:InvalidateBoneCache()
				model:SetupBones()
				model.tfa_next_setup_bones = TFA._GetNextSetupBones()
			end

			::CONTINUE::
		end
	end

	self:CacheSightsPos(vm, true)

	vm:SetRenderOrigin()
	vm:SetRenderAngles()

	self.ViewModelFlip = true
	vm:InvalidateBoneCache()
end)

function SWEP:CacheSightsPos(vm, flipped)
	local self2 = GetTable(self)
	self2.SightsAttPos, self2.SightsAttAng = nil, nil

	if not self2.GetStat(self, "ProceduralSight", false) then return end

	local model = vm
	local attname = self2.GetStat(self, "ProceduralSight_VElement")

	if attname then
		if not self2.GetStat(self, "VElements." .. attname .. ".active", false) then return end

		model = self2.VElements[attname].curmodel
	end

	if not IsValid(model) then return end

	local ViewModelElements = self2.GetStatRaw(self, "ViewModelElements", TFA.LatestDataVersion)

	TFA._IncNextSetupBones()

	if self2.GetStat(self, "ProceduralSight_PositionType", TFA.Enum.SIGHTSPOS_ATTACH) == TFA.Enum.SIGHTSPOS_BONE then
		local boneid = self2.GetStat(self, "ProceduralSight_Bone")
		if not boneid then return end

		if type(boneid) == "string" then
			boneid = model:LookupBone(boneid)
		end

		if not boneid or boneid < 0 then return end

		self2.SightsAttPos, self2.SightsAttAng = model:GetBonePosition(boneid)
	else
		local attid = self2.GetStat(self, "ProceduralSight_Attachment")
		if not attid then return end

		if type(attid) == "string" then
			attid = model:LookupAttachment(attid)
		end

		if not attid or attid <= 0 then return end

		local attpos = model:GetAttachment(attid)

		self2.SightsAttPos, self2.SightsAttAng = attpos.Pos, attpos.Ang
	end

	if self2.SightsAttPos and self2.SightsAttAng then
		if not flipped then
			local transform = Matrix()
			transform:Translate(vm:GetPos())
			transform:Rotate(vm:GetAngles())
			transform:Invert()

			transform:Translate(self2.SightsAttPos)
			transform:Rotate(self2.SightsAttAng)

			self2.SightsAttPos, self2.SightsAttAng = transform:GetTranslation(), transform:GetAngles()
		end

		local OffsetPos = self2.GetStatL(self, "ProceduralSight_OffsetPos")

		if OffsetPos then
			if GetConVarNumber("developer") > 0 then -- draw pre-offset pos
				local a, b = LocalToWorld(self2.SightsAttPos, self2.SightsAttAng, vm:GetPos(), vm:GetAngles())

				render.DrawLine(a, a + b:Forward() * 1, Color(127, 0, 0), false)
				render.DrawLine(a, a - b:Right() * 1, Color(0, 127, 0), false)
				render.DrawLine(a, a + b:Up() * 1, Color(0, 0, 127), false)
			end

			self2.SightsAttPos:Add(self2.SightsAttAng:Right() * OffsetPos.x)
			self2.SightsAttPos:Add(self2.SightsAttAng:Forward() * OffsetPos.y)
			self2.SightsAttPos:Add(self2.SightsAttAng:Up() * OffsetPos.z)
		end

		local OffsetAng = self2.GetStatL(self, "ProceduralSight_OffsetAng")

		if OffsetAng then
			self2.SightsAttAng:RotateAroundAxis(self2.SightsAttAng:Right(), OffsetAng.p)
			self2.SightsAttAng:RotateAroundAxis(self2.SightsAttAng:Up(), OffsetAng.y)
			self2.SightsAttAng:RotateAroundAxis(self2.SightsAttAng:Forward(), OffsetAng.r)
		end

		if GetConVarNumber("developer") > 0 then -- draw final pos
			local a, b = LocalToWorld(self2.SightsAttPos, self2.SightsAttAng, vm:GetPos(), vm:GetAngles())

			render.DrawLine(a, a + b:Forward() * 1, Color(255, 0, 0), false)
			render.DrawLine(a, a - b:Right() * 1, Color(0, 255, 0), false)
			render.DrawLine(a, a + b:Up() * 1, Color(0, 0, 255), false)
		end
	end
end
