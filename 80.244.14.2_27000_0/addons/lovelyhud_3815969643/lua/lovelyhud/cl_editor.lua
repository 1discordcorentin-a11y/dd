-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_editor.lua
--[[
    lovelyHud – Layout editor (drag & drop right on the HUD)

    - drag a box (its handle or empty space) to move it, drag its right edge to resize it
    - drag a row to reorder it, drop it on another box, or on empty space to give it its own box
    Boxes snap to the screen edges, the screen center and to each other.
]]

local D = LovelyHud.Draw
local S = D.S
local L = LovelyHud.L

local Editor = {}
LovelyHud.Editor = Editor

local SNAP   = 12 -- snap distance (pixels at 1080p)
local MARGIN = 24 -- distance to the screen edges that boxes snap to
local GAP    = 10 -- space between boxes that snap next to each other

local drag, hover
local guides = {}

local function Settings()
    return LovelyHud.Editing
end

local function Inside(mx, my, x, y, w, h)
    return mx >= x and my >= y and mx < x + w and my < y + h
end

-- Padding and height of a box holding just this row, in the current style
local function Pad()
    return S(Settings().minimal and D.PAD_MINIMAL or D.PAD)
end

local function SingleRowHeight(id)
    return LovelyHud.Modules[id].Height({ minimal = Settings().minimal }) + Pad() * 2
end

------------------------------------------------------------------------
-- Changing the layout
------------------------------------------------------------------------

local function RemoveEmptyPanels()
    local panels = Settings().panels
    for i = #panels, 1, -1 do
        if #panels[i].modules == 0 then table.remove(panels, i) end
    end
end

local function RemoveModule(id)
    for _, panel in ipairs(Settings().panels) do
        for i = #panel.modules, 1, -1 do
            if panel.modules[i] == id then return table.remove(panel.modules, i), panel, i end
        end
    end
end

-- Stores a box position as an anchor (nearest screen side) plus an offset at 1080p
local function SetPanelPosition(panel, x, y, w, h)
    local scale = D.GetScale()
    local cx, cy = x + w / 2, y + h / 2

    panel.ax = cx < ScrW() / 3 and 0 or cx > ScrW() * 2 / 3 and 1 or 0.5
    panel.ay = cy < ScrH() / 3 and 0 or cy > ScrH() * 2 / 3 and 1 or 0.5
    panel.ox = (x - panel.ax * (ScrW() - w)) / scale
    panel.oy = (y - panel.ay * (ScrH() - h)) / scale
end

-- Moves the closest box edge (start, center or end) onto a target line if it's close enough
local function SnapAxis(pos, size, targets)
    local best, bestDist, line = pos, S(SNAP) + 1, nil
    for _, t in ipairs(targets) do
        local dist = math.abs(pos + t[2] * size - t[1])
        if dist < bestDist then best, bestDist, line = t[1] - t[2] * size, dist, t[1] end
    end
    return best, line
end

local function Snap(panel, x, y, w, h)
    local margin, gap = S(MARGIN), S(GAP)
    local xs = { { margin, 0 }, { ScrW() - margin, 1 }, { ScrW() / 2, 0.5 } }
    local ys = { { margin, 0 }, { ScrH() - margin, 1 }, { ScrH() / 2, 0.5 } }

    for _, r in ipairs(LovelyHud.Rects) do
        if r.panel ~= panel then
            table.Add(xs, { { r.x, 0 }, { r.x + r.w, 1 }, { r.x + r.w + gap, 0 }, { r.x - gap, 1 }, { r.x + r.w / 2, 0.5 } })
            table.Add(ys, { { r.y, 0 }, { r.y + r.h, 1 }, { r.y + r.h + gap, 0 }, { r.y - gap, 1 }, { r.y + r.h / 2, 0.5 } })
        end
    end

    local lineX, lineY
    x, lineX = SnapAxis(x, w, xs)
    y, lineY = SnapAxis(y, h, ys)
    guides = { x = lineX, y = lineY }
    return x, y
end

------------------------------------------------------------------------
-- Finding things under the mouse
------------------------------------------------------------------------

-- The little "move" handle above a box (below it if the box touches the top of the screen)
local function HandleRect(r)
    local w, h = S(44), S(14)
    local y = r.y - h - S(6)
    if y < 0 then y = r.y + r.h + S(6) end
    return r.x + (r.w - w) / 2, y, w, h
end

local function HitTest(mx, my)
    local rects = LovelyHud.Rects
    for i = #rects, 1, -1 do
        local r = rects[i]
        local hx, hy, hw, hh = HandleRect(r)

        if Inside(mx, my, hx - S(4), hy - S(4), hw + S(8), hh + S(8)) then
            return { kind = "panel", rect = r }
        end
        if Inside(mx, my, r.x + r.w - S(6), r.y, S(12), r.h) then
            return { kind = "resize", rect = r }
        end
        if Inside(mx, my, r.x, r.y, r.w, r.h) then
            for _, row in ipairs(r.rows) do
                if my >= row.y - S(4) and my < row.y + row.h + S(4) then
                    return { kind = "row", rect = r, row = row }
                end
            end
            return { kind = "panel", rect = r }
        end
    end
end

-- Where a dragged row would land: { rect, index } in an existing box, or nil for a new box
local function DropTarget(mx, my)
    local rects = LovelyHud.Rects
    for i = #rects, 1, -1 do
        local r = rects[i]
        if Inside(mx, my, r.x, r.y - S(10), r.w, r.h + S(20)) then
            local index = #r.rows + 1
            for j, row in ipairs(r.rows) do
                if my < row.y + row.h / 2 then
                    index = j
                    break
                end
            end
            return { rect = r, index = index }
        end
    end
end

------------------------------------------------------------------------
-- Mouse input (called by the editor panel, or by the browser preview)
------------------------------------------------------------------------

function Editor.MousePressed(mx, my)
    if not LovelyHud.IsOn() then return end -- master switch off: no HUD to move, only the Server tab
    local hit = HitTest(mx, my)
    if not hit then return end

    local r = hit.rect
    if hit.kind == "row" then
        drag = { kind = "row", id = hit.row.id, rect = r, startX = mx, startY = my, grabX = mx - r.x, grabY = my - hit.row.y }
    else
        drag = { kind = hit.kind, panel = r.panel, rect = r, grabX = mx - r.x, grabY = my - r.y }
    end
end

function Editor.MouseMoved(mx, my)
    if not drag then
        hover = LovelyHud.IsOn() and HitTest(mx, my) or nil
        return
    end

    local r = drag.rect
    if drag.kind == "panel" then
        local x, y = Snap(drag.panel, mx - drag.grabX, my - drag.grabY, r.w, r.h)
        SetPanelPosition(drag.panel, x, y, r.w, r.h)
    elseif drag.kind == "resize" then
        local minimal = Settings().minimal
        drag.panel.w = math.Clamp(math.Round(LovelyHud.WidthFromPixels(mx - r.x, minimal)), 140, 700)
        SetPanelPosition(drag.panel, r.x, r.y, LovelyHud.BoxWidth(drag.panel, minimal), r.h) -- keep the left edge in place
    elseif drag.kind == "row" then
        drag.moved = drag.moved or math.abs(mx - drag.startX) + math.abs(my - drag.startY) > S(4)
        drag.x, drag.y = mx, my
        drag.target = drag.moved and DropTarget(mx, my) or nil
    end
end

function Editor.MouseReleased(mx, my)
    if drag and drag.kind == "row" and drag.moved then
        local target = DropTarget(mx, my)
        local _, from, fromIndex = RemoveModule(drag.id)

        if target then
            local modules = target.rect.panel.modules
            local index = target.index
            if target.rect.panel == from and fromIndex < index then index = index - 1 end
            table.insert(modules, math.Clamp(index, 1, #modules + 1), drag.id)
        else
            -- dropped on empty space: the row gets its own box
            local panel = { ax = 0, ay = 0, ox = 0, oy = 0, w = from.w, modules = { drag.id } }
            local h = SingleRowHeight(drag.id)
            local x = math.Clamp(mx - drag.grabX, 0, ScrW() - drag.rect.w)
            local y = math.Clamp(my - drag.grabY - Pad(), 0, ScrH() - h)
            SetPanelPosition(panel, x, y, drag.rect.w, h)
            table.insert(Settings().panels, panel)
        end

        RemoveEmptyPanels()
    end

    drag, guides = nil, {}
    hover = HitTest(mx, my)
end

function Editor.Cursor()
    local kind = drag and drag.kind or hover and hover.kind
    if kind == "resize" then return "sizewe" end
    if kind == "panel" or kind == "row" then return drag and "sizeall" or "hand" end
    return "arrow"
end

------------------------------------------------------------------------
-- Things the editor menu uses
------------------------------------------------------------------------

function Editor.Begin()
    LovelyHud.Editing = table.Copy(LovelyHud.GetSettings())
    Editor.startJSON = util.TableToJSON(LovelyHud.Editing)
    drag, hover, guides = nil, nil, {}
end

-- Whether anything was changed since the editor opened (and isn't saved yet)
function LovelyHud.EditorChanged()
    return LovelyHud.Editing ~= nil and util.TableToJSON(LovelyHud.Editing) ~= Editor.startJSON
end

function Editor.Stop()
    LovelyHud.Editing = nil
    drag, hover, guides = nil, nil, {}
end

function Editor.IsShown(id)
    for _, panel in ipairs(Settings().panels) do
        for _, m in ipairs(panel.modules) do
            if m == id then return true end
        end
    end
    return false
end

-- Hidden rows come back in their own box in the middle of the screen
function Editor.SetShown(id, shown)
    if shown == Editor.IsShown(id) then return end

    if shown then
        table.insert(Settings().panels, { ax = 0.5, ay = 0.5, ox = 0, oy = 0, w = 260, modules = { id } })
    else
        RemoveModule(id)
        RemoveEmptyPanels()
    end
end

function Editor.ResetLayout()
    Settings().panels = LovelyHud.BuiltinDefault().panels
end

------------------------------------------------------------------------
-- Drawing the editor on top of the HUD
------------------------------------------------------------------------

local white = Color(255, 255, 255)
local hintBg = Color(0, 0, 0, 170)
local labelBg = Color(0, 0, 0, 200)

local function Outline(x, y, w, h, a)
    surface.SetDrawColor(255, 255, 255, a)
    surface.DrawOutlinedRect(x, y, w, h, 1)
end

local function Label(text, x, y, bg)
    local w = D.TextWidth(text, "LovelyHud_Editor") + S(20)
    local h = D.FontHeight("LovelyHud_Editor") + S(8)
    D.RoundedBox(math.floor(h / 2), x - w / 2, y, w, h, bg)
    D.Text(text, "LovelyHud_Editor", x, y + h / 2, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function Editor.Paint()
    if not Settings() or not LovelyHud.IsOn() then return end
    local accent = LovelyHud.GetTheme(Settings()).Colors.Accent

    Label(L"Drag boxes to move them  ·  drag rows to rearrange  ·  drop a row on empty space for a new box", ScrW() / 2, S(20), hintBg)

    for _, r in ipairs(LovelyHud.Rects) do
        local active = (hover and hover.rect == r) or (drag and drag.rect == r)
        Outline(r.x - S(4), r.y - S(4), r.w + S(8), r.h + S(8), active and 140 or 50)

        -- move handle with grip dots
        local hx, hy, hw, hh = HandleRect(r)
        D.RoundedBox(math.floor(hh / 2), hx, hy, hw, hh, active and accent or hintBg)
        surface.SetDrawColor(255, 255, 255, 220)
        for i = -1, 1 do
            surface.DrawRect(hx + hw / 2 + i * S(6) - 1, hy + hh / 2 - S(3), 2, 2)
            surface.DrawRect(hx + hw / 2 + i * S(6) - 1, hy + hh / 2 + S(1), 2, 2)
        end

        -- resize grip on the right edge
        D.RoundedBox(S(2), r.x + r.w - S(2), r.y + r.h / 2 - S(12), S(4), S(24), active and accent or hintBg)
    end

    if hover and hover.kind == "row" and not drag then
        surface.SetDrawColor(accent.r, accent.g, accent.b, 35)
        surface.DrawRect(hover.rect.x + S(6), hover.row.y - S(4), hover.rect.w - S(12), hover.row.h + S(8))
    end

    if drag and drag.kind == "row" and drag.moved then
        local target = drag.target
        if target then
            -- line where the row will be inserted
            local r, rows = target.rect, target.rect.rows
            local y = target.index <= #rows and rows[target.index].y - S(5) or rows[#rows].y + rows[#rows].h + S(3)
            D.RoundedBox(S(2), r.x + S(10), y, r.w - S(20), S(4), accent)
        else
            -- outline of the new box
            Outline(drag.x - drag.grabX, drag.y - drag.grabY - Pad(), drag.rect.w, SingleRowHeight(drag.id), 160)
        end

        Label(L(LovelyHud.Modules[drag.id].label), drag.x, drag.y + S(14), labelBg)
    end

    -- snap guides
    surface.SetDrawColor(accent.r, accent.g, accent.b, 160)
    if guides.x then surface.DrawRect(math.Round(guides.x), 0, 1, ScrH()) end
    if guides.y then surface.DrawRect(0, math.Round(guides.y), ScrW(), 1) end
end

