-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/tent/cl_tent.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Tent = zgo2.Tent or {}
zgo2.Tent.List = zgo2.Tent.List or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	Growboxes are used for small scale grow operations
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

*/
function zgo2.Tent.Initialize(Tent)
	Tent:DrawShadow(false)
	Tent:DestroyShadow()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

	timer.Simple(0.2, function()
		if IsValid(Tent) then
			Tent.m_Initialized = true
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

/*
	Draw ui and light stuff
*/
function zgo2.Tent.OnDraw(Tent)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Tent:GetPos(), LocalPlayer():GetPos(), 600) == false then return end
end

function zgo2.Tent.OnThink(Tent)
	zgo2.Tent.List[Tent] = true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

