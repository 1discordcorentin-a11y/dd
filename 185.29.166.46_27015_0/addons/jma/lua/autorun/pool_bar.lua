-- oink.industries
-- lua source: addons/jma/lua/autorun/pool_bar.lua
POOLBAR = POOLBAR or {}

if (SERVER) then AddCSLuaFile("pool/config.lua") end
include("pool/config.lua")

if (file.Exists("pool_config.lua", "LUA")) then
	local base = POOLBAR.Config

	if (SERVER) then AddCSLuaFile("pool_config.lua") end
	include("pool_config.lua")

	for que, x in pairs(base) do
		if (type(POOLBAR.Config[que]) != type(x)) then POOLBAR.Config[que] = x end
	end
end

for _, archivo in ipairs({"sh_fisica", "sh_reglas", "sh_mesa", "sh_integracion", "sv_maquina", "sv_partida", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_pose", "cl_juego", "cl_ventanas"}) do
	local lado, ruta = archivo:sub(1, 3), "pool/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

