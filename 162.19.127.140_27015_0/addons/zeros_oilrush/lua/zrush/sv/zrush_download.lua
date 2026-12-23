-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_download.lua
if CLIENT then return end

if zrush.config.EnableResourceAddfile then

	zrush = zrush || {}
	zrush.force = zrush.force || {}

	function zrush.force.AddDir( path )
		local files, folders = file.Find( path .. "/*", "GAME" )
		for k, v in pairs( files ) do
			resource.AddFile( path .. "/" .. v )
		end
		for k, v in pairs( folders ) do
			zrush.force.AddDir( path .. "/" .. v )
		end
	end

	zrush.force.AddDir("particles")
	zrush.force.AddDir("resource/fonts")
	zrush.force.AddDir("sound/zrush")
    zrush.force.AddDir("models/zerochain/props_oilrush")

	zrush.force.AddDir("materials/zerochain/zrush/particles")
	zrush.force.AddDir("materials/zerochain/zrush/ui")

	zrush.force.AddDir("materials/zerochain/props_oilrush")
	zrush.force.AddDir("materials/zerochain/props_oilrush/barrel")
	zrush.force.AddDir("materials/zerochain/props_oilrush/burner")
	zrush.force.AddDir("materials/zerochain/props_oilrush/drillhole")
	zrush.force.AddDir("materials/zerochain/props_oilrush/drillpipe")
	zrush.force.AddDir("materials/zerochain/props_oilrush/drilltower")
	zrush.force.AddDir("materials/zerochain/props_oilrush/machinecrate")
	zrush.force.AddDir("materials/zerochain/props_oilrush/modulebase")
	zrush.force.AddDir("materials/zerochain/props_oilrush/oilpump")
	zrush.force.AddDir("materials/zerochain/props_oilrush/oilspot")
	zrush.force.AddDir("materials/zerochain/props_oilrush/refinery")

else
	if(zrush.config.WorkshopHDPack)then
		resource.AddWorkshop( "1393717813" ) -- Zeros OilRush (HD) Contentpack
	else
		resource.AddWorkshop( "1393715099" ) -- Zeros OilRush Contentpack
	end
end

