-- oink.industries
-- lua source: addons/jma/lua/autorun/last_card.lua
LASTCARD = LASTCARD or {}

if (SERVER) then AddCSLuaFile("last_card/config.lua") end
include("last_card/config.lua")

if (file.Exists("lastcard_config.lua", "LUA")) then
	local base = LASTCARD.Config

	if (SERVER) then AddCSLuaFile("lastcard_config.lua") end
	include("lastcard_config.lua")

	for que, x in pairs(base) do
		if (type(LASTCARD.Config[que]) != type(x)) then LASTCARD.Config[que] = x end
	end
end

for _, archivo in ipairs({"sh_cartas", "sh_mesa", "sh_integracion", "sv_partida", "sv_maquina", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_pose", "cl_juego", "cl_ventanas"}) do
	local lado, ruta = archivo:sub(1, 3), "last_card/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

