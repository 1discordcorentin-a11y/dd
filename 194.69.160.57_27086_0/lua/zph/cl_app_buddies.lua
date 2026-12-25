-- oink.industries
-- lua source: lua/zph/cl_app_buddies.lua
-- Buddies: кому можна чіпати твої пропи. Працює з Falco's Prop Protection (FPP) на сервері:
-- список друзів FPP тримає на ПК гравця (FPP.Buddies, cl.db) і сам шле серверу, ми лише даємо зручний екран.
-- Без FPP застосунок схований (sv_apps.lua, запис "buddies").
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

-- ключі - як у FPP (колонки FPP_Buddies)
local TYPES = {
	{ key = "physgun", name = "Physgun", short = "Physgun", hint = "Pick up and move your props", icon = "swap", col = Color(10, 132, 255) },
	{ key = "gravgun", name = "Gravity gun", short = "Gravity gun", hint = "Lift and throw your props", icon = "arrowup", col = Color(255, 159, 10) },
	{ key = "toolgun", name = "Tool gun", short = "Tool gun", hint = "Weld, paint, copy and remove", icon = "hammer", col = Color(191, 90, 242) },
	{ key = "playeruse", name = "Use (E key)", short = "Use", hint = "Drive your vehicles, press buttons", icon = "car", col = Color(48, 209, 88) },
	{ key = "entitydamage", name = "Damage", short = "Damage", hint = "Break and shoot your props", icon = "target", col = Color(255, 69, 58) },
}

local function Ready()
	return istable(FPP) and istable(FPP.Buddies) and isfunction(FPP.SaveBuddy)
end

local function Has(sid, key)
	local b = FPP.Buddies[sid]
	return b ~= nil and tonumber(b[key]) == 1
end

local function Count(sid)
	local n = 0
	for _, t in ipairs(TYPES) do
		if Has(sid, t.key) then n = n + 1 end
	end
	return n
end

local function Summary(sid)
	local n = Count(sid)
	if n == 0 then return "Can't touch your props" end
	if n == #TYPES then return "Can do everything" end
	local names = {}
	for _, t in ipairs(TYPES) do
		if Has(sid, t.key) then names[#names + 1] = t.short end
	end
	return table.concat(names, ", ")
end

local function Set(sid, name, key, on)
	FPP.SaveBuddy(sid, name, key, on and 1 or 0)
end

local function SetAll(sid, name, on)
	for _, t in ipairs(TYPES) do
		if Has(sid, t.key) ~= on then Set(sid, name, t.key, on) end
	end
end

-- гравці на сервері, крім себе
local function Online()
	local me = LocalPlayer()
	local list = {}
	for _, p in ipairs(player.GetAll()) do
		if p ~= me then list[#list + 1] = { sid = p:SteamID(), sid64 = ZPH.SID(p), name = p:Nick(), ply = p } end
	end
	table.sort(list, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
	return list
end

-- збережені друзі, яких зараз немає на сервері
local function Offline(online)
	local here = {}
	for _, e in ipairs(online) do here[e.sid] = true end
	local list = {}
	for sid, b in pairs(FPP.Buddies) do
		if not here[sid] then list[#list + 1] = { sid = sid, name = tostring(b.name or sid) } end
	end
	table.sort(list, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
	return list
end

local function BuddyTotal()
	local n = 0
	for sid in pairs(FPP.Buddies) do
		if Count(sid) > 0 then n = n + 1 end
	end
	return n
end

-- скільки речей на карті належить мені (FPP шле власників усім гравцям); рахуємо раз на секунду
local propsAt, propsN = 0, 0
local function MyProps()
	if RealTime() < propsAt then return propsN end
	propsAt = RealTime() + 1
	local owners, me = FPP.entOwners, LocalPlayer():EntIndex()
	local n = 0
	if istable(owners) then
		for _, ent in ipairs(ents.GetAll()) do
			if owners[ent:EntIndex()] == me and not ent:IsWeapon() then n = n + 1 end
		end
	end
	propsN = n
	return n
end

-- Що стається з пропами після виходу: читаємо налаштування FPP, які сервер шле клієнтам
local function LeaveText()
	local g = istable(FPP.Settings) and FPP.Settings.FPP_GLOBALSETTINGS1
	if not g or tonumber(g.cleanupdisconnected) ~= 1 then return "Your props stay on the map" end
	local t = tonumber(g.cleanupdisconnectedtime) or 0
	if t <= 5 then return "Your props are removed right away" end
	if t < 120 then return "Your props are removed after " .. math.Round(t) .. " seconds" end
	return "Your props are removed after " .. math.Round(t / 60) .. " minutes"
end

-- Щит із галочкою для плитки в шапці
local function ShieldArt(x, y, w, h)
	local cx, cy = x + w / 2, y + h / 2
	local s = math.min(w, h) * 0.62
	local pts = {
		{ x = cx, y = cy - s * 0.52 },
		{ x = cx + s * 0.44, y = cy - s * 0.36 },
		{ x = cx + s * 0.44, y = cy + s * 0.02 },
		{ x = cx + s * 0.34, y = cy + s * 0.28 },
		{ x = cx + s * 0.18, y = cy + s * 0.44 },
		{ x = cx, y = cy + s * 0.54 },
		{ x = cx - s * 0.18, y = cy + s * 0.44 },
		{ x = cx - s * 0.34, y = cy + s * 0.28 },
		{ x = cx - s * 0.44, y = cy + s * 0.02 },
		{ x = cx - s * 0.44, y = cy - s * 0.36 },
	}
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	UI.PolyAny(pts)
	local t = math.max(3, s * 0.1)
	local col = Color(30, 110, 236)
	UI.Line(cx - s * 0.2, cy + s * 0.02, cx - s * 0.05, cy + s * 0.17, t, col)
	UI.Line(cx - s * 0.05, cy + s * 0.17, cx + s * 0.22, cy - s * 0.14, t, col)
end

local function PlayerAvatar(e)
	return function(x, y, sz)
		local cx, cy, r = x + sz / 2, y + sz / 2, sz / 2
		if not (e.sid64 and ZPH.TgAvatar and ZPH.TgAvatar.Draw and ZPH.TgAvatar.Draw(cx, cy, r, e.sid64)) then
			UI.Avatar(cx, cy, r, e.name)
		end
		if Count(e.sid) > 0 then
			UI.Circle(cx + r * 0.72, cy + r * 0.72, r * 0.36, C.card, 14)
			UI.Circle(cx + r * 0.72, cy + r * 0.72, r * 0.26, C.green, 14)
		end
	end
end

-- кого відкрито на сторінці дозволів
local current

ZPH.RegisterApp("buddies", {
	name = "Buddies", icon = "people", asset = "zph/apps/ic_buddies.png",
	c1 = Color(92, 170, 255), c2 = Color(20, 92, 230),
	build = function(root)
		local K = ZPH.AppKit
		local scroll = K.Page(root, "Buddies")

		if not Ready() then
			K.Empty(scroll, "shield", "No prop protection here", "This server has no prop protection, so everyone can already touch everything.", C.sub)
			return
		end

		K.Hero(scroll, {
			c1 = Color(92, 170, 255), c2 = Color(20, 92, 230), label = "Your props are protected", art = ShieldArt,
			value = function()
				local n = BuddyTotal()
				if n == 0 then return "Only you" end
				return n == 1 and "You + 1 buddy" or ("You + " .. n .. " buddies")
			end,
			sub = "Nobody else can move, tool, use or break your things. Turn the switch on for friends you build with.",
		})

		local box = K.AutoBox(scroll)
		local sig

		local function OpenPlayer(e)
			current = e
			ZPH.OpenApp("buddies_player")
		end

		function root:Fill()
			box:Clear()
			local online = Online()
			local offline = Offline(online)

			K.Section(box, "Players online")
			if #online == 0 then
				K.Empty(box, "people", "Nobody else is here", "When other players join, they show up here and you can let them use your props.", C.sub)
			else
				local g = UI.Group(box)
				for _, e in ipairs(online) do
					UI.Row(g, {
						label = e.name, sub = function() return Summary(e.sid) end, drawIcon = PlayerAvatar(e),
						toggle = Count(e.sid) > 0, reserve = S(96),
						onToggle = function(on)
							SetAll(e.sid, e.name, on)
							ZPH.Notify(on and (e.name .. " is your buddy") or (e.name .. " is not a buddy any more"),
								on and "Can do everything with your props" or "Can't touch your props", on and "ok" or "info")
						end,
						onClick = function() OpenPlayer(e) end,
					})
				end
				K.Note(box, "Switch on = this player can do everything with your props. Tap the name to choose exactly what is allowed.")
			end

			if #offline > 0 then
				K.Section(box, "Saved buddies, not here now")
				local g = UI.Group(box)
				for _, e in ipairs(offline) do
					UI.Row(g, {
						label = e.name, sub = function() return Summary(e.sid) end, drawIcon = PlayerAvatar(e), chevron = true,
						onClick = function() OpenPlayer(e) end,
					})
				end
				K.Note(box, "They get their permissions back as soon as they join.")
			end

			K.Section(box, "Good to know")
			local info = UI.Group(box)
			UI.Row(info, { label = "Your things on the map", value = function() return tostring(MyProps()) end, drawIcon = K.Tile(Color(10, 132, 255), "box") })
			UI.Row(info, { label = "Admins", sub = "Can always move any prop", drawIcon = K.Tile(Color(142, 142, 147), "shield") })
			UI.Row(info, { label = "After you leave", sub = LeaveText, drawIcon = K.Tile(Color(255, 159, 10), "clock") })
		end

		-- хтось зайшов або вийшов: список перебудовується
		local function Signature()
			local parts = {}
			for _, p in ipairs(player.GetAll()) do parts[#parts + 1] = p:SteamID() .. p:Nick() end
			return table.concat(parts, "|") .. "#" .. table.Count(FPP.Buddies)
		end
		root.NextCheck = 0
		root.Think = function(s)
			if RealTime() < s.NextCheck then return end
			s.NextCheck = RealTime() + 1
			local now = Signature()
			if now ~= sig then
				sig = now
				s:Fill()
			end
		end
		sig = Signature()
		root:Fill()
	end,
})

ZPH.RegisterApp("buddies_player", {
	name = "Buddy", icon = "people", asset = "zph/apps/ic_buddies.png", parent = "buddies",
	c1 = Color(92, 170, 255), c2 = Color(20, 92, 230),
	build = function(root)
		local K = ZPH.AppKit
		local e = current
		local function Back() ZPH.OpenApp("buddies") end
		if not e or not Ready() then
			local scroll = K.Page(root, "Buddy", Back)
			K.Empty(scroll, "people", "Pick a player first", "Open Buddies and tap a player.", C.sub)
			return
		end
		local scroll = K.Page(root, e.name, Back)

		-- картка гравця
		local card = UI.Card(scroll, S(104))
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, S(16))
		local avatar = PlayerAvatar(e)
		card.Paint = function(s, w, h)
			draw.RoundedBox(S(22), 0, 0, w, h, C.card)
			avatar(S(18), (h - S(64)) / 2, S(64))
			draw.SimpleText(UI.Trunc(e.name, "ZPH.title", w - S(120)), "ZPH.title", S(98), h / 2 - S(14), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local n = Count(e.sid)
			draw.SimpleText(UI.Trunc(n == 0 and "Not your buddy" or Summary(e.sid), "ZPH.xs", w - S(120)), "ZPH.xs", S(98), h / 2 + S(16), n == 0 and C.sub or C.green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		K.Section(scroll, "What they may do with your props")
		local g = UI.Group(scroll)
		local rows = {}
		for _, t in ipairs(TYPES) do
			rows[t.key] = UI.Row(g, {
				label = t.name, sub = t.hint, drawIcon = K.Tile(t.col, t.icon), toggle = Has(e.sid, t.key), reserve = S(96),
				onToggle = function(on) Set(e.sid, e.name, t.key, on) end,
			})
		end

		local function Sync()
			for _, t in ipairs(TYPES) do
				local row = rows[t.key]
				if IsValid(row) and IsValid(row.Toggle) then row.Toggle.On = Has(e.sid, t.key) end
			end
		end

		-- дозволи могли змінитись деінде (меню FPP у Q, інша сторінка): перемикачі не відстають
		root.NextSync = 0
		root.Think = function(s)
			if RealTime() < s.NextSync then return end
			s.NextSync = RealTime() + 0.5
			Sync()
		end

		K.BigButton(scroll, "Allow everything", function()
			SetAll(e.sid, e.name, true)
			Sync()
			ZPH.Notify(e.name .. " is your buddy", "Can do everything with your props", "ok")
		end, C.accent, function(b)
			b:SetEnabled(Count(e.sid) < #TYPES)
		end)
		K.BigButton(scroll, "Remove from buddies", function()
			SetAll(e.sid, e.name, false)
			Sync()
			ZPH.Notify(e.name .. " is not a buddy any more", "Can't touch your props", "info")
		end, C.red, function(b)
			b:SetEnabled(Count(e.sid) > 0)
		end)
		K.Note(scroll, "Changes work at once and are remembered on every server with the same prop protection.")
	end,
})

