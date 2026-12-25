-- oink.industries
-- lua source: lua/zph/cl_snap_extra.lua
-- Snapchat: маски (3D на голові і 2D-наліпки, що рухаються за головою), хрюкання свинячої маски,
-- Snap Map (друзі, "востаннє бачили", Ghost Mode, історії на карті) і рядок Snapchat+ у профілі.
-- Маски малюються лише в кадрі камери (і в записі), у світі гри їх не видно.
local UI = ZPH.UI
local S = ZPH.S
local SN = ZPH.SN

-- ===== Маски =====
-- 3D: модель зі стандартного вмісту GMod/HL2. off = (вперед, вправо, вгору) від голови, ang - поворот моделі
local MASKS = {
	{ id = "none", name = "None" },
	{ id = "melon", name = "Melon", model = "models/props_junk/watermelon01.mdl", off = Vector(0, 0, 2), ang = Angle(0, 0, 90), scale = 0.95 },
	{ id = "cone", name = "Cone", model = "models/props_junk/trafficcone001a.mdl", off = Vector(-1, 0, 13), ang = Angle(0, 0, 0), scale = 0.55 },
	{ id = "bucket", name = "Bucket", model = "models/props_junk/metalbucket01a.mdl", off = Vector(-1, 0, 6), ang = Angle(180, 0, 0), scale = 0.75 },
	{ id = "pot", name = "Pot", model = "models/props_interiors/pot02a.mdl", off = Vector(-1, 0, 6), ang = Angle(180, 0, 0), scale = 1.1 },
	{ id = "skull", name = "Skull", model = "models/gibs/hgibs.mdl", off = Vector(1.5, 0, 1), ang = Angle(0, 0, 0), scale = 1.45 },
	{ id = "headcrab", name = "Headcrab", model = "models/headcrabclassic.mdl", off = Vector(0, 0, 4), ang = Angle(0, 0, 0), scale = 0.55 },
	{ id = "box", name = "Box Head", model = "models/props_junk/cardboard_box004a.mdl", off = Vector(0, 0, 2), ang = Angle(0, 0, 0), scale = 0.75 },
	{ id = "lamp", name = "Lampshade", model = "models/props_c17/lampshade001a.mdl", off = Vector(-1, 0, 8), ang = Angle(0, 0, 0), scale = 1 },
	{ id = "doll", name = "Tiny Friend", model = "models/props_c17/doll01.mdl", off = Vector(-1, 0, 10), ang = Angle(0, 0, 0), scale = 1 },
	{ id = "halo", name = "Halo", draw3d = "halo" },
	{ id = "glasses", name = "Shades", draw3d = "glasses" },
	{ id = "horns", name = "Horns", draw3d = "horns" },
	-- 2D: малюються поверх кадру в точці голови
	{ id = "pig", name = "Pig", draw2d = "pig" },
	{ id = "dog", name = "Puppy", draw2d = "dog" },
	{ id = "cat", name = "Kitty", draw2d = "cat" },
	{ id = "hearts", name = "Hearts", draw2d = "hearts" },
	{ id = "crown", name = "Crown", draw2d = "crown" },
	{ id = "tears", name = "Crying", draw2d = "tears" },
	{ id = "blush", name = "Blush", draw2d = "blush" },
	{ id = "stache", name = "Mustache", draw2d = "stache" },
	{ id = "stars", name = "Dizzy", draw2d = "stars" },
	{ id = "flowers", name = "Flowers", draw2d = "flowers" },
}
local BY = {}
for _, m in ipairs(MASKS) do BY[m.id] = m end
ZPH.SnapMasks = MASKS

local function HeadPose(ent, ply)
	local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
	if not bone then return ent:EyePos(), Angle(0, ent:GetAngles().y, 0) end
	ent:SetupBones()
	local m = ent:GetBoneMatrix(bone)
	if not m then return ent:EyePos(), Angle(0, ent:GetAngles().y, 0) end
	local pos = m:GetTranslation()
	local ea = ply:EyeAngles()
	local ang = Angle(math.Clamp(ea.p, -45, 45), ea.y, 0)
	return pos + ang:Up() * 3, ang
end

-- на кого маска: селфі - на себе, задня камера - гравець ближче до центру кадру
local function Target(view, front)
	local lp = LocalPlayer()
	if front then return lp, lp end
	local best, bd, bp
	for _, p in ipairs(player.GetAll()) do
		if p ~= lp and p:Alive() then
			local ent = p
			local hp = ent:EyePos()
			local dir = hp - view.origin
			local dist = dir:Length()
			if dist < 1500 then
				local dot = dir:GetNormalized():Dot(view.angles:Forward())
				if dot > 0.92 and (not best or dot > bd) then best, bd, bp = ent, dot, p end
			end
		end
	end
	return best, bp
end

local models = {}
local function Model(path)
	if not IsValid(models[path]) then
		models[path] = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if IsValid(models[path]) then models[path]:SetNoDraw(true) end
	end
	return models[path]
end

local beam = Material("sprites/physbeama")
local white = Material("vgui/white")

local function Draw3D(kind, pos, ang)
	local f, r, u = ang:Forward(), ang:Right(), ang:Up()
	if kind == "halo" then
		local c = pos + u * 9
		render.SetMaterial(beam)
		local seg = 20
		for i = 0, seg - 1 do
			local a1, a2 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
			local p1 = c + f * math.cos(a1) * 6 + r * math.sin(a1) * 6
			local p2 = c + f * math.cos(a2) * 6 + r * math.sin(a2) * 6
			render.DrawBeam(p1, p2, 1.6, 0, 1, Color(255, 225, 90))
		end
	elseif kind == "glasses" then
		render.SetMaterial(white)
		local c = pos + f * 4.4 - u * 1.2
		for _, side in ipairs({ -1, 1 }) do
			render.DrawQuadEasy(c + r * side * 1.7, f, 2.8, 1.8, Color(10, 10, 12), 0)
		end
		render.DrawQuadEasy(c, f, 0.8, 0.4, Color(10, 10, 12), 0)
	elseif kind == "horns" then
		render.SetMaterial(white)
		for _, side in ipairs({ -1, 1 }) do
			local b = pos + u * 3 + f * 1.5 + r * side * 2.4
			local prev = b
			for i = 1, 6 do
				local t = i / 6
				local p = b + u * (t * 5) + r * side * (t * 1.6) - f * (t * t * 1.5)
				render.DrawBeam(prev, p, 1.6 * (1 - t) + 0.2, 0, 1, Color(200, 20, 20))
				prev = p
			end
		end
	end
end

-- 2D: c - точка голови на екрані, k - пікселів на одиницю світу, d - вектор "вгору голови" на екрані
local function Draw2D(kind, cx, cy, k, t)
	local s = k
	if kind == "pig" then
		local pink, dark = Color(255, 150, 180), Color(140, 40, 80)
		-- вуха
		for _, side in ipairs({ -1, 1 }) do
			draw.NoTexture() surface.SetDrawColor(pink)
			UI.PolyAny({ { x = cx + side * 3 * s, y = cy - 5.5 * s }, { x = cx + side * 6.5 * s, y = cy - 10 * s }, { x = cx + side * 6.8 * s, y = cy - 3.5 * s } })
		end
		-- п'ятачок
		UI.Ellipse(cx, cy + 1.6 * s, 2.6 * s, 1.9 * s, pink, 28)
		UI.Ellipse(cx - 0.9 * s, cy + 1.6 * s, 0.45 * s, 0.75 * s, dark, 14)
		UI.Ellipse(cx + 0.9 * s, cy + 1.6 * s, 0.45 * s, 0.75 * s, dark, 14)
	elseif kind == "dog" then
		local brown, dark = Color(150, 95, 55), Color(30, 20, 15)
		for _, side in ipairs({ -1, 1 }) do UI.Ellipse(cx + side * 5.5 * s, cy - 4 * s, 2.2 * s, 4 * s, brown, 24) end
		UI.Ellipse(cx, cy + 1 * s, 1.4 * s, 1 * s, dark, 20)
		UI.Ellipse(cx, cy + 3.8 * s, 1 * s, 1.5 * s, Color(240, 90, 110), 18)
	elseif kind == "cat" then
		local fur = Color(250, 250, 250)
		for _, side in ipairs({ -1, 1 }) do
			draw.NoTexture() surface.SetDrawColor(fur)
			UI.PolyAny({ { x = cx + side * 2.5 * s, y = cy - 6 * s }, { x = cx + side * 6 * s, y = cy - 11 * s }, { x = cx + side * 6.5 * s, y = cy - 5 * s } })
			for i = -1, 1 do UI.Line(cx + side * 1.5 * s, cy + 1.5 * s, cx + side * 6 * s, cy + (1 + i * 1.2) * s, math.max(1, s * 0.25), Color(40, 40, 40)) end
		end
		UI.Ellipse(cx, cy + 1 * s, 0.8 * s, 0.6 * s, Color(255, 120, 150), 16)
	elseif kind == "hearts" or kind == "stars" then
		for i = 0, 4 do
			local a = t * 2 + i / 5 * math.pi * 2
			local x, y = cx + math.cos(a) * 7 * s, cy - 7 * s + math.sin(a) * 2 * s
			if kind == "hearts" then
				local hs = 1.4 * s
				ZPH.TTHeart(x, y, hs * 2, Color(255, 60, 110))
			else
				-- зірка фігурою (символу ★ немає в шрифті)
				local pts = {}
				for j = 0, 9 do
					local ra = (j % 2 == 0) and 1.3 * s or 0.55 * s
					local aa = -math.pi / 2 + j * math.pi / 5 + t
					pts[#pts + 1] = { x = x + math.cos(aa) * ra, y = y + math.sin(aa) * ra }
				end
				draw.NoTexture()
				surface.SetDrawColor(255, 230, 60)
				for j = 1, 10 do
					local p1, p2 = pts[j], pts[j % 10 + 1]
					UI.PolyAny({ { x = x, y = y }, { x = p1.x, y = p1.y }, { x = p2.x, y = p2.y } })
				end
			end
		end
	elseif kind == "crown" then
		local gold = Color(255, 200, 40)
		draw.NoTexture() surface.SetDrawColor(gold)
		local y0, y1 = cy - 7 * s, cy - 12 * s
		UI.PolyAny({ { x = cx - 5 * s, y = y0 }, { x = cx + 5 * s, y = y0 }, { x = cx + 5 * s, y = y1 }, { x = cx + 2.5 * s, y = y0 - 2 * s },
			{ x = cx, y = y1 - 1 * s }, { x = cx - 2.5 * s, y = y0 - 2 * s }, { x = cx - 5 * s, y = y1 } })
		UI.Circle(cx, y0 - 1.5 * s, 0.7 * s, Color(220, 30, 60), 12)
	elseif kind == "tears" then
		for _, side in ipairs({ -1, 1 }) do
			local y = cy + ((t * 6) % 6) * s
			UI.Ellipse(cx + side * 1.8 * s, y, 0.6 * s, 0.9 * s, Color(90, 170, 255, 220), 14)
		end
	elseif kind == "blush" then
		for _, side in ipairs({ -1, 1 }) do UI.Ellipse(cx + side * 2.6 * s, cy + 1.2 * s, 1.5 * s, 0.8 * s, Color(255, 100, 130, 150), 20) end
	elseif kind == "stache" then
		for _, side in ipairs({ -1, 1 }) do UI.Ellipse(cx + side * 1.4 * s, cy + 2.5 * s, 1.6 * s, 0.6 * s, Color(40, 25, 15), 20) end
	elseif kind == "flowers" then
		local cols = { Color(255, 120, 170), Color(255, 220, 80), Color(150, 120, 255), Color(255, 255, 255) }
		for i = -3, 3 do
			local x, y = cx + i * 1.8 * s, cy - 7 * s + math.abs(i) * 0.6 * s
			UI.Circle(x, y, 1 * s, cols[(i + 4) % #cols + 1], 14)
			UI.Circle(x, y, 0.35 * s, Color(255, 200, 40), 10)
		end
	end
end

-- точка світу -> піксель у кадрі камери. fov у RenderView - горизонтальний для 4:3, рушій масштабує його під пропорції кадру
local function Project(view, p, w, h)
	local d = p - view.origin
	local f, r, u = view.angles:Forward(), view.angles:Right(), view.angles:Up()
	local z = d:Dot(f)
	if z <= 1 then return end
	local tanH = math.tan(math.rad(view.fov / 2)) * (w / h) / (4 / 3)
	local tanV = tanH / (w / h)
	return { x = w / 2 + d:Dot(r) / z / tanH * w / 2, y = h / 2 - d:Dot(u) / z / tanV * h / 2 }
end
ZPH.SnapProject = Project

-- Cam.post для маски (кличе cl_app_snap); малює в RT камери після кадру
function ZPH.SnapMaskPost(id)
	local mk = BY[id or "none"]
	if not mk or mk.id == "none" then return nil end
	return function(w, h)
		local E = ZPH.CamEngine
		local view = E.Cam.view
		if not view then return end
		local ent, ply = Target(view, E.Cam.front)
		if not IsValid(ent) then return end
		local pos, ang = HeadPose(ent, ply)
		cam.Start3D(view.origin, view.angles, view.fov, 0, 0, w, h, view.znear, 30000)
		if mk.model then
			local m = Model(mk.model)
			if IsValid(m) then
				local f, r, u = ang:Forward(), ang:Right(), ang:Up()
				m:SetPos(pos + f * mk.off.x + r * mk.off.y + u * (mk.off.z - 3))
				local a = Angle(ang.p, ang.y, ang.r)
				a:RotateAroundAxis(a:Up(), mk.ang.y)
				a:RotateAroundAxis(a:Right(), mk.ang.p)
				a:RotateAroundAxis(a:Forward(), mk.ang.r)
				m:SetAngles(a)
				m:SetModelScale(mk.scale or 1)
				m:SetupBones()
				render.SuppressEngineLighting(true)
				render.ResetModelLighting(0.55, 0.55, 0.55)
				render.SetModelLighting(BOX_TOP, 1, 1, 1)
				render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
				m:DrawModel()
				render.SuppressEngineLighting(false)
			end
		elseif mk.draw3d then
			Draw3D(mk.draw3d, pos, ang)
		end
		cam.End3D()
		-- ToScreen у RT камери рахує не той екран, тому проекцію рахуємо самі з тих самих параметрів
		-- центр обличчя трохи вище кістки голови; k - пікселів на одиницю світу
		local sc, top = Project(view, pos - ang:Up() * 0.5 + ang:Forward() * 2, w, h), Project(view, pos + ang:Up() * 5.5 + ang:Forward() * 2, w, h)
		if mk.draw2d and sc and top then
			local k = math.max(0.5, math.abs(sc.y - top.y) / 12)
			cam.Start2D()
			Draw2D(mk.draw2d, sc.x, sc.y, k, RealTime())
			cam.End2D()
		end
	end
end

-- ===== Карусель лінз (як у Snapchat) =====
-- Ряд кругляшів проходить крізь кнопку спуску; вибрана лінза стоїть у кільці спуску.
-- Свайп ліворуч/праворуч по камері гортає лінзи, тап по кругляшу вибирає його.
local lensMats = {}
local function LensMat(id)
	if lensMats[id] == nil then
		local m = Material("zph/snap/lens_" .. id .. ".png", "smooth")
		lensMats[id] = not m:IsError() and m or false
	end
	return lensMats[id] or nil
end

function ZPH.SnapLensBar(camPanel)
	if IsValid(camPanel.LensBar) then return camPanel.LensBar end
	local bar = vgui.Create("DButton", camPanel)
	bar:SetText("")
	bar:SetZPos(1) -- над кадром, під кнопкою спуску (у неї 2)
	camPanel.LensBar = bar
	bar.Anim = 0
	local function Index()
		for i, mk in ipairs(MASKS) do if mk.id == (camPanel.Mask or "none") then return i end end
		return 1
	end
	function bar:Step(d)
		local i = math.Clamp(Index() + d, 1, #MASKS)
		if i == Index() then return end
		self.Anim = self.Anim + d
		UI.Click()
		local mk = MASKS[i]
		camPanel:SetMask(mk.id ~= "none" and mk.id or nil)
		self.ShowName = RealTime()
	end
	bar.Paint = function(s, w, h)
		s.Anim = Lerp(math.min(1, FrameTime() * 12), s.Anim, 0)
		local cur = Index()
		local cx, cy = w / 2, h / 2
		local step = S(72)
		for i, mk in ipairs(MASKS) do
			local off = (i - cur + s.Anim) * step
			local x = cx + off
			if x > -step and x < w + step then
				local sel = math.abs(i - cur + s.Anim) < 0.5
				local r = math.floor(sel and S(30) or S(23))
				local mat = LensMat(mk.id)
				if mat then
					-- картинка вже кругла (прозорі кути), тож малюємо її квадратом рівно в коло й обводимо
					surface.SetMaterial(mat)
					surface.SetDrawColor(255, 255, 255)
					surface.DrawTexturedRect(x - r, cy - r, r * 2, r * 2)
					UI.Ring(x, cy, r + S(1), S(2), Color(255, 255, 255, sel and 255 or 170), 0, 360, 32)
				else
					UI.Circle(x, cy, r, Color(60, 60, 66), 32)
					draw.SimpleText(string.sub(mk.name, 1, 1), "ZPH.lg", x, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end
		-- назва вибраної лінзи над рядом
		local mk = MASKS[cur]
		local a = math.Clamp(2 - (RealTime() - (s.ShowName or 0)), 0, 1)
		if mk and a > 0 then
			draw.SimpleText(mk.name, "ZPH.mdb", cx + 1, S(2) + 1, Color(0, 0, 0, 160 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(mk.name, "ZPH.mdb", cx, S(2), Color(255, 255, 255, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end
	bar.DoClick = function(s)
		local x = s:CursorPos()
		local d = math.Round((x - s:GetWide() / 2) / S(72))
		if d ~= 0 then s:Step(d) end
	end
	bar.PerformLayout = function(s)
		local sh = camPanel.Shutter
		local sy = IsValid(sh) and (sh:GetY() + sh:GetTall() / 2) or camPanel:GetTall() - S(80)
		-- центр ряду точно на центрі кнопки спуску: вибрана лінза в кільці
		s:SetSize(camPanel:GetWide(), S(110))
		s:SetPos(0, sy - S(110) / 2)
	end
	bar.ShowName = RealTime()
	bar:InvalidateLayout(true)
	return bar
end
ZPH.SnapMaskPicker = ZPH.SnapLensBar

-- хрюкання: зі свинячою маскою, поки камера Snapchat відкрита і ти говориш у мікрофон
local nextOink = 0
hook.Add("Think", "ZPH_SnapOink", function()
	local E = ZPH.CamEngine
	if not E or not IsValid(E.Cam.root) then return end
	local root = ZPH.App
	local v = IsValid(root) and root.AppId == "snapchat" and root.View
	if not IsValid(v) or v.Mask ~= "pig" then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or lp:VoiceVolume() < 0.05 then return end
	if RealTime() < nextOink then return end
	nextOink = RealTime() + 0.55
	surface.PlaySound("zph/oink.wav")
end)

-- ===== Snap Map =====
function ZPH.SnapMap(root, parent)
	local v = vgui.Create("DPanel", parent)
	v:Dock(FILL)
	v.Zoom = 1.6
	v.Hits = {}
	timer.Simple(0, function() if IsValid(v) and ZPH.BuildWorldMap then v.MapState = ZPH.BuildWorldMap() end end)
	v.Think = function(s)
		if (s.NextReq or 0) < RealTime() then
			s.NextReq = RealTime() + 3
			ZPH.Send("snap_map")
		end
	end
	v.OnZPHWheel = function(s, dir) s.Zoom = math.Clamp(s.Zoom - dir * 0.3, 1, 6) return true end
	local function Project(st, w, h, x, y)
		local b = st.bounds
		local dx, dy = math.max(1, b.maxX - b.minX), math.max(1, b.maxY - b.minY)
		local u, vv = (b.maxY - y) / dy, (b.maxX - x) / dx
		return (u - (v.CX - v.HX)) / (2 * v.HX) * w, (vv - (v.CY - v.HY)) / (2 * v.HY) * h
	end
	v.Paint = function(s, w, h)
		surface.SetDrawColor(200, 225, 240) surface.DrawRect(0, 0, w, h)
		local st = s.MapState
		if not st then draw.SimpleText("Loading map...", "ZPH.md", w / 2, h / 2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) return end
		local b = st.bounds
		local dx, dy = math.max(1, b.maxX - b.minX), math.max(1, b.maxY - b.minY)
		local me = LocalPlayer():GetPos()
		local cx, cy = (b.maxY - me.y) / dy, (b.maxX - me.x) / dx
		local hy = 0.5 / s.Zoom
		local hx = hy * w / h
		s.CX, s.CY = math.Clamp(cx, hx, 1 - hx), math.Clamp(cy, hy, 1 - hy)
		s.HX, s.HY = hx, hy
		surface.SetMaterial(st.mat)
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRectUV(0, 0, w, h, s.CX - hx, s.CY - hy, s.CX + hx, s.CY + hy)
		s.Hits = {}
		local d = s.Data
		if d then
			-- історії: фіолетові кружки; люди: аватарки з підписом
			for _, story in ipairs(d.stories or {}) do
				local x, y = Project(st, w, h, story.x, story.y)
				UI.Circle(x, y, S(14), Color(255, 255, 255), 20)
				UI.Circle(x, y, S(11), SN.Purple, 20)
				s.Hits[#s.Hits + 1] = { x = x, y = y, r = S(16), story = story }
			end
			for _, p in ipairs(d.people or {}) do
				local x, y = Project(st, w, h, p.x, p.y)
				UI.Circle(x, y, S(22), p.live and Color(52, 199, 89) or Color(255, 255, 255), 28)
				local mat = ZPH.Media.Mat(p.avatar)
				if mat and not mat:IsError() then UI.TexCircle(x, y, S(19), mat, 28) else UI.Avatar(x, y, S(19), p.name) end
				local label = p.name .. (p.live and "" or ("  " .. UI.TimeAgo(os.time() - (p.seen or 0))))
				surface.SetFont("ZPH.cap")
				local tw = surface.GetTextSize(label)
				draw.RoundedBox(S(8), x - tw / 2 - S(6), y + S(24), tw + S(12), S(18), Color(255, 255, 255, 230))
				draw.SimpleText(label, "ZPH.cap", x, y + S(33), color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		-- я
		local mx, my = Project(st, w, h, me.x, me.y)
		UI.Circle(mx, my, S(12), Color(255, 255, 255), 20)
		UI.Circle(mx, my, S(9), SN.Blue, 20)
		if d and d.ghost then
			draw.RoundedBox(S(14), w / 2 - S(80), S(12), S(160), S(28), Color(0, 0, 0, 170))
			draw.SimpleText("👻 Ghost Mode on", "ZPH.xs", w / 2, S(26), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	local tap = vgui.Create("DButton", v)
	tap:SetText("")
	tap:Dock(FILL)
	tap.Paint = UI.Nop
	tap.DoClick = function()
		local x, y = v:CursorPos()
		for _, hit in ipairs(v.Hits) do
			if (hit.x - x) ^ 2 + (hit.y - y) ^ 2 <= hit.r ^ 2 and hit.story then
				local st = hit.story
				ZPH.SnapViewer(root, { { media = st.media, kind = st.kind, secs = st.secs, caption = st.caption, capY = st.capY, title = st.mine and "My Story" or st.name,
					sub = UI.TimeAgo(os.time() - st.created), avatar = st.avatar, id = st.id, story = true,
					onSeen = function() if not st.mine then ZPH.Send("snap_story_seen", { id = st.id }) end end } })
				return
			end
		end
	end
	function v:OnMapData(d) self.Data = d end
	return v
end

-- ===== Snapchat+ =====
function ZPH.SnapPlusRow(root, g)
	local me = root.Me
	local active = me.plusUntil and me.plusUntil > os.time()
	UI.Row(g, { label = "Snapchat+", icon = "star", iconCol = Color(0, 0, 0), chevron = true,
		sub = active and ("Active until " .. os.date("%d %b", me.plusUntil)) or (ZPH.Fmt(SN.SnapPlusPrice) .. " / " .. SN.SnapPlusDays .. " days"),
		onClick = function()
			local m = UI.Modal(root, "Snapchat+", S(330))
			local info = UI.Label(m.Body, "✦ Badge next to your name\n👁 See who rewatched your Story\n🔥 One free streak restore every month", "ZPH.sm", Color(60, 60, 70))
			info:Dock(TOP) info:SetTall(S(90)) info:SetWrap(true)
			local b = UI.Button(m.Body, (active and "Extend" or "Join") .. " for " .. ZPH.Fmt(SN.SnapPlusPrice), function()
				ZPH.Send("snap_plus_buy")
				m:Close()
			end, SN.Blue, "ZPH.md")
			b:Dock(TOP) b:SetTall(S(46)) b:DockMargin(0, S(14), 0, 0)
		end })
end

