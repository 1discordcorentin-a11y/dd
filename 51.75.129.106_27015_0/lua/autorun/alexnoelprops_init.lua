-- oink.industries
-- lua source: lua/autorun/alexnoelprops_init.lua
local cvar = CreateConVar("rpprops_hide", -1, {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Show Alex Noel Props in the spawnmenu")

if SERVER then

	if (cvar:GetInt() == -1) then -- Default convars don't seem to be sent to clients
		cvar:SetInt(0)
	end

else

	local models = {
		["Panneau De Signialisation Francais"] = {
		"models/coldfusion/signs/construction_barrier_2.mdl",
		"models/coldfusion/signs/traffic_cone_1_large.mdl",
		"models/coldfusion/signs/traffic_cone_1_medium.mdl",
		"models/coldfusion/signs/traffic_cone_1_small.mdl",
		"models/coldfusion/signs/traffic_cone_3_large.mdl",
		"models/coldfusion/signs/traffic_cone_3_medium.mdl",
		"models/coldfusion/signs/traffic_cone_3_small.mdl",
		"models/coldfusion/signs/traffic_cone_4_large.mdl",
		"models/coldfusion/signs/traffic_cone_4_medium.mdl",
		"models/coldfusion/signs/traffic_cone_4_small.mdl",
		"models/coldfusion/signs/trafficdelineatorpost.mdl",
		"models/rusroadsigns/znak_pole__100x5000.mdl",
        "models/rusroadsigns/znak_pole__50x2500.mdl",
        "models/rusroadsigns/znak_pole__75x2000__temp.mdl",
        "models/rusroadsigns/znak_pole__75x2500.mdl",
        "models/rusroadsigns/znak_pole__75x2500__temp.mdl",
        "models/rusroadsigns/znak_pole__75x3000.mdl",
        "models/rusroadsigns/znak_pole__75x3000__temp.mdl",
        "models/rusroadsigns/znak_pole__75x3500.mdl",
        "models/rusroadsigns/znak_pole__75x3500__temp.mdl",
        "models/rusroadsigns/znak_pole__75x4000.mdl",
        "models/rusroadsigns/znak_pole_plus_cantilever.mdl",
        "models/rusroadsigns/znak_rack.mdl",
        "models/rusroadsigns/znak_tripod__a.mdl",
        "models/rusroadsigns/znak_tripod__b.mdl",
        "models/props_generic/fireexit_sign_ceiling.mdl",
		"models/props_generic/fireexit_sign_wall.mdl",
		"models/props_junk/wetfloorsign.mdl",
		"models/rusroadsigns/1/ru_znak__1-1.mdl",
		"models/rusroadsigns/1/ru_znak__1-10.mdl",
		"models/rusroadsigns/1/ru_znak__1-11.mdl",
		"models/rusroadsigns/1/ru_znak__1-12.mdl",
		"models/rusroadsigns/1/ru_znak__1-13.mdl",
		"models/rusroadsigns/1/ru_znak__1-14.mdl",
		"models/rusroadsigns/1/ru_znak__1-15.mdl",
		"models/rusroadsigns/1/ru_znak__1-16.mdl",
		"models/rusroadsigns/1/ru_znak__1-17.mdl",
		"models/rusroadsigns/1/ru_znak__1-18.mdl",
		"models/rusroadsigns/1/ru_znak__1-19.mdl",
		"models/rusroadsigns/1/ru_znak__1-2.mdl",
		"models/rusroadsigns/1/ru_znak__1-20-1.mdl",
		"models/rusroadsigns/1/ru_znak__1-20-2.mdl",
		"models/rusroadsigns/1/ru_znak__1-20-3.mdl",
		"models/rusroadsigns/1/ru_znak__1-21.mdl",
		"models/rusroadsigns/1/ru_znak__1-22.mdl",
		"models/rusroadsigns/1/ru_znak__1-23.mdl",
		"models/rusroadsigns/1/ru_znak__1-24.mdl",
		"models/rusroadsigns/1/ru_znak__1-25.mdl",
		"models/rusroadsigns/1/ru_znak__1-26.mdl",
		"models/rusroadsigns/1/ru_znak__1-27.mdl",
		"models/rusroadsigns/1/ru_znak__1-28.mdl",
		"models/rusroadsigns/1/ru_znak__1-29.mdl",
		"models/rusroadsigns/1/ru_znak__1-30.mdl",
		"models/rusroadsigns/1/ru_znak__1-31.mdl",
		"models/rusroadsigns/1/ru_znak__1-32.mdl",
		"models/rusroadsigns/1/ru_znak__1-33.mdl",
		"models/rusroadsigns/1/ru_znak__1-34__a.mdl",
		"models/rusroadsigns/1/ru_znak__1-34__b.mdl",
		"models/rusroadsigns/1/ru_znak__1-34__c.mdl",
		"models/rusroadsigns/1/ru_znak__1-4.mdl",
		"models/rusroadsigns/1/ru_znak__1-5.mdl",
		"models/rusroadsigns/1/ru_znak__1-6.mdl",
		"models/rusroadsigns/1/ru_znak__1-7.mdl",
		"models/rusroadsigns/1/ru_znak__1-8.mdl",
		"models/rusroadsigns/1/ru_znak__1-9.mdl",
		"models/rusroadsigns/2/ru_znak__2-1.mdl",
		"models/rusroadsigns/2/ru_znak__2-3.mdl",
		"models/rusroadsigns/2/ru_znak__2-4.mdl",
		"models/rusroadsigns/2/ru_znak__2-5.mdl",
		"models/rusroadsigns/2/ru_znak__2-6.mdl",
		"models/rusroadsigns/2/ru_znak__2-7.mdl",
		"models/rusroadsigns/3/ru_znak__3-1.mdl",
		"models/rusroadsigns/3/ru_znak__3-10.mdl",
		"models/rusroadsigns/3/ru_znak__3-11.mdl",
		"models/rusroadsigns/3/ru_znak__3-12.mdl",
		"models/rusroadsigns/3/ru_znak__3-13.mdl",
		"models/rusroadsigns/3/ru_znak__3-14.mdl",
		"models/rusroadsigns/3/ru_znak__3-15.mdl",
		"models/rusroadsigns/3/ru_znak__3-16.mdl",
		"models/rusroadsigns/3/ru_znak__3-17.mdl",
		"models/rusroadsigns/3/ru_znak__3-18-1.mdl",
		"models/rusroadsigns/3/ru_znak__3-18-2.mdl",
		"models/rusroadsigns/3/ru_znak__3-19.mdl",
		"models/rusroadsigns/3/ru_znak__3-2.mdl",
		"models/rusroadsigns/3/ru_znak__3-20.mdl",
		"models/rusroadsigns/3/ru_znak__3-21.mdl",
		"models/rusroadsigns/3/ru_znak__3-22.mdl",
		"models/rusroadsigns/3/ru_znak__3-23.mdl",
		"models/rusroadsigns/3/ru_znak__3-24.mdl",
		"models/rusroadsigns/3/ru_znak__3-24__a.mdl",
		"models/rusroadsigns/3/ru_znak__3-26.mdl",
		"models/rusroadsigns/3/ru_znak__3-27.mdl",
		"models/rusroadsigns/3/ru_znak__3-28.mdl",
		"models/rusroadsigns/3/ru_znak__3-29.mdl",
		"models/rusroadsigns/3/ru_znak__3-3.mdl",
		"models/rusroadsigns/3/ru_znak__3-30.mdl",
		"models/rusroadsigns/3/ru_znak__3-31.mdl",
		"models/rusroadsigns/3/ru_znak__3-32.mdl",
		"models/rusroadsigns/3/ru_znak__3-33.mdl",
		"models/rusroadsigns/3/ru_znak__3-4.mdl",
		"models/rusroadsigns/3/ru_znak__3-5.mdl",
		"models/rusroadsigns/3/ru_znak__3-6.mdl",
		"models/rusroadsigns/3/ru_znak__3-7.mdl",
		"models/rusroadsigns/3/ru_znak__3-8.mdl",
		"models/rusroadsigns/3/ru_znak__3-9.mdl",
		"models/rusroadsigns/4/ru_znak__4-1.mdl",
		"models/rusroadsigns/4/ru_znak__4-2.mdl",
		"models/rusroadsigns/4/ru_znak__4-3.mdl",
		"models/rusroadsigns/4/ru_znak__4-4.mdl",
		"models/rusroadsigns/4/ru_znak__4-5-1.mdl",
		"models/rusroadsigns/4/ru_znak__4-5-2.mdl",
		"models/rusroadsigns/4/ru_znak__4-5-4.mdl",
		"models/rusroadsigns/4/ru_znak__4-5-5.mdl",
		"models/rusroadsigns/4/ru_znak__4-6.mdl",
		"models/rusroadsigns/4/ru_znak__4-7.mdl",
		"models/rusroadsigns/5/ru_znak__5-1.mdl",
		"models/rusroadsigns/5/ru_znak__5-11-1.mdl",
		"models/rusroadsigns/5/ru_znak__5-11-2.mdl",
		"models/rusroadsigns/5/ru_znak__5-14-1.mdl",
		"models/rusroadsigns/5/ru_znak__5-14-3.mdl",
		"models/rusroadsigns/5/ru_znak__5-15-1__a.mdl",
		"models/rusroadsigns/5/ru_znak__5-15-5.mdl",
		"models/rusroadsigns/5/ru_znak__5-15-8__a.mdl",
		"models/rusroadsigns/5/ru_znak__5-15-8__b.mdl",
		"models/rusroadsigns/5/ru_znak__5-16.mdl",
		"models/rusroadsigns/5/ru_znak__5-19.mdl",
		"models/rusroadsigns/5/ru_znak__5-19__2s-1.mdl",
		"models/rusroadsigns/5/ru_znak__5-19__2s-2.mdl",
		"models/rusroadsigns/5/ru_znak__5-20.mdl",
		"models/rusroadsigns/5/ru_znak__5-23-1__paris.mdl",
		"models/rusroadsigns/5/ru_znak__5-23-2.mdl",
		"models/rusroadsigns/5/ru_znak__5-25__mordor.mdl",
		"models/rusroadsigns/6/ru_znak__6-15.mdl",
		"models/rusroadsigns/6/ru_znak__6-16.mdl",
		"models/rusroadsigns/6/ru_znak__6-18.mdl",
		"models/rusroadsigns/6/ru_znak__6-19.mdl",
		"models/rusroadsigns/6/ru_znak__6-2.mdl",
		"models/rusroadsigns/6/ru_znak__6-20.mdl",
		"models/rusroadsigns/6/ru_znak__6-20__2s.mdl",
		"models/rusroadsigns/6/ru_znak__6-21-1.mdl",
		"models/rusroadsigns/6/ru_znak__6-21-2.mdl",
		"models/rusroadsigns/6/ru_znak__6-3-1.mdl",
		"models/rusroadsigns/6/ru_znak__6-4.mdl",
		"models/rusroadsigns/6/ru_znak__6-5.mdl",
		"models/rusroadsigns/6/ru_znak__6-6.mdl",
		"models/rusroadsigns/6/ru_znak__6-7.mdl",
		"models/rusroadsigns/6/ru_znak__6-8.mdl",
		"models/rusroadsigns/8/ru_znak__8-1-1.mdl",
		"models/rusroadsigns/8/ru_znak__8-1-2.mdl",
		"models/rusroadsigns/8/ru_znak__8-1-3.mdl",
		"models/rusroadsigns/8/ru_znak__8-1-4.mdl",
		"models/rusroadsigns/8/ru_znak__8-10.mdl",
		"models/rusroadsigns/8/ru_znak__8-11.mdl",
		"models/rusroadsigns/8/ru_znak__8-12.mdl",
		"models/rusroadsigns/8/ru_znak__8-14.mdl",
		"models/rusroadsigns/8/ru_znak__8-15.mdl",
		"models/rusroadsigns/8/ru_znak__8-16.mdl",
		"models/rusroadsigns/8/ru_znak__8-17.mdl",
		"models/rusroadsigns/8/ru_znak__8-18.mdl",
		"models/rusroadsigns/8/ru_znak__8-2-1__10-80.mdl",
		"models/rusroadsigns/8/ru_znak__8-2-1__100-800.mdl",
		"models/rusroadsigns/8/ru_znak__8-2-2.mdl",
		"models/rusroadsigns/8/ru_znak__8-2-3.mdl",
		"models/rusroadsigns/8/ru_znak__8-2-5.mdl",
		"models/rusroadsigns/8/ru_znak__8-2-6.mdl",
		"models/rusroadsigns/8/ru_znak__8-22.mdl",
		"models/rusroadsigns/8/ru_znak__8-23.mdl",
		"models/rusroadsigns/8/ru_znak__8-24.mdl",
		"models/rusroadsigns/8/ru_znak__8-3.mdl",
		"models/rusroadsigns/8/ru_znak__8-4__a.mdl",
		"models/rusroadsigns/8/ru_znak__8-5-1.mdl",
		"models/rusroadsigns/8/ru_znak__8-7.mdl",
		"models/rusroadsigns/8/ru_znak__8-8.mdl",
		"models/rusroadsigns/8/ru_znak__8-9-1.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__7-3-1.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__7-3-1__a.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__7-3-1__b.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__8-25.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__8-4-15.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__8-4-3-1.mdl",
		"models/rusroadsigns/planned/ru_znak__planned__autonomous_car_zone.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x64__a.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x64__b.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x64__c.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x64__d.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x96__a1.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x96__a2.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x96__b1.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x96__b2.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x96__c.mdl",
		"models/rusroadsigns/led/ru_znak__led-64x96__d.mdl",




			}
	}


	hook.Add("PopulateContent", "AlexNoelProps", function(pnlContent, tree)
	
		local cvar = GetConVar("rpprops_hide")
		if cvar and (cvar:GetInt() == 1) then return end -- The server doesn't want it in the client spawn menu

		local RootNode = tree:AddNode("Alex Noel Props", "icon16/alexnoelprops.png")

		local ViewPanel = vgui.Create("ContentContainer", pnlContent)
		ViewPanel:SetVisible(false)
		
		RootNode.DoClick = function()
		
			ViewPanel:Clear(true)
			
			for name, tbl in SortedPairs(models) do
			
				local label = vgui.Create("ContentHeader", container)
				label:SetText(name)

				ViewPanel:Add(label)
			
				for _, v in ipairs(tbl) do
				
					local mdlicon = spawnmenu.GetContentType("model")
					if mdlicon then
						mdlicon(ViewPanel, {model = v})
					end

				end
				
			end
			
			pnlContent:SwitchPanel(ViewPanel)
			
		end

	end)
	
end

