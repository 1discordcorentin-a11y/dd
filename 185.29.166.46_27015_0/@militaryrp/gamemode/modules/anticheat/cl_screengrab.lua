-- oink.industries
-- lua source: @militaryrp/gamemode/modules/anticheat/cl_screengrab.lua

local capture = render.Capture

local NET_NAME = "ParadoxMRP:Screengrab"
local HOOK_ID = "ParadoxMRP:Screengrab"
local WIDTH = 1280
local HEIGHT = 720
local QUALITY = 55
local CHUNK_BYTES = 24000
local CHUNK_DELAY = 0.2
local MIN_GAP = 5
local MAX_GAP = 25

local target = GetRenderTargetEx("mrp_screengrab", WIDTH, HEIGHT, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
0, 0, IMAGE_FORMAT_RGB888)
local screen = CreateMaterial("mrp_screengrab_screen", "UnlitGeneric", {
["$basetexture"] = "_rt_fullframefb",
["$ignorez"] = "1",
})
local request = {format = "jpeg", quality = QUALITY, x = 0, y = 0, w = WIDTH, h = HEIGHT, alpha = false}
local image, position
local firstShot, framesLeft

local function takeShot()
render.UpdateScreenEffectTexture()
screen:SetTexture("$basetexture", render.GetScreenEffectTexture())
render.PushRenderTarget(target)
render.Clear(0, 0, 0, 255)
cam.Start2D()
surface.SetDrawColor(255, 255, 255, 255)
surface.SetMaterial(screen)
surface.DrawTexturedRect(0, 0, WIDTH, HEIGHT)
cam.End2D()

local data = capture(request)
render.PopRenderTarget()

return data
end

local function sendBegin(identical)
position = 0
net.Start(NET_NAME)
net.WriteUInt(0, 1)
net.WriteUInt(#image, 32)
net.WriteBool(identical)
net.SendToServer()
end

local function sendChunk()
if not image then return end

local chunk = string.sub(image, position + 1, position + CHUNK_BYTES)
position = position + #chunk
net.Start(NET_NAME)
net.WriteUInt(1, 1)
net.WriteUInt(#chunk, 16)
net.WriteData(chunk, #chunk)
net.SendToServer()

if position >= #image then image = nil end
end

local function onPostRender()

if gui.IsGameUIVisible() then return end

if framesLeft and framesLeft > 0 then
framesLeft = framesLeft - 1

return
end

local data = takeShot()

if not data then return end

if not firstShot then
firstShot = data
framesLeft = math.random(MIN_GAP, MAX_GAP)

return
end

hook.Remove("PostRender", HOOK_ID)
image = data
sendBegin(firstShot == data)
firstShot, framesLeft = nil, nil
end

net.Receive(NET_NAME, function()
if image then
timer.Simple(CHUNK_DELAY, sendChunk)

return
end

firstShot, framesLeft = nil, nil
hook.Add("PostRender", HOOK_ID, onPostRender)
end)

