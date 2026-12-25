-- oink.industries
-- lua source: lua/zph/cl_app_binds.lua
-- Бінди: застосунок, де гравець ставить клавіші на дії своїх аддонів.
-- Кожна дія - клієнтський convar zph_bind_<id> з номером клавіші (0 = немає); спрацьовує по натисканню.
-- hold = true: дія триває, поки клавіша затиснута (run на натискання, stop на відпускання).
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

-- available: чи є зараз ця дія (аддон встановлено); run: що зробити
ZPH.BindActions = ZPH.BindActions or {}
local ACTIONS = ZPH.BindActions

-- Аддони: назва розділу і картинка (згенерована ic_zph; решта - іконки застосунків телефона)
ZPH.BindAddons = ZPH.BindAddons or {}
local ADDONS = ZPH.BindAddons
ADDONS.phone = { name = "ЖФТ Phone", asset = "zph/apps/ic_zph.png", order = 1 }

local function AddAction(def)
	for i, a in ipairs(ACTIONS) do
		if a.id == def.id then ACTIONS[i] = def return end
	end
	ACTIONS[#ACTIONS + 1] = def
end
ZPH.AddBindAction = AddAction

local function Cmd(...)
	local args = { ... }
	return function() RunConsoleCommand(unpack(args)) end
end

-- ===== ЖФТ Phone =====
local function PhoneToggle()
	local ply = LocalPlayer()
	if IsValid(ZPH.Phone) then
		-- сховати: закрити і повернути зброю, яка була до телефона
		ZPH.Close()
		local prev = ply:GetPreviousWeapon()
		if IsValid(prev) and prev:IsWeapon() and prev:GetClass() ~= "zph_phone" then input.SelectWeapon(prev) end
		return
	end
	ZPH.TakeOutPhone()
end

local always = function() return true end
AddAction({ id = "zph_phone", addon = "phone", label = "Take out / put away phone", hint = "Opens the phone, second press hides it", available = always, run = PhoneToggle })
AddAction({ id = "zph_music_stop", addon = "phone", label = "Stop music", hint = "Stops the Music app", available = always, run = Cmd("zph_music_stop") })
AddAction({ id = "zph_alarm_stop", addon = "phone", label = "Stop alarm", hint = "Silences a ringing alarm or timer", available = always, run = Cmd("zph_alarm_stop") })

local cvars = {}
local function BindCvar(a)
	if not cvars[a.id] then
		cvars[a.id] = CreateClientConVar("zph_bind_" .. a.id, "0", true, false, "phone key bind: " .. a.label .. " (KEY_* number, 0 = none)")
	end
	return cvars[a.id]
end

local function BindKey(a)
	local k = BindCvar(a):GetInt()
	if k <= KEY_NONE or k >= BUTTON_CODE_COUNT then return KEY_NONE end
	return k
end

for _, a in ipairs(ACTIONS) do BindCvar(a) end

-- ===== Натискання =====
local chatting = false
hook.Add("StartChat", "ZPH_BindsChat", function() chatting = true end)
hook.Add("FinishChat", "ZPH_BindsChat", function() chatting = false end)

local wasDown, holding = {}, {}
hook.Add("Think", "ZPH_Binds", function()
	-- у чаті, меню гри, полі вводу або поки ставиться нова клавіша бінди мовчать
	local blocked = chatting or ZPH.CapturingKey or gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus())
		or not system.HasFocus()
	for _, a in ipairs(ACTIONS) do
		local key = BindKey(a)
		local down = key ~= KEY_NONE and input.IsKeyDown(key) or false
		if down and not wasDown[a.id] and not blocked and a.available() then
			a.run()
			if a.hold then holding[a.id] = true end
		elseif holding[a.id] and (not down or blocked) then
			-- відпускання завжди доходить, інакше зум чи меню залипнуть
			holding[a.id] = nil
			if a.stop then a.stop() end
		end
		wasDown[a.id] = down
	end
end)

-- ===== Застосунок =====
local function SortedAddons()
	local list = {}
	for id, ad in pairs(ADDONS) do
		local acts = {}
		for _, a in ipairs(ACTIONS) do
			if a.addon == id then acts[#acts + 1] = a end
		end
		if #acts > 0 then list[#list + 1] = { id = id, def = ad, acts = acts } end
	end
	table.sort(list, function(x, y) return (x.def.order or 99) < (y.def.order or 99) end)
	return list
end

-- Клавіатура: клавіші по черзі натискаються
local function KeysArt(x, y, w, h)
	local s = math.min(w, h)
	local cx, cy = x + w * 0.56, y + h * 0.5
	UI.Circle(cx, cy, s * 0.46, Color(255, 255, 255, 22), 40)
	local rows = { { "Q", "W", "E" }, { "A", "S", "D" } }
	local k = s * 0.24
	local active = math.floor(RealTime() * 2.5) % 6 + 1
	local n = 0
	for r, row in ipairs(rows) do
		for c, label in ipairs(row) do
			n = n + 1
			local kx = cx + (c - 2) * (k + S(6)) - k / 2 + (r - 1) * k * 0.3
			local ky = cy + (r - 1.5) * (k + S(6)) - k / 2
			local down = n == active
			local off = down and S(3) or 0
			draw.RoundedBox(S(8), kx, ky + S(4), k, k, Color(0, 0, 0, 90))
			draw.RoundedBox(S(8), kx, ky + off, k, k, down and Color(255, 214, 10) or color_white)
			draw.SimpleText(label, "ZPH.mdb", kx + k / 2, ky + off + k / 2, Color(30, 30, 34), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

ZPH.RegisterApp("binds", {
	name = "Key Binds", icon = "keyboard", asset = "zph/apps/ic_binds.png",
	c1 = Color(120, 130, 150), c2 = Color(55, 62, 80),
	build = function(root)
		local Set = ZPH.SettingsKit
		local scroll = ZPH.AppKit.Page(root, "Key Binds", ZPH.AppBack)

		local K = ZPH.AppKit
		local bound = 0
		for _, a in ipairs(ACTIONS) do
			if BindKey(a) ~= KEY_NONE then bound = bound + 1 end
		end
		K.Hero(scroll, {
			c1 = Color(130, 140, 162), c2 = Color(44, 50, 68), label = "KEY BINDS", art = KeysArt,
			value = bound == 1 and "1 key set" or (bound .. " keys set"),
			sub = "One key for each thing your addons can do. Tap a key button, then press the key.",
		})
		K.Note(scroll, "Backspace removes a key, Esc cancels. The phone cursor key can't be used here.")

		for _, entry in ipairs(SortedAddons()) do
			Set.Section(scroll, entry.def.name)
			if entry.acts[1].available() then
				local g = UI.Group(scroll)
				for _, a in ipairs(entry.acts) do
					-- клавіша курсора телефона зайнята: бінд на ній ламав би керування телефоном
					Set.KeyRow(g, a.label, function() return BindKey(a) end, "zph_bind_" .. a.id, ZPH.CursorKey, {
						asset = entry.def.asset, sub = a.hint, reserve = S(156), clearable = true,
					})
				end
			else
				Set.InfoCard(scroll, entry.def.name, "Not installed on this server")
			end
		end

		-- картки запрошень зліва (дзвінки, дуелі, Mog...)
		Set.Section(scroll, "Invite cards")
		local ig = UI.Group(scroll)
		Set.KeyRow(ig, "Accept", ZPH.InviteAcceptKey, "zph_invite_accept_key", ZPH.InviteDeclineKey, { reserve = S(156), sub = "Calls, duels, Mog battles, requests" })
		Set.KeyRow(ig, "Decline", ZPH.InviteDeclineKey, "zph_invite_decline_key", ZPH.InviteAcceptKey, { reserve = S(156), sub = "Or let the card run out" })

		-- свої клавіші телефона живуть у налаштуваннях
		Set.Section(scroll, "Phone controls")
		local g = UI.Group(scroll)
		UI.Row(g, { label = "Cursor, fold and big screen keys", asset = "zph/apps/ic_zph.png", chevron = true, onClick = function()
			ZPH.OpenApp("settings_controls")
		end })
	end,
})

