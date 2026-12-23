-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_eventmanager.lua
if !SERVER then return end
zrush = zrush || {}
zrush.f = zrush.f || {}

function zrush.f.EventManager_TimerExist()
	if timer.Exists("zrush_eventmanager_id") == false then
		timer.Create("zrush_eventmanager_id",zrush.config.EventManager_Interval,0,zrush.f.TriggerEvent)
	end
end

hook.Add( "InitPostEntity", "zrush_eventmanager_OnMapLoad", zrush.f.EventManager_TimerExist )

local eventEntity = {}
// These are gonna use the jamchance of the drill hole
eventEntity["zrush_drilltower"] = true
eventEntity["zrush_pump"] = true

// This is gonna use a overhead event
eventEntity["zrush_refinery"] = true
eventEntity["zrush_burner"] = true


function zrush.f.TriggerEvent()
	for k, v in pairs(ents.GetAll() ) do
		if(IsValid(v) && eventEntity[v:GetClass()])then
			zrush.f.CheckEvent(v)
		end
	end
end


function zrush.f.CheckEvent(ent)
	local entClass = ent:GetClass()
	local EventPool = {}
	local HasEvent

	if(entClass == "zrush_drilltower" || entClass == "zrush_pump")then

		if(ent:ReadyForEvent())then
			local jamChance = math.Round(zrush.f.zrush_ReturnBoostValue(ent.MachineID,"AntiJamBoost",ent))

			for i = 1, jamChance do
				table.insert(EventPool, true)
			end
			for i = 1, (100 - jamChance) do
				table.insert(EventPool, false)
			end

			HasEvent = table.Random(EventPool)
			if(HasEvent)then
				zrush.f.JamEvent(ent)
			end
		end
	elseif(entClass == "zrush_refinery" || entClass == "zrush_burner")then
		if(ent:ReadyForEvent())then
			local overheatChance = math.Round(zrush.f.zrush_ReturnBoostValue(ent.MachineID,"CoolingBoost",ent))

			for i = 1, overheatChance do
				table.insert(EventPool, true)
			end
			for i = 1, (100 - overheatChance) do
				table.insert(EventPool, false)
			end

			HasEvent = table.Random(EventPool)
			if(HasEvent)then
				zrush.f.HeatEvent(ent)
			end
		end
	end
end

function zrush.f.JamEvent(ent)
	zrush.f.debug("JamEvent ("..ent:EntIndex()..")")
	ent:JamMachine()
end

function zrush.f.HeatEvent(ent)
	zrush.f.debug("HeatEvent ("..ent:EntIndex()..")")
	ent:OverHeatMachine()
end

