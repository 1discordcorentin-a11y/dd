-- oink.industries
-- lua source: lua/autorun/client/rb655_lightsaber_cl.lua
-- --------------------------------------------------------- Fix the bad sounds and models --------------------------------------------------------- --

local tr = {
	["models/sgg/starwars/weapons/w_maul_saber_hilt.mdl"] = "models/weapons/starwars/w_maul_saber_staff_hilt.mdl",
	["models/sgg/starwars/weapons/w_maul_saberstaff_hilt.mdl"] = "models/weapons/starwars/w_maul_saber_staff_hilt.mdl",
	["models/sgg/starwars/weapons/w_dooku_saber_hilt.mdl"] = "models/weapons/starwars/w_dooku_saber_hilt.mdl",

	["lightsaber/darksaberloop.wav"] = "lightsaber/darksaber_loop.wav",
	["lightsaber/darksaberoff.wav"] = "lightsaber/darksaber_on.wav",
	["lightsaber/darksaberon.wav"] = "lightsaber/darksaber_off.wav",
	["lightsaber/darksaberswing.wav"] = "lightsaber/darksaber_swing.wav",

	["lightsaber/forceleap.wav"] = "lightsaber/force_leap.wav",
	["lightsaber/forcerepulse.wav"] = "lightsaber/force_repulse.wav",
	["lightsaber/forcelightning1.wav"] = "lightsaber/force_lightning1.wav",
	["lightsaber/forcelightning2.wav"] = "lightsaber/force_lightning2.wav",

	["lightsaber/saberhit.wav"] = "lightsaber/saber_hit.wav",
	["lightsaber/saberhitlaser1.wav"] = "lightsaber/saber_hit_laser1.wav",
	["lightsaber/saberhitlaser2.wav"] = "lightsaber/saber_hit_laser2.wav",
	["lightsaber/saberhitlaser3.wav"] = "lightsaber/saber_hit_laser3.wav",
	["lightsaber/saberhitlaser4.wav"] = "lightsaber/saber_hit_laser4.wav",
	["lightsaber/saberhitlaser5.wav"] = "lightsaber/saber_hit_laser5.wav",

	["lightsaber/saberswing1.wav"] = "lightsaber/saber_swing1.wav",
	["lightsaber/saberswing2.wav"] = "lightsaber/saber_swing2.wav",

	["lightsaber/saberloop1.wav"] = "lightsaber/saber_loop1.wav",
	["lightsaber/saberloop2.wav"] = "lightsaber/saber_loop2.wav",
	["lightsaber/saberloop3.wav"] = "lightsaber/saber_loop3.wav",
	["lightsaber/saberloop4.wav"] = "lightsaber/saber_loop4.wav",
	["lightsaber/saberloop5.wav"] = "lightsaber/saber_loop5.wav",
	["lightsaber/saberloop6.wav"] = "lightsaber/saber_loop6.wav",
	["lightsaber/saberloop7.wav"] = "lightsaber/saber_loop7.wav",
	["lightsaber/saberloop8.wav"] = "lightsaber/saber_loop8.wav",

	["lightsaber/saberon1.wav"] = "lightsaber/saber_on1.wav",
	["lightsaber/saberon1_fast.wav"] = "lightsaber/saber_on1_fast.wav",
	["lightsaber/saberoff1.wav"] = "lightsaber/saber_off1.wav",
	["lightsaber/saberoff1_fast.wav"] = "lightsaber/saber_off1_fast.wav",
	["lightsaber/saberon2.wav"] = "lightsaber/saber_on2.wav",
	["lightsaber/saberon2_fast.wav"] = "lightsaber/saber_on2_fast.wav",
	["lightsaber/saberoff2.wav"] = "lightsaber/saber_off2.wav",
	["lightsaber/saberoff2_fast.wav"] = "lightsaber/saber_off2_fast.wav",
	["lightsaber/saberon3.wav"] = "lightsaber/saber_on3.wav",
	["lightsaber/saberon3_fast.wav"] = "lightsaber/saber_on3_fast.wav",
	["lightsaber/saberoff3.wav"] = "lightsaber/saber_off3.wav",
	["lightsaber/saberoff3_fast.wav"] = "lightsaber/saber_off3_fast.wav",
	["lightsaber/saberon4.wav"] = "lightsaber/saber_on4.wav",
	["lightsaber/saberon4_fast.wav"] = "lightsaber/saber_on4_fast.wav",
	["lightsaber/saberoff4.wav"] = "lightsaber/saber_off4.wav",
	["lightsaber/saberoff4_fast.wav"] = "lightsaber/saber_off4_fast.wav",

	["lightsaber/saberon4.mp3"] = "lightsaber/saber_on4.wav",
	["lightsaber/saberoff4.mp3"] = "lightsaber/saber_off4.wav",
}

local convars = {
	"rb655_lightsaber_model",

	"rb655_lightsaber_humsound",
	"rb655_lightsaber_swingsound",
	"rb655_lightsaber_onsound",
	"rb655_lightsaber_offsound",
}

hook.Add("Initialize", "rb655_fix_convars", function()
	if not GetConVar("rb655_lightsaber_model") then return end

	for id, cvar in ipairs(convars) do
		if tr[GetConVar(cvar):GetString():lower()] then
			RunConsoleCommand(cvar, tr[GetConVar(cvar):GetString():lower()])
			print("Fixing convar value for " .. cvar .. "!")
		end
	end
end)

-- --------------------------------------------------------- Hilt On a Belt --------------------------------------------------------- --

local hob_cvar = GetConVar("rb655_lightsaber_hiltonbelt")
local KnownSabers = {}

local OwnerToSaber, ownerMapFrame = {}, -1

local function RebuildOwnerMap()
	ownerMapFrame = FrameNumber()
	for k in pairs(OwnerToSaber) do OwnerToSaber[k] = nil end

	for saber in pairs(KnownSabers) do
		if IsValid(saber) then
			local owner = saber:GetOwner()
			if IsValid(owner) and not OwnerToSaber[owner] and owner.GetActiveWeapon and owner:GetActiveWeapon() ~= saber then
				OwnerToSaber[owner] = saber
			end
		else
			KnownSabers[saber] = nil
		end
	end

	if not next(KnownSabers) then rb655_TrackSaber(nil, false) end
end

local function DrawHiltOnBelt(ply)
	if not hob_cvar:GetBool() then return end
	if ownerMapFrame ~= FrameNumber() then RebuildOwnerMap() end

	local wep = OwnerToSaber[ply]
	if not wep then return end

	local worldModel = wep:GetWorldModel()
	if not worldModel or worldModel == "" then worldModel = wep.WorldModel end

	local mdlEnt = ply.LightsaberMDL
	if not IsValid(mdlEnt) then
		mdlEnt = ClientsideModel(worldModel, RENDERGROUP_BOTH)
		if not IsValid(mdlEnt) then return end
		mdlEnt:SetNoDraw(true)
		ply.LightsaberMDL = mdlEnt
	end

	if mdlEnt:GetModel() ~= worldModel then
		mdlEnt:SetModel(worldModel)
	end

	local pos, ang = ply:GetBonePosition(0)
	ang:RotateAroundAxis(ang:Up(), 80)

	local vel = ply:GetVelocity()
	local len = vel:Length()
	local fwd = ply:GetForward() * len
	if vel:DistToSqr(fwd) < vel:DistToSqr(-fwd) then
		ang:RotateAroundAxis(ang:Right(), math.min(len / 8, 55) - 5)
	else
		ang:RotateAroundAxis(ang:Right(), -math.min(len / 8, 55) + 5)
	end

	local right = ply:GetRight() * len
	if vel:DistToSqr(right) >= vel:DistToSqr(-right) then
		ang:RotateAroundAxis(ang:Up(), -math.min(len / 16, 30) + 5)
	end

	pos = pos - ang:Right() * 8 - ang:Forward() * 8
	if worldModel == "models/weapons/starwars/w_maul_saber_staff_hilt.mdl" then
		pos = pos - ang:Forward() * 5
	elseif worldModel == "models/weapons/starwars/w_kr_hilt.mdl" then
		pos = pos + ang:Forward() * 5
	end

	ang:RotateAroundAxis(ang:Forward(), 90)

	mdlEnt:SetPos(pos)
	mdlEnt:SetAngles(ang)

	mdlEnt:DrawModel()

end

function rb655_TrackSaber(wep, exists)
	if wep then KnownSabers[wep] = exists or nil end

	if next(KnownSabers) then
		hook.Add("PostPlayerDraw", "rb655_lightsaber", DrawHiltOnBelt)
		return
	end

	hook.Remove("PostPlayerDraw", "rb655_lightsaber")

	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply.LightsaberMDL) then ply.LightsaberMDL:Remove() end
		ply.LightsaberMDL = nil
	end
end

-- --------------------------------------------------------- Lightsaber blade rendering --------------------------------------------------------- --

local HardLaser = Material("lightsaber/hard_light")
local HardLaserInner = Material("lightsaber/hard_light_inner")

local HardLaserTrail = Material("lightsaber/hard_light_trail")
local HardLaserTrailInner = Material("lightsaber/hard_light_trail_inner")

local HardLaserTrailEnd = Material("lightsaber/hard_light_trail_end")
local HardLaserTrailEndInner = Material("lightsaber/hard_light_trail_end_inner")

local gOldBladePositions = {}
local gTrailLength = 1
local color_black_inner = Color(0, 0, 0)

local dlight_cvar = CreateClientConVar("rb655_lightsaber_dynamiclight", "1", true, false, "Set to 0 to turn off the light lightsaber blades cast on their surroundings (improves FPS).")

local trailColorVec = Vector()
local trailInnerVec = Vector()

function rb655_RenderBlade(pos, dir, length, maxlen, width, color, black_inner, eid, underwater, quillon, bladeNum, passes)

	quillon = quillon or false
	bladeNum = bladeNum or 1
	passes = passes or 1

	if quillon then
		length = rb655_CalculateQuillonLength(length, maxlen)
		maxlen = rb655_CalculateQuillonMaxLength(maxlen)
		width = rb655_CalculateQuillonWidth(width)
	end

	if length <= 0 then rb655_SaberClean(eid, bladeNum) return end

	if underwater then
		local ed = EffectData()
		ed:SetOrigin(pos)
		ed:SetNormal(dir)
		ed:SetRadius(length)
		for _ = 1, passes do util.Effect("rb655_saber_underwater", ed) end
	end

	local inner_color = color_white
	if black_inner then inner_color = color_black_inner end

	local bladeS = 1
	if quillon then
		bladeS = 0.25
	end

	local glowEnd = pos + dir * (length * 1.01)
	local glowWidth = width * 1.6
	render.SetMaterial(HardLaser)
	for _ = 1, passes do
		render.DrawBeam(pos, glowEnd, glowWidth, bladeS, 0.01, color)
	end

	render.SetMaterial(HardLaserInner)
	render.DrawBeam(pos, pos + dir * length, width * 1, bladeS, 0.01, inner_color)

	if not quillon and dlight_cvar:GetBool() then
		local SaberLight = DynamicLight(eid + 1000 * bladeNum)
		if SaberLight then
			SaberLight.Pos = pos + dir * (length / 2)
			SaberLight.r = color.r
			SaberLight.g = color.g
			SaberLight.b = color.b
			SaberLight.Brightness = 0.6
			SaberLight.Size = 176 * (length / maxlen)
			SaberLight.Decay = 0
			SaberLight.DieTime = CurTime() + 0.1
		end
	end

	if quillon then
		length = length * 0.93
	end

	local prevB = pos
	local prevT = pos + dir * length

	local perEnt = gOldBladePositions[eid]
	if not perEnt then perEnt = {} gOldBladePositions[eid] = perEnt end
	local hist = perEnt[bladeNum]
	if not hist then hist = {} perEnt[bladeNum] = hist end

	local frame = FrameNumber()
	if hist.frame ~= frame then
		if hist.frame ~= frame - 1 then
			for i = #hist, 1, -1 do hist[i] = nil end
			hist.cur = nil
		end
		local spare
		if hist.cur then
			table.insert(hist, 1, hist.cur)
			spare = hist[gTrailLength + 1]
			hist[gTrailLength + 1] = nil
		end
		hist.cur = spare or {}
		hist.frame = frame
	end
	local cur = hist.cur
	cur.pos = pos
	cur.dir = dir
	cur.len = length

	if not hist[1] then return end

	trailColorVec:SetUnpacked(color.r / 255, color.g / 255, color.b / 255)
	trailInnerVec:SetUnpacked(inner_color.r / 255, inner_color.g / 255, inner_color.b / 255)

	for id, prevpos in ipairs(hist) do
		local posB = prevpos.pos
		local posT = posB + prevpos.dir * prevpos.len

		if id == gTrailLength then
			HardLaserTrailEnd:SetVector("$color", trailColorVec)
			render.SetMaterial(HardLaserTrailEnd)
		else
			HardLaserTrail:SetVector("$color", trailColorVec)
			render.SetMaterial(HardLaserTrail)
		end
		for _ = 1, passes do render.DrawQuad(posB, prevB, prevT, posT) end

		if id == gTrailLength then
			HardLaserTrailEndInner:SetVector("$color", trailInnerVec)
			render.SetMaterial(HardLaserTrailEndInner)
		else
			HardLaserTrailInner:SetVector("$color", trailInnerVec)
			render.SetMaterial(HardLaserTrailInner)
		end
		for _ = 1, passes do render.DrawQuad(posB, prevB, prevT, posT) end

		prevB = posB
		prevT = posT
	end
end

function rb655_SaberClean(eid, bladeNum)
	if not bladeNum then gOldBladePositions[eid] = nil return end
	if gOldBladePositions[eid] then
		gOldBladePositions[eid][bladeNum] = nil
	end
end

function rb655_CalculateQuillonMaxLength(maxLength)
	return maxLength / 6
end

function rb655_CalculateQuillonWidth(width)
	return width * 0.8
end

function rb655_CalculateQuillonLength(length, maxLength)
	local qlen = rb655_CalculateQuillonMaxLength(length)
	local maxLen = rb655_CalculateQuillonMaxLength(maxLength)
	return math.Clamp(maxLen - (maxLength - length), 0, qlen)
end

-- --------------------------------------------------------- Effects --------------------------------------------------------- --

do
	local EFFECT = {}

	function EFFECT:Init(data)
		local pos = data:GetOrigin()
		local emitter = ParticleEmitter(pos)

		if not emitter then return end

		local particle = emitter:Add("effects/rb655_health_over_bg", pos + Vector(math.random(-16, 16), math.random(-16, 16), math.random(0, 72)))
		if particle then
			particle:SetLifeTime(0)
			particle:SetDieTime(2)

			particle:SetGravity(Vector(0, 0, 100))
			particle:SetVelocity(Vector(0, 0, 0))

			particle:SetStartSize(math.random(4, 6))
			particle:SetEndSize(math.random(0, 1))

			particle:SetStartAlpha(math.random(200, 255))
			particle:SetEndAlpha(0)

			particle:SetColor(255, 0, 0)
		end

		emitter:Finish()
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "rb655_force_heal")
end

do
	local EFFECT = {}

	local function GetRandomPositionInBox(mins, maxs, ang)
		return ang:Up() * math.random(mins.z, maxs.z) + ang:Right() * math.random(mins.y, maxs.y) + ang:Forward() * math.random(mins.x, maxs.x)
	end

	local function GenerateLightingSegs(from, to, deviations, segs)
		local start = from
		if isentity(start) then start = from:GetPos() end
		local endpos = to:GetPos()

		endpos = endpos + GetRandomPositionInBox(to:OBBMins(), to:OBBMaxs(), to:GetAngles())

		local right = (start - endpos):Angle():Right()
		local up = (start - endpos):Angle():Up()
		local fwd = (start - endpos):Angle():Forward()
		local step = (1 / segs) * start:Distance(endpos)

		local lastpos = start
		local segments = {}
		for i = 1, segs do
			local a = lastpos - fwd * step
			table.insert(segments, {lastpos, a})
			lastpos = a
		end

		for k, v in ipairs(segments) do
			if k == 1 or k == #segments then goto skip end

			segments[k][1] = segments[k][1] + right * math.random(-deviations, deviations) + up * math.random(-deviations, deviations)
			segments[k - 1][2] = segments[k][1]
			::skip::
		end

		for k, v in ipairs(segments) do
			if k == 1 or k == #segments then goto skip end

			if math.random(0, 100) > 75 then
				local dir = AngleRand():Forward()
				table.insert(segments, {segments[k][1], segments[k][1] + dir * (step * math.Rand(0.2, 0.6))})
			end
			::skip::
		end

		return segments
	end

	local lightning_mat = Material("cable/blue_elec")

	local segments = {}
	local tiem = .2
	local LIGHTNING_HOOK = "rb655_force_lightning_draw"

	local function DrawLightning(bDrawingDepth, bDrawingSkybox)
		if bDrawingDepth or bDrawingSkybox then return end

		local now = CurTime()
		for i = #segments, 1, -1 do
			local t = segments[i]
			if t.time < now then
				table.remove(segments, i)
			else
				render.SetMaterial(t.mat)
				local fade = (t.time - now) / tiem
				for _, seg in ipairs(t.segs) do
					render.DrawBeam(seg[1], seg[2], seg.w * fade, 0, seg.tex, color_white)
				end
			end
		end

		if #segments == 0 then hook.Remove("PostDrawTranslucentRenderables", LIGHTNING_HOOK) end
	end

	function EFFECT:Init(data)
		local pos = data:GetOrigin()
		local ent = data:GetEntity()

		if not IsValid(ent) then return end

		if #segments == 0 then hook.Add("PostDrawTranslucentRenderables", LIGHTNING_HOOK, DrawLightning) end

		local endpos = ent:GetPos()
		local segs = GenerateLightingSegs(pos, ent, math.random(10, 20), pos:Distance(endpos) / 48)
		local w = math.random(20, 50)
		local total = math.max(pos:Distance(endpos), 1)

		for _, seg in ipairs(segs) do
			seg.w = math.max(total - seg[1]:Distance(endpos), 20) / total * w
			seg.tex = seg[1]:Distance(seg[2]) / 25
		end

		table.insert(segments, {
			segs = segs,
			mat = lightning_mat,
			time = CurTime() + tiem,
		})
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "rb655_force_lighting")
end

do
	local EFFECT = {}

	function EFFECT:Init(data)
		local pos = data:GetOrigin()
		local emitter = ParticleEmitter(pos)

		if not emitter then return end

		local particle = emitter:Add("effects/rb655_splash_warpring1", pos)
		if particle then
			particle:SetLifeTime(0)
			particle:SetDieTime(0.5)

			particle:SetGravity(Vector(0, 0, 0))
			particle:SetVelocity(Vector(0, 0, 0))

			particle:SetStartSize(100)
			particle:SetEndSize(0)

			particle:SetStartAlpha(0)
			particle:SetEndAlpha(200)

			particle:SetColor(255, 255, 255)
		end

		emitter:Finish()
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "rb655_force_repulse_in")
end

do
	local EFFECT = {}

	function EFFECT:Init(data)
		local pos = data:GetOrigin()
		local rad = data:GetRadius()
		local emitter = ParticleEmitter(pos)

		if not emitter then return end

		local particle = emitter:Add("effects/rb655_conc_warp", pos)
		if particle then
			particle:SetLifeTime(0)
			particle:SetDieTime(0.25 * 5)

			particle:SetGravity(Vector(0, 0, 0))
			particle:SetVelocity(Vector(0, 0, 0))

			particle:SetStartSize(0)
			particle:SetEndSize(rad * 2)

			particle:SetStartAlpha(math.random(128, 200))
			particle:SetEndAlpha(0)

			particle:SetColor(255, 255, 255)
		end

		local particle2 = emitter:Add("effects/rb655_splash_warpring1", pos)
		if particle2 then
			particle2:SetLifeTime(0)
			particle2:SetDieTime(0.25 * 5)

			particle2:SetGravity(Vector(0, 0, 0))
			particle2:SetVelocity(Vector(0, 0, 0))

			particle2:SetStartSize(0)
			particle2:SetEndSize(rad * 2)

			particle2:SetStartAlpha(math.random(128, 200))
			particle2:SetEndAlpha(0)

			particle2:SetColor(255, 255, 255)
		end

		emitter:Finish()
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "rb655_force_repulse_out")
end

do
	local EFFECT = {}

	function EFFECT:Init(data)
		local pos = data:GetOrigin()
		local dir = data:GetNormal()
		local len = data:GetRadius()
		local emitter = ParticleEmitter(pos)

		local number_lol = 4

		if not emitter then return end

		for i = 0, len / number_lol do
			local pos2 = pos + dir * (len - i * number_lol)
			local particle = emitter:Add("effects/bubble", pos2 + Vector(math.random(-number_lol / 2, number_lol / 2), math.random(-number_lol / 2, number_lol / 2), math.random(-number_lol / 2, number_lol / 2)))
			if particle then
				particle:SetLifeTime(0)
				particle:SetDieTime(0.3)

				particle:SetGravity(Vector(0, 0, math.random(32, 128)))
				particle:SetVelocity(Vector(math.random(-8, 8), math.random(-8, 8), math.random(-8, 8)))

				particle:SetStartSize(math.random(1, 4))
				particle:SetEndSize(math.random(1, 4))

				particle:SetStartAlpha(math.random(100, 200))
				particle:SetEndAlpha(0)

				particle:SetColor(255, 255, 255)
				particle:SetAngleVelocity(Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180)))
			end
		end

		emitter:Finish()
	end

	function EFFECT:Think()
		return false
	end

	function EFFECT:Render()
	end

	effects.Register(EFFECT, "rb655_saber_underwater")
end

