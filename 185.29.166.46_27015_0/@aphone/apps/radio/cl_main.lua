-- oink.industries
-- lua source: @aphone/apps/radio/cl_main.lua
local APP = {}

APP.name = aphone.L("Radio")
APP.icon = "akulla/aphone/app_radio.png"
APP.Default = true

local frosted = aphone.GUI.Frosted
local scale = aphone.GUI.ScaledSize
local text = aphone.LanguageTable.RadioUI or {
volume = "Volume", choose = "Choose a station", loading = "Connecting…",
unavailable = "Stream unavailable", none = "No stations available", live = "Live",
play = "Play", stop = "Stop"
}
local off = aphone.L("Radio_Off")
local emptyLogo = Material("color")

local radioID = IsValid(LocalPlayer()) and LocalPlayer().aphone_RadioID or 0
local lastStation = radioID ~= 0 and radioID or nil
aphone.RadioEnts = aphone.RadioEnts or {}
aphone.RadioTimers = aphone.RadioTimers or {}
local owners, loading, retryAt = {}, {}, {}




local STREAM_LOAD_RANGE_SQR = 900 * 900
local STREAM_RELEASE_RANGE_SQR = 1200 * 1200

local function loadRadio(id, positional)
if loading[id] then return end
local request = {}
loading[id] = request
retryAt[id] = nil

sound.PlayURL(aphone.RadioList[id].url, positional and "3d noplay noblock" or "noplay noblock", function(channel)
if loading[id] ~= request then
if IsValid(channel) then channel:Stop() end
return
end
loading[id] = nil

if not IsValid(channel) then
retryAt[id] = CurTime() + 10
return
end

local previous = aphone.RadioEnts[id]
if IsValid(previous) then previous:Stop() end
channel:SetVolume(0)
channel:Play()
aphone.RadioEnts[id] = channel
aphone.RadioTimers[id] = CurTime() + 0.5
if radioID == id then aphone.My_Radio = channel end
end)
end

local function releaseRadio(id)

loading[id] = nil
local channel = aphone.RadioEnts[id]

if IsValid(channel) then channel:Stop() end

aphone.RadioEnts[id] = nil
aphone.RadioTimers[id] = nil
end

local function ensureRadio(id, positional, now)
local info = aphone.RadioList[id]

if not info or not info.url or loading[id] or IsValid(aphone.RadioEnts[id]) then return end

if now < (retryAt[id] or 0) then return end

loadRadio(id, positional)
end

local function refreshRadios()
local localPlayer = LocalPlayer()

if not IsValid(localPlayer) then return end

local position = localPlayer:GetPos()
local distances = {}
owners = {}

for _, ply in player.Iterator() do

local id = ply.aphone_RadioID

if ply == localPlayer then id = radioID ~= 0 and radioID or nil end

if id and not ply:IsBot() and ply:HasWeapon("aphone") then
local distance = ply:GetPos():DistToSqr(position)

if ply == localPlayer or not distances[id] or distance < distances[id] then
distances[id] = distance
owners[id] = ply
end
end
end


local onlyMine = aphone:GetParameters("Core", "OnlyMyRadio", false)

for id in pairs(aphone.RadioEnts) do
local distance = distances[id] or STREAM_RELEASE_RANGE_SQR

if id ~= radioID and (onlyMine or distance >= STREAM_RELEASE_RANGE_SQR) then releaseRadio(id) end
end

local now = CurTime()

if radioID ~= 0 then ensureRadio(radioID, false, now) end

if onlyMine then return end

for id, distance in pairs(distances) do
if id ~= radioID and distance < STREAM_LOAD_RANGE_SQR then ensureRadio(id, true, now) end
end
end


for id, info in pairs(aphone.RadioList) do
if id ~= 0 and info.url and info.logo then aphone.GUI.WebPicture(info.name, info.logo, "smooth") end
end

hook.Add("PostCleanupMap", "APhone_RecreateRadios", function()
for _, channel in pairs(aphone.RadioEnts) do
if IsValid(channel) then channel:Stop() end
end
table.Empty(aphone.RadioEnts)
table.Empty(aphone.RadioTimers)
table.Empty(loading)
aphone.My_Radio = nil
refreshRadios()
end)

local nextRefresh = 0
hook.Add("Think", "aphone_RadioRefresh", function()
local localPlayer = LocalPlayer()
if not IsValid(localPlayer) then return end

local now = CurTime()
local refresh = now >= nextRefresh
if refresh then nextRefresh = now + 1 end

local onlyMine = aphone:GetParameters("Core", "OnlyMyRadio", false)
local position = localPlayer:GetPos()
for id, channel in pairs(aphone.RadioEnts) do
local valid = IsValid(channel)
local owner = owners[id]

local ownerPos = IsValid(owner) and (not onlyMine or owner == localPlayer) and owner:GetPos()
local inRange = ownerPos and ownerPos:DistToSqr(position) < 600 * 600
if refresh and inRange and now >= (retryAt[id] or 0) and aphone.RadioList[id] and (retryAt[id] or not valid or
channel:GetTime() < now - (aphone.RadioTimers[id] or now) or
(channel:GetState() == 0 and channel:GetVolume() > 0)) then
loadRadio(id, true)
end

if valid then
local volume = 0
if inRange then
channel:Play()
channel:SetPos(ownerPos)
volume = owner.aphone_RadioVolume or 0.5
end
if volume ~= channel:GetVolume() then channel:SetVolume(volume) end
end
end
end)

timer.Create("aphone_RefreshRadios", 0.5, 0, refreshRadios)

net.Receive("aphone_ChangeRadio", function()
local player = net.ReadEntity()
local id = net.ReadUInt(12)
if not IsValid(player) then return end

player.aphone_RadioID = id ~= 0 and id or nil
if player == LocalPlayer() then
radioID = id
aphone.My_Radio = aphone.RadioEnts[id]
end
end)

net.Receive("aphone_RadioVolume", function()
local player = net.ReadEntity()
local volume = net.ReadUInt(7) / 100
if IsValid(player) then player.aphone_RadioVolume = volume end
end)

local nextSelection = 0
local function selectStation(id)
if CurTime() < nextSelection then return end
nextSelection = CurTime() + 0.35

if id ~= 0 then
lastStation = id
if retryAt[id] or not IsValid(aphone.RadioEnts[id]) then loadRadio(id) end
end

radioID = id
aphone.My_Radio = aphone.RadioEnts[id]

refreshRadios()

net.Start("aphone_ChangeRadio")
net.WriteUInt(id, 12)
net.SendToServer()
end

local function queueVolume(volume)
local localPlayer = LocalPlayer()
if IsValid(localPlayer) then localPlayer.aphone_RadioVolume = volume end
timer.Create("APhone_RadioSetVolume", 0.12, 1, function()
net.Start("aphone_RadioVolume")
net.WriteUInt(math.Round(volume * 100), 7)
net.SendToServer()
end)
end

function APP:ExtractMusicTitle(metadata)
if metadata then
local title = metadata:match("StreamTitle='(.-)';") or metadata:match("StreamTitle='(.-)'")
if title and title ~= "" then return title end
end
return text.live
end

local background = Color(250, 252, 252)
local ink = Color(22, 38, 45)
local muted = Color(72, 92, 102)
local line = Color(222, 231, 234)
local soft = Color(235, 241, 243)
local hover = Color(240, 246, 247)
local accent = Color(10, 102, 108)
local accentFill = Color(212, 236, 234)
local playerRim = Color(210, 224, 227)
local playerFace = Color(247, 252, 252, 242)
local playerSolid = Color(247, 252, 252)

local function drawLogo(entry, fallback, x, y, size)
draw.RoundedBox(scale(9), x, y, size, size, soft)

local image
if entry and entry.logo then
local material = aphone.GUI.GetWebPicture(entry.name, entry.logo, "smooth")
if material and material ~= emptyLogo and not material:IsError() then image = material end
end

local inset = scale(image and 3 or 6)
surface.SetDrawColor(color_white)
surface.SetMaterial(image or fallback)
surface.DrawTexturedRect(x + inset, y + inset, size - inset * 2, size - inset * 2)
end

local volumeInk = Color(20, 20, 20)

local function drawSpeaker(x, y, loud)
draw.NoTexture()
surface.SetDrawColor(volumeInk)
surface.DrawRect(x - scale(9), y - scale(4), scale(5), scale(8))
surface.DrawPoly({
{x = x - scale(4), y = y - scale(4)}, {x = x + scale(1), y = y - scale(8)},
{x = x + scale(1), y = y + scale(8)}, {x = x - scale(4), y = y + scale(4)}
})

for wave = 1, (loud and 2 or 1) do
local distance = scale(3 + 4 * (wave - 1))
local edge = x + distance + scale(2)
surface.DrawLine(x + distance, y - distance, edge, y - distance * 0.45)
surface.DrawLine(edge, y - distance * 0.45, edge, y + distance * 0.45)
surface.DrawLine(edge, y + distance * 0.45, x + distance, y + distance)
end
end

function APP:Open(main, mainX, mainY, landscape)
local ids = {}
for id, info in SortedPairs(aphone.RadioList) do
if id ~= 0 and info.url then ids[#ids + 1] = id end
end

local localPlayer = LocalPlayer()
aphone.My_Radio = aphone.RadioEnts[radioID]

local titleFont = aphone:GetFont("Roboto40_700")
local nameFont = aphone:GetFont("Small")
local textFont = aphone:GetFont("Roboto18_500")
local margin = scale(22)
local app = self
function main:Paint(w, h)
surface.SetDrawColor(background)
surface.DrawRect(0, 0, w, h)
end
main:Phone_DrawTop(mainX, mainY, true)

local header = vgui.Create("DPanel", main)
header:Dock(TOP)
header:DockMargin(margin, scale(43), margin, scale(12))
header:SetTall(scale(51))

function header:Paint(_, h)
draw.SimpleText(app.name, titleFont, 0, h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local content = vgui.Create("DPanel", main)
content:Dock(FILL)
content:DockMargin(margin, 0, margin, scale(7))
content:SetPaintBackground(false)

local volume = vgui.Create("DPanel", content)
volume:Dock(TOP)
volume:DockMargin(0, 0, 0, scale(8))
volume:SetTall(scale(landscape and 38 or 43))
volume:SetMouseInputEnabled(true)

function volume:Paint(w, h)
drawSpeaker(scale(13), h / 2, false)
drawSpeaker(w - scale(15), h / 2, true)
end

local slider = vgui.Create("DSlider", volume)
slider:Dock(FILL)
slider:DockMargin(scale(29), 0, scale(32), 0)
slider:SetTrapInside(true)
slider.Knob:SetSize(scale(15, 15))
slider:SetSlideX(IsValid(localPlayer) and localPlayer.aphone_RadioVolume or 0.5)

function slider:Paint(w, h)
local inset = self.Knob:GetWide() / 2
local height = scale(5)
local width, y = w - inset * 2, (h - height) / 2
draw.RoundedBox(height / 2, inset, y, width, height, line)
local filled = width * self:GetSlideX()
if filled > 0 then
draw.RoundedBox(height / 2, inset, y, filled, height, volumeInk)
end
end

function slider.Knob:Paint(w, h)
draw.RoundedBox(h / 2, 0, 0, w, h, volumeInk)
end

local committed = slider:GetSlideX()
slider:SetTooltip(text.volume .. " " .. math.Round(committed * 100) .. "%")

function slider:OnValueChanged(value)
if value == committed then return end
committed = value
queueVolume(value)
self:SetTooltip(text.volume .. " " .. math.Round(value * 100) .. "%")
end

function slider:OnMouseWheeled(delta)
self:SetSlideX(math.Clamp(self:GetSlideX() + delta * 0.05, 0, 1))
return true
end
slider.Knob.OnMouseWheeled = function(_, delta) return slider:OnMouseWheeled(delta) end
volume.OnMouseWheeled = slider.Knob.OnMouseWheeled

local mini = vgui.Create("DPanel", content)
mini:Dock(BOTTOM)
mini:DockMargin(0, scale(8), 0, 0)
mini:SetTall(scale(landscape and 55 or 65))
mini:SetVisible(#ids > 0)

local play = vgui.Create("DButton", mini)
play:Dock(RIGHT)
play:DockMargin(0, scale(6), scale(6), scale(6))
play:SetWide(scale(48))
play:SetText("")
play:SetTooltip(radioID ~= 0 and text.stop or text.play)

function play:DoClick()
selectStation(radioID ~= 0 and 0 or lastStation or ids[1] or 0)
end

function play:Paint(w, h)
local x, y = w / 2, h / 2
local tint = self:IsHovered() and accent or ink
if self:IsHovered() then draw.RoundedBox(scale(11), 0, 0, w, h, accentFill) end
if radioID ~= 0 then
draw.RoundedBox(scale(2), x - scale(7), y - scale(7), scale(14), scale(14), tint)
else
draw.NoTexture()
surface.SetDrawColor(tint)
surface.DrawPoly({
{x = x - scale(5), y = y - scale(9)}, {x = x + scale(9), y = y},
{x = x - scale(5), y = y + scale(9)}
})
end
end

local entry, stationName, subtitle
local shownID, shownWidth, nextMetadata
function mini:Think()
local w, now = self:GetWide(), RealTime()
if shownID == radioID and shownWidth == w and now < nextMetadata then return end
shownID, shownWidth, nextMetadata = radioID, w, now + 0.45

local playing = radioID ~= 0
entry = aphone.RadioList[playing and radioID or lastStation]
local width = w - scale(121)
stationName = frosted.FitText(entry and entry.name or text.choose, entry and nameFont or textFont, width)
local status = ""
if entry then
if not playing then
status = off
elseif retryAt[radioID] then
status = text.unavailable
elseif IsValid(aphone.My_Radio) then
status = app:ExtractMusicTitle(aphone.My_Radio:GetTagsMeta())
else
status = text.loading
end
end
subtitle = frosted.FitText(status, textFont, width)
play:SetTooltip(playing and text.stop or text.play)
end

function mini:Paint(w, h)
draw.RoundedBox(scale(14), 0, 0, w, h, playerRim)
draw.RoundedBox(scale(13), 1, 1, w - 2, h - 2, frosted.ReduceTransparency() and playerSolid or playerFace)

local size = scale(43)
drawLogo(entry, app.icon, scale(9), (h - size) / 2, size)
local hasStatus = subtitle and subtitle ~= ""
draw.SimpleText(stationName or text.choose, entry and nameFont or textFont, scale(61), hasStatus and h * 0.34 or h / 2,
ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
if hasStatus then
draw.SimpleText(subtitle, textFont, scale(61), h * 0.70, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end
mini.OnMouseWheeled = slider.Knob.OnMouseWheeled

local list = vgui.Create("DScrollPanel", content)
list:Dock(FILL)
list:aphone_PaintScroll()

for _, id in ipairs(ids) do
local station = aphone.RadioList[id]
local row = vgui.Create("DButton", list)
row:Dock(TOP)
row:SetTall(scale(landscape and 53 or 61))
row:SetText("")
row:SetTooltip(station.name)
local name, genre
function row:PerformLayout(w)
local width = w - scale(90)
name = frosted.FitText(station.name, nameFont, width)
genre = station.genre and frosted.FitText(station.genre, textFont, width)
end

function row:Paint(w, h)
local active = radioID == id
if active or self:IsHovered() then
draw.RoundedBox(scale(9), 0, scale(2), w, h - scale(4), active and accentFill or hover)
end

local size = scale(41)
drawLogo(station, app.icon, scale(5), (h - size) / 2, size)
draw.SimpleText(name or station.name, nameFont, scale(58), genre and h * 0.34 or h / 2,
ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
if genre then
draw.SimpleText(genre, textFont, scale(58), h * 0.72, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
if active then
local x = w - scale(18)
local playing = IsValid(aphone.My_Radio) and not retryAt[id]
for i = -1, 1 do
local level = playing and math.abs(math.sin(RealTime() * 4 + i * 1.3)) or 0
local barHeight = scale(5 + level * 10)
draw.RoundedBox(scale(1), x + i * scale(5), (h - barHeight) / 2, scale(3), barHeight, accent)
end
end
surface.SetDrawColor(line)
surface.DrawRect(scale(58), h - 1, w - scale(64), 1)
end

function row:DoClick()
selectStation(radioID == id and 0 or id)
end
end

if #ids == 0 then
local empty = vgui.Create("DLabel", list)
empty:Dock(TOP)
empty:SetTall(scale(67))
empty:SetFont(textFont)
empty:SetTextColor(muted)
empty:SetContentAlignment(5)
empty:SetText(text.none)
end

main:aphone_RemoveCursor()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

