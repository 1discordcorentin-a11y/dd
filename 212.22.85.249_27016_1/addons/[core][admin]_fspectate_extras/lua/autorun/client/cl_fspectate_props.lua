-- oink.industries
-- lua source: addons/[core][admin]_fspectate_extras/lua/autorun/client/cl_fspectate_props.lua
---@param ent Entity
---@return number # [1; -1]
local function getFovToXhair(ent)
	return EyeAngles():Forward():Dot((ent:LocalToWorld(ent:OBBCenter()) - EyePos()):GetNormalized())
end

local POINT_SIZE = 12

local CHUNK_SIZE = 1024

local FILTER_CLASS = {
	["beam"] = true,
	["gmod_hands"] = true,
	["physgun_beam"] = true,
	["spawnpoint_public"] = true,
	["manipulate_bone"] = true,
	["env_spritetrail"] = true,
	["_firesmoke"] = true,
	["viewmodel"] = true,
	["base_entity"] = true,
	["class C_BaseFlex"] = true,
	["class C_Sun"] = true,
	["class C_PlayerResource"] = true,
	["class C_GMODGameRulesProxy"] = true,
	["class C_WaterLODControl"] = true,
}

---@param ent Entity
---@return boolean
local function shouldInclude(ent)
	if FILTER_CLASS[ent:GetClass()] then
		return false
	end

	if ent:CreatedByMap() then
		return false
	end

	if ent:IsPlayer() then
		return false
	end

	--if ent:GetClass():StartsWith("class ") then
	--	return false
	--end

	if ent:IsWeapon() and IsValid(ent:GetOwner()) then
		return false
	end

	return true
end

---@return { Ents: Entity[], Center: Vector, ClassList: string[] }[]
local function getGroupedProps()
	---@type { [integer]: { [integer]: { Ents: Entity[], Center: Vector, ClassList: string[] } } }
	local chunks = {}

	for _, ent in ents.Iterator() do
		if shouldInclude(ent) then
			local fov = getFovToXhair(ent)

			if fov > 0 then
				local center = ent:LocalToWorld(ent:OBBCenter())

				local chunkX = math.floor(center.x / CHUNK_SIZE) * CHUNK_SIZE
				local chunkY = math.floor(center.y / CHUNK_SIZE) * CHUNK_SIZE

				if not chunks[chunkX] then
					chunks[chunkX] = {}
				end

				local chunk = chunks[chunkX][chunkY]

				if not chunk then
					chunk = {
						Ents = { ent },
						Center = center,
						ClassList = { ent:GetClass() },
					}

					chunks[chunkX][chunkY] = chunk
				else
					do
						local hasClass = false

						for _, class in ipairs(chunk.ClassList) do
							if class == ent:GetClass() then
								hasClass = true
								break
							end
						end

						if not hasClass then
							table.insert(chunk.ClassList, ent:GetClass())
						end
					end

					table.insert(chunk.Ents, ent)

					chunk.Center = (chunk.Center + center) / 2
				end
			end
		end
	end

	local props = {}

	for _, chunksY in pairs(chunks) do
		table.Add(props, chunksY)
	end

	return props
end

---@param group { Ents: Entity[], Center: Vector }
---@param color Color
local function drawGroup(group, color)
	local scrPos = group.Center:ToScreen()

	surface.SetDrawColor(255, 255, 0)
	surface.DrawRect(scrPos.x - POINT_SIZE / 2, scrPos.y - POINT_SIZE / 2, POINT_SIZE, POINT_SIZE)

	local _, th = draw.WordBox(
		2,
		scrPos.x - POINT_SIZE / 2,
		scrPos.y - POINT_SIZE / 2,
		string.format("*ents #%d*", #group.Ents),
		"UiBold",
		Color(20, 20, 20, 150),
		Color(240, 240, 255, 255),
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM
	)

	for i, class in ipairs(group.ClassList) do
		draw.WordBox(
			2,
			scrPos.x - POINT_SIZE / 2,
			scrPos.y - POINT_SIZE / 2 - i * th,
			class,
			"UiBold",
			Color(20, 20, 20, 150),
			Color(240, 240, 255, 255),
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM
		)
	end
end

---@param ent Entity
---@param color Color
local function drawEnt(ent, color)
	local pos = ent:LocalToWorld(ent:OBBCenter())
	local scrPos = pos:ToScreen()

	surface.SetDrawColor(color)
	surface.DrawRect(scrPos.x - POINT_SIZE / 2, scrPos.y - POINT_SIZE / 2, POINT_SIZE, POINT_SIZE)

	local bw, bh = draw.WordBox(
		2,
		scrPos.x - POINT_SIZE / 2,
		scrPos.y - POINT_SIZE / 2,
		ent:GetClass(),
		"UiBold",
		Color(20, 20, 20, 150),
		Color(240, 240, 255, 255),
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM
	)

	if IsValid(ent:CPPIGetOwner()) then
		draw.WordBox(
			2,
			scrPos.x - POINT_SIZE / 2,
			scrPos.y - POINT_SIZE / 2 - bh,
			tostring(ent:CPPIGetOwner()),
			"UiBold",
			Color(20, 20, 20, 150),
			Color(240, 240, 255, 255),
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM
		)
	end
end

local propEspEnabled = false

hook.Add("PlayerButtonDown", "FSpectate_Extras", function(_, button)
	if not IsFirstTimePredicted() then
		return
	end

	if not timer.Exists("FSpectatePosUpdate") then
		return
	end

	if button == KEY_F then
		propEspEnabled = not propEspEnabled
	end
end)

hook.Add("HUDPaint", "FSpectate_Extras", function()
	if not timer.Exists("FSpectatePosUpdate") then
		return
	end

	local scrHalfH = math.floor(ScrH() / 2)

	draw.WordBox(
		2,
		10,
		scrHalfH + 100,
		"F: Toggle entities ESP",
		"UiBold",
		Color(20, 20, 20, 150),
		Color(240, 240, 255, 255)
	)

	if not propEspEnabled then
		return
	end

	local groups = getGroupedProps()

	for _, group in ipairs(groups) do
		local close = #group.Ents == 1 or EyePos():Distance(group.Center) < CHUNK_SIZE

		if close then
			for _, ent in ipairs(group.Ents) do
				drawEnt(ent, Color(255, 255, 0))
			end
		else
			drawGroup(group, Color(255, 0, 0))
		end
	end
end)

hook.Add("PreDrawTranslucentRenderables", "FSpectate_FixEyePos", function()
	EyePos()
	EyeAngles()
end)

