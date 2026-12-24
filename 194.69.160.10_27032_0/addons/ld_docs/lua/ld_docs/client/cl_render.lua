-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/client/cl_render.lua
-- LD_Docs · viewer (block render + clearance redaction) · LDNet
if not CLIENT then return end

LD_Docs = LD_Docs or {}
LDNet = LDNet or {}

local function S(v)
	return LDNet and LDNet.S(v) or v
end

local function C()
	return (LDNet and LDNet.C) or {}
end

--[[
toneColor — couleur d'accent callout selon tone.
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

-- Calcule les lignes affichées et la hauteur d'un bloc après son dock.
-- @param panel Panel
-- @param width number Largeur intérieure disponible.
-- @param padding number Marge verticale totale.
-- @param minHeight number
local function layoutRichBlock(panel, width, padding, minHeight)
	if width <= 0 then return end
	if panel._wrappedWidth ~= width then
		panel._wrappedWidth = width
		panel._wrappedLines = LD_Docs.WrapRichLines(panel._text, width, panel._bold)
	end
	local height = math.max(minHeight, #panel._wrappedLines * S(18) + padding)
	if panel:GetTall() ~= height then panel:SetTall(height) end
end

--[[
listLines — lignes non vides d'un bloc liste (fallback 1 ligne vide).
@param text string?
@return string[]
]]
local function listLines(text)
	local raw = string.Explode("\n", text or "")
	local out = {}
	for _, ln in ipairs(raw) do
		out[#out + 1] = ln
	end
	if #out < 1 then out[1] = "" end
	return out
end

--[[
LD_Docs.Render — scroll viewer d'un document ou news-like {title, blocks}.
@param parent Panel
@param doc table
@param opts table? noTitle, showMeta, revealAll, clearance
@return Panel|nil
]]
function LD_Docs.Render(parent, doc, opts)
	opts = opts or {}
	if not IsValid(parent) or not LDNet then return nil end
	local colors = C()

	local plyClr = opts.clearance
	if plyClr == nil then
		plyClr = LD_Docs.GetPlayerClearance(LocalPlayer())
	end
	doc = LD_Docs.FilterDocForReader(doc, plyClr, { revealAll = opts.revealAll }) or doc or {}

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function() end

	local scroll = vgui.Create("DScrollPanel", root)
	scroll:Dock(FILL)
	LDNet.StyleScroll(scroll)

	if not opts.noTitle and doc.title and doc.title ~= "" then
		local t = vgui.Create("DLabel", scroll)
		t:Dock(TOP)
		t:SetFont("LDN.Headline")
		t:SetTextColor(colors.text)
		t:SetText(doc.title)
		t:SetTall(S(28))
		t:SetWrap(true)
		t:SetAutoStretchVertical(true)
		t:DockMargin(0, 0, S(8), S(8))
	end

	if opts.showMeta and not doc._sealed then
		local meta = vgui.Create("DLabel", scroll)
		meta:Dock(TOP)
		meta:SetFont("LDN.Mono")
		meta:SetTextColor(colors.dim)
		local by = doc.updatedBy or doc.author or ""
		local when = doc.updatedAt or doc.publishedAt
		local line = ""
		if when and LD_Docs.FormatPublishedAt then
			line = LD_Docs.FormatPublishedAt(when)
		elseif when then
			line = os.date("%d/%m/%Y %H:%M", when)
		end
		if by ~= "" then line = line .. (line ~= "" and " · " or "") .. by end
		if doc.theme and doc.theme ~= "" then
			local th = LD_Docs.GetTheme(doc.theme)
			line = line .. (line ~= "" and " · " or "") .. (th and th.label or doc.theme)
		end
		if (doc.clearance or 0) > 0 then
			line = line .. (line ~= "" and " · " or "") .. "L" .. tostring(doc.clearance)
		end
		if doc.status and doc.status ~= "" and doc.status ~= "approved" then
			line = line .. (line ~= "" and " · " or "") .. string.upper(doc.status)
		end
		meta:SetText(line)
		meta:SetTall(S(16))
		meta:DockMargin(0, 0, S(8), S(10))
	end

	for _, b in ipairs(doc.blocks or {}) do
		local typ = b.type or "paragraph"
		if typ == "divider" then
			local d = vgui.Create("DPanel", scroll)
			d:Dock(TOP)
			d:SetTall(S(16))
			d:DockMargin(0, S(6), S(8), S(6))
			d.Paint = function(_, w, h)
				local th = math.max(2, S(2))
				surface.SetDrawColor(colors.sep or colors.border)
				surface.DrawRect(0, math.floor((h - th) * 0.5), w, th)
			end
		elseif typ == "heading" then
			local row = vgui.Create("DPanel", scroll)
			row:Dock(TOP)
			row:DockMargin(0, S(8), S(8), S(4))
			row:SetTall(S((b.level or 1) <= 1 and 28 or 22))
			row._text = b.text or ""
			row._align = b.align or "left"
			row._bold = b.bold or (b.level or 1) <= 1
			row._col = b._redacted and colors.dim or colors.text
			row.Paint = function(self, w, h)
				if not self._wrappedLines then return end
				LD_Docs.DrawRichText(self._text, 0, S(2), w, self._col, self._align, S(18), self._bold, self._wrappedLines)
			end
			row.PerformLayout = function(self, w)
				layoutRichBlock(self, w, S(4), S(22))
			end
		elseif typ == "bullet" then
			local row = vgui.Create("DPanel", scroll)
			row:Dock(TOP)
			row:DockMargin(0, 0, S(8), S(4))
			row:SetTall(S(22))
			row._lines = listLines(b.text)
			row._red = b._redacted
			row._bold = b.bold
			row.Paint = function(self, w, h)
				if not self._wrappedItems then return end
				local lineH = S(18)
				local col = self._red and colors.dim or colors.text
				local yy = S(2)
				for i, lines in ipairs(self._wrappedItems) do
					draw.SimpleText("•", "LDN.Body", S(4), yy, colors.teal, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
					yy = yy + LD_Docs.DrawRichText(self._lines[i], S(18), yy, w - S(24), col, "left", lineH, self._bold, lines)
				end
			end
			row.PerformLayout = function(self, w)
				local width = w - S(24)
				if width <= 0 or self._wrappedWidth == width then return end
				self._wrappedWidth = width
				self._wrappedItems = {}
				local lineCount = 0
				for i, ln in ipairs(self._lines) do
					local lines = LD_Docs.WrapRichLines(ln, width, self._bold)
					self._wrappedItems[i] = lines
					lineCount = lineCount + #lines
				end
				self:SetTall(math.max(S(22), lineCount * S(18) + S(4)))
			end
		elseif typ == "callout" then
			local box = vgui.Create("DPanel", scroll)
			box:Dock(TOP)
			box:DockMargin(0, S(4), S(8), S(6))
			box:SetTall(S(48))
			local col = toneColor(b.tone, colors)
			box._text = b.text or ""
			box._align = b.align or "left"
			box._bold = b.bold
			box.Paint = function(self, w, h)
				LDNet.PaintInset(0, 0, w, h, S(10))
				surface.SetDrawColor(col)
				surface.DrawRect(0, 0, S(3), h)
				if not self._wrappedLines then return end
				LD_Docs.DrawRichText(self._text, S(12), S(8), w - S(24), colors.text, self._align, S(18), self._bold, self._wrappedLines)
			end
			box.PerformLayout = function(self, w)
				layoutRichBlock(self, w - S(24), S(16), S(40))
			end
		elseif typ == "image" then
			local wrap = vgui.Create("DPanel", scroll)
			wrap:Dock(TOP)
			wrap:DockMargin(0, S(4), S(8), S(8))
			wrap:SetTall(S(180))
			wrap._url = b.url or ""
			wrap._caption = b.text or ""
			wrap._red = b._redacted
			wrap._mat = nil
			wrap._status = "idle"

			if wrap._red then
				wrap:SetTall(S(48))
			elseif wrap._url ~= "" and LD_Docs.PrefetchImage then
				LD_Docs.PrefetchImage(wrap._url)
			end

			wrap.Paint = function(self, w, h)
				LDNet.PaintInset(0, 0, w, h, S(10))
				if self._red then
					draw.SimpleText(self._caption ~= "" and self._caption or "████", "LDN.Body", w * 0.5, h * 0.5, colors.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					return
				end
				local mat, status
				if LD_Docs.GetImageMaterial then
					mat, status = LD_Docs.GetImageMaterial(self._url)
				else
					status = "error"
				end
				self._mat, self._status = mat, status
				local capH = (self._caption ~= "") and S(22) or 0
				local boxH = h - capH - S(8)
				local boxY = S(4)
				if status == "ready" and mat then
					local tw, th = mat:Width(), mat:Height()
					if tw < 1 then tw = 1 end
					if th < 1 then th = 1 end
					local maxW, maxH = w - S(16), math.max(S(40), boxH)
					local scale = math.min(maxW / tw, maxH / th, 1)
					local dw, dh = math.floor(tw * scale), math.floor(th * scale)
					local dx = math.floor((w - dw) * 0.5)
					local dy = boxY + math.floor((maxH - dh) * 0.5)
					surface.SetMaterial(mat)
					surface.SetDrawColor(255, 255, 255, 255)
					surface.DrawTexturedRect(dx, dy, dw, dh)
					local need = dy + dh + capH + S(8)
					if math.abs(need - h) > 2 then
						self:SetTall(math.Clamp(need, S(80), S(420)))
					end
				else
					local msg = (LD_Docs.ImageStatusLabel and LD_Docs.ImageStatusLabel(status)) or "Image indisponible"
					draw.SimpleText(msg, "LDN.Caption", w * 0.5, boxY + boxH * 0.5, colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				if self._caption ~= "" then
					draw.SimpleText(self._caption, "LDN.Caption", w * 0.5, h - S(12), colors.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		else -- paragraph
			local p = vgui.Create("DPanel", scroll)
			p:Dock(TOP)
			p:DockMargin(0, 0, S(8), S(6))
			p:SetTall(S(36))
			p._text = b.text or ""
			p._align = b.align or "left"
			p._bold = b.bold
			p._col = b._redacted and colors.dim or colors.muted
			p.Paint = function(self, w, h)
				if not self._wrappedLines then return end
				LD_Docs.DrawRichText(self._text, 0, S(2), w, self._col, self._align, S(18), self._bold, self._wrappedLines)
			end
			p.PerformLayout = function(self, w)
				layoutRichBlock(self, w, S(4), S(28))
			end
		end
	end

	return root
end

