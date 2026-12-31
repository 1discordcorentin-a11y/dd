-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/cooking/cl_oven.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Oven = zgo2.Oven or {}
/*

	Bakes the dough

*/

function zgo2.Oven.Initialize(Oven)
	zclib.EntityTracker.Add(Oven)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

function zgo2.Oven.Draw(Oven)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Oven:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	if Oven:GetIsBaking() and Oven.BakeStart then
		cam.Start3D2D(Oven:LocalToWorld(Vector(0, 9,1.3)), Oven:LocalToWorldAngles(Angle(0, 180, 90)), 0.1)
			zgo2.util.DrawBar(160, 20, zclib.Materials.Get("time"), zclib.colors[ "blue02" ], -20, -55, (1 / zgo2.Edible.GetBakeDuration(Oven:GetEdibleID())) * (CurTime() - Oven.BakeStart))
		cam.End3D2D()
	end
end

function zgo2.Oven.Think(Oven)
	zclib.util.LoopedSound(Oven, "zgo2_oven_loop", Oven:GetIsBaking())

	if zclib.util.InDistance(LocalPlayer():GetPos(), Oven:GetPos(), 1000) then
		if Oven:GetIsBaking() then

			if not Oven.BakeStart then Oven.BakeStart = CurTime() end

			local EdibleData = zgo2.Edible.GetData(Oven:GetEdibleID())
			if EdibleData then
				if IsValid(Oven.DummyModel) then
					Oven.DummyModel:SetPos(Oven:LocalToWorld(Vector(1.3,0,7)))
					Oven.DummyModel:SetAngles(Oven:GetAngles())
				else
					Oven.DummyModel = ClientsideModel(EdibleData.edible_model)
					if not IsValid(Oven.DummyModel) then return end
					Oven.DummyModel:Spawn()
					Oven.DummyModel:SetModelScale(0.8)
					Oven.DummyModel:SetSubMaterial(1, "zerochain/props_growop2/mixer/zgo2_dough_diff" )

					local PlantData = zgo2.Plant.GetData(Oven:GetWeedID())
					if PlantData then
						zgo2.Plant.UpdateMaterial(Oven.DummyModel,PlantData,false,true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

						Oven.DummyModel:SetBodygroup(0,1)
						Oven.DummyModel:SetColor(zgo2.Plant.GetColor(Oven:GetWeedID()))
					end
				end
			else
				zgo2.Oven.RemoveDummy(Oven)
			end
		else
			Oven.BakeStart = nil
			zgo2.Oven.RemoveDummy(Oven)
		end
	else
		zgo2.Oven.RemoveDummy(Oven)
	end

	Oven:SetNextClientThink(CurTime())
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

function zgo2.Oven.RemoveDummy(Oven)
	if IsValid(Oven.DummyModel) then
		Oven.DummyModel:Remove()
		Oven.DummyModel = nil
	end
end

function zgo2.Oven.OnRemove(Oven)
	Oven:StopSound("zgo2_oven_loop")
	zgo2.Oven.RemoveDummy(Oven)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

