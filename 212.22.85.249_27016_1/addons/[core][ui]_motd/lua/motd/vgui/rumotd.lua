-- oink.industries
-- lua source: addons/[core][ui]_motd/lua/motd/vgui/rumotd.lua
---@class RuMotd : PANEL, EditablePanel
---
---@field canvas CLibLego
---
---@field header CLibLego
---@field logo DImage
---@field hostName DLabel
---@field html DHTML
---
---@field skip DButton
---
---@field footer CLibLego
---@field volumeSlider DNumSlider
---@field nextTrack DImageButton
---@field fftBars RuMotdFftBars
---
---@field soundChannel? IGModAudioChannel
local PANEL = {}

local FLAG_SPRAY_MATERIAL = Material("rus/ru_flag_spray.png", "smooth")

local COLOR_ORANGE = Color(255, 180, 20) --[[@as Color]]

local CLOSE_DURATION = 1

local CLICK_SOUNDS = {
	"buttons/button1.wav",
	"buttons/button2.wav",
	"buttons/button3.wav",
	"buttons/button4.wav",
	"buttons/button5.wav",
	"buttons/button6.wav",
	"buttons/button8.wav",
	"buttons/button9.wav",
	"buttons/button10.wav",
	"buttons/button11.wav",
	"buttons/button14.wav",
	"buttons/button15.wav",
	"buttons/button16.wav",
	"buttons/button17.wav",
	"buttons/button18.wav",
	"buttons/button19.wav",
	"buttons/button24.wav",
	"buttons/bell1.wav",
	"buttons/blip1.wav",
	"buttons/blip2.wav",
	"buttons/weapon_cant_buy.wav",
}

function PANEL:Close()
	self:SetMouseInputEnabled(false)

	self.html:QueueJavascript(([[
		document.body.style.transition = "opacity %fs";
		document.body.style.opacity = "0";
	]]):format(CLOSE_DURATION))

	self:AlphaTo(0, CLOSE_DURATION, 0, function()
		self:Remove()
	end)

	hook.Remove("OnPauseMenuShow", self)
end

---@protected
function PANEL:PerformLayout(w)
	self:DockPadding(ScreenScale(10), ScreenScale(10), ScreenScale(10), ScreenScale(10))

	self.canvas.Spacing = ScreenScaleH(8)
	self.header.Spacing = ScreenScale(8)
	self.footer.Spacing = ScreenScale(2)

	local hostNameFontTall = math.max(36, ScreenScaleH(18))
	local hostNameFont = surface.QuickFont("Roboto", hostNameFontTall)

	self.hostName:SetFont(hostNameFont)

	self.canvas.ElementStateByKey.header.Length = hostNameFontTall * 1.5

	self
		.canvas
		.ElementStateByKey
		.skip
		.Rules--[[@cast -?]]
		.Pos--[[@cast -?]]
		.W = w / 6

	self.volumeSlider:GetTextArea():SetFont(surface.QuickFont("Roboto", math.max(16, ScreenScaleH(8))))
	self
		.volumeSlider
		.Label--[[@as DLabel]]
		:SetFont(surface.QuickFont("Roboto", math.max(16, ScreenScaleH(8))))

	local buttonsTall = math.max(28, ScreenScaleH(14))
	local buttonsFont = surface.QuickFont("Roboto", math.max(20, ScreenScaleH(10)))

	for _, button in ipairs({ self.skip }) do
		---@cast button DButton

		button:SetFont(buttonsFont)
		button:SetTall(buttonsTall)
	end
end

function PANEL:PlaySound()
	self.volumeSlider:Show()
	self.fftBars:Show()

	if Motd.motd_sound_volume:GetFloat() <= 0 then
		return
	end

	if IsValid(self.soundChannel) then
		---@cast self.soundChannel -?

		self.soundChannel:Stop()
	end

	local snd = ("sound/rus/welcome/%d.mp3"):format(math.random(68))

	sound.PlayFile(snd, "mono noplay noblock", function(chan)
		if not IsValid(chan) then
			return
		end

		if not IsValid(self) then
			return chan:Stop()
		end

		chan:SetVolume(Motd.motd_sound_volume:GetFloat())

		local function tryToPlay()
			if not IsValid(chan) then
				return
			end

			if system.HasFocus() then
				return chan:Play()
			end

			timer.Simple(0, tryToPlay)
		end

		tryToPlay()

		self.fftBars.channel = chan
		self.soundChannel = chan
	end)
end

---@protected
function PANEL:Think()
	if IsValid(self.soundChannel) then
		---@cast self.soundChannel -?

		self.soundChannel:SetVolume(Motd.motd_sound_volume:GetFloat() * (self:GetAlpha() / 255))
	end
end

---@protected
function PANEL:Paint(w, h)
	local alphaFrac = self:GetAlpha() / 255

	RNDX.Rect(0, 0, w, h):Blur(alphaFrac * 2):Rad(16):Draw()
	RNDX.Rect(0, 0, w, h):Color(ColorAlpha(color_black, 100 * alphaFrac)):Rad(16):Draw()
end

---@protected
function PANEL:OnRemove()
	if IsValid(self.soundChannel) then
		---@cast self.soundChannel -?

		self.soundChannel:Stop()
	end
end

---@private
function PANEL:Init()
	local motd = self

	self:SetSize(ScrW() / 1.8, ScrH() / 1.5)
	self:Center()
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)

	self.canvas = self:Add("CLibLego") --[[@as CLibLego]]
	self.canvas:Dock(FILL --[[@as DOCK]])

	self.canvas:AddElements({
		{
			"column",
			Key = "header",
			Elements = {
				{
					"DImageButton",
					Key = "logo",
					Rules = {
						InheritLength = {
							CrossAxisProportion = FLAG_SPRAY_MATERIAL:Width() / FLAG_SPRAY_MATERIAL:Height(),
						},
					},
				},
				{ "DLabel", Key = "hostName" },
			},
		},
		{ "DHTML", Key = "html" },
		{
			"column",
			Key = "footer",
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = {
				{ "DImageButton", Key = "nextTrack", 16, Rules = { Pos = { H = 16, Y = 0.5 } } },
				{ "DNumSlider", Key = "volumeSlider" },
				{ "RuMotdFftBars", 0.6, Key = "fftBars" },
				{ "DButton", Key = "skip", Rules = { InheritLength = { CrossAxis = true }, Pos = { W = 0, X = 1 } } },
			},
		},
	})

	---@diagnostic disable: undefined-field
	self.header = self.canvas.header
	self.logo = self.canvas.logo
	self.hostName = self.canvas.hostName
	self.skip = self.canvas.skip
	self.html = self.canvas.html
	self.footer = self.canvas.footer
	self.nextTrack = self.canvas.nextTrack
	self.volumeSlider = self.canvas.volumeSlider
	self.fftBars = self.canvas.fftBars
	---@diagnostic enable: undefined-field

	do
		local clicks = 0

		self.logo:SetMaterial(FLAG_SPRAY_MATERIAL)

		function self.logo.DoClick()
			clicks = clicks + 1

			surface.PlaySound(CLICK_SOUNDS[math.random(#CLICK_SOUNDS)])

			if clicks == 5 then
				self.html:OpenURL("https://steamcommunity.com/profiles/76561198731788290")
			elseif clicks == 10 then
				self.html:OpenURL("https://anekdot.ru")
			elseif clicks == 69 then
				self.html:OpenURL("https://steamcommunity.com/profiles/76561198051510017")
			elseif clicks >= 100 then
				self.hostName:SetText("ВАУ ТЫ КЛИКНУЛ УЖЕ " .. clicks .. " РАЗ")

				self.header:InvalidateLayout()
			end
		end
	end

	self.hostName:SetText(GetHostName())
	self.hostName:SetTextColor(COLOR_ORANGE)

	self.fftBars:Hide()
	self.fftBars.color = COLOR_ORANGE

	-- skip
	do
		self.skip:SetIcon("icon16/arrow_right.png")
		self.skip:SetText("Продолжить")
		self.skip:NoClipping(true)
		self.skip:SetTextColor(COLOR_ORANGE)
		self.skip:SetContentAlignment(6 --[[ middle-right ]])

		---@diagnostic disable-next-line: undefined-field
		function self.skip.DoClick()
			self:Close()
		end

		---@diagnostic disable-next-line: undefined-field, unused
		function self.skip:Paint(w, h)
			if self.Depressed then
				RNDX.Rect(0, 0, w, h):Color(ColorAlpha(COLOR_ORANGE, 100)):Draw()
			elseif self:IsHovered() then
				RNDX.Rect(0, 0, w, h):Color(ColorAlpha(COLOR_ORANGE, 50)):Draw()
			end

			RNDX.Rect(0, 0, w, h):Color(COLOR_ORANGE):Outline(1):Draw()
		end
	end

	-- nextTrack
	do
		self.nextTrack:SetImage("icon16/resultset_next.png")
		self.nextTrack:SetTooltip("Следующее приветствие")

		---@diagnostic disable-next-line: undefined-field
		function self.nextTrack.DoClick()
			self:PlaySound()
		end
	end

	self.volumeSlider:Hide()
	self.volumeSlider:SetConVar(Motd.motd_sound_volume:GetName())
	self.volumeSlider:SetText("Громкость")
	self.volumeSlider:SetMinMax(0, 2)
	self.volumeSlider:SetDecimals(2)
	self.volumeSlider:GetTextArea():SetTextColor(COLOR_ORANGE)
	self
		.volumeSlider
		.Label--[[@as DLabel]]
		:SetTextColor(COLOR_ORANGE)

	do
		Motd:fetch(function(html)
			if IsValid(self) then
				self.html:SetHTML(html)
			end
		end)

		---@diagnostic disable-next-line: unused
		function self.html:Paint(w, h)
			local alphaFrac = motd:GetAlpha() / 255

			RNDX.Rect(0, 0, w, h):Blur(alphaFrac * 4):Radii(16, 6, 16, 6):Draw()
			RNDX.Rect(0, 0, w, h):Color(ColorAlpha(color_black, alphaFrac * 100)):Radii(16, 6, 16, 6):Draw()
		end
	end

	hook.Add("OnPauseMenuShow", self, function()
		self:Close()

		return false
	end)
end

vgui.Register("RuMotd", PANEL, "EditablePanel")

