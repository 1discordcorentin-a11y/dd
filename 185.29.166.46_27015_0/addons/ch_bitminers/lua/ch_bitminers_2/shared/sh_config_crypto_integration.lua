-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/shared/sh_config_crypto_integration.lua
--[[
	CRYPTO CURRENCIES BY CRAP-HEAD
	This will overwrite the bitcoin rate used in this addon.
	
	It will also withdraw your mined bitcoins to your crypto wallet instead of paying out in darkrp money immediately.
	
	ONLY ENABLE THIS IF YOU OWN https://www.gmodstore.com/market/view/cryptos
--]]
CH_Bitminers.Config.IntegrateCryptoCurrencies = true -- Military RP : addon ch_cryptocurrencies adapté au gamemode Paradox

-- Which crypto should we mine by default? It's important that you have this in your cryptos configuration!
CH_Bitminers.Config.DefaultCryptoToMine = "EOR" -- Military RP : E-OR (cours de l'or), comme avant les cryptos

-- How many dollars should we mine on each interval in USD?
-- This will be converted to the respective crypto that we're mining.
CH_Bitminers.Config.IntegrateCryptoDefaultMinedPer = 100

-- How many USD are mined on each interval based on their usergroup.
-- This will be converted to the respective crypto that we're mining.
CH_Bitminers.Config.IntegrateCryptoMinedPer = {
	["vip"] = 200,
	["gold_member"] = 300,
	["admin"] = 400,
	["superadmin"] = 500,
	["owner"] = 600,
}
