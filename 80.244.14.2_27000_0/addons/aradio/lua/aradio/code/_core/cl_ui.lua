-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/_core/cl_ui.lua
local p = FindMetaTable("Panel")

function p:aradio_RemoveCursor()
    for k, v in ipairs(self:GetChildren()) do
        v:aradio_RemoveCursor()
    end

    self:SetCursor("blank")
end


function p:ARadio_AskTextEntry(text, max_char)
	// If you make a error with that, this will catch it, I can't take the risk to hostage the player with invisible, self-locking panel
	local pnl = self
	local hit_me = vgui.Create("EditablePanel")
	hit_me:SetSize(ScrW(), ScrH())
	hit_me:SetMouseInputEnabled(true)

	local good, err = pcall(function()
		local t = vgui.Create("DTextEntry", hit_me)
		t:MakePopup()
		t:SetSize(ScrW(), ScrH())
		t:SetAlpha(0)
		t:SetMultiline(false)
		t:SetValue(text or "")

		pnl.oldsize_text = pnl.oldsize_text or pnl:GetTall()

		surface.SetFont(pnl:GetFont())

		local block_change = false
		function t:OnChange()
			if block_change then return end

			local txt = self:GetValue() or ""
			local cursorpos = self:GetCaretPos()

			txt = utf8.sub(txt, 1, cursorpos) .. "|" .. utf8.sub(txt, cursorpos + 1)

			pnl:SetText(txt)

			if IsValid(pnl) and pnl.textChange then
				pnl:textChange(self:GetValue())
			end
		end

		if max_char then
			function t:AllowInput()
				return string.len(self:GetValue()) >= max_char
			end
		end

		local old_caret = t:GetCaretPos()

		function t:Think()
			if !IsValid(pnl) then
				self:Remove()
			end

			if old_caret != t:GetCaretPos() then
				self:OnChange()

				if pnl:GetName() != "DTextEntry" then
					old_caret = t:GetCaretPos()
				else
					pnl:SetCaretPos(self:GetCaretPos())
				end
				old_caret = t:GetCaretPos()
			end
		end

		function t:OnEnter()
			block_change = true
			pnl:SetText(self:GetValue())
			if IsValid(pnl) and pnl.textEnd then
				pnl:textEnd(self:GetValue(), pnl:GetText())
			end
			hit_me:Remove()
		end

		function t:OnMousePressed()
			if t.OnEnter then
				t:OnEnter()
			end
		end

		// Refresh
		t:OnChange()
		hit_me:aradio_RemoveCursor()

		return t
	end )

	if !good then
		hit_me:Remove()
		ErrorNoHaltWithStack(err)
	end
end

function p:aradio_AlphaHover()
	function self:OnCursorEntered()
		self:SetTextColor(aradio.Colors.Text)
	end

	function self:OnCursorExited()
		self:SetTextColor(aradio.Colors.Text120)
	end

	self:SetTextColor(aradio.Colors.Text120)
	self:SetMouseInputEnabled(true)
end

function aradio:Notif(str)
	local last_pnl = aradio.MainDerma
	if !last_pnl or !IsValid(last_pnl) then return end

	// The 5-loop is a safe check, there no real reason, but we won't go deeper than 5
	for i=1, 5 do
		local childs = last_pnl:GetChildren()
		local found = false

		for k, v in ipairs(childs) do
			if v.isRadioContainer then
				last_pnl = v
				found = true
				continue
			end
		end

		if !found then break end
	end

	last_pnl:aradio_Alert(str)
end

net.Receive("aradio:Notif", function()
	aradio:Notif(net.ReadString())
end)

function aradio:ResetDerma()
	if IsValid(aradio.MainDerma) then
		local oldpnl = aradio.MainDerma
		aradio.MainDerma = vgui.Create("aradioFreq" .. (!LocalPlayer().aradioChannelID and "Create" or "Menu"))
		aradio.MainDerma:SetPos((ScrW() - 640)*0.1, 100)

		oldpnl:Remove()
	end
end

hook.Add("HUDPaint", "aradio:HUD", function()
	local ply = LocalPlayer()

	if ply:HasWeapon("aradio") and ply.aradioChannelID then
		local c = aradio.Config.HUDHeight

		surface.SetFont("aradio_SVG_30")
		local wlogo, hlogo = surface.GetTextSize("a")

		local w, h = ScrW(), ScrH()
		surface.SetDrawColor(aradio.Colors.Bg)
		surface.DrawRect(w - wlogo*1.5 - 2, h*c, wlogo*1.5, hlogo*2.75)

		surface.SetDrawColor(aradio.Colors.Blue)
		surface.DrawRect(w - 2, h*c, 2, hlogo*2.75)

		surface.SetTextColor(aradio["stateMuted"] and aradio.Colors.Blue or aradio.Colors.Text120)
		surface.SetTextPos(w - wlogo*1.25 - 2, h*c + hlogo*0.25)
		surface.DrawText("\'")

		surface.SetTextColor(aradio["stateHear"] and aradio.Colors.Blue or aradio.Colors.Text120)
		surface.SetTextPos(w - wlogo*1.25 - 2, h*c + hlogo*1.5)
		surface.DrawText("(")

		local isInPanel = vgui.GetHoveredPanel()

		if !isInPanel and !IsValid(isInPanel) then
			// I need to check 2 times NetCD because I need to check keys before calling cooldown
			if input.IsKeyDown( aradio.Config.Key_VoiceMute or 25 ) and aradio.NetCD(ply, "StateChange", 0.5) then
				aradio["stateMuted"] = !aradio["stateMuted"]

				net.Start("aradio:VoiceUpdate")
					net.WriteBool(false)
				net.SendToServer()
			elseif input.IsKeyDown( aradio.Config.Key_VoiceHear or 26 ) and aradio.NetCD(ply, "StateChange", 0.5) then
				aradio["stateHear"] = !aradio["stateHear"]

				net.Start("aradio:VoiceUpdate")
					net.WriteBool(true)
				net.SendToServer()
			end
		end
	end
end)
