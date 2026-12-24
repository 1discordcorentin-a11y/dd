-- oink.industries
-- lua source: addons/ld_netui/lua/ld_netui/client/cl_theme.lua
-- LDNet kit · theme (S, C, PaintDevice tablet) · .cursor/DESIGN_NET.md
LDNet = LDNet or {}

local floor = math.floor
local max = math.max
local min = math.min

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

LDNet.S = S

-- Chassis metrics @1080 (asymmetric: home button on the RIGHT)
LDNet.Device = {
	bezelT = 20,
	bezelB = 20,
	bezelL = 18,
	bezelR = 48,
	radius = 30,
	screenRadius = 18,
	homeOuter = 24,
	homeInner = 17,
	camera = 8,
	record = 5,
}

-- C: no Color() in Paint. stack device < screen < panel < card < inset
local C = {
	-- Chassis "Space Gray" produit (pas gris panel UI)
	deviceLip    = Color(92, 94, 98, 255),   -- levre metal usinee
	device      = Color(48, 49, 52, 255),   -- graphite mat
	deviceFace   = Color(40, 41, 44, 255),   -- face bezel
	deviceMid    = Color(40, 41, 44, 255),   -- alias face (corner covers)
	deviceHi     = Color(160, 162, 166, 255),-- specular levre
	deviceEdge   = Color(70, 72, 76, 255),
	deviceRim    = Color(78, 80, 84, 255),
	deviceShade  = Color(22, 23, 25, 255),   -- puits ecran / ombre chassis
	homeRing    = Color(72, 74, 78, 255),
	homeFace    = Color(32, 33, 36, 255),
	homeDot     = Color(58, 60, 64, 255),
	camLens     = Color(12, 12, 14, 255),
	camGlass    = Color(28, 32, 38, 255),
	recordOn    = Color(220, 42, 42, 255),
	recordDim   = Color(90, 22, 22, 255),
	shadow      = Color(0, 0, 0, 90),
	shadowSoft  = Color(0, 0, 0, 45),
	screen      = Color(8, 9, 11, 255),     -- dalle quasi noire
	panel       = Color(24, 28, 34, 255),   -- UI (separe du chassis)
	card        = Color(32, 38, 46, 255),
	inset       = Color(14, 16, 20, 255),
	scrim       = Color(6, 7, 9, 170),

	text        = Color(230, 232, 234),
	muted       = Color(148, 156, 166),
	dim         = Color(100, 108, 118),
	disabled    = Color(230, 232, 234, 80),

	teal        = Color(72, 148, 148),
	tealSoft    = Color(72, 148, 148, 28),
	tealFocus   = Color(72, 148, 148, 200),
	tealBright  = Color(96, 176, 176),

	border      = Color(70, 78, 90, 90),
	borderHover = Color(96, 108, 122, 120),
	hover       = Color(220, 230, 240, 6),
	thumb       = Color(120, 130, 142, 40),
	white10     = Color(220, 230, 240, 8),
	white18     = Color(220, 230, 240, 12),
	glass       = Color(210, 220, 230, 8),
	sep         = Color(55, 62, 72, 160),

	ok          = Color(63, 158, 110),
	warn        = Color(212, 160, 23),
	err         = Color(194, 59, 59),
	info        = Color(72, 148, 148),
	danger      = Color(194, 59, 59),
	dangerSoft  = Color(194, 59, 59, 24),
	dangerFocus = Color(194, 59, 59, 180),

	arosA       = Color(148, 120, 96),
	arosR       = Color(72, 148, 148),
	arosO       = Color(96, 140, 176),
	arosS       = Color(120, 132, 148),
}

LDNet.C = C

local MAT_UP = Material("vgui/gradient-u")
local MAT_DOWN = Material("vgui/gradient-d")
local MAT_LEFT = Material("vgui/gradient-l")
local MAT_RIGHT = Material("vgui/gradient-r")

LDNet.Mat = {
	gradUp = MAT_UP,
	gradDown = MAT_DOWN,
	gradLeft = MAT_LEFT,
	gradRight = MAT_RIGHT,
}

LDNet.Brand = {
	wordmark = "A.R.O.S.",
	org = "LOCKDOWN",
	baseline = "Administration · Recherche · Opérations · Sécurité",
}

-- Sons UI (addon ld_content/sound/ld_content/)
-- click  = interaction
-- popup  = validation / succes (alias: validate)
-- off    = apparition d'un nouvel element UI (alias: appear)
LDNet.Sfx = {
	click    = "ld_content/app_click.wav",
	popup    = "ld_content/app_popup.wav",
	validate = "ld_content/app_popup.wav",
	off      = "ld_content/app_off.wav",
	appear   = "ld_content/app_off.wav",
}

--[[
LDNet.PlaySfx — joue un son kit (chemin ou cle LDNet.Sfx).
@param keyOrPath string  click|popup|validate|off|appear ou chemin sound/
@param vol number? 0-1 (EmitSound ; nil = surface.PlaySound)
]]
function LDNet.PlaySfx(keyOrPath, vol)
	local path = (LDNet.Sfx and LDNet.Sfx[keyOrPath]) or keyOrPath
	if not path or path == "" then return end
	if vol ~= nil then
		local ply = LocalPlayer()
		if IsValid(ply) then
			ply:EmitSound(path, 40, 100, math.Clamp(vol, 0, 1), CHAN_STATIC)
			return
		end
	end
	surface.PlaySound(path)
end

-- Spacing tokens @1080 (theme charge en premier — toujours dispo pour Frame)
LDNet.Space = LDNet.Space or {
	screen   = 24,
	page     = 20,
	section  = 18,
	gap      = 12,
	tight    = 8,
	railW    = 216,
	statusH  = 44,
	titleH   = 52,
	rowH     = 44,
	listRow  = 52,
}

--[[
Espacement scale depuis Space ou valeur @1080.
@param key string|number
@return number
]]
function LDNet.Pad(key)
	if isnumber(key) then return S(key) end
	local v = LDNet.Space[key]
	return S(v or LDNet.Space.gap or 12)
end

function LDNet.EaseOutCubic(x)
	if math.ease and math.ease.OutCubic then return math.ease.OutCubic(x) end
	return 1 - (1 - x) ^ 3
end

function LDNet.EaseInCubic(x)
	if math.ease and math.ease.InCubic then return math.ease.InCubic(x) end
	return x * x * x
end

--[[
Retourne les bezels scales (T,B,L,R) et radius chassis/ecran.
opts numeriques seulement (ignore flags bool camera/home/sheen).
@return table
]]
function LDNet.GetDeviceMetrics(opts)
	opts = opts or {}
	local D = LDNet.Device
	local function num(v, fallback)
		if isnumber(v) then return S(v) end
		return S(fallback)
	end
	return {
		bezelT = num(opts.bezelT, D.bezelT),
		bezelB = num(opts.bezelB, D.bezelB),
		bezelL = num(opts.bezelL, D.bezelL),
		bezelR = num(opts.bezelR, D.bezelR),
		radius = num(opts.radius, D.radius),
		screenRadius = num(opts.screenRadius, D.screenRadius),
		homeOuter = num(opts.homeOuter, D.homeOuter),
		homeInner = num(opts.homeInner, D.homeInner),
		camera = num(opts.cameraSize, D.camera),
		record = num(opts.recordSize, D.record),
	}
end

local SCRATCH = Color(255, 255, 255, 255)
local MAT_CENTER_GRAD -- lazy gui/center_gradient

--[[
Reflet diagonale F : gui/center_gradient tourne, alpha 4.
Clip coins = stencil ecran (ref 2) dans PaintDeviceOverlay — pas de masque ellipse
(le nested stencil cassait le draw).
@param x,y,w,h number
@param tiltX number?  -1..1
@param tiltY number?  -1..1
]]
function LDNet.PaintGlassSheen(x, y, w, h, tiltX, tiltY)
	if w < S(40) or h < S(40) then return end
	if not MAT_CENTER_GRAD then
		MAT_CENTER_GRAD = Material("gui/center_gradient")
	end

	tiltX = math.Clamp(tiltX or 0, -1, 1)
	tiltY = math.Clamp(tiltY or 0, -1, 1)

	local cx = x + floor(w * 0.5) + floor(tiltX * w * 0.10)
	local cy = y + floor(h * 0.5) + floor(tiltY * h * 0.08)

	local diag = math.sqrt(w * w + h * h)
	-- Longueur : couvre toute la diagonale (+ marge hors cadre). Epaisseur reste fine.
	local bandW = floor(diag * 1.45)
	local bandH = max(S(28), floor(min(w, h) * 0.18))
	local ang = -38 + tiltX * 6

	surface.SetMaterial(MAT_CENTER_GRAD)
	surface.SetDrawColor(225, 232, 240, 2)
	surface.DrawTexturedRectRotated(cx, cy, bandW, bandH, ang)
end

--[[
Chassis Space Gray : levre metal + face graphite mat (look produit, pas panel UI).
]]
local function paintChassisBody(x, y, w, h, m)
	-- Outer machined lip (slightly lighter)
	draw.RoundedBox(m.radius, x, y, w, h, C.deviceLip)
	-- Specular line on top lip only (between corner radii)
	local lip = S(2)
	surface.SetDrawColor(C.deviceHi.r, C.deviceHi.g, C.deviceHi.b, 55)
	surface.DrawRect(x + m.radius, y + 1, max(0, w - m.radius * 2), 1)

	-- Matte graphite body
	draw.RoundedBox(max(1, m.radius - lip), x + lip, y + lip, w - lip * 2, h - lip * 2, C.device)

	-- Inner bezel face (slightly darker — surrounds glass)
	local face = S(1)
	draw.RoundedBox(
		max(1, m.radius - lip - face),
		x + lip + face,
		y + lip + face,
		w - (lip + face) * 2,
		h - (lip + face) * 2,
		C.deviceFace
	)
end

--[[
Texte bezel droit : chaine horizontale orientee -90 deg (le long du bord).
Matrix = coords ecran → pivoter via LocalToScreen si panel fourni.
@param text string
@param px, py number  pivot local panel
@param font string
@param col Color
@param panel Panel?
]]
local function drawRotatedLabel(text, px, py, font, col, panel)
	local sx, sy = px, py
	if IsValid(panel) then
		sx, sy = panel:LocalToScreen(px, py)
	end
	local mat = Matrix()
	mat:Translate(Vector(sx, sy, 0))
	mat:Rotate(Angle(0, 0, -90))
	DisableClipping(true)
	cam.PushModelMatrix(mat)
	draw.SimpleText(text, font, 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.PopModelMatrix()
	DisableClipping(false)
end

--[[
Hardware: camera + LED record + home (sans halo carre).
]]
local function paintDeviceHardware(x, y, w, h, m, ix, iy, iw, opts)
	local showCam = opts.camera ~= false
	local showHome = opts.home ~= false
	local showRecord = opts.record ~= false

	if showCam or showRecord then
		local cw = m.camera
		local cy = y + floor((m.bezelT - cw) * 0.5)
		local clusterW = cw + (showRecord and (m.record + S(10)) or 0)
		local cx0 = ix + floor(iw * 0.5) - floor(clusterW * 0.5)

		if showCam then
			draw.RoundedBox(floor(cw * 0.5), cx0, cy, cw, cw, C.camLens)
			local g = max(1, cw - S(4))
			draw.RoundedBox(floor(g * 0.5), cx0 + S(2), cy + S(2), g, g, C.camGlass)
		end

		if showRecord then
			local rw = m.record
			local rx = cx0 + cw + S(8)
			local ry = y + floor((m.bezelT - rw) * 0.5)
			local pulse = 0.5 + 0.5 * math.sin(CurTime() * 7)
			local on = pulse > 0.2
			local col = on and C.recordOn or C.recordDim
			local a = on and floor(200 + pulse * 55) or 100
			draw.RoundedBox(floor(rw * 0.5), rx, ry, rw, rw, C.camLens)
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = col.r, col.g, col.b, a
			local inner = max(2, rw - S(2))
			draw.RoundedBox(floor(inner * 0.5), rx + S(1), ry + S(1), inner, inner, SCRATCH)
		end
	end

	local hx = x + w - floor(m.bezelR * 0.5)

	if showHome then
		local hy = y + floor(h * 0.5)
		local ro = floor(m.homeOuter * 0.5)
		local ri = floor(m.homeInner * 0.5)
		draw.RoundedBox(ro, hx - ro, hy - ro, m.homeOuter, m.homeOuter, C.homeRing)
		draw.RoundedBox(ri, hx - ri, hy - ri, m.homeInner, m.homeInner, C.homeFace)
		local rd = S(3)
		draw.RoundedBox(rd, hx - rd, hy - rd, rd * 2, rd * 2, C.homeDot)
	end

	-- SCP FOUNDATION : bezel droit, -90 deg (uniquement en Overlay, avec panel)
	if opts.spineText ~= false and IsValid(opts._panel) then
		local col = Color(C.muted.r, C.muted.g, C.muted.b, 230)
		local py = y + floor(h * 0.28)
		drawRotatedLabel("SCP FOUNDATION", hx, py, "LDN.Small", col, opts._panel)
	end
end

--[[
PaintDevice — chassis Space Gray, home droite, LED, reflet.
opts.tiltX / opts.tiltY [-1,1] : ombre + sheen (tilt souris, desactivable).
@param x,y,w,h number
@param opts table?
@return ix, iy, iw, ih
]]
function LDNet.PaintDevice(x, y, w, h, opts)
	opts = opts or {}
	local m = LDNet.GetDeviceMetrics(opts)
	local tiltX = math.Clamp(opts.tiltX or 0, -1, 1)
	local tiltY = math.Clamp(opts.tiltY or 0, -1, 1)

	-- Soft contact shadow (leger, oppose au tilt)
	local shx = S(5) - floor(tiltX * S(5))
	local shy = S(8) - floor(tiltY * S(4))
	SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = 0, 0, 0, 75
	draw.RoundedBox(m.radius, x + shx, y + shy, w, h, SCRATCH)

	paintChassisBody(x, y, w, h, m)

	-- Rebord leger cote souris (discret)
	if math.abs(tiltX) > 0.08 then
		local edgeH = max(0, h - m.radius * 2)
		surface.SetDrawColor(C.deviceHi.r, C.deviceHi.g, C.deviceHi.b, floor(20 + math.abs(tiltX) * 28))
		local edge = tiltX > 0 and (x + w - S(3)) or (x + S(2))
		surface.DrawRect(edge, y + m.radius, S(2), edgeH)
	end

	local ix = x + m.bezelL
	local iy = y + m.bezelT
	local iw = w - m.bezelL - m.bezelR
	local ih = h - m.bezelT - m.bezelB

	draw.RoundedBox(m.screenRadius, ix, iy, iw, ih, C.screen)
	-- Sheen volontairement PAS ici : le contenu UI le recouvrirait.
	-- Peint dans PaintOver (voir Tablet / PaintDeviceSheenOver).

	paintDeviceHardware(x, y, w, h, m, ix, iy, iw, opts)

	return ix, iy, iw, ih
end

--[[
Ecrit un rounded-rect dans le stencil (rects + cercles coins — fiable vs DrawPoly concave).
]]
local MASK_COL = Color(255, 255, 255, 255)

local function stencilWriteRoundedRect(x, y, w, h, r, ref)
	r = max(1, min(r, floor(min(w, h) * 0.5)))
	render.SetStencilReferenceValue(ref)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	if w > r * 2 then
		surface.DrawRect(x + r, y, w - r * 2, h)
	end
	if h > r * 2 then
		surface.DrawRect(x, y + r, r, h - r * 2)
		surface.DrawRect(x + w - r, y + r, r, h - r * 2)
	end
	local d = r * 2
	draw.RoundedBox(r, x, y, d, d, MASK_COL)
	draw.RoundedBox(r, x + w - d, y, d, d, MASK_COL)
	draw.RoundedBox(r, x, y + h - d, d, d, MASK_COL)
	draw.RoundedBox(r, x + w - d, y + h - d, d, d, MASK_COL)
end

--[[
PaintDeviceSheenOver — reflet AU-DESSUS du contenu (sinon invisible).
Clip stencil sur l'ecran arrondi.
@param x,y,w,h number  bounds chassis
@param opts table?  tiltX/tiltY/sheen
]]
--[[
PaintOver tablette : sheen clippe a l'ecran arrondi + bezel sur les lunes.
Un seul stencil (pas de Clear entre sheen et bezel).
@param x,y,w,h number
@param opts table?
]]
function LDNet.PaintDeviceOverlay(x, y, w, h, opts)
	opts = opts or {}
	local m = LDNet.GetDeviceMetrics(opts)
	local ix = x + m.bezelL
	local iy = y + m.bezelT
	local iw = w - m.bezelL - m.bezelR
	local ih = h - m.bezelT - m.bezelB
	local tiltX = math.Clamp(opts.tiltX or 0, -1, 1)
	local tiltY = math.Clamp(opts.tiltY or 0, -1, 1)
	local showSheen = opts.sheen ~= false

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)

	render.OverrideColorWriteEnable(true, false)
	-- 1 = cadre chassis, 2 = dalle ecran (coins arrondis)
	stencilWriteRoundedRect(x, y, w, h, m.radius, 1)
	stencilWriteRoundedRect(ix, iy, iw, ih, m.screenRadius, 2)
	render.OverrideColorWriteEnable(false, false)

	-- Sheen : DrawTexturedRectRotated ignore souvent le stencil → draw hors test,
	-- puis le bezel (stencil==1) recouvre les coins / hors dalle.
	if showSheen then
		render.SetStencilEnable(false)
		LDNet.PaintGlassSheen(ix, iy, iw, ih, tiltX, tiltY)
		render.SetStencilEnable(true)
	end

	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilReferenceValue(1)
	paintChassisBody(x, y, w, h, m)
	paintDeviceHardware(x, y, w, h, m, ix, iy, iw, opts)

	render.SetStencilEnable(false)
end

-- Compat : delegue a Overlay (sheen seul n'a plus de sens separe)
function LDNet.PaintDeviceSheenOver(x, y, w, h, opts)
	LDNet.PaintDeviceOverlay(x, y, w, h, opts)
end

function LDNet.PaintDeviceBezelOver(x, y, w, h, opts)
	-- No-op si Overlay deja appele ; garde l'API pour anciens call sites.
	if opts and opts._overlayDone then return end
	opts = opts or {}
	opts.sheen = false
	LDNet.PaintDeviceOverlay(x, y, w, h, opts)
end

function LDNet.PaintScreen(x, y, w, h, radius)
	draw.RoundedBox(radius or S(14), x, y, w, h, C.screen)
end

function LDNet.PaintPanel(x, y, w, h, radius)
	local r = radius or S(12)
	draw.RoundedBox(r, x, y, w, h, C.panel)
	-- Inner lift only (avoids square white corners from DrawOutlinedRect)
	if w > S(8) and h > S(8) then
		draw.RoundedBox(max(1, r - 1), x + 1, y + 1, w - 2, h - 2, C.panel)
		surface.SetDrawColor(C.sep)
		surface.DrawRect(x + r, y, max(0, w - r * 2), 1)
	end
end

function LDNet.PaintCard(x, y, w, h, radius)
	local r = radius or S(14)
	draw.RoundedBox(r, x, y, w, h, C.card)
end

function LDNet.PaintInset(x, y, w, h, radius)
	local r = radius or S(10)
	draw.RoundedBox(r, x, y, w, h, C.inset)
end

function LDNet.Truncate(text, font, maxW)
	surface.SetFont(font)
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

function LDNet.Upper(text)
	if not text or text == "" then return "" end
	text = string.upper(text)
	for lower, upper in pairs(UPPER_MAP) do
		text = string.gsub(text, lower, upper)
	end
	return text
end

function LDNet.ClearanceLabel(level)
	level = tonumber(level) or 0
	if level >= 6 then return "Omni" end
	return "L" .. tostring(math.Clamp(floor(level), 0, 5))
end

