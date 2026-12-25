-- oink.industries
-- lua source: lua/zph/cl_phone.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S


ZPH.Apps = ZPH.Apps or {}
function ZPH.RegisterApp(id, def)
	def.id = id
	ZPH.Apps[id] = def
end

-- ===== Мережа =====
function ZPH.Send(action, data)
	net.Start("ZPH_Req")
	net.WriteString(action)
	net.WriteTable(data or {})
	net.SendToServer()
end

-- ===== Сповіщення =====
ZPH.Notifs = ZPH.Notifs or {}

function ZPH.Notify(text, sub, kind)
	ZPH.Notifs[#ZPH.Notifs + 1] = { text = text or "", sub = sub or "", kind = kind or "info", t0 = 0, dur = 3.6 }
	UI.Sfx(kind == "err" and "ui_err" or "ui_ok")
end

local function CurNotif()
	local n = ZPH.Notifs[1]
	if not n then return end
	if n.t0 == 0 then n.t0 = CurTime() end
	if CurTime() - n.t0 > n.dur then
		table.remove(ZPH.Notifs, 1)
		return CurNotif()
	end
	return n
end

local function KindColor(k)
	if k == "ok" then return C.green end
	if k == "err" then return C.red end
	if k == "warn" then return C.orange end
	return C.accent2
end

-- HUD-пілюля, коли телефон закритий
local hud = { w = 0, h = 0 }
local function HudFonts()
	local s = ScrH() / 1080
	surface.CreateFont("ZPH.hud1", { font = "Roboto", size = math.floor(20 * s), weight = 700, extended = true })
	surface.CreateFont("ZPH.hud2", { font = "Roboto", size = math.floor(15 * s), weight = 500, extended = true })
end
HudFonts()
hook.Add("OnScreenSizeChanged", "ZPH_HudFonts", HudFonts)
hook.Add("HUDPaint", "ZPH_NotifHUD", function()
	if IsValid(ZPH.Phone) then return end
	local n = CurNotif()
	local s = ScrH() / 1080
	local tw, th = (n and 360 or 120) * s, (n and 64 or 0) * s
	hud.w = Lerp(FrameTime() * 12, hud.w, tw)
	hud.h = Lerp(FrameTime() * 12, hud.h, th)
	if hud.h < 4 then return end
	local x, y = ScrW() / 2 - hud.w / 2, 18 * s
	draw.RoundedBox(hud.h / 2, x, y, hud.w, hud.h, Color(4, 6, 14, 245))
	if n and hud.h > 50 * s then
		if n.kind == "err" or n.kind == "warn" then
			UI.Icon("warning", x + 30 * s, y + hud.h / 2, 16 * s, KindColor(n.kind), 2 * s)
		else
			UI.Circle(x + 30 * s, y + hud.h / 2, 7 * s, KindColor(n.kind), 16)
		end
		draw.SimpleText(UI.Trunc(n.text, "ZPH.hud1", hud.w - 80 * s), "ZPH.hud1", x + 50 * s, y + hud.h / 2 - 11 * s, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if n.sub ~= "" then
			draw.SimpleText(UI.Trunc(n.sub, "ZPH.hud2", hud.w - 80 * s), "ZPH.hud2", x + 50 * s, y + hud.h / 2 + 12 * s, Color(160, 175, 210), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end)

-- ===== Нові повідомлення: картка в правому верхньому куті екрана гри =====
ZPH.MsgPopups = ZPH.MsgPopups or {}
local POPUP_TIME = 7

function ZPH.MsgPopup(d)
	if ZPH.CtlGet and (ZPH.CtlGet("focus") or ZPH.CtlGet("air")) then return end
	table.insert(ZPH.MsgPopups, 1, { app = d.app, from = tostring(d.from or "?"), text = tostring(d.text or ""), anon = d.anon == true, t0 = RealTime() })
	while #ZPH.MsgPopups > 4 do table.remove(ZPH.MsgPopups) end
	UI.Sfx(d.app == "tg" and "tg_in" or "msg_in", 0.7)
end

hook.Add("HUDPaint", "ZPH_MsgPopups", function()
	local list = ZPH.MsgPopups
	if #list == 0 then return end
	local now = RealTime()
	for i = #list, 1, -1 do
		if now - list[i].t0 > POPUP_TIME + 0.4 then table.remove(list, i) end
	end
	local s = ScrH() / 1080
	local w = 380 * s
	local y = 20 * s
	for _, m in ipairs(list) do
		local age = now - m.t0
		-- заїжджає справа, через POPUP_TIME секунд виїжджає назад
		local out = age < POPUP_TIME and math.Clamp(1 - age / 0.25, 0, 1) or math.Clamp((age - POPUP_TIME) / 0.4, 0, 1)
		local lines = UI.Wrap(m.text, "ZPH.hud2", w - 90 * s)
		if #lines > 3 then lines = { lines[1], lines[2], UI.Trunc(lines[3] .. " " .. lines[4], "ZPH.hud2", w - 90 * s) } end
		local h = (48 + #lines * 18) * s
		local x = ScrW() - w - 20 * s + out * out * (w + 40 * s)
		local tg = m.app == "tg"
		local accent = tg and Color(42, 171, 238) or C.green
		draw.RoundedBox(16 * s, x, y, w, h, Color(14, 16, 24, 238))
		draw.RoundedBoxEx(16 * s, x, y, 5 * s, h, accent, true, false, true, false)
		UI.Circle(x + 34 * s, y + 30 * s, 17 * s, accent, 24)
		local initial = "?"
		if not (tg and m.anon) and utf8.len(m.from) and utf8.len(m.from) > 0 then
			initial = string.upper(string.sub(m.from, 1, utf8.offset(m.from, 2) - 1))
		end
		draw.SimpleText(initial, "ZPH.hud1", x + 34 * s, y + 30 * s, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(tg and "TELEGRAM" or "MESSAGES", "ZPH.hud2", x + w - 14 * s, y + 12 * s, accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText(UI.Trunc(m.from, "ZPH.hud1", w - 170 * s), "ZPH.hud1", x + 62 * s, y + 10 * s, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		for li, line in ipairs(lines) do
			draw.SimpleText(line, "ZPH.hud2", x + 62 * s, y + (16 + li * 18) * s, Color(200, 208, 225), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
		y = y + h + 10 * s
	end
end)

-- ===== Прийом відповідей =====
ZPH.Handlers = {
	toast = function(d) ZPH.Notify(d.text, d.sub, d.kind) end,
	call_new = function(d)
		ZPH.Notify("Call: " .. d.name, d.lvlName .. " - " .. d.reason, "warn")
		ZPH.Send("calls_get")
	end,
	report_new = function(d)
		ZPH.Notify("New report #" .. d.id, d.author .. " · targets: " .. d.targets, "warn")
	end,
	msg_new = function(d)
		-- якщо цей чат уже відкритий у телефоні, картку в куті не показуємо
		if ZPH.IsChatOpen and ZPH.IsChatOpen(d) then return end
		ZPH.MsgPopup(d)
	end,
	hit_new = function(d)
		ZPH.Notify("New contract: " .. ZPH.Fmt(d.reward), "Open the Hitman app to take it", "warn")
	end,
	call_status = function(d)
		if d.status == "accepted" then
			ZPH.Notify("Request accepted", d.rank .. " " .. d.by .. " is on the way", "ok")
		else
			ZPH.Notify("Request closed", d.by, "info")
		end
	end,
}

net.Receive("ZPH_Resp", function()
	local action = net.ReadString()
	local data = net.ReadTable()
	local h = ZPH.Handlers[action]
	if h then h(data) end
	if action == "toast" then return end
	ZPH.Data[action] = data
	if action == "players" then
		for i = #ZPH.PlayerLists, 1, -1 do
			local p = ZPH.PlayerLists[i]
			if IsValid(p) then p:Fill() else table.remove(ZPH.PlayerLists, i) end
		end
	end
	if action == "profile" then
		ZPH.Volume = data.volume or 70
		ZPH.Wallpaper = data.wallpaper or 1
	end
	if IsValid(ZPH.App) and ZPH.App.OnData then ZPH.App:OnData(action, data) end
	if action == "call_new" or action == "report_new" then
		if IsValid(ZPH.App) and ZPH.App.OnData then ZPH.App:OnData("refresh", data) end
	end
end)

hook.Add("InitPostEntity", "ZPH_FirstProfile", function()
	timer.Simple(3, function() ZPH.Send("profile_get") end)
end)

-- ===== Дати українською =====
local DAYS = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
local MONTHS = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }
local function DateStr()
	local t = os.date("*t")
	return DAYS[t.wday] .. ", " .. t.day .. " " .. MONTHS[t.month]
end

local function Money()
	local ply = LocalPlayer()
	if IsValid(ply) then return ZPH.GetNetMoney(ply, "ZPH_Money") end
	return 0
end

-- ===== Домашній екран =====
local DOCK = { "dialer", "messages", "music", "camera" }
-- Перша сторінка - застосунки iPhone, друга - ігрові. Запис із "@" - папка.
local GRID = {
	"facetime", "calendar", "photos", "maps",
	"notes", "reminders", "clock", "weather",
	"bank", "stocks", "calculator", "settings",
	"crypto", "telegram", "applestore",
	"@utils", "files", "tiktok", "snapchat", "shop", "profile", "quests", "hitman",
	"quiz", "kombat", "calls", "market",
	"inventory", "upgrader", "duel", "forbes",
	"binds", "zombie", "buddies", "@games",
}
-- Застосунки сторонніх аддонів зібрані в одну папку на робочому столі
local FOLDERS = {
	-- 20 міні-ігор: список заповнює ZPH.GameKit.Register (cl_games_*.lua), 4 колонки, щоб папка вмістилась
	["@games"] = { id = "@games", name = "Games", cols = 4, apps = {} },
	-- Compass, Measure, Level (cl_app_utils.lua)
	["@utils"] = { id = "@utils", name = "Utilities", apps = { "compass", "measure", "level" } },
}
ZPH.HomeFolders = FOLDERS
local function FolderOf(id)
	for fid, f in pairs(FOLDERS) do
		if table.HasValue(f.apps, id) then return fid end
	end
end

-- застосунки з level бачать лише гравці з достатнім рангом;
-- ZPH.AppsOff - застосунки, вимкнені сервером (немає аддона або вимкнув суперадмін, див. sv_apps)
local function CanSee(def)
	if not def then return false end
	if ZPH.AppsOff and ZPH.AppsOff[def.id] then return false end
	return not def.level or ZPH.Level(LocalPlayer()) >= def.level
end

local APP_MATS = {}
local function AppMaterial(path)
	if not path or path == "" then return end
	if not APP_MATS[path] then APP_MATS[path] = Material(path, "smooth") end
	return APP_MATS[path]
end

-- Іконки застосунків. У MidexKombat своя картинка з налаштувань, тому вона обрізається формою іконки.
local ICONS = {
	messages = "ic_messages", telegram = "ic_telegram", quests = "ic_quests", hitman = "ic_hitman", quiz = "ic_quiz",
	crypto = "ic_crypto", stocks = "ic_stocks", calls = "ic_admin", inventory = "ic_inventory", market = "ic_market",
	upgrader = "ic_upgrader", mog = "ic_mog",
	forbes = "ic_forbes", reports = "ic_reports",
	applestore = "ic_applestore", crypto = "ic_trust", calendar = "ic_calendar", clock = "ic_clock",
	calculator = "ic_calculator", notes = "ic_notes", weather = "ic_weather", reminders = "ic_reminders", music = "ic_music",
}

local function IconAsset(def)
	if ICONS[def.id] then return "zph/apps/" .. ICONS[def.id] .. ".png" end
	return def.asset
end

ZPH.IconPanels = {}

-- Анімація іконки: пружина під пальцем (стискається і з легким перельотом повертається)
-- і поява після розблокування: іконки наближаються з глибини одна за одною від центру, як на iPhone.
local PRESS_SCALE, PRESS_STIFF, PRESS_DAMP = 0.86, 420, 0.42
local INTRO_TIME, INTRO_ZOOM = 0.5, 0.22
local function IconAnim(s)
	local dt = math.min(FrameTime(), 0.05)
	local want = s:IsDown() and PRESS_SCALE or 1
	s.pk, s.pv = s.pk or 1, s.pv or 0
	local steps = math.min(12, math.max(1, math.ceil(dt * 240)))
	local c = 2 * math.sqrt(PRESS_STIFF) * PRESS_DAMP
	for _ = 1, steps do
		local h = dt / steps
		s.pv = s.pv + (PRESS_STIFF * (want - s.pk) - c * s.pv) * h
		s.pk = s.pk + s.pv * h
	end
	local k, a = s.pk, 1
	local t0 = ZPH.HomeIntroT0
	if not t0 then return k * (1 + INTRO_ZOOM), 0 end
	local t = math.Clamp((RealTime() - t0 - (s.IntroDelay or 0)) / INTRO_TIME, 0, 1)
	if t < 1 then
		local e = 1 - (1 - t) ^ 3
		k = k * (1 + INTRO_ZOOM * (1 - e))
		a = e
	end
	return k, a
end

-- Червона крапка з числом "підстрибує", коли число зростає
local function BadgePop(s, badge)
	if badge > (s.LastBadge or 0) then s.BadgeT = RealTime() end
	s.LastBadge = badge
	local t = RealTime() - (s.BadgeT or 0)
	if t > 0.5 then return 1 end
	return 1 + 0.45 * math.sin(t / 0.5 * math.pi) * (1 - t / 0.5)
end

-- boxW - ширина кнопки (ширша за іконку, щоб підпис не обрізався), font - шрифт підпису, noLabel - без підпису (док)
local function AppIcon(parent, def, size, boxW, font, noLabel)
	font = font or "ZPH.xs"
	local rad = math.floor(size * 0.235)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(boxW or size, size + (noLabel and 0 or S(24)))
	b.IconSize = size
	b.ZPH_Overflow = S(14)
	ZPH.IconPanels[def.id] = b
	b.Paint = function(s, w, h)
		local k, fade = IconAnim(s)
		if fade <= 0 then return end
		local baseA = surface.GetAlphaMultiplier()
		if fade < 1 then surface.SetAlphaMultiplier(baseA * fade) end
		-- іконка масштабується навколо свого центру, підпис стоїть на місці
		local sz = size * k
		local x, y = (w - sz) / 2, (size - sz) / 2
		local r = math.floor(sz * 0.235)
		local mat = AppMaterial(IconAsset(def))
		if mat and not mat:IsError() then
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, 255)
			if def.id == "kombat" then
				surface.DrawPoly(UI.RoundPoly(x, y, sz, sz, r, function(vx, vy) return (vx - x) / sz, (vy - y) / sz end))
			else
				surface.DrawTexturedRect(x, y, sz, sz)
			end
		else
			local c1, c2 = def.c1 or C.accent, def.c2 or C.accent
			draw.RoundedBox(r, x, y, sz, sz, c2)
			draw.RoundedBoxEx(r, x, y, sz, sz * 0.6, c1, true, true, false, false)
			UI.Icon(def.icon, w / 2, size / 2, sz * 0.5, color_white, math.max(2, sz * 0.07))
		end
		-- живі іконки: Календар показує сьогоднішній день, Годинник - час
		if def.iconOverlay then def.iconOverlay(x, y, sz) end
		-- натиснута іконка темнішає, як на iOS
		if s:IsDown() then draw.RoundedBox(r, x, y, sz, sz, Color(0, 0, 0, 90)) end
		if not noLabel then
			local name = UI.Trunc(def.name, font, w - S(2))
			draw.SimpleText(name, font, w / 2 + 1, size + S(6), Color(0, 0, 0, 110), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(name, font, w / 2, size + S(5), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
		local badge = def.badge and def.badge() or 0
		local pop = BadgePop(s, badge)
		if badge > 0 then
			local old = DisableClipping(true)
			UI.Circle(x + sz - S(4), y + S(4), S(12) * pop, Color(255, 59, 48), 20)
			draw.SimpleText(tostring(math.min(badge, 99)), "ZPH.xs", x + sz - S(4), y + S(4), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			DisableClipping(old)
		end
		if fade < 1 then surface.SetAlphaMultiplier(baseA) end
	end
	b.DoClick = function()
		UI.Click()
		ZPH.OpenApp(def.id)
	end
	return b
end

local function OpenAppSearch(screen)
	if IsValid(screen.SearchOverlay) then return end
	local overlay = vgui.Create("DPanel", screen)
	screen.SearchOverlay = overlay
	overlay:SetSize(screen:GetWide(), screen:GetTall())
	overlay:SetPos(0, 0)
	overlay:SetZPos(700)
	overlay.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0, 115)
		surface.DrawRect(0, 0, w, h)
	end
	local card = vgui.Create("DPanel", overlay)
	card:SetSize(screen:GetWide() - S(28), math.min(S(470), screen:GetTall() - S(220)))
	card:SetPos(S(14), S(232))
	card.Paint = function(s, w, h) draw.RoundedBox(S(22), 0, 0, w, h, C.bg2) end
	local search = UI.Entry(card, "Search apps…")
	search:Dock(TOP)
	search:SetTall(S(40))
	search:DockMargin(S(12), S(12), S(54), S(8))
	local close = UI.IconButton(card, "close", function()
		if IsValid(overlay) then overlay:Remove() end
	end, C.sub, C.card2)
	close:SetSize(S(32), S(32))
	close:SetPos(card:GetWide() - S(44), S(16))
	local list = UI.Scroll(card)
	list:Dock(FILL)
	list:DockMargin(S(12), 0, S(12), S(12))
	local function Fill()
		list:Clear()
		local query = string.lower(search:GetText() or "")
		local seen = {}
		for _, id in ipairs(DOCK) do
			local def = ZPH.Apps[id]
			if def and (query == "" or string.find(string.lower(def.name), query, 1, true)) then
				local row = UI.Button(list, def.name, function()
					if IsValid(overlay) then overlay:Remove() end
					ZPH.OpenApp(id)
				end, C.card2, "ZPH.md")
				row:Dock(TOP)
				row:SetTall(S(42))
				row:DockMargin(0, 0, 0, S(5))
			end
		end
		local all = {}
		for _, id in ipairs(GRID) do
			if FOLDERS[id] then
				for _, inner in ipairs(FOLDERS[id].apps) do all[#all + 1] = inner end
			else
				all[#all + 1] = id
			end
		end
		for _, id in ipairs(all) do
			if not seen[id] then
				seen[id] = true
				local def = ZPH.Apps[id]
				if CanSee(def) and (query == "" or string.find(string.lower(def.name), query, 1, true)) then
					local row = UI.Button(list, def.name, function()
						if IsValid(overlay) then overlay:Remove() end
						ZPH.OpenApp(id)
					end, C.card2, "ZPH.md")
					row:Dock(TOP)
					row:SetTall(S(42))
					row:DockMargin(0, 0, 0, S(5))
				end
			end
		end
	end
	search.OnChange = Fill
	Fill()
	search:RequestFocus()
end

-- ===== Повідомлення від суперадмінів (табличка в правому верхньому куті домашнього екрана) =====
ZPH.Announce = ZPH.Announce or { text = "" }

local function IsSuperAdmin()
	local ply = LocalPlayer()
	return IsValid(ply) and ZPH.Level(ply) >= 4
end

-- текст у кілька рядків; останній обрізається "…", якщо не вліз
local function DrawWrapped(text, font, x, y, maxw, maxLines, lineH, col)
	local lines = UI.Wrap(text, font, maxw)
	for i = 1, math.min(#lines, maxLines) do
		local line = lines[i]
		if i == maxLines and #lines > maxLines then line = UI.Trunc(line .. " …", font, maxw) end
		draw.SimpleText(line, font, x, y + (i - 1) * lineH, col)
	end
	return math.min(#lines, maxLines)
end

local function OpenAnnounce(screen)
	if not IsValid(screen) then return end
	local a = ZPH.Announce or {}
	local text = a.text or ""
	local admin = IsSuperAdmin()
	local m = UI.Modal(screen, admin and "Message for players" or "From the admins", admin and S(420) or S(300))
	local b = m.Body

	local view = vgui.Create("DPanel", b)
	view:Dock(TOP)
	view:SetTall(admin and S(150) or S(220))
	view:DockMargin(0, 0, 0, S(10))
	view.Paint = function(s, w, h)
		draw.RoundedBox(S(14), 0, 0, w, h, C.bg)
		surface.SetDrawColor(C.accent2)
		surface.DrawRect(0, S(12), S(3), h - S(24))
		if text == "" then
			draw.SimpleText("Nothing posted yet", "ZPH.md", S(16), S(16), C.sub)
			return
		end
		local lineH = S(22)
		local maxLines = math.max(1, math.floor((h - S(48)) / lineH))
		DrawWrapped(text, "ZPH.md", S(16), S(14), w - S(28), maxLines, lineH, C.text)
		local meta = (a.author ~= "" and a.author or "Admin") .. ", " .. UI.TimeAgo(os.time() - (a.time or os.time()))
		draw.SimpleText(UI.Trunc(meta, "ZPH.xs", w - S(28)), "ZPH.xs", S(16), h - S(12), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
	if not admin then return end

	local entry = UI.Entry(b, "Write a message for all players")
	entry:Dock(TOP)
	entry:SetTall(S(44))
	entry:DockMargin(0, 0, 0, S(4))
	entry:SetText(text)
	local hint = vgui.Create("DPanel", b)
	hint:Dock(TOP)
	hint:SetTall(S(22))
	hint:DockMargin(0, 0, 0, S(10))
	hint.Paint = function(s, w, h)
		local n = utf8.len(entry:GetText() or "") or 0
		draw.SimpleText("Everyone sees it on the home screen", "ZPH.xs", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(n .. " / 200", "ZPH.xs", w, h / 2, n > 200 and C.red or C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local row = vgui.Create("DPanel", b)
	row:Dock(TOP)
	row:SetTall(S(46))
	row.Paint = UI.Nop
	local post = UI.Button(row, "Post message", function()
		local value = string.Trim(entry:GetText() or "")
		if value == "" then ZPH.Notify("Write a message first", "", "err") return end
		ZPH.Send("announce_set", { text = value })
		m:Close()
	end, C.accent, "ZPH.mdb")
	local remove = UI.Button(row, "Remove", function()
		ZPH.Send("announce_set", { text = "" })
		m:Close()
	end, C.card2, "ZPH.mdb")
	remove:SetEnabled(text ~= "")
	row.PerformLayout = function(s, w, h)
		local rw = S(120)
		post:SetPos(0, 0) post:SetSize(w - rw - S(8), h)
		remove:SetPos(w - rw, 0) remove:SetSize(rw, h)
	end
end

ZPH.Handlers.announce = function(d)
	ZPH.Announce = { text = tostring(d.text or ""), author = tostring(d.author or ""), time = tonumber(d.time) or 0 }
	if d.new and ZPH.Announce.text ~= "" then ZPH.Notify("Message from the admins", ZPH.Announce.text, "info") end
end

-- ===== Папка на робочому столі =====
local function FolderApps(f)
	local out = {}
	for _, id in ipairs(f.apps) do
		local def = ZPH.Apps[id]
		if CanSee(def) then out[#out + 1] = def end
	end
	return out
end

function ZPH.CloseFolder()
	local home = ZPH.HomePanel
	if not IsValid(home) or not IsValid(home.FolderOverlay) then return false end
	home.FolderOverlay:Remove()
	return true
end

local function OpenFolder(home, f, icon)
	if IsValid(home.FolderOverlay) then home.FolderOverlay:Remove() end
	local sw, sh = home:GetSize()
	local ov = vgui.Create("DPanel", home)
	home.FolderOverlay = ov
	ov:SetSize(sw, sh)
	ov:SetZPos(600)
	ov.ZPH_NoSwipe = true
	ov.ZPH_Label = "FolderOverlay"
	ov.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, S(2), { fresh = true, noShadow = true, tint = Color(0, 0, 0, 60), rim = Color(0, 0, 0, 0), solid = Color(0, 0, 0, 170) })
		draw.SimpleText(UI.Trunc(f.name, "ZPH.large", w - S(40)), "ZPH.large", w / 2, s.TitleY or 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	-- натискання повз папку закриває її
	ov.DoClick = function() UI.Click() ov:Remove() end

	local defs = FolderApps(f)
	local cols = f.cols or 3
	local rows = math.max(1, math.ceil(#defs / cols))
	local cardW = sw - S(56)
	local cellW = (cardW - S(24)) / cols
	local cellH = S(106)
	-- велика папка (Games): іконки менші, щоб усі рядки влізли на екран
	local iconS = S(70)
	if rows * cellH + S(26) > sh - S(200) then
		cellH = math.floor((sh - S(226)) / rows)
		iconS = math.max(S(44), cellH - S(30))
	end
	iconS = math.min(iconS, math.floor(cellW) - S(8))
	local cardH = rows * cellH + S(26)
	local card = vgui.Create("DPanel", ov)
	card:SetSize(cardW, cardH)
	card:SetPos(S(28), (sh - cardH) / 2)
	card.ZPH_Label = "FolderCard"
	card.OnMousePressed = UI.Nop
	card.Paint = function(s, w, h) UI.Glass(0, 0, w, h, S(40)) end
	ov.TitleY = (sh - cardH) / 2 - S(44)
	for i, def in ipairs(defs) do
		local b = AppIcon(card, def, iconS, math.floor(cellW), "ZPH.xs")
		b:SetPos(math.floor(S(12) + ((i - 1) % cols) * cellW), S(16) + math.floor((i - 1) / cols) * cellH)
	end

	-- папка розкривається з іконки
	local ix, iy = 0, 0
	local p = icon
	while IsValid(p) and p ~= home do
		local x, y = p:GetPos()
		ix, iy = ix + x, iy + y
		p = p:GetParent()
	end
	local t0 = RealTime()
	local tx, ty = S(28), (sh - cardH) / 2
	local s0 = S(70) / cardW
	ov.Think = function()
		local t = math.Clamp((RealTime() - t0) / 0.24, 0, 1)
		if t >= 1 then
			card.ZPH_XF = nil
			ov.Think = nil
			return
		end
		local e = 1 - (1 - t) ^ 3
		local k = s0 + (1 - s0) * e
		card.ZPH_XF = { s = k, x = (ix + (icon:GetWide() - S(70)) / 2) * (1 - e) + 0, y = iy * (1 - e), a = math.min(1, t * 4) }
		card.ZPH_XF.x = card.ZPH_XF.x + (tx * e - tx * k)
		card.ZPH_XF.y = card.ZPH_XF.y + (ty * e - ty * k)
	end
	return ov
end

-- Іконка папки: скло і дев'ять маленьких іконок
local function FolderIcon(parent, home, f, size, boxW, font)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetSize(boxW or size, size + S(24))
	b.IconSize = size
	b.ZPH_Label = f.name
	ZPH.IconPanels[f.id] = b
	b.Paint = function(s, w, h)
		local k, fade = IconAnim(s)
		if fade <= 0 then return end
		local baseA = surface.GetAlphaMultiplier()
		if fade < 1 then surface.SetAlphaMultiplier(baseA * fade) end
		local sz = size * k
		local x, top = (w - sz) / 2, (size - sz) / 2
		local rad = math.floor(sz * 0.235)
		UI.Glass(x, top, sz, sz, rad, { noShadow = true })
		local defs = FolderApps(f)
		local mini = sz * 0.235
		local gap = sz * 0.06
		local x0 = x + (sz - mini * 3 - gap * 2) / 2
		local y0 = top + (sz - mini * 3 - gap * 2) / 2
		for i = 1, math.min(9, #defs) do
			local mat = AppMaterial(IconAsset(defs[i]))
			local mx, my = x0 + ((i - 1) % 3) * (mini + gap), y0 + math.floor((i - 1) / 3) * (mini + gap)
			if mat and not mat:IsError() then
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(mx, my, mini, mini)
			else
				draw.RoundedBox(mini * 0.24, mx, my, mini, mini, defs[i].c2 or C.accent)
			end
		end
		if s:IsDown() then draw.RoundedBox(rad, x, top, sz, sz, Color(0, 0, 0, 70)) end
		local name = UI.Trunc(f.name, font, w - S(2))
		draw.SimpleText(name, font, w / 2 + 1, size + S(6), Color(0, 0, 0, 110), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(name, font, w / 2, size + S(5), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		if fade < 1 then surface.SetAlphaMultiplier(baseA) end
	end
	b.DoClick = function(s)
		UI.Click()
		OpenFolder(home, f, s)
	end
	return b
end

local function BuildHome(screen)
	local sw, sh = screen:GetWide(), screen:GetTall()
	local home = vgui.Create("DPanel", screen)
	home:SetSize(sw, sh)
	home.Paint = UI.Nop
	home.ZPH_Theme = "dark"
	-- поява іконок починається, щойно зник екран блокування
	home.Think = function()
		if not ZPH.HomeIntroT0 and not IsValid(ZPH.LockPanel) and not IsValid(ZPH.LockSetupPanel) then
			ZPH.HomeIntroT0 = RealTime()
		end
	end

	-- Сітка як на iPhone: 4 колонки, перша сторінка починається з віджетів
	-- звичайний телефон: 4 колонки; ширший екран Duo: більше колонок, як на iPad
	local gridMargin = S(10)
	local COLS = sw / sh < 0.56 and 4 or math.floor((sw - gridMargin * 2) / S(sw / sh > 1.1 and 148 or 124))
	local cw = (sw - gridMargin * 2) / COLS
	local size = S(70)
	local dockSize = S(70)
	local gridStep = S(106)
	local gridBottom = sh - S(170)
	local widgetTop, widgetH = S(62), S(172)
	local WIDE = sw / sh > 1.1
	local pageTops = { widgetTop + widgetH + S(14) }
	local pagesOf = { {} }
	for _, id in ipairs(GRID) do
		local def = FOLDERS[id] or ZPH.Apps[id]
		-- порожня папка на столі не потрібна
		local show = FOLDERS[id] and #FolderApps(def) > 0 or (not FOLDERS[id] and CanSee(def))
		if show then
			local pg = #pagesOf
			local cap = math.max(1, math.floor((gridBottom - pageTops[pg]) / gridStep)) * COLS
			if #pagesOf[pg] >= cap then
				pg = pg + 1
				pagesOf[pg] = {}
				pageTops[pg] = S(70)
			end
			table.insert(pagesOf[pg], def)
		end
	end
	local pageCount = #pagesOf
	ZPH.HomePage = math.Clamp(ZPH.HomePage or 1, 1, pageCount)
	home.PageCount = pageCount

	local strip = vgui.Create("DPanel", home)
	strip:SetSize(sw * pageCount, sh)
	strip.Paint = UI.Nop
	strip.X0 = -(ZPH.HomePage - 1) * sw
	strip:SetPos(strip.X0, 0)
	strip.Think = function(s)
		-- сторінки йдуть за пальцем під час свайпу, а потім доїжджають до поточної
		local target = -(ZPH.HomePage - 1) * sw + (ZPH.SwipeDX or 0) * 0.85
		s.X0 = Lerp(math.min(1, FrameTime() * 14), s.X0, target)
		if math.abs(s.X0 - target) < 0.5 then s.X0 = target end
		s:SetPos(math.Round(s.X0), 0)
	end

	local pages = {}
	for i = 1, pageCount do
		local pnl = vgui.Create("DPanel", strip)
		pnl:SetPos((i - 1) * sw, 0)
		pnl:SetSize(sw, sh)
		pnl.Paint = UI.Nop
		pages[i] = pnl
	end
	local page1 = pages[1]

	-- крапки сторінок над пошуком
	home.PaintOver = function(s, w, h)
		if pageCount < 2 then return end
		local dot, dgap = S(7), S(9)
		local total = pageCount * dot + (pageCount - 1) * dgap
		local x0, y = w / 2 - total / 2, sh - S(162)
		for i = 1, pageCount do
			local cx = x0 + (i - 1) * (dot + dgap) + dot / 2
			UI.Circle(cx, y, dot / 2, Color(255, 255, 255, i == ZPH.HomePage and 240 or 90), 12)
		end
	end

	-- ===== Віджети першої сторінки =====
	local wx = S(22)
	local widgetW = math.min((sw - wx * 2 - S(16)) / 2, S(WIDE and 320 or 300))
	local DAYS_FULL = { "SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY" }
	local MONTHS_FULL = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }

	-- дата і час, як віджет Календаря
	local clock = vgui.Create("DButton", page1)
	clock:SetText("")
	clock:SetPos(wx, widgetTop)
	clock:SetSize(widgetW, widgetH)
	clock.DoClick = function()
		UI.Click()
		ZPH.OpenApp("calendar")
	end
	clock.Paint = function(s, w, h)
		local t = os.date("*t")
		UI.Glass(0, 0, w, h, S(26))
		draw.SimpleText(DAYS_FULL[t.wday], "ZPH.head", S(16), S(16), C.red)
		draw.SimpleText(tostring(t.day), "ZPH.num", S(15), S(36), C.text)
		draw.SimpleText(MONTHS_FULL[t.month], "ZPH.sm", S(16), S(84), C.sub)
		draw.SimpleText(os.date("%H:%M"), "ZPH.xl", S(15), h - S(48), C.text)
	end

	-- Гаманець
	local halfH = (widgetH - S(12)) / 2
	local walletCard = vgui.Create("DButton", page1)
	walletCard:SetText("")
	walletCard:SetPos(wx + widgetW + S(16), widgetTop)
	walletCard:SetSize(widgetW, halfH)
	walletCard.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, S(22))
		if s:IsDown() then draw.RoundedBox(S(22), 0, 0, w, h, Color(0, 0, 0, 40)) end
		local ply = LocalPlayer()
		local cryptoUsd = IsValid(ply) and ZPH.GetNetMoney(ply, "ZPH_CryptoUsd") or 0
		-- сума не стрибає, а перераховується, і на мить світиться зеленим чи червоним
		local money = Money()
		if not s.Shown then s.Shown = money end
		if money ~= s.Target then
			if s.Target then s.FlashCol, s.FlashT = money > s.Target and C.green or C.red, RealTime() end
			s.Target, s.From, s.T0 = money, s.Shown, RealTime()
		end
		local rt = math.Clamp((RealTime() - (s.T0 or 0)) / 0.7, 0, 1)
		s.Shown = Lerp(1 - (1 - rt) ^ 3, s.From or money, money)
		local col = C.text
		local ft = RealTime() - (s.FlashT or 0)
		if s.FlashCol and ft < 1.2 then
			local k = 1 - ft / 1.2
			col = Color(Lerp(k, C.text.r, s.FlashCol.r), Lerp(k, C.text.g, s.FlashCol.g), Lerp(k, C.text.b, s.FlashCol.b))
		end
		draw.SimpleText("Wallet", "ZPH.xs", S(14), S(10), C.sub)
		draw.SimpleText(UI.Trunc(ZPH.Fmt(rt < 1 and math.Round(s.Shown) or money), "ZPH.wnum", w - S(24)), "ZPH.wnum", S(14), S(27), col)
		draw.SimpleText(UI.Trunc("+ " .. ZPH.Fmt(cryptoUsd) .. " crypto", "ZPH.cap", w - S(24)), "ZPH.cap", S(14), h - S(22), C.sub)
		local unseen = IsValid(ply) and ply:GetNWInt("ZPH_CryptoUnseen", 0) or 0
		if unseen > 0 then UI.Circle(w - S(14), S(14), S(5), C.red, 12) end
	end
	walletCard.DoClick = function()
		UI.Click()
		ZPH.OpenApp("bank")
	end

	-- Повідомлення суперадмінів
	local announce = vgui.Create("DButton", page1)
	announce:SetText("")
	announce:SetPos(wx + widgetW + S(16), widgetTop + halfH + S(12))
	announce:SetSize(widgetW, halfH)
	announce.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, S(22))
		local a = ZPH.Announce or {}
		local text = a.text or ""
		if text == "" then
			-- порожньо: суперадмін бачить запрошення написати
			UI.Icon("edit", S(24), h / 2, S(20), C.accent, S(2))
			draw.SimpleText("Post a message", "ZPH.xs", S(42), h / 2 - S(9), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("for all players", "ZPH.cap", S(42), h / 2 + S(9), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end
		draw.SimpleText("From admins, " .. UI.TimeAgo(os.time() - (a.time or os.time())), "ZPH.cap", S(14), S(12), C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		DrawWrapped(text, "ZPH.cap", S(14), S(22), w - S(26), 3, S(15), C.text)
	end
	announce.DoClick = function()
		UI.Click()
		OpenAnnounce(screen)
	end
	-- гравці бачать табличку лише коли є повідомлення; суперадмін - завжди. Без неї Гаманець займає весь стовпчик.
	page1.Think = function()
		local has = (ZPH.Announce and ZPH.Announce.text or "") ~= ""
		local want = has or IsSuperAdmin()
		if announce:IsVisible() ~= want then
			announce:SetVisible(want)
			walletCard:SetTall(want and halfH or widgetH)
		end
	end

	-- тимчасовий noclip - пігулка внизу віджета дати, з'являється лише коли він є
	local noclipToggle = vgui.Create("DButton", page1)
	noclipToggle:SetText("")
	noclipToggle:SetSize(S(84), S(26))
	noclipToggle:SetPos(wx + widgetW - S(96), widgetTop + S(50))
	noclipToggle.Think = function(s)
		local ply = LocalPlayer()
		local active = IsValid(ply) and ply:GetNWBool("ZPH_TempNoclipActive", false)
		local count = IsValid(ply) and ply:GetNWInt("ZPH_TempNoclipInventoryCount", 0) or 0
		s:SetVisible(active or count > 0)
	end
	noclipToggle.Paint = function(s, w, h)
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local active = ply:GetNWBool("ZPH_TempNoclipActive", false)
		local seconds = ply:GetNWInt("ZPH_TempNoclipSeconds", 0)
		local label = active and (math.floor(seconds / 60) .. "m " .. (seconds % 60) .. "s") or "Noclip"
		draw.RoundedBox(h / 2, 0, 0, w, h, active and C.green or C.accent)
		draw.SimpleText(label, "ZPH.cap", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	noclipToggle.DoClick = function()
		UI.Click()
		local ply = LocalPlayer()
		if IsValid(ply) and (ply:GetNWBool("ZPH_TempNoclipActive", false) or ply:GetNWInt("ZPH_TempNoclipInventoryCount", 0) > 0) then
			ZPH.Send("inventory_toggle")
		else
			ZPH.OpenApp("inventory")
		end
	end

	for pg, defs in ipairs(pagesOf) do
		for i, def in ipairs(defs) do
			local b = def.apps and FolderIcon(pages[pg], home, def, size, math.floor(cw), "ZPH.xs") or AppIcon(pages[pg], def, size, math.floor(cw), "ZPH.xs")
			local col = (i - 1) % COLS
			local row = math.floor((i - 1) / COLS)
			b:SetPos(math.floor(gridMargin + col * cw), pageTops[pg] + row * gridStep)
			-- ближчі до центру з'являються першими
			local dx, dy = gridMargin + (col + 0.5) * cw - sw / 2, pageTops[pg] + row * gridStep + size / 2 - sh * 0.45
			b.IntroDelay = math.sqrt(dx * dx + dy * dy) / sh * 0.22
		end
	end

	-- пігулка пошуку над доком
	local search = vgui.Create("DButton", home)
	search:SetText("")
	search:SetSize(S(104), S(32))
	search:SetPos((sw - S(104)) / 2, sh - S(152))
	search.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, h / 2, { noShadow = true })
		UI.Icon("search", S(22), h / 2, S(16), C.text, S(2))
		draw.SimpleText("Search", "ZPH.xs", S(36), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	search.DoClick = function()
		UI.Click()
		OpenAppSearch(screen)
	end
	if ZPH.MyPhone().fold then
		local fold = vgui.Create("DButton", home)
		fold:SetText("")
		fold:SetSize(S(104), S(32))
		fold:SetPos(sw / 2 + S(60), sh - S(152))
		fold.ZPH_Label = "FoldButton"
		fold.Paint = function(s, w, h)
			UI.Glass(0, 0, w, h, h / 2, { noShadow = true })
			draw.SimpleText(ZPH.FoldOpen and "Fold" or "Unfold", "ZPH.xs", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		fold.DoClick = function()
			UI.Click()
			ZPH.ToggleFold()
		end
	end

	-- скляний док, іконки без підписів
	local dock = vgui.Create("DPanel", home)
	dock:SetSize(sw - S(20), S(98))
	dock:SetPos(S(10), sh - S(112))
	dock.Paint = function(s, w, h)
		UI.Glass(0, 0, w, h, S(38))
	end
	local dockN = #DOCK
	for i, id in ipairs(DOCK) do
		local def = ZPH.Apps[id]
		if def then
			local slotW = (dock:GetWide() - S(8)) / dockN
			local b = AppIcon(dock, def, dockSize, math.floor(slotW), nil, true)
			b:SetPos(math.floor(S(4) + (i - 1) * slotW), (dock:GetTall() - dockSize) / 2)
			b.IntroDelay = 0.1 + i * 0.025
		end
	end
	ZPH.Send("inventory_get")
	return home
end

-- Чи закритий застосунок для цього гравця. Розділ налаштувань (def.parent) суперадмін може відкрити
-- і вимкненим: лише там його можна ввімкнути назад.
local function TurnedOff(id)
	if not (ZPH.AppsOff and ZPH.AppsOff[id]) then return false end
	local def = ZPH.Apps[id]
	return not (def and def.parent and ZPH.Level(LocalPlayer()) >= 4)
end

-- Сервер повідомив, які застосунки вимкнені -> перебудувати домашній екран
ZPH.Handlers.apps = function(data)
	ZPH.AppsOff = data.off or {}
	if IsValid(ZPH.App) and TurnedOff(ZPH.App.AppId) then ZPH.Home() end
	local scr = ZPH.Screen
	if not IsValid(scr) or not IsValid(ZPH.HomePanel) then return end
	local visible = ZPH.HomePanel:IsVisible()
	ZPH.HomePanel:Remove()
	local home = BuildHome(scr)
	home:MoveToBack()
	home:SetVisible(visible)
	ZPH.HomePanel = home
end

-- ===== Apps =====
-- Анімації: застосунок виростає з іконки й повертається в неї, розділ налаштувань заїжджає справа.
-- Панелі не змінюють розміру (їх не треба перекладати): WalkPaint малює їх через перетворення ZPH_XF.
local ANIM_OPEN, ANIM_CLOSE, ANIM_PUSH = 0.38, 0.32, 0.3
local Anim

local function AbsPos(p)
	local ax, ay, n = 0, 0, 0
	while IsValid(p) and p ~= ZPH.Screen and n < 40 do
		local x, y = p:GetPos()
		ax, ay = ax + x, ay + y
		p = p:GetParent()
		n = n + 1
	end
	return ax, ay
end

local function IconRect(id)
	local b = ZPH.IconPanels[id]
	if not IsValid(b) then
		local fid = FolderOf(id)
		b = fid and ZPH.IconPanels[fid]
	end
	local scr = ZPH.Screen
	if not IsValid(b) or not IsValid(scr) then return end
	local x, y = AbsPos(b)
	local size = b.IconSize
	x = x + (b:GetWide() - size) / 2
	-- значок на іншій сторінці: застосунок виростає з-за краю, де б він був
	return x, y, size
end

local function ClearXF(p)
	if IsValid(p) then p.ZPH_XF = nil end
end

local function FinishAnim()
	if not Anim then return end
	local a = Anim
	Anim = nil
	ClearXF(a.root)
	ClearXF(a.under)
	ClearXF(a.master)
	if IsValid(ZPH.HomePanel) then
		ClearXF(ZPH.HomePanel)
		ZPH.HomePanel:SetVisible(not IsValid(ZPH.App))
	end
	if a.kill then
		for _, p in ipairs(a.kill) do
			if IsValid(p) then p:Remove() end
		end
	end
	if a.done then a.done() end
end
ZPH.FinishAppAnim = FinishAnim

-- ===== Вихід зі застосунку: свайп угору, застосунок зменшується за пальцем =====
-- Нижній край картки йде за курсором, тому вона рухається точно під пальцем
local function DragState(W, H, dx, up)
	up = math.Clamp(up, 0, H * 0.8)
	local p = math.Clamp(up / (H * 0.55), 0, 1)
	local s = 1 - 0.52 * p
	return { p = p, s = s, cx = W / 2 + dx * 0.55, cy = H - up - H * s / 2 }
end

local function CardXF(st, W, H, alpha)
	return { s = st.s, x = st.cx - W / 2 * st.s, y = st.cy - H / 2 * st.s, a = alpha or 1 }
end

-- домашній екран проступає з-під застосунку: p = 0 ще схований, p = 1 уже на місці
local function HomeUnder(W, H, p)
	local home = ZPH.HomePanel
	if not IsValid(home) then return end
	local hs = 1.1 - 0.1 * p
	home.ZPH_XF = { s = hs, x = W / 2 * (1 - hs), y = H / 2 * (1 - hs), a = 0.4 + 0.6 * p }
end

local function DragCard()
	if IsValid(ZPH.GuideCard) then return ZPH.GuideCard end
	return ZPH.App
end

function ZPH.HomeDragStart()
	FinishAnim()
	ZPH.HomeDrag = { dx = 0, up = 0 }
	if DragCard() == ZPH.App and IsValid(ZPH.HomePanel) then ZPH.HomePanel:SetVisible(true) end
end

function ZPH.HomeDragMove(dx, up)
	local drag = ZPH.HomeDrag
	if drag then drag.dx, drag.up = dx, up end
end

function ZPH.HomeDragEnd(commit)
	local drag = ZPH.HomeDrag
	ZPH.HomeDrag = nil
	local scr = ZPH.Screen
	local card = DragCard()
	if not drag or not IsValid(scr) or not IsValid(card) then return end
	local W, H = scr:GetSize()
	local st = DragState(W, H, drag.dx, drag.up)
	if card == ZPH.GuideCard then
		Anim = { kind = commit and "dragclose" or "dragback", root = card, from = st, t0 = RealTime(), dur = 0.3, guide = true,
			kill = commit and { card } or {}, done = commit and ZPH.GuideCardDone or nil,
			size = S(70), x = W / 2 - S(35), y = H * 0.3 }
	elseif commit then
		ZPH.Home(st)
	else
		Anim = { kind = "dragback", root = card, master = ZPH.Master, from = st, t0 = RealTime(), dur = 0.24, kill = {} }
	end
	ZPH.UpdateAppAnim()
end

-- Кадр анімації: викликається перед малюванням екрана
function ZPH.UpdateAppAnim()
	local drag = ZPH.HomeDrag
	if drag then
		local scr = ZPH.Screen
		local card = DragCard()
		if not IsValid(scr) or not IsValid(card) then
			ZPH.HomeDrag = nil
			return
		end
		local W, H = scr:GetSize()
		local st = DragState(W, H, drag.dx, drag.up)
		card.ZPH_XF = CardXF(st, W, H)
		if card == ZPH.App then
			if IsValid(ZPH.Master) then ZPH.Master.ZPH_XF = card.ZPH_XF end
			HomeUnder(W, H, st.p)
		end
		return
	end
	if not Anim then return end
	local a = Anim
	local scr = ZPH.Screen
	if not IsValid(scr) then Anim = nil return end
	local t = math.Clamp((RealTime() - a.t0) / a.dur, 0, 1)
	if t >= 1 then FinishAnim() return end
	local W, H = scr:GetSize()
	local e = 1 - (1 - t) ^ 4 -- швидкий старт і м'яка зупинка, як на iOS

	if a.kind == "open" or a.kind == "close" then
		local k = a.kind == "open" and e or 1 - (1 - (1 - (1 - t) ^ 3))
		if a.kind == "close" then k = (1 - t) ^ 3 end
		-- k = 0: застосунок розміром з іконку, k = 1: на весь екран
		local s0 = a.size / H
		local s = s0 + (1 - s0) * k
		local cx = (a.x + a.size / 2) * (1 - k) + (W / 2) * k
		local cy = (a.y + a.size / 2) * (1 - k) + (H / 2) * k
		if IsValid(a.root) then
			local alpha = a.kind == "open" and math.min(1, t * 3.5) or math.min(1, k * 3)
			a.root.ZPH_XF = { s = s, x = cx - W / 2 * s, y = cy - H / 2 * s, a = alpha }
		end
		local home = ZPH.HomePanel
		if IsValid(home) then
			-- домашній екран трохи наближається й темнішає за застосунком
			local hs = 1 + 0.1 * k
			home.ZPH_XF = { s = hs, x = W / 2 * (1 - hs), y = H / 2 * (1 - hs), a = 1 - 0.6 * k }
		end
	elseif a.kind == "push" then
		if IsValid(a.root) then a.root.ZPH_XF = { s = 1, x = W * (1 - e), y = 0, a = 1 } end
		if IsValid(a.under) then a.under.ZPH_XF = { s = 1, x = -W * 0.3 * e, y = 0, a = 1 } end
	elseif a.kind == "pop" then
		if IsValid(a.root) then a.root.ZPH_XF = { s = 1, x = -W * 0.3 * (1 - e), y = 0, a = 1 } end
		if IsValid(a.under) then a.under.ZPH_XF = { s = 1, x = W * e, y = 0, a = 1 } end
	elseif a.kind == "fade" then
		if IsValid(a.root) then a.root.ZPH_XF = { s = 1, x = 0, y = 0, a = e } end
	elseif a.kind == "dragclose" or a.kind == "dragback" then
		-- палець відпустили: картка летить в іконку або повертається на весь екран із того місця, де була
		local closing = a.kind == "dragclose"
		local k = 1 - (1 - t) ^ 3
		local st = {
			s = Lerp(k, a.from.s, closing and a.size / H or 1),
			cx = Lerp(k, a.from.cx, closing and a.x + a.size / 2 or W / 2),
			cy = Lerp(k, a.from.cy, closing and a.y + a.size / 2 or H / 2),
		}
		local xf = CardXF(st, W, H, closing and math.min(1, (1 - t) * 3) or 1)
		if IsValid(a.root) then a.root.ZPH_XF = xf end
		if IsValid(a.master) then a.master.ZPH_XF = xf end
		if not a.guide then HomeUnder(W, H, Lerp(k, a.from.p, closing and 1 or 0)) end
	end
end

-- Камера й Акції темні й на справжньому iPhone, а ігри мають власне темне оформлення
-- (Inventory, Market, Forbes і Duel з 7.20 малюються кольорами теми)
local ALWAYS_DARK = {
	clock = true, calculator = true, weather = true,
	camera = true, stocks = true, kombat = true, upgrader = true, mog = true,
}

local function AppTheme(id)
	local def = ZPH.Apps[id]
	return def.theme or (ALWAYS_DARK[id] and "dark") or nil
end

-- Широкий екран: Settings лишається зліва, а розділи відкриваються справа
local function TopParent(id)
	local n = 0
	while ZPH.Apps[id] and ZPH.Apps[id].parent and n < 5 do
		id = ZPH.Apps[id].parent
		n = n + 1
	end
	return id
end

function UI.IsWide()
	local scr = ZPH.Screen
	return IsValid(scr) and scr:GetWide() / scr:GetTall() > 1.1
end

local function PaneWidth(scr) return math.floor(scr:GetWide() * 0.36) end

local function BuildRoot(scr, id)
	local def = ZPH.Apps[id]
	local root = vgui.Create("DPanel", scr)
	if ZPH.Master and IsValid(ZPH.Master) and id ~= "settings" then
		local pane = PaneWidth(scr)
		root:SetSize(scr:GetWide() - pane, scr:GetTall())
		root:SetPos(pane, 0)
		root.InPane = true
	else
		root:SetSize(scr:GetWide(), scr:GetTall())
		root:SetPos(0, 0)
	end
	root:SetAlpha(255)
	root:DockPadding(0, S(52), 0, S(30))
	root.ZPH_Theme = AppTheme(id)
	root.Paint = function(s, w, h)
		surface.SetDrawColor(C.bg)
		surface.DrawRect(0, 0, w, h)
	end
	root.AppId = id
	return root
end

function ZPH.OpenApp(id)
	local def = ZPH.Apps[id]
	local scr = ZPH.Screen
	if not def or not IsValid(scr) then return end
	if def.level and ZPH.Level(LocalPlayer()) < def.level then return end
	if TurnedOff(id) then
		ZPH.Notify("App disabled", "This app is turned off on the server", "err")
		return
	end
	FinishAnim()

	-- Settings на широкому екрані: лівий стовпець лишається, поки відкрито будь-який його розділ
	local wantMaster = UI.IsWide() and TopParent(id) == "settings"
	if wantMaster and not IsValid(ZPH.Master) then
		local master = vgui.Create("DPanel", scr)
		master:SetSize(PaneWidth(scr), scr:GetTall())
		master:DockPadding(0, S(52), 0, S(30))
		master.AppId = "settings"
		master.ZPH_Label = "SettingsMaster"
		master.Paint = function(s, w, h)
			surface.SetDrawColor(C.bg)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(C.line)
			surface.DrawRect(w - 1, 0, 1, h)
		end
		pcall(ZPH.Apps.settings.build, master)
		ZPH.Master = master
		if id == "settings" then id = "settings_display" def = ZPH.Apps[id] end
	elseif wantMaster and id == "settings" then
		return
	elseif not wantMaster and IsValid(ZPH.Master) then
		ZPH.Master:Remove()
		ZPH.Master = nil
	end

	local old = IsValid(ZPH.App) and ZPH.App or nil
	local oldDef = old and ZPH.Apps[old.AppId]
	local kind = "open"
	if old then
		if def.parent == old.AppId then
			kind = "push"
		elseif oldDef and oldDef.parent == id then
			kind = "pop"
		else
			kind = "fade"
		end
		if old.OnClose then old:OnClose() end
	end

	local root = BuildRoot(scr, id)
	ZPH.App = root
	-- відкрито прямо з робочого столу: кнопка "назад" веде туди ж
	root.FromHome = old == nil
	-- на час збирання діє тема застосунку: він міг прочитати кольори одразу
	local baseTheme = UI.ThemeNow
	UI.ApplyTheme(AppTheme(id) or UI.ThemeName())
	local ok, err = pcall(def.build, root)
	UI.ApplyTheme(baseTheme)
	if not ok then
		ErrorNoHalt("[ZPH] Could not open app " .. tostring(id) .. ": " .. tostring(err) .. "\n")
		if IsValid(root) then root:Remove() end
		if IsValid(old) then old:Remove() end
		ZPH.App = nil
		if IsValid(ZPH.HomePanel) then ZPH.HomePanel:SetVisible(true) end
		ZPH.Notify("Could not open app", tostring(id), "err")
		return
	end

	local a = { kind = kind, root = root, t0 = RealTime(), dur = ANIM_OPEN, kill = {} }
	if kind == "open" then
		local x, y, size = IconRect(id)
		if x then
			a.x, a.y, a.size = x, y, size
		else
			-- відкрито не з іконки (наприклад, з віджета)
			a.size = S(70)
			a.x, a.y = (scr:GetWide() - a.size) / 2, scr:GetTall() / 2
		end
		if IsValid(ZPH.HomePanel) then ZPH.HomePanel:SetVisible(true) end
	else
		a.under = old
		a.dur = ANIM_PUSH
		a.kill[1] = old
		if old then
			old.ZPH_Closing = true
			-- старий розділ при поверненні їде над новим
			if kind == "pop" then old:MoveToFront() end
		end
		if kind == "fade" then a.dur = 0.18 end
	end
	Anim = a
	ZPH.UpdateAppAnim()
end

-- Назад із застосунку: розділ налаштувань повертається в Settings, решта на домашній екран
function ZPH.AppBack()
	if not IsValid(ZPH.App) then return end
	-- застосунок може мати власні вкладені екрани: спершу повертаємось по них
	if ZPH.App.OnBack and ZPH.App:OnBack() then return end
	local def = ZPH.Apps[ZPH.App.AppId]
	-- у двох стовпцях "назад" із розділу першого рівня веде додому: зліва вже видно Settings
	if IsValid(ZPH.Master) and def and def.parent == "settings" then
		ZPH.Home()
	elseif def and def.parent and not ZPH.App.FromHome then
		ZPH.OpenApp(def.parent)
	else
		ZPH.Home()
	end
end

-- Свайп: на домашньому екрані гортає сторінки, у застосунку вправо = назад
function ZPH.Swipe(dir)
	if not IsValid(ZPH.Screen) then return end
	if (ZPH.CCIsOpen and ZPH.CCIsOpen()) or (ZPH.LockIsOn and ZPH.LockIsOn()) or (ZPH.LockBlocksInput and ZPH.LockBlocksInput()) then return end
	if IsValid(ZPH.GuidePanel) then
		if ZPH.GuideSwipe then ZPH.GuideSwipe(dir) end
		return
	end
	if IsValid(ZPH.App) then
		if ZPH.App.OnSwipe and ZPH.App:OnSwipe(dir) then return end
		if dir == "right" then
			UI.Click()
			ZPH.AppBack()
		end
		return
	end
	if IsValid(ZPH.Screen.SearchOverlay) then return end
	local home = ZPH.HomePanel
	if IsValid(home) and IsValid(home.FolderOverlay) then return end
	local count = IsValid(home) and home.PageCount or 1
	local page = math.Clamp((ZPH.HomePage or 1) + (dir == "left" and 1 or -1), 1, count)
	if page ~= ZPH.HomePage then
		ZPH.HomePage = page
		UI.Click()
	end
end

-- fromDrag: стан картки після свайпу, анімація продовжується з нього
function ZPH.Home(fromDrag)
	FinishAnim()
	local root = ZPH.App
	ZPH.App = nil
	if IsValid(ZPH.HomePanel) then ZPH.HomePanel:SetVisible(true) end
	if IsValid(root) then
		if root.OnClose then root:OnClose() end
		local def = ZPH.Apps[root.AppId]
		local master = ZPH.Master
		ZPH.Master = nil
		if IsValid(master) and not fromDrag then master:Remove() end
		-- розділ налаштувань закривається в іконку Settings
		local top = root.AppId
		if not root.FromHome then
			local n = 0
			while ZPH.Apps[top] and ZPH.Apps[top].parent and n < 5 do
				top = ZPH.Apps[top].parent
				n = n + 1
			end
		end
		local x, y, size = IconRect(top)
		root.ZPH_Closing = true
		local scr = ZPH.Screen
		Anim = { kind = fromDrag and "dragclose" or "close", root = root, from = fromDrag, t0 = RealTime(), dur = ANIM_CLOSE, kill = { root } }
		if IsValid(master) and fromDrag then
			master.ZPH_Closing = true
			Anim.master = master
			Anim.kill[2] = master
		end
		if x then
			Anim.x, Anim.y, Anim.size = x, y, size
		else
			Anim.size = S(70)
			Anim.x, Anim.y = (scr:GetWide() - Anim.size) / 2, scr:GetTall() / 2
		end
		ZPH.UpdateAppAnim()
	end
	ZPH.Send("quests_get")
end

-- ===== Phone: 3D-модель у руці, екран = текстура на самій моделі =====
-- Схема: UI (звичайні vgui-панелі) малюється в RenderTarget, а той RT лежить на матеріалі екрана
-- моделі iPhone. Phone "прибитий" до камери і дивиться прямо на гравця, тому проекція екрана
-- на монітор - просто прямокутник. Невидима панель стоїть рівно на ньому, тож курсор/кліки/скрол
-- працюють як у звичайному vgui. Рука (viewmodel) підганяється так, щоб тримати телефон.

print("[ZPH] cl_phone v7 (3D model screen) loaded")
-- Який телефон у гравця: приходить із сервера (sv_phones), бачать усі.
-- SCR - екран на моделі: розмір і центр; під час складання Duo плавно переходить між двома екранами.
local SCR = table.Copy(ZPH.Phones.pro13.screen)
local function LP() return LocalPlayer() end

function ZPH.MyPhoneId()
	local ply = LP()
	local id = IsValid(ply) and ply:GetNW2String("zph_phone", "pro13") or "pro13"
	return ZPH.Phones[id] and id or "pro13"
end
function ZPH.MyPhone() return ZPH.Phones[ZPH.MyPhoneId()] end
function ZPH.MyPhoneSkin()
	local ply = LP()
	return IsValid(ply) and ply:GetNW2Int("zph_phone_skin", 0) or 0
end

-- Складання Duo: FoldK 0 - закритий, 1 - відкритий
ZPH.FoldK = ZPH.FoldK or 0
ZPH.FoldOpen = ZPH.FoldOpen or false

local function LerpScreen(a, b, k)
	SCR.w, SCR.h = Lerp(k, a.w, b.w), Lerp(k, a.h, b.h)
	SCR.x, SCR.y, SCR.z = Lerp(k, a.x, b.x), Lerp(k, a.y, b.y), Lerp(k, a.z, b.z)
	SCR.slot, SCR.mat = (k >= 0.5 and b or a).slot, (k >= 0.5 and b or a).mat
end

local function SyncScreen()
	local def = ZPH.MyPhone()
	if def.fold then
		LerpScreen(def.closed, def.open, ZPH.FoldK)
	else
		LerpScreen(def.screen, def.screen, 1)
	end
end
ZPH.SyncPhoneScreen = SyncScreen

local cv_dbg = CreateClientConVar("zph_debug", "0", true, false, "1 = show screen bounds, fingertip, and target")

-- геометрія: де на моніторі екран телефона і яка відстань до нього
local function Geo()
	SyncScreen()
	local sw, sh = ScrW(), ScrH()
	local f = (sh * 0.5) / (0.75 * math.tan(math.rad(ZPH.TV("projfov")) * 0.5))
	local Hpx = sh * math.Clamp(ZPH.TV("p_h"), 0.3, 0.95)
	local k = 1
	local d = SCR.h * k * f / Hpx
	local Wpx = SCR.w * k * f / d
	local cx, cy = sw * ZPH.TV("p_cx"), sh * ZPH.TV("p_cy")
	return { f = f, k = k, d = d, Wpx = Wpx, Hpx = Hpx, cx = cx, cy = cy }
end

local function ScreenRect()
	local g = Geo()
	local w, h = math.Round(g.Wpx), math.Round(g.Hpx)
	return math.Round(g.cx - w / 2), math.Round(g.cy - h / 2), w, h
end

-- проекція точки у viewmodel-камері на монітор
local function Proj(p)
	local c = ZPH.Cam
	if not c then return ScrW() / 2, ScrH() / 2 end
	local rel = p - c.pos
	local z = math.max(rel:Dot(c.ang:Forward()), 0.1)
	return ScrW() / 2 + rel:Dot(c.ang:Right()) / z * c.f, ScrH() / 2 - rel:Dot(c.ang:Up()) / z * c.f
end

-- матриця з колонок-базису
local function Cols(a, b, c, p)
	local m = Matrix()
	m:SetField(1, 1, a.x) m:SetField(2, 1, a.y) m:SetField(3, 1, a.z)
	m:SetField(1, 2, b.x) m:SetField(2, 2, b.y) m:SetField(3, 2, b.z)
	m:SetField(1, 3, c.x) m:SetField(2, 3, c.y) m:SetField(3, 3, c.z)
	m:SetField(1, 4, p.x) m:SetField(2, 4, p.y) m:SetField(3, 4, p.z)
	m:SetField(4, 4, 1)
	return m
end

-- ===== Підйом телефона =====
function ZPH.RaiseK()
	local t = math.Clamp((RealTime() - (ZPH.RaiseT0 or 0)) / 0.35, 0, 1)
	return 1 - (1 - t) ^ 3
end

function ZPH.ResetVM()
	ZPH.HandW, ZPH.VMPrev, ZPH.HRel = nil, nil, nil
	ZPH.RaiseT0 = RealTime()
end

-- Нахил телефона посеред складання, градуси і зсув униз: нерухома половина трохи дивиться на ту, що рухається
local FOLD_TILT_YAW, FOLD_TILT_PITCH, FOLD_TILT_ROLL = -14, 3, -2.5
local FOLD_DROP = 0.35
-- нахил на початку підйому, градуси: верх від обличчя і трохи вбік
local RAISE_TILT, RAISE_ROLL = -24, 10

-- ===== Позиція телефона і руки (викликається з SWEP:GetViewModelPosition) =====
function ZPH.VMUpdate(pos, ang)
	local g = Geo()
	local F, R, U = ang:Forward(), ang:Right(), ang:Up()
	local rk = ZPH.RaiseK()
	local drop = (1 - rk) * 9
	-- телефон вібрує в руці (cl_haptics.lua)
	local buzz = ZPH.BuzzOffset and ZPH.BuzzOffset() or 0
	-- телефон живий у руці: ледь "дихає" і погойдується на ходу (zph_phone_motion)
	local mx, my = 0, 0
	if ZPH.MotionOn and ZPH.MotionOn() then
		local t = RealTime()
		local ply = LocalPlayer()
		local spd = IsValid(ply) and ply:OnGround() and math.Clamp(ply:GetVelocity():Length2D() / 220, 0, 1.3) or 0
		ZPH.WalkK = Lerp(math.min(1, FrameTime() * 5), ZPH.WalkK or 0, spd)
		local wk = ZPH.WalkK
		mx = math.sin(t * 4.4) * 0.10 * wk + math.sin(t * 0.83) * 0.022
		my = -math.abs(math.sin(t * 4.4)) * 0.15 * wk + math.sin(t * 1.17) * 0.028
	end
	local Q = pos + F * g.d
		+ R * (buzz * 0.11 + mx) + U * (buzz * 0.05 + my)
		+ R * ((g.cx - ScrW() / 2) * g.d / g.f)
		- U * ((g.cy - ScrH() / 2) * g.d / g.f)
		- U * drop

	-- поки Duo складається, рука трохи повертає й опускає телефон, як людина
	local base = ang
	-- телефон піднімається знизу трохи нахиленим і на льоту вирівнюється до обличчя (разом із рукою)
	if rk < 1 then
		local k = (1 - rk) * (1 - rk)
		base = Angle(ang.p, ang.y, ang.r)
		base:RotateAroundAxis(base:Right(), RAISE_TILT * k)
		base:RotateAroundAxis(base:Forward(), RAISE_ROLL * k)
	end
	local swing = ZPH.FoldSwing or 0
	if swing > 0 then
		base = Angle(base.p, base.y, base.r)
		base:RotateAroundAxis(base:Up(), FOLD_TILT_YAW * swing)
		base:RotateAroundAxis(base:Right(), FOLD_TILT_PITCH * swing)
		base:RotateAroundAxis(base:Forward(), FOLD_TILT_ROLL * swing)
		Q = Q - U * FOLD_DROP * swing
	end

	-- екран моделі (+Y) дивиться на камеру, верх моделі (+Z) = верх камери
	-- після повороту кістки екран моделі дивиться в -X моделі, тому кути моделі = кутам камери
	local pang = Angle(base.p, base.y, base.r)
	pang:RotateAroundAxis(pang:Up(), ZPH.TV("m_yaw"))
	pang:RotateAroundAxis(pang:Right(), ZPH.TV("m_pitch"))
	pang:RotateAroundAxis(pang:Forward(), ZPH.TV("m_roll"))
	ZPH.PhonePos = Q - (pang:Forward() * SCR.x - pang:Right() * SCR.y + pang:Up() * SCR.z) * g.k
		+ R * ZPH.TV("m_x") + U * ZPH.TV("m_y") + F * ZPH.TV("m_z")
	ZPH.PhoneAng = pang
	ZPH.PhoneScale = g.k
	ZPH.Cam = { pos = Vector(pos.x, pos.y, pos.z), ang = Angle(ang.p, ang.y, ang.r), f = g.f }

	local rpos, rang = pos, ang
	local grip, HRel = ZPH.Grip, ZPH.HRel
	if grip and HRel then
		-- цільова анатомія правої руки: пальці вліво-вгору, долоня до камери, великий палець угору
		local hF, hR, hU = base:Forward(), base:Right(), base:Up()
		local ga = math.atan2(0.5, -0.85) + math.rad(ZPH.TV("g_rot"))
		local fd = (hR * math.cos(ga) + hU * math.sin(ga)):GetNormalized()
		local nd = -hF
		local td = fd:Cross(nd):GetNormalized()
		local T = Cols(fd, nd, td, vector_origin) * grip.MLi
		-- долоня біля правого краю: у ширшого телефона цей край далі від центра екрана
		local palmC = Q + hR * (ZPH.TV("g_r") + (SCR.w - 3.474) / 2) + hU * ZPH.TV("g_u") + hF * ZPH.TV("g_f")
		T:SetTranslation(palmC - fd * ZPH.TV("g_palm"))
		-- HRel - стале зміщення кисті від початку viewmodel (міряється, коли гравець стоїть):
		-- положення руки не залежить від попереднього кадру, тому не тремтить при ході
		local HRi = HRel:GetInverse()
		if HRi then
			local V = T * HRi
			local vp = V:GetTranslation()
			if vp:DistToSqr(pos) < 90000 then rpos, rang = vp, V:GetAngles() end
		end
	end

	local V = Matrix()
	V:SetTranslation(rpos)
	V:SetAngles(rang)
	ZPH.VMPrev = V
	return rpos, rang
end

-- ===== Малювання моделі телефона =====
local cm

function ZPH.RemoveCM()
	if IsValid(cm) then cm:Remove() end
	cm = nil
end

-- Слот матеріалу екрана: у 13 Pro заданий числом, у нових моделей шукаємо за назвою
local function ScreenSlot(model, screen)
	if screen.slot then return screen.slot end
	model.ZPHSlots = model.ZPHSlots or {}
	local slot = model.ZPHSlots[screen.mat]
	if slot then return slot end
	for i, name in ipairs(model:GetMaterials()) do
		if string.find(name, "/" .. screen.mat .. "$") then
			slot = i - 1
			model.ZPHSlots[screen.mat] = slot
			return slot
		end
	end
	return 0
end
ZPH.ScreenSlot = ScreenSlot

-- Вмикає екран на будь-якій копії моделі: у вигляді від першої особи або в руці рагдола
-- Шпалера на екрані, що відкривається під час складання (RT цього розміру ще не існує).
-- Матеріал обрізає шпалеру під пропорції екрана і перевертає її так само, як RT.
local function FoldWallMat(screen)
	local i = ZPH.Wallpaper or 1
	local dark = UI.ThemeName() == "dark"
	local name = "zph_foldwall_" .. i .. "_" .. (dark and 1 or 0) .. "_" .. screen.mat
	local m = CreateMaterial(name, "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$model"] = 1, ["$nocull"] = 1 })
	m:SetTexture("$basetexture", UI.WallMat(i, dark):GetTexture("$basetexture"))
	local span = math.min(1, (660 / 1434) / (screen.w / screen.h))
	local tm = Matrix()
	tm:SetField(2, 2, -span)
	tm:SetField(2, 4, 0.5 + span / 2)
	m:SetMatrix("$basetexturetransform", tm)
	return name
end

function ZPH.ApplyPhoneScreen(model)
	local def = ZPH.MyPhone()
	local on = IsValid(ZPH.Phone) and ZPH.ScrMatName ~= nil and ZPH.RTReady == true
	local skin = ZPH.MyPhoneSkin()
	-- під час складання обидва екрани світяться: старий тримає останній кадр, а новий уже живий, як на справжньому телефоні.
	-- Шпалера лише на ті кілька кадрів, поки новий екран ще не намалювався.
	local fa = ZPH.FoldAnim
	if fa and fa.on and def.fold and fa.mat then
		local from = fa.to == 1 and def.closed or def.open
		local to = fa.to == 1 and def.open or def.closed
		local key = "fold:" .. fa.to .. ":" .. fa.mat .. ":" .. tostring(on and ZPH.ScrMatName)
		if key ~= model.ZPHScreenKey then
			model.ZPHScreenKey = key
			model:SetSubMaterial()
			model:SetSkin(skin)
			model:SetSubMaterial(ScreenSlot(model, from), "!" .. fa.mat)
			model:SetSubMaterial(ScreenSlot(model, to), "!" .. (on and ZPH.ScrMatName or FoldWallMat(to)))
		end
		return
	end
	local screen = ZPH.PhoneScreen(def, ZPH.FoldOpen)
	local slot = ScreenSlot(model, screen)
	local key = (on and "1" or "0") .. ":" .. slot .. ":" .. skin .. ":" .. tostring(ZPH.ScrMatName)
	if key == model.ZPHScreenKey then return end
	model.ZPHScreenKey = key
	model:SetSubMaterial()
	if on then
		if def.offSkin then model:SetSkin(0) else model:SetSkin(skin) end
		model:SetSubMaterial(slot, "!" .. ZPH.ScrMatName)
	else
		model:SetSkin(def.offSkin or skin) -- екран вимкнено
	end
end

-- Duo у руці: кадр анімації шарніра. Сама анімація йде від відкритого (0) до закритого (1).
function ZPH.PosePhone(model, def, k)
	if not def.fold then return end
	local seq = model:LookupSequence("fold")
	if seq and seq >= 0 and model:GetSequence() ~= seq then model:ResetSequence(seq) end
	model:SetPlaybackRate(0)
	model:SetCycle(1 - k)
end

function ZPH.DrawPhone()
	if not ZPH.PhonePos then return end
	local def = ZPH.MyPhone()
	if IsValid(cm) and cm:GetModel() ~= def.mdl then ZPH.RemoveCM() end
	if not IsValid(cm) then
		cm = ClientsideModel(def.mdl, RENDERGROUP_OPAQUE)
		if not IsValid(cm) then return end
		cm:SetNoDraw(true)
	end
	ZPH.ApplyPhoneScreen(cm)
	cm:SetPos(ZPH.PhonePos)
	cm:SetAngles(ZPH.PhoneAng)
	cm:SetModelScale(ZPH.PhoneScale or 1, 0)
	ZPH.PosePhone(cm, def, ZPH.FoldK)
	cm:SetupBones()
	cm:DrawModel()
	-- центр екрана на самій моделі: зображення лежить саме там
	local a = ZPH.PhoneAng
	local F, R, U = a:Forward(), a:Right(), a:Up()
	local Q = ZPH.PhonePos + F * SCR.x - R * SCR.y + U * SCR.z
	-- брелок на куті телефона (cl_charms.lua)
	if ZPH.DrawCharmVM then ZPH.DrawCharmVM(Q, F, R, U, SCR.w, SCR.h) end
	if ZPH.DrawFinger then ZPH.DrawFinger(Q, F, R, U, SCR.w, SCR.h, cm) end
end

-- ===== Складання Duo =====
local cv_foldkey = CreateClientConVar("zph_fold_key", tostring(KEY_G), true, false, "key that opens and closes the iPhone Duo (KEY_* number, default G)")
function ZPH.FoldKey()
	local k = cv_foldkey:GetInt()
	if k <= KEY_NONE or k >= BUTTON_CODE_COUNT then return KEY_G end
	return k
end

local foldAnim

function ZPH.ToggleFold()
	local def = ZPH.MyPhone()
	if not def.fold or foldAnim then return end
	local want = not ZPH.FoldOpen
	local on = IsValid(ZPH.Phone)
	local app = IsValid(ZPH.App) and ZPH.App.AppId or nil
	local forced = ZPH.Forced
	local cursor = ZPH.CursorOn
	local oldMat = ZPH.ScrMatName
	if on then ZPH.Close() end
	ZPH.FoldOpen = want
	foldAnim = { t0 = RealTime(), t = 0, from = ZPH.FoldK, to = want and 1 or 0, on = on, mat = oldMat }
	ZPH.FoldAnim = foldAnim
	ZPH.Send("phones_fold", { open = want })
	if not on then return end
	-- Новий екран будується одразу в кінцевому розмірі: застосунок живий, поки половинки ще рухаються
	local k = ZPH.FoldK
	ZPH.FoldK = foldAnim.to
	ZPH.Forced = forced
	ZPH.Open()
	ZPH.FoldK = k
	SyncScreen()
	ZPH.CursorOn = cursor
	if not app then return end
	-- ядро відкидає запити частіше ніж раз на 0.03 с: застосунок просить свої дані вже після запитів відкриття
	timer.Simple(0.15, function()
		if IsValid(ZPH.Phone) and not IsValid(ZPH.App) and ZPH.OpenApp then
			ZPH.OpenApp(app)
			if ZPH.FinishAppAnim then ZPH.FinishAppAnim() end
		end
	end)
end
concommand.Add("zph_fold", function() ZPH.ToggleFold() end)

local lastFoldDown = false
hook.Add("Think", "ZPH_FoldThink", function()
	if foldAnim then
		local t = math.Clamp((RealTime() - foldAnim.t0) / ZPH.FoldTime, 0, 1)
		foldAnim.t = t
		ZPH.FoldK = Lerp(ZPH.FoldEase(t, foldAnim.to == 1), foldAnim.from, foldAnim.to)
		ZPH.FoldSwing = math.sin(math.pi * t)
		if t >= 1 then
			local a = foldAnim
			foldAnim = nil
			ZPH.FoldAnim = nil
			ZPH.FoldSwing = nil
			ZPH.FoldK = a.to
			SyncScreen()
		end
	end
	-- клавіша: лише коли телефон у руці й гравець нічого не друкує
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local wep = ply:GetActiveWeapon()
	local focus = vgui.GetKeyboardFocus()
	local typing = IsValid(focus) and focus.ClassName == "DTextEntry"
	local down = IsValid(wep) and wep:GetClass() == "zph_phone" and not typing and not gui.IsConsoleVisible() and not gui.IsGameUIVisible()
		and not ZPH.CapturingKey and input.IsKeyDown(ZPH.FoldKey()) or false
	if down and not lastFoldDown then ZPH.ToggleFold() end
	lastFoldDown = down
	-- телефон міг змінитись (купівля, видача): модель підхопить DrawPhone, а панель будуємо під новий екран
	local id = ZPH.MyPhoneId()
	if id ~= ZPH.LastPhoneId then
		local changed = ZPH.LastPhoneId ~= nil
		ZPH.LastPhoneId = id
		if not ZPH.Phones[id].fold then
			ZPH.FoldOpen, ZPH.FoldK = false, 0
		end
		SyncScreen()
		if changed and IsValid(ZPH.Phone) then
			local app = IsValid(ZPH.App) and ZPH.App.AppId or nil
			local forced = ZPH.Forced
			ZPH.Close()
			ZPH.Forced = forced
			ZPH.Open()
			if app and ZPH.OpenApp then
				ZPH.OpenApp(app)
				if ZPH.FinishAppAnim then ZPH.FinishAppAnim() end
			end
		end
	end
end)

-- ===== Екран: UI -> RenderTarget =====
local lastRTErr
local CLR = { 6, 11, 26 }
local cv_mode = CreateClientConVar("zph_paintmode", "walk", true, false, "auto / manual / walk - screen UI paint mode")
local PROBE_FRAMES = 4

-- Запасний спосіб: власний обхід дерева панелей (якщо Panel:PaintManual нічого не малює)
local ALIGN = {
	[7] = { TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP }, [8] = { TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP }, [9] = { TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP },
	[4] = { TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER }, [5] = { TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER }, [6] = { TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER },
	[1] = { TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM }, [2] = { TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM }, [3] = { TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM },
}

local function SafeCall(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok and err ~= lastRTErr then
		lastRTErr = err
			print("[ZPH] Screen rendering error: " .. tostring(err))
	end
end

-- Поточне перетворення: логічні координати екрана (панелі) -> пікселі RenderTarget
local XF = { s = 1, x = 0, y = 0 }

local function PushM(ax, ay)
	local px, py = XF.x + ax * XF.s, XF.y + ay * XF.s
	local m = Matrix()
	m:Translate(Vector(px, py, 0))
	if XF.s ~= 1 then m:Scale(Vector(XF.s, XF.s, 1)) end
	cam.PushModelMatrix(m)
	UI.PaintMatrix = m
	UI.PaintX, UI.PaintY, UI.PaintS = px, py, XF.s
end

local function SetClip(c)
	local x0, y0 = XF.x + c[1] * XF.s, XF.y + c[2] * XF.s
	local x1, y1 = XF.x + c[3] * XF.s, XF.y + c[4] * XF.s
	local clip = UI.ClipBuf or {}
	UI.ClipBuf = clip
	clip[1], clip[2], clip[3], clip[4] = math.floor(x0), math.floor(y0), math.ceil(x1), math.ceil(y1)
	UI.Clip = clip
	render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true)
end

local function WalkPaint(pnl, ox, oy, clip, alpha)
	if not IsValid(pnl) or not pnl:IsVisible() then return end
	local x, y = pnl:GetPos()
	local w, h = pnl:GetSize()
	local ax, ay = ox + x, oy + y

	-- анімація застосунку і власна тема панелі діють на все її дерево
	local xf = pnl.ZPH_XF
	local savedS, savedX, savedY
	if xf then
		savedS, savedX, savedY = XF.s, XF.x, XF.y
		XF.s, XF.x, XF.y = xf.s, xf.x, xf.y
		clip = { 0, 0, 100000, 100000 }
		alpha = alpha * (xf.a or 1)
	end
	local savedTheme
	if pnl.ZPH_Theme and pnl.ZPH_Theme ~= UI.ThemeNow then
		savedTheme = UI.ThemeNow
		UI.ApplyTheme(pnl.ZPH_Theme)
	end

	local o = pnl.ZPH_Overflow or 0
	local c = { math.max(clip[1], ax - o), math.max(clip[2], ay - o), math.min(clip[3], ax + w + o), math.min(clip[4], ay + h + o) }
	local al = alpha * pnl:GetAlpha() / 255
	if c[3] > c[1] and c[4] > c[2] and al > 0 then
		surface.SetAlphaMultiplier(al)
		SetClip(c)
		PushM(ax, ay)
			if pnl.Paint then SafeCall(pnl.Paint, pnl, w, h) end
			if pnl.ClassName == "DLabel" then
				local txt = pnl:GetText() or ""
				if txt ~= "" then
					local al2 = ALIGN[pnl.ZPH_Align or 4] or ALIGN[4]
					local tx = al2[1] == TEXT_ALIGN_LEFT and 0 or (al2[1] == TEXT_ALIGN_CENTER and w / 2 or w)
					local ty = al2[2] == TEXT_ALIGN_TOP and 0 or (al2[2] == TEXT_ALIGN_CENTER and h / 2 or h)
					local col = pnl:GetTextColor() or color_white
					SafeCall(draw.SimpleText, txt, pnl:GetFont(), tx, ty, col, al2[1], al2[2])
				end
			end
		cam.PopModelMatrix()

		local kids = pnl:GetChildren()
		if #kids > 0 then
			local arr = {}
			for i, k in ipairs(kids) do arr[i] = { k = k, z = k:GetZPos(), i = i } end
			table.sort(arr, function(a1, b1) if a1.z ~= b1.z then return a1.z < b1.z end return a1.i < b1.i end)
			for _, e in ipairs(arr) do WalkPaint(e.k, ax, ay, c, al) end
		end

		if pnl.PaintOver then
			surface.SetAlphaMultiplier(al)
			SetClip(c)
			PushM(ax, ay)
				SafeCall(pnl.PaintOver, pnl, w, h)
			cam.PopModelMatrix()
		end
	end

	if savedTheme then UI.ApplyTheme(savedTheme) end
	if xf then XF.s, XF.x, XF.y = savedS, savedX, savedY end
end

local function PaintPhone(p, W, H)
	if ZPH.PaintMode == "walk" then
		WalkPaint(p, 0, 0, { 0, 0, W, H }, 1)
		render.SetScissorRect(0, 0, 0, 0, false)
		surface.SetAlphaMultiplier(1)
	else
		SafeCall(p.PaintManual, p)
	end
end

local function Probe(W, H)
	for _, f in ipairs({ { 0.5, 0.5 }, { 0.5, 0.3 }, { 0.3, 0.7 }, { 0.7, 0.8 }, { 0.5, 0.9 } }) do
		local r, g, b = render.ReadPixel(math.floor(W * f[1]), math.floor(H * f[2]))
		if r ~= CLR[1] or g ~= CLR[2] or b ~= CLR[3] then return true end
	end
	return false
end

-- Екран не залежить від світла, тому глибину зігнутого телефона малюємо тінню:
-- половина, що ще не розкрилась, темніша, а вздовж згину лежить смуга
local gradLeft, gradRight = Material("vgui/gradient-l"), Material("vgui/gradient-r")
local function DrawFoldShade(W, H)
	local a = math.Clamp(1 - ZPH.FoldK, 0, 1)
	if a <= 0 then return end
	surface.SetDrawColor(0, 0, 0, 170 * a)
	surface.DrawRect(0, 0, W / 2, H)
	surface.SetDrawColor(0, 0, 0, 55 * a)
	surface.DrawRect(W / 2, 0, W / 2, H)
	local band = S(70)
	surface.SetDrawColor(0, 0, 0, 200 * a)
	surface.SetMaterial(gradLeft)
	surface.DrawTexturedRect(W / 2, 0, band, H)
	surface.SetMaterial(gradRight)
	surface.DrawTexturedRect(W / 2 - band, 0, band, H)
end

local function RenderScreenRT()
	local p = ZPH.Phone
	if not IsValid(p) or not ZPH.RT then return end
	local x, y = p:GetPos()
	local W, H = p:GetSize()
	p:SetPos(0, 0)
	UI.ApplyTheme(UI.ThemeName())
	if ZPH.UpdateAppAnim then ZPH.UpdateAppAnim() end
	render.PushRenderTarget(ZPH.RT)
	render.Clear(CLR[1], CLR[2], CLR[3], 255, true, true)
	cam.Start2D()
	local okR, errR = pcall(function()
		local probing = (ZPH.ProbeN or 99) < PROBE_FRAMES
		if probing and ZPH.ProbeN == 0 then
			-- тест базового 2D-малювання в RenderTarget
			surface.SetDrawColor(255, 0, 255, 255)
			surface.DrawRect(0, 0, 8, 8)
			render.CapturePixels()
			local r, g, b = render.ReadPixel(3, 3)
			print(string.format("[ZPH] RT 2D test: pixel (3,3) = %d %d %d (expected 255 0 255), paint mode: %s", r, g, b, tostring(ZPH.PaintMode)))
		end

		PaintPhone(p, W, H)
		if ZPH.FoldAnim and ZPH.FoldOpen then DrawFoldShade(W, H) end
		local dim = ZPH.ScreenDim and ZPH.ScreenDim() or 0
		if dim > 0 then
			surface.SetAlphaMultiplier(1)
			surface.SetDrawColor(0, 0, 0, dim)
			surface.DrawRect(0, 0, W, H)
		end

		if probing then
			ZPH.ProbeN = ZPH.ProbeN + 1
			render.CapturePixels()
			if Probe(W, H) then ZPH.ProbeOK = true end
			if ZPH.ProbeN >= PROBE_FRAMES then
				if ZPH.ProbeOK then
					ZPH.RTReady = true
					print("[ZPH] screen: UI is rendering (OK), mode: " .. tostring(ZPH.PaintMode))
				elseif cv_mode:GetString() == "auto" and ZPH.PaintMode == "manual" then
					print("[ZPH] PaintManual rendered nothing - switching to fallback mode (walk)")
					ZPH.PaintMode = "walk"
					ZPH.ProbeN, ZPH.ProbeOK = 0, false
				else
					print("[ZPH] WARNING: the UI was not rendered in mode " .. tostring(ZPH.PaintMode) .. "; check the [ZPH] console output")
					ZPH.RTReady = true
				end
			end
		end
		if not probing then ZPH.RTReady = true end
	end)
	if not okR then
		if errR ~= lastRTErr then lastRTErr = errR print("[ZPH] Screen error: " .. tostring(errR)) end
		ZPH.RTReady = true
	end
	surface.SetAlphaMultiplier(1)
	render.SetScissorRect(0, 0, 0, 0, false)
	cam.End2D()
	render.PopRenderTarget()
	p:SetPos(x, y)
end

-- ===== Великий екран (клавіша B): той самий RenderTarget, але великим по центру монітора =====
-- Для тих, у кого рука/палець перекриває телефон. Курсор віртуальний (ZPH.Cur у координатах
-- екрана телефона), тому керування й кліки працюють без змін - міняється лише картинка.
local cv_big = CreateClientConVar("zph_bigscreen", "0", true, false, "1 = show the phone screen big in the middle of the monitor (toggle: B)")
local cv_bigsize = CreateClientConVar("zph_bigscreen_size", "86", true, false, "big screen height, % of the monitor (50-96)")

function ZPH.BigScreenOn()
	return cv_big:GetBool()
end

function ZPH.SetBigScreen(on)
	RunConsoleCommand("zph_bigscreen", on and "1" or "0")
end

local function DrawBigScreen()
	if not cv_big:GetBool() or not IsValid(ZPH.Phone) or not ZPH.ScrMat2D or not ZPH.RTReady then return end
	if ZPH.RaiseK() < 1 then return end
	local W, H = ZPH.Phone:GetSize()
	if W <= 0 or H <= 0 then return end
	local sw, sh = ScrW(), ScrH()
	local bh = math.floor(sh * math.Clamp(cv_bigsize:GetFloat(), 50, 96) / 100)
	local bw = math.floor(bh * W / H)
	local bx, by = math.floor((sw - bw) / 2), math.floor((sh - bh) / 2)
	local bez = math.max(6, math.floor(bh * 0.014))
	surface.SetDrawColor(0, 0, 0, 165)
	surface.DrawRect(0, 0, sw, sh)
	draw.RoundedBox(bez * 4, bx - bez, by - bez, bw + bez * 2, bh + bez * 2, Color(12, 12, 14, 255))
	surface.SetMaterial(ZPH.ScrMat2D)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(bx, by, bw, bh)
	local key = input.GetKeyName(ZPH.BigScreenKey and ZPH.BigScreenKey() or KEY_B) or "B"
	draw.SimpleText(string.upper(key) .. " - phone in hand", "DermaDefaultBold", sw / 2, by + bh + bez + 6, Color(255, 255, 255, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

hook.Add("HUDPaint", "ZPH_RenderScreen", function()
	-- кадр камери готуємо до малювання UI: там уже діють scissor і зсув панелей
	if ZPH.CameraUpdate then ZPH.CameraUpdate() end
	if ZPH.DualUpdate then ZPH.DualUpdate() end
	RenderScreenRT()
	DrawBigScreen()
end)

-- діагностика матеріалів моделі: zph_diag у консолі клієнта
concommand.Add("zph_diag", function()
	print("[ZPH] Phone panel:", IsValid(ZPH.Phone), " RT:", ZPH.RT and ZPH.RT:GetName() or "missing", " Mat:", ZPH.ScrMatName)
	local m = Material("!" .. tostring(ZPH.ScrMatName))
	print("[ZPH] Screen material error?:", m and m:IsError())
	if IsValid(cm) then
		for i, name in ipairs(cm:GetMaterials()) do
			print("[ZPH] slot " .. (i - 1) .. ": " .. name .. (cm:GetSubMaterial(i - 1) ~= "" and ("  -> " .. cm:GetSubMaterial(i - 1)) or ""))
		end
	else
		print("[ZPH] Phone model has not been created yet (open the phone)")
	end
end)

-- Колір рядка стану залежить від того, що під ним: на шпалерах білий, у застосунку колір тексту його теми
local function BarColor()
	if not IsValid(ZPH.App) or (ZPH.CCIsOpen and ZPH.CCIsOpen()) or IsValid(ZPH.LockPanel) or IsValid(ZPH.LockSetupPanel) then return color_white end
	local name = ZPH.App.ZPH_Theme or UI.ThemeName()
	return UI.Themes[name].text
end

local function DrawStatusBar(w, h)
	local y = S(28)
	local fg = BarColor()
	-- на екрані блокування великий годинник уже є, а час у рядку стану зайвий
	if not IsValid(ZPH.LockPanel) then
		draw.SimpleText(os.date("%H:%M"), "ZPH.head", S(60), y, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local Get = ZPH.CtlGet
	local air = Get and Get("air")
	if Get and Get("focus") and ZPH.CtlIcon then ZPH.CtlIcon("moon", S(104), y, S(15), fg) end
	-- сигнал або літак
	local x = w - S(104)
	if air then
		if ZPH.CtlIcon then ZPH.CtlIcon("airplane", x + S(8), y, S(18), fg) end
	elseif not Get or Get("cell") then
		for i = 1, 4 do
			local bh = S(3) + i * S(2.5)
			draw.RoundedBox(1, x + (i - 1) * S(5), y + S(6) - bh, S(4), bh, fg)
		end
	end
	-- wifi
	if not Get or (Get("wifi") and not ZPH.CtlConnecting()) then
		local wx = w - S(70)
		UI.Ring(wx, y + S(6), S(12), S(2.5), fg, 225, 315, 10)
		UI.Ring(wx, y + S(6), S(7), S(2.5), fg, 225, 315, 10)
		UI.Circle(wx, y + S(5), S(2), fg, 8)
	end
	-- батарея
	local bx, bw, bh = w - S(54), S(28), S(14)
	draw.RoundedBox(S(4), bx, y - bh / 2, bw, bh, Color(fg.r, fg.g, fg.b, 90))
	draw.RoundedBox(S(3), bx + S(2), y - bh / 2 + S(2), bw - S(4), bh - S(4), fg)
	draw.RoundedBox(1, bx + bw + S(1), y - S(3), S(2), S(6), Color(fg.r, fg.g, fg.b, 120))
end

-- Острівець із живими активностями (cl_island.lua). У спокої він ховається за вирізом моделі,
-- сповіщення опускається під виріз, щоб його було видно.
local function DrawIsland(w)
	if ZPH.DrawIsland then ZPH.DrawIsland(w, CurNotif()) end
end

function ZPH.Open()
	if IsValid(ZPH.Phone) then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local cmv = cv_mode:GetString()
	-- У режимі auto починаємо з чіткого малювання walk; manual лишається як ручний варіант.
	ZPH.PaintMode = (cmv == "auto") and "walk" or cmv
	ZPH.ProbeN = ZPH.PaintMode == "walk" and PROBE_FRAMES or 0
	ZPH.ProbeOK = false
	ZPH.RTReady = false
	local px, py, W, H = ScreenRect()
	ZPH.Scale = H / 928
	UI.BuildFonts()
	if ZPH.Data.profile then ZPH.Wallpaper = ZPH.Data.profile.wallpaper end

	-- RenderTarget + матеріал для екрана моделі
	local rtName = "zph_scr_" .. W .. "x" .. H
	ZPH.RT = GetRenderTarget(rtName, W, H)
	ZPH.ScrMatName = "zph_scrm_" .. W .. "x" .. H .. "_f" .. math.floor(ZPH.TV("scr_flip") + 0.5)
	local mat = CreateMaterial(ZPH.ScrMatName, "UnlitGeneric", {
		["$basetexture"] = rtName,
		["$basetexturetransform"] = "center .5 .5 scale 1 1 rotate 0 translate 0 0",
		["$model"] = 1, -- обов'язково для матеріалів, які кладуться на модель
		["$nocull"] = 1,
		["$vertexcolor"] = 0,
		["$vertexalpha"] = 0,
	})
	mat:SetTexture("$basetexture", ZPH.RT)
	-- 2D-копія для налагодження (zph_debug 1 показує, що намальовано в RT)
	ZPH.ScrMat2D = CreateMaterial("zph_scr2d_" .. W .. "x" .. H, "UnlitGeneric", { ["$basetexture"] = rtName, ["$ignorez"] = 1, ["$vertexcolor"] = 1 })
	ZPH.ScrMat2D:SetTexture("$basetexture", ZPH.RT)
	local tm = Matrix()
	if (ZPH.TV("scr_flip") >= 0.5) then
		tm:SetField(2, 2, -1)
		tm:SetField(2, 4, 1)
	end
	mat:SetMatrix("$basetexturetransform", tm)
	ZPH.ScrMat = mat

	-- невидима панель рівно на проекції екрана телефона: вона ловить курсор і кліки,
	-- а малюється лише в RenderTarget (PaintManual)
	local p = vgui.Create("EditablePanel")
	ZPH.Phone = p
	p:SetSize(W, H)
	p:SetPos(px, py)
	if ZPH.InputReset then ZPH.InputReset(W, H) end
	p:MakePopup()
	p:SetCursor("blank")
	p:SetMouseInputEnabled(false)
	p:SetKeyboardInputEnabled(false)
	gui.EnableScreenClicker(false)
	p:SetPaintedManually(true)
	p.Paint = UI.Nop
	p.OnRemove = function()
		if ZPH.CloseKeyboard then ZPH.CloseKeyboard() end
		if ZPH.FinishAppAnim then ZPH.FinishAppAnim() end
		-- видалення панелі відбувається наприкінці кадру: новий телефон міг уже відкритись, його не чіпаємо
		if ZPH.Phone == nil or ZPH.Phone == p then
			ZPH.Screen = nil ZPH.App = nil ZPH.HomePanel = nil ZPH.Master = nil
		end
	end

	local scr = vgui.Create("DPanel", p)
	ZPH.Screen = scr
	scr:SetPos(0, 0)
	scr:SetSize(W, H)
	scr.Paint = function(s, w, h)
		local wp = UI.Wallpapers[ZPH.Wallpaper or 1] or UI.Wallpapers[1]
		-- паралакс лише на робочому столі: під застосунком шпалери не видно
		if UI.WallParallax and not IsValid(ZPH.App) then
			wp(w, h, UI.WallParallax())
		else
			wp(w, h)
		end
	end
	scr.PaintOver = function(s, w, h)
		DrawStatusBar(w, h)
		DrawIsland(w)
		-- індикатор "додому"
		local bar = BarColor()
		draw.RoundedBox(S(3), w / 2 - S(72), h - S(14), S(144), S(5), Color(bar.r, bar.g, bar.b, 230))
		if ZPH.DrawCursor then ZPH.DrawCursor(w, h) end
	end
	scr.OnMousePressed = function()
		local f = vgui.GetKeyboardFocus()
		if IsValid(f) and f.ClassName == "DTextEntry" then f:KillFocus() end
	end

	ZPH.HomeIntroT0 = nil
	ZPH.HomePanel = BuildHome(scr)
	if ZPH.IslandAttach then ZPH.IslandAttach(scr) end
	-- заставка JFTPhone, як логотип при ввімкненні iPhone: лише перший раз після заходу на сервер
	if not ZPH.BootShown then
		ZPH.BootShown = true
		local boot = vgui.Create("DPanel", scr)
		boot:SetPos(0, 0)
		boot:SetSize(scr:GetWide(), scr:GetTall())
		boot:SetZPos(31000)
		boot.ZPH_Label = "Boot"
		boot.T0 = RealTime()
		local mat = Material("zph/brand/wordmark.png", "smooth")
		local DUR = 2.1
		local soft = Material("zph/fx/soft.png", "smooth")
		local TAG = { "R", "E", "M", "A", "S", "T", "E", "R" }
		boot.Paint = function(s, w, h)
			local t = RealTime() - s.T0
			-- чорне тло тане наприкінці, напис з'являється і світиться
			local bgA = math.Clamp((DUR - t) / 0.35, 0, 1)
			surface.SetDrawColor(0, 0, 0, 255 * bgA)
			surface.DrawRect(0, 0, w, h)
			local a = math.Clamp(t / 0.35, 0, 1) * bgA
			-- рожеве сяйво за написом повільно дихає
			if not soft:IsError() then
				local gs = w * (1.25 + 0.08 * math.sin(t * 2.2))
				surface.SetMaterial(soft)
				surface.SetDrawColor(255, 60, 150, 70 * a)
				surface.DrawTexturedRect((w - gs) / 2, h * 0.47 - gs / 2, gs, gs)
			end
			local ly = h * 0.47
			if not mat:IsError() then
				local k = 1 + 0.04 * math.Clamp(t / DUR, 0, 1)
				local lw = w * 0.7 * k
				local lh = lw * mat:Height() / mat:Width()
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, 255 * a)
				surface.DrawTexturedRect((w - lw) / 2, ly - lh / 2, lw, lh)
				ly = ly + lh / 2
			end
			-- "REMASTER" розрядкою: літери з'являються одна за одною
			local step = S(17)
			local x0 = w / 2 - (#TAG - 1) * step / 2
			for i, ch in ipairs(TAG) do
				local la = math.Clamp((t - 0.25 - i * 0.05) / 0.25, 0, 1) * bgA
				draw.SimpleText(ch, "ZPH.tab", x0 + (i - 1) * step, ly + S(4) + (1 - la) * S(6), Color(255, 255, 255, 200 * la), TEXT_ALIGN_CENTER)
			end
			-- смужка завантаження
			local bw, bh = w * 0.34, math.max(2, S(4))
			local bx, by = (w - bw) / 2, h * 0.78
			local p = math.Clamp(t / (DUR - 0.45), 0, 1)
			p = 1 - (1 - p) ^ 2.2
			draw.RoundedBox(bh / 2, bx, by, bw, bh, Color(255, 255, 255, 40 * a))
			draw.RoundedBox(bh / 2, bx, by, math.max(bh, bw * p), bh, Color(255, 255, 255, 235 * a))
			draw.SimpleText("v" .. tostring(ZPH.Version), "ZPH.cap", w / 2, h - S(56), Color(255, 255, 255, 90 * a), TEXT_ALIGN_CENTER)
		end
		boot.Think = function(s)
			if RealTime() - s.T0 > DUR then s:Remove() end
		end
		-- тап пропускає заставку
		boot.OnMousePressed = function(s) s.T0 = math.min(s.T0, RealTime() - DUR + 0.3) end
	end

	p.Think = function(s)
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		if not lp:Alive() then ZPH.Close() return end
		-- поки телефон піднімається - без вводу
		local sm = g_SpawnMenu
		local qopen = IsValid(sm) and sm:IsVisible()
		if ZPH.Forced then return end
		local wep = lp:GetActiveWeapon()
		if IsValid(wep) and wep:GetClass() == "zph_phone" then
			s.ZPHLostPhoneAt = nil
			return
		end
		-- Weapon selection can briefly report no active weapon while deploying/switching.
		s.ZPHLostPhoneAt = s.ZPHLostPhoneAt or RealTime()
		if RealTime() - s.ZPHLostPhoneAt >= 0.8 then ZPH.Close() end
	end

	ZPH.Send("profile_get")
	ZPH.Send("quests_get")
	timer.Simple(0.1, function() ZPH.Send("announce_get") end) -- ядро відкидає запити частіше ніж 0.03 с
	-- блокування саме запускає гайд, коли телефон розблоковано
	if ZPH.LockOnOpen then ZPH.LockOnOpen() elseif ZPH.GuideOnOpen then ZPH.GuideOnOpen() end
end

function ZPH.Close()
	if ZPH.LockOnClose then ZPH.LockOnClose() end
	ZPH.CCPanel = nil
	if IsValid(ZPH.App) and ZPH.App.OnClose then ZPH.App:OnClose() end
	if IsValid(ZPH.Phone) then ZPH.Phone:Remove() end
	ZPH.Phone = nil
	ZPH.Screen, ZPH.App, ZPH.HomePanel, ZPH.Master = nil, nil, nil, nil
	ZPH.Forced = false
end

-- діагностика: відкрити телефон без SWEP і показати помилки
concommand.Add("zph_open", function()
	ZPH.Forced = true
	local ok, err = pcall(ZPH.Open)
	print("[ZPH] zph_open:", ok and "ok" or err, "Phone panel valid:", IsValid(ZPH.Phone))
end)

hook.Add("OnPauseMenuShow", "ZPH_EscClose", function()
	if IsValid(ZPH.Phone) then
		-- Esc під час вибору клавіші лише скасовує вибір
		if ZPH.CapturingKey then return false end
		if ZPH.CCIsOpen and ZPH.CCIsOpen() then
			ZPH.CCClose()
			return false
		end
		if ZPH.LockEsc and ZPH.LockEsc() then return false end
		if IsValid(ZPH.GuidePanel) then
			ZPH.GuideFinish()
			return false
		end
		if IsValid(ZPH.App) then
			ZPH.AppBack()
		elseif not ZPH.CloseFolder() then
			ZPH.Close()
		end
		return false
	end
end)

concommand.Add("zph_toggle", function()
	if IsValid(ZPH.Phone) then ZPH.Close() else
		local w = LocalPlayer():GetActiveWeapon()
		if IsValid(w) and w:GetClass() == "zph_phone" then ZPH.Open() end
	end
end)

-- ===== Хват =====
-- Кістки рук живуть на в'юмоделі: hands лише копіює їх, тому кути ставимо на ній.
-- Кожен палець сам підбирає вигин: кінчик виходить за лівий край телефона і лишається за склом,
-- тож пальці не проходять крізь екран на жодній моделі. Великий палець лежить на правому ребрі.
local FINGER_MAX, FINGER_MIN = 34, -10
local hand = { c = { 8, 8, 8, 8 }, ty = -6, tp = 8 }
local R_FINGERS = {}
for i = 0, 4 do
	for _, part in ipairs({ "", "1", "2" }) do
		R_FINGERS[#R_FINGERS + 1] = "ValveBiped.Bip01_R_Finger" .. i .. part
	end
end

local function VMBone(vm, name, ang)
	local b = vm:LookupBone(name)
	if b then vm:ManipulateBoneAngles(b, ang) end
end

-- В'юмодель спільна для всієї зброї: коли телефон сховано, поза має зникнути
function ZPH.ResetHandPose()
	local vm = ZPH.HandPosed
	ZPH.HandPosed = nil
	if not IsValid(vm) then return end
	for _, name in ipairs(R_FINGERS) do VMBone(vm, name, angle_zero) end
end

hook.Add("PreDrawPlayerHands", "ZPH_HandPose", function(hands, vm, ply, wep)
	if not IsValid(wep) or wep:GetClass() ~= "zph_phone" or not IsValid(vm) then return end
	-- сітку в'юмоделі малювали без кольору й глибини (SWEP:PreDrawViewModel): руки мають бути видні
	if wep.ZPHRestoreVM then wep:ZPHRestoreVM() end
	ZPH.HandPosed = vm
	VMBone(vm, "ValveBiped.Bip01_R_Finger0", Angle(hand.tp, hand.ty, 0))
	for i = 1, 4 do
		local base = "ValveBiped.Bip01_R_Finger" .. i
		local c = hand.c[i]
		VMBone(vm, base, Angle(0, c * 0.45, 0))
		VMBone(vm, base .. "1", Angle(0, c * 0.55, 0))
	end
end)

hook.Add("Think", "ZPH_HandPoseReset", function()
	if not ZPH.HandPosed then return end
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "zph_phone" then ZPH.ResetHandPose() end
end)

local function BonePos(ent, name)
	local i = ent:LookupBone(name)
	if not i then return end
	local m = ent:GetBoneMatrix(i)
	if m then return m:GetTranslation(), m end
end

hook.Add("PostDrawPlayerHands", "ZPH_PostHands", function(hands, vm, ply, wep)
	if not IsValid(wep) or wep:GetClass() ~= "zph_phone" or not IsValid(hands) then return end

	local _, H = BonePos(hands, "ValveBiped.Bip01_R_Hand")
	if not H then return end
	ZPH.HandW = H
	local lp = LocalPlayer()
	if ZPH.VMPrev and (not ZPH.HRel or (lp:GetVelocity():Length2D() < 5 and lp:OnGround())) then
		local Vi = ZPH.VMPrev:GetInverse()
		if Vi then ZPH.HRel = Vi * H end
	end

	-- один раз вимірюємо "анатомію" руки в локальних координатах кістки кисті:
	-- f - від зап'ястя до пальців, t - у бік великого пальця, n - нормаль долоні (права рука: n = t x f)
	if not ZPH.Grip then
		local p1 = BonePos(hands, "ValveBiped.Bip01_R_Finger1")
		local p2 = BonePos(hands, "ValveBiped.Bip01_R_Finger2")
		local p4 = BonePos(hands, "ValveBiped.Bip01_R_Finger4")
		local Hi = H:GetInverse()
		if p1 and p2 and p4 and Hi then
			local l1, l2, l4 = Hi * p1, Hi * p2, Hi * p4
			local f = l2:GetNormalized()
			local t = l1 - l4
			t = (t - f * t:Dot(f)):GetNormalized()
			local n = t:Cross(f):GetNormalized()
			t = f:Cross(n):GetNormalized()
			local ML = Cols(f, n, t, vector_origin)
			local MLi = ML:GetInverse()
			if MLi then ZPH.Grip = { f = f, n = n, t = t, MLi = MLi } end
		end
	end

	-- Підгонка пальців: читаємо кінчики відносно екрана і потроху міняємо вигин
	local a = ZPH.PhoneAng
	if not a then return end
	local F, R, U = a:Forward(), a:Right(), a:Up()
	local Q = ZPH.PhonePos + F * SCR.x - R * SCR.y + U * SCR.z
	local halfW, halfH = SCR.w / 2, SCR.h / 2
	local rate = FrameTime() * 60
	for i = 1, 4 do
		local tp, tm = BonePos(hands, "ValveBiped.Bip01_R_Finger" .. i .. "2")
		if tp then
			local p = tp + tm:GetAngles():Forward() * 0.6 - Q
			local x, y, d = p:Dot(R), p:Dot(U), p:Dot(F)
			local inside = x > -halfW - 0.05 and x < halfW and math.abs(y) < halfH
			local c = hand.c[i]
			if inside and d < 0.14 then
				c = c + rate -- кінчик перед склом: відгинаємо за телефон
			elseif x > -halfW - 0.1 then
				c = c + rate * 0.5 -- ще не дістав краю
			elseif x < -halfW - 0.3 and not (d < 0.14 and x > -halfW - 0.4) then
				c = c - rate * 0.5 -- вийшов занадто далеко: згинаємо назад
			end
			hand.c[i] = math.Clamp(c, FINGER_MIN, FINGER_MAX)
		end
	end
	local tp, tm = BonePos(hands, "ValveBiped.Bip01_R_Finger02")
	if tp then
		local p = tp + tm:GetAngles():Forward() * 0.6 - Q
		local x, d = p:Dot(R), p:Dot(F)
		if x < halfW + 0.12 then
			hand.ty = hand.ty - rate * 0.6
		elseif x > halfW + 0.4 then
			hand.ty = hand.ty + rate * 0.6
		end
		if d < 0.12 then
			hand.tp = hand.tp + rate * 0.6
		elseif d > 0.5 then
			hand.tp = hand.tp - rate * 0.6
		end
		hand.ty = math.Clamp(hand.ty, -40, 25)
		hand.tp = math.Clamp(hand.tp, -15, 40)
	end
end)

-- налагодження: рамка екрана
hook.Add("HUDPaint", "ZPH_DebugOverlay", function()
	if not cv_dbg:GetBool() then return end
	local rx, ry, rw, rh = ScreenRect()
	surface.SetDrawColor(0, 255, 120, 255)
	surface.DrawOutlinedRect(rx, ry, rw, rh, 2)
	if ZPH.ScrMat2D and IsValid(ZPH.Phone) then
		surface.SetMaterial(ZPH.ScrMat2D)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(10, 10, rw * 0.5, rh * 0.5)
		surface.SetDrawColor(255, 255, 0, 255)
		surface.DrawOutlinedRect(10, 10, rw * 0.5, rh * 0.5, 1)
	end
	draw.SimpleText(string.format("grip:%s  fingers: %.0f %.0f %.0f %.0f  thumb: %.0f %.0f", ZPH.Grip and "ok" or "none", hand.c[1], hand.c[2], hand.c[3], hand.c[4], hand.ty, hand.tp), "DermaDefault", rx, ry - 16, color_white)
end)

