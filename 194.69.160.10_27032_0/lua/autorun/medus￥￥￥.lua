-- oink.industries
-- lua source: lua/autorun/medusååå.lua
player_manager.AddValidModel( "Smite Medusa", "models/player/aileri_medusa.mdl" )
player_manager.AddValidHands( "Smite Medusa", "models/weapons/aileri_medusa_arms.mdl", 0, "00000000"  )

hook.Add("PlayerSpawn","MedUSÅÅÅÅHandSkin",function( ply )
	timer.Simple(0, function()
		if !IsValid(ply) then return end

		if ply:GetModel()!="models/player/aileri_medusa.mdl" then return end

		local hands = ply:GetHands()
		if !IsValid(hands) then return end

		hands:SetSkin(ply:GetSkin())
	end)
end)
