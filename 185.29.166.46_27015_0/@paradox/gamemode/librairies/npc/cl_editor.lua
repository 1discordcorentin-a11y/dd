-- oink.industries
-- lua source: @paradox/gamemode/librairies/npc/cl_editor.lua
local NPC, UI, AdminAction = Paradox.NPC, Paradox.UI, Paradox.NPC.AdminAction
local TAG, HINT_TEXT = "Paradox:NPCEditor", "Déplacer / tourner : Physgun puis perma_save"
local ACTION_BITS, ENT_BITS, COUNT_BITS, PERMA_BITS, ADMIN_CD = 3, 13, 12, 32, 0.25
local WIN_W, WIN_H, GAP, ROW_H, ROW_PAD, DEL_W = 0.3, 0.65, 8, 44, 12, 112
local screenW, screenH = ScrW(), ScrH()
local window, npcList, selectedDefID = nil, {}, nil

local function closeWindow()
if not IsValid(window) then return end

window:Remove()
window = nil
end

local function sendAdmin(action, writeFn)
if not Paradox.Cooldown("Paradox:NPCAdmin", LocalPlayer(), ADMIN_CD) then return false end

net.Start("Paradox:NPCAdmin")
net.WriteUInt(action, ACTION_BITS)

if writeFn then writeFn() end

net.SendToServer()

return true
end

local function confirmDelete(entIndex)
Derma_Query("Supprimer définitivement ce PNJ ?", "Éditeur de PNJ", "Supprimer", function()
sendAdmin(AdminAction.Delete, function() net.WriteUInt(entIndex, ENT_BITS) end)
end, "Annuler")
end

local function openEditor()
closeWindow()
local gap = UI.Scale(GAP)
window = UI.Create("DFrame")
window:SetTitle("Éditeur de PNJ")
window:SetSize(screenW * WIN_W, screenH * WIN_H)
window:Center()
window:MakePopup()
window.OnRemove = function(self) if window == self then window = nil end end

local function addTop(class, parent)
local panel = UI.Create(class, parent or window)
panel:Dock(TOP)
panel:DockMargin(0, 0, 0, gap)

return panel
end

local defBox = addTop("DComboBox")
defBox:SetSortItems(false)

if selectedDefID and not NPC.Definitions[selectedDefID] then selectedDefID = nil end

for id, def in SortedPairs(NPC.Definitions) do
selectedDefID = selectedDefID or id
defBox:AddChoice(def.name .. " (" .. id .. ")", id, id == selectedDefID)
end

defBox.OnSelect = function(_, _, _, id) selectedDefID = id end

local spawnBtn = addTop("DButton")
spawnBtn:SetText("Placer ici")
spawnBtn.DoClick = function()
if not selectedDefID then return LocalPlayer():ParadoxNotify("Aucune définition PNJ enregistrée.", 1) end

sendAdmin(AdminAction.Spawn, function() net.WriteString(selectedDefID) end)
end

local hint = addTop("DLabel")
hint:SetText(HINT_TEXT)
hint:SetTextColor(UI.Theme.colors.muted)
hint:SetWrap(true)
hint:SetAutoStretchVertical(true)

local scroll = UI.Scroll(window)

if #npcList == 0 then return UI.EmptyNotice(scroll, "Aucun PNJ actif sur cette carte.") end

for i = 1, #npcList do
local entry = npcList[i]
local def = NPC.Definitions[entry.defID]
local row = addTop("DPanel", scroll)
row:SetTall(UI.Scale(ROW_H))
row:DockPadding(UI.Scale(ROW_PAD), 0, 0, 0)

local del = UI.Create("DButton", row)
del:Dock(RIGHT)
del:SetWide(UI.Scale(DEL_W))
del:SetText("Supprimer")
del.DoClick = function() confirmDelete(entry.entIndex) end

local lbl = UI.Create("DLabel", row)
lbl:Dock(FILL)
lbl:SetText((entry.permaID > 0 and ("#" .. entry.permaID .. " — ") or "") .. (def and def.name or entry.defID))
end
end

net.Receive("Paradox:NPCAdmin", function()
if net.ReadUInt(ACTION_BITS) ~= AdminAction.List then return end

npcList = {}

for i = 1, net.ReadUInt(COUNT_BITS) do
npcList[i] = {entIndex = net.ReadUInt(ENT_BITS), permaID = net.ReadUInt(PERMA_BITS), defID = net.ReadString()}
end

if IsValid(window) then openEditor() end
end)

concommand.Add("paradox_npc_editor", function()
local ply = LocalPlayer()

if not IsValid(ply) or CAMI.PlayerHasAccess(ply, "paradoxrp:persistence") ~= true then return end

sendAdmin(AdminAction.List)
openEditor()
end)

local function refreshLayout()
screenW, screenH = ScrW(), ScrH()

if IsValid(window) then openEditor() end
end

hook.Add("OnScreenSizeChanged", TAG, refreshLayout)
hook.Add("Paradox.UIScaleChanged", TAG, refreshLayout)
hook.Add("ShutDown", TAG, closeWindow)

