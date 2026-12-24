-- oink.industries
-- lua source: addons/scp_keycards/lua/scp_keycards/cl_core.lua
--[[-------------------------------------------------------------------------
	SCP Keycards - Client (HUD + config menu)
---------------------------------------------------------------------------]]
SCPKC = SCPKC or {}

local Cfg = SCPKC.Config
local NET = SCPKC.NET

net.Receive(NET.Notify, function()
	net.ReadString() -- ignoré (plus de chat / texte écran)
end)

net.Receive(NET.OpenMenu, function()
	SCPKC.OpenConfigMenu()
end)

-- Feedback overlay: balayage → ouverture/fermeture (~3.5 s = cooldown)
local swipeStart = 0
local swipeUntil = 0
local fxUntil = 0
local swipeOk = false
local fxClosing = false -- true = la porte est déjà ouverte → anim fermeture
local SWIPE_DUR = 0.5
local OPEN_T = 0.95
local HOLD_T = 1.45
local CLOSE_T = 0.6
local FX_TOTAL_OK = SWIPE_DUR + OPEN_T + HOLD_T + CLOSE_T -- 3.5 s
-- Refus: swipe → impact → hold animé → settle (même durée que l'OK)
local DENY_IMPACT_T = 0.55
local DENY_HOLD_T = 1.85
local DENY_SETTLE_T = 0.6
local FX_TOTAL_DENY = SWIPE_DUR + DENY_IMPACT_T + DENY_HOLD_T + DENY_SETTLE_T -- 3.5 s
local clSndAt = 0 -- 1 seul son par action
local hudEnt = NULL -- lecteur courant (aussi fallback sens ouverture/fermeture)
local NW_WELDED = "scpkc_door_welded"
local NW_LOCKED = "scpkc_door_locked"
local hudWelded = false
local hudLocked = false
local hudLinkedLocked = false
local weldCheckAt = 0

local function smoothstep(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function easeOutCubic(t)
	t = math.Clamp(t, 0, 1)
	local u = 1 - t
	return 1 - u * u * u
end

-- Prédiction locale par lecteur (toggle) si le moteur ne expose pas l'état
local fxGuessOpen = {} -- [mapID] = bool

local function readToggleOpen(door)
	local ds, ts
	if door.GetInternalVariable then
		ds = door:GetInternalVariable("m_eDoorState")
		ts = door:GetInternalVariable("m_toggle_state")
	end
	if (not isnumber(ds) or not isnumber(ts)) and door.GetSaveTable then
		local ok, st = pcall(door.GetSaveTable, door)
		if ok and istable(st) then
			if not isnumber(ds) then ds = tonumber(st.m_eDoorState) end
			if not isnumber(ts) then ts = tonumber(st.m_toggle_state) end
		end
	end
	if isnumber(ds) then
		-- prop_door_rotating: 0 closed, 1 opening, 2 open, 3 closing
		if ds == 2 or ds == 1 then return true end
		if ds == 0 or ds == 3 then return false end
	end
	if isnumber(ts) then
		-- func_door*: 0/2 ≈ ouvert, 1/3 ≈ fermé
		return ts == 0 or ts == 2
	end
	return nil
end

local function doorCenter(ent)
	if ent.WorldSpaceCenter then return ent:WorldSpaceCenter() end
	return ent:LocalToWorld(ent:OBBCenter())
end

-- Renvoie les identifiants du lecteur et de son jumeau (Entity -> table, number).
local function GetReaderIDs(accessEnt)
	local ids = {}
	local id = accessEnt:MapCreationID()
	if isnumber(id) and id >= 0 then ids[id] = true end
	local twin = SCPKC.GetTwinEntity and SCPKC.GetTwinEntity(accessEnt)
	if IsValid(twin) then
		local tid = twin:MapCreationID()
		if isnumber(tid) and tid >= 0 then ids[tid] = true end
	end
	return ids, id
end

-- Le serveur publie le verrou du vantail et celui de l'ensemble du passage.
-- Entity, Entity? -> boolean.
local function HasLockedDoor(accessEnt, target)
	if IsValid(accessEnt) and accessEnt:GetNWBool(NW_LOCKED) then return true end
	for _ = 1, 5 do
		if not IsValid(target) then break end
		if target:GetNWBool(NW_LOCKED) then return true end
		target = target:GetParent()
	end
	return false
end

-- Repli sur les vantaux transmis au client si le lecteur n'a pas encore reçu son état.
-- Entity, Entity? -> soudure, verrouillage.
local function GetPassageFlags(accessEnt, target)
	local welded = (IsValid(target) and target:GetNWBool(NW_WELDED)) or accessEnt:GetNWBool(NW_WELDED)
	local locked = HasLockedDoor(accessEnt, target)
	if welded and locked then return welded, locked end
	local ids = GetReaderIDs(accessEnt)
	for _, door in ents.Iterator() do
		if IsValid(door) then
			local doorWelded, doorLocked = door:GetNWBool(NW_WELDED), door:GetNWBool(NW_LOCKED)
			if (doorWelded or doorLocked) and ids[door:GetNWInt("scpkc_door_src", -1)] then
				welded = welded or doorWelded
				locked = locked or doorLocked
				if welded and locked then break end
			end
		end
	end
	return welded, locked
end

-- true = porte ouverte (avant le Use). nil → fallback guess
local function PeekAccessDoorOpen(accessEnt)
	if not IsValid(accessEnt) then return nil end
	local ids, id = GetReaderIDs(accessEnt)

	local best, bestDist = nil, 220 * 220
	local origin = doorCenter(accessEnt)

	for class in pairs((Cfg and Cfg.DoorClasses) or {}) do
		for _, door in ipairs(ents.FindByClass(class)) do
			if not IsValid(door) then continue end
			local src = door:GetNWInt("scpkc_door_src", -1)
			local linked = ids[src] == true
			local d = doorCenter(door):DistToSqr(origin)
			if linked or d <= bestDist then
				local open = readToggleOpen(door)
				if open ~= nil then
					if linked then return open end
					if d < bestDist then
						bestDist = d
						best = open
					end
				end
			end
		end
	end
	if best ~= nil then return best end
	if isnumber(id) and id >= 0 then return fxGuessOpen[id] == true end
	return false
end

function SCPKC.IsUseCooldown()
	return fxUntil > CurTime()
end

function SCPKC.PlaySwipeFX(granted, accessEnt)
	if HasLockedDoor(IsValid(accessEnt) and accessEnt or hudEnt) then return end
	local wantOk = granted == true
	-- Ignore pendant le cooldown / FX en cours (sauf accept qui écrase un deny du même tick)
	if fxUntil > CurTime() then
		if not (wantOk and not swipeOk and (CurTime() - swipeStart) < 0.2) then
			return
		end
	end

	swipeOk = wantOk
	swipeStart = CurTime()
	swipeUntil = swipeStart + SWIPE_DUR
	fxUntil = swipeStart + (wantOk and FX_TOTAL_OK or FX_TOTAL_DENY)

	-- Sens: porte ouverte → anim fermeture ; sinon ouverture
	fxClosing = false
	if wantOk then
		local ent = IsValid(accessEnt) and accessEnt or hudEnt
		fxClosing = PeekAccessDoorOpen(ent) == true
		local bid = IsValid(ent) and ent:MapCreationID() or nil
		if isnumber(bid) and bid >= 0 then
			-- après ce Use, l'état bascule
			fxGuessOpen[bid] = not fxClosing
		end
	end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep.StartCardSwipe then
		wep:StartCardSwipe()
	end
end

-- Phase courante du FX overlay
-- returns: "idle"|"swipe"|"open"|"hold"|"close"|"deny_impact"|"deny_hold"|"deny_settle"
local function FxPhase()
	local now = CurTime()
	if fxUntil <= now or swipeStart <= 0 then return "idle", 0, 0 end
	local elapsed = now - swipeStart
	local total = swipeOk and FX_TOTAL_OK or FX_TOTAL_DENY
	local tAll = math.Clamp(elapsed / total, 0, 1)

	if not swipeOk then
		if elapsed < SWIPE_DUR then
			return "swipe", math.Clamp(elapsed / SWIPE_DUR, 0, 1), tAll
		end
		local after = elapsed - SWIPE_DUR
		if after < DENY_IMPACT_T then
			return "deny_impact", after / DENY_IMPACT_T, tAll
		elseif after < DENY_IMPACT_T + DENY_HOLD_T then
			return "deny_hold", (after - DENY_IMPACT_T) / DENY_HOLD_T, tAll
		else
			return "deny_settle", math.Clamp((after - DENY_IMPACT_T - DENY_HOLD_T) / DENY_SETTLE_T, 0, 1), tAll
		end
	end

	if elapsed < SWIPE_DUR then
		return "swipe", math.Clamp(elapsed / SWIPE_DUR, 0, 1), tAll
	end

	local after = elapsed - SWIPE_DUR
	if after < OPEN_T then
		return "open", after / OPEN_T, tAll
	elseif after < OPEN_T + HOLD_T then
		return "hold", (after - OPEN_T) / HOLD_T, tAll
	else
		return "close", math.Clamp((after - OPEN_T - HOLD_T) / CLOSE_T, 0, 1), tAll
	end
end

-- Carré à biseaux opposés (haut-gauche + bas-droite)
local function BevelPoly(x, y, w, h, cut)
	cut = math.max(1, math.min(math.floor(cut), math.floor(math.min(w, h) * 0.45)))
	return {
		{ x = x + cut, y = y },
		{ x = x + w, y = y },
		{ x = x + w, y = y + h - cut },
		{ x = x + w - cut, y = y + h },
		{ x = x, y = y + h },
		{ x = x, y = y + cut },
	}, cut
end

local function DrawBevelBox(x, y, w, h, cut, col)
	local poly
	poly, cut = BevelPoly(x, y, w, h, cut)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	draw.NoTexture()
	surface.DrawPoly(poly)
	return cut
end

local function DrawBevelOutline(x, y, w, h, cut, col)
	local poly
	poly, cut = BevelPoly(x, y, w, h, cut)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	local n = #poly
	for i = 1, n do
		local a = poly[i]
		local b = poly[i % n + 1]
		surface.DrawLine(a.x, a.y, b.x, b.y)
	end
	return cut
end

-- Croix de refus (scale 0→1, alpha)
local function DrawDenyX(cx, cy, size, col, alpha, scale)
	alpha = math.floor(math.Clamp(alpha or 255, 0, 255))
	if alpha < 1 then return end
	scale = math.Clamp(scale or 1, 0.05, 1.4)
	local arm = size * scale
	surface.SetDrawColor(col.r, col.g, col.b, alpha)
	for i = -1, 1 do
		surface.DrawLine(cx - arm, cy - arm + i, cx + arm, cy + arm + i)
		surface.DrawLine(cx + arm, cy - arm + i, cx - arm, cy + arm + i)
	end
end

-- Dessin symbolique double porte (0 = fermé, 1 = grand ouvert)
local function DrawDoorGlyph(x, y, w, h, openAmt, col, aMul)
	openAmt = math.Clamp(openAmt or 0, 0, 1)
	aMul = aMul or 1
	local gap = w * 0.08 + openAmt * w * 0.42
	local leafW = (w - gap) * 0.5
	local leafH = h
	local r = math.max(2, math.floor(h * 0.08))

	-- rail / chambranle
	surface.SetDrawColor(col.r, col.g, col.b, math.floor(55 * aMul))
	surface.DrawOutlinedRect(x, y, w, h, 1)

	local ly = y + 1
	local lh = leafH - 2
	local lx = x + 1
	local rx = x + w - 1 - leafW

	-- feuilles
	draw.RoundedBox(r, lx, ly, leafW, lh, Color(col.r, col.g, col.b, math.floor(38 * aMul)))
	draw.RoundedBox(r, rx, ly, leafW, lh, Color(col.r, col.g, col.b, math.floor(38 * aMul)))
	surface.SetDrawColor(col.r, col.g, col.b, math.floor(160 * aMul))
	surface.DrawOutlinedRect(lx, ly, leafW, lh, 1)
	surface.DrawOutlinedRect(rx, ly, leafW, lh, 1)

	-- poignées
	local knobY = ly + lh * 0.5
	local kn = math.max(2, math.floor(h * 0.12))
	surface.SetDrawColor(col.r, col.g, col.b, math.floor(200 * aMul))
	surface.DrawRect(lx + leafW - kn - 2, knobY - kn * 0.5, kn, kn)
	surface.DrawRect(rx + 2, knobY - kn * 0.5, kn, kn)

	-- faisceau passage (quand ouvert)
	if openAmt > 0.05 then
		local beamA = math.floor(90 * openAmt * aMul)
		surface.SetDrawColor(col.r, col.g, col.b, beamA)
		surface.DrawRect(lx + leafW, ly + 2, gap, lh - 4)
	end
end

-- V de validation (centre)
local function DrawCheckV(cx, cy, size, col, alpha)
	alpha = math.floor(math.Clamp(alpha or 255, 0, 255))
	if alpha < 1 then return end
	local s = size
	surface.SetDrawColor(col.r, col.g, col.b, alpha)
	local x1, y1 = cx - s * 0.42, cy + s * 0.02
	local x2, y2 = cx - s * 0.08, cy + s * 0.38
	local x3, y3 = cx + s * 0.48, cy - s * 0.42
	for i = -1, 1 do
		surface.DrawLine(x1, y1 + i, x2, y2 + i)
		surface.DrawLine(x2, y2 + i, x3, y3 + i)
	end
end

-- Son unique (throttle) — utilisé par E / LMB / net
function SCPKC.PlayAccessSound(ok)
	local now = CurTime()
	if clSndAt > now then return false end
	local cd = (Cfg and Cfg.UseCooldown) or FX_TOTAL_OK
	clSndAt = now + cd
	if ok then
		surface.PlaySound((Cfg and Cfg.SoundAccepted) or "buttons/button9.wav")
	else
		surface.PlaySound((Cfg and Cfg.SoundDenied) or "buttons/button10.wav")
	end
	return true
end

function SCPKC.TriggerAccessFX(granted, accessEnt, target)
	if SCPKC.IsUseCooldown() then return end
	if IsValid(accessEnt) then
		local welded, locked = GetPassageFlags(accessEnt, target)
		if welded or locked then return end
	end
	local ok = granted == true
	SCPKC.PlaySwipeFX(ok, accessEnt)
	SCPKC.PlayAccessSound(ok)
end

hook.Add("PlayerBindPress", "SCPKC.UseFX", function(_, bind, pressed)
	if not pressed then return end
	-- Match exact uniquement (évite multi-bind / multi-son)
	if bind ~= "+use" then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local dist = (Cfg and Cfg.HudDistance) or 120
	local ent = SCPKC.FindTarget and SCPKC.FindTarget(ply, dist, false) or NULL
	if not IsValid(ent) then
		ent = ply.GetUseEntity and ply:GetUseEntity() or NULL
	end
	local access = SCPKC.GetAccessEntity and SCPKC.GetAccessEntity(ent) or nil
	if not IsValid(access) then return end
	-- Laisse parvenir la tentative au serveur pour jouer la séquence depuis le battant.
	local welded, locked = GetPassageFlags(access, ent)
	if welded or locked then return end

	-- Pendant le cooldown: coupe le +use sur le lecteur (le serveur refuse aussi)
	if SCPKC.IsUseCooldown() then return true end

	local granted = SCPKC.ResolveAccess and SCPKC.ResolveAccess(ply, access) == true
	SCPKC.TriggerAccessFX(granted, access)
	-- Refuse côté client aussi (évite un +use qui ouvre avant/après le son "refusé")
	if not granted then return true end
end)

-- Net = sync overlay seulement (PAS de son — évite double avec +use client)
net.Receive(NET.Swipe, function()
	SCPKC.PlaySwipeFX(net.ReadBool())
end)

--[[-------------------------------------------------------------------------
	Lookat HUD — lecteur AUTORISATION (rouge / ok / neutre — pas de prestige)
---------------------------------------------------------------------------]]
local COL = {
	text   = Color(236, 234, 230),
	muted  = Color(172, 168, 162),
	dim    = Color(128, 124, 118),
	red    = Color(194, 59, 59),
	redSoft = Color(194, 59, 59, 28),
	ok     = Color(63, 158, 110),
	okSoft = Color(63, 158, 110, 28),
	weld   = Color(230, 180, 103),
	weldBg = Color(44, 31, 20, 248),
	weldLine = Color(230, 180, 103, 84),
	bg     = Color(16, 16, 16, 220),
	inset  = Color(12, 12, 12, 180),
	border = Color(255, 248, 240, 16),
	chipBg = Color(255, 248, 240, 10),
}

local hudAlpha = 0
local fontsReady = false

local function S(v)
	local ui = rawget(_G, "LDUI")
	if istable(ui) and ui.S then return ui.S(v) end
	return math.floor(v * ScrH() / 1080)
end

-- Dessine le bandeau ambré et le cordon entre les battants (x, y, w, h : number).
local function DrawWeldStrip(x, y, w, h, titleFont, detailFont)
	local ui = rawget(_G, "LDUI")
	if ui and ui.PaintBevel then
		ui.PaintBevel(x, y, w, h, S(8), COL.weldBg, COL.weldLine)
	else
		local cut = DrawBevelBox(x, y, w, h, S(8), COL.weldBg)
		DrawBevelOutline(x, y, w, h, cut, COL.weldLine)
	end

	local gx, gy = x + S(12), y + S(13)
	local gw, gh = S(56), S(31)
	DrawDoorGlyph(gx, gy, gw, gh, 0, COL.weld, 1)

	local seamX = gx + math.floor(gw * 0.5)
	surface.SetDrawColor(COL.weld)
	surface.DrawRect(seamX, gy + S(3), math.max(1, S(2)), gh - S(6))
	for i = 0, 5 do
		local beadY = gy + S(4 + i * 4)
		local left, right = seamX - S(3), seamX + S(4)
		if i % 2 == 0 then left, right = right, left end
		surface.DrawLine(left, beadY, right, beadY + S(2))
	end

	local tx = gx + gw + S(13)
	draw.SimpleText("PORTE SOUDÉE", titleFont, tx, y + S(8), COL.weld)
	draw.SimpleText("Dessoudez au chalumeau.", detailFont, tx, y + S(33), COL.text)

	surface.SetDrawColor(COL.weldLine)
	for i = 0, 4 do
		local stripeY = y + S(10 + i * 8)
		surface.DrawLine(x + w - S(24), stripeY + S(6), x + w - S(12), stripeY)
	end
end

local function EnsureFonts()
	if fontsReady then return end
	local ui = rawget(_G, "LDUI")
	if istable(ui) and ui.CreateFonts then
		ui.CreateFonts()
		fontsReady = true
	end
end

local function Truncate(str, font, maxW)
	local ui = rawget(_G, "LDUI")
	if istable(ui) and ui.Truncate then return ui.Truncate(str, font, maxW) end
	surface.SetFont(font)
	if surface.GetTextSize(str) <= maxW then return str end
	local out = str
	while #out > 4 and surface.GetTextSize(out .. "…") > maxW do
		out = string.sub(out, 1, #out - 1)
	end
	return out .. "…"
end

-- Renvoie l'accès de la cible ou de son battant parent (Entity -> Entity?, Entity?).
local function GetLookAccess(ent)
	for _ = 1, 5 do
		if not IsValid(ent) then return end
		local access = SCPKC.GetAccessEntity(ent)
		if IsValid(access) then return access, ent end
		ent = ent:GetParent()
	end
end

hook.Add("HUDPaint", "SCPKC.LookHUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	EnsureFonts()

	-- Throttle détection (~12 Hz) — FindTarget ne doit pas tourner à 300 FPS
	local hudDist = (Cfg and Cfg.HudDistance) or 120
	local now = RealTime()
	if not SCPKC._lookCacheT or now >= SCPKC._lookCacheT then
		SCPKC._lookCacheT = now + 0.08
		-- ignoreDist=false → coupe au-delà de HudDistance (~3 m)
		SCPKC._lookCacheEnt = SCPKC.FindTarget(ply, hudDist, false)
	end
	local accessEnt, target = GetLookAccess(SCPKC._lookCacheEnt)
	local show = IsValid(accessEnt)
	if show then
		local directWeld = target:GetNWBool(NW_WELDED)
		local locked = HasLockedDoor(accessEnt, target)
		if not directWeld and not locked and ply:EyePos():DistToSqr(doorCenter(accessEnt)) > hudDist * hudDist then
			show = false
		else
			if hudEnt ~= accessEnt or now >= weldCheckAt or (directWeld and not hudWelded) then
				hudWelded, hudLinkedLocked = GetPassageFlags(accessEnt, target)
				weldCheckAt = now + 0.25
			end
			hudLocked = locked or hudLinkedLocked
			hudEnt = accessEnt
		end
	end

	local phase, phaseT, tAll = FxPhase()
	if hudLocked then swipeStart = 0 end
	if hudWelded or hudLocked then phase = "idle" end
	local fxActive = phase ~= "idle"

	hudAlpha = Lerp(FrameTime() * 14, hudAlpha, show and 1 or 0)

	if hudAlpha >= 0.02 and IsValid(hudEnt) then
		local a = hudAlpha
		local level = SCPKC.GetLevel(hudEnt)
		local title = SCPKC.GetTitle(hudEnt)
		local accredList = SCPKC.GetAccredsList(hudEnt)
		local hackBlock = SCPKC.IsHackBlocked(hudEnt)
		local granted = SCPKC.ResolveAccess(ply, hudEnt)

		local fOv = fontsReady and "LD.Overline" or "DermaDefault"
		local fDisp = fontsReady and "LD.Display" or "DermaLarge"
		local fBody = fontsReady and "LD.Body" or "DermaDefault"
		local fCap = fontsReady and "LD.Caption" or "DermaDefault"
		local fSm = fontsReady and "LD.Small" or "DermaDefault"

		local swiping = phase == "swipe"
		local doorPhase = phase == "open" or phase == "hold" or phase == "close"
		local denyPhase = phase == "deny_impact" or phase == "deny_hold" or phase == "deny_settle"
		local swipeT = swiping and phaseT or ((doorPhase or denyPhase) and 1 or 0)

		local statusText, statusCol, statusSoft
		if hudWelded then
			statusCol = COL.weld
		elseif hudLocked then
			statusText, statusCol, statusSoft = "PORTE VERROUILLÉE", COL.red, COL.redSoft
		elseif phase == "swipe" then
			if swipeOk then
				statusText, statusCol, statusSoft = "ACCÈS AUTORISÉ", COL.ok, COL.okSoft
			else
				statusText, statusCol, statusSoft = "LECTURE…", COL.red, COL.redSoft
			end
		elseif phase == "open" then
			if fxClosing then
				statusText, statusCol, statusSoft = "FERMETURE…", COL.ok, COL.okSoft
			else
				statusText, statusCol, statusSoft = "OUVERTURE…", COL.ok, COL.okSoft
			end
		elseif phase == "hold" then
			if fxClosing then
				statusText, statusCol, statusSoft = "SAS FERMÉ", COL.ok, COL.okSoft
			else
				statusText, statusCol, statusSoft = "SAS OUVERT", COL.ok, COL.okSoft
			end
		elseif phase == "close" then
			if fxClosing then
				statusText, statusCol, statusSoft = "PASSAGE FERMÉ", COL.ok, COL.okSoft
			else
				statusText, statusCol, statusSoft = "VALIDÉ", COL.ok, COL.okSoft
			end
		elseif phase == "deny_impact" then
			statusText, statusCol, statusSoft = "ACCÈS REFUSÉ", COL.red, COL.redSoft
		elseif phase == "deny_hold" then
			-- Alternance légère pour garder du mouvement pendant le hold
			if phaseT < 0.35 then
				statusText, statusCol, statusSoft = "ACCÈS REFUSÉ", COL.red, COL.redSoft
			else
				statusText, statusCol, statusSoft = "REFUSÉ", COL.red, COL.redSoft
			end
		elseif phase == "deny_settle" then
			statusText, statusCol, statusSoft = "ACCÈS REFUSÉ", COL.red, COL.redSoft
		elseif granted == true then
			statusText, statusCol, statusSoft = "ACCÈS AUTORISÉ", COL.ok, COL.okSoft
		elseif granted == false then
			statusText, statusCol, statusSoft = "ACCÈS REFUSÉ", COL.red, COL.redSoft
		else
			statusText, statusCol, statusSoft = "EN ATTENTE", COL.dim, COL.chipBg
		end

		local accent = statusCol
		local lvlStr = level >= 0 and tostring(level) or "—"
		local zone = (title ~= "" and title) or "ZONE SÉCURISÉE"

		local accredNames = {}
		for _, id in ipairs(accredList) do
			local def = SCPKC.AccredById[id]
			accredNames[#accredNames + 1] = def and def.name or id
		end

		local panelW = S(300)
		local pad = S(12)
		local badge = S(56)
		local hasAccred = #accredNames > 0
		local doorStripH = (doorPhase or denyPhase) and S(36) or 0
		local weldStripH = hudWelded and S(64) or 0
		local panelH = pad * 2 + badge
		if hasAccred or hackBlock then
			panelH = panelH + S(22)
		end
		panelH = panelH + doorStripH + weldStripH

		-- Punch: swipe / impact deny / ouverture
		local punch = 0
		local punchX = 0
		if swiping then
			punch = -math.sin(math.min(swipeT, 0.35) / 0.35 * math.pi) * S(4)
		elseif phase == "deny_impact" then
			local damp = 1 - easeOutCubic(phaseT)
			punch = math.sin(phaseT * math.pi * 10) * S(5) * damp
			punchX = math.sin(phaseT * math.pi * 14) * S(3) * damp
		elseif phase == "deny_hold" then
			punch = math.sin(CurTime() * 9) * S(0.7)
		elseif phase == "deny_settle" then
			punch = math.sin(phaseT * math.pi) * S(1.2) * (1 - phaseT)
		elseif phase == "open" then
			punch = -easeOutCubic(phaseT) * S(2)
		end

		local px = math.floor(ScrW() * 0.5 - panelW * 0.5 + punchX)
		local py = math.floor(ScrH() * 0.72 - panelH * 0.5 + punch)

		surface.SetAlphaMultiplier(a)

		-- Shell (biseaux HG + BD)
		local panelCut = S(12)
		panelCut = DrawBevelBox(px, py, panelW, panelH, panelCut, COL.bg)
		DrawBevelOutline(px, py, panelW, panelH, panelCut, COL.border)

		-- Flash rouge d'impact
		if phase == "deny_impact" then
			local flash = (1 - easeOutCubic(phaseT)) * (0.55 + 0.45 * math.abs(math.sin(phaseT * math.pi * 8)))
			DrawBevelBox(px + 1, py + 1, panelW - 2, panelH - 2, panelCut - 1, Color(accent.r, accent.g, accent.b, math.floor(70 * flash)))
		elseif phase == "deny_hold" then
			local breath = 0.15 + 0.12 * (0.5 + 0.5 * math.sin(CurTime() * 4.2))
			DrawBevelBox(px + 1, py + 1, panelW - 2, panelH - 2, panelCut - 1, Color(accent.r, accent.g, accent.b, math.floor(255 * breath * 0.22)))
		end

		-- Top hairline tinted by access state (suit le biseau HG)
		local hairA = 140
		if swiping then
			hairA = math.floor(140 + (1 - swipeT) * 100)
		elseif doorPhase then
			hairA = 180
		elseif phase == "deny_impact" then
			hairA = math.floor(160 + (1 - phaseT) * 95)
		elseif phase == "deny_hold" then
			hairA = math.floor(150 + 50 * (0.5 + 0.5 * math.sin(CurTime() * 5)))
		elseif phase == "deny_settle" then
			hairA = math.floor(180 * (1 - phaseT * 0.55))
		end
		surface.SetDrawColor(accent.r, accent.g, accent.b, hairA)
		surface.DrawRect(px + panelCut, py + 1, panelW - panelCut - 1, S(2))

		-- Level badge (biseaux HG + BD)
		local bx, by = px + pad, py + pad
		local bevel = S(10)
		local cut = DrawBevelBox(bx, by, badge, badge, bevel, COL.inset)
		local aw = S(3)
		-- accent gauche, coupé par le biseau HG
		surface.SetDrawColor(accent.r, accent.g, accent.b, 200)
		draw.NoTexture()
		surface.DrawPoly({
			{ x = bx, y = by + cut },
			{ x = bx + aw, y = by + cut - aw },
			{ x = bx + aw, y = by + badge },
			{ x = bx, y = by + badge },
		})
		draw.SimpleText("LVL", fOv, bx + badge * 0.5 + S(1), by + S(8), COL.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(lvlStr, fDisp, bx + badge * 0.5 + S(1), by + S(18), COL.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

		-- Main column
		local mx = bx + badge + S(12)
		local mw = px + panelW - pad - mx
		local my = by + S(2)

		draw.SimpleText("AUTORISATION", fOv, mx, my, COL.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(Truncate(zone, fBody, mw - (fxActive and S(8) or 0)), fBody, mx, my + S(14), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- Status chip (top-right of main column)
		if not hudWelded then
			surface.SetFont(fCap)
			local stW = select(1, surface.GetTextSize(statusText)) + S(18)
			local stH = S(20)
			local stx = hudLocked and mx or (px + panelW - pad - stW)
			local sty = by + S(hudLocked and 34 or 2)
			local chipPulse = 1
			if phase == "deny_impact" then
				chipPulse = 0.65 + 0.35 * math.abs(math.sin(phaseT * math.pi * 7))
			elseif phase == "deny_hold" then
				chipPulse = 0.75 + 0.25 * (0.5 + 0.5 * math.sin(CurTime() * 6))
			elseif phase == "deny_settle" then
				chipPulse = 1 - phaseT * 0.35
			end
			local softA = math.floor((statusSoft.a or 28) * chipPulse)
			draw.RoundedBox(S(4), stx, sty, stW, stH, Color(statusSoft.r, statusSoft.g, statusSoft.b, softA))
			surface.SetDrawColor(statusCol.r, statusCol.g, statusCol.b, math.floor(220 * chipPulse))
			surface.DrawRect(stx + S(6), sty + stH * 0.5 - S(2), S(4), S(4))
			draw.SimpleText(statusText, fCap, stx + S(14), sty + stH * 0.5, statusCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		-- Footer: accreds as chips + hack flag
		local fy = by + badge + S(6)
		local fx = bx
		local maxX = px + panelW - pad

		if hasAccred then
			for _, name in ipairs(accredNames) do
				surface.SetFont(fSm)
				local label = Truncate(name, fSm, S(72))
				local cw = select(1, surface.GetTextSize(label)) + S(12)
				if fx + cw > maxX - (hackBlock and S(88) or 0) then break end
				draw.RoundedBox(S(3), fx, fy, cw, S(18), COL.chipBg)
				draw.SimpleText(label, fSm, fx + cw * 0.5, fy + S(9), COL.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				fx = fx + cw + S(4)
			end
		end

		if hackBlock then
			local hw = S(84)
			local hx = maxX - hw
			draw.RoundedBox(S(3), hx, fy, hw, S(18), COL.redSoft)
			draw.SimpleText("HACK BLOQUÉ", fSm, hx + hw * 0.5, fy + S(9), COL.red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- Bandeau portes sous le contenu.
		if hudWelded then
			local stripY = py + panelH - pad - weldStripH + S(7)
			local titleFont = fontsReady and "LD.Headline" or "DermaDefaultBold"
			DrawWeldStrip(bx, stripY, panelW - pad * 2, weldStripH - S(7), titleFont, fSm)
		elseif doorStripH > 0 then
			local stripY = py + panelH - pad - doorStripH + S(4)
			local stripX = px + pad
			local stripW = panelW - pad * 2
			local glyphH = S(22)
			local glyphW = S(72)
			local gx = stripX + S(2)
			local gy = stripY + S(2)

			if doorPhase then
				local openAmt = 0
				local showV = false
				local vAlpha = 0
				if not fxClosing then
					-- Ouverture: fermé → ouvert (reste ouvert) + V
					if phase == "open" then
						openAmt = easeOutCubic(phaseT)
					else
						openAmt = 1
					end
					if phase == "hold" then
						showV = true
						vAlpha = 255 * smoothstep(math.Clamp((phaseT - 0.1) / 0.35, 0, 1))
					elseif phase == "close" then
						showV = true
						vAlpha = 255
					end
				else
					-- Fermeture: ouvert → fermé (reste fermé)
					if phase == "open" then
						openAmt = 1 - easeOutCubic(phaseT)
					else
						openAmt = 0
					end
				end

				DrawDoorGlyph(gx, gy, glyphW, glyphH, openAmt, accent, 1)
				if showV then
					DrawCheckV(gx + glyphW * 0.5, gy + glyphH * 0.5, S(11), accent, vAlpha)
				end

				local barX = gx + glyphW + S(10)
				local barW = stripX + stripW - barX
				local barH = S(4)
				local barY = gy + glyphH * 0.5 - barH * 0.5
				surface.SetDrawColor(255, 248, 240, 14)
				surface.DrawRect(barX, barY, barW, barH)
				local fill = smoothstep(tAll)
				surface.SetDrawColor(accent.r, accent.g, accent.b, 200)
				surface.DrawRect(barX, barY, math.floor(barW * fill), barH)
				if fill > 0.02 and fill < 0.98 then
					surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
					surface.DrawRect(barX + math.floor(barW * fill) - S(2), barY - 1, S(2), barH + 2)
				end
			elseif denyPhase then
				local cx = gx + glyphW * 0.5
				local cy = gy + glyphH * 0.5
				local barX = gx + glyphW + S(10)
				local barW = stripX + stripW - barX
				local barH = S(4)
				local barY = gy + glyphH * 0.5 - barH * 0.5

				-- Porte reste fermée + tentative avortée
				local tryOpen = 0
				if phase == "deny_impact" then
					tryOpen = math.sin(math.min(phaseT, 0.45) / 0.45 * math.pi) * 0.18
				end
				DrawDoorGlyph(gx, gy, glyphW, glyphH, tryOpen, accent, phase == "deny_settle" and (1 - phaseT * 0.4) or 1)

				local xScale, xAlpha = 1, 220
				if phase == "deny_impact" then
					xScale = 0.35 + 0.9 * easeOutCubic(math.Clamp(phaseT / 0.35, 0, 1))
					if phaseT < 0.35 then
						xScale = xScale * (1.15 - 0.15 * phaseT / 0.35)
					end
					xAlpha = 180 + 75 * (1 - phaseT)
				elseif phase == "deny_hold" then
					xScale = 1 + 0.06 * math.sin(CurTime() * 5.5)
					xAlpha = 170 + 60 * (0.5 + 0.5 * math.sin(CurTime() * 4.8))
				else -- settle
					xScale = 1 - phaseT * 0.15
					xAlpha = 220 * (1 - phaseT * 0.7)
				end
				DrawDenyX(cx, cy, S(7), accent, xAlpha, xScale)

				-- Barre: se remplit (impact) → pulse bloqué (hold) → s'éteint (settle)
				surface.SetDrawColor(255, 248, 240, 14)
				surface.DrawRect(barX, barY, barW, barH)

				local fill, head = 0, false
				if phase == "deny_impact" then
					fill = easeOutCubic(phaseT)
					head = fill > 0.02 and fill < 0.98
				elseif phase == "deny_hold" then
					-- Remplie, avec une "vague" qui rebondit pour montrer le blocage
					fill = 1
					local wave = 0.15 + 0.7 * (0.5 + 0.5 * math.sin(phaseT * math.pi * 2.2))
					surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
					surface.DrawRect(barX, barY, barW, barH)
					surface.SetDrawColor(accent.r, accent.g, accent.b, 210)
					local seg = math.floor(barW * 0.22)
					local wx = barX + math.floor((barW - seg) * wave)
					surface.DrawRect(wx, barY, seg, barH)
					fill = nil -- déjà dessiné
				else
					fill = 1 - easeOutCubic(phaseT)
				end

				if fill ~= nil then
					local fa = phase == "deny_settle" and math.floor(200 * (1 - phaseT)) or 200
					surface.SetDrawColor(accent.r, accent.g, accent.b, fa)
					surface.DrawRect(barX, barY, math.floor(barW * fill), barH)
					if head then
						surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
						surface.DrawRect(barX + math.floor(barW * fill) - S(2), barY - 1, S(2), barH + 2)
					end
				end
			end
		end

		-- Scan line lecture (swipe) + scan d'échec (deny hold)
		if swiping then
			local ease = smoothstep(swipeT)
			local scanX = px + 2 + ease * (panelW - 4)
			local fade = 1 - swipeT
			surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(40 * fade))
			surface.DrawRect(px + 2, py + 2, math.max(0, scanX - px - 2), S(2))
			surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(200 * fade))
			surface.DrawRect(scanX - S(1), py + 2, S(2), panelH - 4)
			surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(55 * fade))
			surface.DrawRect(scanX - S(10), py + 2, S(10), panelH - 4)
		elseif phase == "deny_hold" then
			-- Balayage lent d'échec (va-et-vient)
			local ping = 0.5 + 0.5 * math.sin(phaseT * math.pi * 2)
			local scanX = px + 2 + ping * (panelW - 4)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 28)
			surface.DrawRect(scanX - S(14), py + 2, S(28), panelH - 4)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 120)
			surface.DrawRect(scanX - S(1), py + 2, S(2), panelH - 4)
		elseif phase == "deny_impact" and phaseT < 0.5 then
			local crack = easeOutCubic(phaseT / 0.5)
			surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(90 * (1 - crack)))
			surface.DrawRect(px + 2, py + 2, math.floor((panelW - 4) * crack), S(2))
		end

		surface.SetAlphaMultiplier(1)
	elseif not show and not fxActive then
		hudEnt = NULL
	end

end)

--[[-------------------------------------------------------------------------
	Config menu state (shared with configurator SWEP)
---------------------------------------------------------------------------]]
SCPKC.ConfigState = SCPKC.ConfigState or {
	level = 1,
	title = "",
	accreds = {},
	hackBlock = false,
}

function SCPKC.GetConfigState()
	return SCPKC.ConfigState
end

function SCPKC.SetConfigState(tbl)
	local st = SCPKC.ConfigState
	if tbl.level ~= nil then st.level = math.Clamp(tonumber(tbl.level) or 0, 0, Cfg.MaxLevel) end
	if tbl.title ~= nil then st.title = tostring(tbl.title) end
	if tbl.accreds ~= nil then
		st.accreds = {}
		if istable(tbl.accreds) then
			if tbl.accreds[1] ~= nil then
				for _, id in ipairs(tbl.accreds) do st.accreds[id] = true end
			else
				for id, on in pairs(tbl.accreds) do
					if on then st.accreds[id] = true end
				end
			end
		end
	end
	if tbl.hackBlock ~= nil then st.hackBlock = tbl.hackBlock and true or false end
end

function SCPKC.SendApply(ent)
	if not IsValid(ent) then return end
	local st = SCPKC.ConfigState
	local list = {}
	for id, on in pairs(st.accreds) do
		if on then list[#list + 1] = id end
	end
	table.sort(list)

	net.Start(NET.IO)
	net.WriteUInt(2, 3)
	net.WriteEntity(ent)
	net.WriteUInt(st.level, 4)
	net.WriteString(st.title or "")
	net.WriteString(table.concat(list, ","))
	net.WriteBool(st.hackBlock)
	net.SendToServer()
end

function SCPKC.SendClear(ent)
	if not IsValid(ent) then return end
	net.Start(NET.IO)
	net.WriteUInt(3, 3)
	net.WriteEntity(ent)
	net.SendToServer()
end

function SCPKC.SendIO(save)
	net.Start(NET.IO)
	net.WriteUInt(save and 0 or 1, 3)
	net.SendToServer()
end

function SCPKC.CopyFromEntity(ent)
	if not IsValid(ent) then return end
	local set = {}
	for _, id in ipairs(SCPKC.GetAccredsList(ent)) do
		set[id] = true
	end
	local lvl = SCPKC.GetLevel(ent)
	SCPKC.SetConfigState({
		level = lvl >= 0 and lvl or 0,
		title = SCPKC.GetTitle(ent),
		accreds = set,
		hackBlock = SCPKC.IsHackBlocked(ent),
	})
end

--[[-------------------------------------------------------------------------
	LDUI Config panel
---------------------------------------------------------------------------]]
local editor

function SCPKC.OpenConfigMenu()
	local UI = rawget(_G, "LDUI")
	if not istable(UI) then return end

	if IsValid(editor) then
		editor:Close()
		return
	end

	local S = UI.S
	local C = UI.C
	local st = SCPKC.ConfigState

	local fr = UI.Frame({
		title = "Keycards",
		overline = "AUTORISATION // CONFIG",
		accent = C.staffAccent,
		wFrac = 0.42,
		hFrac = 0.62,
		minW = 520,
		minH = 480,
		maxW = 720,
		maxH = 820,
		footerH = 0,
		draggable = true,
		onClose = function()
			editor = nil
		end,
		onRemove = function()
			editor = nil
		end,
	})
	editor = fr

	local host = fr._content
	host:DockPadding(S(14), S(10), S(14), S(12))

	local scroll = vgui.Create("DScrollPanel", host)
	scroll:Dock(FILL)
	UI.StyleScroll(scroll)

	local canvas = scroll:GetCanvas()

	local function addSection(title)
		local hdr = vgui.Create("DPanel", canvas)
		hdr:Dock(TOP)
		hdr:SetTall(S(28))
		hdr:DockMargin(0, S(8), 0, S(4))
		hdr.Paint = function(_, w, h)
			draw.SimpleText(title, "LD.Caption", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(C.border)
			surface.DrawRect(0, h - 1, w, 1)
		end
	end

	addSection("NIVEAU")
	local stepper = UI.NumberStepper(canvas, "LVL", st.level, 0, Cfg.MaxLevel, function(v)
		st.level = v
	end)
	stepper:Dock(TOP)
	stepper:SetTall(S(36))
	stepper:DockMargin(0, 0, 0, S(6))

	addSection("TITRE")
	local titleWrap = UI.Input(canvas, "Titre affiché (optionnel)")
	titleWrap:Dock(TOP)
	titleWrap:SetTall(S(36))
	titleWrap:DockMargin(0, 0, 0, S(6))
	titleWrap.Entry:SetValue(st.title or "")
	titleWrap.Entry.OnChange = function(self)
		st.title = self:GetValue()
	end

	addSection("ACCRÉDITATIONS ANNEXES")
	for _, a in ipairs(SCPKC.Accreds) do
		local row = UI.Checkbox(canvas, a.name, st.accreds[a.id] == true, function(on)
			st.accreds[a.id] = on or nil
		end)
		row:Dock(TOP)
		row:SetTall(S(28))
		row:DockMargin(0, 0, 0, S(4))
	end

	addSection("HACKING")
	local hackToggle = UI.Toggle(canvas, "Bloquer le piratage", st.hackBlock, function(on)
		st.hackBlock = on
	end)
	hackToggle:Dock(TOP)
	hackToggle:SetTall(S(32))
	hackToggle:DockMargin(0, 0, 0, S(8))

	addSection("DONNÉES MAP")
	local rowIO = vgui.Create("DPanel", canvas)
	rowIO:Dock(TOP)
	rowIO:SetTall(S(36))
	rowIO:DockMargin(0, 0, 0, S(6))
	rowIO.Paint = function() end

	local btnSave = UI.Button(rowIO, "SAUVEGARDER", "ok", function()
		SCPKC.SendIO(true)
	end)
	btnSave:Dock(LEFT)
	btnSave:SetWide(S(160))

	local btnLoad = UI.Button(rowIO, "CHARGER", "secondary", function()
		SCPKC.SendIO(false)
	end)
	btnLoad:Dock(LEFT)
	btnLoad:SetWide(S(140))
	btnLoad:DockMargin(S(8), 0, 0, 0)

	local hint = vgui.Create("DPanel", canvas)
	hint:Dock(TOP)
	hint:SetTall(S(64))
	hint.Paint = function(_, w, h)
		draw.DrawText(
			"LMB : appliquer  ·  RMB : effacer  ·  R : copier\nSur le SWEP Configurateur",
			"LD.Small",
			0, S(4),
			C.muted,
			TEXT_ALIGN_LEFT
		)
	end
end

concommand.Add("scpkc_menu", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not Cfg.IsAdmin(ply) then return end
	SCPKC.OpenConfigMenu()
end)

