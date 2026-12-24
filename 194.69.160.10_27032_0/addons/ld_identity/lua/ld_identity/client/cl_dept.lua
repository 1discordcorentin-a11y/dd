-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_dept.lua
-- LD_Identity · department identity forms (custom paper per category)
-- Name entry is spawned once the paper or digital interface is ready.
LD_Identity = LD_Identity or {}

local T = LD_Identity.Theme
local S = function(v) return LD_Identity.S(v) end

--[[ OpenDept(data) — data.prefill, data.category
	@return overlay
]]
function LD_Identity.OpenDept(data)
	local LDUI = rawget(_G, "LDUI")
	data = data or {}
	LD_Identity.EnsureFonts()
	LD_Identity.CloseFrame()

	local cat = tostring(data.category or "Opérations")
	local theme = (LD_Identity.Config.DeptThemes and LD_Identity.Config.DeptThemes[cat])
		or LD_Identity.Config.DeptThemes["Opérations"]
	local sending = false
	local errMsg = ""
	local prefill = tostring(data.prefill or "")
	local digital = theme.digital == true
	local smallFont = digital and "LD.Small" or "LD_Identity.Small"
	local headFont = digital and "LD.Headline" or "LD_Identity.Head"
	local bodyFont = digital and "LD.Body" or "LD_Identity.Body"
	local monoFont = digital and "LD.Mono" or "LD_Identity.Mono"

	-- EditablePanel: MakePopup + keyboard works more reliably than DPanel (cf. Class-D)
	local overlay = vgui.Create("EditablePanel")
	overlay:SetSize(ScrW(), ScrH())
	overlay:SetPos(0, 0)
	overlay:MakePopup()
	overlay:SetKeyboardInputEnabled(true)
	overlay:SetMouseInputEnabled(true)
	overlay.Paint = function(_, w, h)
		if digital then LDUI.PaintBlur(overlay, 1) end
		surface.SetDrawColor(0, 0, 0, 150)
		surface.DrawRect(0, 0, w, h)
	end

	local fw, fh = LD_Identity.PaperSize({ height = 760, ratio = 1.38 })
	local fr = vgui.Create("DPanel", overlay)
	fr:SetSize(fw, fh)
	fr:SetPos((ScrW() - fw) * 0.5, (ScrH() - fh) * 0.5)
	LD_Identity._frame = overlay
	LD_Identity._paper = fr

	local paper = theme.paper or T.Paper
	local ink = theme.ink or T.Ink
	local band = theme.band or T.Btn
	local accent = theme.accent or band
	local labelInk = Color(ink.r, ink.g, ink.b, 160)
	local placeholder = theme.namePlaceholder or "Prénom Nom"
	local shellBorder = Color(255, 248, 240, 18)
	local padL = S(28)
	local contentW = fw - padL * 2
	local nameY = S(320)
	local signY = S(410)
	local fieldH = S(34)

	fr.Paint = function(self, w, h)
		if digital then
			LDUI.PaintBevel(0, 0, w, h, S(14), paper, shellBorder)
			surface.SetDrawColor(band)
			surface.DrawRect(S(18), 0, w - S(36), S(3))
		else
		surface.SetDrawColor(paper)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(band)
		surface.DrawRect(0, 0, S(6), h)
		surface.DrawRect(0, 0, w, S(5))
		end

		local ty = S(22)
		ty = LD_Identity.DrawWrapped(theme.overline or cat, smallFont, padL, ty, contentW, accent, S(14))
		ty = LD_Identity.DrawWrapped(theme.title or cat, headFont, padL, ty + S(4), contentW, ink, S(22))

		surface.SetDrawColor(accent.r, accent.g, accent.b, 120)
		surface.DrawRect(padL, ty + S(6), S(72), S(2))

		LD_Identity.DrawWrapped(theme.body or "", bodyFont, padL, ty + S(16), contentW, ink, S(17), digital and TEXT_ALIGN_LEFT or LD_Identity.TEXT_JUSTIFY)

		draw.SimpleText(theme.nameLabel or "Nom RP", smallFont, padL, nameY - S(20), labelInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(theme.signLabel or "Signature", smallFont, padL, signY - S(20), labelInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- Placeholder chrome until overlay entry exists
		if not IsValid(self._nameEntry) then
			draw.RoundedBox(S(3), padL, nameY, contentW, fieldH, Color(255, 255, 255, 100))
			LD_Identity.DrawOutlined(padL, nameY, contentW, fieldH, accent, 1)
			local hint = prefill ~= "" and prefill or placeholder
			draw.SimpleText(hint, monoFont, padL + S(8), nameY + S(8), labelInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		if errMsg ~= "" then
			draw.SimpleText(errMsg, smallFont, w * 0.5, h - S(72), T.Err, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end

		draw.SimpleText(digital and "IA // PROTOCOLE D'ACTIVATION" or "LockDown Directive", smallFont, w * 0.5, h - S(18), labelInk, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	--[[ FormButton(label, opts) — shared UI buttons for the digital form, paper buttons otherwise. ]]
	local function FormButton(label, opts)
		if not digital then return LD_Identity.Button(fr, label, opts) end
		local btn = LDUI.Button(fr, label, opts.variant == "ghost" and "ghost" or "staff", opts.onClick)
		btn:SetEnabled(opts.enabled ~= false)
		function btn:SetEnabledState(enabled) self:SetEnabled(enabled) end
		function btn:SetLabel(text) self._label = text end
		return btn
	end

	local pad = LD_Identity.SignaturePad(fr, {
		digital = theme.digital,
		background = theme.digital and paper or nil,
		ink = Color(ink.r, ink.g, ink.b),
		onChange = function(p)
			if IsValid(fr._signBtn) then
				fr._signBtn:SetEnabledState(p:HasInk() and not sending and IsValid(fr._nameEntry))
			end
		end,
	})
	pad:SetPos(padL, signY)
	pad:SetSize(contentW, S(100))
	pad:SetMouseInputEnabled(false)

	local clearBtn = FormButton("EFFACER", {
		variant = "ghost",
		ink = ink,
		border = accent,
		onClick = function()
			pad:Clear()
		end,
	})
	clearBtn:SetPos(padL, fh - S(52))
	clearBtn:SetSize(S(96), S(34))
	clearBtn:SetMouseInputEnabled(false)

	--[[ ReadName() — value from overlay entry. ]]
	local function ReadName()
		if not IsValid(fr._nameEntry) then return nil end
		return LD_Identity.NormalizeRPName(fr._nameEntry:GetValue())
	end

	local signBtn
	signBtn = FormButton("VALIDER", {
		enabled = false,
		bg = band,
		bgHover = Color(
			math.min(255, band.r + 30),
			math.min(255, band.g + 30),
			math.min(255, band.b + 30)
		),
		onClick = function()
			if sending then return end
			if not pad:HasInk() then
				errMsg = "Signature requise."
				return
			end
			local name = ReadName()
			if not name then
				errMsg = "Nom invalide."
				return
			end
			sending = true
			signBtn:SetEnabledState(false)
			signBtn:SetLabel("ENVOI...")
			errMsg = ""
			net.Start(LD_Identity.Net.Submit)
			net.WriteString("dept")
			net.WriteString(name)
			net.SendToServer()
			timer.Create("LD_Identity.SendTimeout", 1.5, 1, function()
				sending = false
				if IsValid(signBtn) then
					signBtn:SetLabel("VALIDER")
					signBtn:SetEnabledState(pad:HasInk())
				end
			end)
		end,
	})
	signBtn:SetPos(fw - padL - S(132), fh - S(52))
	signBtn:SetSize(S(132), S(34))
	signBtn:SetMouseInputEnabled(false)
	fr._signBtn = signBtn

	LD_Identity._setError = function(msg)
		errMsg = tostring(msg or "")
		sending = false
		timer.Remove("LD_Identity.SendTimeout")
		if IsValid(signBtn) then
			signBtn:SetLabel("VALIDER")
			signBtn:SetEnabledState(pad:HasInk())
		end
	end

	--[[ SpawnNameEntry() — place keyboard input above the ready form. ]]
	local function SpawnNameEntry()
		if IsValid(fr._nameEntry) then return end

		local ax, ay = fr:LocalToScreen(padL, nameY)
		local entry = vgui.Create("DTextEntry", overlay)
		local lx, ly = overlay:ScreenToLocal(ax, ay)
		entry:SetPos(lx, ly)
		entry:SetSize(contentW, fieldH)
		entry:SetZPos(100)
		entry:SetFont(monoFont)
		entry:SetText(prefill)
		entry:SetDrawLanguageID(false)
		entry:SetUpdateOnType(true)
		entry:SetEditable(true)
		entry:SetEnabled(true)
		entry:SetMultiline(false)
		entry:SetPaintBackground(false)
		entry:SetMouseInputEnabled(true)
		entry:SetKeyboardInputEnabled(true)
		entry:SetAllowNonAsciiCharacters(true)
		entry:SetTextColor(ink)
		entry:SetCursorColor(ink)
		entry:SetHighlightColor(Color(180, 160, 100, 140))
		entry:SetPlaceholderText(placeholder)

		entry.Paint = function(self, w, h)
			draw.RoundedBox(S(3), 0, 0, w, h, theme.digital and paper or T.InputBg)
			LD_Identity.DrawOutlined(0, 0, w, h, accent, 1)
			self:DrawTextEntryText(ink, Color(180, 160, 100, 140), ink)
		end

		entry.OnChange = function()
			errMsg = ""
			if IsValid(signBtn) then
				signBtn:SetEnabledState(pad:HasInk() and not sending)
			end
		end

		fr._nameEntry = entry

		entry.Think = function(self)
			if not IsValid(fr) or not IsValid(overlay) then return end
			local sx, sy = fr:LocalToScreen(padL, nameY)
			local x, y = overlay:ScreenToLocal(sx, sy)
			self:SetPos(x, y)
			self:SetMouseInputEnabled(true)
			self:SetKeyboardInputEnabled(true)
		end

		entry:RequestFocus()
		if prefill ~= "" then
			entry:SelectAllText()
		end
	end

	--[[ MakeInteractive() — enable signing and focus the identifier after opening. ]]
	local function MakeInteractive()
			pad:SetMouseInputEnabled(true)
			clearBtn:SetMouseInputEnabled(true)
			signBtn:SetMouseInputEnabled(true)
			overlay:SetKeyboardInputEnabled(true)
			overlay:MoveToFront()
			SpawnNameEntry()
			timer.Simple(0.05, function()
				if IsValid(fr._nameEntry) then
					fr._nameEntry:RequestFocus()
					if prefill ~= "" then
						fr._nameEntry:SelectAllText()
					end
				end
			end)
	end

	if digital then
		local closeBtn = LDUI.Button(fr, "FERMER", "ghost", function() LD_Identity.Dismiss() end)
		closeBtn:SetSize(S(90), S(28))
		closeBtn:SetPos(fw - padL - S(90), signY + S(120))
		-- Local boot screen: short loading sequence with restrained signal glitches.
		fr:SetVisible(false)
		local boot = vgui.Create("DPanel", overlay)
		boot:SetSize(fw, S(250))
		boot:SetPos((ScrW() - fw) * 0.5, (ScrH() - boot:GetTall()) * 0.5)
		local started = RealTime()
		local duration = 1.45
		local phases = {
			"Initialisation du noyau…",
			"Synchronisation des protocoles…",
			"Vérification de l'instance…",
			"Interface prête",
		}
		local glitchInk = Color(accent.r, accent.g, accent.b, 70)
		local track = Color(band.r, band.g, band.b, 65)
		boot.Paint = function(_, w, h)
			local elapsed = RealTime() - started
			local progress = math.Clamp(elapsed / duration, 0, 1)
			local tick = math.floor(elapsed * 24)
			local glitch = progress < 0.85 and (tick % 11 == 3 or tick % 11 == 4)
			local shift = glitch and S(tick % 2 == 0 and 3 or -3) or 0
			LDUI.PaintBevel(0, 0, w, h, S(14), paper, shellBorder)
			draw.SimpleText("IA // CONNEXION", "LD.Mono", padL, S(28), accent)
			if glitch then
				draw.SimpleText("ACTIVATION DE L'INSTANCE", "LD.Headline", padL - shift, S(64) + 1, glitchInk)
				surface.SetDrawColor(glitchInk)
				surface.DrawRect(padL + (tick * S(19)) % math.max(1, contentW - S(90)), S(90), S(90), math.max(1, S(2)))
			end
			draw.SimpleText("ACTIVATION DE L'INSTANCE", "LD.Headline", padL + shift, S(64), ink)
			local phase = math.min(#phases, math.floor(progress * #phases) + 1)
			draw.SimpleText(phases[phase], "LD.Small", padL, S(108), labelInk)
			surface.SetDrawColor(track)
			surface.DrawRect(padL, S(150), contentW, S(4))
			surface.SetDrawColor(accent)
			surface.DrawRect(padL, S(150), math.floor(contentW * progress), S(4))
			draw.SimpleText(string.format("%03d %%", math.floor(progress * 100)), "LD.Mono", w - padL, S(170), accent, TEXT_ALIGN_RIGHT)
		end
		local cancel = LDUI.Button(boot, "FERMER", "ghost", function() LD_Identity.Dismiss() end)
		cancel:SetSize(S(90), S(28))
		cancel:SetPos(padL, boot:GetTall() - S(44))
		boot.Think = function(self)
			if RealTime() - started < duration then return end
			self:Remove()
			if not IsValid(fr) or not IsValid(overlay) then return end
			fr:SetAlpha(0)
			fr:SetVisible(true)
			fr:AlphaTo(255, 0.18, 0, function()
				if IsValid(fr) and IsValid(overlay) then MakeInteractive() end
			end)
		end
		overlay:SetAlpha(0)
		overlay:AlphaTo(255, 0.18, 0)
	else
		LD_Identity.OpenWithPaperAnim(fr, {
			chunks = 5,
			feedTime = 0.10,
			holdTime = 0.28,
			onInteractive = MakeInteractive,
		})
	end

	return overlay
end

