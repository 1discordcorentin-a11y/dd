-- oink.industries
-- lua source: lua/autorun/client/zspray_body_stains.lua
-- Paint stains on bodies (players / NPCs): when a drop of paint falling from the ceiling hits somebody,
-- the server sends "zspray_ws_stain" (see landDrop in lua/autorun/zspray_ws_core.lua) and a splat of that
-- colour stays on the model. Each splat is stuck to the nearest bone of the body, so it follows the animation.
--   zspray_stain_time   seconds until the stains fade away (0 = they stay until the person dies)
local Z = ZSPRAY_WS or {}
ZSPRAY_WS = Z

local cvTime = CreateClientConVar("zspray_stain_time", "120", true, false, "Paint stains on bodies: seconds until they fade (0 = until death)")
local MAX_STAINS = 40 -- per body
local FADE = 8 -- seconds of fading at the end

local splat = CreateMaterial("zspray_ws_stain_splat", "UnlitGeneric", {
	["$basetexture"] = "zspray/pool",
	["$translucent"] = 1,
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$nocull"] = 1,
})

local stains = {} -- [entity] = {{bone, lp, ln, col, size, rot, t0}, ...}

function Z.ClearStains() stains = {} end
hook.Add("PostCleanupMap", "zspray_ws_stains_clear", Z.ClearStains)

-- the bone whose hitbox is closest to a point of the body
local function nearestBone(ent, pos)
	local set = ent:GetHitboxSet()
	if not set then return end
	local best, bestDist
	for hb = 0, (ent:GetHitBoxCount(set) or 0) - 1 do
		local bone = ent:GetHitBoxBone(hb, set)
		local m = bone and ent:GetBoneMatrix(bone)
		if m then
			local mins, maxs = ent:GetHitBoxBounds(hb, set)
			local d = (m * ((mins + maxs) * 0.5)):DistToSqr(pos)
			if not bestDist or d < bestDist then best, bestDist = bone, d end
		end
	end
	return best
end

net.Receive("zspray_ws_stain", function()
	local ent, pos, normal = net.ReadEntity(), net.ReadVector(), net.ReadNormal()
	local col = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
	local size = net.ReadFloat()
	if not IsValid(ent) then return end

	ent:SetupBones()
	local bone = nearestBone(ent, pos)
	local m = bone and ent:GetBoneMatrix(bone)
	if not m then return end

	-- position and direction in the space of the bone
	local inv = m:GetInverse()
	local lp = inv * pos
	local ln = ((inv * (pos + normal)) - lp):GetNormalized()
	local ang = ln:Angle()

	local list = stains[ent]
	if not list then list = {} stains[ent] = list end
	local now = CurTime()
	list[#list + 1] = {bone = bone, lp = lp, ln = ln, col = col, size = size, rot = math.Rand(0, 360), t0 = now}
	for _ = 1, 2 do -- a few small droplets around the main splat
		local a = math.Rand(0, math.pi * 2)
		local off = ang:Right() * (math.cos(a) * size * 0.7) + ang:Up() * (math.sin(a) * size * 0.7)
		list[#list + 1] = {bone = bone, lp = lp + off, ln = ln, col = col, size = size * math.Rand(0.25, 0.4), rot = math.Rand(0, 360), t0 = now}
	end
	while #list > MAX_STAINS do table.remove(list, 1) end
end)

local function lit(c, v) return math.Clamp(c * math.Clamp(math.sqrt(math.max(v, 0)) * 1.15, 0.06, 1), 0, 255) end

hook.Add("PostDrawTranslucentRenderables", "zspray_ws_stains_draw", function(_, sky, sky3d)
	if sky or sky3d or next(stains) == nil then return end
	local life = cvTime:GetFloat()
	local now = CurTime()
	local me = LocalPlayer()
	render.SetMaterial(splat)
	for ent, list in pairs(stains) do
		if not IsValid(ent) or (ent:IsPlayer() and not ent:Alive()) then
			stains[ent] = nil -- gone, or dead: a new body starts clean
		elseif not ent:IsDormant() and not (ent == me and not me:ShouldDrawLocalPlayer()) then
			for i = #list, 1, -1 do
				local s = list[i]
				local age = now - s.t0
				local alpha = 255
				if life > 0 then
					if age >= life then
						table.remove(list, i)
						alpha = 0
					elseif age > life - FADE then
						alpha = 255 * (life - age) / FADE
					end
				end
				local m = alpha > 0 and ent:GetBoneMatrix(s.bone)
				if m then
					local wp = m * s.lp
					local wn = ((m * (s.lp + s.ln)) - wp):GetNormalized()
					local l = render.GetLightColor(wp + wn) -- baked-style lighting: the paint does not glow in the dark
					render.DrawQuadEasy(wp + wn * 0.3, wn, s.size, s.size, Color(lit(s.col.r, l.x), lit(s.col.g, l.y), lit(s.col.b, l.z), alpha), s.rot)
				end
			end
		end
	end
end)

