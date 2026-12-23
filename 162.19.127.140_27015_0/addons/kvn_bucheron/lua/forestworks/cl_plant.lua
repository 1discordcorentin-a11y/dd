-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_plant.lua






local FW = ForestWorks
local V, P, C = FW.Visual, FW.CarryPose, FW.Carry

FW.Plant = FW.Plant or {}
local X = FW.Plant

local T = P.Plant
local FAR = 1500 * 1500


X.Seeds = {
	oak = "SeedAcorn", walnut = "SeedNut", ebony = "SeedNut", maple = "SeedSamara", birch = "SeedSamara",
	pine = "SeedSamara", cherry = "SeedPit", poplar = "SeedPit",
}




function X.State(ply)
	local at = ply:GetNWFloat("FW.PlantAt", 0)
	local s = ply.FWPlantState

	if at <= 0 then
		ply.FWPlantState = nil

		return
	end

	local now = CurTime()

	if not s or s.at ~= at then
		s = { at = at, begin = now - at < 1.5 and now or at, from = ply:GetPos() }
		s.hole = ply:GetNWVector("FW.PlantPos", vector_origin)
		s.species = ply:GetNWString("FW.PlantOf", "oak")
		s.slot = ply:GetNWInt("FW.PlantSlot", 1)
		s.ent = ply:GetNWEntity("FW.PlantEnt")

		local to = Vector(s.hole.x - s.from.x, s.hole.y - s.from.y, 0)
		if to:LengthSqr() < 4 then to = Angle(0, ply:EyeAngles().y, 0):Forward() end
		to:Normalize()

		s.front = to
		s.frame = { X = { to.x, to.y, 0 }, Y = { -to.y, to.x, 0 }, Z = { 0, 0, 1 }, P = { s.hole.x, s.hole.y, s.hole.z } }
		ply.FWPlantState = s
	end

	s.t = now - s.begin

	return s.t <= T.Done + 0.1 and s or nil
end


function X.Working(ent, slot)
	for _, ply in ipairs(player.GetAll()) do
		local s = ply.FWPlantState
		if s and s.ent == ent and s.slot == slot and ply:GetNWFloat("FW.PlantAt", 0) > 0 then return s end
	end
end




local function at(s, v) return C.ToVector(P.add(s.frame.P, P.turn(s.frame, v))) end

local function drawSoil(s)
	local soil = P.PlantSoil(s.t)
	local yaw = math.deg(math.atan2(s.front.y, s.front.x))

	if soil.pit > 0.02 then V.Draw(V.Shared("PlantPit"), at(s, { 0, 0, -0.35 }), Angle(0, yaw, 0), { mul = Vector(0.4 + 0.5 * soil.pit, 0.4 + 0.5 * soil.pit, soil.pit) }) end

	if soil.pile > 0.02 then
		V.Draw(V.Shared("PlantPile"), at(s, { -9.5, 7.5, -0.5 }), Angle(0, yaw + 30, 0), { mul = Vector(0.62, 0.62, 0.7) * soil.pile })
		V.Draw(V.Shared("PlantPile"), at(s, { -9.5, -7.5, -0.5 }), Angle(0, yaw + 200, 0), { mul = Vector(0.58, 0.58, 0.66) * soil.pile })
	end

	if soil.mound > 0.02 then V.Draw(V.Shared("PlantMound"), at(s, { 0, 0, -0.4 }), Angle(0, yaw, 0), { mul = Vector(0.86 * math.min(1, soil.mound), 0.86 * math.min(1, soil.mound), 0.62 * soil.mound) }) end

	local seed, held = P.PlantSeed(s.t)
	local key = X.Seeds[s.species] or "SeedPit"

	if seed and not V.Shared(key).emergency and not (held and s.first) then
		V.Draw(V.Shared(key), at(s, seed), Angle(held and 70 or 0, yaw, held and 0 or 24), { mul = 1.4 })
	end


	s.puffs = s.puffs or 0

	local moments = { T.DigA, T.PullA - 0.08, T.DigB, T.PullB - 0.08, T.Cover - 0.2, T.PatA - 0.06, T.PatB - 0.06 }

	while moments[s.puffs + 1] and s.t >= moments[s.puffs + 1] do
		s.puffs = s.puffs + 1
		if s.t - moments[s.puffs] < 0.3 then V.Dust(at(s, { -2, 0, 1 }), s.puffs <= 4 and 4 or 3, 4, { 92, 68, 46 }) end
	end
end






X.Planters = X.Planters or {}
local planters = X.Planters

function X.Planting(ply)
	if ply:GetNWFloat("FW.PlantAt", 0) > 0 then planters[ply] = true end
end

timer.Create("ForestWorks.Planters", 0.5, 0, function()
	for _, ply in player.Iterator() do X.Planting(ply) end
end)

hook.Add("PostDrawOpaqueRenderables", "ForestWorks.Planting", function(depth, skybox)
	if depth or skybox then return end

	local me = LocalPlayer()
	if IsValid(me) then X.Planting(me) end
	if next(planters) == nil then return end

	for ply in pairs(planters) do
		if not IsValid(ply) or ply:GetNWFloat("FW.PlantAt", 0) <= 0 then
			planters[ply] = nil
		else
			local s = X.State(ply)

			if s and EyePos():DistToSqr(s.hole) < FAR then
				s.first = ply == me and not ply:ShouldDrawLocalPlayer()
				drawSoil(s)
			end
		end
	end
end)




local function fovScale(ply, wep)
	local weaponFov = IsValid(wep) and wep.ViewModelFOV or 62

	return math.tan(math.rad(weaponFov / 2)) / math.tan(math.rad(math.Clamp(ply:GetFOV(), 20, 150) / 2))
end

function X.DrawFirst(ply, wep)
	local s = X.State(ply)
	if not s then return end

	local angles = EyeAngles()
	local eye = C.FromAngles(EyePos(), angles)
	local hole = P.mulM(P.invM(eye), s.frame)
	local k = fovScale(ply, wep)
	local seed, held = P.PlantSeed(s.t)
	local hand

	C.DrawArms(ply, function(offsets)
		local bones = P.SolvePlant(s.t, hole, k, offsets)
		hand = bones[P.BoneName("R", "Hand")]

		return bones
	end, eye, angles)


	local key = X.Seeds[s.species] or "SeedPit"

	if seed and held and hand and not V.Shared(key).emergency then
		local m = P.mulM(eye, hand)
		local tip = P.add(P.add(m.P, P.mul(m.X, 6.4)), P.mul(m.Y, -1.4))

		V.Draw(V.Shared(key), C.ToVector(tip), C.ToAngles(m), { mul = 1.0 })
	end
end

function X.View(ply, pos, angles, fov)
	local s = X.State(ply)
	if not s then return pos, angles, fov end

	local w, aside, beat = P.PlantLook(s.t)
	if w <= 0 then return pos, angles, fov end

	local target = at(s, P.PlantEye)
	local tr = util.TraceHull({ start = pos, endpos = target, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), filter = ply, mask = MASK_SOLID_BRUSHONLY })
	local eye = tr.StartSolid and pos or tr.HitPos

	eye = LerpVector(w, pos, eye)

	local look = (at(s, { 1.5, -2.5 * aside, 0.5 }) - eye):Angle()

	return eye, LerpAngle(w, angles, Angle(look.p + beat * 0.8, look.y, look.r + beat * 0.3)), fov
end




local function poseBody(ply)
	local s = ply:GetNWFloat("FW.PlantAt", 0) > 0 and ply:Alive() and ply.FWPlantState
	if not s or not s.t or s.t > T.Done or EyePos():DistToSqr(ply:GetPos()) > FAR or ply:InVehicle() then return end

	local body = C.Skeleton(ply)
	local worlds = body and C.WorldsOf(ply, body)
	if not worlds then return end

	local offsets = body.offsets
	local changed = P.PosePlantBody(body, worlds, s.frame, s.t, function(name) return offsets[name] end)

	if changed then C.ApplyBones(ply, changed) end
end

hook.Add("PrePlayerDraw", "ForestWorks.PlantPose", function(ply)
	if ply:GetNWFloat("FW.PlantAt", 0) <= 0 then return end

	planters[ply] = true

	local s = X.State(ply)


	if not s or not s.t or s.t > T.Done or EyePos():DistToSqr(ply:GetPos()) > FAR or not C.Skeleton(ply) then
		C.BoneUnhook(ply, "plant")

		return
	end

	C.BoneHook(ply, "plant", poseBody)
	if C.SetupBonesOnce(ply) then C.BoneCheck(ply, "plant") end
end)




local GLOW = Material("sprites/light_glow02_add")
local BEAM = Material("effects/lamp_beam")


local function ring(radius, width, dashes, share, spin, color)
	draw.NoTexture()
	surface.SetDrawColor(color)

	for d = 0, dashes - 1 do
		local a0 = spin + d / dashes * math.pi * 2
		local span = share / dashes * math.pi * 2

		for k = 0, 2 do
			local a, b = a0 + span * k / 3, a0 + span * (k + 1) / 3
			local ca, sa, cb, sb = math.cos(a), math.sin(a), math.cos(b), math.sin(b)
			local r0, r1 = radius - width, radius

			surface.DrawPoly({ { x = ca * r0, y = sa * r0 }, { x = ca * r1, y = sa * r1 }, { x = cb * r1, y = sb * r1 }, { x = cb * r0, y = sb * r0 } })
		end
	end
end


function X.DrawStakes(ent)
	if EyePos():DistToSqr(ent:GetPos()) > FAR then return end

	for slot = 1, ent:SlotCount() do
		if ent:GetNWString("FW.Mark" .. slot, "") ~= "" and not V.Shared("PlantStake").emergency then
			local offset = ent:SlotOffset(slot)

			local at, turned = LocalToWorld(Vector(offset.x + 11, offset.y - 11, offset.z - 0.5), Angle(0, -45, 2), ent:GetPos(), ent:GetAngles())

			V.Draw(V.Shared("PlantStake"), at, turned)
		end
	end
end


function X.DrawMarks(ent)
	local ply = LocalPlayer()
	if not IsValid(ply) or EyePos():DistToSqr(ent:GetPos()) > FAR then return end

	local now = RealTime()

	for slot = 1, ent:SlotCount() do
		local species = ent:GetNWString("FW.Mark" .. slot, "")

		if species ~= "" and ent:GetNWEntity("FW.MarkBy" .. slot) == ply and not X.Working(ent, slot) then
			local hole = ent:LocalToWorld(ent:SlotOffset(slot))
			local _, rarity = FW.Rarity(species)
			local breathe = 0.5 + 0.5 * math.sin(now * 2.6 + slot)
			local flat = Vector(ply:GetPos().x - hole.x, ply:GetPos().y - hole.y, 0):Length()
			local close = flat < (FW.Config.Planter.PlantReach or 72)

			cam.Start3D2D(hole + Vector(0, 0, 1.6), Angle(0, ent:GetAngles().y, 0), 0.1)
				ring(205 + breathe * 10, 14, 12, 0.6, now * 0.55, ColorAlpha(rarity, 210))
				ring(160 - breathe * 6, 7, 24, 0.45, -now * 0.4, ColorAlpha(color_white, 120))
				if close then ring(235 + (now * 60) % 60, 6, 1, 1, 0, ColorAlpha(rarity, 150 * (1 - ((now * 60) % 60) / 60))) end
			cam.End3D2D()

			render.SetMaterial(BEAM)
			render.DrawBeam(hole + Vector(0, 0, 78), hole + Vector(0, 0, 0), 22, 0, 0.98, ColorAlpha(rarity, 46 + 26 * breathe))
			render.SetMaterial(GLOW)
			render.DrawSprite(hole + Vector(0, 0, 4), 34 + breathe * 8, 34 + breathe * 8, ColorAlpha(rarity, 70))


			local key = X.Seeds[species] or "SeedPit"
			if not V.Shared(key).emergency then V.Draw(V.Shared(key), hole + Vector(0, 0, 17 + math.sin(now * 1.8 + slot) * 1.6), Angle(14, now * 60 % 360, 0), { mul = 3.2 }) end

			local distance = EyePos():Distance(hole)

			if distance < FW.Config.UI.PanelDistance then
				FW.UI.Panel3D(hole + Vector(0, 0, 33), FW.L("plant_mark_title", FW.SpeciesName(species)), { close and FW.L("plant_mark_here", FW.UseKey()) or FW.L("plant_mark_go") }, nil, distance / FW.Config.UI.PanelDistance, "ui_leaf")
			end
		end
	end
end


function X.MarkNear(ply)
	for _, ent in ipairs(ents.FindByClass("fw_planter")) do
		for slot = 1, ent:SlotCount() do
			local species = ent:GetNWString("FW.Mark" .. slot, "")

			if species ~= "" and ent:GetNWEntity("FW.MarkBy" .. slot) == ply then
				local hole = ent:LocalToWorld(ent:SlotOffset(slot))

				if Vector(hole.x - ply:GetPos().x, hole.y - ply:GetPos().y, 0):Length() < (FW.Config.Planter.PlantReach or 72) and math.abs(hole.z - ply:GetPos().z) < 60 then return ent, slot, species end
			end
		end
	end
end

