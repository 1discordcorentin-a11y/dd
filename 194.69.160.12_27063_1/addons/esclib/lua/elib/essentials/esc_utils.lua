-- oink.industries
-- lua source: addons/esclib/lua/elib/essentials/esc_utils.lua
esclib.util = {}

local sin = math.sin
local cos = math.cos
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs

--Do it once
if not esclib.scrw or not esclib.scrh then
	esclib.scrw = ScrW()
	esclib.scrh = ScrH()
end

hook.Add("OnScreenSizeChanged", "esclib.onscreenchange", function(oldw, oldh)
	esclib.scrw = ScrW()
	esclib.scrh = ScrH()
end)

function esclib.util:TextOnBG(bgCol, col_white, col_black)
	return (((bgCol.r + bgCol.g + bgCol.b) / 3 >= 127) and col_white or col_black)
end

function esclib.util.GetTextSize(txt,font)
	surface.SetFont(font)
	local x, y = surface.GetTextSize(txt)
	return {w = x, h = y}
end

function esclib.util:TextSize(txt,font)
	surface.SetFont(font)
	return surface.GetTextSize(txt)
end

--fast function, but can be less accurate
function esclib.util:TextCut(text,font,maxw, add_symbol)
	if not text then return end
	local add_symbol = add_symbol or ""

	local textw,texth = esclib.util:TextSize(text,font)
	if textw <= maxw then return text end

	local len = string.len( text )

	local to_cut = math.Clamp(math.ceil((textw-maxw)/(textw/len)), 0, len )

	return string.sub( text, 1, len-to_cut )..add_symbol
end

function esclib.util:TextCutAccurate(text,font,maxw,add_symbol)
	if not text then return end
	local add_symbol = add_symbol or ""

	local textw_max,_ = esclib.util:TextSize(text,font)
	if textw_max <= maxw then return text end

	local text_cutted = text
	for i = string.len(text), 1, -1 do
		text_cutted = string.sub( text, 1, i )
		local textw,_ = esclib.util:TextSize(text_cutted,font)
		if textw <= maxw then
			break
		end
	end

	return text_cutted..add_symbol
end

function esclib.util:Round(x)
	return x>=0 and math.floor(x+0.5) or math.ceil(x-0.5)
end

function esclib.util:NiceTime(time, bHours, bMinutes, bSeconds, bMilliseconds, try_language)
	local time = string.FormattedTime( time )
	local result = ""

	local hours, bHours 	= time.h, ((bHours == nil) or bHours)
	local minutes, bMinutes = time.m, ((bMinutes == nil) or bMinutes)
	local seconds, bSeconds = time.s, ((bSeconds == nil) or bSeconds)
	local milliseconds, bMilliseconds = time.ms, (bMilliseconds)

	if (not bHours) then minutes = minutes + (hours * 60) end
	if (not bHours) and (not bMinutes) then seconds = seconds + (minutes * 60) end
	if (not bHours) and (not bMinutes) and (not bSeconds) then milliseconds = milliseconds + (seconds * 1000) end

	if bHours then
		result = result..string.format("%d%s ", hours, esclib.addon:Translate("char_hours", try_language))
	end
	if bMinutes then
		result = result..string.format("%d%s ", minutes, esclib.addon:Translate("char_minutes", try_language))
	end
	if bSeconds then
		result = result..string.format("%d%s ", seconds, esclib.addon:Translate("char_seconds", try_language))
	end
	if bMilliseconds then
		result = result..string.format("%d%s ", milliseconds, esclib.addon:Translate("char_milliseconds", try_language))
	end

	return result
end

function esclib.util:NumberLimit(number, min, max, str_format)
	local res = number

	if number >= max then
		res = string.format(str_format or "%d+", max-1 )
	elseif number < min then
		res = string.format(str_format or "<%d", min )
	end

	return res
end

--https://gist.github.com/theawesomecoder61/d2c3a3d42bbce809ca446a85b4dda754
function esclib.util.PrecacheArc(cx,cy,radius,thickness,startang,endang,roughness, rote)
	local triarc = {}
	local deg2rad = math.pi / 180
	local rote = rote or 0
	
	-- Correct start/end ang
	local startang,endang = startang or 0, endang or 0
	local bClockwise = (startang < endang)
	startang = startang + rote
	endang = endang + rote
	if bClockwise then
		local temp = startang
		startang = endang
		endang = temp
		temp = nil
	elseif (startang > endang) then 
		local temp = startang
		startang = endang
		endang = temp
		temp = nil
	end
	
	
	-- Define step
	local roughness = max(roughness or 1, 1)
	local step = roughness
	if bClockwise then
		step = math.abs(roughness) * -1
	end
	
	
	-- Create the inner circle's points.
	local inner = {}
	local r = radius - thickness
	for deg=startang, endang, step do
		local rad = deg2rad * deg
		table.insert(inner, {
			x=cx+(cos(rad)*r),
			y=cy+(sin(rad)*r)
		})
	end
	
	
	-- Create the outer circle's points.
	local outer = {}
	for deg=startang, endang, step do
		local rad = deg2rad * deg
		table.insert(outer, {
			x=cx+(cos(rad)*radius),
			y=cy+(sin(rad)*radius)
		})
	end
	
	
	-- Triangulize the points.
	for tri=1,#inner*2 do -- twice as many triangles as there are degrees.
		local p1,p2,p3
		p1 = outer[floor(tri/2)+1]
		p3 = inner[floor((tri+1)/2)+1]
		if tri%2 == 0 then --if the number is even use outer.
			p2 = outer[floor((tri+1)/2)]
		else
			p2 = inner[floor((tri+1)/2)]
		end
	
		table.insert(triarc, {p1,p2,p3})
	end
	
	-- Return a table of triangles to draw.
	return triarc
	
end

function esclib.util:HexToColor(hex, alpha)
	hex = hex:gsub("#","")
    return Color ( tonumber("0x" .. hex:sub(1,2)), tonumber("0x" .. hex:sub(3,4)), tonumber("0x" .. hex:sub(5,6)), alpha or 255 )
end


esclib.restricted_chars = {
	["\\"] = true,
	["/"] = true,
	[":"] = true,
	["*"] = true,
	["?"] = true,
	['"'] = true,
	["'"] = true,
	["<"] = true,
	[">"] = true,
	["|"] = true,
	["CON"] = true,
	["PRN"] = true,
	["AUX"] = true,
	["NUL"] = true,
	["COM"] = true,
	["LPT"] = true,
}

function esclib.util:IsRestrictedChar(strs)
	return esclib.restricted_chars[strs or ""]
end

function esclib.util:TruncateStr(str, maxLength)
	if #str > maxLength then str = str:sub(1, maxLength-3) .. "..." end
	return str
end


local function tablesAreEqual(table1, table2)
	if table1 == table2 then return true end
	if type(table1) ~= "table" or type(table2) ~= "table" then return false end
	
	for k, v in pairs(table1) do
		if type(v) ~= type(table2[k]) then return false end
		if type(v) == "table" and type(table2[k]) == "table" then
			if not tablesAreEqual(v, table2[k]) then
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

local function VarsIsEqual(var1, var2)
	if type(var1) ~= type(var2) then return false end
	if type(var1) == "table" and type(var2) == "table" then return tablesAreEqual(var1, var2) end
	return var1 == var2
end

function esclib.util:IsValuesEqual(var1, var2)
	return VarsIsEqual(var1, var2)
end

function esclib.util:ColorMean(...)
	local values = {...}
	local count = #values
	if count < 1 then return end

	local r, g, b, a = 0, 0, 0, 0
	for _,v in ipairs(values) do
		r = r + v.r
		g = g + v.g
		b = b + v.b
		a = a + v.a
	end

	return Color(r/count, g/count, b/count, a/count)
end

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

    -- Top-left corner
    addCorner(x + radius, y + radius, 180)
    -- Top-right corner
    addCorner(x + w - radius, y + radius, 270)
    -- Bottom-right corner
    addCorner(x + w - radius, y + h - radius, 0)
    -- Bottom-left corner
    addCorner(x + radius, y + h - radius, 90)

    return poly
end

--this function mutates from
--example: esclib.print(esclib.util:ColorLerp(0.5, Color(255,255,255), Color(0,0,0)))
function esclib.util:ColorLerp(frac, from, to, fast_alpha)
	assert(IsColor(from), "'from' must be color")
	assert(IsColor(to), "'to' must be color")

	from.r = Lerp(frac, from.r, to.r)
	from.g = Lerp(frac, from.g, to.g)
	from.b = Lerp(frac, from.b, to.b)
	from.a = Lerp(fast_alpha and 1 or frac, from.a, to.a)

	return from
end

function esclib.util:ColorDiff(clr1, clr2)
	assert(IsColor(clr1), "'clr1' must be color")
	assert(IsColor(clr2), "'clr2' must be color")

	local dif = abs(clr1.r - clr2.r)
	dif = dif + abs(clr1.g - clr2.g)
	dif = dif + abs(clr1.b - clr2.b)
	dif = dif + abs(clr1.a - clr2.a)

	return dif
end

local Ambilight = {}
Ambilight.__index = Ambilight

function esclib.util:PrechacheAmbilight(rounding, colors, speed, radius_multiplier, initial_angle)
    local instance = setmetatable({}, Ambilight)
    
    instance.colors = colors or {
        Color(255,215,130),
        Color(0,255,136),
        Color(82,82,255),
        Color(255,102,82)
    }
    instance.colors_count = #instance.colors
    instance.speed = speed or 2
    instance.grad_mat = esclib:GetMaterial("radial_gradient.png")
    instance.poly = nil
	instance.rounding = rounding or 16
	instance.radius_multiplier = radius_multiplier or 1
	instance.initial_angle = initial_angle or 0
	
    
    return instance
end

function Ambilight.DrawMask(self, x, y, w, h)
    if not self.poly then
        self.poly = esclib.util:PrecacheRoundedPoly(x, y, w, h, self.rounding, 6)
    end
    draw.NoTexture()
    surface.SetDrawColor(color_white)
    surface.DrawPoly(self.poly)
end

function Ambilight.DrawContent(self, x, y, w, h)
    local time = CurTime() * self.speed
    local radius = math.max(w, h) * self.radius_multiplier
	local t = math.max(w,h)
    
    for i = 1, self.colors_count do
        local angle = self.initial_angle + time + math.pi * 2 * (i-1) / self.colors_count
        local mx = x + w*0.5 + math.cos(angle) * w*0.5
        local my = y + h*0.5 + math.sin(angle) * h*0.5
        
        esclib.draw:MaterialCentered(mx, my, radius, self.colors[i], self.grad_mat)
    end
end

function Ambilight:Draw(x,y,w, h)
    esclib.draw:Mask(
        self.DrawMask,
        self.DrawContent,
        false, nil, self, x, y, w, h
    )
end

-- Ambilight test
-- if IsValid(tests) then tests:Remove() end
-- tests = vgui.Create("DPanel")
-- tests:SetSize(500,500)
-- tests:Center()
-- tests:NoClipping(true)

-- local colors = {
-- 	Color(0,0,255),
--     Color(0,255,213),
-- }
-- local ambilight = esclib.util:PrechacheAmbilight(16, colors, 1, 2)
-- function tests:Paint(w,h)
-- 	-- esclib.draw:Mask(draw_mask, draw_paint, false,nil, w,h)
-- 	ambilight:Draw(w,h)

-- 	draw.RoundedBox(ambilight.rounding, 2, 2, w-4, h-4, Color(13,13,13,252))
-- end


