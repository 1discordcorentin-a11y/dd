-- oink.industries
-- lua source: lua/zph/cl_app_zombie.lua
-- Zombie Mode: застосунок і смужка на екрані гри.
-- Кнопка вмикає режим лише тобі; усі, хто його ввімкнув, б'ються з тими самими зомбі разом.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local TOXIC = Color(120, 220, 70)
local BLOOD = Color(235, 60, 60)

local function InMode()
	local ply = LocalPlayer()
	return IsValid(ply) and ply:GetNW2Bool("zph_zm", false)
end

-- Радар: зомбі-цятки сходяться до гравця в центрі; у вимкненому режимі радар порожній і тьмяний
local function RadarArt(x, y, w, h)
	local s = math.min(w, h)
	local cx, cy = x + w * 0.55, y + h * 0.5
	local r = s * 0.46
	local on = InMode()
	local t = RealTime()
	local col = on and TOXIC or Color(255, 255, 255)
	UI.Circle(cx, cy, r, Color(0, 0, 0, 70), 40)
	for i = 1, 3 do
		UI.Ring(cx, cy, r * i / 3, math.max(1, S(1.5)), Color(col.r, col.g, col.b, on and 90 or 40), 0, 360, 40)
	end
	if on then
		-- промінь, що обертається
		local a = t * 2.2
		for i = 0, 8 do
			local aa = a - i * 0.07
			UI.Line(cx, cy, cx + math.cos(aa) * r, cy + math.sin(aa) * r, math.max(1, S(2)), Color(col.r, col.g, col.b, 150 - i * 16))
		end
		for i = 1, 6 do
			local k = 1 - ((t * 0.16 + i * 0.37) % 1)
			local ang = i * 1.9 + math.sin(t * 0.7 + i) * 0.25
			local px, py = cx + math.cos(ang) * r * (0.18 + k * 0.78), cy + math.sin(ang) * r * (0.18 + k * 0.78)
			UI.Circle(px, py, s * 0.045, Color(BLOOD.r, BLOOD.g, BLOOD.b, 255 * math.min(1, (1 - k) * 4 + 0.25)), 14)
		end
	end
	UI.Circle(cx, cy, s * 0.06, color_white, 16)
end

ZPH.RegisterApp("zombie", {
	name = "Zombies", icon = "target", asset = "zph/apps/ic_zombie.png",
	c1 = Color(90, 190, 60), c2 = Color(16, 40, 18),
	build = function(root)
		local K = ZPH.AppKit
		local scroll = K.Page(root, "Zombie Mode")
		root.Tab = 1
		local function D() return ZPH.Data.zombie end

		K.Hero(scroll, {
			c1 = Color(64, 150, 52), c2 = Color(10, 24, 14), art = RadarArt, tall = S(164),
			label = "CO-OP SURVIVAL",
			value = function()
				if not InMode() then return "Off" end
				local k = LocalPlayer():GetNW2Int("zph_zm_kills", 0)
				return k .. (k == 1 and " kill" or " kills")
			end,
			sub = function()
				if not InMode() then
					local n = GetGlobal2Int("zph_zm_players", 0)
					if n > 0 then return n .. (n == 1 and " player is" or " players are") .. " fighting right now. Turn it on to join them." end
					return "Turn it on and zombies start hunting you."
				end
				return "Zombies are hunting you. They keep coming until you leave."
			end,
		})

		local btn = K.BigButton(scroll, "Start zombie mode", function()
			ZPH.Send("zombie_toggle")
		end, TOXIC, function(b)
			local on = InMode()
			local label = on and "Leave zombie mode" or "Start zombie mode"
			if b.ZLabel ~= label then
				b.ZLabel = label
				b.Label = label
				b.Col = on and C.red or TOXIC
			end
		end)
		btn.ZPH_Label = "ZombieToggle"
		root.Toggle = btn

		K.Stats(scroll, {
			{ "Kills", function() local d = D() return d and string.Comma(d.kills) or "-" end, TOXIC, "target" },
			{ "Best run", function() local d = D() return d and d.best_kills or "-" end, C.orange, "flag" },
			{ "Deaths", function() local d = D() return d and d.deaths or "-" end, C.red, "warning" },
		})

		-- хто зараз у режимі: ім'я, здоров'я і вбивства за цей забіг
		K.Section(scroll, "Fighting now")
		local ROW = S(52)
		local squad = UI.Card(scroll, ROW)
		squad:Dock(TOP)
		squad:DockMargin(0, 0, 0, S(14))
		squad.Think = function(s)
			local d = D()
			local n = d and math.max(1, #d.squad) or 1
			if s:GetTall() ~= n * ROW then
				s:SetTall(n * ROW)
				scroll:InvalidateLayout()
			end
		end
		squad.Paint = function(s, w, h)
			draw.RoundedBox(S(14), 0, 0, w, h, C.card)
			local d = D()
			if not d or #d.squad == 0 then
				draw.SimpleText(d and "Nobody. Be the first." or "Loading...", "ZPH.sm", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return
			end
			for i, e in ipairs(d.squad) do
				local y = (i - 1) * ROW
				local ax = S(30)
				if not (e.sid and ZPH.TgAvatar and ZPH.TgAvatar.Draw(ax, y + ROW / 2, S(17), e.sid)) then UI.Avatar(ax, y + ROW / 2, S(17), e.name) end
				draw.SimpleText(UI.Trunc(e.name or "Player", "ZPH.md", w - S(190)), "ZPH.md", S(58), y + ROW / 2 - S(8), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local hp = math.Clamp((e.hp or 0) / 100, 0, 1)
				K.Bar(S(58), y + ROW / 2 + S(10), S(90), S(5), hp, hp > 0.35 and C.green or C.red)
				draw.SimpleText(e.kills .. (e.kills == 1 and " kill" or " kills"), "ZPH.mdb", w - S(16), y + ROW / 2, TOXIC, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				if i < #d.squad then
					surface.SetDrawColor(C.line)
					surface.DrawRect(S(58), y + ROW - 1, w - S(58), 1)
				end
			end
		end

		K.Section(scroll, "Leaderboard")
		local segWrap = vgui.Create("DPanel", scroll)
		segWrap:Dock(TOP)
		segWrap:SetTall(S(48))
		segWrap:DockMargin(0, 0, 0, S(14))
		segWrap.Paint = UI.Nop
		local seg = UI.Segment(segWrap, { "All kills", "Best run" }, 1, function(i) root.Tab = i end)
		seg.PerformLayout = function(s) s:SetPos(0, 0) s:SetSize(segWrap:GetWide(), segWrap:GetTall()) end
		segWrap.PerformLayout = function() seg:InvalidateLayout(true) end

		local function List()
			local d = D()
			if not d then return end
			return root.Tab == 2 and d.topRun or d.top
		end
		local function Value(e)
			return string.Comma((root.Tab == 2 and e.run or e.kills) or 0)
		end
		local mySid = ZPH.SID(LocalPlayer())
		K.Podium(scroll, List, { value = Value, col = TOXIC, icon = "target", empty = "No zombie hunters yet" })
		K.RankList(scroll, List, 4, { value = Value, col = TOXIC,
			sub = function(e)
				if e.playing then return "Fighting now" end
				return root.Tab == 2 and (string.Comma(e.kills or 0) .. " kills in total") or ("Best run " .. string.Comma(e.run or 0))
			end,
			mine = function(e) return e.sid == mySid end })

		-- суперадмін: кількість, швидкість появи, види зомбі
		if ZPH.Level(LocalPlayer()) >= 4 then
			K.Section(scroll, "Superadmin")
			local g = UI.Group(scroll)
			g:DockMargin(0, 0, 0, S(14))
			UI.Row(g, { label = "Admin settings", sub = "How many spawn, how fast, which kinds", icon = "gear", iconCol = Color(142, 142, 147),
				chevron = true, onClick = function() ZPH.OpenApp("zombie_admin") end }).ZPH_Label = "ZombieAdmin"
		end

		K.Section(scroll, "How it works")
		K.Note(scroll, "The mode is off for everyone until they turn it on here. Zombies only hunt players who turned it on, and only those players can see, hear and hurt them.")
		K.Note(scroll, "Everyone in the mode fights the same zombies with the same health, so team up. New zombies keep showing up on their own, a few at a time. You get money for every kill.")
		K.Note(scroll, "Dying does not turn the mode off. Your run counter starts over and the zombies come back for you after you respawn. Only the button here stops it.")

		root.NextPoll = 0
		root.Think = function(s)
			if CurTime() >= s.NextPoll then
				s.NextPoll = CurTime() + (InMode() and 2 or 5)
				ZPH.Send("zombie_get")
			end
		end
	end,
})

-- ===== Смужка режиму на екрані гри (лише для тих, хто в режимі) =====
local shown = 0
hook.Add("HUDPaint", "ZPH_ZombieHUD", function()
	local on = InMode()
	shown = Lerp(math.min(1, FrameTime() * 8), shown, on and 1 or 0)
	if shown < 0.02 then return end
	local s = ScrH() / 1080
	local team = GetGlobal2Int("zph_zm_players", 0)
	local kills = LocalPlayer():GetNW2Int("zph_zm_kills", 0)
	local parts = { { "KILLS", tostring(kills) }, { "SQUAD", tostring(team) } }
	local cellW, h = 92 * s, 58 * s
	local w = 150 * s + #parts * cellW
	local x, y = ScrW() / 2 - w / 2, ScrH() - (150 * s) * shown
	surface.SetAlphaMultiplier(shown)
	draw.RoundedBox(h / 2, x, y, w, h, Color(8, 14, 10, 235))
	draw.RoundedBox(h / 2, x, y, w, h, Color(TOXIC.r, TOXIC.g, TOXIC.b, 14))
	local pulse = 0.5 + 0.5 * math.sin(RealTime() * 5)
	UI.Circle(x + 28 * s, y + h / 2, (6 + 2 * pulse) * s, Color(BLOOD.r, BLOOD.g, BLOOD.b, 160 + 95 * pulse), 16)
	draw.SimpleText("ZOMBIE", "ZPH.hud1", x + 46 * s, y + h / 2 - 10 * s, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("MODE", "ZPH.hud2", x + 46 * s, y + h / 2 + 11 * s, TOXIC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	for i, p in ipairs(parts) do
		local cx = x + 150 * s + (i - 0.5) * cellW
		surface.SetDrawColor(255, 255, 255, 26)
		surface.DrawRect(cx - cellW / 2, y + 12 * s, 1, h - 24 * s)
		draw.SimpleText(p[2], "ZPH.hud1", cx, y + h / 2 - 9 * s, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(p[1], "ZPH.hud2", cx, y + h / 2 + 12 * s, Color(160, 185, 165), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	surface.SetAlphaMultiplier(1)
end)

-- ===== Налаштування режиму для суперадмінів =====
ZPH.RegisterApp("zombie_admin", {
	name = "Zombie Settings", icon = "gear", asset = "zph/apps/ic_zombie.png", level = 4,
	c1 = Color(90, 190, 60), c2 = Color(16, 40, 18),
	build = function(root)
		local K = ZPH.AppKit
		local scroll = K.Page(root, "Zombie Settings", function() ZPH.OpenApp("zombie") end)

		function root:Rebuild()
			local d = ZPH.Data.zombie_cfg
			scroll:Clear()
			if not d then
				K.Note(scroll, "Loading...")
				return
			end
			K.Note(scroll, "These settings are for the whole server and are saved. They work right away, also for players who are already in the mode.")
			for _, o in ipairs(ZPH.ZombieOpts) do
				if o.section then
					K.Section(scroll, o.section)
				else
					local key = o.key
					K.SliderCard(scroll, {
						label = o.label, hint = o.hint, min = o.min, max = o.max, decimals = o.dec,
						value = tonumber(d.values[key]) or ZPH.ZombieDefaults[key] or o.min,
						default = ZPH.ZombieDefaults[key],
						fmt = key == "KillReward" and function(v) return ZPH.Fmt(v) end
							or (key == "HealthMul" and function(v) return math.Round(v) .. "%" end) or nil,
						set = function(v)
							self.Quiet = true
							ZPH.Send("zombie_cfg_set", { key = key, value = v })
						end,
					})
				end
			end
			local reset = K.BigButton(scroll, "Reset everything to default", function()
				self.Quiet = false
				ZPH.Send("zombie_cfg_reset")
			end, C.red)
			reset.ZPH_Label = "ZombieCfgReset"
		end

		function root:OnData(action)
			if action ~= "zombie_cfg" then return end
			-- відповідь на власний повзунок екран не перебудовує: він уже показує це значення
			if self.Quiet then self.Quiet = false return end
			self:Rebuild()
		end

		ZPH.Data.zombie_cfg = nil
		root:Rebuild()
		timer.Simple(0.05, function() ZPH.Send("zombie_cfg_get") end)
	end,
})

