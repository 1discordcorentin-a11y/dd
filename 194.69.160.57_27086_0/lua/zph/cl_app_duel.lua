-- oink.industries
-- lua source: lua/zph/cl_app_duel.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local playerRequestSerial = 0

hook.Add("HUDPaint", "ZPH_DuelScoreboard", function()
	local state = ZPH.Data.duel
	if not state or state.state ~= "active" then return end
	local scale = ZPH.S or function(n) return n end
	local w, h = scale(430), scale(76)
	local x, y = (ScrW() - w) / 2, scale(18)
	draw.RoundedBox(scale(18), x, y, w, h, Color(12, 15, 22, 225))
	surface.SetDrawColor(C.red)
	surface.DrawRect(x, y + scale(8), scale(4), h - scale(16))
	local scoreLine = "YOU  " .. tostring(state.youScore or 0) .. "   —   " .. tostring(state.peerScore or 0) .. "  " .. string.upper(tostring(state.peer or "PLAYER"))
	draw.SimpleText(UI.Trunc(scoreLine, "ZPH.mdb", w - scale(24)),
		"ZPH.mdb", ScrW() / 2, y + scale(23), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local matchLine = "ROUND " .. tostring(state.round or 1) .. " · FIRST TO " .. tostring(state.roundsToWin or 1) .. " · " .. string.upper(tostring(state.weaponName or "WEAPON"))
	draw.SimpleText(UI.Trunc(matchLine, "ZPH.xs", w - scale(24)),
		"ZPH.xs", ScrW() / 2, y + scale(44), Color(190, 199, 216), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("WIN STREAK  " .. tostring(state.winStreak or 0), "ZPH.xs",
		ScrW() / 2, y + scale(62), Color(255, 190, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

local function Card(parent, h)
	local p = UI.Card(parent, h)
	p:Dock(TOP)
	p:DockMargin(0, 0, 0, S(8))
	return p
end

ZPH.RegisterApp("duel", {
	name = "Duel", icon = "swords", asset = "zph/apps/ic_duel.png", c1 = Color(255, 95, 85), c2 = Color(185, 35, 55),
	build = function(root)
		playerRequestSerial = playerRequestSerial + 1
		local requestID = playerRequestSerial
		local weaponTimer = "ZPH_DuelWeapons_" .. tostring(requestID)
		local requestTimer = "ZPH_DuelPlayers_" .. tostring(requestID)
		local searchTimer = "ZPH_DuelWeaponSearch_" .. tostring(requestID)
		UI.Header(root, "Duel", ZPH.Home)
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body:DockMargin(S(14), 0, S(14), S(8))
		body.Paint = UI.Nop
		root.Query = ""
		root.SelectedSID = nil
		root.StakeValue = "0"
		root.RoundsValue = root.RoundsValue or "3"
		root.WeaponClass = root.WeaponClass or "weapon_pistol"
		root.DistanceValue = root.DistanceValue or tostring(ZPH.Cfg.DuelDefaultSpawnDistance or 1200)

		local function OpenWeaponPicker()
			local m = UI.Modal(root, "Choose duel weapon", S(520))
			root.WeaponPickerModal = m
			local search = UI.Entry(m.Body, "Search installed weapons…")
			search:Dock(TOP)
			search:SetTall(S(38))
			search:DockMargin(0, 0, 0, S(8))
			local list = UI.Scroll(m.Body)
			list:Dock(FILL)
			root.WeaponPickerSearch = search
			root.WeaponQuery = ""
			root.WeaponSearching = true
			root.WeaponResults = (ZPH.Data.duel_weapons and ZPH.Data.duel_weapons.list) or {}
			local function Fill()
				if not IsValid(list) then return end
				list:Clear()
				local weapons = root.WeaponResults or {}
				local query = root.WeaponQuery or ""
				local found = 0
				for _, option in ipairs(weapons) do
					local class = tostring(option.class or "")
					local name = tostring(option.name or class)
					if query == "" or string.find(string.lower(class), query, 1, true) or string.find(string.lower(name), query, 1, true) then
						found = found + 1
						local row = vgui.Create("DButton", list)
						row:SetText("")
						row:Dock(TOP)
						row:SetTall(S(48))
						row:DockMargin(0, 0, 0, S(5))
						row.Paint = function(s, w, h)
							draw.RoundedBox(S(13), 0, 0, w, h, C.card)
							draw.SimpleText(UI.Trunc(name, "ZPH.sm", w - S(18)), "ZPH.sm", S(12), S(7), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
							draw.SimpleText(UI.Trunc(class, "ZPH.xs", w - S(18)), "ZPH.xs", S(12), h - S(7), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
						end
						row.DoClick = function()
							UI.Click()
							root.WeaponClass = class
							m:Close()
							root:Refresh()
						end
					end
				end
				if found == 0 then
					local empty = vgui.Create("DPanel", list)
					empty:Dock(TOP)
					empty:SetTall(S(64))
					empty.Paint = function(s, w, h)
						local text = root.WeaponSearching and "Searching server weapons…" or "No match. You can also enter a SWEP class manually."
						draw.SimpleText(text, "ZPH.xs", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
			root.WeaponPickerRefresh = Fill
			search.OnChange = function(s)
				local query = string.sub(string.lower(string.Trim(s:GetText() or "")), 1, 48)
				root.WeaponQuery = query
				root.WeaponSearching = true
				Fill()
				timer.Remove(searchTimer)
				timer.Create(searchTimer, 0.2, 1, function()
					if IsValid(root) and IsValid(m) and root.AppId == "duel" then
						ZPH.Send("duel_weapons_get", { query = root.WeaponQuery or "" })
					end
				end)
			end
			m.OnRemove = function()
				timer.Remove(searchTimer)
				if root.WeaponPickerModal == m then
					root.WeaponPickerModal = nil
					root.WeaponPickerRefresh = nil
					root.WeaponPickerSearch = nil
					if root.RefreshWhenPickerCloses and IsValid(root) then
						root.RefreshWhenPickerCloses = nil
						root:Refresh()
					end
				end
			end
			timer.Remove(searchTimer)
			timer.Create(searchTimer, 0.08, 1, function()
				if IsValid(root) and IsValid(m) then ZPH.Send("duel_weapons_get", { query = "" }) end
			end)
			Fill()
			search:RequestFocus()
		end

		local K = ZPH.AppKit
		local RED1, RED2 = Color(255, 92, 80), Color(150, 22, 44)

		-- Два схрещені мечі, що злегка б'ються
		local function SwordsArt(x, y, w, h)
			local s = math.min(w, h)
			local cx, cy = x + w * 0.56, y + h * 0.5
			UI.Circle(cx, cy, s * 0.46, Color(255, 255, 255, 24), 40)
			local hit = math.max(0, math.sin(RealTime() * 3)) ^ 6
			local th = math.max(3, S(5))
			for side = -1, 1, 2 do
				local a = math.rad(side * (40 - hit * 8))
				local dx, dy = math.sin(a), -math.cos(a)
				local bx, by = cx - dx * s * 0.34, cy - dy * s * 0.34
				local tx, ty = cx + dx * s * 0.36, cy + dy * s * 0.36
				UI.Line(bx, by, tx, ty, th, color_white)
				local gx, gy = cx - dx * s * 0.2, cy - dy * s * 0.2
				UI.Line(gx - dy * s * 0.1, gy + dx * s * 0.1, gx + dy * s * 0.1, gy - dx * s * 0.1, th, Color(255, 214, 10))
				UI.Circle(bx, by, s * 0.045, Color(255, 214, 10), 12)
			end
			if hit > 0.5 then UI.Circle(cx, cy - s * 0.02, s * 0.05 * hit, Color(255, 255, 200, 220 * hit), 16) end
		end

		local function StateHero(sc, label, title, sub, c1, c2)
			K.Hero(sc, { c1 = c1 or RED1, c2 = c2 or RED2, label = label, value = title, sub = sub, art = SwordsArt, tall = S(170) })
		end

		local function Terms(t)
			return (t.weaponName or "Pistol") .. " · " .. tostring(t.distance or 1200) .. " units apart · first to " .. tostring(t.roundsToWin or 1)
				.. " · " .. ((t.stake or 0) > 0 and (ZPH.Fmt(t.stake) .. " each") or "no stake")
		end

		local function BottomButton(label, fn, col)
			local b = UI.Button(body, label, fn, col)
			b:Dock(BOTTOM)
			b:SetTall(S(50))
			b:DockMargin(0, S(8), 0, S(2))
			b.Radius = S(14)
			return b
		end

		-- Рядок налаштування: назва й підпис зліва, елемент керування справа
		local function SetRow(card, label, sub, ctlW, make)
			local row = vgui.Create("DPanel", card)
			row:Dock(TOP)
			row:SetTall(S(74))
			row.Paint = function(s, w, h)
				draw.SimpleText(label, "ZPH.md", S(16), h / 2 - S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(UI.Trunc(isfunction(sub) and sub() or sub, "ZPH.xs", w - ctlW - S(40)), "ZPH.xs", S(16), h / 2 + S(13), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if not s.Last then
					surface.SetDrawColor(C.line)
					surface.DrawRect(S(16), h - 1, w - S(16), 1)
				end
			end
			local ctl = make(row)
			row.PerformLayout = function(s, w, h)
				ctl:SetSize(ctlW, S(48))
				ctl:SetPos(w - ctlW - S(12), (h - S(48)) / 2)
			end
			card:SetTall(card:GetTall() + S(74))
			return row, ctl
		end

		function root:Refresh()
			if not IsValid(body) then return end
			local saved = IsValid(self.DuelScroll) and self.DuelScroll:GetVBar():GetScroll() or 0
			body:Clear()
			local state = ZPH.Data.duel or { state = "idle" }

			if state.state == "active" then
				BottomButton("Forfeit duel", function() ZPH.Send("duel_forfeit") end, C.red)
				local sc = UI.Scroll(body)
				sc:Dock(FILL)
				self.DuelScroll = sc
				StateHero(sc, "DUEL IN PROGRESS", tostring(state.youScore or 0) .. " : " .. tostring(state.peerScore or 0), function()
					local left = math.max(0, (state.liveAt or 0) - CurTime())
					if left > 0 then return "Round " .. tostring(state.round or 1) .. " starts in " .. math.ceil(left) .. "..." end
					return "You vs " .. tostring(state.peer or "Player") .. ". Only you two can see each other."
				end)
				K.Stats(sc, {
					{ "Round", tostring(state.round or 1), C.orange, "flag" },
					{ "First to", tostring(state.roundsToWin or 1), C.accent, "target" },
					{ "Win streak", tostring(state.winStreak or 0), C.green, "star" },
				})
				K.Note(sc, ((state.stake or 0) > 0 and ("Stake: " .. ZPH.Fmt(state.stake) .. " each. ") or "No stake. ") .. "Forfeit and the other player wins.")
				return
			end

			if state.state == "incoming" and state.incoming then
				local ch = state.incoming
				BottomButton("Decline", function() ZPH.Send("duel_respond", { accept = false }) end, C.card2)
				BottomButton("Accept the duel", function() ZPH.Send("duel_respond", { accept = true }) end, C.green)
				local sc = UI.Scroll(body)
				sc:Dock(FILL)
				self.DuelScroll = sc
				StateHero(sc, "DUEL CHALLENGE", tostring(ch.name or "Player"), (ch.name or "Someone") .. " wants to fight you.", Color(255, 160, 50), Color(180, 60, 20))
				K.HowCard(sc, "Terms", Terms(ch))
				return
			end

			if state.state == "outgoing" and state.outgoing then
				local p = state.outgoing
				BottomButton("Cancel challenge", function() ZPH.Send("duel_cancel") end, C.red)
				local sc = UI.Scroll(body)
				sc:Dock(FILL)
				self.DuelScroll = sc
				StateHero(sc, "WAITING FOR A REPLY", tostring(p.name or "Player"), "Your challenge is on their screen. They can accept or decline.", Color(80, 150, 255), Color(30, 50, 150))
				K.HowCard(sc, "Terms", Terms(p))
				return
			end

			-- ===== Налаштування й вибір суперника =====
			local challenge = BottomButton("Pick a player", nil, C.red)
			local sc = UI.Scroll(body)
			sc:Dock(FILL)
			self.DuelScroll = sc

			StateHero(sc, "PRIVATE 1V1 ARENA", "Duel", "Pick the weapon, stake and rounds. Nobody else can see or hit you two.")

			K.Section(sc, "Rules")
			local card = UI.Card(sc, 0)
			card:Dock(TOP)
			card:DockMargin(0, 0, 0, S(14))

			local _, stake = SetRow(card, "Stake", "Each player puts in. 0 = free", S(130), function(row)
				local e = UI.Entry(row, "0", true)
				e:SetText(self.StakeValue or "0")
				e.OnChange = function(s) root.StakeValue = s:GetText() or "0" end
				return e
			end)

			local weaponEntry
			SetRow(card, "Weapon", "Any installed weapon", S(200), function(row)
				local wrap = vgui.Create("DPanel", row)
				wrap.Paint = UI.Nop
				weaponEntry = UI.Entry(wrap, "weapon_pistol")
				weaponEntry:SetText(self.WeaponClass or "weapon_pistol")
				weaponEntry.OnChange = function(s) root.WeaponClass = s:GetText() or "weapon_pistol" end
				local browse = UI.IconButton(wrap, "search", OpenWeaponPicker, C.accent, C.fill)
				wrap.PerformLayout = function(s, w, h)
					weaponEntry:SetPos(0, 0)
					weaponEntry:SetSize(w - h - S(6), h)
					browse:SetPos(w - h, 0)
					browse:SetSize(h, h)
				end
				return wrap
			end)

			local maxRounds = ZPH.Cfg.DuelMaxRounds or 9
			local roundOpts = {}
			for i = 1, maxRounds do roundOpts[i] = tostring(i) end
			local curRounds = math.Clamp(tonumber(self.RoundsValue) or 3, 1, maxRounds)
			self.RoundsValue = tostring(curRounds)
			SetRow(card, "Rounds to win", "First to this many kills", S(130), function(row)
				local cyc = UI.Cycle(row, roundOpts, curRounds, function(_, v) root.RoundsValue = tostring(v) end)
				cyc.ZPH_NoSwipe = true
				return cyc
			end)

			local minDistance = ZPH.Cfg.DuelMinSpawnDistance or 700
			local maxDistance = ZPH.Cfg.DuelMaxSpawnDistance or 1800
			local defaultDistance = ZPH.Cfg.DuelDefaultSpawnDistance or 1200
			local distanceOptions, seen = {}, {}
			local function AddDistance(value)
				value = math.Clamp(math.floor(tonumber(value) or minDistance), minDistance, maxDistance)
				if seen[value] then return end
				seen[value] = true
				distanceOptions[#distanceOptions + 1] = tostring(value)
			end
			for value = minDistance, maxDistance, 100 do AddDistance(value) end
			AddDistance(maxDistance)
			AddDistance(defaultDistance)
			table.sort(distanceOptions, function(a, b) return tonumber(a) < tonumber(b) end)
			local distanceIndex = 1
			for i, value in ipairs(distanceOptions) do
				if tonumber(value) == tonumber(defaultDistance) then distanceIndex = i end
			end
			for i, value in ipairs(distanceOptions) do
				if tonumber(value) == tonumber(self.DistanceValue) then distanceIndex = i end
			end
			root.DistanceValue = distanceOptions[distanceIndex] or tostring(defaultDistance)
			local lastRow = SetRow(card, "Distance", function()
				return string.format("%.0f m apart at the start", (tonumber(root.DistanceValue) or defaultDistance) * 0.01905)
			end, S(150), function(row)
				local cyc = UI.Cycle(row, distanceOptions, distanceIndex, function(_, value) root.DistanceValue = tostring(value) end)
				cyc.ZPH_NoSwipe = true
				return cyc
			end)
			lastRow.Last = true

			K.Section(sc, "Opponent")
			local search = UI.Entry(sc, "Search online players...")
			search:Dock(TOP)
			search:SetTall(S(40))
			search:SetText(self.Query or "")
			search:DockMargin(0, 0, 0, S(10))
			local holder = K.AutoBox(sc)

			local function FillPlayers()
				if not IsValid(holder) then return end
				holder:Clear()
				local d = ZPH.Data.players or { list = {} }
				local q = string.lower(search:GetText() or "")
				local localSID = IsValid(LocalPlayer()) and tostring(ZPH.SID(LocalPlayer())) or ""
				local shown = {}
				for _, pl in ipairs(d.list or {}) do
					local sid, name = tostring(pl.sid or ""), tostring(pl.name or "Player")
					if sid ~= localSID and (q == "" or string.find(string.lower(name), q, 1, true)) then
						shown[#shown + 1] = { sid = sid, name = name, busy = pl.duelBusy == true }
					end
				end
				if #shown == 0 then
					K.Empty(holder, "people", q == "" and "Nobody else is online" or "No one with that name", q == "" and "A duel needs two players. Come back when someone joins." or "Check the spelling or clear the search.", C.red)
					return
				end
				local g = UI.Group(holder)
				g:DockMargin(0, 0, 0, S(14))
				for _, pl in ipairs(shown) do
					local o = { label = pl.name, sub = pl.busy and "In another duel" or "Ready", avatar = pl.name, tall = S(60), reserve = S(70) }
					o.onClick = not pl.busy and function()
						root.SelectedSID = pl.sid
						root.SelectedName = pl.name
					end or nil
					local row = UI.Row(g, o)
					local base = row.PaintOver
					row.PaintOver = function(s, w, h)
						base(s, w, h)
						if root.SelectedSID == pl.sid then
							UI.Circle(w - S(30), h / 2, S(12), C.red, 20)
							UI.Icon("check", w - S(30), h / 2, S(14), color_white, S(2))
						elseif pl.busy then
							K.Pill(w - S(14), h / 2 - S(11), "Busy", C.orange, "ZPH.cap", true)
						end
					end
				end
			end
			search.OnChange = function(s)
				root.Query = s:GetText() or ""
				FillPlayers()
			end
			FillPlayers()

			K.Section(sc, "How it works")
			K.HowCard(sc, "The arena", "You both get the chosen weapon and spawn facing each other. Other players can't see you, and you can't hit them.")
			K.HowCard(sc, "Winning", "Kill the other player to win the round. Win the set number of rounds and you take both stakes.")

			challenge.DoClick = function()
				if not root.SelectedSID then return end
				UI.Click()
				ZPH.Send("duel_invite", {
					target = root.SelectedSID, stake = tonumber(stake:GetText()) or 0,
					weaponClass = weaponEntry:GetText(), rounds = tonumber(root.RoundsValue) or 1,
					distance = tonumber(root.DistanceValue) or defaultDistance,
				})
			end
			challenge.Think = function(s)
				s:SetEnabled(root.SelectedSID ~= nil)
				s.Label = root.SelectedName and ("Challenge " .. UI.Trunc(root.SelectedName, "ZPH.mdb", body:GetWide() - S(135))) or "Pick a player"
			end

			timer.Simple(0, function() if IsValid(sc) then sc:GetVBar():SetScroll(saved) end end)
		end

		function root:OnData(action, data)
			if action == "duel_weapons" then
				if data.query == (self.WeaponQuery or "") then
					self.WeaponResults = data.list or {}
					self.WeaponSearching = false
					if self.WeaponPickerRefresh then self.WeaponPickerRefresh() end
				end
				return
			end
			if action == "duel" or action == "players" then
				if IsValid(self.WeaponPickerModal) then
					self.RefreshWhenPickerCloses = true
					return
				end
				self:Refresh()
			end
		end

		root:Refresh()
		ZPH.Send("duel_get")
		-- The server has a short global request throttle; stagger these reads so the player list is not dropped.
		timer.Create(weaponTimer, 0.12, 1, function()
			if IsValid(root) and root.AppId == "duel" then ZPH.Send("duel_weapons_get") end
		end)
		timer.Create(requestTimer, 0.24, 1, function()
			if IsValid(root) and root.AppId == "duel" then ZPH.Send("players_get") end
		end)
		root.OnRemove = function()
			timer.Remove(weaponTimer)
			timer.Remove(requestTimer)
			timer.Remove(searchTimer)
		end
	end,
})

