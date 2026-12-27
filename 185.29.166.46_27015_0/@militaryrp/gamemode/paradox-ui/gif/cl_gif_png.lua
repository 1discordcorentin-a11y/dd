-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/gif/cl_gif_png.lua

local char, byte = string.char, string.byte
local band, bxor, rshift = bit.band, bit.bxor, bit.rshift

local function big(value)
return char(band(rshift(value, 24), 255), band(rshift(value, 16), 255),
band(rshift(value, 8), 255), band(value, 255))
end

local function little(value)
return char(band(value, 255), band(rshift(value, 8), 255))
end

local crcTable = {}
for value = 0, 255 do
local crc = value
for _ = 1, 8 do
crc = band(crc, 1) == 1 and bxor(rshift(crc, 1), 0xedb88320) or rshift(crc, 1)
end
crcTable[value] = crc
end

local function chunk(name, data, step)
local bytes, crc = name .. data, -1
for i = 1, #bytes do
crc = bxor(rshift(crc, 8), crcTable[band(bxor(crc, byte(bytes, i)), 255)])
if i % 2048 == 0 then step() end
end
return big(#data) .. bytes .. big(bxor(crc, -1))
end

local function store(data, step)
local blocks = {"\120\1"}
local s1, s2 = 1, 0
for i = 1, #data do
s1 = s1 + byte(data, i)
s2 = s2 + s1
if i % 2048 == 0 then
s1, s2 = s1 % 65521, s2 % 65521
step()
end
end
for first = 1, #data, 65535 do
local body = data:sub(first, first + 65534)
local last = first + #body > #data
blocks[#blocks + 1] = (last and "\1" or "\0") .. little(#body) .. little(65535 - #body) .. body
end
blocks[#blocks + 1] = big((s2 % 65521) * 65536 + s1 % 65521)
return table.concat(blocks)
end

return function(width, height, pixels, step)
local rows = {}
for row = 1, height do
local first = (row - 1) * width + 1
rows[row] = "\0" .. table.concat(pixels, "", first, first + width - 1)
step()
end
return "\137PNG\r\n\26\n"
.. chunk("IHDR", big(width) .. big(height) .. "\8\6\0\0\0", step)
.. chunk("IDAT", store(table.concat(rows), step), step)
.. chunk("IEND", "", step)
end

