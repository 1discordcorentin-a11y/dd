-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/sniffer/cl_sniffer.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

if SERVER then return end
zgo2 = zgo2 or {}
zgo2.Sniffer = zgo2.Sniffer or {}
local effect_duration = 0
local IllegalItems = {}

local function AddIllegalItem(ent)
	local d_data = zgo2.Sniffer.Items[ ent:GetClass() ]
	if not d_data.check(ent) then return end

	table.insert(IllegalItems, {
		ent = ent,
		pos = ent:GetPos() + Vector(0, 0, 15),
		color = d_data.color,
		mat = d_data.icon
	})
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

net.Receive("zgo2_sniffer_check", function(len)
	IllegalItems = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

	for k, v in pairs(ents.FindInSphere(LocalPlayer():GetPos(), zgo2.config.Sniffer.distance)) do
		if IsValid(v) and zgo2.Sniffer.Items[ v:GetClass() ] then
			AddIllegalItem(v)
		end
	end

	effect_duration = zgo2.config.Sniffer.duration * 100

	zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")
	zclib.Hook.Add("HUDPaint", "zgo2_Sniffer", zgo2.Sniffer.Draw)

	zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")
	zclib.Hook.Add("RenderScreenspaceEffects", "zgo2_Sniffer", zgo2.Sniffer.ScreenEffect)

	timer.Remove("zgo2_sniffer_counter")
	timer.Create("zgo2_sniffer_counter", 0.1, 0, function()
		if (effect_duration or 0) > 0 then
			effect_duration = effect_duration - 10
		else
			timer.Remove("zgo2_sniffer_counter")
		end
	end)
end)

function zgo2.Sniffer.ScreenEffect()
	if effect_duration <= 0 then
		zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")

		return
	end

	local ply = LocalPlayer()

	if not IsValid(ply) then
		zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")

		return
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

	if not ply:Alive() then
		zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")

		return
	end

	local strength = math.Clamp((1 / 500) * effect_duration, 0, 1)

	local tab = {
		[ "$pp_colour_addr" ] = 0,
		[ "$pp_colour_addg" ] = 0,
		[ "$pp_colour_addb" ] = 0,
		[ "$pp_colour_brightness" ] = -0.1 * strength,
		[ "$pp_colour_contrast" ] = 1 + (0.5 * strength),
		[ "$pp_colour_colour" ] = 1 - (0.5 * strength),
		[ "$pp_colour_mulr" ] = 0,
		[ "$pp_colour_mulg" ] = 0,
		[ "$pp_colour_mulb" ] = 0,
	}

	DrawColorModify(tab)
end

function zgo2.Sniffer.Draw()
	if effect_duration <= 0 then
		zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")

		return
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

	local ply = LocalPlayer()

	if not IsValid(ply) then
		zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")

		return
	end

	if not ply:Alive() then
		zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")

		return
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

	for k, v in pairs(IllegalItems) do
		local pos = v.pos:ToScreen()
		if zclib.util.InDistance(ply:GetPos(), v.pos, 100) then continue end
		if zclib.util.InDistance(ply:GetPos(), v.pos, zgo2.config.Sniffer.distance) == false then continue end
		local strength = math.Clamp((1 / 300) * effect_duration, 0, 1)
		local color = v.color
		color.a = 255 * strength
		surface.SetDrawColor(color.r, color.g, color.b, color.a)
		surface.SetMaterial(v.mat)
		surface.DrawTexturedRect(pos.x - 25, pos.y - 25, 50, 50)
	end
end

