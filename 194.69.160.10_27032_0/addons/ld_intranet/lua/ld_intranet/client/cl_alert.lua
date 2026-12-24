-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_alert.lua
-- LD Intranet · bandeau alerte (client) · .cursor/DESIGN_NET.md
if not CLIENT then return end

LD_Intranet = LD_Intranet or {}

LD_Intranet.ClientAlert = nil

local alarmSounds = {}

-- Recoit les ordres audio du serveur et arrete uniquement les sons de l'alarme.
net.Receive(LD_Intranet.ALERT_AUDIO_NET, function()
	local stop = net.ReadBool()
	local path = net.ReadString()
	if stop then
		for _, soundPatch in ipairs(alarmSounds) do
			soundPatch:Stop()
		end
		alarmSounds = {}
	end
	if path == "" then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local soundPatch = CreateSound(ply, path)
	if not soundPatch then return end

	alarmSounds[#alarmSounds + 1] = soundPatch
	local volume = path == "alarme3.mp3" and 0.5 or 1
	soundPatch:PlayEx(volume, 100)
end)

net.Receive(LD_Intranet.ALERT_NET, function()
	local active = net.ReadBool()
	if not active then
		LD_Intranet.ClientAlert = nil
		hook.Run("LD_Intranet.AlertChanged", nil)
		return
	end
	LD_Intranet.ClientAlert = {
		text = net.ReadString() or "",
		color = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)),
		severity = net.ReadUInt(2),
	}
	hook.Run("LD_Intranet.AlertChanged", LD_Intranet.ClientAlert)
end)

--[[
Cree un bandeau alerte (TOP ou BOTTOM) partageant l'etat d'anim.
@param parent Panel
@param dock number TOP|BOTTOM
@param shared { scroll, stripe }
@param visibleFor fun(sev:number):boolean
@return Panel
]]
local function createAlertBar(parent, dock, shared, visibleFor)
	local S = function(v) return LDNet.S(v) end
	local C = LDNet.C
	local floor = math.floor
	local abs, sin = math.abs, math.sin

	local bar = vgui.Create("DPanel", parent)
	bar:Dock(dock)
	bar:SetTall(0)
	bar:SetZPos(50)

	local function refresh()
		if not IsValid(bar) then return end
		local st = LD_Intranet.ClientAlert
		if st and st.text and st.text ~= "" and visibleFor(st.severity or 0) then
			local sev = st.severity or 0
			bar:SetTall(S(sev >= 3 and 42 or (sev >= 2 and 36 or 32)))
			bar:SetVisible(true)
		else
			bar:SetTall(0)
			bar:SetVisible(false)
		end
	end

	bar.Think = function()
		refresh()
		local st = LD_Intranet.ClientAlert
		if not st then return end
		-- Un seul driver d'anim (barre TOP) pour rester sync haut/bas
		if dock ~= TOP then return end
		local sev = st.severity or 0
		local dt = FrameTime()
		if sev == 2 then
			shared.scroll = (shared.scroll or 0) + dt * 95
			shared.stripe = (shared.stripe or 0) + dt * 40
		end
	end

	local function paintChrome(w, h, col, bgA, lineA)
		draw.RoundedBox(0, 0, 0, w, h, Color(col.r, col.g, col.b, bgA))
		surface.SetDrawColor(col.r, col.g, col.b, lineA or 200)
		surface.DrawRect(0, 0, w, 1)
		surface.DrawRect(0, h - 1, w, 1)
	end

	local function paintHazardStripes(w, h, col, offset)
		local step = S(14)
		surface.SetDrawColor(col.r, col.g, col.b, 28)
		local o = floor(offset % step)
		for x = -h - step, w + step, step do
			local x0 = x + o
			for i = 0, 2 do
				surface.DrawLine(x0 + i, 0, x0 + h + i, h)
			end
		end
	end

	bar.Paint = function(_, w, h)
		local st = LD_Intranet.ClientAlert
		if not st or not st.text or st.text == "" then return end

		local col = st.color or C.danger
		local sev = st.severity or 0
		local t = CurTime()
		local midY = h * 0.5
		local msg = string.upper(st.text)
		local font = "LDN.CaptionB"

		----------------------------------------------------------------
		-- 0 INFO : centre + fondu doux (calme)
		----------------------------------------------------------------
		if sev == 0 then
			local pulse = 0.55 + 0.45 * (0.5 + 0.5 * sin(t * 1.6))
			paintChrome(w, h, col, floor(22 + 18 * pulse), floor(120 + 80 * pulse))
			local a = floor(160 + 95 * pulse)
			draw.SimpleText(msg, font, w * 0.5, midY, Color(col.r, col.g, col.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		----------------------------------------------------------------
		-- 1 NOTICE : <<<<<<<< MSG >>>>>>>> centre, pulse (pas de scroll)
		----------------------------------------------------------------
		if sev == 1 then
			local pulse = 0.5 + 0.5 * sin(t * 2.4)
			paintChrome(w, h, col, floor(36 + 16 * pulse), floor(170 + 50 * pulse))

			local left = "<<<<<<<<"
			local right = ">>>>>>>>"
			surface.SetFont(font)
			local msgW = select(1, surface.GetTextSize(msg))
			local leftW = select(1, surface.GetTextSize(left))
			local rightW = select(1, surface.GetTextSize(right))
			local gap = S(14)
			local total = leftW + gap + msgW + gap + rightW
			if total > w - S(16) then
				left, right = "<<<<", ">>>>"
				leftW = select(1, surface.GetTextSize(left))
				rightW = select(1, surface.GetTextSize(right))
				total = leftW + gap + msgW + gap + rightW
			end

			local cx = w * 0.5
			local leftX = cx - total * 0.5
			local rightX = cx + total * 0.5 - rightW
			local chevA = floor(110 + 130 * pulse)
			local msgA = floor(200 + 55 * pulse)
			local chevCol = Color(col.r, col.g, col.b, chevA)
			local msgCol = Color(col.r, col.g, col.b, msgA)

			draw.SimpleText(left, font, floor(leftX), midY, chevCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(msg, font, floor(cx), midY, msgCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(right, font, floor(rightX), midY, chevCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end

		----------------------------------------------------------------
		-- 2 WARN : rayures + ticker <<<<<<<< MSG >>>>>>>> (TOP + BOTTOM)
		----------------------------------------------------------------
		if sev == 2 then
			local pulse = 0.5 + 0.5 * sin(t * 3.5)
			paintChrome(w, h, col, floor(48 + 28 * pulse), 230)
			paintHazardStripes(w, h, col, shared.stripe or 0)

			local unit = "<<<<<<<<  " .. msg .. "  >>>>>>>>"
			surface.SetFont(font)
			local tw = select(1, surface.GetTextSize(unit))
			local gap = S(72)
			local travel = math.max(tw + gap, 1)
			local x0 = -((shared.scroll or 0) % travel)
			local tc = Color(col.r, col.g, col.b, floor(210 + 45 * pulse))
			local x = x0 - travel
			while x < w + travel do
				draw.SimpleText(unit, font, floor(x), midY, tc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				x = x + travel
			end
			return
		end

		----------------------------------------------------------------
		-- 3 CRITICAL : centre ///// MSG ///// + blink + barres
		----------------------------------------------------------------
		local blinkOn = sin(t * 12) > -0.35
		local flash = 0.35 + 0.65 * abs(sin(t * 12))
		paintChrome(w, h, col, floor(70 + 50 * flash), 255)

		local barW = S(6 + 4 * flash)
		surface.SetDrawColor(col.r, col.g, col.b, floor(180 + 75 * flash))
		surface.DrawRect(0, 0, barW, h)
		surface.DrawRect(w - barW, 0, barW, h)

		if not blinkOn then return end

		local full = "///////////  " .. msg .. "  ///////////"
		surface.SetFont(font)
		local tw = select(1, surface.GetTextSize(full))
		if tw > w - S(24) then
			full = "/////  " .. msg .. "  /////"
		end
		draw.SimpleText(full, font, w * 0.5, midY, Color(col.r, col.g, col.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	hook.Add("LD_Intranet.AlertChanged", bar, function()
		if IsValid(bar) then
			if dock == TOP then
				shared.scroll = 0
				shared.stripe = 0
			end
			refresh()
		end
	end)

	refresh()
	return bar
end

--[[
Overlay critique (sev 3) : gros texte a hauteur du logo HomeRadial, sans fond.
Aligne sur cl_home : cy = h*0.46, logoY = cy - S(110).
@param parent Panel
@return Panel
]]
local function createCriticalOverlay(parent)
	local S = function(v) return LDNet.S(v) end
	local C = LDNet.C
	local floor = math.floor
	local abs, sin = math.abs, math.sin

	local overlay = vgui.Create("DPanel", parent)
	overlay:Dock(FILL)
	overlay:SetZPos(200)
	overlay:SetPaintBackground(false)
	overlay:SetMouseInputEnabled(false)
	overlay:SetKeyboardInputEnabled(false)

	local function refresh()
		if not IsValid(overlay) then return end
		local st = LD_Intranet.ClientAlert
		local on = st and st.text and st.text ~= "" and (st.severity or 0) >= 3
		overlay:SetVisible(on and true or false)
	end

	overlay.Paint = function(_, w, h)
		local st = LD_Intranet.ClientAlert
		if not st or not st.text or st.text == "" then return end
		if (st.severity or 0) < 3 then return end

		local col = st.color or C.danger
		local t = CurTime()
		local blinkOn = sin(t * 12) > -0.35
		if not blinkOn then return end

		local flash = 0.45 + 0.55 * abs(sin(t * 12))
		local a = floor(200 + 55 * flash)
		local msg = string.upper(st.text)

		-- Meme ancrage vertical que le logo AROS (HomeRadial)
		local cy = h * 0.46
		local logoY = cy - S(110)

		local font = "LDN.BrandHero"
		surface.SetFont(font)
		local full = "/////  " .. msg .. "  /////"
		local tw = select(1, surface.GetTextSize(full))
		if tw > w - S(32) then
			full = msg
			tw = select(1, surface.GetTextSize(full))
		end

		local tc = Color(col.r, col.g, col.b, a)
		-- Leger halo lisibilite (pas de fond panneau)
		draw.SimpleText(full, font, w * 0.5 + 1, logoY + 1, Color(0, 0, 0, floor(a * 0.55)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(full, font, w * 0.5, logoY, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	hook.Add("LD_Intranet.AlertChanged", overlay, function()
		refresh()
	end)

	refresh()
	return overlay
end

--[[
LD_Intranet.AlertBanner — bandeau TOP (+ BOTTOM si sev 2, overlay centre si sev 3) :
  0 info     : texte centre, fondu doux
  1 notice   : centre <<<<<<<< MSG >>>>>>>> , pulse (fixe)
  2 warn     : ticker <<<<<<<< MSG >>>>>>>> + rayures — TOP + BOTTOM
  3 critical : ///// MSG ///// bandeau + gros overlay hauteur logo (sans fond)
@param parent Panel
@return Panel top, Panel? bottom, Panel? overlay
]]
function LD_Intranet.AlertBanner(parent)
	local shared = { scroll = 0, stripe = 0 }
	local top = createAlertBar(parent, TOP, shared, function()
		return true
	end)
	local bottom = createAlertBar(parent, BOTTOM, shared, function(sev)
		return sev == 2
	end)
	local overlay = createCriticalOverlay(parent)
	return top, bottom, overlay
end

