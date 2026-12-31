-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/generator/cl_powerlines.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.PowerLines = zgo2.PowerLines or {}
zgo2.PowerLines.List = zgo2.PowerLines.List or {}

/*

	Powerlines  just visually show cables between connected ents (Generator / Lamp)

*/
local gravity = Vector(0, 0, -0.2)
local damping = 0.5
local Length = 12
function zgo2.PowerLines.PreDraw()
	for ent,_ in pairs(zgo2.Generator.List) do
        if not IsValid(ent) then
			continue
		end

		if not ent.m_Initialized then continue end

		if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), 1000) == false then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

		if ent.ConnectedEntities then
			for k,v in pairs(ent.ConnectedEntities) do
				zgo2.PowerLines.Draw(ent,k)
			end
		end
    end
end

local rope_beam = Material("zerochain/zgo2/cable/cable_power")
local BatteryPos = {
	["models/zerochain/props_growop2/zgo2_led_lamp01.mdl"] = Vector(18,0,2),
	["models/zerochain/props_growop2/zgo2_led_lamp02.mdl"] = Vector(18,0,2),
	["models/zerochain/props_growop2/zgo2_led_lamp03.mdl"] = Vector(18,0,2),
	["models/zerochain/props_growop2/zgo2_sodium_lamp01.mdl"] = Vector(18,0,2),
	["models/zerochain/props_growop2/zgo2_sodium_lamp02.mdl"] = Vector(18,0,2),
	["models/zerochain/props_growop2/zgo2_sodium_lamp03.mdl"] = Vector(18,0,2),
	["models/zerochain/props_growop2/zgo2_tent_led_lamp.mdl"] = Vector(-30,25,-65),
	["models/zerochain/props_growop2/zgo2_tent_sodium_lamp.mdl"] = Vector(-30,25,-65),

	["models/zerochain/props_growop2/zgo2_weedcruncher.mdl"] = Vector(5,-25,0),
	["models/zerochain/props_growop2/zgo2_pump.mdl"] = Vector(0,0,0),
}
local vec01 = Vector(18,0,2)
function zgo2.PowerLines.GetBatteryPos(ent)
	return BatteryPos[ent:GetModel()] or vec01
end

local vec02 = Vector(0,0,5)
function zgo2.PowerLines.Draw(gen,ent)
	if IsValid(gen) and IsValid(ent) then

		local from = gen:LocalToWorld(vec02)
		local to = ent:LocalToWorld(zgo2.PowerLines.GetBatteryPos(ent))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

		// Render the rope
		if to then
			local r_start = from

			// Create rope points
			if ent.LinePoints == nil then
				ent.LinePoints = zclib.Rope.Setup(Length, r_start)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

			// Updates the Rope points to move physicly
			if ent.LinePoints and table.Count(ent.LinePoints) > 0 then
				zclib.Rope.Update(ent.LinePoints, r_start, to, Length, gravity, damping)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 57ee05763e1c85b121867369e5e7684f39b805285390f4a706f251d7186fe2df
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

			// Draw the rope
			zclib.Rope.Draw(ent.LinePoints, r_start, to, Length, rope_beam, nil, color_white,2)
		else
			ent.LinePoints = nil
		end
	else
		ent.LinePoints = nil
	end
end

