-- oink.industries
-- lua source: addons/ark_marcheau/lua/autorun/client/walk_on_water_chat.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

// Made by Hackcraft STEAM_0:1:50714411

if !CLIENT then return end

// I'll probably change this later on, feel free to make the chat fancier for your server if you want
local ChatMessages = {}
ChatMessages[1] = function() chat.AddText(Color(255,221,0), "Walk on Water activated, my Lord!") surface.PlaySound("HL1/fvox/activated.wav") end
ChatMessages[2] = function() chat.AddText(Color(255,221,0), "Walk on Water is already activated, my Lord!") end
ChatMessages[3] = function() chat.AddText(Color(255,221,0), "Walk on Water deactivated, my Lord!") surface.PlaySound("HL1/fvox/deactivated.wav") end
ChatMessages[4] = function() chat.AddText(Color(255,221,0), "Walk on Water is already deactivated, my Lord!") end
ChatMessages[5] = function() surface.PlaySound("items/battery_pickup.wav") end

net.Receive("WalkonWaterChatMessage", function()
	local num = net.ReadInt(16)
	if ChatMessages[num] == nil then return end
	ChatMessages[num]()
end)

