-- oink.industries
-- lua source: addons/[core][library]_ru-lib/lua/autorun/__ru_lib_loader.lua
---@class (partial) RuLib
RuLib = RuLib or {}

CLib.Require("include/wildcard")

CLib.IncludeWildcard({ "ru_lib/*/init_*.lua", "ru_lib/*/*.lua", "ru_lib/*.lua" }, { absolute = true })

