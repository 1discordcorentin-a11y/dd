-- oink.industries
-- lua source: @militaryrp/gamemode/modules/characters/cl_menu_stage.lua


local UI = Paradox.UI
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI

ParadoxMRP.Characters = ParadoxMRP.Characters or {}
local M = {
currentPage = "home",
activeSlot = 1,
editorErrorText = "",
editorSubmitting = false,
colModalVeil = Color(8, 10, 14, 168),
colTrackBg = Color(255, 255, 255, 20),
colSyncShimmer = Color(255, 255, 255, 70),
}
ParadoxMRP.Characters._cl = M

local syncState = {
active = false,
transitioning = false,
transitionStart = 0,
transitionDuration = 0.5,
stage = 1,
total = 5,
targetFrac = 0.08,
displayFrac = 0,
label = "Connexion au serveur…",
failed = false,
readyAt = nil,
openedAt = 0,
retried = false,
}

local syncStepDefs = {
{ minStage = 2, icon = "user", label = "Compte" },
{ minStage = 3, icon = "shield", label = "Grades MRBS" },
{ minStage = 4, icon = "map", label = "Secteurs" },
{ minStage = 5, icon = "group", label = "Personnages" },
{ minStage = 6, icon = "gun", label = "Armes et armurerie" },
}

local syncStageTargets = {
[1] = 0.08,
[2] = 0.16,
[3] = 0.24,
[4] = 0.32,
[5] = 0.4,
}

local draft = {
faction = "france",
sex = "homme",
face = 1,
first = "",
last = "",
age = "22",
description = "",
}

local state = {
ready = false,
maxSlots = 1,
hasShopSlot = false,
isVIP = false,
boutiquePoints = 0,
characters = {},
}

M.syncState = syncState
M.syncStepDefs = syncStepDefs
M.syncStageTargets = syncStageTargets
M.draft = draft
M.state = state

function M.requestCharacters()
net.Start("ParadoxMRP:Characters")
net.SendToServer()
end

function M.formatPB(value)
local int = math.floor(math.max(0, tonumber(value) or 0))
return string.Trim(tostring(int):reverse():gsub("(%d%d%d)", "%1 "):reverse()) .. " PB"
end

function M.getSlotKind(index)
if state.characters[index] then return "occupied" end
if index <= state.maxSlots then return "free" end
if not state.hasShopSlot and (index == 2 or (index == 3 and state.isVIP)) then
return "shop"
end
return "vip"
end



function M.availableFaces(pool)
local faces = {}
for index, path in ipairs(pool) do
if util.IsValidModel(path) then
faces[#faces + 1] = { index = index, path = path }
end
end
return faces
end

local cameraNames = { "Vue buste", "Vue visage", "Vue entière" }

function M.addPreview(parent, width, height, u, place, path, skin)
local host = place(vgui.Create("EditablePanel", parent), width * 0.5 - 464, 0, 928, height)
host:SetZPos(-2)
host:SetPaintBackgroundEnabled(false)
local view, panel = 1, nil

local function show(model)
path = model
if IsValid(panel) then panel:Remove() end
if not path or path == "" or not util.IsValidModel(path) then
panel = UI.Create("DLabel", host)
panel:Dock(FILL)
panel:SetContentAlignment(5)
panel:SetFont(MRPUI.Font("action"))
panel:SetText("Aperçu indisponible")
panel:SetTextColor(C.muted)
return
end

panel = MRPUI.ModelPreview(host, path, 0, 0, host:GetWide(), host:GetTall(), {
angle = -16, skin = skin or 0, interactive = true,
bust = view == 1, headroom = 0.1, head = view == 2,
})
panel:SetCursor("sizewe")
end

show(path)
local function switchCamera(button)
view = (view % #cameraNames) + 1
show(path)
button:SetTooltip(cameraNames[view % #cameraNames + 1] .. " · Glisser pour tourner, molette pour zoomer")
end

return show, switchCamera
end

function M.startStage()
hook.Add("ShouldDrawLocalPlayer", "ParadoxMRP:CharCarouselHideLocal", function() return false end)
hook.Add("PreDrawViewModel", "ParadoxMRP:CharCarouselHideViewModel", function() return true end)
hook.Add("HUDShouldDraw", "ParadoxMRP:CharCarouselHideHUD", function(name)
if name ~= "CHudGMod" then return false end
end)
end

function M.stopStage()
hook.Remove("ShouldDrawLocalPlayer", "ParadoxMRP:CharCarouselHideLocal")
hook.Remove("PreDrawViewModel", "ParadoxMRP:CharCarouselHideViewModel")
hook.Remove("HUDShouldDraw", "ParadoxMRP:CharCarouselHideHUD")
end

