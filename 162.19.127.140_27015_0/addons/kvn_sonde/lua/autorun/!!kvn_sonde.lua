-- oink.industries
-- lua source: addons/kvn_sonde/lua/autorun/!!kvn_sonde.lua
-- KAVEN. La sonde (kvn_sonde) : charge AVANT les autres addons (« !! » passe devant « !kvn_... ») pour voir naitre
-- toutes les minuteries et poser sa mesure sous les surcharges des autres (elles s'enchainent alors dessus).
-- Detail : lua/kvn_sonde/sv_sonde.lua.
if SERVER then
	AddCSLuaFile("kvn_sonde/cl_sonde.lua")
	-- Compile sous un nom HORS de addons/ : GMod nomme une erreur d'apres le premier fichier d'addon de sa pile, et
	-- les enveloppes de la sonde sont sous chaque evenement ; chargee par include, elle prenait le nom des erreurs du
	-- gamemode (« [kvn_sonde] », banc du 29/11/2026).
	local code = file.Read("kvn_sonde/sv_sonde.lua", "LUA")
	local f = code and CompileString(code, "kvn_sonde/sv_sonde.lua", false)
	if isfunction(f) then f() else include("kvn_sonde/sv_sonde.lua") end
else
	include("kvn_sonde/cl_sonde.lua")
end

