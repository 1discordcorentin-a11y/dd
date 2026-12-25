-- oink.industries
-- lua source: lua/zph/cl_charms.lua
-- Брелок на телефоні: шнурок із двох відрізків (верле-фізика) на верхньому лівому куті телефона і модель на кінці.
-- Якір рухається разом із телефоном у світі, тож брелок сам розгойдується, коли гравець ходить, стрибає чи крутить головою.
-- Видно від першої особи (DrawPhone), у руці в інших гравців і лежачи (DrawWorldModel). Вибір: Settings > Phone Charm.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local GRAVITY, LIFT = 330, 230
local STEP = 1 / 120
local HANG_LEN, FLOAT_LEN = 2.4, 1.7
local CORD_W = 0.085
local cordMat = Material("cable/cable2")

-- ===== Фізика =====
local function NewSim() return { p = {}, o = {}, acc = 0, tw = 0, twv = 0 } end
ZPH.NewCharmSim = NewSim

local function Reset(sim, anchor, len, float)
	local dir = float and Vector(0, 0, 1) or Vector(0, 0, -1)
	for i = 0, 2 do
		local p = anchor + dir * (len * i / 2)
		sim.p[i], sim.o[i] = p, p
	end
	sim.tw, sim.twv, sim.acc = 0, 0, 0
end

-- Корпус телефона як перешкода. Q - центр екрана, F - від глядача до екрана, R і U - вправо і вгору.
-- Заборонено бути в корпусі і будь-де перед екраном у межах його рамки: брелок не закриває екран,
-- а відштовхується вбік або за спинку найкоротшим шляхом. Перед екран він не виштовхується ніколи.
local BODY_BACK = 0.45
local function PushOut(p, box, m)
	local rel = p - box.Q
	local x, y, d = rel:Dot(box.R), rel:Dot(box.U), rel:Dot(box.F)
	local hw, hh = box.w / 2 + m, box.h / 2 + m
	if x <= -hw or x >= hw or y <= -hh or y >= hh or d >= BODY_BACK + m then return nil end
	local best, dir = hw + x, -box.R
	if hw - x < best then best, dir = hw - x, box.R end
	if hh + y < best then best, dir = hh + y, -box.U end
	if hh - y < best then best, dir = hh - y, box.U end
	if BODY_BACK + m - d < best then best, dir = BODY_BACK + m - d, box.F end
	return dir * best
end

local function Collide(sim, box, size)
	-- шнурок не ріже екран
	local push = PushOut(sim.p[1], box, 0.06)
	if push then sim.p[1] = sim.p[1] + push end
	-- середина брелока: від кінця шнурка ще пів розміру далі
	local dir = sim.p[2] - sim.p[1]
	local l = dir:Length()
	if l < 0.0001 then return end
	local mid = sim.p[2] + dir * (size * 0.5 / l)
	push = PushOut(mid, box, size * 0.36)
	if push then
		sim.p[2] = sim.p[2] + push
		-- удар об корпус гасить частину швидкості, брелок не відскакує м'ячиком
		sim.o[2] = sim.o[2] + push * 0.6
	end
end

local function Simulate(sim, anchor, dt, len, float, box, size)
	-- телепорт, смерть, перший кадр: брелок одразу висить спокійно
	if not sim.p[0] or sim.p[0]:DistToSqr(anchor) > 1600 or sim.float ~= float then
		sim.float = float
		Reset(sim, anchor, len, float)
		return
	end
	local from = sim.p[0]
	sim.acc = math.min(sim.acc + dt, 0.1)
	local n = math.floor(sim.acc / STEP)
	if n <= 0 then return end
	sim.acc = sim.acc - n * STEP
	local seg = len / 2
	local g = (float and Vector(0, 0, LIFT) or Vector(0, 0, -GRAVITY)) * (STEP * STEP)
	-- повітряна кулька гальмує в повітрі сильніше за важкий брелок
	local keep = float and 0.972 or 0.989
	for k = 1, n do
		-- якір іде рівномірно між кадрами, тож шнурок не смикається на низькому FPS
		local a = LerpVector(k / n, from, anchor)
		sim.p[0], sim.o[0] = a, a
		for i = 1, 2 do
			local p = sim.p[i]
			local v = (p - sim.o[i]) * keep
			sim.o[i] = p
			sim.p[i] = p + v + g
		end
		for _ = 1, 3 do
			local d = sim.p[1] - sim.p[0]
			local l = d:Length()
			if l > 0.0001 then sim.p[1] = sim.p[0] + d * (seg / l) end
			d = sim.p[2] - sim.p[1]
			l = d:Length()
			if l > 0.0001 then
				-- брелок важчий за шнурок: рухається менше
				local fix = d * ((l - seg) / l)
				sim.p[1] = sim.p[1] + fix * 0.3
				sim.p[2] = sim.p[2] - fix * 0.7
			end
		end
		if box then Collide(sim, box, size) end
	end
end

-- ===== Моделі =====
local ents = {}
local function CharmEnt(c)
	local e = ents[c.id]
	if IsValid(e) then return e end
	e = ClientsideModel(c.mdl, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return end
	e:SetNoDraw(true)
	if c.skin then e:SetSkin(c.skin) end
	-- межі моделі вже з поворотом ang: так знаємо, де верх (або низ кульки) і який масштаб
	local mn, mx = e:GetModelBounds()
	local bmin, bmax = Vector(1e9, 1e9, 1e9), Vector(-1e9, -1e9, -1e9)
	for i = 0, 7 do
		local v = Vector(bit.band(i, 1) > 0 and mx.x or mn.x, bit.band(i, 2) > 0 and mx.y or mn.y, bit.band(i, 4) > 0 and mx.z or mn.z)
		v:Rotate(c.ang or angle_zero)
		bmin = Vector(math.min(bmin.x, v.x), math.min(bmin.y, v.y), math.min(bmin.z, v.z))
		bmax = Vector(math.max(bmax.x, v.x), math.max(bmax.y, v.y), math.max(bmax.z, v.z))
	end
	local ext = bmax - bmin
	e.ZPHScale = c.size / math.max(ext.x, ext.y, ext.z, 0.01)
	e.ZPHPivot = Vector((bmin.x + bmax.x) / 2, (bmin.y + bmax.y) / 2, c.float and bmin.z or bmax.z)
	e:SetModelScale(e.ZPHScale, 0)
	ents[c.id] = e
	return e
end

-- Малює шнурок і брелок. anchor - точка на ребрі телефона, face - куди брелок "дивиться" (до власника), side - вбік,
-- box - корпус телефона для зіткнень.
local function DrawCharm(sim, c, cordCol, anchor, face, side, dt, box)
	local len = c.float and FLOAT_LEN or HANG_LEN
	Simulate(sim, anchor, dt, len, c.float == true, box, c.size)
	local e = CharmEnt(c)
	if not e or not sim.p[2] then return end
	local p0, p1, p2 = sim.p[0], sim.p[1], sim.p[2]

	render.SetMaterial(cordMat)
	render.DrawBeam(p0, p1, CORD_W, 0, 1, cordCol)
	render.DrawBeam(p1, p2, CORD_W, 0, 1, cordCol)

	-- угору від брелока до шнурка (у кульки - від шнурка вгору)
	local u = c.float and (p2 - p1) or (p1 - p2)
	if u:LengthSqr() < 1e-6 then u = Vector(0, 0, 1) end
	u:Normalize()
	local f = face - u * face:Dot(u)
	if f:LengthSqr() < 1e-4 then f = side:Cross(u) end
	f:Normalize()

	-- брелок трохи крутиться на шнурку від бокового руху і повертається назад
	local vel = sim.lastP and (p2 - sim.lastP) / math.max(dt, 0.001) or vector_origin
	sim.lastP = Vector(p2.x, p2.y, p2.z)
	sim.twv = sim.twv + math.Clamp(vel:Dot(side), -200, 200) * 2.5 * math.min(dt, 0.05)
	sim.twv = sim.twv + (-55 * sim.tw - 5 * sim.twv) * math.min(dt, 0.05)
	sim.tw = math.Clamp(sim.tw + sim.twv * math.min(dt, 0.05), -85, 85)

	local A = f:AngleEx(u)
	A:RotateAroundAxis(u, sim.tw + math.sin(RealTime() * 0.9 + (sim.seed or 0)) * 6)
	local _, mAng = LocalToWorld(vector_origin, c.ang or angle_zero, vector_origin, A)
	local pivot = LocalToWorld(e.ZPHPivot * e.ZPHScale, angle_zero, vector_origin, A)
	e:SetPos(p2 - pivot)
	e:SetAngles(mAng)
	e:SetupBones()
	if c.col then render.SetColorModulation(c.col.r / 255, c.col.g / 255, c.col.b / 255) end
	e:DrawModel()
	if c.col then render.SetColorModulation(1, 1, 1) end
end

local function CordColor(ply)
	local cd = ZPH.CharmCordById[IsValid(ply) and ply:GetNW2String("zph_charm_cord", "black") or "black"]
	return cd and cd.col or color_black
end

-- Петля для шнурка на лівому ребрі телефона, трохи назовні від рамки, щоб шнурок не ховався за нею.
-- Кулька прив'язана нижче: вона злітає вгору поруч із телефоном, а не за край екрана гри.
-- Q - центр екрана, F - від глядача до екрана, R і U - вправо і вгору, w і h - розмір екрана.
local function Anchor(Q, F, R, U, w, h, float)
	return Q - R * (w / 2 + 0.32) + U * (float and h * 0.12 or (h / 2 - 0.45)) + F * 0.08
end

-- ===== Від першої особи =====
local vmSim = NewSim()
vmSim.seed = 1.3
function ZPH.DrawCharmVM(Q, F, R, U, w, h)
	local ply = LocalPlayer()
	local c = ZPH.CharmById[IsValid(ply) and ply:GetNW2String("zph_charm", "") or ""]
	if not c then return end
	local now = RealTime()
	local dt = math.Clamp(now - (vmSim.t or now), 0, 0.1)
	vmSim.t = now
	DrawCharm(vmSim, c, CordColor(ply), Anchor(Q, F, R, U, w, h, c.float), -F, R, dt, { Q = Q, F = F, R = R, U = U, w = w, h = h })
end

-- ===== У руці (інші гравці, лежачи) =====
local MAX_DIST = 1600
function ZPH.DrawCharmWorld(wep, ply, Q, F, R, U, w, h)
	local c = ZPH.CharmById[IsValid(ply) and ply:GetNW2String("zph_charm", "") or ""]
	if not c then return end
	if EyePos():DistToSqr(Q) > MAX_DIST * MAX_DIST then return end
	wep.ZPH_CharmSim = wep.ZPH_CharmSim or NewSim()
	local sim = wep.ZPH_CharmSim
	sim.seed = sim.seed or (wep:EntIndex() * 0.37)
	local now = RealTime()
	-- DrawWorldModel буває кілька разів за кадр (дзеркала, вода): фізика рахується один раз
	local dt = math.Clamp(now - (sim.t or now), 0, 0.1)
	sim.t = now
	DrawCharm(sim, c, CordColor(ply), Anchor(Q, F, R, U, w, h, c.float), -F, R, dt, { Q = Q, F = F, R = R, U = U, w = w, h = h })
end

-- ===== Прев'ю в налаштуваннях: свій рендер, бо кульки мають колір =====
local THUMB = 192
local thumbs, queue = {}, {}

function ZPH.CharmThumb(c)
	local t = thumbs[c.id]
	if not t then
		local name = "zph_charm_t_" .. c.id
		local rt = GetRenderTarget(name, THUMB, THUMB)
		local mat = CreateMaterial(name .. "_m", "UnlitGeneric", { ["$basetexture"] = rt:GetName() })
		mat:SetTexture("$basetexture", rt)
		t = { rt = rt, mat = mat }
		thumbs[c.id] = t
		queue[#queue + 1] = c
	end
	if t.done and t.theme ~= UI.ThemeNow and not t.queued then
		t.queued = true
		queue[#queue + 1] = c
	end
	return t.done and not t.failed and t.mat or nil
end

local function Lights(center)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.42, 0.42, 0.46)
	render.SetModelLighting(BOX_TOP, 1, 1, 1)
	render.SetModelLighting(BOX_FRONT, 0.95, 0.95, 1)
	render.SetModelLighting(BOX_BACK, 0.9, 0.9, 0.95)
	render.SetModelLighting(BOX_RIGHT, 0.6, 0.6, 0.65)
	render.SetLightingOrigin(center)
end

local function RenderThumb(c)
	local t = thumbs[c.id]
	t.queued = nil
	local e = CharmEnt(c)
	t.done, t.theme = true, UI.ThemeNow
	if not e then t.failed = true return end
	-- брелок стоїть прямо, обличчям до камери: так, як його бачить власник
	local A = Angle(0, 180, 0)
	local _, mAng = LocalToWorld(vector_origin, c.ang or angle_zero, vector_origin, A)
	local pivot = LocalToWorld(e.ZPHPivot * e.ZPHScale, angle_zero, vector_origin, A)
	local center = Vector(0, 0, c.float and c.size / 2 or -c.size / 2)
	e:SetPos(-pivot)
	e:SetAngles(mAng)
	e:SetupBones()
	local dir = Vector(-1, -0.42, 0.32):GetNormalized()
	local fov = 30
	local dist = c.size * 0.62 / math.sin(math.rad(fov * 0.5))
	local pos = center + dir * dist
	local bg = C.card2
	local pushed, started, lit = false, false, false
	local ok, err = pcall(function()
		render.PushRenderTarget(t.rt)
		pushed = true
		render.Clear(bg.r, bg.g, bg.b, 255, true, true)
		cam.Start3D(pos, (center - pos):Angle(), fov, 0, 0, THUMB, THUMB, 0.5, dist * 4)
		started = true
		Lights(center)
		lit = true
		if c.col then render.SetColorModulation(c.col.r / 255, c.col.g / 255, c.col.b / 255) end
		e:DrawModel()
		render.SetColorModulation(1, 1, 1)
	end)
	if lit then render.SuppressEngineLighting(false) end
	if started then pcall(cam.End3D) end
	if pushed then pcall(render.PopRenderTarget) end
	if not ok then
		t.failed = true
		print("[ZPH] charm preview " .. c.id .. ": " .. tostring(err))
	end
end

-- Велике живе прев'ю: телефон гравця з брелоком, що гойдається
local hero = { sim = NewSim(), want = 0 }

-- Шпалера для екрана моделі: обрізана під пропорції екрана й перевернута, як RT екрана (так само робить cl_phone)
local heroWalls = {}
local function HeroWall(screen)
	local i = ZPH.Wallpaper or 1
	local dark = UI.ThemeName() == "dark"
	local name = "zph_charmwall_" .. i .. "_" .. (dark and 1 or 0) .. "_" .. tostring(screen.mat)
	if heroWalls[name] then return name end
	local m = CreateMaterial(name, "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$model"] = 1, ["$nocull"] = 1 })
	m:SetTexture("$basetexture", UI.WallMat(i, dark):GetTexture("$basetexture"))
	local span = math.min(1, (660 / 1434) / (screen.w / screen.h))
	local tm = Matrix()
	tm:SetField(2, 2, -span)
	tm:SetField(2, 4, 0.5 + span / 2)
	m:SetMatrix("$basetexturetransform", tm)
	heroWalls[name] = true
	return name
end
hero.sim.seed = 0.4
function ZPH.CharmHeroMat()
	hero.want = RealTime() + 0.5
	if not hero.rt then
		hero.rt = GetRenderTarget("zph_charm_hero", 512, 512)
		hero.mat = CreateMaterial("zph_charm_hero_m", "UnlitGeneric", { ["$basetexture"] = "zph_charm_hero" })
		hero.mat:SetTexture("$basetexture", hero.rt)
	end
	return hero.ready and hero.mat or nil
end

local function RenderHero()
	local ply = LocalPlayer()
	local def = ZPH.MyPhone and ZPH.MyPhone()
	if not def or not IsValid(ply) then return end
	if not IsValid(hero.phone) or hero.phone:GetModel() ~= def.mdl then
		if IsValid(hero.phone) then hero.phone:Remove() end
		hero.phone = ClientsideModel(def.mdl, RENDERGROUP_OPAQUE)
		if not IsValid(hero.phone) then return end
		hero.phone:SetNoDraw(true)
	end
	local pm = hero.phone
	pm:SetSkin(def.offSkin or ZPH.MyPhoneSkin())
	-- на екрані шпалера гравця, а не чорне скло
	local scr0 = ZPH.PhoneScreen(def, false)
	if scr0.mat and ZPH.ScreenSlot then
		local wall = HeroWall(scr0)
		if pm.ZPHWall ~= wall then
			pm.ZPHWall = wall
			pm:SetSubMaterial()
			pm:SetSkin(ZPH.MyPhoneSkin())
			pm:SetSubMaterial(ZPH.ScreenSlot(pm, scr0), "!" .. wall)
		end
	end
	if def.fold then ZPH.PosePhone(pm, def, 0) end
	local now = RealTime()
	-- телефон легенько погойдується в "руці": брелок від цього оживає
	local yaw = math.sin(now * 0.7) * 24 + math.sin(now * 1.9) * 4
	local ang = Angle(math.sin(now * 1.3) * 4, yaw, math.sin(now * 1.1) * 5)
	local pos = Vector(0, 0, math.sin(now * 2.1) * 0.35)
	local scr = ZPH.PhoneScreen(def, false)
	local F, R, U = ang:Forward(), ang:Right(), ang:Up()
	local Q = pos + F * scr.x - R * scr.y + U * scr.z
	-- центр кадру трохи лівіше: там висить брелок
	local look = Vector(0, 1.4, 0.3)
	local camPos = look + Vector(-23, 0, 1.5)
	local bg = C.card2
	local pushed, started, lit = false, false, false
	local ok, err = pcall(function()
		render.PushRenderTarget(hero.rt)
		pushed = true
		render.Clear(bg.r, bg.g, bg.b, 255, true, true)
		cam.Start3D(camPos, (look - camPos):Angle(), 30, 0, 0, 512, 512, 1, 200)
		started = true
		Lights(Q)
		lit = true
		pm:SetPos(pos)
		pm:SetAngles(ang)
		pm:SetupBones()
		pm:DrawModel()
		local c = ZPH.CharmById[ply:GetNW2String("zph_charm", "")]
		if c then
			local dt = math.Clamp(now - (hero.sim.t or now), 0, 0.1)
			hero.sim.t = now
			DrawCharm(hero.sim, c, CordColor(ply), Anchor(Q, F, R, U, scr.w, scr.h, c.float), -F, R, dt, { Q = Q, F = F, R = R, U = U, w = scr.w, h = scr.h })
		end
	end)
	if lit then render.SuppressEngineLighting(false) end
	if started then pcall(cam.End3D) end
	if pushed then pcall(render.PopRenderTarget) end
	if not ok then print("[ZPH] charm hero: " .. tostring(err)) end
	hero.ready = true
end

hook.Add("HUDPaint", "ZPH_CharmThumbs", function()
	for _ = 1, 2 do
		local c = table.remove(queue, 1)
		if not c then break end
		RenderThumb(c)
	end
	if hero.want > RealTime() and hero.rt then RenderHero() end
end)

-- ===== Settings > Phone Charm =====
local function Pick(id, cord)
	local ply = LocalPlayer()
	ZPH.Send("charm_set", { id = id, cord = cord or ply:GetNW2String("zph_charm_cord", "black") })
	-- одразу показуємо в себе: сервер підтвердить те саме
	ply:SetNW2String("zph_charm", id)
	if cord then ply:SetNW2String("zph_charm_cord", cord) end
	local c = ZPH.CharmById[id]
	if ZPH.IslandFlash then
		if c then ZPH.IslandFlash("star", c.name, Color(255, 214, 10)) else ZPH.IslandFlash("close", "No charm", Color(152, 152, 160)) end
	end
end

ZPH.RegisterApp("settings_charm", {
	name = "Phone Charm", icon = "star", parent = "settings",
	build = function(root)
		UI.Header(root, "Phone Charm", ZPH.AppBack)
		local scroll = UI.Scroll(root)
		scroll:Dock(FILL)
		scroll:DockMargin(S(16), S(4), S(16), S(6))
		local Set = ZPH.SettingsKit
		local ply = LocalPlayer()

		-- живе прев'ю
		local heroCard = vgui.Create("DPanel", scroll)
		heroCard:Dock(TOP)
		heroCard:SetTall(S(290))
		heroCard:DockMargin(0, 0, 0, S(14))
		heroCard.Paint = function(s, w, h)
			draw.RoundedBox(S(18), 0, 0, w, h, C.card2)
			local mat = ZPH.CharmHeroMat()
			if mat then
				local sz = math.min(w, h)
				local x0 = (w - sz) / 2
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(x0, 0, sz, sz)
			end
			local c = ZPH.CharmById[ply:GetNW2String("zph_charm", "")]
			draw.SimpleText(c and c.name or "No charm", "ZPH.mdb", S(16), h - S(30), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(c and (c.float and "Floats on a string" or "Hangs on a cord") or "Pick one below", "ZPH.xs", w - S(16), h - S(30), C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		if Set then Set.Section(scroll, "CHARMS") end
		local list = { { id = "", name = "None" } }
		for _, c in ipairs(ZPH.Charms) do list[#list + 1] = c end
		local cols, cellH = 3, S(128)
		local grid = vgui.Create("DPanel", scroll)
		grid:Dock(TOP)
		grid:SetTall(math.ceil(#list / cols) * cellH)
		grid:DockMargin(0, 0, 0, S(10))
		grid.Paint = UI.Nop
		for n, c in ipairs(list) do
			local b = vgui.Create("DButton", grid)
			b:SetText("")
			b.ZPH_Label = "charm_" .. (c.id ~= "" and c.id or "none")
			b.PerformLayout = function(s)
				local cw = grid:GetWide() / cols
				s:SetPos(((n - 1) % cols) * cw, math.floor((n - 1) / cols) * cellH)
				s:SetSize(cw, cellH)
			end
			b.Paint = function(s, w, h)
				local sel = ply:GetNW2String("zph_charm", "") == c.id
				local box = math.min(w - S(12), h - S(34))
				local bx, by = (w - box) / 2, S(4)
				if sel then draw.RoundedBox(S(16), bx - S(3), by - S(3), box + S(6), box + S(6), C.accent) end
				draw.RoundedBox(S(14), bx, by, box, box, C.card2)
				if c.mdl then
					local mat = ZPH.CharmThumb(c)
					if mat then
						surface.SetMaterial(mat)
						surface.SetDrawColor(255, 255, 255, 255)
						surface.DrawPoly(UI.RoundPoly(bx, by, box, box, S(14), function(vx, vy) return (vx - bx) / box, (vy - by) / box end))
					else
						UI.Icon("star", bx + box / 2, by + box / 2, box * 0.4, C.sub, S(2))
					end
				else
					UI.Icon("close", bx + box / 2, by + box / 2, box * 0.34, C.sub, S(3))
				end
				if s:IsDown() then draw.RoundedBox(S(14), bx, by, box, box, Color(0, 0, 0, 50)) end
				draw.SimpleText(UI.Trunc(c.name, "ZPH.cap", w - S(4)), "ZPH.cap", w / 2, h - S(14), sel and C.accent or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				UI.Click()
				Pick(c.id)
			end
		end

		if Set then Set.Section(scroll, "CORD") end
		local cords = vgui.Create("DPanel", scroll)
		cords:Dock(TOP)
		cords:SetTall(S(64))
		cords:DockMargin(0, 0, 0, S(10))
		cords.Paint = function(s, w, h) draw.RoundedBox(S(14), 0, 0, w, h, C.card) end
		for n, cd in ipairs(ZPH.CharmCords) do
			local b = vgui.Create("DButton", cords)
			b:SetText("")
			b.ZPH_Label = "cord_" .. cd.id
			b.PerformLayout = function(s)
				local cw = cords:GetWide() / #ZPH.CharmCords
				s:SetPos((n - 1) * cw, 0)
				s:SetSize(cw, cords:GetTall())
			end
			b.Paint = function(s, w, h)
				local sel = ply:GetNW2String("zph_charm_cord", "black") == cd.id
				if sel then UI.Ring(w / 2, h / 2, S(19), S(3), C.accent, 0, 360, 32) end
				UI.Circle(w / 2, h / 2, S(14), cd.col, 28)
				UI.Ring(w / 2, h / 2, S(14), S(1.5), UI.ThemeNow == "dark" and Color(255, 255, 255, 70) or Color(0, 0, 0, 40), 0, 360, 28)
			end
			b.DoClick = function()
				UI.Click()
				Pick(ply:GetNW2String("zph_charm", ""), cd.id)
			end
		end
		UI.Caption(scroll, "Everyone sees your charm. Balloons float.")
	end,
})

