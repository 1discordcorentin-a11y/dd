-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/currencies/bricks_credit_store.lua
CH_Mining.Currencies[ "bricks_credit_store" ] = {
	Name = "Bricks Credit Store",
	
	AddMoney = function( ply, amount )
		ply:AddBRCS_Credits( amount )
	end,
	
	TakeMoney = function( ply, amount )
		ply:RemoveBRCS_Credits( amount )
	end,
	
	GetMoney = function( ply )
		return ply:GetBRCS_Credits()
	end,
	
	CanAfford = function( ply, amount )
		return ply:GetBRCS_Credits() >= amount
	end,
	
	FormatMoney = function( amount )
		return BRICKSCREDITSTORE.FormatCredits( amount, true )
	end,
}
