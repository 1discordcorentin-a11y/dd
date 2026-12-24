-- oink.industries
-- lua source: addons/ld_amnesiques/lua/autorun/sh_medinjector.lua
--[[---------------------------------------------------------------------------
    medinjector — Substance-based medical syringe (Star Wars RP)

    Single entry point: declares the global table, sends the client files
    and loads the modules in dependency order.

    Enforced order:
      1. sh_config      (settings, no dependency)
      2. sh_substances  (substance catalogue, reads the config)
      3. sv_effects     (server-side application)   — server only
      4. cl_effects     (screen rendering)          — client only
      5. cl_menu        (selection on reload)        — client only
-----------------------------------------------------------------------------]]

MedInjector = MedInjector or {}
MedInjector.Version = "0.1.0"

local SHARED = {
    "medinjector/sh_config.lua",
    "medinjector/sh_substances.lua",
}

local CLIENT_FILES = {
    "medinjector/cl_effects.lua",
    "medinjector/cl_menu.lua",
}

local SERVER_FILES = {
    "medinjector/sv_effects.lua",
}

if SERVER then
    for _, f in ipairs(SHARED) do AddCSLuaFile(f) end
    for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(f) end
end

for _, f in ipairs(SHARED) do include(f) end

if SERVER then
    for _, f in ipairs(SERVER_FILES) do include(f) end
else
    for _, f in ipairs(CLIENT_FILES) do include(f) end
end

