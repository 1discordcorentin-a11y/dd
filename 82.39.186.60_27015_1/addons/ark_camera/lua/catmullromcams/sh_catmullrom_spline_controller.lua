-- oink.industries
-- lua source: addons/ark_camera/lua/catmullromcams/sh_catmullrom_spline_controller.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local Controller = {}
Controller.STEPS = 10

function Controller:New(host_ent)
	local obj = {}

	obj.__index = Controller
	setmetatable(obj, obj)

	obj.Perc = 0

	obj.CurSegment          = 2
	obj.CurSegmentTimestamp = 0

	obj.PointsList = {}

	obj.FacingsList   = {}
	obj.RotationsList = {}

	obj.Spline   = {}
	obj.ZoomList = {}

	obj.EntityList = {host_ent}

	obj.DurationList = {}

	obj.Host = host_ent

	obj.CLEntityListCount = 0

	return obj
end

function Controller:Reset()
	self.CurSegment = 2
	self.CurSegmentTimestamp = CurTime()

	if self.DurationList[2] then
		self.CurSegmentTimestamp = self.CurSegmentTimestamp + self.DurationList[2]
	end
end

function Controller:AddPoint(index, vec, duration)
	self.PointsList[index]   = vec
	self.DurationList[index] = duration or 2
end

function Controller:AddAngle(index, ang, duration)
	self.FacingsList[index]   = ang:Forward()
	self.RotationsList[index] = ang.r

	self.DurationList[index] = duration or 2
end

function Controller:AddPointAngle(index, vec, ang, duration)
	self.PointsList[index] = vec

	self.FacingsList[index]   = ang:Forward()
	self.RotationsList[index] = ang.r

	self.DurationList[index] = duration or 2
end

function Controller:AddZoomPoint(index, zoom)
	self.ZoomList[index] = zoom or 75
end

function Controller:CalcPerc()

	-- (l'ancienne condition testait une variable GLOBALE `i` inexistante, donc
	-- toujours fausse : c'est bien le segment courant qu'on veut comparer)
	if (self.CurSegment == 3) and (#self.PointsList == 4) then
		self.CurSegment = 2
	end

	-- Le controle "duree manquante" DOIT passer AVANT de s'en servir : l'ordre
	-- etait inverse, d'ou le spam "attempt to perform arithmetic on a nil value"
	-- (segment hors liste = duree nil, puis addition sur ce nil).
	local duration = self.DurationList[self.CurSegment]
	if not duration then
		if SERVER and self.Host and self.Host.End then
			return self.Host:End()
		end

		return
	end

	if self.CurSegmentTimestamp == 0 then
		self.CurSegmentTimestamp = CurTime() + duration
	end

	self.Perc = 1 - ((self.CurSegmentTimestamp - CurTime()) / (duration + .001))

	if self.Perc > 1 then
		self:EndSegment()
	end

	return self.Perc
end

function Controller:EndSegment()
	self.Perc = self.Perc - 1

	self.CurSegment = self.CurSegment + 1

	if self.Host.OnChangeSegment then
		self.Host:OnChangeSegment(self.CurSegment)
	end

	if self.CurSegment > (#self.PointsList - 2) then
		self.CurSegment = 2

		if SERVER and self.Host and self.Host.End then
			self.Host:End()
		end
	end

	-- Meme garde qu'au-dessus : un segment sans duree ne doit pas partir en
	-- addition sur nil (la camera se termine simplement).
	local duration = self.DurationList[self.CurSegment]
	if not duration then return self.Perc end

	self.CurSegmentTimestamp = CurTime() + duration

	return self.Perc
end

function Controller:CatmullRomCalc(i, perc)
	perc = perc or self.Perc

	if i == -1 then
		return ((-perc + 2) * perc - 1) * perc * .5
	elseif i == 0 then
		return (((3 * perc - 5) * perc) * perc + 2) * .5
	elseif i == 1 then
		return ((-3 * perc + 4) * perc + 1)*perc * .5
	elseif i == 2 then
		return ((perc - 1) * perc * perc) * .5
	else
		ErrorNoHalt("Invalid i: ", i, "\n")
	end

	return 0
end

function Controller:Point(i, perc)
	perc = perc or self.Perc
	i = i or self.CurSegment

	local vec = Vector(0, 0, 0)

	local safeguard = (#self.PointsList - 2)

	if i > safeguard then
		i = safeguard

		self.CurSegment = i
	end

	for j = -1, 2 do
		local idx  = i + j
		local multi = self:CatmullRomCalc(j, perc)

		if self.PointsList[idx] then
			vec.x = vec.x + (multi * self.PointsList[idx].x)
			vec.y = vec.y + (multi * self.PointsList[idx].y)
			vec.z = vec.z + (multi * self.PointsList[idx].z)
		end
	end

    return vec
end

function Controller:Angle(i, perc)
	perc = perc or self.Perc
	i = i or self.CurSegment

	local facing   = Vector(0, 0, 0)
	local rotation = 0

	local safeguard = (#self.PointsList - 2)

	if i > safeguard then
		i = safeguard

		self.CurSegment = i
	end

	for j = -1, 2 do
		local idx  = i + j
		local multi = self:CatmullRomCalc(j, perc)

		if self.FacingsList[idx] then
			facing.x = facing.x + (multi * self.FacingsList[idx].x)
			facing.y = facing.y + (multi * self.FacingsList[idx].y)
			facing.z = facing.z + (multi * self.FacingsList[idx].z)

			rotation = rotation + (multi * self.RotationsList[idx])
		end
	end

	local ang = facing:Angle()
	ang.r     = rotation

    return ang
end

function Controller:CalcZoom(i, perc)
	perc = perc or self.Perc
	i = i or self.CurSegment

	local zoom = 0

	local safeguard = (#self.PointsList - 2)

	if i > safeguard then
		i = safeguard

		self.CurSegment = i
	end

	for j = -1, 2 do
		local idx  = i + j

		if self.ZoomList[idx] then
			zoom = zoom + (self:CatmullRomCalc(j, perc) * self.ZoomList[idx])
		end
	end

    return zoom
end

function Controller:CalcEntireSpline()
	local nodecount = #self.PointsList

	if nodecount < 4 then
		return ErrorNoHalt("Not enough nodes given, I need four and was given ", nodecount, ".\n")
	end

	local pointcount = 0

	for index = 2, (nodecount - 2) do
		for j = 1, Controller.STEPS do
			pointcount = pointcount + 1

			self.Spline[pointcount] = self:Point(index, j / Controller.STEPS)
		end
	end
end

CatmullRomCams.SH.Controller = Controller

