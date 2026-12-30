-- oink.industries
-- lua source: lua/autorun/aeris_swsh_pokemon.lua
local EYES_PATH = "aeris_swsh/eyes/"
local CLIENT_FILES = {"aeris_swsh/cl_eyes.lua", "aeris_swsh/cl_setmodel.lua"}

if SERVER then
	include("aeris_swsh/sv_setmodel.lua")

	for _, path in ipairs(CLIENT_FILES) do
		AddCSLuaFile(path)
	end

	for _, fileName in ipairs(file.Find(EYES_PATH .. "*.lua", "LUA")) do
		AddCSLuaFile(EYES_PATH .. fileName)
	end
else
	for _, path in ipairs(CLIENT_FILES) do
		include(path)
	end
end

