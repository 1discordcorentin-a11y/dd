-- oink.industries
-- lua source: lua/autorun/zspray_ws_core.lua
-- Spray Paint: paint core (shared).
-- Paint is not made of engine decals (the engine keeps few of them and erases old ones):
-- every dot is a textured quad kept on the client and drawn in batched meshes; the server keeps
-- a history and sends it to players who join later. Positions are local to the entity they were
-- painted on (world = world space). Kinds: 1-4 spots, 5 drip segment, 6 drop at the end of a drip,
-- 7 puddle (paint that dripped off a ceiling and landed).
AddCSLuaFile()

ZSPRAY_WS = ZSPRAY_WS or {}
local Z = ZSPRAY_WS

local DECAL_TEX = {"zspray/spot1", "zspray/spot2", "zspray/spot3", "zspray/spot4", "zspray/seg", "zspray/end", "zspray/pool"}
local SEG, ENDK, POOL = 5, 6, 7
local HISTORY_MAX = 40000 -- dots kept for late joiners / drawn on a client
Z.SEG, Z.END, Z.POOL = SEG, ENDK, POOL

local function writeDot(d)
	net.WriteUInt(d[1], 3)
	net.WriteVector(d[2])
	net.WriteNormal(d[3])
	net.WriteUInt(d[4].r, 8)
	net.WriteUInt(d[4].g, 8)
	net.WriteUInt(d[4].b, 8)
	net.WriteFloat(d[5])
	net.WriteEntity(d[6])
end

-- where a player aims
function Z.AimRay(owner, dist)
	return owner:GetShootPos(), owner:GetAimVector() * dist
end

if SERVER then
	util.AddNetworkString("zspray_ws_dots")
	util.AddNetworkString("zspray_ws_wipe")
	util.AddNetworkString("zspray_ws_clear")
	util.AddNetworkString("zspray_ws_erase")
	util.AddNetworkString("zspray_ws_drop")
	util.AddNetworkString("zspray_ws_stain")

	local queue = {}
	local history = {}
	local histStart, histEnd = 1, 0
	local drips = {} -- [history index] = dot: drip pieces, the only thing the rag wipes off
	local world = game.GetWorld
	local pools = {} -- puddles: {pos, normal, col, count, size}
	local gen = 0 -- bumped when everything is cleared: drops still in the air are forgotten

	-- ceiling dripping (console variables)
	local cvCeil = CreateConVar("zspray_ceiling_drips", "1", FCVAR_ARCHIVE, "Paint dripping off the ceiling when a lot of paint is sprayed in one spot (1/0)")
	local cvCeilAmount = CreateConVar("zspray_ceiling_drip_amount", "16", FCVAR_ARCHIVE, "How much paint one ceiling spot needs before it drips (walls need 10)")

	-- col: Color
	function Z.Dot(kind, pos, normal, col, size, ent)
		if not IsValid(ent) or ent == world() then
			ent = world()
		else
			-- stick to the prop: store in its local space
			local lp = ent:WorldToLocal(pos)
			normal = (ent:WorldToLocal(pos + normal) - lp):GetNormalized()
			pos = lp
		end
		local d = {kind, pos, normal, Color(col.r, col.g, col.b), size, ent}
		queue[#queue + 1] = d
		histEnd = histEnd + 1
		history[histEnd] = d
		if kind >= SEG and ent == world() then drips[histEnd] = d end
		if histEnd - histStart + 1 > HISTORY_MAX then
			history[histStart] = nil
			drips[histStart] = nil
			histStart = histStart + 1
		end
	end

	-- the rag: drips within radius of pos are gone for everybody
	function Z.WipeDrips(pos, radius)
		local r2 = radius * radius
		local hit = false
		for idx, d in pairs(drips) do
			if d[2]:DistToSqr(pos) <= r2 then
				drips[idx] = nil
				history[idx] = nil
				d.wiped = true
				hit = true
			end
		end
		if not hit then return false end
		for i = #queue, 1, -1 do
			if queue[i].wiped then table.remove(queue, i) end
		end
		net.Start("zspray_ws_wipe")
		net.WriteVector(pos)
		net.WriteFloat(radius)
		net.Broadcast()
		return true
	end

	-- everything gathered during a tick goes out together
	hook.Add("Think", "zspray_ws_flush", function()
		if #queue == 0 then return end
		local i = 1
		while i <= #queue do
			local n = math.min(#queue - i + 1, 255)
			net.Start("zspray_ws_dots")
			net.WriteUInt(n, 8)
			for k = i, i + n - 1 do writeDot(queue[k]) end
			net.Broadcast()
			i = i + n
		end
		queue = {}
	end)

	-- a player who joins later gets everything painted so far, a bit every tick
	hook.Add("PlayerInitialSpawn", "zspray_ws_history", function(ply)
		local idx = histStart
		local name = "zspray_ws_history_" .. ply:EntIndex()
		timer.Create(name, 0.1, 0, function()
			idx = math.max(idx, histStart)
			if not IsValid(ply) or idx > histEnd then timer.Remove(name) return end
			local batch = {}
			while idx <= histEnd and #batch < 200 do
				local d = history[idx]
				idx = idx + 1
				if d and (d[6] == world() or IsValid(d[6])) then batch[#batch + 1] = d end
			end
			if #batch == 0 then return end
			net.Start("zspray_ws_dots")
			net.WriteUInt(#batch, 8)
			for _, d in ipairs(batch) do writeDot(d) end
			net.Send(ply)
		end)
	end)

	function Z.ClearAll()
		history, drips, queue = {}, {}, {}
		pools, gen = {}, gen + 1
		histStart, histEnd = 1, 0
		net.Start("zspray_ws_clear")
		net.Broadcast()
	end

	hook.Add("PostCleanupMap", "zspray_ws_clear", function()
		history, drips, queue = {}, {}, {}
		pools, gen = {}, gen + 1
		histStart, histEnd = 1, 0
	end)

	concommand.Add("zspray_ws_clear", function(ply)
		if IsValid(ply) and not ply:IsAdmin() then return end
		Z.ClearAll()
	end, nil, "Remove all spray paint (admins)")

	-- ------------------------------------------------------------ painting (drips, gap filling)
	local wetSpots = {}
	local WET_CELL = 8
	local WET_DRIP = 10 -- layers before the first drip
	local WET_LIFE = 20
	local activeDrips = {}

	-- a rag rubbed over a puddle: it is no longer there, the next drop starts a new one
	local function forgetPools(pos, radius)
		for i = #pools, 1, -1 do
			local p = pools[i]
			if p.pos:DistToSqr(pos) <= (radius + p.size * 0.5 + 1) ^ 2 then table.remove(pools, i) end
		end
	end

	local function cellKey(pos)
		return math.floor(pos.x / WET_CELL) .. "_" .. math.floor(pos.y / WET_CELL) .. "_" .. math.floor(pos.z / WET_CELL)
	end

	-- the rag rubs a spot: finished drips go, running ones stop, the excess paint is soaked up
	function Z.WipeAt(pos, radius)
		local hit = Z.WipeDrips(pos, radius)
		forgetPools(pos, radius)
		local r2 = (radius + 1.5) ^ 2
		for drip in pairs(activeDrips) do
			if drip.pos:DistToSqr(pos) <= r2 then
				drip.dead = true
				activeDrips[drip] = nil
				hit = true
			end
		end
		for dx = -1, 1, 2 do
			for dy = -1, 1, 2 do
				for dz = -1, 1, 2 do
					wetSpots[cellKey(pos + Vector(dx, dy, dz) * radius)] = nil
				end
			end
		end
		return hit
	end

	-- the special rag (weapon_zspray_rag): removes ALL paint within radius of pos (world and props),
	-- plus running drips and wet spots there. Returns true if something was removed.
	function Z.EraseAt(pos, radius)
		forgetPools(pos, radius)
		local r2 = radius * radius
		local w = world()
		local hit = false
		for idx = histStart, histEnd do
			local d = history[idx]
			if d then
				local ent = d[6]
				local wp
				if ent == w then wp = d[2] elseif IsValid(ent) then wp = ent:LocalToWorld(d[2]) end
				if wp and wp:DistToSqr(pos) <= r2 then
					history[idx] = nil
					drips[idx] = nil
					d.wiped = true
					hit = true
				end
			end
		end

		local dr2 = (radius + 1.5) ^ 2
		for drip in pairs(activeDrips) do
			if drip.pos:DistToSqr(pos) <= dr2 then
				drip.dead = true
				activeDrips[drip] = nil
			end
		end
		local off = {-radius, -radius / 2, 0, radius / 2, radius}
		for _, x in ipairs(off) do
			for _, y in ipairs(off) do
				for _, z in ipairs(off) do wetSpots[cellKey(pos + Vector(x, y, z))] = nil end
			end
		end

		if not hit then return false end
		for i = #queue, 1, -1 do
			if queue[i].wiped then table.remove(queue, i) end
		end
		net.Start("zspray_ws_erase")
		net.WriteVector(pos)
		net.WriteFloat(radius)
		net.Broadcast()
		return true
	end

	hook.Add("PostCleanupMap", "zspray_ws_drips", function()
		for drip in pairs(activeDrips) do drip.dead = true end
		activeDrips, wetSpots = {}, {}
		gen = gen + 1
	end)

	timer.Create("zspray_ws_wetspots", 30, 0, function()
		for k, v in pairs(wetSpots) do
			if v.time < CurTime() then wetSpots[k] = nil end
		end
	end)

	-- a drip: the drop crawls down in small steps, fast at first and slower and slower
	local function startDrip(pos, normal, col, small, lenScale)
		local length = math.Rand(4, 14) * (small and 0.8 or 1.2) * (lenScale or 1)
		local side = normal:Cross(vector_up):GetNormalized()
		local cur = pos - vector_up * 1 + side * math.Rand(-1, 1)
		local ran, wander = 0, 0
		local speed = math.Rand(4, 8)
		local drip = {pos = cur}
		activeDrips[drip] = true

		local function step()
			if drip.dead then return end
			local tr = util.TraceLine({start = cur + normal * 3, endpos = cur - normal * 4, mask = MASK_SOLID_BRUSHONLY})
			if not tr.Hit or math.abs(tr.HitNormal.z) > 0.7 or ran >= length then
				activeDrips[drip] = nil
				if ran > 1 then Z.Dot(ENDK, cur + vector_up * 0.5, normal, col, 1.9) end
				return
			end
			Z.Dot(SEG, tr.HitPos, tr.HitNormal, col, 1.6)
			local dz = 0.4
			ran = ran + dz
			wander = math.Clamp(wander + math.Rand(-0.04, 0.04), -0.08, 0.08)
			cur = tr.HitPos - vector_up * dz + side * wander
			drip.pos = cur
			timer.Simple(dz / (speed * (1 - ran / length * 0.85)), step)
		end
		timer.Simple(math.Rand(0.5, 1.5), step)
	end

	-- ------------------------------------------------------------ ceiling: drops fall and make a puddle
	local DROP_G = 600 -- gravity of a drop (units/s^2)
	local POOL_MIN, POOL_MAX = 2.2, 13

	-- a drop has landed: it joins the puddle under it (or starts one); every drop makes the puddle a bit bigger
	local function landDrop(tr, col)
		local ent = tr.Entity
		if IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then
			-- the drop hit somebody: a splat of paint stays on the model (drawn by lua/autorun/client/zspray_body_stains.lua)
			if ent:IsPlayer() and not ent:Alive() then return end
			net.Start("zspray_ws_stain")
			net.WriteEntity(ent)
			net.WriteVector(tr.HitPos)
			net.WriteNormal(tr.HitNormal)
			net.WriteUInt(col.r, 8)
			net.WriteUInt(col.g, 8)
			net.WriteUInt(col.b, 8)
			net.WriteFloat(math.Rand(2.6, 4.2))
			net.Broadcast()
			sound.Play("physics/flesh/flesh_squishy_impact_hard" .. math.random(1, 4) .. ".wav", tr.HitPos, 55, math.random(115, 145), 0.4)
			return
		end
		sound.Play("ambient/water/drip" .. math.random(1, 4) .. ".wav", tr.HitPos, 50, math.random(105, 135), 0.35)
		local n = tr.HitNormal
		if n.z < 0.5 then return end -- only on floors / flat tops
		if not tr.HitWorld then
			Z.Dot(POOL, tr.HitPos, n, col, 2, ent) -- on a prop: a splat only (the special rag cleans it)
			return
		end

		local pool
		for i = #pools, 1, -1 do
			local p = pools[i]
			if p.pos:DistToSqr(tr.HitPos) <= (p.size * 0.5 + 2.5) ^ 2 then pool = p break end
		end
		if not pool then
			pool = {pos = tr.HitPos, normal = n, col = col, count = 0, size = POOL_MIN}
			pools[#pools + 1] = pool
			if #pools > 300 then table.remove(pools, 1) end
		end
		pool.count = pool.count + 1
		pool.col = col
		if pool.count > 16 then return end -- the puddle is as big as it gets
		pool.size = math.min(POOL_MIN + pool.count * 0.8, POOL_MAX)

		local ang = pool.normal:Angle()
		local j = pool.size * 0.3
		local at = pool.pos + ang:Right() * math.Rand(-j, j) + ang:Up() * math.Rand(-j, j)
		Z.Dot(POOL, at, pool.normal, col, pool.size * math.Rand(0.75, 1), world())
	end

	-- one drop leaves the ceiling: the clients see it fall, the puddle grows when it lands
	local function releaseDrop(src, normal, col)
		local from = src.pos + normal * 0.8
		local tr = util.TraceLine({start = from, endpos = from - vector_up * 2500, mask = MASK_SOLID})
		if not tr.Hit or tr.HitSky then return end
		local dur = math.Clamp(math.sqrt(2 * (from.z - tr.HitPos.z) / DROP_G), 0.05, 4)
		net.Start("zspray_ws_drop")
		net.WriteVector(from)
		net.WriteVector(tr.HitPos)
		net.WriteFloat(dur)
		net.WriteUInt(col.r, 8)
		net.WriteUInt(col.g, 8)
		net.WriteUInt(col.b, 8)
		net.Broadcast()
		timer.Simple(dur, function()
			if src.gen ~= gen then return end
			-- look again: somebody may have walked into (or out of) the way of the drop while it fell
			local now = util.TraceLine({start = from, endpos = from - vector_up * 2500, mask = MASK_SOLID})
			landDrop(now.Hit and not now.HitSky and now or tr, col)
		end)
	end

	-- a lot of paint on one spot of the ceiling: a bead of paint hangs there and lets go of a few drops
	local function startCeilingDrip(pos, normal, col, lenScale)
		for other in pairs(activeDrips) do -- already dripping here: it just gets more paint
			if other.ceiling and other.pos:DistToSqr(pos) < 36 then
				other.left = math.min(other.left + 2, 14)
				other.col = col
				return
			end
		end

		local src = {pos = pos, ceiling = true, left = math.max(1, math.floor(math.random(5, 9) * (lenScale or 1) + 0.5)), col = col, gen = gen}
		activeDrips[src] = true
		Z.Dot(ENDK, pos, normal, col, 2.3, world()) -- the bead

		local function release()
			if src.dead or src.gen ~= gen then return end
			releaseDrop(src, normal, src.col)
			src.left = src.left - 1
			if src.left > 0 then
				timer.Simple(math.Rand(0.7, 1.8), release)
			else
				activeDrips[src] = nil
			end
		end
		timer.Simple(math.Rand(1.2, 2.5), release)
	end

	local SIZES = {s = 5, n = 9, l = 16}

	-- state: a table kept by the can (gap filling between dots); dotDelay: seconds between dots
	function Z.PaintSurface(state, tr, col, dist, dotDelay)
		local size = dist < 35 and "s" or (dist < 75 and "n" or "l") -- close: small dense dot, far: wide cloud
		-- the player's own paint size setting (client convar zspray_paint_size, sent as userinfo)
		local owner = state.owner
		local scale = IsValid(owner) and math.Clamp(owner:GetInfoNum("zspray_paint_size", 1), 0.2, 4) or 1
		local spacing = SIZES[size] * scale * 0.12
		local hitEnt = tr.Entity

		local function put(pos, normal)
			Z.Dot(math.random(4), pos, normal, col, SIZES[size] * scale * math.Rand(0.96, 1.04), hitEnt)
		end

		-- fill the gap from the previous dot so the stroke is continuous
		local last = state.last
		local gap = last and tr.HitPos:Distance(last.pos)
		if last and last.time > CurTime() - dotDelay * 3 and last.normal:Dot(tr.HitNormal) > 0.9 and gap > spacing and gap < 40 then
			local n = math.min(math.floor(gap / spacing), 32)
			for k = 1, n do put(LerpVector(k / (n + 1), last.pos, tr.HitPos), tr.HitNormal) end
		end
		state.last = {pos = tr.HitPos, normal = tr.HitNormal, time = CurTime()}
		put(tr.HitPos, tr.HitNormal)

		-- drips only on walls (or ceilings: drops that fall) and only up close
		local ceiling = tr.HitNormal.z < -0.7 and tr.HitWorld and cvCeil:GetBool()
		if dist > 70 then return end
		-- the player's own drip settings (client convars, sent as userinfo)
		local freq, lenScale = 1, 1
		if IsValid(owner) then
			freq = math.Clamp(owner:GetInfoNum("zspray_drip_frequency", 1), 0, 1)
			lenScale = math.Clamp(owner:GetInfoNum("zspray_drip_length", 1), 0, 1.5)
		end
		if freq <= 0.01 then return end -- drips switched off
		if not ceiling and (math.abs(tr.HitNormal.z) > 0.7 or IsValid(hitEnt)) then return end
		local key = cellKey(tr.HitPos)
		local spot = wetSpots[key]
		if not spot or spot.time < CurTime() then
			spot = {amount = 0}
			wetSpots[key] = spot
		end
		spot.time = CurTime() + WET_LIFE
		spot.amount = spot.amount + (dist < 35 and 1.5 or 1)
		if spot.amount >= (ceiling and cvCeilAmount:GetFloat() or WET_DRIP) / freq then
			spot.amount = 0
			if ceiling then
				startCeilingDrip(tr.HitPos, tr.HitNormal, col, lenScale)
			else
				startDrip(tr.HitPos, tr.HitNormal, col, size == "s", lenScale)
			end
		end
	end

	-- paint in someone's face: a little damage, blotches on their screen
	function Z.PaintPerson(attacker, inflictor, victim, tr, col)
		local face = tr.HitGroup == HITGROUP_HEAD
		local dmg = DamageInfo()
		dmg:SetDamage(face and 1 or 0.3)
		dmg:SetAttacker(attacker)
		dmg:SetInflictor(inflictor)
		dmg:SetDamageType(DMG_NERVEGAS)
		dmg:SetDamagePosition(tr.HitPos)

		if victim:IsPlayer() then
			if not victim:Alive() then return end
			victim:TakeDamageInfo(dmg)
			if face then
				victim:SetNW2Vector("zspray_ws_blindcol", Vector(col.r, col.g, col.b))
				victim:SetNW2Float("zspray_ws_blind", math.min(victim:GetNW2Float("zspray_ws_blind", 0) + 0.08, 1))
			end
		else
			victim:TakeDamageInfo(dmg)
			if face and victim:IsNPC() and not victim.zspray_ws_blinded then
				victim.zspray_ws_blinded = true
				victim:SetSchedule(SCHED_RUN_FROM_ENEMY)
				timer.Simple(3, function() if IsValid(victim) then victim.zspray_ws_blinded = nil end end)
			end
		end
	end

	-- the paint in the eyes wears off
	timer.Create("zspray_ws_blinddecay", 0.5, 0, function()
		for _, ply in player.Iterator() do
			local v = ply:GetNW2Float("zspray_ws_blind", 0)
			if v > 0 then ply:SetNW2Float("zspray_ws_blind", ply:Alive() and math.max(v - 0.012, 0) or 0) end
		end
	end)

	-- an empty can is thrown away: can't be picked up, shrinks and disappears
	function Z.ThrowCan(owner, model)
		local can = ents.Create("prop_physics")
		if not IsValid(can) then return end
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = bone and owner:GetBoneMatrix(bone)
		can:SetModel(model)
		can:SetPos(mat and mat:GetTranslation() or owner:GetShootPos() - vector_up * 15)
		can:SetAngles(AngleRand())
		can:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		can:Spawn()
		can:Activate()
		can:DrawShadow(false)
		can.zspray_ws_garbage = true
		can.dontPickup = true
		local phys = can:GetPhysicsObject()
		if IsValid(phys) then
			local flat = owner:GetAimVector()
			flat.z = 0
			phys:SetVelocity(owner:GetVelocity() + flat:GetNormalized() * 40 + owner:EyeAngles():Right() * 30)
			phys:AddAngleVelocity(VectorRand(-300, 300))
		end
		can:SetModelScale(0.5, 60)
		SafeRemoveEntityDelayed(can, 60)
	end

	hook.Add("PhysgunPickup", "zspray_ws_garbage", function(_, ent) if ent.zspray_ws_garbage then return false end end)
	hook.Add("AllowPlayerPickup", "zspray_ws_garbage", function(_, ent) if ent.zspray_ws_garbage then return false end end)
	return
end

-- ---------------------------------------------------------------- client: drawing the paint
local mats = {}
for i, tex in ipairs(DECAL_TEX) do
	mats[i] = CreateMaterial("zspray_ws_quad_" .. i, "UnlitGeneric", {
		["$basetexture"] = tex,
		["$translucent"] = 1,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$nocull"] = 1,
	})
end

local CHUNK = 256
local layers = {} -- [0 or ent] = {ent, kinds = {[kind] = {chunk...}}}; chunk = {quads, n, mesh, dirty}
local allChunks = {}
local total, depth = 0, 0

local function addQuad(ent, kind, pos, normal, col, size)
	local key = ent == game.GetWorld() and 0 or ent
	local layer = layers[key]
	if not layer then
		layer = {ent = ent, kinds = {}}
		layers[key] = layer
	end
	local list = layer.kinds[kind]
	if not list then
		list = {}
		layer.kinds[kind] = list
	end
	local chunk = list[#list]
	if not chunk or chunk.n >= CHUNK then
		chunk = {quads = {}, n = 0, dirty = true, list = list}
		list[#list + 1] = chunk
		allChunks[#allChunks + 1] = chunk
	end

	-- lighting is baked once: unlit paint would glow in the dark
	local wpos, wnorm = pos, normal
	if key ~= 0 then
		wpos = ent:LocalToWorld(pos)
		wnorm = (ent:LocalToWorld(pos + normal) - wpos):GetNormalized()
	end
	local l = render.ComputeLighting(wpos + wnorm * 2, wnorm)
	local function lit(c, v) return c * math.Clamp(math.sqrt(math.max(v, 0)) * 1.15, 0.06, 1) end

	local ang = normal:Angle()
	local r, u = ang:Right(), ang:Up()
	local w, h = size, size
	if kind == SEG then
		w = size * 0.6
	elseif kind ~= ENDK then
		local a = math.Rand(0, math.pi * 2)
		local cs, sn = math.cos(a), math.sin(a)
		r, u = r * cs + u * sn, u * cs - r * sn
	end
	depth = (depth + 1) % 50
	local c = pos + normal * (0.12 + depth * 0.002)
	local hr, hu = r * (w / 2), u * (h / 2)

	chunk.n = chunk.n + 1
	chunk.quads[chunk.n] = {c - hr + hu, c + hr + hu, c + hr - hu, c - hr - hu, lit(col.r, l.x), lit(col.g, l.y), lit(col.b, l.z), pos}
	chunk.dirty = true
	total = total + 1

	while total > HISTORY_MAX and #allChunks > 0 do
		local old = table.remove(allChunks, 1)
		total = total - old.n
		if old.mesh then old.mesh:Destroy() end
		table.RemoveByValue(old.list, old)
	end
end

local UV = {{0, 0}, {1, 0}, {1, 1}, {0, 1}}

local function build(chunk, mat)
	if chunk.mesh then chunk.mesh:Destroy() end
	chunk.mesh = Mesh(mat)
	mesh.Begin(chunk.mesh, MATERIAL_QUADS, chunk.n)
	for i = 1, chunk.n do
		local q = chunk.quads[i]
		for v = 1, 4 do
			mesh.Position(q[v])
			mesh.TexCoord(0, UV[v][1], UV[v][2])
			mesh.Color(q[5], q[6], q[7], 255)
			mesh.AdvanceVertex()
		end
	end
	mesh.End()
	chunk.dirty = false
end

hook.Add("PreDrawTranslucentRenderables", "zspray_ws_draw", function(_, sky, sky3d)
	if sky or sky3d then return end
	for key, layer in pairs(layers) do
		local pushed = false
		if key ~= 0 then
			if not IsValid(layer.ent) then
				for _, list in pairs(layer.kinds) do
					for _, ch in ipairs(list) do
						if ch.mesh then ch.mesh:Destroy() end
						total = total - ch.n
						table.RemoveByValue(allChunks, ch)
					end
				end
				layers[key] = nil
				continue
			end
			cam.PushModelMatrix(layer.ent:GetWorldTransformMatrix())
			pushed = true
		end
		for kind = 1, #mats do
			local list = layer.kinds[kind]
			if list then
				render.SetMaterial(mats[kind])
				for _, ch in ipairs(list) do
					if ch.n > 0 then
						if ch.dirty then build(ch, mats[kind]) end
						ch.mesh:Draw()
					elseif ch.mesh then
						ch.mesh:Destroy()
						ch.mesh = nil
					end
				end
			end
		end
		if pushed then cam.PopModelMatrix() end
	end
end)

local fallingDrops = {} -- drops of paint falling from the ceiling (see below)

local function clearAll()
	for _, ch in ipairs(allChunks) do
		if ch.mesh then ch.mesh:Destroy() end
	end
	layers, allChunks, total, fallingDrops = {}, {}, 0, {}
	if Z.ClearStains then Z.ClearStains() end -- stains on bodies (lua/autorun/client/zspray_body_stains.lua)
end
hook.Add("PostCleanupMap", "zspray_ws_clear", clearAll)
net.Receive("zspray_ws_clear", clearAll)

net.Receive("zspray_ws_wipe", function()
	local pos = net.ReadVector()
	local r2 = net.ReadFloat() ^ 2
	local layer = layers[0]
	if not layer then return end
	for kind = SEG, POOL do
		for _, ch in ipairs(layer.kinds[kind] or {}) do
			local i = 1
			while i <= ch.n do
				local q = ch.quads[i]
				if ((q[1] + q[3]) * 0.5):DistToSqr(pos) <= r2 then
					ch.quads[i] = ch.quads[ch.n]
					ch.quads[ch.n] = nil
					ch.n = ch.n - 1
					total = total - 1
					ch.dirty = true
				else
					i = i + 1
				end
			end
		end
	end
end)

-- the special rag: remove every quad (any kind, world or prop) within the radius
net.Receive("zspray_ws_erase", function()
	local pos = net.ReadVector()
	local r2 = net.ReadFloat() ^ 2
	for key, layer in pairs(layers) do
		local ent = layer.ent
		if key == 0 or IsValid(ent) then
			for _, list in pairs(layer.kinds) do
				for _, ch in ipairs(list) do
					local i = 1
					while i <= ch.n do
						local wp = ch.quads[i][8] -- stored position (local to the prop for props)
						if key ~= 0 then wp = ent:LocalToWorld(wp) end
						if wp:DistToSqr(pos) <= r2 then
							ch.quads[i] = ch.quads[ch.n]
							ch.quads[ch.n] = nil
							ch.n = ch.n - 1
							total = total - 1
							ch.dirty = true
						else
							i = i + 1
						end
					end
				end
			end
		end
	end
end)

net.Receive("zspray_ws_dots", function()
	for _ = 1, net.ReadUInt(8) do
		local kind = net.ReadUInt(3)
		local pos = net.ReadVector()
		local normal = net.ReadNormal()
		local col = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
		local size = net.ReadFloat()
		local ent = net.ReadEntity()
		if ent == game.GetWorld() or IsValid(ent) then addQuad(ent, kind, pos, normal, col, size) end
	end
end)

-- a drop of paint falling from the ceiling (the puddle itself is a normal dot, made when it lands)

net.Receive("zspray_ws_drop", function()
	fallingDrops[#fallingDrops + 1] = {
		from = net.ReadVector(), to = net.ReadVector(), dur = net.ReadFloat(),
		col = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)), t0 = CurTime(),
	}
end)

hook.Add("PostDrawTranslucentRenderables", "zspray_ws_drops", function(_, sky, sky3d)
	if sky or sky3d or #fallingDrops == 0 then return end
	render.SetColorMaterial()
	local now = CurTime()
	for i = #fallingDrops, 1, -1 do
		local d = fallingDrops[i]
		local t = now - d.t0
		if t >= d.dur then
			table.remove(fallingDrops, i)
		else
			local f = (t / d.dur) ^ 2 -- free fall: distance grows with the square of the time
			render.DrawSphere(LerpVector(f, d.from, d.to), 0.9, 8, 8, d.col)
		end
	end
end)

-- the coloured part of a can (submaterial ".../graffiti-swep/color") in any colour
local colorMats = {}
function Z.ColorMat(col)
	local key = col.r .. "_" .. col.g .. "_" .. col.b
	if not colorMats[key] then
		colorMats[key] = CreateMaterial("zspray_ws_can_" .. key, "VertexLitGeneric", {
			["$basetexture"] = "effects/textures/white",
			["$color2"] = string.format("[%f %f %f]", col.r / 255, col.g / 255, col.b / 255),
			["$model"] = 1,
		})
	end
	return colorMats[key]
end

function Z.PaintModel(mdl, col)
	for i, m in ipairs(mdl:GetMaterials()) do
		if string.find(m, "graffiti-swep/color", 1, true) then
			mdl:SetSubMaterial(i - 1, "!" .. Z.ColorMat(col):GetName())
		end
	end
end

-- paint in the eyes: blotches of its colour on the screen
local blotchMat = Material("particle/particle_smokegrenade")
local blotches = {}
for i = 1, 24 do
	blotches[i] = {x = math.Rand(0.05, 0.95), y = math.Rand(0.05, 0.95), s = math.Rand(0.25, 0.6), r = math.Rand(0, 360)}
end

hook.Add("HUDPaint", "zspray_ws_blind", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	local amt = ply:GetNW2Float("zspray_ws_blind", 0)
	if amt <= 0 then return end
	local col = ply:GetNW2Vector("zspray_ws_blindcol", Vector(255, 255, 255))
	local w, h = ScrW(), ScrH()
	surface.SetMaterial(blotchMat)
	for i = 1, math.ceil(#blotches * amt) do
		local b = blotches[i]
		local size = h * b.s * (0.6 + amt * 0.6)
		surface.SetDrawColor(col.x, col.y, col.z, 255 * math.min(amt * 2, 1))
		surface.DrawTexturedRectRotated(w * b.x, h * b.y, size, size, b.r)
	end
end)

