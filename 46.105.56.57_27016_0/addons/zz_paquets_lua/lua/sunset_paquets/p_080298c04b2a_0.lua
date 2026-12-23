-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_080298c04b2a.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_gprotect_1.12.98/lua/","g_protect/languages/sh_english.lua",[=[
if SERVER then
	slib.setLang("gprotect", "en", "colliding-too-much", "%s's entities are colliding too much, the trigger has a class of '%s' with %s collisions!")
	slib.setLang("gprotect", "en", "props-colliding-too-much", "%s's props are colliding too much with a total of %s collisions!")
	slib.setLang("gprotect", "en", "too-many-obstructs", "%s's entity is obstructing too many bad entities!")
	slib.setLang("gprotect", "en", "blacklisted-multiple", "You have successfully added %s models to the blocked models!")
	slib.setLang("gprotect", "en", "unblacklisted-multiple", "You have successfully removed %s models from the blocked models!")
	slib.setLang("gprotect", "en", "blacklisted-multiple-ent", "You have successfully added %s ents to the blacklisted entities!")
	slib.setLang("gprotect", "en", "unblacklisted-multiple-ent", "You have successfully removed %s ents from the blacklisted entities!")
	slib.setLang("gprotect", "en", "added-blacklist", "You have successfully added %s to the blocked models!")
	slib.setLang("gprotect", "en", "removed-blacklist", "You have successfully removed %s from the blocked models!")
	slib.setLang("gprotect", "en", "added-blacklist-ent", "You have successfully added %s to the entity blacklist!")
	slib.setLang("gprotect", "en", "removed-blacklist-ent", "You have successfully removed %s from the entity blacklist!")
	slib.setLang("gprotect", "en", "attempted-unfreeze-all", "%s has tried to unfreeze all after spawning a dupe!")
	slib.setLang("gprotect", "en", "attempted-upscaled-ent", "%s has tried to spawn an upscaled entity with adv dupe 2!")
	slib.setLang("gprotect", "en", "attempted-rope-spawning", "%s has tried to spawn ropes using adv dupe 2!")
	slib.setLang("gprotect", "en", "attempted-no-gravity", "%s has tried to spawn props with no gravity using adv dupe 2!")
	slib.setLang("gprotect", "en", "attempted-trail", "%s has tried to spawn props with trails using adv dupe 2!")
	slib.setLang("gprotect", "en", "attempted-advdupe-out-of-bounds", "%s has tried to spawn entities out of bounds using adv dupe 2!")
	slib.setLang("gprotect", "en", "attempted-advdupe-weird-angles", "%s has tried to spawn entities with weird angles using adv dupe 2!")
	slib.setLang("gprotect", "en", "attempted-instacrash-server", "%s may have attempted to insta-crash the server!")

	slib.setLang("gprotect", "en", "model-restricted", "This model has been restricted!")
	slib.setLang("gprotect", "en", "classname-restricted", "This entity class has been restricted!")
	slib.setLang("gprotect", "en", "attempted-blacklistedmaterial", "%s has attempted to use a blacklisted material with fading door!")
	slib.setLang("gprotect", "en", "spam-spawning", "%s is trying to spam spawning of entites/props.")

	slib.setLang("gprotect", "en", "too-complex-model", "This model has been restricted, it's too complex!")
	slib.setLang("gprotect", "en", "too-big-prop", "Your prop is too big so we removed it!")
	slib.setLang("gprotect", "en", "successfull-fpp-blockedmodels", "You have successfully transferred the blockedmodels from FPP to gProtect!")
	slib.setLang("gprotect", "en", "successfull-fpp-grouptools", "You have successfully transferred the grouptools from FPP to gProtect!")
	slib.setLang("gprotect", "en", "unsuccessfull-transfer", "There seems to be an issue while transferring the data over! (MySQL isnt supported)")

	slib.setLang("gprotect", "en", "blocked-secondaryusergroup", "Blocked due to secondary usergroup!")
	slib.setLang("gprotect", "en", "blocked-usergroup", "Blocked due to usergroup!")
	slib.setLang("gprotect", "en", "blocked-teamname", "Blocked due to team name!")
	slib.setLang("gprotect", "en", "blocked-sid", "Blocked due to SteamID!")

	slib.setLang("gprotect", "en", "you-ghosted-props", "You have ghosted %s's props!")
	slib.setLang("gprotect", "en", "you-frozen-props", "You have frozen %s's props!")
	slib.setLang("gprotect", "en", "you-removed-props", "You have removed %s's props!")
	slib.setLang("gprotect", "en", "you-removed-ents", "You have removed %s's entities!")

	slib.setLang("gprotect", "en", "props-ghosted", "Your props has been ghosted!")
	slib.setLang("gprotect", "en", "props-frozen", "Your props has been frozen!")
	slib.setLang("gprotect", "en", "props-removed", "Your props has been removed!")
	slib.setLang("gprotect", "en", "ents-removed", "Your entities has been removed!")

	slib.setLang("gprotect", "en", "everyones-props-ghosted", "Someone has ghosted everyones props!")
	slib.setLang("gprotect", "en", "everyones-props-frozen", "Someone has frozen everyones props!")
	slib.setLang("gprotect", "en", "disconnected-ents-removed", "You have removed every disconnected players entities!")

	slib.setLang("gprotect", "en", "spawn-to-close", "Your prop cannot be spawned inside someone!")
	slib.setLang("gprotect", "en", "entity-ghosted", "Your entity has been ghosted!")

	slib.setLang("gprotect", "en", "ratelimited_toolgun", "This tool has a ratelimit, please wait!")
	slib.setLang("gprotect", "en", "too_many_obstructs_purchase", "We have removed the entity and refunded you, there are too many obstructs!")

	slib.setLang("gprotect", "en", "mysql_successfull", "We have successfully connected to the database!")
    slib.setLang("gprotect", "en", "mysql_failed", "We have failed connecting to the database!")
elseif CLIENT then
	slib.setLang("gprotect", "en", "title", "gProtect - Settings")
	slib.setLang("gprotect", "en", "buddies-title", "gProtect - Buddies")

	slib.setLang("gprotect", "en", "world", "World")
	slib.setLang("gprotect", "en", "disconnected", "Disconnected")
	slib.setLang("gprotect", "en", "toolgun-name", "Blacklist Props")
	slib.setLang("gprotect", "en", "toolgun-desc", "Manage blocked models")
	slib.setLang("gprotect", "en", "toolgun-leftclick", "Add to blacklisted models")
	slib.setLang("gprotect", "en", "toolgun-rightclick", "Remove from blacklisted models")
	slib.setLang("gprotect", "en", "toolgun-help", "Shoot on a prop with the tool")
	slib.setLang("gprotect", "en", "remove-on-blacklist", "Remove prop on blacklist")
	slib.setLang("gprotect", "en", "player-list", "Player List")

	slib.setLang("gprotect", "en", "submit", "Submit")
	slib.setLang("gprotect", "en", "input_number", "Input number")

	slib.setLang("gprotect", "en", "toolgun", "Toolgun")
	slib.setLang("gprotect", "en", "physgun", "Physgun")
	slib.setLang("gprotect", "en", "gravity-gun", "Gravity Gun")
	slib.setLang("gprotect", "en", "canproperty", "Can Property")
	slib.setLang("gprotect", "en", "canuse", "Can Use")

	slib.setLang("gprotect", "en", "add-blocked-models", "Add to blocked models")
	slib.setLang("gprotect", "en", "remove-blocked-models", "Remove from blocked models")

	slib.setLang("gprotect", "en", "add-blacklisted-ents", "Add to blacklisted entities")
	slib.setLang("gprotect", "en", "remove-blacklisted-ents", "Remove from blacklisted entities")
	slib.setLang("gprotect", "en", "copy-clipboard", "Copy to clipboard")

	slib.setLang("gprotect", "en", "general", "General")
	slib.setLang("gprotect", "en", "ghosting", "Ghosting")
	slib.setLang("gprotect", "en", "damage", "Damage")
	slib.setLang("gprotect", "en", "anticollide", "Anti Collide")
	slib.setLang("gprotect", "en", "spamprotection", "Spam Protection")
	slib.setLang("gprotect", "en", "spawnrestriction", "Spawn Restriction")
	slib.setLang("gprotect", "en", "toolgunsettings", "Toolgun Settings")
	slib.setLang("gprotect", "en", "physgunsettings", "Physgun Settings")
	slib.setLang("gprotect", "en", "gravitygunsettings", "Gravgun Settings")
	slib.setLang("gprotect", "en", "canpropertysettings", "Can Property Settings")
	slib.setLang("gprotect", "en", "canusesettings", "Can Use Settings")
	slib.setLang("gprotect", "en", "advdupe2", "Adv Dupe 2")
	slib.setLang("gprotect", "en", "miscs", "Miscs")

	slib.setLang("gprotect", "en", "ghost-props", "Ghost Props")
	slib.setLang("gprotect", "en", "remove-props", "Remove Props")
	slib.setLang("gprotect", "en", "freeze-props", "Freeze Props")
	slib.setLang("gprotect", "en", "remove-entities", "Remove Entities")
	slib.setLang("gprotect", "en", "highlight-ents", "Highlight Entities")
	slib.setLang("gprotect", "en", "unhighlight-ents", "Unhighlight Entities")

	slib.setLang("gprotect", "en", "ghost-everyones-props", "Ghost everyones props")
	slib.setLang("gprotect", "en", "freeze-everyones-props", "Freeze everyones props")
	slib.setLang("gprotect", "en", "remove-disconnected-entities", "Remove disconnected players entities")

	slib.setLang("gprotect", "en", "general_remDiscPlyEnt", "Remove disconnect players entities")
	slib.setLang("gprotect", "en", "general_remDiscPlyEnt_tooltip", "This removes disconnected players entities on timer (If -1 it will be disabled)")
	slib.setLang("gprotect", "en", "general_remDiscPlyEntSpecific", "Remove disconnected players entities specific")
	slib.setLang("gprotect", "en", "general_remDiscPlyEntSpecific_tooltip", "Specific time for removal of entities, if nothing specified it will use the default one specified above. Making it -1 for classname will ignore it fully")

	slib.setLang("gprotect", "en", "general_remOutOfBounds", "Remove out of bounds timer")
	slib.setLang("gprotect", "en", "general_remOutOfBounds_tooltip", "This will remove entities that are outside of the map (If -1 it will be disabled)")
	slib.setLang("gprotect", "en", "general_remOutOfBoundsWhitelist", "Remove out of bounds whitelist")
	slib.setLang("gprotect", "en", "general_remOutOfBoundsWhitelist_tooltip", "Entities in this list will be removed if out of bounds.")

	slib.setLang("gprotect", "en", "general_blacklist", "Blacklist")
	slib.setLang("gprotect", "en", "general_blacklist_tooltip", "This is where add classnames that should be protected by generally all the modules.")
	slib.setLang("gprotect", "en", "general_protectedFrozenEnts", "Protected frozen entities")
	slib.setLang("gprotect", "en", "general_protectedFrozenEnts_tooltip", "This is the list of entities to protect whilst frozen")
	slib.setLang("gprotect", "en", "general_protectedFrozenGroup", "Protected frozen group")
	slib.setLang("gprotect", "en", "general_protectedFrozenGroup_tooltip", "This is the collision group to put frozen entities in!")

	slib.setLang("gprotect", "en", "ghosting_enabled", "Enabled")
	slib.setLang("gprotect", "en", "ghosting_enabled_tooltip", "Enable the ghosting module?")
	slib.setLang("gprotect", "en", "ghosting_ghostColor", "Ghosting color")
	slib.setLang("gprotect", "en", "ghosting_ghostColor_tooltip", "Select a color for ghosted entities")
	slib.setLang("gprotect", "en", "ghosting_antiObscuring", "Anti-obscuring")
	slib.setLang("gprotect", "en", "ghosting_antiObscuring_tooltip", "This will prevent the props from being unghosted while they obscure an object, Simply add entities that shouldnt be obscured!")
	slib.setLang("gprotect", "en", "ghosting_obscureOffset", "Anti-obscuring offset")
	slib.setLang("gprotect", "en", "ghosting_obscureOffset_tooltip", "This offset is used to add a gap outside of the bounding box that will trigger obscuring.")
	slib.setLang("gprotect", "en", "ghosting_onPhysgun", "Ghost on physgun?")
	slib.setLang("gprotect", "en", "ghosting_onPhysgun_tooltip", "This will ghost entities while being physgunned.")
	slib.setLang("gprotect", "en", "ghosting_useBlacklist", "Use blacklist")
	slib.setLang("gprotect", "en", "ghosting_useBlacklist_tooltip", "This option will ghost the blacklisted items from the blacklist if the module is enabled.")
	slib.setLang("gprotect", "en", "ghosting_entities", "Entities")
	slib.setLang("gprotect", "en", "ghosting_entities_tooltip", "Classnames in this list will be ghosted, this wont modify the blacklist usable by other modules.")
	slib.setLang("gprotect", "en", "ghosting_forceUnfrozen", "Force ghost unfrozen ents")
	slib.setLang("gprotect", "en", "ghosting_forceUnfrozen_tooltip", "This will force ghost entities that arent frozen.")
	slib.setLang("gprotect", "en", "ghosting_forceUnfrozenEntities", "Force ghost unfrozen ents whitelist")
	slib.setLang("gprotect", "en", "ghosting_forceUnfrozenEntities_tooltip", "The entities in this list will be ghosted if not frozen.")
	slib.setLang("gprotect", "en", "ghosting_enableMotion", "Enable motion while ghosted")
	slib.setLang("gprotect", "en", "ghosting_fenableMotion_tooltip", "If enabled ghosting will not disable motion for entities.")

	slib.setLang("gprotect", "en", "damage_enabled", "Enabled")
	slib.setLang("gprotect", "en", "damage_enabled_tooltip", "Enable the damage module?")
	slib.setLang("gprotect", "en", "damage_useBlacklist", "Use blacklist")
	slib.setLang("gprotect", "en", "damage_useBlacklist_tooltip", "This option will consider the general blacklist as a blacklisted ent in this module!")
	slib.setLang("gprotect", "en", "damage_entities", "Blacklisted Entities")
	slib.setLang("gprotect", "en", "damage_entities_tooltip", "Classnames in this list wont deal damage if the disable damage is ticked, this wont modify the blacklist usable by other modules.")
	slib.setLang("gprotect", "en", "damage_blacklistedEntPlayerDamage", "Disable blacklisted ents damage")
	slib.setLang("gprotect", "en", "damage_blacklistedEntPlayerDamage_tooltip", "If this is ticked then players wont receive damage from blacklisted entities.")
	slib.setLang("gprotect", "en", "damage_vehiclePlayerDamage", "Disable vehicle damage")
	slib.setLang("gprotect", "en", "damage_vehiclePlayerDamage_tooltip", "If this is ticked then players wont receive damage by vehicles.")
	slib.setLang("gprotect", "en", "damage_worldPlayerDamage", "Disable world damage")
	slib.setLang("gprotect", "en", "damage_worldPlayerDamage_tooltip", "If this is ticked then players wont receive damage from 'world', this can break certain addons unless they set damage to come from an entity.")
	slib.setLang("gprotect", "en", "damage_immortalEntities", "Immortal Entities")
	slib.setLang("gprotect", "en", "damage_immortalEntities_tooltip", "Classnames in this list wont take damage, except if the player is in the bypass group!")
	slib.setLang("gprotect", "en", "damage_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "damage_bypassGroups_tooltip", "Add usergroups in this list to bypass do damage restrictions, '*' means everyone!")
	slib.setLang("gprotect", "en", "damage_canDamageWorldEntities", "Can damage world entities")
	slib.setLang("gprotect", "en", "damage_canDamageWorldEntities_tooltip", "The groups that are in this list can damage world entities, '*' means everyone!")

	slib.setLang("gprotect", "en", "anticollide_enabled", "Enabled")
	slib.setLang("gprotect", "en", "anticollide_enabled_tooltip", "Enable the anticollide module?")
	slib.setLang("gprotect", "en", "anticollide_notifyStaff", "Notify staff")
	slib.setLang("gprotect", "en", "anticollide_notifyStaff_tooltip", "Should detections notify staff? NB:This can be used to piss staff.")
	slib.setLang("gprotect", "en", "anticollide_protectDarkRPEntities", "Protect DarkRP Entities")
	slib.setLang("gprotect", "en", "anticollide_protectDarkRPEntities_tooltip", "Should we protect DarkRP Entities? (0 = Disabled, 1 = Ghost, 2 = Freeze, 3 = Remove, 4 = Remove & Refund)")
	slib.setLang("gprotect", "en", "anticollide_DRPentitiesThreshold", "DRP entities threshold")
	slib.setLang("gprotect", "en", "anticollide_DRPentitiesThreshold_tooltip", "How many collisions can a prop have before being triggered within 1 second?")
	slib.setLang("gprotect", "en", "anticollide_DRPentitiesException", "DRP entities exception")
	slib.setLang("gprotect", "en", "anticollide_DRPentitiesException_tooltip", "Which collisions do we ignore? (0 = None, 1 = Not Same Owner, 2 = No Owner)")
	slib.setLang("gprotect", "en", "anticollide_protectSpawnedEntities", "Protect Spawned Entities")
	slib.setLang("gprotect", "en", "anticollide_protectSpawnedEntities_tooltip", "Should we protect Spawned Entities? (0 = Disabled, 1 = Ghost, 2 = Freeze, 3 = Remove)")
	slib.setLang("gprotect", "en", "anticollide_entitiesThreshold", "Spawned entities threshold")
	slib.setLang("gprotect", "en", "anticollide_entitiesThreshold_tooltip", "How many collisions can a prop have before being triggered within 1 second?")
	slib.setLang("gprotect", "en", "anticollide_entitiesException", "Spawned entities exception")
	slib.setLang("gprotect", "en", "anticollide_entitiesException_tooltip", "Which collisions do we ignore? (0 = None, 1 = Not Same Owner, 2 = No Owner)")
	slib.setLang("gprotect", "en", "anticollide_protectSpawnedProps", "Protect Spawned Props")
	slib.setLang("gprotect", "en", "anticollide_protectSpawnedProps_tooltip", "Should we protect Spawned Props? (0 = Disabled, 1 = Ghost, 2 = Freeze, 3 = Remove, 4 = Ghost & Unghost)")
	slib.setLang("gprotect", "en", "anticollide_propsThreshold", "Spawned props threshold")
	slib.setLang("gprotect", "en", "anticollide_propsThreshold_tooltip", "How many collisions can a prop have before being triggered within 1 second?")
	slib.setLang("gprotect", "en", "anticollide_propsException", "Spawned props exception")
	slib.setLang("gprotect", "en", "anticollide_propsException_tooltip", "Which collisions do we ignore? (0 = None, 1 = Not Same Owner, 2 = No Owner)")
	slib.setLang("gprotect", "en", "anticollide_playerPropAction", "Player specific props action")
	slib.setLang("gprotect", "en", "anticollide_playerPropAction_tooltip", "What action do we do once threshold is reached? (0 = Disabled, 1 = Ghost, 2 = Freeze, 3 = Remove, 4 = Ghost & Unghost)")
	slib.setLang("gprotect", "en", "anticollide_playerPropThreshold", "Player specific props threshold")
	slib.setLang("gprotect", "en", "anticollide_playerPropThreshold_tooltip", "This is the max collisions a player's props can have per second this will target all of their props! This only registers their own props as a collision.")
	slib.setLang("gprotect", "en", "anticollide_useBlacklist", "Use blacklist")
	slib.setLang("gprotect", "en", "anticollide_useBlacklist_tooltip", "The blacklisted entities will be ghosted if the collide to much if this is enabled.")
	slib.setLang("gprotect", "en", "anticollide_ghostEntities", "Entities")
	slib.setLang("gprotect", "en", "anticollide_ghostEntities_tooltip", "Classnames in this list will be ghosted if they collide to much.")
	slib.setLang("gprotect", "en", "anticollide_specificEntities", "Specific entities")
	slib.setLang("gprotect", "en", "anticollide_specificEntities_tooltip", "Add classnames in here to make specific rules for them, meaning that the number here will be their threshold anything below 0 will count them as bypass.")
	slib.setLang("gprotect", "en", "anticollide_squaredPhysicsMaxSize", "Squared physics max size")
	slib.setLang("gprotect", "en", "anticollide_squaredPhysicsMaxSize_tooltip", "This is a global protection which will automatically make complex and smaller collsionboxes into squares, this is effective at prventing mid sized spheres from causing lag.")
	slib.setLang("gprotect", "en", "anticollide_squaredPhysicsEnts", "Squared physics ents")
	slib.setLang("gprotect", "en", "anticollide_squaredPhysicsEnts_tooltip", "This is a global anti collide feature, which makes entities sleep after they hit the defined threshold (Threshold is cleared every 1 secound)")

	slib.setLang("gprotect", "en", "spamprotection_enabled", "Enabled")
	slib.setLang("gprotect", "en", "spamprotection_enabled_tooltip", "Enable the spamprotection module?")
	slib.setLang("gprotect", "en", "spamprotection_threshold", "Threshold")
	slib.setLang("gprotect", "en", "spamprotection_threshold_tooltip", "If you spawn these many props at once then it will kick in unless the delay defined below has cleared.")
	slib.setLang("gprotect", "en", "spamprotection_delay", "Delay")
	slib.setLang("gprotect", "en", "spamprotection_delay_tooltip", "This timer will clear the threshold above.")
	slib.setLang("gprotect", "en", "spamprotection_action", "Punishment")
	slib.setLang("gprotect", "en", "spamprotection_action_tooltip", "This will decide how to deal with spammers! (1 = disallow spawning, 2 = ghost entity/prop)")
	slib.setLang("gprotect", "en", "spamprotection_notifyStaff", "Notify staff")
	slib.setLang("gprotect", "en", "spamprotection_notifyStaff_tooltip", "Should detections notify staff? NB:This can be used to piss staff.")
	slib.setLang("gprotect", "en", "spamprotection_protectProps", "Protect Props")
	slib.setLang("gprotect", "en", "spamprotection_protectProps_tooltip", "This will protect props from being spam spawned.")
	slib.setLang("gprotect", "en", "spamprotection_protectEntities", "Protect Entities")
	slib.setLang("gprotect", "en", "spamprotection_protectEntities_tooltip", "This will protect entities from being spam spawned.")

	slib.setLang("gprotect", "en", "spawnrestriction_enabled", "Enabled")
	slib.setLang("gprotect", "en", "spawnrestriction_enabled_tooltip", "Enable the spawnrestriction module?")
	slib.setLang("gprotect", "en", "spawnrestriction_propSpawnPermission", "Prop spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_propSpawnPermission_tooltip", "This will limit spawning props totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_SENTSpawnPermission", "SENT spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_SENTSpawnPermission_tooltip", "This will limit spawning SENTS totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_SWEPSpawnPermission", "SWEP spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_SWEPSpawnPermission_tooltip", "This will limit spawning SWEP totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_vehicleSpawnPermission", "Vehicle spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_vehicleSpawnPermission_tooltip", "This will limit spawning vehicle totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_NPCSpawnPermission", "NPC spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_NPCSpawnPermission_tooltip", "This will limit spawning NPC totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_ragdollSpawnPermission", "Ragdoll spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_ragdollSpawnPermission_tooltip", "This will limit spawning ragdoll totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_effectSpawnPermission", "Effect spawn permissions")
	slib.setLang("gprotect", "en", "spawnrestriction_effectSpawnPermission_tooltip", "This will limit spawning effects totally! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedEntities", "Blocked entities")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedEntities_tooltip", "Place classnames of entities that should never be spawned in here, this also works for SWEPs!")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedEntitiesIsBlacklist", "Blocked entities is a blacklist")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedEntitiesIsBlacklist_tooltip", "If ticked it will make the classes in the list blocked from being spawned, otherwise you can only spawn those classes.")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedModels", "Blocked models")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedModels_tooltip", "Place model names so props with the model name wont spawn!")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedModelsisBlacklist", "Blocked models is a blacklist")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedModelsisBlacklist_tooltip", "If ticked it will make the models in the list blocked from being spawned, otherwise you can only spawn those models.")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedModelsVehicleBypass", "Spawn vehicle bypass blocked models")
	slib.setLang("gprotect", "en", "spawnrestriction_blockedModelsVehicleBypass_tooltip", "If ticked vehicles will ignore the blocked models list.")
	slib.setLang("gprotect", "en", "spawnrestriction_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "spawnrestriction_bypassGroups_tooltip", "These groups will be able to bypass the blocked sents and models.")
	slib.setLang("gprotect", "en", "spawnrestriction_maxPropModelComplexity", "Max prop model complexity")
	slib.setLang("gprotect", "en", "spawnrestriction_maxPropModelComplexity_tooltip", "This will prevent from spawning models with complex shapes, recommended value is 10. (0 = Disabled)")
	slib.setLang("gprotect", "en", "spawnrestriction_maxModelSize", "Max model size")
	slib.setLang("gprotect", "en", "spawnrestriction_maxModelSize_tooltip", "If this is above 0 it will remove bigger props right after they are spawned.")

	slib.setLang("gprotect", "en", "toolgunsettings_enabled", "Enabled")
	slib.setLang("gprotect", "en", "toolgunsettings_enabled_tooltip", "Enable the toolgunsettings module?")
	slib.setLang("gprotect", "en", "toolgunsettings_targetWorld", "Can target world entities")
	slib.setLang("gprotect", "en", "toolgunsettings_targetWorld_tooltip", "This means that they can target world entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "toolgunsettings_targetPlayerOwned", "Can target player owned entities")
	slib.setLang("gprotect", "en", "toolgunsettings_targetPlayerOwned_tooltip", "This means that they can target players entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "toolgunsettings_targetPlayerOwnedProps", "Can target player owned props")
	slib.setLang("gprotect", "en", "toolgunsettings_targetPlayerOwnedProps_tooltip", "This means that they can target players props! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "toolgunsettings_targetVehiclePermission", "Target vehicle permission")
	slib.setLang("gprotect", "en", "toolgunsettings_targetVehiclePermission_tooltip", "If people are in the usergroups in this list they can use toolgun on vehicles!")

	slib.setLang("gprotect", "en", "toolgunsettings_restrictTools", "Restricted tools")
	slib.setLang("gprotect", "en", "toolgunsettings_restrictTools_tooltip", "The tools in here wont be usable by anyone but the ones in the bypassGroups option below.")
	slib.setLang("gprotect", "en", "toolgunsettings_groupToolRestrictions", "Group tool restrictions")
	slib.setLang("gprotect", "en", "toolgunsettings_groupToolRestrictions_tooltip", "Configure tool restrictions by tool, you can define with the following types: SteamID, Usergroup & Job name! (Whitelists has privlege over blacklists)")
	slib.setLang("gprotect", "en", "toolgunsettings_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "toolgunsettings_bypassGroups_tooltip", "Groups in here will bypass the tool restrictions from the lists above!")
	slib.setLang("gprotect", "en", "toolgunsettings_entityTargetability", "Entity targetability")
	slib.setLang("gprotect", "en", "toolgunsettings_entityTargetability_tooltip", "This is neat to make it so people can only use the toolgun on their props for example!")
	slib.setLang("gprotect", "en", "toolgunsettings_bypassTargetabilityTools", "Bypass targetability tools")
	slib.setLang("gprotect", "en", "toolgunsettings_bypassTargetabilityTools_tooltip", "The tools in this list will bypass the targetability settings!")
	slib.setLang("gprotect", "en", "toolgunsettings_bypassTargetabilityGroups", "Bypass targetability groups")
	slib.setLang("gprotect", "en", "toolgunsettings_bypassTargetabilityGroups_tooltip", "The groups in this list will bypass the targetability settings!")
	slib.setLang("gprotect", "en", "toolgunsettings_antiSpam", "Anti spam")
	slib.setLang("gprotect", "en", "toolgunsettings_antiSpam_tooltip", "Add tools in here and specify how many times they can use the tool per second!")

	slib.setLang("gprotect", "en", "physgunsettings_enabled", "Enabled")
	slib.setLang("gprotect", "en", "physgunsettings_enabled_tooltip", "Enable the physgun settings module?")
	slib.setLang("gprotect", "en", "physgunsettings_targetWorld", "Can target world entities")
	slib.setLang("gprotect", "en", "physgunsettings_targetWorld_tooltip", "This means that they can target world entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "physgunsettings_targetPlayerOwned", "Can target player owned entities")
	slib.setLang("gprotect", "en", "physgunsettings_targetPlayerOwned_tooltip", "This means that they can target players entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "physgunsettings_targetPlayerOwnedProps", "Can target player owned props")
	slib.setLang("gprotect", "en", "physgunsettings_targetPlayerOwnedProps_tooltip", "This means that they can target players props! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "physgunsettings_DisableReloadUnfreeze", "Disable reload unfreeze")
	slib.setLang("gprotect", "en", "physgunsettings_DisableReloadUnfreeze_tooltip", "This will prevent people from unfreezing props using reload.")
	slib.setLang("gprotect", "en", "physgunsettings_PickupVehiclePermission", "Pickup vehicle permission")
	slib.setLang("gprotect", "en", "physgunsettings_PickupVehiclePermission_tooltip", "If people are in the usergroups in this list they can pickup vehicles!")
	slib.setLang("gprotect", "en", "physgunsettings_StopMotionOnDrop", "Stop motion on drop")
	slib.setLang("gprotect", "en", "physgunsettings_StopMotionOnDrop_tooltip", "This will prevent proppushing/propkilling.")
	slib.setLang("gprotect", "en", "physgunsettings_blockMultiplePhysgunning", "Block multiple physgunning")
	slib.setLang("gprotect", "en", "physgunsettings_blockMultiplePhysgunning_tooltip", "This will block an entity that is being physgunned from being physgunned by someone else!")
	slib.setLang("gprotect", "en", "physgunsettings_maxDropObstructs", "Max obstruct threshold")
	slib.setLang("gprotect", "en", "physgunsettings_maxDropObstructs_tooltip", "This is the threshold of how many obsctructs from blacklisted entities till it triggers!")
	slib.setLang("gprotect", "en", "physgunsettings_maxDropObstructsAction", "Max obstruct trigger action")
	slib.setLang("gprotect", "en", "physgunsettings_maxDropObstructsAction_tooltip", "This is the how to threat triggers (1 = Ghost, 2 = Freeze, 3 = Remove)")
	slib.setLang("gprotect", "en", "physgunsettings_preventPropClimbing", "Prevent prop climbing")
	slib.setLang("gprotect", "en", "physgunsettings_preventPropClimbing_tooltip", "This is a feature ment to make it more difficult to prop climb with a single prop.")
	slib.setLang("gprotect", "en", "physgunsettings_preventPropClimbingThreshold", "Prop climbing threshold")
	slib.setLang("gprotect", "en", "physgunsettings_preventPropClimbingThreshold_tooltip", "How many triggers should we allow per 10 seconds?")
	slib.setLang("gprotect", "en", "physgunsettings_preventPropClimbingAction", "Prop climbing trigger action")
	slib.setLang("gprotect", "en", "physgunsettings_preventPropClimbingAction_tooltip", "This is the how to threat triggers (1 = Ghost, 2 = Remove)")
	slib.setLang("gprotect", "en", "physgunsettings_blockedEntities", "Blocked entities")
	slib.setLang("gprotect", "en", "physgunsettings_blockedEntities_tooltip", "Add entities into this and it wont be physgunable by anyone that isnt in the bypass group.")
	slib.setLang("gprotect", "en", "physgunsettings_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "physgunsettings_bypassGroups_tooltip", "Add usergroups in this list to bypass the blocked entities, '*' means everyone!")

	slib.setLang("gprotect", "en", "gravitygunsettings_enabled", "Enabled")
	slib.setLang("gprotect", "en", "gravitygunsettings_enabled_tooltip", "Enable the gravity gun settings module?")
	slib.setLang("gprotect", "en", "gravitygunsettings_targetWorld", "Can target world entities")
	slib.setLang("gprotect", "en", "gravitygunsettings_targetWorld_tooltip", "This means that they can target world entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "gravitygunsettings_targetPlayerOwned", "Can target player owned entities")
	slib.setLang("gprotect", "en", "gravitygunsettings_targetPlayerOwned_tooltip", "This means that they can target players entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "gravitygunsettings_targetPlayerOwnedProps", "Can target player owned props")
	slib.setLang("gprotect", "en", "gravitygunsettings_targetPlayerOwnedProps_tooltip", "This means that they can target players props! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "gravitygunsettings_DisableGravityGunPunting", "Disable gravity gun punting")
	slib.setLang("gprotect", "en", "gravitygunsettings_DisableGravityGunPunting_tooltip", "This is the throwing attack of the gravity gun.")
	slib.setLang("gprotect", "en", "gravitygunsettings_blockedEntities", "Blocked entities")
	slib.setLang("gprotect", "en", "gravitygunsettings_blockedEntities_tooltip", "Add entities into this and it cant be picked up by anyone that isnt in the bypass group.")
	slib.setLang("gprotect", "en", "gravitygunsettings_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "gravitygunsettings_bypassGroups_tooltip", "Add usergroups in this list to bypass the blocked entities, '*' means everyone!")

	slib.setLang("gprotect", "en", "canpropertysettings_enabled", "Enabled")
	slib.setLang("gprotect", "en", "canpropertysettings_enabled_tooltip", "Enable the can property settings module?")
	slib.setLang("gprotect", "en", "canpropertysettings_targetWorld", "Can target world entities")
	slib.setLang("gprotect", "en", "canpropertysettings_targetWorld_tooltip", "This means that they can target world entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "canpropertysettings_targetPlayerOwned", "Can target player owned entities")
	slib.setLang("gprotect", "en", "canpropertysettings_targetPlayerOwned_tooltip", "This means that they can target players entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "canpropertysettings_targetPlayerOwnedProps", "Can target player owned props")
	slib.setLang("gprotect", "en", "canpropertysettings_targetPlayerOwnedProps_tooltip", "This means that they can target players props! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "canpropertysettings_blockedProperties", "Blocked properties")
	slib.setLang("gprotect", "en", "canpropertysettings_blockedProperties_tooltip", "Add properties to this list")
	slib.setLang("gprotect", "en", "canpropertysettings_blockedPropertiesisBlacklist", "Blocked properties is blacklist")
	slib.setLang("gprotect", "en", "canpropertysettings_blockedPropertiesisBlacklist_tooltip", "If ticked it will block the properties in the list from being used, otherwise you can only use those properties.")
	slib.setLang("gprotect", "en", "canpropertysettings_blockedEntities", "Blocked entities")
	slib.setLang("gprotect", "en", "canpropertysettings_blockedEntities_tooltip", "Add entities into this and it wont be targetable by anyone except for people in the bypass group!")
	slib.setLang("gprotect", "en", "canpropertysettings_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "canpropertysettings_bypassGroups_tooltip", "Groups in here will bypass the can property restriction list from above!")

	slib.setLang("gprotect", "en", "canusesettings_enabled", "Enabled")
	slib.setLang("gprotect", "en", "canusesettings_enabled_tooltip", "Enable the can use settings module?")
	slib.setLang("gprotect", "en", "canusesettings_targetWorld", "Can target world entities")
	slib.setLang("gprotect", "en", "canusesettings_targetWorld_tooltip", "This means that they can target world entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "canusesettings_targetPlayerOwned", "Can target player owned entities")
	slib.setLang("gprotect", "en", "canusesettings_targetPlayerOwned_tooltip", "This means that they can target players entities! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "canusesettings_targetPlayerOwnedProps", "Can target player owned props")
	slib.setLang("gprotect", "en", "canusesettings_targetPlayerOwnedProps_tooltip", "This means that they can target players props! (Add usergroups in here to allow them, * means everyone!)")
	slib.setLang("gprotect", "en", "canusesettings_blockedEntities", "Blocked entities")
	slib.setLang("gprotect", "en", "canusesettings_blockedEntities_tooltip", "Add entities into this and it cant be used by anyone that isnt in the bypass group.")
	slib.setLang("gprotect", "en", "canusesettings_blockedEntitiesisBlacklist", "Blocked entities is blacklist")
	slib.setLang("gprotect", "en", "canusesettings_blockedEntitiesisBlacklist_tooltip", "If ticked it will block the entities in the list from being used, otherwise you can only use those entities.")
	slib.setLang("gprotect", "en", "canusesettings_bypassGroups", "Bypass groups")
	slib.setLang("gprotect", "en", "canusesettings_bypassGroups_tooltip", "Add usergroups in this list to bypass the blocked entities, '*' means everyone!")

	slib.setLang("gprotect", "en", "advdupe2_enabled", "Enabled")
	slib.setLang("gprotect", "en", "advdupe2_enabled_tooltip", "Should detections notify staff? NB:This can be used to piss staff.")
	slib.setLang("gprotect", "en", "advdupe2_notifyStaff", "Notify staff")
	slib.setLang("gprotect", "en", "advdupe2_notifyStaff_tooltip", "Should detections notify staff? NB:This can be used to piss staff.")
	slib.setLang("gprotect", "en", "advdupe2_PreventRopes", "Prevent rope spawning")
	slib.setLang("gprotect", "en", "advdupe2_PreventRopes_tooltip", "Prevent ropes from spawning! (1 = Prevent Spawning, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "en", "advdupe2_PreventScaling", "Prevent scaling")
	slib.setLang("gprotect", "en", "advdupe2_PreventScaling_tooltip", "Prevent Upscaled Props from spawning. (1 = Prevent Spawning, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "en", "advdupe2_PreventNoGravity", "Prevent no gravity")
	slib.setLang("gprotect", "en", "advdupe2_PreventNoGravity_tooltip", "Prevent spawning props with no gravity. (1 = Prevent Spawning, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "en", "advdupe2_PreventTrail", "Prevent trails")
	slib.setLang("gprotect", "en", "advdupe2_PreventTrail_tooltip", "Prevent spawning props with trails. (1 = Prevent Spawning, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "en", "advdupe2_PreventUnreasonableValues", "Prevent unreasonable values")
	slib.setLang("gprotect", "en", "advdupe2_PreventUnreasonableValues_tooltip", "Prevent entities with unreasonable values, this means position and or angles.")
	slib.setLang("gprotect", "en", "advdupe2_PreventUnfreezeAll", "Prevent unfreeze all")
	slib.setLang("gprotect", "en", "advdupe2_PreventUnfreezeAll_tooltip", "Prevent people from unfreezing all props.")
	slib.setLang("gprotect", "en", "advdupe2_BlacklistedCollisionGroups", "Blacklisted collision groups")
	slib.setLang("gprotect", "en", "advdupe2_BlacklistedCollisionGroups_tooltip", "This protects from props that you cannot target. NB:Values has to be collision ENUMs")
	slib.setLang("gprotect", "en", "advdupe2_WhitelistedConstraints", "Whitelisted constraints")
	slib.setLang("gprotect", "en", "advdupe2_WhitelistedConstraints_tooltip", "This is to prevent any unwanted constraints from being spawned.")
	slib.setLang("gprotect", "en", "advdupe2_whitelistedClasses", "Whitelisted entities")
	slib.setLang("gprotect", "en", "advdupe2_whitelistedClasses_tooltip", "This is a whitelist for SENTs to be spawned.")
	slib.setLang("gprotect", "en", "advdupe2_DelayBetweenUse", "Delay between use")
	slib.setLang("gprotect", "en", "advdupe2_DelayBetweenUse_tooltip", "This will prevent the people from spamming the tool, preventing lag. (0 = Disabled)")

	slib.setLang("gprotect", "en", "miscs_enabled", "Enabled")
	slib.setLang("gprotect", "en", "miscs_enabled_tooltip", "Enable the miscs module?")
	slib.setLang("gprotect", "en", "miscs_ClearDecals", "Clear decals timer")
	slib.setLang("gprotect", "en", "miscs_ClearDecals_tooltip", "Timer in seconds this will clear the decals for all the players on a timer :)")
	slib.setLang("gprotect", "en", "miscs_blacklistedFadingDoorMats_punishment", "Punishment blacklisted fading door mats")
	slib.setLang("gprotect", "en", "miscs_blacklistedFadingDoorMats_punishment_tooltip", "Int this will punish people for trying to use blacklisted mats (0 = Nothing, 1 = Notify, 2 = kick, 3 = ban).")
	slib.setLang("gprotect", "en", "miscs_blacklistedFadingDoorMats", "Blacklisted fading door mats")
	slib.setLang("gprotect", "en", "miscs_blacklistedFadingDoorMats_tooltip", "Add bad materials into this list, 'pp/copy' and 'dev/upscale' for example.")
	slib.setLang("gprotect", "en", "miscs_FadingDoorLag", "Prevent fading door lag")
	slib.setLang("gprotect", "en", "miscs_FadingDoorLag_tooltip", "This will prevent people from crashing the server with fading door tool.")
	slib.setLang("gprotect", "en", "miscs_DisableMotion", "Disable motion")
	slib.setLang("gprotect", "en", "miscs_DisableMotion_tooltip", "This will disable the motion for all blacklisted entities.")
	slib.setLang("gprotect", "en", "miscs_DisableMotionEntities", "Disable motion entities")
	slib.setLang("gprotect", "en", "miscs_DisableMotionEntities_tooltip", "Entities in this list cannot be unfrozen.")
	slib.setLang("gprotect", "en", "miscs_freezeOnSpawn", "Freeze on spawn")
	slib.setLang("gprotect", "en", "miscs_freezeOnSpawn_tooltip", "This will freeze props on spawn")
	slib.setLang("gprotect", "en", "miscs_preventFadingDoorAbuse", "Prevent fading door abuse")
	slib.setLang("gprotect", "en", "miscs_preventFadingDoorAbuse_tooltip", "This will prevent obscuring people in fading doors")
	slib.setLang("gprotect", "en", "miscs_precisionMoveFix", "Prevent precision move abuse")
	slib.setLang("gprotect", "en", "miscs_precisionMoveFix_tooltip", "Prevents the move mode from being abused, could be used to bypass anti-obscuring and such.")
	slib.setLang("gprotect", "en", "miscs_preventSpawnNearbyPlayer", "Prevent spawn nearby player")
	slib.setLang("gprotect", "en", "miscs_preventSpawnNearbyPlayer_tooltip", "If someone are closer to the spawn position than this value it wont spawn the prop (0 Means disabled)")
	slib.setLang("gprotect", "en", "miscs_DRPEntForceOwnership", "Force ownership on DarkRP Entities")
	slib.setLang("gprotect", "en", "miscs_DRPEntForceOwnership_tooltip", "This will force the ownership of entities bought in the F4 Menu")
	slib.setLang("gprotect", "en", "miscs_DRPMaxObstructsOnPurchaseEnts", "Max obstructs on purchase for DarkRP Ents")
	slib.setLang("gprotect", "en", "miscs_DRPMaxObstructsOnPurchaseEnts_tooltip", "This will prevent spawning alot of DRP Entities inside of eachother!")
	slib.setLang("gprotect", "en", "miscs_DRPObstructsFilter", "Max obstructs filter DarkRP entities")
	slib.setLang("gprotect", "en", "miscs_DRPObstructsFilter_tooltip", "This is the filter for the max obstructs(1 = DRP Entitities, 2 = Props)")
end

slib.setLang("gprotect", "en", "insufficient-permission", "You do not have the privilege to do this!")]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/languages/sh_french.lua",[=[
if SERVER then
	slib.setLang("gprotect", "fr", "colliding-too-much", "%s's entités sont trop en collision!")
	slib.setLang("gprotect", "fr", "props-colliding-too-much", "Les props de %s entrent trop en collision avec un total de %s collisions")
	slib.setLang("gprotect", "fr", "too-many-obstructs", "%s's entités fait obstruction à trop de mauvaises entités!")
	slib.setLang("gprotect", "fr", "blacklisted-multiple", "Vous avez réussi à ajouter un modèles %s aux modèles bloqués!")
	slib.setLang("gprotect", "fr", "unblacklisted-multiple", "Vous avez réussi à supprimer les modèles %s des modèles bloqués!")
	slib.setLang("gprotect", "fr", "blacklisted-multiple-ent", "Vous avez réussi à ajouter %s ents aux entités figurant sur la liste noire!")
	slib.setLang("gprotect", "fr", "unblacklisted-multiple-ent", "Vous avez réussi à supprimer %s ents des entités figurant sur la liste noire!")
	slib.setLang("gprotect", "fr", "added-blacklist", "Vous avez réussi à ajouter %s aux modèles bloqués!")
	slib.setLang("gprotect", "fr", "removed-blacklist", "Vous avez réussi à supprimer %s des modèles bloqués!")
	slib.setLang("gprotect", "fr", "added-blacklist-ent", "Vous avez ajouté avec succès %s à la liste noire des entités!")
	slib.setLang("gprotect", "fr", "removed-blacklist-ent", "Vous avez réussi à supprimer %s de la liste noire des entités!")
	slib.setLang("gprotect", "fr", "attempted-unfreeze-all", "%s a essayé de tout décongeler après avoir engendré un dupe!")
	slib.setLang("gprotect", "fr", "attempted-upscaled-ent", "%s a essayé de spawner une entité trop grosse avec adv dupe 2!")
	slib.setLang("gprotect", "fr", "attempted-rope-spawning", "%s a essayé de spawner des cordes en utilisant adv dupe 2!")
	slib.setLang("gprotect", "fr", "attempted-no-gravity", "%s a essayé de spawner des accessoires sans gravité en utilisant adv dupe 2!")
	slib.setLang("gprotect", "fr", "attempted-trail", "%s a essayé de spawn un props avec des trails advanced dupe 2!")
	slib.setLang("gprotect", "fr", "attempted-advdupe-out-of-bounds", "%s a essayé de générer des entités hors limites en utilisant adv dupe 2!")
	slib.setLang("gprotect", "fr", "attempted-advdupe-weird-angles", "%s a essayé de générer des entités avec des angles étranges en utilisant adv dupe 2!")
	slib.setLang("gprotect", "fr", "attempted-instacrash-server", "%s peut avoir tenté d'instant-crash le server!")

	slib.setLang("gprotect", "fr", "model-restricted", "Ce modèle a été restreint!")
	slib.setLang("gprotect", "fr", "classname-restricted", "Cette classe d’entité a été restreinte!")
	slib.setLang("gprotect", "fr", "attempted-blacklistedmaterial", "%s a essayé d'utiliser un mazteriaux blacklisté avec le fading door!")
	slib.setLang("gprotect", "fr", "attempted-blackout", "%s a tenté l’exploit blackout!")
	slib.setLang("gprotect", "fr", "spam-spawning", "%s essaie de spam le spawn des entites / props.")

	slib.setLang("gprotect", "fr", "too-complex-model", "Ce Model a été restreint, il est trop compliqué!")
	slib.setLang("gprotect", "fr", "too-big-prop", "Votre props est trop grand alors nous l’avons enlevé!")
	slib.setLang("gprotect", "fr", "successfull-fpp-blockedmodels", "Vous avez réussi à transférer les modèles bloqués de FPP à gProtect!")
	slib.setLang("gprotect", "fr", "successfull-fpp-grouptools", "Vous avez réussi à transférer les grouptools de FPP à gProtect!")
	slib.setLang("gprotect", "fr", "unsuccessfull-transfer", "Il semble y avoir un problème lors du transfert des données! (MySQL n’est pas pris en charge)")

	slib.setLang("gprotect", "fr", "blocked-secondaryusergroup", "Bloqué en raison du usergroup secondaire!")
	slib.setLang("gprotect", "fr", "blocked-usergroup", "Bloqué en raison du usergroup!")
	slib.setLang("gprotect", "fr", "blocked-teamname", "Bloqué en raison du nom du métier!")
	slib.setLang("gprotect", "fr", "blocked-sid", "Bloqué à cause du SteamID!")
	
	slib.setLang("gprotect", "fr", "you-ghosted-props", "Vous avez mis en fantome %s's props!")
	slib.setLang("gprotect", "fr", "you-frozen-props", "Vous avez freeze %s's props!")
	slib.setLang("gprotect", "fr", "you-removed-props", "Vous avez supprimé %s's props!")
	slib.setLang("gprotect", "fr", "you-removed-ents", "Vous avez retiré les entités de %s !")

	slib.setLang("gprotect", "fr", "props-ghosted", "Vos props ont été mis en fantômes!")
	slib.setLang("gprotect", "fr", "props-frozen", "Vos props ont été gelés!")
	slib.setLang("gprotect", "fr", "props-removed", "Vos props ont été enlevés!")
	slib.setLang("gprotect", "fr", "ents-removed", "Vos entités ont été supprimées !")

	slib.setLang("gprotect", "fr", "everyones-props-ghosted", "Quelqu’un a mis en fantôme tout les props de tout le monde!")
	slib.setLang("gprotect", "fr", "everyones-props-frozen", "Quelqu’un a gelé tous les props!")
	slib.setLang("gprotect", "fr", "disconnected-ents-removed", "Vous avez supprimé toutes les entités des joueurs déconnectés!")
	
	slib.setLang("gprotect", "fr", "spawn-to-close", "Votre prop ne peux pas être spawn dans quelqu'un !")
	slib.setLang("gprotect", "fr", "entity-ghosted", "Votre entité a été mis en fantôme!")

	slib.setLang("gprotect", "fr", "ratelimited_toolgun", "Cet outil a un taux limite, veuillez patienter!")
	slib.setLang("gprotect", "fr", "too_many_obstructs_purchase", "Nous avons supprimé l'entité et vous avons remboursé, il y a trop d'obstructions !")

	slib.setLang("gprotect", "fr", "insufficient-permission", "Vous n’avez pas le privilège de le faire!")
	slib.setLang("gprotect", "fr", "spawn-to-close", "Votre props ne peut pas être spawner à l’intérieur de quelqu’un!")
	slib.setLang("gprotect", "fr", "entity-ghosted", "Votre entité a été mis en fantôme!")
	
	slib.setLang("gprotect", "fr", "mysql_successfull", "Nous nous sommes connectés avec succès à la base de données!")
    slib.setLang("gprotect", "fr", "mysql_failed", "Nous n'avons pas réussi à nous connecter à la base de données!")
elseif CLIENT then
	slib.setLang("gprotect", "fr", "title", "gProtect - Paramètres")
	slib.setLang("gprotect", "fr", "buddies-title", "gProtect - Ami(e)(s)")

	slib.setLang("gprotect", "fr", "world", "Monde")
	slib.setLang("gprotect", "fr", "disconnected", "Déconnecté")
	slib.setLang("gprotect", "fr", "toolgun-name", "Props blacklist")
	slib.setLang("gprotect", "fr", "toolgun-desc", "Gérer les modèles bloqués")
	slib.setLang("gprotect", "fr", "toolgun-leftclick", "Ajouter aux modèles sur la liste noire")
	slib.setLang("gprotect", "fr", "toolgun-rightclick", "Supprimer des modèles sur la liste noire")
	slib.setLang("gprotect", "fr", "toolgun-help", "Tirer sur un props avec l’outil")
	slib.setLang("gprotect", "fr", "remove-on-blacklist", "Supprimer le props sur la liste noire")
	slib.setLang("gprotect", "fr", "player-list", "Liste des joueurs")
	
	slib.setLang("gprotect", "fr", "submit", "Soumettre")
	slib.setLang("gprotect", "fr", "input_number", "Input number")

	slib.setLang("gprotect", "fr", "toolgun", "Toolgun")
	slib.setLang("gprotect", "fr", "physgun", "Physgun")
	slib.setLang("gprotect", "fr", "gravity-gun", "Gravity Gun")
	slib.setLang("gprotect", "fr", "canproperty", "Peut acheter")
	slib.setLang("gprotect", "fr", "canuse", "Peut utiliser")

	slib.setLang("gprotect", "fr", "add-blocked-models", "Ajouter aux modèles bloqués")
	slib.setLang("gprotect", "fr", "remove-blocked-models", "Supprimer des modèles bloqués")

	slib.setLang("gprotect", "fr", "add-blacklisted-ents", "Ajouter aux entités sur liste noire")
	slib.setLang("gprotect", "fr", "remove-blacklisted-ents", "Supprimer des entités inscrites sur la liste noire")
	slib.setLang("gprotect", "fr", "copy-clipboard", "Copier dans le Presse-papiers")

	slib.setLang("gprotect", "fr", "general", "Général")
	slib.setLang("gprotect", "fr", "ghosting", "Fantomes")
	slib.setLang("gprotect", "fr", "damage", "Dommages")
	slib.setLang("gprotect", "fr", "anticollide", "Anti collision")
	slib.setLang("gprotect", "fr", "spamprotection", "protection contre le spam")
	slib.setLang("gprotect", "fr", "spawnrestriction", "Restriction du spawn")
	slib.setLang("gprotect", "fr", "toolgunsettings", "Paramètres du Toolgun")
	slib.setLang("gprotect", "fr", "physgunsettings", "Paramètres du Physgun")
	slib.setLang("gprotect", "fr", "gravitygunsettings", "Paramètres du Gravgun")
	slib.setLang("gprotect", "fr", "canpropertysettings", "Paramètres propriétaire")
	slib.setLang("gprotect", "fr", "canusesettings", "Peut utiliser les paramètres")
	slib.setLang("gprotect", "fr", "advdupe2", "Adv Dupe 2")
	slib.setLang("gprotect", "fr", "miscs", "Divers")

	slib.setLang("gprotect", "fr", "ghost-props", "Props fantômes")
	slib.setLang("gprotect", "fr", "remove-props", "Supprimer les props")
	slib.setLang("gprotect", "fr", "freeze-props", "Freeze Props")
	slib.setLang("gprotect", "fr", "remove-entities", "Enlever entitées")
	slib.setLang("gprotect", "fr", "highlight-ents", "Mettre en surbrillance les entités")
	slib.setLang("gprotect", "fr", "unhighlight-ents", "Enlever la surbrillance des entités")

	slib.setLang("gprotect", "fr", "ghost-everyones-props", "Mettre en fantome tout les props de tout le monde")
	slib.setLang("gprotect", "fr", "freeze-everyones-props", "Freeze les props de tout le monde")
	slib.setLang("gprotect", "fr", "remove-disconnected-props", "Supprimer les props des joueurs déconnectés")

	slib.setLang("gprotect", "fr", "general_remDiscPlyEnt", "Supprimer les entités des joueurs déconnécter")
	slib.setLang("gprotect", "fr", "general_remDiscPlyEnt_tooltip", "Cela supprime les entités des joueurs déconnectés avec une minuterie(Si -1 il sera désactivé.)")
	slib.setLang("gprotect", "fr", "general_remDiscPlyEntSpecific", "Supprimer les entités de joueurs déconnectés spécifiques")
	slib.setLang("gprotect", "fr", "general_remDiscPlyEntSpecific_tooltip", "Heure spécifique pour la suppression des entités, si rien n'est spécifié, elle utilisera celle par défaut spécifiée ci-dessus. Faire -1 pour le nom de classe l'ignorera complètement")
	slib.setLang("gprotect", "fr", "general_blacklist", "Liste noire")
	slib.setLang("gprotect", "fr", "general_blacklist_tooltip", "C’est là qu'il faut ajouter des noms de classe qui doivent être protégés par généralement tous les modules.")
	slib.setLang("gprotect", "fr", "general_protectedFrozenEnts", "Les entités gelées et protégées")
	slib.setLang("gprotect", "fr", "general_protectedFrozenEnts_tooltip", "Il s’agit de la liste des entités à protéger")
	slib.setLang("gprotect", "fr", "general_protectedFrozenGroup", "Groupe gelé et protégé")
	slib.setLang("gprotect", "fr", "general_protectedFrozenGroup_tooltip", "Il s’agit du groupe de collision pour mettre des entités gelées!")

	slib.setLang("gprotect", "fr", "general_remOutOfBounds", "Supprimer le chronomètre hors limites")
	slib.setLang("gprotect", "fr", "general_remOutOfBounds_tooltip", "Cela supprimera les entités qui sont en dehors de la carte (Si -1, il sera désactivé)")
	slib.setLang("gprotect", "fr", "general_remOutOfBoundsWhitelist", "Supprimer la liste blanche hors limites")
	slib.setLang("gprotect", "fr", "general_remOutOfBoundsWhitelist_tooltip", "Les entités de cette liste seront supprimées si elles sont hors limites.")

	slib.setLang("gprotect", "fr", "general_blacklist", "Liste noire")
	slib.setLang("gprotect", "fr", "general_blacklist_tooltip", "C'est là que s'ajoutent les noms de classe qui doivent être protégés par généralement tous les modules.")
	slib.setLang("gprotect", "fr", "general_protectedFrozenEnts", "Entités gelées protégées")
	slib.setLang("gprotect", "fr", "general_protectedFrozenEnts_tooltip", "Voici la liste des entités à protéger pendant le gel")
	slib.setLang("gprotect", "fr", "general_protectedFrozenGroup", "Groupe congelé protégé")
	slib.setLang("gprotect", "fr", "general_protectedFrozenGroup_tooltip", "C'est le groupe de collision pour mettre les entités figées dans!")

	slib.setLang("gprotect", "fr", "ghosting_enabled", "Activé")
	slib.setLang("gprotect", "fr", "ghosting_enabled_tooltip", "Activer le module fantôme?")
	slib.setLang("gprotect", "fr", "ghosting_ghostColor", "Couleur fantôme")
	slib.setLang("gprotect", "fr", "ghosting_ghostColor_tooltip", "Sélectionner une couleur pour les entités fantômes")
	slib.setLang("gprotect", "fr", "ghosting_antiObscuring", "Anti-obscurcissement")
	slib.setLang("gprotect", "fr", "ghosting_antiObscuring_tooltip", "Cela empêchera les accessoires d’être unghosted alors qu’ils obscurcissent un objet, Il suffit d’ajouter des entités qui ne devraient pas être masquées!")
	slib.setLang("gprotect", "fr", "ghosting_onPhysgun", "Mettre en fantomes avec le physgun?")
	slib.setLang("gprotect", "fr", "ghosting_onPhysgun_tooltip", "Cela mettra en fontome les entités que sont pris avec le physgun.")
	slib.setLang("gprotect", "fr", "ghosting_useBlacklist", "Utiliser la liste noiret")
	slib.setLang("gprotect", "fr", "ghosting_useBlacklist_tooltip", "Cette option mettra en fantôme les éléments figurant sur la liste noire si le module est activé.")
	slib.setLang("gprotect", "fr", "ghosting_entities", "Entités")
	slib.setLang("gprotect", "fr", "ghosting_entities_tooltip", "Les noms de classe dans cette liste seront fantômes, sa ne vas pas modifier la liste noire utilisée par d’autres modules.")
	slib.setLang("gprotect", "fr", "ghosting_forceUnfrozen", "Forcer les entités fantômes dégelés")
	slib.setLang("gprotect", "fr", "ghosting_forceUnfrozen_tooltip", "Cela forcera les entités fantômes qui ne sont pas gelées.")
	slib.setLang("gprotect", "fr", "ghosting_forceUnfrozenEntities", "Forcer la liste blanche des ents dégelés fantômes")
	slib.setLang("gprotect", "fr", "ghosting_forceUnfrozenEntities_tooltip", "Les entités de cette liste seront fantômes si elles ne sont pas figées.")
	slib.setLang("gprotect", "fr", "ghosting_enableMotion", "Activer le mouvement en mode fantôme")
	slib.setLang("gprotect", "fr", "ghosting_fenableMotion_tooltip", "Si activé, la rémanence ne désactivera pas le mouvement pour les entités.")

	slib.setLang("gprotect", "fr", "damage_enabled", "Activé")
	slib.setLang("gprotect", "fr", "damage_enabled_tooltip", "Activer le module de dégâts?")
	slib.setLang("gprotect", "fr", "damage_useBlacklist", "Utiliser la liste noire")
	slib.setLang("gprotect", "fr", "damage_useBlacklist_tooltip", "Cette option considérera la liste noire générale comme une entitée sur liste noire dans ce module!")
	slib.setLang("gprotect", "fr", "damage_entities", "Entités inscrites sur liste noire")
	slib.setLang("gprotect", "fr", "damage_entities_tooltip", "Les noms de classe de cette liste n'infligeront pas de dégâts si la désactivation des dégats sont cochés, ce qui ne modifiera pas la liste noire utilisable par d’autres modules.")
	slib.setLang("gprotect", "fr", "damage_blacklistedEntPlayerDamage", "Désactiver les dégâts des entitées sur la liste noire")
	slib.setLang("gprotect", "fr", "damage_blacklistedEntPlayerDamage_tooltip", "Si cela est coché, les joueurs ne recevront pas de dommages de la part d’entités figurant sur la liste noire.")
	slib.setLang("gprotect", "fr", "damage_vehiclePlayerDamage", "Désactiver les dommages causés par le véhicule")
	slib.setLang("gprotect", "fr", "damage_vehiclePlayerDamage_tooltip", "Si cela est coché, les joueurs ne recevront pas de dommages par les véhicules.")
	slib.setLang("gprotect", "fr", "damage_worldPlayerDamage", "Désactiver les dégâts du monde")
	slib.setLang("gprotect", "fr", "damage_worldPlayerDamage_tooltip", "Si cela est coché, les joueurs peuvent recevoir des dommages de la part d’entités figurant sur la liste noire.")
	slib.setLang("gprotect", "fr", "damage_immortalEntities", "Entités immortelles")
	slib.setLang("gprotect", "fr", "damage_immortalEntities_tooltip", "Les noms de classe de cette liste ne seront pas endommagés, sauf si le joueur est dans le groupe de contournement!")
	slib.setLang("gprotect", "fr", "damage_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "damage_bypassGroups_tooltip", "Ajouter des groupes d’utilisateurs dans cette liste pour contourner les restrictions de dégâts, '*' signifie tout le monde!")
	slib.setLang("gprotect", "fr", "damage_canDamageWorldEntities", "Peut endommager les entités du monde")
	slib.setLang("gprotect", "fr", "damage_canDamageWorldEntities_tooltip", "Les groupes qui se trouvent dans cette liste peuvent endommager les entités du monde, '*' signifie tout le monde!")

	slib.setLang("gprotect", "fr", "anticollide_enabled", "Activé")
	slib.setLang("gprotect", "fr", "anticollide_enabled_tooltip", "Activer le module anti-collision ?")
	slib.setLang("gprotect", "fr", "anticollide_notifyStaff", "Informer le personnel")
	slib.setLang("gprotect", "fr", "anticollide_notifyStaff_tooltip", "Les détections devraient-elles en informer le personnel? NB: Cela peut être utilisé pour piss le personnel.")
	slib.setLang("gprotect", "fr", "anticollide_protectDarkRPEntities", "Protéger les entités DarkRP")
	slib.setLang("gprotect", "fr", "anticollide_protectDarkRPEntities_tooltip", "Devrions-nous protéger les entités DarkRP? (0 = Désactivé, 1 = Mettre en fantôme, 2 = Freeze, 3 = Supprimer, 4 = Supprimer et rembourser)")
	slib.setLang("gprotect", "fr", "anticollide_DRPentitiesThreshold", "Seuil des entités DRP")
	slib.setLang("gprotect", "fr", "anticollide_DRPentitiesThreshold_tooltip", "Combien de collisions un props peut avoir avant d’être déclenchée dans les 1 seconde?")
	slib.setLang("gprotect", "fr", "anticollide_DRPentitiesException", "Exception des entités DRP")
	slib.setLang("gprotect", "fr", "anticollide_DRPentitiesException_tooltip", "Quelles collisions ignorons-nous? (0 = Aucune, 1 = Pas le même propriétaire, 2 = Aucun propriétaire)")
	slib.setLang("gprotect", "fr", "anticollide_protectSpawnedEntities", "Protéger les entités spawner")
	slib.setLang("gprotect", "fr", "anticollide_protectSpawnedEntities_tooltip", "Devrions-nous protéger les entités spawner? (0 = Disactivé 1 = Mettre en fantôme, 2 = Freeze, 3 = Supprimer")
	slib.setLang("gprotect", "fr", "anticollide_entitiesThreshold", "Seuil des entités spawner")
	slib.setLang("gprotect", "fr", "anticollide_entitiesThreshold_tooltip", "Combien de collisions un props peut-il avoir avant d’être déclenchée en moins d’une seconde?")
	slib.setLang("gprotect", "fr", "anticollide_entitiesException", "Exception sur les entités spawner")
	slib.setLang("gprotect", "fr", "anticollide_entitiesException_tooltip", "Quelles collisions ignorons-nous? (0 = Aucune, 1 = Pas le même propriétaire, 2 = Aucun propriétaire)")
	slib.setLang("gprotect", "fr", "anticollide_protectSpawnedProps", "Protéger les props spawner")
	slib.setLang("gprotect", "fr", "anticollide_protectSpawnedProps_tooltip", "Devrions-nous protéger les props spawer ? (0 = Désactivé, 1 = Ghost, 2 = Freeze, 3 = Remove")
	slib.setLang("gprotect", "fr", "anticollide_propsThreshold", "Seuil des props spawner")
	slib.setLang("gprotect", "fr", "anticollide_propsThreshold_tooltip", "Combien de collisions un props peut avoir avant d’être déclenchée dans les 1 seconde?")
	slib.setLang("gprotect", "fr", "anticollide_propsException", "Exception des props spawner")
	slib.setLang("gprotect", "fr", "anticollide_propsException_tooltip", "Quelles collisions ignorons-nous? (0 = Aucune, 1 = Pas le même propriétaire, 2 = Aucun propriétaire)")
	slib.setLang("gprotect", "fr", "anticollide_useBlacklist", "Utiliser la liste noire")
	slib.setLang("gprotect", "fr", "anticollide_useBlacklist_tooltip", "Les entités figurant sur la liste noire seront fantômes si les collisions sont trop élevée si cela est activé.")
	slib.setLang("gprotect", "fr", "anticollide_playerPropAction", "Action d'accessoires spécifiques au joueur")
	slib.setLang("gprotect", "fr", "anticollide_playerPropAction_tooltip", "Quelle action faisons-nous une fois le seuil atteint ? (0 = Désactivé, 1 = Fantôme, 2 = Geler, 3 = Supprimer, 4 = Fantôme & Unghost)")
	slib.setLang("gprotect", "fr", "anticollide_playerPropThreshold", "Seuil d'accessoires spécifiques au joueur")
	slib.setLang("gprotect", "fr", "anticollide_playerPropThreshold_tooltip", "Il s'agit du nombre maximal de collisions que les accessoires d'un joueur peuvent avoir par seconde, cela ciblera tous leurs accessoires ! Cela n'enregistre que leurs propres accessoires comme une collision.")
	slib.setLang("gprotect", "fr", "anticollide_useBlacklist", "Utiliser la liste noire")
	slib.setLang("gprotect", "fr", "anticollide_useBlacklist_tooltip", "Les entités sur liste noire seront fantômes si elles se heurtent trop si cela est activé.")
	slib.setLang("gprotect", "fr", "anticollide_ghostEntities", "Entitiés")
	slib.setLang("gprotect", "fr", "anticollide_ghostEntities_tooltip", "Les noms de classe de cette liste seront masqués s'ils se heurtent trop.")
	slib.setLang("gprotect", "fr", "anticollide_specificEntities", "Entités spécifiques")
	slib.setLang("gprotect", "fr", "anticollide_specificEntities_tooltip", "Ajoutez des noms de classe ici pour établir des règles spécifiques pour eux, ce qui signifie que le nombre ici sera leur seuil, tout ce qui est en dessous de 0 les comptera comme contournement.")
	slib.setLang("gprotect", "fr", "anticollide_squaredPhysicsMaxSize", "Squared physics max size")
	slib.setLang("gprotect", "fr", "anticollide_squaredPhysicsMaxSize_tooltip", "Il s'agit d'une protection globale qui transformera automatiquement les boîtes de collision complexes et plus petites en carrés, ce qui est efficace pour empêcher les sphères de taille moyenne de provoquer un décalage.")
	slib.setLang("gprotect", "fr", "anticollide_squaredPhysicsEnts", "Entités de physique dans la zone")
	slib.setLang("gprotect", "fr", "anticollide_squaredPhysicsEnts_tooltip", "Il s'agit d'une fonction anti-collision globale, qui rend les entités endormies après avoir atteint le seuil défini (le seuil est effacé toutes les 1 seconde)")


	slib.setLang("gprotect", "fr", "spamprotection_enabled", "Activé")
	slib.setLang("gprotect", "fr", "spamprotection_enabled_tooltip", "Activer le module contre la protection des spams ?")
	slib.setLang("gprotect", "fr", "spamprotection_threshold", "Seuil")
	slib.setLang("gprotect", "fr", "spamprotection_threshold_tooltip", "Si vous spawner ces nombreux props à la fois, alors il seront effacer  à moins que le délai défini ci-dessous sois terminée.")
	slib.setLang("gprotect", "fr", "spamprotection_delay", "Delai")
	slib.setLang("gprotect", "fr", "spamprotection_delay_tooltip", "Cette minuterie effacera le seuil ci-dessus.")
	slib.setLang("gprotect", "fr", "spamprotection_action", "Punition")
	slib.setLang("gprotect", "fr", "spamprotection_action_tooltip", "Cela décidera de la façon de traiter avec les spammeurs! (1 = Désactiver le spawning, 2 = mettre en fantôme entitées / props)")
	slib.setLang("gprotect", "fr", "spamprotection_notifyStaff", "Informer le personnel")
	slib.setLang("gprotect", "fr", "spamprotection_notifyStaff_tooltip", "Les détections devraient-elles en informer le personnel? NB: Cela peut être utilisé pour piss le personnel.")
	slib.setLang("gprotect", "fr", "spamprotection_protectProps", "Protéger les props")
	slib.setLang("gprotect", "fr", "spamprotection_protectProps_tooltip", "Cela protégera les props contre le spawn spam.")
	slib.setLang("gprotect", "fr", "spamprotection_protectEntities", "Protéger les entités")
	slib.setLang("gprotect", "fr", "spamprotection_protectEntities_tooltip", "Cela protégera les entités contre le spawn spam.")

	slib.setLang("gprotect", "fr", "spawnrestriction_enabled", "Activé")
	slib.setLang("gprotect", "fr", "spawnrestriction_enabled_tooltip", "Activer le module réstriction contre les spawns?")
	slib.setLang("gprotect", "fr", "spawnrestriction_propSpawnPermission", "Permission pour spawn un props")
	slib.setLang("gprotect", "fr", "spawnrestriction_propSpawnPermission_tooltip", "Cela limitera totalement le spawn de props! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_SENTSpawnPermission", "Permission de spawn les entités")
	slib.setLang("gprotect", "fr", "spawnrestriction_SENTSpawnPermission_tooltip", "Cela limitera totalement le spawn d'entitées! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_SWEPSpawnPermission", "Permission pour spawn les Armes")
	slib.setLang("gprotect", "fr", "spawnrestriction_SWEPSpawnPermission_tooltip", "Cela limitera totalement le spawn d'arme! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_vehicleSpawnPermission", "Permission pour spawn les véhicules")
	slib.setLang("gprotect", "fr", "spawnrestriction_vehicleSpawnPermission_tooltip", "Cela limitera totalement le spawn de véhicules! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_NPCSpawnPermission", "Permission pour spawn de NPC")
	slib.setLang("gprotect", "fr", "spawnrestriction_NPCSpawnPermission_tooltip", "Cela limitera totalement le spawn de NPC! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_ragdollSpawnPermission", "permission pour spawn des RAGDOLL")
	slib.setLang("gprotect", "fr", "spawnrestriction_ragdollSpawnPermission_tooltip", "Cela limitera totalement le spawn de RAGDOLL! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_effectSpawnPermission", "Permission pour spawn des effets")
	slib.setLang("gprotect", "fr", "spawnrestriction_effectSpawnPermission_tooltip", "Cela limitera totalement le spawn d'effets! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedEntities", "Entitées bloqués")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedEntities_tooltip", "Placez les noms de classe d’entités qui ne devraient jamais être spawn ici!")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedEntitiesIsBlacklist", "Les classes bloquées sont une liste noire")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedEntitiesIsBlacklist_tooltip", "Si coché, il empêchera les classes dans la liste des classes bloqués de spawn, sinon vous pouvez spawn ces classes.")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedModels", "Modèles bloqués")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedModels_tooltip", "placer le model du props que vous voulez pas qui spawn et il ne pourrat plus être spawn par personne!")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedModelsisBlacklist", "Les modèles bloqués sont une liste noire")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedModelsisBlacklist_tooltip", "Si coché, il empêchera les models dans la liste noir de spawner")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedModelsVehicleBypass", "Générer des modèles bloqués par contournement de véhicule")
	slib.setLang("gprotect", "fr", "spawnrestriction_blockedModelsVehicleBypass_tooltip", "Si coché, les véhicules ignoreront la liste des modèles bloqués.")
	slib.setLang("gprotect", "fr", "spawnrestriction_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "spawnrestriction_bypassGroups_tooltip", "Ces groupes seront en mesure de contourner les entitées et les modèles bloqués.")
	slib.setLang("gprotect", "fr", "spawnrestriction_maxPropModelComplexity", "Complexité maximale du modèle d'hélice")
	slib.setLang("gprotect", "fr", "spawnrestriction_maxPropModelComplexity_tooltip", "Cela empêchera de générer des modèles avec des formes complexes, la valeur recommandée est 10. (0 = désactivé)")
	slib.setLang("gprotect", "fr", "spawnrestriction_maxModelSize", "Taille maximale du modèle")
	slib.setLang("gprotect", "fr", "spawnrestriction_maxModelSize_tooltip", "Si c’est au-dessus de 0, il supprimera les plus grands props juste après qu’ils soient spawner.")

	slib.setLang("gprotect", "fr", "toolgunsettings_enabled", "Activé")
	slib.setLang("gprotect", "fr", "toolgunsettings_enabled_tooltip", "Activer le module paramètres du toolsgun ?")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetWorld", "Peut cibler des entités mondiales")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetWorld_tooltip", "Cela signifie qu'ils peuvent cibler les entités et les props du de la map! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetPlayerOwned", "Peut cibler les entités détenues par le joueur")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetPlayerOwned_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props des joueurs! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetPlayerOwnedProps", "Peut cibler les accessoires appartenant au joueur")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetPlayerOwnedProps_tooltip", "Cela signifie qu'ils peuvent cibler les accessoires des joueurs ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetVehiclePermission", "Autorisation du véhicule cible")
	slib.setLang("gprotect", "fr", "toolgunsettings_targetVehiclePermission_tooltip", "Si des personnes font partie des groupes d'utilisateurs de cette liste, elles peuvent utiliser le pistolet à outils sur les véhicules !")

	slib.setLang("gprotect", "fr", "toolgunsettings_restrictTools", "Outils restreints")
	slib.setLang("gprotect", "fr", "toolgunsettings_restrictTools_tooltip", "Les outils ici ne seront pas utilisables par n’importe qui, sauf ceux dans l’option bypassGroups ci-dessous.")
	slib.setLang("gprotect", "fr", "toolgunsettings_groupToolRestrictions", "Réstriction des tools par groupe")
	slib.setLang("gprotect", "fr", "toolgunsettings_groupToolRestrictions_tooltip", "Configurer les restrictions d’outils par outil.")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassGroups_tooltip", "Les groupes ici contourneront les restrictions d'outils des listes ci-dessus !")
	slib.setLang("gprotect", "fr", "toolgunsettings_entityTargetability", "Cible des entités")
	slib.setLang("gprotect", "fr", "toolgunsettings_entityTargetability_tooltip", "Cette option permet de restreindre l'utilisation du toolsgun sur certaine entités!")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassGroups_tooltip", "Les groupes ici contourneront la liste de restriction d’outils d’en haut!")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassTargetabilityTools", "Contourner les outils de ciblage")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassTargetabilityTools_tooltip", "Les outils de cette liste contourneront les paramètres de ciblage !")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassTargetabilityGroups", "Ignorer les groupes de ciblage")
	slib.setLang("gprotect", "fr", "toolgunsettings_bypassTargetabilityGroups_tooltip", "Les groupes de cette liste contourneront les paramètres de ciblage !")
	slib.setLang("gprotect", "fr", "toolgunsettings_antiSpam", "Anti spam")
	slib.setLang("gprotect", "fr", "toolgunsettings_antiSpam_tooltip", "Ajoutez des outils ici et spécifiez combien de fois ils peuvent utiliser l'outil par seconde !")



	slib.setLang("gprotect", "fr", "physgunsettings_enabled", "Activé")
	slib.setLang("gprotect", "fr", "physgunsettings_enabled_tooltip", "Activer le module paramètres du physgun ?")
	slib.setLang("gprotect", "fr", "physgunsettings_targetWorld", "Peut cibler des entités mondiales")
	slib.setLang("gprotect", "fr", "physgunsettings_targetWorld_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props de la map! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "physgunsettings_targetPlayerOwned", "Peut cibler les entités détenues par le joueur")
	slib.setLang("gprotect", "fr", "physgunsettings_targetPlayerOwned_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props des joueurs! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "physgunsettings_targetPlayerOwnedProps", "Peut cibler les accessoires appartenant au joueur")
	slib.setLang("gprotect", "fr", "physgunsettings_targetPlayerOwnedProps_tooltip", "Cela signifie qu'ils peuvent cibler les accessoires des joueurs ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "physgunsettings_DisableReloadUnfreeze", "Désactiver le rechargement")
	slib.setLang("gprotect", "fr", "physgunsettings_DisableReloadUnfreeze_tooltip", "Empêche les joueurs de unfreeze leurs props en appuyant sur 'recharger' avec le physgun en main.")
	slib.setLang("gprotect", "fr", "physgunsettings_PickupVehiclePermission", "Permission de prendre les véhicules")
	slib.setLang("gprotect", "fr", "physgunsettings_PickupVehiclePermission_tooltip", "Si des personnes sont dans les groupes d’utilisateurs de cette liste, elles peuvent prendres les véhicules avec le physgun!")
	slib.setLang("gprotect", "fr", "physgunsettings_StopMotionOnDrop", "Stop motion on drop")
	slib.setLang("gprotect", "fr", "physgunsettings_StopMotionOnDrop_tooltip", "Cela permettra d’éviter prop-pushing / prop-killing.")
	slib.setLang("gprotect", "fr", "physgunsettings_blockMultiplePhysgunning", "Bloquer le physgunning multiple")
	slib.setLang("gprotect", "fr", "physgunsettings_blockMultiplePhysgunning_tooltip", "Cela bloquera une entité qui est physgunned d’être physgunned par quelqu’un d’autre!")
	slib.setLang("gprotect", "fr", "physgunsettings_maxDropObstructs", "Seuil d’obstruction maximale")
	slib.setLang("gprotect", "fr", "physgunsettings_maxDropObstructs_tooltip", "C’est le seuil du nombre d’obstructures des entités inscrites sur la liste noire jusqu’à ce qu’il déclenche!")
	slib.setLang("gprotect", "fr", "physgunsettings_maxDropObstructsAction", "Action maximale de déclenchement d’obstruction")
	slib.setLang("gprotect", "fr", "physgunsettings_maxDropObstructsAction_tooltip", "C’est la façon de menacer les déclencheurs (1 = mettre en fantôme, 2 = Freeze, 3 = Supprimer)")
	slib.setLang("gprotect", "fr", "physgunsettings_blockedEntities", "Entités bloquées")
	slib.setLang("gprotect", "fr", "physgunsettings_blockedEntities_tooltip", "Ajouter des entités dans cette liste et elle ne sera pas physgunable par toute personne qui n’est pas dans le groupe de contournement.")
	slib.setLang("gprotect", "fr", "physgunsettings_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "physgunsettings_bypassGroups_tooltip", "Ajouter des groupes d’utilisateurs dans cette liste pour contourner les entités bloquées, '*' signifie tout le monde!")

	slib.setLang("gprotect", "fr", "gravitygunsettings_enabled", "Activé")
	slib.setLang("gprotect", "fr", "gravitygunsettings_enabled_tooltip", "Activer le module de réglages du Gravity GUN?")
	slib.setLang("gprotect", "fr", "gravitygunsettings_targetWorld", "Peut cibler des entités mondiales")
	slib.setLang("gprotect", "fr", "gravitygunsettings_targetWorld_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props de la map! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "gravitygunsettings_targetPlayerOwned", "Peut cibler les entités détenues par les joueur")
	slib.setLang("gprotect", "fr", "gravitygunsettings_targetPlayerOwned_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props des joueurs! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "gravitygunsettings_targetPlayerOwnedProps", "Peut cibler les accessoires appartenant au joueur")
	slib.setLang("gprotect", "fr", "gravitygunsettings_targetPlayerOwnedProps_tooltip", "Cela signifie qu'ils peuvent cibler les accessoires des joueurs ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "gravitygunsettings_DisableGravityGunPunting", "Désactiver le lazer du clique droit")
	slib.setLang("gprotect", "fr", "gravitygunsettings_DisableGravityGunPunting_tooltip", "C'est le lazer du gravity gun.")
	slib.setLang("gprotect", "fr", "gravitygunsettings_blockedEntities", "Entités bloquées")
	slib.setLang("gprotect", "fr", "gravitygunsettings_blockedEntities_tooltip", "Ajouter des entités dans cette liste et il ne pourrat pas être pris avec le gravity-GUN par toute personne qui n’est pas dans le groupe de contournement.")
	slib.setLang("gprotect", "fr", "gravitygunsettings_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "gravitygunsettings_bypassGroups_tooltip", "Ajouter des groupes d’utilisateurs dans cette liste pour contourner les entités bloquées, '*' signifie tout le monde!")

	slib.setLang("gprotect", "fr", "canpropertysettings_enabled", "Activé")
	slib.setLang("gprotect", "fr", "canpropertysettings_enabled_tooltip", "Activer le module paramètres de la propriété?")
	slib.setLang("gprotect", "fr", "canpropertysettings_targetWorld", "Peut cibler des entités mondiales")
	slib.setLang("gprotect", "fr", "canpropertysettings_targetWorld_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props du monde! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "canpropertysettings_targetPlayerOwned", "Peut cibler les entités détenues par le joueur")
	slib.setLang("gprotect", "fr", "canpropertysettings_targetPlayerOwned_tooltip", "Cela signifie qu’ils peuvent cibler les entités et les props des joueurs! (Ajouter des groupes d’utilisateurs ici pour leur permettre, * signifie tout le monde!)")
	slib.setLang("gprotect", "fr", "canpropertysettings_targetPlayerOwnedProps", "Peut cibler les accessoires appartenant au joueur")
	slib.setLang("gprotect", "fr", "canpropertysettings_targetPlayerOwnedProps_tooltip", "Cela signifie qu'ils peuvent cibler les accessoires des joueurs ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "canpropertysettings_blockedProperties", "Propriétés bloquées")
	slib.setLang("gprotect", "fr", "canpropertysettings_blockedProperties_tooltip", "Ajouter des propriétés à cette liste")
	slib.setLang("gprotect", "fr", "canpropertysettings_blockedPropertiesisBlacklist", "Les propriétés bloquées sont inscrites sur la liste noire")
	slib.setLang("gprotect", "fr", "canpropertysettings_blockedPropertiesisBlacklist_tooltip", "Si coché, il empêchera les propriétées présente dans la liste noire d'être utilisée.")
	slib.setLang("gprotect", "fr", "canpropertysettings_blockedEntities", "Entités bloquées")
    slib.setLang("gprotect", "fr", "canpropertysettings_blockedEntities_tooltip", "Ajoutez des entités à cela et il ne sera pas possible de les cibler par quiconque sauf les personnes du groupe de contournement!")
	slib.setLang("gprotect", "fr", "canpropertysettings_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "canpropertysettings_bypassGroups_tooltip", "Les groupes ici contourneront la liste de restriction de propriété d’en haut!")

	slib.setLang("gprotect", "fr", "canusesettings_enabled", "Activé")
	slib.setLang("gprotect", "fr", "canusesettings_enabled_tooltip", "Activer le module de paramètres peut utiliser ?")
	slib.setLang("gprotect", "fr", "canusesettings_targetWorld", "Peut cibler des entités mondiales")
	slib.setLang("gprotect", "fr", "canusesettings_targetWorld_tooltip", "Cela signifie qu'ils peuvent cibler des entités mondiales ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "canusesettings_targetPlayerOwned", "Peut cibler des entités appartenant à des joueurs")
	slib.setLang("gprotect", "fr", "canusesettings_targetPlayerOwned_tooltip", "Cela signifie qu'ils peuvent cibler des entités de joueurs ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "canusesettings_targetPlayerOwnedProps", "Peut cibler les accessoires appartenant au joueur")
	slib.setLang("gprotect", "fr", "canusesettings_targetPlayerOwnedProps_tooltip", "Cela signifie qu'ils peuvent cibler les accessoires des joueurs ! (Ajoutez des groupes d'utilisateurs ici pour les autoriser, * signifie tout le monde !)")
	slib.setLang("gprotect", "fr", "canusesettings_blockedEntities", "Entités bloquées")
	slib.setLang("gprotect", "fr", "canusesettings_blockedEntities_tooltip", "Ajoutez des entités à cela et il ne pourra pas être utilisé par quiconque ne faisant pas partie du groupe de contournement.")
	slib.setLang("gprotect", "fr", "canusesettings_blockedEntitiesisBlacklist", "Les entités bloquées sont sur liste noire")
	slib.setLang("gprotect", "fr", "canusesettings_blockedEntitiesisBlacklist_tooltip", "Si coché, cela empêchera l'utilisation des entités de la liste, sinon vous ne pourrez utiliser que ces entités.")
	slib.setLang("gprotect", "fr", "canusesettings_bypassGroups", "Groupes de contournement")
	slib.setLang("gprotect", "fr", "canusesettings_bypassGroups_tooltip", "Ajoutez des groupes d'utilisateurs dans cette liste pour contourner les entités bloquées, '*' signifie tout le monde !")

	slib.setLang("gprotect", "fr", "advdupe2_enabled", "Activé")
	slib.setLang("gprotect", "fr", "advdupe2_enabled_tooltip", "Les détections devraient-elles en informer le personnel? NB: Cela peut être utilisé pour piss le personnel.")
	slib.setLang("gprotect", "fr", "advdupe2_notifyStaff", "Informer le personnel")
	slib.setLang("gprotect", "fr", "advdupe2_notifyStaff_tooltip", "Les détections devraient-elles en informer le personnel? NB: Cela peut être utilisé pour piss le personnel.")
	slib.setLang("gprotect", "fr", "advdupe2_PreventRopes", "prévient le spawn de corde")
	slib.setLang("gprotect", "fr", "advdupe2_PreventRopes_tooltip", "prévient les cordes de spawner! (1 = Prévenir le spawn, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "fr", "advdupe2_PreventScaling", "prévient la mise à l’échelle")
	slib.setLang("gprotect", "fr", "advdupe2_PreventScaling_tooltip", "Empêcher les props haut trop grand de spawner. (1 = Prévenir le spawn, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "fr", "advdupe2_PreventNoGravity", "Prévenir l’aucune gravité")
	slib.setLang("gprotect", "fr", "advdupe2_PreventNoGravity_tooltip", "Prévenir les props qui spawn sans gravité. (1 = Prévenir le spawn, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "fr", "advdupe2_PreventTrail", "Empêcher les traînées")
	slib.setLang("gprotect", "fr", "advdupe2_PreventTrail_tooltip", "Empêcher les accessoires de frai avec des sentiers. (1 = empêcher le frai, 2 = frayer mais réparer)")
	slib.setLang("gprotect", "fr", "advdupe2_PreventUnreasonableValues", "Empêcher les valeurs déraisonnables")
	slib.setLang("gprotect", "fr", "advdupe2_PreventUnreasonableValues_tooltip", "Empêcher les entités avec des valeurs déraisonnables, c'est-à-dire la position et/ou les angles.")	
	slib.setLang("gprotect", "fr", "advdupe2_PreventUnfreezeAll", "Prévenir lors d'un unfreeze général")
	slib.setLang("gprotect", "fr", "advdupe2_PreventUnfreezeAll_tooltip", "préviens les gens lorsqu'il unfreeze tous les props. (1 = Prévenir le spawn, 2 = Spawn But Fix)")
	slib.setLang("gprotect", "fr", "advdupe2_BlacklistedCollisionGroups", "Groupes de collision sur liste noire")
	slib.setLang("gprotect", "fr", "advdupe2_BlacklistedCollisionGroups_tooltip", "Cela protège contre les props que vous ne pouvez pas cibler. NB:Les valeurs doivent être collision ENUMs")
	slib.setLang("gprotect", "fr", "advdupe2_WhitelistedConstraints", "Contraintes sur la liste blanche")
	slib.setLang("gprotect", "fr", "advdupe2_WhitelistedConstraints_tooltip", "Il s’agit d’éviter toute contrainte indésirable d’être spawn.")
	slib.setLang("gprotect", "fr", "advdupe2_DelayBetweenUse", "Délai entre les utilisations")
	slib.setLang("gprotect", "fr", "advdupe2_DelayBetweenUse_tooltip", "Cela empêchera les gens de spammer l'outil, évitant ainsi les décalages. (0 = désactivé)")

	slib.setLang("gprotect", "fr", "miscs_enabled", "Activé")
	slib.setLang("gprotect", "fr", "miscs_enabled_tooltip", "Activer le module divers?")
	slib.setLang("gprotect", "fr", "miscs_ClearDecals", "Minuterie du Clear decals")
	slib.setLang("gprotect", "fr", "miscs_ClearDecals_tooltip", "Minuterie en secondes qui effacera les decals pour tous les joueurs sur une minuterie :)")
	slib.setLang("gprotect", "fr", "miscs_blacklistedFadingDoorMats_punishment", "Paillassons décolorés sur liste noire de punition")
	slib.setLang("gprotect", "fr", "miscs_blacklistedFadingDoorMats_punishment_tooltip", "Int cela punira les gens pour avoir essayé d'utiliser des fading door sur liste noire (0 = rien, 1 = notifier, 2 = kick, 3 = ban).")
	slib.setLang("gprotect", "fr", "miscs_blacklistedFadingDoorMats", "fading door sur liste noire")
	slib.setLang("gprotect", "fr", "miscs_blacklistedFadingDoorMats_tooltip", "Ajoutez de mauvais matériaux dans cette liste, 'pp/copy' et 'dev/upscale' par exemple.")	
	slib.setLang("gprotect", "fr", "miscs_NoBlackoutGlitch", "Prévenir l’exploi blackout")
	slib.setLang("gprotect", "fr", "miscs_NoBlackoutGlitch_tooltip", "Int cela permettra d’empêcher l’exploit 'pp/copy'(1 = Prévenir, 2 = kick, 3 = ban).")
	slib.setLang("gprotect", "fr", "miscs_FadingDoorLag", "Prévenir les lags du fading doors")
	slib.setLang("gprotect", "fr", "miscs_FadingDoorLag_tooltip", "Cela empêchera les gens de crash le serveur avec l'outil fading door.")
	slib.setLang("gprotect", "fr", "miscs_DisableMotion", "Désactiver le mouvement")
	slib.setLang("gprotect", "fr", "miscs_DisableMotion_tooltip", "Cela désactivera la requête pour toutes les entités inscrites sur la liste noire.")
	slib.setLang("gprotect", "fr", "miscs_DisableMotion", "Désactiver le mouvement")
	slib.setLang("gprotect", "fr", "miscs_DisableMotion_tooltip", "Cela désactivera le mouvement pour toutes les entités sur liste noire.")
	slib.setLang("gprotect", "fr", "miscs_DisableMotionEntities", "Désactiver les entités de mouvement")
	slib.setLang("gprotect", "fr", "miscs_DisableMotionEntities_tooltip", "Les entités de cette liste ne peuvent pas être dégelées.")
	slib.setLang("gprotect", "fr", "miscs_freezeOnSpawn", "Geler au frai")
	slib.setLang("gprotect", "fr", "miscs_freezeOnSpawn_tooltip", "Cela permettra de freeze les porps lors du spawn")
	slib.setLang("gprotect", "fr", "miscs_precisionMoveFix", "Empêcher les abus de mouvement de précision")
	slib.setLang("gprotect", "fr", "miscs_precisionMoveFix_tooltip", "Empêche le mode de déplacement d'être abusé, pourrait être utilisé pour contourner l'anti-obscurcissement et autres.")	
	slib.setLang("gprotect", "fr", "miscs_preventFadingDoorAbuse", "Prévenir l’abus du fading door")
	slib.setLang("gprotect", "fr", "miscs_preventFadingDoorAbuse_tooltip", "Cela permettra d’éviter d’obscurcir les gens avec le fading door")
	slib.setLang("gprotect", "fr", "miscs_preventSpawnNearbyPlayer", "Prévient le joueur à proximité du spawn")
	slib.setLang("gprotect", "fr", "miscs_preventSpawnNearbyPlayer_tooltip", "Si quelqu’un est plus proche de la position de spawn que de cette valeur, il ne spawn pas (0 Désactivé)")
	slib.setLang("gprotect", "fr", "miscs_DRPEntForceOwnership", "Forcer la propriété sur les entités DarkRP")
	slib.setLang("gprotect", "fr", "miscs_DRPEntForceOwnership_tooltip", "Cela forcera la propriété d’entitées achetés dans le F4")
	slib.setLang("gprotect", "fr", "miscs_DRPMaxObstructsOnPurchaseEnts", "Max obstrue à l'achat pour DarkRP Ents")
	slib.setLang("gprotect", "fr", "miscs_DRPMaxObstructsOnPurchaseEnts_tooltip", "Cela empêchera de générer beaucoup d'entités DRP les unes à l'intérieur des autres !")
	slib.setLang("gprotect", "fr", "miscs_DRPObstructsFilter", "Max obstrue le filtre des entités DarkRP")
	slib.setLang("gprotect", "fr", "miscs_DRPObstructsFilter_tooltip", "C'est le filtre pour le maximum d'obstructions (1 = Entités DRP, 2 = Props)")
end

slib.setLang("gprotect", "fr", "insufficient-permission", "Vous n'avez pas le privilège de le faire!")]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/languages/sh_german.lua",[=[
if SERVER then
	slib.setLang("gprotect", "de", "colliding-too-much", "%s's Entities kollidieren zu sehr!")
	slib.setLang("gprotect", "de", "too-many-obstructs", "%s's Entity blockiert zu viele schlechte Entities!")
	slib.setLang("gprotect", "de", "blacklisted-multiple", "Du hast %s Modelle erfolgreich zu den blockieren Modellen hinzugefügt!")
	slib.setLang("gprotect", "de", "unblacklisted-multiple", "Du hast %s Modelle erfolgreich von den blockierten Modellen entfernt!")
	slib.setLang("gprotect", "de", "blacklisted-multiple-ent", "Du hast %s Entities erfolgreich zur Blacklist hinzugefügt!")
	slib.setLang("gprotect", "de", "unblacklisted-multiple-ent", "Du hast %s Entities erfolgreich von der Blacklist entfernt!")
	slib.setLang("gprotect", "de", "added-blacklist", "Du hast %s erfolgreich zu den blockieren Modellen hinzugefügt!")
	slib.setLang("gprotect", "de", "removed-blacklist", "Du hast %s erfolgreich von den blockierten Modellen entfernt")
	slib.setLang("gprotect", "de", "added-blacklist-ent", "Du hast %s erfolgreich zur Entity-Blacklist hinzugefügt!")
	slib.setLang("gprotect", "de", "removed-blacklist-ent", "Du hast %s erfolgreich von der Entity-Blacklist entfernt!")
	slib.setLang("gprotect", "de", "attempted-unfreeze-all", "%s hat versucht, alles nach dem Spawn einer Duplikation zu entfrieren!")
	slib.setLang("gprotect", "de", "attempted-upscaled-ent", "%s hat versucht, ein hochskaliertes Entity mit Adv Dupe 2 zu spawnen!")
	slib.setLang("gprotect", "de", "attempted-rope-spawning", "%s hat versucht, Seile mit Adv Dupe 2 zu spawnen!")
	slib.setLang("gprotect", "de", "attempted-no-gravity", "%s hat versucht, Entities ohne Schwerkraft mit Adv Dupe 2 zu spawnen!")

	slib.setLang("gprotect", "de", "model-restricted", "Die Nutzung dieses Modells wurde beschränkt!")
	slib.setLang("gprotect", "de", "classname-restricted", "Die Nutzung dieser Entity-Klasse wurde beschränkt!")
	slib.setLang("gprotect", "de", "attempted-blackout", "%s hat versucht, den Blackout-Exploit zu nutzen!")
	slib.setLang("gprotect", "de", "spam-spawning", "%s versucht, Entities/Props zu spammen.")

	slib.setLang("gprotect", "de", "too-complex-model", "Dieses Modell wurde eingeschränkt, es ist zu komplex!")
	slib.setLang("gprotect", "de", "too-big-prop", "Dein Prop ist zu groß, desshalb haben wir es entfernt!")
	slib.setLang("gprotect", "de", "successfull-fpp-blockedmodels", "Du hast die blockierten Modelle erfolgreich von FPP nach gProtect übertragen!")
	slib.setLang("gprotect", "de", "successfull-fpp-grouptools", "Du hast die Gruppentools erfolgreich von FPP nach gProtect übertragen!")
	slib.setLang("gprotect", "de", "unsuccessfull-transfer", "Es scheint so als gäbe es ein Problem mit der Datenübertragung! (MySQL wird nicht unterstützt)")

	slib.setLang("gprotect", "de", "you-ghosted-props", "Du hast %s's Props geghostet")
	slib.setLang("gprotect", "de", "you-frozen-props", "Du hast %s's Props eingefroren!")
	slib.setLang("gprotect", "de", "you-removed-props", "Du hast %s's Props entfernt!")

	slib.setLang("gprotect", "de", "props-ghosted", "Deine Props wurden geghostet!")
	slib.setLang("gprotect", "de", "props-frozen", "Deine Props wurden eingefroren!")
	slib.setLang("gprotect", "de", "props-removed", "Deine Props wurden entfernt!")

	slib.setLang("gprotect", "de", "everyones-props-ghosted", "Jemand hat alle Props gehostet!")
	slib.setLang("gprotect", "de", "everyones-props-frozen", "Jemand hat alle Props eingefroren")
	slib.setLang("gprotect", "de", "disconnected-ents-removed", "Du hast alle Entities von getrennten Spielern etnfernt!")

	slib.setLang("gprotect", "de", "insufficient-permission", "Du hast nicht die Berechtigung, dies zu tun!")
	slib.setLang("gprotect", "de", "spawn-to-close", "Dein Prop kann nicht in jemanden gespawnt werden!")
	slib.setLang("gprotect", "de", "entity-ghosted", "Dein Entitiy wurde gehostet!")
elseif CLIENT then
	slib.setLang("gprotect", "de", "title", "gProtect - Einstellungen")
	slib.setLang("gprotect", "de", "buddies-title", "gProtect - Freunde")

	slib.setLang("gprotect", "de", "world", "Welt")
	slib.setLang("gprotect", "de", "disconnected", "Getrennt")
	slib.setLang("gprotect", "de", "toolgun-name", "Blacklist Props")
	slib.setLang("gprotect", "de", "toolgun-desc", "Verwalte blockierte Modelle")
	slib.setLang("gprotect", "de", "toolgun-leftclick", "Füge zu blockierten Modellen hinzu")
	slib.setLang("gprotect", "de", "toolgun-rightclick", "Entferne von blockieren Modellen")
	slib.setLang("gprotect", "de", "toolgun-help", "Schieße auf ein Prop mit dem Werkzeug")
	slib.setLang("gprotect", "de", "remove-on-blacklist", "Entferne prop auf der Blacklist")
	slib.setLang("gprotect", "de", "player-list", "Spielerliste")

	slib.setLang("gprotect", "de", "toolgun", "Toolgun")
	slib.setLang("gprotect", "de", "physgun", "Physgun")
	slib.setLang("gprotect", "de", "gravity-gun", "Gravity Gun")
	slib.setLang("gprotect", "de", "canproperty", "Kann-Eigenschaft")

	slib.setLang("gprotect", "de", "add-blocked-models", "Füge zu blockierten Modellen hinzu")
	slib.setLang("gprotect", "de", "remove-blocked-models", "Entferne von blockierten Modellen")

	slib.setLang("gprotect", "de", "add-blacklisted-ents", "Füge zur Entity-Blacklist hinzu")
	slib.setLang("gprotect", "de", "remove-blacklisted-ents", "Entferne von Entity-Blacklist")
	slib.setLang("gprotect", "de", "copy-clipboard", "In Zwischenablage kopieren")

	slib.setLang("gprotect", "de", "general", "Allgemeines")
	slib.setLang("gprotect", "de", "ghosting", "Ghosting")
	slib.setLang("gprotect", "de", "damage", "Schaden")
	slib.setLang("gprotect", "de", "anticollide", "Anti Kollision")
	slib.setLang("gprotect", "de", "spamprotection", "Spam Schutz")
	slib.setLang("gprotect", "de", "spawnrestriction", "Spawn Beschränkung")
	slib.setLang("gprotect", "de", "toolgunsettings", "Toolgun Einstellungen")
	slib.setLang("gprotect", "de", "physgunsettings", "Physgun Einstellungen")
	slib.setLang("gprotect", "de", "gravitygunsettings", "Gravgun Einstellungen")
	slib.setLang("gprotect", "de", "canpropertysettings", "Kann-Eigenschaft Einstellungen")
	slib.setLang("gprotect", "de", "advdupe2", "Adv Dupe 2")
	slib.setLang("gprotect", "de", "miscs", "Sonstiges")

	slib.setLang("gprotect", "de", "ghost-props", "Props ghosten")
	slib.setLang("gprotect", "de", "remove-props", "Props entfernen")
	slib.setLang("gprotect", "de", "freeze-props", "Props einfrieren")
	slib.setLang("gprotect", "de", "highlight-ents", "Markiere Entities")
	slib.setLang("gprotect", "de", "unhighlight-ents", "Demarkiere Entities")

	slib.setLang("gprotect", "de", "ghost-everyones-props", "Ghoste alle Props")
	slib.setLang("gprotect", "de", "freeze-everyones-props", "Friere alle Props ein")
	slib.setLang("gprotect", "de", "remove-disconnected-props", "Entferne Props von getrennten Spielern")

	slib.setLang("gprotect", "de", "general_remDiscPlyEnt", "Entferne Entities von getrennten Spielern")
	slib.setLang("gprotect", "de", "general_remDiscPlyEnt_tooltip", "Dies entfernt Entities von getrennten Spielern (deaktiviert falls -1.)")
	slib.setLang("gprotect", "de", "general_blacklist", "Blacklist")
	slib.setLang("gprotect", "de", "general_blacklist_tooltip", "Hier werden Klassennamen hinzugefügt, welche von allen Modulen beschützt werden.")
	slib.setLang("gprotect", "de", "general_protectedFrozenEnts", "Geschützte eingefrorene Entities")
	slib.setLang("gprotect", "de", "general_protectedFrozenEnts_tooltip", "Dies ist eine Liste von Entities, die im eingefrorenen Zustand geschützt werden.")
	slib.setLang("gprotect", "de", "general_protectedFrozenGroup", "Geschützte eingefrorene Gruppe")
	slib.setLang("gprotect", "de", "general_protectedFrozenGroup_tooltip", "Diese Kollisionsgruppe wird eingefrorenen Entities zugewiesen.")

	slib.setLang("gprotect", "de", "ghosting_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "ghosting_enabled_tooltip", "Aktiviere das Ghosting-Modul?")
	slib.setLang("gprotect", "de", "ghosting_ghostColor", "Ghosting Farbe")
	slib.setLang("gprotect", "de", "ghosting_ghostColor_tooltip", "Wähle eine Farbe für geghostete Entities")
	slib.setLang("gprotect", "de", "ghosting_antiObscuring", "Anti-Obscuring")
	slib.setLang("gprotect", "de", "ghosting_antiObscuring_tooltip", "Dies verhindert, dass Props entfroren werden, während sie in anderen Objekten stecken. Füg einfach Entities ein, welche nicht verdeckt werden sollen!")
	slib.setLang("gprotect", "de", "ghosting_onPhysgun", "Ghost bei Physgun?")
	slib.setLang("gprotect", "de", "ghosting_onPhysgun_tooltip", "Dies ghostet Entities, welche von der Physgun gehalten werden.")
	slib.setLang("gprotect", "de", "ghosting_useBlacklist", "Verwende Blacklist")
	slib.setLang("gprotect", "de", "ghosting_useBlacklist_tooltip", "Diese Option ghostet Gegenstände auf der Blacklist, falls das Modul aktiv ist.")
	slib.setLang("gprotect", "de", "ghosting_entities", "Entities")
	slib.setLang("gprotect", "de", "ghosting_entities_tooltip", "Klassennamen in dieser Liste werden geghostet. Dies verändert nicht die Blacklist von anderen Modulen.")

	slib.setLang("gprotect", "de", "damage_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "damage_enabled_tooltip", "Aktiviere das Schadens-Modul?")
	slib.setLang("gprotect", "de", "damage_useBlacklist", "Verwende Blacklist")
	slib.setLang("gprotect", "de", "damage_useBlacklist_tooltip", "Diese Option betrachtet die allgemeine Blacklist als eine Entity Blacklist in diesem Modul!")
	slib.setLang("gprotect", "de", "damage_entities", "Entitiy Blacklist")
	slib.setLang("gprotect", "de", "damage_entities_tooltip", "Klassennamen in dieser Liste werden keinen Schaden zufügen, wenn Deaktiviere Schaden aktiv ist, dies modifiziert nicht die Blacklist, die durch andere Module verwendet wird.")
	slib.setLang("gprotect", "de", "damage_blacklistedEntPlayerDamage", "Deaktiviere Schaden von Entities auf der Blacklist")
	slib.setLang("gprotect", "de", "damage_blacklistedEntPlayerDamage_tooltip", "Wenn dies aktiviert ist, dann bekommen Spieler keinen Schaden von Entities, welche auf der Blacklist stehen.")
	slib.setLang("gprotect", "de", "damage_vehiclePlayerDamage", "Deaktiviere Fahrzeugschaden")
	slib.setLang("gprotect", "de", "damage_vehiclePlayerDamage_tooltip", "Wenn dies aktiviert ist, dann bekommen Spieler keinen Schaden von Fahrzeugen.")
	slib.setLang("gprotect", "de", "damage_worldPlayerDamage", "Deaktivierte Weltschaden")
	slib.setLang("gprotect", "de", "damage_worldPlayerDamage_tooltip", "Wenn dies aktiviert ist, dann bekommen Spieler keinen Schaden von Entities, die auf der Blacklist stehen.")
	slib.setLang("gprotect", "de", "damage_immortalEntities", "Unsterbliche Entities")
	slib.setLang("gprotect", "de", "damage_immortalEntities_tooltip", "Klassennamen in dieser Liste werden keinen Schaden nehmen, es sei denn, der Spieler ist in einer Ausnahmegruppe!")
	slib.setLang("gprotect", "de", "damage_bypassGroups", "Ausnahme Gruppen")
	slib.setLang("gprotect", "de", "damage_bypassGroups_tooltip", "Füge Gruppen in dieser Liste hinzu, welche die Schadensbeschränkung umgehen. '*' heißt alle!")
	slib.setLang("gprotect", "de", "damage_canDamageWorldEntities", "Kann Welt-Entities schaden")
	slib.setLang("gprotect", "de", "damage_canDamageWorldEntities_tooltip", "Gruppen in dieser Liste können Welt-Entities Schaden zufügen. '*' heißt alle!")

	slib.setLang("gprotect", "de", "anticollide_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "anticollide_enabled_tooltip", "Aktiviere das Anti-Kollisions Modul?")
	slib.setLang("gprotect", "de", "anticollide_notifyStaff", "Benachrichtige Teammitglieder")
	slib.setLang("gprotect", "de", "anticollide_notifyStaff_tooltip", "Sollen Erkennungen Teammitglieder benachrichtigen? NB: Dies kann verwendet werden, um Teammitglieder zu nerven.")
	slib.setLang("gprotect", "de", "anticollide_protectDarkRPEntities", "Schütze DarkRP Entities")
	slib.setLang("gprotect", "de", "anticollide_protectDarkRPEntities_tooltip", "Sollen wir DarkRP-Entities schützen? (0 = Deaktiviert, 1 = Ghost, 2 = Einfrieren, 3 = Entfernen, 4 = Entfernen & Erstattung)")
	slib.setLang("gprotect", "de", "anticollide_DRPentitiesThreshold", "DRP Entities Schwelle")
	slib.setLang("gprotect", "de", "anticollide_DRPentitiesThreshold_tooltip", "Wie viele Kollisionen kann ein DRP Entity innerhalb einer Sekunde haben, bevor das System ausgelöst wird?")
	slib.setLang("gprotect", "de", "anticollide_DRPentitiesException", "DRP Entities Ausnahme")
	slib.setLang("gprotect", "de", "anticollide_DRPentitiesException_tooltip", "Welche Kollisionen sollen wir ignorieren? (0 = Keine, 1 = Unterschiedliche Besitzer, 2 = Kein Besitzer)")
	slib.setLang("gprotect", "de", "anticollide_protectSpawnedEntities", "Schütze gespawnte Entities")
	slib.setLang("gprotect", "de", "anticollide_protectSpawnedEntities_tooltip", "Sollen wir gespawnte Entities schützen? (0 = Deaktiviert, 1 = Ghost, 2 = Einfrieren, 3 = Entfernen")
	slib.setLang("gprotect", "de", "anticollide_entitiesThreshold", "Gespawnte Entities Schwelle")
	slib.setLang("gprotect", "de", "anticollide_entitiesThreshold_tooltip", "Wie viele Kollisionen kann ein Entity innerhalb einer Sekunde haben, bevor das System ausgelöst wird?")
	slib.setLang("gprotect", "de", "anticollide_entitiesException", "Gespawnte Entities Ausnahme")
	slib.setLang("gprotect", "de", "anticollide_entitiesException_tooltip", "Welche Kollisionen sollen wir ignorieren? (0 = Keine, 1 = Unterschiedliche Besitzer, 2 = Kein Besitzer)")
	slib.setLang("gprotect", "de", "anticollide_protectSpawnedProps", "Schütze gespawnte Props")
	slib.setLang("gprotect", "de", "anticollide_protectSpawnedProps_tooltip", "Sollen wir gespawnte Props schützen? (0 = Deaktiviert, 1 = Ghost, 2 = Einfrieren, 3 = Entfernen")
	slib.setLang("gprotect", "de", "anticollide_propsThreshold", "Gespawnte Props Schwelle")
	slib.setLang("gprotect", "de", "anticollide_propsThreshold_tooltip", "Wie viele Kollisionen kann ein Prop innerhalb einer Sekunde haben, bevor das System ausgelöst wird?")
	slib.setLang("gprotect", "de", "anticollide_propsException", "Gespawnte Props Ausnahme")
	slib.setLang("gprotect", "de", "anticollide_propsException_tooltip", "Welche Kollisionen sollen wir ignorieren? (0 = Keine, 1 = Unterschiedliche Besitzer, 2 = Kein Besitzer)")
	slib.setLang("gprotect", "de", "anticollide_useBlacklist", "Verwende Blacklist")
	slib.setLang("gprotect", "de", "anticollide_useBlacklist_tooltip", "Entities auf der Blacklist werden geghostet falls diese zu sehr kollidieren und dies aktiviert ist.")
	slib.setLang("gprotect", "de", "anticollide_ghostEntities", "Entities")
	slib.setLang("gprotect", "de", "anticollide_ghostEntities_tooltip", "Klassennamen in dieser Liste werden geghostet, falls diese zu sehr kollidieren.")

	slib.setLang("gprotect", "de", "spamprotection_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "spamprotection_enabled_tooltip", "Aktiviere das Spamschutz Modul?")
	slib.setLang("gprotect", "de", "spamprotection_threshold", "Schwelle")
	slib.setLang("gprotect", "de", "spamprotection_threshold_tooltip", "Wenn du so viele Props gleichzeitig spawnst, dann greift das System ein, es sei denn, die unten definierte Verzögerung ist abgelaufen.")
	slib.setLang("gprotect", "de", "spamprotection_delay", "Verzögerung")
	slib.setLang("gprotect", "de", "spamprotection_delay_tooltip", "Dieser Timer löscht die obere Schwelle.")
	slib.setLang("gprotect", "de", "spamprotection_action", "Bestrafung")
	slib.setLang("gprotect", "de", "spamprotection_action_tooltip", "Dies entscheidet, wie mit Spammern umgegangen werden soll! (1 = Verweigere Spawn, 2 = Entity/Prop ghosten)")
	slib.setLang("gprotect", "de", "spamprotection_notifyStaff", "Benachrichtige Teammitglieder")
	slib.setLang("gprotect", "de", "spamprotection_notifyStaff_tooltip", "Sollen Erkennungen Teammitglieder benachrichtigen? NB: Dies kann verwendet werden, um Teammitglieder zu nerven.")
	slib.setLang("gprotect", "de", "spamprotection_protectProps", "Schütze Props")
	slib.setLang("gprotect", "de", "spamprotection_protectProps_tooltip", "Dies schützt Props vor Spam.")
	slib.setLang("gprotect", "de", "spamprotection_protectEntities", "Schütze Entities")
	slib.setLang("gprotect", "de", "spamprotection_protectEntities_tooltip", "Dies schützt Entities vor Spam")

	slib.setLang("gprotect", "de", "spawnrestriction_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "spawnrestriction_enabled_tooltip", "Aktiviere das Spawn-EinschränkungsModul?")
	slib.setLang("gprotect", "de", "spawnrestriction_propSpawnPermission", "Prop Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_propSpawnPermission_tooltip", "Dies schränkt das Spawnen von Props vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_SENTSpawnPermission", "SENT Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_SENTSpawnPermission_tooltip", "Dies schränkt das Spawnen von SENTs vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_SWEPSpawnPermission", "SWEP Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_SWEPSpawnPermission_tooltip", "Dies schränkt das Spawnen von SWEPs vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_vehicleSpawnPermission", "Fahrzeug Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_vehicleSpawnPermission_tooltip", "Dies schränkt das Spawnen von Fahrzeugen vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_NPCSpawnPermission", "NPC Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_NPCSpawnPermission_tooltip", "Dies schränkt das Spawnen von NPCs vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_ragdollSpawnPermission", "Ragdoll Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_ragdollSpawnPermission_tooltip", "Dies schränkt das Spawnen von Ragdolls vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_effectSpawnPermission", "Effekte Spawnberechtigungen")
	slib.setLang("gprotect", "de", "spawnrestriction_effectSpawnPermission_tooltip", "Dies schränkt das Spawnen von Effekten vollständig ein! (Füge Nutzergruppen hier hinzu, um diese zu erlauben, * bedeutet alle!)")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedEntities", "Blockierte SENTs")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedEntities_tooltip", "Platziere hier Klassennamen von Entities, welche nie gespawnt werden sollen!")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedEntitiesIsBlacklist", "Blockierte Klassen sind Blacklist")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedEntitiesIsBlacklist_tooltip", "Falls aktiviert, dann werden Klassen in der Liste blockiert, ansonsten kannst du nur diese Klassen spawnen.")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedModels", "Blockierte Modelle")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedModels_tooltip", "Platziere Modellnamen, damit Props mit diesem Modellnamen nicht spawnen!")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedModelsisBlacklist", "Blockierte Modelle sind Blacklist")
	slib.setLang("gprotect", "de", "spawnrestriction_blockedModelsisBlacklist_tooltip", "Falls aktiviert, dann werden Modelle in dieser Liste blockiert, ansonsten kannst du nur diese Modelle spawnen.")
	slib.setLang("gprotect", "de", "spawnrestriction_bypassGroups", "Ausnahme Gruppen")
	slib.setLang("gprotect", "de", "spawnrestriction_bypassGroups_tooltip", "Diese Gruppen können blockierte SENTs und Modelle umgehen.")
	slib.setLang("gprotect", "de", "spawnrestriction_maxModelSize", "Maximale Modellgröße")
	slib.setLang("gprotect", "de", "spawnrestriction_maxModelSize_tooltip", "Falls dies größer 0 ist, entfernt es größere Props direkt nach dem Spawn.")

	slib.setLang("gprotect", "de", "toolgunsettings_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "toolgunsettings_enabled_tooltip", "Aktiviere das Werkzeug-Einstellungsmodul?")
	slib.setLang("gprotect", "de", "toolgunsettings_targetWorld", "Kann Weltentities anvisieren")
	slib.setLang("gprotect", "de", "toolgunsettings_targetWorld_tooltip", "Dies bedeutet, dass sie Weltentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "toolgunsettings_targetPlayerOwned", "Kann Spielerentities anvisieren")
	slib.setLang("gprotect", "de", "toolgunsettings_targetPlayerOwned_tooltip", "Dies bedeutet, dass sie Spielerentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "toolgunsettings_restrictTools", "Eingeschränkte Werkzeuge")
	slib.setLang("gprotect", "de", "toolgunsettings_restrictTools_tooltip", "Die Werkzeuge hier können von niemanden außer den Ausnahmegruppen benutzt werden.")
	slib.setLang("gprotect", "de", "toolgunsettings_groupToolRestrictions", "Gruppen Werkzeugeinschränkungen")
	slib.setLang("gprotect", "de", "toolgunsettings_groupToolRestrictions_tooltip", "Konfiguriere Werkzeugbeschränkungen nach Werkzeug")
	slib.setLang("gprotect", "de", "toolgunsettings_entityTargetability", "Entity Anvisierbarkeit")
	slib.setLang("gprotect", "de", "toolgunsettings_entityTargetability_tooltip", "Dies ist nützlich, wenn z.B Spieler die Toolgun nur auf ihre eigenen Props anwenden können!")
	slib.setLang("gprotect", "de", "toolgunsettings_bypassGroups", "Ausnahme Gruppen")
	slib.setLang("gprotect", "de", "toolgunsettings_bypassGroups_tooltip", "Gruppen in dieser Liste umgehen die Wekzeugbeschränkungsliste von oben!")

	slib.setLang("gprotect", "de", "physgunsettings_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "physgunsettings_enabled_tooltip", "Aktiviere das Physgun Einstellungsmodul?")
	slib.setLang("gprotect", "de", "physgunsettings_targetWorld", "Kann Welt-Entities anvisieren")
	slib.setLang("gprotect", "de", "physgunsettings_targetWorld_tooltip", "Dies bedeutet, dass sie Weltentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "physgunsettings_targetPlayerOwned", "Kann Spielerentities anvisieren")
	slib.setLang("gprotect", "de", "physgunsettings_targetPlayerOwned_tooltip", "Dies bedeutet, dass sie Spielerentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "physgunsettings_DisableReloadUnfreeze", "Deaktiviere Nachladen-Entfrieren")
	slib.setLang("gprotect", "de", "physgunsettings_DisableReloadUnfreeze_tooltip", "Dies verhindert, dass Personen Props mit Nachladen entfrieren.")
	slib.setLang("gprotect", "de", "physgunsettings_PickupVehiclePermission", "Fahrzeug aufheben Berechtigung")
	slib.setLang("gprotect", "de", "physgunsettings_PickupVehiclePermission_tooltip", "Personen in diesen Gruppen können Fahrzeuge aufheben!")
	slib.setLang("gprotect", "de", "physgunsettings_StopMotionOnDrop", "Stoppe Bewegung beim Fallenlassen")
	slib.setLang("gprotect", "de", "physgunsettings_StopMotionOnDrop_tooltip", "Dies verhindert Proppushing/Propkilling.")
	slib.setLang("gprotect", "de", "physgunsettings_blockMultiplePhysgunning", "Blockiere mehrfaches Physgunnen")
	slib.setLang("gprotect", "de", "physgunsettings_blockMultiplePhysgunning_tooltip", "Dies verhindert, dass jemand ein Entity physgunnt, welches bereits gephysgunnt wird!")
	slib.setLang("gprotect", "de", "physgunsettings_maxDropObstructs", "Maximale Blockierschwelle")
	slib.setLang("gprotect", "de", "physgunsettings_maxDropObstructs_tooltip", "Dies ist die Schwelle von wie vielen Blockierungen von Entities, welche auf der Blacklist stehen, bis das System ausgelöst wird!")
	slib.setLang("gprotect", "de", "physgunsettings_maxDropObstructsAction", "Maximale Blockierschwelle Auslösaktion")
	slib.setLang("gprotect", "de", "physgunsettings_maxDropObstructsAction_tooltip", "Dies ist wie wir mit Auslösungen umgehen (1 = Ghost, 2 = Einfrieren, 3 = Entfernen)")
	slib.setLang("gprotect", "de", "physgunsettings_blockedEntities", "Blockierte Entities")
	slib.setLang("gprotect", "de", "physgunsettings_blockedEntities_tooltip", "Füge hier Entities hinzu und sie werden von niemanden, der nicht in einer Ausnahmegruppe ist, gephysgunnt werden können.")
	slib.setLang("gprotect", "de", "physgunsettings_bypassGroups", "Ausnahme Gruppen")
	slib.setLang("gprotect", "de", "physgunsettings_bypassGroups_tooltip", "Füge Nutzergruppen in dieser Liste hinzu, damit diese die blockierten Entities umgehen, '*' bedeutet alle!")

	slib.setLang("gprotect", "de", "gravitygunsettings_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "gravitygunsettings_enabled_tooltip", "Aktiviere das Gravity Gun Einstellungsmodul?")
	slib.setLang("gprotect", "de", "gravitygunsettings_targetWorld", "Kann Welt-Entities anvisieren")
	slib.setLang("gprotect", "de", "gravitygunsettings_targetWorld_tooltip", "Dies bedeutet, dass sie Weltentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "gravitygunsettings_targetPlayerOwned", "Kann Spielerentities anvisieren")
	slib.setLang("gprotect", "de", "gravitygunsettings_targetPlayerOwned_tooltip", "Dies bedeutet, dass sie Spielerentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "gravitygunsettings_DisableGravityGunPunting", "Deaktiviere Gravity Gun Werfen")
	slib.setLang("gprotect", "de", "gravitygunsettings_DisableGravityGunPunting_tooltip", "Dies ist die Wurfattacke der Gravity Gun.")
	slib.setLang("gprotect", "de", "gravitygunsettings_blockedEntities", "Blockierte Entities")
	slib.setLang("gprotect", "de", "gravitygunsettings_blockedEntities_tooltip", "Füge hier Entities hinzu und sie werden von niemanden, der nicht in einer Ausnahmegruppe ist, gephysgunnt werden können.")
	slib.setLang("gprotect", "de", "gravitygunsettings_bypassGroups", "Ausnahme Gruppen")
	slib.setLang("gprotect", "de", "gravitygunsettings_bypassGroups_tooltip", "Füge Nutzergruppen in dieser Liste hinzu, damit diese die blockierten Entities umgehen, '*' bedeutet alle!")

	slib.setLang("gprotect", "de", "canpropertysettings_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "canpropertysettings_enabled_tooltip", "Aktiviere das Kann-Eigenschaft Einstellungsmodul?")
	slib.setLang("gprotect", "de", "canpropertysettings_targetWorld", "Kann Welt-Entities anvisieren")
	slib.setLang("gprotect", "de", "canpropertysettings_targetWorld_tooltip", "Dies bedeutet, dass sie Weltentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "canpropertysettings_targetPlayerOwned", "Kann Spielerentities anvisieren")
	slib.setLang("gprotect", "de", "canpropertysettings_targetPlayerOwned_tooltip", "Dies bedeutet, dass sie Spielerentities und -props anvisieren können! (Füge Nutzergruppen hier hinzu, um diese zu erlauben. * bedeutet alle!)")
	slib.setLang("gprotect", "de", "canpropertysettings_blockedProperties", "Blockierte Eigenschaften")
	slib.setLang("gprotect", "de", "canpropertysettings_blockedProperties_tooltip", "Füge Eigenschaften zu dieser Liste hinzu")
	slib.setLang("gprotect", "de", "canpropertysettings_blockedPropertiesisBlacklist", "Blockierte Eigenschaften sind Blacklist")
	slib.setLang("gprotect", "de", "canpropertysettings_blockedPropertiesisBlacklist_tooltip", "Falls aktiviert, dann werden Eigenschaften in der Liste blockiert, ansonsten kannst du nur diese Eigenschaften nutzen.")
	slib.setLang("gprotect", "de", "canpropertysettings_blockedEntities", "Blockierte Entities")
	slib.setLang("gprotect", "de", "canpropertysettings_blockedEntities_tooltip", "Füge hier Entities hinzu, damit sie von niemanden mehr anvisiert können, außer von den Leuten in der Ausnahme Gruppe!")
	slib.setLang("gprotect", "de", "canpropertysettings_bypassGroups", "Ausnahme Gruppen")
	slib.setLang("gprotect", "de", "canpropertysettings_bypassGroups_tooltip", "Gruppen in dieser Liste umgehen die Kann-Eigenschaft Beschränkungsliste von oben!")

	slib.setLang("gprotect", "de", "advdupe2_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "advdupe2_enabled_tooltip", "Sollen Erkennungen Teammitglieder benachrichtigen? NB: Dies kann verwendet werden, um Teammitglieder zu nerven.")
	slib.setLang("gprotect", "de", "advdupe2_notifyStaff", "Benachrichtige Teammitglieder")
	slib.setLang("gprotect", "de", "advdupe2_notifyStaff_tooltip", "Sollen Erkennungen Teammitglieder benachrichtigen? NB: Dies kann verwendet werden, um Teammitglieder zu nerven.")
	slib.setLang("gprotect", "de", "advdupe2_PreventRopes", "Verhindere Seil-Spawn")
	slib.setLang("gprotect", "de", "advdupe2_PreventRopes_tooltip", "Verhindere das Spawnen von Seilen! (1 = Verhindere Spawn, 2 = Spawn aber beheben)")
	slib.setLang("gprotect", "de", "advdupe2_PreventScaling", "Verhindere Skalierung")
	slib.setLang("gprotect", "de", "advdupe2_PreventScaling_tooltip", "Verhindere das Spawnen von hochskalierten Props. (1 = Verhindere Spawn, 2 = Spawn aber beheben)")
	slib.setLang("gprotect", "de", "advdupe2_PreventNoGravity", "Verhindere keine Schwerkraft")
	slib.setLang("gprotect", "de", "advdupe2_PreventNoGravity_tooltip", "Verhindere das Spawnen von Props ohne Schwerkraft. (1 = Verhindere Spawn, 2 = Spawn aber beheben)")
	slib.setLang("gprotect", "de", "advdupe2_PreventUnfreezeAll", "Verhindere Unfreeze All")
	slib.setLang("gprotect", "de", "advdupe2_PreventUnfreezeAll_tooltip", "Verhindere, dass Personen alle Props entfrieren. (1 = Verhindere Spawn, 2 = Spawn aber beheben)")
	slib.setLang("gprotect", "de", "advdupe2_BlacklistedCollisionGroups", "Kollisionsgruppe Blacklist")
	slib.setLang("gprotect", "de", "advdupe2_BlacklistedCollisionGroups_tooltip", "Dies schützt vor Props die du nicht anvisieren kannst. NB: Werte müssen Kollisions-ENUMs sein")
	slib.setLang("gprotect", "de", "advdupe2_WhitelistedConstraints", "Verbindungs Whitelist")
	slib.setLang("gprotect", "de", "advdupe2_WhitelistedConstraints_tooltip", "Dies dient um ungewollte Verbindungen zu verhindern.")

	slib.setLang("gprotect", "de", "miscs_enabled", "Aktiviert")
	slib.setLang("gprotect", "de", "miscs_enabled_tooltip", "Aktiviere das Sonstiges Modul?")
	slib.setLang("gprotect", "de", "miscs_ClearDecals", "Clear decals Timer")
	slib.setLang("gprotect", "de", "miscs_ClearDecals_tooltip", "Timer in Sekunden. Dies löscht die Decals für alle Spieler nach dem Timer :)")
	slib.setLang("gprotect", "de", "miscs_NoBlackoutGlitch", "Verhindere Blackout-Exploit")
	slib.setLang("gprotect", "de", "miscs_NoBlackoutGlitch_tooltip", "Zahl Dies verhindert den 'pp/copy'  (1 = Benachrichtigung, 2 = Kick, 3 = Ban).")
	slib.setLang("gprotect", "de", "miscs_FadingDoorLag", "Verhindere Fading Door Lag")
	slib.setLang("gprotect", "de", "miscs_FadingDoorLag_tooltip", "Dies verhindert, dass Personen den Server mit dem Fading Door Werkzeug zum Absturz bringen.")
	slib.setLang("gprotect", "de", "miscs_DisableMotion", "Deaktiviere Bewegung")
	slib.setLang("gprotect", "de", "miscs_DisableMotion_tooltip", "Dies deaktiviert die Bewegung für alle Entities auf der Blacklist.")
	slib.setLang("gprotect", "de", "miscs_freezeOnSpawn", "Friere beim Spawn ein")
	slib.setLang("gprotect", "de", "miscs_freezeOnSpawn_tooltip", "Dies friert Props ein, sobald diese gespawnt werden")
	slib.setLang("gprotect", "de", "miscs_preventFadingDoorAbuse", "Verhindere Fading Door Missbrauch")
	slib.setLang("gprotect", "de", "miscs_preventFadingDoorAbuse_tooltip", "Dies verhindert, dass Personen in Fading Doors festgesetzt werden.")
	slib.setLang("gprotect", "de", "miscs_preventSpawnNearbyPlayer", "Verhindere Spawn in der Nähe")
	slib.setLang("gprotect", "de", "miscs_preventSpawnNearbyPlayer_tooltip", "Falls jemand näher als dieser Wert zur Spawnposition befindet, wird das Prop nicht gespawnt (0 bedeutet deaktiviert)")
	slib.setLang("gprotect", "de", "miscs_DRPEntForceOwnership", "Erzwinge Besitz auf DarkRP Entities")
	slib.setLang("gprotect", "de", "miscs_DRPEntForceOwnership_tooltip", "Dies erzwingt den Besitz von Entities, welche im F4 Menü gekauft wurden")
end]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/languages/sh_polish.lua",[=[
if SERVER then
	slib.setLang("gprotect", "pl", "colliding-too-much", "%s's entities za bardzo się zderzają!	")
	slib.setLang("gprotect", "pl", "too-many-obstructs", "%s's entity blokuje zbyt wiele złych istot!")
	slib.setLang("gprotect", "pl", "blacklisted-multiple", "Pomyślnie dodałeś modele %s do zablokowanych modeli!")
	slib.setLang("gprotect", "pl", "unblacklisted-multiple", "Usunąłeś pomyślnie %s modele z zablokowanych modeli!")
	slib.setLang("gprotect", "pl", "blacklisted-multiple-ent", "Dodałeś pomyślnie %s ents do podmiotów z czarnej listy!")
	slib.setLang("gprotect", "pl", "unblacklisted-multiple-ent", "Pomyślnie usunąłeś %s ents z czarnej listy!")
	slib.setLang("gprotect", "pl", "added-blacklist", "Pomyślnie dodałeś %s do zablokowanych modeli!")
	slib.setLang("gprotect", "pl", "removed-blacklist", "Usunąłeś pomyślnie %s z zablokowanych modeli!")
	slib.setLang("gprotect", "pl", "added-blacklist-ent", "Pomyślnie dodałeś %s do czarnej listy jednostek!")
	slib.setLang("gprotect", "pl", "removed-blacklist-ent", "Usunąłeś pomyślnie	%s z czarnej listy podmiotów!")
	slib.setLang("gprotect", "pl", "attempted-unfreeze-all", "%s próbował odblokować wszystko po spawnowaniu dupe!")
	slib.setLang("gprotect", "pl", "attempted-upscaled-ent", "%s próbował odrodzić skalowany byt za pomocą adv dupe 2!")
	slib.setLang("gprotect", "pl", "attempted-rope-spawning", "%s próbował spawnować liny używając adv dupe 2!")
	slib.setLang("gprotect", "pl", "attempted-no-gravity", "%s próbował stworzyć rekwizyty bez grawitacji, używając Adv Dupe 2!")

	slib.setLang("gprotect", "pl", "model-restricted", "Ten model został objęty ograniczeniami!")
	slib.setLang("gprotect", "pl", "classname-restricted", "Ta klasa encji została ograniczona!")
	slib.setLang("gprotect", "pl", "attempted-blackout", "%s próbował wykorzystać exploit blackout!")
	slib.setLang("gprotect", "pl", "spam-spawning", "%s próbuje spamować spawnowaniem bytów / rekwizytów.")

	slib.setLang("gprotect", "pl", "too-complex-model", "Ten model został ograniczony, jest zbyt skomplikowany!")
	slib.setLang("gprotect", "pl", "too-big-prop", "Twój rekwizyt jest za duży, więc go usunęliśmy!")
	slib.setLang("gprotect", "pl", "successfull-fpp-blockedmodels", "Udało Ci się przenieść zablokowane modele z FPP do gProtect!")
	slib.setLang("gprotect", "pl", "successfull-fpp-grouptools", "Pomyślnie przeniosłeś grouptools z FPP do gProtect!")
	slib.setLang("gprotect", "pl", "unsuccessfull-transfer", "Wydaje się, że wystąpił problem podczas przesyłania danych! (MySQL nie jest obsługiwany)")

	slib.setLang("gprotect", "pl", "you-ghosted-props", "Masz upiorne %s's rekwizyty!")
	slib.setLang("gprotect", "pl", "you-frozen-props", "Zamarzłeś %s's rekwizyty!")
	slib.setLang("gprotect", "pl", "you-removed-props", "Usunąłeś %s's rekwizyty!")

	slib.setLang("gprotect", "pl", "props-ghosted", "Twoje rekwizyty zostały zniszczone!")
	slib.setLang("gprotect", "pl", "props-frozen", "Twoje rekwizyty zostały zamrożone!")
	slib.setLang("gprotect", "pl", "props-removed", "Twoje rekwizyty zostały usunięte!")

	slib.setLang("gprotect", "pl", "everyones-props-ghosted", "Someone has ghosted everyones props!")
	slib.setLang("gprotect", "pl", "everyones-props-frozen", "Ktoś zamroził wszystkie rekwizyty!")
	slib.setLang("gprotect", "pl", "disconnected-ents-removed", "Usunąłeś wszystkie odłączone podmioty graczy!")

	slib.setLang("gprotect", "pl", "insufficient-permission", "Nie masz takiego przywileju!")
	slib.setLang("gprotect", "pl", "spawn-to-close", "Twój rekwizyt nie może zostać odrodzony w kimś!")
	slib.setLang("gprotect", "pl", "entity-ghosted", "Twoja istota została zniszczona!")
elseif CLIENT then
	slib.setLang("gprotect", "pl", "title", "gProtect - Ustawienia")
	slib.setLang("gprotect", "pl", "buddies-title", "gProtect - Kumple")

	slib.setLang("gprotect", "pl", "world", "Świat")
	slib.setLang("gprotect", "pl", "disconnected", "Bezładny")
	slib.setLang("gprotect", "pl", "toolgun-name", "Rekwizyty czarnej listy")
	slib.setLang("gprotect", "pl", "toolgun-desc", "Zarządzaj zablokowanymi modelami")
	slib.setLang("gprotect", "pl", "toolgun-leftclick", "Dodaj do modeli na czarnej liście")
	slib.setLang("gprotect", "pl", "toolgun-rightclick", "Usuń z modeli na czarnej liście")
	slib.setLang("gprotect", "pl", "toolgun-help", "Strzelaj do rekwizytu za pomocą narzędzia")
	slib.setLang("gprotect", "pl", "remove-on-blacklist", "Usuń prop z czarnej listy")
	slib.setLang("gprotect", "pl", "player-list", "Lista graczy")

	slib.setLang("gprotect", "pl", "toolgun", "Toolgun")
	slib.setLang("gprotect", "pl", "physgun", "Physgun")
	slib.setLang("gprotect", "pl", "gravity-gun", "Gravity Gun")
	slib.setLang("gprotect", "pl", "canproperty", "Moga własność")

	slib.setLang("gprotect", "pl", "add-blocked-models", "Dodaj do zablokowanych modeli")
	slib.setLang("gprotect", "pl", "remove-blocked-models", "Usuń z zablokowanych modeli")

	slib.setLang("gprotect", "pl", "add-blacklisted-ents", "Dodaj do obiektów na czarnej liścies")
	slib.setLang("gprotect", "pl", "remove-blacklisted-ents", "Usuń z czarnej listy")
	slib.setLang("gprotect", "pl", "copy-clipboard", "Skopiuj do schowka")

	slib.setLang("gprotect", "pl", "general", "Generał")
	slib.setLang("gprotect", "pl", "ghosting", "Ghosting")
	slib.setLang("gprotect", "pl", "damage", "Uszkodzić")
	slib.setLang("gprotect", "pl", "anticollide", "Anti Collide")
	slib.setLang("gprotect", "pl", "spamprotection", "Ochrona przed spamem")
	slib.setLang("gprotect", "pl", "spawnrestriction", "Ograniczenie odradzania")
	slib.setLang("gprotect", "pl", "toolgunsettings", "Toolgun Ustawienia")
	slib.setLang("gprotect", "pl", "physgunsettings", "Physgun Ustawienia")
	slib.setLang("gprotect", "pl", "gravitygunsettings", "Gravgun Ustawienia")
	slib.setLang("gprotect", "pl", "canpropertysettings", "Can Property Ustawienia")
	slib.setLang("gprotect", "pl", "advdupe2", "Adv Dupe 2")
	slib.setLang("gprotect", "pl", "miscs", "Miscs")

	slib.setLang("gprotect", "pl", "ghost-props", "Duchowe rekwizyty")
	slib.setLang("gprotect", "pl", "remove-props", "Usun rekwizyty")
	slib.setLang("gprotect", "pl", "freeze-props", "Zatrzymaj rekwizyty")
	slib.setLang("gprotect", "pl", "highlight-ents", "Podświetl elementy")
	slib.setLang("gprotect", "pl", "unhighlight-ents", "Odznacz jednostki")

	slib.setLang("gprotect", "pl", "ghost-everyones-props", "Duchy wszystkich rekwizytów")
	slib.setLang("gprotect", "pl", "freeze-everyones-props", "Zamrozić wszystkie rekwizyty")
	slib.setLang("gprotect", "pl", "remove-disconnected-props", "Usuń rekwizyty odłączonych graczy")

	slib.setLang("gprotect", "pl", "general_remDiscPlyEnt", "Usuń odłączone jednostki graczy")
	slib.setLang("gprotect", "pl", "general_remDiscPlyEnt_tooltip", "Spowoduje to usunięcie odłączonych graczy na liczniku (jeśli -1 zostanie wyłączone).")
	slib.setLang("gprotect", "pl", "general_blacklist", "Czarna lista")
	slib.setLang("gprotect", "pl", "general_blacklist_tooltip", "W tym miejscu dodaje się nazwy klas, które powinny być chronione przez wszystkie moduły.")
	slib.setLang("gprotect", "pl", "general_protectedFrozenEnts", "Chronione zamrożone jednostki")
	slib.setLang("gprotect", "pl", "general_protectedFrozenEnts_tooltip", "To jest lista podmiotów, które należy chronić po zamrożeniu")
	slib.setLang("gprotect", "pl", "general_protectedFrozenGroup", "Grupa chroniona zamrożona")
	slib.setLang("gprotect", "pl", "general_protectedFrozenGroup_tooltip", "To jest grupa kolizji, w której umieszczane są zamrożone obiekty!")

	slib.setLang("gprotect", "pl", "ghosting_enabled", "Włączone")
	slib.setLang("gprotect", "pl", "ghosting_enabled_tooltip", "Włączyć moduł ghosting?")
	slib.setLang("gprotect", "pl", "ghosting_ghostColor", "Kolor zjawy")
	slib.setLang("gprotect", "pl", "ghosting_ghostColor_tooltip", "Wybierz kolor dla obiektów widmowych")
	slib.setLang("gprotect", "pl", "ghosting_antiObscuring", "Anti-obscuring")
	slib.setLang("gprotect", "pl", "ghosting_antiObscuring_tooltip", "Zapobiegnie to unghosted rekwizytów podczas zasłaniania obiektu. Po prostu dodaj elementy, które nie powinny być zasłaniane!")
	slib.setLang("gprotect", "pl", "ghosting_onPhysgun", "Ghost on physgun?")
	slib.setLang("gprotect", "pl", "ghosting_onPhysgun_tooltip", "Spowoduje to pojawienie się bytów duchów podczas strzelania fizycznego.")
	slib.setLang("gprotect", "pl", "ghosting_useBlacklist", "Użyj czarnej listy")
	slib.setLang("gprotect", "pl", "ghosting_useBlacklist_tooltip", "Ta opcja spowoduje usunięcie elementów z czarnej listy z czarnej listy, jeśli moduł jest włączony.")
	slib.setLang("gprotect", "pl", "ghosting_entities", "Entities")
	slib.setLang("gprotect", "pl", "ghosting_entities_tooltip", "Nazwy klas na tej liście będą widmowe, nie zmieni to czarnej listy używanej przez inne moduły.")

	slib.setLang("gprotect", "pl", "damage_enabled", "Włączone")
	slib.setLang("gprotect", "pl", "damage_enabled_tooltip", "Włączyć moduł uszkodzeń?")
	slib.setLang("gprotect", "pl", "damage_useBlacklist", "Użyj czarnej listy")
	slib.setLang("gprotect", "pl", "damage_useBlacklist_tooltip", "Ta opcja potraktuje ogólną czarną listę jako wpis na czarnej liście w tym module!")
	slib.setLang("gprotect", "pl", "damage_entities", "Elementy na czarnej liście")
	slib.setLang("gprotect", "pl", "damage_entities_tooltip", "Nazwy klas na tej liście nie będą zadawać obrażeń, jeśli zaznaczono opcję wyłączenia obrażeń, nie zmieni to czarnej listy używanej przez inne moduły.")
	slib.setLang("gprotect", "pl", "damage_blacklistedEntPlayerDamage", "Wyłącz uszkodzenia ents na czarnej liście")
	slib.setLang("gprotect", "pl", "damage_blacklistedEntPlayerDamage_tooltip", "Jeśli ta opcja jest zaznaczona, gracze nie będą otrzymywać obrażeń od podmiotów z czarnej listy.")
	slib.setLang("gprotect", "pl", "damage_vehiclePlayerDamage", "Wyłącz uszkodzenia pojazdów")
	slib.setLang("gprotect", "pl", "damage_vehiclePlayerDamage_tooltip", "Jeśli ta opcja jest zaznaczona, gracze nie otrzymają obrażeń od pojazdów.")
	slib.setLang("gprotect", "pl", "damage_worldPlayerDamage", "Wyłącz obrażenia świata")
	slib.setLang("gprotect", "pl", "damage_worldPlayerDamage_tooltip", "Jeśli ta opcja jest zaznaczona, gracze mogą otrzymywać obrażenia od podmiotów z czarnej listy.")
	slib.setLang("gprotect", "pl", "damage_immortalEntities", "Immortal Entities")
	slib.setLang("gprotect", "pl", "damage_immortalEntities_tooltip", "Nazwy klas na tej liście nie odnoszą obrażeń, chyba że gracz znajduje się w grupie obejścia!")
	slib.setLang("gprotect", "pl", "damage_bypassGroups", "Pomijaj grupy")
	slib.setLang("gprotect", "pl", "damage_bypassGroups_tooltip", "Dodaj grupy użytkowników do tej listy, aby ominąć ograniczenia szkód, '*' oznacza wszystkich!")
	slib.setLang("gprotect", "pl", "damage_canDamageWorldEntities", "Może uszkadzać byty świata")
	slib.setLang("gprotect", "pl", "damage_canDamageWorldEntities_tooltip", "Grupy znajdujące się na tej liście mogą uszkadzać byty świata, '*' oznacza każdego!")

	slib.setLang("gprotect", "pl", "anticollide_enabled", "Włączono")
	slib.setLang("gprotect", "pl", "anticollide_enabled_tooltip", "Włączyć moduł antykolizyjny?")
	slib.setLang("gprotect", "pl", "anticollide_notifyStaff", "Powiadom personel")
	slib.setLang("gprotect", "pl", "anticollide_notifyStaff_tooltip", "Czy wykrycie powinno powiadomić personel? Uwaga: można to wykorzystać do sikania personelu.")
	slib.setLang("gprotect", "pl", "anticollide_protectDarkRPEntities", "Chroń podmioty DarkRP")
	slib.setLang("gprotect", "pl", "anticollide_protectDarkRPEntities_tooltip", "Czy powinniśmy chronić podmioty DarkRP? (0 = wyłączone, 1 = duch, 2 = zablokuj, 3 = usuń, 4 = usuń i zwrot)")
	slib.setLang("gprotect", "pl", "anticollide_DRPentitiesThreshold", "Próg jednostek DRP")
	slib.setLang("gprotect", "pl", "anticollide_DRPentitiesThreshold_tooltip", "Ile kolizji może mieć rekwizyt, zanim zostanie wywołany w ciągu 1 sekundy?")
	slib.setLang("gprotect", "pl", "anticollide_DRPentitiesException", "Wyjątek jednostek DRP")
	slib.setLang("gprotect", "pl", "anticollide_DRPentitiesException_tooltip", "Jakie kolizje ignorujemy? (0 = brak, 1 = inny właściciel, 2 = brak właściciela)")
	slib.setLang("gprotect", "pl", "anticollide_protectSpawnedEntities", "Chroń spawnowane byty")
	slib.setLang("gprotect", "pl", "anticollide_protectSpawnedEntities_tooltip", "Czy powinniśmy chronić spawnowane byty? (0 = wyłączone, 1 = duch, 2 = zatrzymaj, 3 = usuń")
	slib.setLang("gprotect", "pl", "anticollide_entitiesThreshold", "Próg odrodzonych bytów")
	slib.setLang("gprotect", "pl", "anticollide_entitiesThreshold_tooltip", "Ile kolizji może mieć rekwizyt, zanim zostanie wywołany w ciągu 1 sekundy?")
	slib.setLang("gprotect", "pl", "anticollide_entitiesException", "Wyjątek od wygenerowanych bytów")
	slib.setLang("gprotect", "pl", "anticollide_entitiesException_tooltip", "Jakie kolizje ignorujemy? (0 = brak, 1 = inny właściciel, 2 = brak właściciela)")
	slib.setLang("gprotect", "pl", "anticollide_protectSpawnedProps", "Chroń rozmnożone rekwizyty")
	slib.setLang("gprotect", "pl", "anticollide_protectSpawnedProps_tooltip", "Czy powinniśmy chronić rozmnożone rekwizyty? (0 = wyłączone, 1 = duch, 2 = zatrzymaj, 3 = usuń")
	slib.setLang("gprotect", "pl", "anticollide_propsThreshold", "Próg odrodzonych rekwizytów")
	slib.setLang("gprotect", "pl", "anticollide_propsThreshold_tooltip", "Ile kolizji może mieć rekwizyt, zanim zostanie wywołany w ciągu 1 sekundy?")
	slib.setLang("gprotect", "pl", "anticollide_propsException", "Wyjątek od wygenerowanych rekwizytów")
	slib.setLang("gprotect", "pl", "anticollide_propsException_tooltip", "Jakie kolizje ignorujemy? (0 = brak, 1 = inny właściciel, 2 = brak właściciela)")
	slib.setLang("gprotect", "pl", "anticollide_useBlacklist", "Użyj czarnej listy")
	slib.setLang("gprotect", "pl", "anticollide_useBlacklist_tooltip", "Elementy na czarnej liście będą widmowe, jeśli kolidują za dużo, jeśli ta opcja jest włączona")
	slib.setLang("gprotect", "pl", "anticollide_ghostEntities", "Podmioty")
	slib.setLang("gprotect", "pl", "anticollide_ghostEntities_tooltip", "Nazwy klas na tej liście będą widmowe, jeśli będą się zbytnio zderzać.")

	slib.setLang("gprotect", "pl", "spamprotection_enabled", "Enabled")
	slib.setLang("gprotect", "pl", "spamprotection_enabled_tooltip", "Włączyć moduł ochrony przed spamem?")
	slib.setLang("gprotect", "pl", "spamprotection_threshold", "Próg")
	slib.setLang("gprotect", "pl", "spamprotection_threshold_tooltip", "Jeśli stworzysz te wiele rekwizytów naraz, włączy się, chyba że zdefiniowane poniżej opóźnienie zniknie.")
	slib.setLang("gprotect", "pl", "spamprotection_delay", "Delay")
	slib.setLang("gprotect", "pl", "spamprotection_delay_tooltip", "Ten licznik czasu wyczyści powyższy próg.")
	slib.setLang("gprotect", "pl", "spamprotection_action", "Punishment")
	slib.setLang("gprotect", "pl", "spamprotection_action_tooltip", "To zadecyduje, jak postępować ze spamerami! (1 = nie zezwalaj na tworzenie się, 2 = obiekt widmo / atrybut)")
	slib.setLang("gprotect", "pl", "spamprotection_notifyStaff", "Powiadom personel")
	slib.setLang("gprotect", "pl", "spamprotection_notifyStaff_tooltip", "Czy wykrycie powiadamia personel? Uwaga: można to wykorzystać do wkurzenia pracowników.")
	slib.setLang("gprotect", "pl", "spamprotection_protectProps", "Chroń rekwizyty")
	slib.setLang("gprotect", "pl", "spamprotection_protectProps_tooltip", "Dzięki temu rekwizyty będą chronione przed spamowaniem.")
	slib.setLang("gprotect", "pl", "spamprotection_protectEntities", "Chroń jednostki")
	slib.setLang("gprotect", "pl", "spamprotection_protectEntities_tooltip", "To ochroni jednostki przed pojawieniem się spamu.")
	
	slib.setLang("gprotect", "pl", "spawnrestriction_enabled", "Enabled")
	slib.setLang("gprotect", "pl", "spawnrestriction_enabled_tooltip", "Włączyć moduł spawnrestriction?")
	slib.setLang("gprotect", "pl", "spawnrestriction_propSpawnPermission", "Uprawnienia spawn Prop")
	slib.setLang("gprotect", "pl", "spawnrestriction_propSpawnPermission_tooltip", "Spowoduje to całkowite ograniczenie tworzenia się rekwizytów! (Dodaj tutaj grupy użytkowników, aby na nie zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_SENTSpawnPermission", "SENT spawn permissions")
	slib.setLang("gprotect", "pl", "spawnrestriction_SENTSpawnPermission_tooltip", "Spowoduje to całkowite ograniczenie spawnowania SENTS! (Dodaj tutaj grupy użytkowników, aby na nie zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_SWEPSpawnPermission", "Uprawnienia do spawnowania SWEP")
	slib.setLang("gprotect", "pl", "spawnrestriction_SWEPSpawnPermission_tooltip", "Spowoduje to całkowite ograniczenie tworzenia SWEP! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_vehicleSpawnPermission", "Uprawnienia do odradzania pojazdów")
	slib.setLang("gprotect", "pl", "spawnrestriction_vehicleSpawnPermission_tooltip", "Spowoduje to całkowite ograniczenie pojawiających się pojazdów! (Dodaj tutaj grupy użytkowników, aby na nie zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_NPCSpawnPermission", "Uprawnienia do odradzania NPC")
	slib.setLang("gprotect", "pl", "spawnrestriction_NPCSpawnPermission_tooltip", "To całkowicie ograniczy pojawiające się NPC! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_ragdollSpawnPermission", "Uprawnienia do spawn Ragdoll")
	slib.setLang("gprotect", "pl", "spawnrestriction_ragdollSpawnPermission_tooltip", "Spowoduje to całkowite ograniczenie tworzenia ragdoll! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_effectSpawnPermission", "Uprawnienia do odradzania efektów")
	slib.setLang("gprotect", "pl", "spawnrestriction_effectSpawnPermission_tooltip", "Spowoduje to całkowite ograniczenie efektów odradzania! (Dodaj tutaj grupy użytkowników, aby na nie zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedEntities", "Blocked SENTs")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedEntities_tooltip", "Umieść tutaj nazwy klas bytów, które nigdy nie powinny się pojawiać!")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedEntitiesIsBlacklist", "Zablokowane klasy to czarna lista")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedEntitiesIsBlacklist_tooltip", "Zaznaczenie tej opcji spowoduje, że klasy z listy będą blokowane przed tworzeniem, w przeciwnym razie możesz tworzyć tylko te klasy.")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedModels", "Zablokowane modele")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedModels_tooltip", "Umieść nazwy modeli, aby rekwizyty z nazwą modelu nie pojawiały się!")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedModelsisBlacklist", "Zablokowane modele to czarna lista")
	slib.setLang("gprotect", "pl", "spawnrestriction_blockedModelsisBlacklist_tooltip", "Zaznaczenie tej opcji spowoduje, że modele z listy zostaną zablokowane przed tworzeniem, w przeciwnym razie możesz tworzyć tylko te modele.")
	slib.setLang("gprotect", "pl", "spawnrestriction_bypassGroups", "Pomijaj grupy")
	slib.setLang("gprotect", "pl", "spawnrestriction_bypassGroups_tooltip", "Te grupy będą mogły pomijać zablokowane wysyłanie i modele.")
	slib.setLang("gprotect", "pl", "spawnrestriction_maxModelSize", "Maksymalny rozmiar modelu")
	slib.setLang("gprotect", "pl", "spawnrestriction_maxModelSize_tooltip", "Jeśli jest powyżej 0, spowoduje to usunięcie większych rekwizytów zaraz po ich pojawieniu się.")

	slib.setLang("gprotect", "pl", "toolgunsettings_enabled", "Włączone")
	slib.setLang("gprotect", "pl", "toolgunsettings_enabled_tooltip", "Włączyć moduł toolgunsettings?")
	slib.setLang("gprotect", "pl", "toolgunsettings_targetWorld", "Może kierować reklamy na obiekty świata")
	slib.setLang("gprotect", "pl", "toolgunsettings_targetWorld_tooltip", "Oznacza to, że mogą kierować reklamy na obiekty świata i rekwizyty! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "toolgunsettings_targetPlayerOwned", "Może kierować reklamy na podmioty należące do gracza")
	slib.setLang("gprotect", "pl", "toolgunsettings_targetPlayerOwned_tooltip", "Oznacza to, że mogą kierować reklamy na elementy i rekwizyty graczy! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "toolgunsettings_restrictTools", "Narzędzia z ograniczeniami")
	slib.setLang("gprotect", "pl", "toolgunsettings_restrictTools_tooltip", "Te narzędzia nie będą dostępne dla nikogo oprócz tych, które są w opcji bypassGroups poniżej.")
	slib.setLang("gprotect", "pl", "toolgunsettings_groupToolRestrictions", "Ograniczenia dotyczące narzędzi grupowych")
	slib.setLang("gprotect", "pl", "toolgunsettings_groupToolRestrictions_tooltip", "Konfiguruj ograniczenia narzędzi według narzędzia.")
	slib.setLang("gprotect", "pl", "toolgunsettings_entityTargetability", "Element docelowy")
	slib.setLang("gprotect", "pl", "toolgunsettings_entityTargetability_tooltip", "To jest fajne, aby ludzie mogli używać pistoletu narzędziowego tylko na przykład na swoich rekwizytach!")
	slib.setLang("gprotect", "pl", "toolgunsettings_bypassGroups", "Pomijaj grupy")
	slib.setLang("gprotect", "pl", "toolgunsettings_bypassGroups_tooltip", "Grupy tutaj będą omijać listę ograniczeń narzędzi z góry!")
	
	slib.setLang("gprotect", "pl", "physgunsettings_enabled", "Enabled")
	slib.setLang("gprotect", "pl", "physgunsettings_enabled_tooltip", "Włączyć moduł ustawień physgun?")
	slib.setLang("gprotect", "pl", "physgunsettings_targetWorld", "Może kierować na obiekty świata")
	slib.setLang("gprotect", "pl", "physgunsettings_targetWorld_tooltip", "Oznacza to, że mogą kierować reklamy na obiekty świata i rekwizyty! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "physgunsettings_targetPlayerOwned", "Może kierować reklamy na podmioty należące do gracza")
	slib.setLang("gprotect", "pl", "physgunsettings_targetPlayerOwned_tooltip", "Oznacza to, że mogą kierować reklamy na elementy i rekwizyty graczy! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "physgunsettings_DisableReloadUnfreeze", "Wyłącz ponowne ładowanie unreeze")
	slib.setLang("gprotect", "pl", "physgunsettings_DisableReloadUnfreeze_tooltip", "Zapobiegnie to odblokowywaniu rekwizytów przez przeładowanie.")
	slib.setLang("gprotect", "pl", "physgunsettings_PickupVehiclePermission", "Uprawnienie do odbioru pojazdu")
	slib.setLang("gprotect", "pl", "physgunsettings_PickupVehiclePermission_tooltip", "Jeśli ludzie znajdują się w grupach użytkowników na tej liście, mogą odbierać pojazdy!")
	slib.setLang("gprotect", "pl", "physgunsettings_StopMotionOnDrop", "Zatrzymaj ruch przy upuszczaniu")
	slib.setLang("gprotect", "pl", "physgunsettings_StopMotionOnDrop_tooltip", "Zapobiegnie to podsadzaniu / podsadzaniu.")
	slib.setLang("gprotect", "pl", "physgunsettings_maxDropObstructs", "Maksymalny próg obstrukcji")
	slib.setLang("gprotect", "pl", "physgunsettings_maxDropObstructs_tooltip", "To jest próg liczby obsctructów z czarnej listy do momentu wyzwolenia!")
	slib.setLang("gprotect", "pl", "physgunsettings_maxDropObstructsAction", "Maksymalne działanie wyzwalacza obstrukcji")
	slib.setLang("gprotect", "pl", "physgunsettings_maxDropObstructsAction_tooltip", "To jest sposób na zagrożenie wyzwalaczami (1 = Ghost, 2 = Freeze, 3 = Remove)")
	slib.setLang("gprotect", "pl", "physgunsettings_blockedEntities", "Zablokowane elementy")
	slib.setLang("gprotect", "pl", "physgunsettings_blockedEntities_tooltip", "Dodaj do tego elementy, a nikt, kto nie należy do grupy obejściowej, nie będzie mógł tego fizycznie przechwycić.")
	slib.setLang("gprotect", "pl", "physgunsettings_bypassGroups", "Pomijaj grupy")
	slib.setLang("gprotect", "pl", "physgunsettings_bypassGroups_tooltip", "Dodaj grupy użytkowników do tej listy, aby ominąć zablokowane elementy, * oznacza wszystkich!")

	slib.setLang("gprotect", "pl", "gravitygunsettings_enabled", "Enabled")
	slib.setLang("gprotect", "pl", "gravitygunsettings_enabled_tooltip", "Włączyć moduł ustawień pistoletu grawitacyjnego?")
	slib.setLang("gprotect", "pl", "gravitygunsettings_targetWorld", "Może kierować na obiekty świata")
	slib.setLang("gprotect", "pl", "gravitygunsettings_targetWorld_tooltip", "Oznacza to, że mogą kierować reklamy na obiekty świata i rekwizyty! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "gravitygunsettings_targetPlayerOwned", "Może kierować reklamy na podmioty należące do gracza")
	slib.setLang("gprotect", "pl", "gravitygunsettings_targetPlayerOwned_tooltip", "Oznacza to, że mogą kierować reklamy na podmioty i rekwizyty graczy! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "gravitygunsettings_DisableGravityGunPunting", "Wyłącz dziurkowanie działem grawitacyjnym")
	slib.setLang("gprotect", "pl", "gravitygunsettings_DisableGravityGunPunting_tooltip", "To jest rzucany atak pistoletu grawitacyjnego.")
	slib.setLang("gprotect", "pl", "gravitygunsettings_blockedEntities", "Zablokowane elementy")
	slib.setLang("gprotect", "pl", "gravitygunsettings_blockedEntities_tooltip", "Dodaj elementy do tego, a nikt, kto nie należy do grupy obejściowej, nie będzie mógł tego fizycznie przechwycić.")
	slib.setLang("gprotect", "pl", "gravitygunsettings_bypassGroups", "Pomijaj grupy")
	slib.setLang("gprotect", "pl", "gravitygunsettings_bypassGroups_tooltip", "Dodaj grupy użytkowników do tej listy, aby ominąć zablokowane elementy,„ * oznacza wszystkich!")
		
	slib.setLang("gprotect", "pl", "canpropertysettings_enabled", "Enabled")
	slib.setLang("gprotect", "pl", "canpropertysettings_enabled_tooltip", "Włączyć moduł ustawień właściwości can?")
	slib.setLang("gprotect", "pl", "canpropertysettings_targetWorld", "Może kierować na obiekty świata")
	slib.setLang("gprotect", "pl", "canpropertysettings_targetWorld_tooltip", "Oznacza to, że mogą kierować reklamy na obiekty świata i rekwizyty! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "canpropertysettings_targetPlayerOwned", "Może kierować reklamy na podmioty należące do gracza")
	slib.setLang("gprotect", "pl", "canpropertysettings_targetPlayerOwned_tooltip", "Oznacza to, że mogą kierować reklamy na elementy i rekwizyty graczy! (Dodaj tutaj grupy użytkowników, aby im zezwolić, * oznacza wszystkich!)")
	slib.setLang("gprotect", "pl", "canpropertysettings_blockedProperties", "Zablokowane właściwości")
	slib.setLang("gprotect", "pl", "canpropertysettings_blockedProperties_tooltip", "Dodaj właściwości do tej listy")
	slib.setLang("gprotect", "pl", "canpropertysettings_blockedPropertiesisBlacklist", "Zablokowane właściwości to czarna lista")
	slib.setLang("gprotect", "pl", "canpropertysettings_blockedPropertiesisBlacklist_tooltip", "Zaznaczenie tej opcji spowoduje, że właściwości z listy nie będą mogły być używane, w przeciwnym razie możesz używać tylko tych właściwości.")
	slib.setLang("gprotect", "pl", "canpropertysettings_blockedEntities", "Zablokowane jednostki")
    slib.setLang("gprotect", "pl", "canpropertysettings_blockedEntities_tooltip", "Dodaj do tego elementy, a nikt poza osobami z grupy obejścia nie będzie mógł go kierować!")
	slib.setLang("gprotect", "pl", "canpropertysettings_bypassGroups", "Pomijaj grupy")
	slib.setLang("gprotect", "pl", "canpropertysettings_bypassGroups_tooltip", "Grupy w tym miejscu pomijają powyższą listę ograniczeń właściwości can!")
		
	slib.setLang("gprotect", "pl", "advdupe2_enabled", "Włączone")
	slib.setLang("gprotect", "pl", "advdupe2_enabled_tooltip", "Czy detekcje powinny powiadamiać personel? NB: Można to wykorzystać do wkurzenia pracowników.")
	slib.setLang("gprotect", "pl", "advdupe2_notifyStaff", "Powiadom personel")
	slib.setLang("gprotect", "pl", "advdupe2_notifyStaff_tooltip", "Czy detekcje powinny powiadamiać personel? NB: Można to wykorzystać do sikania pracowników.")
	slib.setLang("gprotect", "pl", "advdupe2_PreventRopes", "Zapobiegaj pojawianiu się liny")
	slib.setLang("gprotect", "pl", "advdupe2_PreventRopes_tooltip", "Zapobiegaj pojawianiu się lin! (1 = Zapobiegaj powstawaniu, 2 = Stwórz, ale napraw)")
	slib.setLang("gprotect", "pl", "advdupe2_PreventScaling", "Zapobiegaj skalowaniu")
	slib.setLang("gprotect", "pl", "advdupe2_PreventScaling_tooltip", "Zapobiegaj pojawianiu się zwiększonych rekwizytów. (1 = Zapobiegaj tworzeniu się, 2 = Stwórz, ale napraw)")
	slib.setLang("gprotect", "pl", "advdupe2_PreventNoGravity", "Zapobiegaj braku grawitacji")
	slib.setLang("gprotect", "pl", "advdupe2_PreventNoGravity_tooltip", "Zapobiegaj spawnowaniu rekwizytów bez grawitacji. (1 = Zapobiegaj tworzeniu się, 2 = Odradzaj, ale napraw)")
	slib.setLang("gprotect", "pl", "advdupe2_PreventUnfreezeAll", "Zapobiegaj odblokowaniu wszystkich")
	slib.setLang("gprotect", "pl", "advdupe2_PreventUnfreezeAll_tooltip", "Zapobiegaj odblokowywaniu wszystkich rekwizytów. (1 = Zapobiegaj tworzeniu się, 2 = Stwórz, ale napraw)")
	slib.setLang("gprotect", "pl", "advdupe2_BlacklistedCollisionGroups", "Grupy kolizji na czarnej liście")
	slib.setLang("gprotect", "pl", "advdupe2_BlacklistedCollisionGroups_tooltip", "Chroni to przed rekwizytami, na które nie możesz kierować. Uwaga: wartości muszą być kolizjami ENUM")
	slib.setLang("gprotect", "pl", "advdupe2_WhitelistedConstraints", "Biała lista ograniczeń")
	slib.setLang("gprotect", "pl", "advdupe2_WhitelistedConstraints_tooltip", "Ma to na celu zapobieżenie powstawaniu niechcianych ograniczeń.")

	slib.setLang("gprotect", "pl", "miscs_enabled", "Enabled")
	slib.setLang("gprotect", "pl", "miscs_enabled_tooltip", "Włączyć moduł miscs?")
	slib.setLang("gprotect", "pl", "miscs_ClearDecals", "Wyczyść licznik kalkomanii")
	slib.setLang("gprotect", "pl", "miscs_ClearDecals_tooltip", "Licznik czasu w sekundach, to wyczyści oznaczenia wszystkich graczy na liczniku :)")
	slib.setLang("gprotect", "pl", "miscs_NoBlackoutGlitch", "Zapobiegaj exploitom blackout")
	slib.setLang("gprotect", "pl", "miscs_NoBlackoutGlitch_tooltip", "Int to zapobiegnie exploitowi 'pp / copy' (1 = Notify, 2 = kick, 3 = ban).")
	slib.setLang("gprotect", "pl", "miscs_FadingDoorLag", "Zapobiegaj zanikaniu opóźnienia drzwi")
	slib.setLang("gprotect", "pl", "miscs_FadingDoorLag_tooltip", "Zapobiegnie to awariom serwera przy użyciu narzędzia fading door.")
	slib.setLang("gprotect", "pl", "miscs_DisableMotion", "Wyłącz ruch")
	slib.setLang("gprotect", "pl", "miscs_DisableMotion_tooltip", "Spowoduje to wyłączenie ruchu dla wszystkich obiektów na czarnej liście.")
	slib.setLang("gprotect", "pl", "miscs_freezeOnSpawn", "Zatrzymaj przy spawn")
	slib.setLang("gprotect", "pl", "miscs_freezeOnSpawn_tooltip", "To zamrozi rekwizyty przy spawn")
	slib.setLang("gprotect", "pl", "miscs_preventFadingDoorAbuse", "Zapobiegaj nadużyciom związanym z zanikaniem drzwi")
	slib.setLang("gprotect", "pl", "miscs_preventFadingDoorAbuse_tooltip", "Zapobiegnie to zasłanianiu ludzi w zanikających drzwiach")
	slib.setLang("gprotect", "pl", "miscs_preventSpawnNearbyPlayer", "Zapobiegaj spawnowaniu gracza w pobliżu")
	slib.setLang("gprotect", "pl", "miscs_preventSpawnNearbyPlayer_tooltip", "Jeśli ktoś jest bliżej miejsca odrodzenia niż ta wartość, nie spowoduje to odrodzenia rekwizytu (0 oznacza wyłączone)")
	slib.setLang("gprotect", "pl", "miscs_DRPEntForceOwnership", "Wymuś własność jednostek DarkRP")
    slib.setLang("gprotect", "pl", "miscs_DRPEntForceOwnership_tooltip", "Wymusi to własność podmiotów kupionych w menu F4")
end]=])

