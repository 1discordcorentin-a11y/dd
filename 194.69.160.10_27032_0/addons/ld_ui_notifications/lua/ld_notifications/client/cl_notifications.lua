-- oink.industries
-- lua source: addons/ld_ui_notifications/lua/ld_notifications/client/cl_notifications.lua
-- LD Notifications · NoticePanel glass LDUI · esthétique par type · .cursor/DESIGN.md
local UI = _G.LDUI
if not UI then
	ErrorNoHalt("[ld_ui_notifications] LDUI manquant — activez l'addon ld_ui.\n")
	return
end

LD_Notifications = LD_Notifications or {}

local S = UI.S
local C = UI.C
local Mat = UI.Mat
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin

NOTIFY_GENERIC = NOTIFY_GENERIC or 0
NOTIFY_ERROR   = NOTIFY_ERROR or 1
NOTIFY_UNDO    = NOTIFY_UNDO or 2
NOTIFY_HINT    = NOTIFY_HINT or 3
NOTIFY_CLEANUP = NOTIFY_CLEANUP or 4

local TYPE = {}
local PROGRESS = {}

local BG_SURFACE = C.surface
local BG_BORDER = C.border
local TXT = C.text
local TRACK = Color(8, 7, 6, 200)
local GRAD = Color(255, 245, 235, 8)
local ICON_WELL = Color(14, 14, 14, 180)

local KEY_BY_NOTIFY = {
	[NOTIFY_GENERIC] = "generic",
	[NOTIFY_ERROR] = "error",
	[NOTIFY_UNDO] = "undo",
	[NOTIFY_HINT] = "hint",
	[NOTIFY_CLEANUP] = "cleanup",
}

local function buildStyle(key, tcfg, extras)
	local rgb = tcfg.color or { 59, 111, 160 }
	local r, g, b = rgb[1] or 59, rgb[2] or 111, rgb[3] or 160
	local style = {
		id = key,
		label = tcfg.label or key,
		icon = tcfg.icon or "list",
		accent = Color(r, g, b),
		soft = Color(r, g, b, 28),
		iconSoft = Color(r, g, b, 44),
		radius = (key == "error") and 4 or 6,
		stripe = (key == "hint") and 2 or 3,
		pulse = tcfg.pulse and true or false,
	}
	if extras then
		for k, v in pairs(extras) do
			style[k] = v
		end
	end
	return style
end

function LD_Notifications.RebuildStyles()
	local types = (LD_Notifications.Config and LD_Notifications.Config.Types)
		or LD_Notifications.Defaults.Types

	TYPE = {}
	for notifyId, key in pairs(KEY_BY_NOTIFY) do
		TYPE[notifyId] = buildStyle(key, types[key] or {})
	end

	PROGRESS = buildStyle("progress", types.progress or {}, { soft = Color(
		(types.progress and types.progress.color and types.progress.color[1]) or 63,
		(types.progress and types.progress.color and types.progress.color[2]) or 158,
		(types.progress and types.progress.color and types.progress.color[3]) or 110,
		22
	)})
end

LD_Notifications.RebuildStyles()

local function typeStyle(t)
	return TYPE[t] or TYPE[NOTIFY_GENERIC]
end

local function shouldDraw()
	local ply = LocalPlayer
	if not ply then return true end
	ply = ply()
	if not IsValid(ply) then return true end
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return true end
	return wep:GetClass() ~= "gmod_camera"
end

local function nextCharIndex(str, i)
	if utf8 and utf8.offset then
		local n = utf8.offset(str, 2, i)
		if n then return n end
	end
	return i + 1
end

-- Hard-wrap a single token so each piece fits maxW (font must be set).
local function hardBreak(str, maxW)
	local parts = {}
	local i, n = 1, #str
	while i <= n do
		local lastOk = i - 1
		local j = i
		while j <= n do
			local nj = nextCharIndex(str, j)
			if surface.GetTextSize(string.sub(str, i, nj - 1)) > maxW then
				break
			end
			lastOk = nj - 1
			j = nj
		end
		if lastOk < i then
			lastOk = nextCharIndex(str, i) - 1
		end
		parts[#parts + 1] = string.sub(str, i, lastOk)
		i = lastOk + 1
	end
	return parts
end

-- Word-wrap text to maxW; returns lines + line height.
local function wrapText(text, font, maxW)
	surface.SetFont(font)
	local _, lineH = surface.GetTextSize("Ag")
	text = tostring(text or "")
	if text == "" then return { "" }, lineH end
	if maxW < 8 then return { text }, lineH end

	local lines = {}
	for _, para in ipairs(string.Explode("\n", text, false)) do
		if para == "" then
			lines[#lines + 1] = ""
		else
			local cur = ""
			for word in string.gmatch(para, "%S+") do
				if surface.GetTextSize(word) > maxW then
					if cur ~= "" then
						lines[#lines + 1] = cur
						cur = ""
					end
					local parts = hardBreak(word, maxW)
					for pi = 1, #parts - 1 do
						lines[#lines + 1] = parts[pi]
					end
					cur = parts[#parts] or ""
				else
					local trial = (cur ~= "" and (cur .. " " .. word)) or word
					if cur ~= "" and surface.GetTextSize(trial) > maxW then
						lines[#lines + 1] = cur
						cur = word
					else
						cur = trial
					end
				end
			end
			if cur ~= "" then
				lines[#lines + 1] = cur
			end
		end
	end

	if #lines == 0 then lines[1] = "" end
	return lines, lineH
end

--------------------------------------------------------------------
-- NoticePanel override (même API que lua/includes/modules/notification.lua)
--------------------------------------------------------------------
local PANEL = {}

function PANEL:Init()
	self:SetPaintBackground(false)
	self._text = ""
	self._lines = { "" }
	self._lineH = S(14)
	self._type = NOTIFY_GENERIC
	self._style = typeStyle(NOTIFY_GENERIC)
	self.Progress = false
	self.ProgressFrac = nil
	self.StartTime = SysTime()
	self.Length = 0
end

function PANEL:SetText(txt)
	self._text = tostring(txt or "")
	self:SizeToContents()
end

function PANEL:SizeToContents()
	local style = self._style or typeStyle(self._type)
	local font = "LD.Body"
	local overFont = "LD.Overline"

	local padX = S(12)
	local padY = S(10)
	local iconBox = S(28)
	local gap = S(10)
	local stripe = S(style.stripe or 3)

	local maxW = floor(ScrW() * 0.26)
	local minW = S(200)
	local textMaxW = max(8, maxW - stripe - padX - iconBox - gap - padX)

	surface.SetFont(overFont)
	local labelW = select(1, surface.GetTextSize(style.label))

	local lines, lineH = wrapText(self._text, font, textMaxW)
	self._lines = lines
	self._lineH = lineH

	local textW = labelW
	surface.SetFont(font)
	for _, line in ipairs(lines) do
		textW = max(textW, select(1, surface.GetTextSize(line)))
	end
	textW = min(textW, textMaxW)

	local textH = max(lineH, #lines * lineH)
	local contentH = S(14) + S(2) + textH -- overline + gap + body
	local h = max(iconBox + padY * 2, contentH + padY * 2)
	local w = stripe + padX + iconBox + gap + textW + padX

	if self.Progress then
		h = h + S(10)
	end

	w = min(maxW, max(minW, w))

	self:SetSize(w, h)
	self:InvalidateLayout()
end

function PANEL:SetLegacyType(t)
	self._type = tonumber(t) or NOTIFY_GENERIC
	self._style = typeStyle(self._type)
	self:SizeToContents()
end

function PANEL:SetProgress(frac)
	self.Progress = true
	self.ProgressFrac = frac
	self._style = PROGRESS
	self._type = -1
	self:SizeToContents()
end

function PANEL:Paint(w, h)
	if not shouldDraw() then return end

	-- Styles live (admin peut changer pendant l'affichage)
	local style = self.Progress and PROGRESS or typeStyle(self._type)
	self._style = style
	local radius = S(style.radius or 6)
	local stripe = S(style.stripe or 3)
	local accent = style.accent
	local soft = style.soft

	-- Glass surface
	draw.RoundedBox(radius, 0, 0, w, h, BG_SURFACE)

	-- Soft type wash
	draw.RoundedBox(radius, 0, 0, w, h, soft)

	-- Top sheen
	surface.SetMaterial(Mat.gradDown)
	surface.SetDrawColor(GRAD)
	surface.DrawTexturedRect(1, 1, w - 2, S(18))

	-- Left accent stripe (carré, pas rounded — charte bande)
	local pulseA = 220
	if style.pulse then
		pulseA = 180 + floor((0.5 + 0.5 * sin(CurTime() * 4.5)) * 60)
	end
	surface.SetDrawColor(accent.r, accent.g, accent.b, pulseA)
	surface.DrawRect(0, 0, stripe, h)

	-- Accent hairline top
	surface.SetDrawColor(accent.r, accent.g, accent.b, 70)
	surface.DrawRect(stripe, 0, w - stripe, 1)

	-- Border
	surface.SetDrawColor(BG_BORDER)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	-- Icon well
	local iconBox = S(28)
	local padX = S(12)
	local padY = S(10)
	local ix = stripe + padX
	local iy = floor((h - (self.Progress and S(10) or 0) - iconBox) * 0.5)

	draw.RoundedBox(S(4), ix, iy, iconBox, iconBox, ICON_WELL)
	surface.SetDrawColor(style.iconSoft)
	surface.DrawOutlinedRect(ix, iy, iconBox, iconBox, 1)

	if UI.PaintMenuIcon then
		UI.PaintMenuIcon(style.icon, ix + iconBox * 0.5, iy + iconBox * 0.5, accent)
	end

	-- Text block (word-wrap)
	local tx = ix + iconBox + S(10)
	local textMaxW = w - tx - padX
	local overY = padY - S(1)
	local bodyY = overY + S(14)

	local label = UI.Truncate(style.label, "LD.Overline", textMaxW)
	draw.SimpleText(label, "LD.Overline", tx, overY, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local lines = self._lines
	if not lines then
		lines = wrapText(self._text, "LD.Body", textMaxW)
		self._lines = lines
	end
	local lineH = self._lineH or S(14)
	for i = 1, #lines do
		draw.SimpleText(lines[i], "LD.Body", tx, bodyY + (i - 1) * lineH, TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- Progress bar
	if not self.Progress then return end

	local boxX = tx
	local boxY = h - padY - S(5)
	local boxW = w - tx - padX
	local boxH = S(4)

	draw.RoundedBox(S(2), boxX, boxY, boxW, boxH, TRACK)

	local fillW
	if self.ProgressFrac then
		fillW = floor(boxW * math.Clamp(self.ProgressFrac, 0, 1))
	else
		-- indeterminate sweep
		local sweep = floor(boxW * 0.28)
		local travel = boxW + sweep
		local x = floor((CurTime() * 140) % travel) - sweep
		local drawX = max(0, x)
		fillW = min(boxW - drawX, sweep + min(0, x))
		if fillW > 0 then
			surface.SetDrawColor(accent.r, accent.g, accent.b, 230)
			surface.DrawRect(boxX + drawX, boxY, fillW, boxH)
		end
		return
	end

	if fillW > 0 then
		surface.SetDrawColor(accent.r, accent.g, accent.b, 230)
		surface.DrawRect(boxX, boxY, fillW, boxH)
	end
end

function PANEL:KillSelf()
	if self.Length < 0 then return false end

	if self.StartTime + self.Length < SysTime() then
		self:Remove()
		return true
	end

	return false
end

vgui.Register("NoticePanel", PANEL, "DPanel")

--------------------------------------------------------------------
-- Durées via LD_Notifications.ScaleDuration (config admin)
--------------------------------------------------------------------
if notification and notification.AddLegacy and not notification._LD_DurationWrapped then
	local stockAddLegacy = notification.AddLegacy
	notification.AddLegacy = function(text, typ, length)
		hook.Run("LD_Notifications.Added", text, typ, length)
		return stockAddLegacy(text, typ, LD_Notifications.ScaleDuration(length))
	end
	notification._LD_DurationWrapped = true
end

--------------------------------------------------------------------
-- Démo: ld_notify_demo
--------------------------------------------------------------------
function LD_Notifications.RunDemo()
	if not notification or not notification.AddLegacy then return end

	notification.AddLegacy("Connexion au secteur établie.", NOTIFY_GENERIC, 3)
	timer.Simple(0.25, function()
		notification.AddLegacy("Accès refusé — clearance insuffisante.", NOTIFY_ERROR, 3)
	end)
	timer.Simple(0.5, function()
		notification.AddLegacy("Dernière action annulée.", NOTIFY_UNDO, 3)
	end)
	timer.Simple(0.75, function()
		notification.AddLegacy("Maintenez R pour recharger votre équipement.", NOTIFY_HINT, 3)
	end)
	timer.Simple(1.0, function()
		notification.AddLegacy("Zone nettoyée — 12 entités retirées.", NOTIFY_CLEANUP, 3)
	end)
	timer.Simple(1.25, function()
		notification.AddLegacy(
			"Alerte secteur LCZ-B : détection d'anomalie thermique près du sas 14. "
				.. "Isolation progressive des couloirs adjacents en cours — "
				.. "personnel non autorisé, évacuez immédiatement vers le point de rassemblement Alpha.",
			NOTIFY_ERROR,
			6
		)
	end)
	timer.Simple(1.5, function()
		if not notification.AddProgress then return end

		local uid = "ld_notify_demo"
		local reps = 28
		local interval = 0.04
		local i = 0

		notification.AddProgress(uid, "Synchronisation dossier…", 0)

		timer.Create("ld_notify_demo_prog", interval, reps, function()
			i = i + 1
			local frac = i / reps
			notification.AddProgress(uid, "Synchronisation dossier…", frac)
			if i >= reps and notification.Kill then
				notification.Kill(uid)
			end
		end)

		timer.Simple(interval * reps + 0.05, function()
			if notification.Kill then
				notification.Kill(uid)
			end
		end)
	end)
end

concommand.Add("ld_notify_demo", function()
	LD_Notifications.RunDemo()
end)

MsgC(Color(194, 59, 59), "[LD] ", color_white, "Notifications UI actives (ld_notify_admin / ld_notify_demo).\n")

