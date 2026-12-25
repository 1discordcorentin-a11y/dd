-- oink.industries
-- lua source: lua/zph/cl_app_utils.lua
-- Утиліти iPhone у папці Utilities: Compass, Measure, Level. Працюють від погляду гравця в грі.
-- 1 юніт = 1.905 см, як у спідометрі jftWHEELIE. Північ карти - вісь +Y (так заведено в Hammer).
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local M_PER_UNIT = 0.01905
local RED, GREEN, YELLOW = Color(255, 59, 48), Color(48, 209, 88), Color(255, 214, 10)
local WHITE, DIM, FAINT = Color(255, 255, 255), Color(152, 152, 160), Color(255, 255, 255, 60)

-- риска без заокруглених кінців: їх на циферблаті сотні
local function Tick(x1, y1, x2, y2, t, col)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 0.01 then return end
	local nx, ny = -dy / len * t / 2, dx / len * t / 2
	-- після тексту на поверхні лишається текстура шрифту
	draw.NoTexture()
	surface.SetDrawColor(col)
	UI.PolyAny({ { x = x1 + nx, y = y1 + ny }, { x = x2 + nx, y = y2 + ny }, { x = x2 - nx, y = y2 - ny }, { x = x1 - nx, y = y1 - ny } })
end

local function Heading()
	local ply = LocalPlayer()
	if not IsValid(ply) then return 0 end
	-- рискання 90 = +Y = північ, і за годинниковою стрілкою кут росте
	return (90 - ply:EyeAngles().y) % 360
end

local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local function DirName(h) return DIRS[math.floor((h + 22.5) % 360 / 45) + 1] end

local function Meters(u) return u * M_PER_UNIT end

local function FmtLen(m, feet)
	if feet then
		local ft = m / 0.3048
		if ft < 10 then return string.format("%.1f ft", ft) end
		return string.format("%d ft", math.floor(ft + 0.5))
	end
	if m < 1 then return string.format("%d cm", math.floor(m * 100 + 0.5)) end
	if m < 100 then return string.format("%.2f m", m) end
	return string.format("%d m", math.floor(m + 0.5))
end

-- ===== Compass =====
local CP = { shown = nil, lock = nil }

local function Dial(cx, cy, r, rot, lock, heading)
	draw.NoTexture()
	for i = 0, 179 do
		local deg = i * 2
		local a = math.rad(deg - rot - 90)
		local major = deg % 30 == 0
		local mid = deg % 10 == 0
		local r0 = r - (major and S(22) or (mid and S(16) or S(10)))
		local col = deg == 0 and RED or (major and WHITE or (mid and Color(255, 255, 255, 190) or Color(255, 255, 255, 100)))
		Tick(cx + math.cos(a) * r0, cy + math.sin(a) * r0, cx + math.cos(a) * r, cy + math.sin(a) * r, major and S(3) or S(1.5), col)
	end
	-- цифри стоять прямо
	for deg = 0, 330, 30 do
		local a = math.rad(deg - rot - 90)
		local rr = r - S(40)
		local label = (deg % 90 == 0) and ({ [0] = "N", [90] = "E", [180] = "S", [270] = "W" })[deg] or tostring(deg)
		local font = (deg % 90 == 0) and "ZPH.lg" or "ZPH.sm"
		draw.SimpleText(label, font, cx + math.cos(a) * rr, cy + math.sin(a) * rr, deg == 0 and RED or WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	-- закріплений напрямок: червона дуга від нього до поточного
	if lock then
		local diff = math.AngleDifference(lock, heading)
		local a0 = -90 + diff
		if math.abs(diff) > 0.5 then
			UI.Ring(cx, cy, r + S(10), S(5), RED, math.min(-90, a0), math.max(-90, a0), 40)
		end
		local la = math.rad(a0)
		UI.Circle(cx + math.cos(la) * (r + S(8)), cy + math.sin(la) * (r + S(8)), S(5), RED, 14)
	end
	-- хрестик у центрі і рівень
	Tick(cx - S(26), cy, cx + S(26), cy, S(1.5), FAINT)
	Tick(cx, cy - S(26), cx, cy + S(26), S(1.5), FAINT)
	-- нерухома риска вгорі: туди дивиться гравець
	Tick(cx, cy - r - S(16), cx, cy - r + S(30), S(4), WHITE)
end

ZPH.RegisterApp("compass", {
	name = "Compass", icon = "globe", asset = "zph/apps/ic_compass.png", theme = "dark",
	build = function(root)
		root.Paint = function(s, w, h)
			surface.SetDrawColor(0, 0, 0)
			surface.DrawRect(0, 0, w, h)
			local dt = math.min(FrameTime(), 0.05)
			local head = Heading()
			-- циферблат крутиться плавно і найкоротшим шляхом
			CP.shown = CP.shown or head
			CP.shown = (CP.shown + math.AngleDifference(head, CP.shown) * (1 - math.exp(-dt * 12))) % 360
			local r = math.min(w * 0.4, h * 0.26)
			local cx, cy = w / 2, S(52) + S(150) + r
			draw.SimpleText(string.format("%d°", math.floor(head + 0.5) % 360), "ZPH.thin", w / 2, S(52) + S(56), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(DirName(head), "ZPH.disp", w / 2, S(52) + S(110), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			Dial(cx, cy, r, CP.shown, CP.lock, head)

			local ply = LocalPlayer()
			if not IsValid(ply) then return end
			local pos = ply:GetPos()
			local veh = ply:InVehicle() and ply:GetVehicle() or nil
			local vel = (IsValid(veh) and veh:GetVelocity() or ply:GetVelocity()):Length()
			local y0 = cy + r + S(44)
			draw.SimpleText(string.format("X %d m   Y %d m", math.floor(Meters(pos.x)), math.floor(Meters(pos.y))), "ZPH.md", w / 2, y0, WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("%d m elevation  ·  %d km/h", math.floor(Meters(pos.z)), math.floor(vel * 0.06858)), "ZPH.sm", w / 2, y0 + S(28), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(game.GetMap(), "ZPH.cap", w / 2, y0 + S(52), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if CP.lock then
				draw.SimpleText("Tap to unlock " .. math.floor(CP.lock + 0.5) .. "°", "ZPH.cap", w / 2, h - S(52), RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText("Tap the dial to lock a heading", "ZPH.cap", w / 2, h - S(52), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		local tap = vgui.Create("DButton", root)
		tap:SetText("")
		tap.ZPH_Label = "CompassDial"
		tap.Paint = UI.Nop
		tap.PerformLayout = function(s)
			local w, h = root:GetSize()
			local r = math.min(w * 0.4, h * 0.26)
			s:SetPos(w / 2 - r, S(52) + S(150))
			s:SetSize(r * 2, r * 2)
		end
		tap.DoClick = function()
			UI.Click()
			CP.lock = not CP.lock and math.floor(Heading() + 0.5) % 360 or nil
		end
	end,
})

-- ===== Level =====
local LV = { p = 0, r = 0 }

ZPH.RegisterApp("level", {
	name = "Level", icon = "target", asset = "zph/apps/ic_level.png", theme = "dark",
	build = function(root)
		root.Paint = function(s, w, h)
			local ply = LocalPlayer()
			local ang = IsValid(ply) and ply:EyeAngles() or angle_zero
			local veh = IsValid(ply) and ply:InVehicle() and ply:GetVehicle() or nil
			local roll = IsValid(veh) and veh:GetAngles().r or ang.r
			local dt = math.min(FrameTime(), 0.05)
			LV.p = Lerp(1 - math.exp(-dt * 10), LV.p, ang.p)
			LV.r = Lerp(1 - math.exp(-dt * 10), LV.r, roll)
			local deg = math.floor(math.abs(LV.p) + 0.5)
			local level = deg == 0 and math.abs(LV.r) < 1
			-- рівно: увесь екран зеленіє, як на iPhone
			surface.SetDrawColor(level and GREEN or Color(0, 0, 0))
			surface.DrawRect(0, 0, w, h)
			local cx, cy = w / 2, h * 0.5
			local R = math.min(w, h) * 0.28
			-- два кола: одне нерухоме, друге зміщується з нахилом
			local off = math.Clamp(LV.p / 45, -1, 1) * R * 0.9
			local sideOff = math.Clamp(LV.r / 45, -1, 1) * R * 0.9
			local col = level and Color(255, 255, 255, 230) or Color(255, 255, 255, 200)
			UI.Ring(cx, cy, R, S(4), col, 0, 360, 64)
			UI.Ring(cx + sideOff, cy + off, R, S(4), level and col or Color(255, 255, 255, 120), 0, 360, 64)
			-- лінія горизонту обертається з креном
			local a = math.rad(-LV.r)
			Tick(cx - math.cos(a) * R * 1.4, cy - math.sin(a) * R * 1.4, cx + math.cos(a) * R * 1.4, cy + math.sin(a) * R * 1.4, S(2), Color(255, 255, 255, 90))
			draw.SimpleText(deg .. "°", "ZPH.thin", cx, cy, WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local hint = level and "Level" or (LV.p > 0 and "Looking down" or "Looking up")
			draw.SimpleText(hint, "ZPH.md", cx, cy + R + S(46), level and WHITE or DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if math.abs(LV.r) >= 1 then
				draw.SimpleText(string.format("Roll %d°", math.floor(LV.r + 0.5)), "ZPH.sm", cx, cy + R + S(74), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end,
})

-- ===== Measure: лазерна рулетка =====
local MS = { list = {}, feet = false }
local MAX_LINES = 12

local function Aim()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local eye = ply:EyePos()
	local tr = util.TraceLine({ start = eye, endpos = eye + ply:EyeAngles():Forward() * 16000, filter = ply, mask = MASK_SHOT })
	if not tr.Hit or tr.HitSky then return end
	return tr.HitPos, tr
end

local function MeasureOpen()
	return IsValid(ZPH.Phone) and IsValid(ZPH.App) and ZPH.App.AppId == "measure"
end

local function AddPoint()
	local hit = Aim()
	if not hit then
		ZPH.Notify("Nothing to measure", "Point at a surface", "warn")
		return
	end
	if not MS.a then
		MS.a = hit
	else
		table.insert(MS.list, 1, { a = MS.a, b = hit })
		while #MS.list > MAX_LINES do table.remove(MS.list) end
		MS.a = nil
	end
end

ZPH.RegisterApp("measure", {
	name = "Measure", icon = "target", asset = "zph/apps/ic_measure.png", theme = "dark",
	build = function(root)
		root.Paint = function(s, w, h)
			surface.SetDrawColor(0, 0, 0)
			surface.DrawRect(0, 0, w, h)
			local hit = Aim()
			local ply = LocalPlayer()
			local big, sub
			if MS.a and hit then
				big = FmtLen(Meters(MS.a:Distance(hit)), MS.feet)
				sub = "Tap + to set the end"
			elseif hit and IsValid(ply) then
				big = FmtLen(Meters(ply:EyePos():Distance(hit)), MS.feet)
				sub = "To where you look. Tap + to start"
			else
				big, sub = "—", "Point at a surface"
			end
			draw.SimpleText(big, "ZPH.thin", w / 2, S(52) + S(90), WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(sub, "ZPH.sm", w / 2, S(52) + S(150), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if hit and IsValid(ply) then
				local hgt = Meters(hit.z - ply:GetPos().z)
				draw.SimpleText(string.format("Height from your feet %s", FmtLen(math.abs(hgt), MS.feet)), "ZPH.cap", w / 2, S(52) + S(176), DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			-- збережені виміри
			local y = S(52) + S(214)
			draw.SimpleText("Measurements", "ZPH.mdb", S(20), y, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			y = y + S(30)
			if #MS.list == 0 then
				draw.SimpleText("None yet", "ZPH.sm", S(20), y, DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			for i, m in ipairs(MS.list) do
				if y > h - S(170) then break end
				draw.RoundedBox(S(12), S(14), y - S(18), w - S(28), S(36), Color(28, 28, 30))
				UI.Circle(S(34), y, S(5), YELLOW, 12)
				draw.SimpleText(FmtLen(Meters(m.a:Distance(m.b)), MS.feet), "ZPH.md", S(48), y, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local dz = Meters(math.abs(m.b.z - m.a.z))
				draw.SimpleText("height " .. FmtLen(dz, MS.feet), "ZPH.cap", w - S(28), y, DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				y = y + S(42)
			end
		end
		-- кнопки внизу: одиниці, додати точку, очистити
		local bar = vgui.Create("DPanel", root)
		bar:Dock(BOTTOM)
		bar:SetTall(S(110))
		bar.Paint = UI.Nop
		local function Btn(label, icon, x, size, fn, big)
			local b = vgui.Create("DButton", bar)
			b:SetText("")
			b.ZPH_Label = label
			b.PerformLayout = function(s)
				s:SetSize(size, size)
				s:SetPos(bar:GetWide() * x - size / 2, (bar:GetTall() - size) / 2)
			end
			b.Paint = function(s, w, h)
				if big then
					UI.Circle(w / 2, h / 2, w / 2, s:IsDown() and Color(200, 200, 200) or WHITE, 40)
					UI.Ring(w / 2, h / 2, w / 2 - S(5), S(2), Color(0, 0, 0, 120), 0, 360, 40)
					UI.Icon(MS.a and "check" or "plus", w / 2, h / 2, w * 0.42, Color(0, 0, 0), S(4))
				else
					UI.Circle(w / 2, h / 2, w / 2, s:IsDown() and Color(70, 70, 74) or Color(44, 44, 46), 32)
					if icon then
						UI.Icon(icon, w / 2, h / 2, w * 0.46, WHITE, S(2.5))
					else
						draw.SimpleText(MS.feet and "ft" or "m", "ZPH.mdb", w / 2, h / 2, WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
			b.DoClick = function()
				UI.Click()
				fn()
			end
		end
		Btn("MeasureUnits", nil, 0.2, S(54), function() MS.feet = not MS.feet end)
		Btn("MeasureAdd", nil, 0.5, S(78), AddPoint, true)
		Btn("MeasureClear", "trash", 0.8, S(54), function()
			MS.list = {}
			MS.a = nil
		end)
	end,
})

-- Лінії вимірів у світі: видно, поки телефон у руці
local dotMat = Material("sprites/light_glow02_add")
local function PhoneOut()
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	return IsValid(wep) and wep:GetClass() == "zph_phone"
end

hook.Add("PostDrawTranslucentRenderables", "ZPH_MeasureLines", function(depth, sky)
	if sky or depth then return end
	if (#MS.list == 0 and not MS.a) or not PhoneOut() then return end
	local eyeAng = EyeAngles()
	local function Line(a, b, col, live)
		render.SetColorMaterial()
		render.DrawBeam(a, b, 0.5, 0, 1, col)
		render.SetMaterial(dotMat)
		render.DrawSprite(a, 8, 8, YELLOW)
		render.DrawSprite(b, 8, 8, live and WHITE or YELLOW)
		local mid = (a + b) / 2
		local d = EyePos():Distance(mid)
		local scale = math.Clamp(d / 900, 0.05, 0.6)
		cam.Start3D2D(mid + Vector(0, 0, 4 + d * 0.01), Angle(0, eyeAng.y - 90, 90), scale)
			local txt = FmtLen(Meters(a:Distance(b)), MS.feet)
			surface.SetFont("DermaLarge")
			local tw = surface.GetTextSize(txt)
			draw.RoundedBox(14, -tw / 2 - 16, -22, tw + 32, 44, Color(255, 255, 255, 235))
			draw.SimpleText(txt, "DermaLarge", 0, 0, Color(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
	for _, m in ipairs(MS.list) do Line(m.a, m.b, Color(255, 214, 10, 230)) end
	if MS.a and MeasureOpen() then
		local hit = Aim()
		if hit then Line(MS.a, hit, Color(255, 255, 255, 220), true) end
	end
end)

-- приціл посередині екрана, поки відкрита рулетка
hook.Add("HUDPaint", "ZPH_MeasureReticle", function()
	if not MeasureOpen() then return end
	local cx, cy = ScrW() / 2, ScrH() / 2
	local r = math.floor(ScrH() * 0.018)
	surface.DrawCircle(cx, cy, r, 255, 255, 255, 200)
	surface.DrawCircle(cx, cy, r + 1, 0, 0, 0, 80)
	draw.RoundedBox(2, cx - 2, cy - 2, 4, 4, Aim() and Color(255, 214, 10) or Color(255, 255, 255, 120))
end)

