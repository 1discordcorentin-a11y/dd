-- oink.industries
-- lua source: addons/ld_ui/lua/ld_ui/client/cl_theme.lua
-- LDUI kit · theme (S,C,Mat,PaintBlur/Glass/Bevel/ScpBg) · .cursor/DESIGN.md
LDUI = LDUI or {}

local floor = math.floor
local sin = math.sin
local cos = math.cos
local max = math.max

-- S() cached against ScrH
local _scale, _lastH = 1, 0
local function S(v)
	local h = ScrH()
	if h ~= _lastH then
		_lastH = h
		_scale = h / 1080
	end
	return floor(v * _scale)
end

LDUI.S = S

-- C: no Color() in Paint. stack surface < card < inset < void
local C = {
	bg          = Color(10, 10, 10, 255),
	scrim       = Color(12, 12, 12, 140),
	surface     = Color(16, 16, 16, 205),
	raised      = Color(30, 30, 30, 220),
	card        = Color(26, 26, 26, 210),
	inset       = Color(20, 20, 20, 235),
	void        = Color(14, 14, 14, 230),
	text        = Color(236, 234, 230),
	muted       = Color(172, 168, 162),
	dim         = Color(128, 124, 118),
	red         = Color(194, 59, 59),
	redSoft     = Color(194, 59, 59, 22),
	redFocus    = Color(194, 59, 59, 180),
	gold        = Color(196, 168, 140),
	goldSoft    = Color(196, 168, 140, 36),
	goldFocus   = Color(196, 168, 140, 180),
	border      = Color(255, 248, 240, 14),
	borderHover = Color(255, 248, 240, 28),
	hover       = Color(255, 248, 240, 6),
	ok          = Color(63, 158, 110),
	warn        = Color(212, 160, 23),
	err         = Color(194, 59, 59),
	info        = Color(59, 111, 160),
	thumb       = Color(255, 248, 240, 18),
	white10     = Color(255, 245, 235, 8),
	white18     = Color(255, 245, 235, 14),
	disabled    = Color(236, 234, 230, 80),
}

C.dept = {
	admin       = Color(194, 59, 59),
	logistique  = Color(212, 160, 23),
	secu        = Color(59, 111, 160),
	recherche   = Color(63, 168, 160),
}

C.scp = Color(110, 22, 28)
C.scpBright = Color(160, 36, 42)
C.scpSoft = Color(110, 22, 28, 42)
C.scpBg = Color(12, 5, 7, 250)
C.scpDeep = Color(6, 2, 3, 235)
C.scpMist = Color(95, 20, 26, 36)
C.scpMist2 = Color(70, 12, 16, 28)
C.scpHaze = Color(130, 28, 34, 22)
C.scpGlitch = Color(170, 40, 48, 55)
C.classD = Color(210, 110, 36)
C.classDBg = Color(28, 16, 8, 245)
C.classDSoft = Color(210, 110, 36, 40)
C.fim = Color(176, 176, 184)
C.fimBg = Color(22, 22, 26, 245)
C.fimSoft = Color(176, 176, 184, 36)
C.fimBright = Color(210, 210, 218)
C.ic = Color(196, 168, 140)
C.icBg = Color(24, 20, 16, 245)
C.icSoft = Color(196, 168, 140, 36)
C.o5 = Color(10, 10, 10)
C.o5Raised = Color(18, 18, 18, 245)
C.o5Border = Color(255, 255, 255, 10)
C.o5Accent = Color(160, 160, 160)
C.staff = Color(8, 8, 8)
C.staffRaised = Color(16, 16, 16, 245)
C.staffBorder = Color(255, 255, 255, 12)
C.staffAccent = Color(200, 200, 200)
C.staffSoft = Color(200, 200, 200, 36)

LDUI.C = C

local MAT_BLUR = Material("pp/blurscreen")
local MAT_UP = Material("vgui/gradient-u")
local MAT_DOWN = Material("vgui/gradient-d")
local MAT_LEFT = Material("vgui/gradient-l")
local MAT_RIGHT = Material("vgui/gradient-r")

LDUI.Mat = {
	blur = MAT_BLUR,
	gradUp = MAT_UP,
	gradDown = MAT_DOWN,
	gradLeft = MAT_LEFT,
	gradRight = MAT_RIGHT,
}

function LDUI.EaseOutCubic(x)
	if math.ease and math.ease.OutCubic then return math.ease.OutCubic(x) end
	return 1 - (1 - x) ^ 3
end

function LDUI.EaseInCubic(x)
	if math.ease and math.ease.InCubic then return math.ease.InCubic(x) end
	return x * x * x
end

-- root only: PaintBlur then PaintGlass. layers default 1 (charte: 1x racine)
function LDUI.PaintBlur(pnl, layers)
	local x, y = pnl:LocalToScreen(0, 0)
	local sw, sh = ScrW(), ScrH()
	surface.SetMaterial(MAT_BLUR)
	surface.SetDrawColor(255, 255, 255, 255)

	for i = 1, (layers or 1) do
		MAT_BLUR:SetFloat("$blur", i * 1.15)
		MAT_BLUR:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, sw, sh)
	end

	surface.SetDrawColor(C.scrim)
	surface.DrawRect(0, 0, pnl:GetWide(), pnl:GetTall())
end

function LDUI.PaintGlass(_, w, h, radius)
	draw.RoundedBox(radius or S(8), 0, 0, w, h, C.surface)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(0, 0, w, h, 1)
	surface.SetMaterial(MAT_DOWN)
	surface.SetDrawColor(C.white10)
	surface.DrawTexturedRect(1, 1, w - 2, S(22))
end

-- Opposite bevels: top-left + bottom-right (design default silhouette)
-- Reused poly — no alloc in Paint. Returns clamped cut.
local BEVEL_POLY = {
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
}

local function clampBevelCut(w, h, cut)
	local maxCut = floor(math.min(w, h) * 0.45)
	if maxCut < 1 then return 0 end
	return math.max(1, math.min(floor(cut or S(8)), maxCut))
end

local function setBevelPoly(x, y, w, h, cut)
	cut = clampBevelCut(w, h, cut)
	if cut < 1 then return 0 end
	BEVEL_POLY[1].x, BEVEL_POLY[1].y = x + cut, y
	BEVEL_POLY[2].x, BEVEL_POLY[2].y = x + w, y
	BEVEL_POLY[3].x, BEVEL_POLY[3].y = x + w, y + h - cut
	BEVEL_POLY[4].x, BEVEL_POLY[4].y = x + w - cut, y + h
	BEVEL_POLY[5].x, BEVEL_POLY[5].y = x, y + h
	BEVEL_POLY[6].x, BEVEL_POLY[6].y = x, y + cut
	return cut
end

-- LDUI.PaintBevel(x, y, w, h, cut, fillCol, borderCol?)
-- fillCol / borderCol optional Color tokens; border omitted = fill only
function LDUI.PaintBevel(x, y, w, h, cut, fillCol, borderCol)
	cut = setBevelPoly(x, y, w, h, cut)
	if cut < 1 then
		if fillCol then
			surface.SetDrawColor(fillCol.r, fillCol.g, fillCol.b, fillCol.a or 255)
			surface.DrawRect(x, y, w, h)
		end
		return 0
	end

	if fillCol then
		surface.SetDrawColor(fillCol.r, fillCol.g, fillCol.b, fillCol.a or 255)
		draw.NoTexture()
		surface.DrawPoly(BEVEL_POLY)
	end

	if borderCol then
		surface.SetDrawColor(borderCol.r, borderCol.g, borderCol.b, borderCol.a or 255)
		for i = 1, 6 do
			local a = BEVEL_POLY[i]
			local b = BEVEL_POLY[i % 6 + 1]
			surface.DrawLine(a.x, a.y, b.x, b.y)
		end
	end

	return cut
end

-- Blur + scrim clipped to HG+BD bevel (no square corners behind cuts)
function LDUI.PaintBlurBevel(pnl, layers, cut)
	local w, h = pnl:GetWide(), pnl:GetTall()
	cut = setBevelPoly(0, 0, w, h, cut)
	if cut < 1 then
		LDUI.PaintBlur(pnl, layers)
		return 0
	end

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilPassOperation(STENCIL_REPLACE)

	-- mask only — no color write (avoids gray flash under glass)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(BEVEL_POLY)
	render.OverrideColorWriteEnable(false, false)

	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)

	LDUI.PaintBlur(pnl, layers)

	render.SetStencilEnable(false)
	return cut
end

LDUI.ClampBevelCut = clampBevelCut

local SCP_OPTS = {} -- reused empty opts

-- PaintScpBg(w,h,{radius,intensity,glitch,chrome}) — draw calls allégés
function LDUI.PaintScpBg(w, h, opts)
	opts = opts or SCP_OPTS
	local intensity = opts.intensity or 1
	local radius = opts.radius or 0
	local t = CurTime()

	if radius > 0 then
		draw.RoundedBox(radius, 0, 0, w, h, C.scpBg)
	else
		surface.SetDrawColor(C.scpBg)
		surface.DrawRect(0, 0, w, h)
	end

	local wR = floor(w * 0.3)
	surface.SetMaterial(MAT_RIGHT)
	surface.SetDrawColor(C.scpDeep.r, C.scpDeep.g, C.scpDeep.b, floor(C.scpDeep.a * intensity))
	surface.DrawTexturedRect(w - wR, 0, wR, h)

	local mistH = max(S(36), floor(h * 0.4))
	local span = max(1, h - mistH)
	local drift1 = floor((sin(t * 0.35) * 0.5 + 0.5) * span)
	local drift2 = floor((sin(t * 0.22 + 2.1) * 0.5 + 0.5) * span)

	surface.SetMaterial(MAT_DOWN)
	surface.SetDrawColor(C.scpMist.r, C.scpMist.g, C.scpMist.b, floor((26 + sin(t * 0.8) * 8) * intensity))
	surface.DrawTexturedRect(0, drift1 - S(6), w, mistH)

	surface.SetMaterial(MAT_UP)
	surface.SetDrawColor(C.scpMist2.r, C.scpMist2.g, C.scpMist2.b, floor((20 + cos(t * 0.6) * 6) * intensity))
	surface.DrawTexturedRect(0, drift2, w, mistH)

	surface.SetMaterial(MAT_LEFT)
	surface.SetDrawColor(C.scpHaze.r, C.scpHaze.g, C.scpHaze.b, floor(16 * intensity))
	surface.DrawTexturedRect(0, 0, floor(w * 0.3), h)

	if opts.glitch ~= false then
		local beat = floor(t * 6)
		local seed = beat * 17
		local hPad = max(1, h - S(16))
		for i = 1, 2 do
			local n = (seed + i * 41) % 100
			if n > 74 then
				local yy = S(8) + ((seed + i * 53) % hPad)
				local ox = floor((((seed + i * 13) % 17) - 8) * intensity)
				surface.SetDrawColor(C.scpGlitch.r, C.scpGlitch.g, C.scpGlitch.b, floor((n > 88 and 48 or 30) * intensity))
				surface.DrawRect(ox, yy, w, n > 88 and S(3) or 1)
			end
		end
	end

	surface.SetDrawColor(C.scp.r, C.scp.g, C.scp.b, floor((8 + (0.5 + 0.5 * sin(t * 0.9)) * 10) * intensity))
	surface.DrawRect(0, 0, w, h)

	if opts.chrome ~= false then
		surface.SetDrawColor(C.scp.r, C.scp.g, C.scp.b, 200)
		surface.DrawRect(0, 0, S(3), h)
		surface.SetDrawColor(C.scpBright.r, C.scpBright.g, C.scpBright.b, 120)
		surface.DrawRect(0, 0, w, 1)
		surface.SetDrawColor(C.scpBright.r, C.scpBright.g, C.scpBright.b, 30)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
end

-- Truncate in the currently selected font (string, number -> string).
local function truncateText(text, maxW)
	if surface.GetTextSize(text) <= maxW then return text end

	local ell = "…"
	local lo, hi = 1, #text
	local best = ell
	while lo <= hi do
		local mid = floor((lo + hi) * 0.5)
		local candidate = string.sub(text, 1, mid) .. ell
		if surface.GetTextSize(candidate) <= maxW then
			best = candidate
			lo = mid + 1
		else
			hi = mid - 1
		end
	end
	return best
end

local truncatedLabels = {}
local truncatedCount = 0
local truncationRevision

-- Cache repeated labels for LDUI-managed fonts, with a bounded lifetime/size.
-- @param text string @param font string @param maxW number @return string
function LDUI.Truncate(text, font, maxW)
	surface.SetFont(font)
	if not (LDUI.ManagedFonts and LDUI.ManagedFonts[font]) or not isstring(text)
		or #text > 512 or not isnumber(maxW) or maxW ~= maxW then
		return truncateText(text, maxW)
	end

	if truncationRevision ~= LDUI.FontRevision then
		truncatedLabels, truncatedCount = {}, 0
		truncationRevision = LDUI.FontRevision
	end
	local byFont = truncatedLabels[font]
	local byWidth = byFont and byFont[maxW]
	local cached = byWidth and byWidth[text]
	if cached ~= nil then return cached end

	local result = truncateText(text, maxW)
	if truncatedCount >= 512 then
		truncatedLabels, truncatedCount = {}, 0
		byFont, byWidth = nil, nil
	end
	if not byFont then
		byFont = {}
		truncatedLabels[font] = byFont
	end
	if not byWidth then
		byWidth = {}
		byFont[maxW] = byWidth
	end
	byWidth[text] = result
	truncatedCount = truncatedCount + 1
	return result
end

-- string.upper is ASCII-only; map common FR/accents for UI labels (CLEARANCE // …)
local UPPER_MAP = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["á"] = "Á", ["ã"] = "Ã",
	["ç"] = "Ç",
	["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["í"] = "Í",
	["ñ"] = "Ñ",
	["ô"] = "Ô", ["ö"] = "Ö", ["ó"] = "Ó", ["õ"] = "Õ",
	["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ú"] = "Ú",
	["ÿ"] = "Ÿ",
}

function LDUI.Upper(text)
	if not text or text == "" then return "" end
	text = string.upper(text)
	for lower, upper in pairs(UPPER_MAP) do
		text = string.gsub(text, lower, upper)
	end
	return text
end

