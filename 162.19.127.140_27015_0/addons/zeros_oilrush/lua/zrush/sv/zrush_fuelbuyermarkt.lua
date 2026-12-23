-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_fuelbuyermarkt.lua
if !SERVER then return end
zrush = zrush || {}
zrush.f = zrush.f || {}
zrush.f.FuelBuyer = zrush.f.FuelBuyer || {}

local function zrush_ChangeFuelMarkt()
	for k, v in pairs(ents.FindByClass( "zrush_fuelbuyer_npc" ) ) do
		if(IsValid(v))then
			v:RefreshBuyRate()
		end
	end
end

local function Check_FuelBuyerMarkt_TimerExist()
	if timer.Exists("zrush_fuelbuyermarkt_id") == false then
		timer.Create("zrush_fuelbuyermarkt_id",zrush.config.FuelBuyer.RefreshRate,0,zrush_ChangeFuelMarkt)
	end
end
hook.Add( "InitPostEntity", "zrush_fuelbuyermarkt_OnMapLoad", Check_FuelBuyerMarkt_TimerExist )

util.AddNetworkString( "zrush_OpenSellFuelUI_net" )
util.AddNetworkString( "zrush_CloseSellFuelUI_net" )
util.AddNetworkString( "zrush_SellFuel_net" )
util.AddNetworkString( "zrush_UpdateSellFuelUI_net" )

net.Receive("zrush_SellFuel_net",function(len,ply)

    local entIndex = net.ReadFloat()
	local soldFuelIndex = net.ReadInt(16)
	local sellAll = net.ReadBool()
    local ent = Entity(entIndex)

    // Add checks for disdtance, is owner
	// SECU: vente a distance / entite arbitraire / type de carburant invalide
	if(!IsValid(ent) || ent:GetClass() ~= "zrush_fuelbuyer_npc" || ent:GetPos():Distance(ply:GetPos()) > 300)then return end
	if(!zrush.Fuel[soldFuelIndex])then return end
	local owned = ply:zrush_GetFuelBarrels()[soldFuelIndex]
	if(!owned || owned <= 0)then return end

	zrush.f.FuelBuyer.SellFuel(ent,ply,soldFuelIndex,entIndex,sellAll)
end)

function zrush.f.FuelBuyer.SellFuel(fuelnpc,ply,id,entIndex,sellAll)

	local playerFuelTable = {}
	table.CopyFromTo( ply:zrush_GetFuelBarrels(), playerFuelTable )

	local fuelAmount = playerFuelTable[id]
	local sellAmount = 0
	if(fuelAmount >= zrush.config.FuelBuyer.SellAmount)then
		if(sellAll)then
			sellAmount = fuelAmount
		else
			sellAmount = zrush.config.FuelBuyer.SellAmount
		end
	else
		sellAmount = fuelAmount
	end

	ply:zrush_SoldFuelBarrel(id,sellAmount)
	ply:zrush_RemoveFuelBarrel(id,sellAmount)

	local sellProfit = fuelnpc:GetPrice_Mul() / 100
	local Earning = (zrush.Fuel[id].price*sellAmount) * sellProfit

	// Give the player the Cash
	zrush.f.GiveMoney(ply,Earning)
	local str = zrush.language.NPC["YouSold"]
	str = string.Replace( str, "$Amount", tostring(math.Round(sellAmount)))
	str = string.Replace( str, "$UoM", zrush.config.UoM)
	str = string.Replace( str, "$Fuelname", zrush.Fuel[id].name)
	str = string.Replace( str, "$Earning", tostring(math.Round(Earning)))
	str = string.Replace( str, "$Currency", zrush.config.Currency)
	zrush.f.Notify( ply, str, 0 )
	zrush_CreateEffectTable(nil,"zrush_sfx_cash01",ply,ply:GetAngles(),ply:GetPos())

	//Vrondakis
	if(LevelSystemConfiguration || manolis)then
		ply:addXP( zrush.config.Vrondakis["Selling"].XP * sellAmount, " ", true)
	end

	// Play the Sell Animation
	fuelnpc:AnimSequence(
	zrush.config.FuelBuyer.anim_sell[ math.random( #zrush.config.FuelBuyer.anim_sell ) ],
	zrush.config.FuelBuyer.anim_idle[ math.random( #zrush.config.FuelBuyer.anim_idle ) ],
	1)

	net.Start("zrush_UpdateSellFuelUI_net")
	net.WriteFloat(entIndex)
	net.WriteTable(ply:zrush_GetFuelBarrels())
	net.Send( ply )
end

