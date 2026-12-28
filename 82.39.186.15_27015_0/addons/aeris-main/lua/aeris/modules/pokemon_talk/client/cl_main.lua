-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_talk/client/cl_main.lua
hook.Add("PlayerButtonDown", "Aeris.PokemonTalk:OpenMenu", function(ply, button)
	if ply ~= LocalPlayer() then return end
    if not IsFirstTimePredicted() then return end
	if button != Aeris.Bind:GetBindCode("aeris_pokemon_talkmode") then return end

    if LocalPlayer():GetCharacterType() != "pokemon" then return end
	
	net.Start("Aeris.PokemonTalk:ToggleTalkMode")
    net.SendToServer()
end)
