-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_spawnmenu_patches.lua



local UI = Paradox.UI
local Opt = UI.SpawnMenuOpt
local internal = Opt._internal
local PATCH_VERSION = 2

local rawAddPropsOfParent = nil
local addPropsDepth = 0

local function patchSpawnmenuContentType()
if not istable(spawnmenu) or not isfunction(spawnmenu.GetContentType) then return end
if spawnmenu.ParadoxOptGetContentType then return end
local rawGet = spawnmenu.GetContentType
internal.setRawGetContentType(rawGet)
spawnmenu.ParadoxOptGetContentType = true
spawnmenu.GetContentType = function(name)
local rawFn = rawGet(name)
if internal.getCaptureDepth() <= 0 or not isfunction(rawFn) then
return rawFn
end
return internal.getCaptureWrapper(name, rawFn)
end
end

local function patchContentContainer()
if not istable(vgui) or not isfunction(vgui.GetControlTable) then return end
local tbl = vgui.GetControlTable("ContentContainer")
if not istable(tbl) or tbl.paradoxOptPatchVersion == PATCH_VERSION then return end
if tbl.paradoxOptInstalled and not tbl.paradoxOrigSaved then return end

tbl.paradoxOptInstalled = true
tbl.paradoxOptPatchVersion = PATCH_VERSION
if not tbl.paradoxOrigSaved then
tbl.paradoxOrigSaved = true
tbl.paradoxOrigInit = tbl.Init
tbl.paradoxOrigAdd = tbl.Add
tbl.paradoxOrigLayout = tbl.Layout
tbl.paradoxOrigClear = tbl.Clear
tbl.paradoxOrigGetCount = tbl.GetCount
tbl.paradoxOrigContentsToTable = tbl.ContentsToTable
tbl.paradoxOrigCopy = tbl.Copy
tbl.paradoxOrigOnRemove = tbl.OnRemove
end

local rawInit = tbl.paradoxOrigInit
local rawAdd = tbl.paradoxOrigAdd
local rawLayout = tbl.paradoxOrigLayout
local rawClear = tbl.paradoxOrigClear
local rawGetCount = tbl.paradoxOrigGetCount
local rawContentsToTable = tbl.paradoxOrigContentsToTable
local rawCopy = tbl.paradoxOrigCopy
local rawOnRemove = tbl.paradoxOrigOnRemove
local stockTileLayout = vgui.GetControlTable("DTileLayout")
local stockLayoutTiles = istable(stockTileLayout) and stockTileLayout.LayoutTiles or nil
local stockPerformLayout = istable(stockTileLayout) and stockTileLayout.PerformLayout or nil

tbl.Init = function(self, ...)
self.paradoxContentContainer = true
self.paradoxLoadedBottom = 0
if rawInit then rawInit(self, ...) end
if IsValid(self.IconList) then
local iconList = self.IconList
if stockLayoutTiles and iconList.LayoutTiles == stockLayoutTiles then
iconList.LayoutTiles = internal.fastLayoutTiles
end
if isfunction(iconList.Layout) then
local rawIconListLayout = iconList.Layout
iconList.ParadoxRawLayout = rawIconListLayout
iconList.Layout = function(listSelf)
if self.paradoxBatching then
self.paradoxLayoutDirty = true
internal.registerDirtyLayout(self)
return
end
return rawIconListLayout(listSelf)
end
end
local rawIconListPerform = iconList.PerformLayout or stockPerformLayout
if isfunction(rawIconListPerform) then
iconList.PerformLayout = function(listSelf, w, h)
local result = rawIconListPerform(listSelf, w, h)
internal.markContainerLaidOut(self)
return result
end
end
end
end

tbl.ParadoxFlushLayout = function(self)
if IsValid(self.IconList) then
if isfunction(self.IconList.ParadoxRawLayout) then
self.IconList:ParadoxRawLayout()
elseif isfunction(self.IconList.Layout) then
self.IconList:Layout()
end
end
if isfunction(self.InvalidateLayout) then
self:InvalidateLayout()
end
end

tbl.Layout = function(self)
if self.paradoxBatching or internal.isOptEnabled() then
self.paradoxLayoutDirty = true
internal.registerDirtyLayout(self)
return
end
if rawLayout then return rawLayout(self) end
end

tbl.Add = function(self, pnl)
if IsValid(pnl) then
pnl.paradoxLaidOut = false
if pnl.paradoxPendingModel or pnl.paradoxPendingMaterial then
internal.queueIconForHydration(self, pnl)
end
end
if self.paradoxBatching then
self.IconList:Add(pnl)
if pnl.InstallMenu then pnl:InstallMenu(self) end
self.paradoxLayoutDirty = true
internal.registerDirtyLayout(self)
return
end
if rawAdd then return rawAdd(self, pnl) end
end

tbl.Clear = function(self)
Opt.CancelQueue(self)
if rawClear then return rawClear(self) end
end

tbl.GetCount = function(self)
local base = rawGetCount and rawGetCount(self) or 0
return base + Opt.GetPendingCount(self)
end

tbl.ContentsToTable = function(self)
local queue = self.paradoxQueue
if not queue then
return rawContentsToTable and rawContentsToTable(self) or {}
end
local allDirect = queue.folderScan == nil
if allDirect then
local items = queue.items
for i = queue.index, queue.count do
local kind = items[i].type
if kind ~= "model" and kind ~= "header" then
allDirect = false
break
end
end
end
if not allDirect then
Opt.FlushQueue(self)
return rawContentsToTable and rawContentsToTable(self) or {}
end
local tab = rawContentsToTable and rawContentsToTable(self) or {}
local items = queue.items
for i = queue.index, queue.count do
internal.serializePendingDescriptor(items[i], tab)
end
return tab
end

tbl.Copy = function(self)
local queue = self.paradoxQueue
local copy = rawCopy and rawCopy(self) or nil
if IsValid(copy) and queue then
local cloned = {}
local items = queue.items
for i = queue.index, queue.count do
cloned[#cloned + 1] = items[i]
end
if #cloned > 0 then
Opt.EnqueueItems(copy, cloned)
end
end
return copy
end

tbl.OnRemove = function(self)
Opt.CancelQueue(self)
if rawOnRemove then return rawOnRemove(self) end
end
end

local function patchSpawnIcon()
if not istable(vgui) or not isfunction(vgui.GetControlTable) then return end
local tbl = vgui.GetControlTable("SpawnIcon")
if not istable(tbl) or tbl.paradoxOptPatchVersion == PATCH_VERSION then return end
if tbl.paradoxOptInstalled and not tbl.paradoxOrigSaved then return end

tbl.paradoxOptInstalled = true
tbl.paradoxOptPatchVersion = PATCH_VERSION
if not tbl.paradoxOrigSaved then
tbl.paradoxOrigSaved = true
tbl.paradoxOrigSetModel = tbl.SetModel
tbl.paradoxOrigRebuild = tbl.RebuildSpawnIcon
tbl.paradoxOrigRebuildEx = tbl.RebuildSpawnIconEx
end

local rawSetModel = tbl.paradoxOrigSetModel
local rawRebuild = tbl.paradoxOrigRebuild
local rawRebuildEx = tbl.paradoxOrigRebuildEx

tbl.SetModel = function(self, mdl, iSkin, bodyGroups)
if not internal.isOptEnabled() then
self.paradoxPendingModel = nil
if IsValid(self.Icon) and isfunction(self.Icon.SetVisible) then
self.Icon:SetVisible(true)
end
return rawSetModel(self, mdl, iSkin, bodyGroups)
end
local container = internal.resolveOwningContainer(self)
local inSpawnMenu = container ~= nil or self.paradoxLazyModel or internal.isDescendantOfSpawnMenu(self)
if not inSpawnMenu or not mdl then
return rawSetModel(self, mdl, iSkin, bodyGroups)
end

local skinId = iSkin or 0
local body = bodyGroups
if string.len(tostring(body)) ~= 9 then body = "000000000" end

self:SetModelName(mdl)
self:SetSkinID(skinId)
self.m_strBodyGroups = body

local pending = self.paradoxPendingModel
if pending then
pending[1], pending[2], pending[3] = mdl, skinId, body
else
self.paradoxPendingModel = { mdl, skinId, body }
end

if IsValid(self.Icon) and isfunction(self.Icon.SetVisible) then
self.Icon:SetVisible(false)
end
if isfunction(self.SetTooltip) then
if skinId > 0 then
self:SetTooltip(string.format("%s (Skin %i)", mdl, skinId + 1))
else
self:SetTooltip(tostring(mdl))
end
end
internal.queueIconForHydration(container, self)
end

if isfunction(rawRebuild) then
tbl.RebuildSpawnIcon = function(self, ...)
Opt.HydrateSpawnIcon(self)
return rawRebuild(self, ...)
end
end
if isfunction(rawRebuildEx) then
tbl.RebuildSpawnIconEx = function(self, ...)
Opt.HydrateSpawnIcon(self)
return rawRebuildEx(self, ...)
end
end
end

local function patchContentIcon()
if not istable(vgui) or not isfunction(vgui.GetControlTable) then return end
local tbl = vgui.GetControlTable("ContentIcon")
if not istable(tbl) or tbl.paradoxOptPatchVersion == PATCH_VERSION then return end

tbl.paradoxOptInstalled = true
tbl.paradoxOptPatchVersion = PATCH_VERSION
if not tbl.paradoxOrigSetMaterial then
tbl.paradoxOrigSetMaterial = tbl.SetMaterial
end

local rawSetMaterial = tbl.paradoxOrigSetMaterial

tbl.SetMaterial = function(self, name)
if istable(self._mrpLabelCache) then
self._mrpLabelCache.matChecked = false
end

if not internal.isOptEnabled() or not isstring(name) then
self.paradoxPendingMaterial = nil

return rawSetMaterial(self, name)
end

self.m_MaterialName = name

local cached = internal.getMaterialCache(name)
if cached ~= nil then
self.paradoxPendingMaterial = nil
if IsValid(self.Image) and isfunction(self.Image.SetMaterial) then
self.Image:SetMaterial(cached or nil)
end

return
end

self.paradoxPendingMaterial = name
if IsValid(self.Image) and isfunction(self.Image.SetMaterial) then
self.Image:SetMaterial(nil)
end

local container = internal.resolveOwningContainer(self)
if container then
internal.queueIconForHydration(container, self)
end
end
end

local function wrapPopulateNode(node)
if not IsValid(node) or node.paradoxOptPopulate or not isfunction(node.DoPopulate) then return end
node.paradoxOptPopulate = true
local rawDoPopulate = node.DoPopulate
node.DoPopulate = function(self, ...)
if not internal.isOptEnabled() then
return rawDoPopulate(self, ...)
end
internal.beginCapture()
local result = rawDoPopulate(self, ...)
internal.endCapture()
return result
end
end

local function wrapTreeNodesRecursive(parentNode)
if not IsValid(parentNode) or not IsValid(parentNode.ChildNodes) then return end
local children = parentNode.ChildNodes:GetChildren()
for i = 1, #children do
local child = children[i]
wrapPopulateNode(child)
wrapTreeNodesRecursive(child)
end
end

local function patchAddPropsOfParent()
if not isfunction(_G.AddPropsOfParent) or _G.AddPropsOfParent == Opt._wrappedAddPropsOfParent then
return
end
rawAddPropsOfParent = _G.AddPropsOfParent
local wrapped = function(pnlContent, node, parentid, customProps)
addPropsDepth = addPropsDepth + 1
local result = rawAddPropsOfParent(pnlContent, node, parentid, customProps)
addPropsDepth = addPropsDepth - 1
if addPropsDepth == 0 and IsValid(node) then
wrapTreeNodesRecursive(node)
end
return result
end
Opt._wrappedAddPropsOfParent = wrapped
_G.AddPropsOfParent = wrapped
end

local function showAddonEmptyNotice(viewPanel, title, wsid)
if not IsValid(viewPanel) then return end
local phrase = language and isfunction(language.GetPhrase)
and language.GetPhrase("spawnmenu.failedtofindmodels") or "Failed to find models"
local text = "<font=ContentHeader>" .. phrase .. "\n\n"
.. tostring(title) .. " (ID: " .. tostring(wsid) .. ")</font>"
local msg = vgui.Create("Panel", viewPanel)
msg.Paint = function(s)
local parentW = IsValid(s:GetParent()) and s:GetParent():GetWide() or 400
if not s.paradoxMarkup or s.paradoxMarkupW ~= parentW then
s.paradoxMarkupW = parentW
s.paradoxMarkupShadow = markup.Parse("<colour=0,0,0,130>" .. text .. "</colour>", parentW)
s.paradoxMarkup = markup.Parse(text, parentW)
s:SetSize(s.paradoxMarkup:GetWidth(), s.paradoxMarkup:GetHeight())
end
s.paradoxMarkupShadow:Draw(2, 2)
s.paradoxMarkup:Draw(0, 0)
end
viewPanel:Add(msg)
end

local function wrapGameFolderNode(gameNode)
if not IsValid(gameNode) or gameNode.paradoxOptGameNode or not isfunction(gameNode.OnNodeSelected) then
return
end
gameNode.paradoxOptGameNode = true
local rawOnSelected = gameNode.OnNodeSelected
gameNode.OnNodeSelected = function(self, selectedNode)
if not internal.isOptEnabled() then
return rawOnSelected(self, selectedNode)
end
internal.beginCapture()
local result = rawOnSelected(self, selectedNode)
internal.endCapture()
return result
end
end

local function wrapAddonNode(addonNode, viewPanel, pnlContent)
if not IsValid(addonNode) or addonNode.paradoxOptAddonNode or not isstring(addonNode.searchPath) then
return
end
addonNode.paradoxOptAddonNode = true
local rawDoClick = addonNode.DoClick
addonNode.DoClick = function(self)
if not internal.isOptEnabled() or not IsValid(viewPanel) or not IsValid(pnlContent) then
if isfunction(rawDoClick) then return rawDoClick(self) end
return
end
viewPanel:Clear()
pnlContent:SwitchPanel(viewPanel)
local title = self.searchPath
local wsid = self.wsid
Opt.EnqueueItems(viewPanel, {}, {
folderScan = {
folders = { "models/" },
index = 1,
path = title,
anyAdded = false,
onEmpty = function(container)
showAddonEmptyNotice(container, title, wsid)
end,
},
})
end
end

local function wrapBrowseChild(child, viewPanel, pnlContent)
if not IsValid(child) then return end
if isstring(child.searchPath) then
wrapAddonNode(child, viewPanel, pnlContent)
elseif isfunction(child.OnNodeSelected) then
wrapGameFolderNode(child)
end
end

local function optimizeBrowseBranch(branch)
local viewPanel = branch.ViewPanel
local pnlContent = branch.pnlContent
if not IsValid(viewPanel) or not IsValid(pnlContent) then return end

if IsValid(branch.ChildNodes) then
local children = branch.ChildNodes:GetChildren()
for i = 1, #children do
wrapBrowseChild(children[i], viewPanel, pnlContent)
end
end
if branch.paradoxOptBranchHook then return end
branch.paradoxOptBranchHook = true

local rawOnNodeAdded = branch.OnNodeAdded
branch.OnNodeAdded = function(self, newNode)
if isfunction(rawOnNodeAdded) then rawOnNodeAdded(self, newNode) end
if istable(timer) and isfunction(timer.Simple) then
timer.Simple(0, function()
wrapBrowseChild(newNode, viewPanel, pnlContent)
end)
return
end
wrapBrowseChild(newNode, viewPanel, pnlContent)
end
end

local function optimizeBrowseRoot(browseNode)
if not IsValid(browseNode) or not IsValid(browseNode.ChildNodes) then return end
local roots = browseNode.ChildNodes:GetChildren()
for i = 1, #roots do
optimizeBrowseBranch(roots[i])
end
end

local function buildCategorizedList(listName, nameOverrides)
local categorised = {}
for key, entry in pairs(list.Get(listName)) do
if listName ~= "Weapon" or entry.Spawnable then
if not entry.Category then entry.Category = entry.category end
local catName = entry.Category
if nameOverrides then catName = nameOverrides[catName] or catName end
local category = language and isfunction(language.GetPhrase)
and language.GetPhrase(catName or "#spawnmenu.category.other")
or (catName or "#spawnmenu.category.other")
if not isstring(category) then category = tostring(category) end
categorised[category] = categorised[category] or {}
entry.SpawnName = key
if not entry.PrintName then entry.PrintName = entry.Name end
categorised[category][#categorised[category] + 1] = entry
end
end
return categorised
end

local function installProgressiveListCategory(node, tree, catName, options)
if not IsValid(node) or node.paradoxOptListNode then return end
node.paradoxOptListNode = true
local rawDoPopulate = node.DoPopulate
node.DoPopulate = function(self)
if not internal.isOptEnabled() then
if isfunction(rawDoPopulate) then return rawDoPopulate(self) end
return
end
if IsValid(self.PropPanel) then return end

self.PropPanel = vgui.Create("ContentContainer", tree.ContentPanel)
self.PropPanel:SetVisible(false)
self.PropPanel:SetTriggerSpawnlistChange(false)
self.PropPanel.SubCategories = {}

local allCats = buildCategorizedList(tree.ContentListName, options.TranslateNames)
local items = allCats[catName]
if not istable(items) then return end

local subCats = {}
local subCatOrder = {}
for _, entry in pairs(items) do
local rawSub = entry.SubCategory or ""
local subCat = language and isfunction(language.GetPhrase)
and language.GetPhrase(rawSub) or rawSub
if not subCats[subCat] then
subCats[subCat] = {}
subCatOrder[#subCatOrder + 1] = subCat
end
local rawSort = entry[options.SortName]
local sortName = rawSort and language and isfunction(language.GetPhrase)
and language.GetPhrase(rawSort) or (rawSort or entry.SpawnName or "")
subCats[subCat][#subCats[subCat] + 1] = { item = entry, sortName = tostring(sortName) }
end

table.sort(subCatOrder)
local work = {}
local createFn = tree.CreateIconFunc
for sIdx = 1, #subCatOrder do
local subCatName = subCatOrder[sIdx]
self.PropPanel.SubCategories[subCatName] = {}
if subCatName ~= "" then
work[#work + 1] = { kind = "list_header", text = subCatName, subCat = subCatName }
end
local subItems = subCats[subCatName]
table.sort(subItems, function(a, b) return string.lower(a.sortName) < string.lower(b.sortName) end)
for j = 1, #subItems do
work[#work + 1] = {
kind = "list_item",
item = subItems[j].item,
createFn = createFn,
subCat = subCatName,
}
end
end

Opt.EnqueueItems(self.PropPanel, work)
end
end

local function patchSpawnmenuContentPanel()
if not istable(vgui) or not isfunction(vgui.GetControlTable) then return end
local tbl = vgui.GetControlTable("SpawnmenuContentPanel")
if not istable(tbl) or tbl.paradoxOptPatchVersion == PATCH_VERSION then return end
if tbl.paradoxOptInstalled and not tbl.paradoxOrigSaved then return end

tbl.paradoxOptInstalled = true
tbl.paradoxOptPatchVersion = PATCH_VERSION
if not tbl.paradoxOrigSaved then
tbl.paradoxOrigSaved = true
tbl.paradoxOrigPopulateFromList = tbl.PopulateFromList
tbl.paradoxOrigSwitchPanel = tbl.SwitchPanel
end

local rawPopulateFromList = tbl.paradoxOrigPopulateFromList
if isfunction(rawPopulateFromList) then
tbl.PopulateFromList = function(self, listName, tree, options)
if not internal.isOptEnabled() or not IsValid(tree) then
return rawPopulateFromList(self, listName, tree, options)
end
local deferredNode = nil
local rawAddNode = tree.AddNode
local rawFirstClick = nil
tree.AddNode = function(treeSelf, ...)
local node = rawAddNode(treeSelf, ...)
if not deferredNode and IsValid(node) and isfunction(node.InternalDoClick) then
deferredNode = node
rawFirstClick = node.InternalDoClick
node.InternalDoClick = function() end
end
return node
end

rawPopulateFromList(self, listName, tree, options)
tree.AddNode = rawAddNode

if istable(tree.Categories) then
for catName, catNode in pairs(tree.Categories) do
installProgressiveListCategory(catNode, tree, catName, options)
end
end

if IsValid(deferredNode) and isfunction(rawFirstClick) then
deferredNode.InternalDoClick = rawFirstClick
deferredNode:InternalDoClick()
end
end
end

local rawSwitchPanel = tbl.paradoxOrigSwitchPanel
if isfunction(rawSwitchPanel) then
tbl.SwitchPanel = function(self, panel)
local result = rawSwitchPanel(self, panel)
if IsValid(panel) then
panel.paradoxHydrateDirty = true
if panel.paradoxQueue then internal.registerQueue(panel) end
if panel.paradoxPendingHydrate then internal.registerHydrateContainer(panel) end
end
return result
end
end
end

function Opt.OptimizeContentPanel(panel)
if not IsValid(panel) or panel.paradoxOptContentPanel then return end
panel.paradoxOptContentPanel = true
if IsValid(panel.OldSpawnlists) then
optimizeBrowseRoot(panel.OldSpawnlists)
end
if IsValid(panel.ContentNavBar) and IsValid(panel.ContentNavBar.Tree) then
wrapTreeNodesRecursive(panel.ContentNavBar.Tree:Root())
end
end

local function findSheetItemByTab(sheet, tabButton)
if not IsValid(sheet) or not istable(sheet.CreationTabs) then return nil end
for _, item in pairs(sheet.CreationTabs) do
if item.Tab == tabButton then return item end
end
return nil
end

local function patchCreationMenu()
if not istable(vgui) or not isfunction(vgui.GetControlTable) then return end
local tbl = vgui.GetControlTable("CreationMenu")
if not istable(tbl) or tbl.paradoxOptPatchVersion == PATCH_VERSION then return end
if tbl.paradoxOptInstalled and not tbl.paradoxOrigSaved then return end

tbl.paradoxOptInstalled = true
tbl.paradoxOptPatchVersion = PATCH_VERSION
local baseSheet = vgui.GetControlTable("DPropertySheet")
if not tbl.paradoxOrigSaved then
tbl.paradoxOrigSaved = true
tbl.paradoxOrigPopulate = tbl.Populate
tbl.paradoxOrigSetActiveTab = tbl.SetActiveTab or (istable(baseSheet) and baseSheet.SetActiveTab) or nil
end

local rawPopulate = tbl.paradoxOrigPopulate
local rawSetActiveTab = tbl.paradoxOrigSetActiveTab

tbl.EnsureTabPopulated = function(self, item)
if not istable(item) or item.paradoxPopulated then
return item and item.ContentPanel or nil
end
if not IsValid(item.Panel) or not istable(item.paradoxTabSpec)
or not isfunction(item.paradoxTabSpec.Function) then
return nil
end
item.paradoxPopulated = true
local childpnl = item.paradoxTabSpec.Function()
if IsValid(childpnl) then
childpnl:SetParent(item.Panel)
childpnl:Dock(FILL)
item.ContentPanel = childpnl
Opt.OptimizeContentPanel(childpnl)
if hook and isfunction(hook.Run) then
hook.Run("Paradox.SpawnMenuTabPopulated", self, item, childpnl, item.paradoxTabKey)
end
end
return childpnl
end

tbl.EnsureTabPopulatedById = function(self, id)
if not istable(self.CreationTabs) then return nil end
return self:EnsureTabPopulated(self.CreationTabs[id])
end

tbl.Populate = function(self)
if not internal.isOptEnabled() then
return rawPopulate(self)
end
local tabs = spawnmenu.GetCreationTabs()
local firstKey = nil
for key, spec in SortedPairsByMemberValue(tabs, "Order") do
local pnl = vgui.Create("Panel")
local tab = self:AddSheet(key, pnl, spec.Icon, nil, nil, spec.Tooltip)
tab.paradoxTabKey = key
tab.paradoxTabSpec = spec
tab.paradoxPopulated = false
self.CreationTabs[key] = tab
if not firstKey then firstKey = key end
end

timer.Simple(0, function()
if not IsValid(self) then return end
local activeItem = findSheetItemByTab(self, self:GetActiveTab())
or (firstKey and self.CreationTabs[firstKey]) or nil
if activeItem then
self:EnsureTabPopulated(activeItem)
end
end)
end

tbl.SetActiveTab = function(self, activeTab)
local item = findSheetItemByTab(self, activeTab)
if item and not item.paradoxPopulated then
self:EnsureTabPopulated(item)
end
if isfunction(rawSetActiveTab) then
return rawSetActiveTab(self, activeTab)
end
end
end

function Opt.Install()
patchSpawnmenuContentType()
patchContentContainer()
patchSpawnIcon()
patchContentIcon()
patchAddPropsOfParent()
patchSpawnmenuContentPanel()
patchCreationMenu()
end

Opt.Install()

if concommand and isfunction(concommand.Add) then
concommand.Add("paradox_ui_spawnmenu_stats", function()
local stats = Opt.GetStats()
local cc = vgui.GetControlTable("ContentContainer")
local si = vgui.GetControlTable("SpawnIcon")
local ci = vgui.GetControlTable("ContentIcon")
local cm = vgui.GetControlTable("CreationMenu")
local cp = vgui.GetControlTable("SpawnmenuContentPanel")
print(string.format(
"[Paradox.UI.SpawnMenuOpt] enabled=%s patches=(CC:%s SI:%s CI:%s CM:%s CP:%s) queues=%d queued=%d pendingHydrate=%d hydrated=(cached:%d uncached:%d mat:%d) backoffs=%d",
tostring(stats.enabled),
tostring(istable(cc) and cc.paradoxOptInstalled == true),
tostring(istable(si) and si.paradoxOptInstalled == true),
tostring(istable(ci) and ci.paradoxOptInstalled == true),
tostring(istable(cm) and cm.paradoxOptInstalled == true),
tostring(istable(cp) and cp.paradoxOptInstalled == true),
stats.activeQueues, stats.queuedItems, stats.pendingHydrate,
stats.hydratedCached, stats.hydratedUncached, stats.hydratedMaterials,
stats.backoffs or 0
))
end)
end

if hook and isfunction(hook.Add) then
hook.Add("PreReloadToolsMenu", "Paradox.UI.SpawnMenuOpt.Install", Opt.Install)
hook.Add("SpawnMenuCreated", "Paradox.UI.SpawnMenuOpt.Created", function(menu)
Opt.Install()
if IsValid(menu) and IsValid(menu.CreateMenu) and istable(menu.CreateMenu.CreationTabs) then
for _, item in pairs(menu.CreateMenu.CreationTabs) do
if IsValid(item.ContentPanel) then
Opt.OptimizeContentPanel(item.ContentPanel)
end
end
end
end)
hook.Add("SpawnMenuOpened", "Paradox.UI.SpawnMenuOpt.Opened", function()
if not internal.isOptEnabled() then return end
if IsValid(g_SpawnMenu) and IsValid(g_SpawnMenu.CreateMenu) then
local createMenu = g_SpawnMenu.CreateMenu
if isfunction(createMenu.EnsureTabPopulated) then
local activeItem = findSheetItemByTab(createMenu, createMenu:GetActiveTab())
if activeItem then
createMenu:EnsureTabPopulated(activeItem)
end
end
end
internal.markAllHydrateDirty()
end)
hook.Add("GameContentChanged", "Paradox.UI.SpawnMenuOpt.ClearCaches", function()
internal.clearCaches()
end)
hook.Add("Think", "Paradox.UI.SpawnMenuOpt.Queue", function()
Opt.Step(false)
end)
end

