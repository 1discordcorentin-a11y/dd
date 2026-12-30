-- oink.industries
-- lua source: addons/[core][ui]_motd/lua/motd/vgui/rumotdfftbars.lua
---@class RuMotdFftBars : PANEL, EditablePanel
---@field channel? IGModAudioChannel # Audio channel whose spectrum is drawn
---@field levels number[] # Smoothed 0..1 level per bar, indexed by bar
---@field bands number[] # Raw FFT magnitudes, reused every frame
---
---@field color Color
---@field count integer
---@field gap number
---@field decay number
local PANEL = {}

PANEL.color = color_white --[[@as Color]]
PANEL.count = 64
PANEL.gap = 1
PANEL.decay = 3

local FFT_SIZE = FFT_2048
local MIN_BIN = 2 -- Skip the DC bin
local DB_FLOOR = 60 -- dB range mapped to a full-height bar

---@protected
function PANEL:Think()
	local chan = self.channel
	local dt = FrameTime()
	local binCount = 0

	if IsValid(chan) then
		binCount = chan:FFT(self.bands, FFT_SIZE)
	end

	if binCount < MIN_BIN then
		for i = 1, self.count do
			self.levels[i] = math.max(0, (self.levels[i] or 0) - self.decay * dt)
		end

		return
	end

	-- Bins are grouped geometrically so low frequencies get more resolution
	local step = (binCount / MIN_BIN) ^ (1 / self.count)

	for i = 1, self.count do
		local from = math.floor(MIN_BIN * step ^ (i - 1))
		local to = math.min(binCount, math.max(from, math.floor(MIN_BIN * step ^ i) - 1))
		local energy = 0

		for bin = from, to do
			local magnitude = self.bands[bin] or 0

			energy = energy + magnitude * magnitude
		end

		-- Energies add up, magnitudes do not
		local decibels = 20 * math.log10(math.sqrt(energy / (to - from + 1)))
		local target = math.max(0, 1 + decibels / DB_FLOOR)
		local current = self.levels[i] or 0

		-- Instant attack, linear release
		self.levels[i] = math.max(target, current - self.decay * dt)
	end
end

---@protected
function PANEL:Paint(w, h)
	local gap = ScreenScale(self.gap)
	local barWide = (w - gap * (self.count - 1)) / self.count

	surface.SetDrawColor(self.color)

	for i = 1, self.count do
		local barTall = h * (self.levels[i] or 0)

		if barTall > 0 then
			surface.DrawRect((i - 1) * (barWide + gap), h - barTall, barWide, barTall)
		end
	end
end

---@private
function PANEL:Init()
	self.levels = {}
	self.bands = {}
end

vgui.Register("RuMotdFftBars", PANEL, "EditablePanel")

