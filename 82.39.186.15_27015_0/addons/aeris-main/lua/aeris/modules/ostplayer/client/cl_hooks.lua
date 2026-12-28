-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ostplayer/client/cl_hooks.lua
hook.Add("PostDrawTranslucentRenderables", "Aeris.Musique.DrawRadiusHint", function()
    if not Aeris or not Aeris.Musique then return end
    if Aeris.Musique.PlayMode ~= "tous" and Aeris.Musique.PlayMode ~= "autour" then return end
    if not (Aeris.Musique.IsMenuOpen and Aeris.Musique:IsMenuOpen()) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local pos = ply:GetPos() + Vector(0,0,2)
    local radius = (Aeris.Musique.RadiusFrac or 0.3) * (Aeris.Musique.RadiusMax or 2000)
    render.SetColorMaterial()
    render.DrawWireframeSphere(pos, radius, 48, 48, Color(255,0,0,210), true)
end)

local cdMusique = 0
hook.Add("PlayerButtonDown", "Aeris.Musique:ToggleOnN", function(ply, button)
	if not IsFirstTimePredicted() then return end
	if ply ~= LocalPlayer() then return end
	if cdMusique > CurTime() then return end
	cdMusique = CurTime() + 1
	if not Aeris or not Aeris.Musique then return end
	local cvar = GetConVar and GetConVar("aeris_music_menu_key")
    local code = (cvar and cvar:GetInt()) or KEY_N
	if button == code then
		if Aeris.Musique.IsMenuOpen and Aeris.Musique:IsMenuOpen() then
			Aeris.Musique:CloseMenu()
		elseif Aeris.Musique.OpenMenu then
			Aeris.Musique:OpenMenu()
		end
	end
end)

