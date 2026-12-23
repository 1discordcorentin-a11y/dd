-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/npc/cl_npc.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.NPC = zgo2.NPC or {}
zgo2.NPC.List = zgo2.NPC.List or {}

/*

	Players can buy bongs and sell weed at the npc

*/

function zgo2.NPC.Initialize(NPC)

end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

function zgo2.NPC.Draw(NPC)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

	local name = NPC:GetClass() == "zgo2_npc" and zgo2.language[ "Weed Dealer" ] or zgo2.language[ "Export Manager" ]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	zgo2.HUD.Draw(NPC,function()
		local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_big")) * 1.2
		draw.RoundedBox(0, -boxSize / 2, -35, boxSize, 70, zclib.colors["black_a100"])
		draw.SimpleText(name, zclib.GetFont("zclib_world_font_big"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		zclib.util.DrawOutlinedBox(-boxSize / 2, -35, boxSize, 70, 4, color_white)
	end)
end

