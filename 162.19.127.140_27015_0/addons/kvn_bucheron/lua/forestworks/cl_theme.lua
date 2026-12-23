-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_theme.lua














local FW = ForestWorks
local D = FW.D

FW.UI = FW.UI or {}
local UI = FW.UI




function UI.ResetTheme()
	UI.ColorCache = {}
	UI.IconCache = {}
end

UI.ResetTheme()


function UI.Color(name, alpha)
	local cache = UI.ColorCache[name]

	if not cache then
		cache = {}
		UI.ColorCache[name] = cache
	end

	alpha = math.Clamp(math.floor(alpha or 255), 0, 255)

	local color = cache[alpha]

	if not color then
		color = FW.Util.Color(FW.Config.Colors[name] or { 255, 255, 255 }, alpha)
		cache[alpha] = color
	end

	return color
end

function UI.Material(name)
	local material = UI.IconCache[name]

	if material == nil then
		material = Material(FW.Config.Icons.Path .. name .. ".png", "smooth")
		if not material or material:IsError() then material = false end

		UI.IconCache[name] = material
	end

	return material
end


function UI.Icon(name, x, y, size, color)
	if not name then return end

	local material = UI.Material(name)
	if not material then return end

	D.Couleur(color or D.BLANC)
	surface.SetMaterial(material)
	surface.DrawTexturedRect(math.floor(x + 0.5), math.floor(y + 0.5), math.floor(size + 0.5), math.floor(size + 0.5))
end


function UI.ItemIcon(item)
	local def = FW.Items[item]
	if not def then return end

	if def.kind == "log" then return "item_log_" .. def.species end
	if def.kind == "plank" or def.kind == "plank_quality" then return "item_plank_bundle_" .. def.species end
	if def.kind == "plank_refined" then return "item_plank_refined_" .. def.species end
	if def.kind == "seed" then return "item_tree_" .. def.species end
	if def.kind == "fuel" then return "ui_fuel", UI.Color("Accent") end

	local recipe = def.recipe and FW.Recipes[def.recipe]

	return recipe and recipe.icon
end


function UI.IsGlyph(name)
	return name ~= nil and string.sub(name, 1, 3) == "ui_"
end




function UI.Scale(value)
	return math.floor(value * UI.Ratio + 0.5)
end






local POLICES = {
	Brand = { "titre", 21 },
	Big = { "titre", 38 },
	Title = { "titre", 27 },
	Figure = { "titre", 26 },
	NumM = { "titre", 17 },
	Num = { "titre", 15 },
	Name = { "gras", 22 },
	Heading = { "gras", 17 },
	Body = { "fort", 15.5 },
	Small = { "moyen", 14 },
	Tiny = { "fort", 13 },
	HUD = { "fort", 16 },
	Button = { "fort", 14 },
	["3DTitle"] = { "titre", 46, true },
	["3DBody"] = { "fort", 34, true },
	["3DTiny"] = { "fort", 20, true },
	Screen = { "titre", 21, true },
	ScreenBody = { "moyen", 17, true },
	ScreenTiny = { "fort", 13.5, true },
}

function UI.CreateFonts()

	UI.Ratio = math.Clamp(math.min(ScrH() / 1080, ScrW() / 1300), 0.66, 2)
	D.k = UI.Ratio

	for name, def in pairs(POLICES) do
		local famille = D.Familles[def[1]]

		local css = def[3] and def[2] or math.max(12, def[2] * UI.Ratio)
		local cellule = math.max(12, math.Round(css * famille[2]))
		local nom = "FW." .. name

		surface.CreateFont(nom, { font = famille[1], size = cellule, weight = 400, extended = true, antialias = true })
		D.Metriques[nom] = { def[1], cellule / famille[2] }
	end

	UI.TextCache, UI.TextCacheSize = {}, 0
	UI.WidthCache, UI.WidthCacheSize = {}, 0
end

UI.CreateFonts()

hook.Add("OnScreenSizeChanged", "ForestWorks.Fonts", function()
	UI.CreateFonts()

	if FW.MenuUI then FW.MenuUI.CloseAll() end
end)




function UI.TextWidth(text, font)
	text = D.Propre(tostring(text))

	local cache = UI.WidthCache[font]
	if not cache then cache = {} UI.WidthCache[font] = cache end

	local w = cache[text]
	if w then return w end

	surface.SetFont(font)
	w = surface.GetTextSize(text)

	UI.WidthCacheSize = UI.WidthCacheSize + 1
	if UI.WidthCacheSize > 3000 then UI.WidthCache, UI.WidthCacheSize = {}, 0 end
	cache[text] = w

	return w
end

function UI.Wrap(text, font, width, maxLines)
	text = D.Propre(tostring(text))


	local byFont = UI.TextCache[font]
	if not byFont then byFont = {} UI.TextCache[font] = byFont end

	width = math.floor(width)

	local byWidth = byFont[width]
	if not byWidth then byWidth = {} byFont[width] = byWidth end

	local byLines = byWidth[maxLines or 0]
	if not byLines then byLines = {} byWidth[maxLines or 0] = byLines end

	local lines = byLines[text]
	if lines then return lines end


	UI.TextCacheSize = (UI.TextCacheSize or 0) + 1

	if UI.TextCacheSize > 600 then
		UI.TextCache, UI.TextCacheSize = {}, 0
	end

	surface.SetFont(font)


	local glue = string.gsub(text, "(%d) (%d)", "%1\194\160%2")
	glue = string.gsub(glue, "(%d) ([%$%%])", "%1\194\160%2")

	lines = {}
	local line = ""

	for word in string.gmatch(glue, "%S+") do
		local attempt = line == "" and word or (line .. " " .. word)

		if line ~= "" and surface.GetTextSize(attempt) > width then
			lines[#lines + 1] = line
			line = word
		else
			line = attempt
		end
	end

	if line ~= "" then lines[#lines + 1] = line end

	if maxLines and #lines > maxLines then
		lines[maxLines] = table.concat(lines, " ", maxLines)

		for index = #lines, maxLines + 1, -1 do lines[index] = nil end
	end


	for index, value in ipairs(lines) do
		if surface.GetTextSize(value) > width then
			local short = value

			while #short > 1 and surface.GetTextSize(short .. "…") > width do
				short = FW.Util.CutString(short, #short - 1)
			end

			lines[index] = string.TrimRight(short) .. "…"
		end
	end

	byLines[text] = lines

	return lines
end

function UI.Fit(text, font, width)
	return UI.Wrap(text, font, width, 1)[1] or ""
end






function UI.Text(text, font, x, y, color, alignX, alignY)
	text = D.Propre(tostring(text))
	if text == "" then return 0 end

	surface.SetFont(font)

	local w, h = surface.GetTextSize(text)

	if alignX == TEXT_ALIGN_CENTER then x = x - w / 2 elseif alignX == TEXT_ALIGN_RIGHT then x = x - w end

	D.CouleurTexte(color or UI.Color("Text"))
	surface.SetTextPos(math.floor(x + 0.5), math.floor(D.Haut(font, y, alignY) + 0.5))
	surface.DrawText(text)

	return w, h
end


function UI.TextShadow(text, font, x, y, color, alignX, alignY, alpha)
	local o = math.max(1, math.floor(UI.Ratio + 0.5))

	UI.Text(text, font, x + o, y + o, UI.Color("Shadow", (alpha or 255) * 0.55), alignX, alignY)

	return UI.Text(text, font, x, y, color, alignX, alignY)
end


local MINUSCULES = { ["À"] = "à", ["Â"] = "â", ["Ç"] = "ç", ["É"] = "é", ["È"] = "è", ["Ê"] = "ê", ["Ë"] = "ë", ["Î"] = "î", ["Ï"] = "ï", ["Ô"] = "ô", ["Ù"] = "ù", ["Û"] = "û" }
local phrases = {}

function UI.Phrase(text)
	local r = phrases[text]
	if r then return r end


	local b = string.byte(text, 1) or 0
	local cut = 1 + (b < 128 and 1 or (b < 224 and 2 or (b < 240 and 3 or 4)))
	local rest = string.lower(string.sub(text, cut))

	for upper, lower in pairs(MINUSCULES) do rest = string.Replace(rest, upper, lower) end

	r = string.sub(text, 1, cut - 1) .. rest
	phrases[text] = r

	return r
end





UI.R_CONTROL, UI.R_CARD, UI.R_WINDOW = 12, 16, 22



local VOILE = 247

function UI.Box(x, y, w, h, color, radius)
	D.Boite(x, y, w, h, radius or UI.Scale(8), color)
end


function UI.Surface(x, y, w, h, radius, fill, line)
	radius = radius or UI.Scale(UI.R_CARD)
	D.Boite(x, y, w, h, radius, D.CRAIE, fill or 11)
	if line ~= false then D.Filet(x, y, w, h, radius, D.CRAIE, line or 16) end
end



function UI.Tile(x, y, w, h, light, lightAlpha)
	local r = UI.Scale(UI.R_CONTROL)

	D.Boite(x, y, w, h, r, D.CRAIE, 16)
	D.Masque(x, y, w, h, r)
	D.Lumiere(x + w / 2, y + h * 0.45, w * 0.62, h * 0.6, D.CRAIE, 26)
	D.FinMasque()

	if light then
		D.Masque(x, y, w, h, r)
		D.Lumiere(x + w / 2, y + h * 0.72, w * 0.62, h * 0.55, light, lightAlpha or 70)
		D.FinMasque()
	end

	D.Filet(x, y, w, h, r, D.CRAIE, 12)
end


function UI.HeroSurface(x, y, w, h, tone)
	local r = UI.Scale(UI.R_CARD)

	D.Boite(x, y, w, h, r, D.CRAIE, 12)
	D.Masque(x, y, w, h, r)
	D.Lumiere(x + w * 0.1, y + h * 0.1, w * 0.55, h * 1.2, tone or D.SARCELLE, 42)
	D.FinMasque()
	D.Filet(x, y, w, h, r, D.CRAIE, 20)
end






function UI.Figure(x, y, w, h, value, label, tone, part, partTone)
	local s = UI.Scale

	D.Boite(x, y, w, h, s(UI.R_CONTROL), D.CRAIE, 9)
	D.Filet(x, y, w, h, s(UI.R_CONTROL), D.CRAIE, 14)

	local tx, room = x + s(14), w - s(28)
	local mid = y + h / 2 - (part and s(5) or 0)

	UI.Text(UI.Fit(value, "FW.Figure", room), "FW.Figure", tx, mid - s(9), tone or UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(UI.Fit(label, "FW.Small", room), "FW.Small", tx, mid + s(17), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if part then D.Barre(tx, y + h - s(13), room, s(4), part, partTone or D.SARCELLE) end
end

function UI.Bar(x, y, w, h, fraction, color, back)
	if back then
		D.Boite(x, y, w, h, h / 2, back)
		fraction = math.Clamp(fraction or 0, 0, 1)
		if fraction > 0 then D.Boite(x, y, math.max(h, w * fraction), h, h / 2, color or D.SARCELLE) end
		return
	end

	D.Barre(x, y, w, h, fraction, color or D.SARCELLE)
end


local NEUTRES = { Panel = true, PanelLight = true, Hover = true, Background = true, Sidebar = true, WoodDark = true, Muted = true }

local function neutre(color)
	if not color then return true end

	for name in pairs(NEUTRES) do
		local def = FW.Config.Colors[name]
		if def and def[1] == color.r and def[2] == color.g and def[3] == color.b then return true end
	end

	return false
end

UI.IsNeutral = neutre





function UI.Pill(text, x, y, background, foreground, alignRight)
	local s = UI.Scale
	local width = UI.TextWidth(text, "FW.Tiny") + s(18)
	local height = s(24)

	if alignRight then x = x - width end

	if neutre(background) then
		D.Boite(x, y, width, height, s(UI.R_CONTROL), D.CRAIE, 16)
		UI.Text(text, "FW.Tiny", x + width / 2, y + height / 2, UI.Color("Text", D.T2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		D.Boite(x, y, width, height, s(UI.R_CONTROL), background, 48)
		UI.Text(text, "FW.Tiny", x + width / 2, y + height / 2, background, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return width
end





UI.ETAT = { avenir = D.OR, fait = D.VALIDE, actif = D.SARCELLE, erreur = D.CORAIL }

local RARETES = { Color(184, 196, 196), Color(126, 208, 238), Color(96, 150, 236), Color(184, 140, 236), Color(236, 150, 92) }

function UI.Rarity(id)
	local tier = FW.Rarity(id)
	return tier, RARETES[tier] or RARETES[1]
end



function UI.RarityTag(species, x, y, compact, align)
	local s = UI.Scale
	local tier, color = UI.Rarity(species)
	local text = FW.L("rarity_" .. tier)
	local star, gap = s(compact and 10 or 12), s(2)
	local stars = compact and 1 or tier
	local height = s(compact and 20 or 24)
	local width = s(9) + stars * (star + gap) + s(4) + UI.TextWidth(text, "FW.Tiny") + s(10)

	if align == "center" then x = x - width / 2 end

	D.Boite(x, y, width, height, height / 2, color, 40)

	for index = 1, stars do
		UI.Icon("ui_star", x + s(9) + (index - 1) * (star + gap), y + (height - star) / 2, star, color)
	end

	UI.Text(text, "FW.Tiny", x + s(13) + stars * (star + gap), y + height / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return width
end


function UI.KeyCap(text, x, y, alpha)
	local s = UI.Scale
	local width = math.max(s(26), UI.TextWidth(text, "FW.Num") + s(14))
	local a = alpha or 255

	D.Boite(x, y + s(2), width, s(24), s(6), UI.Color("KeyShadow"), a)
	D.Boite(x, y, width, s(24), s(6), D.CRAIE, a)
	UI.Text(text, "FW.Num", x + width / 2, y + s(12), UI.Color("Background", a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return width
end








function UI.Button(parent, text, click, options)
	options = options or {}

	local s = UI.Scale
	local button = vgui.Create("DButton", parent)
	local iconWidth = options.icon and s(22) or 0

	button.FWText = text
	button.FWHover = 0
	button:SetText("")
	button:SetSize(math.max(s(64), UI.TextWidth(text, "FW.Button") + s(32) + iconWidth), s(options.height or 36))

	if options.enabled == false then button:SetEnabled(false) end

	function button:Paint(w, h)
		local enabled = self:IsEnabled()
		local hover = enabled and self:IsHovered()


		self.FWHover = math.Approach(self.FWHover, hover and 1 or 0, FrameTime() * 8)

		local t = self.FWHover
		local r = s(UI.R_CONTROL)
		local down = hover and self:IsDown()
		local fg

		if not enabled then
			D.Boite(0, 0, w, h, r, D.CRAIE, 10)
			fg = UI.Color("Text", D.T3)
		elseif options.danger then
			D.Boite(0, 0, w, h, r, D.CORAIL, down and 210 or 235 + 20 * t)
			fg = UI.Color("Background")
		elseif options.primary then
			D.Boite(0, 0, w, h, r, D.SARCELLE, down and 215 or 255)
			if t > 0 then D.Boite(0, 0, w, h, r, D.MENTHE, 90 * t) end
			fg = UI.Color("Background")
		else
			D.Boite(0, 0, w, h, r, D.CRAIE, (down and 34 or 18) + 16 * t)
			D.Filet(0, 0, w, h, r, D.CRAIE, 20 + 14 * t)
			fg = UI.Color("Text")
		end


		local tw = UI.TextWidth(self.FWText, "FW.Button")
		local left = (w - tw - (options.icon and s(24) or 0)) / 2

		if options.icon then
			UI.Icon(options.icon, left, (h - s(16)) / 2, s(16), fg)
			left = left + s(24)
		end

		UI.Text(self.FWText, "FW.Button", left, h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	function button:DoClick()

		local now = SysTime()
		if (self.FWNext or 0) > now then return end

		self.FWNext = now + 0.25
		surface.PlaySound("garrysmod/ui_click.wav")
		click(self)
	end

	return button
end


function UI.Segment(parent, text, icon, selected, click)
	local s = UI.Scale
	local button = vgui.Create("DButton", parent)
	local iconWidth = icon and s(22) or 0

	button.FWText = text
	button.FWHover = 0
	button:SetText("")
	button:SetSize(UI.TextWidth(text, "FW.Button") + s(30) + iconWidth, s(36))

	function button:Paint(w, h)
		local r = s(UI.R_CONTROL)
		self.FWHover = math.Approach(self.FWHover, (self:IsHovered() and not selected) and 1 or 0, FrameTime() * 8)

		if selected then
			D.Boite(0, 0, w, h, r, D.SARCELLE, 34)
			D.Filet(0, 0, w, h, r, D.SARCELLE, 80)
		else
			D.Boite(0, 0, w, h, r, D.CRAIE, 10 + 14 * self.FWHover)
		end

		local color = selected and UI.Color("Text") or UI.Color("Text", D.T2 + (255 - D.T2) * self.FWHover)

		if icon then UI.Icon(icon, s(12), (h - s(16)) / 2, s(16), selected and UI.Color("Accent") or color) end
		UI.Text(self.FWText, "FW.Button", (w + iconWidth) / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	function button:DoClick()
		if selected then return end
		surface.PlaySound("garrysmod/ui_click.wav")
		click(self)
	end

	return button
end




local function panel(parent, width, height)
	local result = vgui.Create("DPanel", parent)

	result:SetPaintBackground(false)
	result:SetTall(height)
	result.FWWide, result.FWTall = width, height
	result.FWNextY = 0

	return result
end





function UI.Block(parent, height, gap)
	local block = panel(parent, parent.FWWide, height)
	local y = parent.FWNextY or 0

	block:SetPos(0, y)
	block:SetSize(parent.FWWide, height)

	parent.FWNextY = y + height + (gap or UI.Scale(10))

	return block
end


function UI.Grid(parent, columns, height)
	local gap = UI.Scale(10)
	local width = math.floor((parent.FWWide - gap * (columns - 1)) / columns)
	local index, line = 0, nil

	return function()
		if index % columns == 0 then line = UI.Block(parent, height) end

		local cell = panel(line, width, height)

		cell:SetWide(width)
		cell:Dock(LEFT)
		cell:DockMargin(0, 0, index % columns == columns - 1 and 0 or gap, 0)

		index = index + 1

		return cell
	end
end


function UI.Heading(parent, text, icon)
	local s = UI.Scale
	local block = UI.Block(parent, s(40), s(4))

	function block:Paint(w, h)
		local x = 0
		local y = h - s(14)


		local shown = UI.Fit(text, "FW.Heading", w - x)
		UI.Text(shown, "FW.Heading", x, y, nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local after = x + UI.TextWidth(shown, "FW.Heading") + s(14)

		if after < w then D.Rect(after, y, w - after, math.max(1, s(1)), D.CRAIE, 16) end
	end

	return block
end

function UI.Paragraph(parent, text, colorName)
	local s = UI.Scale
	local lines = UI.Wrap(text, "FW.Small", parent.FWWide - s(8))
	local block = UI.Block(parent, #lines * s(21) + s(6))
	local color = colorName and colorName ~= "Muted" and UI.Color(colorName) or UI.Color("Text", D.T2)

	function block:Paint()
		for index, line in ipairs(lines) do
			UI.Text(line, "FW.Small", s(2), s(2) + (index - 1) * s(21), color)
		end
	end

	return block
end

function UI.Empty(parent, icon, text)
	local s = UI.Scale
	local lines = UI.Wrap(text, "FW.Small", math.min(parent.FWWide - s(80), s(520)))
	local block = UI.Block(parent, s(146) + #lines * s(21))

	function block:Paint(w, h)
		UI.Surface(0, 0, w, h, s(UI.R_CARD), 6, 12)


		local d = s(88)
		local rondelle = D.Mat("rondelle")
		if rondelle then
			D.Image(rondelle, (w - d) / 2, s(20), d, d, nil, 120)
		else
			D.Boite((w - d) / 2, s(20), d, d, d / 2, D.CRAIE, 12)
		end

		for index, line in ipairs(lines) do
			UI.Text(line, "FW.Small", w / 2, s(124) + (index - 1) * s(21), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER)
		end
	end

	return block
end












function UI.Card(cell, options)
	local s = UI.Scale
	local w, h = cell.FWWide, cell.FWTall
	local pad = s(14)
	local buttons = options.buttons or {}
	local stack = options.stack and #buttons > 0
	local upper = stack and (h - s(50)) or h

	local iconSize = 0

	if options.icon then iconSize = math.min(upper - pad * 2 + s(4), s(options.iconSize or 60)) end

	local edge = w - pad

	for index = #buttons, 1, -1 do
		local def = buttons[index]
		local button = UI.Button(cell, def.text, def.click, def)

		edge = edge - button:GetWide()
		button:SetPos(edge, stack and (h - button:GetTall() - s(12)) or math.floor((h - button:GetTall()) / 2))
		edge = edge - s(8)
	end

	local textX = pad + (options.icon and iconSize + s(14) or 0)
	local textRight = stack and (w - pad) or (edge - s(6))
	local badgeSpace = options.badge and UI.TextWidth(options.badge, "FW.Tiny") + s(30) or 0

	function cell:Paint(width, height)
		local r = s(UI.R_CARD)

		if options.selected then
			D.Boite(0, 0, width, height, r, D.SARCELLE, 26)
			D.Filet(0, 0, width, height, r, D.SARCELLE, 90)
		else
			UI.Surface(0, 0, width, height, r, options.dim and 6 or 11, options.dim and 10 or 16)
		end

		if options.icon then
			local top = (upper - iconSize) / 2
			local glyph = UI.IsGlyph(options.icon)
			local light = options.accent or (glyph and options.iconColor) or nil

			UI.Tile(pad, top, iconSize, iconSize, not options.dim and light or nil, glyph and 40 or 75)

			local inset = glyph and iconSize * 0.27 or iconSize * 0.05
			local color = options.iconColor or (glyph and UI.Color("Accent") or nil)

			if options.dim then color = glyph and UI.Color("Text", D.T3) or UI.Color("White", 110) end

			UI.Icon(options.icon, pad + inset, top + inset, iconSize - inset * 2, color)

			if options.star then
				local st = s(18)
				D.Boite(pad + iconSize - st - s(4), top + s(4), st, st, st / 2, D.NUIT, 200)
				UI.Icon("ui_star", pad + iconSize - st - s(1), top + s(7), st - s(6), UI.Color("Gold"))
			end
		elseif options.accent then
			D.Boite(pad, s(20), s(8), s(8), s(4), options.accent)
			textX = pad + s(16)
		end

		local available = math.max(s(30), textRight - textX)
		local sub = options.sub
		if isfunction(sub) then sub = sub() end



		local titleText = options.title or ""
		local titleLines = { titleText }
		if UI.TextWidth(titleText, "FW.Body") > available - badgeSpace then
			titleLines = UI.Wrap(titleText, "FW.Body", available - badgeSpace, 2)
		end
		local titleExtra = (#titleLines - 1) * s(20)

		local lines = {}
		local room = math.Clamp(math.floor((upper - s(44) - titleExtra - (options.progress and s(18) or 0)) / s(20)), 1, 3)

		if sub and sub ~= "" then lines = UI.Wrap(sub, "FW.Small", available, room) end

		local extra = (options.progress and s(18) or 0) + (options.pips and s(18) or 0)
		local blockH = s(22) + titleExtra + #lines * s(20) + extra
		local y = math.max(s(10), (upper - blockH) / 2)
		local titleY = y

		for index, line in ipairs(titleLines) do
			UI.Text(line, "FW.Body", textX, y + (index - 1) * s(20), UI.Color("Text", options.dim and D.T2 or 255))
		end
		y = y + titleExtra

		if options.badge then

			local by = (#buttons > 0 and not stack) and (upper - s(24)) / 2 or (titleY - s(2))
			UI.Pill(options.badge, textRight, by, options.badgeColor, options.badgeText, true)
		end

		y = y + s(24)

		local subColor = options.subColor and UI.Color(options.subColor) or UI.Color("Text", D.T2)

		for _, line in ipairs(lines) do
			UI.Text(line, "FW.Small", textX, y, subColor)
			y = y + s(20)
		end

		if options.pips then
			local rank, max = options.pips[1], options.pips[2]
			local gap = s(5)
			local pip = math.min(s(30), (available - gap * (max - 1)) / math.max(1, max))

			for index = 1, max do
				D.Boite(textX + (index - 1) * (pip + gap), y + s(7), pip, s(6), s(3), index <= rank and D.SARCELLE or D.CRAIE, index <= rank and 255 or 22)
			end

			y = y + s(18)
		end

		if options.progress then
			UI.Bar(textX, y + s(8), available, s(6), options.progress(), options.progressColor)
		end
	end

	return cell
end

function UI.Row(parent, options)
	return UI.Card(UI.Block(parent, UI.Scale(options.height or 78)), options)
end





function UI.Medal(cx, cy, radius, level, fraction, font)
	local rondelle = D.Mat("rondelle")


	D.Lumiere(cx + radius * 0.08, cy + radius * 0.16, radius * 1.25, radius * 1.15, D.ENCRE0, 170)
	if fraction then D.Anneau(cx, cy, radius * 1.2, fraction, D.SARCELLE, 255, D.CRAIE, 30) end

	if rondelle then
		D.Image(rondelle, cx - radius, cy - radius, radius * 2, radius * 2)
	else
		D.Boite(cx - radius, cy - radius, radius * 2, radius * 2, radius, D.AUBIER, 255)
	end

	local h = radius * (string.len(tostring(level)) > 1 and 0.98 or 1.08)

	if D.Mat("chiffres") and h >= UI.Scale(28) then
		D.Chiffres(level, cx, cy + radius * 0.02, h)
	elseif radius < UI.Scale(24) then

		local r = radius * 0.66
		D.Boite(cx - r, cy - r, r * 2, r * 2, r, D.ENCRE, 225)
		UI.TextShadow(tostring(level), font or "FW.Num", cx, cy, UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		UI.Text(tostring(level), font or "FW.Title", cx, cy, UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end













UI.Fenetres = UI.Fenetres or setmetatable({}, { __mode = "k" })

function UI.Window(options)
	local s = UI.Scale
	local frame = vgui.Create("DFrame")
	local m = s(36)
	local width = math.min(ScrW() - 24, s(options.width or 1120))
	local height = math.min(ScrH() - 24, s(options.height or 760))
	local side = s(248)
	local header = s(98)
	local heroH = s(178)
	local navTop = options.hero and (s(86) + heroH + s(16)) or s(96)
	local R = s(UI.R_WINDOW)
	local footerH = s(options.footerHeight or 134)
	local maxHeight = height

	local sideMin = navTop + #options.pages * s(50) + s(24) + footerH + s(16)


	D.VerreDemarrer(function() return FW.MenuUI ~= nil and FW.MenuUI.AnyOpen ~= nil and FW.MenuUI.AnyOpen() end)


	hook.Add("OnPauseMenuShow", "ForestWorks.Fenetre", function()
		if FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen() then
			FW.MenuUI.CloseAll()
			return false
		end

		hook.Remove("OnPauseMenuShow", "ForestWorks.Fenetre")
	end)





	hook.Add("HUDShouldDraw", "ForestWorks.Fenetre", function(nom)
		if nom == "KvnChat" and FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen() then return false end
	end)



	UI.Fenetres[frame] = true

	frame:SetSize(width + m * 2, height + m * 2)
	frame:Center()
	frame:SetTitle("")
	frame:ShowCloseButton(false)
	frame:SetDraggable(true)
	frame:SetDeleteOnClose(true)
	frame:DockPadding(m + side + s(26), m + header, m + s(14), m + s(18))
	frame:MakePopup()


	frame:SetKeyboardInputEnabled(false)


	local openedAt = RealTime()
	local baseX, baseY = frame:GetPos()
	frame:SetAlpha(1)
	frame.FWBaseY = baseY

	local active = options.pages[1]

	for _, page in ipairs(options.pages) do
		if options.start and page.id == options.start then active = page end
	end

	function frame:FWOpening()
		local t = math.Clamp((RealTime() - openedAt) / 0.24, 0, 1)
		if t >= 1 and self.FWOpened then return end

		local e = 1 - (1 - t) ^ 3
		self:SetAlpha(255 * e)

		local x = self:GetPos()
		if not self:IsDragging() then self:SetPos(x, baseY + math.floor(s(10) * (1 - e))) end

		self.FWOpened = t >= 1
	end

	function frame:IsDragging() return self.Dragging ~= nil end

	function frame:Paint(w, h)

		self:FWOpening()

		local W, H = w - m * 2, h - m * 2



		D.Ombre(m, m, W, H, "fenetre", 190)

		local sx, sy = self:LocalToScreen(0, 0)

		D.Masque(m, m, W, H, R)
			if D.Verre(m, m, W, H, sx, sy) then
				D.Rect(m, m, W, H, D.PROFOND, VOILE)
			else
				D.Rect(m, m, W, H, D.PROFOND, 255)
			end


			D.Rect(m, m, side, H, D.NUIT, 120)

			D.Degrade(m, m, W, s(220), D.MENTHE, 9)
			local cernes = D.Mat("cernes")
			if cernes then D.Image(cernes, m - s(190), m - s(210), s(560), s(560), D.AUBIER, 15) end
		D.FinMasque()

		D.Rect(m + side, m + s(22), math.max(1, s(1)), H - s(44), D.CRAIE, 14)

		D.Filet(m, m, W, H, R, D.MENTHE, 64)


		local bx, by = m + s(22), m + s(24)
		D.Boite(bx, by, s(40), s(40), s(UI.R_CONTROL), D.SARCELLE, 40)
		UI.Icon("ui_tree", bx + s(10), by + s(10), s(20), UI.Color("Accent"))
		UI.Text(UI.Fit(FW.L("brand"), "FW.Brand", side - s(90)), "FW.Brand", bx + s(54), by + s(20), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


		if options.hero then
			local hx, hy, hw = m + s(16), m + s(84), side - s(32)
			local glyph = UI.IsGlyph(options.hero)

			D.Boite(hx, hy, hw, heroH, s(UI.R_CARD), D.NUIT, 160)
			D.Masque(hx, hy, hw, heroH, s(UI.R_CARD))
			D.Lumiere(hx + hw / 2, hy + heroH * 0.78, hw * 0.62, heroH * 0.5, D.SARCELLE, 46)
			D.Lumiere(hx + hw / 2, hy + heroH * 0.5, hw * 0.55, heroH * 0.6, D.CRAIE, 14)
			D.FinMasque()
			D.Filet(hx, hy, hw, heroH, s(UI.R_CARD), D.CRAIE, 14)
			D.Lumiere(hx + hw / 2, hy + heroH - s(22), hw * 0.36, s(10), D.ENCRE0, 160)

			local size = s(glyph and 72 or 162)
			UI.Icon(options.hero, hx + (hw - size) / 2, hy + (heroH - size) / 2 - s(4), size, glyph and UI.Color("Accent") or nil)
		end


		local title = options.title

		if #options.pages > 1 then

			local dit = string.find(string.lower(options.title), string.lower(active.text), 1, true)
			title = options.hero and (dit and options.title or (options.title .. " · " .. active.text)) or active.text
		end

		local tx = m + side + s(26)
		UI.Text(UI.Fit(title, "FW.Title", W - side - s(110)), "FW.Title", tx, m + s(42), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local subtitle = options.subtitle and options.subtitle(active.id)

		if subtitle then
			UI.Text(UI.Fit(subtitle, "FW.Small", W - side - s(60)), "FW.Small", tx, m + s(72), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end


		if options.footer then options.footer(m + s(16), m + H - s(16) - footerH, side - s(32), footerH) end
	end

	local close = vgui.Create("DButton", frame)
	close:SetText("")
	close:SetSize(s(36), s(36))
	close:SetPos(m + width - s(56), m + s(24))
	close:SetTooltip(FW.L("close"))
	close.FWHover = 0

	function close:DoClick()
		frame:Close()
	end

	function close:Paint(w, h)
		self.FWHover = math.Approach(self.FWHover, self:IsHovered() and 1 or 0, FrameTime() * 8)

		D.Boite(0, 0, w, h, s(UI.R_CONTROL), D.CRAIE, 16 + 22 * self.FWHover)
		UI.Icon("ui_cross", w * 0.32, h * 0.32, w * 0.36, UI.Color("Text", 200 + 55 * self.FWHover))
	end

	local body = vgui.Create("DPanel", frame)
	body:Dock(FILL)
	body:SetPaintBackground(false)

	local contentWidth = width - side - s(26) - s(14) - s(16)
	local scroll

	function frame:Rebuild(keepScroll)
		if not IsValid(body) then return end

		local previous = 0
		if keepScroll and IsValid(scroll) then previous = scroll:GetVBar():GetScroll() end

		body:Clear()

		scroll = vgui.Create("DScrollPanel", body)
		scroll:Dock(FILL)
		scroll.FWWide = contentWidth
		scroll.FWNextY = 0

		local bar = scroll:GetVBar()
		bar:SetWide(s(6))
		bar:SetHideButtons(true)

		function bar:Paint(w, h)
			D.Boite(0, 0, w, h, w / 2, D.CRAIE, 8)
		end

		function bar.btnGrip:Paint(w, h)
			D.Boite(0, 0, w, h, w / 2, D.CRAIE, self:IsHovered() and 90 or 52)
		end

		active.build(scroll)


		local tail = vgui.Create("DPanel", scroll)
		tail:SetPaintBackground(false)
		tail:SetPos(0, scroll.FWNextY or 0)
		tail:SetSize(1, s(6))



		local wanted = math.Clamp(header + (scroll.FWNextY or 0) + s(6) + s(18), math.max(s(560), sideMin), maxHeight)
		local current = frame:GetTall() - m * 2

		if (not keepScroll and wanted ~= current) or wanted > current then
			frame:SetTall(wanted + m * 2)
			local x = frame:GetPos()
			baseY = math.floor((ScrH() - frame:GetTall()) / 2)
			frame:SetPos(x, baseY)
		end


		function scroll:PaintOver(w, h)
			local vbar = self:GetVBar()
			if not vbar.Enabled then return end

			local f = s(18)
			if vbar:GetScroll() > 1 then D.Degrade(0, 0, w, f, D.PROFOND, 250) end
			if vbar:GetScroll() < vbar.CanvasSize - 1 then D.Degrade(0, h - f, w, f, D.PROFOND, 250, true) end
		end

		if previous > 0 then
			local current = scroll


			timer.Simple(0.03, function()
				if IsValid(current) then current:GetVBar():SetScroll(previous) end
			end)
		end
	end


	for index, page in ipairs(options.pages) do
		local button = vgui.Create("DButton", frame)

		button.FWTab = page.text
		button.FWHover = 0
		button:SetText("")
		button:SetPos(m + s(14), m + navTop + (index - 1) * s(50))
		button:SetSize(side - s(28), s(44))

		function button:Paint(w, h)
			local selected = active == page

			self.FWHover = math.Approach(self.FWHover, (self:IsHovered() and not selected) and 1 or 0, FrameTime() * 8)

			if selected then
				D.Boite(0, 0, w, h, s(UI.R_CONTROL), D.SARCELLE, 34)
				D.Filet(0, 0, w, h, s(UI.R_CONTROL), D.SARCELLE, 80)
			elseif self.FWHover > 0 then
				D.Boite(0, 0, w, h, s(UI.R_CONTROL), D.CRAIE, 14 * self.FWHover)
			end

			local color = selected and UI.Color("Text") or UI.Color("Text", D.T2 + (255 - D.T2) * self.FWHover)

			UI.Icon(page.icon, s(14), (h - s(18)) / 2, s(18), selected and UI.Color("Accent") or color)
			UI.Text(UI.Fit(page.text, "FW.Body", w - s(54)), "FW.Body", s(44), h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		function button:DoClick()
			if active == page then return end

			surface.PlaySound("garrysmod/ui_click.wav")
			active = page
			frame:Rebuild(false)
		end
	end

	frame:Rebuild(false)

	return frame
end




local ANGLE = Angle(0, 0, 90)

local function facingAngle()
	ANGLE.y = EyeAngles().y - 90
	return ANGLE
end


local function fade(distance)
	return math.Clamp((1 - distance) * 4, 0, 1) * 255
end

function UI.Panel3D(pos, title, lines, progress, distance, icon)
	local alpha = fade(distance)
	if alpha <= 0 then return end

	lines = lines or {}

	local iconSpace = icon and 74 or 0
	local width = UI.TextWidth(title, "FW.3DTitle") + iconSpace + 64

	for _, line in ipairs(lines) do width = math.max(width, UI.TextWidth(line, "FW.3DBody") + 64) end

	width = math.max(360, width)

	local height = 100 + #lines * 46 + (#lines > 0 and 12 or 0) + (progress and 32 or 0)
	local x, y = -width / 2, -height - 18



	local brouillard = render.GetFogMode()
	render.FogMode(MATERIAL_FOG_NONE)

	cam.Start3D2D(pos, facingAngle(), FW.Config.UI.PanelScale * (0.85 + distance * 0.5))

		D.Boite(x, y, width, height, 26, D.PROFOND, alpha)
		D.Boite(x, y, width, 70, 26, D.CRAIE, alpha * 0.03)
		D.Filet(x, y, width, height, 26, D.MENTHE, alpha * 0.22)
		D.Boite(-7, y + height + 8, 14, 14, 7, D.SARCELLE, alpha)

		if icon then
			D.Boite(x + 26, y + 20, 56, 56, 16, D.SARCELLE, alpha * 0.16)
			UI.Icon(icon, x + 38, y + 32, 32, UI.Color("Accent", alpha))
		end

		UI.Text(title, "FW.3DTitle", x + 32 + iconSpace, y + 48, UI.Color("Text", alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		for index, line in ipairs(lines) do
			UI.Text(line, "FW.3DBody", x + 32, y + 64 + index * 46, UI.Color("Text", alpha * 0.8))
		end

		if progress then
			D.Barre(x + 32, y + height - 30, width - 64, 12, progress, UI.Color("Accent", alpha), alpha, D.CRAIE, alpha * 0.1)
		end
	cam.End3D2D()

	render.FogMode(brouillard)
end

function UI.ZoneLabel3D(pos, text, progress, distance)
	local alpha = fade(distance)
	if alpha <= 0 then return end

	cam.Start3D2D(pos, facingAngle(), 0.07)
		D.Boite(-110, -66, 220, 66, 18, D.PROFOND, alpha)
		D.Filet(-110, -66, 220, 66, 16, D.MENTHE, alpha * 0.22)
		UI.Icon("ui_axe", -92, -56, 26, UI.Color("Accent", alpha))
		UI.Text(text, "FW.3DBody", 14, -50, UI.Color("Text", alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		D.Barre(-92, -22, 184, 8, progress, UI.Color("Accent", alpha), alpha, D.CRAIE, alpha * 0.1)
	cam.End3D2D()
end

