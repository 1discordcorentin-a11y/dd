-- oink.industries
-- lua source: lua/voice_studio/sh_studio.lua
--------------------------------------------------------------------------------
-- Voice Studio (shared): the Icon Studio's rules (1.22.0)
-- An icon made in the Icon Studio (!voiceconfig -> ICON STUDIO, admins only) is a recipe: up to 24 parts (8 up to
-- 1.23.x; a frame, a shape, sound lines, a picture ...) drawn in layers, the first part in front. Its id is "c1", "c2", ... like the
-- custom icons of 1.21 (which become one-picture icons, so players keep their picks). Every icon is checked here, on
-- the server before it is kept and in every player's game before it is drawn, so a broken or hand-made icon (an icon
-- code, an import, an old settings file) can never break anyone's game: unknown fields are dropped, numbers clamped.
--------------------------------------------------------------------------------
local VS = VoiceStudio
VS.Studio = VS.Studio or {}
local ST = VS.Studio

ST.MAX_ICONS = VS.MAX_CUSTOM_ICONS or 24 -- icons of your own
ST.MAX_PARTS = 24                         -- parts in one icon (1.24.0, the owner: "8 parts for a nice creative work is not
                                          -- enough": a whole whisper, normal and shout version in one icon)
ST.MAX_PART_NAME = 24                     -- (1.24.0) letters in a part's own name
ST.MAX_PACKED = 62000                     -- every icon together, packed, must fit one net message (64 KB)
ST.MAX_PICTURES = 24                      -- links kept under "Your pictures"
ST.CODE_PREFIX = "VS1:"                   -- an icon code: "VS1:" + base64(JSON), for Copy code / Paste code

-- The part types, in the "+ Add a part" order, and each type's styles (the first one is the default)
ST.TYPES = { "frame", "shape", "avatar", "picture", "lines", "bars", "wave", "letters", "typing" }
ST.KINDS = {
    frame = { "bubble", "chat", "badge", "pill", "square", "hex", "diamond", "shield", "cloud", "burst" },
    shape = { "speaker", "classic", "pixel", "mic", "megaphone", "headphones", "radio", "note", "heart", "star" },
    lines = { "arcs", "straight", "pixel", "dots", "both", "rings", "rays" },
    bars = { "four", "six", "bounce" },
    wave = { "smooth", "zigzag", "pulse" },
    typing = { "dots", "keyboard", "pencil" },
    picture = { "png", "gif" },
}
-- What a part does with the voice (or while typing): "light" is the ready icons' brighter edge, "glows" adds a halo
ST.REACTS = { "none", "light", "glows", "grows", "shakes", "bounces", "wobbles", "pulses", "spins", "fades" }
ST.WHEN = { "always", "whisper", "normal", "shout" } -- (1.24.0 "normal": only at normal voice, so each mode can have its own look)
ST.FOR = { talk = true, type = true, both = true } -- "both": a 1.21 custom icon made for talking and typing
ST.DEFAULT_COLOR = { frame = "#38BDF8", shape = "#FFFFFF", avatar = "#38BDF8", picture = "#FFFFFF", lines = "#FFFFFF",
    bars = "#FFFFFF", wave = "#FFFFFF", letters = "#F472B6", typing = "#FFFFFF" }
ST.DEFAULT_INSIDE = "#10131A"
-- Parts that keep their own colours (the colour panel can't change them)
ST.OWN_COLORS = { ["shape:classic"] = true, ["typing:pencil"] = true }

local function Set(list)
    local s = {}
    for _, v in ipairs(list) do s[v] = true end
    return s
end
ST.TYPE_SET, ST.REACT_SET, ST.WHEN_SET = Set(ST.TYPES), Set(ST.REACTS), Set(ST.WHEN)
ST.KIND_SET = {}
for t, l in pairs(ST.KINDS) do ST.KIND_SET[t] = Set(l) end

local function Num(v, lo, hi, def)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge then return def end
    return math.min(hi, math.max(lo, v))
end
local function Hex(v, def)
    if type(v) == "string" and #v == 7 and string.match(v, "^#%x%x%x%x%x%x$") then return string.upper(v) end
    return def
end

-- An icon's name: 1 - 32 letters. Returns it cleaned, or nil and why not.
function ST.CleanName(name)
    name = tostring(name or "")
    if #name > 256 then return nil, "a name of at most 32 letters" end -- (the length before string.Trim: see CleanIconFields)
    name = string.Trim((string.gsub(name, "%c", ""))) -- (the brackets: gsub's count must not reach Trim)
    if name == "" then return nil, "a name" end
    local letters = utf8.len(name)
    if not letters or letters > 32 then return nil, "a name of at most 32 letters" end
    return name
end

-- (1.24.0) A part's own name, shown in the Icon Studio's list instead of "Frame 2": its first MAX_PART_NAME letters,
-- without control characters and spaces at the ends; nil when empty or not text. (Cut, never refused: a part keeps
-- what fits.)
function ST.CleanPartName(name)
    if type(name) ~= "string" then return nil end
    local s, k = string.sub((string.gsub(name, "%c", "")), 1, 4 * ST.MAX_PART_NAME), 0
    for at in string.gmatch(s, "()[%z\1-\127\194-\244][\128-\191]*") do
        k = k + 1
        if k > ST.MAX_PART_NAME then
            s = string.sub(s, 1, at - 1)
            break
        end
    end
    if not utf8.len(s) then s = string.gsub(s, "[\128-\255]", "") end -- not UTF-8: the plain letters only
    s = string.Trim(s) -- (at most 96 bytes here: string.Trim is slow on long runs of spaces)
    return (s ~= "") and s or nil
end

-- A picture link as it may be kept (the same rules as the 1.21 custom icons, plus no WEBP: Garry's Mod has no WEBP
-- reader at all). Returns it, or nil and why not.
function ST.CleanUrl(url)
    local ok, clean = VS.CleanIconFields("x", url, "talk") -- (a stand-in name: only the link is checked here)
    if not ok then return nil, clean end
    local path = string.lower(string.match(clean, "^[^?#]*") or clean)
    if string.match(path, "%.webp$") then
        return nil, "a png, jpg or gif link (Garry's Mod can't show WEBP pictures; on Giphy, change .webp to .gif)"
    end
    return clean
end

-- A part as it may be kept: every field checked, unknown fields dropped. nil when it isn't a part at all, or a picture
-- without a good link (then also why).
function ST.CleanPart(q)
    if type(q) ~= "table" or not ST.TYPE_SET[q.type] then return nil end
    local t = q.type
    local p = { type = t }
    local kinds = ST.KINDS[t]
    if kinds then p.kind = ST.KIND_SET[t][q.kind] and q.kind or kinds[1] end
    p.on = q.on ~= false
    p.color = Hex(q.color, ST.DEFAULT_COLOR[t])
    p.color2 = Hex(q.color2, ST.DEFAULT_INSIDE)
    p.size = Num(q.size, 0.4, 1.5, 1)
    p.sx, p.sy = Num(q.sx, 0.3, 2.5, 1), Num(q.sy, 0.3, 2.5, 1)
    p.x, p.y = Num(q.x, -0.45, 0.45, 0), Num(q.y, -0.45, 0.45, 0)
    p.turn = Num(q.turn, -180, 180, 0)
    p.flip, p.mc, p.shadow, p.rainbow = q.flip == true, q.mc == true, q.shadow == true, q.rainbow == true
    p.react = ST.REACT_SET[q.react] and q.react or "none"
    p.when = ST.WHEN_SET[q.when] and q.when or "always"
    p.name = ST.CleanPartName(q.name) -- (1.24.0)
    if t == "lines" then p.n = math.floor(Num(q.n, 3, 5, 3) + 0.5) end
    if t == "letters" then
        -- at most 4 letters, from the first 16 bytes (4 letters are 16 bytes at most: a letter cut in two there is the
        -- 5th or a later one, which goes anyway). (1.22.0) Not with utf8.offset: GMod's utf8.offset(s, n) gives where
        -- letter n + 1 starts (Lua 5.3's: letter n), so 5 were kept.
        local s, k = string.sub((string.gsub(tostring(q.text or ""), "%c", "")), 1, 16), 0
        for at in string.gmatch(s, "()[%z\1-\127\194-\244][\128-\191]*") do
            k = k + 1
            if k == 5 then
                s = string.sub(s, 1, at - 1)
                break
            end
        end
        if not utf8.len(s) then s = string.gsub(s, "[\128-\255]", "") end -- not UTF-8: the plain letters only
        p.text = s
    end
    if t == "picture" then
        local url, why = ST.CleanUrl(q.url)
        if not url then return nil, why end
        p.url = url
        p.play = q.play == "voice" and "voice" or "gif"
        p.tint = q.tint == "one" and "one" or "own"
    end
    return p
end

-- (1.26.2, the owner: "it is me who decides how and where the pieces may be, left or right, up or down") Where each
-- voice's look sits over the head: moved this far from its own place (centred over the head by its own parts, its
-- bottom on the tip: cl_studio_draw.lua SD.DrawIcon). x: to the right, in parts of the icon's square (its side is twice
-- the icon size), so a piece of the look stays over the head's middle at any icon size. y: down, in the game's units (a
-- player is 72 tall; the tip is 5.5 over the top of the head, VS.Head in cl_hud.lua), as the tip itself: the head is in
-- the world and the icon size is not (it stays big on far players), so a look moved down onto the head touches it near
-- and far alike (the
-- review: in parts of the square it floated over near heads and sank into far ones). Keys: "w", "n", "s" (whisper,
-- normal, shout) and "t" (a typing icon's one look). Only a moved look is kept; nil: every look in its own place. Only
-- heads use it: the tiles and the pickers show each look centred, the preview square its parts where they are.
ST.AT_KEYS = { "w", "n", "s", "t" }
ST.AT_MAX = 1    -- x: at most one square either way
ST.AT_MAX_Y = 16 -- y: at most 16 units up or down (down: about to the chin)
function ST.CleanAt(a)
    if type(a) ~= "table" then return nil end
    local out
    for _, k in ipairs(ST.AT_KEYS) do
        local e = a[k]
        if type(e) == "table" then
            local x = math.floor(Num(e.x, -ST.AT_MAX, ST.AT_MAX, 0) * 1000 + 0.5) / 1000
            local y = math.floor(Num(e.y, -ST.AT_MAX_Y, ST.AT_MAX_Y, 0) * 100 + 0.5) / 100
            if x ~= 0 or y ~= 0 then
                out = out or {}
                out[k] = { x = x, y = y }
            end
        end
    end
    return out
end

-- A new part with every field at its default (the Icon Studio's "+ Add a part"): a picture starts without a link
function ST.NewPart(t)
    if t ~= "picture" then return ST.CleanPart({ type = t }) end
    local p = ST.CleanPart({ type = "shape" })
    p.type, p.kind, p.color, p.url, p.play, p.tint = "picture", "png", ST.DEFAULT_COLOR.picture, "", "gif", "own"
    return p
end

-- An icon as it may be kept: { id, name, kind = "talk" | "type" | "both", made, parts, at }. "kind" is the 1.21 custom
-- icons' field (CustomIconExists, the pickers and IconsChanged read it). "made" is the icon's stamp: it stays when the
-- icon is edited, so players keep their pick of it ("c3@<made>", VS.PickValue), and a converted 1.21 icon gets
-- CRC(its link), which is what those picks already hold. nil and why not when it can't be kept.
function ST.CleanIcon(q, id)
    if type(q) ~= "table" then return nil, "an icon" end
    local name, why = ST.CleanName(q.name)
    if not name then return nil, why end
    local list = q.parts
    if type(list) ~= "table" or #list < 1 then return nil, "at least one part" end
    if #list > ST.MAX_PARTS then return nil, "at most " .. ST.MAX_PARTS .. " parts" end
    local parts, partWhy = {}, nil
    for i = 1, #list do
        local p, why = ST.CleanPart(list[i])
        if p then parts[#parts + 1] = p elseif why then partWhy = why end
    end
    if #parts < 1 then return nil, partWhy or "at least one part" end
    local kind = q.kind or q["for"]
    local icon = { name = name, kind = ST.FOR[kind] and kind or "talk", parts = parts }
    icon.at = ST.CleanAt(q.at) -- (1.26.2: where each voice's look sits over the head; older versions drop it)
    local made = q.made
    if type(made) == "number" and made >= 0 and made < 1e12 and made == math.floor(made) then made = string.format("%d", made) end
    if type(made) == "string" and string.match(made, "^%d+$") and #made <= 12 then icon.made = made end
    if id ~= nil then
        if not VS.IsCustomIconId(id) then return nil, "an icon id" end
        icon.id = id
    end
    return icon
end

-- "Your pictures" (the Icon Studio's list of picture links, admins only) as it may be kept: { { url, name } }, at most
-- MAX_PICTURES, no link twice
function ST.CleanPictures(list)
    local out, seen = {}, {}
    if type(list) ~= "table" then return out end
    for _, e in ipairs(list) do
        if #out >= ST.MAX_PICTURES then break end
        local url = type(e) == "table" and ST.CleanUrl(e.url)
        if url and not seen[url] then
            seen[url] = true
            out[#out + 1] = { url = url, name = (ST.CleanName(e.name)) or "" }
        end
    end
    return out
end

-- Adds a link to a pictures list (at the end, the oldest goes when it is full); true when it was added
function ST.AddPicture(list, url, name)
    url = ST.CleanUrl(url)
    if not url then return false end
    for _, e in ipairs(list) do
        if e.url == url then return false end
    end
    list[#list + 1] = { url = url, name = (ST.CleanName(name)) or "" }
    while #list > ST.MAX_PICTURES do table.remove(list, 1) end
    return true
end

-- Is it for talking / typing (a "both" icon is for both)
function ST.IsFor(icon, kind) return icon.kind == kind or icon.kind == "both" end

-- (1.22.0) The link of an icon's first picture part that has one, or nil. settings.json also keeps it as the icon's "url"
-- (on the written copy only), so 1.21.1, which keeps an icon only with a link, still has it after going back to 1.21.1.
function ST.PictureUrl(icon)
    if type(icon) ~= "table" or type(icon.parts) ~= "table" then return nil end
    for _, p in ipairs(icon.parts) do
        if type(p) == "table" and p.type == "picture" and type(p.url) == "string" and p.url ~= "" then return p.url end
    end
    return nil
end

-- A new stamp for a new icon (digits, like a CRC)
function ST.NewStamp(seed)
    return tostring(util.CRC(tostring(seed) .. "|" .. tostring(os.time()) .. "|" .. tostring(math.random(1, 2 ^ 30))))
end

-- Icon codes (Copy code / Paste code): "VS1:" + base64(JSON of name, kind, parts; 1.26.2: "a", where the looks sit
-- over the head, only when one was moved. An older version's Paste code leaves it out: the looks come centred.) The
-- table is made as 1.26.1 made it and "a" added after (the third review): LuaJIT lays out a table made with a fourth key
-- otherwise, util.TableToJSON writes keys in that order, and every other icon's code would have changed.
function ST.Encode(icon)
    local t = { n = icon.name, f = icon.kind, p = icon.parts }
    if icon.at ~= nil then t.a = icon.at end
    return ST.CODE_PREFIX .. util.Base64Encode(util.TableToJSON(t), true)
end
function ST.Decode(code)
    code = string.gsub(tostring(code or ""), "%s", "")
    if #code > 40000 or string.sub(code, 1, #ST.CODE_PREFIX) ~= ST.CODE_PREFIX then return nil, "an icon code (it starts with VS1:)" end
    local json = util.Base64Decode(string.sub(code, #ST.CODE_PREFIX + 1))
    if not json or json == "" then return nil, "an icon code (it starts with VS1:)" end
    local t = util.JSONToTable(json)
    if type(t) ~= "table" then return nil, "an icon code (it starts with VS1:)" end
    return ST.CleanIcon({ name = t.n, kind = t.f, parts = t.p, at = t.a })
end

-- A 1.21 custom icon (a picture link for talking, typing or both) as a Studio icon with one picture part: the same id
-- and, as its stamp, CRC(link), so every player's saved pick of it ("c3@<crc>") stays valid.
function ST.FromCustom(e)
    if type(e) ~= "table" or e.parts then return nil end
    local url = tostring(e.url or "")
    local kind = string.match(string.lower(string.match(url, "^[^?#]*") or url), "%.gif$") and "gif" or "png"
    return ST.CleanIcon({ name = e.name, kind = e.kind, made = tostring(util.CRC(url)),
        parts = { { type = "picture", kind = kind, url = url } } }, e.id)
end

