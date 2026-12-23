-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/client/advert_chat.lua
net.Receive( "DarkRP_Advert", function( len, pl )
	local text = net.ReadString()
	local ply = net.ReadEntity()
	if ( IsValid( ply ) and ply:IsPlayer() ) then
		chat.PlaySound()
		chat.AddText( team.GetColor( ply:Team() ), "[Advert] ", team.GetColor( ply:Team() ), ply:Nick(), Color( 255, 255, 255 ), ":", Color( 255,255,0 ), text )
	end
end )
