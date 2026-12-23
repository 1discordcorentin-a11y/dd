-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/generic/cl_item_hud.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.HUD = zgo2.HUD or {}

function zgo2.HUD.Draw(ent,func,scale)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	local height = ((ent:OBBMaxs().z + ent:OBBMins().z) / 2) + 10
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	cam.Start3D2D(ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, height + 1 * math.sin(CurTime() * 2)), zclib.HUD.GetLookAngles(),scale or 0.1)
		pcall(func)
	cam.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

