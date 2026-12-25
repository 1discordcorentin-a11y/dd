-- oink.industries
-- lua source: lua/zph/cl_games_b.lua
-- Ігри телефона, частина 2: Fruit Slice, Orbit Defender, Bonk!, Memory Cards, Beat Tiles
local GK = ZPH.GameKit
local S = ZPH.S

-- відстань від точки до відрізка (для леза і пострілів)
local function SegDist2(px, py, ax, ay, bx, by)
	local dx, dy = bx - ax, by - ay
	local l2 = dx * dx + dy * dy
	local t = l2 > 0 and math.Clamp(((px - ax) * dx + (py - ay) * dy) / l2, 0, 1) or 0
	local cx, cy = ax + dx * t, ay + dy * t
	return (px - cx) ^ 2 + (py - cy) ^ 2
end

-- півкруг (для розрізаних фруктів), центр у (0,0), пласка сторона вздовж осі X
local function HalfDisc(r, col, am)
	local pts = {}
	for i = 0, 14 do
		local a = math.pi * i / 14
		pts[#pts + 1] = { x = math.cos(a) * r, y = math.sin(a) * r }
	end
	GK.Poly(pts, col, am)
end

-- ================= Fruit Slice =================
local FRUITS = {
	{ kind = "watermelon", rx = 58, rind = Color(60, 170, 70), flesh = Color(255, 80, 90), r = 26 }, -- кавун
	{ kind = "orange", rx = 50, rind = Color(255, 150, 30), flesh = Color(255, 200, 90), r = 20 }, -- апельсин
	{ kind = "apple", rx = 50, rind = Color(220, 40, 50), flesh = Color(255, 240, 200), r = 19 }, -- яблуко
	{ kind = "lemon", rx = 54, rind = Color(250, 220, 50), flesh = Color(255, 250, 170), r = 18 }, -- лимон
	{ kind = "kiwi", rx = 52, rind = Color(130, 90, 50), flesh = Color(140, 220, 80), r = 17 }, -- ківі
	{ kind = "plum", rx = 46, rind = Color(130, 50, 160), flesh = Color(240, 200, 120), r = 17 }, -- слива
}

GK.Register("slice", {
	name = "Fruit Slice", accent = Color(255, 90, 100),
	bg = "bg_board",
	bg1 = Color(70, 45, 30), bg2 = Color(30, 18, 12),
	how = "Hold and swipe to slice flying fruit. Cut several in one swipe for a combo. Missing 3 fruits or hitting a bomb ends the game.",
	start = function(G)
		local d = G.d
		d.items, d.halves, d.splats, d.blade = {}, {}, {}, {}
		d.lives, d.spawnT, d.wave = 3, 0.6, 0
		d.swipeCount, d.swipeT = 0, -1
	end,
	press = function(G, x, y)
		local d = G.d
		d.blade = { { x = x, y = y, t = G.t } }
		d.swipeCount = 0
	end,
	release = function(G)
		local d = G.d
		if d.swipeCount >= 3 then
			local bonus = d.swipeCount * 2
			G:Add(bonus, G.w / 2, G.h * 0.35, Color(255, 220, 90))
			G:Float(G.w / 2, G.h * 0.28, d.swipeCount .. " fruit combo!", Color(255, 255, 255), 26)
			G:Sfx("coin", 0.5)
		end
		d.swipeCount = 0
	end,
	update = function(G, dt)
		local d = G.d
		local w, h = G.w, G.h
		local grav = S(620)
		d.spawnT = d.spawnT - dt
		if d.spawnT <= 0 then
			d.wave = d.wave + 1
			local n = math.min(1 + math.floor(d.wave / 3), 5)
			for i = 1, n do
				local bomb = d.wave > 2 and math.random() < math.min(0.25, 0.08 + d.wave * 0.01)
				local x = w * (0.15 + math.random() * 0.7)
				local vx = (w / 2 - x) * (0.4 + math.random() * 0.6) + math.random(-40, 40) * S(1)
				local vy = -math.sqrt(2 * grav * h * (0.55 + math.random() * 0.3))
				local f = FRUITS[math.random(#FRUITS)]
				d.items[#d.items + 1] = { x = x, y = h + S(30) + i * S(14), vx = vx * 0.9, vy = vy, rot = 0, vr = math.random(-200, 200), bomb = bomb, f = f, r = bomb and S(20) or S(f.r) }
			end
			if n > 1 then G:Sfx("swoosh", 0.25, 80) end
			d.spawnT = math.max(0.9, 2.1 - d.wave * 0.05)
		end
		-- лезо: точки за останні 0.15 с
		if G.down then
			local last = d.blade[#d.blade]
			if not last or GK.Dist2(last.x, last.y, G.mx, G.my) > S(3) ^ 2 then
				d.blade[#d.blade + 1] = { x = G.mx, y = G.my, t = G.t }
			end
		end
		for i = #d.blade, 1, -1 do
			if G.t - d.blade[i].t > 0.15 then table.remove(d.blade, i) end
		end
		local n = #d.blade
		local a, b = d.blade[n - 1], d.blade[n]
		local fast = a and b and GK.Dist2(a.x, a.y, b.x, b.y) > S(4) ^ 2
		for i = #d.items, 1, -1 do
			local it = d.items[i]
			it.vy = it.vy + grav * dt
			it.x, it.y = it.x + it.vx * dt, it.y + it.vy * dt
			it.rot = it.rot + it.vr * dt
			if G.down and fast and SegDist2(it.x, it.y, a.x, a.y, b.x, b.y) < it.r ^ 2 then
				table.remove(d.items, i)
				local ang = math.deg(math.atan2(b.y - a.y, b.x - a.x))
				if it.bomb then
					G:Burst(it.x, it.y, Color(255, 170, 60), 50, S(420), S(6))
					G:Burst(it.x, it.y, Color(80, 80, 80), 30, S(300), S(8))
					G:Flash(color_white, 0.9)
					G:Shake(S(20))
					G:Sfx("boom", 0.6)
					d.lives = 0
					G:Over()
					return
				end
				-- дві половинки розлітаються перпендикулярно до розрізу
				local nx, ny = math.cos(math.rad(ang + 90)), math.sin(math.rad(ang + 90))
				for side = -1, 1, 2 do
					d.halves[#d.halves + 1] = { x = it.x, y = it.y, vx = it.vx * 0.5 + nx * side * S(90), vy = it.vy * 0.5 + ny * side * S(90) - S(60), rot = ang + (side == 1 and 0 or 180), vr = side * 160, f = it.f, r = it.r }
				end
				d.splats[#d.splats + 1] = { x = it.x, y = it.y, r = it.r * 1.4, col = it.f.flesh, t = G.t }
				if #d.splats > 14 then table.remove(d.splats, 1) end
				G:Burst(it.x, it.y, it.f.flesh, 16, S(260), S(4), S(500))
				G:Sfx("slice", 0.5, 95 + math.random(0, 15))
				d.swipeCount = d.swipeCount + 1
				G:Add(1, it.x, it.y - it.r)
			elseif it.y > h + S(60) and it.vy > 0 then
				table.remove(d.items, i)
				if not it.bomb then
					d.lives = d.lives - 1
					d.missT = G.t
					G:Sfx("hit", 0.4)
					G:Flash(Color(255, 40, 40), 0.2)
					if d.lives <= 0 then G:Over() return end
				end
			end
		end
		for i = #d.halves, 1, -1 do
			local hh = d.halves[i]
			hh.vy = hh.vy + grav * dt
			hh.x, hh.y = hh.x + hh.vx * dt, hh.y + hh.vy * dt
			hh.rot = hh.rot + hh.vr * dt
			if hh.y > h + S(80) then table.remove(d.halves, i) end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.items then return end
		for _, s in ipairs(d.splats) do
			local k = 1 - math.Clamp((G.t - s.t) / 3, 0, 1)
			GK.Disc(s.x, s.y, s.r, s.col, 0.32 * k, 16)
			GK.Disc(s.x + s.r * 0.6, s.y + s.r * 0.5, s.r * 0.35, s.col, 0.28 * k, 10)
			GK.Disc(s.x - s.r * 0.7, s.y + s.r * 0.2, s.r * 0.22, s.col, 0.25 * k, 10)
		end
		for _, hh in ipairs(d.halves) do
			local sz = hh.r * 128 / hh.f.rx
			GK.Shadow(hh.x + S(8), hh.y + S(16), hh.r * 1.8, hh.r * 0.5, 0.3)
			GK.Spr(hh.f.kind .. "_half", hh.x, hh.y, sz, sz, hh.rot)
		end
		for _, it in ipairs(d.items) do
			GK.Shadow(it.x + S(10), it.y + S(20), it.r * 1.9, it.r * 0.6, 0.35)
			if it.bomb then
				-- спрайт бомби вищий за саму кулю: зсуваємо, щоб центр кулі був у it.x, it.y
				local k = it.r / 48
				local a = math.rad(it.rot)
				local ox, oy = math.sin(a) * 12 * k, -math.cos(a) * 12 * k
				GK.Spr("bomb", it.x + ox, it.y + oy, 128 * k, 140 * k, it.rot)
				local fx, fy = 18.6 * k, -80 * k
				local sx = it.x + fx * math.cos(a) - fy * math.sin(a)
				local sy = it.y + fx * math.sin(a) + fy * math.cos(a)
				GK.Glow(sx, sy, S(5), Color(255, 190, 70), 1.2 + math.random() * 0.6)
				GK.Disc(sx, sy, S(2.5) + math.random() * S(1.5), Color(255, 245, 200), 1, 8)
			else
				local sz = it.r * 128 / it.f.rx
				GK.Spr(it.f.kind, it.x, it.y, sz, sz, it.rot)
			end
		end
		-- слід леза: звужується до хвоста
		local n = #d.blade
		for i = 2, n do
			local p, q = d.blade[i - 1], d.blade[i]
			local k = i / n
			GK.Line(p.x, p.y, q.x, q.y, S(2) + S(7) * k, Color(255, 255, 255), 0.4 + 0.6 * k)
		end
		for i = 1, 3 do
			local lost = i > d.lives
			local x = w - S(20) - (i - 1) * S(26)
			local k = lost and d.missT and i == d.lives + 1 and math.max(0, 1 - (G.t - d.missT) / 0.3) or 0
			local col = lost and Color(255, 70, 70) or Color(255, 255, 255, 110)
			GK.Push(x, S(24), 0, 1 + k * 0.6)
			GK.Line(-S(8), -S(8), S(8), S(8), S(4), col)
			GK.Line(S(8), -S(8), -S(8), S(8), S(4), col)
			GK.Pop()
		end
	end,
})

-- ================= Orbit Defender =================
GK.Register("orbit", {
	name = "Orbit Defender", accent = Color(110, 170, 255),
	bg = "bg_space", bg1 = Color(14, 16, 44),
	how = "Aim with your cursor and hold to fire. Shoot the meteors before they reach your planet. Big rocks split in two.",
	start = function(G)
		local d = G.d
		d.cx, d.cy = G.w / 2, G.h * 0.56
		d.hp, d.ang = 5, -90
		d.shots, d.rocks, d.fireT, d.spawnT = {}, {}, 0, 1
		d.stars = {}
		for i = 1, 60 do d.stars[i] = { x = math.random() * G.w, y = math.random() * G.h, s = math.random() * 1.6 + 0.4, ph = math.random() * 6 } end
	end,
	update = function(G, dt)
		local d = G.d
		d.cx, d.cy = G.w / 2, G.h * 0.56
		local want = math.deg(math.atan2(G.my - d.cy, G.mx - d.cx))
		d.ang = d.ang + math.NormalizeAngle(want - d.ang) * math.min(1, dt * 18)
		local pr = S(42)
		d.fireT = d.fireT - dt
		if G.down and d.fireT <= 0 then
			d.fireT = 0.13
			local a = math.rad(d.ang)
			d.shots[#d.shots + 1] = { x = d.cx + math.cos(a) * (pr + S(22)), y = d.cy + math.sin(a) * (pr + S(22)), vx = math.cos(a) * S(720), vy = math.sin(a) * S(720) }
			d.recoil = G.t
			G:Sfx("laser", 0.25, 100 + math.random(0, 20))
		end
		for i = #d.shots, 1, -1 do
			local s = d.shots[i]
			s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
			if s.x < -S(20) or s.x > G.w + S(20) or s.y < -S(20) or s.y > G.h + S(20) then table.remove(d.shots, i) end
		end
		d.spawnT = d.spawnT - dt
		if d.spawnT <= 0 then
			local a = math.random() * math.pi * 2
			local dist = math.max(G.w, G.h) * 0.75
			local size = math.random() < 0.3 and 3 or (math.random() < 0.5 and 2 or 1)
			local sp = S(50) + math.random() * S(30) + math.min(S(80), G.ptime * S(1.2))
			local x, y = d.cx + math.cos(a) * dist, d.cy + math.sin(a) * dist
			local ta = math.atan2(d.cy - y, d.cx - x) + (math.random() - 0.5) * 0.3
			local pts = {}
			for k = 1, 9 do pts[k] = 0.75 + math.random() * 0.35 end
			d.rocks[#d.rocks + 1] = { v = math.random(3), x = x, y = y, vx = math.cos(ta) * sp, vy = math.sin(ta) * sp, size = size, r = S(10 + size * 8), hp = size, rot = 0, vr = math.random(-90, 90), shape = pts }
			d.spawnT = math.max(0.45, 1.6 - G.ptime * 0.015)
		end
		for i = #d.rocks, 1, -1 do
			local r = d.rocks[i]
			r.x, r.y = r.x + r.vx * dt, r.y + r.vy * dt
			r.rot = r.rot + r.vr * dt
			local dead = false
			for j = #d.shots, 1, -1 do
				local s = d.shots[j]
				if GK.Dist2(s.x, s.y, r.x, r.y) < (r.r + S(4)) ^ 2 then
					table.remove(d.shots, j)
					r.hp = r.hp - 1
					r.hitT = G.t
					G:Burst(s.x, s.y, Color(255, 200, 120), 5, S(140), S(3))
					if r.hp <= 0 then dead = true break end
				end
			end
			if dead then
				table.remove(d.rocks, i)
				G:Add(r.size * 5, r.x, r.y - r.r)
				G:Burst(r.x, r.y, Color(200, 160, 120), 12 + r.size * 6, S(240), S(4))
				G:Wave(r.x, r.y, Color(255, 180, 100), r.r * 2)
				G:Sfx("boom", 0.25 + r.size * 0.08, 140 - r.size * 15)
				G:Shake(S(2 + r.size))
				if r.size >= 2 then
					for k = -1, 1, 2 do
						local a = math.atan2(r.vy, r.vx) + k * 0.6
						local sp = math.sqrt(r.vx ^ 2 + r.vy ^ 2) * 1.2
						local pts = {}
						for m = 1, 9 do pts[m] = 0.75 + math.random() * 0.35 end
						d.rocks[#d.rocks + 1] = { v = math.random(3), x = r.x, y = r.y, vx = math.cos(a) * sp, vy = math.sin(a) * sp, size = r.size - 1, r = S(10 + (r.size - 1) * 8), hp = r.size - 1, rot = 0, vr = math.random(-120, 120), shape = pts }
					end
				end
			elseif GK.Dist2(r.x, r.y, d.cx, d.cy) < (pr + r.r * 0.7) ^ 2 then
				table.remove(d.rocks, i)
				d.hp = d.hp - 1
				d.hurtT = G.t
				G:Burst(r.x, r.y, Color(255, 120, 80), 30, S(300), S(5))
				G:Flash(Color(255, 60, 40), 0.35)
				G:Shake(S(14))
				G:Sfx("boom", 0.55, 80)
				if d.hp <= 0 then
					G:Burst(d.cx, d.cy, Color(110, 170, 255), 80, S(500), S(7))
					G:Over()
					return
				end
			end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.cx then return end
		local cx, cy = d.cx, d.cy
		local pr = S(42)
		local hurt = d.hurtT and math.max(0, 1 - (G.t - d.hurtT) / 0.4) or 0
		for i = 1, 5 do
			local a0 = -90 + (i - 1) * 72 + 4
			local col = i <= d.hp and Color(110, 200, 255) or Color(255, 255, 255, 30)
			GK.Ring(cx, cy, pr + S(16), S(3), col, i <= d.hp and (0.55 + 0.25 * math.sin(G.t * 3)) or 1, a0, a0 + 64)
		end
		local ps = pr * 2 * 256 / 208
		GK.Spr("planet", cx, cy, ps, ps, G.t * 3)
		if hurt > 0 then GK.Glow(cx, cy, pr, Color(255, 80, 60), hurt * 1.4) end
		local a = math.rad(d.ang)
		local rec = d.recoil and math.max(0, 1 - (G.t - d.recoil) / 0.1) * S(5) or 0
		local len = S(36)
		GK.Spr("barrel", cx + math.cos(a) * (pr + len / 2 - S(8) - rec), cy + math.sin(a) * (pr + len / 2 - S(8) - rec), len, S(14), d.ang)
		for k = 1, 8 do
			local dd = pr + S(34) + k * S(22)
			GK.Disc(cx + math.cos(a) * dd, cy + math.sin(a) * dd, S(1.5), color_white, 0.3 - k * 0.03, 6)
		end
		for _, s in ipairs(d.shots) do
			GK.Glow(s.x, s.y, S(4), Color(140, 220, 255), 1)
			GK.Line(s.x, s.y, s.x - s.vx * 0.02, s.y - s.vy * 0.02, S(4), Color(210, 245, 255))
		end
		for _, r in ipairs(d.rocks) do
			local sz = r.r * 2 * 96 / 72
			local hk = r.hitT and math.max(0, 1 - (G.t - r.hitT) / 0.12) or 0
			GK.Spr("rock" .. (r.v or 1), r.x, r.y, sz, sz, r.rot)
			if hk > 0 then GK.Spr("rock" .. (r.v or 1), r.x, r.y, sz, sz, r.rot, Color(255, 230, 200), hk * 0.8) end
		end
	end,
})

-- ================= Bonk! =================
local ROUND = 45
GK.Register("bonk", {
	name = "Bonk!", accent = Color(255, 190, 70), accentInk = Color(60, 30, 0),
	bg = "bg_lawn", bg1 = Color(110, 190, 90),
	overText = "Time's up!", hud = true,
	how = "Bonk the moles as they pop out. Gold moles give +5. Don't hit the bombs: they cost 3 seconds. You have 45 seconds.",
	start = function(G)
		local d = G.d
		d.time = ROUND
		d.holes = {}
		for i = 1, 9 do d.holes[i] = { state = "down", t = 0, up = 0 } end
		d.spawnT, d.combo, d.lastHit = 0.4, 0, -10
	end,
	press = function(G, x, y)
		local d = G.d
		d.swingT = G.t
		for i, hole in ipairs(d.holes) do
			if hole.state == "up" and hole.up > 0.4 and hole.rect then
				local r = hole.rect
				if x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h then
					local cx, cy = r.x + r.w / 2, r.y + r.h * 0.45
					hole.state = "hit"
					hole.t = 0
					if hole.kind == "bomb" then
						d.time = math.max(0, d.time - 3)
						d.combo = 0
						G:Burst(cx, cy, Color(255, 170, 60), 40, S(320), S(5))
						G:Flash(Color(255, 80, 40), 0.4)
						G:Shake(S(14))
						G:Sfx("boom", 0.5)
						G:Float(cx, cy - S(30), "-3s", Color(255, 90, 90), 28)
					else
						d.combo = G.t - d.lastHit < 1.2 and d.combo + 1 or 1
						d.lastHit = G.t
						local pts = (hole.kind == "gold" and 5 or 1) + math.floor(d.combo / 3)
						G:Add(pts, cx, cy - S(30), hole.kind == "gold" and Color(255, 215, 80) or color_white)
						G:Burst(cx, cy, hole.kind == "gold" and Color(255, 215, 80) or Color(255, 240, 150), 12, S(220), S(4))
						G:Wave(cx, cy, color_white, S(50))
						G:Sfx("hit", 0.45, 100 + math.min(30, d.combo * 4))
						G:Shake(S(4))
					end
					return
				end
			end
		end
		G:Sfx("thud", 0.25, 140)
	end,
	update = function(G, dt)
		local d = G.d
		d.time = d.time - dt
		if d.time <= 0 then
			d.time = 0
			G:Over()
			return
		end
		local pace = 1 - d.time / ROUND
		d.spawnT = d.spawnT - dt
		if d.spawnT <= 0 then
			local free = {}
			for i, hole in ipairs(d.holes) do if hole.state == "down" then free[#free + 1] = i end end
			if #free > 0 then
				local hole = d.holes[free[math.random(#free)]]
				hole.state, hole.t, hole.up = "up", 0, 0
				local roll = math.random()
				hole.kind = roll < 0.1 and "gold" or (roll < 0.1 + 0.08 + pace * 0.1 and "bomb" or "mole")
				hole.stay = math.max(0.55, 1.4 - pace * 0.8)
			end
			d.spawnT = math.max(0.28, 0.85 - pace * 0.55) * (0.7 + math.random() * 0.6)
		end
		for _, hole in ipairs(d.holes) do
			hole.t = hole.t + dt
			if hole.state == "up" then
				hole.up = math.min(1, hole.t / 0.15)
				if hole.t > hole.stay + 0.15 then hole.state = "leaving" hole.t = 0 end
			elseif hole.state == "leaving" then
				hole.up = 1 - math.min(1, hole.t / 0.15)
				if hole.t > 0.15 then hole.state = "down" hole.up = 0 end
			elseif hole.state == "hit" then
				hole.up = 1 - math.min(1, math.max(0, hole.t - 0.2) / 0.15)
				if hole.t > 0.35 then hole.state = "down" hole.up = 0 end
			end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.holes then return end
		local tk = d.time / ROUND
		GK.RBox(S(5), S(20), S(70), w - S(40), S(10), Color(0, 0, 0, 90))
		GK.RBox(S(5), S(20), S(70), (w - S(40)) * tk, S(10), tk < 0.2 and Color(255, 90, 90, 200 + 55 * math.sin(G.t * 12)) or Color(255, 230, 120))
		GK.Text(math.ceil(d.time) .. "s", 15, w - S(20), S(94), color_white, TEXT_ALIGN_RIGHT, nil, nil, "s")
		local gw = math.min(w - S(24), h - S(150))
		local cell = gw / 3
		local x0, y0 = (w - gw) / 2, S(120) + (h - S(120) - gw) / 2
		for i, hole in ipairs(d.holes) do
			local c, r = (i - 1) % 3, math.floor((i - 1) / 3)
			local cx, cy = x0 + c * cell + cell / 2, y0 + r * cell + cell * 0.7
			local hw = cell * 0.46
			local hs = hw * 2 / 180
			GK.Spr("hole", cx, cy, 180 * hs, 72 * hs)
			-- кріт піднімається з нори; низ спрайта відрізаний по лінії нори
			local msc = 64 * hs * 0.98 / 60
			local mh = 186 * msc
			hole.rect = { x = cx - hw * 0.8, y = cy - mh, w = hw * 1.6, h = mh }
			if hole.up > 0 then
				local e = hole.state == "up" and GK.OutBack(hole.up) or hole.up
				local squash = hole.state == "hit" and math.max(0, 1 - hole.t / 0.25) or 0
				local sw, sh = 1 + squash * 0.15, 1 - squash * 0.25
				local spr = hole.kind == "gold" and "mole_gold" or (hole.state == "hit" and "mole_hit" or "mole")
				if hole.kind == "bomb" then
					local bk = hw * 1.25 / 128
					local vis = 120 * bk * e
					GK.SprUV("bomb", cx - 64 * bk, cy - vis, 128 * bk, vis, 0, 0, 1, vis / (140 * bk))
				else
					local vis = mh * e * sh
					local vw = 160 * msc * sw
					GK.SprUV(spr, cx - vw / 2, cy - vis, vw, vis, 0, 0, 1, math.min(1, (186 * e) / 200))
				end
				if hole.state == "hit" and hole.kind ~= "bomb" then
					for k = 0, 2 do
						local a = G.t * 6 + k * 2.1
						GK.Spr("star_gold", cx + math.cos(a) * hw * 0.55, cy - mh * e * sh - S(8) + math.sin(a) * S(5), S(14), S(14), G.t * 200)
					end
				end
			end
			GK.Spr("hole_front", cx, cy, 180 * hs, 72 * hs)
		end
		-- молоток: шарнір нижче й правіше курсора, удар опускає голову на курсор
		local sw = d.swingT and math.max(0, 1 - (G.t - d.swingT) / 0.15) or 0
		local hsc = S(90) / 104
		GK.Push(G.mx + S(56), G.my + S(70), -38.6 + 38 * (1 - sw))
		GK.Spr("hammer", 0, -(134 - 70) * hsc, 110 * hsc, 140 * hsc)
		GK.Pop()
		if d.combo >= 3 and G.t - d.lastHit < 1.2 then
			GK.Text("Combo x" .. d.combo, 18, w / 2, S(108), Color(255, 255, 255, 255 * (1 - (G.t - d.lastHit) / 1.2)), nil, nil, nil, "s")
		end
	end,
})

-- ================= Memory Cards =================
local SYMBOLS = {
	{ "circle", Color(255, 95, 110) }, { "square", Color(90, 190, 255) }, { "tri", Color(120, 230, 140) }, { "star", Color(255, 210, 70) },
	{ "heart", Color(255, 120, 190) }, { "diamond", Color(170, 130, 255) }, { "ring", Color(255, 160, 70) }, { "cross", Color(90, 230, 220) },
	{ "moon", Color(240, 240, 140) }, { "bolt", Color(255, 230, 80) },
}

local function DrawSymbol(kind, col, s)
	if kind == "circle" then GK.Disc(0, 0, s * 0.5, col)
	elseif kind == "square" then GK.RBox(s * 0.12, -s * 0.45, -s * 0.45, s * 0.9, s * 0.9, col)
	elseif kind == "tri" then GK.Poly({ { x = 0, y = -s * 0.5 }, { x = s * 0.52, y = s * 0.42 }, { x = -s * 0.52, y = s * 0.42 } }, col)
	elseif kind == "star" then
		local pts = {}
		for i = 0, 9 do
			local a = math.rad(-90 + i * 36)
			local r = i % 2 == 0 and s * 0.55 or s * 0.23
			pts[#pts + 1] = { x = math.cos(a) * r, y = math.sin(a) * r }
		end
		-- зірка неопукла: малюємо віялом із центру трикутниками
		for i = 1, 10 do
			local p, q = pts[i], pts[i % 10 + 1]
			GK.Poly({ { x = 0, y = 0 }, { x = p.x, y = p.y }, { x = q.x, y = q.y } }, col)
		end
	elseif kind == "heart" then
		GK.Disc(-s * 0.22, -s * 0.12, s * 0.27, col)
		GK.Disc(s * 0.22, -s * 0.12, s * 0.27, col)
		GK.Poly({ { x = -s * 0.48, y = -s * 0.04 }, { x = s * 0.48, y = -s * 0.04 }, { x = 0, y = s * 0.48 } }, col)
	elseif kind == "diamond" then GK.Poly({ { x = 0, y = -s * 0.55 }, { x = s * 0.4, y = 0 }, { x = 0, y = s * 0.55 }, { x = -s * 0.4, y = 0 } }, col)
	elseif kind == "ring" then GK.Ring(0, 0, s * 0.48, s * 0.16, col)
	elseif kind == "cross" then
		GK.RBox(s * 0.08, -s * 0.13, -s * 0.48, s * 0.26, s * 0.96, col)
		GK.RBox(s * 0.08, -s * 0.48, -s * 0.13, s * 0.96, s * 0.26, col)
	elseif kind == "moon" then
		GK.Disc(0, 0, s * 0.48, col)
		GK.Disc(s * 0.2, -s * 0.12, s * 0.4, Color(40, 36, 70))
	elseif kind == "bolt" then
		GK.Poly({ { x = s * 0.1, y = -s * 0.55 }, { x = -s * 0.35, y = s * 0.08 }, { x = -s * 0.02, y = s * 0.08 } }, col)
		GK.Poly({ { x = s * 0.02, y = -s * 0.08 }, { x = s * 0.35, y = -s * 0.08 }, { x = -s * 0.1, y = s * 0.55 } }, col)
		GK.Rect(-s * 0.1, -s * 0.1, s * 0.22, s * 0.2, col)
	end
end

local function PushFlip(x, y, sx, sc)
	local m = Matrix()
	m:Translate(Vector(x, y, 0))
	m:Scale(Vector(math.max(0.001, sx) * sc, sc, 1))
	GK.PushM(m)
end

local function MemoryDeal(G)
	local d = G.d
	local pairsN = d.cols * d.rows / 2
	local deck = {}
	for i = 1, pairsN do deck[#deck + 1] = i deck[#deck + 1] = i end
	GK.Shuffle(deck)
	d.cards = {}
	for i, s in ipairs(deck) do d.cards[i] = { sym = s, f = 0, open = false, done = false, deal = G.t + i * 0.04 } end
	d.sel, d.lockT = {}, 0
	d.found = 0
end

GK.Register("memory", {
	name = "Memory Cards", accent = Color(170, 120, 255), noIntro = true,
	bg = "bg_felt", bg1 = Color(40, 36, 70), winText = "All pairs found!",
	how = "Flip two cards at a time and find all the matching pairs. Fewer moves and less time give more points.",
	scoreText = function(G) return (G.d.moves or 0) .. " moves" end,
	start = function(G)
		local d = G.d
		d.cols, d.rows, d.moves = 4, 5, 0
		MemoryDeal(G)
	end,
	press = function(G, x, y)
		local d = G.d
		if G.t < d.lockT or #d.sel >= 2 then return end
		for i, c in ipairs(d.cards) do
			local r = c.rect
			if r and not c.open and not c.done and x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h then
				c.open = true
				d.sel[#d.sel + 1] = i
				G:Sfx("flip", 0.4, 100 + math.random(0, 15))
				if #d.sel == 2 then
					d.moves = d.moves + 1
					G.popT = G.t
					local a, b = d.cards[d.sel[1]], d.cards[d.sel[2]]
					if a.sym == b.sym then
						d.matchT = G.t + 0.3
					else
						d.missT = G.t + 0.85
					end
				end
				return
			end
		end
	end,
	update = function(G, dt)
		local d = G.d
		for _, c in ipairs(d.cards) do c.f = GK.Approach(c.f, (c.open or c.done) and 1 or 0, 14, dt) end
		if d.matchT and G.t >= d.matchT then
			d.matchT = nil
			for _, i in ipairs(d.sel) do
				local c = d.cards[i]
				c.done, c.doneT = true, G.t
				if c.rect then
					G:Burst(c.rect.x + c.rect.w / 2, c.rect.y + c.rect.h / 2, SYMBOLS[c.sym][2], 14, S(200), S(4))
					G:Wave(c.rect.x + c.rect.w / 2, c.rect.y + c.rect.h / 2, SYMBOLS[c.sym][2], S(50))
				end
			end
			d.sel = {}
			d.found = d.found + 1
			G:Sfx("coin", 0.45, 95 + d.found * 3)
			if d.found >= d.cols * d.rows / 2 then
				G.score = math.max(10, math.floor(2000 - d.moves * 40 - G.ptime * 8))
				G:Confetti(G.w / 2, G.h / 2, 70)
				G:Over(true)
			end
		end
		if d.missT and G.t >= d.missT then
			d.missT = nil
			for _, i in ipairs(d.sel) do d.cards[i].open = false d.cards[i].shakeT = G.t end
			d.sel = {}
			G:Sfx("tick", 0.4, 70)
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.cards then return end
		GK.Text(string.format("%d:%02d", math.floor(G.ptime / 60), math.floor(G.ptime % 60)), 16, w / 2, S(76), Color(255, 255, 255, 190), nil, nil, nil, "s")
		local gap = S(10)
		local areaW, areaH = w - S(30), h - S(130)
		local cw = math.min((areaW - gap * (d.cols - 1)) / d.cols, (areaH - gap * (d.rows - 1)) / d.rows / 1.25)
		local ch = cw * 1.25
		local x0 = (w - (cw * d.cols + gap * (d.cols - 1))) / 2
		local y0 = S(100) + (areaH - (ch * d.rows + gap * (d.rows - 1))) / 2
		for i, c in ipairs(d.cards) do
			local col, row = (i - 1) % d.cols, math.floor((i - 1) / d.cols)
			local x, y = x0 + col * (cw + gap), y0 + row * (ch + gap)
			c.rect = { x = x, y = y, w = cw, h = ch }
			local dk = GK.OutBack(math.Clamp((G.t - c.deal) / 0.35, 0, 1))
			if dk > 0.01 then
				local shake = c.shakeT and math.max(0, 1 - (G.t - c.shakeT) / 0.3) or 0
				local sx = math.abs(math.cos(c.f * math.pi))
				local front = c.f > 0.5
				local pop = c.doneT and math.max(0, 1 - (G.t - c.doneT) / 0.3) or 0
				local hover = not c.open and not c.done and G.mx >= x and G.mx <= x + cw and G.my >= y and G.my <= y + ch
				-- піднята карта: тінь більша, сама трохи вище
				local lift = (hover and S(4) or 0) + (c.f > 0.02 and c.f < 0.98 and S(8) or 0)
				PushFlip(x + cw / 2 + math.sin(G.t * 50) * shake * S(5), y + ch / 2 - lift, sx, dk * (1 + pop * 0.12))
				if front then
					local sc = SYMBOLS[c.sym]
					GK.Spr("card_face", 0, 0, cw * 1.05, ch * 1.04)
					if c.done then GK.RBox(S(9), -cw / 2 + S(3), -ch / 2 + S(3), cw - S(6), ch - S(6), sc[2], 0.14) end
					DrawSymbol(sc[1], sc[2], cw * 0.55)
				else
					GK.Spr("card_back", 0, 0, cw * 1.05, ch * 1.04)
				end
				GK.Pop()
			end
		end
	end,
})

-- ================= Beat Tiles =================
local MELODY = { 1, 2, 3, 1, 1, 2, 3, 1, 3, 4, 5, 3, 4, 5, 5, 6, 5, 4, 3, 1, 5, 6, 5, 4, 3, 1, 1, 5, 1, 1, 5, 1 }
GK.Register("beat", {
	name = "Beat Tiles", accent = Color(255, 100, 170),
	bg = "bg_ivory", light = true, bg1 = Color(34, 20, 56),
	how = "Tap the black keys before they slide off the bottom. Each tile plays a note. Don't tap the empty lanes!",
	start = function(G)
		local d = G.d
		d.rows, d.scroll, d.speed, d.note = {}, 0, S(260), 0
		d.th = (G.h - S(60)) / 4
		for i = 1, 6 do d.rows[i] = { lane = math.random(4), y = -i * d.th + S(60), hit = false } end
	end,
	press = function(G, x, y)
		local d = G.d
		local lw = G.w / 4
		local lane = math.Clamp(math.floor(x / lw) + 1, 1, 4)
		-- найнижча ще не натиснута плитка в цій доріжці під пальцем
		for _, r in ipairs(d.rows) do
			if not r.hit and r.lane == lane and y >= r.y - S(10) and y <= r.y + d.th + S(10) then
				r.hit, r.hitT = true, G.t
				d.note = d.note % #MELODY + 1
				G:Sfx("note" .. MELODY[d.note], 0.55)
				d.noteT = G.t
				G:Add(1)
				G:Burst(x, y, Color(255, 100, 170), 8, S(160), S(3))
				d.speed = d.speed + S(2.5)
				return
			end
		end
		if y > S(60) then
			d.wrong = { lane = lane, y = y, t = G.t }
			G:Sfx("hit", 0.5)
			G:Shake(S(8))
			G:Over()
		end
	end,
	update = function(G, dt)
		local d = G.d
		local dy = d.speed * dt
		local minY = math.huge
		for _, r in ipairs(d.rows) do
			r.y = r.y + dy
			minY = math.min(minY, r.y)
			if not r.hit and r.y > G.h then
				d.missed = r
				G:Sfx("hit", 0.5)
				G:Shake(S(8))
				G:Over()
				return
			end
		end
		for i = #d.rows, 1, -1 do
			if d.rows[i].y > G.h + d.th then table.remove(d.rows, i) end
		end
		while minY > -d.th do
			minY = minY - d.th
			d.rows[#d.rows + 1] = { lane = math.random(4), y = minY, hit = false }
		end
	end,
	overUpdate = function(G, dt)
		-- пропущена плитка повертається на екран, щоб було видно, яку пропустили
		local d = G.d
		if d.missed and d.missed.y > G.h - d.th then
			for _, r in ipairs(d.rows) do r.y = r.y - S(600) * dt end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.rows then return end
		local lw = w / 4
		for i = 1, 3 do GK.Rect(i * lw - S(1), 0, S(2), h, Color(60, 50, 40), 0.22) end
		-- лінія ритму внизу блимає з кожною нотою
		GK.Rect(0, h - S(3), w, S(3), Color(225, 70, 110), 0.3 + 0.6 * math.max(0, 1 - (G.t - (d.noteT or -1)) / 0.2))
		for _, r in ipairs(d.rows) do
			local x = (r.lane - 1) * lw
			if r.hit then
				local k = math.min(1, (G.t - r.hitT) / 0.25)
				GK.SprUV("key_black", x + S(3), r.y + S(3), lw - S(6), d.th - S(6), 0, 0, 1, 1, Color(150, 150, 160), 0.25 + 0.4 * (1 - k))
				GK.Ring(x + lw / 2, r.y + d.th / 2, S(12) + k * lw * 0.45, S(3), Color(225, 70, 110), 1 - k)
			else
				local miss = d.missed == r
				local blink = miss and (math.sin(G.t * 20) > 0 and 1 or 0.45) or 1
				GK.Shadow(x + lw / 2 + S(3), r.y + d.th - S(2), lw * 0.95, S(18), 0.35)
				GK.SprUV("key_black", x + S(3), r.y + S(3), lw - S(6), d.th - S(6), 0, 0, 1, 1, miss and Color(255, 110, 120) or nil, blink)
			end
		end
		if d.wrong then
			local blink = math.sin(G.t * 20) > 0 and 1 or 0.4
			GK.Rect((d.wrong.lane - 1) * lw, d.wrong.y - d.th / 2, lw, d.th, Color(230, 60, 70), 0.55 * blink)
		end
	end,
})

