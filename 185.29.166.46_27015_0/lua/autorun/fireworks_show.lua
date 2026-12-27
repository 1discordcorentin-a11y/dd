-- oink.industries
-- lua source: lua/autorun/fireworks_show.lua
FUEGOS = FUEGOS or {}

if (SERVER) then AddCSLuaFile("fireworks_show/config.lua") end
include("fireworks_show/config.lua")

if (file.Exists("fireworks_config.lua", "LUA")) then
	local base = FUEGOS.Config

	if (SERVER) then AddCSLuaFile("fireworks_config.lua") end
	include("fireworks_config.lua")

	for que, x in pairs(base) do
		if (type(FUEGOS.Config[que]) != type(x) and !(que == "Reusable" and isbool(FUEGOS.Config[que]))) then
			FUEGOS.Config[que] = x
		elseif (istable(x)) then
			for cual, y in pairs(x) do if (FUEGOS.Config[que][cual] == nil) then FUEGOS.Config[que][cual] = y end end
		end
	end
end

for _, archivo in ipairs({"sh_piezas", "sv_lanza", "sv_programas", "cl_idiomas", "cl_efectos", "cl_piezas", "cl_menu", "sh_entidad", "sh_estrellita", "sh_integracion"}) do
	local lado, ruta = archivo:sub(1, 3), "fireworks_show/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

