-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/escape/client/main.lua
local Escape = Aeris.Escape
local CFG = Escape.Config
local COLORS = CFG.Colors
local ANIM = CFG.Anim
local U, X, Y = Escape.U, Escape.X, Escape.Y
local Text, PushAlpha, Progress = Escape.Text, Escape.PushAlpha, Escape.Progress
local RNDX = setmetatable({}, {__index = function(_, sKey) return Argon.RNDX[sKey] end})

local MAT_RIGHT = Material("vgui/gradient-r")
local ACTION_W, ACTION_H = 390, 72
local MAIN_W, MAIN_H = 480, 104
local PILL_W, PILL_H = 300, 56
local MOVE_KEYS = {
	[KEY_UP] = -1,
	[KEY_LEFT] = -1,
	[KEY_DOWN] = 1,
	[KEY_RIGHT] = 1,
	[KEY_TAB] = 1
}
local CONFIRM_KEYS = {
	[KEY_ENTER] = true,
	[KEY_PAD_ENTER] = true,
	[KEY_SPACE] = true
}

local function askDisconnect()
	Aeris.Modals:CreateModal({
		title = "DÉconnexion",
		content = "",
		confirm = "Quitter",
		callback = function()
			RunConsoleCommand("disconnect")
		end,
		type = "two-choices",
		second_choice_callback = function() end,
		second_choice_text = "Annuler",
		custom_draw = function(vParent)
			local vContent = vParent:Add("DPanel")
			vContent:Dock(TOP)
			vContent:DockMargin(0, RY(113), 0, 0)
			vContent:SetTall(RY(132))
			vContent.Paint = function(_, w, h)
				RNDX.Draw(0, 0, 0, w, h, Aeris:Color(255, 255, 255, 25))
				RNDX.DrawMaterial(0, RY(99), 0, h, h, color_white, Argon:Material("aeris/modals/disconnect/icon.png"))
				draw.DrawText("Êtes-vous sûr de vouloir\nvous déconnecter ?", Aeris:Font(24, "Bold"), RY(271), RY(22),
					Aeris:Color(15, 42, 78))
				draw.DrawText("Vous devrez vous reconnecter pour\nreprendre l'aventure.", Aeris:Font(20, "Book"), RY(271),
					RY(80), Aeris:Color(15, 42, 78))
			end

			return vContent:GetTall()
		end
	})
end

local function getNewsText(iNew)
	if iNew == 0 then return "Revoir les mises à jour" end

	return iNew == 1 and "1 page à découvrir" or iNew .. " pages à découvrir"
end

local function getActions(vFrame)
	local iNew = Aeris.Devlog:CountNew()
	local tActions = {
		{
			slot = -2.5,
			title = "Boutique",
			subtitle = "Ouvrir la boutique",
			icon = "aeris/escape/shop_icon.png",
			iconSize = 62,
			hasAlert = function() return Aeris.Rewards:HasPending() end,
			click = function()
				vFrame:Close()
				Aeris:OpenMainFrame("shop")
			end
		},
		{
			slot = -1.5,
			title = "Nouveautés",
			subtitle = getNewsText(iNew),
			icon = "aeris/titlescreen/megaphone.png",
			iconSize = 36,
			hasAlert = function() return iNew > 0 end,
			click = function()
				vFrame:Close()
				Aeris.Devlog:OpenMenu()
			end
		},
		{
			slot = -0.5,
			title = "Discord",
			subtitle = CFG.DiscordURL,
			icon = "aeris/discord.png",
			iconSize = 40,
			click = function() gui.OpenURL(CFG.DiscordInvite) end
		},
		{
			slot = 0.5,
			title = "Reprendre",
			subtitle = "Continuer l'aventure",
			icon = "aeris/escape/resume.png",
			iconSize = 50,
			isMain = true,
			click = function() vFrame:Close() end
		},
		{
			slot = 1.5,
			title = "Paramètres",
			subtitle = "Touches, son, caméra…",
			icon = "aeris/phone/icons/settings.png",
			iconSize = 36,
			click = function()
				vFrame:Close()
				Aeris.Settings:OpenMenu()
			end
		}
	}

	if Aeris.Unstuck and Aeris.Unstuck.Request then
		tActions[#tActions + 1] = {
			slot = 2.5,
			title = "Bloqué ?",
			subtitle = "Se dégager d'un décor",
			icon = "aeris/phone/icons/undo.png",
			iconSize = 34,
			click = function()
				vFrame:Close()
				Aeris.Unstuck:Request()
			end
		}
	end

	return tActions
end

local function addFocusable(vFrame, iW, iH, fnClick)
	local vButton = vFrame:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(iW, iH)
	vButton:SetAlpha(0)
	vButton.flFocus = 0
	vButton.DoClick = fnClick
	vButton.OnCursorEntered = function(self) vFrame.vFocus = self end
	vButton.OnKeyCodePressed = function(_, iKey) vFrame:OnKeyCodePressed(iKey) end
	vFrame.tButtons[#vFrame.tButtons + 1] = vButton

	return vButton
end

local function updateFocus(vButton, vFrame)
	local flGoal = vFrame.vFocus == vButton and 1 or 0
	vButton.flFocus = Lerp(math.min(1, RealFrameTime() * ANIM.focusSpeed), vButton.flFocus, flGoal)
end

local function paintActionBack(tAction, w, h, flFocus)
	if not tAction.isMain then RNDX.DrawMaterial(h / 2, 0, 0, w, h, COLORS.Glass, MAT_RIGHT) end

	local flOld = PushAlpha(tAction.isMain and 1 or flFocus)
	RNDX.DrawShadows(h / 2, 0, U(4), w, h, COLORS.Shadow, U(10 + 8 * flFocus), U(24))
	RNDX.Draw(h / 2, 0, 0, w, h, color_white)
	surface.SetAlphaMultiplier(flOld)

	flOld = PushAlpha(flFocus)
	RNDX.DrawOutlined(h / 2, 0, 0, w, h, COLORS.Brand, U(4))
	surface.SetAlphaMultiplier(flOld)
end

local function paintActionIcon(tAction, w, h, flFocus)
	local iX, iY = w - h / 2, h / 2
	local flActive = tAction.isMain and 1 or flFocus
	local iSize = U(tAction.iconSize) * (1 + 0.1 * flFocus)

	RNDX.DrawCircle(iX, iY, h - U(12), color_white:Lerp(COLORS.Brand, flActive))
	RNDX.DrawMaterial(0, iX - iSize / 2, iY - iSize / 2, iSize, iSize, COLORS.Brand:Lerp(color_white, flActive),
		Argon:Material(tAction.icon))
end

local function paintAction(tAction, w, h, flFocus)
	local flActive = tAction.isMain and 1 or flFocus
	local iTextX = w - h - U(10)
	local bOld = DisableClipping(true)
	paintActionBack(tAction, w, h, flFocus)
	paintActionIcon(tAction, w, h, flFocus)
	DisableClipping(bOld)

	Text(tAction.title, tAction.isMain and 42 or 27, "Bold", iTextX, h / 2 - U(tAction.isMain and 14 or 11),
		color_white:Lerp(COLORS.Ink, flActive), TEXT_ALIGN_RIGHT)
	Text(tAction.subtitle, tAction.isMain and 21 or 20, "Medium", iTextX, h / 2 + U(tAction.isMain and 23 or 16),
		COLORS.Muted:Lerp(COLORS.Soft, flActive), TEXT_ALIGN_RIGHT)

	if tAction.hasAlert and tAction.hasAlert() then Aeris:DrawAlertBadge(w - U(10), U(10)) end
end

local function addAction(vFrame, tAction)
	local iW, iH = U(tAction.isMain and MAIN_W or ACTION_W), U(tAction.isMain and MAIN_H or ACTION_H)
	local vButton = addFocusable(vFrame, iW, iH, tAction.click)
	vButton.flAngle = tAction.slot * CFG.ActionStep
	vButton.Think = function(self)
		updateFocus(self, vFrame)

		local flShow = Progress(vFrame.flOpenTime, ANIM.fanDelay, ANIM.fan)
		local iX, iY = Escape.OrbitPoint(self.flAngle * math.ease.OutBack(flShow), -1)
		self:SetPos(iX - iW + iH / 2, iY - iH / 2)
		self:SetAlpha(255 * math.min(flShow * 2, 1))
	end
	vButton.Paint = function(self, w, h)
		paintAction(tAction, w, h, self.flFocus)

		return true
	end

	if not tAction.isMain then return end

	vFrame.vFocus, vFrame.vMain = vButton, vButton
end

local function addPill(vFrame, tPill)
	local vButton = addFocusable(vFrame, U(PILL_W), U(PILL_H), tPill.click)
	vButton:SetPos(X(tPill.x), Y(tPill.y))
	vButton:AlphaTo(255, ANIM.side, ANIM.sideDelay)
	vButton.Think = function(self) updateFocus(self, vFrame) end
	vButton.Paint = function(self, w, h)
		local cActive = tPill.color or color_white
		local cText = color_white:Lerp(tPill.color and color_white or COLORS.Ink, self.flFocus)
		local iIcon = U(tPill.iconSize)
		RNDX.Draw(h / 2, 0, 0, w, h, COLORS.Glass:Lerp(cActive, self.flFocus))
		RNDX.DrawMaterial(0, U(34) - iIcon / 2, (h - iIcon) / 2, iIcon, iIcon, cText, Argon:Material(tPill.icon))
		Text(tPill.getLabel and tPill.getLabel() or tPill.label, 21, "SemiBold", U(62), h / 2, cText)

		return true
	end
end

local function addSurnom(vFrame)
	if LocalPlayer():GetCharacterType() ~= "pokemon" then return end

	addPill(vFrame, {
		x = CFG.Disc.x - PILL_W / 2,
		y = 956,
		icon = "aeris/phone/icons/edit.png",
		iconSize = 26,
		getLabel = function() return LocalPlayer():GetSurnom() ~= "" and "Modifier mon surnom" or "Choisir un surnom" end,
		click = function()
			vFrame:Close()
			Aeris.Surnom:OpenMenu()
		end
	})
end

local function addSystem(vFrame)
	addPill(vFrame, {
		x = 96,
		y = 874,
		label = "Menu Garry's Mod",
		icon = "aeris/phone/icons/keypad.png",
		iconSize = 28,
		click = function()
			vFrame:Remove()
			gui.ActivateGameUI()
		end
	})
	addPill(vFrame, {
		x = 96,
		y = 942,
		label = "Se déconnecter",
		icon = "aeris/escape/disconnect_icon.png",
		iconSize = 52,
		color = COLORS.Danger,
		click = askDisconnect
	})
end

local function addClose(vFrame)
	local vClose = vFrame:Add("Aeris:Button")
	vClose:SetText("")
	vClose:SetSize(U(62), U(62))
	vClose:SetPos(X(1770), Y(72))
	vClose.ClickSound = false
	vClose.flHover = 0
	vClose.OnKeyCodePressed = function(_, iKey) vFrame:OnKeyCodePressed(iKey) end
	vClose.Paint = function(self, w, h)
		self.flHover = Lerp(math.min(1, RealFrameTime() * ANIM.focusSpeed), self.flHover, self:IsHovered() and 1 or 0)
		RNDX.DrawCircle(w / 2, h / 2, h, COLORS.Glass:Lerp(color_white, self.flHover))
		RNDX.DrawMaterial(0, w / 2 - U(14), h / 2 - U(14), U(28), U(28), color_white:Lerp(COLORS.Danger, self.flHover),
			Argon:Material("aeris/phone/icons/close.png"))

		return true
	end
	vClose.DoClick = function() vFrame:Close() end
end

local function moveFocus(vFrame, iStep)
	local tButtons = vFrame.tButtons
	local iIndex = table.KeyFromValue(tButtons, vFrame.vFocus)
	vFrame.vFocus = tButtons[(iIndex - 1 + iStep) % #tButtons + 1]
	Aeris:PlaySound("common_select", 0.4)
end

local function onKey(vFrame, iKey)
	if vFrame.bClosing then return end

	if CONFIRM_KEYS[iKey] then
		vFrame.vFocus:DoClickInternal()
		vFrame.vFocus:DoClick()
		return
	end

	local iStep = MOVE_KEYS[iKey]
	if not iStep then return end

	local bBack = iKey == KEY_TAB and input.IsShiftDown()
	moveFocus(vFrame, bBack and -iStep or iStep)
end

local function closeFrame(vFrame)
	if vFrame.bClosing then return end

	vFrame.bClosing = true
	vFrame:SetMouseInputEnabled(false)
	vFrame:SetKeyboardInputEnabled(false)
	vFrame:AlphaTo(0, ANIM.fade, 0, function()
		if IsValid(vFrame) then vFrame:Remove() end
	end)
end

local function thinkFrame(vFrame)
	vFrame.flOpenTime = vFrame.flOpenTime + RealFrameTime()
	Escape.Scene:Refresh()

	local flGoal = vFrame.vFocus.flAngle
	Escape.Scene.bSatellite = flGoal ~= nil
	if flGoal then
		local flStep = math.min(1, RealFrameTime() * ANIM.satelliteSpeed)
		Escape.Scene.flSatellite = Lerp(flStep, Escape.Scene.flSatellite, flGoal)
	end

	local bEscape = input.IsKeyDown(KEY_ESCAPE)
	local bPressed = bEscape and not vFrame.bEscapeHeld
	vFrame.bEscapeHeld = bEscape
	if not bPressed or IsValid(Aeris.Modals.vMainMenu) then return end

	vFrame:Close()
	gui.HideGameUI()
end

function Escape:OpenMenu()
	if IsValid(self.vMainFrame) then self.vMainFrame:Remove() end
	if not Argon.RNDX then return end
	if Aeris.Chatbox and IsValid(Aeris.Chatbox.vFrame) then return end

	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:MakePopup()
	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, ANIM.fade)
	vFrame.tButtons = {}
	vFrame.flOpenTime = 0
	vFrame.bEscapeHeld = true
	vFrame.Close = closeFrame
	vFrame.Think = thinkFrame
	vFrame.OnKeyCodePressed = onKey
	vFrame.OnRemove = function() self.Character:Remove() end
	vFrame.Paint = function(panel, w, h)
		self.Scene:Paint(w, h, panel.flOpenTime, panel:GetAlpha() / 255)
	end
	self.vMainFrame = vFrame

	self.Scene:Open()
	for _, tAction in ipairs(getActions(vFrame)) do addAction(vFrame, tAction) end
	addSurnom(vFrame)
	addSystem(vFrame)
	addClose(vFrame)
	vFrame.vMain:MoveToFront()
end

hook.Add("OnPauseMenuShow", "Aeris.Escape:OnPauseMenuShow", function()
	if IsValid(Aeris.Settings.Menu) or IsValid(Escape.vMainFrame) then return false end

	Escape:OpenMenu()

	return false
end)

