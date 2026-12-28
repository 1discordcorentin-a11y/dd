-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/waves/client/cl_height.lua
local Waves = Aeris.Waves

local STEEPNESS = 1.15
local ITERATIONS = 3
local WAVES = Waves.Config.Swell

local sin, cos, exp, abs = math.sin, math.cos, math.exp, math.abs

Waves.Amplitude, Waves.ShoreAmplitude, Waves.Storm = 0, 0, 0

local function smoothstep(low, high, value)
	local fraction = math.Clamp((value - low) / (high - low), 0, 1)

	return fraction * fraction * (3 - 2 * fraction)
end

local function shoreHeight(x, y, distance, time, amplitude)
	local wobble = sin(x * 0.0021 + y * 0.0013) + sin(y * 0.0037 - x * 0.0017) * 0.6
	local phase = distance * 0.0125 + time * 1.047198 + wobble * 1.3
	local envelope = smoothstep(-40, 190, distance) * (1 - smoothstep(420, 1300, distance))
		* (0.72 + 0.28 * sin(x * 0.0043 - y * 0.0031))
	local crest = 0.5 + 0.5 * cos(phase + 0.55 * sin(phase))
	local swash = (0.5 + 0.5 * sin(phase + 0.6)) * exp(-abs(distance) * 0.012) * 0.55
	local lift = 0.31 * (1 - smoothstep(150, 700, distance))

	return amplitude * ((crest * crest * crest - 0.31 + lift) * envelope + swash)
end

function Waves.GetHeight(x, y)
	local field = Waves.Field
	if not field or x < field.x or y < field.y or x > field.maxX or y > field.maxY then return 0 end

	local time = Waves.GetTime()
	local distance = field.DistanceAt(x, y)
	local amplitude = Waves.Amplitude * Waves.GetOpenness(field, x, y, distance)
	local px, py, height = x, y, 0
	for _ = 1, ITERATIONS do
		local offsetX, offsetY = 0, 0
		height = 0
		for i = 1, #WAVES do
			local wave = WAVES[i]
			local phase = wave[3] * (wave[1] * px + wave[2] * py) - wave[5] * time
			local size = wave[4] * amplitude
			local shift = size * cos(phase) * STEEPNESS
			height = height + size * sin(phase)
			offsetX, offsetY = offsetX + wave[1] * shift, offsetY + wave[2] * shift
		end
		px, py = x - offsetX, y - offsetY
	end

	return height + shoreHeight(px, py, distance, time, Waves.ShoreAmplitude * field.CalmAt(x, y))
end

local GRID = 48
local GRID_OFFSET, GRID_STRIDE = 1024, 4096
local grid, gridFrame = {}, 0

local function gridHeight(ix, iy)
	local key = (ix + GRID_OFFSET) * GRID_STRIDE + iy + GRID_OFFSET
	local height = grid[key]
	if not height then
		height = Waves.GetHeight(ix * GRID, iy * GRID)
		grid[key] = height
	end

	return height
end

function Waves.GetPlane(x, y, z)
	if Waves.IsRunning ~= true or abs(z - Waves.Field.level) > 1 then return 0, 0, 0 end

	if gridFrame ~= FrameNumber() then grid, gridFrame = {}, FrameNumber() end

	local gx, gy = x / GRID, y / GRID
	local ix, iy = math.floor(gx), math.floor(gy)
	local fx, fy = gx - ix, gy - iy
	local a, b, c, d = gridHeight(ix, iy), gridHeight(ix + 1, iy), gridHeight(ix, iy + 1), gridHeight(ix + 1, iy + 1)
	local low, high = a + (b - a) * fx, c + (d - c) * fx

	return low + (high - low) * fy, ((b - a) * (1 - fy) + (d - c) * fy) / GRID, (high - low) / GRID
end

