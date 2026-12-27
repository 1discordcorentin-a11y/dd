-- oink.industries
-- lua source: addons/ch_cryptocurrencies/lua/ch_cryptocurrencies/shared/currencies/paradox.lua
--[[
	Military RP : monnaie « paradox » (portefeuille du personnage actif, gamemode militaryrp).
	Les achats et ventes passent par le grand livre du gamemode, de façon asynchrone,
	dans ch_cryptocurrencies_trade.lua. AddMoney et TakeMoney directs sont donc refusés.
--]]
local function character( ply )
	return IsValid( ply ) and ply.GetChar and ply:GetChar() or nil
end

local function refuse( ply, amount )
	ErrorNoHalt( "[Cryptos] Mouvement d'argent direct refusé (" .. tostring( amount ) .. ") pour "
		.. ( IsValid( ply ) and ply:SteamID() or "?" ) .. " : passer par le portefeuille MilitaryRP.\n" )
end

CH_CryptoCurrencies.Currencies[ "paradox" ] = {
	Name = "Military RP",

	AddMoney = refuse,

	TakeMoney = refuse,

	GetMoney = function( ply )
		local char = character( ply )
		return char and char:GetMoney() or 0
	end,

	CanAfford = function( ply, amount )
		local char = character( ply )
		return char ~= nil and char:GetMoney() >= amount
	end,

	FormatMoney = function( amount )
		if ParadoxMRP and ParadoxMRP.FormatMoney then
			return ParadoxMRP.FormatMoney( math.floor( tonumber( amount ) or 0 ), CLIENT and LocalPlayer() or nil )
		end
		return tostring( math.floor( tonumber( amount ) or 0 ) )
	end,

	CurrencyAbbreviation = function()
		return ""
	end,
}

