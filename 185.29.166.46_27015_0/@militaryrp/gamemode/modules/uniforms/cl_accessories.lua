-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/cl_accessories.lua

local A, G = ParadoxMRP.Uniforms.Accessories, ParadoxMRP.Uniforms.Gear
local hookID = "ParadoxMRP:Accessories"
local cache, pending, corpses = {}, {}, {}
local headless = {}
local headSlots = {crew = true, hood = true, face = true, eyes = true, head = true, gear_hood = true}

local function removeModels(state)
for slot, child in pairs(state.children) do
if IsValid(child) then child:Remove() end
state.children[slot] = nil
end
end

local function restore(ent)
local state = pending[ent]
if not state then return end
pending[ent] = nil
if not IsValid(ent) then return end
local same = state.model == ent:GetModel()
if state.materials then
for slot, path in pairs(state.materials) do
local actual = ent:GetSubMaterial(slot) or ""
if actual == "engine/occlusionproxy" or actual == "" then
ent:SetSubMaterial(slot, same and path ~= "" and path or nil)
end
state.materials[slot] = nil
end
end
if not same then return end
for id, value in pairs(state.restore) do ent:SetBodygroup(id, value) end
return state
end

local function clear(ent)
restore(ent)
if cache[ent] then
removeModels(cache[ent])
cache[ent] = nil
end
end

local function detach(ent)
clear(ent)
local body = corpses[ent]
if not body then return end
if IsValid(ent) and ent.RenderOverride == body.draw then ent.RenderOverride = body.original end
corpses[ent] = nil
end


local function activeLabel(group, state)
local models = group.submodels
if not models then return "" end
local name = string.lower(models[state] or models[tostring(state)] or "")
return name ~= "empty" and name or ""
end

local function headwear(label)
if label:find("kepi", 1, true) or label:find("képi", 1, true) then return "kepi" end
if label:find("pilot_helmet", 1, true) then return "pilot" end
if label:find("tankcrew", 1, true) or label:find("elno", 1, true) or label:find("tsh", 1, true) then return "tank" end
if label:find("altyn", 1, true) or label:find("maska", 1, true)
or label:find("kiver", 1, true) or label:find("titan", 1, true) then return "closed" end
if label:find("beret", 1, true) or label:find("béret", 1, true) or label:find("cap", 1, true)
or label:find("casquette", 1, true) or label:find("calot", 1, true) or label:find("fleece", 1, true)
or label:find("hat_0[1235]") then return "beret" end
return "helmet"
end

local function emptyIndex(group)
local names = group.submodels
if not names then return end
for i = 0, group.num - 1 do
local name = names[i] or names[tostring(i)]
if name and (name == "" or string.lower(name) == "empty") then return i end
end
end

local function configure(state, values, profile)
local combined = profile.combined
if combined then
state.restore, state.hide, state.layered = {}, {}, values.hood ~= ""
if state.layered then
local head
state.fit, state.neck, head = A.CombinedHood(combined, state.body)
local current = state.body[combined.head]
if current ~= head then state.restore[combined.head], state.hide[combined.head] = current, head end
end
return
end
state.neck = nil
local hood, mask = values.hood ~= "", A.Items[values.face]
local ownHat = values.head ~= ""
local ownEyes = values.eyes ~= "" or mask and mask.coversEyes
local kind, headset, visor = "bare", false, false
state.restore, state.hide = {}, {}
state.layered = hood
for _, group in ipairs(state.groups) do
local name = string.lower(group.name)
local id = group.id
local current = state.body[id]
local active = activeLabel(group, current)
local hat = A.IsNativeHatGroup(name)
local frenchHead = name:find("french_army_head", 1, true) == 1
if active ~= "" then
if name:find("headset", 1, true) or active:find("headset", 1, true) then headset = true end
if active:find("visor_down", 1, true) or active:find("goggles_down", 1, true) then visor = true end
if hat and (kind == "bare" or kind == "helmet" or kind == "beret") then kind = headwear(active) end
if name == "head balaclava" then state.layered = true end
end
if frenchHead and current > 0 then state.layered = true end

local hide = ownHat and (hat or name:find("helmet -", 1, true) == 1)
or ownEyes and A.IsNativeEyeGroup(name)
or hood and name == "head balaclava"
or (hood or mask) and name == "head mask"
local empty = hood and frenchHead and group.num > 1 and 0 or hide and emptyIndex(group)
if empty and current ~= empty then
state.restore[id], state.hide[id] = current, empty
end
end


if state.cap and kind == "bare" then kind = "beret" end
if ownHat then
kind = values.head
elseif kind == "helmet" and visor then
kind = "closed"
elseif kind == "bare" and (headset or values.face == "avon_m53a1" or values.eyes ~= "") then
kind = "headset"
end
state.fit = A.FitIndex[kind] or 0
end

local function attach(ent, state, slot, path)
local child = state.children[slot]
if IsValid(child) then
if child:GetModel() == path and child:GetParent() == ent then return child end
child:Remove()
end
state.children[slot] = nil


if not path or not file.Exists(path, "GAME") then return end
child = ClientsideModel(path, RENDERGROUP_BOTH)
if not IsValid(child) then return end
if child:GetModel() ~= path or child:GetBoneCount() < 1 then
child:Remove()
return
end
child:SetNoDraw(true)
child:DrawShadow(false)
child:SetParent(ent)
child:AddEffects(EF_BONEMERGE)
child:AddEffects(EF_PARENT_ANIMATES)
state.children[slot] = child
return child
end

local root = "marnal/tenues_communes/field_gear/"
local materials = {beta = "g_b739ac190edb5d12", attaka = "g_3ef7042699d74bf8", press_vest = "g_bd57c98691c9c2a1"}
local vestGroups = {
pilot = {groups = {[6] = 0, [7] = 2}, materials = {10, 11}},
tank = {groups = {[10] = 0, [11] = 3}, materials = {17}},
}

local function applyFinish(child, item)
if child.mrpFinish == item then return end
child.mrpFinish = item
local base = materials[item.base]
if not base then
local path = item.finish ~= "original" and root .. item.base .. "_" .. item.finish or nil
child:SetSubMaterial(0, path)
return
end
local finish = item.base == "press_vest" and "fr" or item.finish
for i, material in ipairs(child:GetMaterials()) do
if material == root .. base then
local path = finish ~= "original" and root .. base .. "_" .. finish or nil
child:SetSubMaterial(i - 1, path)
end
end
end

local function dressGear(ent, state, selection, offset)
local profile = G.Profile(state.model)
if not profile then return end
local data = G.Visible(state.model, selection, offset)
state.vest = nil
for _, slot in ipairs(G.Slots) do
local item = G.Items[data[slot]]
local path
if item then
local suffix = slot == "vest" and "_fr" or slot == "bag" and profile.female and "_female" or ""
path = "models/" .. root .. item.base .. suffix .. ".mdl"
end
local child = attach(ent, state, "gear_" .. slot, path)
if IsValid(child) then
if slot == "bag" then
child:SetBodygroup(0, (state.body[6] or 0) > 0 and 3 or 1)
elseif slot == "hood" then
local hat = state.body[14] or 0
child:SetBodygroup(0, hat == 0 and 0 or hat < 6 and 1 or 2)
else
state.vest = profile.pilot and vestGroups.pilot or vestGroups.tank
for id, value in pairs(state.vest.groups) do
if state.body[id] ~= nil then
state.hide[id], state.restore[id] = value, state.body[id]
end
end
end
applyFinish(child, item)
end
end
end

local function update(ent, state, data, profile, job, equipment, offset, trusted)
local values = A.Effective(state.model, job and job.faction or profile.faction, data, state.body,
job and job.regiment or trusted, equipment)

if state.cap and A.HarnessClash(values.face, values.head, "beret") then values.face, values.faceSkin = "", 0 end

for _, slot in ipairs(A.Slots) do
local child = attach(ent, state, slot, A.Path(values[slot]))
if not child then values[slot] = "" end
end
configure(state, values, profile)

state.hoodFirst = profile.combined ~= nil and values.hood ~= ""
for _, slot in ipairs(A.Slots) do
local child = state.children[slot]
if IsValid(child) then
local id = values[slot]
local item = A.Items[id]
if slot == "hood" then
child:SetBodygroup(0, state.fit)
child:SetBodygroup(1, state.neck or profile.neckFit or 0)
elseif item.layered then


child:SetBodygroup(0, (state.layered or item.wideStrap) and 1 or 0)
end
local skin = values[slot .. "Skin"] or 0
if id == "goggles_6b34" and profile.faction == "france" then skin = skin + 2 end

if id == "panama" then skin = (state.body[24] or 0) % 4 end
child:SetSkin(skin)
end
end
dressGear(ent, state, equipment, offset)
end

local function empty(data)
return not data or not data.equipment and data.hood == "" and data.face == "" and data.eyes == "" and data.head == ""
end




local capMaterials = {[3] = {[13] = true, [14] = true}, [11] = {[26] = true, [27] = true}}


local flat = Vector(0, 0, 0)
local function hideRank(child)
local bone = child.mrpRankBone
local matrix = bone and child:GetBoneMatrix(bone)
if not matrix then return end
matrix:Scale(flat)
child:SetBoneMatrix(bone, matrix)
end

local function crewModel(ent, state, cap)
local face = cap and state.model:match("/fr_%a+_(.+)%.mdl$")
local path = face and "models/marnal/tenue_trfr/infanterie/fr_ce_" .. face .. ".mdl"
local child = attach(ent, state, "crew", path)
if not IsValid(child) then return end
child:SetSkin(0)
child:SetBodygroup(3, cap.index)
local keep = capMaterials[cap.index] or {}
for slot = 0, 31 do
child:SetSubMaterial(slot, not keep[slot] and "engine/occlusionproxy" or nil)
end
if not child.mrpRankBone then
child.mrpRankBone = child:LookupBone("ValveBiped.Bip01_L_UpperArm")
child:AddCallback("BuildBonePositions", hideRank)
end
end


local function prepare(ent, data, owner, selection, fixedJob, trusted)
restore(ent)
local equipment = selection or data and data.equipment
local gearCode = equipment and G.Encode(equipment) or 0
local cap = IsValid(ent) and ParadoxMRP.Uniforms.CrewBeret(ent:GetModel())
if cap and (ent:GetBodygroup(cap.group) ~= cap.bare
or not (ent.mrpCrewBeret or ent:GetNW2Bool("MRPCrewBeret", false))) then cap = nil end
if not IsValid(ent) or not data or (not cap and gearCode == 0 and empty(data)) then
clear(ent)
return
end
local model = ent:GetModel()
local profile = A.Profile(model) or G.Profile(model)
if not profile then clear(ent) return end
local state = cache[ent]
if not state or state.model ~= model then
clear(ent)
state = {model = model, groups = ent:GetBodyGroups(), body = {}, children = {}}
cache[ent] = state
ent:CallOnRemove(hookID, detach)
end
local job = fixedJob or IsValid(owner) and Paradox.JobsByTeam[owner:Team()]
local key = A.Encode(data)
local offset = gearCode ~= 0 and G.Offset(ent) or 0
local dirty = state.cap ~= cap or not state.hide or key ~= state.key or state.job ~= job or ent:GetSkin() ~= state.skin
or gearCode ~= state.gearCode or offset ~= state.offset
for _, group in ipairs(state.groups) do
local value = ent:GetBodygroup(group.id)
if state.body[group.id] ~= value then
state.body[group.id] = value
dirty = true
end
end
for _, child in pairs(state.children) do
if not IsValid(child) or child:GetParent() ~= ent then dirty = true break end
end
if dirty then
state.key, state.job, state.skin = key, job, ent:GetSkin()
state.gearCode, state.offset = gearCode, offset
state.cap = cap
crewModel(ent, state, cap)
update(ent, state, data, profile, job, equipment, offset, trusted)
end
if state.vest then
state.materials = state.materials or {}
for _, slot in ipairs(state.vest.materials) do
state.materials[slot] = ent:GetSubMaterial(slot) or ""
ent:SetSubMaterial(slot, "engine/occlusionproxy")
end
end
for id, value in pairs(state.hide) do ent:SetBodygroup(id, value) end
pending[ent] = state
end

local drawOrder = {"crew"}
for _, id in ipairs(A.Slots) do drawOrder[#drawOrder + 1] = id end
for _, id in ipairs(G.Slots) do drawOrder[#drawOrder + 1] = "gear_" .. id end



local drawing = {}


local FAR, EYES_FAR = 3000, 1200
local TRANSLUCENT = STUDIO_TRANSPARENCY or 2147483648

local function drawChildren(ent, state, only)
if drawing[ent] then return end
drawing[ent] = true
local frame = state.live and FrameNumber()
for _, slot in ipairs(drawOrder) do
local child = state.children[slot]
local wanted = only and slot == only or not only and not (state.early and slot == "hood")
if wanted and IsValid(child) and not (headless[ent] and headSlots[slot]) and not (state.noEyes and slot == "eyes") then

if not frame or child.mrpFrame ~= frame then
child.mrpFrame = frame
child:InvalidateBoneCache()
child:SetupBones()
end
child:DrawModel()
end
end
drawing[ent] = nil
if not only then state.early = nil end
end



local function drawFirst(ent, state, flags)
if not state or not state.hoodFirst or drawing[ent] then return end
if bit.band(flags or 0, TRANSLUCENT) == 0 then drawChildren(ent, state, "hood") end
state.early = true
end

local function finish(ent)

local state = restore(ent)
if state then drawChildren(ent, state) end
end


local function forgetHeadless(ent)
headless[ent] = nil
end

function A.SetHeadless(ent)
if not IsValid(ent) then return end
headless[ent] = true
ent:CallOnRemove(hookID .. ":Headless", forgetHeadless)
end

function A.BindPreview(panel, data, owner, gear)
local before, after, removed = panel.PreDrawModel, panel.PostDrawModel, panel.OnRemove
panel.PreDrawModel = function(self, ent)
if before and before(self, ent) == false then return false end
local selection = data
if isfunction(data) then selection = data() end
prepare(ent or self:GetEntity(), selection, owner, gear and gear())

local ranks = ParadoxMRP.Ranks
if ranks and ranks.SyncKepi then ranks.SyncKepi(ent or self:GetEntity()) end
drawFirst(ent or self:GetEntity(), pending[ent or self:GetEntity()])
end
panel.PostDrawModel = function(self, ent)
finish(ent or self:GetEntity())
if after then after(self, ent) end
end
panel.OnRemove = function(self)
local ent = self:GetEntity()
if IsValid(ent) then clear(ent) end
if removed then removed(self) end
end
end






hook.Add("PrePlayerDraw", hookID, function(ply, flags)
drawFirst(ply, pending[ply], flags)
end)

local function unseen(ply)
return ply:IsDormant() or ply:GetNoDraw() or ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
end




local CHECK = 0.1
local idle, distant = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})

local function unchanged(ply, state, data, now)
if not state.live or state.data ~= data or now >= state.check then return false end
if ply:GetModel() ~= state.model or ply:GetSkin() ~= state.skin then return false end
for id, value in pairs(state.restore) do
if ply:GetBodygroup(id) ~= value then return false end
end

return state.vest == nil
end

local function preparePlayer(ply, now)
local data = A.ReadEntity(ply)
local rest = idle[ply]
if rest and rest.data == data and now < rest.check and rest.model == ply:GetModel() then return end

local state = cache[ply]
if state and unchanged(ply, state, data, now) then
for id, value in pairs(state.hide) do ply:SetBodygroup(id, value) end
pending[ply] = state
return
end

prepare(ply, data, ply)
state = cache[ply]
local check = now + CHECK * (1 + (ply:EntIndex() % 8) / 8)
if state then
state.live, state.data, state.check = true, data, check
idle[ply] = nil
else
rest = rest or {}
rest.data, rest.check, rest.model = data, check, ply:GetModel()
idle[ply] = rest
end
end


local views, viewCount, viewFrame = {}, 0, nil
hook.Add("PreDrawOpaqueRenderables", hookID, function(_, sky)
if sky then return end
local frame = FrameNumber()
if viewFrame ~= frame then viewFrame, viewCount = frame, 0 end
local setup = render.GetViewSetup()
viewCount = viewCount + 1
local view = views[viewCount] or {}
views[viewCount] = view
view.origin = setup.origin
view.zoom = math.tan(math.rad(setup.fov_unscaled or setup.fov) * 0.5) ^ 2
end)


local function tooFar(ply, state)
if viewCount == 0 then return false end
local position, distance = ply:GetPos(), math.huge
for i = 1, viewCount do
distance = math.min(distance, views[i].origin:DistToSqr(position) * views[i].zoom)
end

local slack = distant[ply] and 0.85 or 1
if state then state.noEyes = distance > EYES_FAR * EYES_FAR * (state.noEyes and 0.85 or 1) end
return distance > FAR * FAR * slack
end

hook.Add("PreRender", hookID, function()
local now = RealTime()
for _, ply in ipairs(player.GetAll()) do
if not unseen(ply) then
local far = tooFar(ply, cache[ply])
distant[ply] = far or nil
if not far then preparePlayer(ply, now) end
end
end
end)

hook.Add("PostPlayerDraw", hookID, function(ply, flags)
local state = pending[ply]
if state then

local frame = FrameNumber()
if bit.band(flags or 0, TRANSLUCENT) == 0 then
state.opaque = frame
elseif state.opaque == frame then
state.early = nil
return
end
drawChildren(ply, state)
return
end


if distant[ply] or unseen(ply) then return end
local rest = idle[ply]
if rest and rest.data == A.ReadEntity(ply) and RealTime() < rest.check then return end
prepare(ply, A.ReadEntity(ply), ply)
finish(ply)
end)

hook.Add("PostRender", hookID, function()
for ent in pairs(pending) do restore(ent) end
end)




local function prepareBody(ent, body)
local state = cache[ent]
local far = tooFar(ent, state)
distant[ent] = far or nil
if far then return end

local now = RealTime()
if now < body.check then
if not state then
if body.model == ent:GetModel() then return end
elseif unchanged(ent, state, body.data, now) then
for id, value in pairs(state.hide) do ent:SetBodygroup(id, value) end
pending[ent] = state
return
end
end

prepare(ent, body.data, nil, nil, body.job, true)
state = cache[ent]
body.check, body.model = now + CHECK * (1 + (ent:EntIndex() % 8) / 8), ent:GetModel()
if state then state.live, state.data, state.check = true, body.data, body.check end
end





function A.BindRagdoll(ent, data, job)
if not IsValid(ent) then return end
if empty(data) and not ent.mrpCrewBeret and not ent:GetNW2Bool("MRPCrewBeret", false) then detach(ent) return end
local body = corpses[ent]
if body then
body.data = data
if job then body.job = job end
body.check = 0
return
end
body = {original = ent.RenderOverride, data = data, job = job, check = 0}
body.draw = function(ragdoll, flags)
if ragdoll:IsDormant() or ragdoll:GetNoDraw() then return end
prepareBody(ragdoll, body)
drawFirst(ragdoll, pending[ragdoll], flags)
if body.original then body.original(ragdoll, flags) else ragdoll:DrawModel(flags) end
local state = restore(ragdoll)
if not state then return end

local frame = FrameNumber()
if bit.band(flags or 0, TRANSLUCENT) == 0 then
state.opaque = frame
elseif state.opaque == frame then
state.early = nil
return
end
drawChildren(ragdoll, state)
end
corpses[ent] = body
ent.RenderOverride = body.draw
ent:CallOnRemove(hookID, detach)
end

hook.Add("CreateClientsideRagdoll", hookID, function(source, ent)
if IsValid(source) and source:IsPlayer() then
ent.mrpCrewBeret = source:GetNW2Bool("MRPCrewBeret", false)
A.BindRagdoll(ent, table.Copy(A.ReadEntity(source)), Paradox.JobsByTeam[source:Team()])
end
end)




local awaited = {}

local function syncBody(ent)
if not IsValid(ent) or not ent:GetClass():find("ragdoll", 1, true) then return end
local selected = ent:GetNWString(A.NetworkKey, "") ~= ""
if selected or ent:GetNW2Bool("MRPCrewBeret", false) then A.BindRagdoll(ent, A.ReadEntity(ent)) end
if selected then awaited[ent] = nil else awaited[ent] = awaited[ent] or CurTime() + 5 end
end

timer.Create(hookID .. ":Bodies", 0.25, 0, function()
for ent, deadline in pairs(awaited) do
if not IsValid(ent) or CurTime() > deadline then
awaited[ent] = nil
else
syncBody(ent)
end
end
end)

hook.Add("NetworkEntityCreated", hookID, syncBody)
hook.Add("NotifyShouldTransmit", hookID, function(ent, transmitting)
if transmitting then syncBody(ent) else awaited[ent] = nil detach(ent) end
end)
hook.Add("EntityNetworkedVarChanged", hookID, function(ent, key, _, value)
if key == "MRPCrewBeret" and IsValid(ent) and ent:GetClass():find("ragdoll", 1, true) then
ent.mrpCrewBeret = value == true
A.BindRagdoll(ent, A.ReadEntity(ent))
return
end
if key ~= A.NetworkKey or not IsValid(ent) or not ent:GetClass():find("ragdoll", 1, true) then return end
if not value or value == "" then detach(ent) return end
A.BindRagdoll(ent, A.UnpackVisible(tonumber(value)))
end)


hook.Add("Think", hookID, function()
for ent in pairs(pending) do restore(ent) end

if next(drawing) then drawing = {} end
end)

if A.ReleaseModels then A.ReleaseModels() end
function A.ReleaseModels()
for ent in pairs(corpses) do detach(ent) end
for ent in pairs(cache) do clear(ent) end
end
hook.Add("ShutDown", hookID, A.ReleaseModels)

