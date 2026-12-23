-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_growth.lua







local FW = ForestWorks
local V, G, P, C = FW.Visual, FW.GrowthPose, FW.CarryPose, FW.Carry

FW.Growth = FW.Growth or {}
local Gr = FW.Growth

local ROOT = "models/forestworks/trees/grow_"




Gr.Rest = Gr.Rest or {}


local function pose(cs)
	local s = cs.FWGrow
	if not s or not s.matrices then return end

	for i, m in pairs(s.matrices) do cs:SetBoneMatrix(i, m) end
end

local function rested(cs, model)
	local rest = Gr.Rest[model]
	if rest ~= nil then return rest end

	local count = cs:GetBoneCount() or 0
	local entity = C.FromAngles(cs:GetPos(), cs:GetAngles())
	local back = P.invM(entity)
	local found = false

	rest = {}

	for i = 0, count - 1 do
		local name = cs:GetBoneName(i)
		local m = cs:GetBoneMatrix(i)

		if name and m and string.sub(name, 1, 4) == "fwg_" then
			rest[i] = { name = name, m = P.mulM(back, C.FromGame(m)) }
			found = true
		end
	end


	if not found then
		if count <= 1 then return nil end
		rest = false
	end

	Gr.Rest[model] = rest

	return rest
end

local function remove(s)
	if s and IsValid(s.cs) then s.cs:Remove() end
end

function Gr.Forget(ent, slot)
	local list = ent.FWGrows
	if not list then return end

	if slot then
		remove(list[slot])
		list[slot] = nil
	else
		for key, s in pairs(list) do remove(s) list[key] = nil end
	end
end


local function apply(a, b)
	return P.mulM(a, b)
end





function Gr.Tree(ent, slot, at, angles, species, progress, mul)
	local rig = FW.TreeRig and FW.TreeRig[species]
	local model = ROOT .. species .. ".mdl"
	local list = ent.FWGrows or {}
	ent.FWGrows = list

	local s = list[slot]

	if not rig or not FW.IsModelUsable(model) or Gr.Rest[model] == false then return false end

	if s and (s.species ~= species or not IsValid(s.cs)) then
		remove(s)
		s = nil
	end

	if not s then
		local cs = ClientsideModel(model, RENDERGROUP_BOTH)
		if not IsValid(cs) then return false end

		cs:SetNoDraw(true)
		cs:DrawShadow(false)
		cs:SetPos(vector_origin)
		cs:SetAngles(angle_zero)
		cs:SetupBones()

		s = { cs = cs, species = species, next = 0 }
		cs.FWGrow = s
		list[slot] = s

		if not rested(cs, model) then
			if Gr.Rest[model] == false then
				remove(s)
				list[slot] = nil

				return false
			end
		else
			cs:AddCallback("BuildBonePositions", pose)
			s.hooked = true
		end
	end

	local cs = s.cs
	local rest = Gr.Rest[model]

	if not rest then

		cs:SetupBones()
		rest = rested(cs, model)
		if not rest then return false end
	end

	if not s.hooked then
		cs:AddCallback("BuildBonePositions", pose)
		s.hooked = true
	end

	local now = CurTime()
	local distance = EyePos():DistToSqr(at)

	if now >= s.next or s.at ~= at then
		local far = distance > 1500 * 1500 and 1 or distance > 700 * 700 and 0.1 or 0
		if FW.Quality() < 2 then far = math.max(far, 0.12) end

		s.next = now + far
		s.at = Vector(at.x, at.y, at.z)

		local bones = G.Pose(rig, G.TreePart(progress), now, FW.Quality() > 0 and 1 or 0, slot + ent:EntIndex() * 0.37)
		local base = C.FromAngles(at, angles)


		base = { X = P.mul(base.X, mul.x), Y = P.mul(base.Y, mul.y), Z = P.mul(base.Z, mul.z), P = base.P }

		local matrices = {}

		for i, bone in pairs(rest) do
			local m = bones[bone.name]
			if m then matrices[i] = C.ToGame(apply(base, apply(m, bone.m))) end
		end

		s.matrices = matrices

		cs:SetPos(at)
		cs:SetAngles(angles)
		cs:SetRenderOrigin(at)
		cs:SetRenderAngles(angles)
		cs:InvalidateBoneCache()
	end

	cs:SetupBones()
	render.SetColorModulation(1, 1, 1)
	cs:DrawModel()

	return true
end




local SEGMENTS = 6


local function leaning(lean, yaw) return Angle(lean, yaw, 0) end





function Gr.Sprout(at, yaw, progress, species, seed, born)
	local g = G.Germ(progress)
	local now = CurTime()
	local up = Vector(0, 0, 1)
	local near = EyePos():DistToSqr(at) < 900 * 900


	local flat = 1 - G.Span(progress, 0.15, 0.6)

	if flat > 0.02 and not V.Shared("PlantMound").emergency then
		V.Draw(V.Shared("PlantMound"), at - up * (1 - flat) * 1.4, Angle(0, yaw, 0), { mul = Vector(0.86 + 0.1 * g.soil, 0.86 + 0.1 * g.soil, (0.62 + 0.75 * g.soil) * flat) })
	end

	if g.over or not near or V.Shared("SproutStem").emergency then return end


	if g.soil > 0.02 or g.crack > 0 then
		for k = 1, 5 do
			local a = math.rad(k * 72 + seed * 40)
			local out = 0.5 + g.crack * (1.3 + (k % 3) * 0.35)
			local lift = 1.0 + g.soil * 0.75 + math.sin(g.crack * math.pi) * 0.35

			V.Draw(V.Shared("SoilClod"), at + Vector(math.cos(a) * out, math.sin(a) * out, lift + 0.35), Angle(g.crack * 24, k * 72 + seed * 40, k * 31), { mul = (0.85 + (k % 3) * 0.22) * math.min(1, g.soil * 2 + g.crack) * g.fade })
		end
	end

	if g.stem <= 0.01 then return end

	local size = g.fade
	local length = (1.4 + 5.2 * g.stem) * size
	local bend = 158 * g.hook
	local wind = math.sin(now * 1.7 + seed) * 3.2 * (1 - g.hook)
	local pos = at + up * (0.9 + g.soil * 0.5)
	local lean = wind * 0.4
	local step = length / SEGMENTS

	for k = 1, SEGMENTS do

		local u = k / SEGMENTS

		lean = wind * u + bend * math.max(0, (u - 0.42) / 0.58) ^ 1.4

		local angle = leaning(lean, yaw)
		local thick = (0.50 - 0.16 * u) * size

		V.Draw(V.Shared("SproutStem"), pos, angle, { mul = Vector(thick, thick, step * 1.06) })
		pos = pos + angle:Up() * step
	end

	local tip = leaning(lean, yaw)

	if species == "pine" then

		for k = 1, 8 do
			local _, a = LocalToWorld(vector_origin, Angle(0, k * 45, 0), vector_origin, tip)
			local _, b = LocalToWorld(vector_origin, Angle(-82 + 46 * g.leaves, 0, 0), vector_origin, a)

			V.Draw(V.Shared("SproutNeedle"), pos, b, { mul = (0.5 + 0.8 * g.leaves) * size })
		end

		return
	end


	for k = 0, 1 do
		local _, a = LocalToWorld(vector_origin, Angle(0, k * 180 + 90, 0), vector_origin, tip)
		local flap = math.sin(now * 2.1 + seed + k) * 2.5 * g.leaves
		local _, b = LocalToWorld(vector_origin, Angle(-86 + 74 * g.leaves + flap, 0, 0), vector_origin, a)

		V.Draw(V.Shared("SproutLeaf"), pos, b, { mul = (0.55 + 0.95 * g.leaves) * size })
	end

	if g.second > 0.02 then
		for k = 0, 1 do
			local _, a = LocalToWorld(vector_origin, Angle(0, k * 180, 0), vector_origin, tip)
			local _, b = LocalToWorld(vector_origin, Angle(-78 + 44 * g.second + math.sin(now * 1.8 + seed * 2 + k) * 3, 0, 0), vector_origin, a)

			V.Draw(V.Shared("SproutTrue"), pos + tip:Up() * 0.15, b, { mul = 1.5 * g.second * size })
		end
	end
end

