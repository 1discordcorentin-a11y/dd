-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardvoicevolumechart.lua
---@class ReScoreboardVoiceVolumeChart.Sample
---@field time number # CurTime the sample was taken at
---@field volume number # Normalized volume in the 0..1 range

---@class ReScoreboardVoiceVolumeChart : PANEL
---@field player? Player
---@field history ReScoreboardVoiceVolumeChart.Sample[] # Samples from the last HISTORY_SECONDS seconds
---@field lastSample number # CurTime of the newest sample
local PANEL = {}

local HISTORY_SECONDS = 10
local SAMPLE_INTERVAL = 0.05
local COLOR_STEPS = 32

---@type Color[]
local VOLUME_COLORS = {}

for i = 1, COLOR_STEPS do
	local volume = (i - 1) / (COLOR_STEPS - 1)

	-- green at 0, yellow at 0.5, red at 1
	VOLUME_COLORS[i] = HSVToColor(120 * (1 - volume), 1, 1)
end

---@param volume number # Normalized volume in the 0..1 range
---@return Color # Shared palette color, never a new instance
local function volumeColor(volume)
	local index = math.Round(volume * (COLOR_STEPS - 1)) + 1

	return VOLUME_COLORS[math.Clamp(index, 1, COLOR_STEPS)]
end

---@param x1 number
---@param y1 number
---@param x2 number
---@param y2 number
---@param volume number # Normalized volume the segment is colored by
local function drawSegment(x1, y1, x2, y2, volume)
	surface.SetDrawColor(0, 0, 0, 150)
	surface.DrawLine(x1 + 1, y1 + 1, x2 + 1, y2 + 1)

	surface.SetDrawColor(volumeColor(volume))
	surface.DrawLine(x1, y1, x2, y2)
end

---@param ply Player
function PANEL:SetPlayer(ply)
	self.player = ply
	self.history = {}
	self.lastSample = 0
end

---@return number # Normalized voice volume in the 0..1 range
function PANEL:GetVolume()
	if not IsValid(self.player) then
		return 0
	end

	local scale = self.player:GetVoiceVolumeScale()

	if scale <= 0 then
		return 0
	end

	return math.Clamp(self.player:VoiceVolume() / scale, 0, 1)
end

---@protected
function PANEL:Paint(w, h)
	local now = CurTime()
	local history = self.history
	local count = #history

	if count == 0 then
		return
	end

	-- the oldest sample sits on the left edge, the newest one on the right edge
	for i = 2, count do
		local prev, current = history[i - 1], history[i]

		local x1 = w * (1 - (now - prev.time) / HISTORY_SECONDS)
		local x2 = w * (1 - (now - current.time) / HISTORY_SECONDS)

		drawSegment(x1, h - prev.volume * h, x2, h - current.volume * h, (prev.volume + current.volume) / 2)
	end

	-- bridge the newest sample to the live value so the line always reaches the right edge
	local newest = history[count]
	local newestX = w * (1 - (now - newest.time) / HISTORY_SECONDS)
	local liveVolume = self:GetVolume()

	drawSegment(newestX, h - newest.volume * h, w, h - liveVolume * h, liveVolume)
end

---@protected
function PANEL:Think()
	local now = CurTime()

	if now - self.lastSample < SAMPLE_INTERVAL then
		return
	end

	self.lastSample = now
	table.insert(self.history, { time = now, volume = self:GetVolume() })

	while #self.history > 0 and now - self.history[1].time > HISTORY_SECONDS do
		table.remove(self.history, 1)
	end
end

---@private
function PANEL:Init()
	self.history = {}
	self.lastSample = 0

	self:SetMouseInputEnabled(false)
end

vgui.Register("ReScoreboardVoiceVolumeChart", PANEL, "Panel")

