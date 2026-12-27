-- oink.industries
-- lua source: addons/jma/lua/autorun/blackjack_casino.lua
BLACKJACK = BLACKJACK or {}

if (SERVER) then AddCSLuaFile("blackjack/config.lua") end
include("blackjack/config.lua")

if (file.Exists("blackjack_config.lua", "LUA")) then
	local base = BLACKJACK.Config

	if (SERVER) then AddCSLuaFile("blackjack_config.lua") end
	include("blackjack_config.lua")

	for que, x in pairs(base) do
		if (type(BLACKJACK.Config[que]) != type(x)) then
			BLACKJACK.Config[que] = x
		elseif (istable(x) and !x[1]) then
			for cual, y in pairs(x) do if (BLACKJACK.Config[que][cual] == nil) then BLACKJACK.Config[que][cual] = y end end
		end
	end
end

for _, archivo in ipairs({"sh_reglas", "sh_mesa", "sh_integracion", "sv_plata", "sv_mesa", "cl_idiomas", "cl_mesa", "cl_pose", "cl_juego"}) do
	local lado, ruta = archivo:sub(1, 3), "blackjack/" .. archivo .. ".lua"

	if (SERVER and lado != "sv_") then AddCSLuaFile(ruta) end
	if (lado == "sh_" or lado == (SERVER and "sv_" or "cl_")) then include(ruta) end
end

