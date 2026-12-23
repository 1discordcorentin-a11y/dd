-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_budget_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
if not LD_Intranet.BoardTVStart then
	include("ld_intranet/client/cl_board_tv.lua")
end

local SW, SH = 860, 500

local COL = {
	chassis = Color(18, 20, 24, 255),
	bezel = Color(38, 42, 48, 255),
	screen = Color(14, 16, 20, 255),
	inset = Color(10, 12, 15, 255),
	text = Color(230, 233, 238, 255),
	muted = Color(140, 148, 160, 255),
	dim = Color(90, 98, 110, 255),
	teal = Color(72, 148, 148, 255),
	tealSoft = Color(72, 148, 148, 40),
	edge = Color(255, 255, 255, 22),
	led = Color(72, 200, 140, 255),
	ok = Color(63, 158, 110, 255),
	up = Color(63, 158, 110, 255),
	down = Color(210, 70, 70, 255),
	flat = Color(140, 148, 160, 255),
}

local FONT_TITLE = "LDBudget.Title"
local FONT_BODY = "LDBudget.Body"
local FONT_CAP = "LDBudget.Cap"
local FONT_MONO = "LDBudget.Mono"
local fontsReady = false

-- Suivi delta budget (client)
local prevGlobal = nil
local deltaPct = 0
local deltaAbs = 0

local function ensureFonts()
	if fontsReady then return end
	fontsReady = true
	surface.CreateFont("LDBudget.Title", {
		font = "Roboto", size = 40, weight = 700, extended = true, antialias = true,
	})
	surface.CreateFont("LDBudget.Body", {
		font = "Roboto", size = 20, weight = 500, extended = true, antialias = true,
	})
	surface.CreateFont("LDBudget.Cap", {
		font = "Roboto", size = 16, weight = 600, extended = true, antialias = true,
	})
	surface.CreateFont("LDBudget.Mono", {
		font = "Consolas", size = 24, weight = 600, extended = true, antialias = true,
	})
end

local function cvInt(cvName, fallback)
	local cv = GetConVar(cvName)
	if cv then return cv:GetInt() end
	return fallback
end

--[[
Met a jour le delta vs derniere valeur connue.
@param global number
]]
local function updateDelta(global)
	global = tonumber(global) or 0
	if prevGlobal == nil or prevGlobal <= 0 then
		prevGlobal = global
		deltaPct = 0
		deltaAbs = 0
		return
	end
	if global ~= prevGlobal then
		deltaAbs = global - prevGlobal
		deltaPct = (deltaAbs / prevGlobal) * 100
		prevGlobal = global
	end
end

--[[
Tronque un texte a une largeur max (font courante).
@param text string
@param font string
@param maxW number
@return string
]]
local function truncate(text, font, maxW)
	text = tostring(text or "")
	surface.SetFont(font)
	if surface.GetTextSize(text) <= maxW then return text end
	local ell = "…"
	while #text > 1 do
		text = string.sub(text, 1, -2)
		if surface.GetTextSize(text .. ell) <= maxW then
			return text .. ell
		end
	end
	return ell
end

local function drawBar(x, baseY, barW, maxH, pct, col, label, moneyStr)
	pct = math.Clamp(tonumber(pct) or 0, 0, 100)
	local fillH = maxH * (pct / 100)

	draw.RoundedBox(5, x, baseY - maxH, barW, maxH, COL.inset)
	surface.SetDrawColor(COL.edge)
	surface.DrawOutlinedRect(x, baseY - maxH, barW, maxH)

	if fillH > 1 then
		draw.RoundedBox(4, x + 3, baseY - fillH, barW - 6, fillH, col)
	end

	draw.SimpleText(tostring(math.floor(pct)) .. "%", FONT_MONO, x + barW * 0.5, baseY - maxH * 0.5, COL.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(label, FONT_CAP, x + barW * 0.5, baseY + 8, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	draw.SimpleText(moneyStr, FONT_BODY, x + barW * 0.5, baseY + 26, COL.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function readSnap()
	if LD_Intranet and LD_Intranet.GetBudgetSnapshot then
		return LD_Intranet.GetBudgetSnapshot()
	end
	local global = cvInt("Budget_Global", 600000000)
	local list = {
		{ short = "Admin", pct = cvInt("Budget_Administration", 20), color = Color(194, 59, 59) },
		{ short = "Rech.", pct = cvInt("Budget_Scientifique", 35), color = Color(72, 148, 148) },
		{ short = "Ops", pct = cvInt("Budget_Entretien", 10), color = Color(212, 160, 23) },
		{ short = "Secu", pct = cvInt("Budget_Securite", 35), color = Color(52, 118, 210) },
	}
	for _, e in ipairs(list) do
		e.amount = math.floor(global * (e.pct or 0) / 100)
	end
	return { global = global, list = list }
end

function ENT:Initialize()
	if LD_Intranet.BoardTVEnsureBounds then LD_Intranet.BoardTVEnsureBounds(self) end
end

function ENT:Draw()
end

function ENT:DrawTranslucent()
	if not LD_Intranet.BoardTVStart then return end
	ensureFonts()

	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = "BUDGET DU SITE",
		accent = COL.teal,
		sw = SW,
		sh = SH,
	})
	if not ox then return end
	SW, SH = sw, sh

	local snap = readSnap()
	updateDelta(snap.global)
	local moneyFn = LD_Intranet and LD_Intranet.FormatMoney
	local globalStr = moneyFn and moneyFn(snap.global) or (tostring(snap.global) .. " $")

	local alert = LD_Intranet and LD_Intranet.ClientAlert
	local hasAlert = istable(alert) and isstring(alert.text) and alert.text ~= ""

	local ok, err = pcall(function()
		-- LED alerte (override)
		if hasAlert then
			local ledCol = alert.color or COL.down
			local pulse = 0.55 + 0.45 * math.abs(math.sin(CurTime() * 3.2))
			surface.SetDrawColor(ledCol.r, ledCol.g, ledCol.b, math.floor(255 * pulse))
			surface.DrawRect(ox + 16, oy + 14, 8, 8)
		end

		-- Montant + delta
		draw.SimpleText(globalStr, FONT_TITLE, ox + 20, oy + 48, COL.teal, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local dCol = COL.flat
		local dPrefix = "●"
		if deltaPct > 0.05 then
			dCol = COL.up
			dPrefix = "▲"
		elseif deltaPct < -0.05 then
			dCol = COL.down
			dPrefix = "▼"
		end
		local dStr = string.format("%s %+.2f %%", dPrefix, deltaPct)
		draw.SimpleText(dStr, FONT_MONO, ox + SW - 20, oy + 56, dCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		if math.abs(deltaAbs) >= 10000 and moneyFn then
			local sign = deltaAbs >= 0 and "+" or "−"
			local absStr = moneyFn(math.abs(deltaAbs))
			-- moneyFn ajoute " $" ; prefixer le signe
			draw.SimpleText(sign .. " " .. absStr, FONT_CAP, ox + SW - 20, oy + 84, dCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end

		draw.SimpleText("Budget global du site", FONT_BODY, ox + 20, oy + 92, COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		surface.SetDrawColor(COL.edge)
		surface.DrawRect(ox + 20, oy + 118, SW - 40, 1)

		--------------------------------------------------------------------
		-- Zone alertes (espace libre entre header et jauges)
		--------------------------------------------------------------------
		local ax, ay = ox + 20, oy + 130
		local aw, ah = SW - 40, 96
		draw.RoundedBox(6, ax, ay, aw, ah, COL.inset)
		surface.SetDrawColor(COL.edge)
		surface.DrawOutlinedRect(ax, ay, aw, ah)

		if hasAlert then
			local aCol = alert.color or COL.down
			surface.SetDrawColor(aCol.r, aCol.g, aCol.b, 255)
			surface.DrawRect(ax, ay, 4, ah)

			local sev = tonumber(alert.severity) or 0
			draw.SimpleText("ALERTE EN COURS", FONT_CAP, ax + 16, ay + 12, aCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("NIV. " .. tostring(sev), FONT_CAP, ax + aw - 14, ay + 12, COL.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

			local msg = truncate(string.upper(alert.text or ""), FONT_BODY, aw - 32)
			draw.SimpleText(msg, FONT_BODY, ax + 16, ay + 44, COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			-- Bande pulse bas
			local pulse = 0.25 + 0.35 * math.abs(math.sin(CurTime() * 2.6))
			surface.SetDrawColor(aCol.r, aCol.g, aCol.b, math.floor(255 * pulse))
			surface.DrawRect(ax + 4, ay + ah - 3, aw - 4, 3)
		else
			surface.SetDrawColor(COL.ok.r, COL.ok.g, COL.ok.b, 255)
			surface.DrawRect(ax, ay, 4, ah)
			draw.SimpleText("STATUT SITE", FONT_CAP, ax + 16, ay + 12, COL.ok, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("NOMINAL", FONT_TITLE, ax + 16, ay + 40, COL.ok, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText("Aucune alerte active", FONT_BODY, ax + 16, ay + 78, COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		--------------------------------------------------------------------
		-- Jauges (bas)
		--------------------------------------------------------------------
		local list = snap.list or {}
		local n = math.max(1, #list)
		local gap = 22
		local padX = 28
		local barW = (SW - padX * 2 - gap * (n - 1)) / n
		local baseY = oy + SH - 52
		local maxH = 128
		local x0 = ox + padX

		for i, e in ipairs(list) do
			local x = x0 + (i - 1) * (barW + gap)
			local col = e.color or COL.teal
			local label = e.short or e.label or "?"
			local amt = moneyFn and moneyFn(e.amount or 0) or (tostring(e.amount or 0) .. " $")
			drawBar(x, baseY, barW, maxH, e.pct or 0, col, label, amt)
		end
	end)
	LD_Intranet.BoardTVEnd()

	if not ok then
		ErrorNoHalt("[ld_intranet] budget board draw: " .. tostring(err) .. "\n")
	end
end

