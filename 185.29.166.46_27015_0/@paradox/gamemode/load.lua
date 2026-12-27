-- oink.industries
-- lua source: @paradox/gamemode/load.lua
Paradox = Paradox or {}
Paradox._internalState = Paradox._internalState or {}
Paradox.Utils = Paradox.Utils or {}

if SERVER then
AddCSLuaFile()


AddCSLuaFile("librairies/optimisation/sh_hook.lua")
AddCSLuaFile("librairies/optimisation/sh_optimisation.lua")
AddCSLuaFile("librairies/optimisation/cl_optimisation.lua")
AddCSLuaFile("librairies/core/sh_table.lua")
AddCSLuaFile("librairies/core/sh_session.lua")
AddCSLuaFile("librairies/core/sh_uid.lua")
AddCSLuaFile("librairies/format/sh_default.lua")
AddCSLuaFile("librairies/format/sh_format.lua")
AddCSLuaFile("librairies/cooldown/cl_nets.lua")
AddCSLuaFile("librairies/utils/cl_utils.lua")
AddCSLuaFile("librairies/utils/render/cl_worldrings.lua")
AddCSLuaFile("librairies/utils/render/cl_rndx.lua")

AddCSLuaFile("librairies/utils/cl_notifs.lua")
AddCSLuaFile("librairies/binds/cl_init.lua")


AddCSLuaFile("librairies/types/sh_init.lua")
AddCSLuaFile("librairies/types/sh_accessors.lua")
AddCSLuaFile("librairies/vars_network/sh_init.lua")
AddCSLuaFile("librairies/vars_network/cl_init.lua")
AddCSLuaFile("librairies/vars_network/cl_persistance.lua")
AddCSLuaFile("librairies/player/sh_init.lua")
AddCSLuaFile("librairies/player/sh_vars.lua")
AddCSLuaFile("librairies/voice/sh_voice.lua")
AddCSLuaFile("librairies/level/sh_init.lua")
AddCSLuaFile("librairies/characters/sh_meta.lua")
AddCSLuaFile("librairies/characters/sh_vars.lua")
AddCSLuaFile("librairies/characters/sh_playermeta.lua")
AddCSLuaFile("librairies/name/sh_init.lua")
AddCSLuaFile("librairies/team_system/sh_meta.lua")
AddCSLuaFile("librairies/team_system/sh_init.lua")
AddCSLuaFile("librairies/player_class/sh_player_class.lua")
AddCSLuaFile("librairies/gameplay_behavior/sh_init.lua")
AddCSLuaFile("librairies/gameplay_behavior/cl_init.lua")
AddCSLuaFile("librairies/prop_behavior/sh_init.lua")
AddCSLuaFile("librairies/prop_behavior/sh_owner.lua")
AddCSLuaFile("librairies/properties/sh_init.lua")
AddCSLuaFile("librairies/properties/cl_menu.lua")
AddCSLuaFile("librairies/properties/cl_editor.lua")
AddCSLuaFile("librairies/interactions/cl_init.lua")
AddCSLuaFile("librairies/prop_manager/sh_init.lua")
AddCSLuaFile("librairies/inventory/sh_init.lua")
AddCSLuaFile("librairies/inventory/sh_slots.lua")
AddCSLuaFile("librairies/inventory/sh_player.lua")
AddCSLuaFile("librairies/inventory/sh_metadatas.lua")
AddCSLuaFile("librairies/inventory/sh_entities.lua")
AddCSLuaFile("librairies/inventory/cl_init.lua")
AddCSLuaFile("librairies/cardealer/sh_init.lua")
AddCSLuaFile("librairies/cardealer/sh_types.lua")
AddCSLuaFile("librairies/cardealer/sh_config.lua")
AddCSLuaFile("librairies/cardealer/cl_preview.lua")
AddCSLuaFile("librairies/cardealer/types/source/sh_init.lua")
AddCSLuaFile("librairies/cardealer/types/source/cl_init.lua")
AddCSLuaFile("librairies/cardealer/types/lvs/sh_init.lua")
AddCSLuaFile("librairies/cardealer/types/lvs/cl_init.lua")
AddCSLuaFile("librairies/cardealer/cl_network.lua")


AddCSLuaFile("librairies/utils/cl_ui_fallback.lua")

AddCSLuaFile("librairies/_permissionmanager/sh_init.lua")
AddCSLuaFile("librairies/_permissionmanager/cl_init.lua")


AddCSLuaFile("librairies/paragon/sh_init.lua")
AddCSLuaFile("librairies/paragon/cami/sh_cami.lua")
AddCSLuaFile("librairies/paragon/cami/sh_permissions.lua")
AddCSLuaFile("librairies/persistence/sh_permissions.lua")
AddCSLuaFile("librairies/paragon/client/cl_controls.lua")
AddCSLuaFile("librairies/paragon/client/pages/cl_players.lua")
AddCSLuaFile("librairies/paragon/client/pages/cl_commands.lua")
AddCSLuaFile("librairies/paragon/client/pages/cl_ranks.lua")
AddCSLuaFile("librairies/paragon/client/pages/cl_ban_detail.lua")
AddCSLuaFile("librairies/paragon/client/pages/cl_bans.lua")
AddCSLuaFile("librairies/paragon/client/cl_menu.lua")

AddCSLuaFile("librairies/logs/sh_init.lua")
AddCSLuaFile("librairies/paragon/sh_logs.lua")
AddCSLuaFile("librairies/logs/cl_init.lua")
AddCSLuaFile("librairies/logs/cl_replay.lua")
AddCSLuaFile("librairies/player/sh_logs.lua")
AddCSLuaFile("librairies/team_system/sh_logs.lua")
AddCSLuaFile("librairies/characters/sh_logs.lua")
AddCSLuaFile("librairies/level/sh_logs.lua")
AddCSLuaFile("librairies/cardealer/sh_logs.lua")
AddCSLuaFile("librairies/properties/sh_logs.lua")
AddCSLuaFile("librairies/inventory/sh_logs.lua")
AddCSLuaFile("librairies/prop_behavior/sh_logs.lua")
AddCSLuaFile("librairies/gameplay_behavior/sh_logs.lua")


AddCSLuaFile("librairies/npc/sh_init.lua")
AddCSLuaFile("librairies/npc/sh_entity.lua")
AddCSLuaFile("librairies/npc/cl_init.lua")
AddCSLuaFile("librairies/npc/cl_editor.lua")
end


include("librairies/optimisation/sh_hook.lua")
include("librairies/optimisation/sh_optimisation.lua")
include("librairies/core/sh_table.lua")
include("librairies/core/sh_session.lua")
include("librairies/core/sh_uid.lua")
include("librairies/format/sh_default.lua")
include("librairies/format/sh_format.lua")
if SERVER then include("librairies/utils/sv_notifs.lua") end
if SERVER then
include("librairies/cooldown/sv_nets.lua")
else
include("librairies/cooldown/cl_nets.lua")
end

include("librairies/types/sh_init.lua")
include("librairies/types/sh_accessors.lua")
include("librairies/vars_network/sh_init.lua")
include("librairies/player/sh_init.lua")
include("librairies/player/sh_vars.lua")
include("librairies/voice/sh_voice.lua")
include("librairies/level/sh_init.lua")
include("librairies/characters/sh_meta.lua")
include("librairies/characters/sh_vars.lua")
include("librairies/characters/sh_playermeta.lua")
include("librairies/name/sh_init.lua")
include("librairies/team_system/sh_meta.lua")
include("librairies/team_system/sh_init.lua")
include("librairies/player_class/sh_player_class.lua")
include("librairies/gameplay_behavior/sh_init.lua")
include("librairies/prop_behavior/sh_init.lua")
include("librairies/prop_behavior/sh_owner.lua")
include("librairies/prop_manager/sh_init.lua")
include("librairies/inventory/sh_init.lua")
include("librairies/inventory/sh_slots.lua")
include("librairies/inventory/sh_player.lua")
include("librairies/inventory/sh_metadatas.lua")
include("librairies/inventory/sh_entities.lua")
Paradox.Inventory.LoadItems()
include("librairies/cardealer/sh_init.lua")
include("librairies/cardealer/sh_types.lua")
include("librairies/cardealer/types/source/sh_init.lua")
include("librairies/cardealer/types/lvs/sh_init.lua")
include("librairies/cardealer/sh_config.lua")

if SERVER then
include("librairies/vars_network/sv_init.lua")
include("librairies/sql/sv_types.lua")
include("librairies/sql/sv_init.lua")
include("librairies/sql/sv_migrations.lua")
include("librairies/sql/sv_schema.lua")
include("librairies/sql/sv_variables.lua")
include("librairies/characters/sv_init.lua")
include("librairies/name/sv_init.lua")
include("librairies/player/sv_init.lua")
include("librairies/level/sv_init.lua")
include("librairies/team_system/sv_init.lua")
include("librairies/player_class/sv_rebound.lua")
include("librairies/gameplay_behavior/sv_init.lua")
include("librairies/optimisation/sv_optimisation.lua")
include("librairies/utils/sv_afk.lua")
include("librairies/voice/sv_voice.lua")
include("librairies/inventory/sv_sql.lua")
include("librairies/inventory/sv_init.lua")
include("librairies/inventory/sv_craft.lua")
include("librairies/inventory/sv_playeractions.lua")
include("librairies/inventory/sv_containers.lua")
include("librairies/cardealer/sv_init.lua")
include("librairies/cardealer/sv_sql.lua")
include("librairies/cardealer/types/source/sv_init.lua")
include("librairies/cardealer/types/lvs/sv_init.lua")
include("librairies/cardealer/sv_vehicles.lua")
include("librairies/cardealer/sv_network.lua")
else
include("librairies/vars_network/cl_init.lua")
include("librairies/vars_network/cl_persistance.lua")
include("librairies/binds/cl_init.lua")
include("librairies/utils/cl_utils.lua")
include("librairies/utils/cl_notifs.lua")
include("librairies/gameplay_behavior/cl_init.lua")
include("librairies/optimisation/cl_optimisation.lua")
include("librairies/utils/render/cl_worldrings.lua")
Paradox.RNDX = include("librairies/utils/render/cl_rndx.lua")
include("librairies/utils/cl_ui_fallback.lua")
include("librairies/inventory/cl_init.lua")
include("librairies/cardealer/cl_network.lua")
include("librairies/cardealer/cl_preview.lua")
include("librairies/cardealer/types/source/cl_init.lua")
include("librairies/cardealer/types/lvs/cl_init.lua")
end

include("librairies/_permissionmanager/sh_init.lua")
if SERVER then
include("librairies/_permissionmanager/sv_init.lua")
else
include("librairies/_permissionmanager/cl_init.lua")
end


include("librairies/paragon/sh_init.lua")
include("librairies/paragon/cami/sh_cami.lua")
include("librairies/paragon/cami/sh_permissions.lua")
include("librairies/persistence/sh_permissions.lua")

if SERVER then
include("librairies/paragon/server/sv_audit.lua")
include("librairies/paragon/server/sv_ranks.lua")
include("librairies/paragon/server/sv_memberships.lua")
include("librairies/paragon/server/sv_actions.lua")
include("librairies/persistence/sv_init.lua")
include("librairies/prop_manager/sv_persistence.lua")
Paragon.SetEntityPersistence(Paradox.Persistence)
include("librairies/paragon/server/sv_money.lua")
include("librairies/paragon/server/sv_geoip.lua")
include("librairies/paragon/server/sv_commands.lua")
include("librairies/paragon/server/sv_cli.lua")
include("librairies/paragon/server/sv_bans.lua")
else
Paragon.Controls = include("librairies/paragon/client/cl_controls.lua")
Paragon.Tools = {}
include("librairies/paragon/client/pages/cl_players.lua")
include("librairies/paragon/client/pages/cl_commands.lua")
include("librairies/paragon/client/pages/cl_ranks.lua")
include("librairies/paragon/client/pages/cl_ban_detail.lua")
include("librairies/paragon/client/pages/cl_bans.lua")
include("librairies/paragon/client/cl_menu.lua")
end

include("librairies/properties/sh_init.lua")
if SERVER then
include("librairies/properties/sv_init.lua")
else
include("librairies/interactions/cl_init.lua")
include("librairies/properties/cl_menu.lua")
include("librairies/properties/cl_editor.lua")
end

include("librairies/npc/sh_init.lua")
include("librairies/npc/sh_entity.lua")
if SERVER then
include("librairies/npc/sv_init.lua")
else
include("librairies/npc/cl_init.lua")
include("librairies/npc/cl_editor.lua")
end

include("librairies/logs/sh_init.lua")
include("librairies/paragon/sh_logs.lua")
include("librairies/player/sh_logs.lua")
include("librairies/team_system/sh_logs.lua")
include("librairies/characters/sh_logs.lua")
include("librairies/level/sh_logs.lua")
include("librairies/cardealer/sh_logs.lua")
include("librairies/properties/sh_logs.lua")
include("librairies/inventory/sh_logs.lua")
include("librairies/prop_behavior/sh_logs.lua")
include("librairies/gameplay_behavior/sh_logs.lua")

if SERVER then
include("librairies/logs/sv_init.lua")
include("librairies/logs/sv_network.lua")
include("librairies/player/sv_logs.lua")
include("librairies/team_system/sv_logs.lua")
include("librairies/characters/sv_logs.lua")
include("librairies/level/sv_logs.lua")
include("librairies/cardealer/sv_logs.lua")
include("librairies/properties/sv_logs.lua")
include("librairies/inventory/sv_logs.lua")
include("librairies/prop_behavior/sv_logs.lua")
include("librairies/gameplay_behavior/sv_logs.lua")
include("librairies/logs/sv_combat.lua")
else
include("librairies/logs/cl_replay.lua")
include("librairies/logs/cl_init.lua")
end

if SERVER and Paradox.Config and Paradox.Config.SQL and not Paradox.SQL.Database then
Paradox.SQL:Init()
end

