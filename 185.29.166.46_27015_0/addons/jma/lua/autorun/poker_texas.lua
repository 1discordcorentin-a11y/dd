-- oink.industries
-- lua source: addons/jma/lua/autorun/poker_texas.lua
POKER = POKER or {}

for _, archivo in ipairs({"sh_reglas", "sh_mesa", "sh_integracion", "sv_plata", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_pose", "cl_juego"}) do
	local lado, ruta = archivo:sub(1, 3), "poker/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

