-- oink.industries
-- lua source: addons/[core][misc]_catvis_client_switch/lua/autorun/client/catvis_client_switch_cl.lua
local catvis_cl_enable_players = CreateClientConVar("catvis_cl_enable_players", "0", true, true)
local catvis_cl_enable_entities = CreateClientConVar("catvis_cl_enable_entities", "0", true, true)
local catvis_cl_ask = CreateClientConVar("catvis_cl_ask", "1", true, false)

local function ask()
	Derma_Query(
		"Включить экспериментальную оптимизацию? Можно будет выключить в настройках в табе\n\nМинимум +50% прирост ФПС\nМаксимум +200% прирост ФПС",
		"Экспериментальная оптимизация Русского мира",
		"Да, дайте фпс",
		function()
			catvis_cl_enable_players:SetBool(true)
			catvis_cl_enable_entities:SetBool(true)
			catvis_cl_ask:SetBool(false)
		end,
		"Не включать",
		function()
			catvis_cl_enable_players:SetBool(false)
			catvis_cl_enable_entities:SetBool(false)
			catvis_cl_ask:SetBool(false)
		end
	)
end

local function tryAsk()
	if catvis_cl_ask:GetBool() then
		ask()
	end
end

hook.Add("InitPostEntity", "Catvis_Ask", tryAsk)

