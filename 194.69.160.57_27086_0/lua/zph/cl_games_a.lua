-- oink.industries
-- lua source: lua/zph/cl_games_a.lua
-- Ігри телефона, частина 1: Neon Snake, Brick Breaker, Sky Hopper, Merge 2048, Stack Tower
local GK = ZPH.GameKit
local S = ZPH.S

-- ================= Neon Snake =================
-- Змійка повертає голову за курсором; їжа подовжує, золото дає +5; смерть від стін і власного хвоста
GK.Register("snake", {
	name = "Neon Snake", accent = Color(120, 255, 140), accentInk = Color(10, 40, 15),
	bg = "bg_sand", bg1 = Color(10, 26, 22),
	how = "The snake follows your cursor. Eat glowing orbs to grow, gold ones give +5. Don't hit the walls or yourself.",
	start = function(G)
		local d = G.d
		d.x, d.y, d.ang = G.w / 2, G.h * 0.65, -90
		d.speed, d.len, d.r = S(150), S(110), S(9)
		d.trail = { { x = d.x, y = d.y } }
		d.combo, d.lastEat = 0, -10
		d.food = nil
		G.d.spawn = function()
			local m = S(30)
			for _ = 1, 30 do
				local fx, fy = m + math.random() * (G.w - m * 2), S(80) + math.random() * (G.h - S(80) - m)
				if GK.Dist2(fx, fy, d.x, d.y) > S(90) ^ 2 then return { x = fx, y = fy, t = G.t } end
			end
			return { x = G.w / 2, y = G.h / 2, t = G.t }
		end
		d.food = d.spawn()
	end,
	update = function(G, dt)
		local d = G.d
		-- поворот до курсора з обмеженою швидкістю
		local want = math.deg(math.atan2(G.my - d.y, G.mx - d.x))
		local diff = math.NormalizeAngle(want - d.ang)
		if GK.Dist2(G.mx, G.my, d.x, d.y) > S(14) ^ 2 then
			d.ang = d.ang + math.Clamp(diff, -280 * dt, 280 * dt)
		end
		local a = math.rad(d.ang)
		d.x, d.y = d.x + math.cos(a) * d.speed * dt, d.y + math.sin(a) * d.speed * dt
		table.insert(d.trail, 1, { x = d.x, y = d.y })
		-- обрізаємо хвіст до довжини
		local acc = 0
		for i = 2, #d.trail do
			local p, q = d.trail[i - 1], d.trail[i]
			acc = acc + math.sqrt(GK.Dist2(p.x, p.y, q.x, q.y))
			if acc > d.len then
				for j = #d.trail, i + 1, -1 do d.trail[j] = nil end
				break
			end
		end
		-- стіни
		local r = d.r
		if d.x < r or d.x > G.w - r or d.y < r or d.y > G.h - r then
			G:Burst(d.x, d.y, Color(120, 255, 140), 40, S(300), S(5))
			G:Flash(Color(255, 80, 80), 0.35)
			G:Over()
			return
		end
		-- власний хвіст: перевіряємо точки, далекі від голови вздовж тіла
		acc = 0
		for i = 2, #d.trail do
			local p, q = d.trail[i - 1], d.trail[i]
			acc = acc + math.sqrt(GK.Dist2(p.x, p.y, q.x, q.y))
			if acc > r * 4 and GK.Dist2(q.x, q.y, d.x, d.y) < (r * 1.3) ^ 2 then
				G:Burst(d.x, d.y, Color(120, 255, 140), 40, S(300), S(5))
				G:Flash(Color(255, 80, 80), 0.35)
				G:Over()
				return
			end
		end
		-- їжа
		local f = d.food
		if f and GK.Dist2(f.x, f.y, d.x, d.y) < (r + S(12)) ^ 2 then
			d.combo = G.t - d.lastEat < 2.5 and d.combo + 1 or 0
			d.lastEat = G.t
			d.len = d.len + S(22)
			d.speed = math.min(S(270), d.speed + S(3))
			G:Add(1, f.x, f.y - S(10), Color(140, 255, 160))
			G:Burst(f.x, f.y, Color(255, 90, 140), 18, S(200), S(4))
			G:Wave(f.x, f.y, Color(255, 120, 160), S(50))
			G:Sfx("pop", 0.5, 100 + math.min(d.combo, 10) * 6)
			d.food = d.spawn()
			if not d.gold and math.random() < 0.18 then
				d.gold = d.spawn()
			end
		end
		local g = d.gold
		if g then
			if G.t - g.t > 6 then
				G:Burst(g.x, g.y, Color(255, 210, 60), 10, S(100), S(3))
				d.gold = nil
			elseif GK.Dist2(g.x, g.y, d.x, d.y) < (r + S(14)) ^ 2 then
				d.len = d.len + S(12)
				G:Add(5, g.x, g.y - S(10), Color(255, 215, 80))
				G:Burst(g.x, g.y, Color(255, 215, 80), 30, S(280), S(5))
				G:Wave(g.x, g.y, Color(255, 215, 80), S(80))
				G:Flash(Color(255, 215, 80), 0.18)
				G:Sfx("coin", 0.5)
				d.gold = nil
			end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		surface.SetDrawColor(80, 55, 25, 150)
		surface.DrawOutlinedRect(0, 0, w, h, S(3))
		if not d.trail then return end
		local f = d.food
		if f then
			local k = GK.OutBack(math.min(1, (G.t - f.t) / 0.35))
			local bob = math.sin(G.t * 4) * S(2)
			GK.Shadow(f.x + S(3), f.y + S(10), S(26) * k, S(9) * k, 0.5)
			GK.Spr("apple", f.x, f.y - S(2) + bob, S(32) * k, S(32) * k, math.sin(G.t * 2) * 8)
		end
		local g = d.gold
		if g then
			local left = 6 - (G.t - g.t)
			local blink = left < 2 and (math.sin(G.t * 20) > 0 and 1 or 0.35) or 1
			local k = GK.OutBack(math.min(1, (G.t - g.t) / 0.35))
			GK.Shadow(g.x + S(3), g.y + S(11), S(24) * k, S(8) * k, 0.45 * blink)
			GK.Spr("coin", g.x, g.y, S(28) * k * math.max(0.15, math.abs(math.cos(G.t * 3))), S(28) * k, 0, nil, blink)
			GK.Ring(g.x, g.y, S(21), S(2), Color(255, 225, 120), 0.8 * blink, -90, -90 + 360 * left / 6)
		end
		-- тіло: кульки з лусочками, темніші смуги кожні кілька сегментів
		local pts, acc, nextAt, spacing = {}, 0, 0, S(5)
		local trail = d.trail
		for i = 1, #trail do
			if i > 1 then acc = acc + math.sqrt(GK.Dist2(trail[i - 1].x, trail[i - 1].y, trail[i].x, trail[i].y)) end
			if acc >= nextAt then
				pts[#pts + 1] = trail[i]
				nextAt = nextAt + spacing
			end
		end
		local n = #pts
		for i = n, 1, -1 do
			local p = pts[i]
			local rr = d.r * (0.55 + 0.45 * (1 - (i - 1) / math.max(1, n)))
			GK.Shadow(p.x + S(3), p.y + S(6), rr * 2.6, rr * 1.4, 0.3)
		end
		for i = n, 1, -1 do
			local p = pts[i]
			local rr = d.r * (0.55 + 0.45 * (1 - (i - 1) / math.max(1, n)))
			local band = (math.floor(i / 5) % 2 == 0) and 1 or 0.78
			GK.Spr("snake_seg", p.x, p.y, rr * 2.35, rr * 2.35, 0, Color(118 * band, 178 * band, 70 * band))
		end
		local a = math.rad(d.ang)
		GK.Spr("snake_head", d.x + math.cos(a) * d.r * 0.25, d.y + math.sin(a) * d.r * 0.25, d.r * 3.3, d.r * 3.3, d.ang, Color(125, 186, 76))
		if d.combo >= 2 and G.t - d.lastEat < 2.5 then
			GK.Text("Combo x" .. d.combo, 18, w / 2, S(80), Color(255, 255, 255, 255 * (1 - (G.t - d.lastEat) / 2.5)), nil, nil, nil, "s")
		end
	end,
})

-- ================= Brick Breaker =================
local BRICK_COLS = { Color(255, 95, 120), Color(255, 150, 70), Color(255, 220, 90), Color(110, 225, 150), Color(90, 190, 255), Color(170, 130, 255) }
local POWERS = {
	wide = { col = Color(90, 190, 255), txt = "W" },
	multi = { col = Color(255, 120, 200), txt = "3" },
	slow = { col = Color(120, 255, 170), txt = "S" },
	life = { col = Color(255, 90, 90), txt = "+" },
}

local function BrickLevel(G)
	local d = G.d
	d.bricks = {}
	local cols = 7
	local rows = math.min(4 + d.level, 9)
	local m = S(12)
	local bw = (G.w - m * 2) / cols
	local bh = S(22)
	for r = 1, rows do
		for c = 1, cols do
			-- кожен рівень має свій візерунок пропусків
			local skip = (d.level % 3 == 2 and (r + c) % 4 == 0) or (d.level % 3 == 0 and c == 4 and r % 2 == 0)
			if not skip then
				local hp = (r <= math.floor(d.level / 2)) and 2 or 1
				d.bricks[#d.bricks + 1] = { x = m + (c - 1) * bw + S(2), y = S(80) + (r - 1) * (bh + S(5)), w = bw - S(4), h = bh, hp = hp, max = hp,
					col = BRICK_COLS[(r - 1) % #BRICK_COLS + 1], born = G.t + (r + c) * 0.03 }
			end
		end
	end
	d.balls = { { x = G.w / 2, y = 0, vx = 0, vy = 0, stuck = true, trail = {} } }
	d.speed = S(330) + d.level * S(22)
end

GK.Register("bricks", {
	name = "Brick Breaker", accent = Color(150, 120, 255),
	bg = "bg_slate", bg1 = Color(30, 22, 70),
	how = "Move the paddle with your cursor, tap to launch the ball. Break every brick, catch the falling power-ups.",
	start = function(G)
		local d = G.d
		d.level, d.lives = 1, 3
		d.px, d.pw = G.w / 2, S(96)
		d.wideT, d.slowT = 0, 0
		d.drops, d.dying = {}, {}
		BrickLevel(G)
	end,
	press = function(G)
		for _, b in ipairs(G.d.balls) do
			if b.stuck then
				b.stuck = false
				local a = math.rad(-90 + math.random(-25, 25))
				b.vx, b.vy = math.cos(a) * G.d.speed, math.sin(a) * G.d.speed
				G:Sfx("blip", 0.4)
			end
		end
	end,
	update = function(G, dt)
		local d = G.d
		local w, h = G.w, G.h
		d.wideT, d.slowT = math.max(0, d.wideT - dt), math.max(0, d.slowT - dt)
		local pwTarget = d.wideT > 0 and S(150) or S(96)
		d.pw = GK.Approach(d.pw, pwTarget, 8, dt)
		d.px = GK.Approach(d.px, math.Clamp(G.mx, d.pw / 2, w - d.pw / 2), 22, dt)
		local py = h - S(46)
		local slow = d.slowT > 0 and 0.65 or 1
		for i = #d.balls, 1, -1 do
			local b = d.balls[i]
			local r = S(7)
			if b.stuck then
				b.x, b.y = d.px, py - r - S(1)
			else
				-- кілька підкроків, щоб швидкий м'яч не проскакував цеглу
				local steps = 3
				for _ = 1, steps do
					local sdt = dt * slow / steps
					b.x, b.y = b.x + b.vx * sdt, b.y + b.vy * sdt
					if b.x < r then b.x, b.vx = r, math.abs(b.vx) G:Sfx("tick", 0.3) end
					if b.x > w - r then b.x, b.vx = w - r, -math.abs(b.vx) G:Sfx("tick", 0.3) end
					if b.y < r then b.y, b.vy = r, math.abs(b.vy) G:Sfx("tick", 0.3) end
					-- ракетка: кут відскоку залежить від місця удару
					if b.vy > 0 and b.y + r >= py and b.y < py + S(12) and math.abs(b.x - d.px) < d.pw / 2 + r then
						local off = math.Clamp((b.x - d.px) / (d.pw / 2), -1, 1)
						local a = math.rad(-90 + off * 62)
						local sp = math.sqrt(b.vx ^ 2 + b.vy ^ 2)
						b.vx, b.vy = math.cos(a) * sp, math.sin(a) * sp
						b.y = py - r
						d.padHit = G.t
						G:Sfx("blip", 0.35, 90 + math.random(0, 20))
						G:Burst(b.x, py, Color(200, 190, 255), 6, S(120), S(3))
					end
					for j = #d.bricks, 1, -1 do
						local br = d.bricks[j]
						local hit, nx, ny = GK.CircleRect(b.x, b.y, r, br.x, br.y, br.w, br.h)
						if hit then
							-- відбиваємо по осі найменшого проникнення
							local dx, dy = b.x - nx, b.y - ny
							if math.abs(dx) > math.abs(dy) then b.vx = dx > 0 and math.abs(b.vx) or -math.abs(b.vx)
							else b.vy = dy > 0 and math.abs(b.vy) or -math.abs(b.vy) end
							br.hp = br.hp - 1
							br.hitT = G.t
							if br.hp <= 0 then
								table.remove(d.bricks, j)
								br.dieT = G.t
								d.dying[#d.dying + 1] = br
								G:Add(10 * d.level, br.x + br.w / 2, br.y)
								G:Burst(br.x + br.w / 2, br.y + br.h / 2, br.col, 14, S(220), S(4), S(500))
								G:Sfx("pop", 0.4, 90 + math.random(0, 30))
								G:Shake(S(3))
								if math.random() < 0.13 then
									local keys = { "wide", "multi", "slow", "life" }
									local kind = keys[math.random(d.lives < 3 and 4 or 3)]
									d.drops[#d.drops + 1] = { x = br.x + br.w / 2, y = br.y, kind = kind }
								end
							else
								G:Sfx("tick", 0.4, 70)
							end
							break
						end
					end
				end
				-- хвіст м'яча
				table.insert(b.trail, 1, { x = b.x, y = b.y })
				if #b.trail > 8 then b.trail[9] = nil end
				if b.y > h + r * 2 then table.remove(d.balls, i) end
			end
		end
		if #d.balls == 0 then
			d.lives = d.lives - 1
			G:Shake(S(10))
			G:Flash(Color(255, 60, 60), 0.3)
			G:Sfx("hit", 0.5)
			if d.lives <= 0 then G:Over() return end
			d.balls = { { x = d.px, y = py, stuck = true, trail = {} } }
		end
		-- бонуси падають
		for i = #d.drops, 1, -1 do
			local p = d.drops[i]
			p.y = p.y + S(150) * dt
			if p.y > py - S(8) and p.y < py + S(14) and math.abs(p.x - d.px) < d.pw / 2 + S(10) then
				table.remove(d.drops, i)
				G:Sfx("power", 0.4)
				G:Wave(p.x, py, POWERS[p.kind].col, S(70))
				if p.kind == "wide" then d.wideT = 10
				elseif p.kind == "slow" then d.slowT = 8
				elseif p.kind == "life" then d.lives = math.min(5, d.lives + 1)
				elseif p.kind == "multi" then
					local src = d.balls[1]
					if src and not src.stuck then
						for k = 1, 2 do
							local a = math.atan2(src.vy, src.vx) + (k == 1 and 0.4 or -0.4)
							local sp = math.sqrt(src.vx ^ 2 + src.vy ^ 2)
							d.balls[#d.balls + 1] = { x = src.x, y = src.y, vx = math.cos(a) * sp, vy = math.sin(a) * sp, trail = {} }
						end
					end
				end
				G:Float(p.x, py - S(20), p.kind == "wide" and "Wide!" or p.kind == "multi" and "Multi!" or p.kind == "slow" and "Slow!" or "+1 life", POWERS[p.kind].col)
			elseif p.y > G.h then
				table.remove(d.drops, i)
			end
		end
		for i = #d.dying, 1, -1 do
			if G.t - d.dying[i].dieT > 0.3 then table.remove(d.dying, i) end
		end
		if #d.bricks == 0 then
			d.level = d.level + 1
			G:Add(100, G.w / 2, G.h / 2, Color(120, 255, 170))
			G:Confetti(G.w / 2, G.h / 2, 50)
			G:Sfx("win", 0.45)
			G:Float(G.w / 2, G.h * 0.4, "Level " .. d.level, Color(200, 180, 255), 34)
			BrickLevel(G)
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.bricks then return end
		for _, br in ipairs(d.bricks) do
			local k = GK.OutBack(math.Clamp((G.t - br.born) / 0.4, 0, 1))
			if k > 0.01 then
				local hk = br.hitT and math.max(0, 1 - (G.t - br.hitT) / 0.2) or 0
				local cx, cy = br.x + br.w / 2, br.y + br.h / 2
				-- міцна цеглина сталева; після першого удару тріскається
				local col = br.max > 1 and Color(165, 172, 188) or br.col
				local sc = k * (1 + hk * 0.08)
				GK.Shadow(cx + S(2), cy + S(7), br.w * 1.05 * k, br.h * 0.9 * k, 0.35)
				GK.Spr("brick", cx, cy, (br.w + S(2)) * sc, (br.h + S(2)) * sc, 0, col)
				if br.max > 1 and br.hp < br.max then GK.Spr("crack", cx, cy, br.w * sc, br.h * sc, 0, nil, 0.9) end
				if hk > 0 then GK.Spr("brick", cx, cy, br.w * sc, br.h * sc, 0, color_white, hk * 0.7) end
			end
		end
		for _, br in ipairs(d.dying) do
			local k = (G.t - br.dieT) / 0.3
			GK.Spr("brick", br.x + br.w / 2, br.y + br.h / 2 + k * S(24), br.w * (1 - k * 0.5), br.h * (1 - k * 0.5), k * 35, br.col, 1 - k)
		end
		for _, p in ipairs(d.drops) do
			local pw = POWERS[p.kind]
			GK.Shadow(p.x + S(3), p.y + S(12), S(36), S(10), 0.4)
			GK.Spr("pill", p.x, p.y, S(42), S(19), math.sin(G.t * 5) * 10, pw.col)
			GK.Text(pw.txt, 13, p.x, p.y, color_white, nil, nil, nil, "b")
		end
		local py = h - S(46)
		local hk = d.padHit and math.max(0, 1 - (G.t - d.padHit) / 0.2) or 0
		GK.Shadow(d.px + S(3), py + S(18), d.pw * 1.05, S(12), 0.5)
		GK.Spr("paddle", d.px, py + S(6) + hk * S(3), d.pw + S(10), S(20))
		for _, b in ipairs(d.balls) do
			for i, t in ipairs(b.trail) do
				GK.Disc(t.x, t.y, S(7) * (1 - i / 10), Color(220, 230, 255), 0.18 * (1 - i / 9), 10)
			end
			GK.Shadow(b.x + S(4), b.y + S(9), S(16), S(7), 0.45)
			GK.Spr("ball_steel", b.x, b.y, S(17), S(17))
		end
		for i = 1, d.lives do GK.Spr("ball_steel", S(18) + (i - 1) * S(20), S(22), S(14), S(14)) end
		GK.Text("Lv " .. d.level, 16, w - S(16), S(22), Color(255, 255, 255, 190), TEXT_ALIGN_RIGHT, nil, nil, "s")
		if d.balls[1] and d.balls[1].stuck then
			GK.Text("Tap to launch", 17, w / 2, py - S(60), Color(255, 255, 255, 150 + 80 * math.sin(G.t * 5)), nil, nil, nil, "s")
		end
	end,
})

-- ================= Sky Hopper =================
GK.Register("hopper", {
	name = "Sky Hopper", accent = Color(255, 160, 80),
	bg = "bg_dusk",
	bg1 = Color(255, 150, 120), bg2 = Color(110, 90, 200),
	how = "Tap to flap the paper plane. Fly through the gaps between the towers. Every tower is a point.",
	pressInIntro = true,
	start = function(G)
		local d = G.d
		d.y, d.vy, d.x = G.h * 0.45, 0, G.w * 0.28
		d.towers, d.spawnT, d.scroll = {}, 0.6, 0
		d.clouds = {}
		for i = 1, 6 do d.clouds[i] = { x = math.random() * G.w, y = math.random() * G.h * 0.6, s = 0.5 + math.random(), v = 0.2 + math.random() * 0.4 } end
		d.dead = false
	end,
	idle = function(G, dt)
		local d = G.d
		d.y = G.h * 0.45 + math.sin(G.t * 4) * S(8)
	end,
	press = function(G)
		local d = G.d
		if d.dead then return end
		d.vy = -S(420)
		G:Sfx("swoosh", 0.35, 110 + math.random(0, 20))
		G:Burst(d.x - S(14), d.y + S(4), Color(255, 255, 255), 5, S(90), S(3))
		if G.intro > 0 then G.intro = 0 end
	end,
	update = function(G, dt)
		local d = G.d
		local w, h = G.w, G.h
		local speed = S(170) + math.min(S(90), G.score * S(3))
		d.scroll = d.scroll + speed * dt
		for _, c in ipairs(d.clouds) do
			c.x = c.x - speed * c.v * dt
			if c.x < -S(120) then c.x = w + S(80) c.y = math.random() * h * 0.6 end
		end
		if d.dead then
			d.vy = d.vy + S(1600) * dt
			d.y = d.y + d.vy * dt
			if d.y > h + S(40) then G:Over() end
			return
		end
		d.vy = math.min(d.vy + S(1250) * dt, S(700))
		d.y = d.y + d.vy * dt
		d.spawnT = d.spawnT - dt
		if d.spawnT <= 0 then
			local gap = math.max(S(150), S(215) - G.score * S(3))
			local gy = S(70) + gap / 2 + math.random() * (h - S(140) - gap)
			d.towers[#d.towers + 1] = { x = w + S(40), gy = gy, gap = gap, passed = false, hue = math.random(0, 360) }
			d.spawnT = 1.45 * S(170) / speed
		end
		local tw = S(62)
		local r = S(13)
		local hit = d.y > h - S(24) or d.y < -S(40)
		for i = #d.towers, 1, -1 do
			local t = d.towers[i]
			t.x = t.x - speed * dt
			if t.x < -tw then table.remove(d.towers, i)
			else
				if not t.passed and t.x + tw < d.x then
					t.passed = true
					G:Add(1)
					G:Sfx("coin", 0.35, 100 + (G.score % 5) * 8)
					G:Wave(d.x, d.y, Color(255, 255, 255), S(40))
				end
				if GK.CircleRect(d.x, d.y, r, t.x, -S(200), tw, t.gy - t.gap / 2 + S(200)) or GK.CircleRect(d.x, d.y, r, t.x, t.gy + t.gap / 2, tw, h) then hit = true end
			end
		end
		if hit then
			d.dead = true
			d.vy = -S(250)
			G:Sfx("hit", 0.55)
			G:Shake(S(12))
			G:Flash(color_white, 0.6)
			G:Burst(d.x, d.y, color_white, 30, S(280), S(4))
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.towers then return end
		for _, c in ipairs(d.clouds) do
			GK.Spr("cloud", c.x, c.y, S(150) * c.s, S(75) * c.s, 0, nil, 0.85)
		end
		local tw = S(62)
		local th = tw * 3.2
		for _, t in ipairs(d.towers) do
			local topH = t.gy - t.gap / 2
			local by = t.gy + t.gap / 2
			-- верхня колона: текстура прив'язана до капітелі, щоб камінь не "плив"
			GK.TileRect("tower", t.x, -S(4), tw, topH - S(14), tw, th, 0, th - (topH - S(18)) % th)
			GK.Spr("tower_cap", t.x + tw / 2, topH - S(10), tw + S(16), S(22))
			GK.TileRect("tower", t.x, by + S(14), tw, h - by, tw, th, 0, 0)
			GK.Spr("tower_cap", t.x + tw / 2, by + S(10), tw + S(16), S(22))
		end
		local gh = S(24)
		GK.TileRect("ground_strip", 0, h - gh, w, gh, gh * 4, gh, d.scroll % (gh * 4), 0)
		local ang = math.Clamp(d.vy / S(700) * 60, -30, 80)
		GK.Spr("plane", d.x, d.y, S(50), S(25), ang)
	end,
})

-- ================= Merge 2048 =================
local TILE_COLS = {
	[2] = { Color(238, 228, 218), Color(119, 110, 101) }, [4] = { Color(237, 224, 200), Color(119, 110, 101) },
	[8] = { Color(242, 177, 121) }, [16] = { Color(245, 149, 99) }, [32] = { Color(246, 124, 95) }, [64] = { Color(246, 94, 59) },
	[128] = { Color(237, 207, 114) }, [256] = { Color(237, 204, 97) }, [512] = { Color(237, 200, 80) },
	[1024] = { Color(237, 197, 63) }, [2048] = { Color(237, 194, 46) },
}
local SLIDE = 0.11

local function MergeSpawn(G)
	local d = G.d
	local empty = {}
	for r = 1, 4 do for c = 1, 4 do if not d.grid[r][c] then empty[#empty + 1] = { r, c } end end end
	if #empty == 0 then return end
	local e = empty[math.random(#empty)]
	d.grid[e[1]][e[2]] = { v = math.random() < 0.9 and 2 or 4, r = e[1], c = e[2], fr = e[1], fc = e[2], t0 = G.t, born = G.t + SLIDE }
end

local function MergeCanMove(d)
	for r = 1, 4 do
		for c = 1, 4 do
			local t = d.grid[r][c]
			if not t then return true end
			if c < 4 and d.grid[r][c + 1] and d.grid[r][c + 1].v == t.v then return true end
			if r < 4 and d.grid[r + 1][c] and d.grid[r + 1][c].v == t.v then return true end
		end
	end
	return false
end

local function MergeMove(G, dr, dc)
	local d = G.d
	local grid = d.grid
	for r = 1, 4 do for c = 1, 4 do
		local t = grid[r][c]
		if t then t.fr, t.fc, t.merged = t.r, t.c, false end
	end end
	d.ghosts = {}
	local moved, gained = false, 0
	local rs = dr == 1 and { 4, 3, 2, 1 } or { 1, 2, 3, 4 }
	local cs = dc == 1 and { 4, 3, 2, 1 } or { 1, 2, 3, 4 }
	for _, r in ipairs(rs) do
		for _, c in ipairs(cs) do
			local t = grid[r][c]
			if t then
				local nr, nc = r, c
				while true do
					local tr, tc = nr + dr, nc + dc
					if tr < 1 or tr > 4 or tc < 1 or tc > 4 then break end
					local other = grid[tr][tc]
					if not other then
						nr, nc = tr, tc
					else
						if other.v == t.v and not other.merged then
							-- злиття: плитка доїжджає і зникає, сусідня подвоюється з "вистрибуванням"
							grid[r][c] = nil
							other.pv = other.v
							other.v = other.v * 2
							other.merged = true
							other.pop = G.t + SLIDE
							d.ghosts[#d.ghosts + 1] = { v = t.v, fr = t.r, fc = t.c, r = tr, c = tc }
							gained = gained + other.v
							moved = true
							t = nil
						end
						break
					end
				end
				if t and (nr ~= r or nc ~= c) then
					grid[r][c] = nil
					grid[nr][nc] = t
					t.r, t.c = nr, nc
					moved = true
				end
			end
		end
	end
	if moved then
		d.moveT = G.t
		for r = 1, 4 do for c = 1, 4 do if grid[r][c] then grid[r][c].t0 = G.t end end end
		if gained > 0 then
			G:Add(gained)
			G:Sfx("pop", 0.4, 90 + math.min(40, math.log(gained, 2) * 3))
			for r = 1, 4 do for c = 1, 4 do
				local t = grid[r][c]
				if t and t.merged and t.v >= 2048 and not d.won then
					d.won = true
					G:Confetti(G.w / 2, G.h / 2, 80)
					G:Float(G.w / 2, G.h * 0.3, "2048!", Color(255, 215, 80), 44)
					G:Sfx("win", 0.5)
				end
			end end
		else
			G:Sfx("swoosh", 0.25, 140)
		end
		MergeSpawn(G)
		if not MergeCanMove(d) then d.endT = G.t end
	end
end

GK.Register("merge", {
	name = "Merge 2048", accent = Color(246, 124, 95), noIntro = true,
	bg = "bg_wood", bg1 = Color(60, 45, 40),
	how = "Swipe (hold, drag, release) to slide all tiles. Equal tiles merge into one. Reach 2048!",
	start = function(G)
		local d = G.d
		d.grid = {}
		for r = 1, 4 do d.grid[r] = {} end
		d.ghosts = {}
		d.moveT = -1
		MergeSpawn(G)
		MergeSpawn(G)
	end,
	release = function(G, x, y)
		local dx, dy = x - G.px, y - G.py
		if math.max(math.abs(dx), math.abs(dy)) < S(24) then return end
		if math.abs(dx) > math.abs(dy) then MergeMove(G, 0, dx > 0 and 1 or -1)
		else MergeMove(G, dy > 0 and 1 or -1, 0) end
	end,
	update = function(G)
		local d = G.d
		if d.endT and G.t - d.endT > 0.6 then G:Over() end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.grid then return end
		local size = math.min(w - S(28), h - S(170))
		local x0, y0 = (w - size) / 2, S(100) + (h - S(100) - size) / 2 - S(20)
		local gap = S(10)
		local cell = (size - gap * 5) / 4
		GK.Shadow(w / 2, y0 + size + S(6), size * 1.05, S(36), 0.6)
		GK.RBox(S(16), x0, y0, size, size, Color(120, 100, 82))
		GK.RBox(S(16), x0, y0, size, S(3), Color(255, 255, 255), 0.25)
		for r = 1, 4 do for c = 1, 4 do
			GK.Spr("cell", x0 + gap + (c - 1) * (cell + gap) + cell / 2, y0 + gap + (r - 1) * (cell + gap) + cell / 2, cell, cell)
		end end
		local function Pos(r, c) return x0 + gap + (c - 1) * (cell + gap), y0 + gap + (r - 1) * (cell + gap) end
		local k = GK.OutCubic((G.t - d.moveT) / SLIDE)
		local function Tile(v, px, py, sc)
			local cols = TILE_COLS[v] or { Color(60, 58, 50) }
			GK.Push(px + cell / 2, py + cell / 2, 0, sc)
			GK.Spr("tile", 0, S(1), cell * 1.04, cell * 1.04, 0, cols[1])
			local fs = v < 100 and 40 or (v < 1000 and 34 or 26)
			GK.Text(tostring(v), fs, 0, 0, cols[2] or color_white, nil, nil, nil, "b", (cols[2] == nil))
			GK.Pop()
		end
		if k < 1 then
			for _, g in ipairs(d.ghosts) do
				local ax, ay = Pos(g.fr, g.fc)
				local bx, by = Pos(g.r, g.c)
				Tile(g.v, Lerp(k, ax, bx), Lerp(k, ay, by), 1)
			end
		end
		for r = 1, 4 do for c = 1, 4 do
			local t = d.grid[r][c]
			if t then
				local tk = GK.OutCubic((G.t - t.t0) / SLIDE)
				local ax, ay = Pos(t.fr, t.fc)
				local bx, by = Pos(t.r, t.c)
				local sc = 1
				if t.born and G.t < t.born + 0.2 then
					sc = G.t < t.born and 0 or GK.OutBack((G.t - t.born) / 0.2)
				end
				local v = t.v
				if t.pop then
					if G.t < t.pop then v = t.pv or v
					elseif G.t < t.pop + 0.18 then sc = 1 + math.sin((G.t - t.pop) / 0.18 * math.pi) * 0.18 end
				end
				if sc > 0.01 then Tile(v, Lerp(tk, ax, bx), Lerp(tk, ay, by), sc) end
			end
		end end
		GK.Text("Best " .. string.Comma(math.max(GK.GetBest("merge"), G.score)), 15, w / 2, S(78), Color(255, 255, 255, 190), nil, nil, nil, "s")
	end,
})

-- ================= Stack Tower =================
local function StackNew(G)
	local d = G.d
	local top = d.blocks[#d.blocks]
	local n = #d.blocks
	local fromLeft = n % 2 == 0
	d.cur = { x = fromLeft and -top.w or G.w, w = top.w, dir = fromLeft and 1 or -1, hue = (d.hue0 + n * 9) % 360 }
	d.speed = S(170) + math.min(S(200), n * S(6))
end

GK.Register("stack", {
	name = "Stack Tower", accent = Color(255, 150, 190),
	bg = "bg_stack",
	bg1 = Color(40, 30, 80), bg2 = Color(12, 10, 30),
	how = "Tap to drop the sliding block. Whatever hangs over is cut off. Land perfectly to keep your width and build a combo.",
	start = function(G)
		local d = G.d
		d.hue0 = math.random(0, 360)
		d.bh = S(28)
		d.blocks = { { x = G.w / 2 - S(80), w = S(160), hue = d.hue0, t = G.t } }
		d.falls = {}
		d.cam, d.combo = 0, 0
		StackNew(G)
	end,
	press = function(G)
		local d = G.d
		if not d.cur then return end
		local cur, top = d.cur, d.blocks[#d.blocks]
		local left = math.max(cur.x, top.x)
		local right = math.min(cur.x + cur.w, top.x + top.w)
		local over = right - left
		if over <= 0 then
			d.falls[#d.falls + 1] = { x = cur.x, w = cur.w, y = #d.blocks, vy = 0, rot = 0, vr = cur.dir * 120, hue = cur.hue, yoff = 0 }
			d.cur = nil
			G:Sfx("thud", 0.5)
			G:Shake(S(8))
			d.endT = G.t
			return
		end
		local level = #d.blocks
		if math.abs(cur.x - top.x) < S(5) then
			-- ідеально: ширина зберігається, після 3 підряд блок трохи росте
			d.combo = d.combo + 1
			local nw = top.w
			local nx = top.x
			if d.combo >= 3 then nw = math.min(S(200), top.w + S(8)) nx = top.x - (nw - top.w) / 2 end
			d.blocks[#d.blocks + 1] = { x = nx, w = nw, hue = cur.hue, t = G.t }
			G:Add(2, G.w / 2, G.h * 0.32, Color(255, 230, 120))
			G:Float(G.w / 2, G.h * 0.25, d.combo >= 2 and ("Perfect x" .. d.combo) or "Perfect!", Color(255, 255, 255), 26)
			G:Sfx("note" .. math.min(6, d.combo), 0.55)
			d.perfT = G.t
		else
			d.combo = 0
			d.blocks[#d.blocks + 1] = { x = left, w = over, hue = cur.hue, t = G.t }
			local cutX = cur.x < top.x and cur.x or right
			local cutW = cur.w - over
			d.falls[#d.falls + 1] = { x = cutX, w = cutW, y = level, vy = 0, rot = 0, vr = (cur.x < top.x and -1 or 1) * 160, hue = cur.hue, yoff = 0 }
			G:Add(1)
			G:Sfx("thud", 0.45, 100 + math.min(30, level))
		end
		StackNew(G)
	end,
	update = function(G, dt)
		local d = G.d
		if d.cur then
			d.cur.x = d.cur.x + d.cur.dir * d.speed * dt
			if d.cur.x + d.cur.w > G.w + S(10) then d.cur.dir = -1 end
			if d.cur.x < -S(10) then d.cur.dir = 1 end
		end
		for i = #d.falls, 1, -1 do
			local f = d.falls[i]
			f.vy = f.vy + S(1400) * dt
			f.yoff = f.yoff + f.vy * dt
			f.rot = f.rot + f.vr * dt
			if f.yoff > G.h * 2 then table.remove(d.falls, i) end
		end
		-- камера піднімається разом із баштою
		local want = math.max(0, #d.blocks * d.bh - G.h * 0.45)
		d.cam = GK.Approach(d.cam, want, 6, dt)
		if d.endT and G.t - d.endT > 0.9 then G:Over() end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.blocks then return end
		local base = h - S(60)
		local depth = S(14)
		local function Block(x, i, bw, hue, yoff, rot, scale)
			local y = base - i * d.bh + d.cam + (yoff or 0)
			if y < -S(60) or y > h + S(60) then return end
			local top = GK.Hsv(hue, 0.45, 1)
			local front = GK.Hsv(hue, 0.55, 0.85)
			local side = GK.Hsv(hue, 0.6, 0.65)
			GK.Push(x + bw / 2, y + d.bh / 2, rot or 0, scale or 1)
			local hx, hy = bw / 2, d.bh / 2
			GK.Rect(-hx, -hy, bw, d.bh, front)
			GK.Poly({ { x = -hx, y = -hy }, { x = hx, y = -hy }, { x = hx + depth, y = -hy - depth * 0.6 }, { x = -hx + depth, y = -hy - depth * 0.6 } }, top)
			GK.Poly({ { x = hx, y = -hy }, { x = hx + depth, y = -hy - depth * 0.6 }, { x = hx + depth, y = hy - depth * 0.6 }, { x = hx, y = hy } }, side)
			GK.Rect(-hx, -hy, bw, S(2), color_white, 0.35)
			GK.Pop()
		end
		for i, b in ipairs(d.blocks) do
			local land = math.max(0, 1 - (G.t - b.t) / 0.25)
			Block(b.x, i - 1, b.w, b.hue, -land * S(6), 0, 1)
		end
		if d.perfT and G.t - d.perfT < 0.5 then
			local b = d.blocks[#d.blocks]
			local k = (G.t - d.perfT) / 0.5
			local y = base - (#d.blocks - 1) * d.bh + d.cam
			surface.SetDrawColor(255, 255, 255, 200 * (1 - k))
			surface.DrawOutlinedRect(b.x - k * S(20), y - k * S(10), b.w + k * S(40), d.bh + k * S(20), 2)
		end
		if d.cur then Block(d.cur.x, #d.blocks, d.cur.w, d.cur.hue, 0, 0, 1) end
		for _, f in ipairs(d.falls) do Block(f.x, f.y, f.w, f.hue, f.yoff, f.rot, 1) end
	end,
})

