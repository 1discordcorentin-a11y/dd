-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_spawnmenu_opt.lua


Paradox = Paradox or {}
Paradox.UI = Paradox.UI or {}

local UI = Paradox.UI
local Opt = UI.SpawnMenuOpt or {}
UI.SpawnMenuOpt = Opt

Opt.Config = Opt.Config or {
enabled = true,
initialBatch = 6,
batchSize = 4,
spawnInterval = 0.035,
frameBudget = 0.0025,
loadAheadPx = 220,
hydrateCachedPerTick = 2,
hydrateCachedInterval = 0.035,
hydrateUncachedPerTick = 1,
hydrateUncachedInterval = 0.12,
hydrateMaterialsPerTick = 3,
hydrateBudget = 0.002,
viewportBufferPx = 160,
maxFrameTime = 0.035,
backoffSeconds = 0.08,
maxFoldersPerFrame = 2,
}

local cvarEnabled
if isfunction(CreateClientConVar) then
cvarEnabled = CreateClientConVar("paradox_ui_spawnmenu_opt", "1", true, false,
"Enable Paradox.UI scroll-driven spawnmenu loading and adaptive icon hydration.", 0, 1)
end

local state = Opt._state
if not istable(state) then
state = {
activeQueues = {},
activeQueueMap = {},
hydrateContainers = {},
hydrateContainerMap = {},
looseHydrateIcons = {},
dirtyLayoutContainers = {},
dirtyLayoutMap = {},
materialCache = {},
spawnIconDiskCache = {},
captureDepth = 0,
captureBuckets = nil,
captureOrder = nil,
captureWrappers = {},
rawGetContentType = nil,
nextSpawnAt = 0,
nextCachedHydrateAt = 0,
nextUncachedHydrateAt = 0,
statsHydratedCached = 0,
statsHydratedUncached = 0,
statsHydratedMaterials = 0,
statsBackoffs = 0,
}
Opt._state = state
end

local activeQueues = state.activeQueues
local activeQueueMap = state.activeQueueMap
local hydrateContainers = state.hydrateContainers
local hydrateContainerMap = state.hydrateContainerMap
local looseHydrateIcons = state.looseHydrateIcons
local dirtyLayoutContainers = state.dirtyLayoutContainers
local dirtyLayoutMap = state.dirtyLayoutMap
local materialCache = state.materialCache
local spawnIconDiskCache = state.spawnIconDiskCache
local captureWrappers = state.captureWrappers

local function getFrameDelta()
if isfunction(RealFrameTime) then return RealFrameTime() end
return 0
end

local function isOptEnabled()
if Opt.Config.enabled == false then return false end
if cvarEnabled and isfunction(cvarEnabled.GetBool) then
return cvarEnabled:GetBool()
end
return true
end

local function isSpawnMenuOpen()
if not IsValid(g_SpawnMenu) then return true end
return g_SpawnMenu:IsVisible() == true
end

local function isPanelEffectivelyVisible(panel)
if not IsValid(panel) then return false end
if panel.IsVisible and not panel:IsVisible() then return false end
local current = panel.GetParent and panel:GetParent() or nil
while IsValid(current) do
if current.IsVisible and not current:IsVisible() then return false end
if current == g_SpawnMenu then return true end
current = current.GetParent and current:GetParent() or nil
end
return true
end

local function isContentContainer(panel)
if not IsValid(panel) then return false end
if panel.ClassName == "ContentContainer" then return true end
if isfunction(panel.GetName) and panel:GetName() == "ContentContainer" then return true end
return panel.paradoxContentContainer == true
end

local function isDescendantOfSpawnMenu(panel)
if not IsValid(panel) or not IsValid(g_SpawnMenu) then return false end
local current = panel.GetParent and panel:GetParent() or nil
while IsValid(current) do
if current == g_SpawnMenu then return true end
current = current.GetParent and current:GetParent() or nil
end
return false
end

local function resolveOwningContainer(panel)
if not IsValid(panel) then return nil end
local parent = panel.GetParent and panel:GetParent() or nil
if isContentContainer(parent) then return parent end
if IsValid(parent) and isContentContainer(parent.ContentContainer) then
return parent.ContentContainer
end
return nil
end

local function nextIconBucket(size)
local n = isnumber(size) and size or 64
if n <= 64 then return 64 end
if n <= 128 then return 128 end
if n <= 256 then return 256 end
return 512
end

local DEFAULT_ICON_SIZE = 64

local function hasCachedSpawnIcon(mdl, skinId, body, icon)
if not isstring(mdl) or mdl == "" then return true end

if isstring(body) and body ~= "" and body ~= "000000000" then
return false
end

local w, h = DEFAULT_ICON_SIZE, DEFAULT_ICON_SIZE

if IsValid(icon) then
local target = IsValid(icon.Icon) and icon.Icon or icon

if isfunction(target.GetSize) then
w, h = target:GetSize()
elseif isfunction(target.GetWide) and isfunction(target.GetTall) then
w, h = target:GetWide(), target:GetTall()
end
end

local bw, bh = nextIconBucket(w), nextIconBucket(h)
local memo = IsValid(icon) and icon.paradoxSpawnIconPathMemo or nil
local path

if memo and memo[1] == mdl and memo[2] == skinId and memo[3] == bw and memo[4] == bh then
path = memo[5]
else
local sizeSuffix = ""

if bw ~= DEFAULT_ICON_SIZE or bh ~= DEFAULT_ICON_SIZE then
sizeSuffix = bw == bh
and ("_" .. bw)
or ("_" .. bw .. "x" .. bh)
end

local skinSuffix = skinId and skinId > 0 and ("_skin" .. skinId) or ""
local clean = string.lower(string.gsub(mdl, "\\", "/"))
local stem = string.gsub(clean, "%.mdl$", "")
path = "materials/spawnicons/" .. stem .. skinSuffix .. sizeSuffix .. ".png"

if IsValid(icon) then icon.paradoxSpawnIconPathMemo = {mdl, skinId, bw, bh, path} end
end

local cached = spawnIconDiskCache[path]

if cached ~= nil then return cached end

if not istable(file) or not isfunction(file.Exists) then
spawnIconDiskCache[path] = false

return false
end

local exists = file.Exists(path, "GAME") == true
spawnIconDiskCache[path] = exists

return exists
end

local function registerDirtyLayout(container)
if not IsValid(container) or dirtyLayoutMap[container] then return end
dirtyLayoutMap[container] = true
dirtyLayoutContainers[#dirtyLayoutContainers + 1] = container
end

local function flushDirtyLayouts()
local count = #dirtyLayoutContainers
if count == 0 then return end
for i = 1, count do
local container = dirtyLayoutContainers[i]
dirtyLayoutContainers[i] = nil
dirtyLayoutMap[container] = nil
if IsValid(container) then
container.paradoxLayoutDirty = nil
if isfunction(container.ParadoxFlushLayout) then
container:ParadoxFlushLayout()
elseif isfunction(container.Layout) then
container:Layout()
end
end
end
end

local function registerQueue(container)
if not IsValid(container) or activeQueueMap[container] then return end
activeQueueMap[container] = true
activeQueues[#activeQueues + 1] = container
end

local function unregisterQueue(container)
if not activeQueueMap[container] then return end
activeQueueMap[container] = nil
for i = #activeQueues, 1, -1 do
if activeQueues[i] == container then
table.remove(activeQueues, i)
break
end
end
end

local function registerHydrateContainer(container)
if not IsValid(container) then return end
container.paradoxHydrateDirty = true
if hydrateContainerMap[container] then return end
hydrateContainerMap[container] = true
hydrateContainers[#hydrateContainers + 1] = container
end

local function unregisterHydrateContainer(container)
if not hydrateContainerMap[container] then return end
hydrateContainerMap[container] = nil
for i = #hydrateContainers, 1, -1 do
if hydrateContainers[i] == container then
table.remove(hydrateContainers, i)
break
end
end
end

local function queueIconForHydration(container, icon)
if not IsValid(icon) then return end
if IsValid(container) then
local list = container.paradoxPendingHydrate
if not list then
list = {}
container.paradoxPendingHydrate = list
end
if not icon.paradoxInHydrateQueue then
icon.paradoxInHydrateQueue = true
list[#list + 1] = icon
end
registerHydrateContainer(container)
return
end
if not icon.paradoxInHydrateQueue then
icon.paradoxInHydrateQueue = true
looseHydrateIcons[#looseHydrateIcons + 1] = icon
end
end

function Opt.HydrateSpawnIcon(icon, precheckedCached)
if not IsValid(icon) then return false, false end
local pending = icon.paradoxPendingModel
if not pending then return false, false end
local isCached = precheckedCached
if isCached == nil then
isCached = hasCachedSpawnIcon(pending[1], pending[2], pending[3], icon)
end
icon.paradoxPendingModel = nil
icon.paradoxInHydrateQueue = nil
if IsValid(icon.Icon) then
if isfunction(icon.Icon.SetVisible) then
icon.Icon:SetVisible(true)
end
if isfunction(icon.Icon.SetModel) then
icon.Icon:SetModel(pending[1], pending[2], pending[3])
end
end
if isCached then
state.statsHydratedCached = state.statsHydratedCached + 1
else
state.statsHydratedUncached = state.statsHydratedUncached + 1
end
return true, isCached
end

local INVALID_CONTENT_MATERIALS = {
[""] = true,
["___error"] = true,
["error"] = true,
["vgui/null"] = true,
}

local function isUsableContentMaterial(mat, requestedName)
if not mat or (isfunction(mat.IsError) and mat:IsError()) then return false end

local matName = isfunction(mat.GetName) and mat:GetName() or ""
local lowerName = string.lower(matName)
if INVALID_CONTENT_MATERIALS[lowerName] then return false end

if lowerName == "entities/default.png" then
local reqLower = isstring(requestedName) and string.lower(requestedName) or ""
if reqLower ~= "entities/default.png" then return false end
end

local w = isfunction(mat.Width) and mat:Width() or 0
local h = isfunction(mat.Height) and mat:Height() or 0
if (w <= 0 or h <= 0) and isfunction(mat.GetTexture) then
local tex = mat:GetTexture("$basetexture")
if tex then
w = isfunction(tex.Width) and tex:Width() or w
h = isfunction(tex.Height) and tex:Height() or h
end
end

return w > 0 and h > 0
end

local function resolveContentMaterial(name)
if not isstring(name) or name == "" then return nil end

local cached = materialCache[name]
if cached ~= nil then
return cached or nil
end

if not isfunction(Material) then return nil end

local mat = Material(name)
if not isUsableContentMaterial(mat, name) then
local fallback = string.gsub(name, "entities/", "VGUI/entities/")
fallback = string.gsub(fallback, "%.png", "")
mat = Material(fallback)
end

if not isUsableContentMaterial(mat, name) then
materialCache[name] = false

return nil
end

materialCache[name] = mat

return mat
end

function Opt.HydrateContentIcon(icon)
if not IsValid(icon) then return false end

local name = icon.paradoxPendingMaterial
if not name then return false end

icon.paradoxPendingMaterial = nil
icon.paradoxInHydrateQueue = nil
local mat = resolveContentMaterial(name)
if IsValid(icon.Image) and isfunction(icon.Image.SetMaterial) then
icon.Image:SetMaterial(mat)
end

if istable(icon._mrpLabelCache) then
icon._mrpLabelCache.matChecked = false
end

state.statsHydratedMaterials = state.statsHydratedMaterials + 1

return true
end

local function getViewportBounds(container)
local scrollY = 0
if IsValid(container.VBar) and isfunction(container.VBar.GetScroll) then
scrollY = container.VBar:GetScroll() or 0
end
local viewH = isfunction(container.GetTall) and container:GetTall() or 0
if viewH <= 16 then
viewH = isfunction(ScrH) and math.floor(ScrH() * 0.65) or 600
end
return scrollY, viewH
end

local function isTileInViewport(icon, top, bottom)
if not isfunction(icon.GetPos) then return true end
local _, y = icon:GetPos()
local h = isfunction(icon.GetTall) and icon:GetTall() or 96
return (y + h) >= top and y <= bottom
end

local function markContainerLaidOut(container)
if not IsValid(container) or not IsValid(container.IconList) then return end
local children = container.IconList:GetChildren()
local maxBottom = 0
for i = 1, #children do
local child = children[i]
if IsValid(child) then
child.paradoxLaidOut = true
if not child.IsVisible or child:IsVisible() then
local _, y = child:GetPos()
local h = child:GetTall() or 0
local bottom = (y or 0) + h
if bottom > maxBottom then maxBottom = bottom end
end
end
end
container.paradoxLoadedBottom = maxBottom
container.paradoxAwaitingLayout = nil
container.paradoxHydrateDirty = true
end

local function shouldSpawnMoreForViewport(container, now)
if container.paradoxAwaitingLayout then
if (now - (container.paradoxAwaitingLayoutSince or 0)) < 0.25 then
return false
end
if IsValid(container.IconList) and isfunction(container.IconList.InvalidateLayout) then
container.IconList:InvalidateLayout(true)
end
if container.paradoxAwaitingLayout then
markContainerLaidOut(container)
end
end
local scrollY, viewH = getViewportBounds(container)
local loadAhead = Opt.Config.loadAheadPx or 220
local loadedBottom = container.paradoxLoadedBottom or 0
return loadedBottom < (scrollY + viewH + loadAhead)
end

local function tryHydrateOneIcon(icon, now, startTime, budget, counters)
local pending = icon.paradoxPendingModel
if pending then
local isCached = hasCachedSpawnIcon(pending[1], pending[2], pending[3], icon)
if isCached then
local maxCached = Opt.Config.hydrateCachedPerTick or 2
if now < state.nextCachedHydrateAt or counters.cached >= maxCached
or (SysTime() - startTime) >= budget then
return false, true
end
Opt.HydrateSpawnIcon(icon, true)
counters.cached = counters.cached + 1
return true, false
end
local maxUncached = Opt.Config.hydrateUncachedPerTick or 1
if now < state.nextUncachedHydrateAt or counters.uncached >= maxUncached
or (SysTime() - startTime) >= budget then
return false, true
end
Opt.HydrateSpawnIcon(icon, false)
counters.uncached = counters.uncached + 1
return true, false
end
if icon.paradoxPendingMaterial then
local maxMat = Opt.Config.hydrateMaterialsPerTick or 3
if now < state.nextCachedHydrateAt or counters.materials >= maxMat
or (SysTime() - startTime) >= budget then
return false, true
end
Opt.HydrateContentIcon(icon)
counters.materials = counters.materials + 1
return true, false
end
return false, false
end

local function processHydrationContainer(container, now, startTime, budget, counters)
local list = container.paradoxPendingHydrate
if not list or #list == 0 then
container.paradoxPendingHydrate = nil
container.paradoxHydrateDirty = nil
return true
end
if not isPanelEffectivelyVisible(container) then return false end

local scrollY, viewH = getViewportBounds(container)
local needsWork = container.paradoxHydrateDirty
or container.paradoxHydrateScrollY ~= scrollY
or container.paradoxHydrateViewH ~= viewH
if not needsWork then return false end

local buffer = Opt.Config.viewportBufferPx or 160
local top = scrollY - buffer
local bottom = scrollY + viewH + buffer

local writeIdx = 1
local moreVisiblePending = false
local count = #list
for i = 1, count do
local icon = list[i]
local keep = false
if IsValid(icon) and (icon.paradoxPendingModel or icon.paradoxPendingMaterial) then
keep = true
if not icon.paradoxLaidOut then
moreVisiblePending = true
elseif isTileInViewport(icon, top, bottom) then
local hydrated, throttled = tryHydrateOneIcon(icon, now, startTime, budget, counters)
if hydrated then
keep = false
elseif throttled then
moreVisiblePending = true
end
end
end
if keep then
list[writeIdx] = icon
writeIdx = writeIdx + 1
end
end
for i = writeIdx, count do
list[i] = nil
end

if writeIdx == 1 then
container.paradoxPendingHydrate = nil
container.paradoxHydrateDirty = nil
return true
end

container.paradoxHydrateScrollY = scrollY
container.paradoxHydrateViewH = viewH
container.paradoxHydrateDirty = moreVisiblePending
return false
end


local hydrateCounters = {cached = 0, uncached = 0, materials = 0}

local function processLooseHydration(now, startTime, budget, counters)
local count = #looseHydrateIcons
if count == 0 then return end
local writeIdx = 1
for i = 1, count do
local icon = looseHydrateIcons[i]
local keep = false
if IsValid(icon) and (icon.paradoxPendingModel or icon.paradoxPendingMaterial) then
keep = true
if isPanelEffectivelyVisible(icon) then
local hydrated = tryHydrateOneIcon(icon, now, startTime, budget, counters)
if hydrated then keep = false end
end
end
if keep then
looseHydrateIcons[writeIdx] = icon
writeIdx = writeIdx + 1
end
end
for i = writeIdx, count do
looseHydrateIcons[i] = nil
end
end

local function serializePendingDescriptor(entry, out)
local kind = entry.type
local obj = entry.obj
if not istable(obj) then return false end
if kind == "model" then
local tab = {
type = "model",
model = isstring(obj.model) and obj.model or "",
}
if obj.skin and obj.skin ~= 0 then tab.skin = obj.skin end
if obj.body and obj.body ~= "" and obj.body ~= "000000000" then
local clean = string.gsub(tostring(obj.body), "^B+", "")
if clean ~= "" and clean ~= "000000000" then
tab.body = "B" .. clean
end
end
if obj.wide and obj.wide ~= 64 then tab.wide = obj.wide end
if obj.tall and obj.tall ~= 64 then tab.tall = obj.tall end
out[#out + 1] = tab
return true
end
if kind == "header" then
out[#out + 1] = { type = "header", text = obj.text or "" }
return true
end
return false
end

local function runQueueItem(container, entry)
if entry.kind == "list_header" then
local header = vgui.Create("ContentHeader")
header:SetText(entry.text)
container:Add(header)
if container.SubCategories then
local bucket = container.SubCategories[entry.subCat]
if bucket then bucket[#bucket + 1] = header end
end
return
end
if entry.kind == "list_item" then
local icon = entry.createFn(entry.item, container)
if icon and container.SubCategories then
local bucket = container.SubCategories[entry.subCat]
if bucket then bucket[#bucket + 1] = icon end
end
return
end
if isfunction(entry.fn) then
entry.fn(container, entry.obj)
end
end

local function stepFolderScan(container, queue, startTime, budget)
local scan = queue.folderScan
if not scan then return false end
local maxFolders = Opt.Config.maxFoldersPerFrame or 2
local scanned = 0

while scan.index <= #scan.folders and scanned < maxFolders
and (budget == nil or (SysTime() - startTime) < budget) do
local folder = scan.folders[scan.index]
scan.index = scan.index + 1
scanned = scanned + 1

local files, folders = file.Find(folder .. "*", scan.path)
if files then
table.sort(files, function(a, b) return string.lower(a) < string.lower(b) end)
local modelFn = state.rawGetContentType and state.rawGetContentType("model")
or (spawnmenu and spawnmenu.GetContentType and spawnmenu.GetContentType("model"))
for i = 1, #files do
local name = files[i]
if string.sub(name, -4) == ".mdl" and isfunction(modelFn) then
queue.count = queue.count + 1
queue.items[queue.count] = {
type = "model",
obj = { model = folder .. name },
fn = modelFn,
}
scan.anyAdded = true
end
end
end
if folders then
for i = 1, #folders do
scan.folders[#scan.folders + 1] = folder .. folders[i] .. "/"
end
end
end

if scan.index > #scan.folders then
local anyAdded = scan.anyAdded
local onEmpty = scan.onEmpty
queue.folderScan = nil
if not anyAdded and isfunction(onEmpty) then
onEmpty(container)
end
end
return true
end

local function processContainerQueue(container, now, startTime, budget)
local queue = container.paradoxQueue
if not queue then return true, false end
if not isPanelEffectivelyVisible(container) then return false, false end
if not shouldSpawnMoreForViewport(container, now) then return false, false end

if queue.folderScan then
stepFolderScan(container, queue, startTime, budget)
end

local items = queue.items
local isFirstBurst = not queue.started
local limit = isFirstBurst and (Opt.Config.initialBatch or 6) or (Opt.Config.batchSize or 4)
queue.started = true

local prevBatching = container.paradoxBatching
container.paradoxBatching = true
local processed = 0
while queue.index <= queue.count and processed < limit and (SysTime() - startTime) < budget do
local entry = items[queue.index]
items[queue.index] = nil
queue.index = queue.index + 1
runQueueItem(container, entry)
processed = processed + 1
end
container.paradoxBatching = prevBatching

if processed > 0 then
container.paradoxAwaitingLayout = true
container.paradoxAwaitingLayoutSince = now
registerDirtyLayout(container)
container.paradoxHydrateDirty = true
end

local done = queue.index > queue.count and queue.folderScan == nil
if done then
local onComplete = queue.onComplete
container.paradoxQueue = nil
if isfunction(onComplete) then
onComplete(container)
end
end
return done, processed > 0
end

function Opt.CancelQueue(container)
if not IsValid(container) then return end
container.paradoxQueue = nil
container.paradoxPendingHydrate = nil
container.paradoxHydrateDirty = nil
container.paradoxHydrateScrollY = nil
container.paradoxHydrateViewH = nil
container.paradoxLoadedBottom = 0
container.paradoxAwaitingLayout = nil
unregisterQueue(container)
unregisterHydrateContainer(container)
end

function Opt.FlushQueue(container)
if not IsValid(container) then return end
local queue = container.paradoxQueue
if not queue then return end

if queue.folderScan then
local scan = queue.folderScan
while scan.index <= #scan.folders do
stepFolderScan(container, queue, 0, nil)
if not queue.folderScan then break end
end
end

local items = queue.items
local prevBatching = container.paradoxBatching
container.paradoxBatching = true
while queue.index <= queue.count do
local entry = items[queue.index]
items[queue.index] = nil
queue.index = queue.index + 1
runQueueItem(container, entry)
end
container.paradoxBatching = prevBatching

local onComplete = queue.onComplete
container.paradoxQueue = nil
unregisterQueue(container)
if isfunction(container.ParadoxFlushLayout) then
container:ParadoxFlushLayout()
elseif isfunction(container.Layout) then
container:Layout()
end
if isfunction(onComplete) then
onComplete(container)
end
end

function Opt.GetPendingCount(container)
local queue = IsValid(container) and container.paradoxQueue or nil
if not queue then return 0 end
local remaining = queue.count - queue.index + 1
return remaining > 0 and remaining or 0
end

function Opt.EnqueueItems(container, items, opts)
if not IsValid(container) then return end
local list = istable(items) and items or {}
local queue = container.paradoxQueue
if not queue then
queue = {
items = list,
index = 1,
count = #list,
started = false,
onComplete = opts and opts.onComplete or nil,
folderScan = opts and opts.folderScan or nil,
}
container.paradoxQueue = queue
else
for i = 1, #list do
queue.count = queue.count + 1
queue.items[queue.count] = list[i]
end
if opts and opts.folderScan then queue.folderScan = opts.folderScan end
if opts and opts.onComplete then queue.onComplete = opts.onComplete end
end

if queue.count < queue.index and not queue.folderScan then
container.paradoxQueue = nil
return
end
registerQueue(container)
end

function Opt.Step(forceVisible)
if not isOptEnabled() then return end
if #activeQueues == 0 and #dirtyLayoutContainers == 0
and #hydrateContainers == 0 and #looseHydrateIcons == 0 then
return
end
if not forceVisible and not isSpawnMenuOpen() then return end

local now = SysTime()
local frameDt = getFrameDelta()
local maxFrame = Opt.Config.maxFrameTime or 0.035
if not forceVisible and frameDt > maxFrame then
local backoff = Opt.Config.backoffSeconds or 0.08
if state.nextSpawnAt < now + backoff then state.nextSpawnAt = now + backoff end
if state.nextCachedHydrateAt < now + backoff then state.nextCachedHydrateAt = now + backoff end
if state.nextUncachedHydrateAt < now + backoff then state.nextUncachedHydrateAt = now + backoff end
state.statsBackoffs = state.statsBackoffs + 1
flushDirtyLayouts()
return
end

if #activeQueues > 0 and (forceVisible or now >= state.nextSpawnAt) then
local spawnStart = SysTime()
local spawnBudget = Opt.Config.frameBudget or 0.0025
local didSpawn = false

local i = 1
while i <= #activeQueues do
local container = activeQueues[i]
if not IsValid(container) or not container.paradoxQueue then
activeQueueMap[container] = nil
table.remove(activeQueues, i)
else
local done, spawned = processContainerQueue(container, now, spawnStart, spawnBudget)
if spawned then didSpawn = true end
if done then
activeQueueMap[container] = nil
table.remove(activeQueues, i)
else
i = i + 1
end
if (SysTime() - spawnStart) >= spawnBudget then break end
end
end

if didSpawn then
state.nextSpawnAt = now + (Opt.Config.spawnInterval or 0.035)
end
end

flushDirtyLayouts()

if (#hydrateContainers > 0 or #looseHydrateIcons > 0)
and (now >= state.nextCachedHydrateAt or now >= state.nextUncachedHydrateAt) then
local hydrateStart = SysTime()
local hydrateBudget = Opt.Config.hydrateBudget or 0.002
local counters = hydrateCounters
counters.cached, counters.uncached, counters.materials = 0, 0, 0

local hIdx = 1
while hIdx <= #hydrateContainers do
local container = hydrateContainers[hIdx]

if not IsValid(container) or not container.paradoxPendingHydrate then
hydrateContainerMap[container] = nil
table.remove(hydrateContainers, hIdx)
else
local empty = processHydrationContainer(
container, now, hydrateStart, hydrateBudget, counters
)

if empty then
hydrateContainerMap[container] = nil
table.remove(hydrateContainers, hIdx)
else
hIdx = hIdx + 1
end

if SysTime() - hydrateStart >= hydrateBudget then break end
end
end

if #looseHydrateIcons > 0 and SysTime() - hydrateStart < hydrateBudget then
processLooseHydration(now, hydrateStart, hydrateBudget, counters)
end

if counters.cached > 0 or counters.materials > 0 then
state.nextCachedHydrateAt = now + (Opt.Config.hydrateCachedInterval or 0.035)
end
if counters.uncached > 0 then
state.nextUncachedHydrateAt = now + (Opt.Config.hydrateUncachedInterval or 0.12)
end
end
end


local function isTileRowFull(tiles, row, maxWidth)
local line = tiles[row]
if not line then return false end
for col = 1, maxWidth do
if line[col] ~= 1 then return false end
end
return true
end

local function findFreeTileIterative(self, startY, w, h, maxWidth)
local y = startY
while true do
for x = 1, maxWidth do
if (x + w - 1) > maxWidth then
if x == 1 and self:FitsInTile(x, y, w, h) then return x, y end
break
end
if self:FitsInTile(x, y, w, h) then return x, y end
end
y = y + 1
end
end

local function fastLayoutTiles(self)
local startLine = 1
local tileSize = self:GetBaseSize()
local spaceX = self:GetSpaceX()
local spaceY = self:GetSpaceY()
local border = self:GetBorder()
local stepX = math.max(tileSize + spaceX, 1)
local stepY = math.max(tileSize + spaceY, 1)
local maxWidth = math.max(math.floor((self:GetWide() - border * 2 + spaceX) / stepX), 1)

self:ClearTiles()

local children = self:GetChildren()
for i = 1, #children do
local child = children[i]
if child:IsVisible() then
local w = child.OwnLine and maxWidth or math.max(math.ceil(child:GetWide() / stepX), 1)
local h = math.max(math.ceil(child:GetTall() / stepY), 1)

while isTileRowFull(self.Tiles, startLine, maxWidth) do
startLine = startLine + 1
end

local x, y = findFreeTileIterative(self, startLine, w, h, maxWidth)
child:SetPos(border + (x - 1) * stepX, border + (y - 1) * stepY)
self:ConsumeTiles(x, y, w, h)

if child.OwnLine then
startLine = y + h
end
end
end
end

local function beginCapture()
state.captureDepth = state.captureDepth + 1
if state.captureDepth == 1 then
state.captureBuckets = {}
state.captureOrder = {}
end
end

local function endCapture()
state.captureDepth = state.captureDepth - 1
if state.captureDepth > 0 then return end
local buckets = state.captureBuckets
local order = state.captureOrder
state.captureBuckets = nil
state.captureOrder = nil
if not order then return end
for i = 1, #order do
local container = order[i]
local items = buckets[container]
if IsValid(container) and items and #items > 0 then
Opt.EnqueueItems(container, items)
end
end
end

local function getCaptureWrapper(contentTypeName, rawFn)
local cached = captureWrappers[contentTypeName]
if cached and cached.raw == rawFn then
return cached.fn
end
local wrapper = function(container, obj)
if state.captureDepth > 0 and isContentContainer(container) then
local bucket = state.captureBuckets[container]
if not bucket then
bucket = {}
state.captureBuckets[container] = bucket
state.captureOrder[#state.captureOrder + 1] = container
end
bucket[#bucket + 1] = { type = contentTypeName, obj = obj, fn = rawFn }
return nil
end
return rawFn(container, obj)
end
captureWrappers[contentTypeName] = { raw = rawFn, fn = wrapper }
return wrapper
end

function Opt.GetStats()
local queuedItems = 0
for i = 1, #activeQueues do
queuedItems = queuedItems + Opt.GetPendingCount(activeQueues[i])
end
local pendingHydrate = #looseHydrateIcons
for i = 1, #hydrateContainers do
local list = hydrateContainers[i].paradoxPendingHydrate
if list then pendingHydrate = pendingHydrate + #list end
end
return {
enabled = isOptEnabled(),
activeQueues = #activeQueues,
queuedItems = queuedItems,
hydrateContainers = #hydrateContainers,
pendingHydrate = pendingHydrate,
hydratedCached = state.statsHydratedCached,
hydratedUncached = state.statsHydratedUncached,
hydratedMaterials = state.statsHydratedMaterials,
backoffs = state.statsBackoffs,
}
end

local internal = Opt._internal
if not istable(internal) then
internal = {}
Opt._internal = internal
end

internal.isOptEnabled = isOptEnabled
internal.isDescendantOfSpawnMenu = isDescendantOfSpawnMenu
internal.resolveOwningContainer = resolveOwningContainer
internal.hasCachedSpawnIcon = hasCachedSpawnIcon
internal.registerDirtyLayout = registerDirtyLayout
internal.registerQueue = registerQueue
internal.registerHydrateContainer = registerHydrateContainer
internal.queueIconForHydration = queueIconForHydration
internal.markContainerLaidOut = markContainerLaidOut
internal.serializePendingDescriptor = serializePendingDescriptor
internal.fastLayoutTiles = fastLayoutTiles
internal.beginCapture = beginCapture
internal.endCapture = endCapture
internal.getCaptureDepth = function() return state.captureDepth end
internal.getCaptureWrapper = getCaptureWrapper
internal.setRawGetContentType = function(fn) state.rawGetContentType = fn end
internal.getMaterialCache = function(name) return materialCache[name] end
internal.clearCaches = function()
for k in pairs(materialCache) do materialCache[k] = nil end
for k in pairs(spawnIconDiskCache) do spawnIconDiskCache[k] = nil end
end
internal.markAllHydrateDirty = function()
for i = 1, #hydrateContainers do
hydrateContainers[i].paradoxHydrateDirty = true
end
end

