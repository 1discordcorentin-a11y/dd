-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/mapedit/cl_mapedit.lua
-- Map edit mode, client side: the HTML panels, the aim preview, the 3D markers and the controls.
-- Markers are drawn in Lua (they follow 3D positions every frame); every menu is HTML (cl_mapedit_markup.lua).
-- On the client cl_ files load before sh_ files (alphabetical): load the shared part first.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
if not (JailBreak.MapEdit and JailBreak.MapEdit.Types) then include("sh_mapedit.lua") end
local ME = JailBreak.MapEdit

local S = {
    open = false, data = nil, meta = nil, changes = 0, undo = 0,
    cur = "item", templates = {}, sel = nil, move = false,
    rot = 0, height = 0,
    opts = { grid = true, xray = true, only = false },
    hidden = {},
    mode = "points",        -- "points" or "intro" (intro camera shots, intro/sh_intro.lua)
    shot = nil, key = nil,  -- selected intro shot id and key index
}
local IN = JailBreak.Intro
local panel, ready = nil, false
local cursorOn, cursorLocked = false, false
local ghost = nil          -- { pos, ang, wall } under the crosshair
local ghostModel = nil     -- see-through model for rocks and vending machines
local keyWas = {}

surface.CreateFont("JB.Edit.Name", { font = "Barlow Condensed", size = 40, weight = 700, extended = true, antialias = true })
surface.CreateFont("JB.Edit.Sub",  { font = "Barlow", size = 28, weight = 500, extended = true, antialias = true })

local function TypeOf(id) return ME.TypeById[id] end

local colorCache = {}
local function Col(hex, a)
    local key = hex .. (a or 255)
    if colorCache[key] then return colorCache[key] end
    local r, g, b = hex:match("#(%x%x)(%x%x)(%x%x)")
    local c = Color(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), a or 255)
    colorCache[key] = c
    return c
end

local function Send(action)
    net.Start(ME.NET_REQUEST)
    net.WriteString(util.TableToJSON(action))
    net.SendToServer()
end

local function Template(typeId)
    if not S.templates[typeId] then S.templates[typeId] = table.Copy(ME.Defaults[typeId] or {}) end
    return S.templates[typeId]
end

local function FindPoint(id)
    if not S.data or not id then return end
    for _, p in ipairs(S.data.points) do if p.id == id then return p end end
end

local function ToVec(t) return Vector(t.x, t.y, t.z) end
local function PosOf(p)
    if p.type == "line" and p.b then return (ToVec(p.pos) + ToVec(p.b)) / 2 end -- middle of the line
    return ToVec(p.pos)
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
local function Distances()
    local out, eye = {}, LocalPlayer():GetPos()
    if not S.data then return out end
    for _, p in ipairs(S.data.points) do
        out[tostring(p.id)] = math.Round(eye:Distance(PosOf(p)) * 0.01905) -- units -> meters
    end
    return out
end

local function Push(withMeta, toast)
    if not ready or not IsValid(panel) then return end
    JailBreak.UI:Push(panel, "state", {
        data = S.data, changes = S.changes, undo = S.undo,
        meta = withMeta and S.meta or nil, toast = toast,
        ui = { cur = S.cur, template = Template(S.cur), sel = S.sel, move = S.move, opts = S.opts,
            hidden = S.hidden, rot = math.Round(S.rot), height = S.height, cursor = cursorOn,
            mode = S.mode, shot = S.shot, key = S.key },
        dist = Distances(),
    })
end

local function SetCursor(on, lock)
    local was = cursorOn
    cursorLocked = lock or false
    cursorOn = on or cursorLocked
    if not IsValid(panel) then return end
    panel:SetMouseInputEnabled(cursorOn)
    panel:SetKeyboardInputEnabled(cursorLocked)
    -- only a real change: the page rebuilds itself on this event, which calls lock again when a field has the focus
    if ready and was ~= cursorOn then JailBreak.UI:Push(panel, "cursor", { on = cursorOn }) end
end

-- Local UI changes coming from the page (type, template, selection, options)
local UIActions = {}
function UIActions.type(a) if TypeOf(a.id) then S.cur = a.id S.sel = nil S.move = false end end
function UIActions.template(a)
    local t = Template(S.cur)
    for k, v in pairs(istable(a.settings) and a.settings or {}) do t[k] = v end
end
function UIActions.select(a)
    local p = FindPoint(tonumber(a.id))
    S.sel = p and p.id or nil
    S.move = false
    if p then S.cur = p.type end
end
function UIActions.move(a) S.lineFrom = nil S.move = S.sel ~= nil and a.on and true or false end
function UIActions.opt(a) if S.opts[a.k] ~= nil then S.opts[a.k] = a.v and true or false end end
function UIActions.hide(a) if TypeOf(a.id) then S.hidden[a.id] = (not S.hidden[a.id]) or nil end end
function UIActions.rot(a) S.rot = (S.rot + (tonumber(a.d) or 0)) % 360 end
function UIActions.height(a) S.height = a.reset and 0 or math.Clamp(S.height + (tonumber(a.d) or 0), -256, 256) end

---------------------------------------------------------------------------
-- Intro camera editing
---------------------------------------------------------------------------
local function IntroShots()
    return S.data and istable(S.data.intro) and istable(S.data.intro.shots) and S.data.intro.shots or {}
end

local function FindShot(id)
    if not id then return end
    for _, shot in ipairs(IntroShots()) do if shot.id == id then return shot end end
end

-- My eye, as a camera key
local function MyView()
    local pos, ang = EyePos(), EyeAngles()
    return { x = pos.x, y = pos.y, z = pos.z }, { p = ang.p, y = ang.y, r = 0 }
end

local function AddKey()
    local shot = FindShot(S.shot)
    local pos, ang = MyView()
    if not shot then -- no shot yet: the first click makes one, starting at my view
        Send({ a = "intro_shot_new", pos = pos, ang = ang })
        return
    end
    Send({ a = "intro_key_add", shot = shot.id, at = S.key, pos = pos, ang = ang })
    S.key = S.key and S.key + 1 or #shot.keys + 1
end

local function StartPreview(shots)
    if IN.Active then return end
    local list = {}
    for _, shot in ipairs(shots) do if istable(shot.keys) and #shot.keys >= 2 then list[#list + 1] = shot end end
    if #list == 0 then
        if ready and IsValid(panel) then JailBreak.UI:Push(panel, "toast", { text = "Il faut au moins 2 clés dans un plan" }) end
        return
    end
    if IsValid(panel) then panel:SetVisible(false) end
    if IsValid(ghostModel) then ghostModel:SetNoDraw(true) end
    IN:Preview(list, function()
        if IsValid(panel) and S.open then
            panel:SetVisible(true)
            Push(false)
        end
    end)
end

function UIActions.mode(a)
    S.mode = a.v == "intro" and "intro" or "points"
    S.sel, S.move = nil, false
end
function UIActions.shotsel(a)
    S.shot = FindShot(a.id) and a.id or nil
    S.key = nil
end
function UIActions.keysel(a)
    local shot = FindShot(a.shot or S.shot)
    local i = tonumber(a.i)
    if shot and i and shot.keys[i] then S.shot, S.key = shot.id, i else S.key = nil end
end
function UIActions.keyadd() AddKey() end
function UIActions.shotnew()
    local pos, ang = MyView()
    Send({ a = "intro_shot_new", pos = pos, ang = ang })
end
function UIActions.keyset(a)
    local shot = FindShot(S.shot)
    local i = tonumber(a.i)
    if not shot or not i then return end
    local pos, ang = MyView()
    Send({ a = "intro_key_set", shot = shot.id, i = i, pos = pos, ang = ang })
end
function UIActions.preview(a)
    if a.all then StartPreview(IntroShots()) return end
    local shot = FindShot(a.id or S.shot)
    if shot then StartPreview({ shot }) end
end

local function ClosePanel()
    if IsValid(panel) then panel:Remove() end
    panel, ready = nil, false
    cursorOn, cursorLocked = false, false
    if IsValid(ghostModel) then ghostModel:Remove() end
    ghostModel = nil
end

local function OpenPanel()
    if IsValid(panel) then return end
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("mapedit", panel, function()
        -- leaves the edit mode; the server keeps the unsaved changes for the next !jbedit
        if S.open then Send({ a = "quit" }) end
        S.open = false
        ClosePanel()
    end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    panel.OnDocumentReady = function(s)
        s:AddFunction("jb", "act", function(json)
            local a = util.JSONToTable(tostring(json or "")) or {}
            if a.a == "quit" then Send(a) return end
            Send(a)
        end)
        s:AddFunction("jb", "ui", function(json)
            local a = util.JSONToTable(tostring(json or "")) or {}
            if UIActions[a.a] then UIActions[a.a](a) end
            Push(false)
        end)
        s:AddFunction("jb", "lock", function(on) SetCursor(cursorOn, on and true or false) end)
        ready = true
        Push(true)
        JailBreak.UI:Push(panel, "cursor", { on = cursorOn })
    end
    local m = JailBreak.MapEditMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))
end

net.Receive(ME.NET_STATE, function()
    local len = net.ReadUInt(32)
    if len == 0 then
        S.open = false
        ClosePanel()
        return
    end
    local raw = util.Decompress(net.ReadData(len) or "")
    local payload = raw and util.JSONToTable(raw)
    if not payload then return end
    S.data = payload.data
    S.changes = payload.changes or 0
    S.undo = payload.undo or 0
    if payload.meta then S.meta = payload.meta end
    local toast = payload.toast
    -- the point I just placed or duplicated becomes the selection. Not a line I just drew: the color buttons
    -- must then change the next line, not the last one
    local drawn = S.lineSent
    S.lineSent = nil
    if toast and toast.id and not drawn and toast.by == LocalPlayer():UserID() and FindPoint(toast.id) and not isstring(toast.id) then
        S.sel = toast.id
    end
    if S.sel and not FindPoint(S.sel) then S.sel, S.move = nil, false end
    -- the shot I just created becomes the selection
    if toast and isstring(toast.id) and toast.by == LocalPlayer():UserID() and FindShot(toast.id) then
        S.shot, S.key = toast.id, nil
        local shot = FindShot(toast.id)
        if #shot.keys > 0 then S.key = #shot.keys end
    end
    if S.shot and not FindShot(S.shot) then S.shot, S.key = nil, nil end
    if S.key then
        local shot = FindShot(S.shot)
        if not shot or #shot.keys == 0 then S.key = nil else S.key = math.Clamp(S.key, 1, #shot.keys) end
    end
    if not S.open then
        S.open = true
        S.sel, S.move = nil, false
        OpenPanel()
    else
        Push(payload.meta ~= nil, toast)
        -- a note I just placed: the keyboard goes to its text right away
        local new = toast and toast.by == LocalPlayer():UserID() and FindPoint(toast.id)
        if new and new.type == "note" and S.sel == new.id and ready and IsValid(panel) then
            SetCursor(true, true)
            panel:RequestFocus()
            JailBreak.UI:Push(panel, "notefocus", {})
        end
    end
end)

---------------------------------------------------------------------------
-- Aim
---------------------------------------------------------------------------
local function IgnoreEnt(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() or ent:IsWeapon() then return true end
    local c = ent:GetClass()
    return c == "collectable" or c == "jb_attachment" or c == "jb_rock" or c == "jb_pickup" or c == "jb_vending" or c == "jb_vending_vip" or c == "craft_table"
        or c == "jb_crate" or c == "jb_dock" or c == "jb_dealer" or c == "jb_voter"
end

-- Straight, flat surfaces follow the grid; a line nearly straight along the map becomes straight.
local function ComputeLineGhost(tr)
    local n, pos = tr.HitNormal, tr.HitPos
    if S.opts.grid then
        local from = S.lineFrom and S.lineFrom.pos
        for _, flat in ipairs({ "x", "y", "z" }) do
            if math.abs(n[flat]) > 0.999 then
                for _, axis in ipairs({ "x", "y", "z" }) do
                    if axis ~= flat then
                        local near = from and math.abs(pos[axis] - from[axis]) < from:Distance(pos) * 0.04
                        pos[axis] = near and from[axis] or math.Round(pos[axis] / 8) * 8
                    end
                end
            end
        end
    end
    return { pos = pos, ang = Angle(0, 0, 0), normal = n, wall = math.abs(n.z) < 0.7 }
end

local function ComputeGhost()
    local ply = LocalPlayer()
    local start = ply:EyePos()
    local tr = util.TraceLine({ start = start, endpos = start + ply:GetAimVector() * 4000, mask = MASK_SOLID,
        filter = function(ent) return ent ~= ply and not IgnoreEnt(ent) end }) -- a filter function returns true for what the trace may hit
    if not tr.Hit or tr.HitSky then return nil end
    if S.cur == "line" then return ComputeLineGhost(tr) end
    local t = TypeOf(S.cur)
    local n = tr.HitNormal
    local isWall = math.abs(n.z) < 0.7

    if t and t.wall and isWall then
        local ang = n:Angle()
        return { pos = tr.HitPos + n * (t.gap or 6), ang = Angle(0, ang.y, t.turn and S.rot or 0), normal = n, wall = true }
    end

    if t and t.wallOnly then return nil end

    local pos = tr.HitPos
    if isWall then -- aimed at a wall: drop the point on the floor in front of it
        local down = util.TraceLine({ start = pos + n * 20, endpos = pos + n * 20 - Vector(0, 0, 2000), mask = MASK_SOLID_BRUSHONLY })
        if down.Hit then pos = down.HitPos end
    end
    if S.opts.grid then
        pos = Vector(math.Round(pos.x / 8) * 8, math.Round(pos.y / 8) * 8, pos.z)
    end
    pos = pos + Vector(0, 0, S.height)
    return { pos = pos, ang = Angle(0, S.rot, 0), normal = Vector(0, 0, 1), wall = false }
end

local function AimedPoint()
    if not S.data then return end
    local ply = LocalPlayer()
    local eye, aim = ply:EyePos(), ply:GetAimVector()
    local best, bestScore = nil, math.huge
    for _, p in ipairs(S.data.points) do
        if S.hidden[p.type] or (S.opts.only and p.type ~= S.cur) then continue end
        local to = PosOf(p) + Vector(0, 0, 8) - eye
        local extra = 0
        if p.type == "line" and p.b then -- anywhere along the line; a point lying on it wins
            local from, e = ToVec(p.pos), ToVec(p.b) - ToVec(p.pos)
            local r, b = from - eye, aim:Dot(e)
            local den = e:LengthSqr() - b * b
            local at = den > 0.01 and math.Clamp((b * aim:Dot(r) - e:Dot(r)) / den, 0, 1) or 0
            to, extra = r + e * at, 12
        end
        local dist = to:Length()
        if dist < 4000 and dist > 1 then
            local cos = aim:Dot(to / dist)
            local off = dist * math.sqrt(math.max(0, 1 - cos * cos)) -- distance between the ray and the point
            if cos > 0 and off < math.max(24, dist * 0.04) and off + extra < bestScore then
                best, bestScore = p, off + extra
            end
        end
    end
    return best
end

local function PlaceOrMove()
    if not ghost then return end
    local payload = { pos = { x = ghost.pos.x, y = ghost.pos.y, z = ghost.pos.z },
        ang = { p = ghost.ang.p, y = ghost.ang.y, r = ghost.ang.r }, wall = ghost.wall }
    if S.cur == "line" then -- first click = start, second = end
        local from = S.lineFrom
        if not from then
            S.lineFrom = { pos = ghost.pos, normal = ghost.normal }
            surface.PlaySound("buttons/lightswitch2.wav")
            return
        end
        if from.pos:Distance(ghost.pos) < ME.LineMin then return end -- double click
        payload.b = payload.pos
        payload.pos = { x = from.pos.x, y = from.pos.y, z = from.pos.z }
        payload.n = { x = from.normal.x, y = from.normal.y, z = from.normal.z }
        S.lineFrom = nil
        if not S.move then S.sel, S.lineSent = nil, true end
    end
    if S.move and S.sel then
        payload.a, payload.id = "move", S.sel
        S.move = false
    else
        payload.a, payload.type, payload.settings = "place", S.cur, Template(S.cur)
    end
    Send(payload)
    surface.PlaySound("buttons/lightswitch2.wav")
end

---------------------------------------------------------------------------
-- Controls
---------------------------------------------------------------------------
local function Editing()
    return S.open and IsValid(LocalPlayer()) and LocalPlayer():GetNW2Bool("jb_editing")
end

-- Camera key aimed at (closest to the crosshair ray)
local function AimedKey()
    local eye, aim = EyePos(), LocalPlayer():GetAimVector()
    local bestShot, bestKey, bestScore = nil, nil, math.huge
    for _, shot in ipairs(IntroShots()) do
        for i, k in ipairs(istable(shot.keys) and shot.keys or {}) do
            local to = PosOf(k) - eye
            local dist = to:Length()
            if dist < 6000 and dist > 1 then
                local cos = aim:Dot(to / dist)
                local off = dist * math.sqrt(math.max(0, 1 - cos * cos))
                if cos > 0 and off < math.max(20, dist * 0.04) and off < bestScore then
                    bestShot, bestKey, bestScore = shot, i, off
                end
            end
        end
    end
    return bestShot, bestKey
end

JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if not Editing() then return end
    if IN.Active then return end -- preview playing: cl_intro.lua handles the keys
    if not pressed then return end
    bind = bind:lower()
    if cursorOn then
        if bind:find("+attack", 1, true) then return true end
        return
    end
    if S.mode == "intro" then
        if bind:find("+attack2", 1, true) then
            local shot, i = AimedKey()
            if shot then S.shot, S.key = shot.id, i else S.key = nil end
            Push(false)
            return true
        end
        if bind:find("+attack", 1, true) then
            AddKey()
            surface.PlaySound("buttons/lightswitch2.wav")
            return true
        end
        if bind:find("+reload", 1, true) or bind == "invnext" or bind == "invprev" or bind:match("^slot%d$") then return true end
        if bind:find("+use", 1, true) or bind:find("+zoom", 1, true) then return true end
        return
    end
    if bind:find("+attack2", 1, true) then
        if S.lineFrom then S.lineFrom = nil return true end -- cancels the line being drawn
        local p = AimedPoint()
        S.sel = p and p.id or nil
        S.move = false
        if p then S.cur = p.type end
        Push(false)
        return true
    end
    if bind:find("+attack", 1, true) then PlaceOrMove() return true end
    if bind:find("+reload", 1, true) then
        S.rot = (S.rot + (input.IsShiftDown() and -15 or 15)) % 360
        Push(false)
        return true
    end
    if bind == "invnext" or bind == "invprev" then
        local d = bind == "invnext" and -1 or 1
        if input.IsShiftDown() then S.rot = (S.rot + d * 5) % 360 else S.height = math.Clamp(S.height + d * 4, -256, 256) end
        Push(false)
        return true
    end
    local n = tonumber(bind:match("^slot(%d)$"))
    if n == 0 then n = 10 end -- key 0 = 10th type
    if n then
        local t = ME.Types[n]
        if t then S.cur, S.sel, S.move = t.id, nil, false Push(false) end
        return true
    end
    if bind:find("+use", 1, true) or bind:find("+zoom", 1, true) then return true end
end, "MapEdit_Binds")

local function Pressed(key)
    local down = input.IsKeyDown(key)
    local was = keyWas[key]
    keyWas[key] = down
    return down and not was
end

JailBreak.AddHook("Think", function(self)
    if not S.open then return end
    if not Editing() then return end

    -- Hold C (context menu key) for the mouse on the menus
    local ctx = input.LookupBinding("+menu_context")
    local ctxKey = ctx and input.GetKeyCode(ctx) or KEY_C
    if ctxKey == nil or ctxKey < 0 then ctxKey = KEY_C end
    local held = input.IsKeyDown(ctxKey) and not gui.IsGameUIVisible()
    if not cursorLocked and held ~= cursorOn then SetCursor(held, false) end

    if IN.Active then return end -- preview playing
    if not cursorLocked and not gui.IsGameUIVisible() and not vgui.GetKeyboardFocus() then
        if Pressed(KEY_DELETE) then
            if S.mode == "intro" and S.shot and S.key then
                Send({ a = "intro_key_delete", shot = S.shot, i = S.key })
                S.key = S.key > 1 and S.key - 1 or nil
            elseif S.mode == "points" and S.sel then
                Send({ a = "delete", id = S.sel })
            end
        end
        local ctrl = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
        if Pressed(KEY_Z) and ctrl then Send({ a = "undo" }) end
    end

    if S.cur ~= "line" or S.mode == "intro" then S.lineFrom = nil end
    if S.mode == "intro" then ghost = nil return end
    ghost = (not cursorOn) and ComputeGhost() or ghost
end, "MapEdit_Think")

-- Escape: leave the text field / the move / the selection before opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if not Editing() then return end
    if cursorLocked then SetCursor(false, false) return false end
    if IN.Active then return false end -- Escape during a preview: Space stops it, no game menu
    if S.lineFrom then S.lineFrom = nil return false end
    if S.move then S.move = false Push(false) return false end
    if S.sel then S.sel = nil Push(false) return false end
    if S.mode == "intro" and S.key then S.key = nil Push(false) return false end
end, "MapEdit_Escape")

-- The editor does not shoot, use or crouch-jump into props while editing
JailBreak.AddHook("CreateMove", function(self, cmd)
    if not Editing() then return end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_USE)
end, "MapEdit_NoFire")

-- Game HUD parts that would sit under the edit panels
JailBreak.AddHook("HUDShouldDraw", function(self, name)
    if Editing() and (name == "CHudCrosshair" or name == "CHudWeaponSelection") then return false end
end, "MapEdit_HUD")

-- Distances in the list: refreshed while flying
timer.Create("JailBreak:MapEditDist", 1, 0, function()
    if S.open and ready and IsValid(panel) then JailBreak.UI:Push(panel, "dist", Distances()) end
end)

---------------------------------------------------------------------------
-- 3D markers
---------------------------------------------------------------------------
local RING_SEG = 48
local ringCache = {}

-- Ring as convex quads (smooth at any distance, no rounded box)
local function RingPolys(outer, inner, dashed)
    local key = outer .. "|" .. inner .. "|" .. tostring(dashed)
    if ringCache[key] then return ringCache[key] end
    local polys = {}
    for i = 0, RING_SEG - 1 do
        if dashed and i % 2 == 1 then continue end
        local a1, a2 = (i / RING_SEG) * math.pi * 2, ((i + 1) / RING_SEG) * math.pi * 2
        local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
        polys[#polys + 1] = {
            { x = c1 * outer, y = s1 * outer }, { x = c2 * outer, y = s2 * outer },
            { x = c2 * inner, y = s2 * inner }, { x = c1 * inner, y = s1 * inner },
        }
    end
    ringCache[key] = polys
    return polys
end

local discCache = {}
local function DiscPoly(r)
    if discCache[r] then return discCache[r] end
    local poly = {}
    for i = 0, 23 do
        local a = -(i / 24) * math.pi * 2
        poly[#poly + 1] = { x = math.cos(a) * r, y = math.sin(a) * r }
    end
    discCache[r] = poly
    return poly
end

local function DrawRing(pos, normal, color, outer, inner, dashed, dot)
    local ang
    if normal.z > 0.9 then
        ang = Angle(0, 0, 0) -- floor: 3D2D plane facing up
    else
        ang = normal:Angle() -- wall: plane facing out of the wall
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)
    end
    cam.Start3D2D(pos + normal * 0.6, ang, 0.25)
        draw.NoTexture()
        surface.SetDrawColor(color)
        for _, poly in ipairs(RingPolys(outer, inner, dashed)) do surface.DrawPoly(poly) end
        if dot then surface.DrawPoly(DiscPoly(dot)) end
    cam.End3D2D()
end

-- sub: one line, or a table of lines
local function DrawLabel(pos, title, sub, color, alpha, selected)
    local lines = istable(sub) and sub or { sub }
    cam.Start3D2D(pos, Angle(0, EyeAngles().y - 90, 90), 0.06)
        surface.SetFont("JB.Edit.Name")
        local tw, th = surface.GetTextSize(title)
        surface.SetFont("JB.Edit.Sub")
        local sw, lh = 0, select(2, surface.GetTextSize("A"))
        for _, line in ipairs(lines) do sw = math.max(sw, (surface.GetTextSize(line))) end
        local sh = lh * #lines
        local w = math.max(tw + 30, sw) + 36
        local h = th + sh + 22
        local x, y = -w / 2, -h
        surface.SetDrawColor(14, 18, 22, 225 * alpha)
        surface.DrawRect(x, y, w, h)
        local edge = selected and color_white or Color(46, 56, 66, 255 * alpha)
        surface.SetDrawColor(edge.r, edge.g, edge.b, (selected and 255 or 255) * alpha)
        surface.DrawOutlinedRect(x, y, w, h, selected and 3 or 2)
        surface.SetDrawColor(color.r, color.g, color.b, 255 * alpha)
        surface.DrawRect(x + 18, y + 12 + th / 2 - 6, 12, 12)
        draw.SimpleText(title, "JB.Edit.Name", x + 40, y + 8, Color(232, 237, 242, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local ink = istable(sub) and Color(232, 237, 242, 255 * alpha) or Color(143, 156, 169, 255 * alpha)
        for i, line in ipairs(lines) do
            draw.SimpleText(line, "JB.Edit.Sub", x + 18, y + 10 + th + lh * (i - 1), ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    cam.End3D2D()
end

local function PoolName(id)
    local pool = S.data and S.data.pools[id or ""]
    return pool and pool.name or "?"
end

-- Text of a note cut into the lines of its label
local NOTE_WIDTH, NOTE_LINES = 620, 10
local noteCache = {}
local function NoteLines(text)
    if text == "" then return { "Note vide" } end
    if noteCache[text] then return noteCache[text] end
    surface.SetFont("JB.Edit.Sub")
    local lines = {}
    for _, part in ipairs(string.Explode("\n", text)) do
        local line = ""
        for _, word in ipairs(string.Explode(" ", part)) do
            while utf8.len(word) > 36 do -- a word wider than the label
                if line ~= "" then lines[#lines + 1] = line line = "" end
                lines[#lines + 1] = utf8.sub(word, 1, 36)
                word = utf8.sub(word, 37)
            end
            local try = line == "" and word or line .. " " .. word
            if surface.GetTextSize(try) > NOTE_WIDTH then
                lines[#lines + 1] = line
                line = word
            else
                line = try
            end
        end
        lines[#lines + 1] = line
    end
    if #lines > NOTE_LINES then
        for i = #lines, NOTE_LINES + 1, -1 do lines[i] = nil end
        lines[NOTE_LINES] = lines[NOTE_LINES] .. " …"
    end
    noteCache[text] = lines
    return lines
end

ME.PosterSizeNames = { small = "petite", medium = "moyenne", large = "grande" }
local function Subtitle(p)
    if p.type == "note" then return NoteLines(p.note or "") end
    if p.type == "wfix" then return ME:WeaponName(p.weapon or "") .. (p.wall and " · mur" or "") end
    if p.type == "bench" then
        return "Établi " .. string.lower(ME.BenchNames[p.bench] or "légal") .. " · " .. (p.recipes and (#p.recipes .. " recettes") or "recettes du type")
    end
    if p.type == "shelf" then return "Caisse · " .. JailBreak.Warehouse.value .. " $" end
    if p.type == "dock" then return "Quai de livraison" end
    if p.type == "vip" then return "Cadeaux et kills · coins" end
    if p.type == "voter" then return "Vote Top-Serveurs · " .. JailBreak.Vote.Reward .. " coins" end
    if p.type == "poster" then return "Affiche " .. (ME.PosterSizeNames[p.psize or ""] or "moyenne") end
    if p.type == "gzone" then return "Mur gardiens · " .. p.w .. " x " .. p.d .. " x " .. p.h end
    if p.type == "line" then
        return (ME.LineColors[p.lcolor] or ME.LineColors.blue).name .. " · largeur " .. p.lw .. " · " .. math.Round(ToVec(p.pos):Distance(ToVec(p.b)) * 0.01905, 1) .. " m"
    end
    if p.type == "dealer" then
        local n = p.offer and #p.offer or #JailBreak.Dealer:DefaultOffer()
        return (p.dname or JailBreak.Dealer.Name) .. " · " .. n .. " articles"
    end
    if p.type == "vend" then
        local who = {}
        for _, key in ipairs({ "prisoner", "escaped", "guard" }) do
            if not p.teams or p.teams[key] then who[#who + 1] = ME.TeamNames[key] end
        end
        return table.concat(who, ", ") .. " · " .. (p.shop and (#p.shop .. " articles") or "catalogue complet")
    end
    local s = "Pool " .. PoolName(p.pool)
    if p.wall then s = s .. " · mur" end
    return s
end

-- Box of a guard zone (mapedit/sh_guard_zone.lua)
local function DrawZone(p, pos, yaw, color, strong)
    local mins, maxs = Vector(-p.d / 2, -p.w / 2, 0), Vector(p.d / 2, p.w / 2, p.h)
    local ang = Angle(0, yaw, 0)
    render.SetColorMaterial()
    render.DrawBox(pos, ang, mins, maxs, Color(color.r, color.g, color.b, strong and 70 or 40))
    render.DrawWireframeBox(pos, ang, mins, maxs, strong and color_white or color, not S.opts.xray)
end

-- Painted line as the players will see it (entity jb_line), a bit higher so that it covers the saved one
local function DrawLine(from, to, normal, p, strong)
    local a, b, side = ME:LineShape(from, to, normal, p.lw, 0.5)
    if not a then return end
    render.SetMaterial(ME.LineMaterial)
    render.DrawQuad(a - side, a + side, b + side, b - side, (ME.LineColors[p.lcolor] or ME.LineColors.blue).color)
    if not strong then return end
    render.DrawLine(a - side, a + side, color_white) render.DrawLine(a + side, b + side, color_white)
    render.DrawLine(b + side, b - side, color_white) render.DrawLine(b - side, a - side, color_white)
end

-- Weapon shown under the crosshair: the one of the point, or the first one of its pool
local function GhostWeapon()
    if S.cur ~= "wfix" and S.cur ~= "wrand" then return end
    local p = S.move and FindPoint(S.sel) or Template(S.cur)
    if S.cur == "wfix" then return p.weapon end
    local pool = S.data and S.data.pools[p.pool or ""]
    return pool and pool.entries[1] and pool.entries[1].id
end

local function UpdateGhostModel()
    local want
    local class = ghost and GhostWeapon()
    local swep = class and weapons.Get(class)
    if swep then
        want = class:StartWith("arccw_") and swep.ViewModel or swep.WorldModel -- ArcCW draws its guns with their view model
        if want == "" then want = nil end
    elseif ghost and not S.move then
        if S.cur == "bench" then
            want = ME.BenchModel
        elseif S.cur == "vend" or S.cur == "vip" then
            want = "models/props_interiors/VendingMachineSoda01a.mdl"
        elseif S.cur == "shelf" then
            want = JailBreak.Warehouse.model
        elseif S.cur == "dock" then
            want = JailBreak.Warehouse.dockModel
        elseif S.cur == "voter" then
            want = JailBreak.Vote.Model
        elseif S.cur == "dealer" then
            local m = JailBreak.Dealer.ModelById[Template("dealer").dmodel or ""] or JailBreak.Dealer.Models[1]
            want = m.model
        elseif S.cur == "rock" then
            local pool = S.data and S.data.pools[Template("rock").pool or ""]
            want = pool and pool.entries[1] and pool.entries[1].id
        end
    end
    if not want then
        if IsValid(ghostModel) then ghostModel:SetNoDraw(true) end
        return
    end
    if not IsValid(ghostModel) or ghostModel:GetModel() ~= want then
        if IsValid(ghostModel) then ghostModel:Remove() end
        ghostModel = ClientsideModel(want, RENDERGROUP_TRANSLUCENT)
        if not IsValid(ghostModel) then return end
        ghostModel:SetRenderMode(RENDERMODE_TRANSCOLOR)
        ghostModel:SetColor(Color(255, 255, 255, 110))
    end
    ghostModel:SetNoDraw(false)
    if swep then
        local pos, ang = ME:WeaponPlace(class, ghost.pos, ghost.ang, ghost.wall)
        ghostModel:SetPos(pos)
        ghostModel:SetAngles(ang)
        return
    end
    local lift = (S.cur == "vend" or S.cur == "vip" or S.cur == "voter" or S.cur == "bench" or S.cur == "shelf" or S.cur == "dock" or S.cur == "dealer") and -ghostModel:OBBMins().z or (-ghostModel:OBBMins().z - 4)
    ghostModel:SetPos(ghost.pos + Vector(0, 0, lift))
    ghostModel:SetAngles(ghost.ang)
end

---------------------------------------------------------------------------
-- Intro camera markers: the path of each shot and a small camera at each key
---------------------------------------------------------------------------
local pathCache = {} -- shot id -> { sig, points, path }

local function ShotSignature(shot)
    local parts = {}
    for _, k in ipairs(shot.keys) do parts[#parts + 1] = k.pos.x .. "," .. k.pos.y .. "," .. k.pos.z end
    return table.concat(parts, ";")
end

local function ShotLine(shot)
    local sig = ShotSignature(shot)
    local c = pathCache[shot.id]
    if c and c.sig == sig then return c.points end
    local path = IN:Compile(shot)
    local points = path and path:Sample(math.max(16, (#shot.keys - 1) * 16)) or {}
    pathCache[shot.id] = { sig = sig, points = points }
    return points
end

local CAM_LEN, CAM_W, CAM_H = 22, 12, 7

local function DrawCamera(pos, ang, color)
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
    local tip = pos + f * CAM_LEN
    local c1, c2 = tip + r * CAM_W + u * CAM_H, tip - r * CAM_W + u * CAM_H
    local c3, c4 = tip - r * CAM_W - u * CAM_H, tip + r * CAM_W - u * CAM_H
    render.DrawLine(pos, c1, color, false) render.DrawLine(pos, c2, color, false)
    render.DrawLine(pos, c3, color, false) render.DrawLine(pos, c4, color, false)
    render.DrawLine(c1, c2, color, false) render.DrawLine(c2, c3, color, false)
    render.DrawLine(c3, c4, color, false) render.DrawLine(c4, c1, color, false)
    render.DrawLine(c1 + u * 2, c2 + u * 2, color, false) -- top edge doubled: shows which side is up
end

local function DrawIntro()
    local eye = EyePos()
    local yellow, dim, white = Col("#F5C542"), Col("#8F9CA9", 150), color_white
    cam.IgnoreZ(S.opts.xray)
    for si, shot in ipairs(IntroShots()) do
        local selected = shot.id == S.shot
        local color = selected and yellow or dim
        local line = ShotLine(shot)
        for i = 2, #line do render.DrawLine(line[i - 1], line[i], color, false) end
        for i, k in ipairs(shot.keys) do
            local pos, ang = PosOf(k), Angle(k.ang.p, k.ang.y, k.ang.r)
            local isKey = selected and i == S.key
            DrawCamera(pos, ang, isKey and white or color)
            local dist = eye:Distance(pos)
            if dist < 2200 and (selected or i == 1) then
                local alpha = dist < 1600 and 1 or 1 - (dist - 1600) / 600
                local title = (i == 1 and (shot.name or ("Plan " .. si)) or ("Clé " .. i)) .. "   " .. math.Round(dist * 0.01905) .. " m"
                local sub = "Plan " .. si .. " · clé " .. i .. " / " .. #shot.keys
                DrawLabel(pos + Vector(0, 0, 18), title, sub, color, alpha, isKey)
            end
        end
    end
    cam.IgnoreZ(false)
end

JailBreak.AddHook("PostDrawTranslucentRenderables", function(self, depth, sky)
    if sky or depth or not Editing() or not S.data or IN.Active then
        if IsValid(ghostModel) and (not Editing() or IN.Active) then ghostModel:SetNoDraw(true) end
        return
    end
    if S.mode == "intro" then
        if IsValid(ghostModel) then ghostModel:SetNoDraw(true) end
        DrawIntro()
        return
    end
    local eye = EyePos()
    cam.IgnoreZ(S.opts.xray)
    for _, p in ipairs(S.data.points) do
        if S.hidden[p.type] or (S.opts.only and p.type ~= S.cur) then continue end
        local t = TypeOf(p.type)
        if not t then continue end
        local pos = PosOf(p)
        local dist = eye:Distance(pos)
        if dist > 6000 then continue end
        local selected = p.id == S.sel
        local color = Col(t.color)
        local normal = Vector(0, 0, 1)
        if p.type == "gzone" then DrawZone(p, pos, p.ang.y, color, selected) end
        if p.wall then normal = Angle(0, p.ang.y, 0):Forward() end
        if p.type == "line" then
            if not p.b or not p.n then continue end
            DrawLine(ToVec(p.pos), ToVec(p.b), ToVec(p.n), p, selected)
            normal = ToVec(p.n)
            color = (ME.LineColors[p.lcolor] or ME.LineColors.blue).color
        end
        DrawRing(pos, normal, selected and color_white or color, selected and 76 or 70, selected and 60 or 60, false, 8)
        if selected then DrawRing(pos, normal, color, 58, 52, false) end
        local top = pos + (p.wall and Vector(0, 0, 30) or Vector(0, 0, 44))
        if not p.wall then render.DrawLine(pos, top, color, not S.opts.xray) end
        if dist < 2500 then
            local alpha = dist < 1800 and 1 or 1 - (dist - 1800) / 700
            DrawLabel(top + Vector(0, 0, 4), t.one .. "  #" .. p.id .. "   " .. math.Round(dist * 0.01905) .. " m", Subtitle(p), color, alpha, selected)
        end
    end
    cam.IgnoreZ(false)

    -- Preview under the crosshair
    UpdateGhostModel()
    if ghost and not cursorOn then
        local t = TypeOf(S.cur)
        local color = Col(t.color)
        if S.cur == "poster" and JailBreak.RulesPoster then -- the real poster at its real size
            local p = S.move and FindPoint(S.sel) or Template("poster")
            JailBreak.RulesPoster:Draw3D(ghost.pos, ghost.ang.y, p.psize)
        end
        cam.IgnoreZ(true)
        if S.cur == "line" then
            local p = S.move and FindPoint(S.sel) or Template("line")
            color = (ME.LineColors[p.lcolor] or ME.LineColors.blue).color
            if S.lineFrom then DrawLine(S.lineFrom.pos, ghost.pos, S.lineFrom.normal, p, true) end
        end
        if S.cur == "gzone" then DrawZone(S.move and FindPoint(S.sel) or Template("gzone"), ghost.pos, ghost.ang.y, color, true) end
        DrawRing(ghost.pos, ghost.normal, color, 84, 72, true)
        if S.cur ~= "poster" then DrawRing(ghost.pos, ghost.normal, Col(t.color, 40), 72, 0, false) end
        local title = S.move and ("Déplacer #" .. tostring(S.sel)) or ("Nouveau · " .. t.one)
        local sub = ghost.wall and ("Collé au mur" .. (t.turn and " · rotation " .. math.Round(S.rot) .. "°" or "")) or ("Au sol · rotation " .. math.Round(S.rot) .. "° · hauteur " .. S.height)
        if S.cur == "line" then
            title = (S.move and "Refaire #" .. tostring(S.sel) or "Nouvelle ligne") .. (S.lineFrom and " · arrivée" or " · départ")
            sub = S.lineFrom and math.Round(S.lineFrom.pos:Distance(ghost.pos) * 0.01905, 1) .. " m · clic droit pour annuler" or "Clic gauche pour commencer"
        end
        DrawLabel(ghost.pos + (ghost.wall and Vector(0, 0, 34) or Vector(0, 0, 52)), title, sub, color, 1, false)
        cam.IgnoreZ(false)
    end
end, "MapEdit_Markers")

-- Escape key when the panel has the keyboard (text field)
concommand.Add("jb_edit_reload", function()
    if not S.open then return end
    ClosePanel()
    OpenPanel()
end)

