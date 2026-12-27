-- oink.industries
-- lua source: addons/jma/lua/autorun/magnate_juego.lua
MAGNATE = MAGNATE or {}

if (SERVER) then AddCSLuaFile("magnate/config.lua") end
include("magnate/config.lua")

if (file.Exists("magnate_config.lua", "LUA")) then
	local base = MAGNATE.Config

	if (SERVER) then AddCSLuaFile("magnate_config.lua") end
	include("magnate_config.lua")

	for que, x in pairs(base) do
		if (type(MAGNATE.Config[que]) != type(x)) then MAGNATE.Config[que] = x end
	end
end

for _, archivo in ipairs({"sh_datos", "sh_reglas", "sh_mesa", "sh_integracion", "sv_partida", "sv_maquina", "sv_mesa", "cl_idiomas", "cl_cartas", "cl_mesa", "cl_pose", "cl_juego", "cl_ventanas"}) do
	local lado, ruta = archivo:sub(1, 3), "magnate/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

