-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_wellness.lua
-- LD Intranet · atelier d'excellence interieure (client)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.WellnessCache = LD_Intranet.WellnessCache or {
	title = "", subtitle = "", gameId = "reflex",
	games = {}, board = {}, myBest = nil, myBests = {},
}

local pendingHost
local sending = false
local playState = nil -- runtime d'une partie

net.Receive(LD_Intranet.NET_WELLNESS, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end
	local len = net.ReadUInt(16)
	local tbl = LD_Intranet.NetUnpack(net.ReadData(len), len) or {}
	LD_Intranet.WellnessCache = {
		title = tbl.title or LD_Intranet.WellnessTitle or "Excellence",
		subtitle = tbl.subtitle or LD_Intranet.WellnessSubtitle or "",
		gameId = tbl.gameId or "reflex",
		games = tbl.games or {},
		board = tbl.board or {},
		myBest = tbl.myBest,
		myBests = tbl.myBests or {},
	}
	sending = false
	if IsValid(pendingHost) and pendingHost._rebuildWellness
		and (pendingHost._hubPage == nil or pendingHost._hubPage == "wellness") then
		pendingHost._rebuildWellness()
	end
end)

function LD_Intranet.RequestWellness(gameId)
	if not LD_Intranet.IsModuleEnabled("wellness") then return end
	net.Start(LD_Intranet.NET_WELLNESS)
	net.WriteString("get")
	net.WriteString(gameId or "")
	net.SendToServer()
end

local function submitScore(gameId, score)
	if sending then return end
	sending = true
	net.Start(LD_Intranet.NET_WELLNESS)
	net.WriteString("submit")
	net.WriteString(gameId)
	net.WriteUInt(math.floor(math.Clamp(tonumber(score) or 0, 0, 4294967295)), 32)
	net.SendToServer()
	timer.Simple(1.5, function() sending = false end)
end

local function fmtScore(gameId, score)
	return LD_Intranet.FormatWellnessScore and LD_Intranet.FormatWellnessScore(gameId, score)
		or tostring(score)
end

--[[
Jeu reflexe : attendre puis cliquer. Clic premature = reset.
@param arena Panel
@param onDone function(ms)
]]
local function startReflex(arena, onDone)
	timer.Remove("LD_Intranet.WellReflex")
	arena:Clear()
	arena.Think = nil
	arena.Paint = nil
	arena.OnMousePressed = nil
	playState = { game = "reflex", phase = "wait", t0 = 0 }

	local hint = vgui.Create("DLabel", arena)
	hint:Dock(FILL)
	hint:SetMouseInputEnabled(false)
	hint:SetContentAlignment(5)
	hint:SetFont("LDN.Body")
	hint:SetTextColor(C.muted)
	hint:SetText("Centre-toi… l'opportunité arrive.\n(Ne clique pas trop tôt.)")

	arena:SetMouseInputEnabled(true)
	arena:SetCursor("hand")
	arena.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT then return end
		if not playState or playState.game ~= "reflex" then return end
		if playState.phase ~= "wait" then return end
		-- Faux depart : annule le timer et recommence
		timer.Remove("LD_Intranet.WellReflex")
		playState.phase = "false"
		arena:Clear()
		local fail = vgui.Create("DLabel", arena)
		fail:Dock(FILL)
		fail:SetContentAlignment(5)
		fail:SetFont("LDN.Body")
		fail:SetTextColor(C.danger or Color(200, 90, 70))
		fail:SetText("Trop tôt. Recentre-toi…")
		timer.Create("LD_Intranet.WellReflex", 0.85, 1, function()
			if not IsValid(arena) then return end
			startReflex(arena, onDone)
		end)
	end

	local delay = math.Rand(1.2, 3.2)
	timer.Create("LD_Intranet.WellReflex", delay, 1, function()
		if not IsValid(arena) or not playState or playState.game ~= "reflex" then return end
		if playState.phase ~= "wait" then return end
		playState.phase = "go"
		playState.t0 = SysTime()
		arena.OnMousePressed = nil
		arena:SetCursor("arrow")
		arena:Clear()
		local go = LDNet.Button(arena, "SAISIS L'OPPORTUNITE", "primary", function()
			if not playState or playState.phase ~= "go" then return end
			local ms = math.floor((SysTime() - playState.t0) * 1000)
			playState = nil
			timer.Remove("LD_Intranet.WellReflex")
			arena:Clear()
			if onDone then onDone(ms) end
		end)
		go:Dock(FILL)
		go:DockMargin(S(24), S(40), S(24), S(40))
	end)
end

--[[
Jeu focus : 20 cibles a cliquer.
@param arena Panel
@param count number
@param onDone function(score)
]]
local function startFocus(arena, count, onDone)
	arena:Clear()
	count = math.Clamp(math.floor(tonumber(count) or 20), 5, 40)
	playState = {
		game = "focus",
		left = count,
		hits = 0,
		t0 = SysTime(),
	}

	local function spawnTarget()
		if not IsValid(arena) or not playState or playState.game ~= "focus" then return end
		if playState.left <= 0 then return end
		arena:Clear()
		local aw, ah = arena:GetWide(), arena:GetTall()
		local bw, bh = S(88), S(36)
		local x = math.random(S(8), math.max(S(8), aw - bw - S(8)))
		local y = math.random(S(8), math.max(S(8), ah - bh - S(8)))
		local btn = LDNet.Button(arena, "ALIGNER", "primary", function()
			if not playState or playState.game ~= "focus" then return end
			playState.hits = playState.hits + 1
			playState.left = playState.left - 1
			if playState.left <= 0 then
				local elapsed = math.max(0.05, SysTime() - playState.t0)
				-- Score : vitesse (plus rapide = plus de points)
				local score = math.floor((playState.hits / elapsed) * 1000)
				playState = nil
				arena:Clear()
				if onDone then onDone(score) end
				return
			end
			spawnTarget()
		end)
		btn:SetPos(x, y)
		btn:SetSize(bw, bh)
		local rem = vgui.Create("DLabel", arena)
		rem:SetPos(S(8), S(4))
		rem:SetSize(S(160), S(20))
		rem:SetFont("LDN.Caption")
		rem:SetTextColor(C.dim)
		rem:SetText(string.format("Restant : %d", playState.left))
	end

	local ready = LDNet.Button(arena, "Demarrer le sprint", "secondary", function()
		if playState then playState.t0 = SysTime() end
		spawnTarget()
	end)
	ready:Dock(FILL)
	ready:DockMargin(S(40), S(50), S(40), S(50))
end

--[[
Porte-sas / blast door (haut ou bas).
@param x number @param y number @param w number @param h number @param lipDown boolean
]]
local function paintFlappySas(x, y, w, h, lipDown)
	if h <= 2 then return end
	x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)

	-- corps acier
	surface.SetDrawColor(28, 34, 38, 255)
	surface.DrawRect(x, y, w, h)
	-- panneau interieur
	surface.SetDrawColor(44, 52, 58, 255)
	surface.DrawRect(x + 4, y + 3, math.max(1, w - 8), math.max(1, h - 6))
	-- joint vertical
	surface.SetDrawColor(62, 74, 80, 255)
	surface.DrawRect(x + math.floor(w * 0.5) - 1, y + 4, 2, math.max(1, h - 8))
	-- rainures horizontales
	surface.SetDrawColor(34, 40, 44, 200)
	for gy = y + S(10), y + h - S(10), S(14) do
		surface.DrawRect(x + 6, gy, math.max(1, w - 12), 1)
	end

	-- bande hazard uniquement sur la levre (passage)
	local lip = S(12)
	local ly = lipDown and (y + h - lip) or y
	local stripeH = S(6)
	local i = 0
	for sx = x - S(5), x + w + S(5), stripeH do
		if i % 2 == 0 then
			surface.SetDrawColor(230, 175, 40, 255)
		else
			surface.SetDrawColor(22, 22, 24, 255)
		end
		surface.DrawRect(sx, ly, stripeH, lip)
		i = i + 1
	end
	-- cadre teal
	surface.SetDrawColor(72, 148, 148, 255)
	surface.DrawOutlinedRect(x - S(5), ly, w + S(10), lip, 2)
	-- led statut
	local ledY = lipDown and (ly - S(6)) or (ly + lip + S(3))
	if ledY >= y and ledY + 4 <= y + h then
		surface.SetDrawColor(80, 210, 140, 255)
		surface.DrawRect(x + math.floor(w * 0.5) - 2, ledY, 4, 4)
	end
end

--[[
Silhouette Class-D (combinaison + casque), orientation selon vel.
@param cx number @param cy number @param r number @param vel number
]]
local function paintFlappyDClass(cx, cy, r, vel)
	cx, cy = math.floor(cx), math.floor(cy)
	local tilt = math.Clamp((vel or 0) / 280, -0.55, 0.75)
	local bodyW, bodyH = math.floor(r * 1.55), math.floor(r * 1.85)
	local hx = cx - math.floor(bodyW * 0.35)
	local hy = cy - math.floor(bodyH * 0.35) + math.floor(tilt * r * 0.35)

	-- ombre douce
	draw.RoundedBox(S(6), hx + 2, hy + 3, bodyW, bodyH, Color(0, 0, 0, 90))

	-- combinaison orange
	draw.RoundedBox(S(6), hx, hy, bodyW, bodyH, Color(232, 128, 36, 255))
	-- bande claire / couture
	surface.SetDrawColor(255, 190, 90, 220)
	surface.DrawRect(hx + math.floor(bodyW * 0.42), hy + 3, 2, bodyH - 6)
	-- plastron
	draw.RoundedBox(S(3), hx + 3, hy + math.floor(bodyH * 0.35), bodyW - 6, math.floor(bodyH * 0.28), Color(210, 105, 28, 255))

	-- casque / tete
	local head = math.floor(r * 1.05)
	local headX = hx + math.floor(bodyW * 0.55)
	local headY = hy - math.floor(head * 0.35)
	draw.RoundedBox(math.floor(head * 0.5), headX, headY, head, head, Color(58, 66, 72, 255))
	-- visiere
	draw.RoundedBox(S(3), headX + 3, headY + math.floor(head * 0.28), head - 5, math.floor(head * 0.38), Color(90, 200, 210, 230))
	surface.SetDrawColor(40, 48, 52, 255)
	surface.DrawOutlinedRect(headX, headY, head, head, 1)

	-- bras / aile (battement)
	local wingY = hy + math.floor(bodyH * 0.3) - math.floor(tilt * S(6))
	draw.RoundedBox(S(3), hx - S(8), wingY, S(10), S(5), Color(232, 128, 36, 255))
	-- jambe
	surface.SetDrawColor(200, 110, 30, 255)
	surface.DrawRect(hx + math.floor(bodyW * 0.25), hy + bodyH - 2, 3, S(5))
	surface.DrawRect(hx + math.floor(bodyW * 0.6), hy + bodyH - 2, 3, S(5))
end

--[[
Flappy Bird SCP : Class-D vs sas de confinement.
@param arena Panel
@param onDone function(score)
]]
local function startFlappy(arena, onDone)
	arena:Clear()
	local gapH = S(112)
	local pipeW = S(44)
	local birdR = S(12)
	local gravity = S(520)
	local flapV = -S(195)
	local speed = S(118)
	-- Ecart horizontal constant entre tous les sas (pas un delai timer)
	local pipeSpacing = S(168)

	playState = {
		game = "flappy",
		alive = true,
		started = false,
		birdY = 0,
		vel = 0,
		pipes = {},
		score = 0,
		last = SysTime(),
	}

	local function finish(score)
		playState = nil
		arena.Think = nil
		arena.Paint = nil
		arena.OnMousePressed = nil
		arena:Clear()
		if onDone then onDone(score) end
	end

	--[[
	@param aw number @param ah number @param x number
	]]
	local function spawnPipe(aw, ah, x)
		local margin = S(16)
		local maxTop = math.max(margin, ah - gapH - margin)
		local top = math.random(margin, maxTop)
		playState.pipes[#playState.pipes + 1] = {
			x = x,
			gapY = top,
			passed = false,
		}
	end

	--[[
	Maintient une file de sas a espacement fixe.
	@param aw number @param ah number
	]]
	local function ensurePipes(aw, ah)
		if #playState.pipes == 0 then
			spawnPipe(aw, ah, math.floor(aw * 0.38))
		end
		-- complete jusqu'a ce que le plus a droite depasse le bord
		for _ = 1, 8 do
			local maxX = -math.huge
			for _, p in ipairs(playState.pipes) do
				if p.x > maxX then maxX = p.x end
			end
			if maxX + pipeSpacing <= aw + pipeSpacing * 0.25 then
				spawnPipe(aw, ah, maxX + pipeSpacing)
			else
				break
			end
		end
	end

	local function flap()
		if not playState or playState.game ~= "flappy" or not playState.alive then return end
		if not playState.started then
			playState.started = true
			playState.last = SysTime()
			local aw = arena:GetWide()
			local ah = arena:GetTall()
			playState.birdY = ah * 0.45
			playState.vel = flapV
			ensurePipes(aw, ah)
			return
		end
		playState.vel = flapV
	end

	arena:SetMouseInputEnabled(true)
	arena:SetCursor("hand")
	arena.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT then flap() end
	end

	arena.Think = function(self)
		if not playState or playState.game ~= "flappy" then
			self.Think = nil
			return
		end
		if not playState.alive or not playState.started then return end

		local now = SysTime()
		local dt = math.min(0.05, now - (playState.last or now))
		playState.last = now

		local aw, ah = self:GetWide(), self:GetTall()
		if aw < 8 or ah < 8 then return end

		playState.vel = playState.vel + gravity * dt
		playState.birdY = playState.birdY + playState.vel * dt

		local birdX = S(56)
		local hit = false
		if playState.birdY - birdR < 0 or playState.birdY + birdR > ah then
			hit = true
		end

		local keep = {}
		for _, p in ipairs(playState.pipes) do
			p.x = p.x - speed * dt
			local left, right = p.x, p.x + pipeW
			local gapTop, gapBot = p.gapY, p.gapY + gapH
			if not p.passed and right < birdX - birdR then
				p.passed = true
				playState.score = playState.score + 1
			end
			if birdX + birdR > left and birdX - birdR < right then
				if playState.birdY - birdR < gapTop or playState.birdY + birdR > gapBot then
					hit = true
				end
			end
			if right > -S(10) then
				keep[#keep + 1] = p
			end
		end
		playState.pipes = keep
		ensurePipes(aw, ah)

		if hit then
			local sc = playState.score or 0
			playState.alive = false
			finish(sc)
		end
	end

	arena.Paint = function(self, w, h)
		-- fond couloir
		surface.SetDrawColor(14, 18, 22, 255)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(22, 30, 34, 255)
		surface.DrawRect(0, 0, w, S(10))
		surface.DrawRect(0, h - S(10), w, S(10))
		surface.SetDrawColor(32, 42, 46, 160)
		for x = 0, w, S(36) do
			surface.DrawRect(x, S(10), 1, h - S(20))
		end

		local st = playState
		if not st or st.game ~= "flappy" then return end

		for _, p in ipairs(st.pipes or {}) do
			local topH = p.gapY
			local botY = p.gapY + gapH
			paintFlappySas(p.x, 0, pipeW, topH, true)
			paintFlappySas(p.x, botY, pipeW, h - botY, false)
		end

		local bx = S(56)
		local by = st.started and st.birdY or (h * 0.45)
		paintFlappyDClass(bx, by, birdR, st.vel or 0)

		draw.SimpleText(tostring(st.score or 0) .. " sas", "LDN.CaptionB",
			w - S(10), S(14), C.teal or C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		if not st.started then
			draw.SimpleText("Clique pour décoller", "LDN.Small",
				w * 0.5, h * 0.72, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local function listGames(cache)
	local games = (cache and cache.games) or {}
	if #games == 0 and LD_Intranet.WellnessGames then
		for _, g in ipairs(LD_Intranet.WellnessGames) do
			games[#games + 1] = g
		end
	end
	return games
end

--[[
Fusionne le score courant avec le record connu (affiche correct avant sync).
@param gameId string
@param score number
@param prev number|nil
@return number
]]
local function bestOf(gameId, score, prev)
	score = math.floor(tonumber(score) or 0)
	if prev == nil then return score end
	prev = math.floor(tonumber(prev) or 0)
	local g = LD_Intranet.GetWellnessGame and LD_Intranet.GetWellnessGame(gameId)
	if g and g.lowerIsBetter then
		return math.min(score, prev)
	end
	return math.max(score, prev)
end

--[[
@param host Panel
]]
function LD_Intranet.BuildWellnessTab(host)
	if not LD_Intranet.IsModuleEnabled("wellness") then return end
	pendingHost = host
	timer.Remove("LD_Intranet.WellReflex")
	playState = nil
	if host._wellView == nil then host._wellView = "picker" end
	LD_Intranet.RequestWellness((LD_Intranet.WellnessCache or {}).gameId or "reflex")

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local cache = LD_Intranet.WellnessCache or {}
		local games = listGames(cache)
		local view = host._wellView or "picker"
		local gameId = host._wellGameId or cache.gameId or "reflex"

		local page = LDNet.Page(host, {
			title = cache.title ~= "" and cache.title or "Atelier d'excellence intérieure",
			subtitle = cache.subtitle ~= "" and cache.subtitle
				or "Parce que le site a besoin de collaborateurs alignés.",
		})

		-- ========== Picker : grandes icones d'apps ==========
		if view ~= "play" then
			LDNet.Section(page, "APPLICATIONS RH")
			local hint = vgui.Create("DLabel", page)
			hint:Dock(TOP)
			hint:SetTall(S(22))
			hint:SetFont("LDN.Small")
			hint:SetTextColor(C.muted)
			hint:SetText("Choisis un module d'alignement. Les records sont individuels.")
			hint:DockMargin(0, 0, 0, Pad("gap"))

			local grid = vgui.Create("DPanel", page)
			grid:Dock(TOP)
			grid:SetTall(S(168))
			grid:SetPaintBackground(false)
			grid:DockMargin(0, 0, 0, Pad("gap"))

			local tile = S(118)
			local gap = S(18)
			local n = math.max(1, #games)
			grid.PerformLayout = function(self)
				local w = self:GetWide()
				local total = n * tile + (n - 1) * gap
				local x0 = math.max(0, math.floor((w - total) * 0.5))
				for i, btn in ipairs(self._btns or {}) do
					if IsValid(btn) then
						btn:SetSize(tile, self:GetTall())
						btn:SetPos(x0 + (i - 1) * (tile + gap), 0)
					end
				end
			end
			grid._btns = {}

			local myBests = cache.myBests or {}
			for i, g in ipairs(games) do
				local btn = vgui.Create("DButton", grid)
				btn:SetText("")
				btn:SetCursor("hand")
				btn:SetTooltip(g.label or g.id)
				btn._hover = 0
				btn._mat = LDNet.IconMat and LDNet.IconMat(g.icon or "")
				btn.Think = function(self)
					self._hover = Lerp(FrameTime() * 14, self._hover or 0, self:IsHovered() and 1 or 0)
				end
				btn.Paint = function(self, w, h)
					local hv = self._hover or 0
					local box = w
					local r = math.floor(box * 0.22)
					local bg = Color(
						math.floor(C.card.r + (C.teal.r - C.card.r) * hv * 0.2),
						math.floor(C.card.g + (C.teal.g - C.card.g) * hv * 0.2),
						math.floor(C.card.b + (C.teal.b - C.card.b) * hv * 0.2),
						255
					)
					draw.RoundedBox(r, 0, 0, box, box, bg)
					local mat = self._mat
					local pad = S(26)
					if mat then
						surface.SetMaterial(mat)
						surface.SetDrawColor(255, 255, 255, math.floor(210 + hv * 45))
						surface.DrawTexturedRect(pad, pad, box - pad * 2, box - pad * 2)
					else
						draw.SimpleText("?", "LDN.Headline", box * 0.5, box * 0.5,
							C.tealBright or C.teal, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					local label = g.shortLabel or g.label or g.id
					draw.SimpleText(label, "LDN.CaptionB", w * 0.5, box + S(6),
						C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
					local best = myBests[g.id]
					if best ~= nil then
						draw.SimpleText(fmtScore(g.id, best), "LDN.Caption", w * 0.5, box + S(24),
							C.teal or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
					else
						draw.SimpleText("Nouveau", "LDN.Caption", w * 0.5, box + S(24),
							C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
					end
					return true
				end
				btn.DoClick = function()
					if LDNet.PlaySfx then LDNet.PlaySfx("click") end
					host._wellView = "play"
					host._wellGameId = g.id
					LD_Intranet.RequestWellness(g.id)
				end
				grid._btns[i] = btn
			end

			local foot = vgui.Create("DLabel", page)
			foot:Dock(TOP)
			foot:SetTall(S(36))
			foot:SetWrap(true)
			foot:SetFont("LDN.Caption")
			foot:SetTextColor(C.dim)
			foot:SetText("Disclaimer RH : ces résultats n'influencent officiellement aucune évaluation. Officieusement, on regarde.")
			foot:DockMargin(0, Pad("gap"), 0, 0)
			return
		end

		-- ========== Vue jeu ==========
		local cur
		for _, g in ipairs(games) do
			if g.id == gameId then cur = g break end
		end

		local topRow = LDNet.Row(page, 36)
		topRow:Dock(TOP)
		topRow:DockMargin(0, 0, 0, Pad("tight"))
		local back = LDNet.Button(topRow, "Applications", "ghost", function()
			timer.Remove("LD_Intranet.WellReflex")
			playState = nil
			host._wellView = "picker"
			rebuild()
		end)
		back:Dock(LEFT)
		back:SetWide(S(120))

		LDNet.Section(page, string.upper(cur and (cur.shortLabel or cur.label) or "SESSION"))
		if cur then
			local blurb = LDNet.Card(page)
			blurb:Dock(TOP)
			blurb:SetTall(S(44))
			blurb:DockMargin(0, 0, 0, Pad("gap"))
			blurb.PaintOver = function(_, w, h)
				draw.SimpleText(LDNet.Truncate(cur.blurb or "", "LDN.Small", w - S(28)),
					"LDN.Small", S(14), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		LDNet.Section(page, "SESSION")
		local arena = LDNet.Card(page)
		arena:Dock(TOP)
		arena:SetTall(S(gameId == "flappy" and 240 or 160))
		arena:DockMargin(0, 0, 0, Pad("tight"))

		local resultLbl = vgui.Create("DLabel", page)
		resultLbl:Dock(TOP)
		resultLbl:SetTall(S(22))
		resultLbl:SetFont("LDN.Small")
		resultLbl:SetTextColor(C.teal or C.text)
		resultLbl:SetText("")
		resultLbl:DockMargin(0, 0, 0, Pad("tight"))

		local startRow = LDNet.Row(page, 36)
		startRow:Dock(TOP)
		startRow:DockMargin(0, 0, 0, Pad("gap"))
		local startBtn = LDNet.Button(startRow, "Lancer la session", "primary", function()
			timer.Remove("LD_Intranet.WellReflex")
			resultLbl:SetText("")
			local function done(score)
				local prev = cache.myBest
				if cache.myBests and cache.myBests[gameId] ~= nil then
					prev = cache.myBests[gameId]
				end
				local record = bestOf(gameId, score, prev)
				local msg = "Score : " .. fmtScore(gameId, score)
					.. "  ·  Record perso : " .. fmtScore(gameId, record)
				resultLbl:SetText(msg)
				if prev == nil or record ~= prev then
					LDNet.Toast("Nouveau record — restes humble.", "ok")
				else
					LDNet.Toast("Session notée. Record inchangé.", "ok")
				end
				submitScore(gameId, score)
				arena.Think = nil
				arena.Paint = nil
				arena.OnMousePressed = nil
				arena:SetCursor("arrow")
				arena:Clear()
				local again = LDNet.Button(arena, "Encore une itération", "ghost", function()
					if IsValid(startBtn) then startBtn:DoClick() end
				end)
				again:Dock(FILL)
				again:DockMargin(S(40), S(50), S(40), S(50))
			end
			if gameId == "flappy" then
				startFlappy(arena, done)
			elseif gameId == "focus" then
				local n = (cur and cur.targetCount) or 20
				startFocus(arena, n, done)
			else
				startReflex(arena, done)
			end
		end)
		startBtn:Dock(LEFT)
		startBtn:SetWide(S(160))

		local shownBest = cache.myBest
		if cache.myBests and cache.myBests[gameId] ~= nil then
			shownBest = cache.myBests[gameId]
		end
		if shownBest ~= nil then
			local best = vgui.Create("DLabel", startRow)
			best:Dock(FILL)
			best:SetContentAlignment(4)
			best:SetFont("LDN.Small")
			best:SetTextColor(C.muted)
			best:SetText("  Ton record : " .. fmtScore(gameId, shownBest))
		end

		LDNet.Section(page, "CLASSEMENT SITE (TOP 15)")
		local board = cache.board or {}
		if #board == 0 then
			local empty = LDNet.Card(page)
			empty:Dock(TOP)
			empty:SetTall(S(44))
			empty.PaintOver = function(_, w, h)
				draw.SimpleText("Aucun collaborateur aligné pour l'instant.", "LDN.Body", S(14), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			for _, e in ipairs(board) do
				local card = LDNet.Card(page)
				card:Dock(TOP)
				card:SetTall(S(40))
				card:DockMargin(0, 0, 0, Pad("tight"))
				local rank = tonumber(e.rank) or 0
				local me = IsValid(LocalPlayer()) and (LocalPlayer():SteamID64() or "") == tostring(e.steamid)
				card.PaintOver = function(_, w, h)
					if me then
						surface.SetDrawColor((C.teal or Color(72, 148, 148)).r, 148, 148, 40)
						surface.DrawRect(0, 0, w, h)
					end
					draw.SimpleText("#" .. tostring(rank), "LDN.CaptionB", S(14), h * 0.5, C.teal or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(LDNet.Truncate(e.name or "?", "LDN.Body", w - S(140)),
						"LDN.Body", S(48), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(fmtScore(gameId, e.score), "LDN.CaptionB", w - S(14), h * 0.5, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end
			end
		end

		local foot = vgui.Create("DLabel", page)
		foot:Dock(TOP)
		foot:SetTall(S(36))
		foot:SetWrap(true)
		foot:SetFont("LDN.Caption")
		foot:SetTextColor(C.dim)
		foot:SetText("Disclaimer RH : ces résultats n'influencent officiellement aucune évaluation. Officieusement, on regarde.")
		foot:DockMargin(0, Pad("gap"), 0, 0)
	end

	host._rebuildWellness = rebuild
	rebuild()
end


