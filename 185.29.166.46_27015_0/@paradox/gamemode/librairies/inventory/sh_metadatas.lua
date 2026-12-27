-- oink.industries
-- lua source: @paradox/gamemode/librairies/inventory/sh_metadatas.lua
local files = {}

for name, filename in pairs(files) do
local path = "librairies/inventory/metadatas/" .. filename .. ".lua"
if SERVER then AddCSLuaFile(path) end
Paradox.Inventory.MetaDataList[name] = include(path)
end

