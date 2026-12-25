-- oink.industries
-- lua source: lua/zph/cl_games_d.lua
-- Ігри телефона, частина 4: Dodge Field, Pong Duel, Echo, Lock Pick, Mini Golf
local GK = ZPH.GameKit
local S = ZPH.S

-- ================= Dodge Field =================
GK.Register("dodge", {
	name = "Dodge Field", accent = Color(255, 90, 170),
	bg = "bg_space2", bg1 = Color(36, 14, 70),
	how = "Your ship follows the cursor. Dodge the pink bullets, collect stars and shields. Flying close to a bullet gives graze points.",
	start = function(G)
		local d = G.d
		d.x, d.y, d.vx = G.w / 2, G.h * 0.75, 0
		d.bullets, d.items, d.trail = {}, {}, {}
		d.patT, d.itemT, d.shield, d.bonus = 1, 3, 0, 0
		d.stars = {}
		for i = 1, 50 do d.stars[i] = { x = math.random() * G.w, y = math.random() * G.h, v = S(20 + math.random(0, 60)) } end
	end,
	update = function(G, dt)
		local d = G.d
		local w, h = G.w, G.h
		local ox = d.x
		d.x = GK.Approach(d.x, math.Clamp(G.mx, S(12), w - S(12)), 14, dt)
		d.y = GK.Approach(d.y, math.Clamp(G.my, S(70), h - S(12)), 14, dt)
		d.vx = (d.x - ox) / math.max(dt, 0.001)
		for _, s in ipairs(d.stars) do
			s.y = s.y + s.v * dt
			if s.y > h then s.y = 0 s.x = math.random() * w end
		end
		table.insert(d.trail, 1, { x = d.x, y = d.y + S(12) })
		if #d.trail > 12 then d.trail[13] = nil end
		local pace = math.min(1, G.ptime / 100)
		-- візерунки куль
		d.patT = d.patT - dt
		if d.patT <= 0 then
			local kind = math.random(4)
			local sp = S(130) + pace * S(110)
			if kind == 1 then
				-- дощ згори
				for i = 1, 6 + math.floor(pace * 6) do
					d.bullets[#d.bullets + 1] = { x = math.random() * w, y = -S(10) - math.random() * S(140), vx = 0, vy = sp * (0.8 + math.random() * 0.4), r = S(6) }
				end
			elseif kind == 2 then
				-- кільце з точки на краю
				local cx, cy = math.random() * w, -S(10)
				local n = 12 + math.floor(pace * 8)
				for i = 1, n do
					local a = math.pi * (i / n)
					d.bullets[#d.bullets + 1] = { x = cx, y = cy, vx = math.cos(a) * sp, vy = math.sin(a) * sp, r = S(5) }
				end
			elseif kind == 3 then
				-- прицільна черга в гравця збоку
				local left = math.random() < 0.5
				local sx, sy = left and -S(10) or w + S(10), S(80) + math.random() * h * 0.5
				local a = math.atan2(d.y - sy, d.x - sx)
				for i = 0, 4 do
					d.bullets[#d.bullets + 1] = { x = sx - math.cos(a) * i * S(26), y = sy - math.sin(a) * i * S(26), vx = math.cos(a) * sp * 1.3, vy = math.sin(a) * sp * 1.3, r = S(5), aimed = true }
				end
			else
				-- спіраль із центру згори
				d.spiral = { t = 0, n = 0, a = math.random() * 6 }
			end
			d.patT = math.max(0.7, 2.0 - pace * 1.2)
		end
		if d.spiral then
			local sp = d.spiral
			sp.t = sp.t + dt
			while sp.t > 0.06 and sp.n < 24 do
				sp.t = sp.t - 0.06
				sp.n = sp.n + 1
				local a = sp.a + sp.n * 0.5
				local spd = S(140) + pace * S(60)
				d.bullets[#d.bullets + 1] = { x = w / 2, y = S(60), vx = math.cos(a) * spd, vy = math.abs(math.sin(a)) * spd + S(30), r = S(5) }
			end
			if sp.n >= 24 then d.spiral = nil end
		end
		d.itemT = d.itemT - dt
		if d.itemT <= 0 then
			d.items[#d.items + 1] = { x = S(30) + math.random() * (w - S(60)), y = -S(20), kind = math.random() < 0.2 and "shield" or "star" }
			d.itemT = 2.2 + math.random() * 1.5
		end
		local pr = S(9)
		for i = #d.bullets, 1, -1 do
			local b = d.bullets[i]
			b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
			if b.x < -S(40) or b.x > w + S(40) or b.y > h + S(40) or b.y < -S(200) then
				table.remove(d.bullets, i)
			else
				local d2 = GK.Dist2(b.x, b.y, d.x, d.y)
				if d2 < (pr + b.r * 0.8) ^ 2 then
					table.remove(d.bullets, i)
					if d.shield > 0 then
						d.shield = 0
						G:Wave(d.x, d.y, Color(120, 220, 255), S(70))
						G:Burst(d.x, d.y, Color(120, 220, 255), 20, S(260), S(4))
						G:Sfx("hit", 0.45, 130)
						G:Shake(S(6))
					else
						G:Burst(d.x, d.y, Color(255, 120, 200), 50, S(380), S(5))
						G:Burst(d.x, d.y, color_white, 20, S(260), S(3))
						G:Flash(Color(255, 90, 170), 0.5)
						G:Shake(S(16))
						G:Sfx("boom", 0.55)
						d.dead = true
						G:Over()
						return
					end
				elseif d2 < (pr + b.r + S(14)) ^ 2 and not b.grazed then
					b.grazed = true
					d.bonus = d.bonus + 2
					G:Burst(b.x, b.y, color_white, 4, S(100), S(2))
					G:Sfx("tick", 0.25, 150)
				end
			end
		end
		for i = #d.items, 1, -1 do
			local it = d.items[i]
			it.y = it.y + S(90) * dt
			if GK.Dist2(it.x, it.y, d.x, d.y) < (pr + S(14)) ^ 2 then
				table.remove(d.items, i)
				if it.kind == "star" then
					d.bonus = d.bonus + 25
					G:Float(it.x, it.y, "+25", Color(255, 230, 90))
					G:Burst(it.x, it.y, Color(255, 230, 90), 14, S(200), S(3))
					G:Sfx("coin", 0.45)
				else
					d.shield = 1
					G:Float(it.x, it.y, "Shield!", Color(120, 220, 255))
					G:Sfx("power", 0.4)
				end
			elseif it.y > h + S(30) then table.remove(d.items, i) end
		end
		G.score = math.floor(G.ptime * 10) + d.bonus
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.stars then return end
		for _, s in ipairs(d.stars) do GK.Rect(s.x, s.y, S(1.5), S(2) + s.v / S(25), color_white, 0.12 + s.v / S(300)) end
		for _, it in ipairs(d.items) do
			if it.kind == "star" then
				GK.Glow(it.x, it.y, S(9), Color(255, 220, 90), 0.8)
				GK.Spr("star_gold", it.x, it.y, S(30), S(30), G.t * 90)
			else
				GK.Spr("bubble", it.x, it.y, S(30), S(30))
				GK.Text("S", 13, it.x, it.y, Color(150, 230, 255), nil, nil, nil, "b")
			end
		end
		for _, b in ipairs(d.bullets) do
			GK.Spr("orb", b.x, b.y, b.r * 4.2, b.r * 4.2, 0, b.aimed and Color(255, 150, 70) or Color(255, 80, 170))
		end
		if d.dead then return end
		for i, t in ipairs(d.trail) do
			GK.Disc(t.x + (math.random() - 0.5) * S(3), t.y + i * S(3), S(5) * (1 - i / 13), GK.LerpCol(i / 12, Color(255, 240, 170), Color(255, 90, 60)), 1 - i / 12, 8)
		end
		local tilt = math.Clamp(d.vx / S(900), -1, 1) * 25
		GK.Spr("ship", d.x, d.y, S(38), S(38), tilt)
		if d.shield > 0 then GK.Spr("bubble", d.x, d.y, S(50), S(50), 0, nil, 0.75 + 0.2 * math.sin(G.t * 6)) end
	end,
})

-- ================= Pong Duel =================
local PONG_TO = 7
local function PongServe(G, toPlayer)
	local d = G.d
	d.bx, d.by = G.w / 2, G.h / 2 + S(20)
	local a = math.rad((toPlayer and 90 or -90) + math.random(-30, 30))
	d.sp = S(300)
	d.bvx, d.bvy = math.cos(a) * d.sp, math.sin(a) * d.sp
	d.serveT = G.t + 0.7
	d.trail = {}
end

GK.Register("pong", {
	name = "Pong Duel", accent = Color(255, 230, 90), accentInk = Color(50, 40, 0), hud = false,
	bg = "bg_table", bg1 = Color(20, 22, 30), winText = "Match won!", overText = "Match lost",
	how = "Move your paddle (bottom) with the cursor. Hit the ball near the paddle edge to curve it. First to 7 points wins.",
	start = function(G)
		local d = G.d
		d.me, d.bot = 0, 0
		d.px, d.ax = G.w / 2, G.w / 2
		d.pw = S(90)
		PongServe(G, true)
	end,
	update = function(G, dt)
		local d = G.d
		local w, h = G.w, G.h
		d.px = GK.Approach(d.px, math.Clamp(G.mx, d.pw / 2, w - d.pw / 2), 20, dt)
		-- бот стежить за м'ячем з обмеженою швидкістю і похибкою
		local err = math.sin(G.t * 1.3) * S(24)
		local target = d.bvy < 0 and d.bx + err or w / 2
		local botSpeed = S(260) + (d.me - d.bot) * S(18)
		d.ax = d.ax + math.Clamp(target - d.ax, -botSpeed * dt, botSpeed * dt)
		d.ax = math.Clamp(d.ax, d.pw / 2, w - d.pw / 2)
		if G.t < d.serveT then return end
		d.bx, d.by = d.bx + d.bvx * dt, d.by + d.bvy * dt
		local r = S(8)
		if d.bx < r then d.bx, d.bvx = r, math.abs(d.bvx) G:Sfx("tick", 0.3) end
		if d.bx > w - r then d.bx, d.bvx = w - r, -math.abs(d.bvx) G:Sfx("tick", 0.3) end
		local py, ay = h - S(40), S(84)
		local function Hit(px, dir)
			-- dir = -1: м'яч летить угору, 1 - униз; край ракетки дає більший кут
			local off = math.Clamp((d.bx - px) / (d.pw / 2), -1, 1)
			d.sp = math.min(S(720), d.sp + S(22))
			local a = math.rad(off * 55)
			d.bvx, d.bvy = math.sin(a) * d.sp, dir * math.cos(a) * d.sp
			G:Burst(d.bx, d.by, Color(255, 230, 90), 8, S(160), S(3))
			G:Sfx("blip", 0.4, 90 + math.random(0, 20))
			G:Shake(S(2))
		end
		if d.bvy > 0 and d.by + r >= py and d.by < py + S(14) and math.abs(d.bx - d.px) < d.pw / 2 + r then
			d.by = py - r
			Hit(d.px, -1)
			d.hitMe = G.t
		end
		if d.bvy < 0 and d.by - r <= ay + S(12) and d.by > ay - S(4) and math.abs(d.bx - d.ax) < d.pw / 2 + r then
			d.by = ay + S(12) + r
			Hit(d.ax, 1)
			d.hitBot = G.t
		end
		table.insert(d.trail, 1, { x = d.bx, y = d.by })
		if #d.trail > 10 then d.trail[11] = nil end
		if d.by < -r or d.by > h + r then
			local mine = d.by < 0
			if mine then d.me = d.me + 1 else d.bot = d.bot + 1 end
			d.goalT, d.goalMine = G.t, mine
			G:Flash(mine and Color(120, 255, 160) or Color(255, 80, 80), 0.3)
			G:Sfx(mine and "coin" or "hit", 0.5)
			G:Burst(math.Clamp(d.bx, 0, w), mine and 0 or h, mine and Color(120, 255, 160) or Color(255, 80, 80), 30, S(320), S(4))
			G.score = d.me * 100
			if d.me >= PONG_TO then
				G.score = d.me * 100 + 500 - d.bot * 50
				G:Confetti(w / 2, h / 2, 80)
				G:Over(true)
				return
			elseif d.bot >= PONG_TO then
				G:Over()
				return
			end
			PongServe(G, not mine)
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.me then return end
		-- розмітка тенісного стола і сітка поперек
		local m = S(6)
		surface.SetDrawColor(255, 255, 255, 220)
		surface.DrawOutlinedRect(m, S(54), w - m * 2, h - S(54) - m, S(3))
		GK.Rect(w / 2 - S(1), S(54), S(2), h - S(54) - m, color_white, 0.55)
		local ny = h / 2 + S(20)
		GK.Rect(0, ny + S(3), w, S(8), color_black, 0.25)
		GK.Rect(0, ny - S(3), w, S(6), Color(30, 32, 40), 0.9)
		GK.Rect(0, ny - S(4), w, S(2), color_white, 0.9)
		local gk = d.goalT and math.max(0, 1 - (G.t - d.goalT) / 0.5) or 0
		GK.Text(tostring(d.bot), 64, w / 2, h / 2 - S(50), Color(255, 255, 255, 60 + (not d.goalMine and gk * 190 or 0)), nil, nil, 1 + (not d.goalMine and gk * 0.3 or 0))
		GK.Text(tostring(d.me), 64, w / 2, h / 2 + S(90), Color(255, 255, 255, 60 + (d.goalMine and gk * 190 or 0)), nil, nil, 1 + (d.goalMine and gk * 0.3 or 0))
		GK.Text("Bot", 14, S(16), S(70), Color(255, 255, 255, 150), TEXT_ALIGN_LEFT, nil, nil, "s")
		GK.Text("You", 14, S(16), h - S(18), Color(255, 255, 255, 150), TEXT_ALIGN_LEFT, nil, nil, "s")
		local py, ay = h - S(40), S(84)
		local hm = d.hitMe and math.max(0, 1 - (G.t - d.hitMe) / 0.2) or 0
		local hb = d.hitBot and math.max(0, 1 - (G.t - d.hitBot) / 0.2) or 0
		GK.Shadow(d.px + S(3), py + S(16), d.pw * 1.05, S(12), 0.45)
		GK.Spr("bat_red", d.px, py + S(7) + hm * S(4), d.pw + S(12), S(24))
		GK.Shadow(d.ax + S(3), ay + S(16), d.pw * 1.05, S(12), 0.45)
		GK.Spr("bat_black", d.ax, ay + S(7) - hb * S(4), d.pw + S(12), S(24))
		if G.t < d.serveT then
			local k = (d.serveT - G.t) / 0.7
			GK.Ring(d.bx, d.by, S(8) + k * S(30), S(2), color_white, 1 - k)
		end
		for i, t in ipairs(d.trail) do GK.Disc(t.x, t.y, S(7) * (1 - i / 11), color_white, 0.2 * (1 - i / 10), 10) end
		GK.Shadow(d.bx + S(5), d.by + S(9), S(16), S(7), 0.45)
		GK.Spr("ball_pp", d.bx, d.by, S(17), S(17))
	end,
})

-- ================= Echo =================
local PADS = { Color(60, 220, 120), Color(255, 80, 80), Color(70, 150, 255), Color(255, 210, 60) }

GK.Register("echo", {
	name = "Echo", accent = Color(255, 210, 60), accentInk = Color(50, 40, 0), noIntro = true,
	bg = "bg_slate", bg1 = Color(40, 40, 60), scoreName = "Rounds",
	how = "Watch the pads light up, then repeat the same sequence by tapping them. Every round adds one more step.",
	scoreText = function(G) return "Round " .. (#(G.d.seq or {})) end,
	start = function(G)
		local d = G.d
		d.seq, d.lit = {}, {}
		d.mode, d.waitT = "pause", G.t + 0.6
		d.add = true
	end,
	press = function(G, x, y)
		local d = G.d
		if d.mode ~= "input" or not d.padAt then return end
		local p = d.padAt(x, y)
		if not p then return end
		d.lit[p] = G.t
		d.pressPad = p
		if d.seq[d.idx] == p then
			G:Sfx("note" .. p, 0.55)
			d.idx = d.idx + 1
			if d.idx > #d.seq then
				G.score = #d.seq
				G:Add(0)
				d.mode, d.waitT, d.add = "pause", G.t + 0.8, true
				d.okT = G.t
				G:Wave(d.cx, d.cy, color_white, d.R * 1.2, 0.5, S(6))
			end
		else
			d.failPad = p
			G:Sfx("lose", 0.45)
			G:Flash(Color(255, 60, 60), 0.4)
			G:Shake(S(10))
			G:Over()
		end
	end,
	update = function(G, dt)
		local d = G.d
		if d.mode == "pause" and G.t >= d.waitT then
			if d.add then
				d.seq[#d.seq + 1] = math.random(4)
				d.add = false
			end
			d.mode, d.showI, d.showT = "show", 1, G.t
		elseif d.mode == "show" then
			-- темп пришвидшується з кожним раундом
			local step = math.max(0.28, 0.65 - #d.seq * 0.025)
			local i = math.floor((G.t - d.showT) / step) + 1
			if i ~= d.lastShow and i <= #d.seq then
				d.lastShow = i
				local p = d.seq[i]
				d.lit[p] = G.t
				G:Sfx("note" .. p, 0.5)
			end
			if i > #d.seq + 0 and G.t - d.showT > #d.seq * step + 0.2 then
				d.mode, d.idx, d.lastShow = "input", 1, nil
			end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.seq then return end
		local R = math.min(w * 0.42, (h - S(170)) * 0.42)
		local cx, cy = w / 2, S(100) + (h - S(100)) / 2
		d.R, d.cx, d.cy = R, cx, cy
		d.padAt = function(x, y)
			local dist = math.sqrt(GK.Dist2(x, y, cx, cy))
			if dist < R * 0.42 or dist > R then return end
			local a = (math.deg(math.atan2(y - cy, x - cx)) + 360) % 360
			if a >= 180 and a < 270 then return 1 elseif a >= 270 then return 2 elseif a < 90 then return 3 else return 4 end
		end
		local ok = d.okT and math.max(0, 1 - (G.t - d.okT) / 0.5) or 0
		local sz = R * 512 / 230
		GK.Shadow(cx, cy + R * 0.95, R * 2.3, R * 0.5, 0.6)
		GK.Spr("echo_base", cx, cy, sz, sz)
		for p = 1, 4 do
			local lit = d.lit[p] and math.max(0, 1 - (G.t - d.lit[p]) / 0.35) or 0
			if lit > 0 then
				local mid = math.rad(({ 225, 315, 45, 135 })[p])
				GK.Glow(cx + math.cos(mid) * R * 0.7, cy + math.sin(mid) * R * 0.7, R * 0.32, PADS[p], lit * 1.6)
				GK.Spr("echo_lit" .. p, cx, cy, sz, sz, 0, nil, lit)
			end
			if d.failPad == p and math.sin(G.t * 20) > 0 then GK.Spr("echo_lit" .. p, cx, cy, sz, sz, 0, Color(255, 255, 255)) end
		end
		local label = d.mode == "show" and "Watch" or (d.mode == "input" and "Your turn" or (#d.seq == 0 and "Get ready" or "Nice!"))
		GK.Text(tostring(math.max(1, #d.seq + (d.add and 1 or 0))), 40, cx, cy - S(10), color_white, nil, nil, 1 + ok * 0.3)
		GK.Text(label, 14, cx, cy + S(24), Color(255, 255, 255, 170), nil, nil, nil, "s")
		if d.mode == "input" then
			local n = #d.seq
			local dw = math.min(S(16), (w - S(40)) / math.max(1, n))
			for i = 1, n do
				GK.Disc(cx - (n - 1) * dw / 2 + (i - 1) * dw, cy + R + S(28), S(4), i < d.idx and PADS[d.seq[i]] or Color(255, 255, 255, 60), 1, 10)
			end
		end
	end,
})

-- ================= Lock Pick =================
local function LockNewDot(G)
	local d = G.d
	-- нова мітка попереду голки, не надто близько
	local off = 50 + math.random() * 200
	d.dot = (d.ang + d.dir * off) % 360
	d.dotT = G.t
	d.passed = false
end

local function LockLevel(G)
	local d = G.d
	d.left = 3 + d.level
	d.speed = 110 + d.level * 14
	d.unlockT = nil
	LockNewDot(G)
end

local function AngDiff(a, b) return math.NormalizeAngle(a - b) end

GK.Register("lock", {
	name = "Lock Pick", accent = Color(255, 170, 60), accentInk = Color(60, 30, 0),
	bg = "bg_lock", bg1 = Color(255, 140, 70),
	how = "Tap at the moment the needle crosses the yellow dot. The needle turns around after every hit. Miss or let it slip past and the pick breaks.",
	start = function(G)
		local d = G.d
		d.level, d.ang, d.dir = 1, -90, 1
		LockLevel(G)
	end,
	press = function(G)
		local d = G.d
		if d.unlockT then return end
		local diff = math.abs(AngDiff(d.ang, d.dot))
		if diff <= 13 then
			d.left = d.left - 1
			G:Add(1)
			local a = math.rad(d.dot)
			local px, py = d.cx + math.cos(a) * d.R, d.cy + math.sin(a) * d.R
			G:Burst(px, py, Color(255, 230, 90), 14, S(220), S(4))
			G:Wave(px, py, color_white, S(40))
			G:Sfx("blip", 0.5, 100 + (3 + d.level - d.left) * 5)
			d.hitT = G.t
			d.dir = -d.dir
			if d.left <= 0 then
				d.unlockT = G.t
				G:Add(5 * d.level, d.cx, d.cy - S(30), Color(255, 255, 255))
				G:Sfx("win", 0.45)
				G:Confetti(d.cx, d.cy, 40)
			else
				LockNewDot(G)
			end
		else
			d.failT = G.t
			G:Sfx("hit", 0.55)
			G:Shake(S(14))
			G:Flash(Color(255, 40, 40), 0.35)
			G:Over()
		end
	end,
	update = function(G, dt)
		local d = G.d
		if d.unlockT then
			if G.t - d.unlockT > 1.1 then
				d.level = d.level + 1
				LockLevel(G)
			end
			return
		end
		local prev = AngDiff(d.ang, d.dot) * d.dir
		d.ang = (d.ang + d.dir * d.speed * dt) % 360
		local now = AngDiff(d.ang, d.dot) * d.dir
		-- голка проскочила мітку
		if prev <= 13 and now > 13 and prev > -60 then
			d.failT = G.t
			G:Sfx("hit", 0.55)
			G:Shake(S(14))
			G:Flash(Color(255, 40, 40), 0.35)
			G:Over()
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.level then return end
		local R = math.min(w * 0.33, (h - S(230)) * 0.33)
		local cx, cy = w / 2, S(150) + (h - S(150)) * 0.48
		d.R, d.cx, d.cy = R, cx, cy
		local k = R / 84
		-- дужка виїжджає з корпусу, коли рівень пройдено
		local un = d.unlockT and GK.OutBack(math.min(1, (G.t - d.unlockT) / 0.4)) or 0
		GK.SprUV("shackle", cx - 90 * k, cy - 116 * k + 40 * k - 160 * k - un * 36 * k, 180 * k, 160 * k, 0, 0, 1, 1)
		GK.SprUV("padlock", cx - 128 * k, cy - 120 * k, 256 * k, 240 * k, 0, 0, 1, 1)
		local hk = d.hitT and math.max(0, 1 - (G.t - d.hitT) / 0.2) or 0
		GK.Text(tostring(math.max(0, d.left)), 44, cx, cy - S(2), Color(70, 45, 12), nil, nil, 1 + hk * 0.25, nil, false)
		GK.Text("Level " .. d.level, 16, cx, cy + 128 * k + S(18), Color(255, 255, 255, 200), nil, nil, nil, "s")
		if not d.unlockT then
			local a = math.rad(d.dot)
			local pk = GK.OutBack(math.min(1, (G.t - d.dotT) / 0.25))
			local px, py = cx + math.cos(a) * R, cy + math.sin(a) * R
			GK.Glow(px, py, S(9) * pk, Color(255, 215, 80), 1.3)
			GK.Spr("coin", px, py, S(20) * pk, S(20) * pk)
		end
		local na = math.rad(d.ang)
		local fail = d.failT and (math.sin(G.t * 30) > 0 and 1 or 0.35) or 1
		local x1, y1 = cx + math.cos(na) * (R - S(15)), cy + math.sin(na) * (R - S(15))
		local x2, y2 = cx + math.cos(na) * (R + S(15)), cy + math.sin(na) * (R + S(15))
		GK.Line(x1 + S(2), y1 + S(3), x2 + S(2), y2 + S(3), S(7), color_black, 0.35)
		GK.Line(x1, y1, x2, y2, S(7), d.failT and Color(255, 90, 90) or Color(205, 210, 220), fail)
		GK.Line(x1, y1, x2, y2, S(2), color_white, 0.7 * fail)
	end,
})

-- ================= Mini Golf =================
-- Лунки в частках ігрового поля (0..1): старт, лунка, пар, стіни, пісок, вода, рухома планка
local HOLES = {
	{ start = { 0.5, 0.85 }, hole = { 0.5, 0.15 }, par = 2, walls = {} },
	{ start = { 0.5, 0.88 }, hole = { 0.5, 0.12 }, par = 3, walls = { { 0.18, 0.48, 0.64, 0.05 } } },
	{ start = { 0.2, 0.86 }, hole = { 0.2, 0.14 }, par = 3, walls = { { 0, 0.47, 0.66, 0.05 } } },
	{ start = { 0.82, 0.88 }, hole = { 0.82, 0.12 }, par = 4, walls = { { 0, 0.34, 0.66, 0.05 }, { 0.34, 0.64, 0.66, 0.05 } } },
	{ start = { 0.5, 0.88 }, hole = { 0.5, 0.12 }, par = 3, walls = { { 0.38, 0.42, 0.24, 0.16 } }, sand = { { 0.08, 0.18, 0.84, 0.12 } } },
	{ start = { 0.5, 0.9 }, hole = { 0.5, 0.1 }, par = 3, walls = {}, water = { { 0, 0.44, 0.38, 0.12 }, { 0.62, 0.44, 0.38, 0.12 } }, mover = { 0.3, 0.25, 0.4, 0.04 } },
}

local function GolfLoad(G)
	local d = G.d
	local L = HOLES[d.hole]
	d.L = L
	d.strokes, d.sunk = 0, nil
	d.bx, d.by, d.vx, d.vy = L.start[1], L.start[2], 0, 0
	d.safeX, d.safeY = d.bx, d.by
	d.holeT = G.t
end

GK.Register("golf", {
	name = "Mini Golf", accent = Color(255, 90, 90), noIntro = true,
	bg = "bg_lawn", bg1 = Color(40, 120, 70), winText = "Course complete!",
	how = "Press and drag back from anywhere, then release to putt: the longer the drag, the harder the shot. Sink the ball in as few strokes as you can. 6 holes.",
	scoreText = function(G) return "Hole " .. (G.d.hole or 1) .. " / " .. #HOLES end,
	start = function(G)
		G.d.hole = 1
		G.d.total = 0
		GolfLoad(G)
	end,
	press = function(G, x, y)
		local d = G.d
		if d.sunk or d.moving then return end
		d.aim = { x = x, y = y }
	end,
	release = function(G, x, y)
		local d = G.d
		local aim = d.aim
		d.aim = nil
		if not aim or d.sunk or d.moving or not d.area then return end
		local dx, dy = aim.x - x, aim.y - y
		local len = math.sqrt(dx * dx + dy * dy)
		if len < S(8) then return end
		local power = math.min(len, S(160)) / S(160)
		local A = d.area
		-- швидкість у частках поля за секунду, окремо по x і y через неквадратне поле
		d.vx = dx / len * power * 1.9 * (A.h / A.w)
		d.vy = dy / len * power * 1.9
		d.strokes = d.strokes + 1
		d.safeX, d.safeY = d.bx, d.by
		G:Sfx("thud", 0.3 + power * 0.3, 140 - power * 30)
		d.moving = true
	end,
	update = function(G, dt)
		local d = G.d
		local L = d.L
		if L.mover then
			L.mover[1] = 0.3 + math.sin(G.t * 1.6) * 0.28
		end
		if d.sunk then
			if G.t - d.sunk > 1.2 then
				d.total = d.total + d.strokes
				if d.hole >= #HOLES then
					G:Confetti(G.w / 2, G.h / 2, 80)
					G:Over(true)
				else
					d.hole = d.hole + 1
					GolfLoad(G)
				end
			end
			return
		end
		if not d.moving or not d.area then return end
		local A = d.area
		local rx, ry = S(7) / A.w, S(7) / A.h
		-- кроки фізики дрібніші, щоб м'яч не проходив крізь стіни
		local steps = 4
		for _ = 1, steps do
			local sdt = dt / steps
			d.bx, d.by = d.bx + d.vx * sdt, d.by + d.vy * sdt
			local inSand = false
			for _, s in ipairs(L.sand or {}) do
				if d.bx > s[1] and d.bx < s[1] + s[3] and d.by > s[2] and d.by < s[2] + s[4] then inSand = true end
			end
			local fr = inSand and 3.6 or 1.15
			d.vx, d.vy = d.vx * (1 - fr * sdt), d.vy * (1 - fr * sdt)
			local function Bounce(x, y, w, h)
				-- у пікселях, щоб кола правильно відбивались від прямокутників
				local px, py = d.bx * A.w, d.by * A.h
				local hit, nx, ny = GK.CircleRect(px, py, S(7), x * A.w, y * A.h, w * A.w, h * A.h)
				if hit then
					local ddx, ddy = px - nx, py - ny
					if math.abs(ddx) > math.abs(ddy) then
						d.vx = (ddx > 0 and 1 or -1) * math.abs(d.vx) * 0.8
						d.bx = (nx + (ddx > 0 and S(7.5) or -S(7.5))) / A.w
					else
						d.vy = (ddy > 0 and 1 or -1) * math.abs(d.vy) * 0.8
						d.by = (ny + (ddy > 0 and S(7.5) or -S(7.5))) / A.h
					end
					G:Sfx("tick", 0.3, 90)
				end
			end
			if d.bx < rx then d.bx, d.vx = rx, math.abs(d.vx) * 0.8 G:Sfx("tick", 0.25) end
			if d.bx > 1 - rx then d.bx, d.vx = 1 - rx, -math.abs(d.vx) * 0.8 G:Sfx("tick", 0.25) end
			if d.by < ry then d.by, d.vy = ry, math.abs(d.vy) * 0.8 G:Sfx("tick", 0.25) end
			if d.by > 1 - ry then d.by, d.vy = 1 - ry, -math.abs(d.vy) * 0.8 G:Sfx("tick", 0.25) end
			for _, wl in ipairs(L.walls) do Bounce(wl[1], wl[2], wl[3], wl[4]) end
			if L.mover then Bounce(L.mover[1], L.mover[2], L.mover[3], L.mover[4]) end
		end
		for _, wt in ipairs(L.water or {}) do
			if d.bx > wt[1] and d.bx < wt[1] + wt[3] and d.by > wt[2] and d.by < wt[2] + wt[4] then
				-- вода: штраф і назад на місце удару
				G:Burst(d.bx * A.w + A.x, d.by * A.h + A.y, Color(120, 200, 255), 20, S(200), S(4))
				G:Wave(d.bx * A.w + A.x, d.by * A.h + A.y, Color(200, 240, 255), S(40))
				G:Sfx("swoosh", 0.4, 70)
				G:Float(d.bx * A.w + A.x, d.by * A.h + A.y, "Splash! +1", Color(160, 220, 255))
				d.strokes = d.strokes + 1
				d.bx, d.by, d.vx, d.vy = d.safeX, d.safeY, 0, 0
				d.moving = false
				return
			end
		end
		local hx, hy = L.hole[1] * A.w, L.hole[2] * A.h
		local px, py = d.bx * A.w, d.by * A.h
		local spd = math.sqrt((d.vx * A.w) ^ 2 + (d.vy * A.h) ^ 2)
		if GK.Dist2(px, py, hx, hy) < S(11) ^ 2 and spd < S(420) then
			d.sunk = G.t
			d.moving = false
			local name = d.strokes == 1 and "Hole in one!" or (d.strokes < L.par and "Birdie!" or (d.strokes == L.par and "Par" or "Bogey"))
			local pts = math.max(50, 400 - (d.strokes - L.par) * 80 - (d.strokes - 1) * 20)
			G:Add(pts, hx + A.x, hy + A.y - S(20), Color(255, 230, 90))
			G:Float(A.x + A.w / 2, A.y + A.h / 2, name, color_white, 34)
			G:Burst(hx + A.x, hy + A.y, Color(255, 255, 255), 20, S(200), S(4))
			if d.strokes == 1 then G:Confetti(hx + A.x, hy + A.y, 60) end
			G:Sfx(d.strokes <= L.par and "win" or "coin", 0.45)
			return
		end
		if spd < S(6) then
			d.vx, d.vy = 0, 0
			d.moving = false
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.L then return end
		local L = d.L
		local A = { x = S(14), y = S(96), w = w - S(28), h = h - S(116) }
		d.area = A
		local k = GK.OutCubic((G.t - d.holeT) / 0.4)
		GK.Text(string.format("Par %d, strokes %d", L.par, d.strokes), 15, w / 2, S(76), Color(255, 255, 255, 210), nil, nil, nil, "s")
		GK.Push(A.x + A.w / 2, A.y + A.h / 2, 0, 0.9 + k * 0.1)
		GK.Push(-A.w / 2, -A.h / 2)
		-- поле: дерев'яний бортик, газон зі смугами косарки
		GK.Shadow(A.w / 2, A.h + S(10), A.w * 1.1, S(40), 0.6)
		GK.TileRect("wood_beam", -S(8), -S(8), A.w + S(16), A.h + S(16), S(40), S(40), 0, 0)
		GK.TileRect("turf", 0, 0, A.w, A.h, S(150), S(150), 0, 0)
		for i = 0, 9, 2 do GK.Rect(0, A.h * i / 10, A.w, A.h / 10, Color(255, 255, 255), 0.06) end
		GK.Rect(0, 0, A.w, S(6), color_black, 0.18)
		for _, s in ipairs(L.sand or {}) do GK.TileRect("sand", s[1] * A.w, s[2] * A.h, s[3] * A.w, s[4] * A.h, S(90), S(90), 0, 0) end
		for _, wt in ipairs(L.water or {}) do
			GK.TileRect("water", wt[1] * A.w, wt[2] * A.h, wt[3] * A.w, wt[4] * A.h, S(90), S(90), G.t * S(12), G.t * S(4))
			GK.Rect(wt[1] * A.w, wt[2] * A.h, wt[3] * A.w, S(4), color_black, 0.25)
		end
		local function Beam(x, y, bw, bh, col)
			GK.Rect(x + S(2), y + bh, bw, S(4), color_black, 0.3)
			GK.TileRect("wood_beam", x, y, bw, bh, S(40), S(40), 0, 0, col)
			GK.Rect(x, y, bw, S(2), color_white, 0.25)
		end
		for _, wl in ipairs(L.walls) do Beam(wl[1] * A.w, wl[2] * A.h, wl[3] * A.w, wl[4] * A.h) end
		if L.mover then
			local m = L.mover
			Beam(m[1] * A.w, m[2] * A.h, m[3] * A.w, m[4] * A.h, Color(255, 150, 120))
		end
		local hx, hy = L.hole[1] * A.w, L.hole[2] * A.h
		GK.Spr("cup", hx, hy, S(26), S(26))
		local fs = S(60) / 64
		GK.Spr("flag", hx + 12 * fs, hy - 26 * fs, 64 * fs, 64 * fs, math.sin(G.t * 2) * 2)
		local bx, by = d.bx * A.w, d.by * A.h
		local sink = d.sunk and math.min(1, (G.t - d.sunk) / 0.3) or 0
		if d.sunk then bx, by = Lerp(sink, bx, hx), Lerp(sink, by, hy) end
		if d.aim and G.down and not d.moving then
			local dx, dy = d.aim.x - G.mx, d.aim.y - G.my
			local len = math.sqrt(dx * dx + dy * dy)
			if len > S(8) then
				local p = math.min(len, S(160)) / S(160)
				local col = GK.LerpCol(p, Color(255, 255, 255), Color(255, 80, 80))
				for i = 1, 10 do
					local t = i / 10 * p * S(150)
					GK.Disc(bx + dx / len * t, by + dy / len * t, S(3) * (1 - i / 14), col, 1 - i / 12, 8)
				end
				GK.Ring(bx, by, S(16) + p * S(10), S(3), col, 0.85, -90, -90 + 360 * p)
			end
		end
		if sink < 1 then
			GK.Shadow(bx + S(3), by + S(5), S(16) * (1 - sink), S(7) * (1 - sink), 0.5)
			GK.Spr("ball_golf", bx, by, S(16) * (1 - sink * 0.7), S(16) * (1 - sink * 0.7))
		end
		GK.Pop()
		GK.Pop()
	end,
})

