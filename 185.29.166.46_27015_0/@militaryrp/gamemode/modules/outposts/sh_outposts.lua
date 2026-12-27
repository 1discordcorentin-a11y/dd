-- oink.industries
-- lua source: @militaryrp/gamemode/modules/outposts/sh_outposts.lua
ParadoxMRP.Outposts = ParadoxMRP.Outposts or {}
local AP = ParadoxMRP.Outposts

AP.Map = "rp_highland_marnalrp"
AP.Radius = 150
AP.Capacity = 150
AP.FlagTravel = 214.49212
AP.DefaultCaptureRadius = 340
AP.DefaultCaptureTime = 25
AP.Order = {"ville", "bastion", "bunker", "marais"}

AP.FlagMaterials = {
neutral = "marnal/avant_postes/ap/neutral",
france = "marnal/avant_postes/ctf/flags/fr",
russie = "marnal/avant_postes/ctf/flags/ru",
russieStatic = "marnal/avant_postes/ctf/flags/ru_static",
}

AP.OwnerCode = {
neutral = 0,
france = 1,
russie = 2,
}

AP.OwnerByCode = {
[0] = "neutral",
[1] = "france",
[2] = "russie",
}



AP.Definitions = {
ville = {
name = "AP Ville", storage = "champ", origin = Vector(-11520, 10432, 144.12),
principal = Vector(-448, 319, -0.12), yaw = 0,
x = 732, y = 668, corners = {"ossature", "depot", "livraison", "depot"},
},
bastion = {
name = "AP Bastion", storage = "bastion", origin = Vector(-3216, -1040, 392.12),
principal = Vector(-308, 453, 0), yaw = 90,
x = 619, y = 819, corners = {"livraison", "ossature", "depot", "depot"},
},
bunker = {
name = "AP Bunker", storage = "bunker", origin = Vector(5856, 4672, 584.12),
principal = Vector(636, 213, 0), yaw = 270,
x = 994, y = 554, corners = {"ossature", "depot", "livraison", "ossature"},
},
marais = {
name = "AP Marais", storage = "marais", origin = Vector(11248, -12080, 16.12),
principal = Vector(-388, 341, 0), yaw = 0,
x = 752, y = 752, corners = {"depot", "livraison", "ossature", "depot"},
},
}

AP.ZoneLookup = {}

for _, id in ipairs(AP.Order) do
AP.ZoneLookup["ap_" .. id] = id
end

function AP.ZoneID(id)
if not isstring(id) or not AP.Definitions[id] then return nil end

return "ap_" .. id
end

function AP.OutpostIDFromZone(zoneID)
if not isstring(zoneID) then return nil end

return AP.ZoneLookup[zoneID]
end

function AP.IsEnabled()
return (ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)() == AP.Map and not MarnalAP
end

function AP.CanMountDecor()
return AP.IsEnabled() and not file.Exists("autorun/marnal_ap.lua", "LUA")
end

function AP.GetFlagOrigin(id)
local site = AP.Definitions[id]
if not site then return nil end

local ctf = ParadoxMRP.CapturePoints
local zoneID = AP.ZoneID(id)
local zone = zoneID and ctf and ctf.Zones and ctf.Zones[zoneID] or nil

if zone and isvector(zone.pos) then
return zone.pos
end

return site.origin
end

function AP.GetDefaultZoneSpec(id)
local site = AP.Definitions[id]
if not site then return nil end

return {
zone_id = "ap_" .. id,
name = site.name,
pos_x = site.origin.x,
pos_y = site.origin.y,
pos_z = site.origin.z,
radius = AP.DefaultCaptureRadius,
capture_time = AP.DefaultCaptureTime,
default_faction = "",
shape = "sphere",
min_x = 0,
min_y = 0,
min_z = 0,
max_x = 0,
max_y = 0,
max_z = 0,
use_to_start = 0,
}
end

function AP.ResolveFlagMaterial(factionID, isStatic)
if factionID == "france" then
return AP.FlagMaterials.france
end

if factionID == "russie" then
return isStatic and AP.FlagMaterials.russieStatic or AP.FlagMaterials.russie
end

local fac = isstring(factionID) and ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID) or nil

if fac and fac.coalition == "west" then
return AP.FlagMaterials.france
end

if fac and fac.coalition == "east" then
return isStatic and AP.FlagMaterials.russieStatic or AP.FlagMaterials.russie
end

return AP.FlagMaterials.neutral
end

