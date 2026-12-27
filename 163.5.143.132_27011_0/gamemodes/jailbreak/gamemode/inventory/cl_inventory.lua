-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/inventory/cl_inventory.lua
-- Client copy of the local player's inventory, refreshed by the server.
JailBreak.Inventory = JailBreak.Inventory or {}

JailBreak:Receive(JailBreak.NET_INVENTORY_SYNC, function(self, len)
    self.Inventory = net.ReadTable()
    self:CallHook("InventoryUpdated", self.Inventory)
end)

