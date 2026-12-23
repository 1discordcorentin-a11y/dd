-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/client/cl_shell.lua
--[[ LD Homecoming · fullscreen shell — contenu centré, motions, SFX ]]
LD_Homecoming = LD_Homecoming or {}

local LDUI = assert(rawget(_G, "LDUI"), "ld_homecoming requires ld_ui")
local FX = LD_Homecoming.FX
local SFX = LD_Homecoming.SFX
local NET = LD_Homecoming.NET
local Meta = LD_Homecoming.Pages.Meta

local State = {
	fr = nil,
	token = "",
	replayOnly = false,
	snap = nil,
	queue = {},
	pageMap = {},
	idx = 1,
	claimed = false,
	strip = {},
	busy = false,
	animReady = false,
}

local function S(v)
	return LDUI.S(v)
end

local function C()
	return LDUI.C
end

local function BuildQueue(snap)
	local q = { "splash", "boot", "identity" }
	local pages = snap.pages or {}
	local has = {}
	for _, p in ipairs(pages) do
		if p.id then has[p.id] = p end
	end
	local order = { "level", "science", "guard", "whitelist", "donor", "chess", "title", "budget" }
	for _, id in ipairs(order) do
		if has[id] then q[#q + 1] = id end
	end
	if snap.has_legacy == false then
		return { "splash", "boot", "empty", "home" }, has
	end
	q[#q + 1] = "home"
	return q, has
end

local function UpdateStrip(id, page)
	local strip = State.strip
	if id == "level" and page then
		strip.level = page.level
		strip.free = (strip.free or 0) + (page.free or 0)
		strip.jetons = (strip.jetons or 0) + (page.jetons or 0)
	elseif id == "guard" and page then
		strip.free = (strip.free or 0) + (page.pts or 0)
	elseif id == "donor" and page then
		strip.free = (strip.free or 0) + (page.free or 0)
		strip.jetons = (strip.jetons or 0) + (page.jetons or 0)
	elseif id == "chess" and page then
		strip.free = (strip.free or 0) + (page.free or 0)
	elseif id == "budget" and page then
		strip.jetons = page.jetons or strip.jetons
		strip.free = page.free_total or strip.free
	end
end

--[[ IsUIOpen() — true while homecoming shell is up (blocks other spawn UIs). ]]
function LD_Homecoming.IsUIOpen()
	return LD_Homecoming._uiBlocking == true
end

local function CloseUI()
	if SFX then SFX.StopBoot() end
	if State.fontPackPrev then
		FX.PopFontPack(State.fontPackPrev)
		State.fontPackPrev = nil
	end
	local fr = State.fr
	State.fr = nil
	net.Start(NET.CLOSE)
	net.SendToServer()
	if not IsValid(fr) then
		LD_Homecoming._uiBlocking = false
		hook.Run("LD_Homecoming.UIClosed")
		return
	end
	fr._closing = true
	fr:SetMouseInputEnabled(false)
	fr:SetKeyboardInputEnabled(false)
	fr._closeT = 0
	fr.Think = function(self)
		self._closeT = math.min(1, (self._closeT or 0) + FrameTime() / 0.16)
		local e = FX.EaseInCubic(self._closeT)
		self:SetAlpha(math.floor(Lerp(e, 255, 0)))
		if self._closeT >= 1 then
			if IsValid(self) then self:Remove() end
			LD_Homecoming._uiBlocking = false
			hook.Run("LD_Homecoming.UIClosed")
		end
	end
end

local function MeasureBodyHeight()
	if not IsValid(State.body) then return S(200) end
	local h = S(8)
	for _, child in ipairs(State.body:GetChildren()) do
		if IsValid(child) and child:IsVisible() then
			local _, mt, _, mb = child:GetDockMargin()
			h = h + child:GetTall() + (mt or 0) + (mb or 0)
		end
	end
	return math.max(S(200), h + S(24))
end

--[[ Center content column. No InvalidateLayout(true) — avoids PerformLayout loops. ]]
local function LayoutStage()
	if State._layoutBusy then return end
	if not IsValid(State.stage) or not IsValid(State.col) then return end
	State._layoutBusy = true

	local stage = State.stage
	local col = State.col
	local sw, sh = stage:GetWide(), stage:GetTall()
	if sw < 1 or sh < 1 then
		State._layoutBusy = false
		return
	end

	local maxW = math.min(S(820), math.floor(sw * 0.72))
	local bodyH = MeasureBodyHeight()
	if IsValid(State.body) and State.body:GetTall() ~= bodyH then
		State.body:SetTall(bodyH)
	end
	local h = math.min(bodyH + S(8), sh - S(16))
	col:SetSize(maxW, h)
	col:SetPos(math.floor((sw - maxW) * 0.5), math.floor(math.max(0, (sh - h) * 0.5)))

	State._layoutBusy = false
end

function LD_Homecoming.RequestLayout()
	if State._layoutQueued then return end
	State._layoutQueued = true
	timer.Simple(0, function()
		State._layoutQueued = false
		LayoutStage()
	end)
end

local function SyncNextButton()
	if not IsValid(State.btnNext) then return end
	local ready = State.animReady == true
	State.btnNext:SetEnabled(ready)
	State.btnNext:SetCursor(ready and "hand" or "arrow")
	State.btnNext._locked = not ready
end

--[[ Gate SUIVANT until page seq animations finish.
	@param ready boolean
]]
function LD_Homecoming.SetAnimReady(ready)
	State.animReady = ready == true
	SyncNextButton()
	if not IsValid(State.stripLbl) then return end
	local id = State.queue[State.idx]
	if State.animReady then
		if id == "splash" then
			State.stripLbl._hint = "Clique sur INITIALISER pour continuer"
		elseif id == "home" then
			State.stripLbl._hint = "Clique sur ENTRER SUR LE SITE pour continuer"
		else
			State.stripLbl._hint = "Clique sur SUIVANT pour continuer"
		end
	else
		State.stripLbl._hint = "Reconstruction en cours…"
	end
end

local function RefreshPage()
	if not IsValid(State.fr) then return end
	FX.EnsureFonts()
	local id = State.queue[State.idx] or "home"
	local meta = Meta[id] or {}
	local page = State.pageMap[id]
	local snap = State.snap or {}

	State.fr._title = meta.title or "Archives"
	State.fr._overline = meta.overline or "SITE // ARCHIVES"
	if State.replayOnly then
		State.fr._overline = (State.fr._overline or "") .. "  ·  DÉJÀ INTÉGRÉES"
	end
	State.fr._stepIdx = State.idx
	State.fr._stepMax = #State.queue

	LD_Homecoming.SetAnimReady(false)

	if IsValid(State.body) then
		LD_Homecoming.Pages.Build(State.body, id, page, snap)
	end
	LD_Homecoming.RequestLayout()

	if IsValid(State.stripLbl) then
		local st = State.strip
		State.stripLbl._text = string.format(
			"Reconstruit  ·  niv %s  ·  %s pts  ·  %s jetons",
			tostring(st.level or "—"),
			tostring(st.free or 0),
			tostring(st.jetons or 0)
		)
	end

	local isHome = (id == "home")
	local isEmpty = (id == "empty")
	local isSplash = (id == "splash")
	if IsValid(State.btnNext) then
		if isSplash then
			State.btnNext._label = "INITIALISER  →"
			State.btnNext._variant = "primary"
		elseif isHome then
			State.btnNext._label = "ENTRER SUR LE SITE"
			State.btnNext._variant = "ok"
		elseif isEmpty then
			State.btnNext._label = "FERMER"
			State.btnNext._variant = "secondary"
		else
			State.btnNext._label = "SUIVANT  →"
			State.btnNext._variant = "primary"
		end
	end

	if IsValid(State.btnSkip) then
		local showSkip = not isHome and not isEmpty
		State.btnSkip:SetVisible(showSkip)
	end

	if IsValid(State.stripLbl) then
		if isSplash then
			State.stripLbl._text = "Allumage du terminal Site"
		end
	end
	-- hint set by SetAnimReady

	if IsValid(State.stage) then
		State.stage:SetAlpha(0)
		State.stage:AlphaTo(255, 0.32, 0)
	end
	if SFX and not isSplash then
		SFX.Play("page", 0.3, 0.08)
	end
end

local function ClaimIfNeeded()
	if State.replayOnly or State.claimed then return end
	if not State.snap or State.snap.has_legacy == false then return end
	State.claimed = true
	net.Start(NET.CLAIM_REQ)
	net.WriteString(State.token)
	net.SendToServer()
end

local function GoNext()
	if State.busy then return end
	if not State.animReady then return end
	if SFX then SFX.Play("next", 0.35, 0.05) end

	local id = State.queue[State.idx]
	local page = State.pageMap[id]
	if id and page then
		UpdateStrip(id, page)
	end

	if id == "home" or id == "empty" then
		CloseUI()
		return
	end

	local nextId = State.queue[State.idx + 1]
	if nextId == "home" then
		ClaimIfNeeded()
	end

	State.busy = true
	if IsValid(State.stage) then
		State.stage:AlphaTo(0, 0.14, 0, function()
			State.idx = State.idx + 1
			State.busy = false
			if State.idx > #State.queue then
				CloseUI()
				return
			end
			RefreshPage()
		end)
	else
		State.idx = State.idx + 1
		State.busy = false
		if State.idx > #State.queue then
			CloseUI()
			return
		end
		RefreshPage()
	end
end

--[[ PASSER: saute le reste du parcours (claim inclus) vers la page finale. ]]
local function SkipToEnd()
	if State.busy then return end
	local id = State.queue[State.idx]
	if id == "home" or id == "empty" then
		if State.animReady then GoNext() end
		return
	end

	if LD_Homecoming._pageSeq then
		LD_Homecoming._pageSeq:kill()
	end

	for i = State.idx, #State.queue do
		local pid = State.queue[i]
		if pid and pid ~= "home" and pid ~= "empty" and pid ~= "splash" and pid ~= "boot" then
			UpdateStrip(pid, State.pageMap[pid])
		end
	end

	ClaimIfNeeded()

	local target = #State.queue
	for i, pid in ipairs(State.queue) do
		if pid == "home" or pid == "empty" then
			target = i
			break
		end
	end

	if SFX then SFX.Play("page", 0.3, 0.08) end
	State.idx = target
	RefreshPage()
end

local function OpenUI(token, replayOnly, snap)
	if not LDUI or not LDUI.PaintBlur then
		chat.AddText(Color(194, 59, 59), "[ld_homecoming] ", color_white, "LDUI manquant — active ld_ui.")
		return
	end

	-- Yield ld_identity (and similar) so two MakePopup shells never stack
	if LD_Identity and LD_Identity.YieldToHomecoming then
		LD_Identity.YieldToHomecoming()
	end
	LD_Homecoming._uiBlocking = true

	State.fontPackPrev = FX.PushTerminalPack()

	if IsValid(State.fr) then
		State.fr:Remove()
	end

	State.token = token
	State.replayOnly = replayOnly
	State.snap = snap
	State.claimed = replayOnly
	State.strip = {}
	State.busy = false
	State.queue, State.pageMap = BuildQueue(snap)
	State.idx = 1

	local fr = vgui.Create("EditablePanel")
	fr:SetSize(ScrW(), ScrH())
	fr:SetPos(0, 0)
	fr:MakePopup()
	fr:SetKeyboardInputEnabled(true)
	fr:SetMouseInputEnabled(true)
	fr._lduiFrame = true
	fr._lduiMenuIdle = false
	fr._opening = true
	fr._openT = 0
	fr._title = "Archives"
	fr._overline = "SITE // HOMECOMING"
	fr._stepIdx = 1
	fr._stepMax = #State.queue
	fr:SetAlpha(0)
	State.fr = fr

	fr.Paint = function(self, w, h)
		local col = C()
		LDUI.PaintBlur(self, 1)
		surface.SetDrawColor(col.bg.r, col.bg.g, col.bg.b, 255)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(col.void.r, col.void.g, col.void.b, 230)
		surface.DrawRect(0, 0, w, h)

		local t = CurTime()
		local mistH = math.max(S(80), math.floor(h * 0.42))
		local span = math.max(1, h - mistH)
		local drift1 = math.floor((math.sin(t * 0.22) * 0.5 + 0.5) * span)
		local drift2 = math.floor((math.sin(t * 0.15 + 2.0) * 0.5 + 0.5) * span)

		surface.SetMaterial(LDUI.Mat.gradDown)
		surface.SetDrawColor(col.raised.r, col.raised.g, col.raised.b, 55 + math.sin(t * 0.5) * 8)
		surface.DrawTexturedRect(0, drift1 - S(12), w, mistH)
		surface.SetMaterial(LDUI.Mat.gradUp)
		surface.SetDrawColor(col.card.r, col.card.g, col.card.b, 40 + math.cos(t * 0.35) * 6)
		surface.DrawTexturedRect(0, drift2, w, mistH)

		surface.SetMaterial(LDUI.Mat.gradLeft)
		surface.SetDrawColor(0, 0, 0, 70)
		surface.DrawTexturedRect(0, 0, math.floor(w * 0.4), h)
		surface.SetMaterial(LDUI.Mat.gradRight)
		surface.SetDrawColor(0, 0, 0, 55)
		surface.DrawTexturedRect(w - math.floor(w * 0.35), 0, math.floor(w * 0.35), h)

		-- Soft red wash (Site accent)
		surface.SetMaterial(LDUI.Mat.gradDown)
		surface.SetDrawColor(col.red.r, col.red.g, col.red.b, 10 + math.sin(t * 0.6) * 4)
		surface.DrawTexturedRect(0, drift1, w, mistH)

		surface.SetMaterial(LDUI.Mat.gradDown)
		surface.SetDrawColor(0, 0, 0, 160)
		surface.DrawTexturedRect(0, 0, w, S(200))
		surface.SetMaterial(LDUI.Mat.gradUp)
		surface.SetDrawColor(0, 0, 0, 190)
		surface.DrawTexturedRect(0, h - S(240), w, S(240))

		local wipe = self._deptWipe or 1
		surface.SetDrawColor(col.red)
		surface.DrawRect(0, 0, math.floor(w * wipe), S(3))
	end

	fr.Think = function(self)
		if self._closing then return end
		if not self._opening then return end
		self._openT = math.min(1, self._openT + FrameTime() / 0.2)
		local e = FX.EaseOutCubic(self._openT)
		self:SetAlpha(math.floor(Lerp(math.min(1, e * 1.2), 0, 255)))
		self._deptWipe = e
		if self._openT >= 1 then
			self._opening = false
			self:SetAlpha(255)
			self._deptWipe = 1
			self.Think = nil
		end
	end

	local hookId = "LD_Homecoming_Resize." .. tostring(fr)
	hook.Add("OnScreenSizeChanged", hookId, function()
		if not IsValid(fr) then
			hook.Remove("OnScreenSizeChanged", hookId)
			return
		end
		FX.EnsureFonts()
		fr:SetSize(ScrW(), ScrH())
		fr:SetPos(0, 0)
		LayoutStage()
	end)
	fr.OnRemove = function()
		hook.Remove("OnScreenSizeChanged", hookId)
		if State.fontPackPrev then
			FX.PopFontPack(State.fontPackPrev)
			State.fontPackPrev = nil
		end
		if SFX then SFX.StopBoot() end
	end

	local header = vgui.Create("DPanel", fr)
	header:Dock(TOP)
	header:SetTall(S(96))
	header.Paint = function(_, w, h)
		draw.SimpleText(fr._overline or "", "LDHC.Over", w * 0.5, S(26), C().muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(fr._title or "", "LDHC.Head", w * 0.5, S(48), C().text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		local n = math.max(1, fr._stepMax or 1)
		local cur = math.Clamp(fr._stepIdx or 1, 1, n)
		local barW = math.min(S(280), w * 0.4)
		local barX = (w - barW) * 0.5
		local barY = S(80)
		local gap = S(3)
		local segW = math.floor((barW - gap * (n - 1)) / n)
		for i = 1, n do
			local x = barX + (i - 1) * (segW + gap)
			local done = i < cur
			local active = i == cur
			surface.SetDrawColor(active and C().red or (done and C().ok or C().borderHover))
			surface.DrawRect(x, barY, math.max(2, segW), S(2))
		end
	end

	local footer = vgui.Create("DPanel", fr)
	footer:Dock(BOTTOM)
	footer:SetTall(S(100))
	footer:DockPadding(S(48), S(18), S(48), S(24))
	footer.Paint = function(_, w, h)
		surface.SetDrawColor(C().border)
		surface.DrawRect(S(48), 0, w - S(96), 1)
	end

	local stripLbl = vgui.Create("DPanel", footer)
	stripLbl:Dock(FILL)
	stripLbl._text = "Reconstruit  ·  —"
	stripLbl._hint = "Clique sur SUIVANT pour continuer"
	stripLbl.Paint = function(self, w, h)
		draw.SimpleText(self._text, "LDHC.Cap", 0, h * 0.32, C().muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self._hint or "", "LDHC.Cap", 0, h * 0.68, C().dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	State.stripLbl = stripLbl

	local btn = LDUI.Button(footer, "SUIVANT  →", "primary", function()
		GoNext()
	end)
	btn:Dock(RIGHT)
	btn:SetWide(S(280))
	btn:SetTall(S(56))
	btn._font = "LD.Subhead"
	-- Bevel silhouette (HG+BD) over primary paint
	btn.Paint = function(self, w, h)
		local locked = self._locked or not self:IsEnabled()
		local hv = locked and 0 or (self._hover or 0)
		local cut = S(10)
		local fill = Color(
			math.floor(Lerp(hv, 28, 40)),
			math.floor(Lerp(hv, 10, 14)),
			math.floor(Lerp(hv, 12, 16)),
			locked and 140 or 235
		)
		local border = locked and C().dim or C().red
		LDUI.PaintBevel(0, 0, w, h, cut, fill, border)
		surface.SetDrawColor(border.r, border.g, border.b, locked and 80 or math.floor(160 + hv * 80))
		surface.DrawRect(cut + S(6), h - S(4), w - cut * 2 - S(12), S(2))
		local fg = locked and C().disabled or C().text
		draw.SimpleText(self._label or "SUIVANT", self._font or "LD.Subhead", w * 0.5, h * 0.5, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	State.btnNext = btn

	local btnSkip = LDUI.Button(footer, "PASSER", "ghost", function()
		SkipToEnd()
	end)
	btnSkip:Dock(RIGHT)
	btnSkip:SetWide(S(110))
	btnSkip:SetTall(S(40))
	btnSkip:DockMargin(0, S(8), S(14), S(8))
	btnSkip._font = "LD.Caption"
	-- Same bevel language as SUIVANT, muted / discreet
	btnSkip.Paint = function(self, w, h)
		local hv = self._hover or 0
		local cut = S(7)
		local fill = Color(18, 18, 18, math.floor(Lerp(hv, 90, 130)))
		local border = Color(C().dim.r, C().dim.g, C().dim.b, math.floor(Lerp(hv, 70, 120)))
		LDUI.PaintBevel(0, 0, w, h, cut, fill, border)
		local fg = Color(C().dim.r, C().dim.g, C().dim.b, math.floor(Lerp(hv, 140, 200)))
		draw.SimpleText("PASSER", self._font or "LD.Caption", w * 0.5, h * 0.5, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	State.btnSkip = btnSkip

	local stage = vgui.Create("DPanel", fr)
	stage:Dock(FILL)
	stage.Paint = function() end
	stage.PerformLayout = function()
		LD_Homecoming.RequestLayout()
	end
	State.stage = stage

	local col = vgui.Create("DPanel", stage)
	col.Paint = function() end
	State.col = col

	local body = vgui.Create("DPanel", col)
	body:Dock(TOP)
	body:SetTall(S(400))
	body.Paint = function() end
	State.body = body

	RefreshPage()
end

net.Receive(NET.OPEN_OK, function()
	-- Reserve the screen before deferred UI construction can yield to identity.
	LD_Homecoming._uiBlocking = true
	LD_Homecoming._autoPending = false
	if LD_Identity and LD_Identity.YieldToHomecoming then
		LD_Identity.YieldToHomecoming()
	end
	local token = net.ReadString()
	local replayOnly = net.ReadBool()
	local raw = net.ReadString()
	local snap = util.JSONToTable(raw) or {}

	local function boot()
		if not LDUI or not LDUI.PaintBlur then return false end
		OpenUI(token, replayOnly, snap)
		return true
	end

	if not boot() then
		hook.Add("InitPostEntity", "LD_Homecoming_BootUI", function()
			if boot() then
				hook.Remove("InitPostEntity", "LD_Homecoming_BootUI")
			end
		end)
		timer.Simple(0.5, function()
			if not IsValid(State.fr) then boot() end
		end)
	end
end)

net.Receive(NET.CLAIM_RES, function()
	local ok = net.ReadBool()
	local reason = net.ReadString()
	net.ReadString()
	if IsValid(State.stripLbl) then
		if ok then
			State.stripLbl._text = (State.stripLbl._text or "") .. "  ·  sync OK"
		else
			State.stripLbl._text = "Sync: " .. tostring(reason)
		end
	end
end)

--[[ Open homecoming UI (hub / external).
	@param source string|nil "hub"|"command"|…
]]
function LD_Homecoming.RequestOpen(source)
	net.Start(NET.OPEN_REQ)
	net.WriteString(tostring(source or "client"))
	net.SendToServer()
end

hook.Add("PlayerButtonDown", "LD_Homecoming_Space", function(ply, btn)
	if ply ~= LocalPlayer() then return end
	if not IsValid(State.fr) then return end
	if btn == KEY_SPACE or btn == KEY_ENTER then
		GoNext()
		return true
	end
	if btn == KEY_ESCAPE then
		local id = State.queue[State.idx]
		if id == "home" or id == "empty" then
			CloseUI()
		end
		return true
	end
end)

