-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/gif/cl_gif.lua
local UI = Paradox.UI
local decode = include("cl_gif_decoder.lua")
local encode = include("cl_gif_png.lua")
local GIF = {}
local queue, pending, cache = {}, {}, {}
local cacheOrder = {}
local hookName = "Paradox.UI.GIF"
local directory = "paradox_ui/gif_v1"
local deadline

file.CreateDir("paradox_ui")
file.CreateDir(directory)
if not UI.GIF then
for _, name in ipairs(file.Find(directory .. "/*.png", "DATA") or {}) do
if name:match("^%x+_%d+%.png$") then file.Delete(directory .. "/" .. name) end
end
end
UI.GIF = GIF

local function checkpoint()
if SysTime() >= deadline then coroutine.yield() end
end

local function convert(job, bytes)
local frames = {}
local result = decode(bytes, function(w, h, pixels, delay)
frames[#frames + 1] = {png = encode(w, h, pixels, checkpoint), delay = delay}
end, checkpoint)

result.duration = 0
result.frames = frames
for index, frame in ipairs(frames) do
local path = directory .. "/" .. job.key .. "_" .. index .. ".png"
job.paths[index] = path
file.Write(path, frame.png)
assert(file.Size(path, "DATA") == #frame.png, "Unable to write GIF texture")
frame.material = Material("../data/" .. path, "smooth")
assert(not frame.material:IsError(), "Unable to load GIF texture")
frame.png = nil
result.duration = result.duration + frame.delay
frame.endsAt = result.duration
coroutine.yield()
end
return result
end

local function removeFiles(paths)
for _, path in ipairs(paths) do file.Delete(path) end
end

local function touch(key)
for index, old in ipairs(cacheOrder) do
if old == key then table.remove(cacheOrder, index) break end
end
cacheOrder[#cacheOrder + 1] = key
end

local function process()
local job = queue[1]
deadline = SysTime() + 0.0015
local ok, result
if next(job.listeners) then
ok, result = coroutine.resume(job.worker)
if ok and coroutine.status(job.worker) ~= "dead" then return end
end
table.remove(queue, 1)
pending[job.key] = nil
if not queue[1] then hook.Remove("Think", hookName) end

if ok then
cache[job.key] = {animation = result, paths = job.paths}
touch(job.key)
if #cacheOrder > 8 then
local oldest = table.remove(cacheOrder, 1)
removeFiles(cache[oldest].paths)
cache[oldest] = nil
end
else
removeFiles(job.paths)
end
for listener in pairs(job.listeners) do
listener(ok and result or nil, not ok and result or nil)
end
end


function GIF.Load(bytes, listener)
if not isstring(bytes) or #bytes < 14 or #bytes > 1024 * 1024 then
listener(nil, "Invalid GIF size")
return
end
local key = util.SHA256(bytes)
if cache[key] then
touch(key)
listener(cache[key].animation)
return
end
local job = pending[key]
if not job then
if #queue >= 8 then
listener(nil, "GIF queue is full")
return
end
job = {key = key, listeners = {}, paths = {}}
job.worker = coroutine.create(function() return convert(job, bytes) end)
pending[key] = job
queue[#queue + 1] = job
if #queue == 1 then hook.Add("Think", hookName, process) end
end
local request = function(...) listener(...) end
job.listeners[request] = true
return function() job.listeners[request] = nil end
end

function GIF.GetFrame(animation, elapsed)
local duration = animation.duration
if animation.loop ~= 0 and elapsed >= duration * ((animation.loop or 0) + 1) then
return animation.frames[#animation.frames]
end
local target = math.max(0, elapsed) % duration
local first, last = 1, #animation.frames
while first < last do
local middle = math.floor((first + last) / 2)
if target < animation.frames[middle].endsAt then last = middle else first = middle + 1 end
end
return animation.frames[first]
end

local PANEL = {}

function PANEL:StopLoading()
self.GIFRequest = nil
if not self.CancelGIF then return end
self.CancelGIF()
self.CancelGIF = nil
end

function PANEL:SetGIF(bytes, done)
self:StopLoading()
self.GIF = nil
if bytes == nil then return end
local request = {}
self.GIFRequest = request
local cancel = GIF.Load(bytes, function(result, reason)
if not IsValid(self) or self.GIFRequest ~= request then return end
self.GIFRequest = nil
self.CancelGIF = nil
self.GIF, self.GIFStart = result, RealTime()
if done then done(result, reason) end
end)
if self.GIFRequest == request then self.CancelGIF = cancel end
end

function PANEL:Paint(w, h)
local animation = self.GIF
if not animation then return end
local frame = GIF.GetFrame(animation, RealTime() - self.GIFStart)
local scale = math.min(w / animation.width, h / animation.height)
local width, height = animation.width * scale, animation.height * scale
surface.SetMaterial(frame.material)
surface.SetDrawColor(255, 255, 255, 255)
surface.DrawTexturedRect((w - width) / 2, (h - height) / 2, width, height)
end

PANEL.OnRemove = PANEL.StopLoading
vgui.Register("Paradox.GIF", PANEL, "Panel")

