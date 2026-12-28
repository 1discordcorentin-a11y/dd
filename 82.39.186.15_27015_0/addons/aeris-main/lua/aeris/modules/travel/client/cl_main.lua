-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/travel/client/cl_main.lua
local CFG = Aeris.Travel.Config

local LOOP_VOLUME = 0.5
local LOOP_FADE = 0.6
local LABEL_FADE = 0.4
local LABEL_SIZE = 68
local LABEL_Y = 0.82
local LABEL_SLIDE = 0.03
local SOUND_START = "aeris/attacks/air/wind_cast.wav"
local SOUND_LOOP = "aeris/attacks/air/wind_loop.wav"

local labelColor = Color(255, 255, 255)
local shadowColor = Color(20, 60, 110)

local function Progress(flTime, flStart, flEnd)
	return math.Clamp((flTime - flStart) / (flEnd - flStart), 0, 1)
end

local function DrawBlackVeil(tStyle, flTime, w, h)
	local flReveal = Progress(flTime, tStyle.revealStart, tStyle.revealEnd)
	local flAlpha = math.min(Progress(flTime, 0, tStyle.blackIn), 1 - flReveal)

	surface.SetDrawColor(0, 0, 0, flAlpha * 255)
	surface.DrawRect(0, 0, w, h)
end

local function GetCurtain(tStyle, flTime)
	if flTime < tStyle.openStart then
		return math.ease.OutCubic(Progress(flTime, 0, tStyle.closeEnd))
	end

	if flTime < tStyle.exitStart then
		return 1 - math.ease.InOutSine(Progress(flTime, tStyle.openStart, tStyle.openEnd))
	end

	if flTime < tStyle.exitEnd then
		return math.ease.InCubic(Progress(flTime, tStyle.exitStart, tStyle.exitEnd))
	end

	return 1 - math.ease.InOutSine(Progress(flTime, tStyle.exitEnd, tStyle.duration))
end

local function DrawLabel(sLabel, tStyle, flTime, w, h)
	if sLabel == "" then return end

	local flIn = math.ease.OutCubic(Progress(flTime, tStyle.openEnd, tStyle.openEnd + LABEL_FADE))
	local flOut = 1 - Progress(flTime, tStyle.exitStart - LABEL_FADE, tStyle.exitStart)
	local flAlpha = math.min(flIn, flOut) * 255
	local sFont = Aeris:Font(LABEL_SIZE, "Bold")
	local iOffset = math.max(1, h * 0.003)
	local y = (LABEL_Y + (1 - flIn) * LABEL_SLIDE) * h

	labelColor.a = flAlpha
	shadowColor.a = flAlpha
	draw.SimpleText(sLabel, sFont, w * 0.5 + iOffset, y + iOffset, shadowColor, TEXT_ALIGN_CENTER)
	draw.SimpleText(sLabel, sFont, w * 0.5, y, labelColor, TEXT_ALIGN_CENTER)
end

local PANEL = {}

function PANEL:Init()
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetDrawOnTop(true)
	self.flStart = RealTime()
end

function PANEL:Setup(bSky, bUp, sLabel)
	self.tStyle = CFG.Styles[bSky and "sky" or "fade"]
	self.bSky = bSky
	self.sLabel = sLabel
	if not bSky then return end

	self.tSky = Aeris.Travel.Sky:Create(bUp)
	self.tModel = Aeris.Travel.Model:Create(LocalPlayer(), bUp)

	surface.PlaySound(SOUND_START)
	self.sndLoop = CreateSound(LocalPlayer(), SOUND_LOOP)
	self.sndLoop:PlayEx(LOOP_VOLUME, 100)
end

function PANEL:Think()
	local flTime = RealTime() - self.flStart
	if flTime >= self.tStyle.duration or not LocalPlayer():Alive() then
		self:Remove()
		return
	end

	if self.sndLoop and not self.bFading and flTime >= self.tStyle.duration - LOOP_FADE then
		self.bFading = true
		self.sndLoop:FadeOut(LOOP_FADE)
	end
end

function PANEL:PaintSky(flTime, w, h)
	local tStyle = self.tStyle

	if flTime >= tStyle.closeEnd and flTime < tStyle.exitEnd then
		local flSky = flTime - tStyle.closeEnd
		local flExit = Progress(flTime, tStyle.exitStart, tStyle.exitEnd)

		Aeris.Travel.Sky:DrawBack(self.tSky, flSky, flExit, w, h)
		Aeris.Travel.Model:Draw(self.tModel, self, flSky, flExit, w, h)
		Aeris.Travel.Sky:DrawFront(self.tSky, flSky, flExit, w, h)
		DrawLabel(self.sLabel, tStyle, flTime, w, h)
	end

	Aeris.Travel.Sky:DrawCurtain(self.tSky, GetCurtain(tStyle, flTime), w, h)
end

function PANEL:Paint(w, h)
	if not self.tStyle then return end

	local flTime = RealTime() - self.flStart
	if self.bSky then
		self:PaintSky(flTime, w, h)
		return
	end

	DrawBlackVeil(self.tStyle, flTime, w, h)
end

function PANEL:Cleanup()
	if self.sndLoop then
		self.sndLoop:Stop()
		self.sndLoop = nil
	end

	if self.tModel then
		Aeris.Travel.Model:Remove(self.tModel)
		self.tModel = nil
	end
end

function PANEL:OnRemove()
	self:Cleanup()
end

vgui.Register("Aeris.Travel:Screen", PANEL, "EditablePanel")

net.Receive("Aeris.Travel:Start", function()
	local bSky = net.ReadBool()
	local bUp = net.ReadBool()
	local sLabel = net.ReadString()

	local vOld = Aeris.Travel.vPanel
	if IsValid(vOld) then
		vOld:Cleanup()
		vOld:Remove()
	end

	Aeris.Travel.vPanel = vgui.Create("Aeris.Travel:Screen")
	Aeris.Travel.vPanel:Setup(bSky, bUp, sLabel)
end)

