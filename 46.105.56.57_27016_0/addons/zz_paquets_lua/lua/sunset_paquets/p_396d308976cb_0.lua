-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_396d308976cb.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_esclib/lua/","esclib/core/sh_utils.lua",[=[
local esclib = esclib

esclib.util = esclib.util or {}

local floor = math.floor
local ceil = math.ceil
local max = math.max
local min = math.min
local abs = math.abs
local clamp = math.Clamp
local table_Copy = table.Copy

-----------------------
-- BASE INITIALIZATION
-----------------------

-- Screen dimensions (cached)
if CLIENT then
    esclib.scrw = ScrW()
    esclib.scrh = ScrH()
    
    hook.Add("OnScreenSizeChanged", "esclib.onscreenchange", function()
        esclib.scrw = ScrW()
        esclib.scrh = ScrH()
    end)
end

-- Common colors
esclib.white = Color(255, 255, 255)
esclib.red = Color(255, 0, 0)
esclib.green = Color(0, 255, 0)
esclib.blue = Color(0, 0, 255)
esclib.black = Color(0, 0, 0)
esclib.shadow = Color(30, 30, 33, 200)
esclib.transparent = Color(0, 0, 0, 0)

---Get cached material by name
---@param name string
---@return IMaterial
function esclib:GetMaterial(name)
    return esclib.Materials[name] or Material("error")
end

---Server hash for unique file paths per server
function esclib:GetServerHash()
    if SERVER then return "" end
    return GetGlobalString("esclib.serveruid", "")
end

-----------------------
-- TABLE UTILITIES --
-----------------------

---Safe table merge with cycle detection
---@param table1 table
---@param table2 table
function esclib:SafeMerge(table1, table2)
    local visited = {}
    local function mergeRecursive(t1, t2)
        if visited[t1] or visited[t2] then return end
        visited[t1], visited[t2] = true, true
        for key, value in pairs(t2) do
            if type(value) == "table" then
                -- Only merge if t1[key] is also a table, otherwise overwrite
                if type(t1[key]) ~= "table" then
                    t1[key] = {}
                end
                mergeRecursive(t1[key], value)
            else
                t1[key] = value
            end
        end
    end
    return mergeRecursive(table1, table2)
end

---Deep compare two tables for equality
---@param table1 table
---@param table2 table
---@return boolean
function esclib.util.tablesAreEqual(table1, table2)
    if table1 == table2 then return true end
    if type(table1) ~= type(table2) then return false end
    
    for k, v in pairs(table1) do
        if type(v) ~= type(table2[k]) then return false end
        if type(v) == "table" and type(table2[k]) == "table" then
            if not esclib.util.tablesAreEqual(v, table2[k]) then
                return false
            end
        elseif table2[k] ~= v then
            return false
        end
    end
    
    for k in pairs(table2) do
        if table1[k] == nil then
            return false
        end
    end
    
    return true
end

---Compare two values (supports tables)
---@param var1 any
---@param var2 any
---@return boolean
function esclib.util:IsValuesEqual(var1, var2)
    if type(var1) ~= type(var2) then return false end
    if type(var1) == "table" and type(var2) == "table" then 
        return esclib.util.tablesAreEqual(var1, var2) 
    end
    return var1 == var2
end

-----------------------
-- STRING UTILITIES --
-----------------------

---Capitalize first letter of string
---@param str string
---@return string
function esclib.util.Capitalize(str)
    return (str:gsub("^%l", string.upper))
end

---Truncate string to max length with ellipsis
---@param str string
---@param maxLength number
---@return string
function esclib.util:TruncateStr(str, maxLength)
    if #str > maxLength then 
        str = str:sub(1, maxLength - 3) .. "..." 
    end
    return str
end

-- Restricted filesystem characters
esclib.restricted_chars = {
    ["\\"] = true, ["/"] = true, [":"] = true, ["*"] = true,
    ["?"] = true, ['"'] = true, ["'"] = true, ["<"] = true,
    [">"] = true, ["|"] = true, ["CON"] = true, ["PRN"] = true,
    ["AUX"] = true, ["NUL"] = true, ["COM"] = true, ["LPT"] = true,
}

---Check if string contains restricted filesystem character
---@param strs string
---@return boolean
function esclib.util:IsRestrictedChar(strs)
    return esclib.restricted_chars[strs or ""]
end

-----------------------
-- NUMBER UTILITIES --
-----------------------

---Round number to nearest integer
---@param x number
---@return number
function esclib.util:Round(x)
    return x >= 0 and floor(x + 0.5) or ceil(x - 0.5)
end

---Format number with limit display
---@param number number
---@param min_val number
---@param max_val number
---@param str_format string|nil
---@return string|number
function esclib.util:NumberLimit(number, min_val, max_val, str_format)
    local res = number
    if number >= max_val then
        res = string.format(str_format or "%d+", max_val - 1)
    elseif number < min_val then
        res = string.format(str_format or "<%d", min_val)
    end
    return res
end

-----------------------
-- COLOR UTILITIES --
-----------------------

---Convert hex color to Color object
---@param hex string
---@param alpha number|nil
---@return Color
function esclib.util:HexToColor(hex, alpha)
    hex = hex:gsub("#", "")
    return Color(
        tonumber("0x" .. hex:sub(1, 2)), 
        tonumber("0x" .. hex:sub(3, 4)), 
        tonumber("0x" .. hex:sub(5, 6)), 
        alpha or 255
    )
end

---Calculate mean of multiple colors
---@vararg Color
---@return Color
function esclib.util:ColorMean(...)
    local values = {...}
    local count = #values
    if count < 1 then return end
    
    local r, g, b, a = 0, 0, 0, 0
    for _, v in ipairs(values) do
        r = r + v.r
        g = g + v.g
        b = b + v.b
        a = a + v.a
    end
    
    return Color(r / count, g / count, b / count, a / count)
end

---Lerp between two colors (mutates 'from')
---@param frac number
---@param from Color
---@param to Color
---@param fast_alpha boolean|nil
---@return Color
function esclib.util:ColorLerp(frac, from, to, fast_alpha)
    from.r = Lerp(frac, from.r, to.r)
    from.g = Lerp(frac, from.g, to.g)
    from.b = Lerp(frac, from.b, to.b)
    from.a = Lerp(fast_alpha and 1 or frac, from.a, to.a)
    return from
end

---Lerp between two colors (creates copy)
---@param frac number
---@param from Color
---@param to Color
---@param fast_alpha boolean|nil
---@return Color
function esclib.util:ColorLerpCP(frac, from, to, fast_alpha)
    local new_clr = table_Copy(from)
    self:ColorLerp(frac, new_clr, to, fast_alpha)
    return new_clr
end

---Adjust color brightness
---@param clr Color
---@param amount number|table
---@return Color
function esclib.util:ColorAdjust(clr, amount)
    amount = amount or 50
    local new_clr = table_Copy(clr)
    if not istable(amount) then
        new_clr.r = clamp(clr.r + amount, 0, 255)
        new_clr.g = clamp(clr.g + amount, 0, 255)
        new_clr.b = clamp(clr.b + amount, 0, 255)
        new_clr.a = clr.a
    else
        for k, v in pairs(amount) do
            new_clr[k] = clamp(clr[k] + v, 0, 255)
        end
    end
    return new_clr
end

---Set specific color components
---@param clr Color
---@param replacers table
---@return Color
function esclib.util:ColorSet(clr, replacers)
    local new_clr = table_Copy(clr)
    for k, v in pairs(replacers) do
        new_clr[k] = v
    end
    return new_clr
end

---Calculate color difference
---@param clr1 Color
---@param clr2 Color
---@return number
function esclib.util:ColorDiff(clr1, clr2)
    assert(IsColor(clr1), "'clr1' must be color")
    assert(IsColor(clr2), "'clr2' must be color")
    
    local dif = abs(clr1.r - clr2.r)
    dif = dif + abs(clr1.g - clr2.g)
    dif = dif + abs(clr1.b - clr2.b)
    dif = dif + abs(clr1.a - clr2.a)
    
    return dif
end

-----------------------
-- TIME UTILITIES --
-----------------------

---Format time to nice string
---@param time number
---@param bHours boolean|nil
---@param bMinutes boolean|nil
---@param bSeconds boolean|nil
---@param bMilliseconds boolean|nil
---@param try_language string|nil
---@return string
function esclib.util:NiceTime(time, bHours, bMinutes, bSeconds, bMilliseconds, try_language)
    local formatted = string.FormattedTime(time)
    local result = ""
    
    local hours, bHours = formatted.h, ((bHours == nil) or bHours)
    local minutes, bMinutes = formatted.m, ((bMinutes == nil) or bMinutes)
    local seconds, bSeconds = formatted.s, ((bSeconds == nil) or bSeconds)
    local milliseconds, bMilliseconds = formatted.ms, (bMilliseconds)
    
    if not bHours then minutes = minutes + (hours * 60) end
    if not bHours and not bMinutes then seconds = seconds + (minutes * 60) end
    if not bHours and not bMinutes and not bSeconds then milliseconds = milliseconds + (seconds * 1000) end
    
    if bHours then
        result = result .. string.format("%d%s ", hours, esclib.addon:Translate("char_hours", try_language))
    end
    if bMinutes then
        result = result .. string.format("%d%s ", minutes, esclib.addon:Translate("char_minutes", try_language))
    end
    if bSeconds then
        result = result .. string.format("%d%s ", seconds, esclib.addon:Translate("char_seconds", try_language))
    end
    if bMilliseconds then
        result = result .. string.format("%d%s ", milliseconds, esclib.addon:Translate("char_milliseconds", try_language))
    end
    
    return result
end

-----------------------
-- ACCESSOR HELPER --
-----------------------

---Create accessor functions for a table field
---@param tbl table
---@param key string
---@param name string
---@param default_val any
---@param lua_type string|function|nil
---@param on_change function|nil
function esclib.accessor(tbl, key, name, default_val, lua_type, on_change)
    local function checktype(val, lua_type)
        if isfunction(lua_type) then
            if not lua_type(val) then
                error("Customcheck failed. Maybe wrong lua type provided?")
            end
        elseif type(val) ~= lua_type then
            error("Wrong lua type or value is empty [type(val) = " .. type(val) .. " lua_type = " .. lua_type)
        end
    end
    
    if lua_type and default_val ~= nil then
        checktype(default_val, lua_type)
    end
    tbl[key] = default_val
    
    local set_name = string.format("Set%s", name)
    local get_name = string.format("Get%s", name)
    
    tbl[set_name] = function(self, val)
        if lua_type and val ~= nil then
            checktype(val, lua_type)
        end
        if on_change and isfunction(on_change) then
            on_change(self, val)
        end
        self[key] = val
        return self
    end
    
    tbl[get_name] = function(self)
        return self[key]
    end
end

-----------------------
-- CLIENT UTILITIES --
-----------------------
if CLIENT then
    ---Get text color based on background brightness
    ---@param bgCol Color
    ---@param col_white Color
    ---@param col_black Color
    ---@param switch_value number|nil
    ---@return Color
    function esclib.util:TextOnBG(bgCol, col_white, col_black, switch_value)
        switch_value = switch_value or 150
        return (((bgCol.r + bgCol.g + bgCol.b) / 3 >= switch_value) and col_white or col_black)
    end
    
    ---Get text size
    ---@param txt string
    ---@param font string
    ---@return table
    function esclib.util.GetTextSize(txt, font)
        surface.SetFont(font)
        local x, y = surface.GetTextSize(txt)
        return {w = x, h = y}
    end
    
    ---Get text size (returns w, h)
    ---@param txt string
    ---@param font string
    ---@return number, number
    function esclib.util:TextSize(txt, font)
        surface.SetFont(font)
        return surface.GetTextSize(txt)
    end
    
    ---Cut text to fit width (fast)
    ---@param text string
    ---@param font string
    ---@param maxw number
    ---@param add_symbol string|nil
    ---@return string
    function esclib.util:TextCut(text, font, maxw, add_symbol)
        if not text then return end
        add_symbol = add_symbol or ""
        
        local textw, texth = self:TextSize(text, font)
        if textw <= maxw then return text end
        
        local len = string.len(text)
        local to_cut = math.Clamp(ceil((textw - maxw) / (textw / len)), 0, len)
        
        return string.sub(text, 1, len - to_cut) .. add_symbol
    end
    
    ---Cut text to fit width (accurate)
    ---@param text string
    ---@param font string
    ---@param maxw number
    ---@param add_symbol string|nil
    ---@return string
    function esclib.util:TextCutAccurate(text, font, maxw, add_symbol)
        if not text then return end
        add_symbol = add_symbol or ""
        
        local textw_max = self:TextSize(text, font)
        if textw_max <= maxw then return text end
        
        local text_cutted = text
        for i = string.len(text), 1, -1 do
            text_cutted = string.sub(text, 1, i)
            local textw = self:TextSize(text_cutted, font)
            if textw <= maxw then
                break
            end
        end
        
        return text_cutted .. add_symbol
    end
    
    ---Precache arc for drawing
    function esclib.util.PrecacheArc(cx, cy, radius, thickness, startang, endang, roughness, rote)
        local triarc = {}
        local deg2rad = math.pi / 180
        rote = rote or 0
        
        startang = startang or 0
        endang = endang or 0
        local bClockwise = (startang < endang)
        startang = startang + rote
        endang = endang + rote
        
        if bClockwise then
            local temp = startang
            startang = endang
            endang = temp
        elseif startang > endang then
            local temp = startang
            startang = endang
            endang = temp
        end
        
        local roughness = max(roughness or 1, 1)
        local step = roughness
        if bClockwise then
            step = abs(roughness) * -1
        end
        
        local inner = {}
        local r = radius - thickness
        for deg = startang, endang, step do
            local rad = deg2rad * deg
            table.insert(inner, {
                x = cx + (math.cos(rad) * r),
                y = cy + (math.sin(rad) * r)
            })
        end
        
        local outer = {}
        for deg = startang, endang, step do
            local rad = deg2rad * deg
            table.insert(outer, {
                x = cx + (math.cos(rad) * radius),
                y = cy + (math.sin(rad) * radius)
            })
        end
        
        for tri = 1, #inner * 2 do
            local p1, p2, p3
            p1 = outer[floor(tri / 2) + 1]
            p3 = inner[floor((tri + 1) / 2) + 1]
            if tri % 2 == 0 then
                p2 = outer[floor((tri + 1) / 2)]
            else
                p2 = inner[floor((tri + 1) / 2)]
            end
            table.insert(triarc, {p1, p2, p3})
        end
        
        return triarc
    end
    
    ---Precache rounded polygon
    function esclib.util:PrecacheRoundedPoly(x, y, w, h, radius, cornerPoints)
        local poly = {}
        local function addCorner(centerX, centerY, startAngle)
            for i = 0, cornerPoints do
                local angle = math.rad(startAngle + (90 / cornerPoints) * i)
                table.insert(poly, {
                    x = centerX + math.cos(angle) * radius,
                    y = centerY + math.sin(angle) * radius
                })
            end
        end
        
        addCorner(x + radius, y + radius, 180)
        addCorner(x + w - radius, y + radius, 270)
        addCorner(x + w - radius, y + h - radius, 0)
        addCorner(x + radius, y + h - radius, 90)
        
        return poly
    end
    
    ---Precache ambilight effect
    function esclib.util:PrecacheAmbilight(rounding, colors, speed, radius_multiplier, initial_angle)
        local Ambilight = {}
        Ambilight.__index = Ambilight
        esclib.accessor(Ambilight, "poly", "Poly", nil, "table")
        esclib.accessor(Ambilight, "rounding", "Rounding", rounding or 8, "number")
        esclib.accessor(Ambilight, "speed", "Speed", speed or 2, "number")
        esclib.accessor(Ambilight, "radius_multiplier", "RadiusMultiplier", radius_multiplier or 1, "number")
        esclib.accessor(Ambilight, "initial_angle", "InitialAngle", initial_angle or 0, "number")
        esclib.accessor(Ambilight, "colors", "Colors", colors or {
            Color(255, 215, 130),
            Color(0, 255, 136),
            Color(82, 82, 255),
            Color(255, 102, 82)
        }, "table", function(self, val)
            self.colors_count = #val
        end)
        
        local allowed_modes = {["trigonometric"] = true, ["border"] = true}
        esclib.accessor(Ambilight, "mode", "Mode", "trigonometric", function(val) return allowed_modes[val] end)
        
        function Ambilight.DrawMask(self, x, y, w, h)
            draw.RoundedBox(self.rounding, x, y, w, h, color_white)
        end
        
        local grad_mat = esclib:GetMaterial("radial_gradient.png")
        function Ambilight.DrawContent(self, x, y, w, h)
            local time = CurTime() * self.speed
            local radius = max(w, h) * self.radius_multiplier
            
            if self.mode == "border" then
                for i = 1, self.colors_count do
                    local pos = ((i - 1) / self.colors_count + time * 0.15) % 1
                    local mx, my = x + w * 0.5, y + h * 0.5
                    
                    if pos < 0.25 then
                        mx = x + w * (pos * 4)
                        my = y
                    elseif pos < 0.5 then
                        mx = x + w
                        my = y + h * ((pos - 0.25) * 4)
                    elseif pos < 0.75 then
                        mx = x + w * (1 - (pos - 0.5) * 4)
                        my = y + h
                    else
                        mx = x
                        my = y + h * (1 - (pos - 0.75) * 4)
                    end
                    
                    esclib.draw:MaterialCentered(mx, my, radius, self.colors[i], grad_mat)
                end
            else
                for i = 1, self.colors_count do
                    local angle = self.initial_angle + time + math.pi * 2 * (i - 1) / self.colors_count
                    local mx = x + w * 0.5 + math.cos(angle) * w * 0.5
                    local my = y + h * 0.5 + math.sin(angle) * h * 0.5
                    
                    esclib.draw:MaterialCentered(mx, my, radius, self.colors[i], grad_mat)
                end
            end
            
            if isfunction(self.OnDraw) then
                self:OnDraw(x, y, w, h)
            end
        end
        
        function Ambilight:GeneratePoly(x, y, w, h)
            return esclib.util:PrecacheRoundedPoly(x, y, w, h, self.rounding, esclib:AdaptiveSize(8))
        end
        
        function Ambilight:UpdatePoly()
            self.poly = nil
        end
        
        function Ambilight:SetDrawBlur(do_draw, pnl)
            if not IsValid(pnl) then return end
            self.draw_blur = do_draw
            self.blur_pnl = pnl
        end
        
        function Ambilight:Draw(x, y, w, h)
            esclib.masks.Start()
            if self.draw_blur and IsValid(self.blur_pnl) then
                esclib.masks.DrawBlur(self.blur_pnl)
            end
            self.DrawContent(self, x, y, w, h)
            esclib.masks.Source()
            self.DrawMask(self, x, y, w, h)
            esclib.masks.End()
        end
        
        local instance = {}
        setmetatable(instance, Ambilight)
        instance.poly = nil
        instance.colors_count = #instance.colors
        
        return instance
    end
end

]=])
A("addons/gms_esclib/lua/","esclib/modules/default/cl_draw.lua",[=[
-- esclib Draw Module

local esclib = esclib

local Color = Color
local draw_SimpleText = draw.SimpleText
local surface_SetDrawColor = surface.SetDrawColor
local draw_NoTexture = draw.NoTexture
local surface_DrawPoly = surface.DrawPoly
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local render_ClearStencil = render.ClearStencil
local render_SetStencilEnable = render.SetStencilEnable
local render_SetStencilWriteMask = render.SetStencilWriteMask
local render_SetStencilTestMask = render.SetStencilTestMask
local render_SetStencilFailOperation = render.SetStencilFailOperation
local render_SetStencilPassOperation = render.SetStencilPassOperation
local render_SetStencilZFailOperation = render.SetStencilZFailOperation
local render_SetStencilCompareFunction = render.SetStencilCompareFunction
local render_SetStencilReferenceValue = render.SetStencilReferenceValue
local surface_DrawTexturedRectRotated = surface.DrawTexturedRectRotated
local render_UpdateScreenEffectTexture = render.UpdateScreenEffectTexture
local render_SetScissorRect = render.SetScissorRect
local surface_DrawRect = surface.DrawRect
local surface_DrawTexturedRectUV = surface.DrawTexturedRectUV
local surface_DrawLine = surface.DrawLine
local draw_RoundedBox = draw.RoundedBox

esclib.draw = esclib.draw or {}

local clr_white = esclib.white
local clr_shadow = esclib.shadow

local sin = math.sin
local cos = math.cos
local rad = math.rad
local min = math.min
local floor = math.floor
local round = math.Round

local corner_mat = esclib:GetMaterial("corner8.png")
local circle_mat = esclib:GetMaterial("circle.png")
local half_circle_mat_l = esclib:GetMaterial("half_circle_l.png")
local half_circle_mat_r = esclib:GetMaterial("half_circle_r.png")
local new_half_circle_mat_l = esclib:GetMaterial("new_half_circle_l.png")
local new_half_circle_mat_r = esclib:GetMaterial("new_half_circle_r.png")
local radial_gradient_mat = esclib:GetMaterial("radial_gradient.png")

------------
-- TEXT --
------------
function esclib.draw:ShadowText(text, font, px, py, col, textax, textay, offset, clr)
    textax = textax or TEXT_ALIGN_LEFT
    textay = textay or TEXT_ALIGN_TOP
    offset = offset or 1
    
    draw_SimpleText(text, font, px + offset, py + offset, clr or clr_shadow, textax, textay)
    draw_SimpleText(text, font, px, py, col, textax, textay)
end

--------------
-- CIRCLE --
--------------
function esclib.draw:GenCircle(x, y, r, v)
    local circle = {}
    v = v or 360
    local angle = -rad(0)
    local esin, ecos = sin(angle), cos(angle)
    for i = 0, 360, 360 / v do
        local newang = rad(i)
        local newsin, newcos = sin(newang), cos(newang)
        
        local oldcos = newcos * r * ecos - newsin * r * esin + x
        newsin = newcos * r * esin + newsin * r * ecos + y
        newcos = oldcos
        
        circle[#circle + 1] = {x = newcos, y = newsin}
    end
    return circle
end

function esclib.draw:PolyCircle(x, y, r, col, v)
    local circle = self:GenCircle(x, y, r, v or 360)
    
    if circle and #circle > 0 then
        surface_SetDrawColor(col:Unpack())
        draw_NoTexture()
        surface_DrawPoly(circle)
    end
end

function esclib.draw:Circle(x, y, r, col)
    x = x - r
    y = y - r
    col = col or clr_white
    
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(circle_mat)
    surface_DrawTexturedRect(x, y, r * 2, r * 2)
end

-------------
-- OTHER --
-------------
function esclib.draw:Mask(func, drawfunc, inverse, reference, ...)
    if not reference then reference = 1 end
    
    render_ClearStencil()
    render_SetStencilEnable(true)
    
    render_SetStencilWriteMask(1)
    render_SetStencilTestMask(1)
    
    render_SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render_SetStencilPassOperation(inverse and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render_SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render_SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render_SetStencilReferenceValue(reference)
    
    func(...)
    
    if inverse then reference = reference - 1 end
    render_SetStencilFailOperation(inverse and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render_SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render_SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render_SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render_SetStencilReferenceValue(reference)
    
    drawfunc(...)
    
    render_SetStencilEnable(false)
    render_ClearStencil()
end

-----------------
-- MATERIALS --
-----------------
function esclib.draw:Material(x, y, w, h, col, mat)
    if not mat then return end
    col = col or color_white
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(mat)
    surface_DrawTexturedRect(x, y, w, h)
end

function esclib.draw:MaterialRotated(x, y, w, h, r, col, mat)
    if not mat then return end
    col = col or color_white
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(mat)
    surface_DrawTexturedRectRotated(x, y, w, h, r)
end

function esclib.draw:MaterialCentered(x, y, r, col, mat)
    self:Material(x - r, y - r, r * 2, r * 2, col, mat)
end

function esclib.draw:MaterialCenteredF(x, y, w, h, col, mat)
    self:Material(x - w * 0.5, y - h * 0.5, w, h, col, mat)
end

function esclib.draw:MaterialCenteredRotated(x, y, r, rot, col, mat)
    self:MaterialRotated(x, y, r * 2, r * 2, rot, col, mat)
end

function esclib.draw:MaterialCenteredShadowed(x, y, r, col, mat, offset, shadowcolor)
    offset = offset or 1
    shadowcolor = shadowcolor or clr_shadow
    self:Material(x - r + offset, y - r + offset, r * 2 + offset, r * 2 + offset, shadowcolor, mat)
    self:Material(x - r, y - r, r * 2, r * 2, col, mat)
end

function esclib.draw:MaterialEllipseCentered(x, y, width, height, col, mat)
    self:Material(x - width * 0.5, y - height * 0.5, width, height, col, mat)
end

function esclib.draw:SurfaceArc(arc, todraw)
    todraw = min(#arc, (todraw or math.huge))
    draw_NoTexture()
    for i = 1, todraw do
        surface_DrawPoly(arc[i])
    end
end

function esclib.draw:Arc(cx, cy, radius, thickness, startang, endang, roughness, color, bClockwise)
    surface_SetDrawColor(color.r, color.g, color.b, color.a)
    local arc = esclib.util.PrecacheArc(cx, cy, radius, thickness, startang, endang, roughness, bClockwise) or {}
    esclib.draw:SurfaceArc(arc)
end

local blur = Material("pp/blurscreen")
function esclib.draw:Blur(pnl, cycles, amount)
    local x, y = pnl:LocalToScreen(0, 0)
    amount = amount or 3
    cycles = cycles or 1
    
    surface_SetDrawColor(color_white.r, color_white.g, color_white.b)
    surface_SetMaterial(blur)
    for i = 1, cycles do
        blur:SetFloat("$blur", amount)
        blur:Recompute()
        render_UpdateScreenEffectTexture()
        surface_DrawTexturedRect(-x, -y, esclib.scrw, esclib.scrh)
    end
end

function esclib.draw:BlurRect(x, y, w, h, count)
    count = count or 2
    surface_SetDrawColor(255, 255, 255)
    surface_SetMaterial(blur)
    for i = 1, count do
        blur:SetFloat("$blur", (i / count) * (count))
        blur:Recompute()
        
        render_UpdateScreenEffectTexture()
        
        render_SetScissorRect(x, y, x + w, y + h, true)
        surface_DrawTexturedRect(0, 0, esclib.scrw, esclib.scrh)
        render_SetScissorRect(0, 0, 0, 0, false)
    end
end

function esclib.draw:Border(x, y, w, h, thickness, color, draw_left, draw_top, draw_right, draw_bottom)
    surface_SetDrawColor(color.r, color.g, color.b, color.a)
    if draw_left ~= false then surface_DrawRect(x, y, thickness, h) end
    if draw_top ~= false then surface_DrawRect(x, y, w, thickness) end
    if draw_right ~= false then surface_DrawRect(w - thickness, y, thickness, h) end
    if draw_bottom ~= false then surface_DrawRect(x, h - thickness, w, thickness) end
end

function esclib.draw:GradientText(text, font, col1, col2)
    local result = {}
    result["info"] = {
        ["full_text"] = text,
        ["font"] = font,
    }
    result["grad"] = {}
    local text_len = #text
    for i = 1, text_len do
        local lp = i / text_len
        local clr = Color(col1.r, col1.g, col1.b, col1.a)
        clr.r = Lerp(lp, clr.r, col2.r)
        clr.g = Lerp(lp, clr.g, col2.g)
        clr.b = Lerp(lp, clr.b, col2.b)
        clr.a = Lerp(lp, clr.a, col2.a)
        table.insert(result["grad"], {utf8.sub(text, i, i), clr})
    end
    
    surface.SetFont(font)
    local text_w, text_h = surface.GetTextSize(text)
    result["info"]["text_w"] = text_w
    result["info"]["text_h"] = text_h
    
    function result:Draw(x, y, align_x, align_y, draw_shadow)
        local font = result["info"]["font"]
        surface.SetFont(font)
        
        if draw_shadow then
            draw_SimpleText(text, font, x + 1, y + 1, color_black, align_x, align_y)
        end
        
        if align_x == TEXT_ALIGN_CENTER then
            x = x - text_w * 0.5
        elseif align_x == TEXT_ALIGN_RIGHT then
            x = x - text_w
        end
        
        if align_y == TEXT_ALIGN_CENTER then
            y = y - text_h * 0.5
        elseif align_y == TEXT_ALIGN_BOTTOM then
            y = y - text_h
        end
        surface.SetTextPos(x, y)
        for _, v in ipairs(result["grad"]) do
            surface.SetTextColor(v[2]:Unpack())
            surface.DrawText(v[1])
        end
    end
    
    return result
end

function esclib.draw:SeamlessPattern(x, y, w, h, tex_w, tex_h, col, mat, offset_x, offset_y)
    offset_x = offset_x or 0
    offset_y = offset_y or 0
    surface_SetDrawColor(col.r, col.g, col.b, col.a)
    surface_SetMaterial(mat)
    surface_DrawTexturedRectUV(x, y, w, h, offset_x / tex_w, offset_y / tex_h, (w + offset_x) / tex_w, (h + offset_y) / tex_h)
end

local cornerSize = 8
local half_cs = cornerSize * 0.5
function esclib.draw:RoundedOutline8(x, y, w, h, clr, lt_corner, rt_corner, rb_corner, lb_corner)
    lt_corner = lt_corner ~= false
    rt_corner = rt_corner ~= false
    rb_corner = rb_corner ~= false
    lb_corner = lb_corner ~= false
    
    surface_SetDrawColor(clr.r, clr.g, clr.b, clr.a)
    
    if lt_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + half_cs, y + half_cs, cornerSize, cornerSize, 0)
    end
    
    if rt_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + w - half_cs, y + half_cs, cornerSize, cornerSize, 270)
    end
    
    if rb_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + w - half_cs, y + h - half_cs, cornerSize, cornerSize, 180)
    end
    
    if lb_corner then
        surface_SetMaterial(corner_mat)
        surface_DrawTexturedRectRotated(x + half_cs, y + h - half_cs, cornerSize, cornerSize, 90)
    end
    
    local topStartX = lt_corner and (x + cornerSize) or x
    local topEndX = rt_corner and (x + w - cornerSize) or (x + w)
    surface_DrawLine(topStartX, y, topEndX, y)
    
    local rightStartY = rt_corner and (y + cornerSize) or y
    local rightEndY = rb_corner and (y + h - cornerSize) or (y + h)
    surface_DrawLine(x + w - 1, rightStartY, x + w - 1, rightEndY)
    
    local bottomStartX = lb_corner and (x + cornerSize) or x
    local bottomEndX = rb_corner and (x + w - cornerSize) or (x + w)
    surface_DrawLine(bottomStartX, y + h - 1, bottomEndX, y + h - 1)
    
    local leftStartY = lt_corner and (y + cornerSize) or y
    local leftEndY = lb_corner and (y + h - cornerSize) or (y + h)
    surface_DrawLine(x, leftStartY, x, leftEndY)
end

function esclib.draw:FullRoundedCircle(x, y, w, h, col)
    if w > h then
        esclib.draw:Material(x, y, h, h, col, half_circle_mat_l)
        esclib.draw:Material(x + w - h, y, h, h, col, half_circle_mat_r)
    end
    draw_RoundedBox(0, x + h * 0.5, y, w - h, h, col)
end

function esclib.draw:FullRoundedBox(x, y, w, h, col)
    x = round(x)
    w = round(w)
    
    local mat_wide = round(h * 0.5)
    if w > h then
        esclib.draw:Material(x, y, mat_wide, h, col, new_half_circle_mat_l)
        esclib.draw:Material(x + w - mat_wide, y, mat_wide, h, col, new_half_circle_mat_r)
    end
    draw_RoundedBox(0, x + mat_wide, y, w - mat_wide * 2, h, col)
end

function esclib.draw:RadialGradient(x, y, r, col)
    esclib.draw:MaterialCentered(x, y, r, col, radial_gradient_mat)
end

local gradient_r = Material("vgui/gradient-r")
function esclib.draw:GradientBox(x, y, w, h, clr1, clr2)
    surface.SetDrawColor(clr1.r, clr1.g, clr1.b, clr1.a)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(clr2.r, clr2.g, clr2.b, clr2.a)
    surface.SetMaterial(gradient_r)
    surface.DrawTexturedRectRotated(x + w * 0.5, y + h * 0.5, w, h, 180)
end

]=])
A("addons/gms_esclib/lua/","esclib/modules/default/cl_fonts.lua",[=[
-- esclib Font Manager Module

local esclib = esclib
local floor = math.floor
local ceil = math.ceil
local max = math.max
local round = math.Round

--------------------
-- FONT MANAGER --
--------------------
esclib.fonts = esclib.fonts or {}
esclib.fonts.heights = esclib.fonts.heights or {}
esclib.fonts.list = esclib.fonts.list or {}
esclib.fonts.prefix = "es_"
esclib.fonts.default = "Tahoma"
esclib.fonts.curname = "newfont"
esclib.fonts.adaptives = esclib.fonts.adaptives or {}

local defaultfont = esclib.fonts.default

---Create new font
---@param file_fontname string
---@param fontname string
---@param size number|nil
---@param weight number|nil
---@param fontdata table|nil
---@return string
function esclib.fonts:CreateNew(file_fontname, fontname, size, weight, fontdata)
    size = size or 15
    weight = weight or 500
    if fontdata then
        size = fontdata.size or size
        weight = fontdata.weight or weight
    end
    
    local target_fontname = self.prefix .. fontname .. "_" .. size .. "_" .. weight
    
    local target_fontdata = {
        font = file_fontname,
        size = size,
        weight = weight,
        extended = true
    }
    
    if fontdata then
        esclib:SafeMerge(target_fontdata, fontdata, true)
    end
    
    if not self.list[target_fontname] then
        surface.CreateFont(target_fontname, target_fontdata)
        esclib.fonts.heights[target_fontname] = draw.GetFontHeight(target_fontname)
        self.list[target_fontname] = true
    end
    
    return target_fontname
end

---Get or create font
---@param size number
---@param weight number
---@param fontdata table|nil
---@return string
function esclib:Font(size, weight, fontdata)
    local target_fontname = self.fonts.prefix .. self.fonts.curname .. "_" .. size .. "_" .. weight
    
    if self.fonts.list[target_fontname] ~= nil then
        return target_fontname
    end
    
    return self.fonts:CreateNew(self.fonts.default, self.fonts.curname, size, weight, fontdata)
end

---Calculate adaptive size based on screen height
---@param base_size number
---@param screen_size number|nil
---@return number
function esclib:AdaptiveSize(base_size, screen_size)
    base_size = base_size or 18
    local base_scrh = screen_size or 1080
    local dif = (esclib.scrh or base_scrh) / base_scrh
    return base_size * dif
end

---Calculate rounded adaptive size
---@param base_size number
---@param screen_size number|nil
---@return number
function esclib:AdaptiveSizeRound(base_size, screen_size)
    return round(self:AdaptiveSize(base_size, screen_size))
end

---Register adaptive font
---@param name string
---@return string|nil
function esclib:RegisterAdaptiveFont(name)
    esclib.fonts.adaptives[name] = {
        ["prefix"] = self.fonts.prefix,
        ["cur_name"] = self.fonts.curname,
        ["file_font"] = self.fonts.default,
    }
    return name
end

local function localRound(x)
    return x >= 0 and floor(x + 0.5) or ceil(x - 0.5)
end

---Get or create adaptive font
---@param name string
---@param base_size number
---@param weight number
---@param fontdata table|nil
---@return string|nil
function esclib:AdaptiveFont(name, base_size, weight, fontdata)
    local adaptive = esclib.fonts.adaptives[name]
    if not adaptive then return end
    
    local size = max(localRound(self:AdaptiveSize(base_size)), 1)
    
    local target_fontname = adaptive["prefix"] .. adaptive["cur_name"] .. "_" .. size .. "_" .. weight
    if self.fonts.list[target_fontname] ~= nil then
        return target_fontname
    end
    self.fonts:CreateNew(adaptive["file_font"], adaptive["cur_name"], size, weight, fontdata)
    
    return target_fontname
end

---Get all fonts
---@return table
function esclib.fonts:GetAll()
    return self.list
end

---Set current font name
---@param name string
function esclib:SetFontName(name)
    self.fonts.curname = isstring(name) and name or "newfont"
end

---Set default font
---@param name string
function esclib:SetFont(name)
    self.fonts.default = isstring(name) and name or defaultfont
end

---Reset font to default
function esclib:ResetFont()
    self.fonts.default = defaultfont
end

---Set font prefix
---@param name string
function esclib:SetFontPrefix(name)
    self.fonts.prefix = isstring(name) and name or defaultfont
end

-- Console command to list fonts
concommand.Add("esclib_getfonts", function()
    local fonts = table.GetKeys(esclib.fonts:GetAll())
    if #fonts ~= 0 then
        PrintTable(fonts)
    else
        print("No fonts.")
    end
end)

-------------
-- FONTS --
-------------
esclib:SetFontName("esclib")
esclib:SetFont("Geist")
esclib:RegisterAdaptiveFont("esclib")

]=])
A("addons/gms_esclib/lua/","esclib/modules/default/sh_files.lua",[=[
-- esclib File System Module

local esclib = esclib
esclib.file = esclib.file or {}

local function Split(istring, sep)
    sep = sep or "%s"
    local t = {}
    for str in string.gmatch(istring, "([^" .. sep .. "]+)") do
        table.insert(t, str)
    end
    return t
end

---Get filename from path
---@param path string
---@return string
function esclib.file:NameFromPath(path)
    local _, startIndex = path:find("[^/\\]*$")
    if startIndex then
        return path:sub(startIndex)
    end
    return path
end

---Create file if not exists
---@param file_name string
---@return boolean
function esclib.file:MakeIfNotExists(file_name)
    if file.Exists(file_name, "DATA") then return end
    local files = Split(file_name, "/")
    local o_file_name = ""
    if #files > 1 then
        o_file_name = files[1]
        for i = 2, #files - 1 do
            o_file_name = o_file_name .. "/" .. files[i]
        end
        file.CreateDir(o_file_name)
        o_file_name = o_file_name .. "/" .. files[#files]
        file.Write(o_file_name, "")
        return true
    elseif #files == 0 then
        return false
    end
end

---Create directories recursively if not exists
---@param path string
---@return boolean
function esclib.file:MakeDirectoriesIfNotExists(path)
    if not file.Exists(path, "DATA") then
        local folders = string.Explode("/", path)
        local currentPath = ""
        
        for _, folder in ipairs(folders) do
            currentPath = currentPath == "" and folder or currentPath .. "/" .. folder
            
            if not file.Exists(currentPath, "DATA") then
                file.CreateDir(currentPath)
            end
        end
        
        return true
    end
    
    return false
end

---Save variable to file (JSON)
---@param file_name string
---@param content table|any
---@param overwrite boolean|nil
function esclib.file:SaveVar(file_name, content, overwrite)
    esclib.file:MakeIfNotExists(file_name)
    
    local filecontent = {}
    if not overwrite then
        local existing = file.Read(file_name, "DATA")
        if existing then
            filecontent = util.JSONToTable(existing) or {}
        end
    end
    
    if istable(content) then
        if not overwrite and not table.IsEmpty(filecontent) then
            esclib:SafeMerge(filecontent, content, true)
        else
            filecontent = content
        end
    else
        if overwrite then
            filecontent = {content}
        else
            table.insert(filecontent, content)
        end
    end
    
    file.Write(file_name, util.TableToJSON(filecontent))
end

---Read variable from file
---@param file_name string
---@param var string|nil
---@return any
function esclib.file:ReadVar(file_name, var)
    local filecontent = file.Read(file_name, "DATA")
    if filecontent then
        local content = util.JSONToTable(filecontent) or {}
        if var then
            return content[var]
        else
            return content
        end
    else
        return
    end
end

---Remove file
---@param file_name string
function esclib.file:Remove(file_name)
    print("[esclib] Removing file/dir [" .. file_name .. "] from DATA folder.")
    file.Delete(file_name)
end

---Remove folder recursively
---@param path string
---@param recurse boolean|nil
function esclib.file:RemoveFolder(path, recurse)
    if not file.Exists(path, "DATA") then return end
    local files, directories = file.Find(path .. "/*", "DATA")
    
    for _, ffile in ipairs(files) do
        self:Remove(path .. "/" .. ffile)
    end
    
    if recurse ~= false then
        for _, fdir in ipairs(directories) do
            self:RemoveFolder(path .. "/" .. fdir)
            self:Remove(path .. "/" .. fdir)
        end
    end
    
    self:Remove(path)
end

]=])
A("addons/gms_esclib/lua/","esclib/modules/default/sh_print.lua",[=[
-- esclib Print/Logging Module

local esclib = esclib
local netstream = esclib.netstream

----------------------------
-- MESSAGE SEND TO CHAT --
----------------------------
if SERVER then
    local PLAYER_META = FindMetaTable("Player")
    function PLAYER_META:EsclibChatPrint(...)
        if netstream then
            netstream.Start(self, "esclib.message", ...)
        end
    end
else -- CLIENT
    if netstream then
        netstream.Hook("esclib.message", function(...)
            chat.AddText(...)
        end)
    end
end

-------------------------
-- PRETTY PRINT TABLE --
-------------------------
local white = Color(230, 230, 230)
local red = Color(212, 53, 109)
local yellow = Color(212, 202, 107)
local purple = Color(157, 110, 212)
local cyan = Color(102, 217, 239)
local dark = Color(105, 105, 105)

local IsValidKeyName

do
    local reserved = {
        ["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true,
        ["elseif"] = true, ["end"] = true, ["false"] = true, ["for"] = true,
        ["function"] = true, ["if"] = true, ["in"] = true, ["local"] = true,
        ["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true,
        ["return"] = true, ["then"] = true, ["true"] = true, ["until"] = true,
        ["while"] = true
    }
    
    function IsValidKeyName(key)
        if reserved[key] then return false end
        if (key:match("^[%a_][%w_]*$") == nil) then return false end
        return true
    end
end

local MsgC = MsgC

if SERVER and system.IsLinux() then
    function MsgC(...)
        for _, v in ipairs({...}) do
            if (IsColor(v)) then
                Msg(string.format("\27[38;2;%d;%d;%dm", v.r, v.g, v.b))
            else
                Msg(v)
            end
        end
        Msg("\27[0m")
    end
end

local function Round(num)
    return math.Round(num, 3)
end

local gmodObjects = {}

function gmodObjects.Player(v)
    MsgC(cyan, "Player", white, "( ", purple, v:UserID(), white, " )")
end

function gmodObjects.Entity(v)
    MsgC(cyan, "Entity", white, "( ", purple, v:EntIndex(), white, " )")
end

local gmodAxisObjects = {Vector = true, Angle = true}

local function MsgValue(v)
    if isstring(v) then
        if v:find("\n", 1, true) then
            MsgC(yellow, "[[", v, "]]")
        else
            MsgC(yellow, "\"", v, "\"")
        end
    elseif IsColor(v) then
        MsgC(cyan, "Color", white, "( ", purple, v.r, red, ", ", purple, v.g, red, ", ", purple, v.b)
        if v.a ~= 255 then
            MsgC(red, ", ", purple, v.a)
        end
        MsgC(white, " )")
    elseif gmodObjects[type(v)] then
        gmodObjects[type(v)](v)
    elseif gmodAxisObjects[type(v)] then
        MsgC(cyan, type(v), white, "( ", purple, Round(v[1]))
        if v[2] ~= 0 then
            MsgC(red, ", ", purple, Round(v[2]))
        end
        if v[3] ~= 0 then
            MsgC(red, ", ", purple, Round(v[3]))
        end
        MsgC(white, " )")
    elseif isfunction(v) then
        local info = debug.getinfo(v)
        local defined = info.linedefined == info.lastlinedefined and info.linedefined or info.linedefined .. "-" .. info.lastlinedefined
        MsgC(purple, v, dark, " --[[ ", info.short_src, ":", defined, " ]]")
    else
        MsgC(purple, v)
    end
end

local function MsgKey(indent, k)
    if (isstring(k) == false) then
        MsgC(indent, red, "[ ")
        MsgValue(k)
        MsgC(red, " ] = ")
    elseif (IsValidKeyName(k)) then
        MsgC(indent, white, k, red, " = ")
    else
        MsgC(indent, red, "[ ", yellow, "\"", k, yellow, "\"", red, " ] = ")
    end
end

---Print table with pretty formatting
---@param tbl table
---@param lvl number|nil
---@param already table|nil
function esclib:PrintTable(tbl, lvl, already)
    already = already or {[tbl] = true}
    lvl = lvl or 1
    
    local len = 0
    for _ in pairs(tbl) do
        len = len + 1
    end
    
    if (len == 0) then
        return MsgC(red, "{}")
    end
    
    local isSeq = len == #tbl
    local not_isSeq = not isSeq
    
    if (not_isSeq) then
        local new = {}
        local index = 0
        
        for k, v in pairs(tbl) do
            index = index + 1
            new[index] = {k = k, v = v}
        end
        
        table.sort(new, function(a, b)
            if (isnumber(a.k) and isnumber(b.k)) then
                return a.k < b.k
            end
            return tostring(a.k) < tostring(b.k)
        end)
        
        tbl = new
    end
    
    local iter = isSeq and ipairs or pairs
    local indent = string.rep("  ", lvl)
    local table_indent = string.rep("  ", lvl - 1)
    local i = 1
    
    MsgC(red, "{\n")
    
    for k, v in iter(tbl) do
        if (isSeq) then
            Msg(indent)
        else
            k, v = v.k, v.v
            MsgKey(indent, k)
        end
        
        if (istable(v) and IsColor(v) == false) then
            if already[v] then
                MsgC(purple, tostring(v))
            else
                already[v] = true
                esclib:PrintTable(v, lvl + 1, already)
            end
        else
            MsgValue(v)
        end
        
        if i == len then
            Msg("\n")
        else
            MsgC(red, ",\n")
        end
        
        i = i + 1
    end
    
    MsgC(table_indent, red, "}")
    
    if (lvl == 1) then Msg("\n") end
end

-------------------------
-- LOGGING FUNCTIONS --
-------------------------
local log_invitation_clr = Color(170, 170, 170)
local log_client_color = Color(255, 181, 20)
local log_server_color = Color(20, 188, 255)

---Debug print with file location
function esclib.print(...)
    local message = {...}
    if #message == 1 then
        message = message[1]
    end
    
    local info = debug.getinfo(2, "Sl")
    local source = info and info.source or ""
    local filename = source:match("@(.-)$") or source
    filename = string.TrimLeft(filename, "addons/")
    local line = info and info.currentline or -1
    
    local prefix = "[" .. (CLIENT and "CL" or "SV") .. "|DEBUG] "
    local location = string.format("[%s L%s]:\n> ", filename, line)
    
    local content = tostring(message)
    local msg_istable = type(message) == "table"
    if msg_istable then
        content = ""
    end
    
    MsgC(
        CLIENT and log_client_color or log_server_color,
        prefix,
        log_invitation_clr,
        location,
        CLIENT and log_client_color or log_server_color,
        content .. "\n"
    )
    
    if msg_istable then
        esclib:PrintTable(message)
    end
end

]=])
A("addons/gms_esclib/lua/","esclib/modules/default/sh_text.lua",[=[
-- esclib Text Module (Shared)

local esclib = esclib
local insert, byte, min = table.insert, string.byte, math.min
local gsub, ipairs = string.gsub, ipairs
local tonum = {[true] = 0, [false] = 1}

----------------------
-- TEXT FUNCTIONS --
----------------------
esclib.text = esclib.text or {}

---Capitalize first letter
---@param str string
---@return string
function esclib.text:Capitalize(str)
    return (str:gsub("^%l", string.upper))
end

---Format string with key replacements
---@param formatString string
---@param replacements table
---@return string
function esclib.text:KeyFormat(formatString, replacements)
    for key, value in pairs(replacements) do
        value = value:gsub("%%", "%%%%")
        formatString = formatString:gsub("{" .. key .. "}", value)
    end
    return formatString
end

---Split string by pattern and return matched/unmatched parts
---@param str string
---@param pattern string
---@return table
function esclib.text:MatchSplit(str, pattern)
    if not str then return end
    if not pattern then return end
    
    local startpos, endpos, text = string.find(str, pattern)
    if not startpos then return {{["value"] = str}} end
    
    local result = {}
    
    while (startpos ~= nil) do
        local clipped = string.sub(str, 1, startpos - 1)
        if clipped ~= "" then
            table.insert(result, {["value"] = clipped})
        end
        
        table.insert(result, {["matched"] = true, ["value"] = string.sub(str, startpos, endpos)})
        
        str = string.sub(str, endpos + 1)
        startpos, endpos, text = string.find(str, pattern)
    end
    
    if str ~= "" then
        table.insert(result, {["value"] = str})
    end
    
    return result
end

---Calculate Levenshtein distance between two strings
---@param str1 string
---@param str2 string
---@return number
function esclib.text.distance(str1, str2)
    local len1, len2 = #str1, #str2
    local char1, char2, distance = {}, {}, {}
    gsub(str1, ".", function(c) insert(char1, byte(c)) end)
    gsub(str2, ".", function(c) insert(char2, byte(c)) end)
    for i = 0, len1 do
        distance[i] = {[0] = i}
    end
    for i = 0, len2 do distance[0][i] = i end
    for i = 1, len1 do
        for j = 1, len2 do
            distance[i][j] = min(
                distance[i - 1][j] + 1,
                distance[i][j - 1] + 1,
                distance[i - 1][j - 1] + tonum[char1[i] == char2[j]]
            )
        end
    end
    return distance[len1][len2]
end

--------------------------
-- CLIENT-ONLY DRAWING --
--------------------------
if CLIENT then
    ---Create multiline text structure
    ---@param text string
    ---@param font string
    ---@param mWidth number|nil
    ---@param interval number|nil
    ---@return table
    function esclib.text:Multiline(text, font, mWidth, interval)
        mWidth = mWidth or esclib.scrw
        interval = interval or 2
        
        local result = {}
        result.lines = {}
        
        surface.SetFont(font)
        text = text:gsub("\n", " \\n ")
        local fontw = surface.GetTextSize(text)
        local fonth = draw.GetFontHeight(font)
        
        local buffer = {}
        
        local maxsize = 0
        for word in string.gmatch(text, "%S+") do
            local temp_text = (string.gsub((table.concat(buffer, " ") .. " " .. word), "\\n", "")):Trim()
            
            local w, h = surface.GetTextSize(temp_text)
            local newline = string.find(word, "\\n")
            if maxsize < w then maxsize = w end
            if (w > mWidth) or (newline) then
                table.insert(result.lines, table.concat(buffer, " "))
                buffer = {}
            end
            if not newline then
                table.insert(buffer, word)
            end
        end
        
        if #buffer > 0 then
            table.insert(result.lines, table.concat(buffer, " "))
        end
        
        local width = math.min(maxsize, mWidth)
        local height = (#result.lines * fonth) + (interval * #result.lines)
        
        result.font = font
        result.spacing = fonth + interval
        result.width = width
        result.height = height
        
        return result
    end

    ---Convert multiline structure to string
    ---@param multiline_data table
    ---@return string
    function esclib.text:MultilineToString(multiline_data)
        return table.concat(multiline_data.lines, "\n")
    end

    ---Draw multiline text
    ---@param multiline_data table
    ---@param x number
    ---@param y number
    ---@param color Color
    ---@param alignX number
    ---@param alignY number|nil
    function esclib.text:DrawMultiline(multiline_data, x, y, color, alignX, alignY)
        for i, line in ipairs(multiline_data.lines) do
            draw.SimpleText(line, multiline_data.font, x, y + (i - 1) * multiline_data.spacing, color, alignX, alignY)
        end
    end

    ---Draw multiline text with shadow
    ---@param multiline_data table
    ---@param x number
    ---@param y number
    ---@param color Color
    ---@param alignX number
    ---@param alignY number|nil
    ---@param offsetx number|nil
    function esclib.text:DrawMultilineShadow(multiline_data, x, y, color, alignX, alignY, offsetx)
        offsetx = offsetx or 1
        for i, line in ipairs(multiline_data.lines) do
            draw.SimpleText(line, multiline_data.font, x + offsetx, y + (i - 1) * multiline_data.spacing + offsetx, color_black, alignX, alignY)
            draw.SimpleText(line, multiline_data.font, x, y + (i - 1) * multiline_data.spacing, color, alignX, alignY)
        end
    end
end
]=])
A("addons/gms_esclib/lua/","esclib/modules/default/sh_utf8.lua",[=[
--THIS SECTION UNDER DEVELOPMENT IT MAY BE UNACCURATE

esclib.utf8 = esclib.utf8 or {}
eutf8 = esclib.utf8


local function strRelToAbsChar(str, pos)
	if not pos then return 0 end
	pos = pos < 0 and math.max(pos + #str + 1, 0) or pos
	return pos
end

local function getNextByte(str, i)
	local c = string.byte(str, i)
	if c and c > 0 and c <= 127 then
		return 1
	elseif c and c >= 194 and c <= 223 then
		return 2
	elseif c and c >= 224 and c <= 239 then
		return 3
	elseif c and c >= 240 and c <= 244 then
		return 4
	end
	return 1  -- default value if byte value is out of range or i > #str
end

local function getCharSize(str, i)
    local prefix = string.byte(str, i)
    if prefix <= 0x7F then
        return 1
    elseif prefix <= 0xDF then
        return 2
    elseif prefix <= 0xEF then
        return 3
    else
        return 4
    end
end

local function getChar(str, i, size)
    return string.sub(str, i, i + size - 1)
end

function eutf8:reverse(str)
    local chars = {}
    local i = 1
    while i <= #str do
        local size = getCharSize(str, i)
        chars[#chars + 1] = getChar(str, i, size)
        i = i + size
    end
    local buffer = {}
    for i = #chars, 1, -1 do
        buffer[#buffer + 1] = chars[i]
    end
    return table.concat(buffer)
end

function eutf8.getLastWord(str)
    local lastWord = str:match("[%S%p]+$")
    return lastWord
end

function eutf8.sub(s,i,j)
    i = i or 1
    j = j or -1
    if i<1 or j<1 then
       local n = utf8.len(s)
       if not n then return nil end
       if i<0 then i = n+1+i end
       if j<0 then j = n+1+j end
       if i<0 then i = 1 elseif i>n then i = n end
       if j<0 then j = 1 elseif j>n then j = n end
    end
    if j<i then return "" end
    i = utf8.offset(s,i)
    j = utf8.offset(s,j+1)
    if i and j then return s:sub(i,j-1)
       elseif i then return s:sub(i)
       else return ""
    end
end
]=])
A("addons/gms_esclib/lua/","esclib/modules/thirdparty/cl_masks.lua",[=[
--- Melon's Masks
--- https://github.com/melonstuff/melonsmasks/
--- Licensed under MIT

-- MIT License

-- Copyright (c) 2023 MelonStuff

-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:

-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.

-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.

-- Precache global functions to local variables for performance
local esclib = esclib
local get_var = function(...) return esclib.addon:GetVar(...) end
local bit_bor = bit.bor
local cam_End2D = cam.End2D
local cam_Start2D = cam.Start2D
local CreateMaterial = CreateMaterial
local GetRenderTargetEx = GetRenderTargetEx
local hook_Add = hook.Add
local IsValid = IsValid
local render_BlurRenderTarget = render.BlurRenderTarget
local render_Clear = render.Clear
local render_CopyTexture = render.CopyTexture
local render_OverrideBlend = render.OverrideBlend
local render_PopRenderTarget = render.PopRenderTarget
local render_PushRenderTarget = render.PushRenderTarget
local render_UpdateScreenEffectTexture = render.UpdateScreenEffectTexture
local ScrH = ScrH
local ScrW = ScrW
local surface_SetDrawColor = surface.SetDrawColor
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local timer_Simple = timer.Simple
local ispanel = ispanel
local FrameNumber = FrameNumber
local _rt_FullFrameFB = _rt_FullFrameFB
local math_floor = math.floor
local CurTime = CurTime
local RealFrameTime = RealFrameTime
local math_max = math.max
local math_clamp = math.Clamp

----
---@module
---@name masks
---@realm CLIENT
----
---- An alternative to stencils that samples a texture
---- For reference:
----  The destination is what is being masked, so a multi stage gradient or some other complex stuff
----  The source is the text, or the thing with alpha
----
-- Re-use existing table to keep references valid across LuaRefresh
esclib.masks = esclib.masks or {}
local masks = esclib.masks

masks.source = {}
masks.dest   = {}
masks.blur   = {}
masks.last_time = 0

-- downscale factor for blur (0.25 => 1/4 size). Change if needed
masks.blur_scale = 0.25
masks.blur_every_n_frame = 2

local blur_mat = Material("pp/blurscreen")
blur_mat:SetFloat("$blur", 0)   -- constant value
blur_mat:Recompute()

local last_screen_effect_frame = -1 -- frame cache

local function UpdateScreenEffectTextureOnce()
    local frame = FrameNumber()
    if last_screen_effect_frame == frame then return end -- already updated this frame
    render_UpdateScreenEffectTexture()
    last_screen_effect_frame = frame
end

----
---@name masks.RecreateMaterials
----
---- Creates or recreates materials when screen size changes.
---- The engine caches GetRenderTargetEx calls, so we don't need to do it manually.
----
function masks.RecreateMaterials()
    local w, h = ScrW(), ScrH()
    local uid = w .. "_" .. h

    local source_rt = GetRenderTargetEx("EsclibMasks_Source"..uid, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, bit_bor(1, 256), 0, IMAGE_FORMAT_BGRA8888)
    local dest_rt   = GetRenderTargetEx("EsclibMasks_Destination"..uid, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, bit_bor(1, 256), 0, IMAGE_FORMAT_BGRA8888)

    -- blur render target (downscaled)
    local scale = masks.blur_scale or 1
    local bw = math_floor(w * scale + 0.5)
    local bh = math_floor(h * scale + 0.5)
    bw = math_max(bw, 1)
    bh = math_max(bh, 1)
    local blur_uid = uid .. "_" .. bw .. "x" .. bh
    local blur_rt   = GetRenderTargetEx("EsclibMasks_Blur"..blur_uid, bw, bh, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 256, 0, IMAGE_FORMAT_BGRA8888)

    masks.source = {
        rt = source_rt,
        mat = CreateMaterial("EsclibMasks_Source_Mat"..uid, "UnlitGeneric", {
            ["$basetexture"] = source_rt:GetName(),
            ["$translucent"] = "1",
            ["$vertexalpha"] = "1",
            ["$vertexcolor"] = "1",
        })
    }

    masks.dest = {
        rt = dest_rt,
        mat = CreateMaterial("EsclibMasks_Destination_Mat"..uid, "UnlitGeneric", {
            ["$basetexture"] = dest_rt:GetName(),
            ["$translucent"] = "1",
            ["$vertexalpha"] = "1",
            ["$vertexcolor"] = "1",
        })
    }

    masks.blur = {
        rt = blur_rt,
        mat = CreateMaterial("EsclibMasks_Blur_Mat"..blur_uid, "UnlitGeneric", {
            ["$basetexture"] = blur_rt:GetName(),
            ["$translucent"] = "1",
        })
    }
end

-- Create initial materials
masks.RecreateMaterials()

-- Initialize blur update timer
masks.last_time = 0

----
---@enumeration
---@name masks.KIND
----
---@enum (CUT)   Cuts the source out of the destination
---@enum (STAMP) Cuts the destination out of the source
----
---- Determines the type of mask were rendering
----
masks.KIND_CUT   = {BLEND_ZERO, BLEND_SRC_ALPHA, BLENDFUNC_ADD}
masks.KIND_STAMP = {BLEND_ZERO, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD}

-- Internal helper to apply the blend operation
local function ApplyBlend(kind)
    render_OverrideBlend(true, kind[1], kind[2], kind[3])
    surface_SetDrawColor(255, 255, 255)
    surface_SetMaterial(masks.source.mat)
    surface_DrawTexturedRect(0, 0, esclib.scrw, esclib.scrh)
    render_OverrideBlend(false)
end

----
---@name masks.Start
----
----
---- Starts the mask destination render
---- Whats between this and the `masks.Source` call is the destination
---- See the module declaration for an explaination
----
function masks.Start()
    render_PushRenderTarget(masks.dest.rt)
    render_Clear(0, 0, 0, 0, true, true)
    cam_Start2D()
end

----
---@name masks.Source
----
---- Stops the destination render
---- Whats between this and the `masks.End` call is the source
---- See the module declaration for an explaination
----
function masks.Source()
    cam_End2D()
    render_PopRenderTarget()

    render_PushRenderTarget(masks.source.rt)
    render_Clear(0, 0, 0, 0, true, true)
    cam_Start2D()
end

----
---@name masks.And
----
---@arg (kind: masks.KIND_) The kind of mask this is, remember this is not a number enum
----
---- Renders the given kind of mask and continues the mask render
---- This can be used to layer masks
---- This must be called post [masks.Source]
---- You still need to call End
----
function masks.And(kind)
    cam_End2D()
    render_PopRenderTarget()

    render_PushRenderTarget(masks.dest.rt)
    cam_Start2D()
        ApplyBlend(kind)
    masks.Source()
end

----
---@name masks.End
----
---@arg (kind: masks.KIND_) The kind of mask this is, remember this is not a number enum
---@arg (x:         number) The x coordinate to render the rectangle at, defaults to 0
---@arg (y:         number) The y coordinate to render the rectangle at, defaults to 0
---@arg (w:         number) The width of the rectangle to render
---@arg (h:         number) The height of the rectangle to render
----
---- Stops the source render and renders everything finally
---- See the module declaration for an explaination
----
function masks.End(kind, x, y, w, h)
    kind = kind or masks.KIND_CUT

    cam_End2D()
    render_PopRenderTarget()

    render_PushRenderTarget(masks.dest.rt)
    cam_Start2D()
        ApplyBlend(kind)
    cam_End2D()
    render_PopRenderTarget()

    surface_SetDrawColor(255, 255, 255)
    surface_SetMaterial(masks.dest.mat)
    surface_DrawTexturedRect(x or 0, y or 0, w or esclib.scrw, h or esclib.scrh)
end

----
---@name masks.EndToTexture
----
---@arg (tex:     ITexture)
---@arg (kind: masks.KIND_) The kind of mask this is, remember this is not a number enum
----
---- Stops the source render and renders everything to the given ITexture
----
function masks.EndToTexture(texture, kind)
    kind = kind or masks.KIND_CUT

    cam_End2D()
    render_PopRenderTarget()

    render_PushRenderTarget(masks.dest.rt)
    cam_Start2D()
        ApplyBlend(kind)
    cam_End2D()
    render_PopRenderTarget()

    if IsValid(texture) then
        render_CopyTexture(masks.dest.rt, texture)
    end
end

----
---@name masks.UpdateBlur
---@arg (passes: number) The number of blur passes
---@arg (amount: number) The amount of blur for both X and Y axes
----
---- Captures the screen and blurs it, storing it for use with masks.DrawBlur.
---- Should be called in a hook like HUDPaintBackground.
----
function masks.UpdateBlur(passes, amount)
    -- if (not masks.blur) or (not IsValid(masks.blur.rt)) then return end

    passes = passes or 1
    amount = amount or 3

    UpdateScreenEffectTextureOnce()

    render_PushRenderTarget(masks.blur.rt)
    render_Clear(0, 0, 0, 0, true, true)
    cam_Start2D()
        surface_SetDrawColor(255,255,255,255)
        surface_SetMaterial(blur_mat)
        surface_DrawTexturedRect(0,0,masks.blur.rt:Width(), masks.blur.rt:Height())
    cam_End2D()

    if passes > 0 then
        render_BlurRenderTarget(masks.blur.rt, amount, amount, passes)
    end

    render_PopRenderTarget()
    -- render.SetViewPort(0, 0, esclib.scrw, esclib.scrh)
end

----
---@name masks.DrawBlur
---@arg (x: number | Panel) The x coordinate to base the blur on, or a panel
---@arg (y: number) The y coordinate to base the blur on
---@arg (content_blur_passes: number) Optional number of blur passes to apply to the content on top of the blurred background. Defaults to 0.
---@arg (content_blur_amount: number) Optional amount of blur for the content. Defaults to 3.
----
---- Draws a blurred rectangle based on a panel's position using the pre-captured screen blur.
---- This must be called inside a masks.Start() / masks.End() block.
----
function masks.DrawBlur(x, y)
    if not get_var("drawblur") then return end

    if ispanel(x) and IsValid(x) then
        x, y = x:LocalToScreen(0,0)
    end

    x = (type(x) == "number" and x) or 0
    y = (type(y) == "number" and y) or 0

    masks.last_time = CurTime() + 1 --update blur if UpdateBlur used recently

    -- Draw the pre-blurred screen content into the current render target.
    -- The offset (-x, -y) makes it so the blur aligns with the screen behind the panel.
    surface_SetDrawColor(255, 255, 255, 255)
    surface_SetMaterial(masks.blur.mat)
    surface_DrawTexturedRect(-x, -y, esclib.scrw, esclib.scrh)
end


----
---@name masks.DrawBlur_OLD
---@arg (pnl: Panel) The panel to base the blur on
---@arg (passes: number) The number of blur passes
---@arg (amount: number) The amount of blur for both X and Y axes
----
---- Draws a blurred rectangle based on a panel's position using the more efficient render.BlurRenderTarget.
---- This function temporarily switches render targets to capture the screen content for blurring.
----
-- function masks.DrawBlur_OLD(passes, amount, x, y)
--     if ispanel(x) and IsValid(x) then
--         x, y = x:LocalToScreen(0,0)
--     end

--     passes = passes or 1
--     amount = amount or 3

--     -- Preserve current content by copying it to source render target.
--     render_CopyTexture(masks.dest.rt, masks.source.rt)

--     -- We are on a render target. Pop it to get to the backbuffer.
--     cam_End2D()
--     render_PopRenderTarget()

--     -- Now we are on the backbuffer, capture it
--     UpdateScreenEffectTextureOnce()

--     -- Restore the render target
--     render_PushRenderTarget(masks.dest.rt)
--     cam_Start2D()

--     -- First, draw the captured screen content to our render target with the correct offset.
--     -- We use the blur material but set the blur amount to 0, so it just acts as a texture renderer.
--     surface_SetDrawColor(255, 255, 255, 255)
--     surface_SetMaterial(blur_mat)
--     surface_DrawTexturedRect(-x, -y, esclib.scrw, esclib.scrh)

--     -- Draw preserved content
--     surface_SetDrawColor(255, 255, 255, 255)
--     surface_SetMaterial(masks.source.mat)
--     surface_DrawTexturedRect(0, 0, esclib.scrw, esclib.scrh)

--     --Draw blur
--     if passes > 0 then
--         render_BlurRenderTarget(masks.dest.rt, amount, amount, passes)
--     end
-- end

--Blur without screen capture
function masks.DrawBlurContent(passes, amount)
    render_BlurRenderTarget(masks.dest.rt, amount, amount, passes)
end

-- Hook to recreate materials when screen size changes
hook_Add("OnScreenSizeChanged", "ESCMasks_UpdateMaterials", function()
    timer_Simple(0.1, function()
        masks.RecreateMaterials()
    end)
end)

--Greater FPS = less blur update calls = greater fps on high end devices
--This is because at high fps it's less noticeable that blur is lagging behind.
local function GetAdaptiveBlurFrame()
    local fps = 1 / RealFrameTime()
    local blur_every_n_frame = math_clamp(math_floor(fps / 60), 1, 6)
    return blur_every_n_frame
end

-- Update blur hook
hook_Add("HUDPaintBackground", "esclib.masks.update_blur", function()
    if not get_var("drawblur") then return end
    if masks.last_time < CurTime() then return end --update blur only if UpdateBlur used recently

    --update blur every N frames
    -- if FrameNumber() % GetAdaptiveBlurFrame() ~= 0 then return end

    masks.UpdateBlur(2, 3)
end)]=])
A("addons/gms_esclib/lua/","esclib/modules/thirdparty/sh_isql.lua",[=[
--[[
Original module https://github.com/Be1zebub/Small-GLua-Things/blob/master/isql.lua

MIT LICENSE
    Copyright (c) 2022 incredible-gmod.ru
    Permission is hereby granted, free of charge, to any person obtaining a
    copy of this software and associated documentation files (the
    "Software"), to deal in the Software without restriction, including
    without limitation the rights to use, copy, modify, merge, publish,
    distribute, sublicense, and/or sell copies of the Software, and to
    permit persons to whom the Software is furnished to do so, subject to
    the following conditions:
    The above copyright notice and this permission notice shall be included
    in all copies or substantial portions of the Software.
    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
    OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
    MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
    IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
    CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
    TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
    SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]]

--Example:
--[[
local db = esclib.isql("sqlite")
db:Query("CREATE TABLE IF NOT EXISTS `purchases` (`sid64` TEXT, `id` INTEGER);")
function PLAYER:FetchPurchases()
    return db:Query("SELECT `id` FROM `purchases` WHERE `sid64` = ?;", {self:SteamID64()})
end

--Mysqloo
local db = isql("mysqloo", {
			host = "1.1.1.1",
			port = 3306,
			user = "johndoe",
			pass = "qwerty123",
			db   = "foobar"
		})

		db:Query("CREATE TABLE IF NOT EXISTS `purchases` (`sid64` TEXT, `id` INTEGER);")

		function PLAYER:FetchPurchases()
			return db:Query("SELECT `id` FROM `purchases` WHERE `sid64` = ?;", {self:SteamID64()})
		end
]]

esclib.isql = {
    _NOTE = "A async sql wrapper",
    drivers = {
        sqlite = {
            query = function(_, query, args)
                if args then
                    if isstring(args) then
                        args = {args}
                    end

                    local i = 0
                    query = query:gsub("%?", function()
                        i = i + 1
                        if isstring(args[i]) then
                            return sql.SQLStr(args[i])
                        else
                            return args[i]
                        end
                    end)
                end

                local data = sql.Query(query)

                if data ~= false then
                    return data, sql.Query("SELECT last_insert_rowid();")
                else
                    ErrorNoHaltWithStack(string.format("SQL Query Error!\nQuery: %s\nError: %s\n", query, sql.LastError()))
                end

                return data
            end,
            escape = function(_, str)
                return sql.SQLStr(str)
            end
        },
        mysqloo = {
            require = "mysqloo",
            global = "mysqloo",
            escape = function(self, str)
                return self.db:escape(str)
            end,
            _arg2setter = setmetatable({string = "setString", number = "setNumber", boolean = "setBoolean"}, {
                __index = function() return "setNull" end
            }),
            query = function(self, query, args)
                local co = coroutine.running()
    
                local smt = self.db[args and "prepare" or "query"](self.db, query)
    
                smt.onSuccess = co and function(this, data)
                    coroutine.resume(co, data, this:lastInsert())
                end or nil
    
                function smt:onError(reason)
                    ErrorNoHaltWithStack(string.format("sql Query Error!\nQuery: %s\n%s\n", query, reason))
                    if co then coroutine.resume(co, false, reason) end
                end
    
                if args then
                    for i, arg in ipairs(args) do
                        smt[
                            self.driver._arg2setter[type(arg)]
                        ](smt, i, arg)
                    end
                end
    
                smt:start()
    
                if co then
                    return coroutine.yield()
                end
            end,
            connect = function(self, credentials, _retry)
                _retry = _retry or 3
                self.db = self.module.connect(credentials.host, credentials.user, credentials.pass, credentials.db, credentials.port)
    
                self.db.onConnected = function(db)
                    local success, reason = db:setCharacterSet("utf8mb4")
    
                    if success then
                        self:Query(string.format("ALTER DATABASE `%s` CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci", credentials.db))
                    else
                        ErrorNoHaltWithStack("Failed to set sql encoding!\n")
                        ErrorNoHaltWithStack(reason .."\n")
                    end
    
                    self.ready = true
                    if self.OnConnected then
                        coroutine.wrap(self.OnConnected)(self)
                    end
    
                    for _, co in ipairs(self.queue) do
                        if coroutine.status(co) == "suspended" then
                            coroutine.resume(co)
                        end
                    end
    
                    self.queue = {}
                end
    
                self.db.onConnectionFailed = function(_, reason)
                    ErrorNoHaltWithStack("Sql connection failed!\n".. reason .."\n")
    
                    if _retry > 0 then self.driver.connect(self, credentials, _retry - 1) end
    
                    if self.OnConnectionFailed then
                        coroutine.wrap(self.OnConnectionFailed)(self, reason)
                    end
                end
    
                self.db:connect()
    
                timer.Create(("isql.keepalive/%s/%s:%s-%s-%s"):format(util.CRC(debug.traceback()), credentials.host, credentials.port, credentials.user, credentials.db), 60, 0, function()
                    self.db:ping()
                end)
            end
        },
        tmysql4 = {
            require = "tmysql4",
            global = "tmysql",
            escape = function(self, str)
                return self.db:Escape(str)
            end,
            query = function(self, query, args)
                local co = coroutine.running()
    
                if args then
                    local smt = self.db:Prepare(query)
                    if co then
                        table.insert(args, function(data)
                            if data.status then
                                coroutine.resume(co, data.data, data.lastid)
                            else
                                coroutine.resume(co, false, data.error)
                            end
                        end)
                    end
                    smt:Run(unpack(args))
                else
                    self.db:Query(query, co and function(data)
                        if data.status then
                            coroutine.resume(co, data.data, data.lastid)
                        else
                            coroutine.resume(co, false, data.error)
                        end
                    end or nil)
                end
    
                if co then
                    return coroutine.yield()
                end
            end,
            connect = function(self, credentials, _retry)
                _retry = _retry or 3
                local db, reason = self.module.initialize(credentials.host, credentials.user, credentials.pass, credentials.db, credentials.port)
                self.db = db
    
                if db then
                    self:Query("SELECT 1;")
    
                    self.ready = true
                    if self.OnConnected then
                        coroutine.wrap(self.OnConnected)(self)
                    end
    
                    for _, co in ipairs(self.queue) do
                        if coroutine.status(co) == "suspended" then
                            coroutine.resume(co)
                        end
                    end
    
                    self.queue = {}
                else
                    ErrorNoHaltWithStack("Sql connection failed!\n".. reason .."\n")
    
                    if _retry > 0 then self.driver.connect(self, credentials, _retry - 1) end
    
                    if self.OnConnectionFailed then
                        coroutine.wrap(self.OnConnectionFailed)(self, reason)
                    end
                end
    
                timer.Create(("isql.keepalive/%s/%s:%s-%s-%s"):format(util.CRC(debug.traceback()), credentials.host, credentials.port, credentials.user, credentials.db), 60, 0, function()
                    self:Query("SELECT 1;")
                end)
            end
        }
    }
}

local META = {}
META.__index = META

function META:Query(query, args)
    assert(self.driver, "Cant perform sql query! You should call esclib.isql:New(driver, credentials) 1st!")

    if self.ready == false and coroutine.running() then
        table.insert(self.queue, coroutine.running())
        coroutine.yield()
    end

    return self.driver.query(self, query, args)
end

function META:Escape(str)
    return self.driver.escape(self, str)
end

function esclib.isql:New(driver, credentials, OnConnected, OnConnectionFailed)
    assert(driver and self.drivers[driver], "Invalid sql driver!")

    local instance = setmetatable({
        driver = self.drivers[driver],
        OnConnected = OnConnected,
        OnConnectionFailed = OnConnectionFailed,
        queue = {}
    }, META)

    if instance.driver.require then
        assert(util.IsBinaryModuleInstalled(instance.driver.require), instance.driver.require .." sql module isnt installed!")
        instance.module = require(instance.driver.require) or _G[instance.driver.global]
    end

    if instance.driver.connect then
        instance.ready = false
        instance.driver.connect(instance, credentials)
    else
        instance.ready = true
        if self.OnConnected then
            coroutine.wrap(self.OnConnected)(self)
        end
    end

    return instance
end

setmetatable(esclib.isql, {
    __call = function(self, driver, credentials, OnConnected, OnConnectionFailed)
        return self:New(driver, credentials, OnConnected, OnConnectionFailed)
    end
})]=])
A("addons/gms_esclib/lua/","esclib/modules/thirdparty/sh_message_pack.lua",[=[
--[[
lua-MessagePack License
--------------------------

lua-MessagePack is licensed under the terms of the MIT/X11 license reproduced below.

===============================================================================

Copyright (C) 2012-2019 Francois Perrad.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.

===============================================================================

(end of COPYRIGHT)
]]--


--
-- lua-MessagePack : <https://fperrad.frama.io/lua-MessagePack/>
--
local SIZEOF_NUMBER = string.pack and #string.pack('n', 0.0) or 8
local maxinteger
local mininteger
local assert = assert
local error = error
local pairs = pairs
local pcall = pcall
local setmetatable = setmetatable
local tostring = tostring
local char = string.char
local format = string.format
local floor = math.floor
local tointeger = floor
local frexp = math.frexp
local ldexp = math.ldexp
local huge = math.huge
local tconcat = table.concat
local type = type
local isnumber = isnumber
local _ENV = nil
local m = {}

--[[ debug only
local function hexadump (s)
	return (s:gsub('.', function (c) return format('%02X ', c:byte()) end))
end
m.hexadump = hexadump
--]]
local function argerror(caller, narg, extramsg)
	error("bad argument #" .. tostring(narg) .. " to " .. caller .. " (" .. extramsg .. ")")
end

local function typeerror(caller, narg, arg, tname)
	argerror(caller, narg, tname .. " expected, got " .. type(arg))
end

local function checktype(caller, narg, arg, tname)
	if type(arg) ~= tname then
		typeerror(caller, narg, arg, tname)
	end
end

local packers = setmetatable({}, {
	__index = function(t, k)
		if k == 1 then return end -- allows ipairs
		error("pack '" .. k .. "' is unimplemented")
	end
})

m.packers = packers

packers["nil"] = function(buffer)
	buffer[#buffer + 1] = char(0xC0) -- nil
end

packers["boolean"] = function(buffer, bool)
	if bool then
		buffer[#buffer + 1] = char(0xC3) -- true
	else
		buffer[#buffer + 1] = char(0xC2) -- false
	end
end

packers["string_compat"] = function(buffer, str)
	local n = #str

	if n <= 0x1F then
		buffer[#buffer + 1] = char(0xA0 + n) -- fixstr
	elseif n <= 0xFFFF then
		buffer[#buffer + 1] = char(0xDA, floor(n / 0x100), n % 0x100) -- str16
	elseif n <= 4294967295.0 then
		buffer[#buffer + 1] = char(0xDB, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- str32
	else
		error"overflow in pack 'string_compat'"
	end

	buffer[#buffer + 1] = str
end

packers["_string"] = function(buffer, str)
	local n = #str

	if n <= 0x1F then
		buffer[#buffer + 1] = char(0xA0 + n) -- fixstr
	elseif n <= 0xFF then
		buffer[#buffer + 1] = char(0xD9, n) -- str8
	elseif n <= 0xFFFF then
		buffer[#buffer + 1] = char(0xDA, floor(n / 0x100), n % 0x100) -- str16
	elseif n <= 4294967295.0 then
		buffer[#buffer + 1] = char(0xDB, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- str32
	else
		error("overflow in pack 'string'")
	end

	buffer[#buffer + 1] = str
end

packers["binary"] = function(buffer, str)
	local n = #str

	if n <= 0xFF then
		buffer[#buffer + 1] = char(0xC4, n) -- bin8
	elseif n <= 0xFFFF then
		buffer[#buffer + 1] = char(0xC5, floor(n / 0x100), n % 0x100) -- bin16
	elseif n <= 4294967295.0 then
		buffer[#buffer + 1] = char(0xC6, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- bin32
	else
		error("overflow in pack 'binary'")
	end

	buffer[#buffer + 1] = str
end

local set_string = function(str)
	if str == "string_compat" then
		packers["string"] = packers["string_compat"]
	elseif str == "string" then
		packers["string"] = packers["_string"]
	elseif str == "binary" then
		packers["string"] = packers["binary"]
	else
		argerror("set_string", 1, "invalid option '" .. str .. "'")
	end
end

m.set_string = set_string

packers["map"] = function(buffer, tbl, n)
	if n <= 0x0F then
		buffer[#buffer + 1] = char(0x80 + n) -- fixmap
	elseif n <= 0xFFFF then
		buffer[#buffer + 1] = char(0xDE, floor(n / 0x100), n % 0x100) -- map16
	elseif n <= 4294967295.0 then
		buffer[#buffer + 1] = char(0xDF, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- map32
	else
		error("overflow in pack 'map'")
	end

	for k, v in pairs(tbl) do
		packers[type(k)](buffer, k)
		packers[type(v)](buffer, v)
	end
end

packers["array"] = function(buffer, tbl, n)
	if n <= 0x0F then
		buffer[#buffer + 1] = char(0x90 + n) -- fixarray
	elseif n <= 0xFFFF then
		buffer[#buffer + 1] = char(0xDC, floor(n / 0x100), n % 0x100) -- array16
	elseif n <= 4294967295.0 then
		buffer[#buffer + 1] = char(0xDD, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- array32
	else
		error("overflow in pack 'array'")
	end

	for i = 1, n do
		local v = tbl[i]
		packers[type(v)](buffer, v)
	end
end

local set_array = function(array)
	if array == "without_hole" then
		packers["_table"] = function(buffer, tbl)
			local is_map, n, max = false, 0, 0

			for k in pairs(tbl) do
				if isnumber(k) and k > 0 then
					if k > max then
						max = k
					end
				else
					is_map = true
				end

				n = n + 1
			end

			-- there are holes
			if max ~= n then
				is_map = true
			end

			if is_map then
				packers["map"](buffer, tbl, n)
			else
				packers["array"](buffer, tbl, n)
			end
		end
	elseif array == "with_hole" then
		packers["_table"] = function(buffer, tbl)
			local is_map, n, max = false, 0, 0

			for k in pairs(tbl) do
				if isnumber(k) and k > 0 then
					if k > max then
						max = k
					end
				else
					is_map = true
				end

				n = n + 1
			end

			if is_map then
				packers["map"](buffer, tbl, n)
			else
				packers["array"](buffer, tbl, max)
			end
		end
	elseif array == "always_as_map" then
		packers["_table"] = function(buffer, tbl)
			local n = 0

			for k in pairs(tbl) do
				n = n + 1
			end

			packers["map"](buffer, tbl, n)
		end
	else
		argerror("set_array", 1, "invalid option '" .. array .. "'")
	end
end

m.set_array = set_array

packers["table"] = function(buffer, tbl)
	packers["_table"](buffer, tbl)
end

packers["unsigned"] = function(buffer, n)
	if n >= 0 then
		if n <= 0x7F then
			buffer[#buffer + 1] = char(n) -- fixnum_pos
		elseif n <= 0xFF then
			buffer[#buffer + 1] = char(0xCC, n) -- uint8
		elseif n <= 0xFFFF then
			buffer[#buffer + 1] = char(0xCD, floor(n / 0x100), n % 0x100) -- uint16
		elseif n <= 4294967295.0 then
			buffer[#buffer + 1] = char(0xCE, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- uint32
		else
			buffer[#buffer + 1] = char(0xCF, 0, floor(n / 0x1000000000000) % 0x100, floor(n / 0x10000000000) % 0x100, floor(n / 0x100000000) % 0x100, floor(n / 0x1000000) % 0x100, floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- uint64 -- only 53 bits from double
		end
	else
		if n >= -0x20 then
			buffer[#buffer + 1] = char(0x100 + n) -- fixnum_neg
		elseif n >= -0x80 then
			buffer[#buffer + 1] = char(0xD0, 0x100 + n) -- int8
		elseif n >= -0x8000 then
			n = 0x10000 + n
			buffer[#buffer + 1] = char(0xD1, floor(n / 0x100), n % 0x100) -- int16
		elseif n >= -0x80000000 then
			n = 4294967296.0 + n
			buffer[#buffer + 1] = char(0xD2, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- int32
		else
			buffer[#buffer + 1] = char(0xD3, 0xFF, floor(n / 0x1000000000000) % 0x100, floor(n / 0x10000000000) % 0x100, floor(n / 0x100000000) % 0x100, floor(n / 0x1000000) % 0x100, floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- int64 -- only 53 bits from double
		end
	end
end

packers["signed"] = function(buffer, n)
	if n >= 0 then
		if n <= 0x7F then
			buffer[#buffer + 1] = char(n) -- fixnum_pos
		elseif n <= 0x7FFF then
			buffer[#buffer + 1] = char(0xD1, floor(n / 0x100), n % 0x100) -- int16
		elseif n <= 0x7FFFFFFF then
			buffer[#buffer + 1] = char(0xD2, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- int32
		else
			buffer[#buffer + 1] = char(0xD3, 0, floor(n / 0x1000000000000) % 0x100, floor(n / 0x10000000000) % 0x100, floor(n / 0x100000000) % 0x100, floor(n / 0x1000000) % 0x100, floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- int64 -- only 53 bits from double
		end
	else
		if n >= -0x20 then
			buffer[#buffer + 1] = char(0xE0 + 0x20 + n) -- fixnum_neg
		elseif n >= -0x80 then
			buffer[#buffer + 1] = char(0xD0, 0x100 + n) -- int8
		elseif n >= -0x8000 then
			n = 0x10000 + n
			buffer[#buffer + 1] = char(0xD1, floor(n / 0x100), n % 0x100) -- int16
		elseif n >= -0x80000000 then
			n = 4294967296.0 + n
			buffer[#buffer + 1] = char(0xD2, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- int32
		else
			buffer[#buffer + 1] = char(0xD3, 0xFF, floor(n / 0x1000000000000) % 0x100, floor(n / 0x10000000000) % 0x100, floor(n / 0x100000000) % 0x100, floor(n / 0x1000000) % 0x100, floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100) -- int64 -- only 53 bits from double
		end
	end
end

local set_integer = function(integer)
	if integer == "unsigned" then
		packers["integer"] = packers["unsigned"]
	elseif integer == "signed" then
		packers["integer"] = packers["signed"]
	else
		argerror("set_integer", 1, "invalid option '" .. integer .. "'")
	end
end

m.set_integer = set_integer

packers["float"] = function(buffer, n)
	local sign = 0

	if n < 0.0 then
		sign = 0x80
		n = -n
	end

	local mant, expo = frexp(n)

	if mant ~= mant then
		buffer[#buffer + 1] = char(0xCA, 0xFF, 0x88, 0x00, 0x00) -- nan
	elseif mant == huge or expo > 0x80 then
		if sign == 0 then
			buffer[#buffer + 1] = char(0xCA, 0x7F, 0x80, 0x00, 0x00) -- inf
		else
			buffer[#buffer + 1] = char(0xCA, 0xFF, 0x80, 0x00, 0x00) -- -inf
		end
	elseif (mant == 0.0 and expo == 0) or expo < -0x7E then
		buffer[#buffer + 1] = char(0xCA, sign, 0x00, 0x00, 0x00) -- zero
	else
		expo = expo + 0x7E
		mant = floor((mant * 2.0 - 1.0) * ldexp(0.5, 24))
		buffer[#buffer + 1] = char(0xCA, sign + floor(expo / 0x2), (expo % 0x2) * 0x80 + floor(mant / 0x10000), floor(mant / 0x100) % 0x100, mant % 0x100)
	end
end

packers["double"] = function(buffer, n)
	local sign = 0

	if n < 0.0 then
		sign = 0x80
		n = -n
	end

	local mant, expo = frexp(n)

	if mant ~= mant then
		buffer[#buffer + 1] = char(0xCB, 0xFF, 0xF8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00) -- nan
	elseif mant == huge or expo > 0x400 then
		if sign == 0 then
			buffer[#buffer + 1] = char(0xCB, 0x7F, 0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00) -- inf
		else
			buffer[#buffer + 1] = char(0xCB, 0xFF, 0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00) -- -inf
		end
	elseif (mant == 0.0 and expo == 0) or expo < -0x3FE then
		buffer[#buffer + 1] = char(0xCB, sign, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00) -- zero
	else
		expo = expo + 0x3FE
		mant = floor((mant * 2.0 - 1.0) * ldexp(0.5, 53))
		buffer[#buffer + 1] = char(0xCB, sign + floor(expo / 0x10), (expo % 0x10) * 0x10 + floor(mant / 0x1000000000000), floor(mant / 0x10000000000) % 0x100, floor(mant / 0x100000000) % 0x100, floor(mant / 0x1000000) % 0x100, floor(mant / 0x10000) % 0x100, floor(mant / 0x100) % 0x100, mant % 0x100)
	end
end

local set_number = function(number)
	if number == "float" then
		packers["number"] = function(buffer, n)
			if floor(n) == n and n < maxinteger and n > mininteger then
				packers["integer"](buffer, n)
			else
				packers["float"](buffer, n)
			end
		end
	elseif number == "double" then
		packers["number"] = function(buffer, n)
			if floor(n) == n and n < maxinteger and n > mininteger then
				packers["integer"](buffer, n)
			else
				packers["double"](buffer, n)
			end
		end
	else
		argerror("set_number", 1, "invalid option '" .. number .. "'")
	end
end

m.set_number = set_number

for k = 0, 4 do
	local n = tointeger(2 ^ k)
	local fixext = 0xD4 + k

	packers["fixext" .. tostring(n)] = function(buffer, tag, data)
		assert(#data == n, "bad length for fixext" .. tostring(n))
		buffer[#buffer + 1] = char(fixext, tag < 0 and tag + 0x100 or tag)
		buffer[#buffer + 1] = data
	end
end

packers["ext"] = function(buffer, tag, data)
	local n = #data

	if n <= 0xFF then
		buffer[#buffer + 1] = char(0xC7, n, tag < 0 and tag + 0x100 or tag) -- ext8
	elseif n <= 0xFFFF then
		buffer[#buffer + 1] = char(0xC8, floor(n / 0x100), n % 0x100, tag < 0 and tag + 0x100 or tag) -- ext16
	elseif n <= 4294967295.0 then
		buffer[#buffer + 1] = char(0xC9, floor(n / 0x1000000), floor(n / 0x10000) % 0x100, floor(n / 0x100) % 0x100, n % 0x100, tag < 0 and tag + 0x100 or tag) -- ext&32
	else
		error("overflow in pack 'ext'")
	end

	buffer[#buffer + 1] = data
end

function m.pack(data)
	local buffer = {}
	packers[type(data)](buffer, data)

	return tconcat(buffer)
end

local unpackers -- forward declaration

local function unpack_cursor(c)
	local s, i, j = c.s, c.i, c.j

	if i > j then
		c:underflow(i)
		s, i, j = c.s, c.i, c.j
	end

	local val = s:byte(i)
	c.i = i + 1

	return unpackers[val](c, val)
end

m.unpack_cursor = unpack_cursor

local function unpack_str(c, n)
	local s, i, j = c.s, c.i, c.j
	local e = i + n - 1

	if e > j or n < 0 then
		c:underflow(e)
		s, i, j = c.s, c.i, c.j
		e = i + n - 1
	end

	c.i = i + n

	return s:sub(i, e)
end

local function unpack_array(c, n)
	local t = {}

	for i = 1, n do
		t[i] = unpack_cursor(c)
	end

	return t
end

local function unpack_map(c, n)
	local t = {}

	for i = 1, n do
		local k = unpack_cursor(c)
		local val = unpack_cursor(c)

		if k == nil or k ~= k then
			k = m.sentinel
		end

		if k ~= nil then
			t[k] = val
		end
	end

	return t
end

local function unpack_float(c)
	local s, i, j = c.s, c.i, c.j

	if i + 3 > j then
		c:underflow(i + 3)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2, b3, b4 = s:byte(i, i + 3)
	local sign = b1 > 0x7F
	local expo = (b1 % 0x80) * 0x2 + floor(b2 / 0x80)
	local mant = ((b2 % 0x80) * 0x100 + b3) * 0x100 + b4

	if sign then
		sign = -1
	else
		sign = 1
	end

	local n

	if mant == 0 and expo == 0 then
		n = sign * 0.0
	elseif expo == 0xFF then
		if mant == 0 then
			n = sign * huge
		else
			n = 0.0 / 0.0
		end
	else
		n = sign * ldexp(1.0 + mant / 0x800000, expo - 0x7F)
	end

	c.i = i + 4

	return n
end

local function unpack_double(c)
	local s, i, j = c.s, c.i, c.j

	if i + 7 > j then
		c:underflow(i + 7)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2, b3, b4, b5, b6, b7, b8 = s:byte(i, i + 7)
	local sign = b1 > 0x7F
	local expo = (b1 % 0x80) * 0x10 + floor(b2 / 0x10)
	local mant = ((((((b2 % 0x10) * 0x100 + b3) * 0x100 + b4) * 0x100 + b5) * 0x100 + b6) * 0x100 + b7) * 0x100 + b8

	if sign then
		sign = -1
	else
		sign = 1
	end

	local n

	if mant == 0 and expo == 0 then
		n = sign * 0.0
	elseif expo == 0x7FF then
		if mant == 0 then
			n = sign * huge
		else
			n = 0.0 / 0.0
		end
	else
		n = sign * ldexp(1.0 + mant / 4503599627370496.0, expo - 0x3FF)
	end

	c.i = i + 8

	return n
end

local function unpack_uint8(c)
	local s, i, j = c.s, c.i, c.j

	if i > j then
		c:underflow(i)
		s, i, j = c.s, c.i, c.j
	end

	local b1 = s:byte(i)
	c.i = i + 1

	return b1
end

local function unpack_uint16(c)
	local s, i, j = c.s, c.i, c.j

	if i + 1 > j then
		c:underflow(i + 1)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2 = s:byte(i, i + 1)
	c.i = i + 2

	return b1 * 0x100 + b2
end

local function unpack_uint32(c)
	local s, i, j = c.s, c.i, c.j

	if i + 3 > j then
		c:underflow(i + 3)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2, b3, b4 = s:byte(i, i + 3)
	c.i = i + 4

	return ((b1 * 0x100 + b2) * 0x100 + b3) * 0x100 + b4
end

local function unpack_uint64(c)
	local s, i, j = c.s, c.i, c.j

	if i + 7 > j then
		c:underflow(i + 7)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2, b3, b4, b5, b6, b7, b8 = s:byte(i, i + 7)
	c.i = i + 8

	return ((((((b1 * 0x100 + b2) * 0x100 + b3) * 0x100 + b4) * 0x100 + b5) * 0x100 + b6) * 0x100 + b7) * 0x100 + b8
end

local function unpack_int8(c)
	local s, i, j = c.s, c.i, c.j

	if i > j then
		c:underflow(i)
		s, i, j = c.s, c.i, c.j
	end

	local b1 = s:byte(i)
	c.i = i + 1

	if b1 < 0x80 then
		return b1
	else
		return b1 - 0x100
	end
end

local function unpack_int16(c)
	local s, i, j = c.s, c.i, c.j

	if i + 1 > j then
		c:underflow(i + 1)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2 = s:byte(i, i + 1)
	c.i = i + 2

	if b1 < 0x80 then
		return b1 * 0x100 + b2
	else
		return ((b1 - 0xFF) * 0x100 + (b2 - 0xFF)) - 1
	end
end

local function unpack_int32(c)
	local s, i, j = c.s, c.i, c.j

	if i + 3 > j then
		c:underflow(i + 3)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2, b3, b4 = s:byte(i, i + 3)
	c.i = i + 4

	if b1 < 0x80 then
		return ((b1 * 0x100 + b2) * 0x100 + b3) * 0x100 + b4
	else
		return ((((b1 - 0xFF) * 0x100 + (b2 - 0xFF)) * 0x100 + (b3 - 0xFF)) * 0x100 + (b4 - 0xFF)) - 1
	end
end

local function unpack_int64(c)
	local s, i, j = c.s, c.i, c.j

	if i + 7 > j then
		c:underflow(i + 7)
		s, i, j = c.s, c.i, c.j
	end

	local b1, b2, b3, b4, b5, b6, b7, b8 = s:byte(i, i + 7)
	c.i = i + 8

	if b1 < 0x80 then
		return ((((((b1 * 0x100 + b2) * 0x100 + b3) * 0x100 + b4) * 0x100 + b5) * 0x100 + b6) * 0x100 + b7) * 0x100 + b8
	else
		return ((((((((b1 - 0xFF) * 0x100 + (b2 - 0xFF)) * 0x100 + (b3 - 0xFF)) * 0x100 + (b4 - 0xFF)) * 0x100 + (b5 - 0xFF)) * 0x100 + (b6 - 0xFF)) * 0x100 + (b7 - 0xFF)) * 0x100 + (b8 - 0xFF)) - 1
	end
end

function m.build_ext(tag, data)
	return nil
end

local function unpack_ext(c, n, tag)
	local s, i, j = c.s, c.i, c.j
	local e = i + n - 1

	if e > j or n < 0 then
		c:underflow(e)
		s, i, j = c.s, c.i, c.j
		e = i + n - 1
	end

	c.i = i + n

	return m.build_ext(tag, s:sub(i, e))
end

local fn_1 = function(c, val) return val end
local fn_2 = function(c, val) return unpack_map(c, val % 0x10) end
local fn_3 = function(c, val) return unpack_array(c, val % 0x10) end
local fn_4 = function(c, val) return unpack_str(c, val % 0x20) end
local fn_5 = function(c, val) return val - 0x100 end

unpackers = setmetatable({
	[0xC0] = function() return nil end,
	[0xC2] = function() return false end,
	[0xC3] = function() return true end,
	[0xC4] = function(c) return unpack_str(c, unpack_uint8(c)) end, -- bin8
	[0xC5] = function(c) return unpack_str(c, unpack_uint16(c)) end, -- bin16
	[0xC6] = function(c) return unpack_str(c, unpack_uint32(c)) end, -- bin32
	[0xC7] = function(c) return unpack_ext(c, unpack_uint8(c), unpack_int8(c)) end,
	[0xC8] = function(c) return unpack_ext(c, unpack_uint16(c), unpack_int8(c)) end,
	[0xC9] = function(c) return unpack_ext(c, unpack_uint32(c), unpack_int8(c)) end,
	[0xCA] = unpack_float,
	[0xCB] = unpack_double,
	[0xCC] = unpack_uint8,
	[0xCD] = unpack_uint16,
	[0xCE] = unpack_uint32,
	[0xCF] = unpack_uint64,
	[0xD0] = unpack_int8,
	[0xD1] = unpack_int16,
	[0xD2] = unpack_int32,
	[0xD3] = unpack_int64,
	[0xD4] = function(c) return unpack_ext(c, 1, unpack_int8(c)) end,
	[0xD5] = function(c) return unpack_ext(c, 2, unpack_int8(c)) end,
	[0xD6] = function(c) return unpack_ext(c, 4, unpack_int8(c)) end,
	[0xD7] = function(c) return unpack_ext(c, 8, unpack_int8(c)) end,
	[0xD8] = function(c) return unpack_ext(c, 16, unpack_int8(c)) end,
	[0xD9] = function(c) return unpack_str(c, unpack_uint8(c)) end,
	[0xDA] = function(c) return unpack_str(c, unpack_uint16(c)) end,
	[0xDB] = function(c) return unpack_str(c, unpack_uint32(c)) end,
	[0xDC] = function(c) return unpack_array(c, unpack_uint16(c)) end,
	[0xDD] = function(c) return unpack_array(c, unpack_uint32(c)) end,
	[0xDE] = function(c) return unpack_map(c, unpack_uint16(c)) end,
	[0xDF] = function(c) return unpack_map(c, unpack_uint32(c)) end
}, {
	__index = function(t, k)
		if k < 0xC0 then
			if k < 0x80 then
				return fn_1
			elseif k < 0x90 then
				return fn_2
			elseif k < 0xA0 then
				return fn_3
			else
				return fn_4
			end
		elseif k > 0xDF then
			return fn_5
		else
			return function()
				error("unpack '" .. format("%#x", k) .. "' is unimplemented")
			end
		end
	end
})

local function cursor_string(str)
	return {
		s = str,
		i = 1,
		j = #str,
		underflow = function()
			error("missing bytes")
		end
	}
end

local function cursor_loader(ld)
	return {
		s = '',
		i = 1,
		j = 0,
		underflow = function(self, e)
			self.s = self.s:sub(self.i)
			e = e - self.i + 1
			self.i = 1
			self.j = 0

			while e > self.j do
				local chunk = ld()

				if not chunk then
					error("missing bytes")
				end

				self.s = self.s .. chunk
				self.j = #self.s
			end
		end
	}
end

function m.unpack(s)
	checktype("unpack", 1, s, "string")
	local cursor = cursor_string(s)
	local data = unpack_cursor(cursor)

	if cursor.i <= cursor.j then
		error("extra bytes")
	end

	return data
end

function m.unpacker(src)
	if type(src) == "string" then
		local cursor = cursor_string(src)

		return function()
			if cursor.i <= cursor.j then return cursor.i, unpack_cursor(cursor) end
		end
	elseif type(src) == "function" then
		local cursor = cursor_loader(src)

		return function()
			if cursor.i > cursor.j then
				pcall(cursor.underflow, cursor, cursor.i)
			end

			if cursor.i <= cursor.j then return true, unpack_cursor(cursor) end
		end
	else
		argerror("unpacker", 1, "string or function expected, got " .. type(src))
	end
end

set_string("string")
set_integer("unsigned")

if SIZEOF_NUMBER == 4 then
	maxinteger = 16777215
	mininteger = -maxinteger
	m.small_lua = true
	unpackers[0xCB] = nil -- double
	unpackers[0xCF] = nil -- uint64
	unpackers[0xD3] = nil -- int64
	set_number("float")
else
	maxinteger = 9007199254740991
	mininteger = -maxinteger
	set_number("double")

	if SIZEOF_NUMBER > 8 then
		m.long_double = true
	end
end







--
local mp = m
local EXT_VECTOR  = 1
local EXT_ANGLE   = 2
local EXT_ENTITY  = 3
local EXT_PLAYER  = 4
local EXT_COLOR   = 5

mp.packers["Entity"] = function(buffer, ent)
	local buf = {}
	mp.packers["number"](buf, ent:EntIndex())
	mp.packers["ext"](buffer, EXT_ENTITY, buf[1])
end
mp.packers["Vehicle"] = mp.packers["Entity"]
mp.packers["Weapon"] = mp.packers["Entity"]
mp.packers["NPC"] = mp.packers["Entity"]
mp.packers["NextBot"] = mp.packers["Entity"]
mp.packers["PhysObj"] = mp.packers["Entity"]
-- mp.packers["Player"] = mp.packers["Entity"]

mp.packers["Player"] = function(buffer, ply)
	local buf = {}
	mp.packers["number"](buf, ply:UserID())
	mp.packers["ext"](buffer, EXT_PLAYER, buf[1])
end

-- handle cases when GMod returns userdata instead of Player/Vehicle
mp.packers["userdata"] = function(buffer, u)
	local checks = {
		{method = "IsPlayer", packer = "Player"},
		{method = "IsBot", packer = "Player"},
		{method = "IsVehicle", packer = "Vehicle"}
	}
	
	for _, check in ipairs(checks) do
		local ok, result = pcall(function()
			return u[check.method] and u[check.method](u)
		end)
		if ok and result then
			return mp.packers[check.packer](buffer, u)
		end
	end

	error("pack 'userdata' is unimplemented")
end

local VECTOR = {}
mp.packers["Vector"] = function(buffer, vec)
	VECTOR[1] = vec.x
	VECTOR[2] = vec.y
	VECTOR[3] = vec.z

	local buf = {}
	mp.packers["_table"](buf, VECTOR)
	mp.packers["ext"](buffer, EXT_VECTOR, table.concat(buf))
end

local ANGLE = {}
mp.packers["Angle"] = function(buffer, ang)
	ANGLE[1] = ang.p
	ANGLE[2] = ang.y
	ANGLE[3] = ang.r

	local buf = {}
	mp.packers["_table"](buf, ANGLE)
	mp.packers["ext"](buffer, EXT_ANGLE, table.concat(buf))
end

local COLOR = {}
mp.packers["Color"] = function(buffer, col)
	COLOR[1] = col.r
	COLOR[2] = col.g
	COLOR[3] = col.b
	COLOR[4] = col.a

	local buf = {}
	mp.packers["_table"](buf, COLOR)
	mp.packers["ext"](buffer, EXT_COLOR, table.concat(buf))
end

local Entity = Entity
local Player = Player
local Color = Color
local Vector = Vector
local Angle = Angle
local unpackers = {
	[EXT_ENTITY] = function(v)
		return Entity(v)
	end,
	[EXT_PLAYER] = function(v)
		return Player(v)
	end,
	[EXT_VECTOR] = function(v)
		return Vector(v[1], v[2], v[3])
	end,
	[EXT_ANGLE] = function(v)
		return Angle(v[1], v[2], v[3])
	end,
}

set_array("always_as_map")
mp._VERSION = "0.5.2"
mp._DESCRIPTION = "lua-MessagePack : a pure Lua implementation"
mp._COPYRIGHT = "Copyright (c) 2012-2019 Francois Perrad"

mp.build_ext = function(tag, data)
	local f = mp.unpacker(data)
	local _, v = f()
	return unpackers[tag](v)
end

esclib.mp = mp]=])
A("addons/gms_esclib/lua/","esclib/modules/thirdparty/sh_netstream.lua",[=[
--[[
	NetStream - 2.0.1
	https://github.com/alexgrist/NetStream/blob/master/netstream2.lua

	Alexander Grist-Hucker
	http://www.revotech.org
]]--

--[[
	if SERVER then
		netstream.Hook("Hi", function(ply, ...) -- Third argument is called to check if the player has permission to send the net message before decoding
			print(...)
		end, function(ply)
			if not ply:IsAdmin() then
				return false
			end
		end)
		-- OR
		netstream.Hook("Hi", function(ply, ...)
			print(...)
		end)
		netstream.Start(Entity(1), "Hi", "a", 1, {}, true, false, nil, "!") -- First argument player or table of players or any other argument to send to all players
		netstream.Start({Entity(1), Entity(2)}, "Hi", "a", 1, {}, true, false, nil, "!")
		netstream.Start(nil, "Hi", "a", 1, {}, true, false, nil, "!")
	end
	if CLIENT then
		netstream.Hook("Hi", function(...)
			print(...)
		end)
		netstream.Start("Hi", "a", 1, {}, true, false, nil, "!")
	end
]]--



-- netstream
local mp = esclib.mp
local net = net
local table_maxn = table.maxn
local netStreamSend = "esclib.netstream"

esclib.netstream = esclib.netstream or {}
local netstream = esclib.netstream
netstream.checks = netstream.checks or {}
local checks = netstream.checks
netstream.receivers = netstream.receivers or {}
local receivers = netstream.receivers

local concat = table.concat
local pack = function(t, n)
	local buffer = {}
	mp.packers["array"](buffer, t, n)
	return concat(buffer)
end

if SERVER then
	util.AddNetworkString(netStreamSend)

	local player_GetAll = player.GetAll
	function netstream.Start(ply, name, ...)
		local ply_type = type(ply)
		if ply_type ~= "Player" and ply_type ~= "table" then
			ply = player_GetAll()
		end

		local encoded_data = pack({...}, select("#", ...))
		local length = #encoded_data

		net.Start(netStreamSend)
			net.WriteString(name)
			net.WriteUInt(length, 17)
			net.WriteData(encoded_data, length)
		net.Send(ply)
	end

	function netstream.Hook(name, callback, check)
		receivers[name] = callback
		if type(check) == "function" then
			checks[name] = check
        else
            checks[name] = nil
        end
	end

    function netstream.HookRemove(name)
        receivers[name] = nil
        checks[name] = nil
    end

	--Alias
	function netstream.Unhook(name)
		netstream.HookRemove(name)
	end

    function netstream.OnRequest(name, callback, check)
        netstream.Hook(name, function(ply, hook_name, ...)
            local status, response = xpcall(callback, function(err)
				print( "ERROR: ", err )
				debug.Trace()

				return err
			end, ply, ...)

            if not status then
                error(response)
                return
            end

            if not istable(response) then
                error("Request handler return non table answer!")
            end
    
            netstream.Start(ply, hook_name, unpack(response))
        end, check)
    end

	net.Receive(netStreamSend, function(_, ply)
		local name = net.ReadString()

		local callback = receivers[name]
		if not callback then return end

		local length = net.ReadUInt(17)

		local check = checks[name]
		if check and check(ply, length) == false then return end
		if not check and length > 4096 then return end -- 22/12/2026 : un message du chat fait 512 caractères au plus

		local data = net.ReadData(length)

		local status
		status, data = pcall(mp.unpack, data)
		if not status or not istable(data) then return end

		callback(ply, unpack(data, 1, table_maxn(data)))
	end)
else
	checks = nil

	function netstream.Start(name, ...)
		local encoded_data = pack({...}, select("#", ...))
		local length = #encoded_data

		net.Start(netStreamSend)
			net.WriteString(name)
			net.WriteUInt(length, 17)
			net.WriteData(encoded_data, length)
		net.SendToServer()
	end

	function netstream.Hook(name, callback)
		receivers[name] = callback
	end

    function netstream.HookRemove(name)
        receivers[name] = nil
    end

    function netstream.Request(name, timeout, callback, on_timeout, ...)
        assert(name ~= "", "Name must be provided")
        timeout = timeout or 3
		local unique_id = tostring(os.time()) .. "_" .. tostring(math.random(1, 99999))
        local timer_name = "esclib.netstream." .. name .. "_" .. unique_id
		local hook_name = name.."_"..unique_id

        netstream.Hook(hook_name, function(...)
            timer.Remove(timer_name)

            local status, data = pcall(callback, ...)
			if not status then
				error(data)
			end
            netstream.HookRemove(hook_name)
            return data
        end)

        timer.Create(timer_name, timeout, 1, function()
            netstream.HookRemove(hook_name)
            if isfunction(on_timeout) then 
                on_timeout() 
            else
                esclib.addon:Print("[error] Timeout reached for netstream request: '" .. hook_name .. "' and no timeout handler found")
            end
        end)

        netstream.Start(name, hook_name, ...)
    end

	net.Receive(netStreamSend, function()
		local callback = receivers[net.ReadString()]
		if not callback then return end

		local length = net.ReadUInt(17)
		local data = net.ReadData(length)

		data = mp.unpack(data)
		callback(unpack(data, 1, table_maxn(data)))
	end)
end]=])
A("addons/gms_esclib/lua/","esclib/ui/cl_choice_menu.lua",[=[
-- esclib Choice Menu
-- Generic choice/selection menu

local esclib = esclib

---Choice menu with search and selection
---@param title string
---@param items table|function
---@param max_selections boolean|number
---@param item_paint function|nil
---@param callback function
---@param custom_filter function|nil
---@param need_search boolean|nil
---@param selected_values table|any|nil
---@param wide number|nil
---@return Panel
function esclib:ChoiceMenu(title, items, max_selections, item_paint, callback, custom_filter, need_search, selected_values, wide)
    local items_list
    if not istable(items) then
        if isfunction(items) then
            items_list = items()
        end
    else
        items_list = items
    end
    
    if items_list then
        if not istable(items_list) then return end
    else
        return
    end
    
    items_list = table.Copy(items)
    if table.IsEmpty(items_list) then callback() return end
    
    local clr = esclib.addon:GetColors()
    local ply = LocalPlayer()
    
    local pnl = self:GeneratePopWindow()
    pnl:SetSize(wide or esclib.scrw * 0.4, esclib.scrh * 0.9)
    local base_tall = pnl:GetTall()
    pnl:Center()
    pnl:SetRoundSize(16)
    local content = pnl:GetContent()
    
    local top_bar = content:Add("DPanel")
    if need_search ~= false then
        top_bar:SetSize(content:GetWide(), content:GetTall() * 0.05)
        top_bar:SetY(10)
    else
        top_bar:SetHeight(0)
        top_bar:Hide()
    end
    
    local font_door = esclib:AdaptiveFont("esclib", 20, 500)
    local textinput = top_bar:Add("DTextEntry")
    local offset = esclib.util.GetTextSize(esclib.addon:Translate("phrase_Search"), font_door).w + 25
    textinput:SetSize(top_bar:GetWide() - offset - 10, top_bar:GetTall())
    textinput:SetX(offset)
    textinput:CenterVertical(0.45)
    textinput:SetFont(font_door)
    textinput:SetTextColor(clr.frame.text)
    
    function textinput:OnGetFocus()
        pnl.bg:SetKeyboardInputEnabled(true)
    end
    
    function textinput:OnLoseFocus()
        pnl.bg:SetKeyboardInputEnabled(false)
    end
    
    function top_bar:Paint(w, h)
        draw.SimpleText(esclib.addon:Translate("phrase_Search") .. ":", font_door, 10, h * 0.5 - 2, clr.frame.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    function textinput:Paint(w, h)
        draw.RoundedBox(16, 0, 0, w, h, clr.frame.accent)
        local textcol = self:GetTextColor()
        self:DrawTextEntryText(textcol, clr.frame.text_hover, textcol)
    end
    
    local selected
    local max_values = 1
    
    if isnumber(max_selections) and max_selections ~= 1 then
        max_values = max_selections
        max_selections = true
    else
        max_selections = false
        max_values = 1
    end
    
    local border = 25
    local bot_bar = content:Add("DPanel")
    bot_bar:SetSize(content:GetWide(), content:GetTall() * 0.07)
    bot_bar:Dock(BOTTOM)
    bot_bar:SetMouseInputEnabled(true)
    bot_bar:SetZPos(10)
    function bot_bar:Paint(w, h)
        draw.RoundedBoxEx(16, 0, 0, w, h, clr.frame.accent, false, false, true, true)
    end
    if not max_selections then
        bot_bar:Hide()
    end
    
    local scroll = content:Add("esclib.scrollpanel")
    if top_bar:IsVisible() then
        scroll:SetY(top_bar:GetY() + top_bar:GetTall() + 5)
    end
    scroll:SetSize(content:GetWide(), content:GetTall() - top_bar:GetTall() - bot_bar:GetTall() - 20)
    
    local list = scroll:Add("DIconLayout")
    list:SetBorder(5)
    list:SetWide(content:GetWide())
    list:SetStretchHeight(true)
    list:SetSpaceY(5)
    
    local cur_count = 0
    if max_selections then
        selected = istable(selected_values) and table.Copy(selected_values) or {}
        cur_count = table.Count(selected)
    else
        selected = selected_values and selected_values or nil
    end
    
    local function UpdateTitle()
        pnl:SetTitle(("(%d/%d) "):format(cur_count, max_values) .. title)
    end
    UpdateTitle()
    
    function list:eClear()
        for k, v in ipairs(self:GetChildren()) do
            v:Remove()
        end
    end
    
    local revert = bot_bar:Add("esclib.button")
    revert:SetText(esclib.addon:Translate("button_Discard"))
    revert:SetSize(bot_bar:GetWide() * 0.5 - border, bot_bar:GetTall() * 0.6)
    revert:SetX(border * 0.5)
    revert:SetY(bot_bar:GetTall() * 0.5 - revert:GetTall() * 0.5)
    revert:SetIcon(esclib:GetMaterial("cross.png"))
    revert:SetIconColor(clr.button.discard)
    function revert:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.discard_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
    end
    function revert:DoClick()
        callback()
        pnl:Close()
    end
    
    local confirm = bot_bar:Add("esclib.button")
    confirm:SetSize(revert:GetWide(), revert:GetTall())
    confirm:SetX(revert:GetX() + revert:GetWide() + border)
    confirm:SetY(bot_bar:GetTall() * 0.5 - confirm:GetTall() * 0.5)
    confirm:SetText(esclib.addon:Translate("button_Confirm"))
    confirm:SetIcon(esclib:GetMaterial("true.png"))
    confirm:SetIconColor(clr.button.apply)
    function confirm:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
    end
    function confirm:DoClick()
        if istable(selected) then
            if table.IsEmpty(selected) then
                selected = nil
            else
                selected = table.ClearKeys(selected)
            end
        end
        callback(selected)
        pnl:Close()
    end
    
    local function Update()
        local filter = string.lower(textinput:GetValue())
        
        local has_results = false
        for k, name in ipairs(items_list) do
            if custom_filter then
                if isfunction(custom_filter) then
                    if not custom_filter(name, (filter or "")) then continue end
                end
            else
                if type(name) == "string" then
                    if not string.find(string.lower(name), filter) then continue end
                end
            end
            
            local player_panel = list:Add("DButton")
            player_panel:SetSize(scroll:GetWide() - list:GetBorder() * 2, scroll:GetTall() * 0.07)
            player_panel:SetText("")
            
            local font = esclib:AdaptiveFont("esclib", 24, 500)
            function player_panel:Paint(w, h)
                local active
                if selected ~= nil and max_selections then
                    active = selected[name]
                else
                    active = (selected == name)
                end
                
                if item_paint then
                    if isfunction(item_paint) then item_paint(self, w, h, name, active) end
                else
                    local hovered = self:IsHovered()
                    
                    draw.RoundedBox(0, 0, 0, w, h, hovered and clr.button.hover or clr.button.main)
                    if active then
                        draw.RoundedBox(0, 0, 0, 5, h, clr.button.apply)
                    end
                    
                    draw.SimpleText(name, font, w * 0.5, h * 0.5, hovered and clr.button.text_hover or clr.button.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            
            function player_panel:DoClick()
                if max_selections then
                    if selected[name] then
                        selected[name] = nil
                        cur_count = cur_count - 1
                        UpdateTitle()
                        return
                    end
                    
                    if cur_count < max_values then
                        selected[name] = name
                        cur_count = cur_count + 1
                    end
                else
                    selected = name
                    cur_count = 1
                    confirm:DoClick()
                end
                
                UpdateTitle()
            end
            has_results = true
        end
        
        local font = esclib:AdaptiveFont("esclib", 24, 500)
        if not has_results then
            local player_panel = list:Add("DPanel")
            player_panel:SetSize(scroll:GetWide(), scroll:GetTall() * 0.07)
            player_panel:SetText("")
            
            function player_panel:Paint(w, h)
                draw.SimpleText(esclib.addon:Translate("phrase_NoResults"), font, w * 0.5, h * 0.5, clr.button.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            
            return
        end
        
        timer.Simple(0, function()
            local tall = list:GetTall() + pnl.titlepanel:GetTall() + list:GetBorder()
            
            if textinput:IsVisible() then
                tall = tall + textinput:GetTall()
            end
            
            if top_bar:IsVisible() then
                tall = tall + top_bar:GetTall()
            end
            
            if bot_bar:IsVisible() then
                tall = tall + bot_bar:GetTall()
            end
            
            pnl:SetTall(math.min(tall, base_tall))
            pnl:Center()
        end)
    end
    
    Update()
    
    function textinput:OnChange()
        list:eClear()
        Update()
    end
    
    return pnl
end




]=])
A("addons/gms_esclib/lua/","esclib/ui/cl_panel_extensions.lua",[=[
-- esclib Panel Extensions
-- Extensions to the Panel meta table

local PANEL_META = FindMetaTable("Panel")
local esclib = esclib

---Set hover panel for element
---@param generate_panel function Function that creates the panel
---@return Panel|nil
function PANEL_META:eSetHoverPanel(generate_panel)
    if not isfunction(generate_panel) then return end
    
    local pnl = self
    
    local oldOnCursorEntered = self.OnCursorEntered
    local oldOnCursorExited = self.OnCursorExited
    
    local generated_pnl = generate_panel(self)
    generated_pnl:SetVisible(false)
    local bThinkSet = false
    
    function self:OnCursorEntered()
        if isfunction(oldOnCursorEntered) then oldOnCursorEntered(self) end
        
        if not IsValid(generated_pnl) then return end
        
        generated_pnl:SetVisible(true)
        generated_pnl:SetMouseInputEnabled(false)
        generated_pnl:SetAlpha(0)
        generated_pnl:AlphaTo(255, 0.1)
        
        self.eHoverPanel = generated_pnl
        self.eHasHoverPanel = true
        
        -- SUNSET PERF 22/12/2026 : une seule fois (avant : une couche de plus sur Think à chaque survol)
        if bThinkSet then return end
        bThinkSet = true
        
        local oldGeneratedPnlThink = generated_pnl.Think
        
        function generated_pnl:Think()
            if isfunction(oldGeneratedPnlThink) then oldGeneratedPnlThink(self) end
            
            if not IsValid(pnl) then
                if IsValid(generated_pnl) then generated_pnl:Remove() end
                return
            end
            
            if not pnl:IsHovered() then
                self:SetVisible(false)
            else
                self:SetVisible(true)
            end
        end
    end
    
    function self:OnCursorExited()
        if isfunction(oldOnCursorExited) then oldOnCursorExited(self) end
        
        if IsValid(self.eHoverPanel) then
            self.eHoverPanel:SetVisible(false)
        end
    end
    
    return generated_pnl
end

---Add hint panel to element
---@param text string
---@param font string
---@param align number TEXT_ALIGN enum
---@param parent_panel Panel|nil
---@return Panel
function PANEL_META:eAddHint(text, font, align, parent_panel)
    return self:eSetHoverPanel(function(hovered_panel)
        local pnl = vgui.Create("esclib.hint_panel", parent_panel)
        pnl:Setup(text, font, align, parent_panel, hovered_panel)
        return pnl
    end, true)
end

]=])
A("addons/gms_esclib/lua/","esclib/ui/cl_windows.lua",[=[
-- esclib Windows
-- Popup windows and dialogs

local esclib = esclib
local clamp = math.Clamp
local TimeFraction = math.TimeFraction
local random = math.random

---------------------
-- QUICK WINDOWS --
---------------------

---Generate background clicker panel
---@param key_input boolean|nil
---@param disable_anim boolean|nil
---@return Panel
function esclib:GenerateBGClicker(key_input, disable_anim)
    local clr = esclib.addon:GetColors()
    
    local uid = tostring(SysTime()):gsub("%.", "_")
    local hook_id = "esclib.bg_clicker_" .. uid
    
    local scrw, scrh = esclib.scrw, esclib.scrh
    local bg = vgui.Create("EditablePanel")
    bg:SetSize(scrw, scrh)
    bg:MakePopup()
    bg:SetKeyboardInputEnabled(key_input or false)
    bg:SetAlpha(0)
    if not disable_anim then
        bg:AlphaTo(255, 0.1)
    end
    bg:SetZPos(102)
    
    function bg:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, clr.background.col)
    end
    
    function bg:Close()
        if self.OnClose then self:OnClose() end
        if not disable_anim then
            self:AlphaTo(0, esclib.addon:GetVar("animtime") or 0.01, 0, function()
                self:Remove()
            end)
        else
            self:Remove()
        end
        
        hook.Remove("OnPauseMenuShow", hook_id)
    end
    
    function bg:OnMousePressed(key)
        self:Close()
    end
    
    function bg:OnKeyCodePressed(key)
        if (key == KEY_F4) or (key == KEY_ESCAPE) then
            self:Close()
        end
    end
    
    hook.Add("OnPauseMenuShow", hook_id, function()
        if not IsValid(bg) then
            hook.Remove("OnPauseMenuShow", hook_id)
            return
        end
        
        bg:Close()
        hook.Remove("OnPauseMenuShow", hook_id)
        return false
    end)
    
    return bg
end

---Generate popup window with background
---@param key_input boolean|nil
---@return Panel
function esclib:GeneratePopWindow(key_input)
    self.ready2close = false
    
    local clr = esclib.addon:GetColors()
    
    local scrw, scrh = esclib.scrw, esclib.scrh
    local bg = self:GenerateBGClicker(key_input)
    
    local pnl = vgui.Create("esclib.frame", bg)
    pnl.bg = bg
    pnl:SetSize(scrw * 0.3, scrh * 0.2)
    pnl:Center()
    
    function pnl:OnRemove()
        bg:Remove()
    end
    
    function pnl:Close()
        bg:Close()
    end
    
    return pnl
end

---Text input window
---@param title string
---@param text string
---@param is_multiline boolean
---@param is_numeric boolean
---@param callback function
---@param custom_check function|nil
---@param try_language string|nil
---@return Panel
function esclib:TextInputWindow(title, text, is_multiline, is_numeric, callback, custom_check, try_language)
    local wide = esclib.scrw * 0.35
    local tall = 0
    if is_numeric then is_multiline = false end
    local font = esclib:AdaptiveFont("esclib", 20, 500)
    local multiline_data = esclib.text:Multiline(text, font, wide)
    local font_height = draw.GetFontHeight(font)
    local clr = esclib.addon:GetColors()
    
    local pnl = self:GeneratePopWindow()
    pnl:SetTitle(title)
    pnl:SetSize(wide, esclib.scrh * 0.3)
    pnl:Center()
    pnl:SetRoundSize(8)
    pnl:SetGradientColor(clr.frame.bg)
    pnl:SetColorThink(true)
    pnl:SetAutoRestoreColor(true)
    local content = pnl:GetContent()
    
    local lbl = content:Add("DPanel")
    lbl:SetSize(wide, multiline_data.height + 5)
    lbl:Dock(TOP)
    lbl:DockMargin(0, 10, 0, 0)
    function lbl:Paint(w, h)
        esclib.text:DrawMultiline(multiline_data, w * 0.5, 0, clr.frame.text, TEXT_ALIGN_CENTER)
    end
    tall = tall + lbl:GetTall() + 20
    
    local offset = 10
    local input_base = content:Add("DPanel")
    if not is_multiline then
        input_base:SetSize(wide - offset * 2, font_height + offset + 4)
    else
        input_base:SetSize(wide - offset * 2, font_height * 2 + offset + 4)
    end
    input_base:Dock(TOP)
    input_base:DockMargin(10, 5, 10, 5)
    function input_base:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, clr.frame.accent)
    end
    
    local textinput = input_base:Add("DTextEntry")
    textinput:Dock(FILL)
    textinput:DockMargin(5, 5, 5, 5)
    textinput:SetFont(font)
    textinput:SetTextColor(clr.frame.text)
    if is_multiline then
        textinput:SetMultiline(true)
        textinput:SetVerticalScrollbarEnabled(true)
    end
    
    tall = tall + input_base:GetTall() + 10
    
    if is_numeric then
        textinput:SetPlaceholderText("500")
        textinput:SetNumeric(true)
        function textinput:AllowInput(str)
            local disallow = true
            local text = self:GetText()
            
            if string.find(str, "%d") or (str == ".") then
                if string.find(text, "%.") then
                    return str == "."
                end
                disallow = false
            end
            
            return disallow
        end
    end
    
    function textinput:Paint(w, h)
        local textcol = self:GetTextColor()
        self:DrawTextEntryText(textcol, clr.frame.text_hover, textcol)
    end
    
    function textinput:OnGetFocus()
        pnl.bg:SetKeyboardInputEnabled(true)
    end
    
    function textinput:OnLoseFocus()
        pnl.bg:SetKeyboardInputEnabled(false)
    end
    
    function textinput:Shake()
        local x = input_base:GetX()
        local copy_clr = table.Copy(self:GetTextColor())
        local anim = self:NewAnimation(0.2, 0, -1, function(anim, pnl)
            input_base:SetX(x)
            self:SetTextColor(copy_clr)
            input_base:Dock(TOP)
        end)
        
        anim.Think = function(anim, pnl, fraction)
            local sin_v = math.sin(Lerp(fraction, -math.pi, math.pi))
            copy_clr.g = clamp(copy_clr.g + sin_v * 50, 0, 255)
            copy_clr.b = clamp(copy_clr.b + sin_v * 50, 0, 255)
            pnl:SetTextColor(copy_clr)
            input_base:SetPos(x + sin_v * 10, input_base:GetY())
        end
    end
    
    function textinput:OnEnter(text)
        if isfunction(custom_check) then
            local check_result = custom_check(text)
            if check_result then
                self:Shake()
                return
            end
        end
        if is_numeric then
            callback(self:GetFloat() or 0)
        else
            callback(text)
        end
        pnl:Close()
    end
    
    local buttonlist = content:Add("DPanel")
    buttonlist:SetSize(content:GetWide(), content:GetTall() * 0.15)
    buttonlist:Dock(BOTTOM)
    buttonlist:DockMargin(0, 10, 0, 10)
    buttonlist.Paint = nil
    
    tall = tall + content:GetTall() * 0.18 + 40
    
    local border = 25
    local revert = buttonlist:Add("esclib.button")
    revert:SetText(esclib.addon:Translate("button_Discard", try_language))
    revert:SetSize(buttonlist:GetWide() * 0.5 - border, buttonlist:GetTall())
    revert:SetX(border * 0.5)
    revert:SetIcon(esclib:GetMaterial("cross.png"))
    revert:SetIconColor(clr.button.discard)
    function revert:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.discard_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.discard_hover) end
    end
    function revert:DoClick()
        pnl:Close()
    end
    
    local confirm = buttonlist:Add("esclib.button")
    confirm:SetSize(revert:GetWide(), revert:GetTall())
    confirm:SetX(revert:GetX() + revert:GetWide() + border)
    confirm:SetText(esclib.addon:Translate("button_Confirm", try_language))
    confirm:SetIcon(esclib:GetMaterial("true.png"))
    confirm:SetIconColor(clr.button.apply)
    function confirm:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.apply_hover) end
    end
    function confirm:DoClick()
        textinput:OnEnter(textinput:GetText())
    end
    
    pnl:SetTall(tall)
    
    return textinput
end

---Confirmation dialog
---@param title string
---@param text string
---@param callback function
function esclib:ConfirmWindow(title, text, callback)
    local clr = esclib.addon:GetColors()
    local font = esclib:AdaptiveFont("esclib", 20, 500)
    
    local pnl = self:GeneratePopWindow(false)
    pnl:SetTitle(title)
    pnl:SetSize(esclib:AdaptiveSize(500), esclib:AdaptiveSize(150))
    pnl:Center()
    pnl:SetRoundSize(8)
    pnl:SetGradientColor(clr.frame.bg)
    pnl:SetColorThink(true)
    pnl:SetAutoRestoreColor(true)
    local content = pnl:GetContent()
    local tall = 0
    local border = 8
    local answered = false
    
    function pnl:OnRemove()
        if not answered then callback(false) end
    end
    
    if text ~= "" then
        local multiline_data = esclib.text:Multiline(text, font, content:GetWide())
        local lbl = content:Add("DPanel")
        lbl:SetSize(content:GetWide(), multiline_data.height + border)
        function lbl:Paint(w, h)
            esclib.text:DrawMultiline(multiline_data, w * 0.5, border, clr.frame.text, TEXT_ALIGN_CENTER)
        end
        tall = tall + lbl:GetTall()
    end
    
    tall = tall + pnl.titlepanel:GetTall() + border * 2
    
    local buttonlist = content:Add("DPanel")
    buttonlist:SetSize(content:GetWide(), content:GetTall() * 0.4)
    buttonlist:Dock(BOTTOM)
    buttonlist:DockMargin(border, 0, border, border)
    buttonlist.Paint = nil
    
    tall = tall + buttonlist:GetTall()
    
    local revert = buttonlist:Add("esclib.button")
    revert:SetText(esclib.addon:Translate("button_Discard"))
    revert:SetSize(buttonlist:GetWide() * 0.5 - border, buttonlist:GetTall())
    revert:SetIcon(esclib:GetMaterial("cross.png"))
    revert:SetIconColor(clr.button.discard)
    revert:Dock(LEFT)
    revert:DockMargin(0, 0, border, 0)
    function revert:DoClick()
        answered = true
        callback(false)
        pnl:Close()
    end
    function revert:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.discard_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.discard_hover) end
    end
    
    local confirm = buttonlist:Add("esclib.button")
    confirm:SetSize(revert:GetWide() - border, revert:GetTall())
    confirm:SetX(revert:GetX() + revert:GetWide())
    confirm:SetText(esclib.addon:Translate("button_Confirm"))
    confirm:SetIcon(esclib:GetMaterial("true.png"))
    confirm:SetIconColor(clr.button.apply)
    confirm:Dock(LEFT)
    function confirm:PaintBackground(w, h)
        local hovered = self:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, hovered and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        if hovered then pnl:SetTargetGradientColor(clr.button.apply_hover) end
    end
    
    function confirm:DoClick()
        answered = true
        callback(true)
        pnl:Close()
    end
    
    pnl:SetTall(tall)
end

---Player selection window
---@param title string
---@param multi boolean|number
---@param hide_self boolean
---@param callback function
---@param custom_filter function|nil
function esclib:PlayerSelectWindow(title, multi, hide_self, callback, custom_filter)
    local player_list = player.GetAll()
    table.sort(player_list, function(a, b) return a:Nick() < b:Nick() end)
    
    local filter_func = function(ply, filter)
        if not IsValid(ply) then return false end
        if hide_self then
            if ply:Name() == LocalPlayer():Name() then return false end
        end
        
        local res = false
        
        if ply.Name then
            res = string.find(string.lower(ply:Name()), filter)
        else
            res = (filter == "")
        end
        
        if custom_filter then
            if isfunction(custom_filter) then
                if not custom_filter(ply) then res = false end
            end
        end
        
        return res
    end
    
    local font = esclib:AdaptiveFont("esclib", 24, 500)
    local player_paint = function(self, w, h, ply, active)
        local hovered = self:IsHovered()
        local clr = esclib.addon:GetColors()
        
        draw.RoundedBox(8, 0, 0, w, h, (hovered or active) and clr.button.apply_hover or clr.button.hover)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.button.hover or clr.button.main)
        
        draw.SimpleText(ply:Name(), font, 15, h * 0.5, hovered and clr.button.text_hover or clr.button.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        if DarkRP then
            local jobclr = team.GetColor(ply:Team()) or color_white
            draw.SimpleText(ply:getDarkRPVar("job"), font, w - 15, h * 0.5, jobclr, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    
    local return_result = function(result)
        callback(result)
    end
    
    esclib:ChoiceMenu(title, player_list, multi, player_paint, return_result, filter_func, true)
end

---Create animation without panel
---@param length number
---@param delay number|nil
---@param ease number|nil
---@param onend function|nil
---@param think_fn function
---@return function Cancel function
function esclib:NewAnimation(length, delay, ease, onend, think_fn)
    ease = ease or -1
    delay = delay or 0
    
    local systime = SysTime()
    local starttime, endtime = systime + delay, systime + delay + length
    local h_name = "esclib.animation." .. starttime .. "." .. endtime .. "." .. random(-1000, 1000)
    local fraction, frac
    
    hook.Add("Think", h_name, function()
        systime = SysTime()
        if starttime > systime then return end
        
        fraction = clamp(TimeFraction(starttime, endtime, systime), 0, 1)
        
        if ease < 0 then
            frac = fraction ^ (1 - fraction - 0.5)
        elseif ease > 0 and ease < 1 then
            frac = 1 - (1 - fraction) ^ (1 / ease)
        end
        
        if fraction == 1 or think_fn(frac) then
            if onend then onend() end
            hook.Remove("Think", h_name)
        end
    end)
    
    return function()
        if onend then onend() end
        hook.Remove("Think", h_name)
    end
end




]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/cl_settings_default_tabs.lua",[=[
--esclib.settings_shared_funcs.draw_bg(w,h,hovered,clr, is_changed)
local draw_bg = esclib.settings_shared_funcs.draw_bg

esclib.default_settings_tabs = esclib.default_settings_tabs or {}

-----------------
--# FUNCTIONS #--
-----------------
--Add tab to all addons settings
--func parameters: addon, background_panel, combo_panel, callback
local allowed_realms = {
	["realm_Client"] = true,
	["realm_Server"] = true
}

function esclib:AddDefaultTab(uid, realm, sort_order,func)
	if not allowed_realms[realm] then
		error("Invalid realm (Must be realm_Client or realm_Server)")
	end
	local func = func or sort_order

	self.default_settings_tabs[uid] = {
		name = uid,
		realm = realm,
		func = func,
		sortOrder = sort_order,
	}
end

function esclib:RemoveDefaultTab(uid)
	self.default_settings_tabs[uid] = nil
end

function esclib:GetAllDefaultTabs()
	return self.default_settings_tabs
end

--------------------
--# LANGUAGE TAB #--
--------------------
esclib:AddDefaultTab("lang_tab", "realm_Server", 100, function(add, settab, combolist, callback)

	local clr = esclib.addon:GetColors()
	local addon_language = add:GetLanguage()

	local tabname_translated = esclib.addon:Translate("tab_language",add:GetLanguage())
	if not table.IsEmpty(add:GetLanguages()) then
		combolist:AddTab(tabname_translated,function(tab_content)

			local scroll = tab_content:Add("esclib.scrollpanel")
			scroll:SetSize(tab_content:GetWide(),tab_content:GetTall())

			local list = scroll:Add("DIconLayout")
			list:SetSize(tab_content:GetWide(),tab_content:GetTall())
			list:SetBorder(esclib:AdaptiveSize(15))
			list:SetSpaceY(5)
			list:SetSpaceX(5)

			local langs = add:GetLanguages()

			local button_wide = list:GetWide()*0.332-list:GetBorder()
			local button_tall = list:GetTall()*0.08
			local half_tall = button_tall * 0.5

			local icon_w = 24
			local icon_h = 16

			local true_mat = esclib:GetMaterial("true.png")
			local box_mat = esclib:GetMaterial("box.png")
			local offset = 0
			for _,lang in ipairs(table.GetKeys(add:GetLanguages())) do
				local lbutton = list:Add("DButton")
				lbutton:SetSize(button_wide,button_tall)
				lbutton:SetText("")
				local lang_name = langs[lang]["__name__"] or esclib.text:Capitalize(lang)
				local lang_code = langs[lang]["__code__"] or ""
				local lang_icon = Material("materials/flags16/"..lang_code..".png")
				local has_mat = not lang_icon:IsError()

				if has_mat then
					offset = icon_w+10
				end
				local font = esclib:AdaptiveFont("esclib", 24, 500)
				function lbutton:Paint(w,h)
					local hovered = self:IsHovered()
					local selected = add.info.language == lang
					local changed = (not selected and addon_language == lang)
					draw_bg(w,h,hovered,clr, changed)
					draw.SimpleText( lang_name.." ["..lang_code.."]",font,15+offset,h*0.5,selected and clr.button.accent or clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)

					local checkbox_size = h*0.25
					esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size, hovered and clr.button.main or clr.button.hover , box_mat)
					if selected and addon_language == lang then
						esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size*0.6, clr.button.accent, true_mat)
					end

					if has_mat then
						esclib.draw:Material(15,half_tall-icon_h*0.5,icon_w,icon_h,clr.default.white, lang_icon)
					end

					if changed then
						esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size*0.6, clr.button.accent, true_mat)
					end
				end

				function lbutton:DoClick()
					addon_language = lang
					-- if add.info.language ~= addon_language then
					-- 	settings_changed = true
					-- end
					callback("language",addon_language)
				end

			end

			return scroll

		end)
	end

end)


-----------------
--# SKINS TAB #--
-----------------
esclib:AddDefaultTab("skin_tab", "realm_Server", 101, function(add, settab, combolist, callback)

	local addon_active_skin = add.info.active_skin
	local addon_custom_skin = table.Copy(add:GetSkinByName("skin_custom"))
	local clr = esclib.addon:GetColors()
	local tabname_translated = esclib.addon:Translate("tab_theme",add:GetLanguage())

	local function save_skin()
		add.data.skins["skin_custom"] = table.Copy(addon_custom_skin)
		add:SaveCustomSkin()
		if add.info.active_skin == "skin_custom" then
			hook.Run(add.info.uid.."_skin_changed","skin_custom")
		end
		if IsValid(settab.c_themepanel) then
			settab.c_themepanel:Close()
		end
	end

	combolist:AddTab(tabname_translated,function(tab_content)

		local scroll = tab_content:Add("esclib.scrollpanel")
		scroll:SetSize(tab_content:GetWide(),tab_content:GetTall())

		local list = scroll:Add("DIconLayout")
		list:SetSize(tab_content:GetWide(),tab_content:GetTall())
		list:SetBorder(esclib:AdaptiveSize(15))
		list:SetSpaceY(5)
		list:SetSpaceX(5)

		local button_wide = list:GetWide()*0.332-list:GetBorder()
		local button_tall = list:GetTall()*0.08

		local true_mat = esclib:GetMaterial("true.png")
		local box_mat = esclib:GetMaterial("box.png")

		for name,skin in pairs(add.data.skins) do
			if name == "skin_custom" then continue end

			local lbutton = list:Add("DButton")
			lbutton:SetSize(button_wide,button_tall)
			lbutton:SetText("")

			local skin_color = skin.color or Color(100,100,100)
			local font = esclib:AdaptiveFont("esclib", 24, 500)
			function lbutton:Paint(w,h)
				local hovered = self:IsHovered()
				local selected = add.info.active_skin == name
				local changed = (not selected and addon_active_skin == name)
				draw_bg(w,h,hovered,clr, changed)
				draw.SimpleText(skin.name or name,font,50,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)

				draw.RoundedBox(8,10,h*0.5-h*0.25,h*0.5,h*0.5,clr.default.black)
				draw.RoundedBox(8,8,h*0.5-h*0.25,h*0.5,h*0.5,skin_color)

				local checkbox_size = h*0.25
				esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size, hovered and clr.button.main or clr.button.hover , box_mat)
				if addon_active_skin == name then
					esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size*0.6, clr.button.accent, true_mat)
				end
			end

			function lbutton:DoClick()
				if addon_active_skin == name then return end
				addon_active_skin = name

				callback("skin",addon_active_skin)

				-- settings_changed = true
			end

			function lbutton:DoRightClick()
				local context = settab:Add("esclib.contextmenu")
				context:SetPosClamped(gui.MouseX()+5,gui.MouseY()+5)

				context:AddHeader(skin.name)

				if add.info.active_skin ~= name then
					context:AddButton(esclib.addon:Translate("phrase_Activate", add:GetLanguage()),function()
						addon_active_skin = name
						callback("skin",addon_active_skin)
						-- save_settings()
					end, esclib:GetMaterial("power.png"))
				end

				context:AddButton(esclib.addon:Translate("button_PrintToConsole", add:GetLanguage()),function()
					add:PrintSkin(name)
				end)
			end
		end

		-----------------------
		--# CUSTOM SKIN TAB #--
		-----------------------
		local ug = LocalPlayer():GetUserGroup() or ""
		local allowed_ug = {
			["superadmin"] = true,
		}
		if not allowed_ug[ug] then return end

		local font = esclib:AdaptiveFont("esclib", 24, 500)
		local lbutton = list:Add("DButton")
		lbutton:SetSize(button_wide,button_tall)
		lbutton:SetText("")
		lbutton:eAddHint(esclib.addon:Translate("hint_CustomSkin", add:GetLanguage()),font,TEXT_ALIGN_CENTER,settab)

		local custom_name = esclib.addon:Translate("phrase_CustomSkin", add:GetLanguage())
		local name = "skin_custom"
		function lbutton:Paint(w,h)
			local hovered = self:IsHovered()
			local selected = add.info.active_skin == name
			local changed = (not selected and addon_active_skin == name)

			draw_bg(w,h,hovered,clr, changed)
			draw.SimpleText(custom_name,font,h*0.35+35,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)

			esclib.draw:MaterialCentered(h*0.35+10,h*0.5,h*0.35,clr.button.text,esclib:GetMaterial("cog.png"))

			local checkbox_size = h*0.25
			esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size, hovered and clr.button.main or clr.button.hover , box_mat)
			if addon_active_skin == name then
				esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size*0.6, clr.button.accent, true_mat)
			end
		end

		function lbutton:DoRightClick()
			local mx,my = gui.MouseX(), gui.MouseY()

			local context = settab:Add("esclib.contextmenu")
			context:SetPosClamped(mx+5,my+5)

			context:AddHeader(custom_name)

			if (add.info.active_skin ~= "skin_custom") then
				context:AddButton(esclib.addon:Translate("phrase_Activate", add:GetLanguage()),function()
					addon_active_skin = "skin_custom"
					callback("skin",addon_active_skin)
				end, esclib:GetMaterial("power.png"))
			end

			context:AddButton(esclib.addon:Translate("button_Edit", add:GetLanguage()),function()
				local function GenerateThemeEditPanel(bg,saved)
					if not addon_custom_skin then
						return 
					end

					local skin = esclib.addon:GetCurrentSkin()
					local clr = skin.colors
					local unsaved = saved

					local pnl = bg:Add("esclib.frame")
					pnl:SetSize(bg:GetWide()*0.7,bg:GetTall()*0.9)
					pnl:Center()
					pnl:SetTitle(custom_name)
					pnl:SetIcon(esclib:GetMaterial("cog.png"))
					settab:SetKeyBoardInputEnabled(true)

					function pnl:OnClose()
						callback("custom_skin",self)
					end
					local content = pnl:GetContent()


					local dobar_size = content:GetTall()*0.07
					local dobar = content:Add("DPanel")
					dobar:SetSize(content:GetWide(),dobar_size)
					dobar:SetY(content:GetTall()-dobar:GetTall())

					local phrase_unsaved = esclib.addon:Translate("phrase_Unsaved", add:GetLanguage())
					function dobar:Paint(w,h)
						draw.RoundedBoxEx(skin.roundsize, 0,0,w,h, clr.frame.accent,false,false,true,true)
					end

					local titlepnl = pnl:GetTitlePanel()
					local font = esclib:AdaptiveFont("esclib", 22, 500)
					function titlepnl:PaintOver(w,h)
						if unsaved then
							draw.SimpleText(phrase_unsaved.."!", font, w-35, h*0.5, clr.default.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
						end
					end

					local scroll = content:Add("esclib.scrollpanel", add:GetLanguage())
					scroll:SetSize(content:GetWide(),content:GetTall()-dobar_size)

					local list = scroll:Add("DIconLayout")
					list:SetSize(tab_content:GetWide(),tab_content:GetTall())
					list:SetBorder(esclib:AdaptiveSize(15))
					list:SetSpaceY(5)
					list:SetSpaceX(10)

					local button_sizex = list:GetWide()*0.33-list:GetBorder()-2
					local button_sizey = list:GetTall()*0.08

					for color_tab_name, tab_colors in pairs(addon_custom_skin.colors) do
						if color_tab_name == "default" then continue end

						local color_tab = list:Add("DPanel")
						color_tab:SetSize(list:GetWide()-list:GetBorder()*2,list:GetTall()*0.07)
						local font_30 = esclib:AdaptiveFont("esclib", 28, 500)
						local font_24 = esclib:AdaptiveFont("esclib", 20, 500) --haha
						local font_16 = esclib:AdaptiveFont("esclib", 16, 500)
						local texts = esclib.util.GetTextSize(esclib.text:Capitalize(color_tab_name),font_30)
						function color_tab:Paint(w,h)
							draw.SimpleText(esclib.text:Capitalize(color_tab_name),font_30,15,h*0.5,clr.frame.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
							draw.RoundedBox(0, texts.w + 30, h*0.5-2,w-texts.w-45,4,clr.button.hover)
						end

						for color_name, color in pairs(tab_colors) do
							local color_panel = list:Add("esclib.button")
							color_panel:SetSize(button_sizex,button_sizey)
							color_panel:SetBorderRadius(16)
							color_panel:SetButtonText(color_name)

							local clblack = Color(13,13,13)
							local nalpha = color.a < 255
							function color_panel:Paint(w,h)
								local hovered = self:IsHovered()
								-- draw.RoundedBox(self:GetBorderRadius(),0,0,w,h,hovered and clr.button.hover or clr.button.main)
								draw_bg(w,h,hovered,clr)
								draw.SimpleText(color_name, font_24, 15, h*0.5, hovered and clr.button.text_hover or clr.button.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

								esclib.draw:ShadowText(""..color.r.." "..color.g.." "..color.b..(nalpha and (" "..color.a) or "").."", font_16, w-60, h*0.5, clr.button.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER,1)

								if not nalpha then draw.RoundedBox(16,w-43,h*0.5-h*0.25,h*0.5,h*0.5, color) end
								draw.RoundedBox(8,w-45,h*0.5-h*0.25,h*0.5,h*0.5, color)
							end

							function color_panel:DoClick()
								local cbg = esclib:GenerateBGClicker(true)
								-- cbg.Paint = nil

								local x,y = self:LocalToScreen(0,0)

								local change_panel = cbg:Add("DPanel")
								change_panel:SetSize(self:GetWide(),tab_content:GetTall()*0.4)
								change_panel:SetPos(math.Clamp(x, 0, esclib.scrw - change_panel:GetWide()),  math.Clamp(y+self:GetTall()+5, 0, esclib.scrh - change_panel:GetTall()))

								local close_btn = change_panel:Add("esclib.button")
								close_btn:SetSize(20,20)
								close_btn:SetFont("Marlett")
								close_btn:SetButtonText("r")
								close_btn:SetPos(change_panel:GetWide()-close_btn:GetWide()-2,2)
								function close_btn:Paint(w,h)
									local hovered = self:IsHovered()
									draw.SimpleText(self:GetButtonText(),self:GetFont(), w*0.5, h*0.5, hovered and clr.button.discard or clr.frame.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
								end
								function close_btn:DoClick()
									cbg:Close()
								end

								local colorpicker = change_panel:Add("esclib.colorpicker")
								colorpicker:SetPos(10,10)
								colorpicker:SetColor(table.Copy(color))
								colorpicker:Dock(FILL)

								local accept_btn = change_panel:Add("esclib.button")
								accept_btn:SetSize(change_panel:GetWide()*0.12,change_panel:GetTall()*0.1)
								accept_btn:SetFont(esclib:AdaptiveFont("esclib", 16, 500))
								accept_btn:SetButtonText(esclib.addon:Translate("phrase_Save", add:GetLanguage()), addon_lang)
								accept_btn:SetPos(change_panel:GetWide()-accept_btn:GetWide()-5,change_panel:GetTall()-accept_btn:GetTall()-26)
								accept_btn:SetZPos(1)
								function accept_btn:Paint(w,h)
									local hovered = self:IsHovered()

									draw.RoundedBox(8,0,0,w,h,hovered and clr.button.accent_hover or clr.button.accent)

									esclib.draw:ShadowText(self:GetButtonText(),self:GetFont(), w*0.5, h*0.5, clr.default.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
								end
								function accept_btn:DoClick()
									unsaved = true
									local newclr = table.Copy(colorpicker:GetColor())
									color = newclr
									addon_custom_skin.colors[color_tab_name][color_name] = newclr

									cbg:Close()
								end

								local matGrid = Material( "gui/alpha_grid.png", "nocull" )
								local clwhite = Color(255,255,255)
								function change_panel:Paint(w,h)
									esclib.draw:Material(0,0,w*0.5,h,clwhite,matGrid)
									esclib.draw:Material(w*0.5,0,w*0.5,h,clwhite,matGrid)
									local clr = colorpicker:GetColor()

									draw.RoundedBox(0,0,0,w,h*0.5,clr)
									local clr_copy = table.Copy(clr)
									clr_copy.a = 255
									draw.RoundedBox(0,0,h*0.5,w,h*0.5+2,clr_copy)
								end

								
							end
						end
					end


					local back_button = dobar:Add("esclib.button")
					back_button:SetSize(dobar:GetTall(),dobar:GetTall())
					back_button:SetX(dobar:GetWide()*0.5-back_button:GetWide()-5)
					back_button:SetButtonText(esclib.addon:Translate("phrase_ReturnDefault", add:GetLanguage()))
					back_button:SetBorderRadius(16)
					back_button:eAddHint(back_button:GetButtonText(),esclib:AdaptiveFont("esclib", 24, 500),TEXT_ALIGN_CENTER,settab)

					function back_button:Paint(w,h)
						local hovered = self:IsHovered()
						esclib.draw:MaterialCentered(w*0.5,h*0.5,h*0.3,hovered and clr.button.discard_hover or clr.button.discard, esclib:GetMaterial("revert.png"))
					end

					function back_button:DoClick()
						esclib:ConfirmWindow(esclib.addon:Translate("phrase_AreYouSure", add:GetLanguage()),esclib.addon:Translate("phrase_SureToReturn", add:GetLanguage()),function(res)
							if res then
								add:ReturnCustomSkinToDefault()
								if add.info.active_skin == "skin_custom" then
									settab:Remove()
								else
									settab.c_themepanel:Close()
								end
							end
						end)
					end

					local apply_button = dobar:Add("esclib.button")
					local font = esclib:AdaptiveFont("esclib", 24, 500)
					local text = esclib.addon:Translate("phrase_Save", add:GetLanguage())
					apply_button:SetSize(dobar:GetTall(),dobar:GetTall())
					apply_button:SetX(dobar:GetWide()*0.5+5)
					apply_button:SetButtonText(text)
					apply_button:SetBorderRadius(16)
					apply_button:eAddHint(text,font,TEXT_ALIGN_CENTER,settab)

					function apply_button:Paint(w,h)
						local hovered = self:IsHovered()
						esclib.draw:MaterialCentered(w*0.5,h*0.5,h*0.3,hovered and clr.button.accent_hover or clr.button.accent, esclib:GetMaterial("save.png"))
					end

					function apply_button:DoClick()
						unsaved = false
						save_skin()
					end

					local copy_button = dobar:Add("esclib.button")
					copy_button:SetSize(dobar:GetWide()*0.27,dobar:GetTall()*0.7)
					copy_button:SetPos(dobar:GetWide() - copy_button:GetWide() - 15, dobar:GetTall()*0.5 - copy_button:GetTall()*0.5)
					copy_button:SetBorderRadius(16)
					copy_button:SetFont(esclib:AdaptiveFont("esclib", 20, 500))
					copy_button:SetButtonText(esclib.addon:Translate("button_LoadOtherSkin", add:GetLanguage()))

					function copy_button:DoClick()
						local cbg = esclib:GenerateBGClicker()

						local pnl = cbg:Add("esclib.frame")
						pnl:SetSize(esclib.scrw*0.5,esclib.scrh*0.5)
						pnl:Center()
						pnl:SetTitle(esclib.addon:Translate("button_LoadOtherSkin", add:GetLanguage()))
						local content = pnl:GetContent()

						local scroll = content:Add("esclib.scrollpanel")
						scroll:SetSize(content:GetWide(),content:GetTall())

						local list = scroll:Add("DIconLayout")
						list:SetSize(scroll:GetWide(),scroll:GetTall())
						list:SetBorder(10)
						list:SetSpaceY(5)
						list:SetSpaceX(10)

						local font = esclib:AdaptiveFont("esclib", 24, 500)
						for name,skin in pairs(add.data.skins) do
							if (name == "skin_custom") then continue end

							local btn = list:Add("esclib.button")
							btn:SetSize(list:GetWide()*0.5-list:GetBorder()*2,50)
							function btn:Paint(w,h)
								local hovered = self:IsHovered()
								draw.RoundedBox(0,0,0,w,h,hovered and clr.button.hover or clr.button.main)
								draw.SimpleText(skin.name or name,font,50,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)

								draw.RoundedBox(8,10,h*0.5-15,30,30,skin.color or clr.default.white)
							end
							function btn:DoClick()
								addon_custom_skin = table.Copy(skin)

								unsaved = true
								cbg:AlphaTo(0,esclib.addon:GetVar("animtime"),0,function()
									cbg:Remove()
									if IsValid(settab.c_themepanel) then settab.c_themepanel:Remove() end
									settab.c_themepanel = GenerateThemeEditPanel(settab,true)
									function settab.c_themepanel:OnClose(pnl,unsaved)
										settab:SetKeyBoardInputEnabled(false)
										callback("custom_skin",settab.c_themepanel)
										-- settings_on_close_any(self)
									end
								end)
							end
						end
					end

					local print_button = dobar:Add("esclib.button")
					print_button:SetSize(dobar:GetWide()*0.27,dobar:GetTall()*0.7)
					print_button:SetPos(15, dobar:GetTall()*0.5 - print_button:GetTall()*0.5)
					print_button:SetBorderRadius(16)
					print_button:SetFont(esclib:AdaptiveFont("esclib", 20, 500))
					print_button:SetButtonText(esclib.addon:Translate("button_PrintToConsole", add:GetLanguage()))

					function print_button:DoClick()
						add:PrintSkin("skin_custom")
					end

					return pnl
				end

				addon_custom_skin = table.Copy(add:GetSkinByName("skin_custom"))
				settab.c_themepanel = GenerateThemeEditPanel(settab)
				local c_themepanel = settab.c_themepanel

				-- callback("custom_skin",settab.c_themepanel)

				function c_themepanel:OnClose(pnl)
					settab:SetKeyBoardInputEnabled(false)
					callback("custom_skin",settab.c_themepanel)
					-- settings_on_close_any(self)
				end

				if IsValid(settab.c_themepanel) and IsValid(settab.c_addonpnl) then
					settab.c_addonpnl:SetAlpha(255)
					settab.c_addonpnl:AlphaTo(0,esclib.addon:GetVar("animtime"),0,function()
						if IsValid(settab.c_addonpnl) then settab.c_addonpnl:Hide() end
					end)
				end
			end, esclib:GetMaterial("wrench.png"))

			context:AddButton(esclib.addon:Translate("phrase_ReturnDefault", add:GetLanguage()),function()
				esclib:ConfirmWindow(esclib.addon:Translate("phrase_AreYouSure"),esclib.addon:Translate("phrase_SureToReturn", add:GetLanguage()),function(res)
					if res then
						add:ReturnCustomSkinToDefault()
						if add.info.active_skin == "skin_custom" then
							settab:Remove()
						end
					end
				end)
			end)

			context:AddButton(esclib.addon:Translate("button_PrintToConsole", add:GetLanguage()),function()
				add:PrintSkin("skin_custom")
			end)

		end

		function lbutton:DoClick()
			if addon_active_skin == "skin_custom" then 
				self:DoRightClick()
				return 
			end
			addon_active_skin = "skin_custom"

			callback("skin",addon_active_skin)
		end

		return scroll

	end)
end)]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/cl_settings_menu.lua",[=[
local max = math.max


local function tablesAreEqual(table1, table2)
	for k, v in pairs(table1) do
		if type(v) ~= type(table2[k]) then return false end
		if istable(v) and istable(table2[k]) then
			if not tablesAreEqual(v, table2[k]) then
				return false
			end
		elseif table2[k] ~= v then
			return false
		end
	end

	for k, _ in pairs(table2) do
		if table1[k] == nil then
			return false
		end
	end

	return true
end

-------------
--# PANEL #--
-------------
local settab = settab or nil
function esclib:closesettings()
	if IsValid(settab) then
		settab:Remove()
		return true
	end
	return false
end

function esclib:opensettings(naddon, skip_anim)
	esclib:closesettings()

	local skin = esclib.addon:GetCurrentSkin()
	local clr = skin.colors
	local scrw, scrh = esclib.scrw, esclib.scrh
	local addons = esclib:GetAddons() or {}
	local c_addonpnl = nil
	local c_themepanel = nil

	local needaddon
	local needrestart = false

	if naddon then
		if not isstring(naddon) then
			naddon = tostring(naddon)
		end
		naddon = string.lower(naddon)
		
		if esclib:GetAddons()[naddon] then
			needaddon = true
		end
	end

	settab = vgui.Create("EditablePanel")
	if not skip_anim then
		settab:SetAlpha(0)
		settab:AlphaTo(255,esclib.addon:GetVar("animtime") or 0.1)
	else
		settab:SetAlpha(255)
	end
	settab:SetSize(scrw,scrh)
	settab:SetText("")
	settab:MakePopup()
	settab:SetKeyBoardInputEnabled(false)
	local draw_blur = esclib.addon:GetVar("drawblur")

	local setbutton = settab:Add("DButton")
	setbutton:SetSize(scrw,scrh)
	setbutton:SetText("")
	setbutton.Paint = nil

	if esclib.addon:GetVar("debug") then

		local offset = 5

		local text = "DEV MODE"
		local font = esclib:AdaptiveFont("esclib", 18, 500)
		local textw, texth = esclib.util:TextSize(text, font)
		local dbg_btn = setbutton:Add("esclib.button")
		dbg_btn:SetSize(textw+20, texth+5)
		dbg_btn:SetPos(offset, 5)
		dbg_btn:SetButtonText(text)
		dbg_btn:SetFont(font)
		dbg_btn:SetMouseInputEnabled(false)
		offset = offset + textw+25


		local text = "Fonts"
		font = esclib:AdaptiveFont("esclib", 18, 500)
		textw, texth = esclib.util:TextSize(text, font)

		dbg_btn = setbutton:Add("esclib.button")
		dbg_btn:SetSize(textw+20, texth+5)
		dbg_btn:SetPos(offset, 5)
		dbg_btn:SetButtonText(text)
		dbg_btn:SetFont(font)
		function dbg_btn:DoClick()
			local fonts = table.GetKeys(esclib.fonts.list)
			local count = #fonts
			if count < 1 then return end
			table.sort(fonts, function(a, b) return a:upper() < b:upper() end)

			local pnl = esclib:GeneratePopWindow(false)
			pnl:SetSize(esclib.scrw*0.7,esclib.scrh*0.8)
			pnl:SetPos(esclib.scrw*0.5 - pnl:GetWide()*0.5, esclib.scrh*0.5 - pnl:GetTall()*0.5)

			pnl:SetTitle(text.." ("..count..")")
			local content = pnl:GetContent()
			content:InvalidateParent()
			local scroll = content:Add("esclib.scrollpanel")
			scroll:SetSize(content:GetWide(),content:GetTall())


			local list = scroll:Add("DIconLayout")
			list:SetY(5)
			list:SetSize(content:GetWide(),content:GetTall()-10)
			list:SetSpaceY(5)
			list:SetBorder(esclib:AdaptiveSize(30))

			local adafont = esclib:AdaptiveFont("esclib", 20, 500)
			for id,font in pairs(fonts) do
				local text = "Preview 12345"
				local textw,texth = esclib.util:TextSize(text,font)

				local font_pnl = list:Add("DPanel")
				function font_pnl:Paint(w,h)
					draw.RoundedBox(0,0,0,w,h,clr.frame.accent)
				
					draw.SimpleText(id..". ["..font.."]",adafont, 5, 5, clr.frame.text_gray, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				end

				local textw2,texth2 = esclib.util:TextSize(id,adafont)
				font_pnl:SetSize(list:GetWide()-list:GetBorder()*2, max(texth+6,texth2+6)+20)

				local font_lbl = font_pnl:Add("DLabel")
				font_lbl:SetSize(font_pnl:GetWide()-15, font_pnl:GetTall())
				font_lbl:SetX(textw2+15)
				font_lbl:SetY(10)
				font_lbl:SetText(text)
				font_lbl:SetFont(font)
				font_lbl:SetColor(clr.frame.text_hover)
			end

		end
		offset = offset + textw+25
	end

	local main = vgui.Create("esclib.frame", settab)
	if needaddon then main:Hide() end
	main:SetSize(scrw*0.5,scrh*0.6)
	main:SetPos(scrw*0.5 - main:GetWide()*0.5, scrh*0.5 - main:GetTall()*0.5)
	main:SetIcon(esclib:GetMaterial("cog.png"))
	main:SetTitle(esclib.addon:Translate("tab_settings"))
	main:SetColorThink(true)
	main:SetAutoRestoreColor(true)
	function main:OnClose(callback)
		if IsValid(settab.c_themepanel) then settab.c_themepanel:Remove() end

		if IsValid(settab.c_addonpnl) then settab.c_addonpnl:Remove() end

		local animtime = esclib.addon:GetVar("animtime") or 0
		settab:AlphaTo(0,animtime,0,function()
			if callback then callback() end
			if IsValid(settab) then
				settab:Remove()
				return
			end
			if IsValid(main) then
				main:Remove()
			end
		end)
		gui.EnableScreenClicker(false)
	end
	function main:Close()
		self:OnClose()
		self:Remove()
	end

	local function settings_on_close_any(pnl)
		local animtime = skip_anim and 0 or (esclib.addon:GetVar("animtime") or 0)

		if IsValid(settab.c_themepanel) then
			if pnl ~= settab.c_themepanel then
				if settab.c_themepanel.OnClose then settab.c_themepanel:OnClose(self) end
			end
			settab.c_themepanel:AlphaTo(0,animtime,0,function()
				if IsValid(settab.c_themepanel) then settab.c_themepanel:Remove() end
			end)

			if IsValid(c_addonpnl) then
				c_addonpnl:Show()
				c_addonpnl:SetAlpha(0)
				c_addonpnl:AlphaTo(255,animtime)
			end
			return true
		end

		if IsValid(c_addonpnl) then
			if needaddon then
				main:Close()
				return
			end

			c_addonpnl:AlphaTo(0,animtime,0,function()
				c_addonpnl:Remove()
			end)
		end

		if not main:IsVisible() then
			main:Show()
			main:SetAlpha(0)
			main:AlphaTo(255,animtime)
		else
			main:Close()
		end

		return true
	end

	function setbutton:DoClick()
		if settings_on_close_any() then return end
		main:Close()
	end

	local content = main:GetContent()
	local scroll = content:Add("esclib.scrollpanel")
	scroll:SetSize(content:GetWide(),content:GetTall())

	local list = scroll:Add("DIconLayout")
	list:SetWide(content:GetWide())
	list:SetSpaceY(esclib:AdaptiveSize(10))
	list:SetSpaceX(list:GetSpaceY())
	list:SetBorder(esclib:AdaptiveSize(15))
	list:SetStretchHeight(true)

	local addon_list = {}
	for uid,addon in pairs(addons) do
		table.insert(addon_list, addon)
	end
	table.sort(addon_list, function(a,b)
		return a:GetSortOrder() < b:GetSortOrder()
	end)

	local total_height = 0
	for addon_num,add in ipairs(addon_list) do
		local uid = add.info.uid

		------------------
		--# ALL ADDONS #--
		------------------
		local name_font = esclib:AdaptiveFont("esclib", 24, 500)

		local addpan = list:Add("DButton")
		addpan:SetWide(content:GetWide()*0.25-list:GetBorder())
		addpan:SetTall(addpan:GetWide()+draw.GetFontHeight(name_font)+esclib:AdaptiveSize(20))
		addpan:SetText("")

		total_height = total_height + addpan:GetTall() + list:GetSpaceY()

		local drawicon = false
		if type((add.info.thumbnail or "")) == "IMaterial" then
			drawicon = true
		end

		local version = string.format("%s v%s", add:GetBranch() or "", add:GetVersion() or "")
		local version_wide, version_height = esclib.util:TextSize(version, esclib:AdaptiveFont("esclib", 16, 500))

		local font = esclib:AdaptiveFont("esclib", 16, 500)
		function addpan:Paint(w,h)
			local hovered = self:IsHovered()
			draw.RoundedBox(8, 0, 0, w, h, hovered and add.info.color or clr.button.hover)
			draw.RoundedBox(6, 2, 2, w - 4, h - 4, hovered and clr.frame.bg or clr.button.main)

			--version
			draw.SimpleText(version, font, w-version_wide-15, 10, clr.frame.text)

			if hovered then
				local aclr = table.Copy(add.info.color)
				aclr.a = 50
				main:SetTargetGradientColor(aclr)
			end
		end

		local icon_pnl = addpan:Add("DPanel")
		icon_pnl:Dock(TOP)
		local margin = esclib:AdaptiveSize(5)
		icon_pnl:SetTall(addpan:GetWide()-margin*2)
		icon_pnl:DockMargin(margin,margin,margin,margin)
		icon_pnl:SetMouseInputEnabled(false)
		local poly = nil
		function icon_pnl:Paint(w,h)
			esclib.draw:Mask(function() --draw poly
				if not poly then
					poly = esclib.util:PrecacheRoundedPoly(0, 0, w, h, 6, 3)
				end
				draw.NoTexture();
				surface.SetDrawColor( color_white )
				surface.DrawPoly( poly )
			end, 
			function() --draw main
				if drawicon then
					esclib.draw:Material(0,0,w,w,clr.default.white , add.info.thumbnail)
				else
					draw.RoundedBox(0,0,0, w, w, clr.frame.text)
				end
			end,false)

			esclib.draw:ShadowText(version, font, w-version_wide-15, 10, clr.default.white)
		end

		local info_pnl = addpan:Add("DPanel")
		info_pnl:Dock(FILL)
		info_pnl:SetMouseInputEnabled(false)
		function info_pnl:Paint(w,h)
			draw.SimpleText(add.info.name, name_font, w*0.5-2, h*0.5-3, clr.frame.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-------------------
		--# EDIT ADDONS #--
		-------------------
		-- removed: cur_realm, cur_sub_realm, tabnames (handled by panel)
		local function open_addon_edit()
			main:Hide()

			if IsValid(c_addonpnl) then c_addonpnl:Remove() end
			c_addonpnl = vgui.Create("esclib.addon_settings_panel",settab)
			settab.c_addonpnl = c_addonpnl
			c_addonpnl:SetPos(scrw*0.5 - c_addonpnl:GetWide()*0.5, scrh*0.5 - c_addonpnl:GetTall()*0.5)
			if c_addonpnl.SetCloseHandler then
				c_addonpnl:SetCloseHandler(function(pnl)
					settings_on_close_any(pnl)
				end)
			end
			c_addonpnl:Setup(add, addon_list, settab)
		end

		if needaddon then
			if uid == naddon then
				open_addon_edit()
			end
		end

		function addpan:DoClick()
			open_addon_edit()
		end
	end
end

concommand.Add("esettings",function(ply,cmd,args)
	if table.IsEmpty(args) then
		esclib:opensettings()
		return
	end

	esclib:opensettings(args[1])
end)

hook.Add("OnPlayerChat","esclib.hook.open_settings",function(ply,text,isteam,isplydead)
	if ply ~= LocalPlayer() then return end
	if text == "!esettings" then
		RunConsoleCommand("esettings")
		return true
	end
end)]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/sh_settings_typemeta.lua",[=[
local gsub = string.gsub

esclib.allowed_settings_types = esclib.allowed_settings_types or {}
esclib.settings_shared_funcs = esclib.settings_shared_funcs or {}

local function Capitalize(str)
	return (gsub(str, "^%l", string.upper))
end


local TYPE_META = {}
-- TYPE_META["__index"] = TYPE_META

function TYPE_META:Require(var, is_soft)

	if isfunction(is_soft) then
		self[var] = function(var_meta, ...)
			esclib:SafeMerge(self, var_meta, true)
			var_meta[var] = is_soft(self, ...)
			return var_meta
		end
	else
		local var_name = tostring(var)
		local func_name = string.format("Set%s",Capitalize(var_name))
		self[func_name] = function(var_meta, var)
			var_meta[var_name] = var
			return var_meta
		end

		if is_soft then
			table.insert(self["secondary_vars"], var_name)
		else
			table.insert(self["important_vars"], var_name)
		end
	end
end

function TYPE_META:SoftRequire(var)
	self:Require(var, true)
end

function esclib:RegisterSettingsType(name)
	local new_type = {}
	new_type["important_vars"] = {}
	new_type["secondary_vars"] = {}

	esclib:SafeMerge(new_type, TYPE_META, true)

	self.allowed_settings_types[name] = new_type
	return new_type
end

------------------------
--# SHARED FUNCTIONS #--
------------------------
local function tablesAreEqual(table1, table2)
	for k, v in pairs(table1) do
		if type(v) ~= type(table2[k]) then return false end
		if istable(v) and istable(table2[k]) then
			if not tablesAreEqual(v, table2[k]) then
				return false
			end
		elseif table2[k] ~= v then
			return false
		end
	end

	for k, _ in pairs(table2) do
		if table1[k] == nil then
			return false
		end
	end

	return true
end

function esclib.settings_shared_funcs.VarsIsEqual(var1, var2)
	if type(var1) ~= type(var2) then return false end
	if istable(var1) and istable(var2) then return tablesAreEqual(var1, var2) end
	return var1 == var2
end
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual

function esclib.settings_shared_funcs.SharedDoRightClick(self, settab, name, addon, varid, varc, def_val, callback)
	local clr = esclib.addon:GetColors()
	local context = settab:Add("esclib.contextmenu")
	local mx, my = input.GetCursorPos()
	context:SetPosClamped(mx+5,my+5)
	context:AddHeader(name)

	context:AddSeparator()

	local edit_text = esclib.addon:Translate("button_Edit", addon:GetLanguage())
	context:AddButton(edit_text, function()
		self:DoClick()
	end, esclib:GetMaterial("wrench.png"))

	if def_val ~= nil then
		local set_default = esclib.addon:Translate("phrase_ReturnDefault", addon:GetLanguage())
		local vars_equal = VarsIsEqual(def_val, varc.value)

		local btn = context:AddButton(set_default, function()
			if istable(def_val) then
				varc.value = table.Copy(def_val)
			else
				varc.value = def_val
			end
			callback(varid,varc.value)
		end, esclib:GetMaterial("revert.png"))

		if vars_equal then
			btn:SetMouseInputEnabled(false)
			btn:SetTextColor(clr.button.text_gray)
		end
	end

	context:SetZPos(10)
	return context
end

function esclib.settings_shared_funcs.draw_bg(w,h,hovered,clr, is_changed)
	if is_changed then
		draw.RoundedBox(8,0,0,w,h, clr.button.discard)
		draw.RoundedBox(6,2,2,w-4,h-4,hovered and clr.button.hover or clr.button.main)
	else
		draw.RoundedBox(8,0,0,w,h,clr.button.hover)
		draw.RoundedBox(6,2,2,w-4,h-4,hovered and clr.button.hover or clr.button.main)
	end
end]=])

