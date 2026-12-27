-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_camo.lua

local U = ParadoxMRP.Uniforms
local counts = {white_01 = 34, white_02 = 36, african = 10, asian = 16, greek = 22, persian = 20}
local profiles = {}
for face, total in pairs(counts) do
profiles["models/marnal/tenue_ru/ru_body_" .. face .. ".mdl"] = total
profiles["models/marnal/tenue_ru/ru_neige_" .. face .. ".mdl"] = total
end

function U.CanChooseCamo(path, skins)
return profiles[path] ~= nil and profiles[path] == skins
end

function U.ValidCamo(value)
return value == 0 or value == 1 or value == 2
end

local terrain = {"foret", "sable", "neige"}
function U.RussianTerrain(model, offset)
local snow = model:find("/ru_neige_", 1, true) or model:find("/neige_female_", 1, true)
return terrain[((snow and 2 or 0) + math.Clamp(offset, 0, 2)) % 3 + 1]
end


local gear = {
"044186a07143e06d", "1432544a5dcbee1d", "16b69cd0040b9fc6",
"1a6e60a9b3aea128", "301be29d176daa62", "61fe23648eb67b9e",
"74c8b849359886b5", "79de038f389be22f", "e141d8f5cbe7d41f",
}
local maps = {
foret = {
"5814b6694d76c4ced70c50bf", "15d9539addc48b005f60ec0d", "bda323b104b35556a1e2b02a",
"27ab84407d7070ee80bb8281", "a5b150ad1a58a391c683b684", "da41e8ab7f721229a082d9ab",
"0ab52157f731ef981676e90d", "83c6297496249b3a14f0ea88", "0fa83db3bf35eea39ec29824",
},
sable = {
"1cebd3cfc59d48dc40725aa2", "ca477f4064ecd0b74ad5901f", "795ddd7bf99c39915de8778f",
"b334a6ae3404a1715292e701", "fcc1c875c030a923b4100b49", "840ae7b273638662912b66fb",
"8a6e22197ddbf2a2e04f22cb", "efe1b4f144995d4fb40cabc1", "f7958c6cae2c755483bab3e8",
},
neige = {
"89aab797ff89438441032ccd", "5e2563bd6a33facd0c4ded07", "76933564a71eb4c6e455f19d",
"e08dc7b9c8da596177845a4c", "362c5d7d73bc5d9e3dc17295", "28b0d2d1339c1ce1f73ab9ae",
"5d0c22ca40f8332ac364cff1", "b7f26a51bdaa6a74ad2d0c36", "242dd31b927433961bd84606",
},
}
local shoulders = {}
for name, list in pairs(maps) do
for i, key in ipairs(list) do list[i] = "marnal/tenues_communes/pm_shared/m/" .. key end
for _, key in ipairs(gear) do list[#list + 1] = "marnal/tenues_communes/field_gear/g_" .. key .. "_" .. name end
shoulders[list[1]] = true
end
function U.IsShoulder(path)
return shoulders[path] == true
end

local mounted = {}
function U.CamoAvailable(model, value)
if not profiles[model] or not U.ValidCamo(value) then return false end
if value == 0 then return true end
local name = U.RussianTerrain(model, value)
if not mounted[name] then
for _, path in ipairs(maps[name]) do
if not file.Exists("materials/" .. path .. ".vmt", "GAME") then return false end
end
mounted[name] = true
end
return true
end

local function remove(ent)
local prior = ent.mrpCamo
if not prior then return end
U.SetRankMaterial(ent)
for slot, path in pairs(prior.slots) do
local current = ent:GetSubMaterial(slot) or ""
if current == path or (CLIENT and current == "") then ent:SetSubMaterial(slot) end
end
ent.mrpCamo = nil
end

function U.ClearCamo(ent)
if not ent.mrpCamo then return end
remove(ent)
if SERVER then ent:SetNW2Int("MarnalCamouflage", 0) end
end


function U.ApplyCamo(ent, value)
local model = ent:GetModel()
if not U.CanChooseCamo(model, ent:SkinCount()) or not U.CamoAvailable(model, value) then return false end
remove(ent)
if value ~= 0 then
U.SetRankMaterial(ent)
local slots = {}
for i, path in ipairs(maps[U.RussianTerrain(model, value)]) do
if (ent:GetSubMaterial(i - 1) or "") == "" then
ent:SetSubMaterial(i - 1, path)
slots[i - 1] = path
end
end
ent.mrpCamo = {model = model, offset = value, slots = slots}
elseif CLIENT then
ent.mrpCamo = {model = model, offset = 0, slots = {}}
end
if SERVER then ent:SetNW2Int("MarnalCamouflage", value) end
return true
end

