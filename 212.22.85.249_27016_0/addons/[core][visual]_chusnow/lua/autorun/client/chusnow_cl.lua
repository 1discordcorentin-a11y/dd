-- oink.industries
-- lua source: addons/[core][visual]_chusnow/lua/autorun/client/chusnow_cl.lua
---@class ChuSnow
ChuSnow = ChuSnow or {}

ChuSnow.chusnow_snowflakes = CreateClientConVar("chusnow_snowflakes", "1", true)
ChuSnow.chusnow_cheap = CreateClientConVar("chusnow_cheap", "0", true)

---@type { [string]?: string|{ [1]: string, [2]: string } }
local ORIGINAL_TO_REPLACED = ({
	["gm_cloudbuild"] = {
		["gm_construct/grass_13"] = "nature/snowfloor003a",
		["maps/gm_cloudbuild/gm_construct/grass_13_wvt_patch"] = "nature/snowfloor003a",
		["BUILDING_TEMPLATE/ROOF_TEMPLATE001A"] = "nature/snowwall001a",
		["METAL/METALCOMBINE002"] = "nature/snowwall004a",
		["gm_construct/grass-sand_13"] = { "nature/snowfloor002a", "nature/snowfloor001a" },
		["CONCRETE/CONCRETEFLOOR023A"] = "concrete/concwsnow01",
		["GM_CONSTRUCT/CONSTRUCT_CONCRETE_FLOOR"] = "concrete/concwsnow01",
		["nature/blendrocksgrass005a"] = { "nature/snowwall002a", "nature/snowfloor002a" },
	},
	["gm_cloudru"] = {
		["gm_construct/grass_13"] = "nature/snowfloor003a",
		["maps/gm_cloudru/gm_construct/grass_13_wvt_patch"] = "nature/snowfloor003a",
		["BUILDING_TEMPLATE/ROOF_TEMPLATE001A"] = "nature/snowwall001a",
		["METAL/METALCOMBINE002"] = "nature/snowwall004a",
		["gm_construct/grass-sand_13"] = { "nature/snowfloor002a", "nature/snowfloor001a" },
		["CONCRETE/CONCRETEFLOOR023A"] = "concrete/concwsnow01",
		["GM_CONSTRUCT/CONSTRUCT_CONCRETE_FLOOR"] = "concrete/concwsnow01",
		["nature/blendrocksgrass005a"] = { "nature/snowwall002a", "nature/snowfloor002a" },
	},
})[game.GetMap()]

if not ORIGINAL_TO_REPLACED then
	return
end

---@type { [string]?: "snow"|"ice" }
ChuSnow.snowTextures = {
	["nature/snowfloor001a"] = "snow",
	["nature/snowfloor002a"] = "snow",
	["nature/snowfloor003a"] = "snow",
	["nature/snowwall001a"] = "ice",
	["nature/snowwall002a"] = "ice",
	["nature/snowwall003a"] = "ice",
	["nature/snowwall004a"] = "ice",

	["ground/snow01"] = "snow",
	--["concrete/concwsnow01"] = true,
}

---@type { [string]?: string|{ [1]: string, [2]: string } }
ChuSnow.originals = ChuSnow.originals or {}

---@param type "snow"|"ice"
---@return string
function ChuSnow:getSnowFootstepSound(type)
	return ("player/footsteps/snow%d.wav"):format(math.random(1, 6))

	--if type == "snow" then
	--	return ("player/footsteps/snow%d.wav"):format(math.random(1, 6))
	--elseif type == "ice" then
	--	return ("player/footsteps/ice%d.wav"):format(math.random(1, 3))
	--else
	--	error("unreachable")
	--end
end

function ChuSnow:replaceTextures()
	for replaceFrom, replaceTo in pairs(ORIGINAL_TO_REPLACED) do
		local replaceFromMaterial = Material(replaceFrom)

		if replaceFromMaterial:IsError() then
			print("Replace material", replaceFrom, " is invalid")
		else
			local isBlend = type(replaceTo) == "table"

			if isBlend then
				self.originals[replaceFrom] = self.originals[replaceFrom]
					or {
						replaceFromMaterial:GetTexture("$basetexture"):GetName(),
						replaceFromMaterial:GetTexture("$basetexture2"):GetName(),
					}

				replaceFromMaterial:SetTexture("$basetexture", replaceTo[1])
				replaceFromMaterial:SetTexture("$basetexture2", replaceTo[2])
			else
				self.originals[replaceFrom] = self.originals[replaceFrom]
					or replaceFromMaterial:GetTexture("$basetexture"):GetName()

				replaceFromMaterial:SetTexture("$basetexture", replaceTo)
			end
		end
	end
end

function ChuSnow:restoreTextures()
	for replaceFrom, replaceTo in pairs(ORIGINAL_TO_REPLACED) do
		local isBlend = type(replaceTo) == "table"
		local original = self.originals[replaceFrom]

		if original then
			local mat = Material(replaceFrom)

			if isBlend then
				mat:SetTexture("$basetexture", original[1])
				mat:SetTexture("$basetexture2", original[2])
			else
				mat:SetTexture("$basetexture", original)
			end
		end
	end
end

---@param from? Vector
---@param dir? Vector
---@return boolean
function ChuSnow:canSeeSky(from, dir)
	from = from or EyePos()
	dir = dir or EyeAngles():Forward()

	if not util.IsSkyboxVisibleFromPoint(from) then
		return false
	end

	if LocalPlayer():GetEyeTraceNoCursor().HitSky then
		return true
	end

	local tr = util.TraceLine({
		start = from,
		endpos = from + Vector(0, 0, 50000),
		filter = LocalPlayer(),
		mask = MASK_OPAQUE,
	})

	if tr.HitSky then
		return true
	end

	tr = util.TraceLine({
		start = from,
		endpos = from + (dir * 50000),
		filter = LocalPlayer(),
		mask = MASK_OPAQUE,
	})

	if tr.Fraction < 0.004 then
		return false -- hitting wall
	end

	local startPos = from + (tr.Normal * 400)

	return util.TraceLine({
		start = startPos,
		endpos = startPos + Vector(0, 0, 50000),
		filter = LocalPlayer(),
		mask = MASK_OPAQUE,
	}).HitSky
end

---@type CLuaEmitter?
ChuSnow.emitter = ChuSnow.emitter or nil

if IsValid(ChuSnow.emitter) then
	ChuSnow.emitter:Finish()
	ChuSnow.emitter = nil
end

function ChuSnow:thinkSnowflakes()
	local startTime = SysTime()

	local from = EyePos()
	local ang = EyeAngles()
	local dir = ang:Forward()

	if not self:canSeeSky(from, dir) then
		return
	end

	if not IsValid(self.emitter) then
		self.emitter = ParticleEmitter(vector_origin, true)
		self.emitter:SetNearClip(500, 1000)
	end

	local cheap = ChuSnow.chusnow_cheap:GetBool()
	local initPos = from + Vector(0, 0, 200) + (dir * 500)

	for i = 1, 500 do
		if SysTime() - startTime > 0.05 then
			if cvars.Bool("developer") then
				print("performance warning, not creating snowflakes anymore! created: ", i)
			end

			break
		end

		local offset = VectorRand(-1000, 1000)

		offset.z = 200 + offset.z % 400

		local part = self.emitter:Add("sprites/light_glow02_add", initPos + offset)

		if part then
			--part:SetLighting(not cheap)
			part:SetCollide(not cheap)

			part:SetDieTime(cheap and 5 or 10)

			part:SetStartAlpha(255)
			part:SetEndAlpha(100)

			part:SetStartSize(3 + math.random() * 10)
			part:SetEndSize(1)

			part:SetAirResistance(math.random(1, 50))
			part:SetGravity(Vector(0, 200, -200))
			part:SetVelocity(Vector(-200 + math.random() * 400, 100 + math.random() * 200, -200) * 2)
			part:SetVelocityScale(not cheap)
			part:SetAngles(-ang)
			part:SetAngleVelocity(AngleRand())

			if not cheap then
				part:SetCollideCallback(function(part_)
					part_:SetLifeTime(math.max(part_:GetLifeTime(), part_:GetDieTime() - 2.5))
				end)
			end
		end
	end
end

local TRACE_DIR = Vector(0, 0, -100)

hook.Add("PlayerFootstep", "ChuSnow_OverrideFootsteps", function(ply, pos, _, _, volume, _)
	if ChuSnow.chusnow_cheap:GetBool() and ply ~= LocalPlayer() then
		return
	end

	local tr = util.QuickTrace(pos, TRACE_DIR, ply)

	if not tr.Hit then
		return
	end

	local texture = ORIGINAL_TO_REPLACED[tr.HitTexture]

	if not texture then
		return
	end

	local surface = ChuSnow.snowTextures[texture]

	if not surface then
		return
	end

	EmitSound(ChuSnow:getSnowFootstepSound(surface), pos, ply:EntIndex(), CHAN_AUTO, volume)

	return true
end)

timer.Create("ChuSnow_ThinkSnowflakes", 1, 0, function()
	if not ChuSnow.chusnow_snowflakes:GetBool() then
		if IsValid(ChuSnow.emitter) then
			ChuSnow.emitter:Finish()
			ChuSnow.emitter = nil
		end

		return
	end

	local lp = LocalPlayer()

	if not IsValid(lp) then
		return
	end

	if ChuSnow.chusnow_cheap:GetBool() or lp:GetVelocity():LengthSqr() < 150000 then
		timer.Adjust("ChuSnow_ThinkSnowflakes", 1)
	else
		timer.Adjust("ChuSnow_ThinkSnowflakes", 0.25)
	end

	ChuSnow:thinkSnowflakes()
end)

hook.Add("Shutdown", "ChuSnow_Restore", function()
	ChuSnow:restoreTextures()
end)

local function init()
	ChuSnow:restoreTextures()
	ChuSnow:replaceTextures()
end

if GAMEMODE then
	init()
else
	hook.Add("InitPostEntity", "ChuSnow_Init", init)
end

