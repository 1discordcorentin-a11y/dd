-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zafx/client/player.lua
ZaPcf = ZaPcf or {}

local UNITS_PER_M = 100 / 2.54
local AXIS = {2, 3, 1}
local FPS = 60
local EPS = 1e-6
local PLANAR_RATIO = 0.05
local SET_TIMEOUT_FRAMES = 900
local REMOTE_TIMEOUT_TICKS = 180
local DEFAULT_SEED = 1
local SEED_STEP = 100
local DECODE = 2.2
local MOVE_BEAM = 4
local MOVE_PARABOLA = 2
local PARABOLA_DT = 1 / 30
local SPAWN = {
	ON_TARGET = 1,
	CASTER_OFFSET = 4,
	TARGET_GROUND = 5
}
local END_VISUAL = "end"
local TARGET_NODES = {"eff_lockon01", "eff_center01", "loc_eff_eye"}
local SIZE_SCALE = {[0] = 0.8, [1] = 1, [2] = 1.4, [3] = 1.6}
local DRAWN_MODES = {quad = true, uv = true, refract = true}
local FADE_CP = 1
local SCALE_CP = 2
local SCALE_FADE_CP = 3
local CAM_CP = 4

local function contentPath(path)
	return string.lower((string.gsub(string.gsub(path, "^lua/", "materials/zadata/"), "%.lua$", ".vmt")))
end

local function readData(path)
	return file.Read(contentPath(path), "GAME") or file.Read(path, "GAME")
end

local function include(path)
	local code = readData(path)
	if not code then
		error("introuvable : " .. path)
	end

	local fn = CompileString(code, path, false)
	if isstring(fn) then
		error(fn)
	end

	return fn
end

local Core = ZaPcf.Core or include("lua/zarev/core.lua")()

local function optional(path)
	return readData(path) and include(path)() or {}
end

local SizeCategory = optional("lua/zarev/data/size_category.lua")
local SizeCategoryOybn = optional("lua/zarev/data/size_category_oybn.lua")
local Mat4Mul, Mat4Apply = Core.Mat4Mul, Core.Mat4Apply

ZaPcf.Data = ZaPcf.Data or {}
ZaPcf.Attacks = {}

local function toSource(g)
	return Vector(g[3], g[1], g[2]) * UNITS_PER_M
end

local function toGame(v)
	return {v.y / UNITS_PER_M, v.z / UNITS_PER_M, v.x / UNITS_PER_M}
end

local function matrixFromSource(pos, ang)
	local cols = {ang:Forward(), -ang:Right(), ang:Up()}
	local m = Core.Mat4Identity()
	for i = 1, 3 do
		for j = 1, 3 do
			m[i][j] = cols[AXIS[j]][AXIS[i]]
		end
		m[i][4] = pos[AXIS[i]] / UNITS_PER_M
	end

	return m
end

local function templateMatrix(srt, extra)
	local s = srt and srt.scale or {1, 1, 1}
	local r = srt and srt.rotate or {0, 0, 0}
	local t = srt and srt.translate or {0, 0, 0}
	extra = extra or {1, 1, 1}
	local rot = Core.EmitterSrt({RotateX = r[1], RotateY = r[2], RotateZ = r[3], ScaleX = 1, ScaleY = 1, ScaleZ = 1,
		TransX = 0, TransY = 0, TransZ = 0})
	local m = Core.Mat4Identity()
	for i = 1, 3 do
		for j = 1, 3 do
			m[i][j] = rot[i][j] * s[j] * extra[j]
		end
		m[i][4] = t[i]
	end

	return m
end

local function freshMaterial(key, id, fallback)
	local dir = "materials/zarev/" .. key .. "/"
	local best, bestTime
	for _, f in ipairs(file.Find(dir .. id .. "_*.vmt", "GAME")) do
		local hash = string.sub(f, #id + 2, -5)
		local t = file.Time(dir .. f, "GAME")
		if string.match(hash, "^%x%x%x%x%x%x%x%x$") and (not bestTime or t > bestTime) then
			best, bestTime = f, t
		end
	end

	return best and "zarev/" .. key .. "/" .. string.sub(best, 1, -5) or fallback
end

local function basisVids(verts)
	local function dist2(a, b)
		return (a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2
	end

	local function pick(score)
		local best, bestScore = 1, -1
		for i, v in ipairs(verts) do
			local s = score(v.pos)
			if s > bestScore then
				best, bestScore = i, s
			end
		end

		return best
	end

	local a = 1
	local b = pick(function(p) return dist2(p, verts[a].pos) end)
	local pa, pb = verts[a].pos, verts[b].pos
	local ab = {pb[1] - pa[1], pb[2] - pa[2], pb[3] - pa[3]}
	local function cross(u, v)
		return {u[2] * v[3] - u[3] * v[2], u[3] * v[1] - u[1] * v[3], u[1] * v[2] - u[2] * v[1]}
	end
	local function rel(p)
		return {p[1] - pa[1], p[2] - pa[2], p[3] - pa[3]}
	end
	local c = pick(function(p)
		local x = cross(ab, rel(p))

		return x[1] ^ 2 + x[2] ^ 2 + x[3] ^ 2
	end)
	local n = cross(ab, rel(verts[c].pos))
	local nl = math.sqrt(n[1] ^ 2 + n[2] ^ 2 + n[3] ^ 2)
	local d = pick(function(p)
		local r = rel(p)

		return math.abs(n[1] * r[1] + n[2] * r[2] + n[3] * r[3])
	end)
	local function point(i)
		return {vid = i, v = verts[i]}
	end
	local r = rel(verts[d].pos)
	local depth = math.abs(n[1] * r[1] + n[2] * r[2] + n[3] * r[3]) / math.max(nl, EPS)
	local span = math.sqrt(dist2(pa, pb))
	if depth > PLANAR_RATIO * span then
		return {point(a), point(b), point(c), point(d)}
	end

	local k = span / math.max(nl, EPS)
	local va = verts[a]
	local virtual = {pos = {pa[1] + n[1] * k, pa[2] + n[2] * k, pa[3] + n[3] * k}, uv = va.uv, nrm = va.nrm}

	return {point(a), point(b), point(c), {vid = a, v = virtual}}
end

local function basisInverse(basis)
	local m = {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {1, 1, 1, 1}}
	for k, b in ipairs(basis) do
		local p = b.v.pos
		m[1][k], m[2][k], m[3][k] = p[1], p[2], p[3]
	end

	return Core.Mat4Inv(m)
end

local function cellUv(def, vid, v)
	local range = def.bake.uv_range
	if def.geo and range then
		local u = (v.uv[1] - range[1]) / (range[3] - range[1])
		local w = (v.uv[2] - range[2]) / (range[4] - range[2])

		return math.Clamp(u, 0, 1), math.Clamp(w, 0, 1)
	end

	return vid % 2, math.floor(vid / 2) % 2
end

local shared = {
	homeHold = 0.5,
	grid = {},
	vs = setmetatable({}, {__mode = "v"}),
	row = setmetatable({}, {__mode = "v"}),
	geo = setmetatable({}, {__mode = "v"})
}

function shared.CellMatrices(cols, rows, count)
	local id = cols .. "x" .. rows
	local mats = shared.grid[id] or {}
	shared.grid[id] = mats
	for c = #mats + 1, count - 1 do
		local t = Matrix()
		t:SetTranslation(Vector(c % cols / cols, math.floor(c / cols) / rows, 0))
		mats[c] = t
	end
	mats[0] = mats[0] or Matrix()

	return mats
end

local function buildCellMesh(def)
	local bake = def.bake
	local verts, idx = Core.Geometry(def.em)
	local cols, rows = bake.grid[1], bake.grid[2]
	local m = Mesh(def.material)
	mesh.Begin(m, MATERIAL_TRIANGLES, #idx / 3)
	for _, vid in ipairs(idx) do
		local v = verts[vid + 1]
		local u, w = cellUv(def, vid, v)
		mesh.Position(v.pos[1], v.pos[2], v.pos[3])
		mesh.TexCoord(0, u / cols, w / rows)
		mesh.Color(255, 255, 255, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()

	def.cellMats = shared.CellMatrices(cols, rows, bake.frames * bake.variants)
	def.texVar = bake.mode == "refract" and "$bumptransform" or "$basetexturetransform"

	return m
end

local preloading

local function pause()
	if preloading and coroutine.running() == preloading then
		coroutine.yield()
	end
end

local function loadVs(path)
	path = string.Replace(path, "/vs/", "/vp/")
	local code = readData(path)
	if not code then
		error("introuvable : " .. path)
	end

	local id = #code .. ":" .. util.CRC(code)
	local vs = shared.vs[id]
	if not vs then
		vs = Core.LoadVs(code, path)
		jit.off(vs.pre, true)
		jit.off(vs.vert, true)
		shared.vs[id] = vs
	end

	return vs
end

local BAKE_KEYS = {
	"material", "mode", "blend", "grid", "frames", "variants", "empty", "uv_range", "uv_attr", "variant_of",
	"alpharef", "premult", "life"
}
local function shareRows(rows)
	for i, row in pairs(rows) do
		local id = string.format("%.17g %.17g %.17g %.17g", row[1], row[2], row[3], row[4])
		shared.row[id] = shared.row[id] or row
		rows[i] = shared.row[id]
	end
end

function shared.Geo(geo)
	if not geo then return end

	local rows = {table.concat(geo.idx, " ")}
	for _, v in ipairs(geo.verts) do
		rows[#rows + 1] = table.concat(v.pos, " ") .. " " .. table.concat(v.uv, " ") .. " " .. table.concat(v.nrm or {}, " ")
	end
	local id = #geo.verts .. ":" .. util.CRC(table.concat(rows, "|"))
	shared.geo[id] = shared.geo[id] or geo

	return shared.geo[id]
end

local function measure(def, verts)
	local g, radius = {0, 0, 0}, 0
	for _, v in ipairs(verts) do
		for i = 1, 3 do
			g[i] = g[i] + v.pos[i] / #verts
		end
	end
	for _, v in ipairs(verts) do
		radius = math.max(radius, math.abs(v.pos[1] - g[1]), math.abs(v.pos[2] - g[2]), math.abs(v.pos[3] - g[3]))
	end
	def.center, def.radius = g, math.max(radius, EPS)
end

local function slim(def)
	local em = def.em
	em.static, em.staticInt = nil, nil
	if def.pcf then
		def.em = {F = {EmitterInfo = em.F.EmitterInfo}, ea = em.ea}
		def.bake = nil

		return def
	end

	shareRows(em.S)
	shareRows(em.SI)
	if def.bake then
		local bake = {}
		for _, k in ipairs(BAKE_KEYS) do
			bake[k] = def.bake[k]
		end
		def.bake, em.bake = bake, bake
	end
	if em.geo and not def.dynamic then
		em.geo, def.geo = nil, true
	end
	pause()

	return def
end

local withChildren

local function tweakedEmitter(d, id)
	local em = Core.PrepareEmitter(d.emitters[id]())
	local tweak = d.tweaks[id] or {}
	for group, fields in pairs(tweak.fields or {}) do
		table.Merge(em.F[group], fields)
	end

	return em, tweak
end

local function prepareEmitter(key, d, p, id)
	local info = p.systems[id]
	local em, tweak = tweakedEmitter(d, id)
	local def = {id = id, em = em, srt = Core.EmitterSrt(em.F.EmitterInfo), bake = em.bake}
	if info then
		def.pcf = info
		if info.rays then
			def.rayMaterial = Material(info.rays.material)
		elseif info.halo then
			def.haloMaterial = Material(info.halo.material)
		else
			PrecacheParticleSystem(info.system)
		end

		return slim(def)
	end

	local bake = em.bake
	if not (bake and bake.material and DRAWN_MODES[bake.mode]) or em.F.EmitterInfo.IsParticleDraw == 0 then return end

	em.vs = loadVs(em.vsFile)
	pause()
	em.geo = shared.Geo(em.geo)
	def.geo = em.geo
	def.material = Material(tweak.material or freshMaterial(key, id, bake.material))
	def.opacity = tweak.opacity or 1
	def.maxShapes = tweak.maxShapes
	def.strict = tweak.strict
	def.empty = {}
	for _, e in ipairs(bake.empty or {}) do
		def.empty[e[2] * 65536 + e[1]] = true
	end
	if bake.variant_of then
		local comp = string.match(bake.variant_of, "floor%(rnd%.(%a) %* %d+%)")
		def.variantComp = ({x = 1, y = 2, z = 3, w = 4})[comp]
	end
	local verts = Core.Geometry(em)
	def.basis = basisVids(verts)
	def.basisInv = basisInverse(def.basis)
	measure(def, verts)
	shared.ReadLimits(def)
	def.cache = setmetatable({}, {__mode = "k"})
	if bake.uv_attr then
		def.dynamic = true
		def.uvs = {}

		return slim(def)
	end

	pause()
	def.mesh = buildCellMesh(def)

	return slim(def)
end

local function includeSplit(path)
	local code = readData(path)
	if not code then
		error("introuvable : " .. path)
	end

	local E, pos, result = {}, 1
	repeat
		local stop = string.find(code, "\nE[\"", pos + 1, true)
		local fn = CompileString("local E = ...\n" .. string.sub(code, pos, stop or #code), path, false)
		if isstring(fn) then
			error(fn)
		end

		result = fn(E)
		pause()
		pos = stop and stop + 1
	until not stop

	return result
end

local NO_PCF = {systems = {}}

local function simDef(key, d, id)
	local def = prepareEmitter(key, d, NO_PCF, id)
	if def then return def end

	local em = tweakedEmitter(d, id)

	return slim({id = id, em = em, srt = Core.EmitterSrt(em.F.EmitterInfo), hidden = true})
end

withChildren = function(key, d, eset, name, children)
	local def = simDef(key, d, eset .. "__" .. name)
	def.kids = {}
	for _, child in ipairs(children) do
		local id = eset .. "__" .. child
		if not (d.tweaks[id] and d.tweaks[id].off) then
			local kid = simDef(key, d, id)
			kid.light = kid.em.F.ChildInheritance.EnableEmitterParticle == 0
			def.kids[#def.kids + 1] = kid
		end
		pause()
	end

	return def
end

function shared.IndexSets(data)
	local names = table.GetKeys(data.sets)
	table.sort(names)
	data.setIndex, data.setCount = {}, #names
	for i, name in ipairs(names) do
		data.setIndex[name] = i - 1
	end
end

function ZaPcf.Load(key)
	if ZaPcf.Data[key] then return ZaPcf.Data[key] end

	local d = includeSplit("lua/zarev/data/" .. key .. ".lua")
	local p = include("lua/zapcf/data/" .. key .. ".lua")()
	game.AddParticles(p.pcf)
	d.tweaks = p.tweaks or {}
	local data = {key = key, seq = d.seq(), sets = {}, sizeScale = p.sizeScale, landingOnGround = p.landingOnGround, shots = p.shots or {}}
	for eset, names in pairs(d.sets) do
		local defs = {}
		local children = d.children and d.children[eset] or {}
		for slot, name in ipairs(names) do
			local def
			local tweak = d.tweaks[eset .. "__" .. name]
			if tweak and tweak.off then continue end

			if children[name] then
				def = withChildren(key, d, eset, name, children[name])
			else
				def = prepareEmitter(key, d, p, eset .. "__" .. name)
			end
			if def then
				def.slot = slot
				defs[#defs + 1] = def
			end
			pause()
		end
		data.sets[eset] = defs
	end
	shared.IndexSets(data)
	ZaPcf.Data[key] = ZaPcf.Data[key] or data

	return ZaPcf.Data[key]
end

local PRELOAD_BUDGET = 0.004
local PRELOAD_STEPS = {"Load", "Warm"}
local PRELOAD_COSTS = {Load = 1, Warm = 5}
local PRELOAD_TOTAL = PRELOAD_COSTS.Load + PRELOAD_COSTS.Warm
local preloadQueue = {}
local pendingCosts = {}

function ZaPcf.Preload(keys)
	local added = {}
	for _, key in ipairs(keys) do
		if not pendingCosts[key] then
			pendingCosts[key] = PRELOAD_TOTAL
			added[#added + 1] = key
		end
	end
	for _, step in ipairs(PRELOAD_STEPS) do
		for _, key in ipairs(added) do
			preloadQueue[#preloadQueue + 1] = {step = step, key = key}
		end
	end
end

function ZaPcf.Prioritize(keys)
	local first, rest = {}, {}
	for _, job in ipairs(preloadQueue) do
		local list = keys[job.key] and first or rest
		list[#list + 1] = job
	end
	preloadQueue = table.Add(first, rest)
end

local preloadJob

function ZaPcf.GetPreloadProgress()
	local left, total = 0, table.Count(pendingCosts) * PRELOAD_TOTAL
	for _, cost in pairs(pendingCosts) do
		left = left + cost
	end

	return total - left, total, preloadJob and preloadJob.key
end

local function resumePreload()
	local ok, err = coroutine.resume(preloading)
	if not ok then
		ErrorNoHalt("[zapcf] préchargement : " .. tostring(err) .. "\n")
	end
	if coroutine.status(preloading) == "dead" then
		pendingCosts[preloadJob.key] = pendingCosts[preloadJob.key] - PRELOAD_COSTS[preloadJob.step]
		preloading = nil
	end
end

function ZaPcf.StepPreload(deadline)
	while SysTime() < deadline do
		if not preloading then
			preloadJob = table.remove(preloadQueue, 1)
			if not preloadJob then return end

			local job = preloadJob
			preloading = coroutine.create(function() ZaPcf[job.step](job.key) end)
		end
		resumePreload()
	end
end

hook.Add("Think", "aeris/zapcf/preload", function()
	if Aeris.Precache:IsRunning() then return end

	ZaPcf.StepPreload(SysTime() + PRELOAD_BUDGET)
end)

local Set = {}
Set.__index = Set

local function spawnSet(atk, eset, matrixFn, seed)
	local defs = atk.data.sets[eset]
	if not defs then return end

	local only = atk.opts.only
	local inst = setmetatable({eset = eset, matrixFn = matrixFn, frame = 0, ems = {}, trueAxes = atk.data.shots.trueAxes}, Set)
	for _, def in ipairs(defs) do
		local e = {def = def}
		local s = seed + def.slot - 1
		if not def.pcf then
			e.sim = Core.NewEmitter(def.em, s, 1)
		end
		if def.kids then
			e.kids = {}
			for _, kid in ipairs(def.kids) do
				local sim = kid.light and Core.NewLightChild(def.em, kid.em, s, 1) or Core.NewChildren(def.em, kid.em, s, 1)
				e.kids[#e.kids + 1] = {def = kid, sim = sim, snaps = {}}
			end
		end
		local dry = atk.opts.dry and not def.kids and (def.pcf or not def.basis or def.shapes == false)
		if not dry and (not only or only[eset] or only[def.id]) then
			inst.ems[#inst.ems + 1] = e
		end
	end
	atk.sets[#atk.sets + 1] = inst

	return inst
end

function Set:Stop()
	if not self.fadeAt then
		self.fadeAt = self.frame
	end
end

local function axis(m, c)
	local v = Vector(m[3][c], m[1][c], m[2][c])
	v:Normalize()

	return v
end

local function placeCp(fx, m, trueAxes)
	fx:SetControlPoint(0, toSource({m[1][4], m[2][4], m[3][4]}))
	if trueAxes then
		fx:SetControlPointOrientation(0, axis(m, 3), -axis(m, 1), axis(m, 2))
	else
		fx:SetControlPointOrientation(0, axis(m, 1), axis(m, 3), axis(m, 2))
	end
end

local function setScale(m)
	return math.sqrt(m[1][1] ^ 2 + m[2][1] ^ 2 + m[3][1] ^ 2)
end

local function stepPcf(self, e, m, setM, fading)
	local info = e.def.pcf
	if not e.fx then
		e.fx = CreateParticleSystemNoEntity(info.system, toSource({m[1][4], m[2][4], m[3][4]}), axis(m, 3):AngleEx(axis(m, 2)))
		if not IsValid(e.fx) then return false end

		local s = setScale(setM)
		if info.premult or info.late then
			e.fx:SetShouldDraw(false)
		end
		e.fx:SetControlPoint(FADE_CP, Vector(1, 1, 1))
		e.fx:SetControlPoint(SCALE_CP, Vector(s, s, s))
		e.fx:SetControlPoint(SCALE_FADE_CP, Vector(s, 0, 0))
		if info.camCp then
			e.fx:SetControlPoint(CAM_CP, EyePos())
		end
		e.scale = s
		placeCp(e.fx, m, self.trueAxes)
		e.last = m

		return true
	end
	if not IsValid(e.fx) then return false end

	if m[1][4] ~= e.last[1][4] or m[2][4] ~= e.last[2][4] or m[3][4] ~= e.last[3][4] or m[1][1] ~= e.last[1][1] then
		placeCp(e.fx, m, self.trueAxes)
		e.last = m
	end
	if info.camCp then
		e.fx:SetControlPoint(CAM_CP, EyePos())
	end
	if not fading then return true end

	if info.infinite and info.fadeAlpha == 0 and not info.scaleFade then
		e.fx:StopEmissionAndDestroyImmediately()

		return false
	end
	if info.fadeEmit ~= 0 and not e.stopped then
		e.stopped = true
		e.fx:StopEmission()
	end
	if info.fadeAlpha ~= 0 or info.scaleFade then
		local a = 1 - (self.frame - self.fadeAt + 1) / math.max(info.fadeTime, 1)
		if a < 0 then
			e.fx:StopEmissionAndDestroyImmediately()

			return false
		end
		if info.fadeAlpha ~= 0 then
			e.fx:SetControlPoint(FADE_CP, Vector(a, a, a))
		end
		if info.scaleFade then
			e.fx:SetControlPoint(SCALE_FADE_CP, Vector(e.scale * a, 0, 0))
		end
	end

	return true
end

local function rayBurst(rays, m)
	local origin = toSource({m[1][4], m[2][4], m[3][4]})
	local function turned(g)
		return toSource(Mat4Apply(m, {g[1], g[2], g[3], 1})) - origin
	end

	local dirs = {}
	for i, d in ipairs(rays.dirs) do
		dirs[i] = turned(d)
	end

	return {age = 0, origin = origin, gravity = turned(rays.gravity), dirs = dirs, scale = setScale(m)}
end

local function stepRays(e, m, frame, fading)
	local rays = e.def.pcf.rays
	local b = e.burst
	if b then
		b.age = b.age + 1

		return b.age < rays.life
	end
	if fading and e.def.pcf.fadeEmit ~= 0 then return false end

	if frame >= rays.birth then
		e.burst = rayBurst(rays, m)
	end

	return true
end

local function haloOrigin(m)
	return {pos = toSource({m[1][4], m[2][4], m[3][4]}), scale = setScale(m)}
end

local function stepHalo(self, e, m, fading)
	local info = e.def.pcf
	local halo = info.halo
	local h = e.halo
	if not h then
		if fading and info.fadeEmit ~= 0 then return false end

		if self.frame >= halo.birth then
			e.halo = haloOrigin(m)
			e.halo.age, e.halo.fade, e.halo.shrink = 0, 1, 1
		end

		return true
	end

	h.age = h.age + 1
	if info.follow ~= 1 then
		h.pos = haloOrigin(m).pos
	end
	if fading then
		local a = 1 - (self.frame - self.fadeAt + 1) / math.max(info.fadeTime, 1)
		if a < 0 and (info.fadeAlpha ~= 0 or info.scaleFade) or halo.life == 0 and info.fadeAlpha == 0 and not info.scaleFade then
			e.halo = {done = true, age = math.huge}

			return false
		end
		h.fade = info.fadeAlpha ~= 0 and a or 1
		h.shrink = info.scaleFade and a or 1
	end

	return not h.done and (halo.life == 0 or h.age < halo.life)
end

local EA_SRT = {EAET = {"TransX", "TransY", "TransZ"}, EAES = {"ScaleX", "ScaleY", "ScaleZ"}, EAER = {"RotateX", "RotateY", "RotateZ"}}

local function emitterSrt(def, sim)
	local ea = def.em.ea
	if not (ea and sim) then return def.srt end

	local I
	for m, f in pairs(EA_SRT) do
		local v = ea[m] and Core.EaEval(ea[m], sim.t)
		if v then
			local unit = m == "EAER" and math.pi / 180 or 1
			I = I or table.Copy(def.em.F.EmitterInfo)
			I[f[1]], I[f[2]], I[f[3]] = v[1] * unit, v[2] * unit, v[3] * unit
		end
	end

	return I and Core.EmitterSrt(I) or def.srt
end

function Set:Step()
	if self.dead then return end

	local m = self.matrixFn()
	local fading = self.fadeAt ~= nil and self.frame >= self.fadeAt
	local alive = false
	for _, e in ipairs(self.ems) do
		pause()
		local em = Mat4Mul(m, emitterSrt(e.def, e.sim))
		if e.sim then
			local start = ZaPcf.Prof and SysTime()
			e.snap = not e.sim.dead and e.sim:Step(em, fading) or nil
			if start then
				local id = e.def.id .. " sim"
				ZaPcf.Prof[id] = (ZaPcf.Prof[id] or 0) + SysTime() - start
			end
			alive = alive or not e.sim.dead
		else
			if e.def.pcf.rays then
				alive = stepRays(e, em, self.frame, fading) or alive
			elseif e.def.pcf.halo then
				alive = stepHalo(self, e, em, fading) or alive
			else
				alive = stepPcf(self, e, em, m, fading) or alive
			end
		end
		for _, k in ipairs(e.kids or {}) do
			if k.def.light then
				local snap = k.sim:Step(e.snap, em, fading)
				k.snaps = {snap}
				alive = alive or #snap.particles > 0
			else
				k.snaps = k.sim:Step(e.snap, em, fading)
				for _, c in ipairs(k.sim.list) do
					alive = alive or not c.sim.dead
				end
			end
		end
	end

	self.frame = self.frame + 1
	if not alive or self.frame > SET_TIMEOUT_FRAMES then
		self:Kill()
	end
end

function Set:Kill()
	self.dead = true
	for _, e in ipairs(self.ems) do
		if IsValid(e.fx) then
			e.fx:StopEmissionAndDestroyImmediately()
		end
	end
end

local lastCam

local function cameraNow()
	local setup = render.GetViewSetup and render.GetViewSetup() or {}
	local w, h = ScrW(), ScrH()
	if setup.width and setup.height and setup.height > 0 then
		w, h = setup.width, setup.height
	end

	local aspect = w / h
	local fovy = math.deg(2 * math.atan(math.tan(math.rad(setup.fov or 75) / 2) / aspect))
	local eye = EyePos()
	local spec = {eye = toGame(eye), target = toGame(eye + EyeAngles():Forward() * 100), fovy = fovy, aspect = aspect}
	local c = lastCam
	if c and c.spec.fovy == fovy and c.spec.aspect == aspect then
		local same = true
		for i = 1, 3 do
			same = same and c.spec.eye[i] == spec.eye[i] and c.spec.target[i] == spec.target[i]
		end
		if same then return c end
	end

	c = Core.Camera(spec.eye, spec.target, fovy, aspect)
	c.spec = spec
	lastCam = c

	return c
end

local ZERO4 = {0, 0, 0, 0}
local ONE4 = {1, 1, 1, 1}
local ZERO3 = {0, 0, 0}

local function vsAttrs(p)
	local m = p.mat

	return {
		LocalPosAttr = {p.pos[1], p.pos[2], p.pos[3], p.life},
		LocalVecAttr = {p.vel[1], p.vel[2], p.vel[3], p.birth},
		ScaleAttr = {p.scale[1], p.scale[2], p.scale[3], p.mom},
		RandomAttr = p.rnd,
		InitRotateAttr = {p.rot0[1], p.rot0[2], p.rot0[3], 0},
		EmtMat0Attr = m[1],
		EmtMat1Attr = m[2],
		EmtMat2Attr = m[3],
		EmtMat3Attr = ZERO4,
		LocalDiffAttr = ZERO4,
		EmitterPluginAttr0 = ZERO4,
		EmitterPluginAttr1 = ZERO4,
		EmitterPluginAttr2 = ZERO4,
		EmitterPluginAttr3 = ZERO4,
		EmitterPluginAttr4 = ZERO4,
		VertexColor0Attr = ZERO4,
		Color0Attr = ONE4,
		Color1Attr = ONE4
	}
end

local function fillAttrs(A, p)
	local m = p.mat
	local lp, lv, sc, ir = A.LocalPosAttr, A.LocalVecAttr, A.ScaleAttr, A.InitRotateAttr
	lp[1], lp[2], lp[3], lp[4] = p.pos[1], p.pos[2], p.pos[3], p.life
	lv[1], lv[2], lv[3], lv[4] = p.vel[1], p.vel[2], p.vel[3], p.birth
	sc[1], sc[2], sc[3], sc[4] = p.scale[1], p.scale[2], p.scale[3], p.mom
	ir[1], ir[2], ir[3] = p.rot0[1], p.rot0[2], p.rot0[3]
	A.RandomAttr, A.EmtMat0Attr, A.EmtMat1Attr, A.EmtMat2Attr = p.rnd, m[1], m[2], m[3]
	A.LocalDiffAttr = p.diff or ZERO4

	return A
end

local function runVs(em, cam, v, vid)
	local pos, uv, nrm, ivp = v.pos, v.uv, v.nrm or ZERO3, cam.ivp
	local x, y, z, w, tu, tv = em.vs.vert(pos[1], pos[2], pos[3], uv[1], uv[2], nrm[1], nrm[2], nrm[3], vid - 1)
	local r1, r2, r3, r4 = ivp[1], ivp[2], ivp[3], ivp[4]
	local d = r4[1] * x + r4[2] * y + r4[3] * z + r4[4] * w
	if math.abs(d) < EPS then return end

	return (r1[1] * x + r1[2] * y + r1[3] * z + r1[4] * w) / d,
		(r2[1] * x + r2[2] * y + r2[3] * z + r2[4] * w) / d,
		(r3[1] * x + r3[2] * y + r3[3] * z + r3[4] * w) / d, tu, tv
end

local function cellOf(def, q)
	local bake = def.bake
	local life = q.p.life < 2.6e8 and q.p.life or bake.life
	local n = bake.frames
	local frame = math.Clamp(math.floor(q.age / life * n), 0, n - 1)
	local variant = 0
	if def.variantComp then
		variant = math.Clamp(math.floor(q.p.rnd[def.variantComp] * bake.variants), 0, bake.variants - 1)
	end
	if def.empty[variant * 65536 + frame] then return end

	return variant * n + frame
end

local scratchA
local scratchW = {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {1, 1, 1, 1}}

local function exactAffine(def, em, q, D, cam)
	scratchA = scratchA or vsAttrs(q.p)
	local A = fillAttrs(scratchA, q.p)
	local W = scratchW
	em.vs.pre(A, D, cam.cb, em.S, em.SI)
	for k, b in ipairs(def.basis) do
		local x, y, z = runVs(em, cam, b.v, b.vid)
		if not x then return end

		W[1][k], W[2][k], W[3][k] = x, y, z
	end

	return Mat4Mul(W, def.basisInv)
end

local function extrapolate(c, age)
	local f = (age - c.a1) / (c.a1 - c.a0)
	local t = c.ex or {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 1}}
	c.ex = t
	for i = 1, 3 do
		for j = 1, 4 do
			t[i][j] = c.t1[i][j] + (c.t1[i][j] - c.t0[i][j]) * f
		end
	end

	return t
end

local EXACT_BUDGET = 0.0007
local OWN_BIRTHS = 2
local MAX_STALE = 2
local EXACT_STRIDE = 4
local budgetFrame, exactDeadline = -1, 0

local function frameDeadline()
	local frame = FrameNumber()
	if frame ~= budgetFrame then
		budgetFrame, exactDeadline = frame, SysTime() + EXACT_BUDGET
	end

	return exactDeadline
end

local function approxBirth(def, q, c)
	local ref, w, rw = def.refT, q.world, def.refWorld
	local t = c.ex or {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 1}}
	c.ex = t
	for i = 1, 3 do
		local row = ref[i]
		t[i][1], t[i][2], t[i][3], t[i][4] = row[1], row[2], row[3], row[4] + w[i] - rw[i]
	end
	c.t, c.age = t, nil

	return t, c
end

local FACINGS = {"matrix", "axis", "eye", "view", "eyeUp", "speedView", "speedEye", "uprightView", "uprightEye", "speedUp", "speedSide"}
local TURNING = {speedView = true, speedEye = true, uprightView = true, uprightEye = true, speedUp = true, speedSide = true}
local BY_EYE = {eyeUp = true, speedEye = true, uprightEye = true}
local BY_SPEED = {speedView = true, speedEye = true, speedUp = true, speedSide = true}
local FIXED = {speedUp = {0, 1, 0}, speedSide = {0, 0, 1}}
local BILLBOARD_ROW = 12
local SHAPE = {
	TOLERANCE = 0.02,
	MIN_SIZE = 0.001,
	SMALL_GAP = 0.01,
	MAX_MISSES = 12,
	LIMIT_ROW = 116,
	NO_LIMIT = 1e9
}
shared.nearViews = {{7.5, 2.2, -3.8}, {1, 1.5, 4}}

function shared.LookAt(w, from)
	local eye = {w[1] + from[1], w[2] + from[2], w[3] + from[3]}

	return Core.Camera(eye, {w[1] + 1, w[2] - 0.6, w[3] + 0.8}, 40, 16 / 9)
end

function shared.SizeFade(em, snap)
	local fade = snap.alphaFade or 1

	return em.F.EmitterInfo.IsScaleFade ~= 0 and fade < 1 and fade or nil
end

function shared.ReadLimits(def)
	local scale, row = def.em.F.ParticleScale, def.em.S[SHAPE.LIMIT_ROW]
	local near, far = scale.EnableScalingByCameraDistNear == 1, scale.EnableScalingByCameraDistFar == 1
	if not near and not far then return end

	def.near, def.limit = near and row[1] or EPS, far and row[2] or SHAPE.NO_LIMIT
end

local FOLLOW_ALL, FOLLOW_NONE = 0, 1
local frameScratch = {{0, 0, 0}, {0, 0, 0}, {0, 0, 0}}

local function anchor(def, q)
	local follow = def.em.F.EmitterInfo.FollowType
	if follow == FOLLOW_NONE then return q.p.mat, q.world end

	local live, l = def.liveMat, q.posNow
	local m = follow == FOLLOW_ALL and live or q.p.mat
	local w = def.anchorPos or {}
	def.anchorPos = w
	for i = 1, 3 do
		w[i] = m[i][1] * l[1] + m[i][2] * l[2] + m[i][3] * l[3] + live[i][4]
	end

	return m, w
end

function shared.IsOrthogonal(m, n1, n2, n3)
	if math.min(n1, n2, n3) < EPS then return false end

	for i = 1, 3 do
		local j = i % 3 + 1
		local dot = m[1][i] * m[1][j] + m[2][i] * m[2][j] + m[3][i] * m[3][j]
		local ni, nj = i == 1 and n1 or i == 2 and n2 or n3, j == 1 and n1 or j == 2 and n2 or n3
		if math.abs(dot) > SHAPE.MIN_SIZE * ni * nj then return false end
	end

	return true
end

function shared.Speed(def, q, m)
	local v = q.p.diff
	if not v then
		local now, before = q.posNow, Core.GpuPos(def.em, q.p, q.age - 1, 1)
		v = {now[1] - before[1], now[2] - before[2], now[3] - before[3]}
	end

	return m[1][1] * v[1] + m[1][2] * v[2] + m[1][3] * v[3],
		m[2][1] * v[1] + m[2][2] * v[2] + m[2][3] * v[3],
		m[3][1] * v[1] + m[3][2] * v[2] + m[3][3] * v[3]
end

function shared.Cross(ax, ay, az, bx, by, bz)
	return ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
end

function shared.TurnedFrame(def, q, m, cam, w, n1)
	local cb, eye, facing = cam.cb, cam.eye, def.facing
	local zx, zy, zz = cb[BILLBOARD_ROW][3], cb[BILLBOARD_ROW + 1][3], cb[BILLBOARD_ROW + 2][3]
	if BY_EYE[facing] then
		zx, zy, zz = eye[1] - w[1], eye[2] - w[2], eye[3] - w[3]
	elseif FIXED[facing] then
		zx, zy, zz = unpack(FIXED[facing])
	end
	local ax, ay, az = 0, 1, 0
	if TURNING[facing] then
		ax, ay, az = m[1][2], m[2][2], m[3][2]
		if BY_SPEED[facing] then
			ax, ay, az = shared.Speed(def, q, m)
		end
	end
	local xx, xy, xz = shared.Cross(ax, ay, az, zx, zy, zz)
	local n, na = math.sqrt(xx * xx + xy * xy + xz * xz), math.sqrt(ax * ax + ay * ay + az * az)
	if n < EPS * EPS or na < EPS * EPS then return end

	xx, xy, xz = xx / n * n1, xy / n * n1, xz / n * n1
	if facing == "eyeUp" then
		n = math.sqrt(zx * zx + zy * zy + zz * zz)
		zx, zy, zz = zx / n, zy / n, zz / n
		ax, ay, az = shared.Cross(zx, zy, zz, xx, xy, xz)
		zx, zy, zz = zx * n1, zy * n1, zz * n1
	else
		ax, ay, az = ax / na, ay / na, az / na
		zx, zy, zz = shared.Cross(xx, xy, xz, ax, ay, az)
		ax, ay, az = ax * n1, ay * n1, az * n1
	end
	local F = frameScratch
	F[1][1], F[2][1], F[3][1] = xx, xy, xz
	F[1][2], F[2][2], F[3][2] = ax, ay, az
	F[1][3], F[2][3], F[3][3] = zx, zy, zz

	return F, n1, n1, n1
end

function shared.Grow(def, w, cam)
	local grow = def.sizeFade or 1
	if def.near then
		local x, y, z = cam.eye[1] - w[1], cam.eye[2] - w[2], cam.eye[3] - w[3]
		local d = math.sqrt(x * x + y * y + z * z)
		grow = grow * math.min(d, def.near) / def.near * math.max(d, def.limit) / def.limit
	end

	return grow
end

function shared.Norms(m)
	local n1 = math.sqrt(m[1][1] ^ 2 + m[2][1] ^ 2 + m[3][1] ^ 2)
	local n2 = math.sqrt(m[1][2] ^ 2 + m[2][2] ^ 2 + m[3][2] ^ 2)
	local n3 = math.sqrt(m[1][3] ^ 2 + m[2][3] ^ 2 + m[3][3] ^ 2)
	local uniform = math.abs(n1 - n2) + math.abs(n1 - n3) < SHAPE.MIN_SIZE * n1
	m.norms = {n1, n2, n3, uniform, uniform or shared.IsOrthogonal(m, n1, n2, n3)}

	return m.norms
end

local function shapeFrame(def, m, cam, w, q)
	local norms = m.norms or shared.Norms(m)
	local own = def.facing == "matrix" or def.facing == "axis"
	if not norms[own and 5 or 4] then return end

	local n1, n2, n3 = norms[1], norms[2], norms[3]
	if own then return m, n1, n2, n3 end

	if TURNING[def.facing] or def.facing == "eyeUp" then return shared.TurnedFrame(def, q, m, cam, w, n1) end

	local F = frameScratch
	if def.facing == "eye" then
		local x, y, z = cam.eye[1] - w[1], cam.eye[2] - w[2], cam.eye[3] - w[3]
		local n = math.sqrt(x * x + y * y + z * z)
		x, y, z = x / n, y / n, z / n
		local cb = cam.cb
		local ux, uy, uz = cb[BILLBOARD_ROW][2], cb[BILLBOARD_ROW + 1][2], cb[BILLBOARD_ROW + 2][2]
		local rx, ry, rz = uy * z - uz * y, uz * x - ux * z, ux * y - uy * x
		n = math.sqrt(rx * rx + ry * ry + rz * rz)
		if n < SHAPE.MIN_SIZE then return end

		rx, ry, rz = rx / n, ry / n, rz / n
		F[1][1], F[2][1], F[3][1] = rx * n1, ry * n1, rz * n1
		F[1][2], F[2][2], F[3][2] = (y * rz - z * ry) * n1, (z * rx - x * rz) * n1, (x * ry - y * rx) * n1
		F[1][3], F[2][3], F[3][3] = x * n1, y * n1, z * n1

		return F, n1, n1, n1
	end

	for i = 1, 3 do
		local row = cam.cb[BILLBOARD_ROW + i - 1]
		F[i][1], F[i][2], F[i][3] = row[1] * n1, row[2] * n1, row[3] * n1
	end

	return F, n1, n1, n1
end

function shared.SideOfAxis(t, cam)
	local ax, ay, az = t[1][2], t[2][2], t[3][2]
	local cb = cam.cb
	local ex, ey, ez = cb[BILLBOARD_ROW][3], cb[BILLBOARD_ROW + 1][3], cb[BILLBOARD_ROW + 2][3]
	local x, y, z = ay * ez - az * ey, az * ex - ax * ez, ax * ey - ay * ex
	local n = math.sqrt(x * x + y * y + z * z)
	if n < EPS then return end

	return x / n, y / n, z / n
end

local pushScratch = {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {1, 1, 1, 1}}

local function pushToEye(def, t, push, cam)
	local W, eye, cb = pushScratch, cam.eye, cam.cb
	local bx, by, bz = cb[BILLBOARD_ROW][3], cb[BILLBOARD_ROW + 1][3], cb[BILLBOARD_ROW + 2][3]
	for k, b in ipairs(def.basis) do
		local p = b.v.pos
		local x = t[1][1] * p[1] + t[1][2] * p[2] + t[1][3] * p[3] + t[1][4]
		local y = t[2][1] * p[1] + t[2][2] * p[2] + t[2][3] * p[3] + t[2][4]
		local z = t[3][1] * p[1] + t[3][2] * p[2] + t[3][3] * p[3] + t[3][4]
		local dx, dy, dz = eye[1] - x, eye[2] - y, eye[3] - z
		local s = push / (dx * bx + dy * by + dz * bz)
		W[1][k], W[2][k], W[3][k] = x + dx * s, y + dy * s, z + dz * s
	end

	return Mat4Mul(W, def.basisInv)
end

local function toShape(def, q, cam, t, push)
	local m, w = anchor(def, q)
	local F, n1, n2, n3 = shapeFrame(def, m, cam, w, q)
	if not F then return end

	local grow = shared.Grow(def, w, cam)
	if push ~= 0 then
		t = pushToEye(def, t, -push, cam)
	end
	local shape, norms = {}, {n1, n2, n3}
	for j = 1, 4 do
		local x, y, z = t[1][j], t[2][j], t[3][j]
		if j == 4 then
			x, y, z = x - w[1], y - w[2], z - w[3]
		end
		for i = 1, 3 do
			shape[(j - 1) * 3 + i] = (F[1][i] * x + F[2][i] * y + F[3][i] * z) / (norms[i] ^ 2 * grow)
		end
	end
	if def.facing == "axis" then
		local x, y, z = shared.SideOfAxis(t, cam)
		if not x then return end

		local side = t[1][1] * x + t[2][1] * y + t[3][1] * z
		local rest = math.sqrt(math.max(t[1][1] ^ 2 + t[2][1] ^ 2 + t[3][1] ^ 2 - side ^ 2, 0))
		shape[1], shape[2], shape[3] = side / grow, rest / grow, 0
	end

	return shape
end

local function shapeCenter(shape, g)
	local out = {}
	for i = 1, 3 do
		out[i] = shape[i] * g[1] + shape[3 + i] * g[2] + shape[6 + i] * g[3] + shape[9 + i]
	end

	return out
end

local function shapeSize(shape)
	local size = 0
	for i = 1, 9 do
		size = math.max(size, math.abs(shape[i]))
	end

	return size
end

local function shapeError(def, a, b)
	local ca, cb = shapeCenter(a, def.center), shapeCenter(b, def.center)
	local err = 0
	for i = 1, 3 do
		err = math.max(err, math.abs(ca[i] - cb[i]) / def.radius)
	end
	for i = 1, 9 do
		err = math.max(err, math.abs(a[i] - b[i]))
	end

	return err
end

function shared.Depth(w, cam)
	local cb = cam.cb

	return (cam.eye[1] - w[1]) * cb[BILLBOARD_ROW][3] + (cam.eye[2] - w[2]) * cb[BILLBOARD_ROW + 1][3]
		+ (cam.eye[3] - w[3]) * cb[BILLBOARD_ROW + 2][3]
end

local function fitFacing(def, q, exact, facing, cams)
	def.facing = facing
	local raw, unit = {}, {}
	for i, cam in ipairs(cams) do
		raw[i] = toShape(def, q, cam, exact[i], 0)
		unit[i] = toShape(def, q, cam, exact[i], 1)
		if not raw[i] or not unit[i] then return end
	end

	local num, den = 0, 0
	local ca, cb = shapeCenter(raw[1], def.center), shapeCenter(raw[2], def.center)
	local ua, ub = shapeCenter(unit[1], def.center), shapeCenter(unit[2], def.center)
	for i = 1, 3 do
		local toward = (ca[i] - ua[i]) - (cb[i] - ub[i])
		num, den = num + (ca[i] - cb[i]) * toward, den + toward * toward
	end
	local push = den > EPS and num / den or 0
	local err, size = shapeError(def, raw[1], raw[2]), math.min(shapeSize(raw[1]), shapeSize(raw[2]))
	local best = {facing = facing, push = 0, err = err, size = size}
	local z1, z2 = shared.Depth(q.world, cams[1]), shared.Depth(q.world, cams[2])
	local s1, s2 = shapeSize(raw[1]), shapeSize(raw[2])
	local shrink = s1 / z2 - s2 / z1
	for _, try in ipairs({push, math.abs(shrink) > EPS and (s1 - s2) / shrink or 0}) do
		local a = math.abs(try) >= SHAPE.MIN_SIZE and toShape(def, q, cams[1], exact[1], try)
		local b = a and toShape(def, q, cams[2], exact[2], try)
		local pushed = b and shapeError(def, a, b) or err
		if pushed < best.err then
			best = {facing = facing, push = try, err = pushed, size = size}
		end
	end

	return best
end

function shared.VectorLength(v)
	return math.sqrt(v[1] ^ 2 + v[2] ^ 2 + v[3] ^ 2)
end

local function calibrate(def, em, q, D)
	local exact, cams = {}, {shared.LookAt(q.world, shared.nearViews[1]), shared.LookAt(q.world, shared.nearViews[2])}
	for i, cam in ipairs(cams) do
		exact[i] = exactAffine(def, em, q, D, cam)
		if not exact[i] then return end
	end

	local best
	for _, facing in ipairs(FACINGS) do
		local fit = not (def.tried and def.tried[facing]) and fitFacing(def, q, exact, facing, cams)
		if fit and (fit.size * def.radius < SHAPE.MIN_SIZE or fit.size ~= fit.size) then return end
		if fit and (not best or fit.err < best.err - EPS) then
			best = fit
		end
	end
	if not best then return end

	def.facing, def.push = best.facing, best.push
	if best.err <= math.max(SHAPE.TOLERANCE * best.size, SHAPE.SMALL_GAP) then
		def.shapes = {}

		return
	end

	def.misses = (def.misses or 0) + 1
	if def.misses >= SHAPE.MAX_MISSES then
		def.shapes = false
	end
end

local function storeShape(def, em, q, D, cam, t)
	if def.shapes == nil then
		calibrate(def, em, q, D)
	end
	if not def.shapes then return end

	local shape = toShape(def, q, cam, t, def.push)
	if not shape then return end

	local ages = def.shapes[q.p.rnd[1]] or {}
	def.shapes[q.p.rnd[1]] = ages
	if shapeSize(shape) * def.radius >= SHAPE.MIN_SIZE then
		local pool = def.pool or {}
		def.pool, ages[q.age] = pool, #pool
		for i = 1, 12 do
			pool[#pool + 1] = shape[i]
		end
	else
		ages[q.age] = false
	end
end

local function fromShape(def, q, cam, c)
	local ages = def.shapes and def.shapes[q.p.rnd[1]]
	if not ages or def.sizeFade and def.strictFade then return end

	local o = ages[q.age]
	if not o then return nil, o == false end

	local m, w = anchor(def, q)
	local F = shapeFrame(def, m, cam, w, q)
	if not F then return end

	local t = c.ex or {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 1}}
	c.ex = t
	local pool = def.pool
	local grow = shared.Grow(def, w, cam)
	for i = 1, 3 do
		local f, row = F[i], t[i]
		local f1, f2, f3 = f[1] * grow, f[2] * grow, f[3] * grow
		row[1] = f1 * pool[o + 1] + f2 * pool[o + 2] + f3 * pool[o + 3]
		row[2] = f1 * pool[o + 4] + f2 * pool[o + 5] + f3 * pool[o + 6]
		row[3] = f1 * pool[o + 7] + f2 * pool[o + 8] + f3 * pool[o + 9]
		row[4] = f1 * pool[o + 10] + f2 * pool[o + 11] + f3 * pool[o + 12] + w[i]
	end
	if def.facing == "axis" then
		local x, y, z = shared.SideOfAxis(t, cam)
		if not x then return end

		local side = pool[o + 1] * grow
		t[1][1], t[2][1], t[3][1] = x * side, y * side, z * side
	end
	if def.push ~= 0 then
		return pushToEye(def, t, def.push, cam)
	end

	return t
end

local function shapeGap(def, e, known, eye)
	local size, err, gap, ray, along, far = 0, 0, {}, {}, 0, 0
	for i = 1, 3 do
		local pe, pk = e[i][4], known and known[i][4] or 0
		for j = 1, 3 do
			size = math.max(size, math.abs(e[i][j]) * def.radius)
			pe = pe + e[i][j] * def.center[j]
			if known then
				pk = pk + known[i][j] * def.center[j]
				err = math.max(err, math.abs(e[i][j] - known[i][j]) * def.radius)
			end
		end
		gap[i], ray[i] = pe - pk, pe - eye[i]
		along, far = along + gap[i] * ray[i], far + ray[i] ^ 2
	end
	for i = 1, known and 3 or 0 do
		err = math.max(err, math.abs(gap[i] - ray[i] * along / far))
	end

	return size, err
end

local function checkShape(def, em, q, D, cam, known)
	local e = exactAffine(def, em, q, D, cam)
	if not e then return end

	local r = ZaPcf.ShapeCheck[def.id] or {n = 0, err = 0, size = 0, missing = 0}
	ZaPcf.ShapeCheck[def.id] = r
	r.n = r.n + 1
	local size, err = shapeGap(def, e, known, cam.eye)
	r.size = math.max(r.size, size)
	if known and err > r.err then
		r.err, r.age = err, q.age
	end
	if not known and size > 2 * SHAPE.MIN_SIZE then
		r.missing, r.age = r.missing + 1, q.age
	end
end

local function particleAffine(def, em, q, D, cam)
	local frame = FrameNumber()
	local c = def.cache[q.p]
	if not c then
		c = {}
		def.cache[q.p] = c
	end
	if c.age == q.age then return c.t, c end

	local known, hidden
	if def.warm then
		known, hidden = fromShape(def, q, cam, c)
	end
	if known or hidden then
		if ZaPcf.ShapeCheck then
			checkShape(def, em, q, D or shared.DynamicCb(def, em, def.snap), cam, known)
		end
		c.t, c.age = known, q.age

		return known, c
	end

	frameDeadline()
	if not c.t0 then
		if def.birthFrame ~= frame then
			def.birthFrame, def.ownBirths = frame, OWN_BIRTHS
		end
		if def.ownBirths > 0 then
			def.ownBirths = def.ownBirths - 1
		elseif not def.strict and SysTime() > exactDeadline and def.refT then
			return approxBirth(def, q, c)
		end
	end
	local stale = c.t0 and q.age - c.a1
	local planned = stale and stale < EXACT_STRIDE and q.age >= EXACT_STRIDE and not def.strict
	local reuse = planned or stale and stale < MAX_STALE and SysTime() > exactDeadline
	local t = reuse and extrapolate(c, q.age) or exactAffine(def, em, q, D or shared.DynamicCb(def, em, def.snap), cam)
	if not t then return end

	if not reuse then
		c.t0, c.a0, c.t1, c.a1 = c.t1, c.a1, t, q.age
		if not c.t0 then
			c.t0, c.a0 = t, q.age - 1
		end
		def.refT, def.refWorld = t, q.world
	end
	c.t, c.age = t, (planned or not reuse) and q.age or nil

	return t, c
end

local function particleMatrix(def, em, q, D, cam)
	local t, c = particleAffine(def, em, q, D, cam)
	if not t then return end
	if c.age and c.vmAge == c.age then return c.vm end

	local u = UNITS_PER_M
	local vm = c.vm or Matrix()
	c.vm, c.vmAge = vm, c.age
	vm:SetUnpacked(
		t[3][1] * u, t[3][2] * u, t[3][3] * u, t[3][4] * u,
		t[1][1] * u, t[1][2] * u, t[1][3] * u, t[1][4] * u,
		t[2][1] * u, t[2][2] * u, t[2][3] * u, t[2][4] * u,
		0, 0, 0, 1
	)

	return vm
end

local function emitterColor(def, snap)
	local em = def.em
	local I = em.F.EmitterInfo
	local fade = (I.IsFadeAlphaFade ~= 0 and snap.alphaFade or 1) * def.opacity
	local additive = def.bake.blend == "additive"
	local r, g, b, a = 1, 1, 1, 1
	if additive then
		r, g, b = fade, fade, fade
	else
		a = fade
	end

	local c0 = em.ea and em.ea.EAC0 and Core.EaEval(em.ea.EAC0, snap.t)
	if c0 then
		r = r * math.Clamp(c0[1] / math.max(I.Color0R, EPS), 0, 1) ^ (1 / DECODE)
		g = g * math.Clamp(c0[2] / math.max(I.Color0G, EPS), 0, 1) ^ (1 / DECODE)
		b = b * math.Clamp(c0[3] / math.max(I.Color0B, EPS), 0, 1) ^ (1 / DECODE)
	end

	return r, g, b, a, fade
end

local function rawUv(em, cam, v, vid, out)
	local x, _, _, tu, tv = runVs(em, cam, v, vid)
	if not x then return end

	out[1], out[2] = tu, tv

	return out
end

local FACING_MIN = 0.2
local REF_FACING_MIN = 0.4
local FLASH = {
	REBUILD_AGE = 3,
	KEEP_FRAMES = 2
}

local function viewRows(cam, t)
	local V = cam.cb
	local pos, nrm = {}, {}
	for i = 1, 3 do
		local v = V[i - 1]
		pos[i], nrm[i] = {}, {}
		for j = 1, 4 do
			pos[i][j] = v[1] * t[1][j] + v[2] * t[2][j] + v[3] * t[3][j] + (j == 4 and v[4] or 0)
		end
	end
	for j = 1, 3 do
		local n = math.sqrt(t[1][j] ^ 2 + t[2][j] ^ 2 + t[3][j] ^ 2)
		for i = 1, 3 do
			nrm[i][j] = pos[i][j] / math.max(n, EPS)
		end
	end

	return pos, nrm
end

local function sphereUv(P, N, v, out)
	local p, n = v.pos, v.nrm
	local ex = P[1][1] * p[1] + P[1][2] * p[2] + P[1][3] * p[3] + P[1][4]
	local ey = P[2][1] * p[1] + P[2][2] * p[2] + P[2][3] * p[3] + P[2][4]
	local ez = P[3][1] * p[1] + P[3][2] * p[2] + P[3][3] * p[3] + P[3][4]
	local nx = N[1][1] * n[1] + N[1][2] * n[2] + N[1][3] * n[3]
	local ny = N[2][1] * n[1] + N[2][2] * n[2] + N[2][3] * n[3]
	local nz = N[3][1] * n[1] + N[3][2] * n[2] + N[3][3] * n[3]
	local le, ln = math.sqrt(ex * ex + ey * ey + ez * ez), math.sqrt(nx * nx + ny * ny + nz * nz)
	ex, ey, ez = ex / le, ey / le, ez / le
	nx, ny = nx / ln, ny / ln
	nz = nz / ln
	out[3] = nz
	nz = math.max(nz, FACING_MIN)
	local d = 2 * (ex * nx + ey * ny + ez * nz)
	local x, y, z = ex - d * nx, ey - d * ny, ez - d * nz + 1
	local q = 2 * math.sqrt(x * x + y * y + z * z)
	out[1], out[2] = x / q, y / q
end

local function uvRefs(uv)
	local first, j, k
	for i, a in ipairs(uv) do
		if a[3] > REF_FACING_MIN and (not first or a[3] > uv[first][3]) then
			first = i
		end
	end
	if not first then return end

	local o, best = uv[first], EPS
	for i, a in ipairs(uv) do
		local d = (a[1] - o[1]) ^ 2 + (a[2] - o[2]) ^ 2
		if a[3] > REF_FACING_MIN and d > best then
			j, best = i, d
		end
	end
	best = EPS
	for i, a in ipairs(j and uv or {}) do
		local b = uv[j]
		local s = math.abs((b[1] - o[1]) * (a[2] - o[2]) - (b[2] - o[2]) * (a[1] - o[1]))
		if a[3] > REF_FACING_MIN and s > best then
			k, best = i, s
		end
	end

	return k and {first, j, k}
end

local function uvAffine(birth, refs, now)
	local p1, p2, p3 = birth[refs[1]], birth[refs[2]], birth[refs[3]]
	local det = (p2[1] - p1[1]) * (p3[2] - p1[2]) - (p2[2] - p1[2]) * (p3[1] - p1[1])
	if math.abs(det) < EPS then
		local du, dv = now[1][1] - p1[1], now[1][2] - p1[2]

		return 1, 0, du, 0, 1, dv
	end

	local function solve(c)
		local a = ((now[2][c] - now[1][c]) * (p3[2] - p1[2]) - (now[3][c] - now[1][c]) * (p2[2] - p1[2])) / det
		local b = ((now[3][c] - now[1][c]) * (p2[1] - p1[1]) - (now[2][c] - now[1][c]) * (p3[1] - p1[1])) / det

		return a, b, now[1][c] - a * p1[1] - b * p1[2]
	end

	local ua, ub, uc = solve(1)
	local va, vb, vc = solve(2)

	return ua, ub, uc, va, vb, vc
end

local function buildFlash(def, c, t, cam)
	local verts, idx = Core.Geometry(def.em)
	local P, N = viewRows(cam, t)
	for vid, v in ipairs(verts) do
		c.uv[vid] = c.uv[vid] or {}
		sphereUv(P, N, v, c.uv[vid])
	end
	local refs = uvRefs(c.uv)
	if not refs then return end

	if c.mesh then
		c.mesh:Destroy()
	end
	c.refs = refs
	c.mesh = Mesh(def.material)
	mesh.Begin(c.mesh, MATERIAL_TRIANGLES, #idx / 3)
	for _, vid in ipairs(idx) do
		local uv, p = c.uv[vid + 1], verts[vid + 1].pos
		mesh.Position(p[1], p[2], p[3])
		mesh.TexCoord(0, uv[1], uv[2])
		mesh.Color(255, 255, 255, 255)
		mesh.AdvanceVertex()
	end
	mesh.End()

	return true
end

local flashAttrs

local function placeFlashTexture(def, em, q, D, cam, c)
	flashAttrs = flashAttrs or vsAttrs(q.p)
	local A = fillAttrs(flashAttrs, q.p)
	local verts = Core.Geometry(em)
	em.vs.pre(A, D, cam.cb, em.S, em.SI)
	for i, vid in ipairs(c.refs) do
		if not rawUv(em, cam, verts[vid], vid, c.now[i]) then return end
	end
	local ua, ub, uc, va, vb, vc = uvAffine(c.uv, c.refs, c.now)
	local cell = cellOf(def, q)
	if not cell then return end

	local cols, rows = def.bake.grid[1], def.bake.grid[2]
	uc, vc = uc + cell % cols, vc + math.floor(cell / cols)
	c.tex:SetUnpacked(ua / cols, ub / cols, 0, uc / cols, va / rows, vb / rows, 0, vc / rows, 0, 0, 1, 0, 0, 0, 0, 1)

	return true
end

local function flashOf(def, em, q, D, cam)
	local c = def.uvs[q.p]
	if not c then
		c = {uv = {}, now = {{}, {}, {}}, tex = Matrix()}
		def.uvs[q.p] = c
	end
	c.frame = FrameNumber()
	if c.age == q.age then return c end

	local t = particleAffine(def, em, q, D, cam)
	if not t then return end

	local ready = c.mesh and q.age - c.built < FLASH.REBUILD_AGE
	if not ready then
		if not buildFlash(def, c, t, cam) then return end

		c.built = q.age
	end
	if not placeFlashTexture(def, em, q, D, cam, c) then return end

	c.age = q.age

	return c
end

local function dropOldFlashes(def)
	local frame = FrameNumber()
	for p, c in pairs(def.uvs) do
		if frame - c.frame > FLASH.KEEP_FRAMES then
			if c.mesh then
				c.mesh:Destroy()
			end
			def.uvs[p] = nil
		end
	end
end

local function drawDynamic(def, em, snap, view, D)
	for _, q in ipairs(snap.particles) do
		local c = flashOf(def, em, q, D, view)
		local m = c and particleMatrix(def, em, q, D, view)
		if m then
			def.material:SetMatrix("$basetexturetransform", c.tex)
			cam.PushModelMatrix(m, true)
			c.mesh:Draw()
			cam.PopModelMatrix()
		end
	end
	dropOldFlashes(def)
end

local function setRow(row, a, b, c, d)
	row[1], row[2], row[3], row[4] = a, b, c, d
end

function shared.DynamicCb(def, em, snap)
	local D = def.dcb
	if not D then
		D = Core.DynamicCb(em, snap, 1)
		def.dcb = D

		return D
	end
	local I, m = em.F.EmitterInfo, snap.mat
	local n1 = math.sqrt(m[1][1] ^ 2 + m[2][1] ^ 2 + m[3][1] ^ 2)
	local n2 = math.sqrt(m[1][2] ^ 2 + m[2][2] ^ 2 + m[3][2] ^ 2)
	local n3 = math.sqrt(m[1][3] ^ 2 + m[2][3] ^ 2 + m[3][3] ^ 2)
	local af = I.IsFadeAlphaFade ~= 0 and snap.alphaFade or 1
	local sf = I.IsScaleFade ~= 0 and snap.alphaFade or 1
	setRow(D[0], I.Color0R, I.Color0G, I.Color0B, I.Color0A)
	setRow(D[1], I.Color1R, I.Color1G, I.Color1B, I.Color1A)
	setRow(D[2], snap.t, #snap.particles, snap.t, 1)
	setRow(D[3], af, sf * n1, sf * n2, sf * n3)
	for i = 1, 4 do
		local r = m[i]
		setRow(D[3 + i], r[1], r[2], r[3], r[4])
		if i <= 3 then
			setRow(D[7 + i], r[1] / n1, r[2] / n2, r[3] / n3, r[4])
		else
			setRow(D[7 + i], r[1], r[2], r[3], r[4])
		end
	end

	return D
end

local BATCH = {
	MIN = 24,
	QUADS = 8000
}
local IDENTITY = Matrix()
local batchBuf = {}

local function batchUvs(def, verts)
	if def.batchUv then return def.batchUv end

	local cols, rows = def.bake.grid[1], def.bake.grid[2]
	local uvs = {}
	for vid, v in ipairs(verts) do
		local u, w = cellUv(def, vid - 1, v)
		uvs[vid] = {u / cols, w / rows}
	end
	def.batchUv = uvs

	return uvs
end

do
	local Position, TexCoord, Color, AdvanceVertex = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
	local QUAD_ORDER = {1, 2, 4, 3}

	function shared.FlushBatch(def, n)
		local verts = Core.Geometry(def.em)
		local uvs = batchUvs(def, verts)
		local u = UNITS_PER_M
		mesh.Begin(MATERIAL_QUADS, n)
		for i = 1, n do
			local rec = batchBuf[i]
			local t, du, dv = rec[1], rec[2], rec[3]
			local r1, r2, r3 = t[1], t[2], t[3]
			for k = 1, 4 do
				local vid = QUAD_ORDER[k]
				local p, uv = verts[vid].pos, uvs[vid]
				local x, y = p[1], p[2]
				Position(
					(r3[1] * x + r3[2] * y + r3[4]) * u,
					(r1[1] * x + r1[2] * y + r1[4]) * u,
					(r2[1] * x + r2[2] * y + r2[4]) * u
				)
				TexCoord(0, uv[1] + du, uv[2] + dv)
				Color(255, 255, 255, 255)
				AdvanceVertex()
			end
		end
		mesh.End()
	end
end

function shared.Collect(def, snap, D, view, n)
	local cols, rows = def.bake.grid[1], def.bake.grid[2]
	for _, q in ipairs(snap.particles) do
		local c = cellOf(def, q)
		local t = c and particleAffine(def, def.em, q, D, view)
		if t then
			n = n + 1
			local rec = batchBuf[n]
			if not rec then
				rec = {}
				batchBuf[n] = rec
			end
			rec[1], rec[2], rec[3] = t, c % cols / cols, math.floor(c / cols) / rows
			if n == BATCH.QUADS then
				shared.FlushBatch(def, n)
				n = 0
			end
		end
	end

	return n
end

local function drawEach(def, snap, D, view)
	local last
	for _, q in ipairs(snap.particles) do
		local c = cellOf(def, q)
		local m = c and particleMatrix(def, def.em, q, D, view)
		if m then
			if c ~= last then
				def.material:SetMatrix(def.texVar, def.cellMats[c])
				last = c
			end
			cam.PushModelMatrix(m, true)
			def.mesh:Draw()
			cam.PopModelMatrix()
		end
	end
end

function shared.PrepareSnap(def, snap)
	local em = def.em
	def.sizeFade = shared.SizeFade(em, snap)
	def.liveMat = snap.mat

	def.snap = snap

	return def.dynamic and Core.DynamicCb(em, snap, 1) or nil
end

local function drawEmitter(def, snap, view, group)
	local D = shared.PrepareSnap(def, snap)
	local r, g, b, a, fade = emitterColor(def, snap)
	local blend = def.bake.blend
	if blend == "refract" then
		render.UpdateRefractTexture()
	end
	if blend == "alphatest" then
		def.material:SetFloat("$alphatestreference", math.min(def.bake.alpharef / math.max(fade, EPS), 2))
	end
	local premult = def.bake.premult
	if premult then
		r, g, b = r * a, g * a, b * a
		render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	end
	render.SetMaterial(def.material)
	def.material:SetVector("$color2", Vector(r, g, b))
	def.material:SetFloat("$alpha", blend == "alphatest" and 1 or a)
	if def.dynamic then
		drawDynamic(def, def.em, snap, view, D)
	elseif group or #snap.particles >= BATCH.MIN and not def.geo then
		def.material:SetMatrix(def.texVar, IDENTITY)
		local n = shared.Collect(def, snap, D, view, 0)
		for _, other in ipairs(group or {}) do
			n = shared.Collect(def, other, shared.PrepareSnap(def, other), view, n)
		end
		if n > 0 then
			shared.FlushBatch(def, n)
		end
	else
		drawEach(def, snap, D, view)
	end
	def.material:SetVector("$color2", Vector(1, 1, 1))
	def.material:SetFloat("$alpha", 1)
	if premult then
		render.OverrideBlend(false)
	end
end

local rayStart, rayEnd, raySide, rayPoint = Vector(), Vector(), Vector(), Vector()

local function rayCorner(from, side, sign, u, v)
	rayPoint:Set(side)
	rayPoint:Mul(sign)
	rayPoint:Add(from)
	mesh.Position(rayPoint)
	mesh.TexCoord(0, u, v)
	mesh.AdvanceVertex()
end

local function drawRayBurst(rays, b, eye)
	local steps = b.age + 1
	local reach = rays.air == 1 and steps or (1 - rays.air ^ steps) / (1 - rays.air)
	local fall = rays.air == 1 and steps * (steps - 1) / 2 or (steps - reach) / (1 - rays.air)
	local rows = rays.ages * rays.patterns
	local row = math.min(math.floor(math.sqrt(b.age / rays.life) * rays.ages), rays.ages - 1)
	rayStart:Set(b.gravity)
	rayStart:Mul(fall)
	rayStart:Add(b.origin)
	local half = rays.width * b.scale * UNITS_PER_M / 2
	if rays.far > 0 then
		half = half * math.max(1, rayStart:Distance(eye) / (rays.far * UNITS_PER_M))
	end
	for i, dir in ipairs(b.dirs) do
		rayEnd:Set(dir)
		rayEnd:Mul(reach)
		rayEnd:Add(rayStart)
		raySide:Set(rayStart)
		raySide:Sub(eye)
		raySide:Set(raySide:Cross(dir))
		raySide:Normalize()
		raySide:Mul(half)
		local v = (i % rays.patterns * rays.ages + row) / rows
		rayCorner(rayStart, raySide, 1, 0, v)
		rayCorner(rayEnd, raySide, 1, 1, v)
		rayCorner(rayEnd, raySide, -1, 1, v + 1 / rows)
		rayCorner(rayStart, raySide, -1, 0, v + 1 / rows)
	end
end

local function drawRays(e)
	local b, rays = e.burst, e.def.pcf and e.def.pcf.rays
	if not b or b.age >= rays.life then return end

	render.SetMaterial(e.def.rayMaterial)
	mesh.Begin(MATERIAL_QUADS, #b.dirs)
	drawRayBurst(rays, b, EyePos())
	mesh.End()
end

local HALO = {
	COLUMNS = 6,
	BANDS = 4,
	GROUND = 40 * UNITS_PER_M,
	MIN_FADE = 0.2
}
local GLOW = {
	REACH = 5 * UNITS_PER_M,
	LIFT = 1
}
local haloTrace = {mask = MASK_SOLID_BRUSHONLY}

local function haloKey(keys, t)
	local a = keys[1]
	for _, b in ipairs(keys) do
		if t < b[1] then
			local f = math.Clamp((t - a[1]) / math.max(b[1] - a[1], EPS), 0, 1)

			return Lerp(f, a[2], b[2]), Lerp(f, a[3], b[3])
		end
		a = b
	end

	return a[2], a[3]
end

local function haloVertex(q, x, y, alpha)
	local c = q.color * alpha
	mesh.Position(q.center + q.right * x + q.up * y)
	mesh.TexCoord(0, q.u + (x + 1) / 2 * q.du, q.v + (1 - y) / 2 * q.dv)
	mesh.Color(c, c, c, c)
	mesh.AdvanceVertex()
end

local function haloColumn(q, x)
	local low = q.height + q.rightSlope * x
	local out = {}
	for i = 0, HALO.BANDS do
		local f = i / HALO.BANDS
		out[i + 1] = {math.Clamp((q.bottom + (q.top - q.bottom) * f - low) / q.upSlope, -1, 1)}
	end
	for _, p in ipairs(out) do
		local f = math.Clamp((low + p[1] * q.upSlope - q.bottom) / (q.top - q.bottom), 0, 1)
		p[2] = f * f * (3 - 2 * f)
	end
	out[#out + 1] = {1, math.max(out[#out][2], low + q.upSlope >= q.top and 1 or 0)}

	return out
end

local function drawGroundGlow(e, plane, normal, radius, force)
	local h, reach = e.halo, GLOW.REACH * e.halo.scale
	local height = (h.pos - plane):Dot(normal)
	if height > reach then return end

	local c = 255 * h.fade * e.def.pcf.halo.opacity * force * (1 - height / reach)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	render.SetMaterial(e.def.haloMaterial)
	render.DrawQuadEasy(plane + normal * GLOW.LIFT, normal, radius * 2, radius * 2, Color(c, c, c, c), 0)
	render.OverrideBlend(false)
end

local function drawHalo(e)
	local h, halo = e.halo, e.def.pcf and e.def.pcf.halo
	if not h or h.done or halo.life > 0 and h.age >= halo.life then return end

	local t = halo.life > 0 and h.age / halo.life or 0
	local kx, ky = haloKey(halo.keys, t)
	local eye, ang = EyePos(), EyeAngles()
	local pos, dist = h.pos, h.pos:Distance(eye)
	local size = h.scale * h.shrink * UNITS_PER_M / 2
	if halo.lift then
		local near = dist - math.min(halo.lift * UNITS_PER_M * h.scale, dist * 0.5)
		pos, size, dist = eye + (h.pos - eye) * (near / dist), size * near / dist, near
	end
	if halo.near > 0 then
		size = size * math.min(1, dist / (halo.near * UNITS_PER_M))
	end
	local w, l = halo.width * kx * size, halo.height * ky * size
	if w <= 0 or l <= 0 or dist < 1 then return end

	haloTrace.start = pos
	haloTrace.endpos = pos - vector_up * HALO.GROUND
	local ground = util.TraceLine(haloTrace)
	local normal, plane = ground.Hit and not ground.StartSolid and ground.HitNormal or vector_up, ground.Hit and ground.HitPos or haloTrace.endpos
	if halo.flat then
		drawGroundGlow(e, plane, normal, w, haloKey(halo.force, t))

		return
	end

	local soft = halo.soft * UNITS_PER_M * h.scale
	local eyeHeight = math.max((eye - plane):Dot(normal), 1)
	local cell = math.min(math.floor(t * halo.frames), halo.frames - 1)
	local q = {right = ang:Right() * w, up = ang:Up() * l, color = 255 * h.fade * halo.opacity, du = 1 / halo.cols, dv = 1 / halo.rows}
	q.u, q.v = cell % halo.cols * q.du, math.floor(cell / halo.cols) * q.dv
	q.center, q.height = pos, (pos - plane):Dot(normal)
	q.rightSlope, q.upSlope = q.right:Dot(normal), math.max(q.up:Dot(normal), 0.01)
	q.bottom = 0
	q.top = math.max(eyeHeight * soft / (dist + soft), q.bottom + HALO.MIN_FADE * 2 * l)

	local columns = {}
	for i = 0, HALO.COLUMNS do
		columns[i] = haloColumn(q, i / HALO.COLUMNS * 2 - 1)
	end
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	render.SetMaterial(e.def.haloMaterial)
	mesh.Begin(MATERIAL_QUADS, HALO.COLUMNS * (HALO.BANDS + 1))
	for i = 1, HALO.COLUMNS do
		local a, b = columns[i - 1], columns[i]
		local x0, x1 = (i - 1) / HALO.COLUMNS * 2 - 1, i / HALO.COLUMNS * 2 - 1
		for j = 1, HALO.BANDS + 1 do
			haloVertex(q, x0, a[j + 1][1], a[j + 1][2])
			haloVertex(q, x1, b[j + 1][1], b[j + 1][2])
			haloVertex(q, x1, b[j][1], b[j][2])
			haloVertex(q, x0, a[j][1], a[j][2])
		end
	end
	mesh.End()
	render.OverrideBlend(false)
end

local function drawPremultPcf(e)
	if not (e.def.pcf and e.def.pcf.premult and IsValid(e.fx)) then return end

	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	e.fx:Render()
	render.OverrideBlend(false)
end

local function drawLate(atk)
	for _, inst in ipairs(atk.sets) do
		for _, e in ipairs(inst.ems) do
			local info = e.def.pcf
			if info and info.late and info.premult then
				drawPremultPcf(e)
			elseif info and info.late and IsValid(e.fx) then
				e.fx:Render()
			end
			if info and info.halo and info.halo.front then
				drawHalo(e)
			end
		end
	end
end

local function nodeWorld(actor, node)
	local off = actor.nodes and actor.nodes[node] or Vector(0, 0, 0)
	local ang = actor.ang

	return actor.pos + ang:Forward() * off.x - ang:Right() * off.y + ang:Up() * off.z
end

local function targetPoint(target)
	for _, name in ipairs(TARGET_NODES) do
		if target.nodes and target.nodes[name] then
			return nodeWorld(target, name)
		end
	end

	return target.pos + Vector(0, 0, (target.height or 0) * 0.5 * UNITS_PER_M)
end

local function lookAngle(from, to)
	local dir = to - from
	dir.z = 0
	if dir:LengthSqr() < EPS then
		dir = Vector(1, 0, 0)
	end

	return dir:Angle()
end

local launchBullet

local function effectMatrixFn(atk, fx, tm)
	local caster, target = atk.caster, atk.target
	local a = fx.attach or {}
	if a.who == "BulletWeakHandle" then
		local last = matrixFromSource(nodeWorld(caster, atk.spawnNode or "origin"), caster.ang)

		return function()
			local b = atk.shot
			if b and not b.done then
				last = matrixFromSource(b.pos, b.ang)
			end

			return Mat4Mul(last, tm)
		end
	end
	if a.mode == "suivi" then
		local last
		local untilTick = a.s and math.ceil(a.s[2] * FPS - EPS) or math.huge
		local lock = fx.orient_lockon
		local lockFrom = lock and math.ceil(lock.s[1] * FPS - EPS)
		local lockUntil = lock and math.ceil(lock.s[2] * FPS - EPS)

		return function()
			if not last or atk.tick <= untilTick then
				local pos = nodeWorld(caster, a.node)
				local ang = caster.ang
				if lock and atk.tick >= lockFrom and atk.tick <= lockUntil then
					ang = (targetPoint(target) - pos):Angle()
				end
				last = matrixFromSource(pos, ang)
			end

			return Mat4Mul(last, tm)
		end
	end

	local pos = nodeWorld(caster, a.node or "origin")
	local ang = fx.orient and lookAngle(pos, targetPoint(target)) or caster.ang
	if fx.orient_lockon then
		ang = (targetPoint(target) - pos):Angle()
	end
	local base = Mat4Mul(matrixFromSource(pos, ang), tm)

	return function() return base end
end

function ZaPcf.PlayAttack(key, caster, target, opts)
	opts = opts or {}
	local data = ZaPcf.Load(key)
	local seq = data.seq
	local sizes = opts.casterOybn and SizeCategoryOybn or SizeCategory
	local atk = {key = key, data = data, caster = caster, target = target, tick = 0, events = {}, bullets = {}, sets = {},
		opts = opts, seed = opts.seed or DEFAULT_SEED, spawned = {},
		landingOnGround = data.landingOnGround,
		sizeScale = data.sizeScale or SIZE_SCALE[opts.casterSizeCategory or sizes[opts.casterSpecies] or 1] or 1}
	atk.adjust = opts.adjustScale or atk.sizeScale
	local wazaParam = seq.waza_param or {}
	atk.bulletCorrectScale = (wazaParam.bulletCorrectScale or 1) * (opts.testBulletScale or 1)
	if wazaParam.spawnLocator and wazaParam.spawnLocator ~= "" then
		atk.spawnNode = wazaParam.spawnLocator
	end
	atk.spawnOnTarget = wazaParam.spawnOrigin == SPAWN.ON_TARGET or wazaParam.spawnOrigin == SPAWN.TARGET_GROUND
	atk.spawnTargetGround = wazaParam.spawnOrigin == SPAWN.TARGET_GROUND
	if wazaParam.spawnOrigin == SPAWN.CASTER_OFFSET then
		atk.spawnOffset = Vector(wazaParam.spawnOffsetZ or 0, wazaParam.spawnOffsetX or 0, wazaParam.spawnOffsetY or 0) * UNITS_PER_M
	end

	function atk.at(t, fn)
		atk.events[#atk.events + 1] = {tick = math.ceil(t * FPS - EPS), fn = fn, order = #atk.events}
	end

	function atk.nextSeed(eset)
		local n = atk.spawned[eset] or 0
		atk.spawned[eset] = n + 1
		if data.spawned and data.spawned[eset] then
			n = n % data.spawned[eset]
		end

		return atk.seed + SEED_STEP * ((data.setIndex[eset] or 0) + n * data.setCount)
	end

	for _, fx in ipairs(opts.effects or seq.effects) do
		local extra = fx.set_scale or {1, 1, 1}
		local s = atk.adjust
		local tm = templateMatrix(fx.template_srt, {extra[1] * s, extra[2] * s, extra[3] * s})
		local started = {}
		atk.at(fx.start_s, function()
			local fn = effectMatrixFn(atk, fx, tm)
			for _, eset in ipairs(fx.eset) do
				started[#started + 1] = spawnSet(atk, eset, fn, atk.nextSeed(eset))
			end
		end)
		if fx.stop_s and fx.stop_type == "fondu" then
			atk.at(fx.stop_s, function()
				for _, inst in ipairs(started) do
					inst:Stop()
				end
			end)
		end
	end

	for _, pr in ipairs(opts.remote and {} or seq.projectiles) do
		atk.at(pr.s, function() launchBullet(atk, pr) end)
	end

	shared.SortEvents(atk)
	atk.t0 = opts.clock()
	ZaPcf.Attacks[#ZaPcf.Attacks + 1] = atk

	return atk
end

local function spawnFixed(atk, vis, m)
	local tm = templateMatrix(vis.template_srt)
	local world = Mat4Mul(m, tm)
	for _, eset in ipairs(vis.eset) do
		spawnSet(atk, eset, function() return world end, atk.nextSeed(eset))
	end
end

local function impactBase(atk, b)
	local opts = atk.opts
	local caster, target = atk.caster, atk.target
	local impactAng = b.ang
	if opts.impactOrient == "yaw" then
		impactAng = Angle(0, (target.pos - caster.pos):Angle().y, 0)
	end
	local impactPos = targetPoint(target)
	if opts.impactPoint == "target" then
		impactPos = target.pos
	elseif opts.impactPoint == "bullet" or b.pr.land then
		impactPos = b.pos
	end
	local base = matrixFromSource(impactPos, impactAng)
	local rx = opts.impactRotX or atk.data.shots.impactRotX or 0
	if rx ~= 0 then
		local c, s = math.cos(rx), math.sin(rx)
		base = Mat4Mul(base, {{1, 0, 0, 0}, {0, c, -s, 0}, {0, s, c, 0}, {0, 0, 0, 1}})
	end
	local ry = opts.impactRotY or 0
	if ry ~= 0 then
		local c, s = math.cos(ry), math.sin(ry)
		base = Mat4Mul(base, {{c, 0, s, 0}, {0, 1, 0, 0}, {-s, 0, c, 0}, {0, 0, 0, 1}})
	end

	return Mat4Mul(base, b.scaleMat)
end

local function bulletStart(atk, pr)
	local caster, target = atk.caster, atk.target
	local start = nodeWorld(caster, atk.spawnNode or pr.from_node)
	local aim = targetPoint(target)
	if atk.spawnOnTarget then
		start = atk.spawnTargetGround and target.pos or nodeWorld(target, atk.spawnNode)
		aim = caster.pos
		if atk.opts.remote then
			aim = Vector(aim.x, aim.y, pr.at.z)
		end
	end
	if atk.spawnOffset then
		start = LocalToWorld(atk.spawnOffset, angle_zero, caster.pos, caster.ang)
	end

	start = pr.at or start
	if pr.fall then
		aim = start
		if pr.land then
			local yaw = Angle(0, (target.pos - caster.pos):Angle().y, 0)
			aim = LocalToWorld(Vector(pr.land[1], pr.land[2], 0) * UNITS_PER_M, angle_zero, start, yaw)
			start = aim - yaw:Forward() * (pr.back or 0) * UNITS_PER_M
		end
		start = start + Vector(0, 0, pr.fall * UNITS_PER_M)
		if not pr.land then
			aim = start - Vector(0, 0, 1)
		end
	end

	return start, aim
end

launchBullet = function(atk, pr)
	local target = atk.target
	local start, aim = bulletStart(atk, pr)
	local dir = (aim - start):GetNormalized()
	if pr.is_self or pr.flat or atk.spawnOnTarget and pr.velocity == 0 and not pr.fall then
		dir.z = 0
		dir:Normalize()
		if dir:IsZero() then
			dir = Angle(0, atk.caster.ang.y, 0):Forward()
		end
	end
	local b = {pr = pr, pos = start, dir = dir, ang = dir:Angle(), traveled = 0, sets = {}, fresh = true,
		touched = atk.opts.remote}
	if pr.move_type == MOVE_PARABOLA then
		local d = aim - start
		local horiz = d:Length2D()
		local angle = pr.parabola_angle
		if angle > 89 or angle < 1 then
			angle = 40
		end
		local v = Vector(d.x, d.y, horiz * math.tan(math.rad(angle))):GetNormalized() * pr.velocity * UNITS_PER_M
		local t = horiz / v:Length2D()
		b.gravity = v.z / (t * 0.5)
		v.z = v.z + d.z / t - 0.5 * b.gravity * PARABOLA_DT
		b.vel = v
		b.ang = v:Angle()
	end
	b.scale = atk.bulletCorrectScale * (pr.correct_attacker_size and atk.sizeScale or 1)
	if pr.velocity == 0 and atk.data.shots.areaScale then
		b.scale = atk.bulletCorrectScale * atk.data.shots.areaScale
	end
	b.scaleMat = {{b.scale, 0, 0, 0}, {0, b.scale, 0, 0}, {0, 0, b.scale, 0}, {0, 0, 0, 1}}
	b.step = pr.velocity * UNITS_PER_M / FPS
	local center = atk.opts.remote and atk.data.shots.center or {0, 0, 0}
	local offsetMat = (pr.offset_rot or center[1] ~= 0 or center[2] ~= 0 or center[3] ~= 0) and templateMatrix({
		rotate = pr.offset_rot or {0, 0, 0},
		translate = {(pr.offset_rot and pr.offset[1] or 0) - center[1], (pr.offset_rot and pr.offset[2] or 0) - center[2],
			(pr.offset_rot and pr.offset[3] or 0) - center[3]}
	})

	local function matrix(srt)
		local tm = templateMatrix(srt)
		if offsetMat then
			tm = Mat4Mul(offsetMat, tm)
		end
		if pr.move_type == MOVE_BEAM then
			return function()
				return Mat4Mul(Mat4Mul(matrixFromSource(b.pos, b.ang), b.scaleMat), templateMatrix(srt, {1, b.length, 1}))
			end
		end

		return function() return Mat4Mul(Mat4Mul(matrixFromSource(b.pos, b.ang), b.scaleMat), tm) end
	end

	if pr.move_type == MOVE_BEAM then
		b.length = 0
		b.age = 0
	end
	if pr.velocity == 0 then
		b.age = 0
	end
	for _, vis in ipairs(pr.visual) do
		if vis.object ~= END_VISUAL then
			for _, eset in ipairs(vis.eset) do
				b.sets[#b.sets + 1] = spawnSet(atk, eset, matrix(vis.template_srt), atk.nextSeed(eset))
			end
		end
	end

	function b.destroy()
		for _, inst in ipairs(b.sets) do
			inst:Stop()
		end
		for _, vis in ipairs(pr.visual) do
			if vis.object == END_VISUAL then
				local world = matrix(vis.template_srt)()
				for _, eset in ipairs(vis.eset) do
					spawnSet(atk, eset, function() return world end, atk.nextSeed(eset))
				end
			end
		end
	end

	function b.contact()
		if pr.is_child then
			b.again = atk.childHit
			atk.childHit = true
			if b.again and not atk.data.shots.childImpacts then return end
		end
		local base = impactBase(atk, b)
		for _, imp in ipairs(pr.impact) do
			if imp.target_tag == nil then
				spawnFixed(atk, imp, base)
			end
		end
		if b.again then return end

		local onTarget = pr.is_self or atk.data.shots.hitOnTarget
		local hitBase = matrixFromSource(onTarget and targetPoint(target) or b.pos, target.ang)
		for _, kind in ipairs(atk.opts.hits or {"normal"}) do
			local h = pr.hit and pr.hit[kind]
			if h then
				spawnFixed(atk, h, hitBase)
			end
		end
	end

	function b.hit(touched)
		b.destroy()
		if touched then
			b.contact()
		end
		local l = pr.landing
		if l and (l.on_hit_target or not touched) then
			launchBullet(atk, {velocity = 0, move_type = 0, life_time = l.life_time, hit_radius = l.hit_radius,
				correct_attacker_size = l.correct_attacker_size, visual = l.visual, impact = {},
				hit = not touched and pr.hit or nil, flat = atk.landingOnGround,
				at = atk.landingOnGround and Vector(b.pos.x, b.pos.y, atk.target.pos.z) or b.pos})
		end
	end

	if not pr.is_child then
		atk.shot = b
	end
	atk.bullets[#atk.bullets + 1] = b
end

local function segmentDistance(p, a, dir, len)
	local t = math.Clamp((p - a):Dot(dir), 0, len)

	return p:Distance(a + dir * t)
end

local function bulletLife(pr)
	if pr.life_time_motion_end_s then
		return pr.life_time_motion_end_s - pr.s + 1 / 30 + pr.life_time
	end

	return pr.life_time
end

local function hitRadius(atk, pr)
	local sizeScale = pr.correct_attacker_size and atk.sizeScale or 1

	return pr.hit_radius * sizeScale * UNITS_PER_M
end

function shared.FaceHome(atk, b)
	local path = targetPoint(atk.target) - b.pos
	if path:LengthSqr() < EPS then return end

	b.dir, b.ang = path:GetNormalized(), path:Angle()
end

function shared.StartHome(b, aim)
	local path = aim - b.pos
	b.base, b.flown, b.rise = b.pos, 0, 0
	if b.vel then
		b.travel = path:Length2D() / b.vel:Length2D()
		b.rise = b.vel.z - path.z / b.travel
	else
		b.travel = path:Length() / (b.step * FPS)
	end
end

function shared.FlyHome(atk, b)
	local aim = targetPoint(atk.target)
	if not b.base then
		shared.StartHome(b, aim)
	end
	local left = b.travel - b.flown
	b.base = LerpVector(left * FPS > 1 and 1 / (left * FPS) or 1, b.base, aim)
	b.flown = b.flown + 1 / FPS
	local pos = b.base + Vector(0, 0, b.rise * b.flown * math.max(1 - b.flown / b.travel, 0))
	local path = pos - b.pos
	if path:LengthSqr() > EPS then
		b.dir, b.ang = path:GetNormalized(), path:Angle()
	end
	b.pos = pos
	b.traveled = b.traveled + path:Length()
	if b.flown >= b.travel + (b.pr.is_child and 0 or shared.homeHold) then
		b.done = true
		b.hit(false)
	end
end

function ZaPcf.Untrack(atk)
	atk.home = nil
	for _, b in ipairs(atk.bullets) do
		if b.base then
			b.vel = nil
		end
	end
end

local function updateBeam(atk, b)
	local pr = b.pr
	if atk.home then
		shared.FaceHome(atk, b)
	end
	b.age = b.age + 1 / FPS
	if b.age >= bulletLife(pr) - EPS then
		b.done = true
		b.destroy()

		return
	end

	local reach = pr.hit_height
	if atk.home then
		reach = math.max(reach, b.pos:Distance(targetPoint(atk.target)) / UNITS_PER_M)
	end
	b.length = math.min(b.age * pr.velocity, reach)
	if b.touched then return end

	if segmentDistance(targetPoint(atk.target), b.pos, b.dir, b.length * b.scale * UNITS_PER_M) <= hitRadius(atk, pr) then
		b.touched = true
		b.contact()
	end
end

local function findWall(atk, b, range)
	local fake = atk.opts.wall
	if fake then return b.pos + b.dir * fake, -b.dir end

	local tr = util.TraceLine({start = b.pos, endpos = b.pos + b.dir * range, mask = MASK_SOLID_BRUSHONLY})
	if tr.Hit and not tr.StartSolid then return tr.HitPos, tr.HitNormal end
end

local function childShot(atk, b, child)
	local shots = atk.data.shots
	local shot = {at = b.pos, is_child = true, velocity = child.velocity * (shots.speedScale or 1)}
	local range = not b.pr.fall and (atk.range or shots.range)
	if range then
		local pos, normal = findWall(atk, b, range)
		if pos then
			range = math.min(range, b.pos:Distance(pos))
			atk.clip = {normal = normal, distance = normal:Dot(pos)}
		end
		shot.max_distance = math.max(range - hitRadius(atk, child), 1) / UNITS_PER_M
	end

	return setmetatable(shot, {__index = child})
end

local function updateStatic(atk, b)
	local pr = b.pr
	if atk.home and atk.home.isZone then
		b.pos = atk.target.pos + Vector(0, 0, (pr.fall or 0) * UNITS_PER_M)
	elseif atk.home then
		shared.FaceHome(atk, b)
	end
	local child = pr.child
	if child and child.interval > 0 then
		b.nextChild = b.nextChild or (child.immediately and 0 or child.interval)
		local shot = b.childCount or 0
		if b.age >= b.nextChild - EPS and shot < (atk.data.shots.childCount or math.huge) then
			b.nextChild = b.nextChild + child.interval
			b.childCount = shot + 1
			launchBullet(atk, childShot(atk, b, child))
		end
	end
	b.age = b.age + 1 / FPS
	if not b.touched then
		b.touched = true
		if b.pos:Distance(targetPoint(atk.target)) <= hitRadius(atk, pr) then
			b.contact()
		end
	end
	if b.age >= bulletLife(pr) - EPS then
		b.done = true
		b.destroy()
	end
end

local function updateMoving(atk, b)
	if atk.home and not b.pr.is_self and not b.pr.fall then return shared.FlyHome(atk, b) end

	local aim = targetPoint(atk.target)
	local grounded = false
	if b.vel then
		b.ang = b.vel:Angle()
		local step = b.vel / FPS
		b.pos = b.pos + step
		b.traveled = b.traveled + step:Length()
		b.vel.z = b.vel.z - b.gravity / FPS
		grounded = b.pos.z <= math.min(atk.caster.pos.z, atk.target.pos.z)
	else
		b.pos = b.pos + b.dir * b.step
		b.traveled = b.traveled + b.step
	end
	local remote = atk.opts.remote
	local maxDist = b.pr.max_distance * UNITS_PER_M
	if b.pr.is_self then
		if not b.touched and (aim - b.pos):Length2D() <= hitRadius(atk, b.pr) then
			b.touched = true
			b.contact()
		end
		if b.traveled >= maxDist then
			b.done = true
			b.destroy()
		end

		return
	end
	local touched = not remote and b.pos:Distance(aim) <= hitRadius(atk, b.pr)
	if touched or grounded and not remote or b.traveled >= maxDist then
		b.done = true
		b.hit(b.pr.fall ~= nil or not remote and (touched or not b.vel))
	end
end

local function updateBullet(atk, b)
	if b.done then return end
	if b.pr.move_type == MOVE_BEAM then
		updateBeam(atk, b)

		return
	end
	if b.pr.velocity == 0 then
		updateStatic(atk, b)

		return
	end
	if b.fresh then
		b.fresh = false

		return
	end

	updateMoving(atk, b)
end

local REMOTE_MARGIN = 1.15
local REMOTE_ARC_MARGIN = 3

local function remoteShot(pr, start, speed, range)
	local moving = pr.velocity ~= 0
	local shot = {at = start, hit_height = range / UNITS_PER_M}
	local child = pr.child
	if pr.fall then
		shot.hit = false
	elseif pr.is_self and moving and speed == 0 then
		shot.velocity, shot.life_time = 0, pr.max_distance / pr.velocity
	elseif moving and pr.move_type ~= MOVE_BEAM then
		local margin = pr.is_self and 1 or pr.move_type == MOVE_PARABOLA and REMOTE_ARC_MARGIN or REMOTE_MARGIN
		shot.velocity = speed / UNITS_PER_M
		shot.max_distance = range / UNITS_PER_M * margin
	elseif child and child.velocity ~= 0 and speed > 0 then
		shot.child = setmetatable({velocity = speed / UNITS_PER_M, max_distance = range / UNITS_PER_M}, {__index = child})
	end

	return setmetatable(shot, {__index = pr})
end

function shared.SortEvents(atk)
	table.sort(atk.events, function(x, y)
		if x.tick == y.tick then return x.order < y.order end

		return x.tick < y.tick
	end)
end

function shared.LaunchStaggered(atk, start, speed, range)
	local first = math.huge
	for _, pr in ipairs(atk.data.seq.projectiles) do
		first = math.min(first, pr.s)
	end
	for _, pr in ipairs(atk.data.seq.projectiles) do
		atk.at(atk.tick / FPS + pr.s - first, function()
			local at = atk.home and atk.home.isZone and atk.target.pos or start
			launchBullet(atk, remoteShot(pr, at, speed, range))
		end)
	end
	shared.SortEvents(atk)
end

function ZaPcf.Launch(atk, start, dir, speed, range, home)
	atk.home = home
	atk.target.pos = start + dir * range
	atk.range = range
	if atk.data.shots.stagger then return shared.LaunchStaggered(atk, start, speed, range) end

	for _, pr in ipairs(atk.data.seq.projectiles) do
		launchBullet(atk, remoteShot(pr, start, speed, range))
	end
end

local function remoteImpacts(seq)
	local impacts = {}
	for _, pr in ipairs(seq.projectiles) do
		if not pr.fall then
			table.Add(impacts, pr.impact)
		end
	end
	local child = seq.projectiles[1].child
	if #impacts == 0 and child then
		return child.impact
	end

	return impacts
end

function ZaPcf.Touch(atk, pos)
	local b = atk.shot
	if not b then return end

	local seq = atk.data.seq
	local base = Mat4Mul(matrixFromSource(pos, b.ang), b.scaleMat)
	for _, imp in ipairs(remoteImpacts(seq)) do
		if imp.target_tag == nil then
			spawnFixed(atk, imp, base)
		end
	end
	local hit
	for _, pr in ipairs(seq.projectiles) do
		hit = hit or pr.hit
	end
	if hit and hit.normal then
		spawnFixed(atk, hit.normal, matrixFromSource(pos, atk.target.ang))
	end
end

function ZaPcf.Impact(atk, pos, touched, hits, bounce)
	local b = atk.shot
	if not b or b.done then return end
	if hits[1] and atk.data.shots.childCount then
		atk.range = b.pos:Distance(pos)
		for _, kid in ipairs(atk.bullets) do
			if kid.pr.is_child then
				kid.pr.max_distance = atk.range / UNITS_PER_M
			end
		end

		return ZaPcf.Touch(atk, pos)
	end

	b.pos = pos
	b.ang = bounce and not b.vel and (-b.dir):Angle() or b.ang
	b.done = true
	atk.opts.hits = hits
	b.hit(touched and not (bounce and b.vel))
end

function ZaPcf.Cancel(atk)
	atk.events = {}
	atk.cancelled = true
	for _, inst in ipairs(atk.sets) do
		inst:Stop()
	end
end

local function tickAttack(atk)
	while atk.events[1] and atk.events[1].tick <= atk.tick do
		table.remove(atk.events, 1).fn()
	end
	for _, b in ipairs(atk.bullets) do
		updateBullet(atk, b)
	end
	for _, inst in ipairs(atk.sets) do
		inst:Step()
	end
	atk.tick = atk.tick + 1
end

local WARM = {
	TICKS = 300,
	CHECK_STEP = 4,
	MAX_SHAPES = 9000,
	TRIES = 4,
	MIN_FADE = 0.3,
	GAP_MIN = 0.035,
	GAP_MAX = 0.06,
	GAP_RATIO = 0.15,
	YAW = 120,
	RANGE = 12 * UNITS_PER_M,
	CAM = Core.Camera({4, 5, 9}, {0, 0, 0}, 60, 16 / 9)
}

local function warmCb(em, snap)
	snap.warmCb = snap.warmCb or Core.DynamicCb(em, snap, 1)

	return snap.warmCb
end

local function learnShape(def, em, q, snap)
	local ages = def.shapes and def.shapes[q.p.rnd[1]]
	if def.checked or ages and ages[q.age] ~= nil or (def.learned or 0) >= (def.maxShapes or WARM.MAX_SHAPES) then return end
	if def.sizeFade and def.sizeFade < WARM.MIN_FADE then return end

	local D = warmCb(em, snap)
	local cam = shared.LookAt(q.world, shared.nearViews[1])
	local t = exactAffine(def, em, q, D, cam)
	if t then
		def.learned = (def.learned or 0) + 1
		storeShape(def, em, q, D, cam, t)
	end
	pause()
end

function shared.RejectShapes(def)
	def.tried = def.tried or {}
	def.tried[def.facing] = true
	def.shapes, def.pool, def.learned = nil, nil, 0
end

local function verifyShape(def, em, q, snap)
	if def.checked or not def.shapes or q.age % WARM.CHECK_STEP >= 1 then return end

	local known, hidden = fromShape(def, q, WARM.CAM, {})
	local e = (known or hidden) and exactAffine(def, em, q, warmCb(em, snap), WARM.CAM)
	if not e then return end

	local size, err = shapeGap(def, e, known, WARM.CAM.eye)
	local wrong = known and err > math.max(WARM.GAP_RATIO * size, WARM.GAP_MAX) or hidden and size > WARM.GAP_MIN
	if wrong and hidden then
		def.shapes[q.p.rnd[1]][q.age] = nil
	elseif wrong and def.sizeFade then
		def.strictFade = true
	elseif wrong then
		shared.RejectShapes(def)
	end
	pause()
end

local function warmEmitter(def, snap, visit)
	if not snap or not def.basis or def.shapes == false then return end

	local em = def.em
	for _, q in ipairs(snap.particles) do
		def.sizeFade = shared.SizeFade(em, snap)
		def.liveMat = snap.mat
		visit(def, em, q, snap)
	end
end

local function warmSet(inst, visit)
	if inst.dead then return end

	for _, e in ipairs(inst.ems) do
		warmEmitter(e.def, e.snap, visit)
		for _, k in ipairs(e.kids or {}) do
			for _, snap in ipairs(k.snaps) do
				warmEmitter(k.def, snap, visit)
			end
		end
	end
end

function shared.WarmTicks(atk, visit)
	for _ = 1, WARM.TICKS do
		tickAttack(atk)
		for _, inst in ipairs(atk.sets) do
			warmSet(inst, visit)
		end
		pause()
	end
end

local function warmPass(key, yaw, visit)
	local ang = Angle(0, yaw, 0)
	local caster = {pos = Vector(0, 0, 0), ang = ang, height = 1}
	local target = {pos = ang:Forward() * WARM.RANGE, ang = Angle(0, yaw + 180, 0), height = 1}
	local atk = ZaPcf.PlayAttack(key, caster, target, {clock = CurTime, dry = true})
	table.RemoveByValue(ZaPcf.Attacks, atk)
	shared.WarmTicks(atk, visit)

	local still = matrixFromSource(target.pos, ang)
	atk.sets = {}
	for eset in pairs(atk.data.setIndex) do
		if not atk.spawned[eset] then
			spawnSet(atk, eset, function() return still end, atk.nextSeed(eset))
		end
	end
	if atk.sets[1] then
		shared.WarmTicks(atk, visit)
	end

	return atk.spawned
end

function ZaPcf.Warm(key)
	local data = ZaPcf.Load(key)
	if data.warm then return end

	local defs = {}
	for _, set in pairs(data.sets) do
		for _, def in ipairs(set) do
			defs[#defs + 1] = def
			table.Add(defs, def.kids or {})
		end
	end

	local tries, rejected = 0
	repeat
		local spawned = warmPass(key, 0, learnShape)
		warmPass(key, WARM.YAW, verifyShape)
		data.spawned = data.spawned or spawned
		tries, rejected = tries + 1, false
		for _, def in ipairs(defs) do
			def.checked = def.checked or def.shapes ~= nil or not def.tried
			rejected = rejected or not def.checked
		end
	until not rejected or tries == WARM.TRIES
	for _, def in ipairs(defs) do
		def.warm, def.checked = true, true
		def.shapes = def.shapes or false
	end
	data.warm = true
end

local function isWaiting(atk)
	return atk.opts.remote and not atk.shot and not atk.cancelled and atk.tick < REMOTE_TIMEOUT_TICKS
end

function ZaPcf.Advance()
	local keepAttacks = {}
	for _, atk in ipairs(ZaPcf.Attacks) do
		if atk.opts.update then
			atk.opts.update()
		end
		if atk.home then
			atk.target.pos = atk.home.point() or atk.target.pos
		end
		local target = math.floor((atk.opts.clock() - atk.t0) * FPS + EPS)
		while atk.tick <= target do
			tickAttack(atk)
		end

		local keep = {}
		for _, inst in ipairs(atk.sets) do
			if not inst.dead then
				keep[#keep + 1] = inst
			end
		end
		atk.sets = keep
		local flying = false
		for _, b in ipairs(atk.bullets) do
			flying = flying or not b.done
		end
		if #keep > 0 or atk.events[1] or flying or isWaiting(atk) then
			keepAttacks[#keepAttacks + 1] = atk
		end
	end
	ZaPcf.Attacks = keepAttacks
end

local function drawEnginePcf(e)
	local info = e.def.pcf
	if not info or info.premult or info.late or not IsValid(e.fx) then return end

	e.fx:SetShouldDraw(false)
	e.fx:Render()
end

function shared.SameColor(def, a, b)
	local ea = def.em.ea

	return a.alphaFade == b.alphaFade and not (ea and ea.EAC0)
end

function shared.DrawSnaps(def, snaps, c)
	local first, group
	for _, snap in ipairs(snaps) do
		if not snap.particles[1] then continue end

		c = c or cameraNow()
		if first and shared.SameColor(def, first, snap) then
			group[#group + 1] = snap
		else
			if first then
				drawEmitter(def, first, c, group)
			end
			first, group = snap, {}
		end
	end
	if first then
		drawEmitter(def, first, c, group[1] and group)
	end

	return c
end

local function drawKids(e, c)
	for _, k in ipairs(e.kids or {}) do
		if k.def.hidden then continue end

		if not k.def.geo and not k.def.dynamic then
			c = shared.DrawSnaps(k.def, k.snaps, c)
			continue
		end

		for _, snap in ipairs(k.snaps) do
			if snap.particles[1] then
				c = c or cameraNow()
				drawEmitter(k.def, snap, c)
			end
		end
	end

	return c
end

local function drawAttack(atk)
	local c
	for _, inst in ipairs(atk.sets) do
		for _, e in ipairs(inst.ems) do
			if atk.clip then
				drawEnginePcf(e)
			end
			if not (e.def.pcf and e.def.pcf.late) then
				drawPremultPcf(e)
			end
			drawRays(e)
			if not (e.def.pcf and e.def.pcf.halo and e.def.pcf.halo.front) then
				drawHalo(e)
			end
			if e.snap and #e.snap.particles > 0 and not e.def.hidden then
				c = c or cameraNow()
				local start = ZaPcf.Prof and SysTime()
				drawEmitter(e.def, e.snap, c)
				if start then
					local id = e.def.id
					ZaPcf.Prof[id] = (ZaPcf.Prof[id] or 0) + SysTime() - start
				end
			end
			c = drawKids(e, c)
		end
	end
	drawLate(atk)
end

local function drawClipped(atk)
	local old = render.EnableClipping(true)
	render.PushCustomClipPlane(atk.clip.normal, atk.clip.distance)
	local ok, err = pcall(drawAttack, atk)
	render.PopCustomClipPlane()
	render.EnableClipping(old)
	if not ok then error(err, 0) end
end

function ZaPcf.Draw()
	for _, atk in ipairs(ZaPcf.Attacks) do
		if atk.clip then
			drawClipped(atk)
		else
			drawAttack(atk)
		end
	end
end

function ZaPcf.Reset()
	for _, atk in ipairs(ZaPcf.Attacks) do
		for _, inst in ipairs(atk.sets) do
			inst:Kill()
		end
	end
	ZaPcf.Attacks = {}
end

local function guarded(fn)
	local ok, err = xpcall(fn, debug.traceback)
	if not ok then
		ErrorNoHalt("[zapcf] " .. tostring(err) .. "\n")
		ZaPcf.Reset()
	end
end

hook.Add("Think", "aeris/zapcf/advance", function()
	guarded(ZaPcf.Advance)
end)

local function inWaterReflection()
	local target = render.GetRenderTarget()

	return target ~= nil and string.lower(target:GetName()) == "_rt_waterreflection"
end

hook.Add("PostDrawTranslucentRenderables", "aeris/zapcf/draw", function(_, skybox, skybox3d)
	if skybox or skybox3d or inWaterReflection() then return end

	guarded(function()
		ZaPcf.Advance()
		ZaPcf.Draw()
	end)
end)

