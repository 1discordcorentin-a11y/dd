-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/client/cl_interface.lua
local CFG = Aeris.Restaurant.Config

local COUNT_BITS = 4
local HINT_CHECK = 0.2
local EAT_HINT = {{key = "", text = "Manger"}}

local canEat = false
local nextCheck = 0

local function getEntries()
	local entries = {}
	for i, dish in ipairs(CFG.Dishes) do
		entries[i] = {
			classname = dish.classname,
			name = dish.name .. (dish.portions > 1 and " (" .. dish.portions .. " pers.)" or ""),
			price = dish.price,
			icon = dish.icon
		}
	end

	return entries
end

function Aeris.Restaurant:OpenInterface(npc)
	if not IsValid(npc) then return end

	local counts = {}
	local frame

	local function order(queue)
		net.Start("Aeris.Restaurant:Order")
		net.WriteEntity(npc)
		net.WriteUInt(#queue, COUNT_BITS)
		for _, index in ipairs(queue) do net.WriteUInt(index, COUNT_BITS) end
		net.SendToServer()
		frame:Close()
	end

	local function getQueue(only)
		local queue = {}
		for index, dish in ipairs(CFG.Dishes) do
			if only and only ~= dish.classname then continue end

			for _ = 1, counts[dish.classname] or 0 do queue[#queue + 1] = index end
		end

		return queue
	end

	frame = Aeris.NPC.UI.OpenShop(self, npc, {
		GetTotalColor = Aeris.NPC.UI.GetPriceColor,
		action = "Choisir",
		actionAll = "Commander",
		GetEntries = getEntries,
		GetRarity = function(classname) return CFG.Dishes[CFG.DishIndexes[classname]].color end,
		GetCount = function(entry) return counts[entry.classname] or 0 end,
		AddCount = function(entry, amount)
			if amount > 0 and #getQueue() >= CFG.MaxDishes then return end

			counts[entry.classname] = math.max((counts[entry.classname] or 0) + amount, 0)
		end,
		Run = function(entry) order(getQueue(entry.classname)) end,
		RunAll = function() order(getQueue()) end
	})
end

function Aeris.Restaurant.GetEatHint(ply)
	if IsValid(ply:GetNWEntity("Aeris.Restaurant.Dish")) then return "Poser la fourchette" end

	return Aeris.Restaurant.FindDish(ply) and "Manger" or nil
end

hook.Add("HUDPaint", "aeris/restaurant/pokemon-hint", function()
	local ply = LocalPlayer()
	if not Aeris.Fight.IsPokemonPlayer(ply) then return end

	if RealTime() >= nextCheck then
		nextCheck = RealTime() + HINT_CHECK
		canEat = not IsValid(ply:GetNWEntity("Aeris.Restaurant.Dish")) and Aeris.Restaurant.FindDish(ply) ~= nil
	end
	if not canEat then return end

	EAT_HINT[1].key = string.upper(input.LookupBinding("+use") or "e")
	Aeris.HUD.DrawKeyHints(EAT_HINT)
end)

