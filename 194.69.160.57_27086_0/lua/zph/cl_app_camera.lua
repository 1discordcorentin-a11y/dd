-- oink.industries
-- lua source: lua/zph/cl_app_camera.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

-- ===== Налаштування =====
local CAM_ASPECT = 9 / 16
-- Ширина відео кратна 16: при 540 кодувальник читав рядки з кроком 536, і кадр розповзався навскіс.
-- Кодування йде в ігровому потоці, тому розмір і FPS прямо впливають на FPS гри.
local VIDEO_SIZES = { { 432, 768 }, { 288, 512 } }
local PHOTO_SIZES = { { 576, 1024 }, { 432, 768 }, { 288, 512 } }
local PHOTO_DIR = "zph/photos"
local THUMB_DIR = "zph/video_thumbs"
local PREVIEW_FPS = 20
local VIDEO_FPS = 30
local VIDEO_BITRATE = 4000
-- зсув камери селфі від кисті: як в аддоні Self-Portrait Camera, щоб рука не закривала кадр
-- Селфі: об'єктив стоїть перед долонею з боку обличчя (як телефон екраном до себе), тож сама кисть
-- лишається позаду кадру. Раніше камера висіла за кінчиками пальців і кисть було видно внизу знімка.
local SELFIE_AHEAD, SELFIE_RAISE, SELFIE_ZNEAR = 5, 1.5, 4
local SELFIE_MAX_DIST = 120
local SELFIE_SMOOTH = 14
local ZNEAR = 2

ZPH.PhotoDirectory = PHOTO_DIR
ZPH.VideoThumbDirectory = THUMB_DIR

local photosIcon = Material("zph/apps/ios_photos.png", "smooth")
local copyMat = Material("pp/copy")

local Cam = {
	root = nil, front = false, fov = 80, mode = "photo",
	shot = false, thumb = nil, rec = nil,
	nextRender = 0, lastRender = 0, smooth = nil,
	lostAt = nil, nextSync = 0,
}

-- ===== Малювання без розтягування =====
-- заповнює прямокутник, обрізаючи зайве по краях
function ZPH.DrawCover(x, y, w, h, aspect)
	aspect = aspect or CAM_ASPECT
	local a = w / h
	local u0, v0, u1, v1 = 0, 0, 1, 1
	if a > aspect then
		v0 = (1 - aspect / a) / 2
		v1 = 1 - v0
	else
		u0 = (1 - a / aspect) / 2
		u1 = 1 - u0
	end
	surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- вписує кадр цілком, вільне місце лишається порожнім
function ZPH.DrawContain(x, y, w, h, aspect)
	aspect = aspect or CAM_ASPECT
	local dw, dh = w, h
	if w / h > aspect then dw = h * aspect else dh = w / aspect end
	surface.DrawTexturedRect(x + (w - dw) / 2, y + (h - dh) / 2, dw, dh)
end

-- ===== RenderTarget =====
-- Висота не більша за монітор: AddFrame бере кадр із лівого верхнього кута екрана
local camRT, camMat, rtW, rtH
local photoRT, photoW, photoH

local function PickSize(sizes)
	for _, size in ipairs(sizes) do
		if size[2] <= ScrH() then return size[1], size[2] end
	end
	local last = sizes[#sizes]
	return last[1], last[2]
end

local function InitRT()
	local w, h = PickSize(VIDEO_SIZES)
	if camRT and w == rtW and h == rtH then return end
	rtW, rtH = w, h
	-- фото рендеримо окремо лише в момент знімка, тому воно може бути більшим за відео
	photoW, photoH = PickSize(PHOTO_SIZES)
	photoRT = GetRenderTarget("zph_camera_photo_" .. photoW .. "x" .. photoH, photoW, photoH)
	camRT = GetRenderTarget("zph_camera_" .. w .. "x" .. h, w, h)
	camMat = CreateMaterial("zph_camera_feed_" .. w .. "x" .. h, "UnlitGeneric", {
		["$basetexture"] = camRT:GetName(),
		["$ignorez"] = 1,
		["$vertexcolor"] = 1,
	})
	camMat:SetTexture("$basetexture", camRT)
end

-- Рендер сцени пише глибину в альфу RT, тому без цього ближні моделі ставали прозорими
-- і крізь гравця було видно те, що намальовано під кадром
local function DrawFeed(draw2D, ...)
	surface.SetMaterial(camMat)
	surface.SetDrawColor(255, 255, 255, 255)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	draw2D(...)
	render.OverrideBlend(false)
end

-- ===== Стан для сервера: поза і вогник =====
local function SendState()
	if timer.Exists("ZPH_CamState") then return end
	timer.Create("ZPH_CamState", 0.1, 1, function()
		net.Start("ZPH_CamState")
		net.WriteBool(Cam.front)
		net.WriteBool(Cam.rec ~= nil)
		net.WriteBool(IsValid(Cam.root))
		net.SendToServer()
	end)
end

-- ===== Положення камери =====
local function SelfieFallback(ply)
	local yaw = Angle(0, ply:EyeAngles().y, 0)
	return ply:EyePos() + yaw:Forward() * 38 - Vector(0, 0, 2)
end

local function CameraView(ply)
	if not Cam.front then
		local ang = ply:EyeAngles()
		return ply:EyePos() + ang:Forward() * 8, ang
	end

	local body = ply
	body:SetupBones()
	local eye = ply:EyePos()
	local headBone = body:LookupBone("ValveBiped.Bip01_Head1")
	local head = headBone and body:GetBoneMatrix(headBone)
	local target = head and (head:GetTranslation() + Vector(0, 0, 2)) or eye
	local pos
	local handBone = body:LookupBone("ValveBiped.Bip01_R_Hand")
	local hand = handBone and body:GetBoneMatrix(handBone)
	if hand then
		-- від кисті в бік голови: не залежить від того, як у моделі повернута кістка руки
		local p = hand:GetTranslation()
		local toHead = target - p
		local dist = toHead:Length()
		if dist > SELFIE_AHEAD * 2 and dist < SELFIE_MAX_DIST then
			pos = p + toHead * (SELFIE_AHEAD / dist) + Vector(0, 0, SELFIE_RAISE)
		end
	end
	pos = pos or SelfieFallback(ply)

	-- згладжування відносно голови, щоб кадр не трусило від анімації руки
	local now = RealTime()
	local offset = pos - eye
	if Cam.smooth then
		local k = math.Clamp((now - Cam.lastRender) * SELFIE_SMOOTH, 0, 1)
		Cam.smooth = LerpVector(k, Cam.smooth, offset)
	else
		Cam.smooth = offset
	end
	Cam.lastRender = now
	pos = eye + Cam.smooth

	-- камера не заходить за стіну
	local tr = util.TraceLine({ start = eye, endpos = pos, mask = MASK_SOLID_BRUSHONLY })
	if tr.Hit then pos = tr.HitPos + tr.HitNormal * 2 end

	-- ближня площина зрізає зап'ястя, що опинилось впритул до об'єктива
	return pos, (target - pos):Angle(), SELFIE_ZNEAR
end

-- ===== Збереження кадрів (лише всередині рендер-хука, інакше render.Capture дає чорний кадр) =====
local function SavePhoto()
	local bytes = render.Capture({ format = "jpeg", quality = 94, x = 0, y = 0, w = photoW, h = photoH })
	if not bytes then
		ZPH.Notify("Could not save photo", "Please try again", "err")
		return
	end
	file.CreateDir("zph")
	file.CreateDir(PHOTO_DIR)
	local filename = PHOTO_DIR .. "/" .. os.date("%Y%m%d_%H%M%S") .. "_" .. math.floor(SysTime() * 1000) .. ".jpg"
	file.Write(filename, bytes)
	if not file.Exists(filename, "DATA") then
		ZPH.Notify("Could not save photo", "Check the local game data folder", "err")
		return
	end
	-- Snapchat забирає фото собі (без сповіщення про збереження)
	if Cam.onPhoto then Cam.onPhoto(filename) return end
	ZPH.LastPhoto = filename
	ZPH.LastPhotoMat = Material("data/" .. filename, "smooth")
	ZPH.Notify("Photo saved on this computer", "garrysmod/data/" .. filename, "ok")
end

local function SaveThumb(name)
	local bytes = render.Capture({ format = "jpeg", quality = 70, x = 0, y = 0, w = rtW, h = rtH })
	if not bytes then return end
	file.CreateDir("zph")
	file.CreateDir(THUMB_DIR)
	file.Write(THUMB_DIR .. "/" .. name .. ".jpg", bytes)
end

-- ===== Рендер кадру (викликається з HUDPaint перед малюванням UI телефона) =====
local function RenderViewTo(rt, w, h, pos, ang, znear, after)
	render.PushRenderTarget(rt)
	local ok, err = pcall(function()
		render.Clear(12, 14, 20, 255, true, true)
		render.RenderView({
			x = 0, y = 0, w = w, h = h,
			origin = pos, angles = ang, fov = Cam.fov, znear = znear or ZNEAR,
			dopostprocess = false, drawhud = false, drawmonitors = false, drawviewmodel = false,
			drawviewer = Cam.front,
		})
		-- фільтр і маски TikTok/Snapchat запікаються прямо в кадр (і в запис); маскам потрібна позиція камери
		Cam.view = { origin = pos, angles = ang, fov = Cam.fov, znear = znear or ZNEAR, w = w, h = h }
		if Cam.post then Cam.post(w, h) end
		if after then after() end
	end)
	render.PopRenderTarget()
	if not ok then error(err, 0) end
end

local function RenderCamera()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local shot, thumb = Cam.shot, Cam.thumb
	Cam.shot, Cam.thumb = false, nil

	ZPH.CameraRendering = true
	local ok, err = pcall(function()
		local pos, ang, znear = CameraView(ply)
		RenderViewTo(camRT, rtW, rtH, pos, ang, znear, thumb and function() SaveThumb(thumb) end)
		if shot then RenderViewTo(photoRT, photoW, photoH, pos, ang, znear, SavePhoto) end
	end)
	ZPH.CameraRendering = false
	if not ok then
		if err ~= ZPH.CameraError then
			ZPH.CameraError = err
			print("[ZPH] Camera error: " .. tostring(err))
		end
		if shot then ZPH.Notify("Camera unavailable", "Try opening the phone in-game", "err") end
		return
	end
	if Cam.rec then Cam.rec.ready = true end
end

function ZPH.CameraUpdate()
	if not IsValid(Cam.root) then return end
	if not Cam.rec then InitRT() end
	local now = RealTime()
	if now < Cam.nextRender and not Cam.shot and not Cam.thumb then return end
	Cam.nextRender = now + 1 / (Cam.rec and VIDEO_FPS or PREVIEW_FPS)
	RenderCamera()
end

-- ===== Свій голос у записі =====
-- video.Record пише те, що рушій грає в динаміки: голоси інших гравців потрапляють у файл самі,
-- а свій голос рушій грає лише з voice_loopback. У файл іде той самий мікс, що й у навушники, тому
-- через гру свій голос у відео завжди означає чути себе. Шляхів два (кнопка Voice, zph_cam_own_voice):
-- 1. Помічник zph_voice_helper (окрема програма на цьому ПК): loopback вимкнений, себе не чути.
--    Він сам пише мікрофон, поки затиснута кнопка голосу, і після запису домішує голос у файл.
--    Камера спілкується з ним файлами в data/zph_voice: він оновлює helper_alive.txt, а вона на час
--    запису оновлює recording.txt (ім'я відео і чи потрібен голос).
-- 2. Без помічника: Lua не можна міняти voice_loopback, тому гравець сам додає в cfg/autoexec.cfg
--    два аліаси, а камера викликає їх на час запису (без них лише Unknown command і запис без голосу):
--      alias zph_voice_on "voice_loopback 1"
--      alias zph_voice_off "voice_loopback 0"
local zph_cam_own_voice = CreateClientConVar("zph_cam_own_voice", "0", true, false, "Record your own voice in phone videos", 0, 1)

-- раніше голос за замовчуванням писався: збережене значення скидаємо один раз, далі вибір за гравцем
if cookie.GetNumber("zph_voice_default_off", 0) == 0 then
	cookie.Set("zph_voice_default_off", "1")
	timer.Simple(0, function() RunConsoleCommand("zph_cam_own_voice", "0") end)
end

local HELPER_DIR = "zph_voice"
local HELPER_ALIVE = HELPER_DIR .. "/helper_alive.txt"
local HELPER_REC = HELPER_DIR .. "/recording.txt"
local HELPER_FRESH = 6 -- секунд, скільки helper_alive.txt вважається свіжим

local function HelperAlive()
	local t = file.Time(HELPER_ALIVE, "DATA")
	return t and t > 0 and math.abs(os.time() - t) <= HELPER_FRESH
end

local function WriteHelperState(rec, voice)
	if voice == nil then voice = zph_cam_own_voice:GetBool() end
	rec.nextBeat = RealTime() + 1
	file.CreateDir(HELPER_DIR)
	file.Write(HELPER_REC, rec.name .. "\n" .. (voice and "1" or "0") .. "\n")
end

local function SetOwnVoice(on)
	if Cam.ownVoice == on then return end
	Cam.ownVoice = on
	RunConsoleCommand(on and "zph_voice_on" or "zph_voice_off")
end

-- ===== Запис відео =====
local function StopRec()
	local rec = Cam.rec
	if not rec then return end
	Cam.rec = nil
	SendState()
	if rec.helper then
		file.Delete(HELPER_REC)
	else
		SetOwnVoice(false)
	end
	local ok, err = pcall(rec.vid.Finish, rec.vid)
	if rec.onDone then
		rec.onDone(ok and rec.name or nil, RealTime() - rec.started, err)
		return
	end
	if ok then
		local thumb = THUMB_DIR .. "/" .. rec.name .. ".jpg"
		if file.Exists(thumb, "DATA") then ZPH.LastPhotoMat = Material("data/" .. thumb, "smooth") end
		ZPH.Notify("Video saved on this computer", "garrysmod/videos/" .. rec.name .. ".webm", "ok")
	else
		print("[ZPH] Video error: " .. tostring(err))
		ZPH.Notify("Could not save video", "See the game console", "err")
	end
end

-- opts (для TikTok): prefix імені файлу, bitrate, onDone(name|nil, seconds, err) замість сповіщення
local function StartRec(opts)
	if Cam.rec then return end
	opts = opts or {}
	InitRT()
	local name = (opts.prefix or "zph_") .. os.date("%Y%m%d_%H%M%S") .. (opts.prefix and ("_" .. math.floor(SysTime() * 1000) % 100000) or "")
	local vid, err = video.Record({
		name = name,
		container = "webm", video = "vp8", audio = "vorbis",
		quality = 0, bitrate = opts.bitrate or VIDEO_BITRATE,
		-- lockfps = true обмежує саму гру до FPS відео (fps_max, мінімум 30)
		fps = VIDEO_FPS, lockfps = false,
		width = rtW, height = rtH,
	})
	if not vid then
		print("[ZPH] Video error: " .. tostring(err))
		ZPH.Notify("Could not start recording", tostring(err or ""), "err")
		return false
	end
	vid:SetRecordSound(true)
	Cam.rec = { vid = vid, name = name, started = RealTime(), last = SysTime(), ready = false, helper = HelperAlive(), onDone = opts.onDone }
	if Cam.rec.helper then
		WriteHelperState(Cam.rec)
	else
		SetOwnVoice(zph_cam_own_voice:GetBool())
	end
	Cam.thumb = name
	Cam.nextRender = 0
	SendState()
	return true
end

-- Кадр у відео: на мить малюємо камеру в лівому верхньому куті екрана, AddFrame читає цю ділянку,
-- а потім повертаємо екран назад. Усе це до показу кадру, тому гравець підміни не бачить.
hook.Add("DrawOverlay", "ZPH_CameraRecord", function()
	local rec = Cam.rec
	if not rec or not rec.ready then return end
	local now = SysTime()
	local dt = now - rec.last
	if dt < 1 / VIDEO_FPS then return end
	rec.last = now

	render.UpdateScreenEffectTexture(0)
	DrawFeed(surface.DrawTexturedRect, 0, 0, rtW, rtH)

	local ok, err = pcall(rec.vid.AddFrame, rec.vid, dt, false)

	copyMat:SetTexture("$basetexture", render.GetScreenEffectTexture(0))
	render.SetMaterial(copyMat)
	render.DrawScreenQuad()

	if not ok then
		print("[ZPH] Video error: " .. tostring(err))
		StopRec()
	end
end)

-- ===== Страховка: запис і стан не лишаються ввімкненими після виходу з камери =====
local function ResetCamera()
	StopRec()
	Cam.post = nil
	Cam.onPhoto = nil
	Cam.root = nil
	Cam.shot, Cam.thumb = false, nil
	Cam.smooth = nil
	Cam.front = false
	SendState()
end

hook.Add("Think", "ZPH_CameraWatch", function()
	if Cam.root ~= nil and not IsValid(Cam.root) then ResetCamera() end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if Cam.rec then
		if Cam.rec.helper and RealTime() >= Cam.rec.nextBeat then WriteHelperState(Cam.rec) end
		local wep = ply:GetActiveWeapon()
		if ply:Alive() and IsValid(wep) and wep:GetClass() == "zph_phone" then
			Cam.lostAt = nil
		else
			Cam.lostAt = Cam.lostAt or RealTime()
			if not ply:Alive() or RealTime() - Cam.lostAt >= 0.4 then
				Cam.lostAt = nil
				StopRec()
			end
		end
	end

	-- сервер скидає стан при зміні зброї: якщо телефон швидко дістали знову, надсилаємо стан ще раз
	local now = RealTime()
	if now >= Cam.nextSync then
		Cam.nextSync = now + 1
		if ply:GetNW2Bool("zph_selfie") ~= Cam.front or ply:GetNW2Bool("zph_rec") ~= (Cam.rec ~= nil) or ply:GetNW2Bool("zph_cam") ~= IsValid(Cam.root) then
			SendState()
		end
	end
end)

hook.Add("ShutDown", "ZPH_CameraFinish", StopRec)

-- ===== Рушій для інших камер (TikTok) =====
ZPH.CamEngine = {
	Cam = Cam,
	InitRT = InitRT,
	DrawFeed = DrawFeed,
	StartRec = StartRec,
	StopRec = StopRec,
	Size = function() return rtW, rtH end,
	SendState = SendState,
	ThumbDir = THUMB_DIR,
	VoiceOn = function() return zph_cam_own_voice:GetBool() end,
	-- подвійний тап по кадру перевертає камеру (як у TikTok і Snapchat)
	DoubleTapFlip = function(panel)
		-- відпускання приходить лише після тапу, не після свайпу (свайп гортає лінзи)
		panel.OnMousePressed = function() end
		panel.OnMouseReleased = function(s)
			local now = RealTime()
			if now - (s.LastTap or 0) < 0.35 then
				s.LastTap = 0
				Cam.front = not Cam.front
				Cam.smooth = nil
				SendState()
				UI.Click()
			else
				s.LastTap = now
			end
		end
	end,
}

-- ===== Застосунок =====
-- Режими як на iPhone: підпис без рамки, вибраний жовтий
local function ModeButton(parent, id, label)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(S(68), S(28))
	b.Paint = function(s, w, h)
		local on = Cam.mode == id
		draw.SimpleText(label, "ZPH.xs", w / 2, h / 2, on and Color(255, 214, 10) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		if Cam.rec or Cam.mode == id then return end
		UI.Click()
		Cam.mode = id
	end
	return b
end

-- Свій голос у відео: можна міняти й просто під час запису
-- свій голос у записі: те саме для Camera, TikTok і Snapchat (можна й посеред запису)
local function ToggleVoice()
	local on = not zph_cam_own_voice:GetBool()
	RunConsoleCommand("zph_cam_own_voice", on and "1" or "0")
	if Cam.rec then
		if Cam.rec.helper then WriteHelperState(Cam.rec, on) else SetOwnVoice(on) end
	end
	if on then
		ZPH.Notify("Your voice goes into videos", HelperAlive() and "You won't hear yourself" or "You hear yourself while recording", "ok")
	else
		ZPH.Notify("Your voice stays out of videos", "You won't hear yourself", "ok")
	end
	return on
end

local function VoiceButton(parent)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(S(72), S(28))
	b.Paint = function(s, w, h)
		if Cam.mode ~= "video" then return end
		local on = zph_cam_own_voice:GetBool()
		draw.RoundedBox(S(14), 0, 0, w, h, on and Color(255, 214, 10) or Color(58, 58, 60))
		draw.SimpleText(on and "Voice on" or "Voice off", "ZPH.xs", w / 2, h / 2, on and color_black or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		if Cam.mode ~= "video" then return end
		UI.Click()
		ToggleVoice()
	end
	return b
end

ZPH.RegisterApp("camera", {
	name = "Camera", icon = "camera", asset = "zph/apps/ios_camera.png",
	c1 = Color(210, 215, 224), c2 = Color(90, 100, 120),
	build = function(root)
		-- як на iPhone: кадр на всю ширину, знизу чорна смуга з режимами й кнопками, без заголовка
		root:DockPadding(0, S(52), 0, S(22))
		InitRT()
		Cam.root = root
		Cam.front = false
		Cam.fov = 80
		Cam.mode = "photo"
		Cam.smooth = nil
		Cam.nextRender = 0
		SendState()

		local controls = vgui.Create("DPanel", root)
		controls:Dock(BOTTOM)
		controls:SetTall(S(150))
		controls.Paint = UI.Nop

		local photoBtn = ModeButton(controls, "photo", "PHOTO")
		local videoBtn = ModeButton(controls, "video", "VIDEO")
		local voiceBtn = VoiceButton(controls)

		local shutter = vgui.Create("DButton", controls)
		shutter:SetText("")
		shutter:SetSize(S(84), S(84))
		shutter.Paint = function(s, w, h)
			local cx, cy = w / 2, h / 2
			UI.Circle(cx, cy, S(39), color_white, 48)
			UI.Circle(cx, cy, S(35), color_black, 48)
			if Cam.rec then
				draw.RoundedBox(S(6), cx - S(14), cy - S(14), S(28), S(28), Color(255, 59, 48))
			else
				local r = s:IsDown() and S(28) or S(31)
				UI.Circle(cx, cy, r, Cam.mode == "video" and Color(255, 59, 48) or color_white, 48)
			end
		end
		shutter.DoClick = function()
			if Cam.mode == "photo" then
				Cam.shot = true
			elseif Cam.rec then
				StopRec()
			else
				StartRec()
			end
		end

		local flip = vgui.Create("DButton", controls)
		flip:SetText("")
		flip:SetSize(S(52), S(52))
		flip.Paint = function(s, w, h)
			UI.Circle(w / 2, h / 2, w / 2, Color(58, 58, 60), 32)
			UI.Icon("refresh", w / 2, h / 2, S(28), color_white, S(2.5))
		end
		flip.DoClick = function()
			UI.Click()
			Cam.front = not Cam.front
			Cam.smooth = nil
			SendState()
		end

		local gallery = vgui.Create("DButton", controls)
		gallery:SetText("")
		gallery:SetSize(S(52), S(52))
		gallery.Paint = function(s, w, h)
			local mat = ZPH.LastPhotoMat
			draw.RoundedBox(S(8), 0, 0, w, h, Color(58, 58, 60))
			if mat and not mat:IsError() then
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255)
				ZPH.DrawCover(S(2), S(2), w - S(4), h - S(4))
			elseif not photosIcon:IsError() then
				surface.SetMaterial(photosIcon)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRect(S(6), S(6), w - S(12), h - S(12))
			end
		end
		gallery.DoClick = function() ZPH.OpenApp("photos") end

		controls.PerformLayout = function(s, w)
			photoBtn:SetPos(w / 2 - S(72), S(4))
			videoBtn:SetPos(w / 2 + S(4), S(4))
			voiceBtn:SetPos(w - voiceBtn:GetWide() - S(12), S(4))
			shutter:SetPos((w - shutter:GetWide()) / 2, S(40))
			gallery:SetPos(S(34), S(56))
			flip:SetPos(w - flip:GetWide() - S(34), S(56))
		end

		local feed = vgui.Create("DPanel", root)
		feed:Dock(FILL)
		feed:DockMargin(0, S(4), 0, S(6))
		-- колесо приходить від віртуального курсора через OnZPHWheel, а не OnMouseWheeled
		feed.OnZPHWheel = function(_, dir)
			Cam.fov = math.Clamp(Cam.fov + dir * 5, 15, 100)
			return true
		end
		feed.Paint = function(s, w, h)
			surface.SetDrawColor(12, 12, 14)
			surface.DrawRect(0, 0, w, h)
			DrawFeed(ZPH.DrawCover, 0, 0, w, h)
			-- кратність замість кута, як на iPhone: скрол наближає
			local zoomText = string.format("%.1fx", 80 / Cam.fov)
			UI.Circle(w / 2, h - S(30), S(20), Color(0, 0, 0, 120), 24)
			draw.SimpleText(zoomText, "ZPH.cap", w / 2, h - S(30), Color(255, 214, 10), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if Cam.rec then
				local t = math.floor(RealTime() - Cam.rec.started)
				draw.RoundedBox(S(6), w / 2 - S(44), S(10), S(88), S(28), Color(255, 59, 48))
				draw.SimpleText(string.format("%02d:%02d", math.floor(t / 60), t % 60), "ZPH.med", w / 2, S(24), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		function root:OnClose()
			ResetCamera()
		end
	end,
})

-- оголошена нижче за ZPH.CamEngine, тому прив'язуємо тут
ZPH.CamEngine.ToggleVoice = ToggleVoice

