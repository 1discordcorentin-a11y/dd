-- oink.industries
-- lua source: addons/jma/lua/autorun/tragamonedas_casino.lua
TRAGA = TRAGA or {}

if (SERVER) then AddCSLuaFile("tragamonedas/config.lua") end
include("tragamonedas/config.lua")

if (file.Exists("tragamonedas_config.lua", "LUA")) then
	local base = TRAGA.Config

	if (SERVER) then AddCSLuaFile("tragamonedas_config.lua") end
	include("tragamonedas_config.lua")

	for que, x in pairs(base) do
		if (type(TRAGA.Config[que]) != type(x)) then
			TRAGA.Config[que] = x
		elseif (istable(x) and !x[1]) then
			for cual, y in pairs(x) do if (TRAGA.Config[que][cual] == nil) then TRAGA.Config[que][cual] = y end end
		end
	end
end

for _, archivo in ipairs({"sh_reglas", "sh_mesa", "sh_integracion", "sv_plata", "sv_pozo", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_rodillos", "cl_pose", "cl_juego"}) do
	local lado, ruta = archivo:sub(1, 3), "tragamonedas/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

