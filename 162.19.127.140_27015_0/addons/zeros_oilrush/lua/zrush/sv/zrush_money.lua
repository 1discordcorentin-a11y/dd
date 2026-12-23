-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_money.lua
if !SERVER then return end
zrush = zrush || {}
zrush.f = zrush.f || {}

function zrush.f.GiveMoney(ply,money)

	// Give the player the Cash
	if(zrush.config.selectedGamemode == "DarkRP")then
		ply:addMoney(money)
	elseif(zrush.config.selectedGamemode == "NutScript")then
		ply:getChar():giveMoney(money)
	elseif(zrush.config.selectedGamemode == "BaseWars")then
		ply:GiveMoney(money)
	end
end

function zrush.f.TakeMoney(ply,money)

	// Give the player the Cash
	if(zrush.config.selectedGamemode == "DarkRP")then
		ply:addMoney(-money)
	elseif(zrush.config.selectedGamemode == "NutScript")then
		ply:getChar():takeMoney(money)
	elseif(zrush.config.selectedGamemode == "BaseWars")then
		ply:GiveMoney(-money)
	end
end

function zrush.f.HasMoney(ply,money)

	// Give the player the Cash
	if(zrush.config.selectedGamemode == "DarkRP")then
		if((ply:getDarkRPVar("money") || 0) >= money)then
			return true
		else
			return false
		end
	elseif(zrush.config.selectedGamemode == "NutScript")then
		if(ply:getChar():hasMoney(money))then
			return true
		else
			return false
		end
	elseif(zrush.config.selectedGamemode == "BaseWars")then
		if((ply:GetMoney() || 0) >= money)then
			return true
		else
			return false
		end
	end
end

