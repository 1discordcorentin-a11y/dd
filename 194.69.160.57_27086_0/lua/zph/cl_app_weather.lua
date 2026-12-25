-- oink.industries
-- lua source: lua/zph/cl_app_weather.lua
-- Погода iPhone: вигадана, але однакова весь день і для всіх гравців, бо залежить лише від дати й мапи
local UI = ZPH.UI
local S = ZPH.S

local BASE = { -3, -2, 3, 11, 18, 21, 24, 23, 17, 10, 4, -1 } -- середня денна температура за місяцями
local WHITE = Color(255, 255, 255)
local WHITE2 = Color(255, 255, 255, 170)
local LINE = Color(255, 255, 255, 50)

local function Rng(key)
	local s = (tonumber(util.CRC(key)) or 1) % 2147483646 + 1
	return function()
		s = (s * 16807) % 2147483647
		return (s - 1) / 2147483646
	end
end

local function MapName()
	local m = string.gsub(game.GetMap() or "city", "^%a%a_", "")
	m = string.gsub(m, "[_%-]", " ")
	return (string.gsub(m, "(%a)([%w]*)", function(a, b) return string.upper(a) .. b end))
end

local KINDS = {
	clear = { "Clear", "Sunny" }, partly = { "Partly Cloudy", "Partly Cloudy" }, cloudy = { "Cloudy", "Cloudy" },
	rain = { "Rain", "Rain" }, snow = { "Snow", "Snow" }, storm = { "Thunderstorm", "Thunderstorm" }, fog = { "Fog", "Fog" },
}

-- Один день: той самий результат за тією самою датою і мапою
local function Day(t)
	local y, m, d = t.year, t.month, t.day
	local r = Rng(string.format("zph_weather_%d_%d_%d_%s", y, m, d, game.GetMap() or ""))
	local high = BASE[m] + (r() * 10 - 5)
	local low = high - (4 + r() * 6)
	local roll = r()
	local kind
	if roll < 0.32 then kind = "clear"
	elseif roll < 0.58 then kind = "partly"
	elseif roll < 0.74 then kind = "cloudy"
	elseif roll < 0.9 then kind = high < 1 and "snow" or "rain"
	elseif roll < 0.95 then kind = high > 14 and "storm" or "cloudy"
	else kind = "fog" end
	local info = {
		y = y, m = m, d = d, high = math.Round(high), low = math.Round(low), kind = kind,
		wind = math.Round(4 + r() * 26), humidity = math.Round(35 + r() * 55), uv = math.Round(math.Clamp((high + 4) / 3.2, 0, 11) * (kind == "clear" and 1 or 0.6)),
		visibility = math.Round(kind == "fog" and (1 + r() * 2) or (9 + r() * 22)), rainChance = (kind == "rain" or kind == "storm" or kind == "snow") and math.Round(40 + r() * 55) or math.Round(r() * 25),
		sunrise = 7 + math.cos((m - 6.5) / 6 * math.pi) * -1.8, sunset = 18 + math.cos((m - 6.5) / 6 * math.pi) * 2.7,
		hourKinds = {},
	}
	for h = 0, 23 do
		local hr = r()
		local hk = kind
		if hr > 0.82 then
			if kind == "clear" then hk = "partly"
			elseif kind == "partly" then hk = hr > 0.92 and "cloudy" or "clear"
			elseif kind == "rain" or kind == "snow" then hk = "cloudy"
			elseif kind == "cloudy" then hk = "partly" end
		end
		info.hourKinds[h] = hk
	end
	return info
end

local function HourTemp(day, h)
	-- найхолодніше о п'ятій ранку, найтепліше о третій дня
	local k = (math.cos((h - 15) / 24 * 2 * math.pi) + 1) / 2
	return day.low + (day.high - day.low) * k
end

local function DayAfter(n)
	local t = os.date("*t")
	return os.date("*t", os.time({ year = t.year, month = t.month, day = t.day + n, hour = 12 }))
end

-- ===== Значки погоди =====
local function Sun(x, y, r)
	for i = 0, 7 do
		local a = i * math.pi / 4
		UI.Line(x + math.cos(a) * r * 1.3, y + math.sin(a) * r * 1.3, x + math.cos(a) * r * 1.7, y + math.sin(a) * r * 1.7, math.max(2, r * 0.2), Color(255, 214, 50))
	end
	UI.Circle(x, y, r, Color(255, 204, 40), 20)
end

local function Moon(x, y, r, bg)
	UI.Circle(x, y, r, Color(240, 240, 250), 20)
	UI.Circle(x + r * 0.55, y - r * 0.3, r * 0.85, bg or Color(16, 28, 66), 20)
end

local function Cloud(x, y, r, col)
	col = col or WHITE
	UI.Circle(x - r * 0.65, y + r * 0.15, r * 0.55, col, 16)
	UI.Circle(x, y - r * 0.15, r * 0.78, col, 18)
	UI.Circle(x + r * 0.7, y + r * 0.2, r * 0.5, col, 16)
	draw.RoundedBox(r * 0.3, x - r * 1.15, y + r * 0.05, r * 2.3, r * 0.62, col)
end

local function WIcon(kind, x, y, s, night)
	local r = s * 0.5
	if kind == "clear" then
		if night then Moon(x, y, r * 0.75, Color(40, 60, 110)) else Sun(x, y, r * 0.55) end
	elseif kind == "partly" then
		if night then Moon(x + r * 0.35, y - r * 0.35, r * 0.5, Color(40, 60, 110)) else Sun(x + r * 0.35, y - r * 0.3, r * 0.4) end
		Cloud(x - r * 0.1, y + r * 0.2, r * 0.6)
	elseif kind == "cloudy" then
		Cloud(x, y, r * 0.7, Color(225, 230, 238))
	elseif kind == "rain" or kind == "storm" then
		Cloud(x, y - r * 0.2, r * 0.65, Color(220, 225, 235))
		for i = -1, 1 do
			UI.Line(x + i * r * 0.42, y + r * 0.42, x + i * r * 0.42 - r * 0.12, y + r * 0.78, math.max(2, r * 0.11), Color(96, 180, 255))
		end
		if kind == "storm" then
			UI.Line(x + r * 0.05, y + r * 0.25, x - r * 0.12, y + r * 0.58, math.max(2, r * 0.13), Color(255, 214, 50))
			UI.Line(x - r * 0.12, y + r * 0.58, x + r * 0.1, y + r * 0.58, math.max(2, r * 0.13), Color(255, 214, 50))
			UI.Line(x + r * 0.1, y + r * 0.58, x - r * 0.06, y + r * 0.92, math.max(2, r * 0.13), Color(255, 214, 50))
		end
	elseif kind == "snow" then
		Cloud(x, y - r * 0.2, r * 0.65, Color(225, 230, 238))
		for i = -1, 1 do UI.Circle(x + i * r * 0.42, y + r * 0.62 + (i == 0 and r * 0.14 or 0), r * 0.1, WHITE, 10) end
	else
		for i = -1, 1 do
			UI.Line(x - r * 0.7, y + i * r * 0.32, x + r * 0.7, y + i * r * 0.32, math.max(2, r * 0.13), Color(225, 230, 238, 220))
		end
	end
end

-- ===== Фон за станом і порою дня =====
local BG = {
	day = { clear = { Color(62, 136, 222), Color(142, 196, 240) }, partly = { Color(70, 126, 200), Color(150, 186, 226) }, cloudy = { Color(96, 116, 142), Color(150, 164, 180) },
		rain = { Color(68, 84, 110), Color(112, 128, 150) }, snow = { Color(112, 132, 160), Color(178, 192, 210) }, storm = { Color(46, 52, 74), Color(84, 88, 112) }, fog = { Color(128, 140, 152), Color(176, 184, 192) } },
	night = { clear = { Color(10, 18, 48), Color(34, 52, 96) }, partly = { Color(16, 26, 58), Color(46, 62, 102) }, cloudy = { Color(28, 34, 50), Color(58, 66, 84) },
		rain = { Color(20, 26, 42), Color(48, 56, 76) }, snow = { Color(34, 42, 64), Color(72, 84, 110) }, storm = { Color(14, 16, 30), Color(38, 40, 60) }, fog = { Color(38, 42, 52), Color(70, 74, 84) } },
}

local function Glass(w, h, r)
	UI.Glass(0, 0, w, h, r or S(20), { tint = Color(40, 60, 100, 46), rim = Color(255, 255, 255, 36), noShadow = true, solid = Color(30, 40, 66, 130) })
end

local function FmtHour(v)
	local h = math.floor(v)
	return string.format("%02d:%02d", h, math.floor((v - h) * 60))
end

ZPH.RegisterApp("weather", {
	name = "Weather", icon = "sun", asset = "zph/apps/ic_weather.png",
	c1 = Color(90, 170, 245), c2 = Color(30, 100, 215),
	build = function(root)
		local now = os.date("*t")
		local today = Day(now)
		local isNight = now.hour + now.min / 60 < today.sunrise or now.hour + now.min / 60 > today.sunset
		local kind = today.hourKinds[now.hour]
		local pal = (isNight and BG.night or BG.day)[kind] or BG.day.clear
		root.Paint = function(s, w, h) UI.GradV(0, 0, w, h, pal[1], pal[2], 48) end
		root.WeatherToday = today

		local scroll = UI.Scroll(root)
		scroll:Dock(FILL)
		scroll:DockMargin(S(14), 0, S(14), 0)

		local temp = math.Round(HourTemp(today, now.hour))
		local head = vgui.Create("DPanel", scroll)
		head:Dock(TOP)
		head:SetTall(S(226))
		head.Paint = function(s, w, h)
			draw.SimpleText("MY LOCATION", "ZPH.cap", w / 2, S(12), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(UI.Trunc(MapName(), "ZPH.xl", w - S(30)), "ZPH.xl", w / 2, S(40), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(temp .. "°", "ZPH.clock", w / 2 + S(12), S(112), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(KINDS[kind][isNight and 1 or 2], "ZPH.mdb", w / 2, S(176), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("H:" .. today.high .. "°  L:" .. today.low .. "°", "ZPH.mdb", w / 2, S(202), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- ===== Погодинно: тягнути вбік або колесом =====
		local hours = {}
		for i = 0, 23 do
			local h = (now.hour + i) % 24
			local info = i + now.hour >= 24 and Day(DayAfter(1)) or today
			local night = h + 0.5 < info.sunrise or h + 0.5 > info.sunset
			hours[#hours + 1] = { label = i == 0 and "Now" or string.format("%02d", h), kind = info.hourKinds[h], temp = math.Round(HourTemp(info, h)), night = night }
		end
		local hourly = vgui.Create("DPanel", scroll)
		hourly:Dock(TOP)
		hourly:SetTall(S(160))
		hourly:DockMargin(0, 0, 0, S(12))
		hourly.ZPH_NoSwipe = true
		hourly.OffX = 0
		local cell = S(60)
		local function Clamp(s) s.OffX = math.Clamp(s.OffX, 0, math.max(0, #hours * cell + S(16) - s:GetWide())) end
		hourly.Paint = function(s, w, h)
			Glass(w, h)
			draw.SimpleText("Hourly forecast. " .. KINDS[kind][isNight and 1 or 2] .. " now.", "ZPH.xs", S(14), S(20), WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(LINE)
			surface.DrawRect(S(14), S(38), w - S(14), 1)
			for i, e in ipairs(hours) do
				local x = S(8) + (i - 0.5) * cell - s.OffX
				if x > -cell and x < w + cell then
					draw.SimpleText(e.label, "ZPH.xs", x, S(60), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					WIcon(e.kind, x, S(96), S(32), e.night)
					draw.SimpleText(e.temp .. "°", "ZPH.mdb", x, S(136), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end
		hourly.OnMousePressed = function(s)
			local mx = s:CursorPos()
			s.Drag = true
			s.DragX = mx
			s.DragOff = s.OffX
		end
		hourly.OnMouseReleased = function(s) s.Drag = false end
		hourly.Think = function(s)
			if not s.Drag then return end
			if not input.IsMouseDown(MOUSE_LEFT) then s.Drag = false return end
			local mx = s:CursorPos()
			s.OffX = s.DragOff - (mx - s.DragX)
			Clamp(s)
		end
		hourly.OnZPHWheel = function(s, dir)
			s.OffX = s.OffX + dir * cell * 2
			Clamp(s)
			return true
		end

		-- ===== На 10 днів =====
		local days = {}
		local low, high = math.huge, -math.huge
		for i = 0, 9 do
			local t = DayAfter(i)
			local info = Day(t)
			info.name = i == 0 and "Today" or os.date("%a", os.time({ year = t.year, month = t.month, day = t.day, hour = 12 }))
			days[#days + 1] = info
			low = math.min(low, info.low)
			high = math.max(high, info.high)
		end
		local ten = vgui.Create("DPanel", scroll)
		ten:Dock(TOP)
		ten:SetTall(S(46) + #days * S(52))
		ten:DockMargin(0, 0, 0, S(12))
		ten.Paint = function(s, w, h)
			Glass(w, h)
			UI.Icon("calendar", S(24), S(22), S(16), WHITE2, S(2))
			draw.SimpleText("10-DAY FORECAST", "ZPH.cap", S(38), S(22), WHITE2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local barX, barW = w * 0.5, w * 0.28
			for i, d in ipairs(days) do
				local y = S(46) + (i - 1) * S(52)
				surface.SetDrawColor(LINE)
				surface.DrawRect(S(14), y, w - S(28), 1)
				local cy = y + S(26)
				draw.SimpleText(d.name, "ZPH.mdb", S(14), cy, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				WIcon(d.kind, w * 0.27, cy, S(30), false)
				draw.SimpleText(d.low .. "°", "ZPH.mdb", barX - S(8), cy, WHITE2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				draw.SimpleText(d.high .. "°", "ZPH.mdb", w - S(14), cy, WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				local bh = S(5)
				draw.RoundedBox(bh / 2, barX, cy - bh / 2, barW, bh, Color(255, 255, 255, 45))
				local span = math.max(1, high - low)
				local x0 = barX + (d.low - low) / span * barW
				local x1 = barX + (d.high - low) / span * barW
				draw.RoundedBox(bh / 2, x0, cy - bh / 2, math.max(bh, x1 - x0), bh, d.high > 15 and Color(255, 186, 60) or Color(108, 210, 200))
			end
		end

		-- ===== Плитки =====
		local tiles = {
			{ "UV INDEX", tostring(today.uv), today.uv <= 2 and "Low" or (today.uv <= 5 and "Moderate" or (today.uv <= 7 and "High" or "Very High")) },
			{ "WIND", today.wind .. " km/h", today.wind > 22 and "Windy today" or "Light breeze" },
			{ "SUNRISE", FmtHour(today.sunrise), "Sunset " .. FmtHour(today.sunset) },
			{ "PRECIPITATION", today.rainChance .. "%", "Chance today" },
			{ "HUMIDITY", today.humidity .. "%", "Dew point " .. math.Round(temp - (100 - today.humidity) / 5) .. "°" },
			{ "VISIBILITY", today.visibility .. " km", today.visibility < 5 and "Low visibility" or "Clear view" },
		}
		local rows = math.ceil(#tiles / 2)
		local grid = vgui.Create("DPanel", scroll)
		grid:Dock(TOP)
		grid:SetTall(rows * S(132))
		grid:DockMargin(0, 0, 0, S(14))
		grid.Paint = UI.Nop
		for i, t in ipairs(tiles) do
			local tile = vgui.Create("DPanel", grid)
			tile.PerformLayout = function(s)
				local cw = (grid:GetWide() - S(12)) / 2
				s:SetPos(((i - 1) % 2) * (cw + S(12)), math.floor((i - 1) / 2) * S(132))
				s:SetSize(cw, S(120))
			end
			tile.Paint = function(s, w, h)
				Glass(w, h)
				draw.SimpleText(t[1], "ZPH.cap", S(14), S(20), WHITE2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(t[2], "ZPH.xl", S(14), S(58), WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(UI.Trunc(t[3], "ZPH.xs", w - S(24)), "ZPH.xs", S(14), S(96), WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end,
})

