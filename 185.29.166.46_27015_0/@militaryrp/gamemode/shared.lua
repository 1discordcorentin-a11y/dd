-- oink.industries
-- lua source: @militaryrp/gamemode/shared.lua
DeriveGamemode("sandbox")

GM.Name = "MilitaryRP"
GM.Author = "Paradox MilitaryRP"

ParadoxMRP = ParadoxMRP or {}


if not ParadoxMRP.MapKey then
ErrorNoHalt("[MilitaryRP] lua/autorun/00_mrp_carte.lua absent : nom reel de la carte utilise.\n")
ParadoxMRP.MapKey = function(name) return name or game.GetMap() end
end


local existingHooks = hook.GetTable()
include("paradox/gamemode/load.lua")
local currentHooks = hook.GetTable()

for event, callbacks in pairs(existingHooks) do
local installed = currentHooks[event]

for identifier, callback in pairs(callbacks) do
if not installed or not installed[identifier] then
hook.Add(event, identifier, callback)
end
end
end

include("config/sh_settings.lua")
include("config/sh_theme.lua")
include("config/sh_factions.lua")
include("modules/balance/sh_balance.lua")
include("modules/access/sh_access.lua")
include("modules/jobs/sh_org_roles.lua")
include("modules/spectate/sh_spectate.lua")
include("modules/cloak/sh_cloak.lua")
include("modules/characters/sh_vars.lua")
include("modules/ranks/sh_perks.lua")
include("modules/ranks/sh_ranks.lua")
include("modules/ranks/sh_kepi.lua")
include("modules/progression/sh_progression.lua")
include("modules/identity/sh_identity.lua")
include("modules/capture_points/sh_capture_points.lua")
include("modules/spawns/sh_spawns.lua")
include("modules/outposts/sh_outposts.lua")
include("modules/logistics/sh_logistics.lua")
include("modules/logistics/sh_atm.lua")
include("modules/weapons/sh_tfa_fr.lua")
include("modules/weapons/sh_sniper_headshot.lua")
include("modules/parachute/sh_parachute.lua")
include("modules/parachute/sh_skins.lua")
include("modules/armory/sh_armory.lua")
include("modules/chat/sh_chat.lua")
include("modules/voice_modes/sh_voice.lua")
include("modules/radio/sh_radio.lua")
include("modules/detention/sh_detention.lua")
include("modules/detention/sh_jailer.lua")
include("modules/detention/sh_bailer.lua")
include("modules/warnings/sh_warnings.lua")
include("modules/logs/sh_logs.lua")
include("modules/karma/sh_karma.lua")
include("modules/tickets/sh_tickets.lua")
include("modules/boutique_points/sh_pb.lua")
include("modules/uniforms/sh_uniforms.lua")
include("modules/uniforms/sh_camo.lua")
include("modules/uniforms/sh_gear.lua")
include("modules/uniforms/sh_insignia.lua")
include("modules/uniforms/sh_accessories.lua")
include("modules/uniforms/sh_profiles.lua")
include("modules/uniforms/sh_accessory_state.lua")
include("modules/uniforms/sh_native_camo.lua")
include("modules/heliborne/sh_heliborne.lua")
include("modules/medical/sh_medical.lua")
include("modules/staff_mode/sh_staff_mode.lua")
include("modules/movement/sh_movement.lua")
include("modules/gestures/sh_gestures.lua")
include("modules/medical/sh_items.lua")
include("modules/vehicles/sh_vehicles.lua")
include("modules/vehicles/sh_resale_entity.lua")
include("modules/cardealer/sh_cardealer.lua")
include("modules/computer/sh_computer.lua")
include("modules/computer/sh_computer_org.lua")
include("modules/aphone/sh_aphone_bridge.lua")
include("modules/properties/sh_breach.lua")
include("modules/compat/sh_darkrp.lua")

return true

