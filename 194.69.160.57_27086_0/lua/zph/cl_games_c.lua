-- oink.industries
-- lua source: lua/zph/cl_games_c.lua
-- Ігри телефона, частина 3: Bounce Up, Mines, Connect Four, Target Pop (Neon Dash видалено на прохання гравця)
local GK = ZPH.GameKit
local S = ZPH.S

-- ================= Bounce Up =================
local function BounceRow(G, y)
	local d = G.d
	local hgt = -y / S(10)
	local roll = math.random()
	local kind = "normal"
	if hgt > 40 and roll < math.min(0.25, hgt / 1500) then kind = "break"
	elseif hgt > 20 and roll < 0.35 then kind = "move"
	elseif roll > 0.93 then kind = "spring" end
	local pw = S(64)
	local p = { x = S(10) + math.random() * (G.w - pw - S(20)), y = y, w = pw, kind = kind, vx = (math.random() < 0.5 and -1 or 1) * S(60 + math.random(0, 60)) }
	d.plats[#d.plats + 1] = p
	if kind == "normal" and math.random() < 0.15 then
		d.coins[#d.coins + 1] = { x = p.x + pw / 2, y = y - S(30) }
	end
end

GK.Register("bounce", {
	name = "Bounce Up", accent = Color(120, 230, 160), accentInk = Color(10, 50, 25),
	bg = "bg_skytall", bgShift = function(G) return math.Clamp(1 - (G.d.maxH or 0) / 2200, 0, 1) end,
	bg1 = Color(30, 60, 140), bg2 = Color(10, 20, 60),
	how = "The blob bounces by itself. Steer left and right with your cursor and climb as high as you can. Springs launch you. Brown platforms hold for one bounce and then break.",
	scoreName = "Height",
	fmt = function(v) return string.Comma(v) .. " m" end,
	scoreText = function(G) return string.Comma(G.score) .. " m" end,
	start = function(G)
		local d = G.d
		d.x, d.y, d.vy, d.vx = G.w / 2, -S(40), -S(700), 0
		d.cam = -G.h * 0.6
		d.plats, d.coins = {}, {}
		d.stars = {}
		for i = 1, 40 do d.stars[i] = { x = math.random() * G.w, y = math.random() * G.h } end
		d.plats[1] = { x = G.w / 2 - S(50), y = 0, w = S(100), kind = "normal", vx = 0 }
		d.topY = 0
		while d.topY > -G.h * 1.5 do
			d.topY = d.topY - S(70) - math.random() * S(30)
			BounceRow(G, d.topY)
		end
		d.squash, d.maxH = 0, 0
	end,
	update = function(G, dt)
		local d = G.d
		local w, h = G.w, G.h
		-- рух за курсором
		local tx = G.mx
		d.vx = (tx - d.x) * 7
		d.x = math.Clamp(d.x + d.vx * dt, S(14), w - S(14))
		d.vy = d.vy + S(1500) * dt
		local oldY = d.y
		d.y = d.y + d.vy * dt
		d.squash = math.max(0, d.squash - dt * 4)
		local r = S(14)
		if d.vy > 0 then
			for _, p in ipairs(d.plats) do
				if not p.broken and oldY + r <= p.y + S(2) and d.y + r >= p.y and d.x > p.x - r * 0.6 and d.x < p.x + p.w + r * 0.6 then
					-- ламка платформа один раз відштовхує, як звичайна, і одразу розвалюється
					if p.kind == "break" then
						p.broken, p.brokeT = true, G.t
						G:Sfx("thud", 0.35, 130)
						G:Burst(p.x + p.w / 2, p.y, Color(170, 120, 80), 10, S(150), S(4), S(800))
					end
					do
						d.y = p.y - r
						d.vy = p.kind == "spring" and -S(1250) or -S(720)
						d.squash = 1
						p.bumpT = G.t
						if p.kind == "spring" then
							G:Sfx("power", 0.45)
							G:Wave(d.x, p.y, Color(255, 220, 90), S(60))
						else
							G:Sfx("jump", 0.3, 100 + math.random(0, 20))
						end
						G:Burst(d.x, p.y, Color(255, 255, 255), 6, S(100), S(3))
						break
					end
				end
			end
		end
		for _, p in ipairs(d.plats) do
			if p.kind == "move" then
				p.x = p.x + p.vx * dt
				if p.x < S(4) then p.vx = math.abs(p.vx) end
				if p.x + p.w > w - S(4) then p.vx = -math.abs(p.vx) end
			end
		end
		for i = #d.coins, 1, -1 do
			local c = d.coins[i]
			if GK.Dist2(c.x, c.y, d.x, d.y) < (r + S(12)) ^ 2 then
				table.remove(d.coins, i)
				d.bonus = (d.bonus or 0) + 25
				G:Float(c.x, c.y - d.cam, "+25", Color(255, 215, 80))
				G:Burst(c.x, c.y - d.cam, Color(255, 215, 80), 12, S(180), S(3))
				G:Sfx("coin", 0.4)
			end
		end
		-- камера тільки піднімається
		local want = d.y - h * 0.45
		if want < d.cam then d.cam = GK.Approach(d.cam, want, 10, dt) end
		local hgt = math.floor(-d.y / S(10))
		d.maxH = math.max(d.maxH, hgt)
		local newScore = d.maxH + (d.bonus or 0)
		if newScore ~= G.score then G.score = newScore end
		while d.topY > d.cam - h * 0.5 do
			d.topY = d.topY - S(70) - math.random() * S(35) - math.min(S(40), d.maxH * S(0.02))
			BounceRow(G, d.topY)
		end
		for i = #d.plats, 1, -1 do if d.plats[i].y > d.cam + h + S(100) then table.remove(d.plats, i) end end
		for i = #d.coins, 1, -1 do if d.coins[i].y > d.cam + h + S(100) then table.remove(d.coins, i) end end
		if d.y - d.cam > h + S(30) then
			G:Sfx("swoosh", 0.4, 70)
			G:Over()
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.plats then return end
		local camY = d.cam
		local ph = S(18)
		for _, p in ipairs(d.plats) do
			local y = p.y - camY
			local bump = p.bumpT and math.max(0, 1 - (G.t - p.bumpT) / 0.2) or 0
			if p.broken then
				local k = math.min(1, (G.t - p.brokeT) / 0.5)
				GK.Push(p.x + p.w * 0.25, y + k * S(120), -k * 40)
				GK.SprUV("plat_crack", -p.w * 0.25, -S(3), p.w / 2, ph, 0, 0, 0.5, 1, nil, 1 - k)
				GK.Pop()
				GK.Push(p.x + p.w * 0.75, y + k * S(120), k * 40)
				GK.SprUV("plat_crack", -p.w * 0.25, -S(3), p.w / 2, ph, 0.5, 0, 1, 1, nil, 1 - k)
				GK.Pop()
			else
				local spr = p.kind == "move" and "plat_metal" or (p.kind == "break" and "plat_crack" or "plat_grass")
				GK.SprUV(spr, p.x - S(3), y - S(4) + bump * S(4), p.w + S(6), ph, 0, 0, 1, 1)
				if p.kind == "spring" then
					GK.Spr("spring", p.x + p.w / 2, y - S(9) + bump * S(5), S(24), S(20))
				end
			end
		end
		for _, c in ipairs(d.coins) do
			local y = c.y - camY
			local sx = math.max(0.15, math.abs(math.cos(G.t * 4 + c.x)))
			GK.Spr("coin", c.x, y, S(22) * sx, S(22))
		end
		-- блоб зі стисканням при відскоку і витягуванням у польоті
		local y = d.y - camY
		local stretch = math.Clamp(-d.vy / S(1200), -0.3, 0.3)
		local sq = d.squash * 0.35
		local sx, sy = 1 + sq - stretch * 0.4, 1 - sq + stretch * 0.5
		local m = Matrix()
		m:Translate(Vector(d.x, y + S(14) * sq, 0))
		m:Scale(Vector(sx, sy, 1))
		GK.PushM(m)
		GK.Spr("blob", 0, 0, S(36), S(36))
		local look = math.Clamp(d.vx / S(600), -1, 1) * S(3)
		local up = d.vy > 0 and S(1) or -S(1)
		GK.Disc(-S(5) + look, -S(2), S(4.2), color_white)
		GK.Disc(S(5) + look, -S(2), S(4.2), color_white)
		GK.Disc(-S(5) + look * 1.4, -S(2) + up, S(2.2), Color(15, 40, 25))
		GK.Disc(S(5) + look * 1.4, -S(2) + up, S(2.2), Color(15, 40, 25))
		GK.Pop()
	end,
})

-- ================= Mines =================
local NUM_COLS = { Color(90, 160, 255), Color(90, 200, 110), Color(255, 90, 90), Color(150, 90, 230), Color(200, 120, 40), Color(40, 190, 200), Color(60, 60, 60), Color(140, 140, 140) }

local function MinesPlace(d, sr, sc)
	local cells = {}
	for r = 1, d.rows do for c = 1, d.cols do
		if math.abs(r - sr) > 1 or math.abs(c - sc) > 1 then cells[#cells + 1] = { r, c } end
	end end
	GK.Shuffle(cells)
	for i = 1, d.mines do d.grid[cells[i][1]][cells[i][2]].mine = true end
	for r = 1, d.rows do for c = 1, d.cols do
		local n = 0
		for dr = -1, 1 do for dc = -1, 1 do
			local row = d.grid[r + dr]
			if row and row[c + dc] and row[c + dc].mine then n = n + 1 end
		end end
		d.grid[r][c].n = n
	end end
	d.placed = true
end

local function MinesReveal(G, sr, sc)
	local d = G.d
	-- хвиля відкриття: клітинки відкриваються із затримкою за відстанню
	local queue, seen = { { sr, sc, 0 } }, {}
	local count = 0
	while #queue > 0 do
		local q = table.remove(queue, 1)
		local r, c, dist = q[1], q[2], q[3]
		local key = r * 100 + c
		local cell = d.grid[r] and d.grid[r][c]
		if cell and not seen[key] and not cell.open and not cell.flag then
			seen[key] = true
			cell.open = true
			cell.openT = G.t + dist * 0.03
			count = count + 1
			if cell.n == 0 and not cell.mine then
				for dr = -1, 1 do for dc = -1, 1 do
					if dr ~= 0 or dc ~= 0 then queue[#queue + 1] = { r + dr, c + dc, dist + 1 } end
				end end
			end
		end
	end
	return count
end

GK.Register("mines", {
	name = "Mines", accent = Color(255, 90, 90), noIntro = true,
	bg = "bg_concrete", bg1 = Color(50, 56, 70), winText = "Field cleared!",
	how = "Tap a cell to dig, numbers show how many mines touch it. Hold a cell (or switch to Flag) to mark a mine. Clear the field!",
	scoreText = function(G) return string.format("%d:%02d", math.floor(G.ptime / 60), math.floor(G.ptime % 60)) end,
	start = function(G)
		local d = G.d
		d.cols, d.rows, d.mines = 9, 12, 18
		d.grid = {}
		for r = 1, d.rows do
			d.grid[r] = {}
			for c = 1, d.cols do d.grid[r][c] = { n = 0 } end
		end
		d.placed, d.flagMode, d.flags, d.opened = false, false, 0, 0
		d.toggleFlag = function(r, c)
			local cell = d.grid[r][c]
			if cell.open then return end
			cell.flag = not cell.flag
			cell.flagT = G.t
			d.flags = d.flags + (cell.flag and 1 or -1)
			G:Sfx("flip", 0.4, cell.flag and 120 or 90)
		end
	end,
	press = function(G, x, y)
		local d = G.d
		if GK.InBtn(G, "mode", x, y) then
			d.flagMode = not d.flagMode
			ZPH.UI.Click()
			return
		end
		d.holdCell = nil
		local hit = d.cellAt and d.cellAt(x, y)
		if hit then d.holdCell = { r = hit[1], c = hit[2], t = G.t, done = false } end
	end,
	release = function(G, x, y)
		local d = G.d
		local hc = d.holdCell
		d.holdCell = nil
		if not hc or hc.done then return end
		local cell = d.grid[hc.r][hc.c]
		if d.flagMode then
			d.toggleFlag(hc.r, hc.c)
			return
		end
		if cell.flag or cell.open then return end
		if not d.placed then MinesPlace(d, hc.r, hc.c) end
		if cell.mine then
			cell.open, cell.openT, cell.boom = true, G.t, true
			G:Burst(d.cx(hc.c), d.cy(hc.r), Color(255, 150, 60), 40, S(320), S(5))
			G:Flash(Color(255, 80, 40), 0.5)
			G:Shake(S(16))
			G:Sfx("boom", 0.6)
			-- решта мін вибухають ланцюжком
			local k = 0
			for r = 1, d.rows do for c = 1, d.cols do
				local m = d.grid[r][c]
				if m.mine and not m.open then
					k = k + 1
					m.open, m.openT, m.chain = true, G.t + 0.15 + k * 0.08, true
				end
			end end
			G.score = d.opened
			G:Over()
			return
		end
		local n = MinesReveal(G, hc.r, hc.c)
		d.opened = d.opened + n
		G:Sfx(n > 1 and "swoosh" or "tick", 0.35, 110)
		if d.opened >= d.rows * d.cols - d.mines then
			G.score = math.max(200, 3000 - math.floor(G.ptime) * 10)
			G:Confetti(G.w / 2, G.h / 2, 80)
			G:Over(true)
		end
	end,
	update = function(G, dt)
		local d = G.d
		local hc = d.holdCell
		if hc and not hc.done and G.down and G.t - hc.t > 0.38 then
			hc.done = true
			d.toggleFlag(hc.r, hc.c)
		end
	end,
	overUpdate = function(G)
		local d = G.d
		for r = 1, d.rows do for c = 1, d.cols do
			local m = d.grid[r][c]
			if m.chain and not m.chainDone and G.t >= m.openT then
				m.chainDone = true
				G:Burst(d.cx(c), d.cy(r), Color(255, 150, 60), 10, S(160), S(3))
				G:Sfx("pop", 0.25, 70 + math.random(0, 20))
			end
		end end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.grid then return end
		local gap = S(3)
		local areaH = h - S(170)
		local cs = math.floor(math.min((w - S(20) - gap * (d.cols - 1)) / d.cols, (areaH - gap * (d.rows - 1)) / d.rows))
		local gw, gh = cs * d.cols + gap * (d.cols - 1), cs * d.rows + gap * (d.rows - 1)
		local x0, y0 = (w - gw) / 2, S(90)
		d.cx = function(c) return x0 + (c - 1) * (cs + gap) + cs / 2 end
		d.cy = function(r) return y0 + (r - 1) * (cs + gap) + cs / 2 end
		d.cellAt = function(x, y)
			local c = math.floor((x - x0) / (cs + gap)) + 1
			local r = math.floor((y - y0) / (cs + gap)) + 1
			if r >= 1 and r <= d.rows and c >= 1 and c <= d.cols then return { r, c } end
		end
		GK.Text(string.format("Mines %d", d.mines - d.flags), 16, w / 2, S(72), Color(255, 255, 255, 190), nil, nil, nil, "s")
		GK.RBox(S(10), x0 - S(8), y0 - S(8), gw + S(16), gh + S(16), Color(0, 0, 0), 0.35)
		for r = 1, d.rows do for c = 1, d.cols do
			local cell = d.grid[r][c]
			local x, y = x0 + (c - 1) * (cs + gap), y0 + (r - 1) * (cs + gap)
			local mx, my = x + cs / 2, y + cs / 2
			local shown = cell.open and G.t >= (cell.openT or 0)
			if shown then
				local k = GK.OutBack(math.min(1, (G.t - cell.openT) / 0.2))
				GK.Spr("cell_down", mx, my, cs, cs, 0, cell.mine and (cell.boom and Color(255, 110, 100) or Color(220, 160, 150)) or nil)
				if cell.mine then
					GK.Spr("mine", mx, my, cs * 0.86 * k, cs * 0.86 * k, G.t * 30)
				elseif cell.n > 0 then
					GK.Text(tostring(cell.n), 20, mx, my, NUM_COLS[cell.n], nil, nil, k, "b", false)
				end
			else
				local hover = G.state == "play" and G.mx >= x and G.mx < x + cs and G.my >= y and G.my < y + cs
				local hold = d.holdCell and d.holdCell.r == r and d.holdCell.c == c and not d.holdCell.done and math.min(1, (G.t - d.holdCell.t) / 0.38) or 0
				GK.Spr("cell_up", mx, my, cs, cs, 0, hover and Color(255, 255, 255) or Color(222, 228, 240))
				if hold > 0.15 then GK.Ring(mx, my, cs * 0.38, S(3), Color(255, 90, 90), 1, -90, -90 + 360 * hold) end
				if cell.flag then
					local fk = GK.OutElastic(math.min(1, (G.t - (cell.flagT or 0)) / 0.5))
					GK.Spr("flag", mx + cs * 0.06, my, cs * 0.9 * fk, cs * 0.9 * fk, math.sin(G.t * 3 + c) * 4)
				end
			end
		end end
		local bw, bh = S(170), S(46)
		GK.CanvasButton(G, "mode", w / 2 - bw / 2, y0 + gh + S(16), bw, bh, d.flagMode and "Mode: Flag" or "Mode: Dig",
			d.flagMode and Color(220, 70, 70) or Color(80, 90, 115), color_white)
	end,
})

-- ================= Connect Four =================
local CR, CC = 6, 7

local function C4Drop(board, col, who)
	for r = CR, 1, -1 do
		if board[r][col] == 0 then board[r][col] = who return r end
	end
end

local function C4Win(board, who)
	local dirs = { { 0, 1 }, { 1, 0 }, { 1, 1 }, { 1, -1 } }
	for r = 1, CR do for c = 1, CC do
		if board[r][c] == who then
			for _, dv in ipairs(dirs) do
				local line = { { r, c } }
				for k = 1, 3 do
					local rr, cc = r + dv[1] * k, c + dv[2] * k
					if rr < 1 or rr > CR or cc < 1 or cc > CC or board[rr][cc] ~= who then line = nil break end
					line[#line + 1] = { rr, cc }
				end
				if line then return line end
			end
		end
	end end
end

-- оцінка позиції для бота: вікна з чотирьох клітинок
local function C4Score(board, who)
	local opp = 3 - who
	local score = 0
	for r = 1, CR do if board[r][4] == who then score = score + 3 end end
	local function Win(cells)
		local mine, theirs, empty = 0, 0, 0
		for _, v in ipairs(cells) do
			if v == who then mine = mine + 1 elseif v == opp then theirs = theirs + 1 else empty = empty + 1 end
		end
		if mine == 4 then return 1000 end
		if mine == 3 and empty == 1 then return 6 end
		if mine == 2 and empty == 2 then return 2 end
		if theirs == 3 and empty == 1 then return -8 end
		return 0
	end
	for r = 1, CR do for c = 1, CC do
		if c + 3 <= CC then score = score + Win({ board[r][c], board[r][c + 1], board[r][c + 2], board[r][c + 3] }) end
		if r + 3 <= CR then score = score + Win({ board[r][c], board[r + 1][c], board[r + 2][c], board[r + 3][c] }) end
		if r + 3 <= CR and c + 3 <= CC then score = score + Win({ board[r][c], board[r + 1][c + 1], board[r + 2][c + 2], board[r + 3][c + 3] }) end
		if r + 3 <= CR and c - 3 >= 1 then score = score + Win({ board[r][c], board[r + 1][c - 1], board[r + 2][c - 2], board[r + 3][c - 3] }) end
	end end
	return score
end

local ORDER = { 4, 3, 5, 2, 6, 1, 7 }
local function C4Minimax(board, depth, alpha, beta, maximizing)
	if C4Win(board, 2) then return 100000 + depth end
	if C4Win(board, 1) then return -100000 - depth end
	if depth == 0 then return C4Score(board, 2) end
	local any = false
	if maximizing then
		local best = -math.huge
		for _, c in ipairs(ORDER) do
			local r = C4Drop(board, c, 2)
			if r then
				any = true
				best = math.max(best, C4Minimax(board, depth - 1, alpha, beta, false))
				board[r][c] = 0
				alpha = math.max(alpha, best)
				if alpha >= beta then break end
			end
		end
		return any and best or 0
	else
		local best = math.huge
		for _, c in ipairs(ORDER) do
			local r = C4Drop(board, c, 1)
			if r then
				any = true
				best = math.min(best, C4Minimax(board, depth - 1, alpha, beta, true))
				board[r][c] = 0
				beta = math.min(beta, best)
				if alpha >= beta then break end
			end
		end
		return any and best or 0
	end
end

local function C4Bot(board, depth)
	local bestC, bestV = nil, -math.huge
	for _, c in ipairs(ORDER) do
		local r = C4Drop(board, c, 2)
		if r then
			local v = C4Minimax(board, depth - 1, -math.huge, math.huge, false) + math.random() * 0.5
			board[r][c] = 0
			if v > bestV then bestV, bestC = v, c end
		end
	end
	return bestC
end

local function C4Round(G)
	local d = G.d
	d.board = {}
	for r = 1, CR do d.board[r] = {} for c = 1, CC do d.board[r][c] = 0 end end
	d.discs, d.turn, d.winLine, d.roundEnd = {}, 1, nil, nil
	d.roundT = G.t
end

GK.Register("connect", {
	name = "Connect Four", accent = Color(255, 210, 60), accentInk = Color(60, 40, 0), noIntro = true,
	bg = "bg_wood", bg1 = Color(40, 80, 170),
	scoreName = "Wins in a row",
	how = "Drop your red discs and line up four in a row before the bot does: across, down or diagonally. Each win makes the bot smarter.",
	scoreText = function(G) return G.score .. (G.score == 1 and " win" or " wins") end,
	start = function(G)
		C4Round(G)
	end,
	press = function(G, x, y)
		local d = G.d
		if d.turn ~= 1 or d.roundEnd or not d.colAt then return end
		local c = d.colAt(x)
		if not c then return end
		local r = C4Drop(d.board, c, 1)
		if not r then G:Sfx("tick", 0.3, 60) return end
		d.discs[#d.discs + 1] = { r = r, c = c, who = 1, t = G.t }
		G:Sfx("thud", 0.4, 110)
		d.turn = 2
		d.botT = G.t + 0.55
	end,
	update = function(G, dt)
		local d = G.d
		local function Check(who)
			local line = C4Win(d.board, who)
			if line then
				d.winLine, d.roundEnd, d.winner = line, G.t, who
				if who == 1 then
					G:Add(1)
					G:Confetti(G.w / 2, G.h * 0.4, 60)
					G:Sfx("win", 0.5)
				else
					G:Sfx("lose", 0.45)
				end
				return true
			end
			local full = true
			for c = 1, CC do if d.board[1][c] == 0 then full = false end end
			if full then d.roundEnd, d.winner = G.t, 0 return true end
		end
		if d.turn == 2 and not d.roundEnd and d.botT and G.t >= d.botT then
			d.botT = nil
			if not Check(1) then
				local depth = math.min(6, 3 + G.score)
				local c = C4Bot(d.board, depth)
				if c then
					local r = C4Drop(d.board, c, 2)
					d.discs[#d.discs + 1] = { r = r, c = c, who = 2, t = G.t }
					G:Sfx("thud", 0.4, 95)
				end
				if not Check(2) then d.turn = 1 end
			end
		end
		if d.roundEnd and G.t - d.roundEnd > 1.6 then
			if d.winner == 2 then
				d.roundEnd = math.huge
				G:Over()
			else
				C4Round(G)
			end
		end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.board then return end
		local bw = math.min(w - S(20), (h - S(200)) * CC / CR)
		local cell = bw / CC
		local bh = cell * CR
		local x0, y0 = (w - bw) / 2, S(140) + (h - S(140) - bh) / 2 - S(10)
		d.colAt = function(x)
			local c = math.floor((x - x0) / cell) + 1
			if c >= 1 and c <= CC then return c end
		end
		local status = d.roundEnd and (d.winner == 1 and "You win!" or (d.winner == 2 and "Bot wins" or "Draw")) or (d.turn == 1 and "Your turn" or "Bot is thinking" .. string.rep(".", math.floor(G.t * 3) % 4))
		GK.Text(status, 18, w / 2, S(80), d.turn == 1 and Color(255, 140, 140) or Color(255, 225, 110), nil, nil, nil, "s")
		local ds = cell * 1.0
		if d.turn == 1 and not d.roundEnd then
			local c = d.colAt(G.mx)
			if c then
				local gx = x0 + (c - 0.5) * cell
				GK.Shadow(gx + S(3), y0 - S(6), ds * 0.8, S(10), 0.3)
				GK.Spr("disc_red", gx, y0 - cell * 0.62 + math.sin(G.t * 5) * S(3), ds, ds, 0, nil, 0.9)
			end
		end
		GK.Shadow(w / 2, y0 + bh + S(10), bw * 1.1, S(40), 0.65)
		-- диски падають за дошкою і відскакують
		for _, disc in ipairs(d.discs) do
			local ty = y0 + (disc.r - 0.5) * cell
			local fall = math.min(1, (G.t - disc.t) / (0.12 + disc.r * 0.045))
			local y
			if fall < 1 then
				y = Lerp(fall ^ 2, y0 - cell * 0.6, ty)
			else
				local bt = G.t - disc.t - (0.12 + disc.r * 0.045)
				y = ty - math.max(0, math.sin(math.min(1, bt / 0.18) * math.pi)) * cell * 0.12
			end
			GK.Spr(disc.who == 1 and "disc_red" or "disc_yellow", x0 + (disc.c - 0.5) * cell, y, ds, ds)
		end
		for r = 1, CR do for c = 1, CC do
			GK.SprUV("board_cell", x0 + (c - 1) * cell, y0 + (r - 1) * cell, cell + 0.5, cell + 0.5, 0, 0, 1, 1)
		end end
		GK.RBox(S(4), x0 - S(4), y0 + bh - S(2), bw + S(8), S(8), Color(25, 70, 180))
		if d.winLine then
			local blink = 0.5 + 0.5 * math.sin(G.t * 10)
			for _, p in ipairs(d.winLine) do
				GK.Ring(x0 + (p[2] - 0.5) * cell, y0 + (p[1] - 0.5) * cell, cell * 0.44, S(4), color_white, blink)
			end
		end
	end,
})

-- ================= Target Pop =================
GK.Register("target", {
	name = "Target Pop", accent = Color(255, 80, 90),
	bg = "bg_range", bg1 = Color(36, 36, 46),
	how = "Hit the targets before they shrink away. Gold is 5 points, then red 4, blue 3, black 2. Let 3 targets escape and it's over.",
	start = function(G)
		local d = G.d
		d.targets, d.spawnT, d.lives, d.combo, d.marks = {}, 0.3, 3, 0, {}
	end,
	press = function(G, x, y)
		local d = G.d
		for i = #d.targets, 1, -1 do
			local t = d.targets[i]
			local r = t.r * t.k
			local dist = math.sqrt(GK.Dist2(x, y, t.x, t.y))
			if dist <= r then
				table.remove(d.targets, i)
				local acc = dist / r
				-- кільця мішені: золото 5, червоне 4, синє 3, чорне 2, біле і солома 1
				local pts = acc < 0.18 and 5 or (acc < 0.36 and 4 or (acc < 0.53 and 3 or (acc < 0.7 and 2 or 1)))
				d.combo = d.combo + 1
				local bonus = math.floor(d.combo / 5)
				G:Add(pts + bonus, t.x, t.y - r, pts == 5 and Color(255, 230, 90) or color_white)
				if pts == 5 then G:Float(t.x, t.y - r - S(26), "Bullseye!", Color(255, 230, 90), 18) end
				G:Burst(t.x, t.y, Color(255, 90, 100), 14, S(240), S(4))
				G:Burst(t.x, t.y, color_white, 8, S(180), S(3))
				G:Wave(t.x, t.y, Color(255, 255, 255), r * 1.8)
				G:Sfx("pop", 0.5, 90 + pts * 6)
				d.marks[#d.marks + 1] = { x = x, y = y, t = G.t }
				return
			end
		end
		d.combo = 0
		d.marks[#d.marks + 1] = { x = x, y = y, t = G.t, miss = true }
		G:Sfx("tick", 0.3, 70)
	end,
	update = function(G, dt)
		local d = G.d
		local pace = math.min(1, G.ptime / 90)
		d.spawnT = d.spawnT - dt
		if d.spawnT <= 0 then
			local r = S(34) - pace * S(12)
			local moving = pace > 0.25 and math.random() < pace * 0.6
			d.targets[#d.targets + 1] = {
				x = r + S(10) + math.random() * (G.w - r * 2 - S(20)), y = S(100) + r + math.random() * (G.h - S(130) - r * 2),
				r = r, t0 = G.t, life = 2.2 - pace * 1.0, k = 0,
				vx = moving and (math.random() < 0.5 and -1 or 1) * S(60 + pace * 80) or 0,
			}
			d.spawnT = math.max(0.35, 0.95 - pace * 0.55)
		end
		for i = #d.targets, 1, -1 do
			local t = d.targets[i]
			local age = (G.t - t.t0) / t.life
			t.k = age < 0.15 and GK.OutBack(age / 0.15) or (1 - (age - 0.15) / 0.85) ^ 0.6
			t.x = t.x + t.vx * dt
			if t.x < t.r or t.x > G.w - t.r then t.vx = -t.vx end
			if age >= 1 then
				table.remove(d.targets, i)
				d.lives = d.lives - 1
				d.combo = 0
				d.lostT = G.t
				G:Sfx("hit", 0.4)
				G:Flash(Color(255, 40, 40), 0.15)
				if d.lives <= 0 then G:Over() return end
			end
		end
		for i = #d.marks, 1, -1 do if G.t - d.marks[i].t > 0.6 then table.remove(d.marks, i) end end
	end,
	draw = function(G, w, h)
		local d = G.d
		if not d.targets then return end
		for _, t in ipairs(d.targets) do
			local r = t.r * math.max(0, t.k)
			if r > 1 then
				local age = (G.t - t.t0) / t.life
				local sz = r * 2 * 96 / 92
				GK.Spr("target", t.x, t.y, sz, sz)
				GK.Ring(t.x, t.y, r + S(7), S(3), age > 0.7 and Color(255, 90, 90) or Color(255, 255, 255), 0.65, -90, -90 + 360 * (1 - age))
			end
		end
		for _, m in ipairs(d.marks) do
			local k = (G.t - m.t) / 0.6
			if m.miss then
				GK.Disc(m.x, m.y, S(3), Color(30, 20, 10), 0.6 * (1 - k), 8)
			else
				GK.Ring(m.x, m.y, S(4) + k * S(16), S(2), color_white, 1 - k)
			end
		end
		local cx, cy = G.mx, G.my
		GK.Ring(cx, cy, S(14), S(2), Color(120, 255, 160), 0.9)
		GK.Rect(cx - S(1), cy - S(22), S(2), S(10), Color(120, 255, 160))
		GK.Rect(cx - S(1), cy + S(12), S(2), S(10), Color(120, 255, 160))
		GK.Rect(cx - S(22), cy - S(1), S(10), S(2), Color(120, 255, 160))
		GK.Rect(cx + S(12), cy - S(1), S(10), S(2), Color(120, 255, 160))
		for i = 1, 3 do
			local alive = i <= d.lives
			local k = not alive and d.lostT and i == d.lives + 1 and math.max(0, 1 - (G.t - d.lostT) / 0.3) or 0
			GK.Spr("target", S(18) + (i - 1) * S(22), S(22), S(18) * (1 + k * 0.6), S(18) * (1 + k * 0.6), 0, nil, alive and 1 or 0.25)
		end
		if d.combo >= 5 then GK.Text("Combo x" .. d.combo, 16, w - S(16), S(22), Color(255, 230, 90), TEXT_ALIGN_RIGHT, nil, nil, "s") end
	end,
})

