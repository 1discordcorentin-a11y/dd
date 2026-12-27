-- oink.industries
-- lua source: addons/jma/lua/autorun/isla_brava.lua
ISLA = ISLA or {}

if (SERVER) then AddCSLuaFile("isla/config.lua") end
include("isla/config.lua")

if (file.Exists("isla_config.lua", "LUA")) then
	local base = ISLA.Config

	if (SERVER) then AddCSLuaFile("isla_config.lua") end
	include("isla_config.lua")

	for que, x in pairs(base) do
		if (type(ISLA.Config[que]) != type(x)) then ISLA.Config[que] = x end
	end
end

for _, archivo in ipairs({"sh_tablero", "sh_reglas", "sh_mesa", "sh_integracion", "sv_partida", "sv_maquina", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_pose", "cl_juego", "cl_ventanas"}) do
	local lado, ruta = archivo:sub(1, 3), "isla/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

