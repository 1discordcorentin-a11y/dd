-- oink.industries
-- lua source: addons/flash_loader/lua/autorun/00_flash_loader.lua
-- flash_loader/lua/autorun/00_flash_loader.lua
-- Standalone Flash v2.0 — single ultra-early autorun entrypoint.
--
-- Naming this file `00_flash_loader.lua` inside `lua/autorun/` guarantees it loads
-- BEFORE `autorun/a*..z*`, BEFORE `autorun/server/*`, BEFORE `autorun/client/*`,
-- and BEFORE the gamemode — so both the server's AddCSLuaFile() wrapper and the
-- client's VFS + include() override are active before any other addon runs.

if SERVER then
    AddCSLuaFile("flash_loader/sh_core.lua")
    AddCSLuaFile("flash_loader/cl_loader.lua")
end

include("flash_loader/sh_core.lua")

if SERVER then
    include("flash_loader/sv_loader.lua")
else
    include("flash_loader/cl_loader.lua")
end

