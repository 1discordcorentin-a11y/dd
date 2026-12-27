-- oink.industries
-- lua source: @systeme_scorpion/sh_core.lua
local SCORPION = MarnalScorpion
local CONFIG = SCORPION.Config
SCORPION.Meters = 0.0254
SCORPION.Kinds = {infantry = 1, armor = 2, laser = 3, droneInfantry = 4, droneVehicle = 5}

local function fromList(field, value)
if value == nil then return end
for id, faction in pairs(CONFIG.Factions) do
for _, candidate in ipairs(faction[field] or {}) do
if candidate == value then return id end
end
end
end

function SCORPION.CategoryFaction(category)
return fromList("DarkRPCategories", category)
end

function SCORPION.PlayerFaction(player)
if not IsValid(player) or not player:IsPlayer() then return end
local override = hook.Run("MarnalScorpion.PlayerFaction", player)
if override ~= nil then return CONFIG.Factions[override] and override or nil end
if DarkRP then
local job = RPExtraTeams and RPExtraTeams[player:Team()]
return job and SCORPION.CategoryFaction(job.category)
end
if CONFIG.SandboxLVSFallback and player.lvsGetAITeam then
return fromList("LVSTeams", player:lvsGetAITeam())
end
end

function SCORPION.VehicleFaction(vehicle)
if not IsValid(vehicle) then return end
local override = hook.Run("MarnalScorpion.VehicleFaction", vehicle)
if override ~= nil then return CONFIG.Factions[override] and override or nil end
local driver = vehicle.GetDriver and vehicle:GetDriver()
if IsValid(driver) then return SCORPION.PlayerFaction(driver) end
if DarkRP then
return fromList("VehicleCategories", vehicle.VehicleCategory)
end
if CONFIG.SandboxLVSFallback and vehicle.GetAITEAM then
return fromList("LVSTeams", vehicle:GetAITEAM())
end
end

function SCORPION.IsReceiver(vehicle)
return IsValid(vehicle) and (CONFIG.Receivers[vehicle:GetClass()] or CONFIG.TabletReceivers[vehicle:GetClass()])
and vehicle.GetHP and vehicle:GetHP() > 0
end

function SCORPION.CanReceive(player, vehicle)
if not IsValid(player) or not player:Alive() or not SCORPION.IsReceiver(vehicle) then return false end
if not CONFIG.TabletReceivers[vehicle:GetClass()] then return true end
return player:GetVehicle() == vehicle:GetGunnerSeat()
and vehicle:GetNW2Bool("MarnalConsolePower")
and vehicle:GetNW2Bool("MarnalConsoleRadar")
and not vehicle:GetNW2Bool("MarnalScorpionJammed")
end

function SCORPION.IsVehicle(vehicle)
return IsValid(vehicle) and vehicle.LVS and vehicle.GetHP and vehicle:GetHP() > 0
end

function SCORPION.IsArmor(vehicle)
if not SCORPION.IsVehicle(vehicle) then return false end
local class = vehicle:GetClass()
if CONFIG.NonArmoredClasses[class] then return false end
return CONFIG.Receivers[class] == true or CONFIG.ArmoredClasses[class] == true or vehicle.VehicleSubCategory == "Chars" or scripted_ents.IsBasedOn(class, "lvs_tank_wheeldrive")
end

local function resolveVehicle(entity, matches)
for _ = 1, 6 do
if not IsValid(entity) then return end
if matches(entity) then return entity end
entity = IsValid(entity.LVSBaseEnt) and entity.LVSBaseEnt or entity:GetParent()
end
end

function SCORPION.ResolveVehicle(entity)
return resolveVehicle(entity, SCORPION.IsVehicle)
end

function SCORPION.ResolveArmor(entity)
return resolveVehicle(entity, SCORPION.IsArmor)
end

