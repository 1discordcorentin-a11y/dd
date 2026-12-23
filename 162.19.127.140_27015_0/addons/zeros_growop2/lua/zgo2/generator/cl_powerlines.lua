-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/generator/cl_powerlines.lua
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

		// Render the rope
		if to then
			local r_start = from

			// Create rope points
			if ent.LinePoints == nil then
				ent.LinePoints = zclib.Rope.Setup(Length, r_start)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

			// Updates the Rope points to move physicly
			if ent.LinePoints and table.Count(ent.LinePoints) > 0 then
				zclib.Rope.Update(ent.LinePoints, r_start, to, Length, gravity, damping)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

			// Draw the rope
			zclib.Rope.Draw(ent.LinePoints, r_start, to, Length, rope_beam, nil, color_white,2)
		else
			ent.LinePoints = nil
		end
	else
		ent.LinePoints = nil
	end
end

