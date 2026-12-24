-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_board_tv.lua
-- LD Intranet · chassis TV en volume + perf (plusieurs ecrans a proximite)
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

LD_Intranet.BoardTV = {
	SW = 860,
	SH = 500,
	BEZEL = 18,
	SCALE = 0.1,
	DEPTH = 3,
	-- Cull / LOD (unites Source)
	DRAW_DIST_SQR = 6000 * 6000,
	MINIMAL_DIST_SQR = 1100 * 1100,
	POLL_DIST_SQR = 1100 * 1100,
	FAR_DIST_SQR = 650 * 650,
	MAX_FULL_PER_FRAME = 3,
	MAX_ANY_PER_FRAME = 8,
	RENDER_HALF = Vector(16, 60, 45),
	COL = {
		chassis = Color(18, 20, 24, 255),
		bezel = Color(38, 42, 48, 255),
		screen = Color(14, 16, 20, 255),
		inset = Color(10, 12, 15, 255),
		text = Color(230, 233, 238, 255),
		muted = Color(140, 148, 160, 255),
		dim = Color(90, 98, 110, 255),
		teal = Color(72, 148, 148, 255),
		edge = Color(255, 255, 255, 22),
		led = Color(72, 200, 140, 255),
		danger = Color(194, 59, 59, 255),
		warn = Color(212, 160, 23, 255),
		ok = Color(63, 158, 110, 255),
	},
}

local _frame = -1
local _fullN = 0
local _anyN = 0

local function resetFrameBudget()
	local fn = FrameNumber()
	if _frame == fn then return end
	_frame = fn
	_fullN = 0
	_anyN = 0
end

--[[
Fonts partagees ecrans A.R.O.S.
]]
function LD_Intranet.BoardTVEnsureFonts()
	-- Versionnee : un lua_refresh peut laisser le flag sans les nouvelles fonts
	if LD_Intranet._boardTVFonts == 3 then return end
	LD_Intranet._boardTVFonts = 3
	surface.CreateFont("LDBoard.Title", {
		font = "Roboto", size = 36, weight = 700, extended = true, antialias = true,
	})
	surface.CreateFont("LDBoard.Body", {
		font = "Roboto", size = 20, weight = 500, extended = true, antialias = true,
	})
	surface.CreateFont("LDBoard.Cap", {
		font = "Roboto", size = 16, weight = 600, extended = true, antialias = true,
	})
	surface.CreateFont("LDBoard.Mono", {
		font = "Consolas", size = 22, weight = 600, extended = true, antialias = true,
	})
end

--[[
Agrandit les render bounds client (evite cull frustum).
@param ent Entity
]]
function LD_Intranet.BoardTVEnsureBounds(ent)
	if not IsValid(ent) or ent._ldBoardTVBounds then return end
	local h = LD_Intranet.BoardTV.RENDER_HALF
	ent:SetRenderBounds(Vector(-h.x, -h.y, -h.z), Vector(h.x, h.y, h.z))
	ent._ldBoardTVBounds = true
end

--[[
@param ent Entity
@return Vector, Angle
]]
local function boardCam(ent)
	local pos = ent:LocalToWorld(Vector(0, 0, 0))
	local ang = ent:LocalToWorldAngles(Angle(0, 90, 90))
	return pos, ang
end

--[[
Cull distance du chassis et du contenu.
@param ent Entity
@param ply Player
@return boolean ok, number distSqr, Vector pos, Angle ang
]]
local function visibility(ent, ply)
	local tv = LD_Intranet.BoardTV
	local pos, ang = boardCam(ent)
	local distSqr = ply:GetPos():DistToSqr(ent:GetPos())
	if distSqr > tv.DRAW_DIST_SQR then return false, distSqr, pos, ang end
	return true, distSqr, pos, ang
end

--[[
Boitier ferme derriere la dalle, conserve pour tous les LOD.
@param pos Vector
@param ang Angle
@param sw number largeur de dalle en pixels
@param sh number hauteur de dalle en pixels
@param tv table configuration TV
@return nil
]]
local function drawChassis(pos, ang, sw, sh, tv)
	local halfW = (sw * 0.5 + tv.BEZEL) * tv.SCALE
	local halfH = (sh * 0.5 + tv.BEZEL) * tv.SCALE
	render.SetColorMaterial()
	render.DrawBox(pos, ang, Vector(-halfW, -halfH, -tv.DEPTH), Vector(halfW, halfH, -0.05), tv.COL.chassis)
end

--[[
Stub LOD lointain : memes dimensions et cadre, sans contenu lourd.
@param pos Vector
@param ang Angle
@param tv table configuration TV
@param sw number largeur de dalle en pixels
@param sh number hauteur de dalle en pixels
@param title string
@param accent Color
@param col table palette
@return nil
]]
local function drawFarStub(pos, ang, tv, sw, sh, title, accent, col)
	local ox, oy = -sw * 0.5, -sh * 0.5
	local bezel = tv.BEZEL
	cam.Start3D2D(pos, ang, tv.SCALE)
	surface.SetDrawColor(col.chassis)
	surface.DrawRect(ox - bezel, oy - bezel, sw + bezel * 2, sh + bezel * 2)
	surface.SetDrawColor(col.bezel)
	surface.DrawRect(ox - bezel + 3, oy - bezel + 3, sw + bezel * 2 - 6, sh + bezel * 2 - 6)
	surface.SetDrawColor(col.screen)
	surface.DrawRect(ox, oy, sw, sh)
	surface.SetDrawColor(accent.r, accent.g, accent.b, 220)
	surface.DrawRect(ox, oy, sw, 4)
	draw.SimpleText("A.R.O.S.", "LDBoard.Title", ox + 16, oy + 16, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if title and title ~= "" then
		draw.SimpleText(title, "LDBoard.Cap", ox + 16, oy + 52, col.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	cam.End3D2D()
end

--[[
Demarre un rendu 3D2D TV. Retourne nil si skip / LOD far (deja peint).
@param ent Entity
@param opts table|nil  { sw, sh, accent, title, led }
@return number|nil ox, oy, sw, sh
]]
function LD_Intranet.BoardTVStart(ent, opts)
	opts = opts or {}
	local ply = LocalPlayer()
	if not IsValid(ent) or not IsValid(ply) then return end

	resetFrameBudget()
	local tv = LD_Intranet.BoardTV

	local okVis, distSqr, pos, ang = visibility(ent, ply)
	if not okVis then return end

	local sw = tonumber(opts.sw) or tv.SW
	local sh = tonumber(opts.sh) or tv.SH
	LD_Intranet.BoardTVEnsureBounds(ent)
	drawChassis(pos, ang, sw, sh, tv)
	-- Tres loin : boitier seul, sans texte, fonts ni passe 3D2D.
	if distSqr > tv.MINIMAL_DIST_SQR then return end
	-- Le dos et les ecrans hors budget gardent leur boitier, sans contenu.
	if (ply:EyePos() - pos):Dot(ang:Up()) < -0.05 then return end
	if _anyN >= tv.MAX_ANY_PER_FRAME then return end
	_anyN = _anyN + 1
	LD_Intranet.BoardTVEnsureFonts()

	local accent = opts.accent or tv.COL.teal
	local title = tostring(opts.title or "")
	local col = tv.COL

	-- LOD lointain ou budget full depasse : stub leger
	local wantFull = distSqr <= tv.FAR_DIST_SQR and _fullN < tv.MAX_FULL_PER_FRAME
	if not wantFull then
		drawFarStub(pos, ang, tv, sw, sh, title, accent, col)
		return
	end
	_fullN = _fullN + 1

	local bezel = tv.BEZEL
	local ox, oy = -sw * 0.5, -sh * 0.5

	cam.Start3D2D(pos, ang, tv.SCALE)

	-- Rects plats (RoundedBox couteux x N ecrans)
	local tw, th = sw + bezel * 2, sh + bezel * 2
	surface.SetDrawColor(col.chassis)
	surface.DrawRect(ox - bezel, oy - bezel, tw, th)
	surface.SetDrawColor(col.bezel)
	surface.DrawRect(ox - bezel + 3, oy - bezel + 3, tw - 6, th - 6)
	surface.SetDrawColor(col.screen)
	surface.DrawRect(ox, oy, sw, sh)

	local ledCol = opts.led or col.led
	surface.SetDrawColor(ledCol)
	surface.DrawRect(ox + 16, oy + 14, 8, 8)
	draw.SimpleText("A.R.O.S.", "LDBoard.Cap", ox + 32, oy + 12, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if title ~= "" then
		draw.SimpleText(title, "LDBoard.Cap", ox + sw - 16, oy + 12, col.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end
	surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
	surface.DrawRect(ox + 16, oy + 36, sw - 32, 2)

	return ox, oy, sw, sh
end

--[[
Ferme le cam.Start3D2D ouvert par BoardTVStart (full only).
]]
function LD_Intranet.BoardTVEnd()
	cam.End3D2D()
end

--[[
Poll reseau uniquement si un ecran de cette classe est a portee.
@param id string timer id unique
@param className string
@param interval number secondes
@param sendFn function
@param checkInterval number|nil intervalle de detection de proximite
]]
function LD_Intranet.BoardTVRegisterPoll(id, className, interval, sendFn, checkInterval)
	if not isfunction(sendFn) or not className or className == "" then return end
	interval = math.max(6, tonumber(interval) or 8)
	checkInterval = math.Clamp(tonumber(checkInterval) or interval, 2, interval)
	local nextPoll = 0
	local timerId = "LD_Intranet.BoardPoll." .. tostring(id)
	timer.Remove(timerId)
	timer.Create(timerId, checkInterval, 0, function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local maxSqr = LD_Intranet.BoardTV.POLL_DIST_SQR
		local ppos = ply:GetPos()
		local near = false
		for _, ent in ipairs(ents.FindByClass(className)) do
			if IsValid(ent) and ppos:DistToSqr(ent:GetPos()) <= maxSqr then
				near = true
				break
			end
		end
		if not near then
			nextPoll = 0
			return
		end
		local now = CurTime()
		if nextPoll > now then return end
		-- Un cache encore frais peut reporter la demande au prochain controle.
		if sendFn() == false then return end
		nextPoll = now + interval
	end)
end

