-- oink.industries
-- lua source: addons/ld_ui/lua/ld_ui/client/cl_profiler.lua
-- LDUI kit · audit menus vivants (debug) · concommand: ldui_perf
-- Priorite: menus/panels encore charges inutilement. Zero cout quand OFF.
LDUI = LDUI or {}

local IsValid = IsValid
local pairs = pairs
local ipairs = ipairs
local tostring = tostring
local floor = math.floor
local max = math.max
local min = math.min
local format = string.format

local enabled = false

-- activity counters (counts, not SysTime — trop bruité sous 0.01ms)
local fBlurN, fBlurLayers, fScpN, fGlassN = 0, 0, 0, 0
local secT, secFrames = 0, 0
local secBlurN, secBlurLayers, secScpN, secGlassN, secMaxBlurN = 0, 0, 0, 0, 0

local snap = {
	fps = 0,
	blurN = 0,
	blurLayers = 0,
	scpN = 0,
	glassN = 0,
	maxBlurN = 0,
	roots = {},
	suspects = {},
	counts = {},
}

local origBlur, origGlass, origScp

local COL_BG = Color(12, 12, 12, 215)
local COL_LINE = Color(196, 168, 140, 40)
local COL_TITLE = Color(196, 168, 140, 230)
local COL_TEXT = Color(232, 228, 220, 230)
local COL_MUTED = Color(160, 154, 142, 200)
local COL_WARN = Color(194, 59, 59, 230)
local COL_OK = Color(120, 170, 120, 220)
local COL_DIM = Color(120, 118, 110, 180)

-- classes / noms a ignorer (chrome moteur / spawnmenu)
local IGNORE_CLASS = {
	CHudChat = true,
	CHudMenu = true,
	CHudWeaponSelection = true,
	Panel = true,
	AvatarImage = true, -- scoreboard leftovers, bruit
}
local IGNORE_NAME = {
	GModBase = true,
	DermaDefault = true,
}
-- roots moteur volontairement caches (Q/C menu) — pas des leaks LDUI
local ENGINE_PERSIST = {
	ContextMenu = true,
	SpawnMenu = true,
}

local function resetFrame()
	fBlurN, fBlurLayers, fScpN, fGlassN = 0, 0, 0, 0
end

local function resetSec()
	secT, secFrames = 0, 0
	secBlurN, secBlurLayers, secScpN, secGlassN, secMaxBlurN = 0, 0, 0, 0, 0
end

--------------------------------------------------------------------
-- Hotspot wraps: counts only
--------------------------------------------------------------------
local function wrapHotspots()
	if origBlur then return end
	origBlur, origGlass, origScp = LDUI.PaintBlur, LDUI.PaintGlass, LDUI.PaintScpBg

	LDUI.PaintBlur = function(pnl, layers)
		if enabled then
			fBlurN = fBlurN + 1
			fBlurLayers = fBlurLayers + (layers or 2)
		end
		return origBlur(pnl, layers)
	end

	LDUI.PaintGlass = function(pnl, w, h, radius)
		if enabled then fGlassN = fGlassN + 1 end
		return origGlass(pnl, w, h, radius)
	end

	LDUI.PaintScpBg = function(w, h, opts)
		if enabled then fScpN = fScpN + 1 end
		return origScp(w, h, opts)
	end
end

local function unwrapHotspots()
	if not origBlur then return end
	LDUI.PaintBlur, LDUI.PaintGlass, LDUI.PaintScpBg = origBlur, origGlass, origScp
	origBlur, origGlass, origScp = nil, nil, nil
end

--------------------------------------------------------------------
-- Tree helpers
--------------------------------------------------------------------
local function classOf(pnl)
	if not IsValid(pnl) then return "Panel" end
	-- Prefer Lua derma ClassName (ContextMenu/SpawnMenu) over C++ EditablePanel
	local luaCls = pnl.ClassName
	if isstring(luaCls) and luaCls ~= "" then return luaCls end
	if pnl.GetClassName then
		local ok, n = pcall(pnl.GetClassName, pnl)
		if ok and isstring(n) and n ~= "" then return n end
	end
	return "Panel"
end

local function nameOf(pnl)
	local n = pnl.GetName and pnl:GetName()
	return isstring(n) and n or ""
end

-- Think sur l'instance seulement (pas la methode classe / binding C vide)
local function hasCustomThink(pnl)
	if not IsValid(pnl) then return false end
	local t = pnl.GetTable and pnl:GetTable()
	if istable(t) then
		return isfunction(rawget(t, "Think"))
	end
	return isfunction(pnl.Think)
end

local function thinkSource(pnl)
	if not hasCustomThink(pnl) then return "" end
	local fn = pnl.Think
	local info = isfunction(fn) and debug.getinfo(fn, "S") or nil
	if not info then return "Think" end
	local src = info.short_src or "?"
	local line = info.linedefined or 0
	-- shorten addons/... paths
	src = string.gsub(src, "^addons/", "")
	src = string.gsub(src, "^lua/", "")
	return format("%s:%d", src, line)
end

local function enginePersistOf(pnl)
	if not IsValid(pnl) then return false end
	local cls = classOf(pnl)
	if ENGINE_PERSIST[cls] then return true end
	-- globals sandbox: ClassName parfois perdu / Create raw
	if g_ContextMenu == pnl or g_SpawnMenu == pnl then return true end
	return false
end

local function chainVisible(pnl)
	local p = pnl
	while IsValid(p) do
		if p.IsVisible and not p:IsVisible() then return false end
		p = p:GetParent()
	end
	return true
end

local function countDescendants(pnl, limit)
	limit = limit or 4000
	local n = 0
	local stack = { pnl }
	while #stack > 0 and n < limit do
		local cur = table.remove(stack)
		local kids = cur:GetChildren()
		for i = 1, #kids do
			n = n + 1
			stack[#stack + 1] = kids[i]
		end
	end
	return n
end

local function hasBlurPaint(pnl)
	if pnl._lduiFrame then return true end
	if not isfunction(pnl.Paint) then return false end
	-- heuristic: LDUI frames / career shells set these
	if pnl._title and pnl._opts then return true end
	if pnl._title and pnl._content then return true end
	return false
end

local function isPersistentDMenu(pnl)
	if classOf(pnl) ~= "DMenu" then return false end
	-- MenuBar / spawn chrome: SetDeleteSelf(false) volontaire
	if pnl.GetDeleteSelf and pnl:GetDeleteSelf() == false then return true end
	return false
end

local function dmenuPreview(pnl)
	if not IsValid(pnl) or not isfunction(pnl.GetChild) then return "" end
	local bits = {}
	local n = isfunction(pnl.ChildCount) and pnl:ChildCount() or 0
	for i = 1, min(3, n) do
		local child = pnl:GetChild(i)
		if IsValid(child) and isfunction(child.GetText) then
			local t = child:GetText()
			if isstring(t) and t ~= "" then
				bits[#bits + 1] = string.gsub(t, "^#", "")
			end
		end
	end
	return table.concat(bits, " | ")
end

local function kindOf(pnl)
	if pnl._lduiFrame or (pnl._title and pnl._opts) then return "LDUI.Frame" end
	if pnl._lduiToast then return "LDUI.Toast" end
	if pnl._lduiConfirm then return "LDUI.Confirm" end
	if enginePersistOf(pnl) then return "Engine.ok" end
	local cls = classOf(pnl)
	if cls == "DFrame" then return "DFrame" end
	if cls == "DMenu" then
		return isPersistentDMenu(pnl) and "DMenu.ok" or "DMenu"
	end
	if cls == "DMenuOption" then return "DMenu" end
	if cls == "NoticePanel" then return "Notice" end
	if cls == "DPropertySheet" then return "Derma" end
	if pnl.IsModal and pnl:IsModal() then return "Modal" end
	if pnl.IsMouseInputEnabled and pnl:IsMouseInputEnabled() then return "Popup" end
	return cls
end

local function labelOf(pnl)
	local title = pnl._title
	if isstring(title) and title ~= "" then return title end
	if pnl.lblTitle and isfunction(pnl.lblTitle.GetText) then
		local t = pnl.lblTitle:GetText()
		if isstring(t) and t ~= "" then return t end
	end
	if isfunction(pnl.GetTitle) then
		local t = pnl:GetTitle()
		if isstring(t) and t ~= "" then return t end
	end
	if enginePersistOf(pnl) then
		if g_ContextMenu == pnl then return "ContextMenu (C)" end
		if g_SpawnMenu == pnl then return "SpawnMenu (Q)" end
		return classOf(pnl) .. " (engine)"
	end
	if classOf(pnl) == "DMenu" then
		local prev = dmenuPreview(pnl)
		if prev ~= "" then return prev end
		return isPersistentDMenu(pnl) and "MenuBar/Derma persist" or "DMenu"
	end
	local n = nameOf(pnl)
	if n ~= "" then return n end
	return classOf(pnl)
end

local function interestingRoot(pnl)
	if not IsValid(pnl) then return false end
	if pnl._lduiPerfSkip then return false end

	local cls = classOf(pnl)
	local nam = nameOf(pnl)
	if IGNORE_CLASS[cls] and not pnl._lduiFrame then return false end
	if IGNORE_NAME[nam] then return false end

	-- always track tagged / menu-like / engine chrome
	if pnl._lduiFrame or pnl._lduiToast or pnl._lduiConfirm then return true end
	if pnl._title and (pnl._opts or pnl._content) then return true end
	if enginePersistOf(pnl) then return true end
	if cls == "DFrame" or cls == "DMenu" or cls == "NoticePanel" then return true end

	local w, h = pnl:GetWide(), pnl:GetTall()
	if w < 80 or h < 40 then return false end

	local mouse = pnl.IsMouseInputEnabled and pnl:IsMouseInputEnabled()
	local key = pnl.IsKeyboardInputEnabled and pnl:IsKeyboardInputEnabled()
	if mouse or key then return true end

	-- large visible overlay without input (toasts, HUD panels parented to world)
	if chainVisible(pnl) and w >= 160 and h >= 40 and isfunction(pnl.Paint) then
		return true
	end

	return false
end

local function suspectReasons(info)
	local r = {}
	-- DMenu / ContextMenu / SpawnMenu persistants = normal
	if info.kind == "DMenu.ok" or info.kind == "Engine.ok" then
		return r
	end
	if info.kind == "LDUI.Frame" and not info.visible then
		r[#r + 1] = "frame LDUI invisible mais encore Valid (leak?)"
	end
	if info.visible and info.alpha <= 0 then
		r[#r + 1] = "visible + alpha 0 (toujours dans l'arbre)"
	end
	-- DMenu one-shot (DeleteSelf) cache = vrai zombie Derma
	if info.kind == "DMenu" and not info.visible then
		r[#r + 1] = format("DMenu zombie (DeleteSelf) kids=%d", info.children)
	elseif not info.visible and info.children >= 20 and info.kind ~= "DMenu" and info.kind ~= "DMenu.ok" then
		r[#r + 1] = format("cache avec %d enfants", info.children)
	end
	if not info.visible and info.hasThink then
		local src = info.thinkSrc
		if isstring(src) and src ~= "" then
			r[#r + 1] = "Think custom cache @ " .. src
		else
			r[#r + 1] = "Think custom alors que cache"
		end
	end
	if info.kind == "DFrame" and info.visible then
		r[#r + 1] = "DFrame stock visible (hors kit LDUI.Frame)"
	end
	if info.offscreen and info.visible then
		r[#r + 1] = "hors ecran mais visible"
	end
	return r
end

local function classHistogram(world, limit)
	limit = limit or 12
	local counts = {}
	local stack = { world }
	local guard = 0
	while #stack > 0 and guard < 20000 do
		guard = guard + 1
		local cur = table.remove(stack)
		local cls = classOf(cur)
		counts[cls] = (counts[cls] or 0) + 1
		local kids = cur:GetChildren()
		for i = 1, #kids do
			stack[#stack + 1] = kids[i]
		end
	end
	local list = {}
	for cls, n in pairs(counts) do
		list[#list + 1] = { k = cls, n = n }
	end
	table.sort(list, function(a, b) return a.n > b.n end)
	local out = {}
	for i = 1, min(limit, #list) do
		out[i] = list[i]
	end
	return out
end

local function scanInventory()
	local world = vgui.GetWorldPanel and vgui.GetWorldPanel()
	if not IsValid(world) then
		return {}, {}, { total = 0, roots = 0, ldui = 0, visibleMenus = 0, hiddenAlive = 0 }
	end

	local roots = {}
	local suspects = {}
	local counts = {
		total = 1 + countDescendants(world),
		roots = 0,
		ldui = 0,
		visibleMenus = 0,
		hiddenAlive = 0,
		blurRoots = 0,
		popups = 0,
		notices = 0,
		toasts = 0,
		dmenuOk = 0,
		dmenuZombie = 0,
		topClasses = classHistogram(world, 10),
	}

	local seen = {}
	local function consider(pnl)
		if not IsValid(pnl) or seen[pnl] then return end
		if not interestingRoot(pnl) then return end
		seen[pnl] = true

		local x, y = pnl:GetPos()
		-- LocalToScreen more accurate for world children
		if pnl.LocalToScreen then
			x, y = pnl:LocalToScreen(0, 0)
		end
		local w, h = pnl:GetWide(), pnl:GetTall()
		local visible = chainVisible(pnl)
		local alpha = pnl.GetAlpha and pnl:GetAlpha() or 255
		local info = {
			kind = kindOf(pnl),
			label = labelOf(pnl),
			class = classOf(pnl),
			visible = visible,
			alpha = alpha,
			mouse = pnl.IsMouseInputEnabled and pnl:IsMouseInputEnabled() or false,
			key = pnl.IsKeyboardInputEnabled and pnl:IsKeyboardInputEnabled() or false,
			hasThink = hasCustomThink(pnl),
			thinkSrc = thinkSource(pnl),
			blurry = hasBlurPaint(pnl),
			children = countDescendants(pnl),
			w = w, h = h, x = x, y = y,
			offscreen = (x + w < 0 or y + h < 0 or x > ScrW() or y > ScrH()),
			closing = pnl._closing and true or false,
			opening = pnl._opening and true or false,
			persist = isPersistentDMenu(pnl) or enginePersistOf(pnl),
		}

		counts.roots = counts.roots + 1
		if info.kind == "LDUI.Frame" then counts.ldui = counts.ldui + 1 end
		if info.kind == "Notice" then counts.notices = counts.notices + 1 end
		if info.kind == "LDUI.Toast" then counts.toasts = counts.toasts + 1 end
		if info.kind == "DMenu.ok" then counts.dmenuOk = counts.dmenuOk + 1 end
		if info.kind == "Engine.ok" then counts.engineOk = (counts.engineOk or 0) + 1 end
		if info.kind == "DMenu" and not info.visible then counts.dmenuZombie = counts.dmenuZombie + 1 end
		if info.mouse or info.key then counts.popups = counts.popups + 1 end
		if info.blurry and info.visible then counts.blurRoots = counts.blurRoots + 1 end
		if info.visible and (info.mouse or info.kind == "LDUI.Frame" or info.kind == "DFrame") then
			counts.visibleMenus = counts.visibleMenus + 1
		end
		-- hiddenAlive = vrais suspects (pas MenuBar / ContextMenu / SpawnMenu persist)
		if not info.visible and info.kind ~= "DMenu.ok" and info.kind ~= "Engine.ok"
			and (info.kind == "LDUI.Frame" or info.kind == "DFrame" or info.kind == "DMenu" or info.children >= 10) then
			counts.hiddenAlive = counts.hiddenAlive + 1
		end

		local reasons = suspectReasons(info)
		info.reasons = reasons
		roots[#roots + 1] = info
		if #reasons > 0 then
			suspects[#suspects + 1] = info
		end
	end

	-- world direct children = typical menu roots
	for _, child in ipairs(world:GetChildren()) do
		consider(child)
	end

	-- also any tracked LDUI frames not under world somehow
	if LDUI._LiveFrames then
		for fr in pairs(LDUI._LiveFrames) do
			consider(fr)
		end
	end
	if LDUI._Toasts then
		for _, t in ipairs(LDUI._Toasts) do
			consider(t)
		end
	end

	table.sort(roots, function(a, b)
		-- suspects first, then visible menus, then by child count
		local as = #a.reasons > 0 and 1 or 0
		local bs = #b.reasons > 0 and 1 or 0
		if as ~= bs then return as > bs end
		if a.visible ~= b.visible then return a.visible end
		return a.children > b.children
	end)

	-- multi blur / multi menu warnings as synthetic suspects
	if counts.blurRoots > 1 then
		suspects[#suspects + 1] = {
			kind = "AUDIT",
			label = format("%d roots blur visibles", counts.blurRoots),
			reasons = { "charte = 1 PaintBlur racine" },
			visible = true,
			children = 0,
			alpha = 255,
		}
	end
	if counts.ldui > 1 then
		suspects[#suspects + 1] = {
			kind = "AUDIT",
			label = format("%d LDUI.Frame vivants", counts.ldui),
			reasons = { "plusieurs menus kit ouverts en meme temps" },
			visible = true,
			children = 0,
			alpha = 255,
		}
	end

	return roots, suspects, counts
end

local function buildSnap()
	local ft = RealFrameTime()
	snap.fps = ft > 0 and (1 / ft) or 0
	local frames = max(1, secFrames)
	snap.blurN = secBlurN / frames
	snap.blurLayers = secBlurLayers / max(1, secBlurN)
	snap.scpN = secScpN / frames
	snap.glassN = secGlassN / frames
	snap.maxBlurN = secMaxBlurN

	local roots, suspects, counts = scanInventory()
	snap.roots = roots
	snap.suspects = suspects
	snap.counts = counts
end

--------------------------------------------------------------------
-- Frame bookkeeping + overlay
--------------------------------------------------------------------
local function endFrame()
	if not enabled then return end

	secBlurN = secBlurN + fBlurN
	secBlurLayers = secBlurLayers + fBlurLayers
	secScpN = secScpN + fScpN
	secGlassN = secGlassN + fGlassN
	secFrames = secFrames + 1
	if fBlurN > secMaxBlurN then secMaxBlurN = fBlurN end

	secT = secT + RealFrameTime()
	if secT >= 0.5 then
		buildSnap()
		resetSec()
	end

	resetFrame()
end

local function drawRow(x, y, text, col)
	draw.SimpleText(text, "DermaDefault", x, y, col or COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	return y + 14
end

local function drawOverlay()
	if not enabled then return end

	local c = snap.counts
	local roots = snap.roots
	local suspects = snap.suspects
	local showN = min(12, #roots)

	local pad = 10
	local w = 460
	local x = ScrW() - w - 12
	local y0 = 12
	local lines = 9 + showN + min(6, #suspects) + 2
	local h = pad * 2 + lines * 14 + 18

	surface.SetDrawColor(COL_BG)
	surface.DrawRect(x, y0, w, h)
	surface.SetDrawColor(COL_LINE)
	surface.DrawOutlinedRect(x, y0, w, h, 1)

	local cx = x + pad
	local cy = y0 + pad

	cy = drawRow(cx, cy, format("LDUI AUDIT  %.0f fps", snap.fps), COL_TITLE)
	cy = drawRow(cx, cy, format(
		"panels=%d  roots=%d  menus=%d  hiddenAlive=%d",
		c.total or 0, c.roots or 0, c.visibleMenus or 0, c.hiddenAlive or 0
	), COL_TEXT)
	cy = drawRow(cx, cy, format(
		"LDUI.Frame=%d  popups=%d  notices=%d  toasts=%d",
		c.ldui or 0, c.popups or 0, c.notices or 0, c.toasts or 0
	), COL_TEXT)
	cy = drawRow(cx, cy, format(
		"DMenu persist(OK)=%d  zombie=%d",
		c.dmenuOk or 0, c.dmenuZombie or 0
	), ((c.dmenuZombie or 0) > 0) and COL_WARN or COL_MUTED)

	local blurCol = ((c.blurRoots or 0) > 1 or snap.maxBlurN > 1) and COL_WARN or COL_OK
	cy = drawRow(cx, cy, format(
		"blurRoots=%d  PaintBlur x%.1f/frame (max %d)  layers~%.1f",
		c.blurRoots or 0, snap.blurN, snap.maxBlurN, snap.blurLayers
	), blurCol)
	cy = drawRow(cx, cy, format(
		"PaintScpBg x%.1f/frame   glass x%.1f/frame",
		snap.scpN, snap.glassN
	), COL_MUTED)

	cy = cy + 4
	surface.SetDrawColor(COL_LINE)
	surface.DrawRect(cx, cy, w - pad * 2, 1)
	cy = cy + 6

	cy = drawRow(cx, cy, "MENUS / ROOTS VIVANTS", COL_MUTED)
	if showN == 0 then
		cy = drawRow(cx, cy, "  aucun menu interessant", COL_OK)
	else
		for i = 1, showN do
			local e = roots[i]
			local flag = e.visible and "ON " or "off"
			local col = (#e.reasons > 0) and COL_WARN or (e.visible and COL_TEXT or COL_DIM)
			local extra = e.blurry and " blur" or ""
			if e.closing then extra = extra .. " closing" end
			cy = drawRow(cx, cy, format(
				" %s %-11s %4d kids  a=%3d  %s%s",
				flag, e.kind, e.children, e.alpha, string.sub(e.label, 1, 28), extra
			), col)
		end
	end

	if #suspects > 0 then
		cy = cy + 4
		surface.SetDrawColor(COL_LINE)
		surface.DrawRect(cx, cy, w - pad * 2, 1)
		cy = cy + 6
		cy = drawRow(cx, cy, "SUSPECTS (charges sans utilite?)", COL_WARN)
		for i = 1, min(6, #suspects) do
			local e = suspects[i]
			local reason = e.reasons[1] or "?"
			cy = drawRow(cx, cy, format(" ! %s — %s", e.label, reason), COL_WARN)
		end
	end

	cy = cy + 4
	drawRow(cx, cy, "ldui_perf_dump  |  ldui_perf 0", COL_MUTED)
end

local function printSummary()
	local c = snap.counts
	MsgC(Color(196, 168, 140), "[LDUI AUDIT] ")
	MsgN(format(
		"panels=%d roots=%d menusVisible=%d hiddenAlive=%d lduiFrames=%d blurRoots=%d PaintBlur/frame=%.1f",
		c.total or 0, c.roots or 0, c.visibleMenus or 0, c.hiddenAlive or 0,
		c.ldui or 0, c.blurRoots or 0, snap.blurN or 0
	))
	MsgC(Color(160, 154, 142), "[LDUI AUDIT] ")
	MsgN(format(
		"dmenuPersist=%d dmenuZombie=%d enginePersist=%d  (persist = MenuBar/Q/C, OK)",
		c.dmenuOk or 0, c.dmenuZombie or 0, c.engineOk or 0
	))

	if c.topClasses and #c.topClasses > 0 then
		MsgC(Color(160, 154, 142), "[LDUI AUDIT] ")
		MsgN("--- top classes (ou vont les panels) ---")
		for i = 1, #c.topClasses do
			local e = c.topClasses[i]
			MsgN(format("  %5d  %s", e.n, e.k))
		end
	end

	MsgC(Color(160, 154, 142), "[LDUI AUDIT] ")
	MsgN("--- roots ---")
	if #snap.roots == 0 then
		MsgN("  (aucun)")
	else
		for i = 1, #snap.roots do
			local e = snap.roots[i]
			local tag = e.persist and "  [persist OK]" or ""
			local size = (e.w and e.h) and format(" %dx%d", e.w, e.h) or ""
			local think = (e.hasThink and e.thinkSrc ~= "") and ("  think@" .. e.thinkSrc) or ""
			MsgN(format(
				"  [%s] %-12s kids=%-4d a=%-3d mouse=%s  %s%s%s%s%s",
				e.visible and "ON " or "off",
				e.kind,
				e.children,
				e.alpha,
				e.mouse and "Y" or "n",
				e.label,
				size,
				e.blurry and "  [blur]" or "",
				e.closing and "  [closing]" or "",
				tag .. think
			))
			for j = 1, #e.reasons do
				MsgC(Color(194, 59, 59), "           ! ")
				MsgN(e.reasons[j])
			end
		end
	end

	if #snap.suspects > 0 then
		MsgC(Color(194, 59, 59), "[LDUI AUDIT] ")
		MsgN("--- suspects ---")
		for i = 1, #snap.suspects do
			local e = snap.suspects[i]
			MsgN(format("  %s | %s", e.label, table.concat(e.reasons, " ; ")))
		end
	else
		MsgC(Color(120, 170, 120), "[LDUI AUDIT] ")
		MsgN("aucun suspect LDUI (pas de menu kit cache/leak)")
	end
end

--------------------------------------------------------------------
-- Enable / disable
--------------------------------------------------------------------
local function setEnabled(on)
	on = not not on
	if on == enabled then return end
	enabled = on

	if enabled then
		wrapHotspots()
		resetFrame()
		resetSec()
		buildSnap()

		hook.Add("DrawOverlay", "LDUI.PerfOverlay", drawOverlay)
		hook.Add("PostRenderVGUI", "LDUI.PerfFrameEnd", endFrame)
		timer.Create("LDUI.PerfScan", 0.5, 0, function()
			if enabled then buildSnap() end
		end)

		MsgC(Color(120, 170, 120), "[LDUI AUDIT] ")
		MsgN("ON - inventaire menus vivants. ldui_perf_dump pour le detail.")
	else
		hook.Remove("DrawOverlay", "LDUI.PerfOverlay")
		hook.Remove("PostRenderVGUI", "LDUI.PerfFrameEnd")
		timer.Remove("LDUI.PerfScan")
		buildSnap()
		printSummary()
		unwrapHotspots()
		MsgC(Color(160, 154, 142), "[LDUI AUDIT] ")
		MsgN("OFF")
	end
end

function LDUI.PerfEnabled()
	return enabled
end

function LDUI.SetPerfEnabled(on)
	setEnabled(on)
end

concommand.Add("ldui_perf", function(_, _, args)
	if args[1] == "0" or args[1] == "off" then
		setEnabled(false)
	elseif args[1] == "1" or args[1] == "on" then
		setEnabled(true)
	else
		setEnabled(not enabled)
	end
end)

concommand.Add("ldui_perf_dump", function()
	buildSnap()
	printSummary()
end)

