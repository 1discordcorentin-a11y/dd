-- oink.industries
-- lua source: addons/jma/lua/autorun/ruleta_casino.lua
RULETA = RULETA or {}

if (SERVER) then AddCSLuaFile("ruleta/config.lua") end
include("ruleta/config.lua")

if (file.Exists("ruleta_config.lua", "LUA")) then
	local base = RULETA.Config

	if (SERVER) then AddCSLuaFile("ruleta_config.lua") end
	include("ruleta_config.lua")

	for que, x in pairs(base) do
		if (type(RULETA.Config[que]) != type(x)) then
			RULETA.Config[que] = x
		elseif (istable(x) and !x[1]) then
			for cual, y in pairs(x) do if (RULETA.Config[que][cual] == nil) then RULETA.Config[que][cual] = y end end
		end
	end
end

for _, archivo in ipairs({"sh_reglas", "sh_mesa", "sh_integracion", "sv_plata", "sv_mesa", "cl_idiomas", "cl_giro", "cl_mesa", "cl_pose", "cl_juego"}) do
	local lado, ruta = archivo:sub(1, 3), "ruleta/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

