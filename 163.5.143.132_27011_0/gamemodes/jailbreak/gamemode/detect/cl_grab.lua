-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/detect/cl_grab.lua
-- Screen grab, client side. Two halves: the player who is captured, and the admin who receives the picture.
-- The functions are copied when the file loads, before a script started later can replace them.
local Capture, CapturePixels, ReadPixel = render.Capture, render.CapturePixels, render.ReadPixel
local Compress, Char, Concat, Sub = util.Compress, string.char, table.concat, string.sub
local function Cfg() return JailBreak.DetectConfig end
local job, sending -- waiting for a frame / JPEG being sent
local shot         -- pixels being read and sent, strip by strip. No id yet: taken with the last "final", not asked yet

-- Player ------------------------------------------------------------------------------------------------------------
local function Fail(id, state)
    job, sending, shot = nil, nil, nil
    net.Start("JailBreak:GrabPart")
    net.WriteUInt(id, 16)
    net.WriteUInt(state, 2)
    net.SendToServer()
end

local function Send(id, piece, total, w, h, raw)
    net.Start("JailBreak:GrabPart")
    net.WriteUInt(id, 16)
    net.WriteUInt(0, 2)
    net.WriteUInt(piece, 10)
    net.WriteUInt(total, 10)
    net.WriteUInt(w, 12)
    net.WriteUInt(h, 12)
    net.WriteUInt(#raw, 16)
    net.WriteData(raw, #raw)
    net.SendToServer()
end

local function SendPiece(piece)
    local s = sending
    local size = Cfg().grabChunk
    Send(s.id, piece, math.ceil(#s.data / size), 0, 0, Sub(s.data, (piece - 1) * size + 1, piece * size))
    if piece * size >= #s.data then sending = nil end
end

-- A strip not read yet leaves as soon as it is
local function SendStrip(piece)
    local s = shot
    local raw = s.strips[piece]
    if not raw then s.want = piece return end
    s.want, s.strips[piece] = nil, nil
    if piece == s.total then shot = nil end
    Send(s.id, piece, s.total, s.w, s.h, Compress(raw))
end

local function Done(data)
    local id = job.id
    job = nil
    sending = { id = id, data = data }
    SendPiece(1)
end

local Shoot

-- Method 1 "final" and 3 "late": the picture itself, as JPEG
local function Picture()
    local data = Capture({ format = "jpeg", x = 0, y = 0, w = ScrW(), h = ScrH(), quality = job.quality })
    if not data or data == "" then
        -- refused while the Escape menu is open: wait for it to close
        if RealTime() > job.till then Fail(job.id, gui.IsGameUIVisible() and 1 or 2) end
        return
    end
    if #data > Cfg().grabMax then
        if job.quality <= 10 then return Fail(job.id, 3) end
        job.quality = math.max(10, job.quality - 20) -- next frame, lighter
        return
    end
    if job.lines > 0 then Shoot(job.lines) end -- same frame, sent afterwards
    Done(data)
end

-- Method 2 "pixels": other functions of the game. The frame is copied at once, then read point by point over the
-- next frames, so the game does not freeze. Each color is stored as the difference with the point on its left:
-- it compresses about twice better.
function Shoot(lines, id)
    local sw, sh = ScrW(), ScrH()
    local h = math.min(lines, sh)
    local w = math.min(math.floor(h * sw / sh), Cfg().grabWidth)
    cam.Start2D() -- the pixels are black outside a 2D context
    CapturePixels()
    cam.End2D()
    local rows = JailBreak:GrabRows(w)
    shot = { id = id, w = w, h = h, sw = sw, sh = sh, y = 0, rows = rows, total = math.ceil(h / rows), strips = {}, buf = {} }
end

local function Read()
    local s = shot
    local w, sw, stop = s.w, s.sw, SysTime() + Cfg().grabBudget
    while s.y < s.h and SysTime() < stop do
        local py, line, pr, pg, pb = math.floor((s.y + 0.5) * s.sh / s.h), {}, 0, 0, 0
        for x = 0, w - 1 do
            local r, g, b = ReadPixel(math.floor((x + 0.5) * sw / w), py)
            r, g, b = r or 0, g or 0, b or 0
            line[x + 1] = Char((r - pr) % 256, (g - pg) % 256, (b - pb) % 256)
            pr, pg, pb = r, g, b
        end
        s.buf[#s.buf + 1] = Concat(line)
        s.y = s.y + 1
        if #s.buf == s.rows or s.y == s.h then
            local piece = math.ceil(s.y / s.rows)
            s.strips[piece], s.buf = Concat(s.buf), {}
            if s.want == piece then SendStrip(piece) return end
        end
    end
end

local function Pixels()
    local id, lines = job.id, job.lines
    job = nil
    Shoot(lines, id)
    SendStrip(1)
end

local function Frame(where)
    if not job or job.where ~= where or RealTime() < job.from then return end
    local id = job.id
    if not ProtectedCall(job.method == 2 and Pixels or Picture) then Fail(id, 3) end
end
JailBreak.AddHook("PostRender", function()
    Frame("end")
    if not shot or shot.y >= shot.h then return end
    local id = shot.id
    if not ProtectedCall(Read) then
        if id then Fail(id, 3) else shot = nil end
    end
end, "Grab_End")
JailBreak.AddHook("PostDrawHUD", function() Frame("hud") end, "Grab_HUD")

net.Receive("JailBreak:Grab", function()
    local id, method, piece, lines = net.ReadUInt(16), net.ReadUInt(2), net.ReadUInt(10), net.ReadUInt(12)
    if piece > 0 then
        if sending and sending.id == id then SendPiece(piece)
        elseif shot and shot.id == id then SendStrip(piece) end
        return
    end
    if method == 0 then -- the pixels taken with the last "final"
        if shot and not shot.id then
            shot.id = id
            return SendStrip(1)
        end
        method = 2
    end
    -- 3 "late": some seconds later and at another moment of the frame, for a cheat that hides when the request comes
    local wait = method == 3 and math.Rand(2, 6) or 0
    job = { id = id, method = method, lines = lines, where = method == 3 and "hud" or "end", from = RealTime() + wait, till = RealTime() + wait + 12, quality = 60 }
end)

-- Admin ---------------------------------------------------------------------------------------------------------------
local got = {}   -- id -> pieces
local kept = {}  -- id -> last pictures, for "Enregistrer"

local function Want(id, piece)
    net.Start("JailBreak:GrabShow")
    net.WriteUInt(id, 16)
    net.WriteUInt(piece, 10)
    net.SendToServer()
end

function JailBreak:GrabFetch(id)
    got[id] = {}
    Want(id, 1)
end

net.Receive("JailBreak:GrabShow", function()
    local id, piece, total, w, h, size = net.ReadUInt(16), net.ReadUInt(10), net.ReadUInt(10), net.ReadUInt(12), net.ReadUInt(12), net.ReadUInt(16)
    if w > 0 then -- a strip of pixels, painted by the page at once
        local rows = JailBreak:GrabRows(w)
        local out = util.Decompress(net.ReadData(size), rows * w * 3)
        if not out then return end
        JailBreak:AdminMenuRun(util.TableToJSON({ kind = "grabstrip", data = { id = id, i = piece, n = total, w = w, h = h, rows = rows, img = (string.gsub(util.Base64Encode(out), "%s", "")) } }))
        if piece < total then Want(id, piece + 1) end
        return
    end
    local parts = got[id]
    if not parts then return end
    parts[piece] = net.ReadData(size)
    if piece < total then return Want(id, piece + 1) end
    got[id] = nil
    local raw = table.concat(parts)
    kept[#kept + 1] = { id = id, raw = raw }
    if #kept > 6 then table.remove(kept, 1) end
    JailBreak:AdminMenuRun(util.TableToJSON({ kind = "grabimg", data = { id = id, img = (string.gsub(util.Base64Encode(raw), "%s", "")) } }))
end)

-- jpeg: picture made by the page from the pixels, base64
function JailBreak:GrabSave(id, jpeg)
    local raw = jpeg and jpeg ~= "" and util.Base64Decode(jpeg) or nil
    for _, k in ipairs(kept) do if not raw and k.id == id then raw = k.raw end end
    if raw and string.sub(raw, 1, 3) == "\255\216\255" then
        file.CreateDir("jailbreak/captures")
        local name = "jailbreak/captures/" .. os.date("%Y-%m-%d_%H-%M-%S") .. "_" .. id .. ".jpg"
        file.Write(name, raw)
        return "Enregistrée chez toi : garrysmod/data/" .. name
    end
    return "Image plus en mémoire"
end

