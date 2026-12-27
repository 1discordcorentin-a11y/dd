-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_animations.lua
local UI = Paradox.UI
local active = {}
local hookName = "Paradox.UI.Animations"

local function updatePanel(panel, animations, now)
for key, job in pairs(animations) do
if not IsValid(panel) then return end
local fraction = math.Clamp((now - job.start) / job.duration, 0, 1)
if fraction == 1 or now >= job.nextUpdate then
job.nextUpdate = now + job.interval
job.update(panel, fraction * fraction * (3 - 2 * fraction))
if fraction == 1 and animations[key] == job then
animations[key] = nil
if job.done and IsValid(panel) then job.done(panel) end
end
end
end
end

local function updateAnimations()
local now = RealTime()
for panel, animations in pairs(active) do
if IsValid(panel) then updatePanel(panel, animations, now) end
if not IsValid(panel) or not next(animations) then active[panel] = nil end
end
if not next(active) then hook.Remove("Think", hookName) end
end

function UI.Animate(panel, key, duration, update, done, interval)
if not IsValid(panel) then return end
duration = math.max(0, duration or 0)
interval = math.max(0, interval or 0)

if duration == 0 then
if active[panel] then active[panel][key] = nil end
update(panel, 1)
if done and IsValid(panel) then done(panel) end
return
end
if not next(active) then hook.Add("Think", hookName, updateAnimations) end
local job = {start = RealTime(), nextUpdate = 0, update = update, duration = duration,
interval = interval, done = done}
local animations = active[panel] or {}
active[panel] = animations
animations[key] = job
return function()
if animations[key] == job then animations[key] = nil end
end
end

function UI.FadeTo(panel, alpha, duration, done, interval)
local from = panel:GetAlpha()
return UI.Animate(panel, "alpha", duration, function(target, progress)
target:SetAlpha(Lerp(progress, from, alpha))
end, done, interval)
end

function UI.MoveTo(panel, x, y, duration, done, interval)
local fromX, fromY = panel:GetPos()
return UI.Animate(panel, "position", duration, function(target, progress)
target:SetPos(Lerp(progress, fromX, x), Lerp(progress, fromY, y))
end, done, interval)
end

function UI.SizeTo(panel, width, height, duration, done, interval)
local fromWidth, fromHeight = panel:GetSize()
return UI.Animate(panel, "size", duration, function(target, progress)
target:SetSize(Lerp(progress, fromWidth, width), Lerp(progress, fromHeight, height))
end, done, interval)
end

