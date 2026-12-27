-- oink.industries
-- lua source: addons/jma/lua/autorun/ajedrez_clasico.lua
AJEDREZ = AJEDREZ or {}

if (SERVER) then AddCSLuaFile("ajedrez/config.lua") end
include("ajedrez/config.lua")

if (file.Exists("ajedrez_config.lua", "LUA")) then
	local base = AJEDREZ.Config

	if (SERVER) then AddCSLuaFile("ajedrez_config.lua") end
	include("ajedrez_config.lua")

	for que, x in pairs(base) do
		if (type(AJEDREZ.Config[que]) != type(x)) then AJEDREZ.Config[que] = x end
	end
end

for _, archivo in ipairs({"sh_reglas", "sh_mesa", "sh_integracion", "sv_maquina", "sv_partida", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_pose", "cl_juego", "cl_ventanas"}) do
	local lado, ruta = archivo:sub(1, 3), "ajedrez/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

