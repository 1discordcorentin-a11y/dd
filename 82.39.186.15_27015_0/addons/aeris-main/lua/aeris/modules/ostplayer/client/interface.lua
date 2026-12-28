-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ostplayer/client/interface.lua
local function FormatTime(flSec)
	flSec = math.max(0, math.floor(flSec or 0))
	return string.format("%02d:%02d", math.floor(flSec / 60), flSec % 60)
end

Aeris.Musique.TrackDurations = Aeris.Musique.TrackDurations or {}

local tDurationQueue = {}
local bDurationFetching = false

local function FormatTrackDuration(sPath)
	local flDur = Aeris.Musique.TrackDurations[sPath]
	if not flDur or flDur <= 0 then return "--:--" end
	return FormatTime(flDur)
end

local function ProcessDurationQueue()
	if bDurationFetching or #tDurationQueue == 0 then return end

	bDurationFetching = true
	local sPath = table.remove(tDurationQueue, 1)

	if Aeris.Musique.TrackDurations[sPath] then
		bDurationFetching = false
		ProcessDurationQueue()
		return
	end

	sound.PlayFile("sound/" .. sPath, "noplay", function(ch)
		if IsValid(ch) then
			local flLen = ch:GetLength()
			if flLen and flLen > 0 then
				Aeris.Musique.TrackDurations[sPath] = flLen
			end
			ch:Stop()
		end

		bDurationFetching = false
		ProcessDurationQueue()
	end)
end

local function PrefetchTrackDurations(tTracks)
	for _, tTrack in ipairs(tTracks) do
		local sPath = tTrack.path
		if Aeris.Musique.TrackDurations[sPath] then continue end

		local bQueued = false
		for _, sQueued in ipairs(tDurationQueue) do
			if sQueued == sPath then
				bQueued = true
				break
			end
		end

		if not bQueued then
			tDurationQueue[#tDurationQueue + 1] = sPath
		end
	end

	ProcessDurationQueue()
end

local function GetChannel()
	Aeris.Musique.channels = Aeris.Musique.channels or {}
	return Aeris.Musique.channels[LocalPlayer():SteamID64()]
end

local function GetTrackDisplayDuration(sPath)
	local sPlaying = Aeris.Musique.selectedMusic and string.gsub(Aeris.Musique.selectedMusic, "^sound/", "") or nil
	if sPlaying == sPath then
		local ch = GetChannel()
		if IsValid(ch) then
			local flLen = ch:GetLength()
			if flLen and flLen > 0 then
				Aeris.Musique.TrackDurations[sPath] = flLen
				return FormatTime(flLen)
			end
		end
	end

	return FormatTrackDuration(sPath)
end

local function GetRadiusMax()
	return Aeris.Musique.RadiusMax or Aeris.Musique.DistanceMax or 2000
end

local function GetPlayRadius()
	return math.floor((Aeris.Musique.RadiusFrac or 0.3) * GetRadiusMax())
end

local function SetupScrollBar(vBar, RNDX)
	vBar:SetWide(RY(8))
	vBar:SetHideButtons(true)
	vBar:DockMargin(RY(4), RY(8), RY(4), RY(8))

	vBar.Paint = function(_, w, h)
		RNDX.Draw(RY(20), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1))
	end

	vBar.btnGrip.Paint = function(_, w, h)
		RNDX.Draw(RY(20), 0, 0, w, h, Aeris:Color(30, 92, 212))
	end
end

local function FitLabel(sLabel, sFont, iMaxWidth)
	if Argon:GetTextWidth(sLabel, sFont) <= iMaxWidth then return sLabel end

	local iLength = utf8.len(sLabel) or #sLabel
	while iLength > 1 and Argon:GetTextWidth(utf8.sub(sLabel, 1, iLength) .. "...", sFont) > iMaxWidth do
		iLength = iLength - 1
	end

	return utf8.sub(sLabel, 1, iLength) .. "..."
end

local function MakeSlider(vParent, iInitial, fnOnChange, bShowGrip)
	local value         = math.Clamp(tonumber(iInitial) or 0, 0, 1)
	local displayValue  = value
	local bDrag         = false
	local iTrackY       = RY(0)
	local iTrackH       = RY(11)

	local vSlider = vParent:Add("DPanel")
	vSlider:SetTall(RY(22))
	vSlider:SetPaintBackground(false)

	vSlider.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		RNDX.Draw(RY(13), 0, iTrackY, w, iTrackH, Aeris:Color(215, 228, 247))
		RNDX.Draw(RY(13), 0, iTrackY, w * displayValue, iTrackH, Aeris:Color(22, 124, 250))

		if bShowGrip then
			local iGrip = RY(22)
			local iX = math.Clamp(w * displayValue - iGrip / 2, 0, w - iGrip)
			local old = DisableClipping(true)
			RNDX.DrawCircle(iX + iGrip / 2, iTrackY + iTrackH / 2, iGrip, Aeris:Color(22, 124, 250))
			DisableClipping(old)
		end
	end

	local function setFromMouse(self)
		local w = self:GetWide()
		local mx = select(1, self:ScreenToLocal(gui.MousePos()))
		value = math.Clamp(mx / w, 0, 1)
		displayValue = value
		if fnOnChange then fnOnChange(value) end
	end

	function vSlider:OnMousePressed()
		self:MouseCapture(true)
		bDrag = true
		setFromMouse(self)
		return true
	end

	function vSlider:OnMouseReleased()
		self:MouseCapture(false)
		bDrag = false
		return true
	end

	function vSlider:Think()
		if bDrag then
			setFromMouse(self)
			return
		end
		displayValue = Lerp(FrameTime() * 14, displayValue, value)
	end

	local tAPI = {
		GetValue = function() return value end,
		SetValue = function(v)
			value = math.Clamp(tonumber(v) or value, 0, 1)
			if fnOnChange then fnOnChange(value) end
		end,
		SetProgress = function(v)
			value = math.Clamp(tonumber(v) or value, 0, 1)
		end,
	}

	return vSlider, tAPI
end

local tCategories = {
	{
		label = "Combat",
		icon  = "aeris/ostplayer/combats.png",
		icon_color = Aeris:Color(255, 66, 66),
		folder = "combat",
	},
	{
		label = "Basique",
		icon  = "aeris/ostplayer/basique.png",
		icon_color = Aeris:Color(70, 173, 54),
		folder = "basique",
	},
	{
		label = "Triste",
		icon  = "aeris/ostplayer/triste.png",
		icon_color = Aeris:Color(23, 108, 246),
		folder = "triste",
	},
}

local function GetCategoryLabel(sFolder)
	for _, tCat in ipairs(tCategories) do
		if tCat.folder == sFolder then return tCat.label end
	end
	return sFolder
end

local function EaseOutCubic(fl)
	return 1 - (1 - fl) ^ 3
end

local function EaseOutQuart(fl)
	return 1 - (1 - fl) ^ 4
end

local function GetAnimProgress(flElapsed, flDuration, flDelay)
	if flElapsed <= flDelay then return 0 end
	return math.Clamp(EaseOutCubic((flElapsed - flDelay) / flDuration), 0, 1)
end

local function SetupDockAnim(vPanel, vFrame, flDuration, flDelay, iSlideY)
	local mL, mT, mR, mB = vPanel:GetDockMargin()
	vPanel.flOpen    = 0
	vPanel.flTabTime = nil
	vPanel.iAnimSlideY = iSlideY or RY(24)
	vPanel:SetAlpha(0)

	local function getTarget()
		if vPanel.flTabTime ~= nil then
			local fl = math.Clamp(vPanel.flTabTime / flDuration, 0, 1)
			vPanel.flTabTime = vPanel.flTabTime + FrameTime()
			if vPanel.flTabTime >= flDuration then vPanel.flTabTime = nil end
			return fl
		end
		return GetAnimProgress(vFrame.flOpenTime or 0, flDuration, flDelay)
	end

	local fnOldThink = vPanel.Think
	vPanel.Think = function(self)
		if fnOldThink then fnOldThink(self) end
		if not IsValid(vFrame) or vFrame.bClosing then return end

		local flTarget = getTarget()
		self.flOpen = Lerp(FrameTime() * 12, self.flOpen, flTarget)
		local flEase = EaseOutQuart(self.flOpen)
		self:DockMargin(mL, mT + self.iAnimSlideY * (1 - flEase), mR, mB)
		self:SetAlpha(255 * self.flOpen)
	end

	function vPanel:ReplayAnim()
		self.flOpen    = 0
		self.flTabTime = 0
		self:SetAlpha(0)
	end
end

local function SetupPosAnim(vPanel, vFrame, flDuration, flDelay, iSlideY)
	local iBaseX, iBaseY = vPanel:GetPos()
	vPanel.flOpen    = 0
	vPanel.flTabTime = nil
	vPanel.iAnimSlideY = iSlideY or RY(20)
	vPanel:SetAlpha(0)

	local function getTarget()
		if vPanel.flTabTime ~= nil then
			local fl = math.Clamp(vPanel.flTabTime / flDuration, 0, 1)
			vPanel.flTabTime = vPanel.flTabTime + FrameTime()
			if vPanel.flTabTime >= flDuration then vPanel.flTabTime = nil end
			return fl
		end
		return GetAnimProgress(vFrame.flOpenTime or 0, flDuration, flDelay)
	end

	vPanel.Think = function(self)
		if not IsValid(vFrame) or vFrame.bClosing then return end

		local flTarget = getTarget()
		self.flOpen = Lerp(FrameTime() * 12, self.flOpen, flTarget)
		local flEase = EaseOutQuart(self.flOpen)
		self:SetPos(iBaseX, iBaseY + self.iAnimSlideY * (1 - flEase))
		self:SetAlpha(255 * self.flOpen)
	end

	function vPanel:ReplayAnim()
		self.flOpen    = 0
		self.flTabTime = 0
		self:SetAlpha(0)
	end
end

function Aeris.Musique:OpenMenu()
	local RNDX = Argon.RNDX

	if IsValid(self.vMainMenu) then
		if self.vMainMenu.bClosing then return end
		self.vMainMenu:Remove()
		self.vMainMenu = nil
	end

	self.Volume       = self.Volume or 0.5
	self.RadiusFrac   = self.RadiusFrac or 0.35
	self.RadiusMax    = self.RadiusMax or GetRadiusMax()
	self.PlayMode     = self.PlayMode or "local"
	self.PlayModeInt  = self.PlayModeInt or 0
	self.CurrentCategory = self.CurrentCategory or "combat"

	local cdNet = 0
	local sSearch = ""
	local sSelectedFolder = self.CurrentCategory
	local tCategoryBtns = {}
	local fnRefreshList
	local fnRefreshNowPlaying
	local vProgressSlider
	local tProgressAPI
	local vVolumeLabel
	local vRangeLabel

	local vFrame = vgui.Create("Aeris:Frame")
	local iFrameW, iFrameH = math.min(RY(1632), ScrW() * 0.95), RY(892)
	vFrame.iBaseW = iFrameW
	vFrame.iBaseH = iFrameH
	vFrame.iOpenAnim = 0
	vFrame.flOpenTime = 0
	vFrame.bClosing = false
	vFrame:SetSize(iFrameW * 0.92, iFrameH * 0.92)
	vFrame:Center()
	vFrame:MakePopup()
	vFrame:RequestFocus()
	self.vMainMenu = vFrame

	local cvar = GetConVar and GetConVar("aeris_music_menu_key")
	local iMenuKey = (cvar and cvar:GetInt()) or KEY_N
	local cdKey = 0

	vFrame.OnKeyCodePressed = function(_, key)
		if cdKey > CurTime() then return end
		cdKey = CurTime() + 0.3
		if key == iMenuKey then
			Aeris.Musique:CloseMenu()
		end
	end

	vFrame.Paint = function(_, w, h)
		RNDX.Draw(RY(34), 0, 0, w, h, color_white)

		RNDX.Draw(RY(14), RY(45), RY(24), RY(15), RY(77), Aeris:Color(28, 184, 247))
		RNDX.DrawMaterial(RY(14), RY(45), RY(24), RY(15), RY(77), Aeris:Color(19, 113, 220), Argon:Material("vgui/gradient-d"))

		draw.SimpleText("OST PLAYER", Aeris:Font(50, "ExtraBold"), RY(45) + RY(30), RY(25), Aeris:Color(1, 7, 36), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Écoutez vos musiques préférées.", Aeris:Font(24, "Bold"), RY(45) + RY(30), RY(70), Aeris:Color(22, 119, 242), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	vFrame.PaintOver = function(_, w, h)
		RNDX.DrawOutlined(RY(34), 0, 0, w, h, Aeris:Color(33, 114, 241), RY(10))
	end

	local vClose = vFrame:Add("Aeris:Button")
	vClose:SetSize(RY(52), RY(52))
	vClose:SetPos(iFrameW - RY(35) - RY(52), RY(35))
	vClose:SetText("")
	vClose.BGColor = color_white
	vClose.Paint = function(self, w, h)
		local cTarget = self:IsHovered() and Aeris:Color(255, 235, 235) or color_white
		self.BGColor = self.BGColor:Lerp(cTarget, FrameTime() * 12)

		RNDX.DrawShadows(RY(13), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.25), RY(4), RY(8))
		RNDX.Draw(RY(13), 0, 0, w, h, self.BGColor)

		local cIcon = self:IsHovered() and Aeris:Color(228, 53, 46) or color_black
		RNDX.DrawMaterial(0, w / 2 - RY(16) / 2, h / 2 - RY(16) / 2, RY(16), RY(16), cIcon, Argon:Material("aeris/close_icon.png"))
	end
	vClose.ClickSound = false
	vClose.DoClick = function()
		Aeris.Musique:CloseMenu()
	end

	local vLeft = vFrame:Add("DPanel")
	vLeft:Dock(LEFT)
	vLeft:DockMargin(RY(10), RY(131), 0, RY(10))
	vLeft:SetWide(RY(358))
	vLeft.Paint = function(_, w, h)
		RNDX.Draw(RY(14), 0, 0, w, h, Aeris:Color(241, 245, 251))
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(3), RNDX.NO_TL)
	end
	SetupDockAnim(vLeft, vFrame, 0.35, 0.05, RY(28))

	local vList = vFrame:Add("DPanel")
	vList:Dock(LEFT)
	vList:DockMargin(RY(17), RY(131), 0, RY(90))
	vList:SetWide(iFrameW - RY(1085))
	vList.Paint = function(_, w, h)
		RNDX.Draw(RY(14), 0, 0, w, h, Aeris:Color(241, 245, 251))
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(3))
		draw.SimpleText("LISTE DES MORCEAUX", Aeris:Font(24, "ExtraBold"), RY(39), RY(35), Aeris:Color(1, 7, 36))
	end
	SetupDockAnim(vList, vFrame, 0.35, 0.12, RY(28))

	local vSearchWrap = vList:Add("DPanel")
	vSearchWrap:Dock(TOP)
	vSearchWrap:SetTall(RY(55))
	vSearchWrap:DockMargin(RY(25), RY(77), RY(27), RY(17))
	vSearchWrap:SetPaintBackground(false)
	vSearchWrap.Paint = function(_, w, h)
		RNDX.Draw(RY(16), 0, 0, w, h, Aeris:Color(240, 241, 247))
	end

	local vSearchEntry = vSearchWrap:Add("DTextEntry")
	vSearchEntry:Dock(FILL)
	vSearchEntry:DockMargin(RY(48), 0, RY(16), 0)
	vSearchEntry:SetFont(Aeris:Font(22, "Medium"))
	vSearchEntry:SetTextColor(Aeris:Color(103, 117, 152))
	vSearchEntry:SetHighlightColor(Aeris:Color(103, 117, 152))
	vSearchEntry:SetCursorColor(Aeris:Color(103, 117, 152))
	vSearchEntry:SetDrawBackground(false)
	vSearchEntry:SetDrawBorder(false)
	vSearchEntry:SetPlaceholderText("Rechercher une morceau...")
	vSearchEntry.OnChange = function(entry)
		sSearch = string.lower(entry:GetText() or "")
		if vList.ReplayAnim then vList:ReplayAnim() end
		fnRefreshList()
	end

	vSearchWrap.PaintOver = function(_, w, h)
		RNDX.DrawMaterial(0, RY(18), h / 2 - RY(10), RY(20), RY(20), Aeris:Color(103, 117, 152), Argon:Material("aeris/hdv/search.png"))
	end

	local vScroll = vList:Add("DScrollPanel")
	vScroll:Dock(FILL)
	vScroll:DockMargin(RY(25), 0, RY(20), RY(20))
	vScroll:SetPaintBackground(false)
	Aeris.SetupSmoothScroll(vScroll, vScroll:GetVBar(), { speed = 12, wheelStep = 80 })
	SetupScrollBar(vScroll:GetVBar(), RNDX)

	local vRight = vFrame:Add("DPanel")
	vRight:Dock(FILL)
	vRight:DockMargin(RY(15), RY(131), RY(41), RY(90))
	vRight:SetPaintBackground(false)
	SetupDockAnim(vRight, vFrame, 0.35, 0.18, RY(28))

	local vPlaying = vRight:Add("DPanel")
	vPlaying:Dock(TOP)
	vPlaying:SetTall(RY(355))
	vPlaying:DockMargin(0, 0, 0, RY(12))
	vPlaying.Paint = function(_, w, h)
		RNDX.Draw(RY(14), 0, 0, w, h, Aeris:Color(241, 245, 251))
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(3))
		draw.SimpleText("LECTURE EN COURS", Aeris:Font(22, "ExtraBold"), RY(39), RY(35), Aeris:Color(1, 7, 36))
	end

	local vCover = vPlaying:Add("DPanel")
	vCover:SetPos(RY(29), RY(76))
	vCover:SetSize(RY(163), RY(162))
	vCover.flPulse = 1
	vCover.Paint = function(_, w, h)
		local flPulse = Aeris.Musique.isPlaying and (1 + math.sin(CurTime() * 3) * 0.025) or 1
		local iw, ih = w * flPulse, h * flPulse
		local ox, oy = (w - iw) / 2, (h - ih) / 2
		RNDX.Draw(RY(16), ox, oy, iw, ih, Aeris:Color(217, 217, 217))
	end

	local vNowTitle = vPlaying:Add("DPanel")
	vNowTitle:SetPos(RY(212), RY(100))
	vNowTitle:SetSize(RY(400), RY(120))
	vNowTitle:SetPaintBackground(false)
	vNowTitle.flFade = 1
	vNowTitle.Paint = function(self, w, h)
		self.flFade = Lerp(FrameTime() * 10, self.flFade or 1, 1)
		local iAlpha = math.floor(255 * (self.flFade or 1))

		local sTitle = self.CurrentTrackLabel or "Aucune musique"
		local sCat   = self.CurrentCategoryLabel or "—"
		local ch     = GetChannel()
		local flDur  = (IsValid(ch) and ch:GetLength()) or 0
		local flTime = (IsValid(ch) and ch:GetTime()) or 0
		local sTime  = flDur > 0 and (FormatTime(flTime) .. " / " .. FormatTime(flDur)) or "00:00 / 00:00"

		draw.SimpleText(sTitle, Aeris:Font(24, "ExtraBold"), 0, 0, ColorAlpha(Aeris:Color(1, 7, 36), iAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Catégorie : " .. sCat, Aeris:Font(18, "ExtraBold"), 0, RY(38), ColorAlpha(Aeris:Color(1, 7, 36, 255 * 0.48), iAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(sTime, Aeris:Font(20, "ExtraBold"), 0, RY(68), ColorAlpha(Aeris:Color(1, 7, 36, 255 * 0.48), iAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	vProgressSlider, tProgressAPI = MakeSlider(vPlaying, 0, function(frac)
		if cdNet > CurTime() then return end
		local ch = GetChannel()
		if not IsValid(ch) then return end
		cdNet = CurTime() + 0.3
		local flDur = ch:GetLength()
		net.Start("Aeris:Music:Control")
		net.WriteString("Time")
		net.WriteFloat(flDur)
		net.WriteUInt(math.floor(frac * flDur), 16)
		net.SendToServer()
	end, true)

	vPlaying.PerformLayout = function(_, w, h)
		vProgressSlider:SetPos(RY(212), RY(200))
		vProgressSlider:SetSize(w - RY(240), RY(22))
	end

	local function makeControlBtn(vParent, x, y, w, h, fnPaint, fnClick, bPrimary)
		local vBtn = vParent:Add("Aeris:Button")
		vBtn:SetPos(x, y)
		vBtn:SetSize(w, h)
		vBtn:SetText("")
		vBtn.bPrimary = bPrimary
		vBtn.flHover = 0
		vBtn.iBaseX, vBtn.iBaseY = x, y
		vBtn.Paint = function(self, pw, ph)
			self.flHover = Lerp(FrameTime() * 14, self.flHover, self:IsHovered() and 1 or 0)
			local flScale = 1 + self.flHover * (self.bPrimary and 0.06 or 0.04)
			local iDrawW, iDrawH = pw * flScale, ph * flScale
			local iOx, iOy = (pw - iDrawW) / 2, (ph - iDrawH) / 2

			if self.bPrimary then
				RNDX.Draw(RY(32), iOx, iOy, iDrawW, iDrawH, Aeris:Color(9, 97, 249))
			else
				RNDX.Draw(RY(32), iOx, iOy, iDrawW, iDrawH, Aeris:Color(246, 248, 253))
				RNDX.DrawOutlined(RY(32), iOx, iOy, iDrawW, iDrawH, Aeris:Color(0, 0, 0, 255 * 0.1), RY(2))
			end
			if fnPaint then fnPaint(self, pw, ph) end
		end
		vBtn.DoClick = fnClick or function() end
		return vBtn
	end

	local function playTrack(tTrack, iIndex)
		if not tTrack then return end

		self.SelectedIndex = iIndex
		self.CurrentTrackLabel = tTrack.label
		self.CurrentCategoryLabel = GetCategoryLabel(sSelectedFolder)
		self.CurrentCategory = sSelectedFolder

		if tProgressAPI then tProgressAPI.SetProgress(0) end

		net.Start("Aeris:Music:Control")
		net.WriteString("Play")
		net.WriteString("sound/" .. tTrack.path)
		net.WriteUInt(GetPlayRadius(), 24)
		net.WriteUInt(self.PlayModeInt or 0, 2)
		net.SendToServer()

		fnRefreshList()
		if fnRefreshNowPlaying then fnRefreshNowPlaying() end
		if IsValid(vNowTitle) then vNowTitle.flFade = 0 end
	end

	local function getFilteredTracks()
		local tAll = (self.TracksByCategory and self.TracksByCategory[sSelectedFolder]) or {}
		if sSearch == "" then return tAll end

		local tOut = {}
		for _, tTrack in ipairs(tAll) do
			if string.find(string.lower(tTrack.label), sSearch, 1, true) then
				tOut[#tOut + 1] = tTrack
			end
		end
		return tOut
	end

	local function playRelative(iDelta)
		local tList = getFilteredTracks()
		if #tList == 0 then return end

		local iCur = self.SelectedIndex or 1
		local iNext = ((iCur - 1 + iDelta) % #tList) + 1
		playTrack(tList[iNext], iNext)
	end

	makeControlBtn(vPlaying, RY(29), RY(267), RY(112), RY(66), function(_, pw, ph)
		local mIcon = Argon:Material("aeris/ostplayer/shuffle.png")
		local iw, ih = RY(32), RY(32)
		RNDX.DrawMaterial(0, pw / 2 - iw / 2, ph / 2 - ih / 2, iw, ih, Aeris:Color(0, 7, 46), mIcon)
	end, function()
		local tList = getFilteredTracks()
		if #tList == 0 then return end
		local iTrack = math.random(#tList)
		playTrack(tList[iTrack], iTrack)
	end)

	makeControlBtn(vPlaying, RY(143), RY(267), RY(112), RY(66), function(_, pw, ph)
		local mIcon = Argon:Material("aeris/ostplayer/previous.png")
		local iw, ih = RY(32), RY(32)
		RNDX.DrawMaterial(0, pw / 2 - iw / 2, ph / 2 - ih / 2, iw, ih, Aeris:Color(0, 7, 46), mIcon)
	end, function() playRelative(-1) end)

	makeControlBtn(vPlaying, RY(261), RY(264), RY(114), RY(71), function(_, pw, ph)
		local mIcon = Aeris.Musique.isPlaying and Argon:Material("aeris/ostplayer/pause.png") or Argon:Material("aeris/ostplayer/play.png")
		local iw, ih = RY(32), RY(32)
		RNDX.DrawMaterial(0, pw / 2 - iw / 2, ph / 2 - ih / 2, iw, ih, color_white, mIcon)
	end, function()
		local ch = GetChannel()
		if not IsValid(ch) then return end
		net.Start("Aeris:Music:Control")
		net.WriteString("Pause")
		net.WriteFloat(ch:GetLength())
		net.WriteUInt(ch:GetTime(), 16)
		net.SendToServer()
	end, true)

	makeControlBtn(vPlaying, RY(381), RY(267), RY(112), RY(66), function(_, pw, ph)
		local mIcon = Argon:Material("aeris/ostplayer/next.png")
		local iw, ih = RY(32), RY(32)
		RNDX.DrawMaterial(0, pw / 2 - iw / 2, ph / 2 - ih / 2, iw, ih, Aeris:Color(0, 7, 46), mIcon)
	end, function() playRelative(1) end)

	makeControlBtn(vPlaying, RY(495), RY(267), RY(112), RY(66), function(_, pw, ph)
		local mIcon = Argon:Material("aeris/ostplayer/repeat.png")
		local iw, ih = RY(32), RY(32)
		RNDX.DrawMaterial(0, pw / 2 - iw / 2, ph / 2 - ih / 2, iw, ih, Aeris:Color(0, 7, 46), mIcon)
	end, function()
		local tList = getFilteredTracks()
		if #tList == 0 then return end
		local iCur = self.SelectedIndex or 1
		playTrack(tList[iCur], iCur)
	end)

	local vSettings = vRight:Add("DPanel")
	vSettings:Dock(FILL)
	vSettings.Paint = function(_, w, h)
		RNDX.Draw(RY(14), 0, 0, w, h, Aeris:Color(241, 245, 251))
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(3))
		draw.SimpleText("PARAMÈTRES", Aeris:Font(24, "ExtraBold"), RY(39), RY(35), Aeris:Color(1, 7, 36))
	end

	local function makeSettingRow(sLabel, sIcon, y, fnBuild)
		local vLabel = vSettings:Add("DPanel")
		vLabel:SetPos(RY(39), y)
		vLabel:SetSize(RY(200), RY(26))
		vLabel:SetPaintBackground(false)
		vLabel.Paint = function(_, w, h)
			local old = DisableClipping(true)
			RNDX.DrawMaterial(0, 0, h/2-RY(32)/2, RY(32), RY(32), Aeris:Color(0, 7, 46), Argon:Material(sIcon))
			draw.SimpleText(sLabel, Aeris:Font(20, "ExtraBold"), RY(32) + RY(8), h / 2, Aeris:Color(1, 7, 36), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			DisableClipping(old)
		end
		if fnBuild then fnBuild(y) end
	end

	makeSettingRow("Volume général", "aeris/ostplayer/volume.png", RY(90), function(y)
		local vSlider, tAPI = MakeSlider(vSettings, self.Volume or 0.5, function(frac)
			if cdNet > CurTime() then return end
			cdNet = CurTime() + 0.15
			self:SetVolume(frac)
			if IsValid(vVolumeLabel) then vVolumeLabel:InvalidateLayout(true) end
		end, true)

		vSlider:SetPos(RY(280), y + RY(5))
		vSlider:SetSize(RY(213), RY(22))

		vVolumeLabel = vSettings:Add("DPanel")
		vVolumeLabel:SetPos(RY(510), y)
		vVolumeLabel:SetSize(RY(49), RY(28))
		vVolumeLabel.Paint = function(_, w, h)
			RNDX.Draw(RY(10), 0, 0, w, h, Aeris:Color(234, 238, 248))
			draw.SimpleText(math.Round((Aeris.Musique.Volume or 0.5) * 100) .. "%", Aeris:Font(18, "ExtraBold"), w / 2, h / 2, Aeris:Color(1, 7, 36), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end)

	makeSettingRow("Portée sonore", "aeris/ostplayer/shuffle.png", RY(158), function(y)
		local vSlider = MakeSlider(vSettings, self.RadiusFrac or 0.35, function(frac)
			if cdNet > CurTime() then return end
			cdNet = CurTime() + 0.3
			self.RadiusFrac = frac
			if IsValid(vRangeLabel) then vRangeLabel:InvalidateLayout(true) end
			if self.PlayMode == "autour" or self.PlayMode == "tous" then
				net.Start("Aeris:Music:Control")
				net.WriteString("Range")
				net.WriteUInt(GetPlayRadius(), 16)
				net.SendToServer()
			end
		end, true)

		vSlider:SetPos(RY(280), y + RY(5))
		vSlider:SetSize(RY(213), RY(22))

		vRangeLabel = vSettings:Add("DPanel")
		vRangeLabel:SetPos(RY(510), y)
		vRangeLabel:SetSize(RY(49), RY(28))
		vRangeLabel.Paint = function(_, w, h)
			RNDX.Draw(RY(10), 0, 0, w, h, Aeris:Color(234, 238, 248))
			local iM = math.Round(GetPlayRadius() / 100)
			draw.SimpleText(iM .. "M", Aeris:Font(18, "ExtraBold"), w / 2, h / 2, Aeris:Color(1, 7, 36), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end)

	makeSettingRow("Mode de lecture", "aeris/ostplayer/mode.png", RY(226), function(y)
		local tModeBtns = {}

		local function makeModeBtn(sLabel, sMode, iMode, x)
			local vBtn = vSettings:Add("Aeris:Button")
			vBtn:SetPos(x, y-RY(10))
			vBtn:SetSize(RY(120), RY(54))
			vBtn:SetText("")
			vBtn.sMode = sMode
			vBtn.cBG = Aeris:Color(238, 242, 250)
			vBtn.cText = Aeris:Color(1, 7, 36)
			tModeBtns[#tModeBtns + 1] = vBtn

			vBtn.Paint = function(self, w, h)
				local bActive = Aeris.Musique.PlayMode == sMode
				local cTargetBG = bActive and Aeris:Color(1, 91, 250) or Aeris:Color(238, 242, 250)
				local cTargetText = bActive and color_white or Aeris:Color(1, 7, 36)
				self.cBG = self.cBG:Lerp(cTargetBG, FrameTime() * 12)
				self.cText = self.cText:Lerp(cTargetText, FrameTime() * 12)

				RNDX.Draw(RY(15), 0, 0, w, h, self.cBG)
				if not bActive then
					RNDX.DrawOutlined(RY(15), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(2))
				end
				draw.SimpleText(sLabel, Aeris:Font(18, "SemiBold"), w / 2, h / 2, self.cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			vBtn.DoClick = function()
				local ply = LocalPlayer()
				if sMode == "tous" and not Aeris:IsAdmin(ply) then return end
				if sMode == "autour" and ply:GetUserGroup() == "user" then return end
				if Aeris.Musique.PlayMode == sMode then return end

				Aeris.Musique.PlayMode = sMode
				Aeris.Musique.PlayModeInt = iMode
				self.PlayMode = sMode
				self.PlayModeInt = iMode

				local sPath = Aeris.Musique.selectedMusic
				local ch = Aeris.Musique.channels[ply:SteamID64()]
				if sPath and IsValid(ch) then
					net.Start("Aeris:Music:Control")
					net.WriteString("Play")
					net.WriteString(sPath)
					net.WriteUInt(GetPlayRadius(), 24)
					net.WriteUInt(iMode, 2)
					net.SendToServer()
				end

				for _, btn in ipairs(tModeBtns) do
					btn:InvalidateLayout(true)
				end
				if IsValid(vInfo) then vInfo:InvalidateLayout(true) end
			end
			return vBtn
		end

		makeModeBtn("LOCAL", "local", 0, RY(230))

		local ply = LocalPlayer()
		if IsValid(ply) and ply:GetUserGroup() ~= "user" then
			makeModeBtn("AUTOUR", "autour", 1, RY(360))
		end
		if IsValid(ply) and Aeris:IsAdmin(ply) then
			makeModeBtn("GLOBAL", "tous", 2, RY(490))
		end
	end)

	local vInfo = vFrame:Add("DPanel")
	vInfo:SetPos(RY(386), RY(817))
	vInfo:SetSize(iFrameW - RY(427), RY(49))
	vInfo.flInfoAlpha = 1
	vInfo.sInfoMsg = ""
	vInfo.Paint = function(self, w, h)
		RNDX.Draw(RY(12), 0, 0, w, h, Aeris:Color(238, 242, 250))
		RNDX.DrawOutlined(RY(12), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(1))

		RNDX.DrawCircle(RY(18) + RY(27) / 2, h / 2, RY(27), Aeris:Color(21, 116, 251))
		draw.SimpleText("i", Aeris:Font(21, "Bold"), RY(18) + RY(27) / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local sMsg = "En mode Local, seul vous entendez la musique."
		if Aeris.Musique.PlayMode == "autour" then
			sMsg = "En mode Autour, les joueurs proches de vous entendent la musique."
		elseif Aeris.Musique.PlayMode == "tous" then
			sMsg = "En mode Global, tous les joueurs du serveur entendent la musique."
		end

		if self.sInfoMsg ~= sMsg then
			self.flInfoAlpha = 0
			self.sInfoMsg = sMsg
		end
		self.flInfoAlpha = Lerp(FrameTime() * 10, self.flInfoAlpha, 1)

		local cMsg = ColorAlpha(Aeris:Color(21, 116, 251), 255 * self.flInfoAlpha)
		draw.SimpleText(sMsg, Aeris:Font(21, "SemiBold"), RY(61), h / 2, cMsg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	SetupPosAnim(vInfo, vFrame, 0.35, 0.24, RY(16))

	local function scanTracks()
		self.TracksByCategory = {}
		for _, tCategory in ipairs(tCategories) do
			local sFolder = tCategory.folder
			self.TracksByCategory[sFolder] = {}

			local files = file.Find("sound/aeris/music/" .. sFolder .. "/*", "GAME")
			for _, f in ipairs(files) do
				local fl = string.lower(f)
				if string.EndsWith(fl, ".mp3") or string.EndsWith(fl, ".wav") or string.EndsWith(fl, ".ogg") then
					table.insert(self.TracksByCategory[sFolder], {
						label = string.StripExtension(f),
						path  = "aeris/music/" .. sFolder .. "/" .. f,
					})
				end
			end

			local seen = {}
			local uniq = {}
			for _, t in ipairs(self.TracksByCategory[sFolder]) do
				if not seen[t.path] then
					seen[t.path] = true
					uniq[#uniq + 1] = t
				end
			end
			self.TracksByCategory[sFolder] = uniq
		end
	end

	fnRefreshList = function()
		vScroll:Clear()

		local tList = getFilteredTracks()

		for i, tTrack in ipairs(tList) do
			local vRow = vScroll:Add("Aeris:Button")
			vRow:Dock(TOP)
			vRow:DockMargin(0, 0, RY(12), RY(7))
			vRow:SetTall(RY(54))
			vRow:SetText("")
			vRow.track = tTrack
			vRow.index = i
			vRow.flAnim = 0
			vRow.flAnimDelay = (i - 1) * 0.045
			vRow.flListTime = CurTime()
			vRow:SetAlpha(0)

			vRow.Think = function(self)
				local flTarget = GetAnimProgress(CurTime() - self.flListTime, 0.28, self.flAnimDelay)
				self.flAnim = Lerp(FrameTime() * 14, self.flAnim, flTarget)
				self:SetAlpha(255 * EaseOutQuart(self.flAnim))
			end

			vRow.Paint = function(self, w, h)
				local sPlayingPath = Aeris.Musique.selectedMusic and string.gsub(Aeris.Musique.selectedMusic, "^sound/", "") or nil
				local bActive = (Aeris.Musique.SelectedIndex == self.index)
					or (sPlayingPath and self.track.path == sPlayingPath)
				local cBg     = bActive and Aeris:Color(212, 229, 252) or Aeris:Color(247, 249, 253)
				local cTitle  = bActive and Aeris:Color(46, 143, 250) or Aeris:Color(0, 7, 46)
				local cDur    = bActive and Aeris:Color(46, 143, 250) or Aeris:Color(130, 141, 174)
				local cPlayBg = bActive and Aeris:Color(46, 143, 250) or Aeris:Color(234, 238, 248)

				if not self.cBg then
					self.cBg, self.cTitle, self.cDur, self.cPlayBg = cBg, cTitle, cDur, cPlayBg
				end
				self.cBg = self.cBg:Lerp(cBg, FrameTime() * 12)
				self.cTitle = self.cTitle:Lerp(cTitle, FrameTime() * 12)
				self.cDur = self.cDur:Lerp(cDur, FrameTime() * 12)
				self.cPlayBg = self.cPlayBg:Lerp(cPlayBg, FrameTime() * 12)

				RNDX.Draw(RY(11), 0, 0, w, h, self.cBg)
				RNDX.DrawOutlined(RY(11), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(2))

				RNDX.DrawCircle(RY(13) + RY(34) / 2, h / 2, RY(34), self.cPlayBg)
				draw.SimpleText("▶", Aeris:Font(26, "Bold"), RY(13) + RY(34) / 2, h / 2, bActive and color_white or Aeris:Color(130, 141, 174), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				if self.iLabelWide ~= w then
					self.iLabelWide = w
					self.sLabel = FitLabel(self.track.label, Aeris:Font(22, "SemiBold"), w - RY(150))
				end
				draw.SimpleText(self.sLabel, Aeris:Font(22, "SemiBold"), RY(63), h / 2, self.cTitle, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				draw.SimpleText(GetTrackDisplayDuration(self.track.path), Aeris:Font(22, "Medium"), w - RY(16), h / 2, self.cDur, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end

			vRow.DoClick = function()
				playTrack(tTrack, i)
			end
		end

		PrefetchTrackDurations(tList)
	end

	fnRefreshNowPlaying = function()
		if IsValid(vNowTitle) then
			vNowTitle.CurrentTrackLabel = self.CurrentTrackLabel
			vNowTitle.CurrentCategoryLabel = self.CurrentCategoryLabel or GetCategoryLabel(sSelectedFolder)
		end
	end

	scanTracks()

	for iCategory, tCategory in ipairs(tCategories) do
		local vCategory = vLeft:Add("Aeris:Button")
		vCategory:Dock(TOP)
		vCategory:DockMargin(RY(32), iCategory == 1 and RY(50) or 0, RY(32), RY(24))
		vCategory:SetText("")
		vCategory:SetTall(RY(81))
		vCategory.sFolder = tCategory.folder
		vCategory.cBG = Aeris:Color(247, 249, 253)
		vCategory.cIconColor = tCategory.icon_color
		vCategory.cIconBG = Aeris:Color(221, 233, 251)
		vCategory.cText = Aeris:Color(0, 7, 46)
		vCategory.cCount = Aeris:Color(23, 108, 246)
		if sSelectedFolder == tCategory.folder then
			vCategory.cBG = Aeris:Color(23, 108, 246)
			vCategory.cIconColor = color_white
			vCategory.cIconBG = Aeris:Color(255, 255, 255, 255 * 0.16)
			vCategory.cText = color_white
			vCategory.cCount = color_white
		end
		tCategoryBtns[#tCategoryBtns + 1] = vCategory

		local iTrackCount = 0

		vCategory.Paint = function(self, w, h)
			local bSelected = sSelectedFolder == tCategory.folder
			local bHover    = self:IsHovered() and not bSelected

			local cTargetBG     = bSelected and Aeris:Color(23, 108, 246) or (bHover and Aeris:Color(235, 241, 252) or Aeris:Color(247, 249, 253))
			local cTargetIcon   = bSelected and color_white or tCategory.icon_color
			local cTargetIconBG = bSelected and Aeris:Color(255, 255, 255, 255 * 0.16) or Aeris:Color(221, 233, 251)
			local cTargetText   = bSelected and color_white or Aeris:Color(0, 7, 46)
			local cTargetCount  = bSelected and color_white or Aeris:Color(23, 108, 246)

			self.cBG = self.cBG:Lerp(cTargetBG, FrameTime() * 12)
			self.cIconColor = self.cIconColor:Lerp(cTargetIcon, FrameTime() * 12)
			self.cIconBG = self.cIconBG:Lerp(cTargetIconBG, FrameTime() * 12)
			self.cText = self.cText:Lerp(cTargetText, FrameTime() * 12)
			self.cCount = self.cCount:Lerp(cTargetCount, FrameTime() * 12)

			iTrackCount = #(Aeris.Musique.TracksByCategory and Aeris.Musique.TracksByCategory[tCategory.folder] or {})

			RNDX.Draw(RY(16), 0, 0, w, h, self.cBG)
			RNDX.DrawOutlined(RY(16), 0, 0, w, h, Aeris:Color(0, 0, 0, 255 * 0.1), RY(2))

			RNDX.DrawCircle(RY(17) + RY(47) / 2, h / 2, RY(47), self.cIconBG)
			RNDX.DrawMaterial(0, RY(17), h / 2 - RY(47) / 2, RY(47), RY(47), self.cIconColor, Argon:Material(tCategory.icon))

			draw.SimpleText(tCategory.label:upper(), Aeris:Font(24, "ExtraBold"), RY(84), h / 2, self.cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			RNDX.DrawCircle(w - RY(21) - RY(32) / 2, h / 2, RY(32), self.cIconBG)
			draw.SimpleText(iTrackCount, Aeris:Font(20, "ExtraBold"), w - RY(21) - RY(32) / 2, h / 2, self.cCount, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		vCategory.DoClick = function()
			if sSelectedFolder == tCategory.folder then return end
			sSelectedFolder = tCategory.folder
			self.CurrentCategory = tCategory.folder
			self.SelectedIndex = nil
			if vList.ReplayAnim then vList:ReplayAnim() end
			fnRefreshList()
		end
	end

	fnRefreshList()
	fnRefreshNowPlaying()

	vFrame.Think = function(s)
		if not s.bClosing then
			s.flOpenTime = s.flOpenTime + FrameTime()
			if s.iOpenAnim < 1 then
				s.iOpenAnim = math.min(1, s.iOpenAnim + FrameTime() * 8)
				local flScale = Lerp(EaseOutCubic(s.iOpenAnim), 0.92, 1)
				s:SetSize(s.iBaseW * flScale, s.iBaseH * flScale)
				s:Center()
			end
		end

		local ch = GetChannel()
		if IsValid(ch) then
			local flDur = ch:GetLength() or 0
			if flDur > 0 then
				local flTime = ch:GetTime() or 0
				if tProgressAPI then
					tProgressAPI.SetProgress(flTime / flDur)
				end
			end
		end

		if IsValid(vNowTitle) then
			vNowTitle:InvalidateLayout(true)
		end
	end
end

function Aeris.Musique:CloseMenu()
	if not IsValid(self.vMainMenu) then return end
	if self.vMainMenu.bClosing then return end

	local vFrame = self.vMainMenu
	vFrame.bClosing = true
	vFrame.flCloseTime = CurTime()

	local iFrameW = vFrame.iBaseW or RY(1632)
	local iFrameH = vFrame.iBaseH or RY(892)
	local fnOldThink = vFrame.Think

	vFrame.Think = function(s)
		if fnOldThink and not s.bClosing then fnOldThink(s) end

		local fl = math.Clamp((CurTime() - s.flCloseTime) / 0.22, 0, 1)
		local flScale = Lerp(EaseOutCubic(1 - fl), 0.92, 1)
		s:SetSize(iFrameW * flScale, iFrameH * flScale)
		s:Center()
		s:SetAlpha(255 * (1 - fl))

		if fl >= 1 then
			s:Remove()
			if Aeris.Musique.vMainMenu == s then
				Aeris.Musique.vMainMenu = nil
			end
		end
	end
end

function Aeris.Musique:IsMenuOpen()
	return IsValid(self.vMainMenu)
end
