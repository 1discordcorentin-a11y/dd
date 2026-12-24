-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_classd.lua
-- LD_Identity - Class-D contract (FR, A4)
-- Interactive widgets are created AFTER fax for layout, but matricule DTextEntry
-- is created only AFTER the fax (parented to overlay) — reliable keyboard focus.
LD_Identity = LD_Identity or {}

local T = LD_Identity.Theme
local S = function(v) return LD_Identity.S(v) end

--[[ OpenClassD(data) — data.matricule string ]]
function LD_Identity.OpenClassD(data)
	data = data or {}
	LD_Identity.EnsureFonts()
	LD_Identity.CloseFrame()

	local cfg = LD_Identity.Config.ClassD or {}
	local sending = false
	local errMsg = ""
	local digits = tostring(data.matricule or "D-0000"):match("(%d+)$") or "0000"

	-- EditablePanel: MakePopup + keyboard works more reliably than DPanel
	local overlay = vgui.Create("EditablePanel")
	overlay:SetSize(ScrW(), ScrH())
	overlay:SetPos(0, 0)
	overlay:MakePopup()
	overlay:SetKeyboardInputEnabled(true)
	overlay:SetMouseInputEnabled(true)
	overlay.Paint = function(_, w, h)
		surface.SetDrawColor(0, 0, 0, 170)
		surface.DrawRect(0, 0, w, h)
	end

	local fw, fh = LD_Identity.PaperSize({ height = 820, ratio = 1.42 })
	local fr = vgui.Create("DPanel", overlay)
	fr:SetSize(fw, fh)
	fr:SetPos((ScrW() - fw) * 0.5, (ScrH() - fh) * 0.5)
	LD_Identity._frame = overlay
	LD_Identity._paper = fr

	local padL = S(32)
	local contentW = fw - padL * 2
	local footerH = S(250)
	local matriculeY = fh - footerH + S(28)
	local signY = fh - footerH + S(90)

	fr.Paint = function(self, w, h)
		surface.SetDrawColor(T.Paper)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(230, 215, 185, 45)
		surface.DrawRect(0, 0, S(8), h)
		surface.DrawRect(w - S(7), 0, S(7), h)

		LD_Identity.DrawOutlined(S(4), S(4), w - S(8), h - S(8), T.PaperEdge, 1)
		LD_Identity.DrawOutlined(S(8), S(8), w - S(16), h - S(16), Color(160, 140, 100, 60), 1)

		LD_Identity.DrawJusticeSeal(w * 0.5, S(52), S(40), T.Seal)

		local ty = S(100)
		local cw = w - padL * 2
		ty = LD_Identity.DrawWrapped(cfg.agency or "Bureau federal des corrections", "LD_Identity.Small", padL, ty, cw, T.InkMuted, S(14), TEXT_ALIGN_CENTER)
		ty = LD_Identity.DrawWrapped(cfg.title or "Accord de remise de peine", "LD_Identity.Head", padL, ty + S(2), cw, T.Ink, S(20), TEXT_ALIGN_CENTER)
		ty = LD_Identity.DrawWrapped(cfg.subtitle or "", "LD_Identity.Small", padL, ty + S(2), cw, T.InkMuted, S(14), TEXT_ALIGN_CENTER)

		surface.SetDrawColor(T.InkMuted)
		surface.DrawLine(padL, ty + S(8), w - padL, ty + S(8))

		local bodyTop = ty + S(14)
		local bodyLimit = matriculeY - S(28)
		local endY = LD_Identity.DrawWrapped(cfg.body or "", "LD_Identity.Body", padL, bodyTop, cw, T.Ink, S(16), LD_Identity.TEXT_JUSTIFY)
		if endY > bodyLimit then
			surface.SetDrawColor(T.Paper.r, T.Paper.g, T.Paper.b, 220)
			surface.DrawRect(padL, bodyLimit, cw, math.max(0, endY - bodyLimit + S(4)))
			surface.SetDrawColor(T.InkMuted.r, T.InkMuted.g, T.InkMuted.b, 80)
			surface.DrawLine(padL, bodyLimit, w - padL, bodyLimit)
		end

		draw.SimpleText(cfg.matriculeLabel or "Matricule", "LD_Identity.Small", padL, matriculeY - S(18), T.InkMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("D-", "LD_Identity.Mono", padL, matriculeY + S(6), T.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(cfg.signLabel or "Signature", "LD_Identity.Small", padL, signY - S(18), T.InkMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- Placeholder box until real entry exists
		if not IsValid(self._matriculeEntry) then
			draw.RoundedBox(S(3), padL + S(26), matriculeY, S(140), S(34), Color(255, 255, 255, 100))
			LD_Identity.DrawOutlined(padL + S(26), matriculeY, S(140), S(34), T.InputBorder, 1)
			draw.SimpleText(digits, "LD_Identity.Mono", padL + S(34), matriculeY + S(8), T.InkMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		if errMsg ~= "" then
			draw.SimpleText(errMsg, "LD_Identity.Small", w * 0.5, h - S(68), T.Err, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end

		draw.SimpleText("LockDown Directive", "LD_Identity.Small", w * 0.5, h - S(18), Color(T.InkMuted.r, T.InkMuted.g, T.InkMuted.b, 140), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	-- Signature + buttons exist under paper (hidden from mouse until fax ends via anim)
	local pad = LD_Identity.SignaturePad(fr, {
		onChange = function(p)
			if IsValid(fr._signBtn) then
				fr._signBtn:SetEnabledState(p:HasInk() and not sending and IsValid(fr._matriculeEntry))
			end
		end,
	})
	pad:SetPos(padL, signY)
	pad:SetSize(contentW, S(88))
	pad:SetMouseInputEnabled(false)
	fr._pad = pad

	local clearBtn = LD_Identity.Button(fr, "EFFACER", {
		variant = "ghost",
		onClick = function()
			pad:Clear()
		end,
	})
	clearBtn:SetPos(padL, fh - S(48))
	clearBtn:SetSize(S(90), S(32))
	clearBtn:SetMouseInputEnabled(false)

	local fieldValue = digits

	local signBtn
	signBtn = LD_Identity.Button(fr, "SIGNER", {
		enabled = false,
		onClick = function()
			if sending then return end
			if not pad:HasInk() then
				errMsg = "Signature requise."
				return
			end
			local d = tostring(fieldValue or ""):gsub("%D", "")
			if IsValid(fr._matriculeEntry) then
				d = tostring(fr._matriculeEntry:GetValue() or ""):gsub("%D", "")
			end
			local name = LD_Identity.NormalizeMatricule(d)
			if not name then
				errMsg = "Matricule invalide (4 chiffres)."
				return
			end
			sending = true
			signBtn:SetEnabledState(false)
			signBtn:SetLabel("ENVOI...")
			errMsg = ""
			net.Start(LD_Identity.Net.Submit)
			net.WriteString("classd")
			net.WriteString(name)
			net.SendToServer()
			timer.Create("LD_Identity.SendTimeout", 1.5, 1, function()
				sending = false
				if IsValid(signBtn) then
					signBtn:SetLabel("SIGNER")
					signBtn:SetEnabledState(pad:HasInk())
				end
			end)
		end,
	})
	signBtn:SetPos(fw - padL - S(130), fh - S(48))
	signBtn:SetSize(S(130), S(32))
	signBtn:SetMouseInputEnabled(false)
	fr._signBtn = signBtn

	LD_Identity._setError = function(msg)
		errMsg = tostring(msg or "")
		sending = false
		timer.Remove("LD_Identity.SendTimeout")
		if IsValid(signBtn) then
			signBtn:SetLabel("SIGNER")
			signBtn:SetEnabledState(pad:HasInk())
		end
	end

	--[[ SpawnMatriculeEntry() — on overlay AFTER fax; styled like the paper UI. ]]
	local function SpawnMatriculeEntry()
		if IsValid(fr._matriculeEntry) then return end

		local ax, ay = fr:LocalToScreen(padL + S(26), matriculeY)
		local entry = vgui.Create("DTextEntry", overlay)
		entry:SetPos(ax, ay)
		entry:SetSize(S(140), S(34))
		entry:SetZPos(100)
		entry:SetFont("LD_Identity.Mono")
		entry:SetText(digits)
		entry:SetDrawLanguageID(false)
		entry:SetUpdateOnType(true)
		entry:SetMaximumCharCount(4)
		entry:SetEditable(true)
		entry:SetEnabled(true)
		entry:SetMultiline(false)
		entry:SetPaintBackground(false)
		entry:SetTextColor(T.Ink)
		entry:SetCursorColor(T.Ink)
		entry:SetHighlightColor(Color(180, 160, 100, 140))
		entry:SetPlaceholderText("XXXX")

		-- Same chrome as the old TextField (paper input)
		entry.Paint = function(self, w, h)
			draw.RoundedBox(S(3), 0, 0, w, h, T.InputBg)
			LD_Identity.DrawOutlined(0, 0, w, h, T.InputBorder, 1)
			self:DrawTextEntryText(T.Ink, Color(180, 160, 100, 140), T.Ink)
		end

		entry.OnChange = function(self)
			errMsg = ""
			local v = string.gsub(self:GetValue() or "", "%D", "")
			if v ~= self:GetValue() then
				self:SetText(v)
				self:SetCaretPos(#v)
			end
			fieldValue = v
			if IsValid(signBtn) then
				signBtn:SetEnabledState(pad:HasInk() and not sending)
			end
		end

		fr._matriculeEntry = entry

		entry.Think = function(self)
			if not IsValid(fr) then return end
			local x, y = fr:LocalToScreen(padL + S(26), matriculeY)
			self:SetPos(x, y)
		end

		entry:RequestFocus()
		entry:SelectAllText()
	end

	LD_Identity.OpenWithPaperAnim(fr, {
		chunks = 6,
		feedTime = 0.11,
		holdTime = 0.30,
		onInteractive = function()
			pad:SetMouseInputEnabled(true)
			clearBtn:SetMouseInputEnabled(true)
			signBtn:SetMouseInputEnabled(true)
			overlay:SetKeyboardInputEnabled(true)
			overlay:MoveToFront()
			SpawnMatriculeEntry()
			timer.Simple(0.05, function()
				if IsValid(fr._matriculeEntry) then
					fr._matriculeEntry:RequestFocus()
					fr._matriculeEntry:SelectAllText()
				end
			end)
		end,
	})

	return overlay
end

