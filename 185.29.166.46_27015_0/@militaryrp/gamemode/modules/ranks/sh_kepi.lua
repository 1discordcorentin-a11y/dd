-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/sh_kepi.lua
local Ranks = ParadoxMRP.Ranks
local models = {}
local stem = "models/" .. ParadoxMRP.JobRegiments.fr_prevotale.modelStem

for _, face in ipairs({"white_01", "white_02", "african", "asian", "greek", "persian"}) do
models[stem .. face .. ".mdl"] = true
end




local kepiMaterials = {
["marnal/gendarmerie/gp/kepi_real/blue"] = "blue",
["marnal/gendarmerie/gp/kepi_real/strap"] = "strap",
["marnal/gendarmerie/gp/kepi_real/grenade"] = "grenade",
["marnal/gendarmerie/gp/kepi_real/silver"] = "silver",
["marnal/gendarmerie/gp/kepi_real/black"] = "black",
["marnal/gendarmerie/gp/kepi_real/gold"] = "gold",
["marnal/gendarmerie/gp/kepi_real/red"] = "red",
}
local hidden = "engine/occlusionproxy"
local visiblePrefix = "!paradoxmrp_kepi_"

local hatGroups, slotCache = {}, {}

function Ranks.IsPrevotalModel(model)
return isstring(model) and models[string.lower(model)] == true
end


function Ranks.WearsKepi(ent)
if not IsValid(ent) then return false end
local model = string.lower(ent:GetModel() or "")
if not models[model] then return false end
local group = hatGroups[model]
if not group then
group = ent:FindBodygroupByName("Kepi, calot et casques")
if not group or group < 0 then return false end
hatGroups[model] = group
end
return ent:GetBodygroup(group) == 1
end

local function kepiSlots(ent, model)
local slots = slotCache[model]
if slots then return slots end
slots = {}
for i, path in ipairs(ent:GetMaterials() or {}) do
local name = kepiMaterials[string.lower(string.gsub(path, "\\", "/"))]
if name then slots[#slots + 1] = {slot = i - 1, name = name} end
end
slotCache[model] = slots
return slots
end






function Ranks.SyncKepi(ent)
if not IsValid(ent) then return end
local model = string.lower(ent:GetModel() or "")
local slots = models[model] and kepiSlots(ent, model)
local key
if slots and #slots > 0 then key = model .. (Ranks.WearsKepi(ent) and "|1" or "|0") end

local prior = ent.mrpKepi
if prior and prior.key == key then
local intact = true
for slot, path in pairs(prior.set) do
if (ent:GetSubMaterial(slot) or "") ~= path then intact = false break end
end
if intact then return end
end
if prior then
for slot, path in pairs(prior.set) do
if (ent:GetSubMaterial(slot) or "") == path then ent:SetSubMaterial(slot) end
end
ent.mrpKepi = nil
end
if not key then return end

local worn = string.sub(key, -1) == "1"
local set = {}
for _, entry in ipairs(slots) do
local current = ent:GetSubMaterial(entry.slot) or ""
if current == "" or current == hidden or string.StartWith(current, visiblePrefix) then
local path = worn and visiblePrefix .. entry.name or hidden
if current ~= path then ent:SetSubMaterial(entry.slot, path) end
set[entry.slot] = path
end
end
ent.mrpKepi = {key = key, set = set}
end

if SERVER then


local grades = {
["Gendarme adjoint volontaire"] = 0,
["Brigadier"] = 2,
["Brigadier-chef"] = 3,
["Gendarme"] = 5,
["Maréchal des logis-chef"] = 6,
["Adjudant"] = 7,
["Adjudant-chef"] = 8,
["Major"] = 9,
["Aspirant"] = 10,
["Sous-lieutenant"] = 11,
["Lieutenant"] = 12,
["Capitaine"] = 13,
["Chef d’escadron"] = 14,
["Lieutenant-colonel"] = 15,
["Colonel"] = 16,
["Général de brigade"] = 17,
["Général de division"] = 18,
["Général de corps d’armée"] = 19,
["Général d’armée"] = 20,
}

function Ranks.PrevotalGrade(ply, rank, groupID)
if not models[string.lower(ply:GetModel() or "")] then return end
if not groupID then groupID = select(2, Ranks.GetPlayerGroup(ply)) end
if groupID ~= "fr_gendarmerie" then return end
return grades[rank.name]
end



timer.Create("ParadoxMRP:KepiSync", 0.2, 0, function()
for _, ply in player.Iterator() do Ranks.SyncKepi(ply) end
end)

local function soon(ply)
timer.Simple(0, function() Ranks.SyncKepi(ply) end)
end
hook.Add("PlayerSpawn", "ParadoxMRP:KepiSync", soon)
hook.Add("ParadoxMRP:RankPerksApplied", "ParadoxMRP:KepiSync", Ranks.SyncKepi)
hook.Add("OnPlayerChangedTeam", "ParadoxMRP:KepiSync", soon)
hook.Add("CreateEntityRagdoll", "ParadoxMRP:KepiSync", function(_, body)
Ranks.SyncKepi(body)
soon(body)
end)

return
end


Ranks._kepiMaterials = Ranks._kepiMaterials or {}
local weave = {
blue = "[.04 .12 .32]", strap = "[.95 .96 .98]", silver = "[.95 .96 .98]",
black = "[.025 .028 .035]", gold = "[.86 .70 .38]", red = "[.40 .025 .035]",
}
for name, color in pairs(weave) do
Ranks._kepiMaterials[name] = CreateMaterial("paradoxmrp_kepi_" .. name, "VertexLitGeneric", {
["$basetexture"] = "marnal/gendarmerie/gp/kepi_real/weave",
["$color2"] = color,
["$halflambert"] = "1",
["$translucent"] = "1",
["$phong"] = "1",
["$phongexponent"] = "24",
["$phongboost"] = ".18",
})
end
Ranks._kepiMaterials.grenade = CreateMaterial("paradoxmrp_kepi_grenade", "VertexLitGeneric", {
["$basetexture"] = "marnal/tenues_communes/pm_shared/t/c7647341456925e5238d708f",
["$bumpmap"] = "marnal/tenues_communes/pm_shared/t/1b8cb40377e924dad7e5c0f2",
["$alphatest"] = "1",
["$translucent"] = "1",
})


hook.Add("CreateClientsideRagdoll", "ParadoxMRP:KepiSync", function(_, ragdoll)
Ranks.SyncKepi(ragdoll)
end)


if not matproxy or MarnalGPUpdateKepiVisibility or Ranks._kepiProxy == matproxy then return end

matproxy.Add({
name = "MarnalGPRealKepi",
init = function() end,
bind = function(_, material, ent)
material:SetFloat("$alpha", Ranks.WearsKepi(ent) and 1 or 0)
end,
})
Ranks._kepiProxy = matproxy

