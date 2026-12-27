-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/gif/cl_gif_decoder.lua

local byte, sub = string.byte, string.sub
local band, bor, lshift, rshift = bit.band, bit.bor, bit.lshift, bit.rshift

local function decodeIndices(data, minimum, pixels, step)
assert(minimum >= 2 and minimum <= 8, "Invalid GIF LZW code size")
local clear = 2 ^ minimum
local stop = clear + 1
local size, nextCode, previous = minimum + 1, clear + 2, nil
local prefixes, suffixes, stack, output = {}, {}, {}, {}
local offset, buffer, bits, count, cycles = 1, 0, 0, 0, 0
while true do
while bits < size do
local value = byte(data, offset)
assert(value, "Truncated GIF LZW stream")
buffer = bor(buffer, lshift(value, bits))
offset, bits = offset + 1, bits + 8
end
local code = band(buffer, 2 ^ size - 1)
buffer, bits = rshift(buffer, size), bits - size
if code == stop then break end

cycles = cycles + 1
if cycles % 256 == 0 then step() end
if code == clear then
size, nextCode, previous = minimum + 1, clear + 2, nil
else
local special = code == nextCode
assert(code < clear or (previous and code <= nextCode), "Invalid GIF LZW code")
local cursor, top = special and previous or code, 0
while cursor >= clear do
local suffix = suffixes[cursor]
assert(suffix and prefixes[cursor] < cursor, "Invalid GIF LZW dictionary")
top = top + 1
stack[top], cursor = suffix, prefixes[cursor]
if top % 256 == 0 then step() end
end
assert(count + top + (special and 2 or 1) <= pixels, "GIF LZW stream exceeds frame")
count = count + 1
output[count] = cursor
for i = top, 1, -1 do
count = count + 1
output[count] = stack[i]
if i % 256 == 0 then step() end
end
if special then
count = count + 1
output[count] = cursor
end
if previous and nextCode < 4096 then
prefixes[nextCode], suffixes[nextCode] = previous, cursor
nextCode = nextCode + 1
if nextCode == 2 ^ size and size < 12 then size = size + 1 end
end
previous = code
end
end
assert(count == pixels, "GIF LZW stream does not fill frame")
return output
end

local firstRows, rowSteps = {0, 4, 2, 1}, {8, 8, 4, 2}
local transparent = "\0\0\0\0"

return function(data, frame, step)
assert(type(data) == "string" and #data <= 1024 * 1024, "GIF exceeds input limit")
local offset = 1
local function read(size)
assert(offset + size - 1 <= #data, "Truncated GIF block")
local value = sub(data, offset, offset + size - 1)
offset = offset + size
return value
end
local function octet() return byte(read(1)) end
local function word()
local low, high = byte(read(2), 1, 2)
return low + high * 256
end
local function blocks()
local parts = {}
while true do
local size = octet()
if size == 0 then return table.concat(parts) end
parts[#parts + 1] = read(size)
if #parts % 64 == 0 then step() end
end
end
local function palette(flags)
if band(flags, 128) == 0 then return end
local colors = {}
for i = 0, 2 ^ (band(flags, 7) + 1) - 1 do colors[i] = read(3) .. "\255" end
return colors
end

local signature = read(6)
assert(signature == "GIF87a" or signature == "GIF89a", "Invalid GIF signature")
local width, height = word(), word()
assert(width > 0 and height > 0 and width <= 256 and height <= 256, "GIF dimensions exceed limit")
local flags, backgroundIndex = octet(), octet()
octet()
local global = palette(flags)
local background = global and global[backgroundIndex] or transparent
local screen, count, loop = {}, 0, nil
local delay, disposal, alpha = 0.1, 0, nil
while true do
local marker = octet()
if marker == 0x3b then
assert(count > 0, "GIF contains no frames")
return {width = width, height = height, count = count, loop = loop}
elseif marker == 0x21 then
local extension = octet()
if extension == 0xf9 then
assert(octet() == 4, "Invalid GIF control size")
local control, hundredths, index = octet(), word(), octet()
assert(octet() == 0, "Invalid GIF control terminator")
alpha = band(control, 1) ~= 0 and index or nil
disposal = band(rshift(control, 2), 7)
delay = hundredths == 0 and 0.1 or math.max(0.02, hundredths / 100)
else
local content = blocks()
if extension == 0xff and (#content >= 14)
and (sub(content, 1, 11) == "NETSCAPE2.0" or sub(content, 1, 11) == "ANIMEXTS1.0")
and byte(content, 12) == 1 then
local low, high = byte(content, 13, 14)
loop = low + high * 256
elseif extension == 0x01 then
delay, disposal, alpha = 0.1, 0, nil
end
end
else
assert(marker == 0x2c, "Unknown GIF block")
count = count + 1
assert(count <= 120 and count * width * height <= 524288, "GIF frame budget exceeded")
local x, y, w, h = word(), word(), word(), word()
assert(w > 0 and h > 0 and x + w <= width and y + h <= height, "Invalid GIF frame rectangle")
local imageFlags = octet()
local colors = palette(imageFlags) or global
assert(colors and (not alpha or colors[alpha]), "Invalid GIF palette")
local minimum = octet()
local indices = decodeIndices(blocks(), minimum, w * h, step)
if count == 1 then
local fill = alpha and transparent or background
for index = 1, width * height do
screen[index] = fill
if index % 1024 == 0 then step() end
end
end

local restore = disposal == 3 and {} or nil
local source = 0
local function drawRow(row)
local start = (y + row) * width + x
for col = 1, w do
source = source + 1
local index = indices[source]
if index ~= alpha then
local pos = start + col
if restore then restore[pos] = screen[pos] end
screen[pos] = assert(colors[index], "GIF pixel outside palette")
end
end
step()
end
if band(imageFlags, 64) ~= 0 then
for pass = 1, 4 do
for row = firstRows[pass], h - 1, rowSteps[pass] do drawRow(row) end
end
else
for row = 0, h - 1 do drawRow(row) end
end
frame(width, height, screen, delay)
if restore then
local updated = 0
for pos, pixel in pairs(restore) do
screen[pos] = pixel
updated = updated + 1
if updated % 1024 == 0 then step() end
end
elseif disposal == 2 then
local fill = alpha and transparent or background
for row = 0, h - 1 do
local start = (y + row) * width + x
for col = 1, w do screen[start + col] = fill end
step()
end
end
delay, disposal, alpha = 0.1, 0, nil
end
step()
end
end

