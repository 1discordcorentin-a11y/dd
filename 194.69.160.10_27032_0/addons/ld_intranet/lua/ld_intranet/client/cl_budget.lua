-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_budget.lua
-- LD Intranet · budget (vue commune + gestion Admin) · .cursor/DESIGN_NET.md
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

LD_Intranet.BudgetCache = LD_Intranet.BudgetCache or {
	canManage = false,
	canClearCd = false,
	global = 600000000,
	parts = { ops = 10, rech = 35, secu = 35, admin = 20 },
	cooldownLeft = 0,
	updatedAt = 0,
	updatedBy = "",
}

local pendingView
local pendingManage
local nextBudgetRequest = 0

--[[
Demande sync budget serveur.
]]
function LD_Intranet.RequestBudget()
	local now = CurTime()
	if nextBudgetRequest > now then return end
	nextBudgetRequest = now + 1
	net.Start(LD_Intranet.NET_BUDGET)
	net.WriteString("get")
	net.SendToServer()
end

net.Receive(LD_Intranet.NET_BUDGET, function()
	local op = net.ReadString() or ""
	if op ~= "sync" then return end

	LD_Intranet.BudgetCache = {
		canManage = net.ReadBool(),
		canClearCd = net.ReadBool(),
		global = net.ReadUInt(32),
		parts = {
			ops = net.ReadUInt(7),
			rech = net.ReadUInt(7),
			secu = net.ReadUInt(7),
			admin = net.ReadUInt(7),
		},
		cooldownLeft = net.ReadUInt(16),
		updatedAt = net.ReadUInt(32),
		updatedBy = net.ReadString() or "",
	}
	LD_Intranet._budgetSending = nil
	timer.Remove("LD_Intranet.BudgetSendUnlock")

	-- main partage : ignorer si un autre onglet hub est actif
	if IsValid(pendingView) and pendingView._rebuildBudget
		and (pendingView._hubPage == nil or pendingView._hubPage == "budget") then
		pendingView._rebuildBudget()
	end
	if IsValid(pendingManage) and pendingManage._rebuildBudgetManage
		and (pendingManage._hubPage == nil or pendingManage._hubPage == "budget_mgr") then
		pendingManage._clearDraft = true
		pendingManage._rebuildBudgetManage()
	end
end)

--[[
Envoie mutation budget.
@param op string  set|reset
@param writeFn function|nil
]]
local function sendBudget(op, writeFn)
	net.Start(LD_Intranet.NET_BUDGET)
	net.WriteString(op)
	if writeFn then writeFn() end
	net.SendToServer()
end

--[[
Libelle cooldown restant.
@param sec number
@return string
]]
local function cooldownLabel(sec)
	sec = tonumber(sec) or 0
	if sec <= 0 then return "Disponible" end
	local m = math.floor(sec / 60)
	local s = sec % 60
	if m > 0 then
		return string.format("%d min %02d s", m, s)
	end
	return string.format("%d s", s)
end

--[[
Prépare les paliers d'un département et leur état à partir du pourcentage synchronisé.
@param partId string
@param pct number
@return table, number
]]
local function budgetTiers(partId, pct)
	local tiers = {}
	local activeCount = 0
	for _, tier in ipairs((LD_Intranet.BudgetTiers or {})[partId] or {}) do
		local active = pct > tier.threshold or (not tier.strict and pct == tier.threshold)
		tiers[#tiers + 1] = {
			threshold = tier.threshold,
			label = tier.label,
			condition = (tier.strict and "> " or "≥ ") .. tier.threshold .. " %",
			marker = (tier.strict and ">" or "≥") .. tier.threshold .. "%",
			active = active,
		}
		if active then activeCount = activeCount + 1 end
	end
	table.sort(tiers, function(a, b) return a.threshold < b.threshold end)
	return tiers, activeCount
end

--[[
Jauge 0-100 avec repères cliquables. Les repères trop proches partagent un bouton.
@param parent Panel
@param entry table
@param getSelected function
@param selectTier function
]]
local function buildTierGauge(parent, entry, getSelected, selectTier)
	local gauge = vgui.Create("DPanel", parent)
	gauge:Dock(TOP)
	gauge:SetTall(S(46))
	local pad = S(24)
	local trackY = S(25)
	local trackH = S(6)
	local markerWidth = S(36)

	gauge.Paint = function(_, w)
		local trackW = math.max(1, w - pad * 2)
		draw.RoundedBox(S(3), pad, trackY, trackW, trackH, C.inset)
		if entry.pct > 0 then
			draw.RoundedBox(S(3), pad, trackY, trackW * entry.pct / 100, trackH, entry.color)
		end
		for _, tier in ipairs(entry.tiers) do
			local x = pad + trackW * tier.threshold / 100
			surface.SetDrawColor(tier.active and C.ok or C.muted)
			surface.DrawRect(x - S(1), trackY - S(4), math.max(1, S(2)), trackH + S(8))
		end
		draw.SimpleText("0 %", "LDN.Caption", pad, S(34), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText("100 %", "LDN.Caption", w - pad, S(34), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	gauge.PerformLayout = function(self, w)
		if self._layoutWidth == w or w <= pad * 2 then return end
		self._layoutWidth = w
		self:Clear()
		local trackW = w - pad * 2
		local groups = {}
		for i, tier in ipairs(entry.tiers) do
			local x = pad + trackW * tier.threshold / 100
			local group = groups[#groups]
			if group and x - group.lastX < markerWidth then
				group.last = i
				group.lastX = x
			else
				groups[#groups + 1] = { first = i, last = i, firstX = x, lastX = x }
			end
		end

		for _, group in ipairs(groups) do
			local first = entry.tiers[group.first]
			local count = group.last - group.first + 1
			local markerText = count > 1 and ("×" .. count) or first.marker
			local markerColor = first.active and C.ok or C.muted
			if first.active ~= entry.tiers[group.last].active then markerColor = C.text end
			local left = group.firstX - markerWidth * 0.5
			local right = group.lastX + markerWidth * 0.5
			local button = LDNet.Button(self, "", "ghost", function(pnl)
				local mx, my = pnl:CursorPos()
				if my >= S(19) and count > 1 then
					local nearest = group.first
					local distance = math.huge
					for j = group.first, group.last do
						local x = pad + trackW * entry.tiers[j].threshold / 100
						local delta = math.abs(x - (left + mx))
						if delta < distance then
							distance = delta
							nearest = j
						end
					end
					selectTier(nearest)
					return
				end
				local i = getSelected()
				if i >= group.first and i < group.last then
					selectTier(i + 1)
				else
					selectTier(group.first)
				end
			end)
			button:SetPos(left, 0)
			button:SetSize(right - left, trackY + trackH + S(4))
			button:SetTooltip(count > 1 and (count .. " paliers proches · Cliquez pour les parcourir") or (first.condition .. " · " .. first.label))
			button.Paint = function(pnl, bw)
				local i = getSelected()
				local selected = i >= group.first and i <= group.last
				local badgeW = markerWidth
				local x = (bw - badgeW) * 0.5
				draw.RoundedBox(S(5), x, 0, badgeW, S(19), selected and C.tealSoft or C.inset)
				if pnl:IsHovered() then
					draw.RoundedBox(S(5), x, 0, badgeW, S(19), C.hover)
				end
				draw.SimpleText(markerText, "LDN.CaptionB", bw * 0.5, S(3), markerColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				if selected then
					surface.SetDrawColor(C.tealBright)
					surface.DrawRect(x + S(3), S(17), badgeW - S(6), math.max(1, S(2)))
				end
			end
		end
	end
end

--[[
Carte compacte : dotation, jauge des paliers et détail du repère sélectionné.
@param parent Panel
@param entry table
@param selectedIndex number|nil
@param onSelect function
]]
local function buildBudgetCard(parent, entry, selectedIndex, onSelect)
	local card = LDNet.Card(parent)
	card:Dock(TOP)
	card:DockMargin(0, 0, 0, Pad("tight"))
	card:DockPadding(S(14), S(8), S(14), S(8))
	local effect = (LD_Intranet.BudgetEffects or {})[entry.id]
	card:SetTall(S(94) + (effect and S(38) or 0))
	if effect then
		local note = vgui.Create("DLabel", card)
		note:Dock(BOTTOM)
		note:DockMargin(0, S(6), 0, 0)
		note:SetTall(S(32))
		note:SetFont("LDN.Small")
		note:SetTextColor(C.muted)
		note:SetWrap(true)
		note:SetText(effect)
	end

	local summary = vgui.Create("DPanel", card)
	summary:Dock(LEFT)
	summary:SetWide(S(220))
	summary:DockMargin(0, 0, Pad("gap"), 0)
	local countLabel = #entry.tiers == 0 and "Aucun palier" or ("Paliers actifs " .. entry.activeCount .. " / " .. #entry.tiers)
	summary.Paint = function(_, w)
		draw.SimpleText(entry.label, "LDN.BodyB", 0, S(4), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(entry.pct .. " %", "LDN.Mono", w, S(6), entry.color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText(entry.money, "LDN.Body", 0, S(27), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(countLabel, "LDN.CaptionB", 0, S(54), entry.activeCount > 0 and C.ok or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local content = vgui.Create("DPanel", card)
	content:Dock(FILL)
	content.Paint = function() end
	local current = selectedIndex or #entry.tiers
	if not selectedIndex then
		for i, tier in ipairs(entry.tiers) do
			if not tier.active then current = i break end
		end
	end
	local description
	local function selectTier(index)
		current = index
		description:SetText(entry.tiers[current].label)
		onSelect(current)
	end
	buildTierGauge(content, entry, function() return current end, selectTier)
	if #entry.tiers == 0 then return end

	local detail = vgui.Create("DPanel", content)
	detail:Dock(FILL)
	detail.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(6))
	end
	local status = vgui.Create("DPanel", detail)
	status:Dock(LEFT)
	status:SetWide(S(86))
	status.Paint = function()
		local tier = entry.tiers[current]
		draw.SimpleText(tier.condition, "LDN.Mono", S(8), S(2), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(tier.active and "ACTIF" or "INACTIF", "LDN.CaptionB", S(8), S(17), tier.active and C.ok or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	if #entry.tiers > 1 then
		local nextTier = LDNet.Button(detail, "Suivant", "ghost", function()
			selectTier(current % #entry.tiers + 1)
		end)
		nextTier:Dock(RIGHT)
		nextTier:DockMargin(S(6), S(3), S(3), S(3))
		nextTier:SetWide(S(76))
		nextTier._font = "LDN.Small"
		nextTier:SetTooltip("Afficher le palier suivant")
	end
	description = vgui.Create("DLabel", detail)
	description:Dock(FILL)
	description:DockMargin(S(4), 0, S(8), 0)
	description:SetFont("LDN.Small")
	description:SetTextColor(C.text)
	description:SetWrap(true)
	description:SetContentAlignment(4)
	description:SetText(entry.tiers[current].label)
end

--[[
Page consultation budget (tous departements).
@param host Panel
]]
function LD_Intranet.BuildBudgetTab(host)
	pendingView = host
	local selectedTiers = {}
	local budgetPage

	local function rebuild()
		if not IsValid(host) then return end
		local previousScroll = IsValid(budgetPage) and budgetPage:GetVBar():GetScroll() or 0
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Budget du site",
		})
		budgetPage = page
		local cache = LD_Intranet.BudgetCache or {}
		local global = tonumber(cache.global) or LD_Intranet.GetBudgetGlobal()
		local parts = cache.parts or {}

		local hero = LDNet.Card(page)
		hero:Dock(TOP)
		hero:SetTall(S(76))
		hero:DockMargin(0, 0, 0, Pad("gap"))
		hero.PaintOver = function(_, w, h)
			draw.SimpleText("BUDGET GLOBAL", "LDN.Caption", S(16), S(10), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(LD_Intranet.FormatMoney(global), "LDN.Headline", S(16), S(26), C.tealBright or C.teal, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local meta = ""
			if cache.updatedBy and cache.updatedBy ~= "" then
				meta = "Maj · " .. tostring(cache.updatedBy)
			end
			if cache.updatedAt and cache.updatedAt > 0 and LD_Intranet.FormatAgendaStamp then
				meta = (meta ~= "" and (meta .. " · ") or "") .. LD_Intranet.FormatAgendaStamp(cache.updatedAt)
			end
			if meta ~= "" then
				draw.SimpleText(meta, "LDN.Small", S(16), h - S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		local salaryNote = vgui.Create("DLabel", page)
		salaryNote:Dock(TOP)
		salaryNote:SetFont("LDN.Body")
		salaryNote:SetTextColor(C.muted)
		salaryNote:SetWrap(true)
		salaryNote:SetAutoStretchVertical(true)
		salaryNote:SetText("Les salaires du personnel de chaque département sont ajustés en fonction du budget qui lui est alloué.")

		LDNet.Section(page, "RÉPARTITION ET PALIERS · CLIQUEZ SUR UN REPÈRE")
		for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
			local pct = math.Clamp(tonumber(parts[def.id]) or LD_Intranet.GetBudgetPct(def.id), 0, 100)
			local tiers, activeCount = budgetTiers(def.id, pct)
			local entry = {
				id = def.id,
				label = def.label,
				pct = pct,
				money = LD_Intranet.FormatMoney(math.floor(global * pct / 100)),
				color = LD_Intranet.GetDeptColor(def.id) or C.teal,
				tiers = tiers,
				activeCount = activeCount,
			}
			local selectedIndex = selectedTiers[entry.id]
			if not tiers[selectedIndex] then selectedIndex = nil end
			buildBudgetCard(page, entry, selectedIndex, function(index)
				selectedTiers[entry.id] = index
			end)
		end
		if previousScroll > 0 then
			timer.Simple(0, function()
				if not IsValid(page) then return end
				page:InvalidateLayout(true)
				page:GetVBar():SetScroll(previousScroll)
			end)
		end
	end

	host._rebuildBudget = rebuild
	rebuild()
	LD_Intranet.RequestBudget()
end

--[[
Draft depuis cache / parts (cles = id dept).
@param parts table|nil
@return table
]]
local function makeDraft(parts)
	parts = parts or {}
	local d = {}
	for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
		d[def.id] = tonumber(parts[def.id]) or tonumber(def.default) or 0
	end
	return d
end

--[[
Somme des parts draft.
@param draft table
@return number
]]
local function draftSum(draft)
	local s = 0
	for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
		s = s + (draft[def.id] or 0)
	end
	return s
end

--[[
Ids des parts hors partId.
@param partId string
@return table
]]
local function otherPartIds(partId)
	local others = {}
	for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
		if def.id ~= partId then
			others[#others + 1] = def.id
		end
	end
	return others
end

-- Round-robin pour les restes 1% (evite de toujours ponctionner le meme)
local _rrTake = 0

--[[
Retire `amount` aux autres a parts egales (les 3 bougent ensemble).
Reste d'arrondi en round-robin ; si un est a 0, reprise sur les autres.
@param draft table
@param others table
@param amount number
@return number  points effectivement retires
]]
local function takeEvenly(draft, others, amount)
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return 0 end
	local takenTotal = 0
	local guard = 0
	while amount > 0 and guard < 200 do
		guard = guard + 1
		local active = {}
		for _, id in ipairs(others) do
			if (draft[id] or 0) > 0 then
				active[#active + 1] = id
			end
		end
		local n = #active
		if n == 0 then break end

		local round = 0
		local each = math.floor(amount / n)
		if each > 0 then
			for _, id in ipairs(active) do
				local have = draft[id] or 0
				local take = math.min(have, each)
				if take > 0 then
					draft[id] = have - take
					amount = amount - take
					round = round + take
				end
			end
		end
		-- Reste 1 par 1 en tournant (les 3 baissent au fil du drag)
		local spins = 0
		while amount > 0 and spins < n do
			local idx = (_rrTake % n) + 1
			_rrTake = _rrTake + 1
			spins = spins + 1
			local id = active[idx]
			local have = draft[id] or 0
			if have > 0 then
				draft[id] = have - 1
				amount = amount - 1
				round = round + 1
			end
		end
		takenTotal = takenTotal + round
		if round == 0 then break end
	end
	return takenTotal
end

--[[
Points non alloues (100 - somme des parts).
@param draft table
@return number
]]
local function draftUnallocated(draft)
	return math.max(0, 100 - draftSum(draft))
end

--[[
Fixe draft[partId].
Hausse → consomme d'abord le non-alloue, puis retire a parts egales aux autres.
Baisse → diminue seul (les autres ne montent pas) ; cree du non-alloue.
@param draft table  { [id]=pct }
@param partId string
@param newPct number
@return boolean  true si changement
]]
local function setDraftLocked(draft, partId, newPct)
	newPct = math.Clamp(math.floor((tonumber(newPct) or 0) + 0.5), 0, 100)
	local old = math.floor(tonumber(draft[partId]) or 0)
	if old == newPct then return false end

	local others = otherPartIds(partId)

	-- Baisse : uniquement cette part (pas de redistribution)
	if newPct < old then
		draft[partId] = newPct
		return true
	end

	-- Hausse : plafond = part + non-alloue + somme des autres
	local free = draftUnallocated(draft)
	local othersSum = 0
	for _, id in ipairs(others) do
		othersSum = othersSum + (draft[id] or 0)
	end
	local maxPct = old + free + othersSum
	newPct = math.Clamp(newPct, 0, maxPct)

	local need = newPct - old
	if need <= 0 then return false end

	-- 1) Prendre sur le non-alloue (rien a retirer aux autres)
	local fromFree = math.min(need, free)
	need = need - fromFree
	draft[partId] = old + fromFree

	-- 2) Le reste vient des autres (parts egales)
	if need > 0 and #others > 0 then
		local got = takeEvenly(draft, others, need)
		draft[partId] = (draft[partId] or 0) + got
	end

	return true
end

--[[
Disque plein (pas de RoundedBox / outlined rect = pas de carre).
@param x number  centre
@param y number
@param radius number
@param col Color
]]
local function drawDisk(x, y, radius, col)
	local seg = 28
	local cir = { { x = x, y = y } }
	for i = 0, seg do
		local a = (i / seg) * math.pi * 2
		cir[#cir + 1] = { x = x + math.cos(a) * radius, y = y + math.sin(a) * radius }
	end
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	draw.NoTexture()
	surface.DrawPoly(cir)
end

--[[
Jauge horizontale draggable (0-100), fill + knob animes.
@param parent Panel
@param opts table  { getPct, setPct, color, enabled }
@return Panel
]]
local function makeDragGauge(parent, opts)
	local gauge = vgui.Create("DPanel", parent)
	gauge:SetTall(S(28))
	gauge:SetCursor("sizewe")
	gauge._display = math.Clamp(tonumber(opts.getPct()) or 0, 0, 100) / 100
	gauge._dragging = false
	gauge._hover = 0
	gauge._lastTick = -1

	local function applyFromX(x, w)
		local pad = S(6)
		local trackW = math.max(1, w - pad * 2)
		local t = math.Clamp((x - pad) / trackW, 0, 1)
		local pct = math.floor(t * 100 + 0.5)
		if opts.setPct then opts.setPct(pct) end
		-- Tick sonore tous les 5 % pendant le drag
		local tick = math.floor(pct / 5)
		if tick ~= gauge._lastTick then
			gauge._lastTick = tick
			if LDNet.PlaySfx then LDNet.PlaySfx("click", 0.35) end
		end
	end

	gauge.OnCursorEntered = function(self) self._hover = 1 end
	gauge.OnCursorExited = function(self)
		if not self._dragging then self._hover = 0 end
	end

	gauge.OnMousePressed = function(self, mc)
		if mc ~= MOUSE_LEFT then return end
		if opts.enabled and not opts.enabled() then return end
		self._dragging = true
		self:MouseCapture(true)
		local mx = self:CursorPos()
		applyFromX(mx, self:GetWide())
	end

	gauge.OnMouseReleased = function(self, mc)
		if mc ~= MOUSE_LEFT then return end
		if self._dragging and LDNet.PlaySfx then LDNet.PlaySfx("validate", 0.4) end
		self._dragging = false
		self:MouseCapture(false)
		if not self:IsHovered() then self._hover = 0 end
		self._lastTick = -1
	end

	gauge.Think = function(self)
		if self._dragging then
			if not input.IsMouseDown(MOUSE_LEFT) then
				self:OnMouseReleased(MOUSE_LEFT)
			else
				local mx = self:CursorPos()
				applyFromX(mx, self:GetWide())
			end
		end
		local target = math.Clamp(tonumber(opts.getPct()) or 0, 0, 100) / 100
		-- Jauge active : lerp ; les autres suivent pile (redistribution visible)
		if self._dragging then
			self._display = Lerp(FrameTime() * 32, self._display, target)
		else
			self._display = target
		end
	end

	gauge.Paint = function(self, w, h)
		local tone = opts.color or C.teal
		local enabled = not opts.enabled or opts.enabled()
		local pad = S(6)
		local trackH = S(10)
		local ty = (h - trackH) * 0.5
		local trackW = w - pad * 2

		-- Track
		draw.RoundedBox(S(5), pad, ty, trackW, trackH, C.inset)

		local fillW = trackW * self._display
		if fillW > 1 then
			local a = enabled and 255 or 140
			draw.RoundedBox(S(5), pad, ty, fillW, trackH, Color(tone.r, tone.g, tone.b, a))
		end

		-- Knob circulaire (poly) — evite le wireframe carre de DrawOutlinedRect
		local kx = pad + fillW
		local kr = S(self._dragging and 9 or (self._hover > 0 and 8 or 7))
		local pulse = self._dragging and (0.85 + 0.15 * math.sin(CurTime() * 10)) or 1
		kr = kr * pulse
		local cy = h * 0.5
		drawDisk(kx, cy, kr + S(2), Color(tone.r, tone.g, tone.b, enabled and 220 or 100))
		drawDisk(kx, cy, kr, Color(245, 247, 250, enabled and 255 or 160))
	end

	return gauge
end

--[[
Page gestion budget (Administration seulement) — jauges drag.
@param host Panel
]]
function LD_Intranet.BuildBudgetManage(host)
	pendingManage = host
	local draft = nil

	local function rebuild()
		if not IsValid(host) then return end
		host:Clear()
		local page = LDNet.Page(host, {
			title = "Gestion du budget",
			subtitle = "Hausse : prend aux autres · Baisse : libère du budget",
		})
		local cache = LD_Intranet.BudgetCache or {}
		local canManage = cache.canManage == true
		local canClearCd = cache.canClearCd == true
		local global = tonumber(cache.global) or LD_Intranet.GetBudgetGlobal()
		local parts = cache.parts or {}
		local confirmRoot = IsValid(LD_Intranet._frame) and LD_Intranet._frame._screenRoot or host
		local cd = tonumber(cache.cooldownLeft) or 0
		local editable = canManage and cd <= 0 and not LD_Intranet._budgetSending

		if host._clearDraft then
			draft = nil
			host._clearDraft = nil
		end
		if not draft then
			draft = makeDraft(parts)
		end

		-- Status + barre composee live
		local status = LDNet.Card(page)
		status:Dock(TOP)
		status:SetTall(S(92))
		status:DockMargin(0, 0, 0, Pad("gap"))
		status.PaintOver = function(_, w, h)
			local sum = draftSum(draft)
			local free = draftUnallocated(draft)
			draw.SimpleText("Budget · " .. LD_Intranet.FormatMoney(global), "LDN.Body", S(16), S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			local sumCol = (sum == 100) and (C.ok or C.teal) or (C.warn or C.muted)
			draw.SimpleText(
				(free > 0) and (tostring(sum) .. " % · libre " .. tostring(free) .. " %") or (tostring(sum) .. " %"),
				"LDN.CaptionB", w - S(16), S(14), sumCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP
			)

			local bx, by, bw, bh = S(16), S(44), w - S(32), S(18)
			draw.RoundedBox(S(4), bx, by, bw, bh, C.inset)
			local x = bx
			for i, def in ipairs(LD_Intranet.BudgetParts or {}) do
				local pct = draft[def.id] or 0
				local seg = bw * (pct / 100)
				if seg > 0.5 then
					local col = LD_Intranet.GetDeptColor(def.id)
					draw.RoundedBox(i == 1 and S(4) or 0, x, by, seg + 0.5, bh, col)
					x = x + seg
				end
			end
			-- Segment non alloue (gris)
			if free > 0 then
				local seg = bw * (free / 100)
				if seg > 0.5 then
					draw.RoundedBox(0, x, by, seg, bh, C.dim or C.muted)
				end
			end

			local lx = S(16)
			for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
				local col = LD_Intranet.GetDeptColor(def.id)
				local label = (def.short or def.label) .. " " .. tostring(draft[def.id] or 0) .. "%"
				draw.SimpleText(label, "LDN.Caption", lx, h - S(14), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				surface.SetFont("LDN.Caption")
				lx = lx + surface.GetTextSize(label) + S(14)
			end
			if free > 0 then
				draw.SimpleText("Libre " .. tostring(free) .. "%", "LDN.Caption", lx, h - S(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		if not canManage then
			LDNet.Section(page, "ACCÈS")
			local deny = LDNet.Card(page)
			deny:Dock(TOP)
			deny:SetTall(S(56))
			deny.PaintOver = function(_, w, h)
				draw.SimpleText("Permissions insuffisantes pour modifier le budget.", "LDN.Body", S(16), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			-- Staff peut quand meme clear le CD depuis cette page
			if canClearCd and cd > 0 then
				local staffRow = LDNet.Row(page, 44)
				staffRow:DockMargin(0, Pad("gap"), 0, 0)
				local cdBtn = LDNet.Button(staffRow, "Reset cooldown", "danger", function()
					if LD_Intranet._budgetSending then return end
					LDNet.Confirm(confirmRoot, "Reset le cooldown budget ?",
						"Permet un nouveau changement immédiat.",
						function()
							LD_Intranet._budgetSending = true
							sendBudget("clear_cd")
							LDNet.Toast("Cooldown reset", "ok")
							timer.Create("LD_Intranet.BudgetSendUnlock", 1.5, 1, function()
								LD_Intranet._budgetSending = nil
							end)
						end)
				end)
				cdBtn:Dock(LEFT)
				cdBtn:SetWide(S(160))
			end
			return
		end

		LDNet.Section(page, "JAUGE · GLISSER")

		for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
			local tone = LD_Intranet.GetDeptColor(def.id)
			local partId = def.id

			local card = LDNet.Card(page)
			card:Dock(TOP)
			card:DockMargin(0, 0, 0, Pad("tight"))
			card:SetTall(S(96))

			local head = vgui.Create("DPanel", card)
			head:Dock(TOP)
			head:SetTall(S(36))
			head:DockMargin(S(12), S(8), S(12), 0)
			head.Paint = function(_, w, h)
				local pct = draft[partId] or 0
				local amount = math.floor(global * pct / 100)
				surface.SetDrawColor(tone.r, tone.g, tone.b, 255)
				surface.DrawRect(0, S(6), S(3), h - S(12))
				draw.SimpleText(def.label, "LDN.CaptionB", S(12), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(tostring(pct) .. " %", "LDN.Headline", w * 0.55, h * 0.5, tone, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(LD_Intranet.FormatMoney(amount), "LDN.Small", w, h * 0.5, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end

			local gauge = makeDragGauge(card, {
				color = tone,
				enabled = function()
					return editable
				end,
				getPct = function()
					return draft[partId] or 0
				end,
				setPct = function(pct)
					setDraftLocked(draft, partId, pct)
				end,
			})
			gauge:Dock(TOP)
			gauge:DockMargin(S(12), S(4), S(12), S(8))
			gauge:SetTall(S(36))
		end

		if cd > 0 then
			local lockHint = LDNet.Card(page)
			lockHint:Dock(TOP)
			lockHint:SetTall(S(40))
			lockHint:DockMargin(0, 0, 0, Pad("tight"))
			lockHint.PaintOver = function(_, w, h)
				draw.SimpleText("Jauges verrouillées — " .. cooldownLabel(cd), "LDN.Small", S(16), h * 0.5, C.warn or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		-- Actions
		LDNet.Section(page, "VALIDATION")
		local act = LDNet.Row(page, 44)

		local applyBtn = LDNet.Button(act, "Appliquer", "primary", function(btn)
			if LD_Intranet._budgetSending then return end
			local sumNow = draftSum(draft)
			if sumNow ~= 100 then
				LDNet.Toast("Allouer les " .. tostring(100 - sumNow) .. " % restants (total 100 %)", "err")
				return
			end
			if cd > 0 then
				LDNet.Toast("Cooldown actif", "warn")
				return
			end
			local confParts = {}
			for _, def in ipairs(LD_Intranet.BudgetParts or {}) do
				confParts[#confParts + 1] = (def.short or def.label) .. " " .. tostring(draft[def.id] or 0) .. "%"
			end
			LDNet.Confirm(confirmRoot, "Appliquer cette répartition ?",
				table.concat(confParts, " · "),
				function()
					if LD_Intranet._budgetSending then return end
					LD_Intranet._budgetSending = true
					if IsValid(btn) then btn:SetEnabled(false) end
					-- Protocole net fixe : ops, rech, secu, admin
					sendBudget("set", function()
						net.WriteUInt(draft.ops or 0, 7)
						net.WriteUInt(draft.rech or 0, 7)
						net.WriteUInt(draft.secu or 0, 7)
						net.WriteUInt(draft.admin or 0, 7)
					end)
					LDNet.Toast("Budget envoyé", "ok")
					timer.Create("LD_Intranet.BudgetSendUnlock", 1.5, 1, function()
						LD_Intranet._budgetSending = nil
					end)
				end)
		end)
		applyBtn:Dock(LEFT)
		applyBtn:SetWide(S(140))
		applyBtn:SetEnabled(editable)

		local resetBtn = LDNet.Button(act, "Défauts", "secondary", function()
			if LD_Intranet._budgetSending or cd > 0 then return end
			LDNet.Confirm(confirmRoot, "Réinitialiser le budget ?",
				"Admin 20 · Rech 35 · Ops 10 · Sécu 35",
				function()
					if LD_Intranet._budgetSending then return end
					LD_Intranet._budgetSending = true
					sendBudget("reset")
					draft = makeDraft({ admin = 20, rech = 35, ops = 10, secu = 35 })
					LDNet.Toast("Reset envoyé", "ok")
					timer.Create("LD_Intranet.BudgetSendUnlock", 1.5, 1, function()
						LD_Intranet._budgetSending = nil
					end)
				end)
		end)
		resetBtn:Dock(LEFT)
		resetBtn:DockMargin(Pad("tight"), 0, 0, 0)
		resetBtn:SetWide(S(110))
		resetBtn:SetEnabled(editable)

		if canClearCd then
			local cdBtn = LDNet.Button(act, "Reset cooldown", "danger", function()
				if LD_Intranet._budgetSending then return end
				if cd <= 0 then
					LDNet.Toast("Aucun cooldown actif", "ok")
					return
				end
				LDNet.Confirm(confirmRoot, "Reset le cooldown budget ?",
					"Permet un nouveau changement immédiat.",
					function()
						if LD_Intranet._budgetSending then return end
						LD_Intranet._budgetSending = true
						sendBudget("clear_cd")
						LDNet.Toast("Cooldown reset", "ok")
						timer.Create("LD_Intranet.BudgetSendUnlock", 1.5, 1, function()
							LD_Intranet._budgetSending = nil
						end)
					end)
			end)
			cdBtn:Dock(LEFT)
			cdBtn:DockMargin(Pad("tight"), 0, 0, 0)
			cdBtn:SetWide(S(150))
			cdBtn:SetEnabled(cd > 0 and not LD_Intranet._budgetSending)
		end

		local reload = LDNet.Button(act, "Annuler", "ghost", function()
			draft = nil
			rebuild()
		end)
		reload:Dock(RIGHT)
		reload:SetWide(S(100))
	end

	host._rebuildBudgetManage = rebuild
	rebuild()
	LD_Intranet.RequestBudget()
end

