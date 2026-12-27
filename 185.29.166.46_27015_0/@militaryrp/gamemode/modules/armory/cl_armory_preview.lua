-- oink.industries
-- lua source: @militaryrp/gamemode/modules/armory/cl_armory_preview.lua

local A, UI, T = ParadoxMRP.Armory, Paradox.UI, ParadoxMRP.UI
local images = {}
local EMPTY_TABLE = {}



local LIGHT_POWER = 2.2

local function studioLight(r, g, b)
return {r = r * LIGHT_POWER, g = g * LIGHT_POWER, b = b * LIGHT_POWER}
end

local LIGHT_AMBIENT = studioLight(105, 114, 126)
local LIGHT_KEY_TOP = studioLight(255, 246, 232)
local LIGHT_KEY_FRONT = studioLight(248, 238, 224)
local LIGHT_KEY_RIGHT = studioLight(218, 214, 206)
local LIGHT_FILL_LEFT = studioLight(148, 168, 192)
local LIGHT_RIM_BACK = studioLight(168, 198, 232)
local LIGHT_BOUNCE_BOTTOM = studioLight(118, 134, 152)

local STUDIO_LIGHTS = {
{BOX_TOP, LIGHT_KEY_TOP},
{BOX_FRONT, LIGHT_KEY_FRONT},
{BOX_RIGHT, LIGHT_KEY_RIGHT},
{BOX_LEFT, LIGHT_FILL_LEFT},
{BOX_BACK, LIGHT_RIM_BACK},
{BOX_BOTTOM, LIGHT_BOUNCE_BOTTOM},
}


local STUDIO_LIGHTS_TURNED = {
{BOX_TOP, LIGHT_KEY_TOP},
{BOX_FRONT, LIGHT_RIM_BACK},
{BOX_RIGHT, LIGHT_FILL_LEFT},
{BOX_LEFT, LIGHT_KEY_RIGHT},
{BOX_BACK, LIGHT_KEY_FRONT},
{BOX_BOTTOM, LIGHT_BOUNCE_BOTTOM},
}

local CAMERA_FOV = 28
local HALF_FOV_RAD = math.rad(CAMERA_FOV * 0.5)
local HALF_FOV_SIN = math.sin(HALF_FOV_RAD)
local HALF_FOV_TAN = math.tan(HALF_FOV_RAD)
local DISTANCE_MARGIN = 1.16
local MIN_RADIUS = 8

local DEFAULT_PITCH = -6
local PITCH_MIN = -75
local PITCH_MAX = 75
local DEFAULT_ZOOM = 1
local ZOOM_MIN = 0.38
local ZOOM_MAX = 1.65
local ZOOM_STEP = 0.1
local PAN_RADIUS_RATIO = 0.75
local CAMERA_LERP_SPEED = 14
local ROTATE_SPEED = 0.55
local PITCH_SPEED = 0.45
local DOUBLE_CLICK_TIME = 0.32
local DOUBLE_CLICK_RADIUS = 6
local SNAP_EPSILON = 0.0005

local DRAG_NONE = 0
local DRAG_ROTATE = 1
local DRAG_PAN = 2

local HINT_CONTROLS = "Clic gauche · Pivoter  ·  Clic droit · Déplacer  ·  Molette · Zoom"
local HINT_PARTIAL = "Aperçu partiel"
local HINT_UNAVAILABLE = "Modèle indisponible"
local HINT_NO_PREVIEW = "Aperçu indisponible"
local HINT_PHOTO = "Cliquez pour tourner l’arme en 3D"
local PREMIUM_FINISH_ID = "mrp_skin_platinum"
local FOLIAGE_ELEM_KEY = "mrp_foliage_3d"

local VEC_ZERO = Vector(0, 0, 0)
local VEC_ONE = Vector(1, 1, 1)
local ANG_ZERO = Angle(0, 0, 0)
local SCRATCH_POS = Vector(0, 0, 0)
local SCRATCH_ANG = Angle(0, 0, 0)
local SCRATCH_ANCHOR = Vector(0, 0, 0)
local SCRATCH_SCALE = Vector(1, 1, 1)



local WEAPON_FOLDER = "marnal_tfa_catalog/armory/"
local folders = {
[WEAPON_FOLDER] = false,
["marnal_armory/accessories/"] = false,
["marnal_armory/sights/"] = false,
}

local function listFolder(folder)
local names = folders[folder]

if names == false then
names = {}

for _, pattern in ipairs({"*.png", "*.vmt"}) do
for _, name in ipairs(file.Find("materials/" .. folder .. pattern, "GAME") or EMPTY_TABLE) do
names[string.lower(name)] = true
end
end

folders[folder] = names
end

return names
end


local function readImage(path)
local folder, name = string.match(string.lower(path), "^(.*/)([^/]+)%.png$")
local names = folder and listFolder(folder)

if not names then return file.Exists("materials/" .. path, "GAME") and Material(path, "smooth mips") end

if names[name .. ".vmt"] then return Material(folder .. name) end

return names[name .. ".png"] and Material(path, "smooth mips")
end

local function image(path)
if not isstring(path) or path == "" or path:find("..", 1, true) then return end

if images[path] == nil then
local mat = readImage(path)
images[path] = mat and not mat:IsError() and mat or false
end

return images[path]
end

local function getPremiumFinishID()
local weaponsMod = ParadoxMRP.Weapons
local finish = weaponsMod and weaponsMod.PremiumFinish

if istable(finish) and isstring(finish.ID) and finish.ID ~= "" then
return finish.ID
end

return PREMIUM_FINISH_ID
end

local function attachmentThumbnail(id)
if not isstring(id) or id == "" then return nil end

local mat = image("marnal_armory/accessories/" .. id .. ".png")
or image("marnal_armory/sights/" .. id .. ".png")

if mat then return mat end

local canopy = ParadoxMRP.Parachute.SkinByID[id]

if canopy then return image(canopy.icon) end

local weaponsMod = ParadoxMRP.Weapons
local skinDef = weaponsMod and isfunction(weaponsMod.GetSkinDef) and weaponsMod.GetSkinDef(id) or nil

if istable(skinDef) and isstring(skinDef.icon) then
local skinMat = image(skinDef.icon)

if skinMat then return skinMat end
end

local finish = weaponsMod and weaponsMod.PremiumFinish

if id == getPremiumFinishID() and istable(finish) and isstring(finish.Icon) then
local premiumMat = image(finish.Icon)

if premiumMat then return premiumMat end
end

local att = TFA and TFA.Attachments and TFA.Attachments.Atts and TFA.Attachments.Atts[id]
local attIcon = istable(att) and isstring(att.Icon) and att.Icon or nil

if attIcon and attIcon:lower():sub(-4) == ".png" then
return image(attIcon)
end

return nil
end

function A.Thumbnail(item)
if item.class then
return image(item.image) or image(WEAPON_FOLDER .. item.class .. ".png")
or image("entities/" .. item.class .. ".png")
end

return attachmentThumbnail(item.id)
end

function A.DrawThumbnail(mat, x, y, w, h)
if not mat then
local size = math.min(w, h) * 0.46
UI.Icon("box", x + (w - size) / 2, y + (h - size) / 2, size, UI.Theme.colors.muted)

return
end

local ratio = math.max(1, mat:Width()) / math.max(1, mat:Height())
local width = math.min(w, h * ratio)
local height = width / ratio
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(mat)
surface.DrawTexturedRect(x + (w - width) / 2, y + (h - height) / 2, width, height)
end

local function resolveModel(path)
if not isstring(path) or path == "" then return nil end

if MarnalPackChemins and isfunction(MarnalPackChemins.Model) then
return MarnalPackChemins.Model(path)
end

return path
end

local function resolveMaterial(path)
if not isstring(path) or path == "" then return "" end

if MarnalPackChemins and isfunction(MarnalPackChemins.Material) then
return MarnalPackChemins.Material(path)
end

return path
end

local function mounted(path)
local resolved = resolveModel(path)

if not isstring(resolved) then return nil end

if not resolved:lower():match("^models/.+%.mdl$") or resolved:find("..", 1, true) then return nil end

if not file.Exists(resolved, "GAME") then return nil end

return resolved
end

local function resolveElementType(def)
if isstring(def.type) and def.type ~= "" then return def.type end

if isstring(def.model) and def.model ~= "" then return "Model" end

return nil
end

local function mergeSubTable(dest, src)
for k, v in pairs(src) do
if k ~= "BaseClass" then
dest[k] = v
end
end
end

local function mergeElementField(elem, k, v)
if k == "BaseClass" then return end

if k == "bodygroup" and istable(v) then
elem.bodygroup = elem.bodygroup or {}
mergeSubTable(elem.bodygroup, v)
elseif k == "materials" and istable(v) then
elem.materials = elem.materials or {}
mergeSubTable(elem.materials, v)
elseif k == "active" and isfunction(v) then
if elem.active == nil then
elem._funcActive = true
end
else
elem[k] = v

if k == "active" then
elem._funcActive = nil
end
end
end

local function mergeElementDef(elem, def)
for k, v in pairs(def) do
mergeElementField(elem, k, v)
end
end

local function mergeSingleElement(elements, markers, key, def, focus)
if key == "BaseClass" or not istable(def) then return false end

local elem = elements[key]

if not elem then
elem = {}
elements[key] = elem
end

mergeElementDef(elem, def)

local elemType = resolveElementType(elem)

if elemType ~= "Model" and elemType ~= "Bodygroup" then return false end

if focus and def.active == true then
markers[key] = true
end

return isbool(def.active) or def.model ~= nil or def.bodygroup ~= nil
or def.materials ~= nil or def.material ~= nil or isnumber(def.skin)
end

local function mergeElements(elements, markers, values, focus)
if not istable(values) then return false end

local changed = false

for key, def in pairs(values) do
if mergeSingleElement(elements, markers, key, def, focus) then
changed = true
end
end

return changed
end

local function mergeBodygroups(target, values)
if not istable(values) then return false end

local changed = false

for k, v in pairs(values) do
if k ~= "BaseClass" and isnumber(v) then
local bgKey = tonumber(k) or k
target[bgKey] = v
changed = true
end
end

return changed
end

local function mergeMaterials(target, values)
if not istable(values) then return false end

local changed = false

for k, v in pairs(values) do
local idx = k ~= "BaseClass" and tonumber(k) or nil

if idx and idx >= 1 and isstring(v) then
target[idx] = v
changed = true
end
end

return changed
end

local function mergeBoneMods(target, values)
if not istable(values) then return false end

local changed = false

for boneName, mod in pairs(values) do
if boneName ~= "BaseClass" and istable(mod) then
local dst = target[boneName]

if not dst then
dst = {}
target[boneName] = dst
end

mergeSubTable(dst, mod)
changed = true
end
end

return changed
end

local function mergeVisualSource(out, src, focus)
if not istable(src) then return false end

local changed = mergeElements(out.elements, out.markers, src.WElements, focus)
changed = mergeElements(out.elements, out.markers, src.WorldModelElements, focus) or changed
changed = mergeBodygroups(out.body, src.Bodygroups_W) or changed
changed = mergeBodygroups(out.body, src.WorldModelBodygroups) or changed
changed = mergeMaterials(out.subMaterials, src.MaterialTable) or changed
changed = mergeMaterials(out.subMaterials, src.MaterialTable_W) or changed
changed = mergeBoneMods(out.boneMods, src.WorldModelBoneMods) or changed

if isnumber(src.Skin) then
out.skin = src.Skin
changed = true
end

if isstring(src.WorldModel) and src.WorldModel ~= "" then
out.worldModel = src.WorldModel
changed = true
end

return changed
end



local function visuals(class, selected, focused)
local swep = isstring(class) and A.Definition(class) or EMPTY_TABLE
local out = {
elements = {},
body = {},
subMaterials = {},
boneMods = {},
markers = {},
skin = 0,
worldModel = nil,
skinID = nil,
opticLayers = istable(swep.TomOpticLayers) and swep.TomOpticLayers or nil,
partial = false,
}

mergeVisualSource(out, swep, false)

if class == ParadoxMRP.Parachute.Class then
out.skin = ParadoxMRP.Parachute.SkinIndex(selected)
return out
end

local registry = TFA and TFA.Attachments and TFA.Attachments.Atts or EMPTY_TABLE
local overrides = istable(swep.AttachmentTableOverride) and swep.AttachmentTableOverride or nil
local weaponsMod = ParadoxMRP.Weapons
local getSkinDef = weaponsMod and isfunction(weaponsMod.GetSkinDef) and weaponsMod.GetSkinDef or nil
local premiumID = getPremiumFinishID()

local skinsEnabled = not (A and A.AreWeaponSkinsEnabled) or A.AreWeaponSkinsEnabled()
local camo = MarnalCamouflages and MarnalCamouflages.AjouteApercu and MarnalCamouflages

for group, id in SortedPairs(selected) do
local isCustomSkin = (getSkinDef and getSkinDef(id) ~= nil) or id == premiumID
local skipSkin = not skinsEnabled and (isCustomSkin or (A and A.IsSkinAttachment and A.IsSkinAttachment(id)))

if not skipSkin then
local isFocused = group == focused
local att = registry[id]
local changed = mergeVisualSource(out, att and att.WeaponTable, isFocused)
local override = overrides and overrides[id]
local overrideChanged = mergeVisualSource(out, override, isFocused)

if isCustomSkin then
out.skinID = id
elseif not overrideChanged and not changed and not (camo and camo.Choix[id]) then
out.partial = true
end
end
end


if camo then camo.AjouteApercu(out.elements, class, out.worldModel, selected, out.body) end

return out
end

local function applyBodygroups(entity, values)
if not istable(values) then return end

for k, v in pairs(values) do
local index = tonumber(k)

if not index and isstring(k) and entity.FindBodygroupByName then
index = entity:FindBodygroupByName(k)
end

if isnumber(index) and index >= 0 and isnumber(v) then
entity:SetBodygroup(index, v)
end
end
end


local function applyTomBodygroups(entity, class, selected)
if not isstring(class) or class:sub(1, 8) ~= "tfa_tom_" or not entity.GetBodyGroups then return end

local groups = entity:GetBodyGroups()

if not istable(groups) then return end

local sight = selected["1"] ~= nil
local tactical = selected["3"] ~= nil
local grip = false

if class ~= "tfa_tom_hk417_dmr" then
for _, id in pairs(selected) do
if id == "ins2_fg_grip" then
grip = true
break
end
end
end

for i = 1, #groups do
local bg = groups[i]
local name = isstring(bg.name) and bg.name:lower() or ""

if name == "rail" or name == "mount" then
entity:SetBodygroup(bg.id, sight and 1 or 0)
elseif name == "sight" or name == "sights" then
local hidden = class == "tfa_tom_hk417_dmr" and (bg.num or 0) >= 3 and 2 or 1
entity:SetBodygroup(bg.id, sight and hidden or 0)
elseif name == "side covers" then
entity:SetBodygroup(bg.id, tactical and 1 or 0)
elseif name == "lower covers" or name == "foregrip" or name == "grip" then
entity:SetBodygroup(bg.id, grip and 1 or 0)
end
end
end

local function resetEntityState(entity, state)
if entity.SetSkin then
entity:SetSkin(0)
end

if entity.SetSubMaterial then
entity:SetSubMaterial()
end

entity._mrpPremSubs = nil
entity._mrpSkinID = nil
entity._mrpPremApplied = false
entity._mrpPremFirstSub = nil
entity._mrpPremFirstMat = nil

if entity.GetNumBodyGroups and entity.SetBodygroup then
local count = entity:GetNumBodyGroups() or 0

for i = 0, count - 1 do
entity:SetBodygroup(i, 0)
end
elseif entity.GetBodyGroups and entity.SetBodygroup then
local groups = entity:GetBodyGroups()

if istable(groups) then
for i = 1, #groups do
entity:SetBodygroup(groups[i].id, 0)
end
end
end

if state.hasBoneMods and entity.GetBoneCount and entity.ManipulateBoneScale then
local bones = entity:GetBoneCount() or 0

for i = 0, bones - 1 do
entity:ManipulateBoneScale(i, VEC_ONE)
entity:ManipulateBoneAngles(i, ANG_ZERO)
entity:ManipulateBonePosition(i, VEC_ZERO)
end

state.hasBoneMods = false
end
end

local function fillBoneScale(entity, boneMods, bone, bonemod, outScale)
local sx = isvector(bonemod.scale) and bonemod.scale.x or 1
local sy = isvector(bonemod.scale) and bonemod.scale.y or 1
local sz = isvector(bonemod.scale) and bonemod.scale.z or 1

if entity.GetBoneParent then
local cur = entity:GetBoneParent(bone)

while cur and cur ~= -1 do
local par = boneMods[entity:GetBoneName(cur)]

if par and isvector(par.scale) then
sx = sx * par.scale.x
sy = sy * par.scale.y
sz = sz * par.scale.z
end

cur = entity:GetBoneParent(cur)
end
end

outScale.x, outScale.y, outScale.z = sx, sy, sz
end

local function applyBoneMods(entity, boneMods, state)
if not next(boneMods) or not entity.GetBoneCount or not entity.GetBoneName
or not entity.ManipulateBoneScale then
return
end

local count = entity:GetBoneCount() or 0
local applied = false

for bone = 0, count - 1 do
local bonemod = boneMods[entity:GetBoneName(bone)]

if bonemod then
fillBoneScale(entity, boneMods, bone, bonemod, SCRATCH_SCALE)
entity:ManipulateBoneScale(bone, SCRATCH_SCALE)
entity:ManipulateBoneAngles(bone, isangle(bonemod.angle) and bonemod.angle or ANG_ZERO)
entity:ManipulateBonePosition(bone, isvector(bonemod.pos) and bonemod.pos or VEC_ZERO)
applied = true
end
end

state.hasBoneMods = applied
end

local function applySubMaterials(entity, subMaterials)
if not entity.SetSubMaterial then return end

for idx, matPath in pairs(subMaterials) do
entity:SetSubMaterial(idx - 1, resolveMaterial(matPath))
end
end

local function buildProtectedSlots(layers)
if not istable(layers) then return nil end

local slots = nil

for i = 1, #layers do
local slot = istable(layers[i]) and layers[i].slot or nil

if isnumber(slot) then
slots = slots or {}
slots[slot] = true
end
end

return slots
end


local function takesFinish(name)
return name ~= FOLIAGE_ELEM_KEY and string.sub(name, 1, 12) ~= "marnal_habit"
end

local function applyWeaponSkin(entity, children, skinID, opticLayers)
if A and A.AreWeaponSkinsEnabled and not A.AreWeaponSkinsEnabled() then return end

local weaponsMod = ParadoxMRP.Weapons

if not weaponsMod then return end

if isfunction(weaponsMod.ApplyEntitySkin) then
weaponsMod.ApplyEntitySkin(entity, skinID, false)

for name, entry in pairs(children) do
if takesFinish(name) and IsValid(entry.ent) then
local protected = opticLayers and buildProtectedSlots(opticLayers[name]) or nil
weaponsMod.ApplyEntitySkin(entry.ent, skinID, true, protected)
end
end

return
end

if skinID == getPremiumFinishID() and isfunction(weaponsMod.ApplyEntityPremiumMaterials) then
weaponsMod.ApplyEntityPremiumMaterials(entity, true)

for name, entry in pairs(children) do
if takesFinish(name) and IsValid(entry.ent) then
weaponsMod.ApplyEntityPremiumMaterials(entry.ent, true)
end
end
end
end

local function cleanupChildren(state)
local order = state.order

if not order then return end

for i = 1, #order do
local child = order[i].ent

if IsValid(child) then
child:Remove()
end

order[i] = nil
end

state.markerEntry = nil
state.markerVisible = false
end

local function applyChildStaticProps(child, def)
child:SetNoDraw(true)

if isnumber(def.skin) and child.SetSkin then
child:SetSkin(def.skin)
end

if isstring(def.material) and def.material ~= "" and child.SetMaterial then
child:SetMaterial(resolveMaterial(def.material))
end

if istable(def.materials) and child.SetSubMaterial then
for k, matPath in pairs(def.materials) do
local idx = k ~= "BaseClass" and tonumber(k) or nil

if idx and idx >= 1 and isstring(matPath) then
child:SetSubMaterial(idx - 1, resolveMaterial(matPath))
end
end
end

if isvector(def.size) and (def.size.x ~= 1 or def.size.y ~= 1 or def.size.z ~= 1) then
if Matrix and child.EnableMatrix then
local scaleMat = Matrix()
scaleMat:Scale(def.size)
child:EnableMatrix("RenderMultiply", scaleMat)
end
elseif isnumber(def.size) and def.size ~= 1 and child.SetModelScale then
child:SetModelScale(def.size, 0)
end

applyBodygroups(child, def.bodygroup)
end

local function createChildEntry(name, def)
local mdlPath = mounted(def.model)

if not mdlPath then return nil end

local child = ClientsideModel(mdlPath, RENDERGROUP_OTHER)

if not IsValid(child) then return nil end

applyChildStaticProps(child, def)

local col = IsColor(def.color) and def.color or nil
local r = col and col.r or 255
local g = col and col.g or 255
local b = col and col.b or 255
local a = col and col.a or 255

return {
name = name,
ent = child,
bonemerge = def.bonemerge == true,
attachment = isstring(def.attachment) and def.attachment ~= "" and def.attachment or nil,
bone = isstring(def.bone) and def.bone or nil,
rel = isstring(def.rel) and def.rel ~= "" and def.rel or nil,
posX = isvector(def.pos) and def.pos.x or 0,
posY = isvector(def.pos) and def.pos.y or 0,
posZ = isvector(def.pos) and def.pos.z or 0,
angP = isangle(def.angle) and def.angle.p or 0,
angY = isangle(def.angle) and def.angle.y or 0,
angR = isangle(def.angle) and def.angle.r or 0,
r = r / 255,
g = g / 255,
b = b / 255,
a = a / 255,
hasColor = r ~= 255 or g ~= 255 or b ~= 255 or a ~= 255,
suppressLighting = def.surpresslightning == true,
}
end

local function isPlaceholderRel(elements, children, rel)
if not rel or rel == "" then return true end

if children[rel] then return false end

local relDef = elements[rel]

if not relDef then return true end

if rel == "ref" or relDef.bone == "oof" then return true end

return false
end

local function buildRenderOrder(elements, children)
local order = {}
local visited = {}
local active = {}

local function visit(name)
if visited[name] or active[name] then return end

local entry = children[name]

if not entry then return end

active[name] = true

local rel = entry.rel

if not isPlaceholderRel(elements, children, rel) then
local parentEntry = children[rel]

if parentEntry then
visit(rel)
entry.parentEntry = parentEntry
parentEntry.isParent = true
else
entry.relDef = elements[rel]
end
end

active[name] = nil
visited[name] = true
order[#order + 1] = entry
end

for name in SortedPairs(children) do
visit(name)
end

return order
end

local function copyVec(dst, src)
dst.x = src.x
dst.y = src.y
dst.z = src.z
end

local function copyAng(dst, src)
dst.p = src.p
dst.y = src.y
dst.r = src.r
end

local function applyLocalOffset(outPos, outAng, px, py, pz, ap, ay, ar)
if px ~= 0 or py ~= 0 or pz ~= 0 then
local fwd = outAng:Forward()
local right = outAng:Right()
local up = outAng:Up()

outPos.x = outPos.x + fwd.x * px + right.x * py + up.x * pz
outPos.y = outPos.y + fwd.y * px + right.y * py + up.y * pz
outPos.z = outPos.z + fwd.z * px + right.z * py + up.z * pz
end

if ay ~= 0 then
outAng:RotateAroundAxis(outAng:Up(), ay)
end

if ap ~= 0 then
outAng:RotateAroundAxis(outAng:Right(), ap)
end

if ar ~= 0 then
outAng:RotateAroundAxis(outAng:Forward(), ar)
end
end

local function resolveBoneOrAttachment(targetEnt, attachmentName, boneName, outPos, outAng)
if attachmentName and targetEnt.LookupAttachment and targetEnt.GetAttachment then
local attId = targetEnt:LookupAttachment(attachmentName)

if isnumber(attId) and attId > 0 then
local att = targetEnt:GetAttachment(attId)

if att and att.Pos and att.Ang then
copyVec(outPos, att.Pos)
copyAng(outAng, att.Ang)

return true
end
end
end

local boneId = 0

if isstring(boneName) and boneName ~= "" and targetEnt.LookupBone then
boneId = targetEnt:LookupBone(boneName) or 0
end

if targetEnt.GetBoneMatrix then
local mat = targetEnt:GetBoneMatrix(boneId)

if mat then
copyVec(outPos, mat:GetTranslation())
copyAng(outAng, mat:GetAngles())

return true
end
end

if targetEnt.GetBonePosition then
local bpos, bang = targetEnt:GetBonePosition(boneId)

if bpos and bang then
copyVec(outPos, bpos)
copyAng(outAng, bang)

return true
end
end

if boneId == 0 and targetEnt.GetPos and targetEnt.GetAngles then
copyVec(outPos, targetEnt:GetPos())
copyAng(outAng, targetEnt:GetAngles())

return true
end

return false
end

local function resolveOrientation(entry, rootEnt, outPos, outAng)
local parentEntry = entry.parentEntry

if parentEntry and IsValid(parentEntry.ent) then
local parEnt = parentEntry.ent

if entry.attachment and parEnt.LookupAttachment and parEnt:LookupAttachment(entry.attachment) > 0
and resolveBoneOrAttachment(parEnt, entry.attachment, nil, outPos, outAng) then
return true
end

local hasParentBone = parentEntry.bonemerge
or (entry.bone and entry.bone ~= "" and parEnt.LookupBone and parEnt:LookupBone(entry.bone))

if hasParentBone and resolveBoneOrAttachment(parEnt, nil, entry.bone, outPos, outAng) then
return true
end

copyVec(outPos, parEnt:GetPos())
copyAng(outAng, parEnt:GetAngles())

return true
end

local relDef = entry.relDef

if relDef then
local relAtt = isstring(relDef.attachment) and relDef.attachment ~= "" and relDef.attachment or nil
local relBone = isstring(relDef.bone) and relDef.bone or nil

if not resolveBoneOrAttachment(rootEnt, relAtt, relBone, outPos, outAng) then
return false
end

applyLocalOffset(
outPos, outAng,
isvector(relDef.pos) and relDef.pos.x or 0,
isvector(relDef.pos) and relDef.pos.y or 0,
isvector(relDef.pos) and relDef.pos.z or 0,
isangle(relDef.angle) and relDef.angle.p or 0,
isangle(relDef.angle) and relDef.angle.y or 0,
isangle(relDef.angle) and relDef.angle.r or 0
)

return true
end

return resolveBoneOrAttachment(rootEnt, entry.attachment, entry.bone, outPos, outAng)
end

local function applyStudioLightingToPanel(view, lights)
view:SetAmbientLight(LIGHT_AMBIENT)

for i = 1, #lights do
local light = lights[i]

if light[1] ~= nil then
view:SetDirectionalLight(light[1], light[2])
end
end
end

local function restoreStudioModelLighting(lights)
if not render or not render.ResetModelLighting or not render.SetModelLighting then return end

render.ResetModelLighting(LIGHT_AMBIENT.r / 255, LIGHT_AMBIENT.g / 255, LIGHT_AMBIENT.b / 255)

for i = 1, #lights do
local light = lights[i]
local col = light[2]

if light[1] ~= nil then
render.SetModelLighting(light[1], col.r / 255, col.g / 255, col.b / 255)
end
end
end

local function drawChildEntry(entry, rootEnt, lights)
local child = entry.ent

if not IsValid(child) then return end

local drawn = false

if entry.bonemerge then
local parEnt = entry.parentEntry and IsValid(entry.parentEntry.ent)
and entry.parentEntry.ent or rootEnt

child:SetPos(parEnt:GetPos())
child:SetAngles(parEnt:GetAngles())

if child.SetParent and (not child.GetParent or child:GetParent() ~= parEnt) then
child:SetParent(parEnt)
end

if EF_BONEMERGE and child.AddEffects
and (not child.IsEffectActive or not child:IsEffectActive(EF_BONEMERGE)) then
child:AddEffects(EF_BONEMERGE)
child:SetLocalPos(VEC_ZERO)
child:SetLocalAngles(ANG_ZERO)
end

if child.InvalidateBoneCache then child:InvalidateBoneCache() end

if child.SetupBones then child:SetupBones() end

drawn = true
elseif resolveOrientation(entry, rootEnt, SCRATCH_POS, SCRATCH_ANG) then
applyLocalOffset(
SCRATCH_POS, SCRATCH_ANG,
entry.posX, entry.posY, entry.posZ,
entry.angP, entry.angY, entry.angR
)
child:SetPos(SCRATCH_POS)
child:SetAngles(SCRATCH_ANG)

if entry.isParent then
if child.InvalidateBoneCache then child:InvalidateBoneCache() end

if child.SetupBones then child:SetupBones() end
end

drawn = true
end

if not drawn then return end

if entry.suppressLighting and render then
if render.SuppressEngineLighting then render.SuppressEngineLighting(true) end

if render.ResetModelLighting then render.ResetModelLighting(1, 1, 1) end
end

if entry.hasColor and render then
if render.SetColorModulation then render.SetColorModulation(entry.r, entry.g, entry.b) end

if render.SetBlend then render.SetBlend(entry.a) end
end

child:DrawModel()

if entry.hasColor and render then
if render.SetBlend then render.SetBlend(1) end

if render.SetColorModulation then render.SetColorModulation(1, 1, 1) end
end

if entry.suppressLighting then
restoreStudioModelLighting(lights)
end
end

local function resolveBonePos(rootEnt, boneName, outPos)
if not isstring(boneName) or boneName == "" or not rootEnt.LookupBone then return false end

local boneId = rootEnt:LookupBone(boneName)

if not boneId then return false end

if rootEnt.GetBoneMatrix then
local mat = rootEnt:GetBoneMatrix(boneId)

if mat then
copyVec(outPos, mat:GetTranslation())

return true
end
end

if rootEnt.GetBonePosition then
local bpos = rootEnt:GetBonePosition(boneId)

if bpos then
copyVec(outPos, bpos)

return true
end
end

return false
end

local function resolveMarkerPosition(entry, rootEnt, outPos)
if not entry or not IsValid(entry.ent) then return false end

if entry.attachment and rootEnt.LookupAttachment and rootEnt.GetAttachment then
local attId = rootEnt:LookupAttachment(entry.attachment)

if isnumber(attId) and attId > 0 then
local att = rootEnt:GetAttachment(attId)

if att and att.Pos then
copyVec(outPos, att.Pos)

return true
end
end
end

if resolveBonePos(rootEnt, entry.bone, outPos) then return true end

if not entry.bonemerge and entry.ent.GetPos then
copyVec(outPos, entry.ent:GetPos())

return true
end

return false
end

local function postDrawModel(self, ent)
local state = self._armoryPreview

if not state or not IsValid(ent) then return end

if ent.InvalidateBoneCache then ent:InvalidateBoneCache() end

if ent.SetupBones then ent:SetupBones() end

local order = state.order

for i = 1, #order do
drawChildEntry(order[i], ent, state.lights)
end

if state.markerText and state.markerEntry
and resolveMarkerPosition(state.markerEntry, ent, SCRATCH_ANCHOR)
and SCRATCH_ANCHOR.ToScreen then
local screen = SCRATCH_ANCHOR:ToScreen()

if screen and screen.visible then
state.markerVisible = true
state.markerX = screen.x
state.markerY = screen.y
else
state.markerVisible = false
end
else
state.markerVisible = false
end
end

local function paintMarkerOverlay(self, w, h)
local state = self._armoryPreview

if not state or not state.markerText or not state.markerVisible then return end

local x = state.markerX * w / ScrW()
local y = state.markerY * h / ScrH()

if x < 0 or y < 0 or x > w or y > h then return end

local size = math.max(22, math.floor(h * 0.13))
local top = y > h * 0.5 and size * 0.3 or h - size * 1.3
local colors, renderer = UI.Theme.colors, UI.Renderer

renderer.Rect(x, math.min(y, top + size * 0.5), 1, math.abs(y - top - size * 0.5), 0, colors.gold)
renderer.Rect(x - size * 0.5, top, size, size, 0, colors.selected)
renderer.Outline(x - size * 0.5, top, size, size, 0, colors.gold)
T.DrawText(state.markerText, "meta", x, top + size * 0.5, colors.text, 1, 1)
end


local function getBarrelRightYaw(entity, alongX, centerX, centerY)
if entity.SetupBones then entity:SetupBones() end

local id = entity.LookupAttachment and entity:LookupAttachment("muzzle") or 0
local muzzle = id > 0 and entity:GetAttachment(id)

if alongX then return muzzle and muzzle.Pos.x < centerX and 90 or -90 end

return muzzle and muzzle.Pos.y < centerY and 180 or 0
end


local MODEL_ANGLES = {
tfa_eft_svd = Angle(0, 172.65, 14.07),
tfa_ins2_panzerfaust3 = Angle(0, -90, 180),
tfa_mw_pkm = Angle(0, 180, 186.36),
}



local MODEL_BOUNDS = {
tfa_eft_svd = {Vector(-2.7, -23.4, -8.8), Vector(3.8, 18.3, 7.3)},
tfa_ins2_akalfa = {Vector(-11.9, -1.2, -6.7), Vector(22.4, 1.9, 5)},
tfa_ins2_deagle = {Vector(-4, -0.9, -3.2), Vector(6.8, 0.9, 2.9)},
tfa_ins2_glock17 = {Vector(-3.3, -0.6, -3.7), Vector(5.2, 0.6, 2.6)},
tfa_ins2_m9 = {Vector(-3.6, -0.5, -3.5), Vector(6.4, 0.5, 2.9)},
tfa_ins2_mr96 = {Vector(-4, -0.9, -2.6), Vector(7.9, 0.9, 3.4)},
tfa_ins2_ots_33_pernach = {Vector(-1.3, -0.9, -7.1), Vector(10.4, 0.9, 2.9)},
tfa_ins2_p320 = {Vector(-3.6, -0.7, -3.3), Vector(6, 0.7, 2.9)},
tfa_ins2_panzerfaust3 = {Vector(-33.4, -3.6, -3.3), Vector(36.2, 5.3, 13.4)},
tfa_ins2_pm = {Vector(-3.5, -0.6, -3.3), Vector(4.4, 0.7, 2.7)},
tfa_ins2_remington_m870 = {Vector(-13.1, -0.7, -5.5), Vector(29.2, 1.5, 2.5)},
tfa_ins2_rpg7_scoped = {Vector(-35, -2.6, -6.5), Vector(33.2, 2.7, 7)},
tfa_ins2_thanez_cobra = {Vector(-4.1, -1.1, -3.3), Vector(9.1, 1, 4)},
tfa_inss_asval = {Vector(-20.2, -2.2, -4), Vector(20.2, 1, 4)},
tfa_tom_fn_minimi_mk1 = {Vector(-16.9, -3.3, -3.2), Vector(21, 3.5, 7.4)},
tfa_tom_giat_famas_f1 = {Vector(-17.6, -2, -5), Vector(17.1, 2.1, 7.2)},
tfa_tom_giat_famas_felin = {Vector(-17.6, -2.3, -5.8), Vector(17.1, 2.2, 6.6)},
tfa_tom_giat_famas_inf = {Vector(-17.6, -2, -5), Vector(17.2, 2.1, 7.3)},
tfa_tom_giat_famas_valorise = {Vector(-17.6, -2.3, -5), Vector(17.1, 2.2, 6.6)},
tfa_tom_glock17_gen5 = {Vector(-4, -0.8, -3.6), Vector(5.5, 0.8, 3)},
}


local function poseModel(entity, class)
local offset = (class and A.Definition(class) or EMPTY_TABLE).Offset
local scale = istable(offset) and offset.Scale

if isnumber(scale) and scale > 0 and entity.SetModelScale then entity:SetModelScale(scale) end

if MODEL_ANGLES[class] and entity.SetAngles then entity:SetAngles(MODEL_ANGLES[class]) end
end

local function updateCameraBounds(entity, host, cam, class)
local bounds = MODEL_BOUNDS[class]
local lo, hi

if bounds then
lo, hi = bounds[1], bounds[2]
else
lo, hi = entity:GetRenderBounds()
end

local modelScale = entity.GetModelScale and entity:GetModelScale() or 1
lo, hi = lo * modelScale, hi * modelScale
local spanX = hi.x - lo.x
local spanY = hi.y - lo.y
local spanZ = hi.z - lo.z
local hostW = host and host.GetWide and host:GetWide() or 1
local hostH = host and host.GetTall and host:GetTall() or 1
local aspect = hostW / math.max(1, hostH)
local radius = math.max(spanX, spanY, spanZ * aspect, MIN_RADIUS) * 0.5

local center = (lo + hi) * 0.5

if entity.GetAngles then center:Rotate(entity:GetAngles()) end

cam.centerX, cam.centerY, cam.centerZ = center.x, center.y, center.z
cam.radius = radius
cam.distance = radius * DISTANCE_MARGIN / HALF_FOV_SIN
cam.defaultYaw = MODEL_ANGLES[class] and 0 or getBarrelRightYaw(entity, spanX >= spanY, cam.centerX, cam.centerY)
cam.defaultPitch = DEFAULT_PITCH
cam.defaultZoom = DEFAULT_ZOOM
end

local function initCameraState(entity, host, camera, class)
local cam = istable(camera) and camera or {}

updateCameraBounds(entity, host, cam, class)

cam.yaw = isnumber(cam.yaw) and cam.yaw or cam.defaultYaw
cam.pitch = isnumber(cam.pitch) and cam.pitch or cam.defaultPitch
cam.zoom = isnumber(cam.zoom) and cam.zoom or cam.defaultZoom
cam.panX = isnumber(cam.panX) and cam.panX or 0
cam.panY = isnumber(cam.panY) and cam.panY or 0
cam.targetYaw = isnumber(cam.targetYaw) and cam.targetYaw or cam.yaw
cam.targetPitch = isnumber(cam.targetPitch) and cam.targetPitch or cam.pitch
cam.targetZoom = isnumber(cam.targetZoom) and cam.targetZoom or cam.zoom
cam.targetPanX = isnumber(cam.targetPanX) and cam.targetPanX or cam.panX
cam.targetPanY = isnumber(cam.targetPanY) and cam.targetPanY or cam.panY

return cam
end

local function approachValue(current, target, rate)
local delta = target - current

if math.abs(delta) <= SNAP_EPSILON then return target end

return current + delta * rate
end

local function applyCamera(view, state)
local cam = state.camera

if not cam then return end

local maxPan = (cam.radius or MIN_RADIUS) * PAN_RADIUS_RATIO
local panX = math.Clamp(cam.panX, -maxPan, maxPan)
local panY = math.Clamp(cam.panY, -maxPan, maxPan)
local pitch = math.Clamp(cam.pitch, PITCH_MIN, PITCH_MAX)
local zoom = math.Clamp(cam.zoom, ZOOM_MIN, ZOOM_MAX)
local dist = cam.distance * zoom

local camAng = state.camAng
camAng.p = pitch
camAng.y = cam.yaw
camAng.r = 0

local fwd = camAng:Forward()
local right = camAng:Right()
local up = camAng:Up()


local lookAt = state.lookAt
lookAt.x = cam.centerX - right.x * panX + up.x * panY
lookAt.y = cam.centerY - right.y * panX + up.y * panY
lookAt.z = cam.centerZ - right.z * panX + up.z * panY

local camPos = state.camPos
camPos.x = lookAt.x + fwd.x * dist
camPos.y = lookAt.y + fwd.y * dist
camPos.z = lookAt.z + fwd.z * dist

view:SetLookAt(lookAt)
view:SetCamPos(camPos)
end

local function dress(view, entity, state, item, selected, focusKey, number, precomputed)
cleanupChildren(state)

local safeSelected = istable(selected) and selected or EMPTY_TABLE
local vis = precomputed or visuals(item and item.class, safeSelected, focusKey)
local desiredModel = mounted(vis.worldModel) or mounted(item and item.model)

if desiredModel and entity.SetModel then
local currentModel = entity.GetModel and entity:GetModel() or state.currentModel

if currentModel ~= desiredModel then
entity:SetModel(desiredModel)
state.currentModel = desiredModel

if state.camera and entity.GetRenderBounds then
updateCameraBounds(entity, view:GetParent(), state.camera, item and item.class)
applyCamera(view, state)
end
end
end

resetEntityState(entity, state)

if vis.skin ~= 0 and entity.SetSkin then
entity:SetSkin(vis.skin)
end

applySubMaterials(entity, vis.subMaterials)
applyTomBodygroups(entity, item and item.class, safeSelected)

local missing = vis.partial
local children = {}

for name, def in pairs(vis.elements) do
local elemType = resolveElementType(def)

if def._funcActive then
missing = true
elseif elemType == "Bodygroup" and def.index ~= nil and isnumber(def.value_active) then
local bgKey = tonumber(def.index) or def.index
local inactiveVal = isnumber(def.value_inactive) and def.value_inactive or 0
vis.body[bgKey] = def.active and def.value_active or inactiveVal
elseif elemType == "Model" and not def.hide and def.active ~= false then
local entry = createChildEntry(name, def)

if entry then
children[name] = entry
else
missing = true
end
end
end

applyBodygroups(entity, vis.body)
applyBoneMods(entity, vis.boneMods, state)

if vis.skinID then
applyWeaponSkin(entity, children, vis.skinID, vis.opticLayers)
end

if entity.InvalidateBoneCache then entity:InvalidateBoneCache() end

if entity.SetupBones then entity:SetupBones() end

state.order = buildRenderOrder(vis.elements, children)
state.markerEntry = nil
state.markerVisible = false
state.markerText = isnumber(number) and string.format("%02d", number) or nil

for name in SortedPairs(vis.markers) do
if children[name] then
state.markerEntry = children[name]
break
end
end

return missing
end

local function layoutCamera(self)
local state = self._armoryPreview

if not state or not state.camera then return end

if state.dragMode ~= DRAG_NONE and input and input.IsMouseDown then
local stillDown = (state.dragMode == DRAG_ROTATE and input.IsMouseDown(MOUSE_LEFT))
or (state.dragMode == DRAG_PAN and input.IsMouseDown(MOUSE_RIGHT))

if not stillDown then
state.dragMode = DRAG_NONE
self:MouseCapture(false)
end
end

local cam = state.camera
local ft = FrameTime and FrameTime() or 0
local rate = math.min(1, math.max(0, ft) * CAMERA_LERP_SPEED)

if rate > 0 then
cam.yaw = approachValue(cam.yaw, cam.targetYaw, rate)
cam.pitch = approachValue(cam.pitch, cam.targetPitch, rate)
cam.zoom = approachValue(cam.zoom, cam.targetZoom, rate)
cam.panX = approachValue(cam.panX, cam.targetPanX, rate)
cam.panY = approachValue(cam.panY, cam.targetPanY, rate)
end

applyCamera(self, state)
end

local function onMousePressed(self, key)
local state = self._armoryPreview

if not state then return end

local mx = gui and gui.MouseX and gui.MouseX() or 0
local my = gui and gui.MouseY and gui.MouseY() or 0

if key == MOUSE_LEFT then
local now = RealTime and RealTime() or (CurTime and CurTime() or 0)

if state.lastLeftClick and (now - state.lastLeftClick) <= DOUBLE_CLICK_TIME
and math.abs(mx - state.lastClickX) <= DOUBLE_CLICK_RADIUS
and math.abs(my - state.lastClickY) <= DOUBLE_CLICK_RADIUS then
state.lastLeftClick = nil
state.dragMode = DRAG_NONE
self:MouseCapture(false)
A.ResetPreviewCamera(self)

return
end

state.lastLeftClick = now
state.lastClickX = mx
state.lastClickY = my
state.dragMode = DRAG_ROTATE
state.dragX = mx
state.dragY = my
self:MouseCapture(true)
elseif key == MOUSE_RIGHT then
state.dragMode = DRAG_PAN
state.dragX = mx
state.dragY = my
self:MouseCapture(true)
end
end

local function onCursorMoved(self)
local state = self._armoryPreview

if not state or state.dragMode == DRAG_NONE or not state.camera then return end

local mx = gui and gui.MouseX and gui.MouseX() or 0
local my = gui and gui.MouseY and gui.MouseY() or 0
local dx = mx - state.dragX
local dy = my - state.dragY

state.dragX = mx
state.dragY = my

local cam = state.camera

if state.dragMode == DRAG_ROTATE then
cam.targetYaw = cam.targetYaw + dx * ROTATE_SPEED
cam.targetPitch = math.Clamp(cam.targetPitch - dy * PITCH_SPEED, PITCH_MIN, PITCH_MAX)
elseif state.dragMode == DRAG_PAN then
local panelH = math.max(1, self.GetTall and self:GetTall() or 1)
local panScale = 2 * cam.distance * cam.zoom * HALF_FOV_TAN / panelH
local maxPan = cam.radius * PAN_RADIUS_RATIO

cam.targetPanX = math.Clamp(cam.targetPanX - dx * panScale, -maxPan, maxPan)
cam.targetPanY = math.Clamp(cam.targetPanY + dy * panScale, -maxPan, maxPan)
end
end

local function onMouseReleased(self, key)
local state = self._armoryPreview

if not state or state.dragMode == DRAG_NONE then return end

if key == nil or (state.dragMode == DRAG_ROTATE and key == MOUSE_LEFT)
or (state.dragMode == DRAG_PAN and key == MOUSE_RIGHT) then
state.dragMode = DRAG_NONE
self:MouseCapture(false)
end
end

local function onMouseWheeled(self, delta)
local state = self._armoryPreview

if not state or not state.camera then return true end

local cam = state.camera
cam.targetZoom = math.Clamp(cam.targetZoom - delta * ZOOM_STEP, ZOOM_MIN, ZOOM_MAX)

return true
end

local function ensurePreviewState(view)
local state = view._armoryPreview

if state then return state end

state = {
order = {},
hasBoneMods = false,
dragMode = DRAG_NONE,
dragX = 0,
dragY = 0,
lastClickX = 0,
lastClickY = 0,
markerVisible = false,
markerX = 0,
markerY = 0,
camPos = Vector(0, 0, 0),
lookAt = Vector(0, 0, 0),
camAng = Angle(0, 0, 0),
}
view._armoryPreview = state
view.PostDrawModel = postDrawModel
view.PaintOver = paintMarkerOverlay
view.LayoutEntity = layoutCamera
view.OnMousePressed = onMousePressed
view.OnCursorMoved = onCursorMoved
view.OnMouseReleased = onMouseReleased
view.OnMouseWheeled = onMouseWheeled

local prevRemove = view.OnRemove

view.OnRemove = function(self)
cleanupChildren(state)

if prevRemove then
prevRemove(self)
end
end

return state
end

local function resolveFocusKey(group)
if istable(group) and group.index ~= nil then return tostring(group.index) end

if group ~= nil then return tostring(group) end

return nil
end

function A.ResetPreviewCamera(view)
if not IsValid(view) then return end

local state = view._armoryPreview

if not state or not state.camera then return end

local cam = state.camera
cam.targetYaw = cam.defaultYaw or 90
cam.targetPitch = cam.defaultPitch or DEFAULT_PITCH
cam.targetZoom = cam.defaultZoom or DEFAULT_ZOOM
cam.targetPanX = 0
cam.targetPanY = 0
end

local function selectionKey(selected, focusKey, number)
local parts = {focusKey or "", tostring(number)}

for key, id in SortedPairs(selected) do
parts[#parts + 1] = key .. "=" .. id
end

return table.concat(parts, "|")
end

local function createView(host)
local item, selected, focusKey, number = host.armoryItem, host.armorySelected, host.armoryFocus, host.armoryNumber
local previewVis = visuals(item and item.class, selected, focusKey)
local modelPath = mounted(previewVis.worldModel) or mounted(item and item.model)

if not modelPath then return HINT_UNAVAILABLE end

local view = vgui.Create("DModelPanel", host)
view:Dock(FILL)
view:SetModel(modelPath)

local entity = view:GetEntity()

if not IsValid(entity) then
view:Remove()

return HINT_UNAVAILABLE
end

host.armoryView = view
host.Paint = nil
host.OnMousePressed = nil

poseModel(entity, item and item.class)

local state = ensurePreviewState(view)
state.currentModel = modelPath
state.camera = initCameraState(entity, host, host.armoryCamera, item and item.class)
state.key = selectionKey(selected, focusKey, number)

view:SetFOV(CAMERA_FOV)
view:SetCursor("sizeall")
state.lights = (state.camera.defaultYaw == 90 or state.camera.defaultYaw == 0) and STUDIO_LIGHTS or STUDIO_LIGHTS_TURNED
applyStudioLightingToPanel(view, state.lights)

state.partial = dress(view, entity, state, item, selected, focusKey, number, previewVis)
applyCamera(view, state)

return state.partial and HINT_PARTIAL or HINT_CONTROLS
end

function A.ResetPreview(host)
A.ResetPreviewCamera(host.armoryView)
end

function A.UpdatePreview(host, selected, group, number)
host.armorySelected = istable(selected) and selected or EMPTY_TABLE
host.armoryFocus, host.armoryNumber = resolveFocusKey(group), number

local view = host.armoryView

if not IsValid(view) then
return next(host.armorySelected) and createView(host) or HINT_CONTROLS
end

local entity = view:GetEntity()

if not IsValid(entity) then return HINT_UNAVAILABLE end

local state = ensurePreviewState(view)
local key = selectionKey(host.armorySelected, host.armoryFocus, number)

if state.key ~= key then
state.key = key
state.partial = dress(view, entity, state, host.armoryItem, host.armorySelected, host.armoryFocus, number)
end

return state.partial and HINT_PARTIAL or HINT_CONTROLS
end



function A.Preview(host, item, selected, camera, group, in3D)
host.armoryItem, host.armoryCamera = item, camera
host.armorySelected = istable(selected) and selected or EMPTY_TABLE
host.armoryFocus = resolveFocusKey(group)

local mat = A.Thumbnail(item)

if in3D or not mat then
local hint = createView(host)

if hint ~= HINT_UNAVAILABLE then return hint end
end

local hasModel = (mounted(item.model) or mounted(visuals(item.class, EMPTY_TABLE).worldModel)) ~= nil

host.Paint = function(self, w, h)
if not mat then
T.DrawText(HINT_NO_PREVIEW, "body", w * 0.5, h * 0.5, UI.Theme.colors.muted, 1, 1)

return
end

A.DrawThumbnail(mat, 0, 0, w, h)

if hasModel then
T.DrawText(HINT_PHOTO, "body", w * 0.5, h * 0.94, UI.Theme.colors[self:IsHovered() and "text" or "muted"], 1, 1)
end
end

if not hasModel then return HINT_UNAVAILABLE end

host:SetCursor("hand")
host.OnMousePressed = function(self, key)
createView(self)

if IsValid(self.armoryView) then self.armoryView:OnMousePressed(key) end
end

return HINT_CONTROLS
end



local IMAGE_INTERVAL = 0.05
local waiting = {}

function A.PreloadThumbnails(items)
for i = #items, 1, -1 do
waiting[#waiting + 1] = items[i]
end

timer.Create("ParadoxMRP:ArmoryImages", IMAGE_INTERVAL, 0, function()
local item = table.remove(waiting)

if item then
A.Thumbnail(item)

if item.class then A.Definition(item.class) end
else
timer.Remove("ParadoxMRP:ArmoryImages")
end
end)
end

local function addOptionThumbnails(class, known, addTask)
for _, group in ipairs(A.Groups(class)) do
for _, option in ipairs(group.options) do
if not known[option.id] then
known[option.id] = true
addTask(function() A.Thumbnail(option) end)
end
end
end
end



if MarnalPreload then
MarnalPreload.Add("armory", function(addTask)
local first, others = MarnalPreload.GetWeapons()

for folder in pairs(folders) do
listFolder(folder)
coroutine.yield()
end

for _, list in ipairs({first, others}) do
for _, swep in ipairs(list) do
addTask(function()
A.Thumbnail({class = swep.ClassName})
A.Definition(swep.ClassName)
end)
end
end

local known = {}

for _, swep in ipairs(first) do
addOptionThumbnails(swep.ClassName, known, addTask)
coroutine.yield()
end
end)
end

