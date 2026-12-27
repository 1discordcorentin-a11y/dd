-- oink.industries
-- lua source: lua/voice_studio/cl_gif.lua
--------------------------------------------------------------------------------
-- Voice Studio: GIF pictures for the Icon Studio (1.22.0)
-- Garry's Mod can't load a GIF (Material() reads png and jpg only), so Voice Studio cuts a GIF into frames itself: it
-- reads the GIF (LZW), draws every frame the way a web browser does (see-through colour, "disposal" of the frame
-- before), shrinks the frames and puts them side by side in one PNG, a "frame sheet" that Material() can load and that
-- is drawn one frame at a time with surface.DrawTexturedRectUV. The work runs in small slices (a coroutine, a few ms a
-- frame), so the game never stalls; the caller decides when it may run (never right after joining). A GIF is a link
-- anyone with the Icon Studio may pick, so its work has limits: size, frames and a total budget.
--------------------------------------------------------------------------------
local VS = VoiceStudio
VS.Gif = VS.Gif or {}
local G = VS.Gif

local band, bor, bxor, bnot, lshift, rshift = bit.band, bit.bor, bit.bxor, bit.bnot, bit.lshift, bit.rshift
local byte, char, sub, rep, concat = string.byte, string.char, string.sub, string.rep, table.concat
local floor, ceil, min, max, sqrt = math.floor, math.ceil, math.min, math.max, math.sqrt
local unpack = unpack or table.unpack

G.MAX_FRAMES = 60    -- longer GIFs keep every 2nd, 3rd ... frame (their time is added to the frames kept)
G.MAX_SIDE = 96      -- a frame's longer side in the sheet, in pixels (icons above heads are about 90 px at most)
G.MAX_PIXELS = 1024  -- a GIF or a frame of it wider or taller than this is refused (frames are drawn at full size)
G.MAX_ALL_FRAMES = 1000 -- a GIF with more frames is refused: every frame is drawn, the ones not kept too
G.MAX_WORK = 150000000  -- the pixels one GIF may cost in all (LZW output + a share of the pixels cleared, saved, restored), a second
                        -- or two of Lua: a GIF that needs more is refused instead of being cut for minutes. Drawing
                        -- isn't counted again: a frame never draws more than its LZW output (1.22.0: counting it twice
                        -- refused ordinary 800 px video GIFs that take under a second)
G.PAD = 1            -- the border around each frame in the sheet (copies of its own edge pixels), so filtering, mipmaps
                     -- and the power-of-two resize never pull in the frame next to it

-- Is this a GIF? (its first bytes, not its link)
function G.IsGif(data)
    if type(data) ~= "string" then return false end
    local h = sub(data, 1, 6)
    return h == "GIF89a" or h == "GIF87a"
end

local function Clock() return (SysTime or os.clock)() end

-- Gives the rest of the frame back to the game once this slice used its time (only inside a job's coroutine)
local function Pause(job)
    if job and Clock() > job.deadline then coroutine.yield() end
end

-- Takes n pixels of work from the job's budget (G.MAX_WORK): a GIF that needs more is refused
local function Spend(job, n)
    if not job then return end
    job.work = job.work - n
    if job.work < 0 then error("a GIF too big to cut", 0) end
end

local function U16(s, i)
    local a, b = byte(s, i, i + 1)
    return (a or 0) + (b or 0) * 256
end

-- A colour table: index (from 0) -> 0xRRGGBB
local function ReadTable(s, pos, n)
    local t = {}
    for i = 0, n - 1 do
        local r, g, b = byte(s, pos + i * 3, pos + i * 3 + 2)
        t[i] = (r or 0) * 65536 + (g or 0) * 256 + (b or 0)
    end
    return t
end

-- The data sub-blocks starting at pos, joined; returns them and the position after the end block
local function SubBlocks(s, pos, job)
    local parts, k = {}, 0
    while true do
        local len = byte(s, pos)
        if not len then return concat(parts), #s + 1 end
        pos = pos + 1
        if len == 0 then break end
        k = k + 1
        parts[k] = sub(s, pos, pos + len - 1)
        pos = pos + len
        if band(k, 1023) == 0 then Pause(job) end -- (a file of tiny blocks is a long walk)
    end
    return concat(parts), pos
end

local function SkipBlocks(s, pos, job)
    local k = 0
    while true do
        local len = byte(s, pos)
        if not len then return #s + 1 end
        pos = pos + 1 + len
        if len == 0 then return pos end
        k = k + 1
        if band(k, 1023) == 0 then Pause(job) end
    end
end

-- How many frames the GIF has (a quick walk over its blocks, nothing decoded); it stops once there are too many
local function CountFrames(s, pos, job)
    local n, k = 0, 0
    while pos <= #s and n <= G.MAX_ALL_FRAMES do
        local b = byte(s, pos)
        if b == 0x21 then
            pos = SkipBlocks(s, pos + 2, job)
        elseif b == 0x2C then
            local packed = byte(s, pos + 9) or 0
            pos = pos + 10
            if band(packed, 0x80) ~= 0 then pos = pos + 3 * lshift(1, band(packed, 7) + 1) end
            pos = SkipBlocks(s, pos + 1, job)
            n = n + 1
        else
            break -- 0x3B (the end) or a broken file
        end
        k = k + 1
        if band(k, 1023) == 0 then Pause(job) end
    end
    return n
end

-- LZW: the frame's colour indices into out[1..], at most count; returns how many came out, and how many of those it
-- already took from the job's budget
local function Lzw(data, minSize, count, out, job)
    if minSize < 2 or minSize > 8 then return 0, 0 end
    local clear = lshift(1, minSize)
    local eoi = clear + 1
    local size = minSize + 1
    local mask = lshift(1, size) - 1
    local nextCode = clear + 2
    local prefix, suffix, stack = {}, {}, {}
    local old, n = -1, 0
    local acc, bits, pos, len = 0, 0, 1, #data
    local codes, spent, nextPause = 0, 0, 8192
    while n < count do
        while bits < size do
            if pos > len then return n, spent end
            acc = bor(acc, lshift(byte(data, pos), bits))
            pos = pos + 1
            bits = bits + 8
        end
        local code = band(acc, mask)
        acc = rshift(acc, size)
        bits = bits - size
        if code == clear then
            size = minSize + 1
            mask = lshift(1, size) - 1
            nextCode = clear + 2
            old = -1
        elseif code == eoi then
            break
        elseif old == -1 then
            if code > clear then return n, spent end -- a broken file: the first code after a clear is a colour
            n = n + 1
            out[n] = code
            old = code
        else
            local known = code < nextCode
            if not known and code ~= nextCode then return n, spent end -- broken
            local c = known and code or old
            local sp = 0
            while c > eoi do -- a table entry: walk back to its first colour
                sp = sp + 1
                stack[sp] = suffix[c]
                c = prefix[c]
            end
            local firstIdx = c
            sp = sp + 1
            stack[sp] = c
            for k = sp, 1, -1 do
                if n >= count then break end
                n = n + 1
                out[n] = stack[k]
            end
            if not known and n < count then
                n = n + 1
                out[n] = firstIdx
            end
            if nextCode < 4096 then
                prefix[nextCode] = old
                suffix[nextCode] = firstIdx
                nextCode = nextCode + 1
                if nextCode > mask and size < 12 then
                    size = size + 1
                    mask = lshift(1, size) - 1
                end
            end
            old = code
        end
        -- a pause on the work done so far: one code can give thousands of pixels, so waiting for n to be an exact
        -- multiple of 4096 could miss a whole frame; codes count too (clear codes give no pixels at all)
        codes = codes + 1
        if n + codes >= nextPause then
            Spend(job, n - spent)
            spent = n
            Pause(job)
            nextPause = n + codes + 8192
        end
    end
    return n, spent
end

-- The order rows come in: an interlaced GIF sends rows 0, 8, 16 ..., then 4, 12 ..., then 2, 6 ..., then 1, 3 ...
local function RowOrder(h, interlaced)
    local rows = {}
    if not interlaced then
        for r = 0, h - 1 do rows[r + 1] = r end
        return rows
    end
    local k = 0
    for _, pass in ipairs({ { 0, 8 }, { 4, 8 }, { 2, 4 }, { 1, 2 } }) do
        for r = pass[1], h - 1, pass[2] do
            k = k + 1
            rows[k] = r
        end
    end
    return rows
end

-- Draws a frame's pixels onto the canvas (W x H, -1 = see-through, else 0xRRGGBB), only the part that is on it. It
-- takes nothing from the budget: it draws at most the n pixels Lzw gave, which are counted already
local function DrawFrame(canvas, W, H, rect, out, n, ct, trans, interlaced, job)
    local left, top, w, h = rect[1], rect[2], rect[3], rect[4]
    local rows = RowOrder(h, interlaced)
    local wIn = min(w, W - left) -- (how much of a row lands on the canvas)
    for r = 1, h do
        local k = (r - 1) * w -- (the row's place in the decoded pixels)
        if k >= n then return end
        local y = top + rows[r]
        if y < H and wIn > 0 then
            local base = y * W + left + 1
            local last = min(wIn, n - k)
            for x = 0, last - 1 do
                local idx = out[k + x + 1]
                if idx ~= trans then
                    local col = ct[idx]
                    if col then canvas[base + x] = col end
                end
            end
        end
        Pause(job)
    end
end

-- A frame's rectangle of the canvas (only the part on it), a row at a time: "clear" makes it see-through, "save"
-- returns its pixels, "restore" puts saved pixels back
local function ForRect(canvas, W, H, rect, job, mode, saved)
    local left, top = rect[1], rect[2]
    local right = min(W, left + rect[3]) - 1
    local per = max(0, right - left + 1)
    -- (1.22.0) a pixel cleared or put back costs about a quarter of an LZW pixel (decoded and drawn; GMod's LuaJIT: 1.5
    -- against 7.2 ns) and is charged so: a GIF of "restore to background" frames that cuts in under a second isn't
    -- refused as too much work. A saved pixel is charged in full (its table can be 8 MB a frame).
    local cost = (mode == "save") and per or ceil(per / 4)
    if mode == "save" then saved = {} end
    local k = 0
    for y = top, min(H, top + rect[4]) - 1 do
        local base = y * W + 1
        if mode == "clear" then
            for i = base + left, base + right do canvas[i] = -1 end
        elseif mode == "save" then
            for i = base + left, base + right do
                k = k + 1
                saved[k] = canvas[i]
            end
        else
            for i = base + left, base + right do
                k = k + 1
                canvas[i] = saved[k]
            end
        end
        Spend(job, cost)
        Pause(job)
    end
    return saved
end

-- See-through pixels keep alpha 0 but take the colour of the pixels next to them that show (4 rounds, each one pixel
-- further out), and the frame's average colour past that: filtering and mipmaps mix a see-through pixel's colour into
-- the edge next to it, and black there gave bright pictures a dark rim. px: RGBA numbers, 4 a pixel.
local function Bleed(px, fw, fh, job)
    local has, todo, tn = {}, {}, 0
    local sr, sg, sb, sn = 0, 0, 0, 0
    for i = 0, fw * fh - 1 do
        local o = i * 4
        if px[o + 4] > 0 then
            has[i] = true
            sr, sg, sb, sn = sr + px[o + 1], sg + px[o + 2], sb + px[o + 3], sn + 1
        else
            tn = tn + 1
            todo[tn] = i
        end
    end
    if tn == 0 or sn == 0 then return end -- (nothing see-through, or nothing that shows)
    for _ = 1, 4 do
        local took, left, kn, ln = {}, {}, 0, 0
        for t = 1, tn do
            local i = todo[t]
            local x = i % fw
            local y = (i - x) / fw
            local r, g, b, c = 0, 0, 0, 0
            for yy = max(0, y - 1), min(fh - 1, y + 1) do
                for j = yy * fw + max(0, x - 1), yy * fw + min(fw - 1, x + 1) do
                    if has[j] then
                        local o = j * 4
                        r, g, b, c = r + px[o + 1], g + px[o + 2], b + px[o + 3], c + 1
                    end
                end
            end
            if c > 0 then
                took[kn + 1], took[kn + 2] = i, floor(r / c + 0.5)
                took[kn + 3], took[kn + 4] = floor(g / c + 0.5), floor(b / c + 0.5)
                kn = kn + 4
            else
                ln = ln + 1
                left[ln] = i
            end
            if band(t, 1023) == 0 then Pause(job) end
        end
        for k = 1, kn, 4 do -- (only now, so each round reaches exactly one pixel further)
            local i = took[k]
            local o = i * 4
            px[o + 1], px[o + 2], px[o + 3] = took[k + 1], took[k + 2], took[k + 3]
            has[i] = true
        end
        todo, tn = left, ln
        if tn == 0 then return end
    end
    local r, g, b = floor(sr / sn + 0.5), floor(sg / sn + 0.5), floor(sb / sn + 0.5)
    for t = 1, tn do
        local o = todo[t] * 4
        px[o + 1], px[o + 2], px[o + 3] = r, g, b
    end
end

-- The frame shrunk to fw x fh as RGBA bytes (a string): every pixel is the mix of 4 samples, so edges stay smooth
local function Shrink(canvas, W, H, fw, fh, job)
    local bytes, nb = {}, 0
    local sx, sy = W / fw, H / fh
    for ty = 0, fh - 1 do
        local y1 = min(H - 1, floor((ty + 0.25) * sy)) * W + 1
        local y2 = min(H - 1, floor((ty + 0.75) * sy)) * W + 1
        for tx = 0, fw - 1 do
            local x1, x2 = min(W - 1, floor((tx + 0.25) * sx)), min(W - 1, floor((tx + 0.75) * sx))
            local r, g, b, a = 0, 0, 0, 0
            local c = canvas[y1 + x1]
            if c >= 0 then r, g, b, a = r + rshift(c, 16), g + band(rshift(c, 8), 255), b + band(c, 255), a + 1 end
            c = canvas[y1 + x2]
            if c >= 0 then r, g, b, a = r + rshift(c, 16), g + band(rshift(c, 8), 255), b + band(c, 255), a + 1 end
            c = canvas[y2 + x1]
            if c >= 0 then r, g, b, a = r + rshift(c, 16), g + band(rshift(c, 8), 255), b + band(c, 255), a + 1 end
            c = canvas[y2 + x2]
            if c >= 0 then r, g, b, a = r + rshift(c, 16), g + band(rshift(c, 8), 255), b + band(c, 255), a + 1 end
            if a > 0 then
                bytes[nb + 1], bytes[nb + 2], bytes[nb + 3] = floor(r / a + 0.5), floor(g / a + 0.5), floor(b / a + 0.5)
                bytes[nb + 4] = floor(a * 255 / 4 + 0.5)
            else
                bytes[nb + 1], bytes[nb + 2], bytes[nb + 3], bytes[nb + 4] = 0, 0, 0, 0
            end
            nb = nb + 4
        end
        Pause(job)
    end
    Bleed(bytes, fw, fh, job)
    local parts = {}
    for i = 1, nb, 4096 do parts[#parts + 1] = char(unpack(bytes, i, min(nb, i + 4095))) end
    return concat(parts)
end

-- PNG writing: a plain zlib stream ("stored" blocks, no packing: fast in Lua, and the files are small anyway)
local CRC = {}
for i = 0, 255 do
    local c = i
    for _ = 1, 8 do
        if band(c, 1) == 1 then c = bxor(0xEDB88320, rshift(c, 1)) else c = rshift(c, 1) end
    end
    CRC[i] = c
end
local function Crc(s, job)
    local c = -1
    for i = 1, #s do
        c = bxor(CRC[band(bxor(c, byte(s, i)), 255)], rshift(c, 8))
        if band(i, 65535) == 0 then Pause(job) end
    end
    return bnot(c)
end
local function Be32(n)
    return char(band(rshift(n, 24), 255), band(rshift(n, 16), 255), band(rshift(n, 8), 255), band(n, 255))
end
local function Adler(s, job)
    local a, b, n, i = 1, 0, #s, 1
    while i <= n do
        local j = min(i + 5551, n)
        for k = i, j do
            a = a + byte(s, k)
            b = b + a
        end
        a, b = a % 65521, b % 65521
        i = j + 1
        Pause(job)
    end
    return b * 65536 + a
end
local function Chunk(kind, data, job)
    return Be32(#data) .. kind .. data .. Be32(Crc(kind .. data, job))
end
-- A PNG (8-bit RGBA) from raw rows (each row: a filter byte 0, then w * 4 bytes)
function G.Png(w, h, raw, job)
    local z = { "\120\1" }
    local len, i = #raw, 1
    while i <= len do
        local j = min(i + 65534, len)
        local n = j - i + 1
        local nn = band(bnot(n), 65535)
        z[#z + 1] = char(j == len and 1 or 0, band(n, 255), rshift(n, 8), band(nn, 255), rshift(nn, 8))
        z[#z + 1] = sub(raw, i, j)
        i = j + 1
    end
    if len == 0 then z[#z + 1] = char(1, 0, 0, 255, 255) end
    z[#z + 1] = Be32(Adler(raw, job))
    local zs = concat(z)
    local parts = { "\137PNG\r\n\26\n", Chunk("IHDR", Be32(w) .. Be32(h) .. "\8\6\0\0\0", job) }
    local p = 1
    while p <= #zs do
        local q = min(p + 65535, #zs)
        parts[#parts + 1] = Chunk("IDAT", sub(zs, p, q), job)
        p = q + 1
    end
    parts[#parts + 1] = Chunk("IEND", "", job)
    return concat(parts)
end

-- The whole job: decode, keep up to MAX_FRAMES frames, build the sheet PNG
local function Run(job)
    local s = job.data
    if not G.IsGif(s) then error("not a GIF", 0) end
    local W, H = U16(s, 7), U16(s, 9)
    if W < 1 or H < 1 then error("a GIF without a size", 0) end
    if W > G.MAX_PIXELS or H > G.MAX_PIXELS then error("a GIF bigger than " .. G.MAX_PIXELS .. " px", 0) end
    local packed = byte(s, 11) or 0
    local pos, gct = 14, nil
    if band(packed, 0x80) ~= 0 then
        local n = lshift(1, band(packed, 7) + 1)
        gct = ReadTable(s, pos, n)
        pos = pos + 3 * n
    end
    local total = CountFrames(s, pos, job)
    if total < 1 then error("a GIF without frames", 0) end
    if total > G.MAX_ALL_FRAMES then error("a GIF with more than " .. G.MAX_ALL_FRAMES .. " frames", 0) end
    local every = max(1, ceil(total / job.maxFrames))
    local scale = min(1, job.maxSide / max(W, H))
    local fw, fh = max(1, floor(W * scale + 0.5)), max(1, floor(H * scale + 0.5))
    local canvas = {}
    for i = 1, W * H do
        canvas[i] = -1
        if band(i, 65535) == 0 then Pause(job) end
    end
    local frames, delays, out = {}, {}, {}
    local trans, delay, disposal = nil, 0, 0
    local prev, index, blocks = nil, 0, 0
    while pos <= #s do
        local b = byte(s, pos)
        blocks = blocks + 1
        if band(blocks, 1023) == 0 then Pause(job) end -- (thousands of empty blocks are a long walk too)
        if b == 0x21 then
            if byte(s, pos + 1) == 0xF9 then
                local p2 = byte(s, pos + 3) or 0
                disposal = band(rshift(p2, 2), 7)
                delay = U16(s, pos + 4)
                trans = band(p2, 1) == 1 and byte(s, pos + 6) or nil
            end
            pos = SkipBlocks(s, pos + 2, job)
        elseif b == 0x2C then
            local rect = { U16(s, pos + 1), U16(s, pos + 3), U16(s, pos + 5), U16(s, pos + 7) }
            -- a frame may be as big as a GIF may be, no bigger: its pixels are decoded even where they miss the canvas
            if rect[3] > G.MAX_PIXELS or rect[4] > G.MAX_PIXELS then
                error("a GIF frame bigger than " .. G.MAX_PIXELS .. " px", 0)
            end
            local p2 = byte(s, pos + 9) or 0
            pos = pos + 10
            local ct = gct
            if band(p2, 0x80) ~= 0 then
                local n = lshift(1, band(p2, 7) + 1)
                ct = ReadTable(s, pos, n)
                pos = pos + 3 * n
            end
            if not ct then error("a GIF frame without colours", 0) end
            local minSize = byte(s, pos) or 0
            local data
            data, pos = SubBlocks(s, pos + 1, job)
            -- the frame before goes away first, the way it asked to
            if prev then
                if prev.disposal == 2 then
                    ForRect(canvas, W, H, prev.rect, job, "clear")
                elseif prev.disposal == 3 and prev.saved then
                    ForRect(canvas, W, H, prev.rect, job, "restore", prev.saved)
                end
            end
            local saved = (disposal == 3) and ForRect(canvas, W, H, rect, job, "save") or nil
            local n, spent = Lzw(data, minSize, rect[3] * rect[4], out, job)
            Spend(job, n - spent)
            DrawFrame(canvas, W, H, rect, out, n, ct, trans, band(p2, 0x40) ~= 0, job)
            index = index + 1
            local ms = delay * 10
            if ms < 20 then ms = 100 end -- like browsers: "no wait" means a tenth of a second
            if (index - 1) % every == 0 then
                frames[#frames + 1] = Shrink(canvas, W, H, fw, fh, job)
                delays[#delays + 1] = ms
            else
                delays[#delays] = delays[#delays] + ms
            end
            prev = { disposal = disposal, rect = rect, saved = saved }
            trans, delay, disposal = nil, 0, 0
        else
            break -- 0x3B: the end (or a broken tail: the frames so far are kept)
        end
    end
    local count = #frames
    if count < 1 then error("a GIF without frames", 0) end
    local cols = ceil(sqrt(count))
    local rows = ceil(count / cols)
    -- each frame sits in a cell with a border of pad pixels around it: copies of the frame's own edge pixels. The empty
    -- cells after the last frame hold a copy of it, which FrameUV never points at (1.22.0: see-through black there
    -- gave the frames next to them a dark edge once mipmaps and the power-of-two resize mix neighbouring pixels)
    local pad = G.PAD
    local cw, chh, rowBytes = fw + 2 * pad, fh + 2 * pad, fw * 4
    local lines = {}
    for ry = 0, rows - 1 do
        for y = -pad, fh - 1 + pad do
            local at = min(fh - 1, max(0, y)) * rowBytes -- (the border repeats the first and the last row)
            local parts = { "\0" }
            for cx = 0, cols - 1 do
                local f = frames[ry * cols + cx + 1] or frames[count]
                parts[#parts + 1] = rep(sub(f, at + 1, at + 4), pad)
                parts[#parts + 1] = sub(f, at + 1, at + rowBytes)
                parts[#parts + 1] = rep(sub(f, at + rowBytes - 3, at + rowBytes), pad)
            end
            lines[#lines + 1] = concat(parts)
        end
        Pause(job)
    end
    frames = nil
    local sum = 0
    for _, d in ipairs(delays) do sum = sum + d end
    local sheetW, sheetH = cols * cw, rows * chh
    job.png = G.Png(sheetW, sheetH, concat(lines), job)
    job.width, job.height, job.fw, job.fh, job.cols, job.rows = W, H, fw, fh, cols, rows
    job.count, job.delays, job.length = count, delays, sum
    job.pad, job.sheetW, job.sheetH = pad, sheetW, sheetH
end

-- Starts cutting a GIF: G.Step(job, seconds) works on it a bit at a time; when it says true, either job.err is set or
-- job.png (the frame sheet), job.count, job.cols, job.rows, job.fw, job.fh, job.pad, job.sheetW, job.sheetH (the
-- sheet's size in pixels), job.delays (ms) and job.length are.
function G.Start(data, maxSide, maxFrames)
    local job = { data = data, maxSide = maxSide or G.MAX_SIDE, maxFrames = maxFrames or G.MAX_FRAMES, deadline = 0,
        work = G.MAX_WORK }
    job.co = coroutine.create(function() Run(job) end)
    return job
end

function G.Step(job, seconds)
    if job.done then return true end
    job.deadline = Clock() + (seconds or 0.002)
    local ok, err = coroutine.resume(job.co)
    if not ok then
        job.done, job.err = true, tostring(err)
    elseif coroutine.status(job.co) == "dead" then
        job.done = true
    end
    if job.done then job.data, job.co = nil, nil end -- the GIF's bytes are not needed any more
    return job.done
end

-- Which frame of a cut GIF shows at a time (ms from its start, looping)
function G.FrameAt(info, ms)
    local length = info.length or 0
    if length <= 0 or not info.delays then return 1 end
    ms = ms % length
    local acc = 0
    for i, d in ipairs(info.delays) do
        acc = acc + d
        if ms < acc then return i end
    end
    return #info.delays
end

-- Where frame f (from 1, as FrameAt gives it) is in the sheet: u0, v0, u1, v1 for surface.DrawTexturedRectUV. Sheets
-- without pad / sheetW / sheetH (cut before the border existed) have frames that touch: col / cols, row / rows.
function G.FrameUV(info, f)
    local cols, rows = max(1, tonumber(info.cols) or 1), max(1, tonumber(info.rows) or 1)
    f = max(0, floor((tonumber(f) or 1) - 1))
    local col, row = f % cols, floor(f / cols)
    local pad = tonumber(info.pad)
    if not pad then
        local u0, v0 = col / cols, row / rows
        return u0, v0, u0 + 1 / cols, v0 + 1 / rows
    end
    local fw, fh = tonumber(info.fw) or 1, tonumber(info.fh) or 1
    local sw = tonumber(info.sheetW) or cols * (fw + 2 * pad)
    local sh = tonumber(info.sheetH) or rows * (fh + 2 * pad)
    local x0, y0 = col * (fw + 2 * pad) + pad, row * (fh + 2 * pad) + pad
    return x0 / sw, y0 / sh, (x0 + fw) / sw, (y0 + fh) / sh
end

