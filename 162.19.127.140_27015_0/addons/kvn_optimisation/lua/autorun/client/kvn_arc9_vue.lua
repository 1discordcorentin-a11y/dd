-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_arc9_vue.lua


























if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.client = K.client or {}

local function note(nom, ok, detail)
	K.client[nom] = { ok = ok, detail = detail }
end

local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end

local function upvalues(fn)
	local t = {}
	for i = 1, 80 do
		local n, v = debug.getupvalue(fn, i)
		if not n then break end
		t[n] = v
	end
	return t
end

local V = K.arc9Vue or {}
K.arc9Vue = V
V.vrai = V.vrai or {}
local function origine(nom, fn)
	if V.vrai[nom] == nil then V.vrai[nom] = fn end
	return V.vrai[nom]
end

local sin, cos, rad, Clamp, Lerp, pi = math.sin, math.cos, math.rad, math.Clamp, Lerp, math.pi
local ease = math.ease
local FrameTime, RealFrameTime, CurTime, UnPredictedCurTime = FrameTime, RealFrameTime, CurTime, UnPredictedCurTime
local isSingleplayer = game.SinglePlayer()






local function axes(a, F, R, U)
	local p, y, r = a:Unpack()
	p, y = rad(p), rad(y)
	local sp, cp, sy, cy = sin(p), cos(p), sin(y), cos(y)
	if F then F:SetUnpacked(cp * cy, cp * sy, -sp) end
	if R or U then
		r = rad(r)
		local sr, cr = sin(r), cos(r)
		if R then R:SetUnpacked(-sr * sp * cy + cr * sy, -sr * sp * sy - cr * cy, -sr * cp) end
		if U then U:SetUnpacked(cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp) end
	end
end
V.axes = axes


local function ajouter(v, a, s)
	local x, y, z = v:Unpack()
	local ax, ay, az = a:Unpack()
	v:SetUnpacked(x + ax * s, y + ay * s, z + az * s)
end


local function lerpN(a, v1, v2) return v1 + (a * (v2 - v1)) end

local function lerpVecEdit(a, v1, v2)
	local x1, y1, z1 = v1:Unpack()
	local x2, y2, z2 = v2:Unpack()
	v1:SetUnpacked(lerpN(a, x1, x2), lerpN(a, y1, y2), lerpN(a, z1, z2))
end

local AngleDifference = math.AngleDifference
local function lerpAngEdit(a, v1, v2)
	local x1, y1, z1 = v1:Unpack()
	local x2, y2, z2 = v2:Unpack()
	v1:SetUnpacked(x1 + (a * AngleDifference(x2, x1)), y1 + (a * AngleDifference(y2, y1)), z1 + (a * AngleDifference(z2, z1)))
end

local funnyIn = Vector(-1.9, 2, 1.95) * 1
local funnyOut = Vector(1, 1, -0.8) * 1

local function lerpVecFunny(out, a, v1, v2, mode)
	local x1, y1, z1 = v1:Unpack()
	local x2, y2, z2 = v2:Unpack()
	local dx, dy, dz = x2 - x1, y2 - y1, z2 - z1
	local a1 = mode and ease.OutExpo(a) or ease.InQuad(a)
	local a2 = mode and ease.InOutBack(a) or ease.InSine(a)
	local a3 = mode and ease.OutQuad(a) or ease.InSine(a)
	local m1 = sin(3.1415926 * (mode and ease.OutSine(a) or ease.InOutQuad(a)))
	local m2 = sin(3.1415926 * (mode and ease.OutCubic(a * a) or ease.InSine(a)))
	local t = (mode and a or 0) * a
	local ox, oy, oz = funnyOut:Unpack()
	local ix, iy, iz = funnyIn:Unpack()
	local yx, yy, yz = ox + t * (ix - ox), oy + t * (iy - oy), oz + t * (iz - oz)
	out:SetUnpacked(x1 + yx * m1 + (a1 * dx), y1 + yy * m1 + (a2 * dy), z1 + yz * m2 + (a3 * dz))
end

local funnyAngIn = Angle(-3, -2, 8) * 0.85
local funnyAngOut = Angle(1.75, -2, -7) * 0.85

local function lerpAngFunny(out, a, v1, v2, mode)
	local x1, y1, z1 = v1:Unpack()
	local x2, y2, z2 = v2:Unpack()
	local rx, ry, rz = x1 + (a * AngleDifference(x2, x1)), y1 + (a * AngleDifference(y2, y1)), z1 + (a * AngleDifference(z2, z1))
	local m = sin(3.1415926 * (mode and ease.OutSine(a) or ease.InOutQuad(a)))
	local k = mode and 1 or 0
	local ox, oy, oz = funnyAngOut:Unpack()
	local ix, iy, iz = funnyAngIn:Unpack()
	local fx = ox + (k * AngleDifference(ix, ox))
	local fy = oy + (k * AngleDifference(iy, oy))
	local fz = oz + (k * AngleDifference(iz, oz))
	out:SetUnpacked(rx + fx * m, ry + fy * m, rz + fz * m)
end



local rR, rF, rU = Vector(), Vector(), Vector()
local nR, nF, nU = Vector(), Vector(), Vector()




local function rap(pos, ang, point, offset, offsetAng)
	axes(ang, rF, rR, rU)
	local px, py, pz = point:Unpack()
	local Rx, Ry, Rz = rR:Unpack()
	local Fx, Fy, Fz = rF:Unpack()
	local Ux, Uy, Uz = rU:Unpack()
	local vx = px * Rx + py * Fx + pz * Ux
	local vy = px * Ry + py * Fy + pz * Uy
	local vz = px * Rz + py * Fz + pz * Uz
	local op, oy, orr = offsetAng:Unpack()
	ang:RotateAroundAxis(rR, op)
	ang:RotateAroundAxis(rF, orr)
	ang:RotateAroundAxis(rU, oy)
	axes(ang, nF, nR, nU)
	local ox, oyy, oz = offset:Unpack()
	local Rx2, Ry2, Rz2 = nR:Unpack()
	local Fx2, Fy2, Fz2 = nF:Unpack()
	local Ux2, Uy2, Uz2 = nU:Unpack()
	vx = vx + Rx2 * ox + Fx2 * oyy + Ux2 * oz - px * Rx2 - py * Fx2 - pz * Ux2
	vy = vy + Ry2 * ox + Fy2 * oyy + Uy2 * oz - px * Ry2 - py * Fy2 - pz * Uy2
	vz = vz + Rz2 * ox + Fz2 * oyy + Uz2 * oz - px * Rz2 - py * Fz2 - pz * Uz2
	local x, y, z = pos:Unpack()
	pos:SetUnpacked(vx + x, vy + y, vz + z)
	return pos, ang
end
V.rap = rap




local M1, M2 = Matrix(), Matrix()
local moinsPoint = Vector()
local function rap2(pos, ang, point, offset, offsetAng)
	M1:Identity()
	M1:SetTranslation(pos)
	M1:SetAngles(ang)
	M1:Translate(point)
	M2:Identity()
	M2:SetAngles(offsetAng)
	M2:Invert()
	M1:Mul(M2)
	local px, py, pz = point:Unpack()
	moinsPoint:SetUnpacked(-px, -py, -pz)
	M1:Translate(moinsPoint)
	M1:Translate(offset)
	return M1:GetTranslation(), M1:GetAngles()
end
V.rap2 = rap2



local magicmult = 2.5
local vrc2, visA = Vector(), Vector()
local altA = Angle()


local function recul(self, pos, ang, correct)
	correct = correct or 1
	if not self:GetProcessedValue("UseVisualRecoil", true) then return pos, ang end
	local vrc = self:GetProcessedValue("VisualRecoilCenter", true)
	vrc2:Set(vrc)
	local a1, a2, a3 = self:GetVisualRecoilAng():Unpack()
	if not isSingleplayer then
		local s1, s2, s3 = self.SubtleVisualRecoilAng:Unpack()
		a1, a2, a3 = a1 + s1, a2 + s2, a3 + s3
	end
	local m = self.VisualRecoilEmergency or magicmult
	a1, a2, a3 = a1 * m, a2 * m, a3 * m
	a2 = -a2
	local correct2 = math.max(1, correct)
	altA:SetUnpacked(a1 * correct2, a2 * correct2, a3 * 0.3)
	local v1, v2, v3 = self:GetVisualRecoilPos():Unpack()
	if not isSingleplayer then
		local s1, s2, s3 = self.SubtleVisualRecoilPos:Unpack()
		v1, v2, v3 = v1 + s1, v2 + s2, v3 + s3
	end
	local c = math.max(1, correct2)
	vrc2[2] = vrc[2] / c
	visA:SetUnpacked(v1, v2 / c, v3)
	return rap(pos, ang, vrc2, visA, altA)
end
V.recul = recul

local tF, tR, tU = Vector(), Vector(), Vector()


local function inertie(self, pos, ang)
	local eyeangg = self:GetOwner():EyeAngles()
	local ft = FrameTime()
	local d = 1 - self:GetSightAmount()
	local L = self.ViewModelLastEyeAng
	local e1, e2 = eyeangg:Unpack()
	local l1, l2 = L:Unpack()
	local dp = Clamp((e1 - l1) / 4, -1, 1)
	local dy = Clamp((e2 - l2) / 4, -1, 1)
	local vsi = self.ViewModelSwayInertia
	vsi.p = math.ApproachAngle(vsi.p, dp, vsi.p / 10 * ft / 0.5)
	vsi.y = math.ApproachAngle(vsi.y, dy, vsi.y / 10 * ft / 0.5)
	self.ViewModelLastEyeAng = eyeangg
	axes(ang, nil, nil, tU)
	ang:RotateAroundAxis(tU, vsi.y * 12 * d)
	axes(ang, nil, tR, nil)
	ang:RotateAroundAxis(tR, -vsi.p * 12 * d)
	return pos, ang
end
V.inertie = inertie



local S = V.sway or { last = Angle(), lisse = Angle(), roll = 0 }
V.sway = S
local swCible, swRot = Angle(), Angle()
local ancre = Vector()
local function balancement(self, pos, ang)
	local ft = FrameTime()
	local sightmult = 0.5 + Clamp(1 / ft / 100, 0, 5)
	sightmult = sightmult * Lerp(self:GetSightAmount(), 1, 0.25)
	local ea = EyeAngles()
	local e1, e2, e3 = ea:Unpack()
	local l1, l2, l3 = S.last:Unpack()
	swCible:SetUnpacked(e1 - l1, e2 - l2, e3 - l3)
	S.lisse:Set(LerpAngle(Clamp(ft * 24, 0.075, 1), S.lisse, swCible))
	S.last:Set(ea)
	S.roll = Lerp(Clamp(ft * 24, 0.075, 1), S.roll, S.lisse.y)
	if self.SprintVerticalOffset then
		local sprintoffset = Clamp(e1 * 0.1, -9, 4.5)
		local sprintoffset2 = sprintoffset + 1.2
		local lerrppp = Lerp(self:GetSprintAmount(), 0, 1)
		sprintoffset, sprintoffset2 = sprintoffset * lerrppp, sprintoffset2 * lerrppp
		axes(ang, tF, tR, tU)
		ajouter(pos, tU, (sprintoffset2 + 10) * 0.1 * lerrppp)
		ajouter(pos, tR, sprintoffset2 * 0.2)
		ajouter(pos, tF, (sprintoffset2 + 10) * 0.1 * lerrppp)
		ang.z = ang.z + math.min(0, sprintoffset * -6)
		ang.y = ang.y + math.min(0, sprintoffset * -2)
	end
	local lisse = S.lisse
	lisse.p = Clamp(lisse.p * 0.95, -10, 10)
	lisse.y = Clamp(lisse.y * 0.9, -4, 4)
	lisse.r = Clamp(S.roll * (0.5 + Clamp(ft * 64, 0, 4)), -2, 2)
	ancre:Set(self.CustomizeRotateAnchor)
	ancre.x = ancre.x * 0.75
	axes(ang, nil, tR, tU)
	ajouter(pos, tU, lisse.p * 0.075 * sightmult)
	ajouter(pos, tR, lisse.y * -0.1 * sightmult)
	local p1, p2, p3 = lisse:Unpack()
	swRot:SetUnpacked(p1 * sightmult, p2 * sightmult, p3 * sightmult)
	local rp, ra = rap2(pos, ang, ancre, vector_origin, swRot)
	pos:Set(rp)
	ang:Set(ra)
	return pos, ang
end
V.balancement = balancement


local function enLAir(self, pos, ang)
	if self:GetCustomize() then return pos, ang end
	local v = -self:GetOwner():GetVelocity().z / 200
	v = Clamp(v, -1, 1)
	v = Lerp(5 * FrameTime(), self.LastViewModelVerticalVelocity, v)
	self.LastViewModelVerticalVelocity = v
	local d = self.ViewModelNotOnGround
	d = d * Lerp(self:GetSightAmount(), 1, 0.1)
	axes(ang, nil, nil, tU)
	ajouter(pos, tU, -v * d * 2 * sin(CurTime() * 0.15))
	return pos, ang
end
V.enLAir = enLAir




local eaR = Vector()
local function pas(self, pos, ang)
	local E = K.arc9BobEtat
	local step = 10
	local mag = 1
	local ts = 0
	if self:GetCustomize() then return pos, ang end
	local owner = self:GetOwner()
	local ft = FrameTime()
	local sharedmult = self:GetIsSprinting() and self:GetProcessedValue("BobSprintMult", true) or self:GetProcessedValue("BobWalkMult", true)
	local vel = owner:GetVelocity()
	local v = Clamp(vel:Length(), 0, 350)
	self.ViewModelBobVelocity = math.Approach(self.ViewModelBobVelocity, v, ft * 10000)
	local d = Clamp(self.ViewModelBobVelocity / 350, 0, 1)
	if owner:OnGround() and owner:GetMoveType() ~= MOVETYPE_NOCLIP then
		self.ViewModelNotOnGround = math.Approach(self.ViewModelNotOnGround, 0, ft / 0.1)
	else
		self.ViewModelNotOnGround = math.Approach(self.ViewModelNotOnGround, 1, ft / 0.1)
	end
	local sightamount = self:GetSightAmount() - ((self.Peeking and not self.PeekingIsSight) and 0.72 or 0.1)
	d = d * Lerp(sightamount, 1, 0.03) * Lerp(ts, 1, 1.5)
	mag = d * 2
	mag = mag * Lerp(ts, 1, 2)
	step = 9.25

	axes(owner:EyeAngles(), nil, eaR, nil)
	local sidemove = (vel:Dot(eaR) / owner:GetMaxSpeed()) * 4 * (1.5 - sightamount)
	E.s = Lerp(Clamp(ft * 8, 0, 1), E.s, sidemove)
	local crouchmult = 1
	if owner:Crouching() then
		crouchmult = 3.5 + sightamount * 3
		step = 6
	end
	local vz = vel.z
	local jumpmove = Clamp(ease.InExpo(Clamp(vz, -150, 0) / -150) * 0.5 + ease.InExpo(Clamp(vz, 0, 350) / 350) * -50, -4, 2.5) * 0.5
	E.j = Lerp(Clamp(ft * 8, 0, 1), E.j, jumpmove)
	local smoothjumpmove2 = Clamp(E.j, -0.3, 0.01) * (1.5 - sightamount) * 2
	if owner.GetSliding then if owner:GetSliding() then mag = 0 step = 5 E.s = 0 end end
	local ct = self.BobCT
	axes(ang, tF, tR, tU)
	if self:GetIsSprinting() then
		ajouter(pos, tU, -(sin(ct * step) * 0.45 * ((sin(ct * 3.515) * 0.2) + 1) * mag * sharedmult))
		ajouter(pos, tF, sin(ct * step * 0.3) * 0.13 * ((sin(ct * 2) * ts * 1.25) + 2) * ((sin(ct * 0.615) * 0.2) + 2) * mag * sharedmult)
		ajouter(pos, tR, (sin(ct * step * 0.5) + (cos(ct * step * 0.5))) * 0.55 * mag * sharedmult)
		ang:RotateAroundAxis(tF, sin(ct * step * 0.5) * ((sin(ct * 6.151) * 0.2) + 1) * 6 * d * sharedmult + E.s * 1.5)
		axes(ang, nil, tR, nil)
		ang:RotateAroundAxis(tR, sin(ct * step * 0.12) * ((sin(ct * 1.521) * 0.2) + 1) * 1 * d * sharedmult)
		axes(ang, nil, nil, tU)
		ang:RotateAroundAxis(tU, sin(ct * step * 0.5) * ((sin(ct * 1.521) * 0.2) + 1) * 3 * d * sharedmult)
		axes(ang, nil, tR, nil)
		ang:RotateAroundAxis(tR, smoothjumpmove2 * 5)
	else
		ajouter(pos, tU, -(sin(ct * step) * 0.1 * ((sin(ct * 3.515) * 0.2) + 1.5) * mag * crouchmult * sharedmult))
		ajouter(pos, tU, -(E.s * -0.05))
		ajouter(pos, tU, -(smoothjumpmove2 * 0.2))
		ajouter(pos, tF, sin(ct * step * 0.3) * 0.11 * ((sin(ct * 2) * ts * 1.25) + 1) * ((sin(ct * 0.615) * 0.2) + 1) * mag * sharedmult)
		ajouter(pos, tR, (sin(ct * step * 0.5) + (cos(ct * step * 0.5))) * 0.2 * mag * sharedmult)
		ang:RotateAroundAxis(tF, sin(ct * step * 0.5) * ((sin(ct * 6.151) * 0.2) + 1) * 5 * d * sharedmult + E.s)
		axes(ang, nil, tR, nil)
		ang:RotateAroundAxis(tR, sin(ct * step * 0.12) * ((sin(ct * 1.521) * 0.2) + 1) * 0.1 * d * sharedmult)
		axes(ang, nil, tR, nil)
		ang:RotateAroundAxis(tR, smoothjumpmove2 * 5)
	end
	local steprate = Lerp(d, 1, 2.75)
	steprate = Lerp(self.ViewModelNotOnGround, steprate, 0.75)
	if IsFirstTimePredicted() or isSingleplayer then
		self.BobCT = self.BobCT + (ft * steprate)
	end
	return pos, ang
end
V.pas = pas



local P = V.vmp or { lht = 0, sht = 0 }
V.vmp = P
local oldpos, oldang = Vector(), Angle()
local offsetpos, offsetang = Vector(), Angle()
local extra_offsetpos, extra_offsetang = Vector(), Angle()
local rotateAroundAngle = Angle()
local oF, oR, oU = Vector(), Vector(), Vector()
local aF, aR, aU = Vector(), Vector(), Vector()
local cpos, eeSom, eaSom, t_sightpos, t_sightang = Vector(), Vector(), Angle(), Vector(), Angle()
local halfPi = pi / 2
local vmAddX, vmAddY, vmAddZ = GetConVar("arc9_vm_addx"), GetConVar("arc9_vm_addy"), GetConVar("arc9_vm_addz")
local arc9DevBenchGun = GetConVar("arc9_dev_benchgun")

local function GoodAngleLerp(from, to, t)
	local diff = to - from
	local shortestAngle = ((diff + 180) % 360) - 180
	return from + shortestAngle * t
end



local E = V.etapes or {}
V.etapes = E

local function vmp(self, pos, ang)
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if owner ~= LocalPlayer() then return end
	local GPV = self.GetProcessedValue

	local curTime = UnPredictedCurTime()

	oldpos:Set(pos)
	oldang:Set(ang)
	axes(oldang, oF, oR, oU)
	local cor_val = self:GetCorVal()
	extra_offsetpos:Zero()
	extra_offsetang:Zero()
	offsetpos:Set(GPV(self, "ActivePos", true))
	offsetang:Set(GPV(self, "ActiveAng", true))
	local maxspd, vel = owner:GetWalkSpeed() or 250, owner:OnGround() and owner:GetAbsVelocity():Length() or 0
	local movingpv = Clamp(math.Remap(vel, 0, maxspd, 0, 1), 0, 1)
	local mvpos = GPV(self, "MovingPos", true)
	local mvang = GPV(self, "MovingAng", true)

	if (mvpos or mvang) and movingpv > 0.125 then
		movingpv = ease.InOutQuad(movingpv)
		if mvpos then ajouter(offsetpos, mvpos, movingpv) end
		if mvang then ajouter(offsetang, mvang, movingpv) end
		local wim = GPV(self, "MovingMidPoint", true)
		local mv_midpoint = movingpv * cos(movingpv * halfPi)
		ajouter(extra_offsetpos, (wim and wim.Pos or vector_origin), mv_midpoint)
		ajouter(extra_offsetang, (wim and wim.Ang or angle_zero), mv_midpoint)
	end

	local getbipod = self:GetBipod()
	local reloading = self:GetReloading()

	if getbipod then
		local bipodamount = self:GetBipodAmount()
		bipodamount = ease.InOutQuad(bipodamount)
		local sightpos, sightang = self:GetSightPositions()
		local bipodpos, bipodang = GPV(self, "BipodPos", true), GPV(self, "BipodAng", true)
		if bipodpos and bipodang then
			lerpVecEdit(Clamp(bipodamount - self:GetSightAmount(), 0, 1), pos, self:GetBipodPos())
			lerpVecEdit(bipodamount, offsetpos, bipodpos)
			lerpAngEdit(bipodamount, offsetang, bipodang)
		else
			ajouter(offsetpos, sightpos, bipodamount)
			ajouter(offsetang, sightang, bipodamount)
		end
	else
		local crouchpos = GPV(self, "CrouchPos", true)
		local crouchang = GPV(self, "CrouchAng", true)
		local viewOffsetZ = owner:GetViewOffset().z
		local crouchdelta = Clamp(ease.InOutSine((viewOffsetZ - owner:GetCurrentViewOffset().z) / (viewOffsetZ - owner:GetViewOffsetDucked().z)), 0, 1)
		if crouchpos then ajouter(offsetpos, crouchpos, crouchdelta) end
		if crouchang then ajouter(offsetang, crouchang, crouchdelta) end
	end

	if VManip ~= nil and self:GetSightAmount() < 0.3 then
		local vmanipmult = ((VManip:IsActive() and (VManip.VMatrixlerp < 0.3 or VManip.Cycle < 0.3)) and 1 or 0)
		if owner.GetSliding then if owner:GetSliding() then vmanipmult = 0 end end
		ajouter(offsetpos, self.VManipOffsetPos, vmanipmult)
		ajouter(offsetang, self.VManipOffsetAng, vmanipmult)
	end

	if reloading then
		local reloadpos = GPV(self, "ReloadPos", true)
		local reloadang = GPV(self, "ReloadAng", true)
		local progress = self:GetReloadingProgress()
		if reloadpos then ajouter(offsetpos, reloadpos, -progress) end
		if reloadang then ajouter(offsetang, reloadang, -progress) end
	end

	do
		axes(offsetang, aF, aR, aU)
		ajouter(offsetpos, aR, vmAddY:GetFloat())
		ajouter(offsetpos, aF, vmAddX:GetFloat())
		ajouter(offsetpos, aU, vmAddZ:GetFloat())
	end

	local sightdelta_original = self:GetSightDelta()
	local sightdelta = sightdelta_original
	self.SwayScale = 0

	if sightdelta > 0 then
		local insifgts = self:GetInSights()
		if insifgts then
			sightdelta = Lerp(0.25, ease.OutBack(sightdelta), ease.InOutSine(sightdelta))
		else
			sightdelta = Lerp(0.7, ease.InOutQuad(sightdelta), ease.InQuad(sightdelta))
		end

		local sightpos, sightang = self:GetSightPositions()
		local sight = self:GetSight()
		local eepos, eeang = self:GetExtraSightPositions()
		local peekp, peeka = "PeekPos", "PeekAng"
		local progress = Clamp(1 - (self:GetReloadFinishTime() - curTime) / (self.ReloadTime * self:GetAnimationTime("reload")), 0, 1)
		local anim = self:TranslateAnimation("reload")
		local time = self:GetAnimationTime(anim)
		local entry = self:GetAnimationEntry(anim)
		local shotgun = self:GetShouldShotgunReload()
		local minprogress
		local mp_t = entry.MinProgressTime
		if mp_t then minprogress = mp_t / time else minprogress = entry.MinProgress end
		if (not shotgun and progress < (entry.PeekProgress or minprogress or 0.9)) or (shotgun and self:GetReloading()) then
			if self.PeekPosReloading then peekp = "PeekPosReloading" end
			if self.PeekAngReloading then peeka = "PeekAngReloading" end
		end
		if self.Peeking then
			eeSom:Set(eepos) ajouter(eeSom, GPV(self, peekp, true), 1) eepos = eeSom
			eaSom:Set(eeang) ajouter(eaSom, GPV(self, peeka, true), 1) eeang = eaSom
		end

		if sight.GeneratedSight then
			lerpVecFunny(t_sightpos, sightdelta_original, vector_origin, sightpos, insifgts)
			lerpAngFunny(t_sightang, sightdelta, angle_zero, sightang, insifgts)
			ang:RotateAroundAxis(oU, t_sightang[1])
			ang:RotateAroundAxis(oR, t_sightang[2])
			ang:RotateAroundAxis(oF, t_sightang[3])
			axes(ang, aF, aR, aU)
			ajouter(pos, aR, t_sightpos[1])
			ajouter(pos, aF, t_sightpos[2])
			ajouter(pos, aU, t_sightpos[3])
			lerpVecEdit(sightdelta, offsetpos, vector_origin)
			lerpAngEdit(sightdelta, offsetang, angle_zero)
		else
			lerpVecFunny(offsetpos, sightdelta_original, offsetpos, sightpos or vector_origin, insifgts)
			lerpAngFunny(offsetang, sightdelta, offsetang, sightang or angle_zero, insifgts)
		end

		lerpVecEdit(sightdelta, extra_offsetpos, eepos)
		lerpAngEdit(sightdelta, extra_offsetang, eeang)
	end

	local fswayang

	if self.InertiaEnabled then
		fswayang = self:GetInertiaSwayAngles()
		local inertiaanchor
		if self.InertiaCustomAnchor then
			inertiaanchor = self.InertiaCustomAnchor
		else
			cpos:Set(self.CustomizeRotateAnchor)
			inertiaanchor = cpos
		end
		local f1, f2, f3 = fswayang:Unpack()
		eaSom:SetUnpacked(f1 * -1.0, f2 * -1.0, f3 * -1.0)
		local rap_pos, rap_ang = rap2(pos, ang, inertiaanchor, vector_origin, eaSom)
		pos:Set(rap_pos)
		ang:Set(rap_ang)
	else
		fswayang = self:GetFreeSwayAngles()
		if fswayang then
			local getfreeswayang, getfreeswayoffset = fswayang, self:GetFreeAimOffset()
			extra_offsetang[2] = extra_offsetang[2] - (getfreeswayang[1] * cor_val)
			extra_offsetang[1] = extra_offsetang[1] + (getfreeswayang[2] * cor_val)
			extra_offsetang[2] = extra_offsetang[2] - (getfreeswayoffset[1] * cor_val)
			extra_offsetang[1] = extra_offsetang[1] + (getfreeswayoffset[2] * cor_val)
		end
	end

	local curvedcustomizedelta = self:Curve(self.CustomizeDelta)
	local sprintdelta = self:GetSprintDelta()

	if sprintdelta > 0 then
		sprintdelta = ease.InOutQuad(sprintdelta) - curvedcustomizedelta
		local sprpos = GPV(self, "SprintPos", true) or GPV(self, "RestPos", true)
		local sprang = GPV(self, "SprintAng", true) or GPV(self, "RestAng", true)
		lerpVecEdit(sprintdelta, offsetpos, sprpos)
		lerpAngEdit(sprintdelta, offsetang, sprang)
		lerpAngEdit(sprintdelta, extra_offsetang, angle_zero)
		local sim = GPV(self, "SprintMidPoint", true)
		local spr_midpoint = sprintdelta * cos(sprintdelta * halfPi)
		ajouter(extra_offsetpos, (sim and sim.Pos or vector_origin), spr_midpoint)
		ajouter(extra_offsetang, (sim and sim.Ang or angle_zero), spr_midpoint)
	end

	local nearwalldelta = self:GetNearWallAmount()

	if nearwalldelta > 0 then
		nearwalldelta = ease.InOutQuad(nearwalldelta) - curvedcustomizedelta
		local sprpos = GPV(self, "NearWallPos", true) or GPV(self, "SprintPos", true) or GPV(self, "RestPos", true)
		local sprang = GPV(self, "NearWallAng", true) or GPV(self, "SprintAng", true) or GPV(self, "RestAng", true)
		lerpVecEdit(nearwalldelta, offsetpos, sprpos)
		lerpAngEdit(nearwalldelta, offsetang, sprang)
		lerpAngEdit(nearwalldelta, extra_offsetang, angle_zero)
	end

	if curvedcustomizedelta > 0 then
		cpos:Set(GPV(self, "CustomizePos", true))
		local cang = GPV(self, "CustomizeAng", true)
		lerpVecEdit(curvedcustomizedelta, extra_offsetpos, vector_origin)
		lerpAngEdit(curvedcustomizedelta, extra_offsetang, angle_zero)
		if self.BottomBarMode == 1 then
			cpos[3] = cpos[3] + 2
		else
			cpos[3] = cpos[3] + 1.5
		end
		cpos[1] = cpos[1] + self.CustomizePanX
		cpos[3] = cpos[3] - self.CustomizePanY
		cpos[2] = cpos[2] + self.CustomizeZoom - 15
		lerpVecEdit(curvedcustomizedelta, offsetpos, cpos)
		lerpAngEdit(curvedcustomizedelta, offsetang, cang)
	end

	local ht = self:GetHolsterTime()

	if (ht + 0.1) > curTime then
		if ht > P.lht then
			P.sht = curTime
		end
		local hdelta = 1 - ((ht - curTime) / (ht - P.sht))
		if hdelta > 0 then
			hdelta = ease.InOutQuad(hdelta)
			lerpVecEdit(hdelta, offsetpos, self:GetValue("HolsterPos"))
			lerpAngEdit(hdelta, offsetang, self:GetValue("HolsterAng"))
		end
	end

	P.lht = ht
	axes(ang, aF, aR, aU)
	ajouter(pos, aR, offsetpos[1])
	ajouter(pos, aF, offsetpos[2])
	ajouter(pos, aU, offsetpos[3])
	ang:RotateAroundAxis(oU, offsetang.p)
	ang:RotateAroundAxis(oR, offsetang.y)
	ang:RotateAroundAxis(oF, offsetang.r)
	axes(ang, aF, aR, aU)
	ang:RotateAroundAxis(oU, extra_offsetang[1])
	ang:RotateAroundAxis(oR, extra_offsetang[2])
	ang:RotateAroundAxis(oF, extra_offsetang[3])
	ajouter(pos, oR, extra_offsetpos[1])
	ajouter(pos, oF, extra_offsetpos[2])
	ajouter(pos, oU, extra_offsetpos[3])


	if curvedcustomizedelta <= 0 then
		local sighted = Lerp(sightdelta, 1, 0.1)
		local ct = curTime * pi * Lerp(sightdelta, 1, 0.5)
		ajouter(pos, aR, -(sighted * sin(ct * 0.8) * 0.01))
		ajouter(pos, aU, -(sighted * cos(ct * 0.84) * 0.02))
		ajouter(pos, aF, -(sighted * cos(ct * 0.84) * 0.02))
		ang:RotateAroundAxis(aR, sighted * sin(ct * 0.84) * -0.07)
		ang:RotateAroundAxis(aU, sighted * cos(ct * -0.65) * -0.07)
		ang:RotateAroundAxis(aF, sighted * sin(ct * 0.5) * 0.25)
	end

	pos, ang = E.recul(self, pos, ang, cor_val)

	if not GPV(self, "NoViewBob", true) then
		pos, ang = E.pas(self, pos, ang)
		pos, ang = E.enLAir(self, pos, ang)
	end

	pos, ang = E.inertie(self, pos, ang)
	if not self.InertiaEnabled then pos, ang = E.balancement(self, pos, ang) end
	pos, ang = self:GetViewModelSmooth(pos, ang)
	pos, ang = WorldToLocal(pos, ang, oldpos, oldang)

	lerpVecEdit(math.pow(0.0000005 * (isSingleplayer and 1 or 200), RealFrameTime()), pos, self.ViewModelPos)
	lerpAngEdit(math.pow(0.00001 * (isSingleplayer and 1 or 200), RealFrameTime()), ang, self.ViewModelAng)
	self.ViewModelPos = pos
	self.ViewModelAng = ang

	pos, ang = LocalToWorld(pos, ang, oldpos, oldang)


	if curvedcustomizedelta > 0 then
		if not self.CustomizeNoRotate then
			self.CustomizePitch = math.NormalizeAngle(self.CustomizePitch) * curvedcustomizedelta
			self.CustomizeYaw = math.NormalizeAngle(self.CustomizeYaw) * curvedcustomizedelta
			self.CustomizeRoll = math.NormalizeAngle(self.CustomizeRoll) * curvedcustomizedelta
			self.CustomizePitchSmooth = GoodAngleLerp((self.CustomizePitchSmooth or 0), self.CustomizePitch, FrameTime() * 13)
			self.CustomizeYawSmooth = GoodAngleLerp((self.CustomizeYawSmooth or 0), self.CustomizeYaw, FrameTime() * 13)
			self.CustomizeRollSmooth = GoodAngleLerp((self.CustomizeRollSmooth or 0), self.CustomizeRoll, FrameTime() * 13)
			rotateAroundAngle[2] = self.CustomizePitchSmooth
			rotateAroundAngle[3] = self.CustomizeYawSmooth
			rotateAroundAngle[1] = self.CustomizeRollSmooth
			local rap_pos, rap_ang = rap2(pos, ang, GPV(self, "CustomizeRotateAnchor", true), vector_origin, rotateAroundAngle)
			pos:Set(rap_pos)
			ang:Set(rap_ang)
		end
	end

	pos, ang = self:GunControllerRHIK(pos, ang)
	pos, ang = self:GunControllerThirdArm(pos, ang)
	self.LastViewModelPos = pos
	self.LastViewModelAng = ang
	local wm = self:GetWM()

	if arc9DevBenchGun:GetBool() and self.BenchGunViewModelPos then return self.BenchGunViewModelPos, self.BenchGunViewModelAng end
	self.BenchGunViewModelPos = pos
	self.BenchGunViewModelAng = ang

	ang.p = ang.p + self.VMZOffsetForCamera
	pos.z = pos.z + self.VMZOffsetForCamera * 0.05

	return pos, ang
end
V.vmp = P
V.fonction = vmp



local bobStyle = GetConVar("arc9_vm_bobstyle")




function V.Preparer(base)
	local faits, refus = {}, {}
	local vraiVMP = origine("GetViewModelPosition", base.GetViewModelPosition)
	if not empreinte(vraiVMP, "arc9_base/cl_vmposition.lua", 169, 575) then return nil end

	local uv = upvalues(vraiVMP)
	if isnumber(uv.lht) then P.lht = uv.lht end
	if isnumber(uv.sht) then P.sht = uv.sht end




	local gardees = K.arc9VraiVue or {}
	local function etape(nom, methode, fichier, debut, fin, nouvelle)
		local vrai = origine(methode, (methode == "GetMidAirBob" and gardees.air) or base[methode])
		if empreinte(vrai, fichier, debut, fin) then
			E[nom] = nouvelle
			faits[#faits + 1] = nom
		else
			E[nom] = function(self, ...) return self[methode](self, ...) end
			refus[#refus + 1] = nom
		end
	end
	etape("recul", "GetViewModelRecoil", "arc9_base/sh_recoil.lua", 457, 489, recul)
	etape("inertie", "GetViewModelInertia", "arc9_base/cl_sway.lua", 64, 83, inertie)
	etape("enLAir", "GetMidAirBob", "arc9_base/cl_sway.lua", 486, 505, enLAir)

	local vraiSway = origine("GetViewModelSway", base.GetViewModelSway)
	if empreinte(vraiSway, "arc9_base/cl_sway.lua", 13, 59) then
		local u = upvalues(vraiSway)
		if isangle(u.lasteyeang) then S.last:Set(u.lasteyeang) end
		if isangle(u.smootheyeang) then S.lisse:Set(u.smootheyeang) end
		if isnumber(u.smoothswayroll) then S.roll = u.smoothswayroll end
		E.balancement = balancement
		faits[#faits + 1] = "balancement"
	else
		E.balancement = function(self, ...) return self:GetViewModelSway(...) end
		refus[#refus + 1] = "balancement"
	end

	local methodeBob = base.GetViewModelBob
	if K.arc9BobEtat and K.arc9VraiVue and K.arc9VraiVue.bob then
		E.pas = function(self, pos, ang)
			if bobStyle and bobStyle:GetInt() == 0 then
				self.SwayScale = 0
				self.BobScale = 0
				return pas(self, pos, ang)
			end
			return methodeBob(self, pos, ang)
		end
		faits[#faits + 1] = "pas"
	else
		E.pas = function(self, ...) return self:GetViewModelBob(...) end
		refus[#refus + 1] = "pas (passe 4 absente)"
	end
	return faits, refus
end

function V.Poser(base)
	local faits, refus = V.Preparer(base)
	if not faits then
		return note("p6_arc9_vue", false, "GetViewModelPosition different de la version lue")
	end
	base.GetViewModelPosition = vmp
	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() and rawget(e:GetTable(), "GetViewModelPosition") then e.GetViewModelPosition = vmp end
	end
	note("p6_arc9_vue", true, "position de l'arme sans objets jetes (" .. table.concat(faits, ", ") .. ")"
		.. (#refus > 0 and (" ; versions d'ARC9 gardees : " .. table.concat(refus, ", ")) or ""))
end


function V.Retirer(base)
	base = base or weapons.GetStored("arc9_base")
	local vrai = V.vrai.GetViewModelPosition
	if not (base and vrai) then return end
	base.GetViewModelPosition = vrai
	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() and rawget(e:GetTable(), "GetViewModelPosition") == vmp then e.GetViewModelPosition = vrai end
	end
end

local function appliquer()
	local base = weapons.GetStored("arc9_base")
	if not base then return note("p6_arc9_vue", false, "ARC9 absent") end
	local ok, err = pcall(V.Poser, base)
	if not ok then note("p6_arc9_vue", false, "erreur : " .. tostring(err)) end
end



if not KVN_VUE_SANS_POSE then
	hook.Add("InitPostEntity", "kvn_arc9_vue", function() timer.Simple(1, appliquer) end)
	if IsValid(LocalPlayer()) then timer.Simple(0, appliquer) end
end

