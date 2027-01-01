-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/util/sh_precache.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/


game.AddParticles("particles/zgo2_water_vfx.pcf")
PrecacheParticleSystem("zgo2_water_tail")
PrecacheParticleSystem("zgo2_water_explosion")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

game.AddParticles("particles/zgo2_dirt_vfx.pcf")
PrecacheParticleSystem("zgo2_dirt_fill")
PrecacheParticleSystem("zgo2_dirt_explo")

game.AddParticles("particles/zgo2_bong_vfx.pcf")
PrecacheParticleSystem("zgo2_vm_fire")
PrecacheParticleSystem("zgo2_ent_fire")

game.AddParticles("particles/zgo2_lighter_vfx.pcf")
PrecacheParticleSystem("zgo2_lighter_flame")

game.AddParticles("particles/zgo2_buy_vfx.pcf")
PrecacheParticleSystem("zgo2_buy")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

game.AddParticles("particles/zgo2_generator_vfx.pcf")
PrecacheParticleSystem("zgo2_damaged")
PrecacheParticleSystem("zgo2_exaust")
PrecacheParticleSystem("zgo2_electro")

game.AddParticles("particles/zgo2_splice_vfx.pcf")
PrecacheParticleSystem("zgo2_scan")

timer.Simple(1,function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_lightray01.mdl")

	for k,v in pairs(zgo2.Plant.Shapes) do zclib.CacheModel(v) end

	zclib.CacheModel("models/hunter/misc/sphere025x025.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_plant_root.mdl")

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_photowall.mdl")

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_weedblock.mdl")

	/*
		Precache Shop Item Models
	*/
	for _, v in pairs(zgo2.Shop.List) do
		if v.items then
			for _, data in pairs(v.items) do
				if data and data.mdl then
					zclib.CacheModel(data.mdl)
				end
			end
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

	/*
		Precache Bong Models
	*/
	for k,v in pairs(zgo2.Bong.Types) do
		zclib.CacheModel(v.wm)
	end

	// Precache any model which is used in the cargo Thumbnail for the Snapshoter system
	for k,v in pairs(zgo2.Cargo.List) do
		if v and v.GetThumbnailData then
			local dat = v.GetThumbnailData()
			if dat and dat.model then
				zclib.CacheModel(dat.model)
			end
		end
	end

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break01.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break02.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break03.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break04.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break05.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break06.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break07.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break08.mdl")
end)

