-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/client/cl_fx.lua
--[[ LD Homecoming · motions / typewriter / seq / bars ]]
LD_Homecoming = LD_Homecoming or {}
LD_Homecoming.FX = LD_Homecoming.FX or {}

local FX = LD_Homecoming.FX
local SFX = LD_Homecoming.SFX
local LDUI = assert(rawget(_G, "LDUI"), "ld_homecoming requires ld_ui")

local function S(v)
	return LDUI.S(v)
end

local function Relayout()
	if LD_Homecoming.RequestLayout then
		LD_Homecoming.RequestLayout()
	end
end

--[[ Resolve LDUI font pack by id (default: terminal for homecoming). ]]
local function PackById(id)
	for _, p in ipairs(LDUI.FontPacks or {}) do
		if p.id == id then return p end
	end
	return { display = "Consolas", body = "Consolas", mono = "Lucida Console" }
end

--[[ Cinematic fonts from LDUI pack "terminal" (Consolas). ]]
function FX.EnsureFonts()
	local pack = PackById("terminal")

	local defs = {
		{ "LDHC.Giant", pack.display, 64, 800 },
		{ "LDHC.Display", pack.display, 52, 700 },
		{ "LDHC.Hero", pack.display, 42, 700 },
		{ "LDHC.Head", pack.display, 28, 700 },
		{ "LDHC.Body", pack.body, 19, 500 },
		{ "LDHC.Sub", pack.body, 17, 500 },
		{ "LDHC.Cap", pack.body, 14, 600 },
		{ "LDHC.Mono", pack.mono, 16, 500 },
		{ "LDHC.Over", pack.body, 13, 700 },
	}
	for _, d in ipairs(defs) do
		surface.CreateFont(d[1], {
			font = d[2],
			size = S(d[3]),
			weight = d[4],
			extended = true,
			antialias = true,
		})
	end
end

--[[ Apply LDUI terminal pack for session (LD.* + LDHC.*).
	@return previous pack id
]]
function FX.PushTerminalPack()
	local prev = LDUI.ActiveFontPack or "lockdown"
	if LDUI.ApplyFontPack then
		LDUI.ApplyFontPack("terminal")
	end
	FX.EnsureFonts()
	return prev
end

--[[ Restore previous LDUI font pack after homecoming. ]]
function FX.PopFontPack(prev)
	if LDUI.ApplyFontPack then
		LDUI.ApplyFontPack(prev or "lockdown")
	end
end

function FX.Smoothstep(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function FX.EaseOutBack(t)
	t = math.Clamp(t, 0, 1)
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * math.pow(t - 1, 3) + c1 * math.pow(t - 1, 2)
end

function FX.EaseOutCubic(t)
	if LDUI.EaseOutCubic then return LDUI.EaseOutCubic(t) end
	t = math.Clamp(t, 0, 1)
	return 1 - (1 - t) ^ 3
end

function FX.EaseInCubic(t)
	if LDUI.EaseInCubic then return LDUI.EaseInCubic(t) end
	t = math.Clamp(t, 0, 1)
	return t * t * t
end

function FX.Reveal(pnl, delay, dur)
	if not IsValid(pnl) then return end
	delay = delay or 0
	dur = dur or 0.35
	pnl:SetAlpha(0)
	if delay <= 0 then
		pnl:AlphaTo(255, dur, 0)
		return
	end
	timer.Simple(delay, function()
		if IsValid(pnl) then pnl:AlphaTo(255, dur, 0) end
	end)
end

function FX.Utf8Len(str)
	str = tostring(str or "")
	if utf8 and utf8.len then return utf8.len(str) or #str end
	return #str
end

function FX.Utf8Prefix(str, n)
	str = tostring(str or "")
	n = math.floor(tonumber(n) or 0)
	if n <= 0 then return "" end
	if not utf8 or not utf8.offset then return string.sub(str, 1, n) end
	local len = utf8.len(str) or #str
	if n >= len then return str end
	local byteEnd = utf8.offset(str, n + 1)
	if not byteEnd then return str end
	return string.sub(str, 1, byteEnd - 1)
end

function FX.TitleDisplay(raw)
	local map = {
		Ancien = "Ancien",
		Initie = "Initié",
		Veteran = "Vétéran",
		Legende = "Légende",
	}
	return map[tostring(raw or "")] or tostring(raw or "")
end

function FX.FormatTime(secs)
	secs = math.floor(tonumber(secs) or 0)
	local h = math.floor(secs / 3600)
	local m = math.floor((secs % 3600) / 60)
	if h > 0 then return string.format("%dh %02dm", h, m) end
	return string.format("%dm", m)
end

function FX.FormatTop(rankInfo, label)
	if not rankInfo or not rankInfo.show then return nil end
	local pct = tonumber(rankInfo.pct) or 0
	local rank = tonumber(rankInfo.rank) or 0
	local n = tonumber(rankInfo.n) or 0
	return string.format("TOP %d%%  ·  rang %d / %d%s", pct, rank, n, label and ("  ·  " .. label) or "")
end

--[[ Sequential reveal queue — one important beat at a time. ]]
function FX.BeginSeq(gap)
	local seq = {
		_steps = {},
		_i = 0,
		_gap = gap or 0.28,
		_alive = true,
	}
	function seq:add(fn)
		self._steps[#self._steps + 1] = fn
		return self
	end
	function seq:wait(sec)
		return self:add(function(done)
			timer.Simple(sec or 0.4, done)
		end)
	end
	function seq:run(onComplete)
		self._onComplete = onComplete
		local function step()
			if not self._alive then return end
			self._i = self._i + 1
			local fn = self._steps[self._i]
			if not fn then
				if self._onComplete then self._onComplete() end
				return
			end
			fn(function()
				Relayout()
				timer.Simple(self._gap, step)
			end)
		end
		step()
	end
	function seq:kill()
		self._alive = false
	end
	return seq
end

--[[ Typewriter (slow). opts.hold = wait for :Arm() before typing. ]]
function FX.TypeLine(parent, text, opts)
	opts = opts or {}
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(opts.tall or 30))
	p:DockMargin(0, 0, 0, S(opts.gap or 8))
	p._full = text or ""
	p._shown = ""
	p._font = opts.font or "LDHC.Body"
	p._col = opts.col
	p._align = opts.align or TEXT_ALIGN_CENTER
	p._cps = (opts.cps or 18) + 26 -- ~44 car/s par defaut
	p._n = 0
	p._acc = 0
	p._done = false
	p._onDone = opts.onDone
	p._sfxEvery = opts.sfxEvery or 3
	p._held = opts.hold == true
	p:SetAlpha(p._held and 0 or 255)
	if not p._held then
		p:SetAlpha(0)
		p:AlphaTo(255, 0.2, 0)
	end

	p.Arm = function(self, done)
		self._held = false
		self._armDone = done
		self:SetAlpha(0)
		self:AlphaTo(255, 0.2, 0)
		Relayout()
	end

	p.Think = function(self)
		if self._held or self._done then return end
		local total = FX.Utf8Len(self._full)
		if self._n >= total then
			self._done = true
			self._shown = self._full
			if self._onDone then self._onDone(self) end
			if self._armDone then self._armDone(self) end
			return
		end
		self._acc = self._acc + FrameTime() * self._cps
		local add = math.floor(self._acc)
		if add < 1 then return end
		self._acc = self._acc - add
		local prev = self._n
		self._n = math.min(total, self._n + add)
		self._shown = FX.Utf8Prefix(self._full, self._n)
		if SFX and math.floor(prev / self._sfxEvery) ~= math.floor(self._n / self._sfxEvery) then
			SFX.Play("type", 0.18, 0.04)
		end
	end

	p.Paint = function(self, w, h)
		if self._held and self._n == 0 then return end
		local col = self._col or LDUI.C.text
		local x = (self._align == TEXT_ALIGN_CENTER) and (w * 0.5) or 0
		draw.SimpleText(self._shown, self._font, x, h * 0.5, col, self._align, TEXT_ALIGN_CENTER)
		if not self._done and not self._held then
			if math.floor(CurTime() * 2) % 2 == 0 then
				surface.SetFont(self._font)
				local tw = surface.GetTextSize(self._shown)
				local cx = (self._align == TEXT_ALIGN_CENTER) and (x + tw * 0.5 + S(2)) or (tw + S(2))
				surface.SetDrawColor(col.r, col.g, col.b, 180)
				surface.DrawRect(cx, h * 0.25, S(2), h * 0.5)
			end
		end
	end
	return p
end

function FX.Hero(parent, text, opts)
	opts = opts or {}
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(opts.tall or 80))
	p:DockMargin(0, S(4), 0, S(opts.gap or 14))
	p._text = text or ""
	p._font = opts.font or "LDHC.Display"
	p._col = opts.col or LDUI.C.red
	p._t = 0
	p._held = opts.hold == true
	p._onDone = opts.onDone
	p:SetAlpha(p._held and 0 or 255)

	p.Arm = function(self, done)
		self._held = false
		self._armDone = done
		self._t = 0
		self:SetAlpha(0)
		self:AlphaTo(255, 0.25, 0)
		Relayout()
	end

	p.Think = function(self)
		if self._held then return end
		if self._t >= 1 then return end
		self._t = math.min(1, self._t + FrameTime() * 1.8)
		if self._t >= 1 then
			if self._onDone then self._onDone(self) end
			if self._armDone then
				local d = self._armDone
				self._armDone = nil
				timer.Simple(0.2, function() if d then d(self) end end)
			end
		end
	end

	p.Paint = function(self, w, h)
		if self._held and self._t == 0 then return end
		local t = FX.EaseOutBack(self._t or 0)
		local base = self._col or LDUI.C.red
		local a = math.floor(255 * math.Clamp(t, 0, 1))
		local yOff = math.floor((1 - math.Clamp(t, 0, 1)) * S(16))
		draw.SimpleText(self._text, self._font, w * 0.5, h * 0.5 + yOff, Color(base.r, base.g, base.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	return p
end

function FX.Loader(parent, label, opts)
	opts = opts or {}
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(opts.tall or 28))
	p:DockMargin(0, 0, 0, S(8))
	p._label = label or "Analyse"
	p._dur = opts.dur or 1.5
	p._t = 0
	p._started = false
	p._done = false
	p._held = opts.hold == true
	p:SetAlpha(p._held and 0 or 255)

	p.Arm = function(self, done)
		self._held = false
		self._armDone = done
		self._t = 0
		self._started = false
		self._done = false
		self:SetAlpha(0)
		self:AlphaTo(255, 0.2, 0)
		Relayout()
	end

	p.Think = function(self)
		if self._held or self._done then return end
		if not self._started then
			self._started = true
			if SFX then SFX.Play("scan", 0.25, 0.2) end
		end
		self._t = math.min(1, self._t + FrameTime() / self._dur)
		if self._t >= 1 then
			self._done = true
			if SFX then SFX.Play("blip", 0.3, 0.05) end
			if self._armDone then self._armDone(self) end
		end
	end

	p.Paint = function(self, w, h)
		if self._held and self._t == 0 then return end
		local col = LDUI.C
		local barW = S(140)
		local x0 = w * 0.5 - barW * 0.5 - S(100)
		local fill = FX.EaseOutCubic(self._t)
		surface.SetDrawColor(col.raised)
		surface.DrawRect(x0, h * 0.35, barW, S(8))
		surface.SetDrawColor(col.red)
		surface.DrawRect(x0, h * 0.35, math.floor(barW * fill), S(8))
		local status = self._done and "OK" or "…"
		draw.SimpleText(self._label .. "  " .. status, "LDHC.Mono", x0 + barW + S(12), h * 0.5, col.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	return p
end

function FX.LevelMeter(parent, target, opts)
	opts = opts or {}
	target = math.floor(tonumber(target) or 0)
	local maxBar = math.max(target, tonumber(opts.maxBar) or math.max(50, target))
	local titles = opts.titles or { "Ancien", "Initié", "Vétéran", "Légende" }
	local titleAt = opts.titleAt
	local thresholds = opts.thresholds or { 9, 24, 49, 999 }

	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(opts.tall or 180))
	p:DockMargin(0, S(8), 0, S(12))
	p._target = target
	p._cur = 0
	p._t = 0
	p._dur = opts.dur or math.Clamp(1.6 + target * 0.05, 2.0, 5.5)
	p._lastTick = -1
	p._done = false
	p._held = opts.hold == true
	p:SetAlpha(p._held and 0 or 255)

	p.Arm = function(self, done)
		self._held = false
		self._armDone = done
		self._t = 0
		self._cur = 0
		self._done = false
		self:SetAlpha(0)
		self:AlphaTo(255, 0.25, 0)
		Relayout()
	end

	p.Think = function(self)
		if self._held or self._done then return end
		self._t = math.min(1, self._t + FrameTime() / self._dur)
		local e = FX.EaseOutCubic(self._t)
		self._cur = math.floor(Lerp(e, 0, self._target) + 0.01)
		if self._cur ~= self._lastTick then
			self._lastTick = self._cur
			if SFX then SFX.Play("tick", 0.18, 0.02) end
		end
		if self._t >= 1 then
			self._cur = self._target
			self._done = true
			if SFX then SFX.Play("done", 0.4, 0.1) end
			if self._armDone then self._armDone(self) end
		end
	end

	p.Paint = function(self, w, h)
		if self._held and self._t == 0 then return end
		local col = LDUI.C
		local cur = self._cur
		draw.SimpleText("NIVEAU", "LDHC.Over", w * 0.5, S(8), col.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(tostring(cur), "LDHC.Giant", w * 0.5, S(24), col.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

		local title = titles[1]
		for i, th in ipairs(thresholds) do
			if cur <= th then
				title = titles[i] or title
				break
			end
		end
		if self._done and titleAt then title = FX.TitleDisplay(titleAt) end
		draw.SimpleText(title, "LDHC.Head", w * 0.5, S(92), col.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

		local barW = math.min(S(460), w * 0.88)
		local barX = (w - barW) * 0.5
		local barY = S(130)
		local barH = S(14)
		surface.SetDrawColor(col.raised)
		surface.DrawRect(barX, barY, barW, barH)
		local pct = maxBar > 0 and (cur / maxBar) or 0
		surface.SetDrawColor(col.red)
		surface.DrawRect(barX, barY, math.floor(barW * math.Clamp(pct, 0, 1)), barH)
		surface.SetDrawColor(col.border)
		surface.DrawOutlinedRect(barX, barY, barW, barH, 1)
		draw.SimpleText(string.format("%d / %d", cur, self._target), "LDHC.Cap", w * 0.5, barY + barH + S(8), col.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
	return p
end

function FX.FillBar(parent, label, value, maxV, opts)
	opts = opts or {}
	value = tonumber(value) or 0
	maxV = math.max(tonumber(maxV) or 1, value, 1)
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(opts.tall or 44))
	p:DockMargin(0, 0, 0, S(10))
	p._label = label or ""
	p._value = value
	p._max = maxV
	p._t = 0
	p._dur = opts.dur or 1.2
	p._done = false
	p._held = opts.hold == true
	p:SetAlpha(p._held and 0 or 255)

	p.Arm = function(self, done)
		self._held = false
		self._armDone = done
		self._t = 0
		self._done = false
		self:SetAlpha(0)
		self:AlphaTo(255, 0.2, 0)
		Relayout()
	end

	p.Think = function(self)
		if self._held or self._done then return end
		local prev = self._t
		self._t = math.min(1, self._t + FrameTime() / self._dur)
		if math.floor(prev * 16) ~= math.floor(self._t * 16) and SFX then
			SFX.Play("tick", 0.12, 0.04)
		end
		if self._t >= 1 then
			self._done = true
			if SFX then SFX.Play("blip", 0.25, 0.05) end
			if self._armDone then self._armDone(self) end
		end
	end

	p.Paint = function(self, w, h)
		if self._held and self._t == 0 then return end
		local col = LDUI.C
		local e = FX.EaseOutCubic(self._t)
		local cur = Lerp(e, 0, self._value)
		draw.SimpleText(self._label, "LDHC.Sub", 0, S(2), col.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(string.format("%.0f", cur), "LDHC.Mono", w, S(2), col.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		local barY = S(24)
		local barH = S(10)
		surface.SetDrawColor(col.raised)
		surface.DrawRect(0, barY, w, barH)
		surface.SetDrawColor(opts.barCol or col.red)
		surface.DrawRect(0, barY, math.floor(w * (cur / self._max)), barH)
	end
	return p
end

function FX.ChipRow(parent, texts, bgKey, opts)
	opts = opts or {}
	if type(bgKey) == "table" then
		opts = bgKey
		bgKey = opts.bgKey
	end
	local row = vgui.Create("DPanel", parent)
	row:Dock(TOP)
	row:SetTall(S(44))
	row:DockMargin(0, S(6), 0, S(10))
	row._held = opts.hold == true
	row:SetAlpha(row._held and 0 or 255)

	local chipCol = LDUI.C.red
	if bgKey == "gold" then chipCol = LDUI.C.gold
	elseif bgKey == "ok" then chipCol = LDUI.C.ok
	elseif bgKey == "classd" then chipCol = LDUI.C.classD
	elseif bgKey == "warn" then chipCol = LDUI.C.warn
	end

	local chips = {}
	local totalW = 0
	for _, t in ipairs(texts or {}) do
		if t and t ~= "" then
			local cw = S(math.max(130, #t * 9 + 40))
			chips[#chips + 1] = { text = t, w = cw }
			totalW = totalW + cw + S(10)
		end
	end
	totalW = math.max(0, totalW - S(10))

	row.Arm = function(self, done)
		self._held = false
		self:SetAlpha(0)
		self:AlphaTo(255, 0.35, 0)
		if SFX then SFX.Play("grant", 0.35, 0.1) end
		Relayout()
		timer.Simple(0.4, function()
			if done then done(self) end
		end)
	end

	row.Paint = function(self, w, h)
		if self._held then return end
		local x = (w - totalW) * 0.5
		for _, c in ipairs(chips) do
			draw.RoundedBox(S(4), x, S(8), c.w, S(28), LDUI.C.card)
			surface.SetDrawColor(chipCol.r, chipCol.g, chipCol.b, 180)
			surface.DrawOutlinedRect(x, S(8), c.w, S(28), 1)
			draw.SimpleText(c.text, "LDHC.Cap", x + c.w * 0.5, S(22), chipCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			x = x + c.w + S(10)
		end
	end
	return row
end

--[[ Lock & load seal for final page. ]]
function FX.ArmedSeal(parent, opts)
	opts = opts or {}
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(opts.tall or 140))
	p:DockMargin(0, S(12), 0, S(8))
	p._t = 0
	p._held = opts.hold == true
	p._phase = 0
	p:SetAlpha(p._held and 0 or 255)

	p.Arm = function(self, done)
		self._held = false
		self._armDone = done
		self._t = 0
		self._phase = 0
		self:SetAlpha(0)
		self:AlphaTo(255, 0.3, 0)
		if SFX then SFX.Play("ok", 0.5, 0.15) end
		Relayout()
	end

	p.Think = function(self)
		if self._held then return end
		self._t = math.min(1, self._t + FrameTime() / 1.8)
		if self._t >= 0.45 and self._phase < 1 then
			self._phase = 1
			if SFX then SFX.Play("done", 0.35, 0.1) end
		end
		if self._t >= 1 and self._armDone then
			local d = self._armDone
			self._armDone = nil
			d(self)
		end
	end

	p.Paint = function(self, w, h)
		if self._held and self._t == 0 then return end
		local col = LDUI.C
		local e = FX.EaseOutCubic(self._t)
		local barW = math.min(S(380), w * 0.75)
		local barH = S(4)
		local cx = w * 0.5
		local y = h * 0.28
		-- closing rails
		local open = (1 - e) * S(80)
		surface.SetDrawColor(col.red)
		surface.DrawRect(cx - barW * 0.5, y, barW * 0.5 - open, barH)
		surface.DrawRect(cx + open, y, barW * 0.5 - open, barH)
		-- center bolt
		local bolt = math.floor(S(18) * e)
		surface.SetDrawColor(col.red.r, col.red.g, col.red.b, math.floor(255 * e))
		surface.DrawRect(cx - bolt * 0.5, y - S(6), bolt, S(16))

		local label = (e < 0.55) and "VERROUILLAGE…" or "LOCK  ·  DOWN"
		draw.SimpleText(label, "LDHC.Head", cx, y + S(36), col.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText("Paré à reprendre du service", "LDHC.Sub", cx, y + S(68), col.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
	return p
end

function FX.Spacer(parent, h)
	local p = vgui.Create("DPanel", parent)
	p:Dock(TOP)
	p:SetTall(S(h or 12))
	p.Paint = function() end
	return p
end

--[[ Helper: seq step that Arms a hold panel. ]]
function FX.SeqArm(pnl)
	return function(done)
		if IsValid(pnl) and pnl.Arm then
			pnl:Arm(done)
		else
			done()
		end
	end
end

