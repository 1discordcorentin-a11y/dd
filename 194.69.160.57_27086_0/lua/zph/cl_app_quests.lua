-- oink.industries
-- lua source: lua/zph/cl_app_quests.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local function WeaponLabel(cls)
	return ZPH.Cfg.WeaponNames[cls] or cls
end

local function Progress(q)
	local g = ZPH.Goals[q.goal] or {}
	if g.time then return math.floor(q.progress / 60) .. " / " .. math.floor(q.need / 60) .. "min" end
	if g.money then return ZPH.Fmt(q.progress) .. " / " .. ZPH.Fmt(q.need) end
	return q.progress .. " / " .. q.need
end

local function Sub(q)
	local g = ZPH.Goals[q.goal] or {}
	local t = q.kind == "chain" and ("Chain · step " .. q.step) or (q.kind == "weekly" and "Weekly" or "Daily")
	if g.weapon and q.weapon ~= "" then t = t .. " · " .. WeaponLabel(q.weapon) end
	return t
end

-- ===== Форма квесту (superadmin) =====
local function OpenForm(q)
	local m = UI.Modal(ZPH.Screen, q and "Edit Quest" or "New Quest", S(640))
	local b = m.Body
	local st = {
		kind = q and q.kind or "daily", goal = q and q.goal or "kill",
		weapon = q and q.weapon or "",
	}

	local function Row(label)
		local r = vgui.Create("DPanel", b)
		r:Dock(TOP)
		r:SetTall(S(38))
		r:DockMargin(0, 0, 0, S(6))
		r.Paint = function(s, w, h)
			draw.SimpleText(label, "ZPH.sm", 0, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		return r
	end
	local function Place(r, ctl)
		r.PerformLayout = function(s, w, h)
			local cw = math.floor(w * 0.58)
			ctl:SetPos(w - cw, 0)
			ctl:SetSize(cw, h)
		end
	end

	local r1 = Row("Name")
	local title = UI.Entry(r1, "e.g. Kill 10 players")
	title:SetText(q and q.rawtitle or "")
	Place(r1, title)

	local r2 = Row("Type")
	local kindValues = { "daily", "weekly", "chain" }
	local kindIndex = st.kind == "weekly" and 2 or (st.kind == "chain" and 3 or 1)
	local kind = UI.Segment(r2, { "Daily", "Weekly", "Chain" }, kindIndex, function(i)
		st.kind = kindValues[i]
		m.Refresh()
	end)
	Place(r2, kind)

	local r3 = Row("Goal")
	local gnames = {}
	local gidx = 1
	for i, id in ipairs(ZPH.GoalOrder) do
		gnames[i] = ZPH.Goals[id].name
		if id == st.goal then gidx = i end
	end
	local goal = UI.Cycle(r3, gnames, gidx, function(i)
		st.goal = ZPH.GoalOrder[i]
		m.Refresh()
	end)
	Place(r3, goal)

	local r4 = Row("Weapon Class")
	local weapon = UI.Entry(r4, "weapon_crossbow")
	weapon:SetText(st.weapon)
	Place(r4, weapon)

	local r5 = Row("Weapon Preset")
	local pidx = 1
	local pnames = {}
	for i, cls in ipairs(ZPH.Cfg.WeaponPresets) do
		pnames[i] = WeaponLabel(cls)
		if cls == st.weapon then pidx = i end
	end
	local preset = UI.Cycle(r5, pnames, pidx, function(i)
		weapon:SetText(ZPH.Cfg.WeaponPresets[i])
	end)
	Place(r5, preset)

	local r6 = Row("Next Step Title")
	local tnext = UI.Entry(r6, "Play for another 30 minutes")
	tnext:SetText(q and q.title_next or "")
	Place(r6, tnext)

	local r7 = Row("Amount (minutes for playtime)")
	local amount = UI.Entry(r7, "10", true)
	amount:SetText(q and tostring(q.amount) or "")
	Place(r7, amount)

	local r8 = Row("Reward $")
	local reward = UI.Entry(r8, "5000", true)
	reward:SetText(q and tostring(q.baseReward) or "")
	Place(r8, reward)

	local r9 = Row("Bonus per step $")
	local bonus = UI.Entry(r9, "500", true)
	bonus:SetText(q and tostring(q.bonus) or "")
	Place(r9, bonus)

	function m.Refresh()
		local wp = ZPH.Goals[st.goal] and ZPH.Goals[st.goal].weapon
		r4:SetVisible(wp and true or false)
		r5:SetVisible(wp and true or false)
		r6:SetVisible(st.kind == "chain")
		r9:SetVisible(st.kind == "chain")
		b:InvalidateLayout(true)
	end
	m.Refresh()

	local save = UI.Button(b, "Save", function()
		ZPH.Send("quest_save", {
			id = q and q.id or 0, title = title:GetText(), title_next = tnext:GetText(), kind = st.kind,
			goal = st.goal, weapon = weapon:GetText(), amount = tonumber(amount:GetText()) or 0,
			reward = tonumber(reward:GetText()) or 0, bonus = tonumber(bonus:GetText()) or 0,
		})
		m:Close()
	end, C.green)
	save:Dock(BOTTOM)
	save:SetTall(S(44))
end

-- ===== Додаток =====
-- значок і колір для кожного типу мети
local GOAL_LOOK = {
	playtime = { "clock", Color(10, 132, 255) },
	survive = { "shield", Color(48, 209, 88) },
	kill = { "target", Color(255, 69, 58) },
	killnpc = { "target", Color(255, 120, 60) },
	spend = { "cart", Color(255, 159, 10) },
	earn = { "coin", Color(52, 199, 89) },
}

-- Кільце виконаних за сьогодні з галочкою всередині
local function RingArt(frac)
	return function(x, y, w, h)
		local s = math.min(w, h)
		local cx, cy = x + w * 0.56, y + h * 0.5
		local r = s * 0.4
		local th = math.max(S(8), r * 0.22)
		UI.Ring(cx, cy, r, th, Color(255, 255, 255, 50), 0, 360, 48)
		local f = frac()
		if f > 0 then UI.Ring(cx, cy, r, th, color_white, -90, -90 + 360 * f, 48) end
		if f >= 1 then
			UI.Icon("check", cx, cy, r * 0.9, color_white, math.max(3, S(4)))
		else
			draw.SimpleText(math.floor(f * 100) .. "%", "ZPH.xl", cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local KINDS = { "daily", "weekly", "chain" }

ZPH.RegisterApp("quests", {
	name = "Quests", icon = "check", asset = "zph/apps/ios_calendar.png", c1 = Color(255, 176, 50), c2 = Color(235, 105, 25),
	badge = function()
		local d = ZPH.Data.quests
		local n = 0
		if d then
			for _, q in ipairs(d.list) do
				if q.active ~= false and not q.claimed and q.progress >= q.need then n = n + 1 end
			end
		end
		return n
	end,
	build = function(root)
		local K = ZPH.AppKit
		root.Tab = 1
		root.NextPoll = CurTime() + 5

		local hd = UI.Header(root, "Quests", ZPH.Home)
		local plus = UI.IconButton(hd, "plus", function() OpenForm(nil) end, color_white, C.accent)
		plus:SetSize(S(34), S(34))
		plus:SetVisible(false)
		hd.PerformLayout = function(s, w, h) plus:SetPos(w - S(48), S(8)) end

		local list = UI.Scroll(root)
		list:Dock(FILL)
		list:DockMargin(S(16), S(4), S(16), S(6))

		-- скільки квестів вкладки виконано (лише активні сьогодні)
		local function Counts(want)
			local d = ZPH.Data.quests
			local done, total = 0, 0
			for _, q in ipairs(d and d.list or {}) do
				if q.kind == want and q.active ~= false then
					total = total + 1
					if q.claimed or q.progress >= q.need then done = done + 1 end
				end
			end
			return done, total
		end

		local function ResetText()
			local d = ZPH.Data.quests
			if not d or not ZPH.QuestsRecv then return "" end
			if root.Tab == 3 then return "Chains don't reset. Every step pays more." end
			local weekly = root.Tab == 2
			local left = math.max(0, (weekly and d.weeklyResetIn or d.resetIn or 0) - (CurTime() - ZPH.QuestsRecv))
			local hh, mm, ss = math.floor(left / 3600), math.floor(left % 3600 / 60), math.floor(left % 60)
			if weekly then return "New weekly quests in " .. math.floor(hh / 24) .. "d " .. (hh % 24) .. "h " .. mm .. "m" end
			return string.format("New daily quests in %02d:%02d:%02d", hh, mm, ss)
		end

		function root:Rebuild()
			local d = ZPH.Data.quests
			if not d then return end
			plus:SetVisible(d.canEdit)
			local scroll = list:GetVBar():GetScroll()
			list:Clear()
			local want = KINDS[self.Tab] or "daily"

			K.Hero(list, {
				c1 = Color(255, 180, 52), c2 = Color(226, 92, 22),
				label = ({ "TODAY", "THIS WEEK", "CHAINS" })[self.Tab],
				value = function()
					local done, total = Counts(want)
					return done .. " of " .. total .. " done"
				end,
				sub = ResetText,
				art = RingArt(function()
					local done, total = Counts(want)
					return total > 0 and done / total or 0
				end),
			})

			local segWrap = vgui.Create("DPanel", list)
			segWrap:Dock(TOP)
			segWrap:SetTall(S(48))
			segWrap:DockMargin(0, 0, 0, S(14))
			segWrap.Paint = UI.Nop
			local seg = UI.Segment(segWrap, { "Daily", "Weekly", "Chains" }, root.Tab, function(i)
				root.Tab = i
				root:Rebuild()
			end)
			seg.PerformLayout = function(s) s:SetPos(0, 0) s:SetSize(segWrap:GetWide(), segWrap:GetTall()) end
			segWrap.PerformLayout = function() seg:InvalidateLayout(true) end

			local any = false
			for _, q in ipairs(d.list) do
				if q.kind == want then
					any = true
					local done = q.progress >= q.need
					local inactive = q.active == false
					local ready = done and not q.claimed and not inactive
					local look = GOAL_LOOK[q.goal] or { "star", C.accent }
					local card = UI.Card(list, S(168))
					card:Dock(TOP)
					card:DockMargin(0, 0, 0, S(14))
					card.ZPH_Label = q.title
					card.Paint = function(s, w, h)
						draw.RoundedBox(S(20), 0, 0, w, h, C.card)
						if ready then
							draw.RoundedBox(S(20), 0, 0, w, h, K.Alpha(C.green, 30))
						end
						K.Tile(inactive and Color(142, 142, 147) or look[2], look[1])(S(14), S(14), S(40))
						draw.SimpleText(UI.Trunc(q.title, "ZPH.mdb", w - S(180)), "ZPH.mdb", S(66), S(16), inactive and C.sub or C.text)
						draw.SimpleText(UI.Trunc(Sub(q), "ZPH.xs", w - S(180)), "ZPH.xs", S(66), S(40), C.sub)
						K.Pill(w - S(14), S(16), "+" .. ZPH.Fmt(q.reward), q.claimed and C.sub or C.green, "ZPH.xs", true)
						if inactive then K.Pill(w - S(14), S(44), "Not today", C.orange, "ZPH.cap", true) end
						local f = math.Clamp(q.progress / q.need, 0, 1)
						K.Bar(S(14), S(70), w - S(28), S(8), f, done and C.green or look[2])
						draw.SimpleText(Progress(q), "ZPH.xs", S(14), S(84), C.sub)
						if q.claimed then draw.SimpleText("Reward taken", "ZPH.xs", w - S(14), S(84), C.green, TEXT_ALIGN_RIGHT) end
					end

					local claim = UI.Button(card, "", function()
						ZPH.Send("quest_claim", { id = q.id })
					end, ready and C.green or C.card2, "ZPH.mdb")
					claim.Radius = S(14)
					claim.Label = inactive and "Not in today's pool" or (q.claimed and "Done" or (done and ("Claim " .. ZPH.Fmt(q.reward)) or "In progress"))
					claim:SetEnabled(ready)
					local edit = d.canEdit
					claim.PerformLayout = function(s)
						local right = edit and S(104) or 0
						s:SetSize(card:GetWide() - S(28) - right, S(46))
						s:SetPos(S(14), card:GetTall() - S(60))
					end

					if edit then
						local ed = UI.IconButton(card, "edit", function() OpenForm(q) end)
						ed:SetSize(S(46), S(46))
						ed.PerformLayout = function(s) s:SetPos(card:GetWide() - S(14) - S(98), card:GetTall() - S(60)) end
						local del = UI.IconButton(card, "trash", function() ZPH.Send("quest_del", { id = q.id }) end, color_white, C.red)
						del:SetSize(S(46), S(46))
						del.PerformLayout = function(s) s:SetPos(card:GetWide() - S(14) - S(46), card:GetTall() - S(60)) end
					end
				end
			end
			if not any then
				K.Empty(list, "check", "No quests yet", d.canEdit and "Tap + to add the first one." or "Check back later.", C.orange)
			end

			K.Section(list, "How it works")
			K.HowCard(list, "Daily and weekly", "A few quests are picked from the pool every day and every week. Finish one, tap Claim and the reward goes to your wallet.")
			K.HowCard(list, "Chains", "A chain is one quest with steps. Each step you finish unlocks the next one and pays a bit more than the last.")

			list:InvalidateLayout(true)
			list:GetVBar():SetScroll(scroll)
		end

		function root:OnData(action)
			if action == "quests" then
				ZPH.QuestsRecv = CurTime()
				self:Rebuild()
			end
		end

		root.Think = function(s)
			if CurTime() > s.NextPoll then
				s.NextPoll = CurTime() + 5
				ZPH.Send("quests_get")
			end
		end

		ZPH.Send("quests_get")
		if ZPH.Data.quests then root:Rebuild() end
	end,
})

