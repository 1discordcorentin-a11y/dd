-- oink.industries
-- lua source: addons/ld_netui/lua/ld_netui/client/cl_layout.lua
-- LDNet kit · layout / app chrome interieur · .cursor/DESIGN_NET.md
LDNet = LDNet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
-- Space / Pad : definis dans cl_theme.lua (charge avant)

--------------------------------------------------------------------
-- Building blocks
--------------------------------------------------------------------

--[[
En-tete de page (titre + sous-titre).
@param parent Panel
@param title string
@param subtitle string?
@return Panel
]]
function LDNet.PageHeader(parent, title, subtitle)
	local hasSub = subtitle and subtitle ~= ""
	local wrap = vgui.Create("DPanel", parent)
	wrap:Dock(TOP)
	wrap:DockMargin(0, 0, 0, LDNet.Pad("gap"))
	wrap:SetTall(S(hasSub and 56 or 36))
	wrap.Paint = function()
		draw.SimpleText(title or "", "LDN.Headline", 0, S(2), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if hasSub then
			draw.SimpleText(subtitle, "LDN.Small", 0, S(32), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
	return wrap
end

--[[
Label de section (caption uppercase visuelle).
@param parent Panel
@param text string
@return Panel
]]
function LDNet.Section(parent, text)
	local lbl = vgui.Create("DPanel", parent)
	lbl:Dock(TOP)
	lbl:DockMargin(0, LDNet.Pad("section"), 0, LDNet.Pad("tight"))
	lbl:SetTall(S(22))
	lbl.Paint = function()
		draw.SimpleText(text or "", "LDN.CaptionB", 0, S(4), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return lbl
end

--[[
Separateur horizontal discret.
@param parent Panel
@return Panel
]]
function LDNet.Divider(parent)
	local d = vgui.Create("DPanel", parent)
	d:Dock(TOP)
	d:DockMargin(0, LDNet.Pad("gap"), 0, LDNet.Pad("gap"))
	d:SetTall(1)
	d.Paint = function(_, w)
		surface.SetDrawColor(C.sep)
		surface.DrawRect(0, 0, w, 1)
	end
	return d
end

--[[
Espace vertical.
@param parent Panel
@param h number? hauteur @1080
@return Panel
]]
function LDNet.Spacer(parent, h)
	local sp = vgui.Create("DPanel", parent)
	sp:Dock(TOP)
	sp:SetTall(S(h or LDNet.Space.gap))
	sp.Paint = function() end
	return sp
end

--[[
Rangee horizontale (enfants Dock LEFT).
@param parent Panel
@param tall number? @1080
@return Panel
]]
function LDNet.Row(parent, tall)
	local row = vgui.Create("DPanel", parent)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, LDNet.Pad("gap"))
	row:SetTall(S(tall or LDNet.Space.rowH))
	row.Paint = function() end
	return row
end

--[[
Page scrollable avec padding standard (margin ecran).
opts: title, subtitle, noScroll
@return Panel  scroll (ou wrap si noScroll) — Dock TOP les enfants dessus
]]
function LDNet.Page(parent, opts)
	opts = opts or {}
	local pad = LDNet.Pad("page")

	if opts.noScroll then
		local wrap = vgui.Create("DPanel", parent)
		wrap:Dock(FILL)
		wrap:DockMargin(pad, pad, pad, pad)
		wrap.Paint = function() end
		if opts.title then
			LDNet.PageHeader(wrap, opts.title, opts.subtitle)
		end
		return wrap
	end

	local scroll = vgui.Create("DScrollPanel", parent)
	scroll:Dock(FILL)
	scroll:DockMargin(pad, pad, pad, pad)
	LDNet.StyleScroll(scroll)

	if opts.title then
		LDNet.PageHeader(scroll, opts.title, opts.subtitle)
	end

	return scroll
end

--[[
Empty state centre.
@param parent Panel
@param title string
@param body string?
@return Panel
]]
function LDNet.EmptyState(parent, title, body)
	local wrap = vgui.Create("DPanel", parent)
	wrap:Dock(FILL)
	wrap.Paint = function(_, w, h)
		draw.SimpleText(title or "Aucun contenu", "LDN.Headline", w * 0.5, h * 0.42, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if body and body ~= "" then
			draw.SimpleText(body, "LDN.Small", w * 0.5, h * 0.42 + S(28), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	return wrap
end

-- Pas de "InstallApp" : la tablette est un shell kiosk.
-- Consumer : Dock rail / pages dans tablet._content avec LDNet.Pad / Page / Section.
