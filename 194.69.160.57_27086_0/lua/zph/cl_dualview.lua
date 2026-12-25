-- oink.industries
-- lua source: lua/zph/cl_dualview.lua
-- Другий екран iPhone Duo: коли хтось знімає, люди перед телефоном бачать кадр камери на його зовнішньому екрані.
-- Кадр рахує клієнт глядача з місця об'єктива, по мережі йде лише прапорець "камера відкрита" (zph_cam).
local cv_dual = CreateClientConVar("zph_dualview", "1", true, false, "1 = see the camera preview on the outer screen of other players' iPhone Duo", 0, 1)

local RT_W, RT_H = 256, 370
local MAX_SLOTS = 2
local FPS = 15
local MAX_DIST = 1000
local FOV = 70
-- спинка телефона лежить на долоні: ближче цієї відстані в кадрі була б лише кисть
local ZNEAR = 5
-- модель вважається видимою, якщо її малювали нещодавно
local DRAWN_WITHIN = 0.3

local slots = {}
local active = {} -- номер слота -> телефон
local nextTick, turn = 0, 0

local function GetSlot(i)
	if slots[i] then return slots[i] end
	local name = "zph_dual_" .. i
	local rt = GetRenderTarget(name, RT_W, RT_H)
	local matName = name .. "_m"
	local mat = CreateMaterial(matName, "UnlitGeneric", { ["$basetexture"] = name, ["$model"] = 1, ["$nocull"] = 1 })
	mat:SetTexture("$basetexture", rt)
	-- V перевертає сама модель, а U перевертаємо ми: людина бачить себе як у дзеркалі
	local tm = Matrix()
	tm:SetField(1, 1, -1)
	tm:SetField(1, 4, 1)
	tm:SetField(2, 2, -1)
	tm:SetField(2, 4, 1)
	mat:SetMatrix("$basetexturetransform", tm)
	slots[i] = { rt = rt, mat = mat, name = matName }
	return slots[i]
end

local function Release(i)
	local wep = active[i]
	active[i] = nil
	if IsValid(wep) then wep.ZPH_DualSlot = nil end
end

-- Хто зараз знімає на Duo і чий зовнішній екран повернутий до глядача, найближчі спершу
local function Holders(me, eye)
	local list = {}
	local now = RealTime()
	for _, ply in ipairs(player.GetAll()) do
		if ply ~= me and ply:Alive() and ply:GetNW2Bool("zph_cam") then
			local wep = ply:GetActiveWeapon()
			local def = ZPH.PhoneDef(ply:GetNW2String("zph_phone", "pro13"))
			if def.fold and IsValid(wep) and wep:GetClass() == "zph_phone" and wep.ZPH_WPos and now - (wep.ZPH_WDrawn or 0) < DRAWN_WITHIN then
				local pos, ang = wep.ZPH_WPos, wep.ZPH_WAng
				local dist = eye:DistToSqr(pos)
				-- відкритий Duo: зовнішній екран дивиться від власника; закритий: на власника
				local normal = ply:GetNW2Bool("zph_fold") and ang:Forward() or -ang:Forward()
				if dist < MAX_DIST * MAX_DIST and (eye - pos):Dot(normal) > 0 then
					list[#list + 1] = { ply = ply, wep = wep, def = def, dist = dist }
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

-- Те, що знімає власник: задня камера дивиться за поглядом, фронтальна - на нього
local function LensView(e)
	local front = e.ply:GetNW2Bool("zph_selfie")
	local pos = LocalToWorld(front and e.def.front or e.def.rear, angle_zero, e.wep.ZPH_WPos, e.wep.ZPH_WAng)
	local ang
	if front then
		ang = Angle(e.wep.ZPH_WAng)
		ang:RotateAroundAxis(ang:Up(), 180)
	else
		ang = e.ply:EyeAngles()
	end
	return pos, ang
end

local function DrawOverlay(e)
	-- усе симетричне: кадр на екрані дзеркальний, напис читався б навпаки
	local cx, cy = RT_W / 2, RT_H - 34
	draw.RoundedBox(20, cx - 20, cy - 20, 40, 40, color_white)
	draw.RoundedBox(17, cx - 17, cy - 17, 34, 34, color_black)
	draw.RoundedBox(14, cx - 14, cy - 14, 28, 28, e.ply:GetNW2Bool("zph_rec") and Color(255, 59, 48) or color_white)
	if e.ply:GetNW2Bool("zph_rec") and math.sin(RealTime() * 6) > -0.4 then
		draw.RoundedBox(7, cx - 7, 14, 14, 14, Color(255, 59, 48))
	end
end

local function Render(slot, e, me)
	local pos, ang = LensView(e)
	-- прапорець ховає власний телефон глядача
	ZPH.CameraRendering = true
	render.PushRenderTarget(slot.rt)
	local ok, err = pcall(function()
		render.Clear(12, 14, 20, 255, true, true)
		render.RenderView({
			x = 0, y = 0, w = RT_W, h = RT_H,
			origin = pos, angles = ang, fov = FOV, znear = ZNEAR,
			dopostprocess = false, drawhud = false, drawmonitors = false, drawviewmodel = false,
			drawviewer = true,
		})
		cam.Start2D()
		DrawOverlay(e)
		cam.End2D()
	end)
	render.PopRenderTarget()
	ZPH.CameraRendering = false
	if not ok then
		if err ~= ZPH.DualError then
			ZPH.DualError = err
			print("[ZPH] Second screen error: " .. tostring(err))
		end
		return
	end
	e.wep.ZPH_DualSlot = slot
end

function ZPH.DualUpdate()
	local now = RealTime()
	if now < nextTick then return end
	nextTick = now + 1 / FPS
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local list = cv_dual:GetBool() and Holders(me, EyePos()) or {}
	local keep = {}
	for i = 1, math.min(#list, MAX_SLOTS) do keep[list[i].wep] = list[i] end

	for i, wep in pairs(active) do
		if not keep[wep] then Release(i) end
	end
	-- новий глядач одразу бачить живий кадр, а не те, що лишилось у цьому RT
	local slotOf = {}
	for i, wep in pairs(active) do slotOf[wep] = i end
	for wep, e in pairs(keep) do
		if not slotOf[wep] then
			for i = 1, MAX_SLOTS do
				if not active[i] then
					active[i] = wep
					Render(GetSlot(i), e, me)
					return
				end
			end
		end
	end

	-- далі слоти по черзі, щоб двох людей із камерами не рендерити за один кадр
	for _ = 1, MAX_SLOTS do
		turn = turn % MAX_SLOTS + 1
		local wep = active[turn]
		if wep and keep[wep] then
			Render(GetSlot(turn), keep[wep], me)
			return
		end
	end
end

-- Викликається під час малювання чужого телефона
function ZPH.DualApply(wep, model, def)
	local slot = def.fold and wep.ZPH_DualSlot
	local name = slot and slot.name or nil
	if model.ZPHDualKey == name then return end
	model.ZPHDualKey = name
	model:SetSubMaterial()
	if name then model:SetSubMaterial(ZPH.ScreenSlot(model, def.closed), "!" .. name) end
end

