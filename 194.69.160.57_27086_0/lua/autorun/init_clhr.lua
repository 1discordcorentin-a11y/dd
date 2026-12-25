-- oink.industries
-- lua source: lua/autorun/init_clhr.lua
if game.SinglePlayer() then
	return
end

CLHR = CLHR or {}
CLHR.Exceptions = CLHR.Exceptions or {}

include("clhr/sh_clhr.lua")

