-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!lib/sh_resources.lua
-- Shared list of farmable resources. Used by the inventory, the collectables and the craft tables.
JailBreak.Resources = {
    "wood", "plastic", "metal", "hinge", "gunpowder", "glue", "cloth", "wepkits", "base"
}

-- Net message ids used with JailBreak:Start / JailBreak:Receive (channel "JailBreak:Main")
JailBreak.NET_CHANGE_TEAM = 1
JailBreak.NET_INVENTORY_SYNC = 2

