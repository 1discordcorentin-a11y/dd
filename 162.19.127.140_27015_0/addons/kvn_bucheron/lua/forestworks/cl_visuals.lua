-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_visuals.lua







local FW = ForestWorks

FW.Visual = FW.Visual or {}
local V = FW.Visual

V.Version = (V.Version or 0) + 1
V.SharedSets = V.SharedSets or {}

local ONE = Vector(1, 1, 1)
local emitterAt




local function asVector(value)
	if isvector(value) then return value end

	local number = tonumber(value) or 1

	return Vector(number, number, number)
end

local function scaled(a, b)
	return Vector(a.x * b.x, a.y * b.y, a.z * b.z)
end


local function rotatedHeight(mins, maxs, angles)
	local low, high = math.huge, -math.huge

	for x = 0, 1 do
		for y = 0, 1 do
			for z = 0, 1 do
				local corner = Vector(x == 0 and mins.x or maxs.x, y == 0 and mins.y or maxs.y, z == 0 and mins.z or maxs.z)
				corner:Rotate(angles)

				low, high = math.min(low, corner.z), math.max(high, corner.z)
			end
		end
	end

	return high - low
end

local function buildPiece(def, isPart)
	local model = def.model

	if not FW.IsModelUsable(model) then
		if isPart then return end

		model = FW.Config.EmergencyModel
	end

	local cs = ClientsideModel(model, RENDERGROUP_BOTH)
	if not IsValid(cs) then return end

	cs:SetNoDraw(true)
	cs:DrawShadow(false)

	if def.material then cs:SetMaterial(def.material) end

	local scale = asVector(def.scale)
	local angles = isangle(def.angle) and def.angle or Angle(0, 0, 0)
	local anchor = isvector(def.pos) and Vector(def.pos.x, def.pos.y, def.pos.z) or Vector(0, 0, 0)
	local pivot = Vector(0, 0, 0)

	if not def.origin then
		local mins, maxs = cs:GetModelBounds()

		if mins and maxs then
			pivot = (mins + maxs) / 2

			if not isPart then
				anchor.z = anchor.z + rotatedHeight(scaled(mins, scale), scaled(maxs, scale), angles) / 2
			end
		end
	end

	local color = def.color

	return {
		cs = cs,
		scale = scale,
		angles = angles,
		anchor = anchor,
		pivot = pivot,
		centered = pivot.x == 0 and pivot.y == 0 and pivot.z == 0,
		spin = isangle(def.spin) and def.spin or nil,
		roll = def.roll == true,
		r = color and color[1] / 255 or 1,
		g = color and color[2] / 255 or 1,
		b = color and color[3] / 255 or 1,
		forward = angles:Forward(),
		left = -angles:Right(),
		up = angles:Up(),
	}
end

function V.Create(key)
	local def = FW.GetModelDef(key)
	local visual = { key = key, pieces = {}, version = V.Version, skins = def.skins == true, levels = def.levels and def.custom == true, levelSkins = istable(def.levels) and def.levels or nil, emergency = def.emergency == true }

	visual.pieces[1] = buildPiece(def, false)

	for _, part in ipairs(def.parts or {}) do
		local piece = buildPiece(part, true)
		if piece then visual.pieces[#visual.pieces + 1] = piece end
	end

	return visual
end

function V.IsValid(visual, key)
	if not visual or visual.key ~= key or visual.version ~= V.Version then return false end

	if #visual.pieces == 0 then return false end


	for _, piece in ipairs(visual.pieces) do
		if not IsValid(piece.cs) then return false end
	end

	return true
end

function V.Dispose(visual)
	if not visual then return end

	for _, piece in ipairs(visual.pieces) do
		if IsValid(piece.cs) then piece.cs:Remove() end
	end

	visual.pieces = {}
end


function V.Shared(key)
	local visual = V.SharedSets[key]

	if not V.IsValid(visual, key) then
		V.Dispose(visual)
		visual = V.Create(key)
		V.SharedSets[key] = visual
	end

	return visual
end

function V.Reset()
	V.Version = V.Version + 1

	for key, visual in pairs(V.SharedSets) do
		V.Dispose(visual)
		V.SharedSets[key] = nil
	end

	V.Tints = {}
end

function V.Entities(visual)
	local list = {}

	for _, piece in ipairs(visual.pieces) do
		if IsValid(piece.cs) then list[#list + 1] = piece.cs end
	end

	return list
end

V.Tints = {}

function V.SpeciesTint(id)
	local tint = V.Tints[id]
	if tint then return tint end

	local def = FW.SpeciesData(id)
	if not def then return end

	tint = {}


	for index = 1, 3 do tint[index] = math.min(1, 0.5 + def.Color[index] / 255 * 0.6) end

	V.Tints[id] = tint

	return tint
end










function V.Draw(visual, pos, angles, options)
	if not visual then return end

	local mul, tint, shade, spinning, skin = ONE, nil, 1, false, 0
	local roll = options and options.roll

	if options then
		if options.mul then mul = asVector(options.mul) end

		tint, shade, spinning = options.tint, options.shade or 1, options.spinning == true

		if options.species then
			if visual.skins then
				skin = FW.SpeciesSkin(options.species)
			elseif not tint then
				tint = V.SpeciesTint(options.species)
			end
		end
	end

	local mx, my, mz = mul.x, mul.y, mul.z
	local lastR, lastG, lastB

	for _, piece in ipairs(visual.pieces) do
		local cs = piece.cs

		if IsValid(cs) then
			if options and options.body and piece == visual.pieces[1] and piece.body ~= options.body then
				piece.body = options.body
				cs:SetBodyGroups(options.body)
			end

			if visual.skins and piece.skin ~= skin then
				piece.skin = skin
				cs:SetSkin(skin)
			elseif visual.levels and piece == visual.pieces[1] and options and options.level then

				local def = FW.Config.MachineUpgrades and FW.Config.MachineUpgrades.level
				local skins = visual.levelSkins or def and def.Skins
				local wanted = skins and skins[options.level] or 0

				if piece.skin ~= wanted then
					piece.skin = wanted
					cs:SetSkin(wanted)
				end
			end


			local moving = spinning and piece.spin or roll and piece.roll and piece.rolledAt ~= roll


			if moving or piece.drawnAt ~= pos or piece.rolledAt ~= roll or piece.drawnAng ~= angles or piece.mx ~= mx or piece.my ~= my or piece.mz ~= mz then

				local f, l, u = piece.forward, piece.left, piece.up

				local scale = Vector(
					piece.scale.x * (math.abs(f.x) * mx + math.abs(f.y) * my + math.abs(f.z) * mz),
					piece.scale.y * (math.abs(l.x) * mx + math.abs(l.y) * my + math.abs(l.z) * mz),
					piece.scale.z * (math.abs(u.x) * mx + math.abs(u.y) * my + math.abs(u.z) * mz)
				)

				if piece.applied ~= scale then
					piece.applied = scale

					local matrix = Matrix()
					matrix:Scale(scale)
					cs:EnableMatrix("RenderMultiply", matrix)
				end

				local localAngles = piece.angles

				if spinning and piece.spin then
					local time = CurTime()
					local turn = Angle(piece.spin.p * time % 360, piece.spin.y * time % 360, piece.spin.r * time % 360)
					local _, spun = LocalToWorld(vector_origin, turn, vector_origin, localAngles)

					localAngles = spun
				elseif roll and piece.roll then
					local _, turned = LocalToWorld(vector_origin, Angle(roll, 0, 0), vector_origin, localAngles)

					localAngles = turned
				end

				local center, worldAngles = LocalToWorld(scaled(piece.anchor, mul), localAngles, pos, angles)
				local origin = piece.centered and center or LocalToWorld(-scaled(piece.pivot, scale), angle_zero, center, worldAngles)

				cs:SetPos(origin)
				cs:SetAngles(worldAngles)


				cs:SetRenderOrigin(origin)
				cs:SetRenderAngles(worldAngles)
				cs:SetupBones()

				piece.rolledAt = roll

				if spinning and piece.spin then
					piece.drawnAt = nil
				else
					piece.drawnAt, piece.drawnAng = Vector(pos.x, pos.y, pos.z), Angle(angles.p, angles.y, angles.r)
					piece.mx, piece.my, piece.mz = mx, my, mz
				end
			end

			local r, g, b = piece.r * shade, piece.g * shade, piece.b * shade
			if tint then r, g, b = r * tint[1], g * tint[2], b * tint[3] end

			if r ~= lastR or g ~= lastG or b ~= lastB then
				render.SetColorModulation(r, g, b)
				lastR, lastG, lastB = r, g, b
			end

			cs:DrawModel()
		end
	end

	if lastR and (lastR ~= 1 or lastG ~= 1 or lastB ~= 1) then render.SetColorModulation(1, 1, 1) end
end




V.ArrivalTime = 0.42





function V.Arrival(from, at, angles, startTime, duration, startAngles)
	duration = duration or V.ArrivalTime

	if not from or from == vector_origin or not startTime or startTime <= 0 then return at, angles end

	local t = (CurTime() - startTime) / duration
	if t < 0 then t = 0 end
	if t >= 1.4 then return at, angles end

	if t >= 1 then

		local settle = (t - 1) / 0.4

		return at + Vector(0, 0, math.sin(settle * math.pi) * 1.4 * (1 - settle)), angles
	end

	local eased = 1 - (1 - t) ^ 3

	local lift = math.min(9, from:Distance(at) * 0.18)
	local pos = LerpVector(eased, from, at) + Vector(0, 0, math.sin(t * math.pi) * lift)
	local start = startAngles or Angle(0, (at - from):Angle().y, 0)

	return pos, LerpAngle(eased, start, angles)
end


function V.CarryStart(dropper, from)
	if dropper == LocalPlayer() and IsValid(dropper) and not dropper:ShouldDrawLocalPlayer() and FW.Carry and FW.Carry.HandStart then
		return FW.Carry.HandStart(dropper)
	end

	return from
end


function V.Split(from, at, angles, startTime)
	if not startTime or startTime <= 0 then return at, angles end

	local t = (CurTime() - startTime) / 0.55
	if t >= 1 then return at, angles end

	t = math.max(0, t)

	local eased = 1 - (1 - t) * (1 - t)
	local turned = Angle(angles.p, angles.y, angles.r)

	turned:RotateAroundAxis(angles:Forward(), (1 - eased) * 140)

	return LerpVector(eased, from, at) + Vector(0, 0, math.sin(t * math.pi) * 13), turned
end





function V.Rolling(ent, pos, angles, radius, sound)
	local last = ent.FWRollPos
	local turn, travelled = ent.FWRoll or 0, ent.FWTravel or 0

	ent.FWRollPos = Vector(pos.x, pos.y, pos.z)
	if not last then return turn, 0 end

	local move = pos - last
	local distance = move:Length()


	if distance < 0.01 or distance > 120 then return turn, 0 end

	turn = (turn + math.deg(move:Dot(angles:Forward()) / radius)) % 360
	travelled = travelled + distance

	if travelled >= 85 then
		travelled = 0

		if sound then
			local path = FW.Sound(sound)
			if path then ent:EmitSound(path, 58, math.random(85, 110), 0.3) end
		end

		V.Dust(pos - angles:Forward() * 24, 2, 7)
	end

	ent.FWRoll, ent.FWTravel = turn, travelled

	return turn, math.sin(travelled / 85 * math.pi * 4) * 0.35
end




function emitterAt(pos)
	local cfg = FW.Config.Effects
	if EyePos():DistToSqr(pos) > cfg.MaxDistance * cfg.MaxDistance then return end

	return ParticleEmitter(pos)
end

function V.Dust(pos, count, size, color)
	local emitter = emitterAt(pos)
	if not emitter then return end

	for _ = 1, math.min(24, count) do
		local puff = emitter:Add(FW.Config.Effects.DustMaterial, pos + VectorRand() * size * 0.5)

		if puff then
			puff:SetVelocity(VectorRand() * size * 1.6 + Vector(0, 0, size * 1.2))
			puff:SetDieTime(math.Rand(0.6, 1.3))
			puff:SetStartAlpha(70)
			puff:SetEndAlpha(0)
			puff:SetStartSize(size * 0.5)
			puff:SetEndSize(size * math.Rand(1.6, 2.4))
			puff:SetRoll(math.Rand(0, 360))
			puff:SetRollDelta(math.Rand(-0.6, 0.6))
			puff:SetGravity(Vector(0, 0, 6))
			puff:SetAirResistance(90)

			if color then puff:SetColor(color[1], color[2], color[3]) else puff:SetColor(165, 145, 120) end
		end
	end

	emitter:Finish()
end


function V.Drops(pos, count)
	local emitter = emitterAt(pos)
	if not emitter then return end

	for _ = 1, math.min(40, count) do
		local drop = emitter:Add("effects/splash4", pos + Vector(math.Rand(-7, 7), math.Rand(-7, 7), math.Rand(0, 6)))

		if drop then
			drop:SetVelocity(Vector(math.Rand(-14, 14), math.Rand(-14, 14), math.Rand(-40, 10)))
			drop:SetDieTime(math.Rand(0.5, 0.9))
			drop:SetStartAlpha(200)
			drop:SetEndAlpha(0)
			drop:SetStartSize(math.Rand(0.6, 1.3))
			drop:SetEndSize(0.3)
			drop:SetGravity(Vector(0, 0, -420))
			drop:SetCollide(true)
			drop:SetBounce(0.1)
			drop:SetColor(150, 190, 235)
		end
	end

	emitter:Finish()
end


V.SpraySpeed = 300

function V.Spray(pos, dir, strength)
	local emitter = emitterAt(pos)
	if not emitter then return end

	strength = strength or 1

	for i = 1, 7 do
		local drop = emitter:Add("effects/splash4", pos)

		if drop then
			local speed = V.SpraySpeed * strength * math.Rand(0.45, 1.04)

			drop:SetVelocity(dir * speed + VectorRand() * 6)
			drop:SetDieTime(math.Rand(0.8, 1.2))
			drop:SetStartAlpha(i <= 5 and 190 or 90)
			drop:SetEndAlpha(0)
			drop:SetStartSize(i <= 5 and math.Rand(0.7, 1.3) or math.Rand(2.5, 4))
			drop:SetEndSize(i <= 5 and 0.5 or 6)
			drop:SetGravity(Vector(0, 0, i <= 5 and -420 or -160))
			drop:SetAirResistance(i <= 5 and 4 or 60)
			drop:SetCollide(true)
			drop:SetBounce(0.05)
			drop:SetColor(160, 200, 240)
		end
	end

	emitter:Finish()
end

function V.Leaves(pos, species, count, spread)
	local cfg = FW.Config.Effects
	local color, materials = cfg.LeafColors[species or ""], cfg.LeafMaterials
	if not color or #materials == 0 then return end

	local emitter = emitterAt(pos)
	if not emitter then return end

	for _ = 1, math.min(48, count) do
		local leaf = emitter:Add(materials[math.random(#materials)], pos + Vector(math.Rand(-spread, spread), math.Rand(-spread, spread), math.Rand(-spread, spread) * 0.4))

		if leaf then
			local light = math.Rand(0.75, 1.2)

			leaf:SetVelocity(VectorRand() * 30 + Vector(0, 0, 12))
			leaf:SetDieTime(math.Rand(2, 3.6))
			leaf:SetStartAlpha(255)
			leaf:SetEndAlpha(0)
			leaf:SetStartSize(math.Rand(2, 3.6))
			leaf:SetEndSize(1.4)
			leaf:SetRoll(math.Rand(0, 360))
			leaf:SetRollDelta(math.Rand(-5, 5))
			leaf:SetGravity(Vector(math.Rand(-14, 14), math.Rand(-14, 14), -75))
			leaf:SetAirResistance(45)
			leaf:SetColor(math.min(255, color[1] * light), math.min(255, color[2] * light), math.min(255, color[3] * light))
		end
	end

	emitter:Finish()
end




local function setOutfit(ply, wear)
	local key = wear and string.lower(ply:GetModel() or "") or false
	if ply.FWOutfitKey == key then return end


	for _, index in ipairs(ply.FWOutfitSlots or {}) do ply:SetSubMaterial(index, "") end

	ply.FWOutfitKey, ply.FWOutfitSlots = key, {}
	if not wear then return end

	local outfit = FW.Config.BuyerNPC.Outfit or {}

	for index, path in ipairs(ply:GetMaterials() or {}) do
		for suffix, replacement in pairs(outfit) do
			if string.EndsWith(string.lower(path), suffix) then
				ply:SetSubMaterial(index - 1, replacement)
				table.insert(ply.FWOutfitSlots, index - 1)
			end
		end
	end
end

hook.Add("PrePlayerDraw", "ForestWorks.Look", function(ply)
	local look = FW.Config.LumberjackLook
	if not look then return end

	setOutfit(ply, look.Enabled and look.Outfit and ply:Alive() and FW.IsLumberjack(ply))
end)


function V.HatAllowed(ply, look)
	local model = string.lower(ply:GetModel() or "")

	for _, prefix in ipairs(look.NoHatModels or {}) do
		if isstring(prefix) and prefix ~= "" and string.find(model, string.lower(prefix), 1, true) == 1 then return false end
	end

	return true
end

hook.Add("PostPlayerDraw", "ForestWorks.Hat", function(ply)
	local look, cfg = FW.Config.LumberjackLook, FW.Config.BuyerNPC
	if not look or not look.Enabled or not look.Hat or not ply:Alive() or not FW.IsLumberjack(ply) then return end
	if not V.HatAllowed(ply, look) then return end
	if EyePos():DistToSqr(ply:GetPos()) > 2000 * 2000 then return end

	local bone = cfg.HatBone and ply:LookupBone(cfg.HatBone)
	local matrix = bone and ply:GetBoneMatrix(bone)
	if not matrix then return end

	local hat = V.Shared("LumberjackHat")
	if hat.emergency then return end

	local pos, angles = LocalToWorld(cfg.HatPos, cfg.HatAngle, matrix:GetTranslation(), matrix:GetAngles())

	V.Draw(hat, pos, angles, { mul = cfg.HatScale })
end)









local STRAP_X, STRAP_TOP, STRAP_HALF, STRAP_SIDE = { -19, 19 }, 12.38, 1.18, 9.92
local STRAP_TIERS = { { 95, 5 }, { 88, 4 }, { 80, 3 }, { 70, 2 }, { 0, 1 } }
local STRAP_BADGE = Vector(-12.6, 0, STRAP_TOP - 0.04)
local BADGE_COLORS = { Color(0, 0, 0), Color(0, 0, 0), Color(255, 255, 255) }

function V.BundleStraps(pos, angles, species, quality, mul)
	local distance = EyePos():DistToSqr(pos)
	if distance > 700 * 700 then return end

	mul = mul or Vector(1, 1, 1)

	local tier = 1
	for _, row in ipairs(STRAP_TIERS) do
		if quality >= row[1] then tier = row[2] break end
	end

	local rgb = FW.Config.Planter.RarityColors[tier] or { 170, 176, 168 }
	local light = render.GetLightColor(pos + Vector(0, 0, 10))
	local level = math.Clamp((light.x + light.y + light.z) / 3 * 2.2, 0.18, 1)
	local color = Color(rgb[1] * level, rgb[2] * level, rgb[3] * level)
	local sx, sy, sz = mul.x, mul.y, mul.z

	render.SetColorMaterial()

	for _, x in ipairs(STRAP_X) do
		local x1, x2 = (x - STRAP_HALF) * sx, (x + STRAP_HALF) * sx
		local side, top, low = STRAP_SIDE * sy, STRAP_TOP * sz, 0.3 * sz

		render.DrawBox(pos, angles, Vector(x1, -side, top - 0.02), Vector(x2, side, top + 0.4 * sz), color)
		render.DrawBox(pos, angles, Vector(x1, -side, low), Vector(x2, -side + 0.32 * sy, top + 0.4 * sz), color)
		render.DrawBox(pos, angles, Vector(x1, side - 0.32 * sy, low), Vector(x2, side, top + 0.4 * sz), color)
	end

	if distance > 260 * 260 then return end

	local def = FW.SpeciesData(species)
	if not def then return end

	local at = LocalToWorld(Vector(STRAP_BADGE.x * sx, 0, STRAP_BADGE.z * sz), angle_zero, pos, angles)
	local face = Angle(angles.p, angles.y, angles.r)
	face:RotateAroundAxis(face:Up(), -90)

	cam.Start3D2D(at, face, 0.05 * sx)
		local wood = def.Color or { 200, 160, 110 }
		local size = 88


		local rim, inner, tint = BADGE_COLORS[1], BADGE_COLORS[2], BADGE_COLORS[3]
		rim.r, rim.g, rim.b = math.Round(30 * level), math.Round(24 * level), math.Round(18 * level)
		inner.r, inner.g, inner.b = math.Round(wood[1] * level), math.Round(wood[2] * level), math.Round(wood[3] * level)
		tint.r = math.Round(255 * level)
		tint.g, tint.b = tint.r, tint.r

		FW.UI.Box(-size / 2, -size / 2, size, size, rim, size / 2)
		FW.UI.Box(-size / 2 + 6, -size / 2 + 6, size - 12, size - 12, inner, size / 2 - 6)
		FW.UI.Icon("item_tree_" .. species, -size / 2 + 12, -size / 2 + 10, size - 24, tint)
	cam.End3D2D()
end




local FX_HIT, FX_CRITICAL, FX_LAND, FX_SPLIT, FX_PLANT, FX_WATER = 1, 2, 3, 4, 5, 6
local GRAVITY = Vector(0, 0, -600)


local function chips(pos, direction, count, spread, power, species)
	local materials = FW.Config.Effects.ChipMaterials
	if #materials == 0 then return end

	local emitter = emitterAt(pos)
	if not emitter then return end

	local def = FW.SpeciesData(species)
	local wood = def and def.Color or { 215, 175, 125 }

	for index = 1, math.min(40, count) do
		local at = pos + Vector(math.Rand(-spread, spread), math.Rand(-spread, spread), math.Rand(0, 4))
		local chip = emitter:Add(materials[math.random(#materials)], at)

		if chip then
			chip:SetVelocity((direction * math.Rand(50, 150) + VectorRand() * 55 + Vector(0, 0, 70)) * power)
			chip:SetDieTime(math.Rand(0.5, 1.2))
			chip:SetStartAlpha(255)
			chip:SetEndAlpha(0)

			local size = math.Rand(1.3, 2.4 + power * 1.1)
			chip:SetStartSize(size)
			chip:SetEndSize(size * 0.6)
			chip:SetRoll(math.Rand(0, 360))
			chip:SetRollDelta(math.Rand(-8, 8))
			chip:SetGravity(GRAVITY)
			chip:SetAirResistance(80)
			chip:SetCollide(true)
			chip:SetBounce(0.25)

			if index % 4 == 0 then
				chip:SetColor(80, 58, 42)
			else
				local light = math.Rand(0.85, 1.15)

				chip:SetColor(math.min(255, wood[1] * light), math.min(255, wood[2] * light), math.min(255, wood[3] * light))
			end
		end
	end

	emitter:Finish()
end

V.Chips = chips





local groundCount = 0

local function fadeOut(particle)
	particle:SetLifeTime(0)
	particle:SetDieTime(3)
	particle:SetStartAlpha(255)
	particle:SetEndAlpha(0)
end

local function groundChips(pos, count, spread, species)
	local cfg = FW.Config.Effects
	local materials = cfg.ChipMaterials
	local life = cfg.GroundChipLife or 60
	count = math.min(count, (cfg.GroundChipMax or 200) - groundCount)
	if count <= 0 or #materials == 0 or EyePos():DistToSqr(pos) > 1200 * 1200 then return end

	local emitter = emitterAt(pos)
	if not emitter then return end

	local def = FW.SpeciesData(species)
	local wood = def and def.Color or { 215, 175, 125 }
	local added = 0

	for _ = 1, count do
		local chip = emitter:Add(materials[math.random(#materials)], pos + Vector(math.Rand(-spread, spread), math.Rand(-spread, spread), 2))

		if chip then
			local light = math.Rand(0.8, 1.1)

			chip:SetVelocity(Vector(math.Rand(-60, 60), math.Rand(-60, 60), math.Rand(10, 60)))
			chip:SetDieTime(life + 3)
			chip:SetStartAlpha(255)
			chip:SetEndAlpha(255)
			local size = math.Rand(1.3, 2.3)
			chip:SetStartSize(size)
			chip:SetEndSize(size)
			chip:SetRoll(math.Rand(0, 360))
			chip:SetGravity(GRAVITY)
			chip:SetAirResistance(40)
			chip:SetCollide(true)
			chip:SetBounce(0.05)
			chip:SetLighting(true)
			chip:SetColor(math.min(255, wood[1] * light), math.min(255, wood[2] * light), math.min(255, wood[3] * light))
			chip:SetNextThink(CurTime() + life)
			chip:SetThinkFunction(fadeOut)

			added = added + 1
		end
	end

	emitter:Finish()

	groundCount = groundCount + added
	timer.Simple(life + 3, function() groundCount = math.max(0, groundCount - added) end)
end

V.GroundChips = groundChips

function V.Smoke(pos)
	if not V.SmokeEmitter then V.SmokeEmitter = ParticleEmitter(pos) end

	local emitter = V.SmokeEmitter
	if not emitter then return end

	if emitter.SetPos then emitter:SetPos(pos) end

	local p = emitter:Add("particle/smokesprites_000" .. math.random(1, 9), pos)
	if not p then return end

	p:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(18, 28)))
	p:SetDieTime(math.Rand(2.4, 3.4))
	p:SetStartAlpha(60)
	p:SetEndAlpha(0)
	p:SetStartSize(4)
	p:SetEndSize(26)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.6, 0.6))
	p:SetColor(150, 146, 140)
	p:SetAirResistance(30)
	p:SetGravity(Vector(0, 0, 6))
end




local GLOW = Material("sprites/light_glow02_add")
local LAMP = { run = Color(70, 255, 110), idle = Color(255, 176, 40), off = Color(255, 60, 50) }
local LIFT = { run = 0, idle = 3.2, off = 6.4 }


function V.MachineLights(ent, state)
	local cfg = FW.Config.StatusLights
	local spot = cfg and cfg[ent:GetClass()]
	if not spot or not LAMP[state] or EyePos():DistToSqr(ent:GetPos()) > 2500 * 2500 then return end

	local t = RealTime()
	local strength = state == "run" and 0.8 + 0.2 * math.sin(t * 7) or (state == "off" and (math.sin(t * 3) > 0 and 0.9 or 0.15) or 0.6)
	local color = LAMP[state]
	local pos = ent:LocalToWorld(spot + Vector(0, 0, LIFT[state]))

	render.SetMaterial(GLOW)
	render.DrawSprite(pos, 16 * strength, 16 * strength, Color(color.r, color.g, color.b, 255 * strength))
	render.DrawSprite(pos, 5, 5, Color(255, 255, 255, 200 * strength))

	if state ~= "run" then return end

	local light = DynamicLight(ent:EntIndex())

	if light then
		light.pos = pos
		light.r, light.g, light.b = color.r, color.g, color.b
		light.brightness = 1.2
		light.Decay = 600
		light.Size = 110
		light.DieTime = CurTime() + 0.2
	end


	local beacon = FW.Config.Beacons and FW.Config.Beacons[ent:GetClass()]

	if beacon and FW.MachineLevel(ent) >= 5 then
		local spin = (t * 5) % (math.pi * 2)
		local flash = ent:LocalToWorld(beacon + Vector(math.cos(spin) * 2.4, math.sin(spin) * 2.4, 0))

		render.DrawSprite(flash, 26, 26, Color(255, 168, 30, 230))
		render.DrawSprite(ent:LocalToWorld(beacon), 10, 10, Color(255, 220, 150, 200))
	end
end


local BEAM = Material("effects/lamp_beam")

function V.Lamps(ent, spots, lightSpot, size, brightness, beams)
	if EyePos():DistToSqr(ent:GetPos()) > 3000 * 3000 then return end


	local flicker = 0.94 + 0.06 * math.sin(RealTime() * 13 + ent:EntIndex())

	render.SetMaterial(GLOW)

	for _, spot in ipairs(spots) do
		local pos = ent:LocalToWorld(spot)

		render.DrawSprite(pos, 34 * flicker, 34 * flicker, Color(255, 180, 100, 110))
		render.DrawSprite(pos, 16, 16, Color(255, 214, 150, 220))
		render.DrawSprite(pos, 6, 6, Color(255, 250, 235, 255))
	end


	if beams then
		render.SetMaterial(BEAM)

		for _, spot in ipairs(beams) do
			local from = ent:LocalToWorld(spot)
			render.DrawBeam(from, from - ent:GetUp() * 46, 34, 0, 0.98, Color(255, 200, 130, 34 * flicker))
		end
	end

	if not lightSpot then return end

	local light = DynamicLight(ent:EntIndex() + 8192)

	if light then
		light.pos = ent:LocalToWorld(lightSpot)
		light.r, light.g, light.b = 255, 190, 120
		light.brightness = brightness or 1.6
		light.Decay = 400
		light.Size = size or 300
		light.DieTime = CurTime() + 0.3
	end
end


function V.DrawLevelKits(ent, prefix, pos, angles)
	for level = 3, FW.MachineLevel(ent) do
		local key = prefix .. "Kit" .. level

		if FW.Config.Models[key] then
			local kit = V.Shared(key)

			if not kit.emergency then V.Draw(kit, pos, angles, { level = FW.MachineLevel(ent) }) end
		end
	end
end





function V.DumpState(ent)
	local at = ent:GetNWFloat("FW.DumpAt", 0)
	if at <= 0 then return end

	local t = (CurTime() - at) / ((FW.Config.CordBuyer and FW.Config.CordBuyer.DumpTime) or 2.6)
	if t < 0 or t >= 1 then return end

	return t
end

local function dumpTilt(t)
	if t < 0.22 then local e = t / 0.22 return e * e * (3 - 2 * e) end
	if t < 0.72 then return 1 end

	local e = (t - 0.72) / 0.28

	return 1 - e * e * (3 - 2 * e)
end


function V.DumpTransform(pos, angles, t, pivot, maxTilt)
	local pivotWorld = LocalToWorld(pivot, angle_zero, pos, angles)
	local _, frame = LocalToWorld(vector_origin, Angle(-dumpTilt(t) * maxTilt, 0, 0), vector_origin, angles)

	return (LocalToWorld(-pivot, angle_zero, pivotWorld, frame)), frame
end

function V.DrawDumped(ent, bodyPos, bodyAngles, groundPos, groundAngles, t, slot, rearX, mul)
	local cargo = FW.ParseCargo(ent:GetNWString("FW.DumpLoad", ""))
	local key = ent:GetNWFloat("FW.DumpAt", 0)

	if ent.FWDumpKey ~= key then ent.FWDumpKey, ent.FWDumpDust = key, {} end

	for index, item in ipairs(cargo) do
		local start = slot(index - 1)
		local delay = 0.2 + (index - 1) * 0.02
		local s = math.Clamp((t - delay) / 0.38, 0, 1)
		local slide = s * s * (start.x - rearX + 14)
		local at = LocalToWorld(Vector(start.x - slide, start.y, start.z), angle_zero, bodyPos, bodyAngles)
		local angles = bodyAngles
		local fall = math.Clamp((t - delay - 0.38) / 0.2, 0, 1)

		if fall > 0 then
			local edge = LocalToWorld(Vector(rearX - 14, start.y, start.z), angle_zero, bodyPos, bodyAngles)
			local ground = LocalToWorld(Vector(rearX - 26 - (index % 3) * 7, start.y * 1.15, 2 + math.floor(index / 3) % 2 * 5), angle_zero, groundPos, groundAngles)

			at = LerpVector(fall * fall, edge, ground)
			angles = LerpAngle(fall, bodyAngles, groundAngles)

			if fall >= 1 and not ent.FWDumpDust[index] then
				ent.FWDumpDust[index] = true
				V.Dust(ground, 2, 9, { 205, 180, 140 })
			end
		end

		local sink = math.Clamp((t - 0.84) / 0.16, 0, 1)
		at = at - Vector(0, 0, sink * 9)

		V.Draw(V.Shared("PlankRefined"), at, angles, { mul = mul * (1 - sink * 0.4), species = item.species, shade = 1 - sink * 0.5 })
	end
end


local function bark(pos, direction, count)
	local materials = FW.Config.Effects.ChipMaterials
	local emitter = #materials > 0 and emitterAt(pos)
	if not emitter then return end

	for _ = 1, count do
		local flake = emitter:Add(materials[math.random(#materials)], pos + VectorRand() * 1.5)

		if flake then
			flake:SetVelocity(direction * math.Rand(60, 110) + VectorRand() * 30 + Vector(0, 0, 40))
			flake:SetDieTime(math.Rand(0.8, 1.4))
			flake:SetStartAlpha(255)
			flake:SetEndAlpha(0)
			flake:SetStartSize(math.Rand(1.8, 2.8))
			flake:SetEndSize(1.2)
			flake:SetRoll(math.Rand(0, 360))
			flake:SetRollDelta(math.Rand(-5, 5))
			flake:SetColor(62, 46, 34)
			flake:SetGravity(GRAVITY)
			flake:SetCollide(true)
			flake:SetBounce(0.2)
		end
	end

	emitter:Finish()
end





local function bite(pos, direction, species, strong)
	local cfg = FW.Config.Effects
	local materials = cfg.ChipMaterials
	local emitter = #materials > 0 and emitterAt(pos)
	if not emitter then return end

	local def = FW.SpeciesData(species)
	local wood = def and def.Color or { 215, 175, 125 }
	local out = Vector(direction.x, direction.y, 0)
	if out:LengthSqr() < 0.01 then out = Vector(1, 0, 0) end
	out:Normalize()
	local side = out:Cross(Vector(0, 0, 1))

	for _ = 1, strong and (cfg.BiteSplintersStrong or 7) or (cfg.BiteSplinters or 4) do
		local slab = emitter:Add(materials[math.random(#materials)], pos + VectorRand() * 1.2)

		if slab then
			local light = math.Rand(1.0, 1.25)

			slab:SetVelocity(out * math.Rand(110, 210) + side * math.Rand(-80, 80) + Vector(0, 0, math.Rand(70, 150)))
			slab:SetDieTime(math.Rand(1.3, 2.1))
			slab:SetStartAlpha(255)
			slab:SetEndAlpha(0)
			local size = math.Rand(3.0, strong and 5.2 or 4.4)
			slab:SetStartSize(size)
			slab:SetEndSize(size * 0.8)
			slab:SetStartLength(size * 2.2)
			slab:SetEndLength(size * 1.6)
			slab:SetRoll(math.Rand(0, 360))
			slab:SetRollDelta(math.Rand(-14, 14))
			slab:SetGravity(GRAVITY)
			slab:SetAirResistance(30)
			slab:SetCollide(true)
			slab:SetBounce(0.3)
			slab:SetLighting(true)
			slab:SetColor(math.min(255, wood[1] * light), math.min(255, wood[2] * light), math.min(255, wood[3] * light))
		end
	end


	for _ = 1, strong and 10 or 7 do
		local dust = emitter:Add(cfg.DustMaterial, pos + VectorRand() * 1.5)

		if dust then
			dust:SetVelocity(out * math.Rand(60, 140) + VectorRand() * 45 + Vector(0, 0, 20))
			dust:SetDieTime(math.Rand(0.5, 0.9))
			dust:SetStartAlpha(150)
			dust:SetEndAlpha(0)
			dust:SetStartSize(math.Rand(1.5, 3))
			dust:SetEndSize(math.Rand(6, 10))
			dust:SetRoll(math.Rand(0, 360))
			dust:SetGravity(Vector(0, 0, -120))
			dust:SetAirResistance(220)
			dust:SetColor(math.min(255, wood[1] * 1.15 + 20), math.min(255, wood[2] * 1.15 + 20), math.min(255, wood[3] * 1.15 + 20))
		end
	end

	emitter:Finish()
end

V.Bite = bite












local WOUND_REF = 37
local woundMaterials = {}

local function woundMaterial(kind, species)
	local key = kind .. "_" .. (species or "")
	local mat = woundMaterials[key]
	if mat then return mat end

	local params = { ["$vertexcolor"] = 1, ["$nocull"] = 1 }

	if kind == "wood" then
		params["$basetexture"] = "models/forestworks/shared/fw_plank_" .. species
		params["$ignorez"] = 1
	elseif kind == "veil" then
		params["$basetexture"] = "vgui/white"
		params["$vertexalpha"] = 1
		params["$translucent"] = 1
		params["$ignorez"] = 1
	elseif kind == "bark" then
		params["$basetexture"] = "models/forestworks/shared/fw_bark_" .. species
	else
		params["$basetexture"] = "vgui/white"
	end

	mat = CreateMaterial("fw_wound180_" .. key, "UnlitGeneric", params)
	woundMaterials[key] = mat

	return mat
end

V.Wounds = V.Wounds or {}

local function dropWound(wound)
	for _, imesh in pairs(wound.meshes) do imesh:Destroy() end

	wound.meshes = {}
end


local function bake(wound, name, list)
	local verts = {}

	for k = 1, #list, 4 do
		for _, i in ipairs({ 0, 1, 2, 0, 2, 3 }) do
			local q = list[k + i]

			verts[#verts + 1] = { pos = Vector(q[1], q[2], q[3]), u = q[4], v = q[5], color = Color(q[6], q[7], q[8], q[9]) }
		end
	end

	if #verts == 0 then return end

	local imesh = Mesh()
	imesh:BuildFromTriangles(verts)
	wound.meshes[name] = imesh
end

local function woundOf(R, p, species, index, even, light)
	local key = species .. "|" .. index .. (even and "|c" or "|d")
	local wound = V.Wounds[key]

	if wound and (math.abs(wound.p - p) > 0.0005 or math.abs(wound.R - R) > 0.01 or math.abs(wound.light - light) > 0.08) then
		dropWound(wound)
		wound = nil
	end

	if not wound then
		local built = FW.WoundMesh.Build(R, p, species, FW.SpeciesData(species).Color or { 215, 175, 125 }, index, even, light)

		wound = { p = p, R = R, light = light, meshes = {}, mouth = {} }

		for _, q in ipairs(built.mouth) do wound.mouth[#wound.mouth + 1] = Vector(q[1], q[2], q[3]) end
		for _, name in ipairs({ "top", "bottom", "veilTop", "veilBottom", "rimTop", "rimBottom", "lip", "splinters" }) do bake(wound, name, built[name]) end

		V.Wounds[key] = wound
	end

	wound.seen = RealTime()

	return wound
end


timer.Create("ForestWorks.Wounds", 5, 0, function()
	local now = RealTime()

	for key, wound in pairs(V.Wounds) do
		if now - wound.seen > 8 then
			dropWound(wound)
			V.Wounds[key] = nil
		end
	end
end)

local function maskQuad(a, b, c, d)
	render.DrawQuad(a, b, c, d, color_white)
	render.DrawQuad(d, c, b, a, color_white)
end

function V.Wound(origin, frame, R, progress, species, index, since, even)
	local def = FW.SpeciesData(species)
	if not def or progress <= 0.002 or EyePos():DistToSqr(origin) > (FW.Config.Chopping.WoundDistance or 1600) ^ 2 then return end

	local light = render.GetLightColor(origin)
	local lum = math.Clamp((light.x + light.y + light.z) / 3 * 1.5 + 0.35, 0.35, 1.1)
	local wound = woundOf(R, math.Clamp(progress, 0, 1), species, index, even, lum)
	local meshes = wound.meshes


	render.SetStencilEnable(true)
	render.ClearStencil()
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(WOUND_REF)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)

	render.SetColorMaterial()
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)

	local mouth = wound.mouth
	local function at(v) return (LocalToWorld(v, angle_zero, origin, frame)) end

	for k = 1, #mouth, 4 do maskQuad(at(mouth[k]), at(mouth[k + 1]), at(mouth[k + 2]), at(mouth[k + 3])) end

	render.OverrideDepthEnable(false)
	render.OverrideColorWriteEnable(false)



	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)

	local matrix = Matrix()
	matrix:SetTranslation(origin)
	matrix:SetAngles(frame)

	local wood, veil = woundMaterial("wood", species), woundMaterial("veil")
	local above = (EyePos() - origin):Dot(frame:Up()) > 0
	local far, near = above and "top" or "bottom", above and "bottom" or "top"
	local FAR, NEAR = above and "Top" or "Bottom", above and "Bottom" or "Top"


	local flash = since and since < 0.3 and 1 + 0.35 * (1 - since / 0.3) or 1
	local glow = Vector(flash, flash, flash)

	wood:SetVector("$color2", glow)
	veil:SetVector("$color2", glow)

	cam.PushModelMatrix(matrix)

	render.SetMaterial(wood)
	meshes[far]:Draw()
	meshes[near]:Draw()

	render.SetMaterial(veil)
	meshes["veil" .. FAR]:Draw()
	meshes["rim" .. FAR]:Draw()
	meshes["veil" .. NEAR]:Draw()
	meshes["rim" .. NEAR]:Draw()

	render.SetStencilEnable(false)


	if EyePos():DistToSqr(origin) < 700 * 700 then
		render.SetMaterial(woundMaterial("bark", species))
		meshes.lip:Draw()

		render.SetMaterial(woundMaterial("chip"))
		meshes.splinters:Draw()
	end

	cam.PopModelMatrix()
end





V.FlyingChips = V.FlyingChips or {}

function V.ThrowChips(pos, direction, count, species, power)
	local cfg = FW.Config.Effects
	local list = V.FlyingChips

	local level = FW.Quality()
	if level < 2 then count = level == 0 and 0 or math.ceil(count / 2) end
	if count <= 0 or V.Shared("WoodChip").emergency or EyePos():DistToSqr(pos) > 900 * 900 then return end


	local kinds = { "WoodChip" }
	if not V.Shared("WoodSplinter").emergency then kinds[#kinds + 1] = "WoodSplinter" end
	if not V.Shared("BarkFlake").emergency then kinds[#kinds + 1] = "BarkFlake" end

	local side = direction:Cross(Vector(0, 0, 1))
	if side:LengthSqr() < 0.01 then side = Vector(0, 1, 0) end
	side:Normalize()

	for _ = 1, count do
		while #list >= (cfg.WoodChipMax or 60) do table.remove(list, 1) end

		list[#list + 1] = {
			pos = pos + direction * 2 + VectorRand() * 1.5,
			vel = (direction * math.Rand(40, 120) + side * math.Rand(-95, 95) + Vector(0, 0, math.Rand(95, 190))) * (power or 1),
			ang = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180)),
			spin = Angle(math.Rand(-700, 700), math.Rand(-500, 500), math.Rand(-700, 700)),
			size = math.Rand(0.5, 1.15),
			model = math.random() < 0.46 and "WoodChip" or kinds[math.random(#kinds)],
			species = species,
			born = CurTime(),
		}
	end
end

local chipMins, chipMaxs = Vector(-0.6, -0.6, -0.6), Vector(0.6, 0.6, 0.6)

hook.Add("PostDrawOpaqueRenderables", "ForestWorks.WoodChips", function(depth, skybox)
	if depth or skybox then return end

	local list = V.FlyingChips
	if #list == 0 then return end

	local now = CurTime()
	local dt = V.ChipsAt and math.Clamp(now - V.ChipsAt, 0, 0.05) or 0
	V.ChipsAt = now

	local life = FW.Config.Effects.WoodChipLife or 16

	for index = #list, 1, -1 do
		local chip = list[index]
		local age = now - chip.born

		if age > life then
			table.remove(list, index)
		else
			if not chip.rest and dt > 0 then
				chip.vel = chip.vel + Vector(0, 0, -600 * dt)

				local to = chip.pos + chip.vel * dt
				local tr = util.TraceHull({ start = chip.pos, endpos = to, mins = chipMins, maxs = chipMaxs, mask = MASK_SOLID_BRUSHONLY })

				if tr.StartSolid or age > 5 then
					chip.rest = true
				elseif tr.Hit then
					local into = chip.vel:Dot(tr.HitNormal)

					chip.pos = tr.HitPos
					chip.vel = (chip.vel - tr.HitNormal * into) * 0.55 - tr.HitNormal * into * 0.28
					chip.spin = Angle(chip.spin.p * 0.4, chip.spin.y * 0.5, chip.spin.r * 0.4)

					if tr.HitNormal.z > 0.6 and chip.vel:LengthSqr() < 55 * 55 then chip.rest = true end
				else
					chip.pos = to
				end

				chip.ang = Angle(chip.ang.p + chip.spin.p * dt, chip.ang.y + chip.spin.y * dt, chip.ang.r + chip.spin.r * dt)
			elseif chip.rest and not chip.flat then

				local side = math.abs(math.AngleDifference(chip.ang.r, 0)) > 90 and 180 or 0
				local k = math.min(1, dt * 14)

				chip.ang = Angle(chip.ang.p + math.AngleDifference(0, chip.ang.p) * k, chip.ang.y, chip.ang.r + math.AngleDifference(side, chip.ang.r) * k)
				if math.abs(math.AngleDifference(chip.ang.p, 0)) < 2 and math.abs(math.AngleDifference(chip.ang.r, side)) < 2 then chip.flat = true end
			end

			local fade = math.Clamp((life - age) / 1.5, 0, 1)

			V.Draw(V.Shared(chip.model or "WoodChip"), chip.pos, chip.ang, { mul = chip.size * fade, species = chip.species })
		end
	end
end)





local LITTER = { 0.06, 0.34, 0.66 }

function V.Litter(ent, key, at, yaw, spread, progress, species)
	if FW.Config.Effects.Litter == false or FW.Quality() == 0 or progress < LITTER[1] or EyePos():DistToSqr(at) > 900 * 900 then return end

	local visual = V.Shared("ChipLitter")
	if visual.emergency then return end


	ent.FWLitter = ent.FWLitter or {}

	local spot = ent.FWLitter[key]

	if not spot or spot.from:DistToSqr(at) > 16 then
		local tr = util.TraceLine({ start = at + Vector(0, 0, 24), endpos = at - Vector(0, 0, 60), mask = MASK_SOLID_BRUSHONLY })
		local normal = tr.Hit and tr.HitNormal.z > 0.6 and tr.HitNormal or Vector(0, 0, 1)
		local forward = Angle(0, yaw, 0):Forward()

		spot = { from = at, pos = tr.Hit and not tr.StartSolid and tr.HitPos or at, ang = (forward - normal * forward:Dot(normal)):AngleEx(normal) }
		if ent.FWLitterMin then spot.pos = Vector(spot.pos.x, spot.pos.y, math.max(spot.pos.z, ent.FWLitterMin)) end

		ent.FWLitter[key] = spot
	end

	for layer, from in ipairs(LITTER) do
		if progress >= from then
			local grown = math.min(1, 0.55 + (progress - from) * 2.2)
			local turned = Angle(spot.ang.p, spot.ang.y, spot.ang.r)

			turned:RotateAroundAxis(spot.ang:Up(), (layer - 2) * 23)
			V.Draw(visual, spot.pos + spot.ang:Up() * (layer - 1) * 0.35, turned, { mul = Vector(spread * grown, spread * grown * (1 - 0.1 * layer), spread), species = species })
		end
	end
end

net.Receive("ForestWorks.Effect", function()
	local kind = net.ReadUInt(3)
	local species = FW.Config.SpeciesOrder[net.ReadUInt(4) + 1]
	local pos = net.ReadVector()
	local direction = net.ReadNormal()

	local cfg = FW.Config.Effects

	if kind == FX_HIT then
		chips(pos, direction, cfg.Chips, 2.5, 1, species)
		groundChips(pos, cfg.GroundChips or 0, 10, species)
		bark(pos, direction, 3)
		V.ThrowChips(pos, direction, cfg.WoodChips or 2, species, 0.85)
		bite(pos, direction, species, false)
		V.Dust(pos, 1, 5, { 205, 175, 135 })
	elseif kind == FX_CRITICAL then
		chips(pos, direction, cfg.CriticalChips, 3, 1.4, species)
		chips(pos, direction, 6, 1.5, 0.7, species)
		groundChips(pos, (cfg.GroundChips or 0) + 1, 12, species)
		bark(pos, direction, 5)
		V.ThrowChips(pos, direction, cfg.WoodChipsStrong or 4, species, 1)
		bite(pos, direction, species, true)
		V.Dust(pos, 3, 6, { 220, 190, 145 })
	elseif kind == FX_SPLIT then
		chips(pos, direction, cfg.CriticalChips * 2, 14, 1.2, species)
		groundChips(pos, (cfg.GroundChips or 0) * 2, 16, species)
		V.ThrowChips(pos + Vector(0, 0, 4), direction, math.floor((cfg.WoodChipsSplit or 9) / 2), species, 1.1)
		V.ThrowChips(pos + Vector(0, 0, 4), -direction, math.ceil((cfg.WoodChipsSplit or 9) / 2), species, 1.1)
		V.Dust(pos, 6, 12, { 210, 180, 140 })
	elseif kind == FX_PLANT then
		V.Dust(pos + Vector(0, 0, 3), 8, 7, { 95, 70, 45 })
		V.Leaves(pos + Vector(0, 0, 16), species, 6, 8)
	elseif kind == FX_WATER then
		V.Drops(pos, 26)
	elseif kind == FX_LAND then
		chips(pos, Vector(0, 0, 1), cfg.CriticalChips, 70, 1, species)


		for step = -2, 2 do V.Dust(pos + direction * step * 45, 4, 18) end

		V.Leaves(pos + direction * 90 + Vector(0, 0, 45), species, 40, 70)



		local def = FW.SpeciesData(species)
		local height = def and def.Height or 420

		for k = 0, 4 do
			local at = pos + direction * (height * 0.25 + k * height * 0.13) + Vector(0, 0, 18)

			V.Leaves(at, species, 16, 60)
			V.Dust(at, 3, 22, { 125, 112, 92 })
			chips(at, Vector(0, 0, 1), 5, 34, 1.7, species)
		end

		timer.Simple(0.5, function()
			for k = 0, 3 do V.Leaves(pos + direction * (height * 0.3 + k * height * 0.15) + Vector(0, 0, 70), species, 8, 90) end
		end)

		util.ScreenShake(pos, 1.5, 6, 0.5, 700)
	end
end)




V.Nodes = V.Nodes or {}
V.NodesUntil = V.NodesUntil or 0

net.Receive("ForestWorks.Nodes", function()
	local seconds = net.ReadUInt(10)
	local list = FW.ReadBlob()
	if not list then return end

	V.Nodes, V.NodesUntil = list, RealTime() + seconds
end)

local function circle(center, radius, color)
	local segments = 40
	local previous = center + Vector(radius, 0, 0)

	for index = 1, segments do
		local a = index / segments * math.pi * 2
		local point = center + Vector(math.cos(a) * radius, math.sin(a) * radius, 0)

		render.DrawLine(previous, point, color, true)
		previous = point
	end
end

local UP = Vector(0, 0, 1)

local function drawPlantGhost(ply)
	local start = ply:GetShootPos()
	local tr = util.TraceLine({
		start = start, endpos = start + ply:GetAimVector() * FW.Config.Planting.Range,
		filter = ply, mask = MASK_SOLID,
	})
	if not tr.Hit then return end


	local good = tr.HitWorld and not tr.HitSky and tr.HitNormal.z >= 0.8
	local color = FW.UI.Color(good and "Good" or "Bad")
	local pos = tr.HitPos + Vector(0, 0, 2)

	circle(pos, 20, color)
	circle(pos, 8, color)
	render.DrawLine(pos, pos + UP * 45, color, true)
end

local function drawFallDirection(ply, tree)
	local yaw = Angle(0, EyeAngles().y, 0)
	local forward, right = yaw:Forward(), yaw:Right()
	local base = tree:GetPos() + Vector(0, 0, 10)
	local tip = base + forward * 100
	local color = FW.UI.Color("Accent")

	render.DrawLine(base, tip, color, true)
	render.DrawLine(tip, tip - forward * 18 + right * 12, color, true)
	render.DrawLine(tip, tip - forward * 18 - right * 12, color, true)
end


function V.ChainSnapOf(held)
	local owner = held:GetFWOwner()

	return FW.ChainSnap(held, function(other)
		return other:GetNWBool("FW.Bought", false) and other:GetFWOwner() == owner
	end)
end

local function drawChainGuide(held)
	local chain = FW.Config.Chain
	local mine = chain and chain.Ports[held:GetClass()]
	if not mine then return end

	local lift = Vector(0, 0, 30)
	local free, snap = FW.UI.Color("Accent"), FW.UI.Color("Good")
	local owner = held:GetFWOwner()

	for _, p in ipairs(mine) do
		circle(held:LocalToWorld(p.pos) + lift, 9, free)
	end


	for class, ports in pairs(chain.Ports) do
		if FW.ChainPair(held:GetClass(), class) then
			for _, other in ipairs(ents.FindByClass(class)) do
				if other ~= held and other:GetNWBool("FW.Bought", false) and other:GetFWOwner() == owner
					and other:GetPos():DistToSqr(held:GetPos()) <= chain.Search * chain.Search then
					for _, q in ipairs(ports) do circle(other:LocalToWorld(q.pos) + lift, 9, free) end
				end
			end
		end
	end

	local best = V.ChainSnapOf(held)
	if not best then return end

	local a, b = best.from + Vector(0, 0, held:GetPos().z + 30), best.to + Vector(0, 0, best.other:GetPos().z + 30)
	local pulse = 12 + math.sin(RealTime() * 8) * 3

	render.DrawLine(a, b, snap, false)
	circle(b, pulse, snap)
	circle(b, 5, snap)
end

hook.Add("PostDrawTranslucentRenderables", "ForestWorks.Markers", function(depth, skybox)
	if depth or skybox then return end

	if RealTime() < V.NodesUntil then
		local zone, point = FW.UI.Color("Good"), FW.UI.Color("Accent")

		for _, node in ipairs(V.Nodes) do
			local pos = Vector(node.x, node.y, node.z + 4)

			if node.kind == "zone" then circle(pos, node.radius or 0, zone) end

			render.DrawLine(pos, pos + UP * 70, node.kind == "zone" and zone or point, false)
		end
	end

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local moving = ply:GetNWEntity("FW.Moving")
	if IsValid(moving) then drawChainGuide(moving) end

	if FW.IsPlanting(ply) then return drawPlantGhost(ply) end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.IsForestWorksTool then return end

	local focus, distance = FW.HUD.CutTarget()

	if IsValid(focus) and focus:GetClass() == "fw_tree" and distance <= FW.Config.Harvest.HitRange + 30 then
		drawFallDirection(ply, focus)
	end
end)




local ambientAt = 0

hook.Add("Think", "ForestWorks.Ambient", function()
	local cfg = FW.Config.Ambient
	if not cfg or not cfg.Enabled then return end

	local now = CurTime()
	if now < ambientAt then return end

	ambientAt = now + math.Rand(cfg.Gap[1], cfg.Gap[2])

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local eye, limit, near = ply:EyePos(), cfg.Radius * cfg.Radius, 0

	for _, tree in ipairs(ents.FindByClass("fw_tree")) do
		if tree:GetPos():DistToSqr(eye) < limit then
			near = near + 1
			if near >= cfg.MinTrees then break end
		end
	end

	if near < cfg.MinTrees then return end

	local total = 0
	for _, set in ipairs(cfg.Sets) do total = total + set.weight end

	local pick = math.Rand(0, total)

	for _, set in ipairs(cfg.Sets) do
		pick = pick - set.weight

		if pick <= 0 then
			local direction = VectorRand()
			direction.z = 0
			direction:Normalize()

			sound.Play(set.sounds[math.random(#set.sounds)], eye + direction * math.Rand(250, 650) + Vector(0, 0, math.Rand(40, 260)),
				set.level, math.random(set.pitch[1], set.pitch[2]), cfg.Volume)

			return
		end
	end
end)

