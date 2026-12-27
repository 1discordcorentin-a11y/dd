-- oink.industries
-- lua source: lua/voice_studio/cl_studio_menu.lua
--------------------------------------------------------------------------------
-- Voice Studio: the ICON STUDIO tab of !voiceconfig (1.22.0, admins only)
-- The owner's own talking and typing icons, made of parts (sh_studio.lua): pick a ready icon and make a copy, or start
-- a new one, add parts (a frame, a shape, sound lines, a picture or GIF from a link, letters ...), move, size, stretch
-- and turn them in the preview, give them colours and a way to move with the voice, then Save. The server checks the
-- icon, keeps it in settings.json and sends it to every player (cl_hud.lua draws it with cl_studio_draw.lua).
-- Each icon is edited in a draft kept in VS.StudioMenu.St (so it stays while the menu is closed, or made again for a
-- new text size): undo / redo per icon (50 steps), "Not saved yet" until the server says it has the icon.
-- Built after the design the owner chose in a browser mockup (icon_studio_design_mockup.html, 2026-11-19).
-- (1.22.1) Layout A, the owner's pick after trying 1.22.0 in game: one page that scrolls, cards from the top: the
-- ready icons, the editor (its head, then Parts | the preview | the picked part's settings), Your icons.
-- (1.22.2) After trying 1.22.1: the colour is one of the part's settings (ready colours at hand, Custom color opens a
-- small panel over the settings: no going down to a colours card and back up), and Pause stops the previews moving.
--------------------------------------------------------------------------------
local VS = VoiceStudio
VS.StudioMenu = VS.StudioMenu or {}
local SM = VS.StudioMenu
local ST, SD, PI = VS.Studio, VS.StudioDraw, VS.StudioPics

-- What the editor remembers (kept over a Lua refresh): the icon looked at (a ready one by number, or one of yours by
-- its key), the part picked, the colour being changed, the list filter, the preview's voice, and the drafts.
-- (1.22.2) pop: the Custom color panel is open; still: Pause (nil until the tab reads it from this PC's cookie).
-- (1.23.1, the owner: "make a 'Day' as a default thing") bg: the head under the preview stands on a day map at first.
SM.St = SM.St or { grp = "ready", ready = 1, key = nil, sel = 1, tgt = "color", filt = "all", find = "", mode = 2, talk = true, bg = "day",
    recent = {}, drafts = {}, newN = 0, pid = 0, H = 200, SA = 0.75, VA = 0.97, loud = 0, pop = false }
local St = SM.St

local E = {} -- the editor's functions (the panels see this one table)
local U = {} -- the panels of the open tab
SM.E = E -- (the test harness drives the editor through these)
local UI, C, S, H -- VS.UI and its colours and sizes (cl_menu.lua), taken when the tab is built

local MAX_ICONS, MAX_PARTS = ST.MAX_ICONS, ST.MAX_PARTS
local NAMES = { frame = "Frame", shape = "Shape", avatar = "Steam picture", picture = "Picture / GIF", lines = "Sound lines", bars = "Bars",
    wave = "Wave", letters = "Letters", typing = "Typing" }
local KIND_NAMES = {
    frame = { bubble = "Studio bubble", chat = "Chat bubble (White chat bubble)", badge = "Round badge", pill = "Pill (Dark pill)", square = "Rounded square",
        hex = "Hexagon", diamond = "Diamond", shield = "Shield", cloud = "Thought cloud", burst = "Comic burst" },
    shape = { speaker = "Speaker (Studio bubble)", classic = "Classic GMod speaker", pixel = "Pixel speaker", mic = "Microphone", megaphone = "Megaphone",
        headphones = "Headphones", radio = "Radio", note = "Music note", heart = "Heart", star = "Star" },
    lines = { arcs = "Curved (Studio bubble)", straight = "Straight (Megaphone)", pixel = "Pixel waves (Pixel speaker)", dots = "Dots", both = "Both sides",
        rings = "Rings", rays = "Rays" },
    bars = { four = "4 bars (Sound bars)", six = "6 thin bars", bounce = "Bouncing dots" },
    wave = { smooth = "Smooth (Sound wave)", zigzag = "Zigzag", pulse = "Heartbeat" },
    typing = { dots = "Rising dots", keyboard = "Keyboard", pencil = "Pencil" },
}
local REACT_NAMES = { none = "Nothing", light = "Lights up", glows = "Glows", grows = "Gets bigger", shakes = "Shakes", bounces = "Jumps",
    wobbles = "Tilts", pulses = "Beats", spins = "Spins", fades = "Fades" }
local OWN_TEXT = { ["shape:classic"] = "The Classic GMod speaker keeps the game's own colors.", ["typing:pencil"] = "The pencil keeps its own colors." }
local READY_COLORS = { "#38BDF8", "#FFFFFF", "#F59E0B", "#34D399", "#F472B6", "#EF4444", "#FACC15", "#A78BFA", "#22D3EE", "#FB923C", "#84CC16",
    "#E879F9", "#94A3B8", "#64748B", "#1E293B", "#000000" }
local FOR_NAMES = { talk = "Talking", type = "Typing", both = "Talking + typing" }
local MSIZE, GAIN = { 0.8, 1, 1.25 }, { 0.45, 0.8, 1 } -- the preview: whisper smaller, shout bigger, and how loud
local BGS = { night = { Color(21, 27, 38), Color(35, 44, 34), Color(139, 149, 165) }, day = { Color(159, 208, 242), Color(111, 143, 79), Color(43, 47, 54) },
    snow = { Color(221, 231, 240), Color(246, 248, 251), Color(43, 47, 54) } }
local MIDY = { bubble = -0.11, chat = -0.11, cloud = 0.02, shield = -0.03 } -- "Center": a frame's box sits above its tail
-- every field of a part that makes its look (a draft's key, for undo and "Not saved yet")
local FIELDS = { "type", "kind", "on", "color", "color2", "size", "sx", "sy", "x", "y", "turn", "flip", "mc", "shadow", "rainbow", "react", "when", "n",
    "text", "url", "play", "tint", "name" } -- (1.24.0: a part's own name too, for "Not saved yet" and undo)
-- (1.24.0) the mark in the parts list for a part that shows in one voice mode only, in that mode's colour (cl_hud.lua)
local MODE_MARK = { whisper = { "W", Color(140, 170, 210) }, normal = { "N", Color(56, 189, 248) }, shout = { "S", Color(245, 158, 11) } }
-- (1.26.2) the keys of the looks' places over the head, read when used (sh_studio.lua ST.AT_KEYS, with ST.AT_MAX and
-- ST.AT_MAX_Y: E.GameMove): when the files are uploaded during a map, this file can run before the new sh_studio.lua,
-- and these stand in until that one has run
local AT_KEYS0 = { "w", "n", "s", "t" }
-- (1.26.2, the review) "In game, above the head" shows a player about 2 m away at the default icon size, the scale most
-- talking is seen at: the head 8.4 units wide, the tip 5.5 units above its top (cl_hud.lua: the head bone + 15)
local VIEW_HEAD_R, VIEW_TIP_GAP = 4.2, 5.5
local PREVIEW_BG, ON_ACCENT, ERR_RED = Color(13, 16, 22), Color(10, 14, 20), Color(248, 113, 113)
local GRAD_D = Material("vgui/gradient-d") -- see-through at the top, solid at the bottom (as GMod's own DColorCube)

local function Copy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = Copy(v) end
    return o
end

local function Hsv(h, s, v)
    local function f(n)
        local k = (n + h / 60) % 6
        return (v - v * s * math.max(0, math.min(k, 4 - k, 1))) * 255
    end
    return f(5), f(3), f(1)
end
local function ToHsv(r, g, b)
    r, g, b = r / 255, g / 255, b / 255
    local mx, mn = math.max(r, g, b), math.min(r, g, b)
    local d, h = mx - mn, 0
    if d > 0 then
        if mx == r then h = ((g - b) / d) % 6 elseif mx == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
        h = h * 60
        if h < 0 then h = h + 360 end
    end
    return h, (mx > 0) and d / mx or 0, mx
end
local function HexOf(r, g, b)
    local function c(v) return math.Clamp(math.Round(v), 0, 255) end
    return string.format("#%02X%02X%02X", c(r), c(g), c(b))
end
local function RgbOf(hex)
    return tonumber(string.sub(hex, 2, 3), 16) or 255, tonumber(string.sub(hex, 4, 5), 16) or 255, tonumber(string.sub(hex, 6, 7), 16) or 255
end

--------------------------------------------------------------------------------
-- DRAFTS, UNDO AND SAVING
--------------------------------------------------------------------------------
function E.Key(name, kind, parts, at)
    local out = { tostring(name), tostring(kind) }
    for _, p in ipairs(parts or {}) do
        for _, f in ipairs(FIELDS) do
            local v = p[f]
            if type(v) == "number" then v = string.format("%.3f", v) end
            out[#out + 1] = tostring(v)
        end
    end
    -- (1.26.2) where each voice's look sits over the head (a look in its own place counts as not moved)
    for _, k in ipairs(ST.AT_KEYS or AT_KEYS0) do
        local a = type(at) == "table" and at[k]
        local x, y = type(a) == "table" and tonumber(a.x) or 0, type(a) == "table" and tonumber(a.y) or 0
        if x ~= 0 or y ~= 0 then out[#out + 1] = k .. string.format("%.3f,%.3f", x, y) end
    end
    return table.concat(out, "\1")
end
function E.Changed(d) d.keyNow = E.Key(d.name, d.kind, d.parts, d.at) end
function E.Dirty(d) return d.keyNow ~= d.savedKey end

-- a part gets a number (Reset part finds how it started) and remembers its first colours (Default color)
function E.Tag(p)
    St.pid = St.pid + 1
    p._id, p._def, p._def2 = St.pid, p.color, p.color2
end

function E.NewDraft(key, id, name, kind, parts, at)
    local d = { key = key, id = id, name = name, kind = kind, parts = parts, at = at, hist = {}, fut = {} }
    for _, p in ipairs(parts) do E.Tag(p) end
    d.start, d.startAt = Copy(parts), Copy(at) -- (1.26.2: Start over puts the looks' places back too)
    E.Changed(d)
    d.savedKey = "" -- never saved
    St.drafts[key] = d
    return d
end

-- the draft of one of the server's icons, made the first time it is opened
function E.Draft(id)
    local d = St.drafts[id]
    if d then return d end
    local e = VS.CustomIcon(id)
    if not e then return nil end
    d = E.NewDraft(id, id, e.name, e.kind, Copy(e.parts), Copy(e.at))
    d.savedKey = d.keyNow
    return d
end

-- The icon looked at: a draft, or a ready icon (locked: it can only be copied)
function E.Cur()
    if St.grp == "mine" and St.key then
        local d = St.drafts[St.key] or E.Draft(St.key)
        if d then return d, false end
    end
    St.grp = "ready"
    local r = SD.READY[St.ready]
    if not r then
        St.ready = 1
        r = SD.READY[1]
    end
    return r, true
end
function E.Part()
    local ic, locked = E.Cur()
    return ic.parts[St.sel], ic, locked
end

-- Your icons, in order: the server's, then new ones not saved yet
function E.Mine()
    local out, new = {}, {}
    for _, e in ipairs(VS.CustomIcons or {}) do out[#out + 1] = St.drafts[e.id] or e end
    for _, d in pairs(St.drafts) do
        if d.id == "" then new[#new + 1] = d end
    end
    table.sort(new, function(a, b) return (a.order or 0) < (b.order or 0) end)
    for _, d in ipairs(new) do out[#out + 1] = d end
    return out
end
function E.Count() return #E.Mine() end

-- (1.26.0, the second review) each undo step keeps what was picked then (the main part's number, and those of all the
-- picked parts): Undo picks again what was picked before the change (Delete: the parts that come back), Redo what was
-- picked when it was undone (a copy: the copies). (The third review) And where Shift + click counted from then.
function E.Snap(d)
    local main = d.parts[St.sel]
    local picks = {}
    for _, i in ipairs(E.Picked(d)) do
        local q = d.parts[i]
        if q and q._id ~= nil then picks[q._id] = true end
    end
    return { name = d.name, kind = d.kind, parts = Copy(d.parts), at = Copy(d.at), key = d.keyNow, selId = main and main._id,
        picks = picks, anchor = St.anchor } -- (1.26.2: at, where the looks sit over the head)
end
function E.Commit(d, b)
    E.Changed(d)
    if d.keyNow ~= b.key then
        d.hist[#d.hist + 1] = b
        if #d.hist > 50 then table.remove(d.hist, 1) end
        d.fut = {}
    end
end
function E.Flush()
    local q = St.pend
    if not q then return end
    St.pend = nil
    E.Commit(q.d, q.b)
end
-- (1.22.0) A number, colour code, name or letters typed into a box of the editor and not taken yet (no Enter): taken
-- now, by the box's own Enter, before a click changes what it belongs to. The game takes the keyboard from a box only
-- after the click that moves on, so a typed Turn could land on the part clicked next, or miss a Save. Only boxes
-- marked vsCommit (not the picture link: its Enter loads the link). A slider's number box goes by its vsFlush
-- (cl_menu.lua TypedOnEnter), the rule of leaving the box: its number only when it was typed since the last commit and
-- the slider still has the value from when the typing began, so a newer change (the wheel, a reset) stays.
-- (1.22.2) The colour code and R / G / B boxes live in the Custom color panel (U.pop), over the page.
function E.FlushTyped()
    local f = vgui.GetKeyboardFocus()
    if not IsValid(f) or f.vsCommit ~= true or not isfunction(f.OnEnter) then return end
    local p = f:GetParent()
    while IsValid(p) do
        if p == U.right or p == U.head or p == U.pop then
            if isfunction(f.vsFlush) then
                f.vsFlush(f)
            else
                f:OnEnter(f:GetText())
            end
            return
        end
        p = p:GetParent()
    end
end
-- a change that goes on (a slider, typing, a drag in the preview): all of it is one undo step
function E.Begin(tag)
    local d, locked = E.Cur()
    if locked then return end -- (1.22.0) a ready icon never changes (a box left from an icon that went types into nothing)
    if St.pend and (St.pend.tag ~= tag or St.pend.d ~= d) then E.Flush() end
    if not St.pend then St.pend = { d = d, tag = tag, b = E.Snap(d) } end
    St.pend.at = RealTime() + 0.8
end
-- a change at once (a button, a list): one undo step
function E.Step(fn)
    E.Flush()
    local d, locked = E.Cur()
    if locked then return end
    local b = E.Snap(d)
    fn(d)
    E.Commit(d, b)
end
function E.Restore(d, s)
    local main = d.parts[St.sel]
    local id = main and main._id
    local look0, at0 = E.Key(d.name, d.kind, d.parts), d.at -- (1.26.2: see "placed" below)
    -- (1.26.3, the third review) the same parts in the same order (a step that changed only their fields: a drag, a
    -- slider, Style, Hide ...): the step's fields go into the tables the parts list's rows show, so the list is kept
    -- (E.Restored) instead of made again with its flash. Else copies, as before. (Each step keeps copies of its own:
    -- nothing else shares these tables.)
    local same = istable(s.parts) and #s.parts == #d.parts
    if same then
        for i, q in ipairs(d.parts) do
            local r = s.parts[i]
            if q._id == nil or not istable(r) or r._id ~= q._id then
                same = false
                break
            end
        end
    end
    if same then
        for i, q in ipairs(d.parts) do
            local src = Copy(s.parts[i])
            for k in pairs(q) do q[k] = nil end
            for k, v in pairs(src) do q[k] = v end
        end
    else
        d.parts = Copy(s.parts)
    end
    d.name, d.kind, d.at = s.name, s.kind, Copy(s.at)
    E.Changed(d)
    -- (1.26.2, the review) a step that changed only where looks sit over the head shows the voice whose place it
    -- changed: the picked part's voice (below) may be another one, and the undo looked as if it did nothing. (A typing
    -- icon's one look leaves the voice as it is.)
    local placed
    if d.kind ~= "type" and E.Key(d.name, d.kind, d.parts) == look0 then
        for m, k in ipairs({ "w", "n", "s" }) do
            local a0, a1 = istable(at0) and at0[k] or nil, istable(d.at) and d.at[k] or nil
            if not placed and E.Key("", "", nil, { [k] = a0 }) ~= E.Key("", "", nil, { [k] = a1 }) then placed = m end
        end
    end
    -- (1.26.0, the second review) what was picked with this step is picked again (its main part found by its number;
    -- one of a single voice mode puts the preview in that mode, as picking it does). A step without a pick: (the first
    -- review) the main part found again by its number, an undone reorder keeps it picked with the parts picked together
    -- with it (their numbers stay in a copy); a part that went: the place, as before. No part picked now (a click on an
    -- empty place): none picked stays so (1.23.0), also for a step made with one picked
    local was = St.sel ~= 0 and E.IndexOfId(d, s.selId) or nil
    local at = E.IndexOfId(d, id)
    if was then
        -- (the third review) Shift + click counts from where it did then (a Ctrl + click's part is not the main one);
        -- that part gone: from the main one
        St.sel, St.anchor = was, (E.IndexOfId(d, s.anchor) and s.anchor) or s.selId
        St.picks = {}
        for pid in pairs(s.picks or {}) do St.picks[pid] = true end
        local m = E.ModeOf(d, d.parts[was])
        if m then St.mode = m end
    elseif at then
        St.sel = at
    elseif St.sel ~= 0 then
        St.sel = math.Clamp(St.sel, 1, math.max(1, #d.parts)) -- (1.23.0: no part picked stays so)
    end
    if placed then St.mode = placed end
    St.confirmDel = false
end
-- (1.26.3, the third review) after an Undo / Redo: as E.All, but the parts list is kept when the step left the parts in
-- their order (E.Restore), and scrolled only when another part is the main one now (its row comes into sight)
function E.Restored(d, id0)
    if not IsValid(U.page) then return end
    E.Hold()
    E.Tiles()
    E.Head()
    local q = d.parts[St.sel]
    if (q and q._id) == id0 then
        E.ShowPicked(false)
    else
        E.ShowPicked()
    end
    E.Right()
end
function E.Undo()
    E.FlushTyped()
    E.Flush()
    local d, locked = E.Cur()
    if locked or #d.hist == 0 then return end
    d.fut[#d.fut + 1] = E.Snap(d)
    local q0 = d.parts[St.sel]
    E.Restore(d, table.remove(d.hist))
    E.Restored(d, q0 and q0._id)
end
function E.Redo()
    E.FlushTyped()
    E.Flush()
    local d, locked = E.Cur()
    if locked or #d.fut == 0 then return end
    d.hist[#d.hist + 1] = E.Snap(d)
    local q0 = d.parts[St.sel]
    E.Restore(d, table.remove(d.fut))
    E.Restored(d, q0 and q0._id)
end

-- A line under the icon's name (the last thing that happened to it). (1.22.0) tryNote: a note of Try it in game (a
-- refusal), which a try that starts takes away again (E.Try)
function E.Note(text, bad, tryNote)
    local d, locked = E.Cur()
    if locked then
        St.readyNote, St.readyNoteTry = text, tryNote and text or nil
    else
        d.note, d.noteBad, d.noteTry = text, bad, tryNote and text or nil
    end
end

-- (1.26.0) another icon shown (any way: a tile, Make a copy, + New icon, Paste code, Delete, the server's list): one
-- part picked, no Shift + click start, its preview at 100 %
function E.FreshView()
    St.picks, St.anchor = {}, nil
    St.zoom, St.panX, St.panY = 1, 0, 0
end
-- (1.26.1, the review) the part picked when an icon is shown: the first one drawn in the voice under the preview (an
-- example's first part is a whisper one: under Normal it was picked, not drawn and not explained); with none drawn in
-- that voice, part 1, and the preview goes to its voice (as a click on it does)
function E.FirstShown()
    local ic = E.Cur()
    for i, p in ipairs(ic.parts) do
        if E.Shown(p, ic) then return i end
    end
    local m = E.ModeOf(ic, ic.parts[1])
    if m then St.mode = m end
    return 1
end
function E.Pick(grp, key)
    E.FlushTyped()
    E.Flush()
    St.grp = grp
    if grp == "ready" then St.ready = key else St.key = key end
    St.sel, St.tgt, St.confirmDel = 1, "color", false
    St.sel = E.FirstShown()
    E.FreshView()
    St.pop = false -- (1.22.2) another icon: the Custom color panel closes
    St.readyNote = nil -- (1.22.0) a ready icon's last note (a refused Try) stayed on every ready icon until a restart
    E.All()
    E.ShowEditor()
end

-- (1.22.1) After a pick from far below (Your icons, + New icon, Paste code) the editor is above what the page shows:
-- the page goes up to it. A pick from the ready icons (above the editor) leaves the page where it is.
function E.ShowEditor()
    local sc, ed = U.scroll, U.editor
    if not (IsValid(sc) and IsValid(ed)) then return end
    local bar = sc:GetVBar()
    if not (bar and isfunction(bar.GetScroll)) then return end
    local now = tonumber(bar:GetScroll())
    local _, top = ed:GetPos()
    if now and top and top < now then bar:SetScroll(top) end
end

-- the icon as the server would keep it, with why not
function E.Clean(d)
    for i, p in ipairs(d.parts) do
        if p.type == "picture" and not ST.CleanUrl(p.url) then
            return nil, "part " .. i .. " (" .. E.Label(d, i) .. ") has no picture yet: load a link or remove the part"
        end
    end
    local icon, why = ST.CleanIcon({ name = d.name, kind = d.kind, parts = d.parts, at = d.at })
    if not icon then return nil, "the icon needs " .. tostring(why) end
    return icon
end

function E.Save()
    E.FlushTyped()
    local d, locked = E.Cur()
    if locked then return end
    -- (1.22.0) one Save at a time while the server answers: a second click (a double-click) made a new icon twice
    if d.sending and RealTime() < (d.sendUntil or 0) then return end
    E.Flush()
    local icon, why = E.Clean(d)
    if not icon then
        UI.MenuSound("buttons/button10.wav")
        return E.Note("Not saved: " .. why .. ".", true)
    end
    if d.id == "" and #(VS.CustomIcons or {}) >= MAX_ICONS then
        return E.Note("Not saved: there are " .. MAX_ICONS .. " icons, the most there can be. Delete one first.", true)
    end
    local packed = util.Compress(util.TableToJSON({ name = icon.name, kind = icon.kind, parts = icon.parts, at = icon.at })) or ""
    if #packed == 0 or #packed > 60000 then return E.Note("Not saved: the icon is too big to send.", true) end
    -- (1.22.0) each Save has its own number: the reference is "<key>#<number>" (the server keeps 32 letters and sends
    -- it back), so only the answer to the last Save counts, and it marks saved what was sent then (sentKey), never
    -- changes made after it
    d.seq = (d.seq or 0) + 1
    local ref = d.key .. "#" .. d.seq
    UI.Click()
    UI.Send("studio_save", function()
        net.WriteString(ref)
        net.WriteString(d.id)
        net.WriteUInt(#packed, 32)
        net.WriteData(packed, #packed)
    end)
    -- (an answer can be lost: after 5 seconds E.Think stops the wait and Save works again)
    d.sending, d.sentKey, d.sendUntil = true, d.keyNow, RealTime() + 5
    E.Note("Saving...", false)
    UI.SetStatus("● Saving the icon...", C.amber)
    E.Head()
end

-- (1.22.0) The draft an answer is for: its reference "<key>#<number>" (E.Save), and only for that draft's last Save
function E.FromRef(ref)
    if not isstring(ref) then return nil end
    local key, n = string.match(ref, "^(.+)#(%d+)$")
    local d = key and St.drafts[key]
    if not d or tonumber(n) ~= d.seq then return nil end
    return d
end

-- The server has the icon (NET_DATA "studio_saved", cl_menu.lua): it is saved as it was sent; a new icon takes the
-- number the server gave it
function SM.Saved(t)
    if not istable(t) then return end
    local d = E.FromRef(t.ref)
    if not d then return end
    d.savedKey = d.sentKey or d.savedKey
    d.sending, d.sendUntil = nil, nil
    if isstring(t.id) and VS.IsCustomIconId(t.id) and d.key ~= t.id then
        St.drafts[d.key] = nil
        if St.key == d.key then St.key = t.id end
        d.key, d.id = t.id, t.id
        St.drafts[t.id] = d
    end
    d.note, d.noteBad = "Saved. Pick it in General; players pick it in !voice.", false
    -- (1.22.0) only the tiles: they hold the old "newN" key. The head and the columns hold this same draft and read
    -- its note and state as they paint; making them again ended a slider drag or took the keyboard from Name mid-word.
    if IsValid(U.page) then E.Tiles() end
end

-- (1.22.0) The server refused a Save (NET_DATA "note" with the Save's ref, cl_menu.lua): that draft stops waiting and
-- shows why in red (before, "● Saving..." stayed)
function SM.Refused(t)
    if not istable(t) then return end
    local d = E.FromRef(t.ref)
    if not d then return end
    d.sending, d.sendUntil = nil, nil
    d.note, d.noteBad = isstring(t.msg) and t.msg or "Not saved.", true
end

-- The server's list changed (a save, another admin, an import): drafts that weren't changed here follow it; one that
-- was removed on the server stays as a new icon when it has changes here (nothing is lost), else it goes
function E.Sync()
    for key, d in pairs(St.drafts) do
        if d.id ~= "" and not d.sending then
            local e = VS.CustomIcon(d.id)
            if not e then
                if E.Dirty(d) then
                    d.id, d.savedKey = "", ""
                    St.newN = St.newN + 1
                    d.order = St.newN
                else
                    St.drafts[key] = nil
                    if St.key == key then
                        St.grp, St.key = "ready", nil
                        E.FreshView() -- (1.26.0, the review: another icon shown)
                    end
                end
            elseif not E.Dirty(d) and E.Key(e.name, e.kind, e.parts, e.at) ~= d.savedKey then
                d.name, d.kind, d.parts, d.at = e.name, e.kind, Copy(e.parts), Copy(e.at)
                for _, p in ipairs(d.parts) do E.Tag(p) end
                d.start, d.startAt = Copy(d.parts), Copy(d.at)
                E.Changed(d)
                d.savedKey, d.hist, d.fut = d.keyNow, {}, {}
                -- (1.22.0) fewer parts now (another admin removed some): the picked part stays one that is there
                if St.grp == "mine" and St.key == key and St.sel ~= 0 then St.sel = math.Clamp(St.sel, 1, math.max(1, #d.parts)) end
            end
        end
    end
end

function E.NewIcon(name, kind, parts, at)
    if E.Count() >= MAX_ICONS then
        UI.MenuSound("buttons/button10.wav")
        return
    end
    E.Flush()
    St.newN = St.newN + 1
    -- (1.22.0: the name as it comes, no cut by bytes: that could split a letter in two, and every name that comes here
    -- is already clean, from Paste code or Make a copy)
    local d = E.NewDraft("new" .. St.newN, "", name, kind, parts, at)
    d.order = St.newN
    St.grp, St.key, St.sel, St.tgt, St.confirmDel = "mine", d.key, 1, "color", false
    St.sel = E.FirstShown() -- (1.26.1: a copy of an example too)
    E.FreshView() -- (1.26.0, the review: as in E.Pick)
    St.pop = false -- (1.22.2) as in E.Pick
    St.readyNote = nil -- (1.22.0) as in E.Pick: a ready icon shown again after Delete doesn't bring an old note back
    UI.Click()
    E.All()
    E.ShowEditor()
end

function E.Delete()
    E.FlushTyped()
    local d, locked = E.Cur()
    if locked then return end
    E.Flush()
    if d.id ~= "" then UI.Send("icon_del", function() net.WriteString(d.id) end) end
    St.drafts[d.key] = nil
    St.grp, St.key, St.confirmDel = "ready", nil, false
    St.pop = false -- (1.22.2) as in E.Pick: the next icon shown doesn't get the Custom color panel
    -- the next of Your icons (1.22.0: not the one just deleted, which the server's list still has until it answers:
    -- your first or only icon came back as a fresh "Saved" draft)
    for _, o in ipairs(E.Mine()) do
        if o ~= d and (d.id == "" or o.id ~= d.id) then
            St.grp, St.key = "mine", o.key or o.id
            break
        end
    end
    St.sel = E.FirstShown() -- (1.26.1: as in E.Pick)
    E.FreshView() -- (1.26.0, the review: as in E.Pick)
    E.All()
end

function E.CopyCode(ic)
    E.FlushTyped()
    local icon, why = ST.CleanIcon({ name = ic.name, kind = ic.kind, parts = ic.parts, at = ic.at })
    if not icon then return E.Note("Not copied: the icon needs " .. tostring(why) .. ".", true) end -- (1.22.0: the real reason)
    SetClipboardText(ST.Encode(icon))
    UI.Click()
    E.Note("✔ Copied. Paste code (under Your icons) adds it, here or on another server.", false)
end

function E.PasteCode(text)
    local icon = ST.Decode(text)
    if not icon then return "That isn't an icon code. A code starts with VS1:" end
    if E.Count() >= MAX_ICONS then return "Your icons are full (" .. MAX_ICONS .. " at most)." end
    E.NewIcon(icon.name, (icon.kind == "type") and "type" or icon.kind, icon.parts, icon.at)
    return nil
end

-- Try it in game: the icon on every head on this screen for 10 seconds, the menu out of the way meanwhile. (1.25.0,
-- the owner: "cancel / make it longer / forever") 10 s, 30 s or until Esc (St.tryFor 10 / 30 / 0, kept on this PC);
-- Esc ends any try at once and brings the editor back. (1.30.1, the owner: "it should be possible everywhere") In every
-- gamemode, also while you play a round: up to 1.30.0 it was refused then (cl_hud.lua, THE ICON STUDIO'S "TRY IT IN GAME").
function E.Try()
    E.FlushTyped()
    local ic = E.Cur()
    local icon, why = ST.CleanIcon({ name = (ic.name ~= "" and ic.name) or "Try", kind = ic.kind, parts = ic.parts, at = ic.at })
    if not icon then return E.Note("Nothing to try yet: the icon needs " .. tostring(why) .. ".", true, true) end -- (1.22.0: the real reason)
    UI.Click()
    -- (1.22.0) a refusal from before no longer holds: Try's notes go, on the ready icons and on every icon of yours (any
    -- other note stays)
    if St.readyNoteTry and St.readyNote == St.readyNoteTry then St.readyNote, St.readyNoteTry = nil, nil end
    for _, dd in pairs(St.drafts) do
        if dd.noteTry and dd.note == dd.noteTry then dd.note, dd.noteBad, dd.noteTry = nil, nil, nil end
    end
    local secs = (St.tryFor == 30 or St.tryFor == 0) and St.tryFor or 10
    VS.StudioTry = { icon = icon, kind = (icon.kind == "type") and "type" or "talk", mode = St.mode, untilT = (secs > 0) and (RealTime() + secs) or math.huge, from = RealTime() }
    UI.HideMenuFor((secs > 0) and secs or nil)
end
-- (1.25.0) a try ends now: cl_hud.lua ends it at its next look (the silent heads' icons go with it), the window comes back
function VS.StopStudioTry()
    local try = VS.StudioTry
    if not try then return end
    try.untilT = math.min(try.untilT, RealTime())
    if VS.UI and isfunction(VS.UI.ShowHiddenMenu) then VS.UI.ShowHiddenMenu() end
end
-- (1.25.0, the owner) Esc during a try: the editor comes back at once, and the game's menu doesn't open for that Esc
-- (GMod lets an addon keep it shut; Shift + Esc always opens it). Not after a try: Esc works as ever.
hook.Add("OnPauseMenuShow", "VoiceStudio_StudioTry", function()
    local try = VS.StudioTry
    if not try or RealTime() >= try.untilT then return end
    VS.StopStudioTry()
    return false
end)
-- (1.30.2; the owner, about the test that had left silent players out: "I didn't remember about it, so it looked like it just
-- wasn't working, it was hard to figure out what it was all about") THE SIGN: what this is and how to leave it, then in the
-- biggest letters who has your icon now, and, where somebody in plain sight has none, why (cl_hud.lua, VS.StudioTryLeaves).
do
    local TITLE, WHO, WHY = Color(56, 189, 248), Color(238, 242, 250), Color(172, 184, 204)
    hook.Add("HUDPaint", "VoiceStudio_StudioTry", function()
        local try = VS.StudioTry
        if not try or not VS.UI then return end
        local left = try.untilT - RealTime()
        if left <= 0 then return end
        -- (who has it is known once every head has had its look, a fifth of a second: the sign waits for that)
        if try.copy == nil and try.from and RealTime() - try.from < 0.3 then return end
        local leaves = isfunction(VS.StudioTryLeaves) and VS.StudioTryLeaves()
        -- (1.30.1) where no head was near, a copy of you stands in front of you (try.copy; try.away: it isn't on your screen
        -- now. cl_hud.lua)
        local who = "Every player you see has your icon now. Only you can see it."
        if IsValid(try.copy) then
            who = "A copy of you has your icon now. " .. (try.away and "Look around for it." or "Only you can see it.")
        elseif leaves == "others" then
            who = "Your icon is above your own head now. Only you can see it."
        end
        local lines = { { "Testing your icon" .. ((left < math.huge) and (" (" .. math.ceil(left) .. " s)") or "") .. "  -  Esc: back to the editor", "VS_Lbl", TITLE },
            { who, "VS_Hdr", WHO } }
        if leaves == "others" then
            lines[3] = { "Other players don't get it here: it would show who is a player.", "VS_Lbl", WHY }
        elseif leaves == "props" then
            lines[3] = { "Props don't get it: it would show who is a player.", "VS_Lbl", WHY }
        end
        local s, h = VS.UI.S, VS.UI.H
        local w, bh = 0, s(20) + (#lines - 1) * s(4)
        for _, l in ipairs(lines) do
            w = math.max(w, VS.UI.TextW(l[2], l[1]))
            bh = bh + h(l[2])
        end
        -- (1.25.0, the owner: TTT2's round timer covered it at the top) at the bottom middle, above Voice Studio's own signs
        -- and the voice mode box (cl_hud.lua: that box ends S(120) above the bottom), so none of them covers it
        local y = ScrH() - s(120) - (s(8) + s(30) + s(6) + h("VS_Bdg") + s(8)) - s(10) - bh
        draw.RoundedBox(s(10), ScrW() / 2 - w / 2 - s(18), y, w + s(36), bh, Color(16, 19, 26, 230))
        y = y + s(10)
        for _, l in ipairs(lines) do
            draw.SimpleText(l[1], l[2], ScrW() / 2, y, l[3], TEXT_ALIGN_CENTER)
            y = y + h(l[2]) + s(4)
        end
    end)
end

--------------------------------------------------------------------------------
-- PARTS: names, boxes, Center
--------------------------------------------------------------------------------
-- A part's name in the list: its own (1.24.0) or its type and number ("Frame 2"); plain: always the latter
function E.Label(ic, i, plain)
    local p = ic.parts[i]
    if not p then return "" end
    if p.name and not plain then return p.name end
    local n, k = 0, 0
    for j, q in ipairs(ic.parts) do
        if q.type == p.type then
            n = n + 1
            if j <= i then k = n end
        end
    end
    return NAMES[p.type] .. ((n > 1) and (" " .. k) or "")
end
function E.Desc(p)
    if p.type == "picture" then return (p.url ~= "") and ((p.kind == "gif") and "GIF" or "Picture") or "no link yet" end
    if p.type == "letters" then return "\"" .. (p.text or "") .. "\"" end
    if p.type == "avatar" then return "the player's own" end
    local d = string.gsub((KIND_NAMES[p.type] or {})[p.kind] or "", " %(.*%)$", "")
    if p.type == "lines" and p.kind ~= "pixel" and (p.n or 3) > 3 then d = d .. ", " .. p.n end
    return d
end
function E.OwnColors(p)
    return p ~= nil and (OWN_TEXT[p.type .. ":" .. tostring(p.kind)] ~= nil or (p.type == "picture" and p.tint ~= "one"))
end
function E.HasColor()
    local p, _, locked = E.Part()
    return p ~= nil and not locked and not E.OwnColors(p)
end

-- (1.26.0, the owner: "how about zooming also in workplace?") The preview's view V: side (the square on the screen),
-- Wm (the icon's square as drawn: the voice's size times the zoom, St.zoom 1 - 4), x / y (where the icon's middle is
-- drawn: the middle, moved by St.panX / St.panY, in parts of the icon's square)
function E.View(side, ic)
    E.ClampPan(ic) -- (the review: the voice mode or the icon's kind may have changed the square's size since the pan was set)
    local Wm = side * E.PreviewScale(ic) * (St.zoom or 1)
    return { side = side, Wm = Wm, x = side / 2 - (St.panX or 0) * Wm, y = side / 2 - (St.panY or 0) * Wm }
end
local UNIT_VIEW = { side = 1, Wm = 1, x = 0, y = 0 }
-- A part's box on the screen, along its own sides (it turns, flips and stretches with the part), in the view V. ui:
-- the box drawn around a picked part (never tiny, so its grips can be caught).
function E.PBox(p, V, ui)
    local e = SD.Ext(p)
    local l0, t0, r0, b0 = e[1], e[2], e[3], e[4]
    local Wm = V.Wm
    local s = Wm * 0.5 * p.size
    local a = math.rad(p.turn or 0)
    local B = { cx = V.x + p.x * Wm, cy = V.y + p.y * Wm, l = (p.flip and r0 or l0) * s * p.sx, r = (p.flip and l0 or r0) * s * p.sx,
        t = t0 * s * p.sy, b = b0 * s * p.sy, c = math.cos(a), s = math.sin(a) }
    if ui then
        local mn, pad = S(7), S(4)
        B.l, B.r, B.t, B.b = math.max(B.l, mn) + pad, math.max(B.r, mn) + pad, math.max(B.t, mn) + pad, math.max(B.b, mn) + pad
    end
    return B
end
function E.ToScr(B, u, v) return B.cx + u * B.c - v * B.s, B.cy + u * B.s + v * B.c end
function E.ToLoc(B, x, y)
    local dx, dy = x - B.cx, y - B.cy
    return dx * B.c + dy * B.s, -dx * B.s + dy * B.c
end
-- the grips: 4 corners (size), 4 edges (wider / taller) and the turn circle above the top edge, kept in the preview
function E.Grips(p, V)
    local B = E.PBox(p, V, true)
    local mx, my = (B.r - B.l) / 2, (B.b - B.t) / 2
    local out = {}
    local list = { { "c", -B.l, -B.t }, { "c", B.r, -B.t }, { "c", B.r, B.b }, { "c", -B.l, B.b }, { "ey", mx, -B.t }, { "ex", B.r, my }, { "ey", mx, B.b },
        { "ex", -B.l, my }, { "r", mx, -B.t - S(18) } }
    local side = V.side
    for i, g in ipairs(list) do
        local x, y = E.ToScr(B, g[2], g[3])
        out[i] = { k = g[1], i = i, x = math.Clamp(x, S(6), side - S(6)), y = math.Clamp(y, S(6), side - S(6)) }
    end
    return out
end
function E.GripAt(x, y, V)
    local p, ic, locked = E.Part()
    if locked or not E.Shown(p, ic) then return nil end -- (1.25.0: not drawn in this voice mode, no grips)
    local gs = E.Grips(p, V)
    for i = #gs, 1, -1 do
        local g = gs[i]
        if math.Distance(x, y, g.x, g.y) < ((g.k == "r") and S(10) or S(8)) then return g end
    end
    return nil
end
function E.Hit(x, y, V)
    local ic = E.Cur()
    for i, p in ipairs(ic.parts) do
        if E.Shown(p, ic) then -- (1.25.0: only the parts drawn now, in the voice picked under the preview)
            local B = E.PBox(p, V, true)
            local u, v = E.ToLoc(B, x, y)
            if u >= -B.l and u <= B.r and v >= -B.t and v <= B.b then return i end
        end
    end
    return nil
end
-- where a part's visible middle is, from its own middle (curved sound lines aren't drawn around their middle)
function E.VCenter(p)
    local B = E.PBox(p, UNIT_VIEW, false)
    local u, v = (B.r - B.l) / 2, (B.b - B.t) / 2
    return u * B.c - v * B.s, u * B.s + v * B.c
end
-- "Center": the part's visible middle to the middle of the frame's box (the bubble's box sits above its tail), or of
-- the square when there is no frame
function E.CenterPart(ic, p)
    local tx, ty, fr = 0, 0, nil
    -- (1.25.0, the review) the frame drawn together with the part: in the part's own voice mode, or for an Always part
    -- in the voice under the preview (a frame of another voice mode isn't on screen with it)
    local m = E.ModeOf(ic, p) or SD.DrawMode(ic, St.mode, ic.kind == "type")
    for _, q in ipairs(ic.parts) do
        if not fr and q ~= p and q.type == "frame" and SD.Shows(q, m) then fr = q end
    end
    if fr then tx, ty = fr.x, fr.y + (MIDY[fr.kind] or 0) * 0.5 * fr.size end
    local vx, vy = E.VCenter(p)
    return math.Clamp(tx - vx, -0.45, 0.45), math.Clamp(ty - vy, -0.45, 0.45), tx, ty
end
function E.CenterAll()
    local d, locked = E.Cur()
    local b1, b2, b3, b4 = SD.Bounds(d)
    if locked or not b1 then return end
    local dx, dy = 0.5 - (b1 + b3) / 2, 0.5 - (b2 + b4) / 2
    -- (1.26.0, the second review) all parts by one step, hidden ones too, as far as all of them fit in the square (each
    -- stopped alone at the edge broke the layout: a hidden part came back off its place)
    E.Step(function(ic)
        local all = {}
        for j = 1, #ic.parts do all[j] = j end
        E.GroupMoveBy(E.GroupStart(ic, all), dx, dy)
    end)
    St.flashX, St.flashY, St.flashUntil = 0, 0, RealTime() + 0.7
    E.SyncSliders()
    E.Head()
end

function E.AddPart(t)
    E.FlushTyped()
    local d, locked = E.Cur()
    if locked or #d.parts >= MAX_PARTS or not NAMES[t] then return end
    local p = ST.NewPart(t)
    if not p then return end
    E.Tag(p)
    E.Step(function(ic)
        if t == "frame" then ic.parts[#ic.parts + 1] = p else table.insert(ic.parts, 1, p) end -- (a frame at the back)
    end)
    St.sel, St.tgt = (t == "frame") and #d.parts or 1, "color"
    E.PickOnly(St.sel) -- (1.26.0, the second review: picked alone, and Shift + click counts from it)
    E.All()
end

--------------------------------------------------------------------------------
-- (1.25.0) PICKING A PART, AND WHAT CAN BE DONE TO IT: the same for its buttons, its right-click menu and the keys
--------------------------------------------------------------------------------
-- Is this part drawn in the preview now (with the voice picked under it)? (The owner: under Normal a click caught a
-- hidden Whisper part, never the Normal one under it.) Only such a part is hit, gets a box and grips, or Ctrl + wheel.
function E.Shown(p, ic)
    return p ~= nil and SD.Shows(p, SD.DrawMode(ic, St.mode, ic.kind == "type")) == true
end
-- the voice mode a part shows in, when only one (1 whisper, 2 normal, 3 shout); nil for Always and for typing icons
function E.ModeOf(ic, p)
    return p ~= nil and ic.kind ~= "type" and SD.WHEN_MODE[p.when] or nil
end
-- Picks part i (its row, the preview, its menu). A part that shows in one voice mode only puts the preview in that
-- mode, so it is in sight (the owner: "Frame 2 is inside the S: move me there"), also when it is picked already.
-- true: something changed.
function E.PickPart(i)
    local ic = E.Cur()
    local p = ic.parts[i]
    if not p then return false end
    local m = E.ModeOf(ic, p)
    local moved = m ~= nil and St.mode ~= m
    if m then St.mode = m end
    local many = #E.Picked(ic) > 1 -- (1.26.0: a plain click on one of several picked parts picks that one alone)
    E.PickOnly(i)
    if St.sel ~= i or many then
        E.Flush()
        St.sel, St.tgt = i, "color"
        E.ShowPicked() -- (1.26.3: the list stays; it made the list again)
        E.Right()
        return true
    end
    if moved then E.Right() end -- (its "Pick Shout under the preview" line goes)
    return moved
end
-- a part found again by its number (E.Tag) after the draft was made again (undo, redo): its place now; nil when it
-- went, also after the server's list changed the icon (E.Sync gives its parts new numbers)
function E.IndexOfId(ic, id)
    if id == nil then return nil end
    for i, q in ipairs(ic.parts) do
        if q._id == id then return i end
    end
    return nil
end

--------------------------------------------------------------------------------
-- (1.26.0, the owner: "possibilities to taking many / all parts and move them at once ... without breaking my already
-- setup": Ctrl + click, Shift + click, a box like on the desktop) SEVERAL PARTS PICKED. St.sel stays the main one (its
-- settings show, ▶ in the list); St.picks holds the numbers (E.Tag) of all picked parts. They count only while they
-- hold the main part: any way of picking one part (a click, + Add a part, a copy, Undo to an older list) leaves just
-- that one. What is done to picked parts (moving, sizing, turning, settings, actions) is done to all of them, also to
-- those of another voice mode, so their layout stays.
--------------------------------------------------------------------------------
-- the picked parts' places in the list, top first: the main one alone when it is the only one; none when none
function E.Picked(ic)
    ic = ic or E.Cur()
    local main = ic.parts[St.sel]
    if not main then return {} end
    local picks = St.picks
    if not (picks and main._id ~= nil and picks[main._id]) then return { St.sel } end
    local out = {}
    for i, q in ipairs(ic.parts) do
        if q._id ~= nil and picks[q._id] then out[#out + 1] = i end
    end
    return out
end
function E.PickedSet(ic)
    local set = {}
    for _, i in ipairs(E.Picked(ic)) do set[i] = true end
    return set
end
function E.Many(ic) return #E.Picked(ic or E.Cur()) > 1 end
-- one part picked (the others let go); St.anchor: the part Shift + click counts from (its number: the review, a place
-- went stale when parts moved)
function E.PickOnly(i)
    local p = E.Cur().parts[i]
    St.picks = {}
    if p and p._id ~= nil then St.picks[p._id] = true end
    St.anchor = p and p._id or nil
end
-- these places picked (add: to those picked already); the main one: main when given and picked, else the one now when
-- it stays picked, else the first. show: (1.26.3) the row the list brings into sight (E.ShowPicked; nil: the main one's,
-- false: none, the list stays where it is)
function E.PickList(list, add, main, show)
    local ic, locked = E.Cur()
    if locked then return end
    local picks = {}
    if add then
        for _, j in ipairs(E.Picked(ic)) do picks[ic.parts[j]._id] = true end
    end
    for _, j in ipairs(list) do
        local q = ic.parts[j]
        if q and q._id ~= nil then picks[q._id] = true end
    end
    local sel = 0
    if main and ic.parts[main] and picks[ic.parts[main]._id] then
        sel = main
    elseif ic.parts[St.sel] and picks[ic.parts[St.sel]._id] then
        sel = St.sel
    else
        for j, q in ipairs(ic.parts) do
            if picks[q._id] then sel = j break end
        end
    end
    E.Flush()
    St.picks, St.sel, St.tgt = picks, sel, "color"
    E.ShowPicked(show) -- (1.26.3: the list stays; it made the list again)
    E.Right()
end
-- Ctrl + click (a row, a part in the preview): that part in or out of the picked ones
function E.TogglePick(i)
    local ic, locked = E.Cur()
    local p = ic.parts[i]
    if not p then return end
    if locked then return E.PickPart(i) end
    local keep, was = {}, false
    for _, j in ipairs(E.Picked(ic)) do
        if j == i then was = true else keep[#keep + 1] = j end
    end
    St.anchor = p._id
    -- (1.26.3, the review) the list stays where it is (it went to the main part's row, maybe far from the click); a part
    -- added from the preview whose row is out of sight: its row comes into sight
    if was then
        if #keep == 0 then return E.PickNone() end
        return E.PickList(keep, false, (St.sel ~= i) and St.sel or nil, false)
    end
    keep[#keep + 1] = i
    local m = E.ModeOf(ic, p) -- (a part of one voice mode puts the preview in its mode, as a click on it)
    if m then St.mode = m end
    E.PickList(keep, false, (St.sel ~= 0) and St.sel or i, i)
end
-- Shift + click: every part from the one clicked before it (St.anchor) to this one; Ctrl + Shift: added to those picked
function E.PickRange(i, add)
    local ic, locked = E.Cur()
    if locked or not ic.parts[i] then return E.PickPart(i) end
    local a = E.IndexOfId(ic, St.anchor)
    if not a then a = (St.sel ~= 0) and St.sel or i end
    local list = {}
    for j = math.min(a, i), math.max(a, i) do list[#list + 1] = j end
    E.PickList(list, add, i)
end
-- Ctrl + A, Pick all: every part of the icon (every voice mode's)
function E.PickAll()
    local ic, locked = E.Cur()
    if locked or #ic.parts == 0 then return end
    local list = {}
    for j = 1, #ic.parts do list[j] = j end
    E.PickList(list, false, (St.sel ~= 0) and St.sel or 1, false) -- (1.26.3, the review: the list stays where it is)
end
function E.PickNone()
    E.Flush()
    St.sel, St.tgt, St.picks = 0, "color", {}
    E.ShowPicked() -- (1.26.3: the list stays; it made the list again)
    E.Right()
end

-- The picked parts as one: their box in the icon's square (left, top, right, bottom around its middle; their turned
-- boxes, also of the parts of another voice mode); their places at a move's start; moved, sized and turned together.
local CORN = {}
function E.GroupBox(ic, list)
    local l, t, r, b
    for _, i in ipairs(list) do
        local q = ic.parts[i] and SD.Corners(ic.parts[i], CORN)
        if q then
            for k = 1, 7, 2 do
                local x, y = q[k] - 0.5, q[k + 1] - 0.5
                l, t = math.min(l or x, x), math.min(t or y, y)
                r, b = math.max(r or x, x), math.max(b or y, y)
            end
        end
    end
    return l, t, r, b
end
function E.GroupStart(ic, list)
    local st = {}
    for _, i in ipairs(list) do
        local q = ic.parts[i]
        if q then st[#st + 1] = { q = q, x = q.x, y = q.y, size = q.size, turn = q.turn or 0 } end
    end
    return st
end
-- how far they can go: the whole group stops where one of them would leave the square (-0.45 .. 0.45)
function E.GroupLimits(st)
    local lox, hix, loy, hiy = -1, 1, -1, 1
    for _, s in ipairs(st) do
        lox, hix = math.max(lox, -0.45 - s.x), math.min(hix, 0.45 - s.x)
        loy, hiy = math.max(loy, -0.45 - s.y), math.min(hiy, 0.45 - s.y)
    end
    return lox, hix, loy, hiy
end
function E.GroupMoveBy(st, dx, dy)
    local lox, hix, loy, hiy = E.GroupLimits(st)
    dx = (lox <= hix) and math.Clamp(dx, lox, hix) or 0
    dy = (loy <= hiy) and math.Clamp(dy, loy, hiy) or 0
    for _, s in ipairs(st) do
        s.q.x = math.Clamp(math.Round((s.x + dx) * 1000) / 1000, -0.45, 0.45)
        s.q.y = math.Clamp(math.Round((s.y + dy) * 1000) / 1000, -0.45, 0.45)
    end
    return dx, dy
end
-- k times as big around (cx, cy), their places too: k stops where one would pass 0.4 - 1.5 or leave the square.
-- (1.26.0, the second review) Also smaller: around a point past the edge (their box's middle, when a part reaches far
-- out from its own middle) the places go towards it, and one would leave the square that way too
function E.GroupScale(st, cx, cy, k)
    local lo, hi = 0, math.huge
    for _, s in ipairs(st) do
        lo, hi = math.max(lo, 0.4 / s.size), math.min(hi, 1.5 / s.size)
        for _, a in ipairs({ { s.x - cx, cx }, { s.y - cy, cy } }) do
            local rel, c = a[1], a[2]
            if rel > 0.0001 then
                hi = math.min(hi, (0.45 - c) / rel)
                if c < -0.45 then lo = math.max(lo, (-0.45 - c) / rel) end
            elseif rel < -0.0001 then
                hi = math.min(hi, (0.45 + c) / -rel)
                if c > 0.45 then lo = math.max(lo, (c - 0.45) / -rel) end
            end
        end
    end
    k = (lo <= hi) and math.Clamp(k, lo, hi) or 1
    for _, s in ipairs(st) do
        s.q.size = math.Clamp(math.Round(s.size * k * 100) / 100, 0.4, 1.5)
        s.q.x = math.Clamp(math.Round((cx + (s.x - cx) * k) * 1000) / 1000, -0.45, 0.45)
        s.q.y = math.Clamp(math.Round((cy + (s.y - cy) * k) * 1000) / 1000, -0.45, 0.45)
    end
    return k
end
-- turned by deg (clockwise on the screen) around (cx, cy): their places go round it, each turns as much. (The review)
-- A turn that would take one of them out of the square is not made (false), so their layout stays, as moving and
-- sizing stop at the edge.
function E.GroupTurn(st, cx, cy, deg)
    local a = math.rad(deg)
    local c, sn = math.cos(a), math.sin(a)
    local to = {}
    for k, s in ipairs(st) do
        local rx, ry = s.x - cx, s.y - cy
        local x = math.Round((cx + rx * c - ry * sn) * 1000) / 1000
        local y = math.Round((cy + rx * sn + ry * c) * 1000) / 1000
        if math.abs(x) > 0.45 or math.abs(y) > 0.45 then return false end
        to[k] = { x, y }
    end
    for k, s in ipairs(st) do
        s.q.x, s.q.y = to[k][1], to[k][2]
        local t = s.turn + deg
        s.q.turn = math.Round(((t + 180) % 360 + 360) % 360 - 180)
    end
    return true
end
-- the value of a field when all these parts have the same one (else nil: "(mixed)")
function E.AllSame(ic, list, key)
    local v
    for n, i in ipairs(list) do
        local x = ic.parts[i][key]
        if n == 1 then v = x elseif x ~= v then return nil end
    end
    return v
end

function E.CenterPicked()
    local p, ic, locked = E.Part()
    if locked or not p then return end
    E.FlushTyped() -- (1.22.0) a typed place or size first, so it can't come back over the new place after
    local list = E.Picked(ic)
    if #list > 1 then
        -- (1.26.0) several: their box's middle to the middle of the frame shown with the main part (not one of them),
        -- or of the square; their layout stays
        local set = E.PickedSet(ic)
        local m = E.ModeOf(ic, p) or SD.DrawMode(ic, St.mode, ic.kind == "type")
        local tx, ty, fr = 0, 0, nil
        for j, q in ipairs(ic.parts) do
            if not fr and not set[j] and q.type == "frame" and SD.Shows(q, m) then fr = q end
        end
        if fr then tx, ty = fr.x, fr.y + (MIDY[fr.kind] or 0) * 0.5 * fr.size end
        local l, t, r, b = E.GroupBox(ic, list)
        if not l then return end
        local st = E.GroupStart(ic, list)
        E.Step(function() E.GroupMoveBy(st, tx - (l + r) / 2, ty - (t + b) / 2) end)
        St.flashX, St.flashY, St.flashUntil = tx, ty, RealTime() + 0.7
        E.SyncSliders()
        return
    end
    local x, y, tx, ty = E.CenterPart(ic, p)
    E.Step(function() p.x, p.y = x, y end)
    St.flashX, St.flashY, St.flashUntil = tx, ty, RealTime() + 0.7
    E.SyncSliders()
end
-- (1.26.0) the picked parts: hidden all when any shows, else all shown (one part: hidden / shown)
function E.HidePart()
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 then return end
    local any = false
    for _, i in ipairs(list) do
        if ic.parts[i].on then any = true end
    end
    E.Step(function()
        for _, i in ipairs(list) do ic.parts[i].on = not any end
    end)
    E.ShowPicked(false) -- (1.26.3, the reviews: the rows show "(hidden)" by themselves; the list stays where it is)
    E.Right()
end
-- a copy of each picked part, in front of it and a little to the side; the copies are picked then
function E.CopyPart()
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 then return end
    E.FlushTyped()
    if #ic.parts + #list > MAX_PARTS then return UI.MenuSound("buttons/button10.wav") end
    local mainId = ic.parts[St.sel] and ic.parts[St.sel]._id
    local copies, mainCopy = {}, nil
    -- (1.26.0, the second review) the copies a little to the side, all by the same step: as far as the whole group fits
    -- in the square (each copy stopped alone at the edge broke their layout)
    local lox, hix, loy, hiy = E.GroupLimits(E.GroupStart(ic, list))
    local ox = (lox <= hix) and math.Clamp(0.05, lox, hix) or 0
    local oy = (loy <= hiy) and math.Clamp(0.05, loy, hiy) or 0
    E.Step(function(d)
        for k = #list, 1, -1 do -- (from the bottom: the places above stay as they are)
            local i = list[k]
            local c = Copy(d.parts[i])
            if d.parts[i]._id == mainId then mainCopy = c end
            E.Tag(c)
            c.name = nil -- (1.24.0) a copy is "Frame 3" until it gets its own name
            c.x, c.y = math.Clamp(c.x + ox, -0.45, 0.45), math.Clamp(c.y + oy, -0.45, 0.45)
            table.insert(d.parts, i, c)
            copies[#copies + 1] = c
        end
    end)
    St.picks = {}
    for _, c in ipairs(copies) do St.picks[c._id] = true end
    St.sel = (mainCopy and E.IndexOfId(ic, mainCopy._id)) or St.sel
    St.anchor = mainCopy and mainCopy._id or St.anchor -- (the second review: Shift + click counts from the copy)
    E.Parts()
    E.Right()
end
function E.ResetPart()
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 then return end
    E.FlushTyped() -- (1.22.0) a typed number first, so it can't come back over the reset after
    E.Step(function()
        for _, i in ipairs(list) do
            local p = ic.parts[i]
            local start
            for _, q in ipairs(ic.start or {}) do
                if q._id == p._id then start = q end
            end
            local def = { x = 0, y = 0, size = 1, sx = 1, sy = 1, turn = 0, flip = false }
            if start then
                for k in pairs(def) do def[k] = start[k] end
            end
            for k, v in pairs(def) do p[k] = v end
        end
    end)
    E.Right()
end
function E.RemovePart()
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 then return end
    E.FlushTyped()
    E.Step(function(d)
        for k = #list, 1, -1 do table.remove(d.parts, list[k]) end
    end)
    St.sel, St.tgt = math.Clamp(list[1], 1, math.max(1, #ic.parts)), "color"
    E.PickOnly(St.sel)
    E.Parts()
    E.Right()
end
-- Shows: always, or in one voice mode only; the preview goes to that mode (as picking such a part does)
function E.SetWhen(v)
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 or ic.kind == "type" or not (v == "always" or SD.WHEN_MODE[v]) then return end
    E.Step(function()
        for _, i in ipairs(list) do ic.parts[i].when = v end -- (1.26.0: every picked part)
    end)
    St.mode = SD.WHEN_MODE[v] or St.mode
    E.ShowPicked(false) -- (1.26.3, the reviews: the rows show their W / N / S by themselves; the list stays where it is)
    E.Right()
end
-- the picked part to place `to` in the list (1: in front), as dragging its row does
function E.MovePart(to)
    local p, ic, locked = E.Part()
    if locked or not p then return end
    to = math.Clamp(to, 1, #ic.parts)
    local from = St.sel
    if to == from then return end
    E.FlushTyped()
    E.Step(function(d)
        local moved = table.remove(d.parts, from)
        table.insert(d.parts, to, moved)
    end)
    St.sel, St.tgt = to, "color"
    E.Parts()
    E.Right()
end
-- (1.26.0) the picked parts as one block to place `to` among the others (1: the top; more than there are: the bottom),
-- in their order: Move to top / bottom, rows dragged. One part: as E.MovePart.
function E.MoveBlock(to)
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 then return end
    if #list == 1 then return E.MovePart(to) end
    E.FlushTyped()
    local mainId = ic.parts[St.sel] and ic.parts[St.sel]._id
    E.Step(function(d)
        local set, moving, rest = {}, {}, {}
        for _, j in ipairs(list) do set[j] = true end
        for j, q in ipairs(d.parts) do
            if set[j] then moving[#moving + 1] = q else rest[#rest + 1] = q end
        end
        local at = math.Clamp(to, 1, #rest + 1)
        for k = #moving, 1, -1 do table.insert(rest, at, moving[k]) end
        for j = 1, #rest do d.parts[j] = rest[j] end
    end)
    St.sel = E.IndexOfId(ic, mainId) or St.sel
    E.ShowPicked(false) -- (1.26.3, the reviews: a block let go at its own place keeps the list where it is; one that moved makes it again)
    E.Right()
end
-- (1.26.0) Ctrl + Up / Down: each picked part a place up (-1) or down (1), where the place isn't another picked one's
-- (a block at the top stays as it is)
function E.ShiftPicked(dir)
    local ic, locked = E.Cur()
    local list = E.Picked(ic)
    if locked or #list == 0 then return end
    if #list == 1 then return E.MovePart(list[1] + dir) end
    E.FlushTyped()
    local mainId = ic.parts[St.sel] and ic.parts[St.sel]._id
    local set = E.PickedSet(ic)
    E.Step(function(d)
        local n = #d.parts
        local from, to, step = (dir < 0) and 2 or (n - 1), (dir < 0) and n or 1, (dir < 0) and 1 or -1
        for j = from, to, step do
            local k = j + dir
            if set[j] and not set[k] then
                d.parts[j], d.parts[k] = d.parts[k], d.parts[j]
                set[j], set[k] = nil, true
            end
        end
    end)
    St.sel = E.IndexOfId(ic, mainId) or St.sel
    E.ShowPicked(false) -- (1.26.3, the reviews: a block already at the edge keeps the list where it is; one that moved makes it again)
    E.Right()
end
-- the picked part a step in the preview (the arrow keys): while the keys go on, one undo step. (1.26.0) Several: all of
-- them, as one (the group stops at the square's edge)
function E.Nudge(dx, dy)
    local p, ic, locked = E.Part()
    if locked or not p then return end
    local list = E.Picked(ic)
    if #list > 1 then
        local st = E.GroupStart(ic, list)
        local lox, hix, loy, hiy = E.GroupLimits(st)
        if math.Clamp(dx, lox, hix) == 0 and math.Clamp(dy, loy, hiy) == 0 then return end
        E.Begin("keys:group")
        E.GroupMoveBy(st, dx, dy)
        E.Changed(ic)
        E.SyncSliders()
        return
    end
    local x = math.Clamp(math.Round((p.x + dx) * 1000) / 1000, -0.45, 0.45)
    local y = math.Clamp(math.Round((p.y + dy) * 1000) / 1000, -0.45, 0.45)
    if x == p.x and y == p.y then return end
    E.Begin("keys:" .. St.sel)
    p.x, p.y = x, y
    E.Changed(ic)
    E.SyncSliders()
end
-- the Part name box, for Rename in the menu
function E.FocusName()
    local tx = U.nameBox
    if IsValid(tx) then tx:RequestFocus() end
end

-- (1.25.0, the owner: "right click for the parts for fast work") A right-click on a part's row picks it (as a click,
-- also its voice mode) and opens what can be done to it. An item finds its part again by number when clicked (the list
-- may have been made again meanwhile: undo, redo) and does nothing when the part or the icon went, or when the server's
-- list changed the icon meanwhile (another admin saved it: new numbers).
-- (1.26.0) A right-click on one of several picked parts keeps them picked: the items act on all of them (picked again by
-- their numbers when clicked). (1.26.0, the owner: "add some icons for the right click") the menus' dark look, an icon
-- on each line and the keys that do the same.
local WHENS = { { "always", "Always" }, { "whisper", "Only while whispering" }, { "normal", "Only at normal voice" }, { "shout", "Only while shouting" } }
function E.PartMenu(i)
    local ic, locked = E.Cur()
    local p = ic.parts[i]
    if not p then return end
    local group = not locked and E.PickedSet(ic)[i] == true and E.Many(ic)
    if not group then E.PickPart(i) end
    if locked then return end -- (a ready icon: picking only)
    local ids, mainId = {}, ic.parts[St.sel] and ic.parts[St.sel]._id
    for _, j in ipairs(E.Picked(ic)) do ids[#ids + 1] = ic.parts[j]._id end
    local function On(fn)
        return function()
            local d, lk = E.Cur()
            if lk or d ~= ic then return end
            local list = {}
            for _, id in ipairs(ids) do
                local at = E.IndexOfId(d, id)
                if at then list[#list + 1] = at end
            end
            if #list == 0 then return end
            if #list == 1 then
                if St.sel ~= list[1] or E.Many(d) then E.PickPart(list[1]) end
            else
                table.sort(list)
                local set = {}
                for _, id in ipairs(ids) do set[id] = true end
                St.picks = set
                St.sel = E.IndexOfId(d, mainId) or list[1]
            end
            fn()
        end
    end
    local Line = UI.MenuLine or function(o) return o end
    local menu = DermaMenu()
    if isfunction(menu.SetSkin) then menu:SetSkin("VoiceStudioMenu") end
    U.partMenu = menu
    local n = #ids
    if group then
        local head = Line(menu:AddOption(n .. " parts picked", function() end), "icon16/shape_group.png", nil, C.sub)
        if IsValid(head) and isfunction(head.SetEnabled) then head:SetEnabled(false) end
        menu:AddSpacer()
    end
    if ic.kind ~= "type" then
        local sub, so = menu:AddSubMenu("Shows")
        if IsValid(sub) and isfunction(sub.SetSkin) then sub:SetSkin("VoiceStudioMenu") end
        Line(so, "icon16/sound.png")
        local when = E.AllSame(ic, E.Picked(ic), "when") -- (the tick: on the one they all have)
        for _, w in ipairs(WHENS) do
            local o = Line(sub:AddOption(w[2], On(function() E.SetWhen(w[1]) end)), nil, nil, (when == w[1]) and C.accent or nil)
            if when == w[1] and IsValid(o) and isfunction(o.SetChecked) then o:SetChecked(true) end
        end
    end
    local anyOn = false
    for _, j in ipairs(E.Picked(ic)) do
        if ic.parts[j].on then anyOn = true end
    end
    Line(menu:AddOption(group and "Copy parts" or "Copy part", On(E.CopyPart)), "icon16/page_copy.png", "Ctrl + D")
    Line(menu:AddOption(anyOn and "Hide" or "Show", On(E.HidePart)), anyOn and "icon16/lightbulb_off.png" or "icon16/lightbulb.png")
    if not group then Line(menu:AddOption("Rename", On(E.FocusName)), "icon16/textfield_rename.png") end
    menu:AddSpacer()
    Line(menu:AddOption("Move to top", On(function() E.MoveBlock(1) end)), "icon16/shape_move_front.png")
    Line(menu:AddOption("Move to bottom", On(function() E.MoveBlock(math.huge) end)), "icon16/shape_move_back.png")
    menu:AddSpacer()
    Line(menu:AddOption("Center", On(E.CenterPicked)), "icon16/shape_align_center.png")
    Line(menu:AddOption(group and "Reset parts" or "Reset part", On(E.ResetPart)), "icon16/arrow_undo.png")
    Line(menu:AddOption("Pick all", function() E.PickAll() end), "icon16/shape_group.png", "Ctrl + A")
    menu:AddSpacer()
    Line(menu:AddOption(group and ("Remove " .. n .. " parts") or "Remove", On(E.RemovePart)), "icon16/delete.png", "Delete", Color(250, 150, 150))
    menu:Open()
end

--------------------------------------------------------------------------------
-- SMALL PANELS
--------------------------------------------------------------------------------
-- A button that looks picked (glow) when on() says so; danger: red, brighter under the mouse
function E.Btn(parent, text, w, h, click, on, danger)
    local b = UI.Button(parent, text, w, h, danger)
    b.vsOff = false
    b.Paint = function(s, bw, bh)
        local col
        if s.vsOff then
            col = Color(33, 38, 49)
        elseif danger then
            col = s:IsHovered() and Color(220, 38, 38) or Color(150, 40, 48)
        elseif on and on() then
            col = C.accent
        else
            col = s:IsHovered() and C.btnHover or C.btn
        end
        draw.RoundedBox(S(6), 0, 0, bw, bh, col)
    end
    b.Think = function(s)
        local lit = on and on() and not s.vsOff
        s:SetTextColor(s.vsOff and C.dim or (lit and ON_ACCENT or C.text))
    end
    b.DoClick = function(s)
        if s.vsOff then return UI.MenuSound("buttons/button10.wav") end
        UI.Click()
        click(s)
    end
    return b
end

-- Lines of text docked at the top that grow to fit their width; text may be a function (read when laid out)
function E.Text(parent, text, font, col, margin)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:DockMargin(0, margin or 0, 0, S(4))
    p.lines, p.vsLast = {}, false
    p.PerformLayout = function(s, w)
        local t = isfunction(text) and text() or text
        s.lines = UI.Wrap(t or "", font or "VS_Txt", math.max(S(40), w))
        local want = (t == "" and 0 or math.max(1, #s.lines)) * UI.LineH(font or "VS_Txt")
        if s:GetTall() ~= want then
            s:SetTall(want)
            s:InvalidateParent(true) -- (1.22.1: at once, see E.FitTall)
        end
    end
    p.Paint = function(s)
        local c = isfunction(col) and col() or col or C.sub
        for i, l in ipairs(s.lines) do draw.SimpleText(l, font or "VS_Txt", 0, (i - 1) * UI.LineH(font or "VS_Txt"), c) end
    end
    p.Think = function(s)
        if isfunction(text) then
            local t = text()
            if t ~= s.vsLast then
                s.vsLast = t
                s:InvalidateLayout()
            end
        end
    end
    return p
end

-- Children laid out left to right, in rows; it grows to fit them
function E.Flow(parent, gap)
    local f = vgui.Create("DPanel", parent)
    f:Dock(TOP)
    f:DockMargin(0, 0, 0, S(6))
    f.Paint = function() end
    f.PerformLayout = function(s, w)
        local g = gap or S(6)
        local x, y, rowH = 0, 0, 0
        for _, k in ipairs(s:GetChildren()) do
            -- (1.22.1) a child removed in this frame (Clear before new tiles) is still listed until the next frame: it
            -- takes no place, or the new tiles stood to the right of an empty gap
            if not k:IsMarkedForDeletion() then
                local kw, kh = k:GetWide(), k:GetTall()
                if x > 0 and x + kw > w then x, y, rowH = 0, y + rowH + g, 0 end
                k:SetPos(x, y)
                x = x + kw + g
                rowH = math.max(rowH, kh)
            end
        end
        local want = math.max(1, y + rowH)
        if s:GetTall() ~= want then
            s:SetTall(want)
            local par = s:GetParent()
            if IsValid(par) then par:InvalidateLayout(true) end -- (1.22.1: at once, see E.FitTall)
        end
    end
    -- (1.22.1) and again when a child is really gone, as GMod's DListLayout does
    f.OnChildRemoved = function(s) s:InvalidateLayout() end
    return f
end

-- A row: a label on the left, a control filling the rest
function E.Row(parent, label, h)
    local r = vgui.Create("DPanel", parent)
    r:Dock(TOP)
    r:DockMargin(0, 0, 0, S(6))
    r:SetTall(h or S(30))
    r.vsLabelW = S(96)
    r.Paint = function(s, w, hh)
        if label then draw.SimpleText(UI.FitText(label, "VS_Txt", s.vsLabelW - S(6)), "VS_Txt", 0, hh / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    return r
end

-- A list of the editor opens (its box's OnMenuOpened): (1.25.0) the keys wait while it is open (U.listMenu); (1.26.0)
-- it gets the menus' dark look, and E.Think closes it when the page scrolls under it (U.listBox)
function E.ListOpened(cb, menu)
    U.listMenu, U.listBox = menu, cb
    if UI.ListLook then UI.ListLook(cb, menu) end
end
function E.Combo(parent, label, choices, current, pick)
    local r = E.Row(parent, label)
    local cb = vgui.Create("DComboBox", r)
    cb:SetFont("VS_Txt")
    cb:SetSortItems(false)
    cb.OnMenuOpened = E.ListOpened
    for _, c in ipairs(choices) do cb:AddChoice(c[2], c[1], c[1] == current) end
    cb.OnSelect = function(_, _, _, value)
        if value ~= nil then pick(value) end
    end
    r.PerformLayout = function(s, w, h)
        cb:SetPos(s.vsLabelW, 0)
        cb:SetSize(w - s.vsLabelW, h)
    end
    return cb
end

-- A slider for one of the part's numbers, with the number box and a reset (↺); deg: shown as degrees
function E.Slider(parent, label, key, lo, hi, decimals, reset)
    local r = E.Row(parent, label)
    local mine = E.Part() -- (1.22.0) the part this row is for: a late commit of its box never lands on another part
    local sl = vgui.Create("DNumSlider", r)
    sl:SetMin(lo)
    sl:SetMax(hi)
    sl:SetDecimals(decimals)
    sl.Label:SetVisible(false)
    sl.PerformLayout = function(s) s.Label:SetWide(0) end
    local step = (decimals == 0) and 1 or 0.01
    local showKept = UI.TypedOnEnter(sl, decimals, (decimals == 0) and "-180" or "-0.45", step, S(52))
    sl.TextArea:SetFont("VS_Txt")
    sl.TextArea:SetTextColor(C.text)
    sl.TextArea.vsCommit = true -- (1.22.0: E.FlushTyped takes a typed number before a click moves on)
    sl.Slider.Knob:SetSize(S(14), S(14))
    sl.vsKey, sl.syncing = key, false
    -- (1.22.0) left alone only while its bar or knob is dragged, no longer while its number box has the keyboard: a
    -- newer change (the wheel, a reset) then moves the slider, and a number typed before it doesn't come back when the
    -- box is left (TypedOnEnter keeps a typed number only while the slider has the value it had when typing began).
    -- GMod doesn't write a box that has the keyboard, so the typing isn't disturbed.
    sl.Sync = function(s)
        local p = E.Part()
        if not p or s.Slider:IsEditing() then return end
        local v = tonumber(p[key]) or 0
        if math.abs((tonumber(s:GetValue()) or 0) - v) < 0.0001 then return end
        s.syncing = true
        s:SetValue(v)
        s.syncing = false
    end
    sl.OnValueChanged = function(s, v)
        if s.syncing then return end
        local p, d, locked = E.Part()
        if not p or locked or p ~= mine then return end
        v = math.Clamp(math.Round((tonumber(v) or 0) / step) * step, lo, hi)
        showKept(v)
        if p[key] == v then return end
        E.Begin(key .. ":" .. St.sel)
        p[key] = v
        E.Changed(d)
    end
    local rs = E.Btn(r, "↺", S(28), S(26), function()
        E.FlushTyped() -- (1.22.0) a number typed in the box first (as Center does): it can't come back over the reset
        E.Step(function(ic) ic.parts[St.sel][key] = reset end)
        E.SyncSliders()
    end)
    rs:SetTooltip("Back to " .. tostring(reset))
    r.PerformLayout = function(s, w, h)
        sl:SetPos(s.vsLabelW, 0)
        sl:SetSize(w - s.vsLabelW - S(34), h)
        rs:SetPos(w - S(28), math.floor((h - S(26)) / 2))
    end
    U.sliders[#U.sliders + 1] = sl
    sl:Sync()
    return sl
end
function E.SyncSliders()
    for _, s in ipairs(U.sliders or {}) do
        if IsValid(s) then s:Sync() end
    end
end

--------------------------------------------------------------------------------
-- THE PAGE (1.22.1): cards under each other in one page that scrolls, each card and column as tall as what is in it
--------------------------------------------------------------------------------
-- How tall a card or a column is: its shown children (all docked at the top) with their margins, and its own padding
-- (vsPad: left, top, right, bottom). Only a new height is set, and only then is the parent laid out again, at once
-- (InvalidateParent(true); GMod's own guard stops it coming back): a new height reaches the page in the same frame, so
-- the cards under it don't jump or overlap for a few frames after each change. A child on its way out (Clear) counts no
-- more. (1.22.2) alone: a panel that floats over the page (Custom color): its parent isn't laid out again.
function E.FitTall(s, alone)
    local pad = s.vsPad
    local hgt = pad and (pad[2] + pad[4]) or 0
    for _, k in ipairs(s:GetChildren()) do
        if k:IsVisible() and not k:IsMarkedForDeletion() then
            local _, t, _, b = k:GetDockMargin()
            hgt = hgt + k:GetTall() + (t or 0) + (b or 0)
        end
    end
    if s:GetTall() ~= hgt then
        s:SetTall(hgt)
        if not alone then s:InvalidateParent(true) end
    end
end

-- A card of the page, docked under the one before it (top: the gap above it)
function E.Card(parent, top)
    local c = vgui.Create("DPanel", parent)
    c:Dock(TOP)
    c:DockMargin(0, top, S(6), 0) -- (a little room before the page's scroll bar)
    c.vsPad = { S(12), S(10), S(12), S(12) }
    c:DockPadding(c.vsPad[1], c.vsPad[2], c.vsPad[3], c.vsPad[4])
    c.Paint = function(_, w, h) draw.RoundedBox(S(8), 0, 0, w, h, C.panel) end
    c.PerformLayout = function(s) E.FitTall(s) end
    return c
end

-- A column of the editor: placed by its parent, as tall as what is in it
function E.Col(parent)
    local c = vgui.Create("DPanel", parent)
    c.vsPad = false
    c.Paint = function() end
    c.PerformLayout = function(s) E.FitTall(s) end
    return c
end

-- (1.22.1) The editor's three columns side by side, placed here (not docked): Parts; the preview's column as wide as
-- the preview square: S(300) while the settings keep at least S(320), giving way down to S(220); the settings take the
-- rest. Each column is as tall as what is in it and the body as tall as the tallest: the page scrolls, and (1.24.0) the
-- parts list inside its column, so Try it in game and every setting are always shown whole. (1.24.0, the owner: "the
-- right side has a lot of space") Parts get a quarter of the width, S(216) - S(320), while the settings keep S(420).
function E.Cols(s, w)
    local g = S(12)
    local pw = math.Clamp(math.min(math.floor(w * 0.25), w - S(300) - 2 * g - S(420)), S(216), S(320))
    local side = math.Clamp(w - pw - 2 * g - S(320), S(220), S(300))
    U.parts:SetPos(0, 0)
    U.parts:SetWide(pw)
    U.mid:SetPos(pw + g, 0)
    U.mid:SetWide(side)
    U.right:SetPos(pw + side + 2 * g, 0)
    U.right:SetWide(math.max(S(120), w - pw - side - 2 * g))
    local hgt = math.max(U.parts:GetTall(), U.mid:GetTall(), U.right:GetTall())
    if s:GetTall() ~= hgt then
        s:SetTall(hgt)
        s:InvalidateParent(true)
    end
end

-- (1.22.1) A part of the page made again (E.All, E.Head, E.Parts, E.Right, E.Tiles) gets its sizes over the next
-- frames: for a moment the page is shorter, and GMod's scroll bar moves up (or to the top) at once and stays there, so
-- the page jumped away from where you worked. The page keeps at least its height of now for half a second
-- (E.HoldScroll); E.Think lets go after.
function E.Hold()
    local sc = U.scroll
    if not IsValid(sc) then return end
    U.hold = { h = sc:GetCanvas():GetTall(), untilT = RealTime() + 0.5 }
end
-- the page's own sizing (GMod's DScrollPanel:Rebuild sizes its canvas to its children), not lower than E.Hold's height
function E.HoldScroll(sc)
    sc.Rebuild = function(s)
        local cv = s:GetCanvas()
        cv:SizeToChildren(false, true)
        local hold = U.hold
        if hold and RealTime() < hold.untilT and cv:GetTall() < hold.h then cv:SetTall(hold.h) end
    end
end

-- (1.22.1) The tiles' width: every ready icon's name whole on at most two lines under its picture (each name at its
-- best place to break, as UI.Wrap breaks it, S(4) on each side). 1.22.0's S(68) cut them: "Studio b...", "Microph...".
function E.TileW()
    local need = S(76)
    for _, r in ipairs(SD.READY) do
        local words = string.Explode(" ", r.name)
        local best = UI.TextW("VS_Bdg", r.name)
        for k = 1, #words - 1 do
            best = math.min(best, math.max(UI.TextW("VS_Bdg", table.concat(words, " ", 1, k)), UI.TextW("VS_Bdg", table.concat(words, " ", k + 1))))
        end
        need = math.max(need, best)
    end
    return need + S(8)
end
-- a tile: the square picture (at most S(80)), then two lines for the name
function E.TileH() return S(4) + math.min(U.tileW - S(8), S(80)) + S(2) + 2 * UI.LineH("VS_Bdg") + S(4) end
-- a tile's name on at most two lines; only a longer name (one of yours) ends in "..."
function E.NameLines(name, maxW)
    local lines = UI.Wrap(name, "VS_Bdg", maxW)
    if #lines > 2 then lines = { lines[1], table.concat(lines, " ", 2) } end
    for i, l in ipairs(lines) do lines[i] = UI.FitText(l, "VS_Bdg", maxW) end
    return lines
end

-- (1.22.1) The head across the editor: its controls on one line when they fit (the right ones at the right end), else
-- the right ones on a line of their own (left ones that don't fit wrap too); the icon's state line under them. The
-- head is as tall as its lines.
function E.HeadLayout(s, w, items, BH)
    local g, x, n = S(8), 0, 1
    for _, e in ipairs(items) do
        if not e.right then
            local pw = e.p:GetWide()
            if x > 0 and x + pw > w then x, n = 0, n + 1 end
            e.x, e.n = x, n
            x = x + pw + g
        end
    end
    local rw = -g
    for _, e in ipairs(items) do
        if e.right then rw = rw + e.p:GetWide() + g end
    end
    if rw > 0 then
        if x > 0 and x + rw > w then x, n = 0, n + 1 end
        local rx = w - rw
        for _, e in ipairs(items) do
            if e.right then
                e.x, e.n = rx, n
                rx = rx + e.p:GetWide() + g
            end
        end
    end
    for _, e in ipairs(items) do e.p:SetPos(e.x, (e.n - 1) * (BH + S(6)) + math.floor((BH - e.p:GetTall()) / 2)) end
    local hgt = n * BH + (n - 1) * S(6) + S(6) + H("VS_Bdg") + S(4)
    if s:GetTall() ~= hgt then
        s:SetTall(hgt)
        s:InvalidateParent(true)
    end
end

-- (1.26.3, the owner after trying 1.26.2: "maybe add those examples inside the 'your icons' so they may delete those
-- examples"; of three ways, their pick: a hide button) The Examples line: its text, and at its right "✕ Hide examples";
-- hidden: "Examples hidden on this PC" and "Show examples". Kept on this PC (a cookie, like Tips). The examples stay out
-- of the server's icons either way: nothing is sent, and players never see them.
function E.ExLine(parent)
    local line = vgui.Create("DPanel", parent)
    line:Dock(TOP)
    line:DockMargin(0, S(4), 0, S(4))
    local bh = H("VS_Bdg") + S(8)
    line:SetTall(bh)
    line.lines = {}
    local b = E.Btn(line, "✕ Hide examples", nil, bh, function() E.SetExamplesHidden(not St.exHidden) end)
    line.vsBtn = b
    -- (the review: one tooltip for both words, as Tips and Pause have: GMod makes a tooltip's box once, when the mouse
    -- comes onto the button, so after a click the old words stayed until the mouse left it)
    b:SetTooltip("Hides or shows the two examples on this PC. Players never see them either way.")
    -- the button's words by St.exHidden (from the start, and again when it changes)
    local function Words()
        local hidden = St.exHidden == true
        local label = hidden and "Show examples" or "✕ Hide examples"
        if line.vsLabel == label then return hidden end
        line.vsLabel = label
        b:SetText(label)
        b:SetWide(UI.TextW("VS_Bdg", label) + S(28))
        return hidden
    end
    Words()
    -- the text wraps in what the button leaves
    line.PerformLayout = function(s, w)
        local hidden = Words()
        b:SetPos(math.max(0, w - b:GetWide()), 0)
        local t = hidden and "Examples hidden on this PC" or "Examples: one look for each voice (Whisper / Normal / Shout under the preview)"
        s.lines = UI.Wrap(t, "VS_Bdg", math.max(S(40), w - b:GetWide() - S(8)))
        local want = math.max(bh, #s.lines * UI.LineH("VS_Bdg"))
        if s:GetTall() ~= want then
            s:SetTall(want)
            s:InvalidateParent(true) -- (at once, see E.FitTall)
        end
    end
    line.Paint = function(s, _, h)
        local lh = UI.LineH("VS_Bdg")
        local y0 = math.max(0, math.floor((h - #s.lines * lh) / 2))
        for i, l in ipairs(s.lines) do draw.SimpleText(l, "VS_Bdg", 0, y0 + (i - 1) * lh, C.dim) end
    end
    return line
end
-- hides or shows the examples (kept on this PC); an example looked at when they are hidden: the first ready icon.
-- (The review) Also one only remembered (St.ready: looked at before Make a copy, + New icon or one of Your icons): when
-- the icon on screen goes (Delete, the server's list), the editor falls back to St.ready, and showed the hidden example.
function E.SetExamplesHidden(hide)
    St.exHidden = hide == true
    cookie.Set("voice_studio_icon_examples", St.exHidden and "0" or "1")
    E.Hold()
    E.ReadyShown() -- (1.27.3: the examples' row, unless the whole card is hidden)
    if IsValid(U.exLine) then U.exLine:InvalidateLayout() end
    if IsValid(U.ready) then U.ready:InvalidateLayout() end
    if St.exHidden then
        local cur, locked = E.Cur()
        if locked and cur.example then
            E.Pick("ready", 1)
        elseif SD.READY[St.ready] and SD.READY[St.ready].example then
            St.ready = 1
        end
    end
end

-- (1.27.3, the owner: "About the ready icons. Maybe make it possible to hide it and be remembered") The Ready icons
-- card's first line: its title, and at its right "Hide ready icons"; hidden: "Ready icons (16): hidden on this PC" and
-- "Show ready icons", the rest of the card (Talking, Typing, the examples) out of sight. Kept on this PC (a cookie, as the
-- examples). Words only on the button ("✕" may draw as a box in the game's fonts). The icon in the editor stays as it is:
-- a ready icon there still has Make a copy. Players see nothing of it.
function E.ReadyLine(parent, n)
    local line = vgui.Create("DPanel", parent)
    line:Dock(TOP)
    line:DockMargin(0, 0, 0, S(4))
    local bh = H("VS_Bdg") + S(8)
    line:SetTall(bh)
    line.lines = {}
    local b = E.Btn(line, "Hide ready icons", nil, bh, function() E.SetReadyHidden(not St.readyHidden) end)
    line.vsBtn = b
    -- (one tooltip for both words, as Hide examples has)
    b:SetTooltip("Hides or shows the ready icons and the examples here, on this PC only. Nothing changes for players.")
    local function Words()
        local hidden = St.readyHidden == true
        local label = hidden and "Show ready icons" or "Hide ready icons"
        if line.vsLabel == label then return hidden end
        line.vsLabel = label
        b:SetText(label)
        b:SetWide(UI.TextW("VS_Bdg", label) + S(28))
        return hidden
    end
    Words()
    -- the title wraps in what the button leaves
    line.PerformLayout = function(s, w)
        local hidden = Words()
        b:SetPos(math.max(0, w - b:GetWide()), 0)
        local t = "Ready icons (" .. n .. "): " .. (hidden and "hidden on this PC" or "click one, then Make a copy to change it")
        s.lines = UI.Wrap(t, "VS_Lbl", math.max(S(40), w - b:GetWide() - S(8)))
        local want = math.max(bh, #s.lines * UI.LineH("VS_Lbl"))
        if s:GetTall() ~= want then
            s:SetTall(want)
            s:InvalidateParent(true) -- (at once, see E.FitTall)
        end
    end
    line.Paint = function(s, _, h)
        local lh = UI.LineH("VS_Lbl")
        local y0 = math.max(0, math.floor((h - #s.lines * lh) / 2))
        for i, l in ipairs(s.lines) do draw.SimpleText(l, "VS_Lbl", 0, y0 + (i - 1) * lh, C.text) end
    end
    return line
end
-- what of the Ready icons card shows: only its first line while hidden; else all of it, the examples' row as their own
-- Hide left it
function E.ReadyShown()
    local card = U.ready
    if not IsValid(card) then return end
    for _, k in ipairs(card:GetChildren()) do
        if k ~= U.readyLine then
            local show = St.readyHidden ~= true
            if k == U.exFlow then show = show and not St.exHidden end
            if k:IsVisible() ~= show then k:SetVisible(show) end
        end
    end
end
-- hides or shows the ready icons (kept on this PC)
function E.SetReadyHidden(hide)
    St.readyHidden = hide == true
    cookie.Set("voice_studio_icon_ready", St.readyHidden and "0" or "1")
    E.Hold()
    E.ReadyShown()
    if IsValid(U.readyLine) then U.readyLine:InvalidateLayout() end
    if IsValid(U.ready) then U.ready:InvalidateLayout() end
end

--------------------------------------------------------------------------------
-- THE TAB
--------------------------------------------------------------------------------
function SM.Build(page)
    UI, C, S, H = VS.UI, VS.UI.C, VS.UI.S, VS.UI.H
    U = { page = page, sliders = {} }
    SM.U = U
    page.Think = function() E.Think() end
    -- (1.22.2) a new tab starts with Custom color closed; Pause as it was left on this PC
    St.pop = false
    if St.still == nil then St.still = cookie.GetNumber("voice_studio_icon_still", 0) == 1 end
    -- (1.25.0) Try it in game: 10 s, 30 s or until Esc (0), as last picked on this PC; tiles closed
    if St.tryFor == nil then
        local f = cookie.GetNumber("voice_studio_try_for", 10)
        St.tryFor = (f == 30 or f == 0) and f or 10
    end
    St.tiles = nil
    -- (1.26.1, the owner: "the tips ... way too big ... a button for showing the tips") the help lines, hidden until
    -- the Tips button shows them; kept on this PC
    if St.tips == nil then St.tips = cookie.GetNumber("voice_studio_icon_tips", 0) == 1 end
    -- (the review) a try still running while the editor is made again ends now: cl_menu.lua's Rescale (a new text size
    -- or screen size) makes a hidden editor again shown, and an "Until Esc" try would go on behind it
    if VS.StudioTry and RealTime() < VS.StudioTry.untilT then VS.StopStudioTry() end

    -- (1.22.1) One page that scrolls (1.22.0's four columns were too crowded: names cut, Try it in game below the
    -- column's end, the colours only after scrolling the settings). (1.25.0) The wheel scrolls it everywhere, also
    -- over the preview; Ctrl + wheel there sizes the picked part.
    local sc = vgui.Create("DScrollPanel", page)
    sc:Dock(FILL)
    U.scroll = sc
    E.HoldScroll(sc)
    U.tileW = E.TileW()
    local gap = S(10)

    -- 1. the ready icons, every name whole
    local ready = E.Card(sc, 0)
    U.ready = ready
    local nReady, nEx = 0, 0
    for _, r in ipairs(SD.READY) do
        if r.example then nEx = nEx + 1 else nReady = nReady + 1 end
    end
    -- (1.27.3) its title with Hide ready icons / Show ready icons at its right (E.ReadyLine), hidden as left on this PC
    if St.readyHidden == nil then St.readyHidden = cookie.GetNumber("voice_studio_icon_ready", 1) == 0 end
    U.readyLine = E.ReadyLine(ready, nReady)
    E.Text(ready, "Talking", "VS_Bdg", C.dim)
    local talkFlow = E.Flow(ready)
    E.Text(ready, "Typing", "VS_Bdg", C.dim, S(4))
    local typeFlow = E.Flow(ready)
    -- (1.26.1, the owner: "some kind of funny example ... so they can have some ideas") examples of what parts can do:
    -- locked like the ready icons (Make a copy to play with one); players never pick them
    local exFlow = typeFlow
    if nEx > 0 then
        -- (1.26.3) their line, with Hide examples / Show examples at its right (E.ExLine), hidden as left on this PC
        if St.exHidden == nil then St.exHidden = cookie.GetNumber("voice_studio_icon_examples", 1) == 0 end
        U.exLine = E.ExLine(ready)
        exFlow = E.Flow(ready)
    end
    exFlow:DockMargin(0, 0, 0, 0)
    U.exFlow = (nEx > 0) and exFlow or nil
    for i, r in ipairs(SD.READY) do E.Tile(r.example and exFlow or ((r.kind == "type") and typeFlow or talkFlow), "ready", i) end
    E.ReadyShown() -- (1.27.3: all of it, or its first line only; 1.26.3 - 1.27.2: the examples' row)

    -- 2. the editor: its head across the top, then Parts | the preview | the picked part's settings (E.Cols)
    local ed = E.Card(sc, gap)
    U.editor = ed
    local head = vgui.Create("DPanel", ed)
    head:Dock(TOP)
    head:DockMargin(0, 0, 0, S(10))
    head:SetTall(S(30) + S(6) + H("VS_Bdg") + S(4))
    head.Paint = function() end
    U.head = head
    local body = vgui.Create("DPanel", ed)
    body:Dock(TOP)
    body.Paint = function() end
    body.PerformLayout = function(s, w) E.Cols(s, w) end
    U.parts = E.Col(body)
    U.mid = E.Col(body)
    U.right = E.Col(body)
    E.BuildMid(U.mid)

    -- 3. Your icons: one line of title, filter, Find by name and Paste code (wrapping when narrow), then the tiles.
    -- (1.22.2: 1.22.1's colours card between them is gone: the colour is in the settings, Custom color over them)
    local mine = E.Card(sc, gap)
    U.mineCard = mine
    local bar = E.Flow(mine, S(8))
    local title = vgui.Create("DPanel", bar)
    title:SetSize(S(10), S(30))
    title.vsText = ""
    title.Paint = function(s, _, h) draw.SimpleText(s.vsText, "VS_Lbl", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    title.Think = function(s)
        local t = "Your icons (" .. E.Count() .. " / " .. MAX_ICONS .. ")"
        if t == s.vsText then return end
        s.vsText = t
        s:SetWide(UI.TextW("VS_Lbl", t) + S(10))
        s:InvalidateParent()
    end
    local seg = vgui.Create("DPanel", bar)
    seg.Paint = function() end
    local fx = 0
    for _, f in ipairs({ { "all", "All" }, { "talk", "Talking" }, { "type", "Typing" } }) do
        local fb = E.Btn(seg, f[2], S(78), S(30), function()
            St.filt = f[1]
            E.Tiles()
        end, function() return St.filt == f[1] end)
        fb:SetPos(fx, 0)
        fx = fx + S(78) + S(4)
    end
    seg:SetSize(fx - S(4), S(30))
    local find = vgui.Create("DTextEntry", bar)
    find:SetSize(S(200), S(30))
    find:SetFont("VS_Txt")
    find:SetPlaceholderText("Find by name")
    find:SetText(St.find)
    find.OnChange = function(s)
        St.find = string.lower(string.Trim(s:GetValue() or ""))
        E.Tiles()
    end
    local pasteBtn = E.Btn(bar, "Paste code", nil, S(30), function()
        U.textWin = UI.TextWindow("Paste an icon code", "Paste a code from Copy code (Ctrl + V), here or from another server. It becomes a new icon under Your icons.", "", true, {
            { "ADD ICON", function(text) return E.PasteCode(text) end, C.accent },
            { "CANCEL" } })
    end)
    pasteBtn:SetTooltip("Add an icon from a code (Copy code makes one)")
    U.mine = E.Flow(mine)
    U.mine:DockMargin(0, S(4), 0, 0)
    -- (1.26.3) an example still looked at while the examples are hidden: the first ready icon instead
    if St.exHidden then
        local cur, locked = E.Cur()
        if locked and cur.example then return E.Pick("ready", 1) end
    end
    E.All()
end

function E.All()
    if not IsValid(U.page) then return end
    E.Hold()
    E.Tiles()
    E.Head()
    E.Parts()
    E.Right()
end

-- A tile of an icon: it moves like above a head, its name under it (yours: Talk / Type, and a dot while not saved)
function E.Tile(parent, grp, key)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetSize(U.tileW, E.TileH())
    b.vsName, b.vsNameW, b.vsLines = false, 0, {}
    b.Paint = function(s, w, h)
        local o
        if grp == "ready" then o = SD.READY[key] else o = St.drafts[key] or VS.CustomIcon(key) end
        if not o then return end
        local cur = St.grp == grp and ((grp == "ready" and St.ready == key) or (grp == "mine" and St.key == key))
        draw.RoundedBox(S(8), 0, 0, w, h, cur and C.accent or (s:IsHovered() and C.btnHover or C.btn))
        local m = S(4)
        local side = math.min(w - m * 2, S(80))
        local px = math.floor((w - side) / 2)
        draw.RoundedBox(S(6), px, m, side, side, PREVIEW_BG)
        E.DrawFit(o, px, m, side, s, 0.72)
        -- (1.22.1) the name on up to two lines under the picture, the ready icons' always whole (E.TileW)
        if s.vsName ~= o.name or s.vsNameW ~= w then s.vsName, s.vsNameW, s.vsLines = o.name, w, E.NameLines(o.name, w - S(8)) end
        for i, l in ipairs(s.vsLines) do
            draw.SimpleText(l, "VS_Bdg", w / 2, m + side + S(2) + (i - 1) * UI.LineH("VS_Bdg"), cur and ON_ACCENT or C.text, TEXT_ALIGN_CENTER)
        end
        if grp == "mine" then
            local talk = o.kind ~= "type"
            local tag = (o.kind == "both") and "Both" or (talk and "Talk" or "Type")
            surface.SetFont("VS_Bdg")
            local tw, th = surface.GetTextSize(tag)
            local rx = px + side
            draw.RoundedBox(S(3), rx - tw - S(6), m + side - th - S(2), tw + S(4), th, Color(40, 48, 64, 235))
            draw.SimpleText(tag, "VS_Bdg", rx - S(4), m + side - th - S(2), talk and Color(125, 211, 252) or Color(252, 211, 77), TEXT_ALIGN_RIGHT)
            if o.keyNow and (E.Dirty(o) or o.id == "") then draw.SimpleText("●", "VS_Bdg", rx - S(3), m, C.amber, TEXT_ALIGN_RIGHT) end
        end
    end
    b.DoClick = function()
        UI.Click()
        E.Pick(grp, key)
    end
    b.DoRightClick = b.DoClick
    return b
end

-- Draws an icon in the middle of a square (a tile), as big as fits
function E.DrawFit(ic, x, y, side, pnl, fill)
    local typing = ic.kind == "type"
    local fw, fh = SD.Fit(ic, SD.DrawMode(ic, 2, typing)) -- (1.24.0: as SD.DrawIcon places it, at normal voice)
    if not fw then return end
    local bw, bh = math.max(0.05, fw), math.max(0.05, fh)
    local size = math.min(side * fill / (2 * bw), side * fill / (2 * bh))
    local ox, oy = pnl:LocalToScreen(0, 0)
    SD.DrawIcon(ic, x + side / 2, y + side / 2 + bh * size, size, typing and 0 or E.Loud(), 1, 2, LocalPlayer(), ox, oy, typing, E.Clock(), St.still)
end

-- Your icons (made again when the list changes: a new icon, the filter, the server's list)
function E.Tiles()
    local f = U.mine
    if not IsValid(f) then return end
    E.Hold()
    f:Clear()
    local n = 0
    for _, o in ipairs(E.Mine()) do
        local key = o.key or o.id
        local isCur = St.grp == "mine" and St.key == key
        local fits = St.filt == "all" or o.kind == St.filt or o.kind == "both"
        if isCur or (fits and (St.find == "" or string.find(string.lower(o.name), St.find, 1, true))) then
            E.Tile(f, "mine", key)
            n = n + 1
        end
    end
    if n == 0 and E.Count() > 0 then
        local none = vgui.Create("DPanel", f)
        none:SetSize(S(120), S(30))
        none.Paint = function(_, w, h) draw.SimpleText("No icon matches", "VS_Txt", 0, h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    local add = vgui.Create("DButton", f)
    add:SetText("")
    add:SetSize(U.tileW, E.TileH())
    add:SetTooltip("A new icon (a Studio bubble to start from)")
    add.Paint = function(s, w, h)
        local full = E.Count() >= MAX_ICONS
        draw.RoundedBox(S(8), 0, 0, w, h, (s:IsHovered() and not full) and C.btnHover or C.btn)
        local m = S(4)
        local side = math.min(w - m * 2, S(80))
        local px = math.floor((w - side) / 2)
        surface.SetDrawColor(90, 102, 124)
        surface.DrawOutlinedRect(px, m, side, side)
        draw.SimpleText("+", "VS_Big", w / 2, m + side / 2, full and C.dim or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(full and (MAX_ICONS .. " at most") or "New icon", "VS_Bdg", w / 2, m + side + S(2), full and C.dim or C.text, TEXT_ALIGN_CENTER)
    end
    add.DoClick = function()
        local typing = St.filt == "type"
        for _, r in ipairs(SD.READY) do
            if r.style == "bubble" and r.kind == (typing and "type" or "talk") then return E.NewIcon("New icon", r.kind, Copy(r.parts)) end
        end
    end
    f:InvalidateLayout()
end

--------------------------------------------------------------------------------
-- THE HEAD: name, For, Undo / Redo, Copy code, Tips, Start over, Save, Delete, and the icon's last line
--------------------------------------------------------------------------------
-- (1.26.1, the owner: "the tips ... way too big ... making a button for the showing the tips") Tips shows or hides the
-- help lines under the preview, under the parts and in the settings (lit while shown; kept on this PC)
function E.TipsBtn(hd, BH)
    local b = E.Btn(hd, "Tips", nil, BH, function()
        St.tips = not St.tips
        cookie.Set("voice_studio_icon_tips", St.tips and "1" or "0")
        E.All()
    end, function() return St.tips == true end)
    b:SetTooltip("Shows or hides the help lines under the preview, the parts and the settings")
    return b
end
function E.Head()
    local hd = U.head
    if not IsValid(hd) then return end
    E.Hold()
    hd:Clear()
    local ic, locked = E.Cur()
    local BH = S(30)
    -- left to right; right: in the group at the right end. (1.22.1) One list: E.HeadLayout puts it on one line when the
    -- editor is wide enough, else on two
    local items = {}
    local function Add(p, right)
        items[#items + 1] = { p = p, right = right, x = 0, n = 1 }
        return p
    end
    if locked then
        local title = vgui.Create("DPanel", hd)
        title:SetSize(S(10), BH)
        local what = (ic.example and "example (" or "ready icon (") .. ((ic.kind == "type") and "typing" or "talking") .. ")" -- (1.26.1)
        title.Paint = function(s, w, h)
            draw.SimpleText(ic.name, "VS_Lbl", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(what, "VS_Bdg", UI.TextW("VS_Lbl", ic.name) + S(10), h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        title:SetWide(UI.TextW("VS_Lbl", ic.name) + S(10) + UI.TextW("VS_Bdg", what) + S(8))
        Add(title)
        local full = E.Count() >= MAX_ICONS
        local cp = E.Btn(hd, full and (MAX_ICONS .. " icons at most") or "Make a copy", nil, BH, function()
            E.NewIcon(string.sub(ic.name .. " copy", 1, 32), ic.kind, Copy(ic.parts), Copy(ic.at))
        end, function() return true end)
        cp.vsOff = full
        cp:SetTooltip("A copy under Your icons, to change it")
        Add(cp, true)
        Add(E.Btn(hd, "Copy code", nil, BH, function() E.CopyCode(ic) end), true):SetTooltip("Copy this icon as text")
        Add(E.TipsBtn(hd, BH), true)
    elseif St.confirmDel then
        local q = vgui.Create("DPanel", hd)
        q:SetSize(S(10), BH)
        local text = "Delete “" .. ic.name .. "”? You can't get it back."
        q:SetWide(UI.TextW("VS_Lbl", text) + S(10))
        q.Paint = function(_, w, h) draw.SimpleText(text, "VS_Lbl", 0, h / 2, Color(252, 165, 165), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        Add(q)
        Add(E.Btn(hd, "Yes, delete", nil, BH, function() E.Delete() end, nil, true))
        Add(E.Btn(hd, "No", nil, BH, function()
            St.confirmDel = false
            E.Head()
        end))
    else
        local nameL = vgui.Create("DPanel", hd)
        nameL:SetSize(UI.TextW("VS_Txt", "Name") + S(8), BH)
        nameL.Paint = function(_, _, h) draw.SimpleText("Name", "VS_Txt", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        Add(nameL)
        local name = vgui.Create("DTextEntry", hd)
        name:SetSize(S(170), BH)
        name:SetFont("VS_Txt")
        name:SetText(ic.name)
        name.vsCommit, name.vsFlush = true, false -- (1.22.0: E.FlushTyped takes it by its Enter)
        name.OnChange = function(s)
            if E.Cur() ~= ic then return end -- (1.22.0) a box left from an icon that went (deleted, or gone on the server)
            local v = ST.CleanName(s:GetValue() or "")
            if not v then
                if string.Trim(s:GetValue() or "") ~= "" then E.Note("A name of at most 32 letters.", true) end
                return
            end
            E.Begin("name")
            ic.name = v
            E.Changed(ic)
        end
        name.OnEnter = function() E.Flush() end
        -- (1.26.2, the review) the game takes the keyboard from a box after the click that moves on: only the box's own
        -- step goes then, never the one that click began (a drag in the preview or in "In game" lost its undo step)
        name.OnLoseFocus = function(s)
            if string.Trim(s:GetValue() or "") == "" then s:SetText(ic.name) end
            if St.pend and St.pend.tag == "name" then E.Flush() end
        end
        Add(name)
        local forL = vgui.Create("DPanel", hd)
        forL:SetSize(UI.TextW("VS_Txt", "For") + S(8), BH)
        forL.Paint = function(_, _, h) draw.SimpleText("For", "VS_Txt", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        Add(forL)
        local fr = vgui.Create("DComboBox", hd)
        fr:SetSize(S(150), BH)
        fr:SetFont("VS_Txt")
        fr:SetSortItems(false)
        fr.OnMenuOpened = E.ListOpened
        for _, k in ipairs({ "talk", "type", "both" }) do fr:AddChoice(FOR_NAMES[k], k, ic.kind == k) end
        fr.OnSelect = function(_, _, _, v)
            if v == nil or v == ic.kind then return end
            E.Step(function(d) d.kind = v end)
            E.All()
        end
        Add(fr)
        local un = Add(E.Btn(hd, "↶ Undo", nil, BH, function() E.Undo() end))
        un:SetTooltip("Ctrl + Z")
        un.Think = function(s)
            s.vsOff = #ic.hist == 0 and not (St.pend and St.pend.d == ic)
            s:SetTextColor(s.vsOff and C.dim or C.text)
        end
        local re = Add(E.Btn(hd, "↷ Redo", nil, BH, function() E.Redo() end))
        re:SetTooltip("Ctrl + Y")
        re.Think = function(s)
            s.vsOff = #ic.fut == 0 or (St.pend ~= nil and St.pend.d == ic and ic.keyNow ~= St.pend.b.key)
            s:SetTextColor(s.vsOff and C.dim or C.text)
        end
        Add(E.Btn(hd, "Copy code", nil, BH, function() E.CopyCode(ic) end)):SetTooltip("Copy this icon as text (Paste code adds it, here or on another server)")
        Add(E.TipsBtn(hd, BH))
        Add(E.Btn(hd, "Start over", nil, BH, function()
            E.FlushTyped()
            E.Step(function(d) d.parts, d.at = Copy(d.start), Copy(d.startAt) end) -- (1.26.2: and the looks' places)
            St.sel, St.tgt = 1, "color"
            E.PickOnly(1) -- (1.26.0, the review: part 1 alone, as before several could be picked)
            E.All()
        end), true):SetTooltip("Back to how this icon was when you opened it. Undo brings it back.")
        local sv = Add(E.Btn(hd, "Save", S(90), BH, function() E.Save() end, function() return E.Dirty(ic) end), true)
        sv:SetTooltip("Sends the icon to the server: every player gets it")
        Add(E.Btn(hd, "Delete", nil, BH, function()
            E.FlushTyped()
            St.confirmDel = true
            E.Head()
        end, nil, true), true)
    end
    -- the last line: saved or not, and the last thing that happened
    hd.Paint = function(_, w, h)
        local y = h - H("VS_Bdg") - S(2)
        if locked then
            local note = ic.example and "Examples can't be changed: Make a copy to play with one. Whisper / Normal / Shout under the preview show its looks."
                or "Ready icons can't be changed: Make a copy. Every piece of them is a Style in the parts."
            draw.SimpleText(UI.FitText(St.readyNote or note, "VS_Bdg", w), "VS_Bdg", 0, y, C.dim)
            return
        end
        if St.confirmDel then return end
        local dirty = E.Dirty(ic) or ic.id == ""
        -- (1.22.0) "Saving..." only while the answer can still come (5 s); then E.Think says the server didn't answer
        local sending = ic.sending and RealTime() < (ic.sendUntil or 0)
        local mark = sending and "● Saving..." or (dirty and "● Not saved yet" or "Saved")
        draw.SimpleText(mark, "VS_Bdg", 0, y, sending and C.amber or (dirty and C.amber or C.dim))
        if ic.note then
            local x = UI.TextW("VS_Bdg", mark) + S(14)
            draw.SimpleText(UI.FitText(ic.note, "VS_Bdg", w - x), "VS_Bdg", x, y, ic.noteBad and Color(248, 113, 113) or C.green)
        end
    end
    -- the controls on one line or two (the right ones at the right end), the state line under them
    hd.PerformLayout = function(s, w) E.HeadLayout(s, w, items, BH) end
    hd:InvalidateLayout()
end

--------------------------------------------------------------------------------
-- THE PARTS: layers, the top one in front; drag one up or down; + Add a part; Center all
--------------------------------------------------------------------------------
function E.Parts()
    local col = U.parts
    if not IsValid(col) then return end
    E.Hold()
    local ic, locked = E.Cur()
    -- (1.24.0, the review) where the list was scrolled to, for the new list of the same icon (the draft itself: it stays
    -- the same table when its first Save gives it the server's number): a new list starts at its top, and almost every
    -- click makes it again. A list made again before its place was put back passes that place on.
    local old, keep = U.partList, 0
    if IsValid(old) and U.partListFor == ic then
        local bar = old.GetVBar and old:GetVBar()
        keep = U.partListKeep or (bar and bar:GetScroll()) or 0
    end
    col:Clear()
    U.partRows = {}
    E.Text(col, locked and ("Made of " .. #ic.parts .. " part" .. ((#ic.parts == 1) and "" or "s") .. ((#ic.parts > 1) and " · top = in front" or ""))
        or ("Parts " .. #ic.parts .. " / " .. MAX_PARTS), "VS_Bdg", C.sub)
    -- (1.24.0) The rows in a list of their own (the owner: "the slider bar will appear" like layers in a picture program):
    -- the parts column ends with the preview's column (down to Try it in game) and the list scrolls inside it when there
    -- are more rows. The mouse wheel goes on to the page at the list's end.
    local list = vgui.Create("DScrollPanel", col)
    list:Dock(TOP)
    list:SetTall(S(60))
    U.partList = list
    -- (the list's own state: the icon it is for, the scroll still to put back, that scroll again while the list's height
    -- settles (E.PartListThink: its first 10 frames), whether E.PartListThink sized it)
    U.partListFor, U.partListKeep, U.partListBase, U.partListSized = ic, keep, keep, false
    U.partListSettle = 10
    U.partShow = nil -- (1.26.3: a new list shows the main part's row; a place asked for the old list may be stale)
    for i in ipairs(ic.parts) do U.partRows[i] = E.PartRow(list, ic, i, locked) end
    list.Think = function(s) E.PartListThink(s, col) end
    -- (the scroll goes back in the same layout that turns the list's scroll bar on, so the list never shows its top
    -- first; E.PartListThink does it too, in case the game lays it out some other way)
    local inner = list.PerformLayoutInternal
    if isfunction(inner) then
        list.PerformLayoutInternal = function(s, ...)
            inner(s, ...)
            E.PartListKeep(s)
        end
    end
    -- (1.24.0) the part being dragged, see-through under the mouse (the owner: like dragging a file in File Explorer),
    -- and over it where it will land: a cyan line between the rows (drawn on the list, so the line for the very top
    -- shows too: the review)
    list.PaintOver = function(s, w, h)
        E.DragGhost(s, w, ic)
        E.DropLine(s, h)
    end
    if not locked then
        -- (1.26.1) these help lines only while Tips is on
        if St.tips and #ic.parts > 1 then E.Text(col, "Drag a part up or down. The top one is in front.", "VS_Bdg", C.dim, S(2)) end
        -- (1.25.0) the right-click menu and the keys, where the owner looks for them
        if St.tips and #ic.parts > 0 then
            E.Text(col, "Right-click a part: more. Keys: Delete, Ctrl + D copy, Ctrl + Up / Down, Ctrl + S save, Ctrl + Z / Y.", "VS_Bdg", C.dim, S(2))
        end
        if #ic.parts >= MAX_PARTS then
            E.Text(col, MAX_PARTS .. " parts at most", "VS_Bdg", C.dim)
        else
            local add = vgui.Create("DComboBox", col)
            add:Dock(TOP)
            add:DockMargin(0, S(4), 0, S(6))
            add:SetTall(S(30))
            add:SetFont("VS_Txt")
            add:SetSortItems(false)
            add.OnMenuOpened = E.ListOpened
            add:SetValue("+ Add a part")
            for _, t in ipairs(ST.TYPES) do add:AddChoice(NAMES[t], t) end
            add.OnSelect = function(_, _, _, t) timer.Simple(0, function() E.AddPart(t) end) end -- (not while the list closes)
        end
        if #ic.parts > 0 then
            local ca = E.Btn(col, "Center all", nil, S(30), function() E.CenterAll() end)
            ca:Dock(TOP)
            ca:SetTooltip("Moves all parts so the icon is in the middle")
        end
    end
end

-- (1.24.0) The parts list's height: all its rows, but the parts column no taller than the preview's column (what is
-- under the list stays under it), at least about 3 rows. While a part is dragged near the list's top or bottom edge,
-- the list scrolls that way.
function E.PartListThink(s, col)
    local rowsH = 0
    for _, r in ipairs(U.partRows) do
        if IsValid(r) then rowsH = rowsH + r:GetTall() + S(5) end
    end
    -- what is above the list (its head line) and under it (the help text, + Add a part, Center all), measured itself: the
    -- column's own height and the list's place come a layout later, and taking them made the list go back and forth
    -- between two heights. (The second review: after a rebuild in the game's think pass, Ctrl+Z, the panels on their way
    -- out are still listed that frame: skipped.)
    local above, after, below = 0, 0, false
    for _, c in ipairs(col:GetChildren() or {}) do
        if c == s then
            below = true
        elseif IsValid(c) and c:IsVisible() and not (c.IsMarkedForDeletion and c:IsMarkedForDeletion()) then
            local _, t, _, b = c:GetDockMargin()
            local h = c:GetTall() + (t or 0) + (b or 0)
            if below then after = after + h else above = above + h end
        end
    end
    local cap = math.max(S(150), (IsValid(U.mid) and U.mid:GetTall() or rowsH) - above - after)
    local want = math.min(rowsH, cap)
    local mine = s == U.partList
    local changed = s:GetTall() ~= want
    if changed then
        s:SetTall(want)
        col:InvalidateLayout()
    end
    -- (the second review) The lines under the list get their own height a frame or two later, so the list's height may
    -- change after its scroll went back (and a scroll put back into a taller list was cut to its end): while it settles
    -- (10 frames), a new height puts it back again. Once someone scrolls it, it is theirs.
    if mine and U.partListBase ~= nil and U.partListKeep == nil then
        local bar = s.GetVBar and s:GetVBar()
        if bar and bar:GetScroll() ~= U.partListGot then
            U.partListBase = nil
        elseif changed then
            U.partListKeep = U.partListBase
            -- (in this frame: the layout takes the new height first, then puts the scroll back; the third review)
            if isfunction(s.InvalidateLayout) then s:InvalidateLayout(true) end
        else
            U.partListSettle = (U.partListSettle or 0) - 1
            if U.partListSettle <= 0 then U.partListBase = nil end
        end
    end
    if mine then U.partListSized = true end
    -- (the third review: GMod sizes the canvas to the last row's bottom, so the S(5) under it is not in it: rows that fit
    -- to within it turned the scroll bar off while this waited for ever)
    E.PartListKeep(s, rowsH - S(5) <= want)
    local d = St.pdrag
    if d and d.moved then
        local _, my = input.GetCursorPos()
        if rowsH > want then
            local _, sy = s:LocalToScreen(0, 0)
            local bar = s.GetVBar and s:GetVBar()
            local edge, speed = S(28), S(500) * RealFrameTime()
            if bar and my < sy + edge then
                bar:SetScroll(bar:GetScroll() - speed)
            elseif bar and my > sy + want - edge then
                bar:SetScroll(bar:GetScroll() + speed)
            end
        end
        -- (the review) every frame, not only when the mouse moves: the list may scroll under a mouse that stands still
        E.DropTo(d, my)
    end
end

-- (1.24.0, the review) Puts a new parts list where the one before it was scrolled to, then just far enough that the
-- picked part's row shows whole (a part picked in the preview, dropped, added or copied). Only once E.PartListThink gave
-- the list its height (the row is shown in that), and the scroll bar takes a place only once it is on, which happens in
-- a layout: until then this waits. fits: all rows fit, so there is nothing to keep.
function E.PartListKeep(s, fits)
    local keep = U.partListKeep
    if s ~= U.partList or keep == nil or not U.partListSized then return end
    local bar = s.GetVBar and s:GetVBar()
    if not (bar and bar.Enabled) then
        if fits or not bar then U.partListKeep, U.partListGot, U.partShow = nil, bar and bar:GetScroll() or 0, nil end
        return
    end
    -- (the bar takes a place only up to its end for the height it was set up for: after a new height, the list's next
    -- layout does it)
    if isnumber(bar.BarSize) and bar.BarSize ~= s:GetTall() then return end
    U.partListKeep = nil
    -- (1.26.3) the row E.ShowPicked was asked to show (a Ctrl + click's part), else the main part's
    local row = U.partRows[U.partShow or St.sel]
    U.partShow = nil
    if IsValid(row) then
        local _, ry = row:GetPos()
        local rh, lh = row:GetTall(), s:GetTall()
        if ry < keep then keep = ry elseif ry + rh > keep + lh then keep = ry + rh - lh end
    end
    bar:SetScroll(keep)
    U.partListGot = bar:GetScroll() -- (where it went: a scroll that is somewhere else later was moved by someone)
end

-- (1.26.3, the owner after trying 1.26.2: "every time clicking on parts the parts are 'refreshing'? they are acting
-- jumpy or they strangely flashing") A pick only changes which rows are lit, and E.PartRow's Paint reads that every
-- frame, so a pick (a click on a row or in the preview, Ctrl / Shift + click, Ctrl + A, a click on an empty place, a
-- row dragged back to its own place) keeps the list it has. Before, each one made the list again: for a frame it was
-- S(60) tall and the lines under it jumped up, then it grew back and its scroll came back over the next frames. Now the
-- list only scrolls, just far enough that the picked row shows whole (E.PartListKeep, from where it is now). A list of
-- another icon, or whose rows are no longer the icon's parts in their order, is made again as before. (The reviews) The
-- same for a part's field changed in place (Hide, Shows, Style, How many, a picture) and a block of rows let go at its
-- own place. show: the row to bring into sight; nil: the main part's (a part picked: a click, Shift + click, in the
-- preview, a plain box); a number: that row (a part added by Ctrl + click or a Ctrl + box); false: none, the list stays
-- where it is scrolled to (Ctrl + A, a part taken out, a Ctrl + box that adds none, every change in place: they went to
-- the main part's row, maybe far from where the admin was working).
function E.ShowPicked(show)
    local ic = E.Cur()
    local s, rows = U.partList, U.partRows
    local same = IsValid(s) and U.partListFor == ic and istable(rows) and #rows == #ic.parts
    if same then
        for i, r in ipairs(rows) do
            if not IsValid(r) or r.vsPart ~= ic.parts[i] then
                same = false
                break
            end
        end
    end
    if not same then return E.Parts() end
    if U.partListKeep ~= nil then return end -- (a new list still on its way to its place shows the picked row itself)
    -- (a pick that shows another row than the main part's, or none, ends a new list's settling: a new height then would
    -- bring the main part's row back into sight)
    if show ~= nil then U.partListBase = nil end
    if show == false then return end
    local bar = s.GetVBar and s:GetVBar()
    if not bar then return end
    U.partShow = isnumber(show) and show or nil
    U.partListKeep = bar:GetScroll()
    -- (while a new list settles, a new height puts back this place, not the one from before the pick)
    if U.partListBase ~= nil then U.partListBase = U.partListKeep end
    E.PartListKeep(s)
end

-- (1.24.0) Where a dragged part lands: after every row whose middle is above the mouse (my: its height on the screen).
-- From the rows' places on the screen, so it follows a list that scrolls by itself (the review: a part let go at the
-- bottom edge landed where the line had been before the list scrolled).
function E.DropTo(d, my)
    local to = 1
    for j, row in ipairs(U.partRows) do
        if IsValid(row) then
            local _, ry = row:LocalToScreen(0, 0)
            if my > ry + row:GetTall() / 2 then to = j + 1 end
        end
    end
    d.to = to
end

-- Where a dragged part will land: a cyan line between the rows, drawn on the list (s) over the see-through copy. h: the
-- list's height; the line stays inside it (1.24.0, the review: the line for the very top was drawn above the rows'
-- panel, where nothing shows).
function E.DropLine(s, h)
    local d = St.pdrag
    if not (d and d.moved) then return end
    local rows = U.partRows
    local cv = s.GetCanvas and s:GetCanvas()
    local cy, cw = 0, s:GetWide()
    if IsValid(cv) and cv ~= s then
        local _, y0 = cv:GetPos()
        cy, cw = y0, cv:GetWide()
    end
    local y
    if IsValid(rows[d.to]) then
        local _, ry = rows[d.to]:GetPos()
        y = cy + ry - S(4)
    elseif IsValid(rows[#rows]) then
        local _, ry = rows[#rows]:GetPos()
        y = cy + ry + rows[#rows]:GetTall() + S(1)
    end
    if y then draw.RoundedBox(S(1), 0, math.Clamp(y, 0, math.max(0, h - S(3))), cw, S(3), C.accent) end
end

-- (1.24.0) the dragged part, see-through, its middle at the mouse (kept inside the list)
function E.DragGhost(s, w, ic)
    local d = St.pdrag
    if not (d and d.moved) then return end
    local row = U.partRows[d.i]
    if not IsValid(row) then return end
    local rh = row:GetTall()
    local _, my = input.GetCursorPos()
    local _, sy = s:LocalToScreen(0, 0)
    local y = math.Clamp(my - sy - rh / 2, 0, math.max(0, s:GetTall() - rh))
    draw.RoundedBox(S(6), S(6), y, w - S(12), rh, ColorAlpha(C.accent, 140))
    draw.SimpleText(UI.FitText(E.Label(ic, d.i), "VS_Txt", w - S(26)), "VS_Txt", S(13), y + S(4), ColorAlpha(ON_ACCENT, 220))
end

function E.PartRow(col, ic, i, locked)
    local p = ic.parts[i]
    local r = vgui.Create("DPanel", col)
    r.vsPart = p -- (1.26.3: E.ShowPicked keeps the rows only while they are still the icon's parts)
    r:Dock(TOP)
    r:DockMargin(0, 0, 0, S(5))
    r:SetTall(H("VS_Txt") + H("VS_Bdg") + S(10))
    r:SetCursor((not locked and #ic.parts > 1) and "sizens" or "hand")
    r.Paint = function(s, w, h)
        -- (1.26.0) every picked part lit; ▶ on the main one (its settings show)
        local main = St.sel == i
        local cur = main or (not locked and E.PickedSet(ic)[i] == true)
        local dragging = St.pdrag and St.pdrag.i == i and St.pdrag.moved
        draw.RoundedBox(S(6), 0, 0, w, h, cur and C.accent or (s:IsHovered() and C.btnHover or C.btn))
        if dragging then draw.RoundedBox(S(6), 0, 0, w, h, Color(16, 19, 26, 120)) end
        local tc = cur and ON_ACCENT or C.text
        -- (1.24.0) a part that shows in one voice mode only: W / N / S at the right, in that mode's colour
        local tw, mark = w - S(14), MODE_MARK[p.when]
        if mark and ic.kind ~= "type" then
            local mw, mh = S(22), H("VS_Bdg") + S(2)
            draw.RoundedBox(S(4), w - mw - S(6), S(5), mw, mh, cur and ON_ACCENT or mark[2])
            draw.SimpleText(mark[1], "VS_Bdg", w - mw / 2 - S(6), S(6), cur and mark[2] or ON_ACCENT, TEXT_ALIGN_CENTER)
            tw = tw - mw - S(6)
        end
        draw.SimpleText(UI.FitText((main and "▶ " or "") .. (p.on and "" or "(hidden) ") .. E.Label(ic, i), "VS_Txt", tw), "VS_Txt", S(7), S(4), tc)
        draw.SimpleText(UI.FitText(E.Desc(p), "VS_Bdg", tw), "VS_Bdg", S(7), S(5) + H("VS_Txt"), cur and ON_ACCENT or C.sub)
    end
    r.OnMousePressed = function(s, code)
        -- (1.25.0) right-click: the part's menu (E.PartMenu); not during a drag
        if code == MOUSE_RIGHT and code ~= nil then
            if St.pdrag then return end
            E.FlushTyped()
            return E.PartMenu(i)
        end
        if code ~= MOUSE_LEFT then return end
        E.FlushTyped() -- (1.22.0) a number typed for the part picked now goes to it, before this row picks or moves one
        local _, my = input.GetCursorPos()
        St.pdrag = { i = i, y0 = my, moved = false, to = i }
        s:MouseCapture(true)
    end
    r.OnCursorMoved = function()
        local d = St.pdrag
        if not d or d.i ~= i or locked or #ic.parts < 2 then return end
        local _, my = input.GetCursorPos()
        if not d.moved and math.abs(my - d.y0) < S(6) then return end
        d.moved = true
        E.DropTo(d, my)
    end
    r.OnMouseReleased = function(s, code)
        if code ~= MOUSE_LEFT then return end
        s:MouseCapture(false)
        local d = St.pdrag
        St.pdrag = nil
        if not d or d.i ~= i then return end
        if not d.moved then
            -- (1.26.0) Ctrl + click: one more or less; Shift + click: all from the one clicked before (Ctrl + Shift:
            -- added); a plain click: this one alone. (1.25.0) A part of one voice mode also puts the preview in that mode.
            local ctrl = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
            local shift = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
            if not locked and shift then
                E.PickRange(i, ctrl)
                UI.Click()
            elseif not locked and ctrl then
                E.TogglePick(i)
                UI.Click()
            elseif E.PickPart(i) then
                UI.Click()
            end
            return
        end
        -- (1.26.0) a picked row of several: all picked rows go there, as one block, in their order
        local list = E.Picked(ic)
        local set = E.PickedSet(ic)
        if #list > 1 and set[d.i] then
            local before = 0
            for j = 1, d.to - 1 do
                if not set[j] then before = before + 1 end
            end
            E.MoveBlock(before + 1)
            return
        end
        local to = (d.to > d.i) and (d.to - 1) or d.to
        if to ~= d.i then
            E.Step(function(dr)
                local moved = table.remove(dr.parts, d.i)
                table.insert(dr.parts, to, moved)
            end)
        end
        St.sel, St.tgt = to, "color"
        E.PickOnly(to)
        St.mode = E.ModeOf(ic, ic.parts[to]) or St.mode -- (1.25.0: as picking it)
        E.ShowPicked() -- (1.26.3: a row dragged back to its own place keeps the list; one moved makes it again)
        E.Right()
    end
    return r
end

--------------------------------------------------------------------------------
-- THE PREVIEW: drag a part to move it; corners: size; edges: wider or taller; the circle: turn; Ctrl + wheel: size.
-- Under it the voice to see it with, the icon above a head (Night / Day / Snow) and Try it in game.
--------------------------------------------------------------------------------
-- (1.22.2) Pause: the owner after trying 1.22.1, "some people may need some peace to put the things together". While
-- it is on (St.still, kept on this PC) the preview, the head and the tiles stand still: their clock stops at 0 (a part
-- that spins, tilts or beats stands at its own turn and size; a GIF on its first frame; the Pencil with its line
-- written; the picked part's box stops blinking) and the voice stays at the picked voice's loudness (Talking: the
-- sound lines that voice shows, and Gets bigger / Jumps / Shakes / Glows as loud as that; Quiet: none of it). Only the
-- Icon Studio's own drawings: the icons above heads in game always move.
function E.Clock() return St.still and 0 or RealTime() end
function E.Loud()
    if St.still then return St.talk and GAIN[St.mode] or 0 end
    return St.loud
end
local PLAY_TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
function E.StillBtn(parent)
    local b = E.Btn(parent, "", S(148), S(28), function()
        St.still = not St.still
        cookie.Set("voice_studio_icon_still", St.still and "1" or "0")
    end, function() return St.still == true end)
    b:SetTooltip("Stops the moving in the previews and tiles, so you can put the parts together in peace (the icon stands as if talking with the voice picked under it). Click again to make it move.")
    -- (the signs are drawn: the menu's font may not have them)
    local bg = b.Paint
    b.Paint = function(s, w, h)
        bg(s, w, h)
        local on = St.still == true
        local text = on and "Play" or "Pause"
        local col = s.vsOff and C.dim or (on and ON_ACCENT or C.text)
        local gw, gh = S(9), S(12)
        local x = math.floor((w - gw - S(6) - UI.TextW("VS_Bdg", text)) / 2)
        local y = math.floor((h - gh) / 2)
        draw.NoTexture()
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        if on then
            PLAY_TRI[1].x, PLAY_TRI[1].y = x, y
            PLAY_TRI[2].x, PLAY_TRI[2].y = x + gw, y + gh / 2
            PLAY_TRI[3].x, PLAY_TRI[3].y = x, y + gh
            surface.DrawPoly(PLAY_TRI)
        else
            surface.DrawRect(x, y, S(3), gh)
            surface.DrawRect(x + gw - S(3), y, S(3), gh)
        end
        draw.SimpleText(text, "VS_Bdg", x + gw + S(6), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    U.stillBtn = b
    return b
end

function E.BuildMid(mid)
    local pv = vgui.Create("DPanel", mid)
    pv.vsCursor = false
    pv:Dock(TOP)
    pv:SetTall(S(300))
    U.preview = pv
    pv.Paint = function(s, w, h) E.PaintPreview(s, w, h) end
    pv.OnMousePressed = function(s, code) E.PreviewPress(s, code) end
    pv.OnCursorMoved = function(s, x, y) E.PreviewMove(s, x, y) end
    pv.OnMouseReleased = function(s) E.PreviewRelease(s) end
    -- (1.25.0, the owner: scrolling the page past the preview kept sizing the part) Ctrl + wheel sizes the picked part;
    -- the wheel alone always scrolls the page (nil). (1.22.0) With Ctrl it is used up (true) whenever a part can change,
    -- also at 0.4 or 1.5: a notch past the end scrolled the page, and the preview jumped away from the mouse mid-sizing.
    -- Nothing to size (a ready icon, no part, a part not drawn in this voice mode): nil, and the page scrolls.
    -- (1.26.0) Alt + wheel zooms, towards the mouse (not during a drag); several picked: Ctrl + wheel sizes them together.
    pv.OnMouseWheeled = function(s, delta)
        if input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT) then
            if delta ~= 0 and not St.drag then E.ZoomAt(s, (delta > 0) and 1.25 or 0.8, s:CursorPos()) end
            return true
        end
        if not (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) then return end
        local p, d, locked = E.Part()
        if locked then return end
        local many = E.Picked(d)
        if #many > 1 then
            -- (the review: not during a drag of theirs: the drag puts their places back from its start, the sizes not)
            if delta ~= 0 and not St.drag then
                local l, t, r, b = E.GroupBox(d, many)
                E.Begin("wheel:group")
                E.GroupScale(E.GroupStart(d, many), (l + r) / 2, (t + b) / 2, (delta > 0) and 1.05 or (1 / 1.05))
                E.Changed(d)
                E.SyncSliders()
            end
            return true
        end
        if not E.Shown(p, d) then return end
        local v = math.Clamp(math.Round((p.size + ((delta > 0) and 0.05 or -0.05)) * 100) / 100, 0.4, 1.5)
        if delta ~= 0 and math.abs(v - p.size) >= 0.001 then
            E.Begin("wheel:" .. St.sel)
            p.size = v
            E.Changed(d)
            E.SyncSliders()
        end
        return true
    end
    -- (1.26.0, the owner: "how about zooming also in workplace?") - / 100 % / +: (the second review) in a row of their
    -- own under the preview, at its right (in its corner they covered the grips and parts there)
    local zrow = vgui.Create("DPanel", mid)
    zrow:Dock(TOP)
    zrow:DockMargin(0, S(4), 0, 0)
    zrow:SetTall(S(22))
    U.zoomRow = zrow
    local zm = E.Btn(zrow, "-", S(24), S(22), function() E.ZoomAt(pv, 0.8) end)
    local zl = E.Btn(zrow, "100 %", S(56), S(22), function() E.ZoomTo(1) end)
    local zth = zl.Think
    zl.Think = function(s)
        if isfunction(zth) then zth(s) end
        local t = math.Round((St.zoom or 1) * 100) .. " %"
        if s:GetText() ~= t then s:SetText(t) end
    end
    local zp = E.Btn(zrow, "+", S(24), S(22), function() E.ZoomAt(pv, 1.25) end)
    for _, b in ipairs({ zm, zl, zp }) do b:SetTooltip("Zoom (or Alt + wheel over the preview). The middle mouse button moves the view. 100 %: back.") end
    U.zoomBtns = { zm, zl, zp }
    zrow.Paint = function(s, w, h)
        draw.SimpleText("Zoom", "VS_Bdg", w - zm:GetWide() - zl:GetWide() - zp:GetWide() - S(12), h / 2, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    zrow.PerformLayout = function(s, w, h)
        local x = w
        for _, b in ipairs({ zp, zl, zm }) do
            x = x - b:GetWide()
            b:SetPos(x, math.floor((h - b:GetTall()) / 2))
            x = x - S(3)
        end
    end
    -- (1.26.1) the preview's help: only while Tips is on (mid.Think shows or hides it)
    U.midTips = E.Text(mid, function()
        local ic, locked = E.Cur()
        return ((ic.kind == "type") and "Shows while the player types. " or "") .. (locked and "Click a part to see it."
            or "Drag to move. Corners: size. Edges: wider or taller. Circle: turn. Empty space: drag a box to pick parts (Ctrl + click: one more). Ctrl + wheel: size. Alt + wheel: zoom. Arrow keys: move (Shift: more).")
    end, "VS_Bdg", C.dim, S(4))
    U.midTips:SetVisible(St.tips == true)
    -- (1.22.2) Talking / Quiet and Pause side by side (Pause alone, as wide, for a typing icon), then Whisper / Normal /
    -- Shout (a talking icon only)
    local ctl = vgui.Create("DPanel", mid)
    ctl:Dock(TOP)
    ctl:DockMargin(0, 0, 0, S(4))
    ctl:SetTall(S(28))
    ctl.Paint = function() end
    U.ctl = ctl
    local tk = E.Btn(ctl, "Talking", S(148), S(28), function() St.talk = not St.talk end, function() return St.talk end)
    tk.Think = function(s)
        s:SetText(St.talk and "Talking" or "Quiet")
        s:SetTextColor(St.talk and ON_ACCENT or C.text)
    end
    U.talkBtn = tk
    local still = E.StillBtn(ctl)
    local voice = E.Flow(mid, S(4))
    voice.vsTalk = "?"
    U.voice = voice
    local thirds = {} -- (1.22.1) the buttons three to a line: each a third of the column (mid.PerformLayout)
    -- (1.26.0, the owner: "when they are not chosen they are blank in their color, but when chosen they light in the
    -- color") each voice in its own colour, the one of its W / N / S mark in the list: outlined while not picked
    -- (its name in that colour), filled when picked
    local VOICE_COL = { MODE_MARK.whisper[2], MODE_MARK.normal[2], MODE_MARK.shout[2] }
    for m, name in ipairs({ "Whisper", "Normal", "Shout" }) do
        local b = E.Btn(voice, name, math.floor((S(300) - S(8)) / 3), S(28), function()
            St.mode = m
            E.Right()
        end, function() return St.mode == m end)
        local col = VOICE_COL[m]
        b.Paint = function(s, w, h)
            draw.RoundedBox(S(6), 0, 0, w, h, col)
            if St.mode ~= m then
                draw.RoundedBox(S(5), S(2), S(2), w - S(4), h - S(4), C.btn)
                if s:IsHovered() then draw.RoundedBox(S(5), S(2), S(2), w - S(4), h - S(4), Color(col.r, col.g, col.b, 45)) end
            end
        end
        b.Think = function(s)
            local tc = (St.mode == m) and ON_ACCENT or col
            if s.vsVoiceTc ~= tc then
                s.vsVoiceTc = tc
                s:SetTextColor(tc)
            end
        end
        U["voice" .. m] = b
        thirds[#thirds + 1] = b
    end
    ctl.PerformLayout = function(_, w, h)
        local talk = voice.vsTalk ~= false
        local half = math.floor((w - S(4)) / 2)
        tk:SetPos(0, 0)
        tk:SetSize(half, h)
        still:SetPos(talk and (half + S(4)) or 0, 0)
        still:SetSize(talk and (w - half - S(4)) or w, h)
    end
    -- shown for a talking icon only. (1.22.1) The column decides, not the row itself: a hidden panel gets no Think, so
    -- the row never came back after a typing icon
    local midThink = mid.Think
    mid.Think = function(s)
        if isfunction(midThink) then midThink(s) end
        local talk = E.Cur().kind ~= "type"
        if voice.vsTalk ~= talk then
            voice.vsTalk = talk
            voice:SetVisible(talk)
            tk:SetVisible(talk)
            ctl:InvalidateLayout()
            s:InvalidateLayout()
        end
        -- (1.26.1) the preview's help with Tips (a hidden panel gets no Think: the column decides); (1.26.2) and the
        -- help under "In game, above the head"
        local tips = St.tips == true
        for _, tp in ipairs({ U.midTips, U.gameTips }) do
            if IsValid(tp) and tp:IsVisible() ~= tips then
                tp:SetVisible(tips)
                s:InvalidateLayout()
            end
        end
    end
    E.Text(mid, "In game, above the head", "VS_Bdg", C.sub, S(8))
    local gv = vgui.Create("DPanel", mid)
    gv.vsCursor = false
    gv:Dock(TOP)
    gv:SetTall(S(210)) -- (1.26.2, the review: S(130) before; room for a look placed up, and a head as near players show it)
    gv:DockMargin(0, 0, 0, S(4))
    gv.Paint = function(s, w, h) E.PaintGame(s, w, h) end
    -- (1.26.2, the owner) a drag here places the look of the voice under the preview over the head (E.GamePress)
    gv.OnMousePressed = function(s, code) E.GamePress(s, code) end
    gv.OnCursorMoved = function(s, x, y) E.GameMove(s, x, y) end
    gv.OnMouseReleased = function(s) E.GameRelease(s) end
    U.game = gv
    -- (1.26.2) Reset place, in the view's corner while that look is moved (the view decides: a hidden panel gets no Think)
    local rs = E.Btn(gv, "Reset place", nil, S(22), function() E.ResetAt() end)
    rs:SetTooltip("Back to its own place: centred over the head, its bottom just above it")
    rs:SetVisible(false)
    U.atReset = rs
    gv.PerformLayout = function(_, w) rs:SetPos(w - rs:GetWide() - S(4), S(4)) end
    gv.Think = function()
        local moved = E.AtMoved()
        if rs:IsVisible() ~= moved then rs:SetVisible(moved) end
    end
    -- (1.26.2) its help, with Tips (mid.Think shows or hides it)
    U.gameTips = E.Text(mid, function()
        local ic, locked = E.Cur()
        if locked then return "Make a copy to place it over the head yourself." end
        return "Drag here to move " .. ((ic.kind == "type") and "the icon" or "this voice's look")
            .. " over the head (a player about 2 m away): only above heads in game, the lists show it centred. Near its own place it snaps back."
    end, "VS_Bdg", C.dim, 0)
    U.gameTips:SetVisible(St.tips == true)
    local bgs = E.Flow(mid, S(4))
    for _, b in ipairs({ { "night", "Night" }, { "day", "Day" }, { "snow", "Snow" } }) do
        thirds[#thirds + 1] = E.Btn(bgs, b[2], math.floor((S(300) - S(8)) / 3), S(28), function() St.bg = b[1] end, function() return St.bg == b[1] end)
    end
    local try = E.Btn(mid, "Try it in game", nil, S(30), function() E.Try() end)
    try:Dock(TOP)
    try:DockMargin(0, 0, 0, S(4))
    try:SetTooltip("Shows this icon above the head of every player you see, for as long as picked under it. Only you can see it. The menu steps aside meanwhile, Esc brings it back at once. With nobody near, a copy of you stands in front of you with it.")
    -- (1.25.0, the owner) how long: 10 s, 30 s or until Esc, kept on this PC
    local lens = E.Flow(mid, S(4))
    for _, l in ipairs({ { 10, "10 s" }, { 30, "30 s" }, { 0, "Until Esc" } }) do
        thirds[#thirds + 1] = E.Btn(lens, l[2], math.floor((S(300) - S(8)) / 3), S(28), function()
            St.tryFor = l[1]
            cookie.Set("voice_studio_try_for", tostring(l[1]))
        end, function() return St.tryFor == l[1] end)
    end
    -- (1.22.1) the preview square and the buttons as wide as the column (E.Cols: S(220) - S(300)); the column as tall as
    -- what is in it, so Try it in game is always shown whole (1.22.0's column ended above it)
    mid.vsW = 0
    mid.PerformLayout = function(s, w)
        if pv:GetTall() ~= w then
            pv:SetTall(w)
            s:InvalidateLayout() -- (what is under the square moves down with it)
        end
        if s.vsW ~= w then
            s.vsW = w
            for _, b in ipairs(thirds) do b:SetWide(math.floor((w - S(8)) / 3)) end
            voice:InvalidateLayout()
            bgs:InvalidateLayout()
            lens:InvalidateLayout()
        end
        E.FitTall(s)
    end
end

function E.PreviewScale(ic) return (ic.kind ~= "type") and MSIZE[St.mode] or 1 end

function E.PaintPreview(s, w, h)
    -- (1.22.1) the square's side: its column's width (the column's PerformLayout makes it so); 1.22.0 sized it here
    local side = math.min(w, h)
    draw.RoundedBox(S(8), 0, 0, side, side, PREVIEW_BG)
    local ic, locked = E.Cur()
    local V = E.View(side, ic) -- (1.26.0: zoomed and moved)
    local Wm = V.Wm
    local d = St.drag
    -- the middle lines while a part (or several) is dragged (cyan where it snaps)
    if d and (d.m == "move" or d.m == "gmove") then
        surface.SetDrawColor(St.snapX and Color(56, 189, 248, 240) or Color(172, 184, 204, 70))
        surface.DrawLine(V.x, 0, V.x, side)
        surface.SetDrawColor(St.snapY and Color(56, 189, 248, 240) or Color(172, 184, 204, 70))
        surface.DrawLine(0, V.y, side, V.y)
    end
    local talk = ic.kind ~= "type"
    local ox, oy = s:LocalToScreen(0, 0)
    SD.DrawSquare(ic, V.x, V.y, Wm, talk and E.Loud() or 0, 1, St.mode, LocalPlayer(), ox, oy, not talk, E.Clock(), St.still)
    -- a picture part without a picture yet: a dashed box that asks for its link
    for _, p in ipairs(ic.parts) do
        if E.Shown(p, ic) and p.type == "picture" and p.url == "" then
            local B = E.PBox(p, V, false)
            surface.SetDrawColor(172, 184, 204, 180)
            surface.DrawOutlinedRect(B.cx - B.l, B.cy - B.t, B.l + B.r, B.t + B.b)
            draw.SimpleText("link?", "VS_Bdg", B.cx, B.cy, Color(172, 184, 204), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    -- Center / Center all: where the part went, for a moment
    if (St.flashUntil or 0) > RealTime() then
        local fx, fy = V.x + (St.flashX or 0) * Wm, V.y + (St.flashY or 0) * Wm
        surface.SetDrawColor(56, 189, 248, 240)
        surface.DrawLine(fx, 0, fx, side)
        surface.DrawLine(0, fy, side, fy)
    end
    -- (1.26.0) the box being dragged over an empty place to pick parts
    if d and d.m == "box" then
        local bx, by = math.min(d.x0, d.x1), math.min(d.y0, d.y1)
        local bw, bh = math.abs(d.x1 - d.x0), math.abs(d.y1 - d.y0)
        surface.SetDrawColor(56, 189, 248, 40)
        surface.DrawRect(bx, by, bw, bh)
        surface.SetDrawColor(56, 189, 248, 220)
        surface.DrawOutlinedRect(bx, by, bw, bh)
    end
    -- (1.26.0) several picked: their box (E.PaintGroup) instead of one part's
    local list = E.Picked(ic)
    if not locked and #list > 1 then return E.PaintGroup(V, ic, list, d) end
    -- the picked part's box: it fits the part and turns with it; grips only on icons that can be changed
    local p = ic.parts[St.sel]
    if E.Shown(p, ic) then -- (1.25.0: no box over a part that isn't drawn in this voice mode)
        local B = E.PBox(p, V, true)
        local x1, y1 = E.ToScr(B, -B.l, -B.t)
        local x2, y2 = E.ToScr(B, B.r, -B.t)
        local x3, y3 = E.ToScr(B, B.r, B.b)
        local x4, y4 = E.ToScr(B, -B.l, B.b)
        local a = St.still and 240 or (150 + 90 * math.sin(RealTime() * 5))
        surface.SetDrawColor(56, 189, 248, a)
        for o = 0, 1 do
            surface.DrawLine(x1 + o, y1, x2 + o, y2)
            surface.DrawLine(x2, y2 + o, x3, y3 + o)
            surface.DrawLine(x3 + o, y3, x4 + o, y4)
            surface.DrawLine(x4, y4 + o, x1, y1 + o)
        end
        if not locked then
            local gs = E.Grips(p, V)
            surface.SetDrawColor(56, 189, 248)
            surface.DrawLine(gs[5].x, gs[5].y, gs[9].x, gs[9].y)
            for _, g in ipairs(gs) do
                if g.k == "r" then
                    draw.RoundedBox(S(6), g.x - S(6), g.y - S(6), S(12), S(12), C.accent)
                    draw.RoundedBox(S(5), g.x - S(5) + 1, g.y - S(5) + 1, S(10) - 2, S(10) - 2, PREVIEW_BG)
                    draw.RoundedBox(S(2), g.x - S(2), g.y - S(2), S(5), S(5), C.accent)
                else
                    local z = (g.k == "c") and S(8) or S(7)
                    draw.RoundedBox(0, g.x - z / 2, g.y - z / 2, z, z, (g.k == "c") and C.accent or C.text)
                end
            end
            if d and d.m == "turn" then
                local lb = tostring(p.turn or 0) .. "°"
                local tw = UI.TextW("VS_Bdg", lb)
                draw.RoundedBox(S(3), gs[9].x + S(10), gs[9].y - S(9), tw + S(8), S(18), Color(16, 19, 26, 220))
                draw.SimpleText(lb, "VS_Bdg", gs[9].x + S(14), gs[9].y, St.snapT and C.accent or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
end

-- (1.26.0) several picked: a thin box around each (dim for one not drawn in this voice mode: it moves too), their
-- box around all of them with its 4 corners (size) and the circle above (turn), and how many
function E.PaintGroup(V, ic, list, d)
    for _, i in ipairs(list) do
        local q = ic.parts[i]
        local B = E.PBox(q, V, false)
        local x1, y1 = E.ToScr(B, -B.l, -B.t)
        local x2, y2 = E.ToScr(B, B.r, -B.t)
        local x3, y3 = E.ToScr(B, B.r, B.b)
        local x4, y4 = E.ToScr(B, -B.l, B.b)
        surface.SetDrawColor(56, 189, 248, E.Shown(q, ic) and 150 or 55)
        surface.DrawLine(x1, y1, x2, y2)
        surface.DrawLine(x2, y2, x3, y3)
        surface.DrawLine(x3, y3, x4, y4)
        surface.DrawLine(x4, y4, x1, y1)
    end
    local gs, _, _, _, _, gx1, gy1, gx2, gy2 = E.GroupGrips(V, ic, list)
    if not gs then return end
    local a = St.still and 240 or (150 + 90 * math.sin(RealTime() * 5))
    surface.SetDrawColor(56, 189, 248, a)
    for o = 0, 1 do surface.DrawOutlinedRect(gx1 - o, gy1 - o, gx2 - gx1 + 2 * o, gy2 - gy1 + 2 * o) end
    local top = gs[5]
    surface.SetDrawColor(56, 189, 248)
    surface.DrawLine((gx1 + gx2) / 2, gy1, top.x, top.y)
    for _, g in ipairs(gs) do
        if g.k == "r" then
            draw.RoundedBox(S(6), g.x - S(6), g.y - S(6), S(12), S(12), C.accent)
            draw.RoundedBox(S(5), g.x - S(5) + 1, g.y - S(5) + 1, S(10) - 2, S(10) - 2, PREVIEW_BG)
            draw.RoundedBox(S(2), g.x - S(2), g.y - S(2), S(5), S(5), C.accent)
        else
            draw.RoundedBox(0, g.x - S(4), g.y - S(4), S(8), S(8), C.accent)
        end
    end
    local lb = #list .. " parts"
    if d and d.m == "gturn" and d.deg then lb = ((d.deg > 0) and "+" or "") .. d.deg .. "°" end
    local tw = UI.TextW("VS_Bdg", lb)
    local lx, ly = math.Clamp(gx1, S(4), V.side - tw - S(12)), math.Clamp(gy2 + S(4), S(4), V.side - S(22))
    draw.RoundedBox(S(3), lx, ly, tw + S(8), S(18), Color(16, 19, 26, 220))
    draw.SimpleText(lb, "VS_Bdg", lx + S(4), ly + S(9), (St.snapT and d and d.m == "gturn") and C.accent or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
-- several picked: their box's grips (4 corners: size; the circle above: turn), kept in the preview; also the box in
-- the icon's square (l, t, r, b) and on the screen (x1, y1, x2, y2)
function E.GroupGrips(V, ic, list)
    local l, t, r, b = E.GroupBox(ic, list)
    if not l then return nil end
    local pad = S(5)
    local x1, y1 = V.x + l * V.Wm - pad, V.y + t * V.Wm - pad
    local x2, y2 = V.x + r * V.Wm + pad, V.y + b * V.Wm + pad
    local lo, hi = S(6), V.side - S(6)
    local function In(v) return math.Clamp(v, lo, hi) end
    local gs = { { k = "c", i = 1, x = In(x1), y = In(y1) }, { k = "c", i = 2, x = In(x2), y = In(y1) }, { k = "c", i = 3, x = In(x2), y = In(y2) },
        { k = "c", i = 4, x = In(x1), y = In(y2) }, { k = "r", i = 9, x = In((x1 + x2) / 2), y = In(y1 - S(18)) } }
    return gs, l, t, r, b, x1, y1, x2, y2
end
function E.GroupGripAt(qx, qy, V, ic, list)
    local gs, l, t, r, b = E.GroupGrips(V, ic, list)
    if not gs then return nil end
    for k = #gs, 1, -1 do
        local g = gs[k]
        if math.Distance(qx, qy, g.x, g.y) < ((g.k == "r") and S(10) or S(8)) then return g, l, t, r, b end
    end
    return nil
end
function E.InGroupBox(qx, qy, V, ic, list)
    local gs, _, _, _, _, x1, y1, x2, y2 = E.GroupGrips(V, ic, list)
    return gs ~= nil and qx >= x1 and qx <= x2 and qy >= y1 and qy <= y2
end

-- (1.26.0, the owner: "how about zooming also in workplace?") zoom by f (Alt + wheel, - / +) towards (qx, qy) in the
-- preview (its middle when not given): the point of the icon under the mouse stays under it; 100 - 400 %
function E.ZoomAt(s, f, qx, qy)
    local ic = E.Cur()
    local side = math.min(s:GetWide(), s:GetTall())
    qx, qy = qx or side / 2, qy or side / 2
    local V = E.View(side, ic)
    local u, v = (qx - V.x) / V.Wm, (qy - V.y) / V.Wm
    local z = math.Clamp((St.zoom or 1) * f, 1, 4)
    if z < 1.01 then return E.ZoomTo(1) end
    St.zoom = z
    local W2 = side * E.PreviewScale(ic) * z
    St.panX, St.panY = (side / 2 + u * W2 - qx) / W2, (side / 2 + v * W2 - qy) / W2
    E.ClampPan(ic)
end
function E.ZoomTo(z)
    St.zoom = z
    if z <= 1 then St.panX, St.panY = 0, 0 end
end
-- the view stays over the icon's square (what shows never goes past its edge); at 100 % the icon in the middle
function E.ClampPan(ic)
    local z = St.zoom or 1
    if z <= 1 then
        St.panX, St.panY = 0, 0
        return
    end
    local lim = math.max(0, 0.5 - 0.5 / (E.PreviewScale(ic or E.Cur()) * z))
    St.panX = math.Clamp(St.panX or 0, -lim, lim)
    St.panY = math.Clamp(St.panY or 0, -lim, lim)
end

function E.PreviewPress(s, code)
    E.FlushTyped() -- (1.22.0) a number typed for the part picked now goes to it, before this click picks another
    local ic, locked = E.Cur()
    local V = E.View(math.min(s:GetWide(), s:GetTall()), ic)
    local qx, qy = s:CursorPos()
    -- (1.26.0) the middle button moves the view while zoomed in
    if code == MOUSE_MIDDLE then
        if (St.zoom or 1) > 1 then
            St.drag = { m = "pan", x = qx, y = qy, px = St.panX or 0, py = St.panY or 0, Wm = V.Wm }
            s:MouseCapture(true)
        end
        return
    end
    if code ~= MOUSE_LEFT then return end
    St.snapX, St.snapY, St.snapT = false, false, false
    local ctrl = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
    local list = E.Picked(ic)
    local many = not locked and #list > 1
    -- the grips first: several picked, their box's (size, turn); one, its own
    if not ctrl and many then
        local g, l, t, r, b = E.GroupGripAt(qx, qy, V, ic, list)
        if g then
            local cx, cy = (l + r) / 2, (t + b) / 2
            local px, py = V.x + cx * V.Wm, V.y + cy * V.Wm
            E.Begin("drag:group")
            if g.k == "r" then
                -- (the review) the turn goes round the middle of their places: a turn never moves that point, so turning
                -- back in another drag puts them back (their box's middle moves when they turn)
                local sx, sy = 0, 0
                for _, j in ipairs(list) do sx, sy = sx + ic.parts[j].x, sy + ic.parts[j].y end
                cx, cy = sx / #list, sy / #list
                px, py = V.x + cx * V.Wm, V.y + cy * V.Wm
                St.drag = { m = "gturn", cx = cx, cy = cy, px = px, py = py, a0 = math.atan2(qy - py, qx - px), st = E.GroupStart(ic, list), deg = 0 }
            else
                St.drag = { m = "gsize", cx = cx, cy = cy, px = px, py = py, d0 = math.max(4, math.Distance(qx, qy, px, py)), st = E.GroupStart(ic, list) }
            end
            s:MouseCapture(true)
            return
        end
    elseif not ctrl then
        local g = E.GripAt(qx, qy, V)
        if g then
            local p = ic.parts[St.sel]
            local B = E.PBox(p, V, false)
            E.Begin("drag:" .. St.sel)
            if g.k == "r" then
                St.drag = { m = "turn", cx = B.cx, cy = B.cy, a0 = math.atan2(qy - B.cy, qx - B.cx), t0 = p.turn or 0 }
            elseif g.k == "c" then
                St.drag = { m = "size", cx = B.cx, cy = B.cy, d0 = math.max(4, math.Distance(qx, qy, B.cx, B.cy)), v = p.size }
            else
                local u, v = E.ToLoc(B, qx, qy)
                local ax = g.k == "ex"
                St.drag = { m = ax and "sx" or "sy", B = B, u0 = math.max(4, math.abs(ax and u or v)), v = ax and p.sx or p.sy }
            end
            s:MouseCapture(true)
            return
        end
    end
    local i = E.Hit(qx, qy, V)
    if locked then
        -- a ready icon: a click picks a part to see, an empty place none (nothing moves)
        if i then
            if i ~= St.sel then E.PickPart(i) end
        elseif St.sel ~= 0 then
            E.PickNone()
        end
        return
    end
    if ctrl then
        -- (1.26.0) Ctrl + click: a part more or less; Ctrl on an empty place: a box that adds
        if i then return E.TogglePick(i) end
        St.drag = { m = "box", x0 = qx, y0 = qy, x1 = qx, y1 = qy, add = true }
        s:MouseCapture(true)
        return
    end
    if many and ((i and E.PickedSet(ic)[i]) or (not i and E.InGroupBox(qx, qy, V, ic, list))) then
        -- (1.26.0) one of several picked parts, or their box: they move together. (The second review, as on the
        -- desktop) they move once the mouse has gone a few pixels; let go before that on one of them, it is picked alone
        local l, t, r, b = E.GroupBox(ic, list)
        E.Begin("drag:group")
        St.drag = { m = "gmove", x = qx, y = qy, Wm = V.Wm, st = E.GroupStart(ic, list), gcx = (l + r) / 2, gcy = (t + b) / 2, i = i }
        s:MouseCapture(true)
        return
    end
    if not i then
        -- (1.26.0, the owner: "like we do on the desktop") an empty place: a box to pick parts. (1.23.0) A click there
        -- without a drag picks no part (E.BoxPick)
        St.drag = { m = "box", x0 = qx, y0 = qy, x1 = qx, y1 = qy, add = false }
        s:MouseCapture(true)
        return
    end
    if i ~= St.sel or many then E.PickPart(i) end -- (1.25.0: it is drawn in this voice mode, so the mode stays)
    local p = ic.parts[i]
    E.Begin("drag:" .. St.sel)
    St.drag = { m = "move", x = qx, y = qy, px = p.x, py = p.y, Wm = V.Wm }
    s:MouseCapture(true)
end
function E.PreviewRelease(s)
    s:MouseCapture(false)
    local d = St.drag
    if not d then return end
    St.drag = nil
    St.snapX, St.snapY, St.snapT = false, false, false
    if d.m == "box" then E.BoxPick(d, s) end
    E.Flush()
    -- (1.26.0, the second review) a click on one of several picked parts, without a drag: that one alone, as a click on
    -- its row (on the desktop too)
    if d.m == "gmove" and not d.moved and d.i then E.PickPart(d.i) end
end
-- (1.26.0) The box dragged over an empty place: the parts drawn now (this voice mode) that it touches are picked, as on
-- the desktop (Ctrl: added to those picked). A click without a drag: none picked (1.23.0)
function E.BoxPick(d, s)
    local ic, locked = E.Cur()
    if locked then return end
    local x1, x2 = math.min(d.x0, d.x1), math.max(d.x0, d.x1)
    local y1, y2 = math.min(d.y0, d.y1), math.max(d.y0, d.y1)
    local list = {}
    if x2 - x1 >= S(4) or y2 - y1 >= S(4) then
        local V = E.View(math.min(s:GetWide(), s:GetTall()), ic)
        for i, p in ipairs(ic.parts) do
            if E.Shown(p, ic) then
                local B = E.PBox(p, V, false)
                local bx1, by1, bx2, by2 = math.huge, math.huge, -math.huge, -math.huge
                for _, c in ipairs({ { -B.l, -B.t }, { B.r, -B.t }, { B.r, B.b }, { -B.l, B.b } }) do
                    local x, y = E.ToScr(B, c[1], c[2])
                    bx1, by1, bx2, by2 = math.min(bx1, x), math.min(by1, y), math.max(bx2, x), math.max(by2, y)
                end
                if bx2 >= x1 and bx1 <= x2 and by2 >= y1 and by1 <= y2 then list[#list + 1] = i end
            end
        end
    end
    -- (1.26.3, the second review) a box with Ctrl keeps the main part: the list brings the first part it adds into
    -- sight (as a Ctrl + click in the preview), and stays where it is when it adds none (not the main part's row)
    local show
    if d.add then
        show = false
        local was = E.PickedSet(ic)
        for _, j in ipairs(list) do
            if not was[j] then
                show = j
                break
            end
        end
    end
    if #list > 0 then return E.PickList(list, d.add, nil, show) end
    if not d.add and (St.sel ~= 0 or E.Many(ic)) then E.PickNone() end
end

function E.PreviewMove(s, qx, qy)
    local ic, locked = E.Cur()
    local V = E.View(math.min(s:GetWide(), s:GetTall()), ic)
    local d = St.drag
    if not d then
        local list = E.Picked(ic)
        local many = not locked and #list > 1
        local g
        if many then g = E.GroupGripAt(qx, qy, V, ic, list) else g = E.GripAt(qx, qy, V) end
        local cur = "arrow"
        if g then
            cur = (g.k == "r") and "hand" or ((g.k == "c") and ((g.i % 2 == 0) and "sizenesw" or "sizenwse") or ((g.k == "ex") and "sizewe" or "sizens"))
        elseif E.Hit(qx, qy, V) or (many and E.InGroupBox(qx, qy, V, ic, list)) then
            cur = locked and "hand" or "sizeall"
        end
        if s.vsCursor ~= cur then
            s.vsCursor = cur
            s:SetCursor(cur)
        end
        return
    end
    -- (1.26.2, the review) a look's place being dragged in "In game" (its view has the mouse): nothing here
    if d.m == "at" then return end
    -- (1.26.0) the view moved (the middle button), the box to pick parts
    if d.m == "pan" then
        St.panX, St.panY = d.px - (qx - d.x) / d.Wm, d.py - (qy - d.y) / d.Wm
        E.ClampPan(ic)
        return
    elseif d.m == "box" then
        d.x1, d.y1 = qx, qy
        return
    end
    if locked then return end
    if d.m == "gmove" or d.m == "gsize" or d.m == "gturn" then
        -- (1.26.0) several picked, as one: their layout stays
        if d.m == "gmove" then
            if not d.moved then
                if math.Distance(qx, qy, d.x, d.y) < S(4) then return end
                d.moved = true
            end
            local dx, dy = (qx - d.x) / d.Wm, (qy - d.y) / d.Wm
            -- their middle snaps to the square's middle
            St.snapX, St.snapY = math.abs(d.gcx + dx) < 0.025, math.abs(d.gcy + dy) < 0.025
            if St.snapX then dx = -d.gcx end
            if St.snapY then dy = -d.gcy end
            E.GroupMoveBy(d.st, dx, dy)
        elseif d.m == "gsize" then
            E.GroupScale(d.st, d.cx, d.cy, math.Distance(qx, qy, d.px, d.py) / d.d0)
        else
            local deg = math.deg(math.atan2(qy - d.py, qx - d.px) - d.a0)
            deg = ((deg + 180) % 360 + 360) % 360 - 180
            local sn = math.Round(deg / 45) * 45
            St.snapT = math.abs(deg - sn) < 5
            local want = math.Round(St.snapT and sn or deg)
            -- (the review) a turn that doesn't fit in the square is left out: they stay at the last one that fits
            if E.GroupTurn(d.st, d.cx, d.cy, want) then d.deg = want else St.snapT = false end
        end
        if St.pend then St.pend.at = RealTime() + 0.8 end
        E.Changed(ic)
        E.SyncSliders()
        return
    end
    local p = ic.parts[St.sel]
    if not p then return end
    if d.m == "turn" then
        local deg = d.t0 + math.deg(math.atan2(qy - d.cy, qx - d.cx) - d.a0)
        deg = ((deg + 180) % 360 + 360) % 360 - 180
        local sn = math.Round(deg / 45) * 45
        St.snapT = math.abs(deg - sn) < 5
        p.turn = math.Clamp(math.Round(St.snapT and sn or deg), -180, 180)
    elseif d.m == "move" then
        local nx, ny = d.px + (qx - d.x) / d.Wm, d.py + (qy - d.y) / d.Wm
        St.snapX, St.snapY = math.abs(nx) < 0.025, math.abs(ny) < 0.025
        p.x = St.snapX and 0 or math.Clamp(math.Round(nx * 1000) / 1000, -0.45, 0.45)
        p.y = St.snapY and 0 or math.Clamp(math.Round(ny * 1000) / 1000, -0.45, 0.45)
    elseif d.m == "size" then
        p.size = math.Round(math.Clamp(d.v * math.Distance(qx, qy, d.cx, d.cy) / d.d0, 0.4, 1.5) * 100) / 100
    else
        local u, v = E.ToLoc(d.B, qx, qy)
        local nv = math.Clamp(d.v * math.abs((d.m == "sx") and u or v) / d.u0, 0.3, 2.5)
        if math.abs(nv - 1) < 0.05 then nv = 1 end
        p[d.m] = math.Round(nv * 100) / 100
    end
    if St.pend then St.pend.at = RealTime() + 0.8 end
    E.Changed(ic)
    E.SyncSliders()
end

-- The icon above a head, on a night, day or snow map: its middle over the head, its bottom on the tip just above it;
-- (1.26.2) or where its look was placed over the head. (1.26.2, the review) The head as the game shows a player about
-- 2 m away (VIEW_HEAD_R, VIEW_TIP_GAP at E.ViewPpu pixels per unit; 1.26.1's head was smaller and right under the tip),
-- so a look placed on it here sits so on near heads in game, and on far ones too (its place up or down is in units)
function E.ViewPpu() return (SD.AT_PPU or 0.1) * S(36) end
function E.PaintGame(s, w, h)
    local b = BGS[St.bg] or BGS.day
    draw.RoundedBox(S(8), 0, 0, w, h, b[1])
    surface.SetDrawColor(b[2])
    surface.DrawRect(0, math.floor(h * 0.8), w, h - math.floor(h * 0.8))
    local ic = E.Cur()
    local ppu = E.ViewPpu()
    local hr = math.floor(VIEW_HEAD_R * ppu + 0.5)
    local tip = h - S(70)
    local hx, hy = w / 2, tip + math.floor(VIEW_TIP_GAP * ppu + 0.5) + hr
    draw.RoundedBox(hr, hx - hr, hy - hr, hr * 2, hr * 2, b[3])
    draw.RoundedBox(S(12), hx - math.floor(hr * 1.7), hy + hr + S(2), math.floor(hr * 1.7) * 2, S(60), b[3])
    local talk = ic.kind ~= "type"
    local ox, oy = s:LocalToScreen(0, 0)
    -- (1.26.2) while a look's place is dragged: the head's middle and the tip, cyan where the look snaps back to them
    local d = St.drag
    if d and d.m == "at" then
        surface.SetDrawColor(St.snapX and Color(56, 189, 248, 240) or Color(172, 184, 204, 70))
        surface.DrawLine(hx, 0, hx, h)
        surface.SetDrawColor(St.snapY and Color(56, 189, 248, 240) or Color(172, 184, 204, 70))
        surface.DrawLine(0, tip, w, tip)
    end
    SD.DrawIcon(ic, hx, tip, E.GameSize(ic), talk and E.Loud() or 0, 1, St.mode, LocalPlayer(), ox, oy, not talk, E.Clock(), St.still, true, ppu)
end

-- (1.26.2, the owner: "I want to be able to move pieces over players heads ... it is me who decides how and where the
-- pieces may be, left or right, up or down") A drag in "In game, above the head" moves the look of the voice under the
-- preview (a typing icon: its one look) over the head, as one undo step, just as far as the mouse goes: x in parts of
-- its square, y in the game's units (ST.CleanAt). Within S(4) of its own place it snaps back to it (the lines show it).
-- Only above heads (in game, Try it in game and this view); the tiles and the pickers show each look centred, the
-- preview square its parts where they are. A ready icon or an example doesn't move.
function E.GameMode(ic) return SD.DrawMode(ic, St.mode, ic.kind == "type") end
function E.GameSize(ic) return S(36) * ((ic.kind ~= "type") and MSIZE[St.mode] or 1) end
function E.AtMoved()
    local ic, locked = E.Cur()
    if locked then return false end
    local x, y = SD.At(ic, E.GameMode(ic))
    return x ~= 0 or y ~= 0
end
-- sets one look's place; back at 0, 0 it is removed (an icon without a moved look has no "at", as before 1.26.2)
function E.SetAt(ic, key, x, y)
    if x == 0 and y == 0 then
        if istable(ic.at) then
            ic.at[key] = nil
            if next(ic.at) == nil then ic.at = nil end
        end
        return
    end
    if not istable(ic.at) then ic.at = {} end
    ic.at[key] = { x = x, y = y }
end
function E.GamePress(s, code)
    if code ~= MOUSE_LEFT or St.drag then return end
    E.FlushTyped()
    local ic, locked = E.Cur()
    if locked then return end
    local m = E.GameMode(ic)
    if not SD.Place(ic, m) then return end -- (nothing drawn in this voice: nothing to place)
    local ax, ay = SD.At(ic, m)
    local qx, qy = s:CursorPos()
    E.Begin("at")
    St.drag = { m = "at", d = ic, pnl = s, key = SD.AtKey(m), x = qx, y = qy, ax = ax, ay = ay, W = 2 * E.GameSize(ic), ppu = E.ViewPpu() }
    St.snapX, St.snapY = false, false
    s:MouseCapture(true)
end
function E.GameMove(s, qx, qy)
    local ic, locked = E.Cur()
    local d = St.drag
    if not d then
        local cur = (not locked and SD.Place(ic, E.GameMode(ic))) and "sizeall" or "arrow"
        if s.vsCursor ~= cur then
            s.vsCursor = cur
            s:SetCursor(cur)
        end
        return
    end
    if d.m ~= "at" or d.d ~= ic then return end -- (another icon now: the drag was for the one before)
    local nx, ny = d.ax + (qx - d.x) / d.W, d.ay + (qy - d.y) / d.ppu
    -- (the review) the snap in pixels on the screen: 0.025 of this small square was about 2 px, too little for a hand
    St.snapX, St.snapY = math.abs(nx) * d.W < S(4), math.abs(ny) * d.ppu < S(4)
    local M, MY = ST.AT_MAX or 1, ST.AT_MAX_Y or 16
    nx = St.snapX and 0 or math.Clamp(math.Round(nx * 1000) / 1000, -M, M)
    ny = St.snapY and 0 or math.Clamp(math.Round(ny * 100) / 100, -MY, MY)
    E.SetAt(ic, d.key, nx, ny)
    if St.pend then St.pend.at = RealTime() + 0.8 end
    E.Changed(ic)
end
function E.GameRelease(s)
    s:MouseCapture(false)
    local d = St.drag
    if not d or d.m ~= "at" then return end
    E.GameDragEnd()
end
function E.GameDragEnd()
    local d = St.drag
    if d and IsValid(d.pnl) then d.pnl:MouseCapture(false) end -- (the view lets go of the mouse in any case)
    St.drag = nil
    St.snapX, St.snapY = false, false
    E.Flush()
end
-- Reset place: the look of the voice under the preview back in its own place (one undo step)
function E.ResetAt()
    local ic, locked = E.Cur()
    if locked then return end
    local key = SD.AtKey(E.GameMode(ic))
    E.Step(function(d) E.SetAt(d, key, 0, 0) end)
end

--------------------------------------------------------------------------------
-- THE SETTINGS OF THE PICKED PART, its colour among them (1.22.2; Custom color opens a small panel over them)
--------------------------------------------------------------------------------
-- (1.26.0, the owner picked "shared settings + actions") Several picked: how many and which, then what they share
-- (Style when all are of one type, With the voice, Shows, the colour, the switches; a value they don't all have shows
-- "(mixed)") and the actions. Each change goes to all of them, as one undo step. Their place, size and turn: their box
-- in the preview, the arrow keys, Ctrl + wheel.
function E.RightMany(rs, ic)
    local list = E.Picked(ic)
    local n = #list
    local typing = ic.kind == "type"
    -- the colour shown is the main part's: one with colours (a frame while its inside is being picked)
    local anyFrame, firstFrame, firstColor = false, nil, nil
    for _, i in ipairs(list) do
        local q = ic.parts[i]
        if q.type == "frame" then
            anyFrame = true
            firstFrame = firstFrame or i
        end
        if not E.OwnColors(q) then firstColor = firstColor or i end
    end
    if St.tgt == "color2" and not anyFrame then St.tgt = "color" end
    local main = ic.parts[St.sel]
    if St.tgt == "color2" and main.type ~= "frame" then
        St.sel = firstFrame
    elseif E.OwnColors(main) and firstColor then
        St.sel = firstColor
    end
    main = ic.parts[St.sel]
    E.Text(rs, n .. " parts picked", "VS_Lbl", C.text)
    local names = {}
    for _, i in ipairs(list) do names[#names + 1] = E.Label(ic, i) end
    E.Text(rs, table.concat(names, ", "), "VS_Bdg", C.sub)
    if St.tips then -- (1.26.1: with Tips only)
        E.Text(rs, "Move them in the preview (drag a picked part or their box), size them with its corners or Ctrl + wheel, turn them with its circle; the arrow keys move them too. A change here goes to all of them.", "VS_Bdg", C.dim, S(2))
    end
    local function Set(key, v)
        E.Step(function()
            for _, i in ipairs(list) do ic.parts[i][key] = v end
        end)
    end
    -- Style: only when all of them are of one type with styles
    local t0, same = main.type, true
    for _, i in ipairs(list) do
        if ic.parts[i].type ~= t0 then same = false end
    end
    local kinds = ST.KINDS[t0]
    if same and kinds and t0 ~= "picture" then
        local kl = {}
        for _, k in ipairs(kinds) do kl[#kl + 1] = { k, KIND_NAMES[t0][k] or k } end
        local cur = E.AllSame(ic, list, "kind")
        local cb = E.Combo(rs, "Style", kl, cur, function(v)
            Set("kind", v)
            E.ShowPicked(false) -- (1.26.3, the reviews: the rows show their style by themselves; the list stays where it is)
            E.Right()
        end)
        if cur == nil then cb:SetValue("(mixed)") end
        E.TileCombo(cb, "kind", kl)
    end
    local reacts = {}
    for _, k in ipairs(ST.REACTS) do reacts[#reacts + 1] = { k, REACT_NAMES[k] } end
    local rcur = E.AllSame(ic, list, "react")
    local rcb = E.Combo(rs, typing and "While typing" or "With the voice", reacts, rcur, function(v)
        Set("react", v)
        E.Right()
    end)
    if rcur == nil then rcb:SetValue("(mixed)") end
    E.TileCombo(rcb, "react", reacts)
    if not typing then
        local wcur = E.AllSame(ic, list, "when")
        local wcb = E.Combo(rs, "Shows", WHENS, wcur, function(v) E.SetWhen(v) end)
        if wcur == nil then wcb:SetValue("(mixed)") end
    end
    if firstColor then E.ColorBlock(rs, main) end
    -- the switches: On when all of them have it; a click: all on, or all off when all had it
    local tog = E.Flow(rs, S(5))
    local function Toggle(key, text, tip)
        local function All()
            for _, i in ipairs(list) do
                if not ic.parts[i][key] then return false end
            end
            return true
        end
        local b = E.Btn(tog, text .. ": " .. (All() and "On" or "Off"), nil, S(28), function()
            Set(key, not All())
            E.Right()
        end, All)
        b:SetTooltip(tip)
    end
    if not typing then Toggle("mc", "Whisper / shout colors", "Pale while whispering, orange while shouting") end
    Toggle("shadow", "Dark shadow", "A dark copy behind each of them, so they show on bright maps")
    Toggle("rainbow", "Rainbow", "Their colors change by themselves")
    Toggle("flip", "Flip", "Each of them mirrored left to right")
    local acts = E.Flow(rs, S(5))
    E.Btn(acts, "Center", nil, S(28), function() E.CenterPicked() end):SetTooltip("Puts them, as they are, in the middle of the frame, or of the square")
    local anyOn = false
    for _, i in ipairs(list) do
        if ic.parts[i].on then anyOn = true end
    end
    E.Btn(acts, anyOn and "Hide" or "Show", nil, S(28), function() E.HidePart() end)
    local cp = E.Btn(acts, "Copy parts", nil, S(28), function() E.CopyPart() end)
    cp.vsOff = #ic.parts + n > MAX_PARTS
    cp:SetTooltip(cp.vsOff and (MAX_PARTS .. " parts at most") or "A copy of each, a little to the side (Ctrl + D)")
    E.Btn(acts, "Reset parts", nil, S(28), function() E.ResetPart() end):SetTooltip("Size, width, height, place, turn and flip of each back to how it started")
    E.Btn(acts, "Remove", nil, S(28), function() E.RemovePart() end, nil, true):SetTooltip("Takes them away (Delete). Undo brings them back.")
    E.ColorPop()
end

function E.Right()
    local rs = U.right
    if not IsValid(rs) then return end
    E.Hold()
    E.CloseTiles() -- (1.25.0: its box is made again; a pick closes it too)
    rs:Clear()
    U.sliders, U.color, U.pics = {}, nil, nil
    U.colorTop, U.readyFlow, U.lastFlow = nil, nil, nil
    U.nameBox = nil
    U.linkNote = nil -- (1.22.0) a refused link's note: until the column is made again (another picture, part, Undo ...)
    local p, ic, locked = E.Part()
    -- (1.26.0) several picked: what they share, and what is done to all of them
    if p and not locked and E.Many(ic) then return E.RightMany(rs, ic) end
    if p and p.type ~= "frame" then St.tgt = "color" end -- (only a frame has an inside to colour)
    if not p then
        -- (1.23.0: with parts but none picked, after a click on an empty place of the preview)
        local none = (#ic.parts == 0) and (locked and "" or "Add a part on the left.")
            or (locked and "Click a part to see what it is." or "Click a part in the preview or in the list to change it.")
        E.Text(rs, none, "VS_Txt", C.dim)
        E.ColorPop()
        return
    end
    E.Text(rs, function() return E.Label(ic, St.sel) .. (locked and (": " .. E.Desc(p)) or "") end, "VS_Lbl", C.text)
    if locked then
        E.Text(rs, ic.example and "Examples can't be changed. Make a copy to play with it." -- (1.26.1)
            or "Ready icons can't be changed. Make a copy. Every piece of them is also a Style here.", "VS_Txt", C.dim)
        E.ColorPop()
        return
    end
    local typing = ic.kind == "type"
    -- (1.24.0) the part's own name, shown in the list (empty: "Frame 2" and so on); the typing is one undo step
    do
        local r = E.Row(rs, "Part name") -- (not just "Name": the icon's own name is in the head)
        local tx = vgui.Create("DTextEntry", r)
        tx:SetFont("VS_Txt")
        tx:SetText(p.name or "")
        tx:SetPlaceholderText(E.Label(ic, St.sel, true))
        tx.vsCommit, tx.vsFlush = true, false -- (E.FlushTyped takes it by its Enter)
        tx.OnChange = function(s)
            if E.Cur() ~= ic then return end -- (a box left from an icon that went)
            local v = s:GetValue() or ""
            local clean = ST.CleanPartName(v)
            s.vsTag = "name:" .. St.sel -- (1.26.2: OnLoseFocus flushes only this step)
            E.Begin(s.vsTag)
            p.name = clean
            E.Changed(ic)
            -- too long or with control characters: the box keeps what is kept (spaces being typed stay)
            local n = utf8.len(v)
            if not n or n > ST.MAX_PART_NAME or string.find(v, "%c") then
                s:SetText(clean or "")
                s:SetCaretPos(utf8.len(clean or "") or 0) -- (the box counts letters, not bytes: ą, ż)
            end
        end
        tx.OnEnter = function() E.Flush() end
        tx.OnLoseFocus = function(s) if St.pend and St.pend.tag == s.vsTag then E.Flush() end end -- (1.26.2: as Name's)
        r.PerformLayout = function(s, w, h)
            tx:SetPos(s.vsLabelW, 0)
            tx:SetSize(math.min(S(240), w - s.vsLabelW), h)
        end
        U.nameBox = tx -- (1.25.0: Rename in the part's menu)
    end
    local kinds = ST.KINDS[p.type]
    if kinds and p.type ~= "picture" then
        local list = {}
        for _, k in ipairs(kinds) do list[#list + 1] = { k, KIND_NAMES[p.type][k] or k } end
        local cb = E.Combo(rs, "Style", list, p.kind, function(v)
            if v == p.kind then return end
            E.Step(function() p.kind = v end)
            E.ShowPicked(false) -- (1.26.3, the reviews: the list stays where it is)
            E.Right()
        end)
        E.TileCombo(cb, "kind", list) -- (1.25.0: it opens tiles, each the part in that style)
    end
    if p.type == "lines" and p.kind ~= "pixel" then
        local r = E.Row(rs, "How many")
        local btns = {}
        for n = 3, 5 do
            btns[#btns + 1] = E.Btn(r, tostring(n), S(40), S(28), function()
                E.Step(function() p.n = n end)
                E.ShowPicked(false) -- (1.26.3, the reviews: the list stays where it is)
            end, function() return (p.n or 3) == n end)
        end
        r.PerformLayout = function(s, w, h)
            local bw = math.floor((w - s.vsLabelW - S(8)) / 3)
            for k, b in ipairs(btns) do
                b:SetSize(bw, h)
                b:SetPos(s.vsLabelW + (k - 1) * (bw + S(4)), 0)
            end
        end
    end
    if p.type == "picture" then E.PictureRows(rs, p) end
    if p.type == "avatar" and St.tips then E.Text(rs, "The talking player's own Steam picture in a ring. The ring takes the color.", "VS_Bdg", C.dim) end
    if p.type == "letters" then
        local r = E.Row(rs, "Letters")
        local tx = vgui.Create("DTextEntry", r)
        tx:SetFont("VS_Txt")
        tx:SetText(p.text or "")
        tx.vsCommit, tx.vsFlush = true, false -- (1.22.0: E.FlushTyped takes it by its Enter)
        tx.OnChange = function(s)
            if E.Cur() ~= ic then return end -- (1.22.0) a box left from an icon that went (deleted, or gone on the server)
            local v = s:GetValue() or ""
            local clean = ST.CleanPart({ type = "letters", text = v }).text
            s.vsTag = "text:" .. St.sel -- (1.26.2: OnLoseFocus flushes only this step)
            E.Begin(s.vsTag)
            p.text = clean
            E.Changed(ic)
            if clean ~= v then
                s:SetText(clean)
                s:SetCaretPos(utf8.len(clean) or 0) -- (1.24.0: in letters, as the box counts them)
            end
        end
        tx.OnEnter = function() E.Flush() end
        tx.OnLoseFocus = function(s) if St.pend and St.pend.tag == s.vsTag then E.Flush() end end -- (1.26.2: as Name's)
        r.PerformLayout = function(s, w, h)
            tx:SetPos(s.vsLabelW, 0)
            tx:SetSize(math.min(S(120), w - s.vsLabelW), h)
        end
    end
    E.Slider(rs, "Size", "size", 0.4, 1.5, 2, 1)
    E.Slider(rs, "Width", "sx", 0.3, 2.5, 2, 1)
    E.Slider(rs, "Height", "sy", 0.3, 2.5, 2, 1)
    E.Slider(rs, "Left / right", "x", -0.45, 0.45, 2, 0)
    E.Slider(rs, "Up / down", "y", -0.45, 0.45, 2, 0)
    E.Slider(rs, "Turn (°)", "turn", -180, 180, 0, 0)
    local reacts = {}
    for _, k in ipairs(ST.REACTS) do reacts[#reacts + 1] = { k, REACT_NAMES[k] } end
    local rcb = E.Combo(rs, typing and "While typing" or "With the voice", reacts, p.react, function(v)
        E.Step(function() p.react = v end)
        E.Right() -- (1.25.0: a pick from the tiles shows in the box)
    end)
    E.TileCombo(rcb, "react", reacts) -- (1.25.0: it opens tiles, each the part moving that way)
    if not typing then
        -- (1.24.0) also "Only at normal voice": each voice mode can have a look of its own (marked W / N / S in the list).
        -- (1.25.0) The preview goes to that voice mode (E.SetWhen), so the part stays in sight.
        E.Combo(rs, "Shows", { { "always", "Always" }, { "whisper", "Only while whispering" }, { "normal", "Only at normal voice" },
            { "shout", "Only while shouting" } }, p.when, function(v) E.SetWhen(v) end)
        local need = VS.StudioDraw and VS.StudioDraw.WHEN_MODE[p.when]
        if need and St.mode ~= need then
            E.Text(rs, "Pick " .. ({ "Whisper", "Normal", "Shout" })[need] .. " under the preview to see it.", "VS_Bdg", C.amber)
        end
    end
    E.ColorBlock(rs, p)
    local tog = E.Flow(rs, S(5))
    local function Toggle(key, text, tip)
        local b = E.Btn(tog, text .. ": " .. (p[key] and "On" or "Off"), nil, S(28), function()
            E.Step(function() p[key] = not p[key] end)
            E.Right()
        end, function() return p[key] == true end)
        b:SetTooltip(tip)
    end
    if not typing and not E.OwnColors(p) then Toggle("mc", "Whisper / shout colors", "Pale while whispering, orange while shouting") end
    Toggle("shadow", "Dark shadow", "A dark copy behind it, so it shows on bright maps. Try Day or Snow under the preview.")
    if not E.OwnColors(p) then Toggle("rainbow", "Rainbow", "The color changes by itself") end
    -- (1.22.0) only for parts drawn mirrored: letters and the Steam picture never are (mirrored text can't be drawn, a
    -- mirrored face looks wrong), so there it changed nothing but still made an undo step and "Not saved yet"
    if p.type ~= "letters" and p.type ~= "avatar" then Toggle("flip", "Flip", "Mirror it left to right") end
    -- (1.25.0) the same actions as the part's right-click menu and the keys (E.CenterPicked ... E.RemovePart)
    local acts = E.Flow(rs, S(5))
    E.Btn(acts, "Center", nil, S(28), function() E.CenterPicked() end):SetTooltip("Puts this part in the middle of the frame, or of the square when there is no frame")
    E.Btn(acts, p.on and "Hide" or "Show", nil, S(28), function() E.HidePart() end)
    local cp = E.Btn(acts, "Copy part", nil, S(28), function() E.CopyPart() end)
    cp.vsOff = #ic.parts >= MAX_PARTS
    cp:SetTooltip(cp.vsOff and (MAX_PARTS .. " parts at most") or "A copy of this part, a little to the side (Ctrl + D)")
    E.Btn(acts, "Reset part", nil, S(28), function() E.ResetPart() end):SetTooltip("Size, width, height, place, turn and flip back to how this part started")
    E.Btn(acts, "Remove", nil, S(28), function() E.RemovePart() end, nil, true):SetTooltip("Takes this part away (Delete). Undo brings it back.")
    E.ColorPop()
end

-- A short name for a picture: its file name, or the folder before it when the file name says nothing (Giphy's
-- giphy.gif, 200.gif)
function E.PicName(url)
    local path = string.match(tostring(url), "^[^?#]*") or ""
    local segs = string.Explode("/", path)
    local f = segs[#segs] or ""
    if f == "" then f = "picture" end
    local low = string.lower(f)
    if (string.match(low, "^giphy[%w%-]*%.%a+$") or string.match(low, "^%d+w?%.%a+$")) and #segs > 1 and segs[#segs - 1] ~= "" then f = segs[#segs - 1] end
    return f
end

-- What the game knows of a picture's link right now (the line under the link box)
function E.PicStatus(p)
    if p.url == "" then return "No picture yet: paste a link, then Load", C.sub end
    local name = E.PicName(p.url)
    if (VS.CustomIconsFrom or 0) > RealTime() then return "Waiting: pictures load 15 seconds after joining", C.sub end
    local e = PI.List[p.url]
    if not e or e.state == nil or e.state == "loading" then return "Loading " .. name .. "...", C.sub end
    if e.state == "cutting" then return "Cutting " .. name .. " into frames...", C.sub end
    if e.state == "failed" then
        local tip = ""
        local why = tostring(e.why)
        if string.find(p.url, "giphy.com/media/", 1, true) and (string.find(why, "bigger", 1, true) or string.find(why, "too big", 1, true)) then
            tip = " Tip: change giphy.gif to 200.gif at the end of the link."
        end
        return "✕ " .. name .. ": " .. tostring(e.why) .. "." .. tip, Color(248, 113, 113)
    end
    local info = (e.count and e.count > 1) and ("GIF, " .. e.count .. " frames") or "picture"
    return "✔ " .. name .. ": " .. info .. ", " .. tostring(e.w or "?") .. " x " .. tostring(e.h or "?") .. ". Every player downloads it from this link.", Color(134, 239, 172)
end

function E.PictureRows(rs, p)
    local ic = E.Cur()
    local r = E.Row(rs, nil)
    local link = vgui.Create("DTextEntry", r)
    link:SetFont("VS_Txt")
    link:SetPlaceholderText("https://.../picture.gif")
    link:SetText(p.url or "")
    local function Load()
        local v = string.Trim(link:GetValue() or "")
        local clean, why = ST.CleanUrl(v)
        if not clean then
            U.linkNote = "✕ It needs " .. tostring(why) .. "." -- (1.22.0: kept by the panel, not on the part)
            return UI.MenuSound("buttons/button10.wav")
        end
        U.linkNote = nil
        E.Step(function()
            p.url = clean
            p.kind = string.match(string.lower(string.match(clean, "^[^?#]*") or clean), "%.gif$") and "gif" or "png"
        end)
        UI.Send("pics_add", function()
            net.WriteString(clean)
            net.WriteString(E.PicName(clean))
        end)
        E.ShowPicked(false) -- (1.26.3, the reviews: the list stays where it is)
        E.Right()
    end
    local ld = E.Btn(r, "Load", nil, S(30), Load)
    link.OnEnter = Load
    r.PerformLayout = function(_, w, h)
        link:SetPos(0, 0)
        link:SetSize(w - ld:GetWide() - S(6), h)
        ld:SetPos(w - ld:GetWide(), 0)
    end
    E.Text(rs, function()
        if U.linkNote then return U.linkNote end
        return (E.PicStatus(p))
    end, "VS_Bdg", function()
        if U.linkNote then return Color(248, 113, 113) end
        local _, col = E.PicStatus(p)
        return col
    end)
    E.Text(rs, "png, jpg or gif link (not webp): right-click a picture, Copy image address. Not Discord (its links expire). Pictures up to 512 px and 1 MB, GIFs up to 4 MB.", "VS_Bdg", C.dim)
    E.Text(rs, function()
        local data = UI.Data()
        return "Your pictures (" .. #((data and data.pictures) or {}) .. " / " .. ST.MAX_PICTURES .. ", click one to use it)"
    end, "VS_Bdg", C.sub)
    -- the pictures, 2 rows that scroll
    local box = vgui.Create("DScrollPanel", rs)
    box:Dock(TOP)
    box:DockMargin(0, 0, 0, S(6))
    box:SetTall(2 * (S(52) + H("VS_Bdg") + S(4)) + S(14))
    box.Paint = function(_, w, h) draw.RoundedBox(S(6), 0, 0, w, h, PREVIEW_BG) end
    U.pics = E.Flow(box, S(4))
    U.pics:DockMargin(S(4), S(4), S(4), S(4))
    U.picsFor = p
    E.PicTiles()
    if p.kind == "gif" or ((PI.List[p.url] or {}).count or 0) > 1 then
        E.Combo(rs, "GIF plays", { { "gif", "By itself" }, { "voice", "Only while talking" } }, p.play, function(v) E.Step(function() p.play = v end) end)
    end
    E.Combo(rs, "Colors", { { "own", "Original" }, { "one", "One color" } }, p.tint, function(v)
        E.Step(function() p.tint = v end)
        E.Right()
    end)
    U.picsVersion = VS.StudioPicturesVersion
    return ic
end

function E.PicTiles()
    local f, p = U.pics, U.picsFor
    if not IsValid(f) or not p then return end
    f:Clear()
    local data = UI.Data()
    local list = (data and data.pictures) or {}
    if #list == 0 then
        local none = vgui.Create("DPanel", f)
        none:SetSize(S(240), S(30))
        none.Paint = function(_, _, h) draw.SimpleText("Load a link above: it lands here", "VS_Bdg", S(4), h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    for _, q in ipairs(list) do
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetSize(S(56), S(52) + H("VS_Bdg") + S(4))
        b:SetTooltip(q.url)
        b.vsXHover = false
        local shown = { type = "picture", on = true, url = q.url, kind = "png", play = "gif", tint = "own", color = "#FFFFFF", size = 1, sx = 1, sy = 1, x = 0, y = 0,
            turn = 0, react = "none", when = "always" }
        local one = { parts = { shown } }
        b.Paint = function(s, w)
            local cur = p.url == q.url
            draw.RoundedBox(S(5), 0, 0, w, s:GetTall(), cur and C.accent or (s:IsHovered() and C.btnHover or C.btn))
            local m = S(3)
            draw.RoundedBox(S(4), m, m, w - m * 2, w - m * 2, Color(58, 68, 86))
            local ox, oy = s:LocalToScreen(0, 0)
            SD.DrawSquare(one, w / 2, w / 2, (w - m * 2) * 2, 1, 1, 2, nil, ox, oy, false, E.Clock(), St.still) -- (its longer side: 0.95 of the square)
            draw.SimpleText(UI.FitText(q.name ~= "" and q.name or E.PicName(q.url), "VS_Bdg", w - S(4)), "VS_Bdg", w / 2, w - m + S(2), cur and ON_ACCENT or C.text, TEXT_ALIGN_CENTER)
            draw.SimpleText("×", "VS_Bdg", w - S(4), 0, s.vsXHover and Color(255, 120, 120) or Color(252, 165, 165), TEXT_ALIGN_RIGHT)
        end
        b.Think = function(s)
            local x, y = s:CursorPos()
            s.vsXHover = s:IsHovered() and x > s:GetWide() - S(16) and y < S(16)
        end
        b.DoClick = function(s)
            if s.vsXHover then
                UI.Click()
                UI.Send("pics_del", function() net.WriteString(q.url) end)
                return
            end
            if p.url == q.url then return end
            UI.Click()
            E.Step(function()
                p.url = q.url
                p.kind = string.match(string.lower(string.match(q.url, "^[^?#]*") or q.url), "%.gif$") and "gif" or "png"
            end)
            E.ShowPicked(false) -- (1.26.3, the reviews: the list stays where it is)
            E.Right()
        end
    end
    f:InvalidateLayout()
end

--------------------------------------------------------------------------------
-- THE COLOUR: Edge / Inside for frames, the spectrum and brightness, the code, R / G / B, ready and last colours
--------------------------------------------------------------------------------
function E.ApplyColor(hex, keepHsv)
    local p, d = E.Part()
    if not E.HasColor() then return end
    -- (1.22.0) a colour from anywhere but the code box is newer than a code typed there and not yet sent: that one
    -- must not come back when the box loses the keyboard
    local cp = U.color
    if cp and not cp.applyingTyped then cp.hexTyped = false end
    E.Begin("color:" .. St.sel .. ":" .. St.tgt)
    -- (1.26.0) several picked: each that takes it (not one with its own colours; the inside: frames only)
    for _, i in ipairs(E.Picked(d)) do
        local q = d.parts[i]
        if q == p or (not E.OwnColors(q) and (St.tgt == "color" or q.type == "frame")) then q[St.tgt] = hex end
    end
    E.Changed(d)
    E.ShowColor(hex, keepHsv)
end
-- (1.26.0) Default color with several picked: each gets its own first colour back (the inside: frames only)
function E.DefaultColors()
    local ic, locked = E.Cur()
    if locked then return end
    local list = E.Picked(ic)
    E.FlushTyped()
    E.Step(function()
        for _, i in ipairs(list) do
            local q = ic.parts[i]
            if not E.OwnColors(q) then
                if St.tgt == "color2" then
                    if q.type == "frame" then q.color2 = q._def2 or ST.DEFAULT_INSIDE end
                else
                    q.color = q._def or ST.DEFAULT_COLOR[q.type]
                end
            end
        end
    end)
    local p = E.Part()
    if p and p[St.tgt] then E.ShowColor(p[St.tgt]) end
end
function E.Remember()
    local p = E.Part()
    if not E.HasColor() then return end
    local c = p[St.tgt]
    local list = { c }
    for _, v in ipairs(St.recent) do
        if v ~= c and #list < 8 then list[#list + 1] = v end
    end
    St.recent = list
    if IsValid(U.lastFlow) then
        local was = U.lastFlow:IsVisible()
        E.Swatches(U.lastFlow, St.recent, "Your last colors")
        -- (1.22.2) the line just came: Custom color keeps its place until the line has its own (laid out next frame)
        if was ~= U.lastFlow:IsVisible() and IsValid(U.pop) then U.pop.vsSettled, U.pop.vsWantX = false, nil end
    end
end
function E.ShowColor(hex, keepHsv)
    local r, g, b = RgbOf(hex)
    if not keepHsv then
        local h, s, v = ToHsv(r, g, b)
        if s > 0 then St.H = h end
        St.SA, St.VA = s, v
    end
    local cp = U.color
    if not cp then return end
    -- the code box shows the colour, also while it has the keyboard when the colour came from elsewhere (a click on
    -- the colour field), not while it is the one being typed in
    if IsValid(cp.hex) and (vgui.GetKeyboardFocus() ~= cp.hex or not cp.applyingTyped) then
        cp.settingHex = true
        cp.hex:SetText(hex)
        cp.settingHex = false
    end
    cp.err = nil
    -- (1.22.0) R / G / B follow it unless their bar or knob is dragged, also while a number box has the keyboard: a
    -- number typed there before this change then doesn't come back when the box is left (see sl.Sync in E.Slider).
    -- That box shows the colour now, like the code box: also a click that kept its value (green to blue: R stays 0)
    -- leaves nothing typed to take.
    for i, v in ipairs({ r, g, b }) do
        local sl = cp.rgb[i]
        -- (not a box being typed in while another channel's bar, knob or box changes the colour: that change leaves this
        -- channel's value as it was, and its slider, left as it is (a drag leaves it between whole numbers), keeps the
        -- typed number counting when the box is left)
        if IsValid(sl) and not sl.Slider:IsEditing() and not (cp.fromChannel and vgui.GetKeyboardFocus() == sl.TextArea) then
            sl.syncing = true
            sl:SetValue(v)
            sl.syncing = false
            if vgui.GetKeyboardFocus() == sl.TextArea then sl.TextArea:SetText(tostring(v)) end
        end
    end
end
-- Round colour buttons, made again when the list changes. (1.22.2) label: a word before them (Your last colors); then
-- the line is hidden while the list is empty
function E.Swatches(flow, list, label)
    flow:Clear()
    if label then
        local t = vgui.Create("DPanel", flow)
        t:SetSize(UI.TextW("VS_Bdg", label) + S(6), S(24))
        t.Paint = function(_, _, h) draw.SimpleText(label, "VS_Bdg", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        local show = #list > 0
        if flow:IsVisible() ~= show then
            flow:SetVisible(show)
            local par = flow:GetParent()
            if IsValid(par) then par:InvalidateLayout() end
        end
    end
    for _, c in ipairs(list) do
        local b = vgui.Create("DButton", flow)
        b:SetText("")
        b:SetSize(S(24), S(24))
        b:SetTooltip(c)
        local col = Color(RgbOf(c))
        b.Paint = function(s, w, h)
            draw.RoundedBox(w / 2, 0, 0, w, h, s:IsHovered() and C.text or Color(58, 68, 86))
            draw.RoundedBox(w / 2 - S(2), S(2), S(2), w - S(4), h - S(4), col)
        end
        b.DoClick = function()
            if not E.HasColor() then return end
            UI.Click()
            E.ApplyColor(c)
            E.Flush()
            E.Remember()
        end
    end
    flow:InvalidateLayout()
end

-- (1.22.2) The colour among the part's settings (the owner after trying 1.22.1: no going down to a colours card and
-- back up, "I would rather work with everything in one place"): the line "Color" (saying so when Rainbow is on), then
-- Edge / Inside for a frame, the colour now and Custom color (both open the small colour panel, E.ColorPop), Default
-- color; then the ready colours and Your last colors. A part that keeps its own colours: one line that says so.
function E.ColorBlock(rs, p)
    if E.OwnColors(p) then
        E.Text(rs, OWN_TEXT[p.type .. ":" .. tostring(p.kind)] or "Original colors. Pick One color to change them.", "VS_Bdg", C.dim)
        return
    end
    -- ("Rainbow is on" only while the edge is the colour being picked: Rainbow paints the edge, never the inside)
    U.colorTop = E.Text(rs, function()
        return "Color" .. ((p.rainbow and St.tgt == "color") and " (Rainbow is on: it changes by itself)" or "")
    end, "VS_Txt", C.sub, S(2))
    local row = E.Flow(rs, S(5))
    if p.type == "frame" then
        for _, t in ipairs({ { "color", "Edge" }, { "color2", "Inside" } }) do
            E.Btn(row, t[2], nil, S(28), function()
                E.FlushTyped() -- (1.22.0) a typed code or number goes to the colour it was typed for
                E.Flush()
                St.tgt = t[1]
                E.ShowColor(p[St.tgt])
            end, function() return St.tgt == t[1] end)
        end
    end
    local now = vgui.Create("DButton", row)
    now:SetText("")
    now:SetSize(S(40), S(28))
    now:SetTooltip("The color now: click to make your own (Custom color)")
    now.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.text or Color(58, 68, 86))
        draw.RoundedBox(S(5), S(2), S(2), w - S(4), h - S(4), Color(RgbOf(p[St.tgt] or "#FFFFFF")))
    end
    now.DoClick = function()
        UI.Click()
        E.OpenColor(not St.pop)
    end
    U.colorNow = now
    local custom = E.Btn(row, "Custom color", nil, S(28), function() E.OpenColor(not St.pop) end, function() return St.pop == true end)
    custom:SetTooltip("A small panel to make any color: the color field, its code, R / G / B")
    E.Btn(row, "Default color", nil, S(28), function()
        if E.Many() then return E.DefaultColors() end -- (1.26.0: each picked part its own)
        local def = (St.tgt == "color2") and (p._def2 or ST.DEFAULT_INSIDE) or (p._def or ST.DEFAULT_COLOR[p.type])
        E.ApplyColor(def)
        E.Flush()
        E.Remember()
    end)
    U.readyFlow = E.Flow(rs, S(5))
    E.Swatches(U.readyFlow, READY_COLORS)
    U.lastFlow = E.Flow(rs, S(5))
    E.Swatches(U.lastFlow, St.recent, "Your last colors")
end

-- (1.22.2) Custom color open or shut (a code or number typed in it first goes to the colour it was typed for)
function E.OpenColor(on)
    E.FlushTyped()
    E.Flush()
    St.pop = (on and E.HasColor()) == true
    E.ColorPop()
end

-- (1.22.2) Custom color opens where it fits over or under the colour lines on neither side: the page scrolls (once) by
-- what is missing, the shorter way it can; true when it did
function E.ScrollToFit(ty, by, h, ph)
    -- (a page hardly taller than the panel, small screens with big text: no scroll makes room, it would only push the
    -- colour lines out of sight)
    if ph <= h + S(10) then return false end
    local sc = U.scroll
    local bar = IsValid(sc) and sc:GetVBar()
    if not (bar and isfunction(bar.GetScroll) and isfunction(bar.SetScroll)) then return false end
    local s, most = tonumber(bar:GetScroll()) or 0, tonumber(bar.CanvasSize) or 0
    local upBy = h + S(10) - ty -- (the page down by this: the lines lower, room over them)
    local downBy = by + h + S(10) - ph -- (the page up by this: the lines higher, room under them)
    local canUp, canDown = s - upBy >= 0, s + downBy <= most
    if canUp and (upBy <= downBy or not canDown) then
        bar:SetScroll(s - upBy)
    elseif canDown then
        bar:SetScroll(s + downBy)
    else
        return false
    end
    return true
end

-- (1.22.2) Where Custom color sits, every frame (the page scrolls and the window changes size under it): its right edge
-- at the settings' right edge, its bottom just over the line "Color" (the colour, Edge / Inside, the ready and last
-- colours stay in sight under it), or under the last colour line when there is no room over it; inside the page.
-- Room on neither side: as it opens the page scrolls so it fits (E.ScrollToFit, once); later (the admin scrolls) the
-- side that covers less of the colour lines. Hidden while those lines are scrolled out of sight. The places are live
-- (GetChildPosition adds up x and y: a scroll of this frame is in them; LocalToScreen's are the last frame's, so the
-- panel trailed the page by a frame). A new panel, or one whose colour lines changed, waits until its place is the same
-- in two frames running (the game lays new panels out after the frame's Think): a new one see-through meanwhile (not
-- hidden: a hidden panel isn't laid out, so its height came a frame late), the others where they were.
function E.PlacePop()
    local pop, page, rs, top = U.pop, U.page, U.right, U.colorTop
    if not (IsValid(pop) and IsValid(page)) then return end
    local pw, ph = page:GetWide(), page:GetTall()
    local w, h = pop:GetWide(), pop:GetTall()
    -- (1.23.0, the owner: "make this small color panel move / drag able") moved by its head: it stays where it was put
    -- (St.popAt, in the page; also when opened again), only kept inside the page, shown whatever the colour lines do
    local at = St.popAt
    if at then
        local x = math.floor(math.Clamp(at[1], S(4), math.max(S(4), pw - w - S(4))))
        local y = math.floor(math.Clamp(at[2], S(4), math.max(S(4), ph - h - S(4))))
        pop.vsSettled, pop.vsFit, pop.vsPlaced = true, false, true
        if pop:GetAlpha() < 255 then pop:SetAlpha(255) end
        local px, py = pop:GetPos()
        if px ~= x or py ~= y then pop:SetPos(x, y) end
        if not pop:IsVisible() then pop:SetVisible(true) end
        return
    end
    local bot = (IsValid(U.lastFlow) and U.lastFlow:IsVisible()) and U.lastFlow or U.readyFlow
    local x, y, show, fits, ty, by = pw - w - S(4), S(4), true, true, 0, 0
    if IsValid(rs) and IsValid(top) and IsValid(bot) then
        local rx = page:GetChildPosition(rs)
        local _, t1 = page:GetChildPosition(top)
        local _, b1 = page:GetChildPosition(bot)
        ty, by = t1, b1 + bot:GetTall()
        show = by > 0 and ty < ph
        x = rx + rs:GetWide() - w
        local up, down = ty - S(6) - h, by + S(6)
        if up >= S(4) then
            y = up
        elseif down + h <= ph - S(4) then
            y = down
        else
            -- (room on neither side: at the top or the bottom of the page, whichever covers less of the lines; the
            -- bottom when even, so "Color" and its buttons stay in sight)
            fits = false
            local yTop, yBot = S(4), ph - S(4) - h
            local overTop = math.max(0, math.min(by, yTop + h) - ty)
            local overBot = math.max(0, by - math.max(ty, yBot))
            y = (overTop < overBot) and yTop or yBot
        end
    end
    x = math.floor(math.Clamp(x, S(4), math.max(S(4), pw - w - S(4))))
    y = math.floor(math.Clamp(y, S(4), math.max(S(4), ph - h - S(4))))
    if not pop.vsSettled then
        local fn = FrameNumber()
        if pop.vsWantX ~= x or pop.vsWantY ~= y or fn <= (pop.vsWantF or fn) then
            if pop.vsWantX ~= x or pop.vsWantY ~= y then pop.vsWantF = fn end
            pop.vsWantX, pop.vsWantY = x, y
            return
        end
        -- (it opens with no room by the lines: the page scrolls once, and it waits for its new place)
        if pop.vsFit and not fits and show then
            pop.vsFit = false
            if E.ScrollToFit(ty, by, h, ph) then
                pop.vsWantX = nil
                return
            end
        end
        pop.vsSettled, pop.vsFit, pop.vsPlaced = true, false, true
        if pop:GetAlpha() < 255 then pop:SetAlpha(255) end
    end
    local px, py = pop:GetPos()
    if px ~= x or py ~= y then pop:SetPos(x, y) end
    if pop:IsVisible() ~= show then pop:SetVisible(show) end
end

-- (1.22.2) The Custom color panel (1.22.1's colours card, made small): over the page by the colour in the settings
-- (E.PlacePop), open until its x, Custom color again, another icon, or a part with no colour. Made again with the
-- settings (another part keeps it open, at its place until the new place is known): its head (what it colours, or in
-- red what is wrong with a typed code: its height never changes, so it never moves under the mouse), the colour field
-- and its brightness bar, the colour now and its code, R / G / B. Edge / Inside, the ready and the last colours stay in
-- the settings, in sight next to it. The wheel over it scrolls the page, as everywhere (1.25.0: the preview too).
function E.ColorPop()
    local old = U.pop
    local oldX, oldY, oldShown, oldFit
    if IsValid(old) then
        -- (a panel that has a place hands it on, also while it waits for a new one (handed over, or its lines changed);
        -- one that never had a place doesn't, nor its one scroll: it is used once)
        if old.vsPlaced then
            oldX, oldY = old:GetPos()
            oldShown = old:IsVisible()
        end
        oldFit = old.vsFit
        old:Remove()
    end
    U.pop, U.color = nil, nil
    if not St.pop then return end
    local page = U.page
    if not IsValid(page) or not E.HasColor() then
        St.pop = false
        return
    end
    local p, ic = E.Part()
    local cp = { rgb = {} }
    U.color = cp
    local pad = S(12)
    local pop = vgui.Create("DPanel", page)
    U.pop = pop
    pop.vsPad = { pad, S(8), pad, pad }
    pop:DockPadding(pad, S(8), pad, pad)
    pop:SetSize(S(266) + 2 * pad, S(334))
    pop.vsSettled, pop.vsPlaced, pop.vsFit = false, oldX ~= nil, oldX == nil and oldFit ~= false
    if oldX then
        pop:SetPos(oldX, oldY)
        pop:SetVisible(oldShown)
    else
        pop:SetAlpha(0)
    end
    pop.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, Color(84, 98, 124))
        draw.RoundedBox(S(8), 1, 1, w - 2, h - 2, C.panel)
    end
    pop.PerformLayout = function(s) E.FitTall(s, true) end
    -- (it isn't on the page's canvas: the wheel over it goes to the page itself)
    pop.OnMouseWheeled = function(_, d)
        local sc = U.scroll
        if IsValid(sc) then return sc:OnMouseWheeled(d) end
    end
    -- its head: what it colours (or what is wrong with a typed code), and x to close it
    local hd = vgui.Create("DPanel", pop)
    hd:Dock(TOP)
    hd:DockMargin(0, 0, 0, S(8))
    hd:SetTall(S(28))
    hd.Paint = function(_, w, h)
        if cp.err then
            draw.SimpleText(UI.FitText(cp.err, "VS_Bdg", w - S(36)), "VS_Bdg", 0, h / 2, ERR_RED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end
        local t = "Custom color: " .. E.Label(ic, St.sel) .. ((p.type == "frame") and ((St.tgt == "color2") and ", inside" or ", edge") or "")
        draw.SimpleText(UI.FitText(t, "VS_Lbl", w - S(36)), "VS_Lbl", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local shut = E.Btn(hd, "×", S(28), S(28), function() E.OpenColor(false) end)
    shut:SetTooltip("Close (the color stays)")
    hd.PerformLayout = function(_, w) shut:SetPos(w - S(28), 0) end
    -- (1.23.0) drag it by its head (the page's own cursor place: the page doesn't move meanwhile); a double click puts
    -- it back next to the colours
    hd:SetCursor("sizeall")
    hd:SetTooltip("Drag to move it. Double-click: back next to the colors.")
    hd.vsGrab, hd.vsLastPress = false, 0
    hd.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end
        local now = SysTime()
        if now - s.vsLastPress < 0.35 then
            s.vsLastPress = 0
            St.popAt = nil
            pop.vsSettled, pop.vsWantX = false, nil -- (it finds its place by the colours again, from where it is)
            UI.Click()
            return
        end
        s.vsLastPress = now
        local mx, my = page:CursorPos()
        local px, py = pop:GetPos()
        s.vsGrab = { mx - px, my - py, mx, my, false } -- (the grip, where the press was, moving yet)
        s:MouseCapture(true)
    end
    hd.OnCursorMoved = function(s)
        local g = s.vsGrab
        if not g then return end
        local mx, my = page:CursorPos()
        -- (a click that shakes a pixel isn't a move: it would take the panel away from the colours for good)
        if not g[5] then
            if math.abs(mx - g[3]) < S(4) and math.abs(my - g[4]) < S(4) then return end
            g[5] = true
        end
        St.popAt = { mx - g[1], my - g[2] }
        E.PlacePop()
    end
    hd.OnMouseReleased = function(s)
        s:MouseCapture(false)
        if s.vsGrab and s.vsGrab[5] then s.vsLastPress = 0 end -- (a drag is never the first click of a double click)
        s.vsGrab = false
    end
    -- the spectrum (colour across, paler down) and the brightness bar
    local field = vgui.Create("DPanel", pop)
    field:Dock(TOP)
    field:DockMargin(0, 0, 0, S(8))
    field:SetTall(S(130))
    field.Paint = function() end
    local sp = vgui.Create("DPanel", field)
    sp:SetCursor("crosshair")
    sp:SetPos(0, 0)
    sp:SetSize(S(240), S(130))
    local br = vgui.Create("DPanel", field)
    br:SetCursor("sizens")
    br:SetPos(S(250), 0)
    br:SetSize(S(16), S(130))
    cp.field, cp.bright = sp, br
    -- the colour now and its code, on one line
    local nowRow = vgui.Create("DPanel", pop)
    nowRow:Dock(TOP)
    nowRow:DockMargin(0, 0, 0, S(6))
    nowRow:SetTall(S(32))
    nowRow.Paint = function() end
    local now = vgui.Create("DPanel", nowRow)
    now:SetPos(0, 0)
    now:SetSize(S(32), S(32))
    local hex = vgui.Create("DTextEntry", nowRow)
    hex:SetPos(S(42), S(1))
    hex:SetSize(S(110), S(30))
    hex:SetFont("VS_Txt")
    hex:SetText(p[St.tgt])
    hex.vsCommit, hex.vsFlush = true, false -- (1.22.0: E.FlushTyped takes it by its Enter)
    cp.hex = hex
    sp.Paint = function(s, w, h)
        local step = 2
        for x = 0, w - 1, step do
            local r, g, b = Hsv(x / math.max(1, w - 1) * 359.9, 1, 1)
            surface.SetDrawColor(r, g, b, 255)
            surface.DrawRect(x, 0, step, h)
        end
        surface.SetMaterial(GRAD_D)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.NoTexture()
        local mx, my = St.H / 360 * w, (1 - St.SA) * h
        draw.RoundedBox(S(6), mx - S(6), my - S(6), S(12), S(12), Color(0, 0, 0))
        draw.RoundedBox(S(5), mx - S(5), my - S(5), S(10), S(10), Color(255, 255, 255))
        draw.RoundedBox(S(3), mx - S(3), my - S(3), S(6), S(6), Color(RgbOf(p[St.tgt])))
    end
    br.Paint = function(s, w, h)
        local r, g, b = Hsv(St.H, St.SA, 1)
        surface.SetDrawColor(r, g, b, 255)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(GRAD_D)
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.NoTexture()
        local y = (1 - St.VA) * h
        surface.SetDrawColor(0, 0, 0)
        surface.DrawRect(0, y - S(3), w, S(6))
        surface.SetDrawColor(255, 255, 255)
        surface.DrawRect(1, y - S(2), w - 2, S(4))
    end
    now.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, Color(58, 68, 86))
        draw.RoundedBox(S(7), 1, 1, w - 2, h - 2, Color(RgbOf(p[St.tgt])))
    end
    local function Hold(pnl, fn)
        pnl.vsHeld = false
        pnl.OnMousePressed = function(s, code)
            if code ~= MOUSE_LEFT then return end
            s:MouseCapture(true)
            s.vsHeld = true
            fn(s, s:CursorPos())
        end
        pnl.OnCursorMoved = function(s, x, y)
            if s.vsHeld then fn(s, x, y) end
        end
        pnl.OnMouseReleased = function(s)
            s:MouseCapture(false)
            if s.vsHeld then
                s.vsHeld = false
                E.Flush()
                E.Remember()
            end
        end
    end
    Hold(sp, function(s, x, y)
        St.H = math.Clamp(x / math.max(1, s:GetWide()) * 360, 0, 359.9)
        St.SA = math.Clamp(1 - y / math.max(1, s:GetTall()), 0, 1)
        if St.VA < 0.05 then St.VA = 1 end
        E.ApplyColor(HexOf(Hsv(St.H, St.SA, St.VA)), true)
    end)
    Hold(br, function(s, _, y)
        St.VA = math.Clamp(1 - y / math.max(1, s:GetTall()), 0, 1)
        E.ApplyColor(HexOf(Hsv(St.H, St.SA, St.VA)), true)
    end)
    -- (1.22.0) hexTyped: something was typed in the box since its last commit; only that is sent when the box loses the
    -- keyboard (a click on the colour field meanwhile is newer and stays)
    cp.hexTyped, cp.settingHex, cp.applyingTyped = false, false, false
    local function TypedHex(s)
        if E.Part() ~= p then return end -- (1.22.0) a late commit after another part was picked: not onto that one
        cp.hexTyped = false
        local v = string.upper(string.Trim(s:GetValue() or ""))
        if string.sub(v, 1, 1) ~= "#" then v = "#" .. v end
        if not string.match(v, "^#%x%x%x%x%x%x$") then
            cp.err = "Use 6 hex digits, like #38BDF8"
            return
        end
        cp.applyingTyped = true
        E.ApplyColor(v)
        cp.applyingTyped = false
        E.Flush()
        E.Remember()
    end
    hex.OnEnter = TypedHex
    hex.OnLoseFocus = function(s)
        if cp.hexTyped and string.upper(s:GetValue() or "") ~= p[St.tgt] then TypedHex(s) end
        cp.hexTyped = false
    end
    hex.OnChange = function()
        cp.err = nil
        if not cp.settingHex then cp.hexTyped = true end
    end
    for i, name in ipairs({ "R", "G", "B" }) do
        local r = E.Row(pop, name, S(28))
        r.vsLabelW = S(22)
        local sl = vgui.Create("DNumSlider", r)
        sl.syncing = false
        sl:SetMin(0)
        sl:SetMax(255)
        sl:SetDecimals(0)
        sl.Label:SetVisible(false)
        sl.PerformLayout = function(s) s.Label:SetWide(0) end
        local showKept = UI.TypedOnEnter(sl, 0, "255", 1, S(48))
        sl.TextArea:SetFont("VS_Txt")
        sl.TextArea:SetTextColor(C.text)
        sl.TextArea.vsCommit = true -- (1.22.0: E.FlushTyped)
        sl.Slider.Knob:SetSize(S(14), S(14))
        sl.OnValueChanged = function(s, v)
            -- (1.22.0: a late commit after another part was picked changes nothing, it mixed this part's colour into it)
            if s.syncing or E.Part() ~= p then return end
            v = math.Clamp(math.Round(tonumber(v) or 0), 0, 255)
            showKept(v)
            local c = { RgbOf(p[St.tgt]) }
            if c[i] == v then return end
            c[i] = v
            -- (1.22.0) a number typed in another channel's box (no Enter yet) still counts when that box is left: this
            -- change leaves it as typed (E.ShowColor)
            cp.fromChannel = true
            E.ApplyColor(HexOf(c[1], c[2], c[3]))
            cp.fromChannel = false
        end
        r.PerformLayout = function(s, w, h)
            sl:SetPos(s.vsLabelW, 0)
            sl:SetSize(w - s.vsLabelW, h)
        end
        cp.rgb[i] = sl
    end
    E.ShowColor(p[St.tgt])
    E.PlacePop()
end

--------------------------------------------------------------------------------
-- (1.25.0, the owner: "a list of tiles with the previews") STYLE AND WITH THE VOICE AS TILES: their box opens a grid
-- over the page instead of a list, each tile the picked part drawn in that style, or moving that way. A click on a tile
-- picks it; the box again, the x, a click elsewhere, another part or a scroll that takes the box away close it.
--------------------------------------------------------------------------------
-- the tiles' made-up voice: always talking, so every way to move shows (also while the preview is Quiet); standing
-- still under Pause, as loud as at normal voice
function E.TileLoud(t)
    if St.still then return GAIN[2] end
    return math.max(0, math.sin(t * 6.3)) * (0.55 + 0.45 * math.abs(math.sin(t * 1.7)))
end
-- the picked part alone, in another style or with another way to move, in the middle of its own square
function E.TileIcon(ic, p, what, v)
    local q = Copy(p)
    q.on, q.when, q.x, q.y, q.name = true, "always", 0, 0, nil
    if what == "kind" then q.kind = v else q.react = v end
    return { kind = (ic.kind == "type") and "type" or "talk", parts = { q } }
end
function E.TileDraw(one, x, y, side, pnl)
    local typing = one.kind == "type"
    local m = SD.DrawMode(one, 2, typing)
    -- (the review) a picture not there yet (no link, loading, refused): not the Studio bubble in its place (DrawIcon's
    -- stand-in); the preview shows nothing there either, and its dashed box says "link?" when there is no link
    if SD.Waiting(one, m) then
        if one.parts[1].url == "" then draw.SimpleText("link?", "VS_Bdg", x + side / 2, y + side / 2, Color(172, 184, 204), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        return
    end
    local fw, fh = SD.Fit(one, m)
    if not fw then return end
    local bw, bh = math.max(0.05, fw), math.max(0.05, fh)
    local size = math.min(side * 0.62 / (2 * bw), side * 0.62 / (2 * bh)) -- (room to grow, jump and shake)
    local ox, oy = pnl:LocalToScreen(0, 0)
    local t = E.Clock()
    SD.DrawIcon(one, x + side / 2, y + side / 2 + bh * size, size, typing and 0 or E.TileLoud(t), 1, 2, LocalPlayer(), ox, oy, typing, t, St.still)
end
function E.CloseTiles()
    St.tiles = nil
    if IsValid(U.tilePop) then U.tilePop:Remove() end
    U.tilePop, U.tileFor = nil, nil
end
-- a list box (E.Combo) that opens tiles instead of its list; what: "kind" (Style) or "react" (With the voice)
function E.TileCombo(cb, what, list)
    local pick = cb.OnSelect
    cb.m_bIsMenuComponent = true -- (a click on the box isn't a click elsewhere: the box itself closes the tiles)
    cb.DoClick = function(s)
        if St.tiles == what and IsValid(U.tilePop) then return E.CloseTiles() end
        E.OpenTiles(s, what, list, pick)
    end
end
function E.OpenTiles(cb, what, list, pick)
    E.CloseTiles()
    local page = U.page
    local p, ic, locked = E.Part()
    if not IsValid(page) or locked or not p then return end
    E.FlushTyped()
    St.tiles = what
    local pad, gap, tw = S(8), S(6), S(76)
    -- (the review) every name whole on at most two lines, as the ready icons' tiles (E.TileW): the tiles as wide as
    -- the widest name needs ("Classic GMod" / "speaker"; on one line of 72 px it was "Classic G...")
    local names = {}
    for k, c in ipairs(list) do
        names[k] = string.gsub(c[2], " %(.*%)$", "")
        local words, best = string.Explode(" ", names[k]), UI.TextW("VS_Bdg", names[k])
        for j = 1, #words - 1 do
            best = math.min(best, math.max(UI.TextW("VS_Bdg", table.concat(words, " ", 1, j)), UI.TextW("VS_Bdg", table.concat(words, " ", j + 1))))
        end
        tw = math.max(tw, best + S(4))
    end
    local th = tw + H("VS_Bdg") + UI.LineH("VS_Bdg") + S(6)
    local headH = S(26)
    local room = math.min(S(456), page:GetWide() - S(8))
    local cols = math.Clamp(math.floor((room - 2 * pad + gap) / (tw + gap)), 1, #list)
    local rows = math.ceil(#list / cols)
    local pop = vgui.Create("DPanel", page)
    U.tilePop, U.tileFor = pop, cb
    pop:SetSize(2 * pad + cols * tw + (cols - 1) * gap, pad + headH + rows * th + (rows - 1) * gap + pad)
    pop.m_bIsMenuComponent = true -- (GMod closes it on a click elsewhere, as its own lists: RegisterDermaMenuForClose)
    pop.GetDeleteSelf = function() return true end
    pop.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, Color(84, 98, 124))
        draw.RoundedBox(S(8), 1, 1, w - 2, h - 2, C.panel)
        local title = (what == "kind") and "Style" or ((ic.kind == "type") and "While typing" or "With the voice")
        draw.SimpleText(UI.FitText(title .. ": click one", "VS_Lbl", w - 2 * pad - S(30)), "VS_Lbl", pad, pad + headH / 2 - S(4), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    -- (it isn't on the page's canvas: the wheel over it goes to the page itself)
    pop.OnMouseWheeled = function(_, d)
        local sc = U.scroll
        if IsValid(sc) then return sc:OnMouseWheeled(d) end
    end
    local shut = E.Btn(pop, "×", S(24), S(24), function() E.CloseTiles() end)
    shut:SetPos(pop:GetWide() - pad - S(24), pad - S(2))
    shut:SetTooltip("Close")
    for k, c in ipairs(list) do
        local b = vgui.Create("DButton", pop)
        b:SetText("")
        b:SetSize(tw, th)
        b:SetPos(pad + ((k - 1) % cols) * (tw + gap), pad + headH + math.floor((k - 1) / cols) * (th + gap))
        b:SetTooltip(c[2])
        local one = E.TileIcon(ic, p, what, c[1])
        local lines = E.NameLines(names[k], tw - S(4))
        b.Paint = function(s, w)
            local cur = ((what == "kind") and p.kind or p.react) == c[1]
            draw.RoundedBox(S(6), 0, 0, w, s:GetTall(), cur and C.accent or (s:IsHovered() and C.btnHover or C.btn))
            local m = S(4)
            local side = w - 2 * m
            draw.RoundedBox(S(5), m, m, side, side, PREVIEW_BG)
            E.TileDraw(one, m, m, side, s)
            for i, l in ipairs(lines) do
                draw.SimpleText(l, "VS_Bdg", w / 2, m + side + S(2) + (i - 1) * UI.LineH("VS_Bdg"), cur and ON_ACCENT or C.text, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function()
            UI.Click()
            local same = E.Part() == p -- (the tiles are for this part: picked, and not made again since)
            E.CloseTiles()
            if same and isfunction(pick) then pick(cb, k, c[2], c[1]) end
        end
    end
    if isfunction(RegisterDermaMenuForClose) then RegisterDermaMenuForClose(pop) end
    E.PlaceTiles()
end
-- every frame: under its box (over it when there is no room below), inside the page; gone with the box out of sight
function E.PlaceTiles()
    if not St.tiles then return end
    local pop, page, cb = U.tilePop, U.page, U.tileFor
    if not (IsValid(pop) and IsValid(page) and IsValid(cb)) or not pop:IsVisible() then return E.CloseTiles() end
    local pw, ph = page:GetWide(), page:GetTall()
    local w, h = pop:GetWide(), pop:GetTall()
    local cx, cy = page:GetChildPosition(cb)
    if cy + cb:GetTall() < 0 or cy > ph then return E.CloseTiles() end
    local x = math.floor(math.Clamp(cx + cb:GetWide() - w, S(4), math.max(S(4), pw - w - S(4))))
    local below, above = cy + cb:GetTall() + S(4), cy - S(4) - h
    local y = (below + h <= ph - S(4) or above < S(4)) and below or above
    y = math.floor(math.Clamp(y, S(4), math.max(S(4), ph - h - S(4))))
    local px, py = pop:GetPos()
    if px ~= x or py ~= y then pop:SetPos(x, y) end
end

-- (1.26.0, the second review) an open list dy pixels down (up when below 0), with the page its box is on; (the third
-- review) kept on the screen, never closed for it (that would be a list closing by itself)
function E.MoveMenu(m, dy)
    if not IsValid(m) or dy == 0 then return end
    local x, y = m:GetPos()
    m:SetPos(x, math.Clamp(y + dy, 0, math.max(0, ScrH() - m:GetTall())))
end

--------------------------------------------------------------------------------
-- EVERY FRAME (while the tab is there)
--------------------------------------------------------------------------------
function E.Think()
    local now = RealTime()
    local dt = math.Clamp(now - (St.lastT or now), 0, 0.1)
    St.lastT = now
    -- the preview's made-up voice: words, and how loud for whisper / normal / shout
    local want = St.talk and math.max(0, math.sin(now * 6.3)) * (0.55 + 0.45 * math.abs(math.sin(now * 1.7))) * GAIN[St.mode] or 0
    local k = 1 - math.pow((want > St.loud) and 0.65 or 0.88, dt * 60)
    St.loud = St.loud + (want - St.loud) * k
    -- (1.22.1) the page's height held through a rebuild (E.Hold): let go after half a second
    if U.hold and now >= U.hold.untilT then
        U.hold = nil
        if IsValid(U.scroll) then U.scroll:InvalidateLayout() end
        U.settleAt = FrameNumber() -- (1.26.0, the review: the page's scroll may change in the next frames without a scroll)
    end
    E.PlacePop() -- (1.22.2) Custom color follows the colour in the settings
    E.PlaceTiles() -- (1.25.0) and the Style / With the voice tiles their box
    -- (1.26.2) a drag of a look's place whose view went (the tab made again, the menu closed), or whose release never
    -- came (the left button is up: the review): it ends here, so its undo step is kept and the keys work again
    local dg = St.drag
    if dg and dg.m == "at" and (not (IsValid(dg.pnl) and dg.pnl == U.game)
        or (isfunction(input.IsMouseDown) and not input.IsMouseDown(MOUSE_LEFT))) then E.GameDragEnd() end
    if St.pend and not St.drag and now > (St.pend.at or 0) then E.Flush() end
    -- (1.22.0) a Save the server never answered (a lost message): the draft stops waiting, and Save works again
    for _, sd in pairs(St.drafts) do
        if sd.sending and now >= (sd.sendUntil or 0) then
            sd.sending, sd.note, sd.noteBad = nil, "The server didn't answer: try Save again.", true
            -- (1.22.0) the window's line too: it still said "● Saving the icon..." until another message came
            if UI then UI.SetStatus("✕ The server didn't answer the Save: try again.", C.red) end
        end
    end
    -- the server's list or Your pictures changed. (1.22.0) Also on the first frame after the tab was made: drafts kept
    -- while the menu was closed follow what the server changed meanwhile (another admin, an import).
    if U.version ~= VS.CustomIconsVersion then
        -- (1.22.0) the key of the icon looked at before the server's list is taken: its columns are made again only
        -- when E.Sync changed it, never for the admin's own edit of this frame (a slider drag step, a letter typed in
        -- Name: the drag stopped, the box lost the keyboard mid-word)
        local shown = St.grp == "mine" and St.drafts[St.key]
        local before = shown and shown.keyNow
        U.version = VS.CustomIconsVersion
        local was = St.grp .. ":" .. tostring(St.key)
        E.Sync()
        if St.grp .. ":" .. tostring(St.key) ~= was then
            E.All() -- (1.22.0) the icon looked at went (deleted on the server): everything shows the one now picked
        else
            E.Tiles()
            local d, locked = E.Cur()
            if not locked and d.keyNow ~= before then
                E.Head()
                E.Parts()
                E.Right()
            end
        end
    end
    if U.picsVersion ~= VS.StudioPicturesVersion and IsValid(U.pics) then
        U.picsVersion = VS.StudioPicturesVersion
        E.PicTiles()
    end
    -- Keys: Ctrl + Z / Ctrl + Y (and Ctrl + Shift + Z) undo / redo. (1.25.0, the owner) Ctrl + S saves, Delete removes
    -- the picked part, Ctrl + D copies it, Ctrl + Up / Down move it a place up or down in the list, the arrows move it in
    -- the preview (Shift: five times as far; held, it goes on). Each at its press only (a key held in a box never fires
    -- later), and not while a text box has the keyboard (it has its own), a part's menu or the tiles are open, a part
    -- is being dragged, or the game's menu or console is up.
    local page = U.page
    -- (1.26.0, the owner's screenshot: a list stayed where it was opened while the page scrolled away under it) a list
    -- or a part's menu still open when the page scrolls is closed: it would stay at its old place, away from its box
    local bar = IsValid(U.scroll) and U.scroll.GetVBar and U.scroll:GetVBar() or nil
    local sy = IsValid(bar) and tonumber(bar:GetScroll()) or 0
    -- (the review) not the page's own settle when the height it kept through a rebuild is let go (E.Hold): its scroll
    -- may be cut to the new height then, with nobody scrolling (a right-click picks a part: the menu closed by itself)
    local settling = U.settleAt ~= nil and FrameNumber() - U.settleAt <= 2
    if U.scrollAt ~= nil and sy ~= U.scrollAt then
        if settling then
            -- (1.26.0, the second review) in that settle an open list moves with the page (it stays at its box). (The
            -- third review) The part menu stays where it opened, at the mouse: moved, a still mouse would be over
            -- another of its lines
            if IsValid(U.listMenu) then E.MoveMenu(U.listMenu, U.scrollAt - sy) end
        else
            if IsValid(U.listMenu) then
                if IsValid(U.listBox) and isfunction(U.listBox.CloseMenu) then U.listBox:CloseMenu() else U.listMenu:Remove() end
            end
            if IsValid(U.partMenu) then U.partMenu:Remove() end
        end
    end
    U.scrollAt = sy
    if not settling then U.settleAt = nil end
    if IsValid(page) and page:IsVisible() then
        local focus = vgui.GetKeyboardFocus()
        local typing = IsValid(focus) and focus:GetClassName() == "TextEntry"
        -- (the review) the first frame after frames without this Think (the window hidden for Try it in game until its
        -- time or Esc brings it back, another tab, the menu shut): keys down then only count as held, so each waits for
        -- a new press (Ctrl + S or Ctrl + D while walking crouched as the editor came back saved or copied)
        local fn = FrameNumber()
        local away = St.keysFrame == nil or fn - St.keysFrame > 1
        St.keysFrame = fn
        -- (the review) also while one of the editor's lists is open (Shows, For, + Add a part ...: an arrow moved the
        -- part behind it, not the list) or the Paste code window is there (a click in it takes the keyboard from its box)
        local busy = typing or St.drag ~= nil or St.pdrag ~= nil or (IsValid(U.partMenu) and U.partMenu:IsVisible()) or IsValid(U.tilePop)
            or (IsValid(U.listMenu) and U.listMenu:IsVisible()) or (IsValid(U.textWin) and U.textWin:IsVisible())
            or not system.HasFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() or away
        local function Down(k) return k ~= nil and input.IsKeyDown(k) end
        local ctrl = Down(KEY_LCONTROL) or Down(KEY_RCONTROL)
        local shift = Down(KEY_LSHIFT) or Down(KEY_RSHIFT)
        local z, y, sv, dup = ctrl and Down(KEY_Z), ctrl and Down(KEY_Y), ctrl and Down(KEY_S), ctrl and Down(KEY_D)
        local all = ctrl and Down(KEY_A) -- (1.26.0: Ctrl + A picks every part)
        local del = not ctrl and Down(KEY_DELETE)
        local up, dn, lt, rt = Down(KEY_UP), Down(KEY_DOWN), Down(KEY_LEFT), Down(KEY_RIGHT)
        if not busy then
            if z and not St.zDown then
                if shift then E.Redo() else E.Undo() end
            end
            if y and not St.yDown then E.Redo() end
            if sv and not St.sDown then E.Save() end
            if dup and not St.dDown then E.CopyPart() end
            if all and not St.aDown then E.PickAll() end
            if del and not St.delDown then E.RemovePart() end
            if ctrl then
                -- (1.26.0: several picked: each of them a place up or down)
                if up and not St.upDown then E.ShiftPicked(-1) end
                if dn and not St.dnDown then E.ShiftPicked(1) end
            else
                local ax, ay = (rt and 1 or 0) - (lt and 1 or 0), (dn and 1 or 0) - (up and 1 or 0)
                if ax ~= 0 or ay ~= 0 then
                    local first = not (St.upDown or St.dnDown or St.ltDown or St.rtDown)
                    if first or now >= (St.arrowAt or 0) then
                        local step = shift and 0.05 or 0.01
                        E.Nudge(ax * step, ay * step)
                        St.arrowAt = now + (first and 0.4 or 0.05) -- (held: after 0.4 s, 20 steps a second)
                    end
                end
            end
        end
        -- (the review) an arrow still down after Ctrl + Up / Down (Ctrl let go first), or held while a box, a menu, a list
        -- or the tiles had the keys, or while the editor was away, goes on only once it is let go and pressed again (its
        -- repeat started at once)
        if (busy or ctrl) and (up or dn or lt or rt) then St.arrowAt = math.huge end
        St.zDown, St.yDown, St.sDown, St.dDown, St.delDown, St.aDown = z, y, sv, dup, del, all
        St.upDown, St.dnDown, St.ltDown, St.rtDown = up, dn, lt, rt
    end
end

