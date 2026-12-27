-- oink.industries
-- lua source: @paradox/gamemode/librairies/logs/cl_replay.lua
local controls, scale = Paragon.Controls, Paradox.UI.Scale
local colors = {Color(255, 117, 98), Color(111, 183, 255)}
local pending, parent

local function readPose()
return {
pos = net.ReadVector(), angles = net.ReadAngle(),
eyes = net.ReadVector(), aim = net.ReadAngle(),
sequence = net.ReadUInt(16), model = net.ReadString(), weapon = net.ReadString()
}
end

local function createModel(pose)
local model = ClientsideModel(pose.model)

if not IsValid(model) then return end

model:SetNoDraw(true)
model:SetPos(pose.pos)
model:SetAngles(pose.angles)
model:ResetSequence(pose.sequence)
model:SetPlaybackRate(0)
pose.entity = model
local definition = weapons.GetStored(pose.weapon)

if not definition or not definition.WorldModel or definition.WorldModel == "" then return end

local held = ClientsideModel(definition.WorldModel)

if not IsValid(held) then return end

held:SetNoDraw(true)
held:SetParent(model)
held:AddEffects(EF_BONEMERGE)
pose.held = held
end

local function clearModels(poses)
for _, pose in ipairs(poses) do
if IsValid(pose.held) then pose.held:Remove() end

if IsValid(pose.entity) then pose.entity:Remove() end
end
end

local function showReplay(frame, snapshots)
local overlay = controls.Surface(frame)
overlay:Dock(FILL)
overlay:SetZPos(100)
overlay:DockPadding(scale(12), scale(12), scale(12), scale(12))
local bar = vgui.Create("EditablePanel", overlay)
bar:Dock(TOP)
bar:SetTall(scale(36))
bar:DockMargin(0, 0, 0, scale(12))
local viewport = controls.EmptyPane(overlay)
local poses, index, focus = {}, 1, 1
local view = {drawviewmodel = false, drawhud = false, drawmonitors = false, fov = 85}
local rendering = false

local function updateView()
local eyes = poses[focus].eyes
local aim = (poses[3 - focus].eyes - eyes):Angle()
local trace = util.TraceLine({
start = eyes, endpos = eyes - aim:Forward() * 105 + aim:Up() * 35, mask = MASK_SOLID_BRUSHONLY
})
view.origin = trace.HitPos + trace.HitNormal * 4
view.angles = (eyes + aim:Forward() * 65 - view.origin):Angle()
end

local function selectSnapshot(which)
clearModels(poses)
index = which
poses = snapshots[index]

for _, pose in ipairs(poses) do createModel(pose) end

updateView()
end

local function button(title, side, click)
local btn = controls.AdminButton(bar, title)
btn:Dock(side)
btn:SetWide(scale(146))
btn:DockMargin(0, 0, scale(6), 0)
btn.DoClick = click

return btn
end

local toggle = button("Voir la fin", LEFT, function(self)
selectSnapshot(3 - index)
self:SetText(index == 1 and "Voir la fin" or "Voir le début")
end)
toggle.paradoxVariant = "primary"
button("Changer de vue", LEFT, function()
focus = 3 - focus
updateView()
end)
button("Retour aux logs", RIGHT, function()
overlay:Remove()
end)

selectSnapshot(1)
hook.Add("PrePlayerDraw", overlay, function()
if rendering then return true end
end)

hook.Add("PostDrawOpaqueRenderables", overlay, function(_, depth, skybox)
if not rendering or depth or skybox then return end

for i, pose in ipairs(poses) do
if IsValid(pose.entity) then pose.entity:DrawModel() end

if IsValid(pose.held) then pose.held:DrawModel() end

render.DrawLine(pose.eyes, pose.eyes + pose.aim:Forward() * 180, colors[i], true)
end
end)

viewport.Paint = function(self, w, h)
view.x, view.y = self:LocalToScreen(0, 0)
view.w, view.h = w, h
rendering = true
render.RenderView(view)
rendering = false
end

overlay.OnRemove = function()
hook.Remove("PrePlayerDraw", overlay)
hook.Remove("PostDrawOpaqueRenderables", overlay)
clearModels(poses)

if IsValid(frame.Body) then frame.Body:SetVisible(true) end
end
end

function Paradox.Logs.OpenReplay(frame, id)
pending, parent = id, frame
timer.Create("Paradox.Logs.Replay", 0.3, 1, function()
if not IsValid(frame) then return end

net.Start("Paradox.Logs.Fight")
net.WriteUInt(id, 32)
net.SendToServer()
end)
end

net.Receive("Paradox.Logs.Fight", function()
if net.ReadUInt(32) ~= pending or not IsValid(parent) or not parent.Body:IsVisible() then return end

if not net.ReadBool() then return Paragon.Notify(false, "Ce replay est indisponible.") end

parent.Body:SetVisible(false)
showReplay(parent, {{readPose(), readPose()}, {readPose(), readPose()}})
end)

