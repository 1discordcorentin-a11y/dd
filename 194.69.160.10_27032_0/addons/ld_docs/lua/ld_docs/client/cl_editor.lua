-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/client/cl_editor.lua
-- LD_Docs · editeur document (faux WYSIWYG) · LDNet / A.R.O.S.
-- Surface = rendu ; clic = edition in-place ; + entre blocs ; Entree = nouveau paragraphe.
if not CLIENT then return end

LD_Docs = LD_Docs or {}
LDNet = LDNet or {}

local function S(v) return LDNet.S(v) end
local function C() return LDNet.C end

--[[
noBg — coupe le fond Derma blanc (PaintBackground ≠ Paint).
@param pnl Panel
@return Panel
]]
local function noBg(pnl)
	if not IsValid(pnl) then return pnl end
	if pnl.SetPaintBackground then pnl:SetPaintBackground(false) end
	if pnl.SetPaintBackgroundEnabled then pnl:SetPaintBackgroundEnabled(false) end
	if pnl.SetPaintBorderEnabled then pnl:SetPaintBorderEnabled(false) end
	if pnl.SetBGColor then pnl:SetBGColor(Color(0, 0, 0, 0)) end
	-- Derma appelle PaintBackground AVANT Paint ; le desactiver cote flag ne suffit pas toujours
	pnl.PaintBackground = function() end
	return pnl
end

local TYPE_LABELS = {
	heading = "Titre",
	paragraph = "Paragraphe",
	bullet = "Liste",
	divider = "Separateur",
	callout = "Encadre",
	image = "Image",
}

local TYPE_ORDER = { "heading", "paragraph", "bullet", "image", "callout", "divider" }

local ALIGN_IDS = { "left", "center", "right", "justify" }

local INLINE_MARKS = {
	{ id = "bold", tip = "Gras (selection)", open = "**", close = "**", glyph = "B", bold = true },
	{ id = "italic", tip = "Italique (selection)", open = "*", close = "*", glyph = "I", italic = true },
	{ id = "under", tip = "Souligne (selection)", open = "__", close = "__", glyph = "U", under = true },
	{ id = "strike", tip = "Barre (selection)", open = "~~", close = "~~", glyph = "S", strike = true },
}

--[[
accLabel — libelle accreditation (ACC.0 … ACC.6).
@param lvl number
@return string
]]
local function accLabel(lvl)
	return "ACC." .. tostring(lvl or 0)
end

--[[
toast — feedback court via LDNet.
@param msg string
@param kind string?
]]
local function toast(msg, kind)
	if LDNet and LDNet.Toast then LDNet.Toast(msg, kind or "ok", 2) end
end

--[[
cloneDoc — copie sanitisee pour edition locale.
@param doc table?
@return table
]]
local function cloneDoc(doc)
	return LD_Docs.SanitizeDocument(table.Copy(doc or LD_Docs.NewDocument("doc", "Document")))
end

--[[
canOpenEditor — droit d'edition (opts.canEdit ou kind.canEdit / IsEditor).
@param doc table
@param opts table
@return boolean
]]
local function canOpenEditor(doc, opts)
	if opts.canEdit ~= nil then
		if isfunction(opts.canEdit) then return opts.canEdit(LocalPlayer(), doc) end
		return opts.canEdit and true or false
	end
	local kind = LD_Docs.GetKind(doc and doc.kind)
	if kind and kind.canEdit then
		return kind.canEdit(LocalPlayer(), doc) or LD_Docs.IsEditor()
	end
	return LD_Docs.IsEditor()
end

--[[
makeFooter — barre d'actions dock BOTTOM.
@param host Panel
@return Panel
]]
local function makeFooter(host)
	local footer = noBg(vgui.Create("DPanel", host))
	footer:Dock(BOTTOM)
	footer:SetTall(S(48))
	footer:DockMargin(0, S(8), 0, 0)
	footer.Paint = function(_, w, h)
		surface.SetDrawColor(C().sep)
		surface.DrawRect(0, 0, w, 1)
		return true
	end
	return footer
end

--[[
findTablet — remonte les parents jusqu'au shell LDNet.Tablet.
@param pnl Panel?
@return Panel|nil
]]
local function findTablet(pnl)
	local p = pnl
	while IsValid(p) do
		if p._ldnetTablet then return p end
		p = p:GetParent()
	end
end

--[[
imageMat — Material image (safe si cl_image pas encore charge).
@param url string?
@return IMaterial|nil, string status
]]
local function imageMat(url)
	if not LD_Docs.GetImageMaterial then
		return nil, "error"
	end
	return LD_Docs.GetImageMaterial(url)
end

--[[
toneColor — accent callout.
@param tone string
@param colors table
@return Color
]]
local function toneColor(tone, colors)
	if tone == "warn" then return colors.warn end
	if tone == "err" then return colors.err end
	if tone == "ok" then return colors.ok end
	return colors.info or colors.teal
end

--[[
OpenEditor(doc, {
  title, forceTitle, onSave(doc)->bool,
  canEdit, allowSubmit, onSubmit(doc),
  host = Panel?, onClose = function?
})
]]
function LD_Docs.OpenEditor(doc, opts)
	opts = opts or {}
	if not LDNet then return end

	local working = cloneDoc(doc)
	working.title = opts.forceTitle or working.title

	if not canOpenEditor(working, opts) then
		toast("Edition non autorisee", "err")
		return
	end

	LDNet.CreateFonts()
	local colors = C()
	local selected = 1
	local themes = LD_Docs.ListThemes(working.kind)
	local insertMenu

	local embedded = IsValid(opts.host)
	local fr, host, confirmRoot

	if embedded then
		host = opts.host
		host:Clear()
		fr = findTablet(host)
		confirmRoot = (fr and fr._screenRoot) or host
		if IsValid(fr) and fr.SetTitle then
			fr:SetTitle(opts.title or "Editeur document")
		end
		if IsValid(fr) and fr.SetClearance then
			fr:SetClearance(working.clearance)
		end
	else
		fr = LDNet.Tablet({
			title = opts.title or "Editeur document",
			accreditation = "Docs",
			clearance = working.clearance,
			wFrac = 0.78,
			hFrac = 0.86,
			minW = 900,
			minH = 560,
			maxW = 1600,
			maxH = 1100,
		})
		host = fr._content
		confirmRoot = fr._screenRoot or fr
	end

	local pad = LDNet.Pad("page")
	host:DockPadding(pad, pad, pad, pad)
	noBg(host)
	if not host.Paint then
		host.Paint = function() return true end
	end

	local function closeInsertMenu()
		if IsValid(insertMenu) then insertMenu:Remove() end
		insertMenu = nil
	end

	local function closeEditor()
		closeInsertMenu()
		if opts.onClose then
			opts.onClose()
		elseif embedded then
			-- caller doit fournir onClose
		elseif IsValid(fr) and fr.Close then
			fr:Close()
		end
	end

	-- Toolbar meta (accreditation doc + themes)
	local topBar = noBg(vgui.Create("DPanel", host))
	topBar:Dock(TOP)
	topBar:SetTall(S(32))
	topBar:DockMargin(0, 0, 0, S(6))
	topBar.Paint = function() return true end

	local titleWrap = LDNet.Input(host, "Titre du document")
	titleWrap:Dock(TOP)
	titleWrap:SetTall(S(36))
	titleWrap:DockMargin(0, 0, 0, S(8))
	if titleWrap.Entry then
		titleWrap.Entry:SetValue(working.title or "")
	end

	-- Barre apercu lecteur (filtre ACC)
	local previewBar = noBg(vgui.Create("DPanel", host))
	previewBar:Dock(TOP)
	previewBar:SetTall(S(28))
	previewBar:DockMargin(0, 0, 0, S(6))
	previewBar.Paint = function() return true end

	local footer = makeFooter(host)
	noBg(footer)

	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	noBg(scroll)
	LDNet.StyleScroll(scroll)
	local scrollCanvas = scroll.GetCanvas and scroll:GetCanvas()
	if IsValid(scrollCanvas) then
		noBg(scrollCanvas)
		scrollCanvas.Paint = function() return true end
	end

	local canvas = noBg(vgui.Create("DPanel", scroll))
	canvas:Dock(TOP)
	canvas:DockMargin(0, 0, S(4), 0)
	canvas.Paint = function() return true end

	local previewRoot = noBg(vgui.Create("DPanel", host))
	previewRoot:Dock(FILL)
	previewRoot:SetVisible(false)
	previewRoot.Paint = function() return true end

	local previewOn = false
	local previewClr = 0
	local previewBtns = {}
	local rebuild

	local function syncTitle()
		if titleWrap.Entry then
			working.title = titleWrap.Entry:GetValue() or working.title
		end
	end

	--[[
	refreshPreviewChrome — etat visuel boutons apercu / retour.
	]]
	local function refreshPreviewChrome()
		for _, btn in ipairs(previewBtns) do
			if btn._previewLvl ~= nil then
				btn._variant = (previewOn and btn._previewLvl == previewClr) and "primary" or "ghost"
			elseif btn._previewBack then
				btn:SetVisible(previewOn)
			end
		end
	end

	--[[
	setPreviewMode — bascule edition <-> rendu lecteur filtre ACC.
	@param on boolean
	@param clr number?
	]]
	local function setPreviewMode(on, clr)
		previewOn = on and true or false
		if clr ~= nil then
			previewClr = math.Clamp(tonumber(clr) or 0, 0, LD_Docs.MAX_CLEARANCE)
		end
		syncTitle()
		closeInsertMenu()
		if previewOn then
			scroll:SetVisible(false)
			titleWrap:SetVisible(false)
			previewRoot:SetVisible(true)
			previewRoot:Clear()
			local doc = LD_Docs.SanitizeDocument(table.Copy(working))
			if LD_Docs.Render then
				LD_Docs.Render(previewRoot, doc, {
					clearance = previewClr,
					showMeta = true,
				})
			end
		else
			previewRoot:Clear()
			previewRoot:SetVisible(false)
			scroll:SetVisible(true)
			titleWrap:SetVisible(true)
			if rebuild then rebuild() end
		end
		refreshPreviewChrome()
	end

	do
		local prevLbl = vgui.Create("DLabel", previewBar)
		prevLbl:Dock(LEFT)
		prevLbl:SetWide(S(100))
		prevLbl:SetFont("LDN.Caption")
		prevLbl:SetTextColor(colors.muted)
		prevLbl:SetText("Apercu comme")
		prevLbl:SetContentAlignment(4)

		for lvl = 0, LD_Docs.MAX_CLEARANCE do
			local btn = LDNet.Button(previewBar, tostring(lvl), "ghost", function()
				LDNet.PlaySfx("click")
				setPreviewMode(true, lvl)
			end)
			btn:Dock(LEFT)
			btn:SetWide(S(28))
			btn:DockMargin(0, 0, S(2), 0)
			btn:SetTooltip("Previsualiser en " .. accLabel(lvl))
			btn._previewLvl = lvl
			previewBtns[#previewBtns + 1] = btn
		end

		local back = LDNet.Button(previewBar, "Retour edition", "primary", function()
			LDNet.PlaySfx("click")
			setPreviewMode(false)
		end)
		back:Dock(RIGHT)
		back:SetWide(S(120))
		back:SetVisible(false)
		back._previewBack = true
		previewBtns[#previewBtns + 1] = back

		local tip = vgui.Create("DLabel", previewBar)
		tip:Dock(FILL)
		tip:SetFont("LDN.Caption")
		tip:SetTextColor(colors.dim)
		tip:SetContentAlignment(6)
		tip:DockMargin(S(8), 0, S(8), 0)
		tip:SetText("Simule la lecture selon l'accreditation")
	end

	local function allowedTypes()
		local kind = LD_Docs.GetKind(working.kind)
		local out = {}
		for _, t in ipairs(TYPE_ORDER) do
			if not kind or not kind.blocks or kind.blocks[t] then
				out[#out + 1] = t
			end
		end
		return out
	end

	local function insertBlock(atIndex, btype)
		closeInsertMenu()
		local b = LD_Docs.NewBlock(btype, { text = "" })
		atIndex = math.Clamp(atIndex, 1, #working.blocks + 1)
		table.insert(working.blocks, atIndex, b)
		selected = atIndex
		rebuild()
	end

	--[[
	splitInsertLabel — 1 ou 2 lignes selon largeur max (espace ou coupe douce).
	@param text string
	@param font string
	@param maxW number
	@return table lines, number lineCount
	]]
	local function splitInsertLabel(text, font, maxW)
		text = tostring(text or "")
		surface.SetFont(font)
		if text == "" or select(1, surface.GetTextSize(text)) <= maxW then
			return { text }, 1
		end
		-- preferer une coupe sur espace
		local cut = nil
		for i = #text - 1, 2, -1 do
			if string.sub(text, i, i) == " " and select(1, surface.GetTextSize(string.sub(text, 1, i - 1))) <= maxW then
				cut = i
				break
			end
		end
		if cut then
			return {
				string.Trim(string.sub(text, 1, cut - 1)),
				string.Trim(string.sub(text, cut + 1)),
			}, 2
		end
		-- sinon plus long prefix qui tient
		local n = #text
		for i = n - 1, 2, -1 do
			if select(1, surface.GetTextSize(string.sub(text, 1, i))) <= maxW then
				return { string.sub(text, 1, i), string.sub(text, i + 1) }, 2
			end
		end
		return { text }, 1
	end

	local function openInsertMenu(atIndex, anchor)
		closeInsertMenu()
		local types = allowedTypes()
		local cols = 2
		local btnW = S(118)
		local font = "LDN.Caption"
		local padX = S(8)
		local rows = math.ceil(#types / cols)

		-- precalc row heights (1 ou 2 lignes)
		local rowH = {}
		local totalH = S(16)
		for r = 1, rows do
			local need2 = false
			for c = 1, cols do
				local idx = (r - 1) * cols + c
				local t = types[idx]
				if t then
					local _, n = splitInsertLabel(TYPE_LABELS[t] or t, font, btnW - S(12))
					if n > 1 then need2 = true end
				end
			end
			rowH[r] = need2 and S(44) or S(34)
			totalH = totalH + rowH[r] + S(4)
		end

		local menu = vgui.Create("DPanel", confirmRoot)
		insertMenu = menu
		menu:SetSize(btnW * cols + padX * 2 + S(4), totalH)
		menu:SetZPos(300)
		local ax, ay = 0, 0
		if IsValid(anchor) then
			ax, ay = anchor:LocalToScreen(0, anchor:GetTall())
			local rx, ry = confirmRoot:LocalToScreen(0, 0)
			ax, ay = ax - rx, ay - ry + S(4)
		end
		menu:SetPos(math.max(S(8), ax), math.max(S(8), ay))
		menu.Paint = function(_, w, h)
			LDNet.PaintCard(0, 0, w, h, S(12))
		end
		menu.OnFocusChanged = function(self, gained)
			if not gained then
				timer.Simple(0, function()
					if IsValid(self) and not self:HasFocus() and not self:IsChildHovered() then
						closeInsertMenu()
					end
				end)
			end
		end

		for r = 1, rows do
			local row = vgui.Create("DPanel", menu)
			row:Dock(TOP)
			row:SetTall(rowH[r])
			row:DockMargin(padX, r == 1 and S(8) or S(2), padX, 0)
			row.Paint = function() end

			for c = 1, cols do
				local idx = (r - 1) * cols + c
				local t = types[idx]
				if not t then break end
				local label = TYPE_LABELS[t] or t
				local lines = splitInsertLabel(label, font, btnW - S(12))
				local btn = LDNet.Button(row, label, "ghost", function()
					insertBlock(atIndex, t)
				end)
				btn:Dock(LEFT)
				btn:SetWide(btnW)
				btn:DockMargin(0, 0, S(4), 0)
				btn._font = font
				btn._lines = lines
				btn.Paint = function(self, w, h)
					local hv = self._hover or 0
					local disabled = not self:IsEnabled()
					local rad = S(12)
					local edge = Color(48, 54, 62, 255)
					local bg = hv > 0.5 and Color(220, 230, 240, 10) or colors.panel
					draw.RoundedBox(rad, 0, 0, w, h, edge)
					if w > 4 and h > 4 then
						draw.RoundedBox(math.max(1, rad - 1), 1, 1, w - 2, h - 2, bg)
					end
					local fg = disabled and colors.disabled or colors.text
					local ls = self._lines or { self._label }
					local lineH = S(13)
					local blockH = #ls * lineH
					local y0 = (h - blockH) * 0.5
					for li, line in ipairs(ls) do
						draw.SimpleText(line, font, w * 0.5, y0 + (li - 0.5) * lineH, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					return true
				end
			end
		end

		menu:MakePopup()
		menu:MoveToFront()
	end

	-- Drag & drop blocs (poignee gauche → drop sur zone +)
	local drag = {
		active = false,
		from = nil,
		dropAt = nil,
		ghost = nil,
		label = "",
	}
	local endDrag

	--[[
	endDrag — nettoie ghost / etat.
	]]
	endDrag = function()
		drag.active = false
		drag.from = nil
		drag.dropAt = nil
		drag.label = ""
		if IsValid(drag.ghost) then drag.ghost:Remove() end
		drag.ghost = nil
	end

	--[[
	moveBlock — deplace le bloc fromIndex vers le gap dropAt (1..n+1).
	@param fromIndex number
	@param dropAt number
	]]
	local function moveBlock(fromIndex, dropAt)
		local n = #working.blocks
		if fromIndex < 1 or fromIndex > n then return end
		dropAt = math.Clamp(dropAt or fromIndex, 1, n + 1)
		-- no-op si meme place
		if dropAt == fromIndex or dropAt == fromIndex + 1 then return end
		local block = table.remove(working.blocks, fromIndex)
		local newIndex = dropAt
		if fromIndex < dropAt then
			newIndex = dropAt - 1
		end
		newIndex = math.Clamp(newIndex, 1, #working.blocks + 1)
		table.insert(working.blocks, newIndex, block)
		selected = newIndex
		rebuild()
	end

	--[[
	updateDragDropAt — gap le plus proche sous la souris.
	]]
	local function updateDragDropAt()
		if not IsValid(canvas) then return end
		local _, my = gui.MousePos()
		local best, bestDist = nil, math.huge
		for _, child in ipairs(canvas:GetChildren()) do
			if child._dropIndex then
				local _, y = child:LocalToScreen(0, 0)
				local cy = y + child:GetTall() * 0.5
				local d = math.abs(my - cy)
				if d < bestDist then
					bestDist = d
					best = child._dropIndex
				end
			end
		end
		drag.dropAt = best
	end

	--[[
	startDrag — commence un drag depuis la poignee.
	@param fromIndex number
	@param label string
	]]
	local function startDrag(fromIndex, label)
		closeInsertMenu()
		endDrag()
		drag.active = true
		drag.from = fromIndex
		drag.dropAt = fromIndex
		drag.label = label or ("Bloc " .. tostring(fromIndex))
		local ghost = noBg(vgui.Create("DPanel"))
		ghost:SetSize(S(160), S(32))
		ghost:SetDrawOnTop(true)
		ghost:SetMouseInputEnabled(false)
		ghost.Paint = function(_, w, h)
			draw.RoundedBox(S(8), 0, 0, w, h, colors.tealSoft)
			surface.SetDrawColor(colors.teal)
			surface.DrawRect(0, S(6), S(3), h - S(12))
			draw.SimpleText(drag.label, "LDN.CaptionB", S(12), h * 0.5, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return true
		end
		drag.ghost = ghost
		LDNet.PlaySfx("click", 0.35)
	end

	--[[
	makeGap — zone + entre blocs (+ indicateur drop).
	]]
	local function makeGap(parent, atIndex)
		local gap = noBg(vgui.Create("DButton", parent))
		gap:SetText("")
		gap:Dock(TOP)
		gap:SetTall(S(24))
		gap:DockMargin(0, 0, 0, 0)
		gap:SetCursor("hand")
		gap._dropIndex = atIndex
		gap._hover = 0
		gap.Think = function(self)
			local want = self:IsHovered() or (drag.active and drag.dropAt == atIndex)
			self._hover = Lerp(FrameTime() * 14, self._hover or 0, want and 1 or 0)
		end
		local plusCol = colors.tealBright or colors.teal
		gap.Paint = function(self, w, h)
			local dropping = drag.active and drag.dropAt == atIndex
			local hv = self._hover or 0
			if hv < 0.05 and not dropping then return true end
			local a = dropping and 255 or math.floor(hv * 230)
			local lineH = dropping and math.max(3, S(3)) or math.max(2, S(2))
			local midY = math.floor((h - lineH) * 0.5)
			surface.SetDrawColor(colors.teal.r, colors.teal.g, colors.teal.b, a)
			surface.DrawRect(S(24), midY, w - S(48), lineH)
			if not dropping then
				draw.SimpleText("+", "LDN.Headline", w * 0.5, h * 0.5, plusCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			return true
		end
		gap.DoClick = function(self)
			if drag.active then return end
			LDNet.PlaySfx("click")
			openInsertMenu(atIndex, self)
		end
		return gap
	end

	--[[
	makeGrip — poignee drag a gauche du bloc (transparent, pas de fond Derma).
	@param parent Panel
	@param blockIndex number
	@param label string
	@return Panel
	]]
	local function makeGrip(parent, blockIndex, label)
		local grip = noBg(vgui.Create("DPanel", parent))
		grip:Dock(LEFT)
		grip:SetWide(S(22))
		grip:SetCursor("sizeall")
		grip:SetTooltip("Glisser pour reordonner")
		grip:SetMouseInputEnabled(true)
		grip._hover = 0
		grip.Think = function(self)
			self._hover = Lerp(FrameTime() * 14, self._hover or 0, self:IsHovered() and 1 or 0)
		end
		grip.Paint = function(self, w, h)
			local hv = self._hover or 0
			local a = math.floor(Lerp(hv, 70, 210))
			local col = colors.muted
			surface.SetDrawColor(col.r, col.g, col.b, a)
			local cx = math.floor(w * 0.5)
			local cy = math.floor(h * 0.5)
			local dx, dy = S(3), S(4)
			for row = -1, 1 do
				for coln = -1, 0 do
					surface.DrawRect(cx + coln * dx + S(1), cy + row * dy, S(2), S(2))
				end
			end
			return true
		end
		grip.OnMousePressed = function(self, mc)
			if mc ~= MOUSE_LEFT then return end
			startDrag(blockIndex, label)
		end
		return grip
	end

	-- Suivi drag (souris / drop)
	canvas.Think = function()
		if not drag.active then return end
		if IsValid(drag.ghost) then
			local mx, my = gui.MousePos()
			drag.ghost:SetPos(mx + S(12), my + S(8))
		end
		updateDragDropAt()
		if not input.IsMouseDown(MOUSE_LEFT) then
			local from, dropAt = drag.from, drag.dropAt
			endDrag()
			if from and dropAt then
				moveBlock(from, dropAt)
			end
		end
	end

	--[[
	wireEnterNewParagraph — Entree = nouveau paragraphe (Shift+Entree = newline).
	Pas pour les listes : Entree = nouvelle ligne (puce).
	@param entry DTextEntry
	@param blockIndex number
	]]
	local function wireEnterNewParagraph(entry, blockIndex)
		entry.OnKeyCodeTyped = function(self, code)
			if code == KEY_ENTER or code == KEY_PAD_ENTER then
				local shift = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
				if shift then return end
				working.blocks[blockIndex].text = self:GetValue() or ""
				insertBlock(blockIndex + 1, "paragraph")
				return true
			end
		end
	end

	--[[
	blockFont — police lecture selon bold.
	@param b table
	@return string
	]]
	local function blockFont(b)
		if b.type == "heading" then
			return (b.level or 1) <= 1 and "LDN.Subhead" or (b.bold and "LDN.BodyB" or "LDN.Body")
		end
		return b.bold and "LDN.BodyB" or "LDN.Body"
	end

	--[[
	textAlignX — x + flags pour SimpleText selon align.
	@param align string
	@param x number
	@param w number
	@return number, number
	]]
	local function textAlignX(align, x, w)
		if align == "center" then return x + w * 0.5, TEXT_ALIGN_CENTER end
		if align == "right" then return x + w, TEXT_ALIGN_RIGHT end
		return x, TEXT_ALIGN_LEFT
	end

	-- Contexte edition courante (selection inline sans rebuild)
	-- snapSel: capture continue car le clic B/I/U/S vole le focus et efface la selection
	-- secretLvl: niveau requis pour balises {r:N}/{w:N}
	local editCtx = {
		entry = nil,
		block = nil,
		snapSel = { full = "", sel = "", caret = 0 },
		secretLvl = 1,
	}

	--[[
	paintAlignIcon — pictogramme alignement (3 barres).
	@param align string
	@param w number
	@param h number
	@param col Color
	]]
	local function paintAlignIcon(align, w, h, col)
		surface.SetDrawColor(col)
		local m = math.floor(w * 0.22)
		local gap = math.max(2, math.floor(h * 0.12))
		local lh = math.max(2, math.floor(h * 0.08))
		local usable = w - m * 2
		local y0 = math.floor(h * 0.28)
		for i = 0, 2 do
			local yy = y0 + i * (lh + gap)
			local frac = (i == 1) and 0.62 or 1
			local lw, lx
			if align == "left" then
				lw, lx = math.floor(usable * frac), m
			elseif align == "center" then
				lw = math.floor(usable * (i == 1 and 0.62 or 0.88))
				lx = math.floor((w - lw) * 0.5)
			elseif align == "right" then
				lw = math.floor(usable * frac)
				lx = w - m - lw
			else -- justify
				lw, lx = usable, m
			end
			surface.DrawRect(lx, yy, lw, lh)
		end
	end

	--[[
	makeIconBtn — bouton icone (format / align).
	@param parent Panel
	@param tip string
	@param w number
	@param paintFn function
	@param onClick function
	@return Panel
	]]
	--[[
	freezeSnap — derniere selection (Think) ; full rafraichi depuis le champ.
	@return table
	]]
	local function freezeSnap()
		local s = editCtx.snapSel or {}
		local ent = editCtx.entry
		local full = s.full or ""
		if IsValid(ent) then
			full = ent:GetValue() or ent:GetText() or full
		end
		return {
			full = full,
			sel = s.sel or "",
			caret = s.caret or 0,
			s0 = s.s0,
			s1 = s.s1,
		}
	end

	local function makeIconBtn(parent, tip, w, paintFn, onClick)
		local btn = noBg(vgui.Create("DButton", parent))
		btn:SetText("")
		btn:SetTooltip(tip)
		btn:SetWide(w)
		btn:Dock(LEFT)
		btn:DockMargin(0, 0, S(2), 0)
		btn:SetCursor("hand")
		btn._on = false
		btn.Paint = function(self, bw, bh)
			local on = self._on or self:IsHovered()
			if on then
				draw.RoundedBox(S(6), 0, 0, bw, bh, self._on and colors.tealSoft or (colors.hover or colors.inset))
			end
			paintFn(self, bw, bh)
			return true
		end
		-- Capture selection au MouseDown (avant clear), puis DoClick Derma-compatible
		btn.OnMousePressed = function(self, code)
			if code == MOUSE_LEFT then
				self._frozenSnap = freezeSnap()
				self.Depressed = true
				self:MouseCapture(true)
			end
		end
		btn.OnMouseReleased = function(self, code)
			if code ~= MOUSE_LEFT then return end
			local was = self.Depressed
			self.Depressed = false
			self:MouseCapture(false)
			if was and self:IsHovered() then
				if self._frozenSnap then
					editCtx.snapSel = self._frozenSnap
				end
				self:DoClick()
			end
		end
		btn.DoClick = function()
			LDNet.PlaySfx("click", 0.4)
			if onClick then onClick(btn) end
		end
		return btn
	end

	--[[
	makeFormatBar — B/I/U/S + couleur + secret {r}/{w} + align.
	@param parent Panel
	@param b table
	@return Panel
	]]
	local function makeFormatBar(parent, b)
		local fmt = noBg(vgui.Create("DPanel", parent))
		fmt:Dock(TOP)
		fmt:SetTall(S(28))
		fmt:DockMargin(0, 0, 0, S(4))
		fmt.Paint = function() return true end

		--[[
		applySnapEdit — maj texte apres marque/couleur sans rebuild.
		@param newVal string
		]]
		local function applySnapEdit(newVal)
			local ent = editCtx.entry
			b.text = newVal
			editCtx.block = b
			editCtx.snapSel = {
				full = newVal,
				sel = "",
				caret = (IsValid(ent) and ent.GetCaretPos and ent:GetCaretPos()) or #newVal,
			}
			timer.Simple(0, function()
				if IsValid(ent) then ent:RequestFocus() end
			end)
		end

		for _, mk in ipairs(INLINE_MARKS) do
			makeIconBtn(fmt, mk.tip, S(26), function(_, bw, bh)
				local col = colors.text
				local font = mk.bold and "LDN.CaptionB" or "LDN.Caption"
				draw.SimpleText(mk.glyph, font, bw * 0.5, bh * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if mk.under then
					surface.SetDrawColor(col)
					surface.DrawRect(bw * 0.28, bh * 0.72, bw * 0.44, 1)
				end
				if mk.strike then
					surface.SetDrawColor(col)
					surface.DrawRect(bw * 0.28, bh * 0.5, bw * 0.44, 1)
				end
			end, function()
				local ent = editCtx.entry
				if not IsValid(ent) then
					toast("Clique le texte du bloc d'abord", "warn")
					return
				end
				local newVal = LD_Docs.ToggleInlineMark(ent, mk.open, mk.close, editCtx.snapSel)
				if newVal ~= nil then applySnapEdit(newVal) end
			end)
		end

		--[[
		makeFmtSep — separateur vertical visible entre groupes d'outils.
		@return Panel
		]]
		local function makeFmtSep()
			local sep = noBg(vgui.Create("DPanel", fmt))
			sep:Dock(LEFT)
			sep:SetWide(S(10))
			sep.Paint = function(_, w, h)
				local th = math.max(2, S(2))
				local col = colors.muted or colors.sep or Color(148, 156, 166)
				surface.SetDrawColor(col.r, col.g, col.b, 200)
				surface.DrawRect(math.floor((w - th) * 0.5), S(4), th, h - S(8))
				return true
			end
			return sep
		end

		makeFmtSep()

		local palette = LD_Docs.TEXT_COLORS or {}
		for _, sw in ipairs(palette) do
			local hex = sw.hex
			local swatch = makeIconBtn(fmt, sw.tip or "Couleur", S(22), function(_, bw, bh)
				local pad = math.max(2, math.floor(bw * 0.18))
				if not hex then
					surface.SetDrawColor(colors.muted)
					surface.DrawOutlinedRect(pad, pad, bw - pad * 2, bh - pad * 2)
					surface.SetDrawColor(colors.err or Color(194, 59, 59))
					surface.DrawLine(pad + 1, pad + 1, bw - pad - 1, bh - pad - 1)
				else
					local c = LD_Docs.HexToColor(hex) or colors.text
					draw.RoundedBox(S(4), pad, pad, bw - pad * 2, bh - pad * 2, c)
					surface.SetDrawColor(0, 0, 0, 80)
					surface.DrawOutlinedRect(pad, pad, bw - pad * 2, bh - pad * 2)
				end
			end, function()
				local ent = editCtx.entry
				if not IsValid(ent) then
					toast("Selectionne du texte d'abord", "warn")
					return
				end
				local newVal = LD_Docs.ApplyInlineColor(ent, hex, editCtx.snapSel)
				if newVal ~= nil then applySnapEdit(newVal) end
			end)
			swatch:DockMargin(0, 0, S(1), 0)
		end

		makeFmtSep()

		--[[
		wrapSecret — {r:N} ou {w:N} autour de la selection.
		@param tag string "r"|"w"
		]]
		local function wrapSecret(tag)
			local ent = editCtx.entry
			if not IsValid(ent) then
				toast("Selectionne du texte d'abord", "warn")
				return
			end
			local lvl = math.Clamp(tonumber(editCtx.secretLvl) or 1, 1, LD_Docs.MAX_CLEARANCE)
			local open = "{" .. tag .. ":" .. tostring(lvl) .. "}"
			local close = "{/" .. tag .. "}"
			local newVal = LD_Docs.ToggleInlineMark(ent, open, close, editCtx.snapSel)
			if newVal ~= nil then applySnapEdit(newVal) end
		end

		makeIconBtn(fmt, "[REDACTED] si ACC < N", S(28), function(_, bw, bh)
			draw.SimpleText("R", "LDN.CaptionB", bw * 0.5, bh * 0.5, colors.warn or colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end, function() wrapSecret("r") end)

		makeIconBtn(fmt, "Bloc blanc si ACC < N", S(28), function(_, bw, bh)
			local pad = math.max(3, math.floor(bw * 0.2))
			draw.RoundedBox(S(3), pad, pad, bw - pad * 2, bh - pad * 2, Color(236, 238, 240))
			surface.SetDrawColor(colors.muted)
			surface.DrawOutlinedRect(pad, pad, bw - pad * 2, bh - pad * 2)
		end, function() wrapSecret("w") end)

		local secretLvlBtns = {}
		for lvl = 1, LD_Docs.MAX_CLEARANCE do
			local btn = makeIconBtn(fmt, "Niveau secret " .. accLabel(lvl), S(22), function(self, bw, bh)
				local on = self._on
				local col = on and (colors.tealBright or colors.teal) or colors.muted
				draw.SimpleText(tostring(lvl), on and "LDN.CaptionB" or "LDN.Caption", bw * 0.5, bh * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end, function(self)
				editCtx.secretLvl = lvl
				for _, ob in ipairs(secretLvlBtns) do
					ob._on = (ob._secretLvl == lvl)
				end
			end)
			btn._secretLvl = lvl
			btn._on = (editCtx.secretLvl or 1) == lvl
			secretLvlBtns[#secretLvlBtns + 1] = btn
		end

		makeFmtSep()

		for _, aid in ipairs(ALIGN_IDS) do
			local btn = makeIconBtn(fmt, "Alignement " .. aid, S(26), function(self, bw, bh)
				local col = self._on and (colors.tealBright or colors.teal) or colors.muted
				paintAlignIcon(aid, bw, bh, col)
			end, function(self)
				b.align = aid
				for _, child in ipairs(fmt:GetChildren()) do
					if child._alignId then child._on = (child._alignId == aid) end
				end
			end)
			btn._alignId = aid
			btn._on = (b.align or "left") == aid
		end

		return fmt
	end

	rebuild = function()
		closeInsertMenu()
		canvas:Clear()
		if #working.blocks < 1 then
			working.blocks[1] = LD_Docs.NewBlock("paragraph", { text = "" })
		end
		selected = math.Clamp(selected, 1, #working.blocks)

		-- re-assert scroll canvas (Clear ne le touche pas, mais au cas ou)
		local sc = scroll.GetCanvas and scroll:GetCanvas()
		if IsValid(sc) then noBg(sc) end

		for i, b in ipairs(working.blocks) do
			makeGap(canvas, i)

			local wrap = noBg(vgui.Create("DPanel", canvas))
			wrap:Dock(TOP)
			wrap:DockMargin(0, 0, 0, 0)
			wrap.Paint = function() return true end
			wrap._i = i
			wrap._selected = (i == selected)
			wrap._dragging = drag.active and drag.from == i

			makeGrip(wrap, i, TYPE_LABELS[b.type] or b.type)

			local body = noBg(vgui.Create("DPanel", wrap))
			body:Dock(FILL)
			body.Paint = function() return true end
			if wrap._dragging then
				body:SetAlpha(90)
			end

			if wrap._selected then
				-- ---- mode edition ----
				body:DockPadding(S(10), S(8), S(10), S(8))
				body.Paint = function(_, w, h)
					-- Selection soft (pas de contour wireframe)
					draw.RoundedBox(S(10), 0, 0, w, h, colors.tealSoft)
					surface.SetDrawColor(colors.teal)
					surface.DrawRect(0, S(8), S(3), h - S(16))
					return true
				end

				local tool = noBg(vgui.Create("DPanel", body))
				tool:Dock(TOP)
				tool:SetTall(S(28))
				tool:DockMargin(0, 0, 0, S(6))
				tool.Paint = function() return true end

				local typ = vgui.Create("DLabel", tool)
				typ:Dock(LEFT)
				typ:SetWide(S(100))
				typ:SetFont("LDN.CaptionB")
				typ:SetTextColor(colors.dim)
				typ:SetText(TYPE_LABELS[b.type] or b.type)

				local del = LDNet.Button(tool, "Suppr.", "ghost", function()
					if #working.blocks <= 1 then
						toast("Au moins un bloc", "warn")
						return
					end
					LDNet.Confirm(confirmRoot, "Supprimer le bloc ?", "Action locale jusqu'a l'enregistrement.", function()
						table.remove(working.blocks, i)
						selected = math.Clamp(i, 1, #working.blocks)
						rebuild()
					end)
				end)
				del:Dock(RIGHT)
				del:SetWide(S(72))

				if b.type ~= "divider" and b.type ~= "image" then
					makeFormatBar(body, b)
				end

				if b.type == "divider" then
					wrap:SetTall(S(88))
					local info = vgui.Create("DLabel", body)
					info:Dock(TOP)
					info:SetFont("LDN.Body")
					info:SetTextColor(colors.muted)
					info:SetText("Separateur — aucun texte.")
					info:SetTall(S(24))
				elseif b.type == "image" then
					wrap:SetTall(S(268))
					local urlWrap = LDNet.Input(body, "https://…")
					urlWrap:Dock(TOP)
					urlWrap:SetTall(S(32))
					urlWrap:DockMargin(0, 0, 0, S(4))
					if urlWrap.Entry then
						urlWrap.Entry:SetValue(b.url or "")
						urlWrap.Entry.OnChange = function(ent)
							b.url = LD_Docs.SanitizeImageUrl(ent:GetValue())
							if LD_Docs.PrefetchImage then LD_Docs.PrefetchImage(b.url) end
						end
						timer.Simple(0, function()
							if IsValid(urlWrap.Entry) then urlWrap.Entry:RequestFocus() end
						end)
					end
					local capWrap = LDNet.Input(body, "Legende (optionnel)")
					capWrap:Dock(TOP)
					capWrap:SetTall(S(32))
					capWrap:DockMargin(0, 0, 0, S(4))
					if capWrap.Entry then
						capWrap.Entry:SetValue(b.text or "")
						capWrap.Entry.OnChange = function(ent) b.text = ent:GetValue() end
					end
					-- Accréditation requise pour voir l'image
					local accRow = noBg(vgui.Create("DPanel", body))
					accRow:Dock(TOP)
					accRow:SetTall(S(28))
					accRow:DockMargin(0, 0, 0, S(4))
					accRow.Paint = function() return true end
					local accTip = vgui.Create("DLabel", accRow)
					accTip:Dock(LEFT)
					accTip:SetWide(S(72))
					accTip:SetFont("LDN.Caption")
					accTip:SetTextColor(colors.muted)
					accTip:SetText("Visible")
					accTip:SetContentAlignment(4)
					local curAcc = tonumber(b.clearance) or 0
					for lvl = 0, LD_Docs.MAX_CLEARANCE do
						local btn = LDNet.Button(accRow, tostring(lvl), curAcc == lvl and "primary" or "ghost", function()
							b.clearance = lvl
							rebuild()
						end)
						btn:Dock(LEFT)
						btn:SetWide(S(28))
						btn:DockMargin(0, 0, S(2), 0)
						btn:SetTooltip("Requis " .. accLabel(lvl) .. " pour voir l'image")
					end
					local prev = noBg(vgui.Create("DPanel", body))
					prev:Dock(FILL)
					prev.Paint = function(_, w, h)
						LDNet.PaintInset(0, 0, w, h, S(8))
						local mat, status = imageMat(b.url)
						if status == "ready" and mat then
							local tw, th = mat:Width(), mat:Height()
							if tw < 1 then tw = 1 end
							if th < 1 then th = 1 end
							local scale = math.min((w - S(16)) / tw, (h - S(16)) / th, 1)
							local dw, dh = math.floor(tw * scale), math.floor(th * scale)
							surface.SetMaterial(mat)
							surface.SetDrawColor(255, 255, 255, 255)
							surface.DrawTexturedRect(math.floor((w - dw) * 0.5), math.floor((h - dh) * 0.5), dw, dh)
						else
							local msg = (LD_Docs.ImageStatusLabel and LD_Docs.ImageStatusLabel(status)) or "Image"
							draw.SimpleText(msg, "LDN.Caption", w * 0.5, h * 0.5, colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
						return true
					end
				else
					if b.type == "heading" then
						local lvlRow = noBg(vgui.Create("DPanel", body))
						lvlRow:Dock(TOP)
						lvlRow:SetTall(S(28))
						lvlRow:DockMargin(0, 0, 0, S(4))
						lvlRow.Paint = function() return true end
						local l1 = LDNet.Button(lvlRow, "H1", b.level == 1 and "primary" or "ghost", function()
							b.level = 1
							rebuild()
						end)
						l1:Dock(LEFT)
						l1:SetWide(S(48))
						l1:DockMargin(0, 0, S(4), 0)
						local l2 = LDNet.Button(lvlRow, "H2", b.level == 2 and "primary" or "ghost", function()
							b.level = 2
							rebuild()
						end)
						l2:Dock(LEFT)
						l2:SetWide(S(48))
					end
					if b.type == "callout" then
						local toneRow = noBg(vgui.Create("DPanel", body))
						toneRow:Dock(TOP)
						toneRow:SetTall(S(28))
						toneRow:DockMargin(0, 0, 0, S(4))
						toneRow.Paint = function() return true end
						for _, tn in ipairs({ "info", "warn", "err", "ok" }) do
							local btn = LDNet.Button(toneRow, tn, b.tone == tn and "primary" or "ghost", function()
								b.tone = tn
								rebuild()
							end)
							btn:Dock(LEFT)
							btn:SetWide(S(52))
							btn:DockMargin(0, 0, S(3), 0)
						end
					end

					local baseH = b.type == "heading" and 200 or (b.type == "callout" and 220 or (b.type == "bullet" and 200 or 190))
					wrap:SetTall(S(baseH))
					local ph = b.type == "bullet" and "Une ligne = une puce (Entree)" or "Texte — surligne puis B I U S"
					local textWrap = LDNet.Input(body, ph)
					textWrap:Dock(FILL)
					if textWrap.Entry then
						textWrap.Entry:SetMultiline(true)
						textWrap.Entry:SetContentAlignment(7)
						textWrap.Entry:SetFont("LDN.Body")
						textWrap.Entry:SetValue(b.text or "")
						textWrap.Entry.OnChange = function(ent)
							b.text = ent:GetValue()
							if editCtx.snapSel then editCtx.snapSel.full = b.text end
						end
						-- Capture continue via GetSelectedTextRange (offsets fiables)
						local prevThink = textWrap.Entry.Think
						textWrap.Entry.Think = function(ent)
							if prevThink then prevThink(ent) end
							if ent:HasFocus() and LD_Docs.CaptureSelection then
								editCtx.snapSel = LD_Docs.CaptureSelection(ent)
							end
						end
						editCtx.entry = textWrap.Entry
						editCtx.block = b
						editCtx.snapSel = {
							full = b.text or "",
							sel = "",
							s0 = 0,
							s1 = 0,
							caret = 0,
						}
						-- Liste : Entree = nouvelle ligne/puce ; sinon Entree = nouveau paragraphe
						if b.type ~= "bullet" then
							wireEnterNewParagraph(textWrap.Entry, i)
						end
						timer.Simple(0, function()
							if IsValid(textWrap.Entry) then textWrap.Entry:RequestFocus() end
						end)
					end
				end
			else
				-- ---- mode lecture (cliquable) ----
				local typ = b.type or "paragraph"
				local align = b.align or "left"
				local function paintRead(fn)
					body.Paint = function(self, w, h)
						fn(self, w, h)
						return true
					end
				end
				local function richH(txt)
					return (LD_Docs.RichPlainHeight and LD_Docs.RichPlainHeight(txt, S(18))) or S(36)
				end
				if typ == "divider" then
					wrap:SetTall(S(24))
					paintRead(function(_, w, h)
						local th = math.max(2, S(2))
						surface.SetDrawColor(colors.sep or colors.border)
						surface.DrawRect(S(4), math.floor((h - th) * 0.5), w - S(8), th)
					end)
				elseif typ == "heading" then
					local txt = b.text ~= "" and b.text or "Titre…"
					wrap:SetTall(math.max(S(28), richH(txt) + S(8)))
					paintRead(function(_, w)
						local col = b.text ~= "" and colors.text or colors.dim
						if LD_Docs.DrawRichText then
							LD_Docs.DrawRichText(txt, S(4), S(4), w - S(8), col, align, S(18), b.bold or (b.level or 1) <= 1)
						end
					end)
				elseif typ == "bullet" then
					local raw = b.text ~= "" and b.text or "Element…"
					local lines = string.Explode("\n", raw)
					if #lines < 1 then lines = { "Element…" } end
					wrap:SetTall(S(math.max(24, #lines * 18 + 6)))
					paintRead(function(_, w)
						local lineH = S(18)
						local col = b.text ~= "" and colors.text or colors.dim
						for li, line in ipairs(lines) do
							local yy = S(2) + (li - 1) * lineH
							draw.SimpleText("•", "LDN.Body", S(4), yy, colors.teal, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
							if LD_Docs.DrawRichText then
								LD_Docs.DrawRichText(line, S(20), yy, w - S(28), col, "left", lineH, b.bold)
							else
								draw.SimpleText(line, "LDN.Body", S(20), yy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
							end
						end
					end)
				elseif typ == "callout" then
					local txt = b.text ~= "" and b.text or "Encadre…"
					wrap:SetTall(math.max(S(48), richH(txt) + S(16)))
					local edge = toneColor(b.tone, colors)
					paintRead(function(_, w, h)
						draw.RoundedBox(S(8), 0, 0, w, h, colors.inset)
						surface.SetDrawColor(edge)
						surface.DrawRect(0, 0, S(3), h)
						local tcol = b.text ~= "" and colors.text or colors.dim
						if LD_Docs.DrawRichText then
							LD_Docs.DrawRichText(txt, S(14), S(8), w - S(28), tcol, align, S(18), b.bold)
						end
					end)
				elseif typ == "image" then
					wrap:SetTall(S(140))
					local needAcc = tonumber(b.clearance) or 0
					paintRead(function(_, w, h)
						local mat, status = imageMat(b.url)
						if status == "ready" and mat then
							local tw, th = mat:Width(), mat:Height()
							if tw < 1 then tw = 1 end
							if th < 1 then th = 1 end
							local capH = (b.text ~= "") and S(18) or 0
							local scale = math.min((w - S(20)) / tw, (h - S(12) - capH) / th, 1)
							local dw, dh = math.floor(tw * scale), math.floor(th * scale)
							surface.SetMaterial(mat)
							surface.SetDrawColor(255, 255, 255, 255)
							surface.DrawTexturedRect(math.floor((w - dw) * 0.5), S(6), dw, dh)
							if b.text ~= "" then
								draw.SimpleText(b.text, "LDN.Caption", w * 0.5, h - S(10), colors.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
							end
						else
							local msg = (b.url ~= "" and ((LD_Docs.ImageStatusLabel and LD_Docs.ImageStatusLabel(status)) or "Image")) or "Image — cliquer pour coller une URL"
							draw.SimpleText(msg, "LDN.Caption", w * 0.5, h * 0.5, colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
						if needAcc > 0 then
							draw.SimpleText(accLabel(needAcc), "LDN.Caption", w - S(8), S(6), colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
						end
					end)
					if b.url and b.url ~= "" and LD_Docs.PrefetchImage then
						LD_Docs.PrefetchImage(b.url)
					end
				else -- paragraph
					local text = b.text ~= "" and b.text or "Paragraphe — cliquer pour ecrire…"
					wrap:SetTall(math.max(S(36), richH(text) + S(8)))
					paintRead(function(_, w, h)
						local col = b.text ~= "" and colors.muted or colors.dim
						if LD_Docs.DrawRichText then
							LD_Docs.DrawRichText(text, S(4), S(6), w - S(8), col, align, S(18), b.bold)
						end
					end)
				end

				local hit = noBg(vgui.Create("DButton", body))
				hit:Dock(FILL)
				hit:SetText("")
				hit:SetCursor("hand")
				hit.Paint = function() return true end
				hit.DoClick = function()
					if drag.active then return end
					LDNet.PlaySfx("click")
					selected = i
					rebuild()
				end
			end
		end

		makeGap(canvas, #working.blocks + 1)

		-- force canvas height from children
		canvas.PerformLayout = function(self)
			local h = 0
			for _, child in ipairs(self:GetChildren()) do
				h = h + child:GetTall() + select(2, child:GetDockMargin())
			end
			self:SetTall(math.max(h, S(120)))
		end
		canvas:InvalidateLayout(true)
	end

	-- Top bar: accreditation doc
	local docLbl = vgui.Create("DLabel", topBar)
	docLbl:Dock(LEFT)
	docLbl:SetWide(S(90))
	docLbl:SetFont("LDN.Caption")
	docLbl:SetTextColor(colors.muted)
	docLbl:SetText("Accreditation")
	for lvl = 0, LD_Docs.MAX_CLEARANCE do
		local b = LDNet.Button(topBar, accLabel(lvl), (working.clearance or 0) == lvl and "primary" or "ghost", function()
			working.clearance = lvl
			if IsValid(fr) and fr.SetClearance then fr:SetClearance(lvl) end
			for _, child in ipairs(topBar:GetChildren()) do
				if child._accLvl ~= nil then
					child._variant = (child._accLvl == lvl) and "primary" or "ghost"
				end
			end
		end)
		b:Dock(LEFT)
		b:SetWide(S(52))
		b:DockMargin(0, 0, S(2), 0)
		b._accLvl = lvl
	end

	if #themes > 0 then
		local spacer = vgui.Create("DPanel", topBar)
		spacer:Dock(LEFT)
		spacer:SetWide(S(12))
		spacer.Paint = function() end
		for _, th in ipairs(themes) do
			local btn = LDNet.Button(topBar, th.label, working.theme == th.id and "primary" or "ghost", function()
				working.theme = th.id
				for _, child in ipairs(topBar:GetChildren()) do
					if child._themeId then
						child._variant = (child._themeId == th.id) and "primary" or "ghost"
					end
				end
			end)
			btn:Dock(LEFT)
			btn:SetWide(S(90))
			btn:DockMargin(0, 0, S(4), 0)
			btn._themeId = th.id
		end
	end

	local hint = vgui.Create("DLabel", topBar)
	hint:Dock(RIGHT)
	hint:SetWide(S(200))
	hint:SetFont("LDN.Caption")
	hint:SetTextColor(colors.dim)
	hint:SetContentAlignment(6)
	hint:SetText("Clic = editer · + = ajouter · Entree = § · glisser = ordre")

	rebuild()
	refreshPreviewChrome()

	local cancel = LDNet.Button(footer, "Annuler", "ghost", function()
		closeEditor()
	end)
	cancel:Dock(RIGHT)
	cancel:SetWide(S(100))
	cancel:DockMargin(0, S(8), 0, S(8))

	local save = LDNet.Button(footer, "Enregistrer", "primary", function()
		syncTitle()
		working = LD_Docs.SanitizeDocument(working)
		if opts.onSave then
			local ok = opts.onSave(working)
			if ok ~= false then
				toast("Enregistre", "ok")
				closeEditor()
			else
				toast("Echec enregistrement", "err")
			end
		else
			closeEditor()
		end
	end)
	save:Dock(RIGHT)
	save:SetWide(S(120))
	save:DockMargin(0, S(8), S(8), S(8))

	if opts.allowSubmit then
		local sub = LDNet.Button(footer, "Soumettre", "primary", function()
			syncTitle()
			working = LD_Docs.SanitizeDocument(working)
			if opts.onSave then
				local ok = opts.onSave(working)
				if ok == false then
					toast("Enregistrez d'abord", "err")
					return
				end
			end
			if opts.onSubmit then
				opts.onSubmit(working)
			elseif working.id then
				LD_Docs.Submit(working.id)
			end
			toast("Soumis pour validation", "ok")
			closeEditor()
		end)
		sub:Dock(RIGHT)
		sub:SetWide(S(110))
		sub:DockMargin(0, S(8), S(8), S(8))
	end

	host.OnRemove = function()
		closeInsertMenu()
		endDrag()
	end

	return embedded and host or fr
end

--[[
OpenNewsEditor — convenience: edit news item (title + blocks).
@param item table
@param onSave function?
@return Panel|nil
]]
function LD_Docs.OpenNewsEditor(item, onSave)
	item = LD_Docs.SanitizeNewsItem(item) or LD_Docs.NewNewsItem("Nouveaute")
	local asDoc = {
		id = item.id,
		kind = "news",
		title = item.title,
		updatedAt = item.publishedAt,
		updatedBy = item.author,
		status = "approved",
		blocks = item.blocks,
	}
	return LD_Docs.OpenEditor(asDoc, {
		title = "Editeur nouveaute",
		canEdit = function() return LD_Docs.IsEditor() end,
		onSave = function(doc)
			local out = LD_Docs.SanitizeNewsItem({
				id = item.id,
				title = doc.title,
				author = item.author,
				publishedAt = item.publishedAt or os.time(),
				pinned = item.pinned,
				blocks = doc.blocks,
			})
			if onSave then return onSave(out) end
			return true
		end,
	})
end

--[[
OpenQuotesEditor — list editor for directive / quote-of-day entries.
@param list table?
@param onSave function?
@return Panel|nil
]]
function LD_Docs.OpenQuotesEditor(list, onSave)
	if not LDNet then return end
	if not LD_Docs.IsEditor() then
		toast("Superadmin requis", "err")
		return
	end

	LDNet.CreateFonts()
	local colors = C()
	local working = LD_Docs.SanitizeQuotesList(table.Copy(list or LD_Docs.GetQuotes() or {}))
	if #working < 1 then
		working = LD_Docs.DefaultQuotes()
	end
	local selected = 1

	local fr = LDNet.Tablet({
		title = "Directives du jour",
		accreditation = "Docs",
		wFrac = 0.58,
		hFrac = 0.72,
		minW = 680,
		minH = 480,
		maxW = 1100,
		maxH = 900,
	})

	local host = fr._content
	local pad = LDNet.Pad("page")
	host:DockPadding(pad, pad, pad, pad)

	local hint = vgui.Create("DLabel", host)
	hint:Dock(TOP)
	hint:SetFont("LDN.Caption")
	hint:SetTextColor(colors.muted)
	hint:SetText("Une entree active est tiree chaque jour sur l'accueil. Desactivez sans supprimer.")
	hint:SetTall(S(28))
	hint:DockMargin(0, 0, 0, S(8))
	hint:SetWrap(true)

	local footer = makeFooter(host)

	local split = vgui.Create("DPanel", host)
	split:Dock(FILL)
	split.Paint = function() end

	local left = vgui.Create("DPanel", split)
	left:Dock(LEFT)
	left:SetWide(S(240))
	left:DockMargin(0, 0, S(8), 0)
	left.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(10))
	end

	local scroll = vgui.Create("DScrollPanel", left)
	scroll:Dock(FILL)
	scroll:DockMargin(S(6), S(6), S(6), S(6))
	LDNet.StyleScroll(scroll)

	local right = vgui.Create("DPanel", split)
	right:Dock(FILL)
	right:DockPadding(S(10), S(10), S(10), S(10))
	right.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(10))
	end

	local activeBtn
	local textWrap = LDNet.Input(right, "Texte de la directive")
	textWrap:Dock(FILL)
	textWrap:DockMargin(0, S(40), 0, 0)

	local rebuildList, syncFields

	syncFields = function()
		local q = working[selected]
		if not q then return end
		if textWrap.Entry then
			textWrap.Entry:SetMultiline(true)
			textWrap.Entry:SetContentAlignment(7)
			textWrap.Entry:SetValue(q.text or "")
			textWrap.Entry.OnChange = function(ent) q.text = ent:GetValue() end
		end
		if IsValid(activeBtn) then activeBtn:Remove() end
		activeBtn = LDNet.Button(right, q.active ~= false and "Active" or "Inactive", q.active ~= false and "primary" or "ghost", function()
			q.active = not (q.active ~= false)
			rebuildList()
			syncFields()
		end)
		activeBtn:Dock(TOP)
		activeBtn:SetTall(S(32))
		activeBtn:DockMargin(0, 0, 0, S(8))
		activeBtn:MoveToFront()
	end

	rebuildList = function()
		scroll:Clear()
		for i, q in ipairs(working) do
			local row = vgui.Create("DButton", scroll)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(40))
			row:DockMargin(0, 0, 0, S(2))
			row._i = i
			row.Paint = function(self, w, h)
				if self._i == selected then
					draw.RoundedBox(S(8), 0, 0, w, h, colors.tealSoft)
					surface.SetDrawColor(colors.teal)
					surface.DrawRect(0, S(6), S(3), h - S(12))
				end
				local mark = (q.active ~= false) and "* " or "o "
				local preview = q.text or ""
				if #preview > 32 then preview = string.sub(preview, 1, 32) .. "..." end
				draw.SimpleText(mark .. preview, "LDN.Caption", S(8), h * 0.5, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				return true
			end
			row.DoClick = function(self)
				LDNet.PlaySfx("click")
				selected = self._i
				rebuildList()
				syncFields()
			end
		end
	end

	local tools = vgui.Create("DPanel", left)
	tools:Dock(BOTTOM)
	tools:SetTall(S(36))
	tools:DockMargin(S(6), 0, S(6), S(6))
	tools.Paint = function() end

	local add = LDNet.Button(tools, "+", "primary", function()
		working[#working + 1] = LD_Docs.NewQuote("Nouvelle directive")
		selected = #working
		rebuildList()
		syncFields()
	end)
	add:Dock(LEFT)
	add:SetWide(S(40))
	add:DockMargin(0, 0, S(4), 0)

	local del = LDNet.Button(tools, "Suppr.", "ghost", function()
		if #working <= 1 then
			toast("Gardez au moins une entree", "warn")
			return
		end
		table.remove(working, selected)
		selected = math.Clamp(selected, 1, #working)
		rebuildList()
		syncFields()
	end)
	del:Dock(RIGHT)
	del:SetWide(S(72))

	rebuildList()
	syncFields()

	local cancel = LDNet.Button(footer, "Annuler", "ghost", function() fr:Close() end)
	cancel:Dock(RIGHT)
	cancel:SetWide(S(100))
	cancel:DockMargin(0, S(8), 0, S(8))

	local save = LDNet.Button(footer, "Enregistrer", "primary", function()
		working = LD_Docs.SanitizeQuotesList(working)
		if onSave then
			local ok = onSave(working)
			if ok ~= false then
				toast("Directives enregistrees", "ok")
				fr:Close()
			else
				toast("Echec enregistrement", "err")
			end
		else
			fr:Close()
		end
	end)
	save:Dock(RIGHT)
	save:SetWide(S(120))
	save:DockMargin(0, S(8), S(8), S(8))

	return fr
end

