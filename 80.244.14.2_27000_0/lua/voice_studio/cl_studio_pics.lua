-- oink.industries
-- lua source: lua/voice_studio/cl_studio_pics.lua
--------------------------------------------------------------------------------
-- Voice Studio: the Icon Studio's pictures (1.22.0)
-- A picture part holds a link. Every player's game downloads it the first time an icon needs it, one link at a time,
-- never in the first 15 s after joining (the game is busy loading then), and keeps it in data/voice_studio/icons/:
--  png / jpg (at most 512 px and 1 MB): custom_<crc>.png / .jpg, the same files as the 1.21 custom icons;
--  GIF (at most 4 MB): cut into frames by cl_gif.lua, a few ms a frame, into gif_<crc>.png + gif_<crc>.json; a GIF
--  that can't be cut leaves gif_<crc>_bad.txt (the reason), so it isn't downloaded and cut again for a day.
-- What a download really is comes from its first bytes, not from its link: a WEBP (Garry's Mod has no WEBP reader) or
-- an error page is refused with the reason, which the Icon Studio shows.
--------------------------------------------------------------------------------
local VS = VoiceStudio
VS.StudioPics = VS.StudioPics or {}
local PI = VS.StudioPics

PI.DIR = "voice_studio/icons"
PI.PICTURE_BYTES, PI.PICTURE_PIXELS, PI.GIF_BYTES = 1048576, 512, 4194304
PI.List = PI.List or {}   -- [url] = entry (kept over a Lua refresh)
PI.Queue = PI.Queue or {} -- entries waiting for their download

-- An entry: { url, crc, state = nil | "loading" | "cutting" | "ready" | "failed", mat, w, h, count, cols, rows, fw, fh,
-- pad, sheetW, sheetH, delays, length, why, code, tries, retryAt, final } (a GIF frame's place: VS.Gif.FrameUV(entry, f))
local function Entry(url)
    local e = PI.List[url]
    if not e then
        e = { url = url, crc = util.CRC(url) }
        PI.List[url] = e
    end
    return e
end

local function Failed(e, why, final, code)
    e.state, e.why, e.code = "failed", why, code
    e.tries = final and 2 or (e.tries or 0) + 1
    e.final = final == true or e.tries >= 2
    e.retryAt = RealTime() + 60 -- (one more try a minute later, for a link that was down)
end

-- One picture loaded from the disk per frame at most (Material() reads and decodes on the main thread; the 1.21 loader
-- in cl_hud.lua counts in the same VS.CustomLoadFrame)
local function LoadNow()
    if VS.CustomLoadFrame == FrameNumber() then return false end
    VS.CustomLoadFrame = FrameNumber()
    return true
end

local function Mat(path)
    local m = Material("../data/" .. path, "smooth mips")
    if not m or m:IsError() then return nil end
    return m
end

local function UseGif(e, info, m)
    e.mat, e.count, e.cols, e.rows = m, info.count, info.cols, info.rows
    e.fw, e.fh, e.w, e.h, e.delays, e.length = info.fw, info.fh, info.width, info.height, info.delays, info.length
    e.pad, e.sheetW, e.sheetH = info.pad, info.sheetW, info.sheetH -- (each frame's border; none in older sheets)
    e.state = "ready"
end

-- A GIF this game can't cut (or can't show once cut): the reason goes into gif_<crc>_bad.txt, which PI.Get reads for a
-- day instead of downloading and cutting it again every map. (1.22.0: a .txt, because file.Write only writes names
-- ending in txt, json, png, jpg and a few more: a ".bad" file was never written)
local function BadGif(e, why)
    file.CreateDir(PI.DIR)
    file.Write(PI.DIR .. "/gif_" .. e.crc .. "_bad.txt", why)
    Failed(e, why, true)
end

-- The kind of a download from its first bytes
function PI.Kind(body)
    if not isstring(body) or #body < 12 then return nil end
    if string.sub(body, 1, 8) == "\137PNG\r\n\26\n" then return "png" end
    if string.sub(body, 1, 3) == "\255\216\255" then return "jpg" end
    if string.sub(body, 1, 4) == "GIF8" then return "gif" end
    if string.sub(body, 1, 4) == "RIFF" and string.sub(body, 9, 12) == "WEBP" then return "webp" end
    return nil
end

-- A download: checked, kept on the disk, made a material (a GIF starts being cut)
local function Downloaded(e, body)
    local kind = PI.Kind(body)
    if kind == "webp" then return Failed(e, "a WEBP picture: Garry's Mod can't show WEBP (use a png, jpg or gif link)", true) end
    if not kind then return Failed(e, "no picture (a web page or another file)", true) end
    if kind == "gif" then
        if #body > PI.GIF_BYTES then return Failed(e, "a GIF bigger than 4 MB", true) end
        e.job, e.state = VS.Gif.Start(body), "cutting"
        return
    end
    if #body > PI.PICTURE_BYTES then return Failed(e, "a picture bigger than 1 MB", true) end
    local w, h = VS.PictureSize(body)
    if not w then return Failed(e, "a broken picture", true) end
    if w > PI.PICTURE_PIXELS or h > PI.PICTURE_PIXELS then return Failed(e, "a picture bigger than 512 x 512 px", true) end
    file.CreateDir(PI.DIR)
    local path = PI.DIR .. "/custom_" .. e.crc .. "." .. kind
    file.Write(path, body)
    VS.CustomLoadFrame = FrameNumber()
    local m = Mat(path)
    if not m then return Failed(e, "a picture the game can't read", true) end
    e.mat, e.w, e.h, e.state = m, w, h, "ready"
end

-- One download at a time, every 0.2 s (like the 1.21 custom icons): a stuck one is given up after 30 s
timer.Create("VoiceStudio_StudioPics", 0.2, 0, function()
    if (PI.BusyUntil or 0) > RealTime() then return end
    local e = table.remove(PI.Queue, 1)
    while e and (PI.List[e.url] ~= e or e.state ~= "loading") do e = table.remove(PI.Queue, 1) end
    if not e then return end
    PI.BusyUntil, PI.BusyEntry = RealTime() + 30, e
    http.Fetch(e.url, function(body, _, _, code)
        if PI.BusyEntry == e then PI.BusyUntil, PI.BusyEntry = nil, nil end
        if code and (code < 200 or code > 299) then return Failed(e, "the link answered with error " .. code, false, code) end
        Downloaded(e, body)
    end, function()
        if PI.BusyEntry == e then PI.BusyUntil, PI.BusyEntry = nil, nil end
        Failed(e, "no answer from the link", false)
    end)
end)

-- Cutting GIFs: one at a time, 3 ms a frame, never in the first 15 s after joining
hook.Add("Think", "VoiceStudio_StudioGifs", function()
    if (VS.CustomIconsFrom or 0) > RealTime() then return end
    for _, e in pairs(PI.List) do
        if e.state == "cutting" and e.job then
            if VS.Gif.Step(e.job, 0.003) then
                local job = e.job
                e.job = nil
                if job.err then return BadGif(e, "a GIF that can't be read (" .. job.err .. ")") end
                file.CreateDir(PI.DIR)
                local path = PI.DIR .. "/gif_" .. e.crc .. ".png"
                file.Write(path, job.png)
                local info = { count = job.count, cols = job.cols, rows = job.rows, fw = job.fw, fh = job.fh, width = job.width,
                    height = job.height, delays = job.delays, length = job.length, pad = job.pad, sheetW = job.sheetW,
                    sheetH = job.sheetH }
                file.Write(PI.DIR .. "/gif_" .. e.crc .. ".json", util.TableToJSON(info))
                VS.CustomLoadFrame = FrameNumber()
                local m = Mat(path)
                if not m then return BadGif(e, "a GIF the game can't read") end
                UseGif(e, info, m)
            end
            return -- (one GIF a frame)
        end
    end
end)

-- The picture behind a link, for drawing: the entry (its .mat is there once the picture is), or nil for no link. The
-- first call starts loading it: from the disk (a picture this game already has), else from the link.
function PI.Get(url)
    if not isstring(url) or url == "" then return nil end
    local e = Entry(url)
    if e.mat or e.state == "loading" or e.state == "cutting" then return e end
    if e.state == "failed" then
        if e.final or RealTime() < (e.retryAt or 0) then return e end
        e.state = nil -- one more try
    end
    if (VS.CustomIconsFrom or 0) > RealTime() then return e end -- (just joined: later)
    if not LoadNow() then return e end
    -- a GIF this game couldn't cut less than a day ago: refused again with its reason, nothing downloaded or cut
    -- (an older one is deleted and gets one more try)
    local bad = PI.DIR .. "/gif_" .. e.crc .. "_bad.txt"
    if file.Exists(bad, "DATA") then
        local age = os.time() - ((file.Time and file.Time(bad, "DATA")) or 0)
        if age >= 0 and age < 86400 then
            local why = file.Read(bad, "DATA")
            Failed(e, (isstring(why) and why ~= "") and why or "a GIF that can't be read", true)
            return e
        end
        file.Delete(bad)
    end
    -- on the disk already?
    local jsonPath = PI.DIR .. "/gif_" .. e.crc .. ".json"
    if file.Exists(jsonPath, "DATA") and file.Exists(PI.DIR .. "/gif_" .. e.crc .. ".png", "DATA") then
        local info = util.JSONToTable(file.Read(jsonPath, "DATA") or "")
        local m = istable(info) and tonumber(info.count) and Mat(PI.DIR .. "/gif_" .. e.crc .. ".png")
        if m then
            UseGif(e, info, m)
            return e
        end
    end
    for _, ext in ipairs({ "png", "jpg" }) do
        local path = PI.DIR .. "/custom_" .. e.crc .. "." .. ext
        if file.Exists(path, "DATA") then
            local m = Mat(path)
            if m then
                e.mat, e.state = m, "ready"
                local rw, rh = m:GetInt("$realwidth") or 0, m:GetInt("$realheight") or 0
                e.w, e.h = (rw > 0) and rw or m:Width(), (rh > 0) and rh or m:Height()
                return e
            end
        end
    end
    e.state = "loading"
    PI.Queue[#PI.Queue + 1] = e
    return e
end

-- The picture's shape as a stencil mask ("One color"): a copy of its material that leaves out see-through pixels
function PI.Mask(e)
    if e.mask ~= nil or not e.mat then return e.mask or nil end
    local tex = e.mat:GetTexture("$basetexture")
    if not tex then
        e.mask = false
        return nil
    end
    local m = CreateMaterial("VoiceStudio_Mask_" .. e.crc, "UnlitGeneric", { ["$alphatest"] = 1, ["$alphatestreference"] = 0.5, ["$vertexcolor"] = 1 })
    m:SetTexture("$basetexture", tex)
    e.mask = m
    return m
end

