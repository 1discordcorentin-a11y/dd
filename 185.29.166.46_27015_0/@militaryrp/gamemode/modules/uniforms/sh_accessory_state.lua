-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_accessory_state.lua
local A = ParadoxMRP.Uniforms.Accessories
A.NetworkKey = "ParadoxMRP:Accessories"



A.Bits = 31
local index = {[""] = 0}
for i, id in ipairs(A.Order) do
assert(i < 16 and not index[id], "Catalogue d’accessoires hors format")
index[id] = i
end

function A.Encode(data)
local value = 0
for _, slot in ipairs(A.Slots) do
local id = data[slot]
if not index[id] or (id ~= "" and A.Items[id].slot ~= slot) then return end
value = value * 16 + index[id]
if slot ~= "head" then
local skin = data[slot .. "Skin"]
local count = A.Items[id] and A.Items[id].skins or 1
if not isnumber(skin) or skin % 1 ~= 0 or skin < 0 or skin >= count or skin >= 32 then return end
value = value * 32 + skin
end
end
return value
end

function A.Decode(value)
if not isnumber(value) or value < 0 or value >= 2 ^ A.Bits or value % 1 ~= 0 then return end
local data = A.Empty()
for i = #A.Slots, 1, -1 do
local slot = A.Slots[i]
if slot ~= "head" then
data[slot .. "Skin"] = value % 32
value = math.floor(value / 32)
end
local code = value % 16
if code ~= 0 then data[slot] = A.Order[code] end
value = math.floor(value / 16)
end
if A.Encode(data) then return data end
end



local radix = 2 ^ A.Bits
function A.PackVisible(accessories, equipment)
return A.Encode(accessories) + (equipment and ParadoxMRP.Uniforms.Gear.Encode(equipment) or 0) * radix
end

function A.UnpackVisible(value)
if not isnumber(value) or value < 0 or value >= radix * 256 or value % 1 ~= 0 then return end
local data = A.Decode(value % radix)
if data and value >= radix then
data.equipment = ParadoxMRP.Uniforms.Gear.Decode(math.floor(value / radix))
if not data.equipment then return end
end
return data
end

function A.ReadEntity(ent)
local raw = ent:GetNWString(A.NetworkKey, "")
if ent.mrpAccessoryRaw ~= raw then
ent.mrpAccessoryRaw = raw
ent.mrpAccessoryData = A.UnpackVisible(tonumber(raw)) or A.Empty()
end
return ent.mrpAccessoryData
end

