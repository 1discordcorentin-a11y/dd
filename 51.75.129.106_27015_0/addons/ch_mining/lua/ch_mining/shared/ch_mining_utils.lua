-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/ch_mining_utils.lua
--[[
	Language functions
--]]
function CH_Mining.LangString( text )
	local translation = text .." (Translation missing)"
	local lang = CH_Mining.Config.Language or "en"
	
	if CH_Mining.Config.Lang[ text ] then
		translation = CH_Mining.Config.Lang[ text ][ lang ]
	end
	
	return translation
end

--[[
	A range of currency functions
--]]
local function CH_Mining_GetCurrency()
	return CH_Mining.Config.Currency or "darkrp"
end

function CH_Mining.AddMoney( ply, amount )
	CH_Mining.Currencies[ CH_Mining_GetCurrency() ].AddMoney( ply, amount )
end

function CH_Mining.TakeMoney( ply, amount )
	CH_Mining.Currencies[ CH_Mining_GetCurrency() ].TakeMoney( ply, amount )
end

function CH_Mining.GetMoney( ply )
	return CH_Mining.Currencies[ CH_Mining_GetCurrency() ].GetMoney( ply )
end

function CH_Mining.CanAfford( ply, amount )
	return CH_Mining.Currencies[ CH_Mining_GetCurrency() ].CanAfford( ply, amount )
end

function CH_Mining.FormatMoney( amount )
	return CH_Mining.Currencies[ CH_Mining_GetCurrency() ].FormatMoney( amount )
end
