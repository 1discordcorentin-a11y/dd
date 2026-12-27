-- oink.industries
-- lua source: addons/ch_cryptocurrencies/lua/ch_cryptocurrencies/shared/currencies/darkrp.lua
CH_CryptoCurrencies.Currencies[ "darkrp" ] = {
	Name = "DarkRP Money",

	AddMoney = function( ply, amount )
		ply:addMoney( amount )
	end,
	
	TakeMoney = function( ply, amount )
		ply:addMoney( amount * -1 )
	end,
	
	GetMoney = function( ply )
		return ply:getDarkRPVar( "money" )
	end,
	
	CanAfford = function( ply, amount )
		return ply:canAfford( amount )
	end,
	
	FormatMoney = function( amount )
		return DarkRP.formatMoney( amount )
	end,
	
	CurrencyAbbreviation = function()
		return CH_CryptoCurrencies.Config.ExchangeRateCurrency
	end,
}
