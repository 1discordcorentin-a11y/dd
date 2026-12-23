-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_71003eb92e81.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/cooking/cl_bowl.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.MixerBowl = zgo2.MixerBowl or {}

/*

	Just to combine the ingredients for baking

*/

function zgo2.MixerBowl.Initialize(MixerBowl)
	MixerBowl:DestroyShadow()

	timer.Simple(0.5, function()
		if IsValid(MixerBowl) then
			MixerBowl.m_Initialized = true
		end
	end)

	zclib.EntityTracker.Add(MixerBowl)
end

function zgo2.MixerBowl.Draw(MixerBowl)
	zgo2.MixerBowl.DrawInfo(MixerBowl)
end

function zgo2.MixerBowl.Think(MixerBowl)
	if zgo2.Plant.UpdateMaterials[ MixerBowl ] == nil then
		zgo2.Plant.UpdateMaterials[ MixerBowl ] = true
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.MixerBowl.DrawInfo(MixerBowl)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(MixerBowl:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	if zclib.Entity.GetLookTarget() ~= MixerBowl then return end

	local edible_id = MixerBowl:GetEdibleID()
	if edible_id and edible_id > 0 then
		zgo2.HUD.Draw(MixerBowl,function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			local id = MixerBowl:GetWeedID()

			if id and id > 0 then

				local name = zgo2.Edible.GetName(edible_id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5

				draw.RoundedBox(20, -boxSize / 2, -370, boxSize, 60, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -340, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

				local name = zgo2.Plant.GetName(id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5
				draw.RoundedBox(20, -boxSize / 2, -300, boxSize, 180, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -270, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(MixerBowl:GetWeedAmount() .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_medium"), 0, -220, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(MixerBowl:GetWeedTHC() .. "%", zclib.GetFont("zclib_world_font_medium"), 0, -160, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -50, zclib.colors[ "black_a200" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				local name = zgo2.Edible.GetName(edible_id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5

				draw.RoundedBox(20, -boxSize / 2, -300, boxSize, 100, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -250, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -150, zclib.colors["black_a200"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end,0.05)
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/cooking/cl_edible.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Edible = zgo2.Edible or {}
zgo2.Edible.List = zgo2.Edible.List or {}

/*

	Edibles can be consumed by players and could make them high

*/


function zgo2.Edible.Initialize(Edible)
	Edible:DestroyShadow()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	timer.Simple(0.5, function()
		if IsValid(Edible) then
			Edible.m_Initialized = true
		end
	end)
end

function zgo2.Edible.Think(Edible)
	if zgo2.Plant.UpdateMaterials[ Edible ] == nil then
		zgo2.Plant.UpdateMaterials[ Edible ] = true
	end
end

function zgo2.Edible.Draw(Edible)
	Edible:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Edible:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	if zclib.Entity.GetLookTarget() ~= Edible then return end

	local edible_id = Edible:GetEdibleID()
	if edible_id and edible_id > 0 then
		zgo2.HUD.Draw(Edible,function()

			local id = Edible:GetWeedID()

			if id and id > 0 then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

				local name = zgo2.Edible.GetName(edible_id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

				draw.RoundedBox(20, -boxSize / 2, -370, boxSize, 60, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -340, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				local name = zgo2.Plant.GetName(id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5
				draw.RoundedBox(20, -boxSize / 2, -300, boxSize, 180, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -270, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(Edible:GetWeedAmount() .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_medium"), 0, -220, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(Edible:GetWeedTHC() .. "%", zclib.GetFont("zclib_world_font_medium"), 0, -160, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -50, zclib.colors[ "black_a200" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				local name = zgo2.Edible.GetName(edible_id)
				local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.5

				draw.RoundedBox(20, -boxSize / 2, -300, boxSize, 100, zclib.colors[ "black_a200" ])
				draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -250, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, -150, zclib.colors["black_a200"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end,0.05)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","zgo2/cooking/cl_mixer.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Mixer = zgo2.Mixer or {}

/*

	Bakes the dough
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function zgo2.Mixer.Initialize(Mixer)

	Mixer:DestroyShadow()

	timer.Simple(0.5, function()
		if IsValid(Mixer) then
			Mixer.m_Initialized = true
		end
	end)

	Mixer.LastWorkState = -1

	zclib.EntityTracker.Add(Mixer)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function zgo2.Mixer.Draw(Mixer)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Mixer:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	zgo2.Mixer.DrawScreenUI(Mixer)
end

function zgo2.Mixer.DrawScreenUI(Mixer)
	if Mixer:GetHasBowl() then

		if Mixer:GetHasDough() and Mixer.MixStart then

			local mix_duration = zgo2.Edible.GetMixDuration(Mixer:GetEdibleID())
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			cam.Start3D2D(Mixer:LocalToWorld(Vector(-11, 11, 16)), Mixer:LocalToWorldAngles(Angle(0, 180, 90)), 0.08)
				zgo2.util.DrawBar(180, 20, zclib.Materials.Get("time"), zclib.colors[ "blue02" ], -90, -10, (1 / mix_duration) * (CurTime() - Mixer.MixStart))
			cam.End3D2D()
		end

		if Mixer:GetHasDough() == false then
			cam.Start3D2D(Mixer:LocalToWorld(Vector(-5, 12, 25)), Mixer:LocalToWorldAngles(Angle(0, 180, 90)), 0.1)
			draw.SimpleText(zgo2.language[ "Remove" ], zclib.GetFont("zclib_world_font_mediumsmall"), -10, 75, Mixer:OnRemoveButton(LocalPlayer()) and zgo2.colors[ "orange02" ] or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			cam.End3D2D()
		end
	end
end


function zgo2.Mixer.Think(Mixer)
	zclib.util.LoopedSound(Mixer, "zgo2_mixer_loop", Mixer.LastWorkState == 3)


	if not zclib.util.InDistance(LocalPlayer():GetPos(), Mixer:GetPos(), 500) then return end

	local _workstate = Mixer:GetWorkState()
	local _weedid = Mixer:GetWeedID()

	if zgo2.Plant.UpdateMaterials[ Mixer ] == nil then
		zgo2.Plant.UpdateMaterials[ Mixer ] = true
	end

	Mixer.OpenSmooth = Lerp(FrameTime() * 2, Mixer.OpenSmooth or 0, Mixer:GetHasBowl() and 0 or -30)
	Mixer:ManipulateBoneAngles(Mixer:LookupBone("head_jnt"), Angle(0, 0, Mixer.OpenSmooth))

	if _workstate == 3 then

		Mixer:ManipulateBoneAngles(Mixer:LookupBone("arm_jnt"), Angle(CurTime() * 180, 0, 0))
		Mixer:ManipulateBoneAngles(Mixer:LookupBone("hand_jnt"), Angle(CurTime() * -360, 0, 0))
		Mixer:ManipulateBoneAngles(Mixer:LookupBone("dough_rot_jnt"), Angle(CurTime() * -180, 0, 0))
		Mixer:ManipulateBonePosition(Mixer:LookupBone("dough_jnt"), Vector(0, 2 + (3 * math.sin(CurTime())), 0))

		if not Mixer.MixStart then
			Mixer.MixStart = CurTime()
		end

		local mixtime = CurTime() - Mixer.MixStart

		local scale = 1
		if _weedid ~= -1 then
			local mix_duration = zgo2.Edible.GetMixDuration(Mixer:GetEdibleID())
			local prog = (1 / mix_duration) * mixtime
			Mixer:SetColor(zclib.util.LerpColor(prog, color_white, zgo2.Plant.GetColor(_weedid)))

			scale = Lerp(prog, 1, 0)
			Mixer:ManipulateBoneScale(Mixer:LookupBone("weed_pos01_jnt"), Vector(scale, scale, scale))
			Mixer:ManipulateBoneScale(Mixer:LookupBone("weed_pos02_jnt"), Vector(scale, scale, scale))
		end

		Mixer:ManipulateBonePosition(Mixer:LookupBone("weed_pos01_jnt"), Vector(0, math.sin(CurTime()) * scale, 0))
		Mixer:ManipulateBonePosition(Mixer:LookupBone("weed_pos02_jnt"), Vector(0, -math.sin(CurTime()) * scale, 0))
	else
		Mixer.MixStart = nil
		Mixer:SetColor(color_white)
	end

	Mixer.LeverSmooth = Lerp(FrameTime(), Mixer.LeverSmooth or 0, _workstate == 3 and 6 or 0)
	Mixer:ManipulateBonePosition(Mixer:LookupBone("lever_jnt"), Vector(0, 0, Mixer.LeverSmooth))

	if Mixer.LastWorkState ~= _workstate then
		Mixer.LastWorkState = _workstate

		if _workstate == 1 then
			zclib.Sound.EmitFromEntity("zgo2_mixer_open", Mixer)
		elseif _workstate == 2 then
			zclib.Sound.EmitFromEntity("zgo2_mixer_close", Mixer)
		end
	end
end

function zgo2.Mixer.OnRemove(Mixer)
	Mixer:StopSound("zgo2_mixer_loop")
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/cooking/cl_oven.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Oven = zgo2.Oven or {}
/*

	Bakes the dough

*/

function zgo2.Oven.Initialize(Oven)
	zclib.EntityTracker.Add(Oven)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zgo2.Oven.Draw(Oven)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Oven:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

					local PlantData = zgo2.Plant.GetData(Oven:GetWeedID())
					if PlantData then
						zgo2.Plant.UpdateMaterial(Oven.DummyModel,PlantData,false,true)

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

function zgo2.Oven.RemoveDummy(Oven)
	if IsValid(Oven.DummyModel) then
		Oven.DummyModel:Remove()
		Oven.DummyModel = nil
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zgo2.Oven.OnRemove(Oven)
	Oven:StopSound("zgo2_oven_loop")
	zgo2.Oven.RemoveDummy(Oven)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/cooking/sh_edible.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Edible = zgo2.Edible or {}
zgo2.Edible.List = zgo2.Edible.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	Edibles can be consumed by players and could make them high

*/



/*
	Get the UniqueID
*/
function zgo2.Edible.GetID(ListID)
    return zgo2.Edible.GetData(ListID).uniqueid
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*
	Get the list id
*/
function zgo2.Edible.GetListID(UniqueID)
    return zgo2.config.Edibles_ListID[UniqueID] or 0
end

/*
	Get the Edible config data
*/
function zgo2.Edible.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Edibles[UniqueID] then return zgo2.config.Edibles[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Edible.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Edibles[id] then
        return zgo2.config.Edibles[id]
    end
end

/*
	Returns the name of the edible
*/
function zgo2.Edible.GetName(UniqueID)
	local dat = zgo2.Edible.GetData(UniqueID)
	if not dat then return "Unkown" end
	return dat.name
end

function zgo2.Edible.GetWeedCapacity(UniqueID)
	local dat = zgo2.Edible.GetData(UniqueID)
	if not dat then return 15 end
	return dat.weed_capacity
end

function zgo2.Edible.GetMixDuration(UniqueID)
	local dat = zgo2.Edible.GetData(UniqueID)
	if not dat then return 25 end
	return dat.mix_duration
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function zgo2.Edible.GetBakeDuration(UniqueID)
	local dat = zgo2.Edible.GetData(UniqueID)
	if not dat then return 45 end
	return dat.bake_duration
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/crate/cl_crate.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Crate = zgo2.Crate or {}
zgo2.Crate.List = zgo2.Crate.List or {}

/*

	Players can use crates to easly move multiple weedbranches

*/

/*
	Called from server to inform the client that the weedbranch count changed
*/
net.Receive("zgo2.Crate.Update", function(len)
	zclib.Debug_Net("zgo2.Crate.Update", len)
	local Crate = net.ReadEntity()

	if Crate and IsValid(Crate) and Crate:IsValid() then
		zgo2.Crate.RemoveBranchModels(Crate)

		Crate.WeedBranches = {}
		for i = 1, net.ReadUInt(20) do
			Crate.WeedBranches[ net.ReadUInt(20) ] = {
				id = net.ReadUInt(20),
				amount = net.ReadUInt(20),
				dried = net.ReadBool()
			}
		end
	end
end)

function zgo2.Crate.Initialize(Crate)
	Crate:DrawShadow(false)
	Crate:DestroyShadow()
	timer.Simple(1, function()
		if IsValid(Crate) then
			Crate.m_Initialized = true
		end
	end)
end

function zgo2.Crate.OnRemove(Crate)
	zgo2.Crate.List[Crate] = nil
	zgo2.Crate.RemoveBranchModels(Crate)
end

/*
	Adds the Crate to the list
*/
function zgo2.Crate.OnThink(Crate)
	if zgo2.Crate.List[Crate] == nil then
		zgo2.Crate.List[Crate] = true
	end
end

function zgo2.Crate.PreDraw()
	// SUNSET PERF 29/10/2026 : position du joueur local lue une fois par passage au lieu d'une fois par caisse
	local lpPos
	for Crate,_ in pairs(zgo2.Crate.List) do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

        if not IsValid(Crate) then
			zgo2.Crate.List[Crate] = nil
			continue
		end

		if not Crate.m_Initialized then continue end

		local cPos = Crate:GetPos()
		if lpPos == nil then lpPos = LocalPlayer():GetPos() end
		if zclib.util.InDistance(cPos, lpPos, 500) == false then
			zgo2.Crate.RemoveBranchModels(Crate)
			continue
		end

		zgo2.Crate.Draw(Crate, cPos)
    end
end
zclib.Hook.Remove("PreDrawOpaqueRenderables", "zgo2_Crate_draw")
// SUNSET PERF 22/12/2026 : rien a faire dans la passe du ciel 3D
zclib.Hook.Add("PreDrawOpaqueRenderables", "zgo2_Crate_draw", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
	if isDraw3DSkybox then return end
	zgo2.Crate.PreDraw()
end)

function zgo2.Crate.RemoveBranchModels(Crate)
	if Crate.WeedBranches then
		for k,v in pairs(Crate.WeedBranches) do
			if v and v.ent then
				v.ent:Remove()
				v.ent = nil
			end
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Quick function to cut of the leafs from the sides of the crate
*/
// SUNSET PERF 29/10/2026 : capture client du 28/10 23h47 : 145 Ko/s pour ce hook (PreDrawOpaqueRenderables, 2 fois par
// image). Chaque caisse dessinee creait 3 fonctions anonymes, 6 Vector pour les plans de coupe et, par branche,
// 1 Vector + 2 Angle. Les plans et les positions des branches ne dependent que de la position et des angles de la
// caisse : ils sont gardes tant que GetPos et GetAngles sont identiques au bit pres (calcules par les memes appels
// qu'avant, donc memes valeurs), et les 3 fonctions sont fixes (memes pcall, memes plans, meme ordre). Rendu identique.
local function ClipPlane(normal,position01,func,Crate,c)
	local oldEC = render.EnableClipping( true )
	render.PushCustomClipPlane( normal, position01 )
	pcall(func,Crate,c)
	render.PopCustomClipPlane()
	render.EnableClipping( oldEC )
end

/*
	Draw the weedbranches
*/
local vec01 = Vector(-14,0,0)
local vec02 = Vector(14,0,0)

// Les Vector/Angle gardes ne sont jamais modifies : PushCustomClipPlane, SetPos et SetAngles les copient
local function DrawCache(Crate, pos)
	local ang = Crate:GetAngles()
	local c = Crate.zgo2_DrawCache
	if c == nil or c.pos ~= pos or c.ang ~= ang then
		local up = Crate:GetUp()
		local f = Crate:GetForward()
		local nf = -Crate:GetForward()
		c = {
			pos = pos, ang = ang, br = {},
			up = up, d1 = up:Dot( Crate:LocalToWorld(vector_origin) ),
			f = f, d2 = f:Dot( Crate:LocalToWorld(vec01) ),
			nf = nf, d3 = nf:Dot( Crate:LocalToWorld(vec02) ),
		}
		Crate.zgo2_DrawCache = c
	end
	return c
end

local function DrawBranches(Crate, c)
	for spot, data in pairs(Crate.WeedBranches) do
		if not IsValid(data.ent) then
			local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
			if not IsValid(ent) then continue end
			ent:Spawn()
			ent:SetNoDraw(true)
			// Creates / Updates the plants lua materials
			zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(data.id))

			data.ent = ent

			if data.dried then
				// Disable normal leafs
				data.ent:SetBodygroup(4,1)

				// Enable shrunk leafs
				data.ent:SetBodygroup(6,1)
				data.ent:SetBodygroup(7,1)
				data.ent:SetBodygroup(8,1)

				// Disable hair
				data.ent:SetBodygroup(3,1)
			end
		else
			if data.ent.RndRotation == nil then data.ent.RndRotation = math.random(360) end
			if data.ent.SwenkRnd == nil then data.ent.SwenkRnd = math.random(-10,10) end

			//local wAng = Angle(math.sin(CurTime() + data.ent.RndRotation) * 2,data.ent.RndRotation + CurTime(),180 + (2 * math.sin(CurTime() + data.ent.RndRotation)))

			local sv = zgo2.Crate.Spots[spot]
			if sv == nil then
				// Emplacement inconnu : meme appel qu'avant (meme erreur, attrapee par le pcall)
				data.ent:SetPos(Crate:LocalToWorld(sv))
			end

			// Position et angle de la branche gardes tant que la caisse, l'emplacement et les tirages au hasard sont les memes
			local b = c.br[spot]
			if b == nil or b.sv ~= sv or b.r ~= data.ent.RndRotation or b.s ~= data.ent.SwenkRnd then
				b = { sv = sv, r = data.ent.RndRotation, s = data.ent.SwenkRnd }
				b.pos = Crate:LocalToWorld(sv)
				b.ang = Crate:LocalToWorldAngles(Angle(data.ent.RndRotation,data.ent.SwenkRnd,90))
				c.br[spot] = b
			end

			data.ent:SetPos(b.pos)
			data.ent:SetAngles(b.ang)

			data.ent:DrawModel()
		end
	end
end

local function ClipForward2(Crate, c)
	ClipPlane(c.nf, c.d3, DrawBranches, Crate, c)
end

local function ClipForward1(Crate, c)
	ClipPlane(c.f, c.d2, ClipForward2, Crate, c)
end

// CratePos : position de la caisse deja lue par PreDraw (facultatif)
function zgo2.Crate.Draw(Crate, CratePos)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	// Position the weedbranches on the rope
	// SUNSET PERF 22/12/2026 : caisse vide = pas de plans de coupe pour rien
	if not Crate.WeedBranches or next(Crate.WeedBranches) == nil then return end

	local c = DrawCache(Crate, CratePos or Crate:GetPos())

	ClipPlane(c.up, c.d1, ClipForward1, Crate, c)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/crate/sh_crate.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Crate = zgo2.Crate or {}
zgo2.Crate.List = zgo2.Crate.List or {}

/*

	Players can use crates to easly move multiple weedbranches

*/
zgo2.Crate.Spots = {
	[1] = Vector(10,0,5),
	[2] = Vector(0,0,5),
	[3] = Vector(-10,0,5),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	[4] = Vector(5,0,7),
	[5] = Vector(-5,0,7),

	[6] = Vector(10,0,10),
	[7] = Vector(0,0,10),
	[8] = Vector(-10,0,10),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	[9] = Vector(5,0,12),
	[10] = Vector(-5,0,12),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	[11] = Vector(10,0,15),
	[12] = Vector(0,0,15),
	[13] = Vector(-10,0,15),

	[14] = Vector(5,0,17),
	[15] = Vector(-5,0,17),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	[16] = Vector(10,0,20),
	[17] = Vector(0,0,20),
	[18] = Vector(-10,0,20),

	[19] = Vector(5,0,22),
	[20] = Vector(-5,0,22),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	[21] = Vector(10,0,25),
	[22] = Vector(0,0,25),
	[23] = Vector(-10,0,25),

	[24] = Vector(5,0,27),
	[25] = Vector(-5,0,27),
}
]=])
A("addons/gms_zero_weed/lua/","zgo2/doobytable/cl_doobytable.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.DoobyTable = zgo2.DoobyTable or {}

function zgo2.DoobyTable.Initialize(DoobyTable)
	zclib.EntityTracker.Add(DoobyTable)

	DoobyTable.DoobyProgress = false
	DoobyTable.LastWeedAmount = -1

	timer.Simple(0.5, function()
		if IsValid(DoobyTable) then
			DoobyTable.m_Initialized = true
		end
	end)
end

function zgo2.DoobyTable.Draw(DoobyTable)
	DoobyTable:DrawModel()

	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(DoobyTable:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	zgo2.DoobyTable.DrawScreenUI(DoobyTable)
end

function zgo2.DoobyTable.Think(DoobyTable)

	if zgo2.Plant.UpdateMaterials[ DoobyTable ] == nil then
		zgo2.Plant.UpdateMaterials[ DoobyTable ] = true
	end

	if zclib.util.InDistance(DoobyTable:GetPos(), LocalPlayer():GetPos(), 1000) then

		// Update Weed Amount and Skin
		local _weedamount = DoobyTable:GetWeedAmount()
		if DoobyTable.LastWeedAmount ~= _weedamount then
			DoobyTable.LastWeedAmount = _weedamount

			local fraction = zgo2.config.DoobyTable.Capacity / 3
			if _weedamount <= 0 then

				// No Weed
				DoobyTable:SetBodygroup(5,0)
			elseif _weedamount < fraction then

				// Less Weed
				DoobyTable:SetBodygroup(5,1)
			elseif _weedamount < fraction * 2 then

				// Half Weed
				DoobyTable:SetBodygroup(5,2)
			elseif _weedamount > fraction * 2 then

				// Full Weed
				DoobyTable:SetBodygroup(5,3)
			end
		end

		local _progress = DoobyTable:GetDoobyProgress()
		if DoobyTable.DoobyProgress ~= _progress then
			DoobyTable.DoobyProgress = _progress



			if DoobyTable.DoobyProgress == 0 then

				// Disable Dooby
				DoobyTable:SetBodygroup(3,0)

				// Paper Close
				DoobyTable:SetBodygroup(2,0)
				zclib.Sound.EmitFromEntity("zgo2_paper_close", DoobyTable)

				// Grinder Close
				DoobyTable:SetBodygroup(1,0)
				zclib.Sound.EmitFromEntity("zgo2_grinder_close", DoobyTable)

			elseif DoobyTable.DoobyProgress == 1 then

				// Grinder Open
				DoobyTable:SetBodygroup(1,1)
				zclib.Sound.EmitFromEntity("zgo2_grinder_open", DoobyTable)

				// WeedJunk On
				DoobyTable:SetBodygroup(6,1)
				zclib.Sound.EmitFromEntity("zgo2_grab_weed", DoobyTable)

			elseif DoobyTable.DoobyProgress >= 1 and  DoobyTable.DoobyProgress < 5 then

				// Play Grind Animation
				zclib.Animation.Play(DoobyTable, "grind", 2)

				// Grinder Close
				if DoobyTable:GetBodygroup(1) == 1 then
					DoobyTable:SetBodygroup(1,0)
					zclib.Sound.EmitFromEntity("zgo2_grinder_close", DoobyTable)
				end

				// WeedJunk Off
				DoobyTable:SetBodygroup(6,0)
				zclib.Sound.EmitFromEntity("zgo2_grinder_grind", DoobyTable)

			elseif DoobyTable.DoobyProgress == 5 then

				// Grinded Weed On
				DoobyTable:SetBodygroup(6,2)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				// Grinder Open
				DoobyTable:SetBodygroup(1,1)
				zclib.Sound.EmitFromEntity("zgo2_grinder_open", DoobyTable)

			elseif DoobyTable.DoobyProgress == 6 then

				// Paper Open
				DoobyTable:SetBodygroup(2,1)
				zclib.Sound.EmitFromEntity("zgo2_paper_open", DoobyTable)

				// Paper Placed
				DoobyTable:SetBodygroup(0,1)
				zclib.Sound.EmitFromEntity("zgo2_grab_paper", DoobyTable)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			elseif DoobyTable.DoobyProgress == 7 then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

				// Grinded Weed Off
				DoobyTable:SetBodygroup(6,0)

				// Added Weed On Paper
				DoobyTable:SetBodygroup(0,2)
				zclib.Sound.EmitFromEntity("zgo2_grab_weed", DoobyTable)

			elseif DoobyTable.DoobyProgress == 8 then

				// Roll Stage 01
				DoobyTable:SetBodygroup(0,3)
				zclib.Sound.EmitFromEntity("zgo2_joint_foldstage", DoobyTable)

			elseif DoobyTable.DoobyProgress == 9 then

				// Roll Stage 02
				DoobyTable:SetBodygroup(0,4)
				zclib.Sound.EmitFromEntity("zgo2_joint_foldstage", DoobyTable)

			elseif DoobyTable.DoobyProgress == 10 then

				// Roll Stage 03
				DoobyTable:SetBodygroup(0,5)
				zclib.Sound.EmitFromEntity("zgo2_joint_foldstage", DoobyTable)

			elseif DoobyTable.DoobyProgress == 11 then

				// Remove Roll Stage
				DoobyTable:SetBodygroup(0,0)

				// Enable Finished Dooby
				DoobyTable:SetBodygroup(3,1)

				// Play Grind Animation
				zclib.Animation.Play(DoobyTable, "roll", 2)
				zclib.Sound.EmitFromEntity("zgo2_joint_fold_finish", DoobyTable)
			end
		end
	else
		DoobyTable.DoobyProgress = -1
	end
end

local function DrawTextButton(txt,x,y,hover)
	draw.SimpleText(txt, zclib.GetFont("zclib_world_font_mediumsmall"), x, y, hover and zclib.colors[ "orange01" ] or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

function zgo2.DoobyTable.DrawScreenUI(DoobyTable)

	if DoobyTable.LastWeedAmount > 0 then
		cam.Start3D2D(DoobyTable:LocalToWorld(Vector(2, 17, 17)), Angle(0, EyeAngles().y - 90, -EyeAngles().x + 90), 0.1)
			draw.SimpleText(zgo2.Plant.GetName(DoobyTable:GetWeedID()), zclib.GetFont("zclib_world_font_mediumsmall"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(math.Round(DoobyTable.LastWeedAmount) .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_small"), 0, 35, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		cam.End3D2D()
	end

	cam.Start3D2D(DoobyTable:LocalToWorld(Vector(0, 0, 5)), DoobyTable:LocalToWorldAngles(Angle(0, -90, 0)), 0.1)

		if DoobyTable.DoobyProgress == 0 and DoobyTable:GetWeedAmount() >= zgo2.config.DoobyTable.WeedPerJoint then

			DrawTextButton(zgo2.language[ "Start" ],-170, 55,DoobyTable:OnStartButton(LocalPlayer()))

			DrawTextButton(zgo2.language[ "Remove" ],-170, 25,DoobyTable:OnRemoveButton(LocalPlayer()))

		elseif DoobyTable.DoobyProgress >= 1 and DoobyTable.DoobyProgress < 5 then

			DrawTextButton("[E]", 170, 40, DoobyTable:OnGrinder(LocalPlayer()))

		elseif DoobyTable.DoobyProgress == 5 then

			DrawTextButton("[E]",0, -30,DoobyTable:OnPaper(LocalPlayer()))

		elseif DoobyTable.DoobyProgress == 6 then

			DrawTextButton("[E]", 170, 40, DoobyTable:OnGrinder(LocalPlayer()))
		end
	cam.End3D2D()

	if DoobyTable.DoobyProgress >= 7 and DoobyTable.DoobyProgress < 11 then

		local pos = DoobyTable:GetGamePos()
		cam.Start3D2D(DoobyTable:LocalToWorld(Vector(pos.x, pos.y, 6)), DoobyTable:LocalToWorldAngles(Angle(0, -90, 0)), 0.1)
			DrawTextButton("[E]",0, -10,DoobyTable:OnHitButton(LocalPlayer()))
		cam.End3D2D()
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","zgo2/dryline/cl_dryline.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Dryline = zgo2.Dryline or {}
zgo2.Dryline.List = zgo2.Dryline.List or {}

/*

	Drylines are used to dry weed, they are 2 anker points connected by a rope / line

*/

function zgo2.Dryline.Initialize(Dryline)
	Dryline:DrawShadow(false)
	Dryline:DestroyShadow()
	timer.Simple(1, function()
		if IsValid(Dryline) then
			Dryline.m_Initialized = true
		end
	end)
end

function zgo2.Dryline.OnRemove(Dryline)
	zgo2.Dryline.List[Dryline] = nil
	zgo2.Dryline.RemoveBranchModels(Dryline)

	if IsValid(Dryline.EndPointModel) then
		Dryline.EndPointModel:Remove()
	end
end

/*
	Adds the Dryline to the list
*/
function zgo2.Dryline.OnThink(Dryline)
	if zgo2.Dryline.List[Dryline] == nil then
		zgo2.Dryline.List[Dryline] = true
	end
end

net.Receive("zgo2.Dryline.StartPointer", function(len)
	zclib.Debug_Net("zgo2.Dryline.StartPointer", len)
	local Dryline = net.ReadEntity()
	local IsStartPoint = net.ReadBool()
	if not IsValid(Dryline) then return end

	zgo2.Dryline.StartPointer(Dryline,IsStartPoint)
end)

function zgo2.Dryline.StartPointer(Dryline,IsStartPoint)
	zclib.Debug("zgo2.Dryline.StartPointer")

	zclib.PointerSystem.Stop()

	zclib.PointerSystem.Data.Ignore = Dryline

	local title = IsStartPoint and zgo2.language["StartPoint"] or zgo2.language["EndPoint"]

	local function HitCheck()
		if not zclib.PointerSystem.Data.Pos then return end
		if zgo2.config.Dryline.WorldOnly and (zclib.PointerSystem.Data.HitEntity and not zclib.PointerSystem.Data.HitEntity:IsWorld()) then return end
		if not zclib.util.InDistance(IsStartPoint and Dryline:GetEndPoint() or Dryline:GetPos(), zclib.PointerSystem.Data.Pos, zgo2.config.Dryline.Distance) then return end
		return true
	end

	zclib.PointerSystem.Start(IsStartPoint and Dryline:GetEndPoint() or Dryline, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName = title
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()

		if not HitCheck() then
			zclib.vgui.PlaySound("common/warning.wav")
			return
		end

		-- OnLeftClick
		net.Start("zgo2.Dryline.SetPoint")
		net.WriteEntity(Dryline)
		net.WriteBool(IsStartPoint)
		net.SendToServer()
		zclib.PointerSystem.Stop()

	end, function()

		if HitCheck() then
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
			zclib.PointerSystem.Data.ActionName = title .. "[ ".. zclib.Money.Display(zgo2.Dryline.GetCost(IsStartPoint and Dryline:GetEndPoint() or Dryline:GetPos(),zclib.PointerSystem.Data.Pos)) .." ]"
		else
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		if IsValid(zclib.PointerSystem.Data.PreviewModel) then
			local ang = zclib.PointerSystem.Data.Ang
			//ang:RotateAroundAxis(ang:Right(),90)
			zclib.PointerSystem.Data.PreviewModel:SetAngles(ang)
			zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
			zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
			zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
			zclib.PointerSystem.Data.PreviewModel:SetModel("models/zerochain/props_growop2/zgo2_dryline.mdl")
		end
	end, nil, function()

	end)
end

/*
	Draw the rope
*/
// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : ce hook allouait 1 170 Ko/s (0,104 ms par image),
// la plus grosse source de dechets restante cote joueur. Il tourne 2 fois par image (PostDrawOpaqueRenderables du
// skybox puis du monde) et zclib.Rope.Update creait ~11 Vector neufs par point de corde a chaque passage, plus ~7 objets
// par branche de cannabis. Ici la corde est calculee en place dans les Vector de ses points (memes operations, meme
// ordre, memes valeurs) et les Vector/Angle temporaires sont reutilises. Rendu identique.
local gravity = Vector(0, 0, -0.05)
local damping = 0.9
function zgo2.Dryline.PreDraw()
	// Position du joueur local : lue une fois par passage au lieu d'une fois par corde
	local lpPos
	for Dryline,_ in pairs(zgo2.Dryline.List) do

        if not IsValid(Dryline) then
			zgo2.Dryline.List[Dryline] = nil
			continue
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		if not Dryline.m_Initialized then continue end

		local dPos = Dryline:GetPos()
		if lpPos == nil then lpPos = LocalPlayer():GetPos() end
		if zclib.util.InDistance(dPos, lpPos, zgo2.config.Dryline.Distance * 2) == false then
			zgo2.Dryline.RemoveBranchModels(Dryline)

			if IsValid(Dryline.EndPointModel) then
				Dryline.EndPointModel:Remove()
			end
			continue
		end

		zgo2.Dryline.Draw(Dryline, dPos)
    end
end
zclib.Hook.Remove("PostDrawOpaqueRenderables", "zgo2_Dryline_draw")
// SUNSET PERF 22/12/2026 : rien a faire dans la passe du ciel 3D
zclib.Hook.Add("PostDrawOpaqueRenderables", "zgo2_Dryline_draw", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
	if isDraw3DSkybox then return end
	zgo2.Dryline.PreDraw()
end)

function zgo2.Dryline.RemoveBranchModels(Dryline)
	if Dryline.WeedBranches then
		for k,v in pairs(Dryline.WeedBranches) do
			if v and v.ent then
				v.ent:Remove()
				v.ent = nil
			end
		end
	end
end

// entPos : position de ent deja lue pendant ce passage (evite un GetPos de plus)
local function GetBonePos(ent, boneid, entPos)
	if not boneid then return ent:GetPos() end
	local pos = ent:GetBonePosition(boneid)

	if pos == (entPos or ent:GetPos()) then
		local mat = ent:GetBoneMatrix(boneid)

		if mat then
			pos = mat:GetTranslation()
		end
	end

	return pos
end

/*
	Draw the cable and the weedbranches
*/
local rope_beam = Material("cable/new_cable_lit")
local rope_color = Color(135,105,83)

// SUNSET PERF 29/10/2026 : copie de zclib.Rope.Update (zclib/util/cl_rope.lua) calculee en place.
// Chaque point garde ses propres Vector position/velocity, modifies par Set/Sub/Div/Add/Mul dans le meme ordre
// que les operateurs d'origine (a - b, a / n, a + b, a * n) : memes flottants. Le point 1 et le dernier recoivent
// une copie de from/to au lieu de la reference (memes valeurs).
local ropeOffset = Vector(0, 0, 10)
local ropeTmp1, ropeTmp2 = Vector(), Vector()
local ropeGrav = Vector()
local lookVec = Vector()
local hookAng = Angle()
local branchAng = Angle()
local lerpTmp = Vector()

// pos:Add(Lerp(0.3, a, b)) en place : Lerp(t, a, b) = a + (b - a) * t (lua/includes/util.lua), memes operations
local function AddLerp(pos, t, a, b)
	if t > 1 then pos:Add(b) return end
	if t < 0 then pos:Add(a) return end
	lerpTmp:Set(b)
	lerpTmp:Sub(a)
	lerpTmp:Mul(t)
	lerpTmp:Add(a)
	pos:Add(lerpTmp)
end

// Les points crees par zclib.Rope.Setup (ou par l'ancien code avant un lua refresh) partagent des Vector
// (from, vector_origin) : chaque point recoit sa propre copie avant le premier calcul en place
local function RopeOwnPoints(Dryline, RopePoints)
	if Dryline.zgo2_RopeOwned == RopePoints then return end

	for _, pt in pairs(RopePoints) do
		if pt.position then pt.position = Vector(pt.position) end
		if pt.velocity then pt.velocity = Vector(pt.velocity) end
	end

	Dryline.zgo2_RopeOwned = RopePoints
end

local function RopeUpdate(Dryline, RopePoints, v_start, v_end, length, grav, damp)
	if not v_end then return end
	if not v_start then return end

	// This fixes the rope breaking when both start and end are the same
	if v_end == v_start then
		v_end = v_start + ropeOffset
	end

	RopeOwnPoints(Dryline, RopePoints)

	local dist = v_end:DistToSqr(v_start)
	dist = (dist / length) * 0.1

	// gravity * 0.001, identique pour tous les points
	ropeGrav:Set(grav)
	ropeGrav:Mul(0.001)

	local velMul = dist * 0.01

	for point = 1, length do
		local pt = RopePoints[point]
		if not pt.position then pt.position = Vector(0, 0, 0) end
		local ptPos = pt.position

		// math.Clamp(point - 1, 1, length) / math.Clamp(point + 1, 1, length)
		local prev = RopePoints[point > 1 and point - 1 or 1]
		local nxt = RopePoints[point < length and point + 1 or length]

		local position1 = ropeTmp1
		position1:Set(prev.position or vector_origin)
		position1:Sub(ptPos)
		local length1 = math.max(position1:Length(), dist)

		local position2 = ropeTmp2
		position2:Set(nxt.position or vector_origin)
		position2:Sub(ptPos)
		local length2 = math.max(position2:Length(), dist)

		// velocity = (position1 / length1) + (position2 / length2) + (gravity * 0.001)
		position1:Div(length1)
		position2:Div(length2)
		position1:Add(position2)
		position1:Add(ropeGrav)

		// velocity = (velocity * damping) + velocity * (dist * 0.01)
		local vel = pt.velocity
		vel:Mul(damp)
		position1:Mul(velMul)
		vel:Add(position1)

		ptPos:Add(vel)
	end

	RopePoints[1].position:Set(v_start)
	RopePoints[length].position:Set(v_end)
end

function zgo2.Dryline.Draw(Dryline, DrylinePos)

	/*
	local min, max = Dryline:GetCollisionBounds()
	render.SetColorMaterial()
	render.DrawBox(Dryline:GetPos(), Dryline:GetWallAngle(), min, max, zclib.colors[ "zone_green01" ])
	*/

	if not IsValid(Dryline) then
		Dryline.LinePoints = nil
		return
	end

	local rope_boneid = Dryline:LookupBone("rope_point")
	local hook_boneid = Dryline:LookupBone("hook")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	if not rope_boneid then return end
	if not hook_boneid then return end

	// DrylinePos (lu par PreDraw), EndPoint : lus une seule fois par passage puis partages en lecture seule.
	// Rien ne les modifie (SetPos copie, la corde ne fait que copier from/to).
	local DPos = DrylinePos or Dryline:GetPos()
	local from = GetBonePos(Dryline, rope_boneid, DPos)
	local EndPoint = Dryline:GetEndPoint()
	local to = EndPoint
	if not to then
		Dryline.LinePoints = nil
		return
	end

	// If we have the clientmodel of the hook endpoint then use its rope_point instead
	// SUNSET PERF 29/10/2026 : zgo2_EPMPos = le Vector donne au dernier SetPos du modele (GetPos le rend a l'identique,
	// le modele n'a pas de parent) ; nil tant qu'il n'a pas ete place (modele neuf ou cree avant un lua refresh)
	if IsValid(Dryline.EndPointModel) then to = GetBonePos(Dryline.EndPointModel, rope_boneid, Dryline.zgo2_EPMPos) end

	if not to then return end

	// Be aligned with the wall
	Dryline:SetRenderAngles(Dryline:GetWallAngle())

	// Let the hook look at the end point on the Roll angle
	lookVec:Set(from)
	lookVec:Sub(to)
	local LookAt = lookVec:Angle()
	hookAng:SetUnpacked(0, 0, -LookAt.p)
	Dryline:ManipulateBoneAngles(hook_boneid,hookAng)

	// If the start or end point changed then we need to rebuild the linepoints
	if Dryline.LastEndPoint ~= EndPoint or Dryline.LastPos ~= DPos then
		Dryline.LastEndPoint = EndPoint
		Dryline.LastPos = DPos

		Dryline.BranchLimit = nil
		Dryline.LinePoints = nil
		zgo2.Dryline.RemoveBranchModels(Dryline)
	end

	local Length = zgo2.Dryline.GetBranchLimit(Dryline)

	// Create rope points
	if Dryline.LinePoints == nil then Dryline.LinePoints = zclib.Rope.Setup(Length, from) end

	local grav_redcuion = (1 / zgo2.config.Dryline.Distance) * math.Clamp(zgo2.config.Dryline.Distance - from:Distance(to),0,zgo2.config.Dryline.Distance)
	gravity:SetUnpacked(0, 0, -0.3 * grav_redcuion)

	// Updates the Rope points to move physicly
	if Dryline.LinePoints and next(Dryline.LinePoints) ~= nil then RopeUpdate(Dryline, Dryline.LinePoints, from, to, Length, gravity, damping) end

	// Draw the rope
	zclib.Rope.Draw(Dryline.LinePoints, from, to, Length, rope_beam, nil, rope_color,2)

	// Create EntPoint Hook model
	if not IsValid(Dryline.EndPointModel) then
		local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_dryline.mdl")

		if IsValid(ent) then
			ent:Spawn()
			Dryline.EndPointModel = ent
			Dryline.zgo2_EPMPos = nil
		end
	else
		Dryline.EndPointModel:SetPos(EndPoint)
		// EndPoint n'est jamais modifie ensuite (lu en lecture seule, SetPos copie)
		Dryline.zgo2_EPMPos = EndPoint
		Dryline.EndPointModel:SetAngles(Dryline:GetWallEndAngle())

		if from.z < to.z then
			lookVec:Set(to)
			lookVec:Sub(from)
			LookAt = lookVec:Angle()
			hookAng:SetUnpacked(0, 0, -LookAt.p)
			Dryline.EndPointModel:ManipulateBoneAngles(hook_boneid,hookAng)
		else
			Dryline.EndPointModel:ManipulateBoneAngles(hook_boneid,angle_zero)
		end
	end

	// Debug points
	//for k,v in pairs(Dryline.LinePoints) do debugoverlay.Sphere(v.position,1,0.01,Color( 0,255, 0 ),true) end

	// Position the weedbranches on the rope
	if not Dryline.WeedBranches then return end

	local index = 1
	// CurTime ne change pas pendant l'image
	local CT = CurTime()
	for spot, data in pairs(Dryline.WeedBranches) do
		if not IsValid(data.ent) then
			local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
			if not IsValid(ent) then continue end
			ent:Spawn()

			data.ent = ent

			// Creates / Updates the plants lua materials
			zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(data.id),nil,data.ent.Dried)
		else
			if data.ent.RndRotation == nil then data.ent.RndRotation = math.random(360) end

			// SUNSET PERF 29/10/2026 : un seul Angle reutilise (SetAngles copie) et 1 Vector par branche (Up) au lieu de ~7.
			// up * 18 + position = position + up * 18 (addition commutative) : memes valeurs.
			local wAng = branchAng
			wAng:SetUnpacked(math.sin(CT + data.ent.RndRotation) * 2,data.ent.RndRotation + CT,180 + (2 * math.sin(CT + data.ent.RndRotation)))

			local pos
			if Dryline.LinePoints[ spot ] and Dryline.LinePoints[ spot ].position then
				pos = wAng:Up()
				pos:Mul(18)
				if spot == 1 then
					AddLerp(pos,0.3,Dryline.LinePoints[ spot ].position,Dryline.LinePoints[ spot + 1 ].position)
				elseif spot == Length then
					AddLerp(pos,0.3,Dryline.LinePoints[ spot ].position,Dryline.LinePoints[ spot - 1 ].position)
				else
					pos:Add(Dryline.LinePoints[ spot ].position)
				end
			else
				pos = DPos
			end
			data.ent:SetPos(pos)

			data.ent:SetAngles(wAng)

			if zgo2.Dryline.IsDried(Dryline,spot) and not data.ent.Dried then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

				// Disable normal leafs
				data.ent:SetBodygroup(4,1)

				// Enable shrunk leafs
				data.ent:SetBodygroup(6,1)
				data.ent:SetBodygroup(7,1)
				data.ent:SetBodygroup(8,1)

				// Disable hair
				data.ent:SetBodygroup(3,1)

				zclib.Sound.EmitFromPosition(data.ent:GetPos(),"zgo2_plant_hang")

				data.ent.Dried = true

				zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(data.id),nil,data.ent.Dried)
			end

			index = index + 1
		end
	end
end

/*
	Called from server to inform the client that the weedbranch count changed
*/
net.Receive("zgo2.Dryline.Update", function(len)
	zclib.Debug_Net("zgo2.Dryline.Update", len)
	local Dryline = net.ReadEntity()
	if not IsValid(Dryline) then return end

	zgo2.Dryline.RemoveBranchModels(Dryline)

	Dryline.WeedBranches = {}
	for i = 1, net.ReadUInt(20) do
		Dryline.WeedBranches[ net.ReadUInt(20) ] = {
			id = net.ReadUInt(20),
			amount = net.ReadUInt(20),
			time = net.ReadUInt(32)
		}
	end
end)

/*
	Draw the progress bar
*/
// SUNSET PERF 29/10/2026 : capture du 28/10 23h47 : 89 Ko/s. Par branche, GetPos + offset est fait en place
// (Vector neuf) et la position du joueur local n'est lue qu'une fois par image au lieu d'une fois par branche.
local offset = Vector(0,0,24)
zclib.Hook.Remove("HUDPaint", "zgo2_Dryline_draw")
zclib.Hook.Add("HUDPaint", "zgo2_Dryline_draw", function()
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	local lpPos
	for Dryline,_ in pairs(zgo2.Dryline.List) do

		if not Dryline.WeedBranches then continue end

		for spot, data in pairs(Dryline.WeedBranches) do
			if not IsValid(data.ent) then continue end
			local pos = data.ent:GetPos()
			pos:Add(offset)

			if lpPos == nil then lpPos = LocalPlayer():GetPos() end
			if zclib.util.InDistance(pos, lpPos, 200) then

				local data2D = pos:ToScreen()
				local dur = zgo2.Dryline.GetTime(Dryline, spot)
				local prog = math.Clamp((1 / dur) * (CurTime() - data.time),0,1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				if prog < 1 then
					cam.Start2D()
						zgo2.util.DrawBar(100 * zclib.wM, 20 * zclib.hM, zclib.Materials.Get("time"), zclib.colors[ "green01" ], data2D.x, data2D.y, prog)
					cam.End2D()
				end
			end
		end
	end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/dryline/sh_dryline.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Dryline = zgo2.Dryline or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

/*

	Drylines are used to dry weed, they are 2 anker points connected by a rope / line
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

*/

/*
	How many branches can fit on that rope
*/
function zgo2.Dryline.GetBranchLimit(Dryline)
	if Dryline.BranchLimit == nil then
		Dryline.BranchLimit = math.Clamp(math.Round(Dryline:GetPos():Distance(Dryline:GetEndPoint()) / 15),2,zgo2.config.Dryline.BranchLimit)
	end
	return Dryline.BranchLimit
end

/*
	How much does this rope cost
*/
function zgo2.Dryline.GetCost(startPos,endPos)
	return math.Round((startPos:Distance(endPos) / 10) * zgo2.config.Dryline.CostPerUnit)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

/*
	Returns how long it takes for this weedbranch spot to dry
*/
function zgo2.Dryline.GetTime(Dryline,spot)
	if not Dryline.WeedBranches[spot] then return 0 end

	local drytime = zgo2.config.Dryline.DryTime
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	// TODO Modify drytime later when a fan is pointed at this spot

	return drytime
end

/*
	Returns if the weedbranch is done drying
*/
function zgo2.Dryline.IsDried(Dryline,spot)
	if not Dryline.WeedBranches[spot] then return false end
	return CurTime() > (Dryline.WeedBranches[spot].time + zgo2.Dryline.GetTime(Dryline,spot))
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/generator/cl_generator.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Generator = zgo2.Generator or {}
zgo2.Generator.List = zgo2.Generator.List or {}

/*

	Generators provide power and refill over time

*/
function zgo2.Generator.Initialize(Generator)
	Generator:DrawShadow(false)
	Generator:DestroyShadow()

	timer.Simple(0.2, function()
		if IsValid(Generator) then
			Generator.m_Initialized = true
		end
	end)
end

function zgo2.Generator.OnRemove(Generator)
	zgo2.Generator.List[Generator] = nil
	Generator:StopSound("zgo2_generator_loop")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*
	Draw ui
*/
function zgo2.Generator.OnDraw(Generator)

	if zgo2.config.Cable.AlwaysRender then
		zgo2.PowerLines.PreDraw()
	end

	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Generator:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	local dat = zgo2.Generator.GetData(Generator:GetGeneratorID())
	if not dat then return end

	cam.Start3D2D(Generator:LocalToWorld(dat.UIPos.vec), Generator:LocalToWorldAngles(dat.UIPos.ang), dat.UIPos.scale)
		zgo2.util.DrawBar(600, 60, zclib.Materials.Get("zgo2_icon_power"), zclib.colors[ "orange01" ],0, -20, (1 / 1000) * Generator:GetPower())
		zgo2.util.DrawBar(600, 40, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "yellow01" ],0, 50, (1 / zgo2.Generator.GetFuelCapacity(Generator)) * Generator:GetFuel())

		zgo2.util.DrawButton(-150, 200, 100, 100, zclib.Materials.Get("switch"), Generator:GetTurnedOn() and zclib.colors[ "orange01" ] or zclib.colors[ "blue02" ], Generator:OnSwitch(LocalPlayer()))
		zgo2.util.DrawButton(150, 200, 100, 100, zclib.Materials.Get("plus"), zclib.colors[ "green01" ], Generator:OnConnect(LocalPlayer()))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		draw.SimpleText(zgo2.Generator.GetPowerNeed(Generator) .. " / " .. dat.PowerRate, zclib.GetFont("zclib_world_font_medium"), 0, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function zgo2.Generator.OnThink(Generator)

	zgo2.Generator.List[Generator] = true

	local ShowEffects = Generator:GetTurnedOn() and zclib.util.InDistance(Generator:GetPos(), LocalPlayer():GetPos(), 500)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	zclib.util.LoopedSound(Generator, "zgo2_generator_loop", ShowEffects)

	zclib.VibrationSystem.Run(Generator,ShowEffects,1)

	if ShowEffects then
		if not Generator.ExaustEffect then
			zclib.Effect.ParticleEffectAttach("zgo2_exaust", PATTACH_POINT_FOLLOW, Generator, 1)
			Generator.ExaustEffect = true
		end
	else
		if Generator.ExaustEffect then
			Generator:StopParticles()
			Generator.ExaustEffect = nil
		end
	end

	if zclib.util.InDistance(Generator:GetPos(), LocalPlayer():GetPos(), 1000) == false then
		Generator.ReceiveGeneratorData = nil
		return
	end

	// Ask the server about the current connected entities from this generator
	if (Generator.NextDataRequest == nil or CurTime() > Generator.NextDataRequest) and not Generator.ReceiveGeneratorData then
		net.Start("zgo2.Generator.UpdateAll")
		net.WriteEntity(Generator)
		net.SendToServer()
		Generator.NextDataRequest = CurTime() + 3
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

/*
	Called from server to open the powerline connection selector for the player
*/
net.Receive("zgo2.Generator.Connect", function(len)
    zclib.Debug_Net("zgo2.Generator.Connect", len)

    local Generator = net.ReadEntity()

	if not IsValid(Generator) then return end
	if Generator:GetClass() ~= "zgo2_generator" then return end

	zgo2.Generator.ConnectSelector(Generator)
end)

/*
	Gets called when the server updates the player about a lamp getting connected / disconnected to / from the generator
*/
net.Receive("zgo2.Generator.Update", function(len)
	zclib.Debug_Net("zgo2.Generator.Update", len)

	local Generator = net.ReadEntity()
	local ent = net.ReadEntity()
	local connected = net.ReadBool()
	if not IsValid(Generator) then return end
	if not IsValid(ent) then return end

	if Generator.ConnectedEntities == nil then Generator.ConnectedEntities = {} end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	if connected then
		Generator.ConnectedEntities[ent] = true
	else
		Generator.ConnectedEntities[ent] = nil
	end
end)

/*
	Gets called when the server updates the player about every single lamp connected to this generator
*/
net.Receive("zgo2.Generator.UpdateAll", function(len)
	zclib.Debug_Net("zgo2.Generator.UpdateAll", len)

	local Generator = net.ReadEntity()
	local count = net.ReadUInt(10)

	local list = {}
	for i=1,count do list[i] = net.ReadEntity() end

	if not IsValid(Generator) then return end

	Generator.ConnectedEntities = {}

	for k,v in pairs(list) do
		Generator.ConnectedEntities[v] = true
	end

	Generator.ReceiveGeneratorData = true
end)

function zgo2.Generator.ConnectSelector(Generator)

	local ply = LocalPlayer()
	zclib.PointerSystem.Start(Generator, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "yellow01" ]
		zclib.PointerSystem.Data.ActionName =  zgo2.language["Connect"] .. " / " .. zgo2.language["Disconnect"]
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		-- OnLeftClick
		local ent = zclib.PointerSystem.Data.HitEntity

		if zgo2.Generator.CanConnect(Generator,ent) then
			net.Start("zgo2.Generator.Connect")
			net.WriteEntity(Generator)
			net.WriteEntity(ent)
			net.SendToServer()
		end
	end, function()

		-- Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then

			local ent = zclib.PointerSystem.Data.HitEntity
			if zgo2.Generator.CanConnect(Generator,ent) and zclib.util.InDistance((Generator:GetPos() + ent:GetPos()) / 2,ply:GetPos(), zgo2.config.Cable.Distance) then
				zclib.PointerSystem.Data.MainColor = zclib.colors[ "yellow01" ]
				zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
			else
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
				zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
				zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
			end
		end
	end,nil,nil,function()

		for k,v in ipairs(ents.FindInSphere(LocalPlayer():GetPos(),zgo2.config.Cable.Distance)) do
			if not IsValid(v) then continue end
			if not zgo2.Generator.CanConnect(Generator,v) then continue end
			zgo2.HUD.Draw(v,function()
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_giant"), 0, 0, zclib.colors[ "yellow01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end)
		end

		if not zgo2.config.Cable.AlwaysRender then
			zgo2.PowerLines.PreDraw()
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/generator/cl_powerlines.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		if not ent.m_Initialized then continue end

		if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), 1000) == false then continue end

		if ent.ConnectedEntities then
			for k,v in pairs(ent.ConnectedEntities) do
				zgo2.PowerLines.Draw(ent,k)
			end
		end
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		local from = gen:LocalToWorld(vec02)
		local to = ent:LocalToWorld(zgo2.PowerLines.GetBatteryPos(ent))

		// Render the rope
		if to then
			local r_start = from
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			// Create rope points
			if ent.LinePoints == nil then
				ent.LinePoints = zclib.Rope.Setup(Length, r_start)
			end

			// Updates the Rope points to move physicly
			if ent.LinePoints and table.Count(ent.LinePoints) > 0 then
				zclib.Rope.Update(ent.LinePoints, r_start, to, Length, gravity, damping)
			end

			// Draw the rope
			zclib.Rope.Draw(ent.LinePoints, r_start, to, Length, rope_beam, nil, color_white,2)
		else
			ent.LinePoints = nil
		end
	else
		ent.LinePoints = nil
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
]=])
A("addons/gms_zero_weed/lua/","zgo2/generator/sh_generator.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Generator = zgo2.Generator or {}
zgo2.Generator.List = zgo2.Generator.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*

	Generators provide power and refill over time

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987



/*
	Get the UniqueID
*/
function zgo2.Generator.GetID(ListID)
    return zgo2.Generator.GetData(ListID).uniqueid
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*
	Get the list id
*/
function zgo2.Generator.GetListID(UniqueID)
    return zgo2.config.Generators_ListID[UniqueID] or 0
end

/*
	Get the Generator config data
*/
function zgo2.Generator.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Generators[UniqueID] then return zgo2.config.Generators[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Generator.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Generators[id] then
        return zgo2.config.Generators[id]
    end
end

/*
	Returns if the generator can be connected to this entity
*/
function zgo2.Generator.CanConnect(Generator,ent)
	if not IsValid(ent) then return false end
	if ent:GetClass() == "zgo2_lamp" then return true end
	if ent:GetClass() == "zgo2_pump" then return true end
	if ent:GetClass() == "zgo2_clipper" and ent:GetHasMotor() then return true end
	return false
end

/*
	Returns how much fuel the generator can hold
*/
function zgo2.Generator.GetFuelCapacity(Generator)
	local dat = zgo2.Generator.GetData(Generator:GetGeneratorID())
	return dat.Capacity or 2000
end

/*
	Returns how much power the generator produces per second
*/
function zgo2.Generator.GetPowerRate(Generator)
	local dat = zgo2.Generator.GetData(Generator:GetGeneratorID())
	return dat.PowerRate or 2000
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Returns how much energy is currently needed from the ConnectedEntities
*/
function zgo2.Generator.GetPowerNeed(Generator)
	local val = 0
	if Generator.ConnectedEntities then
		for ent,_ in pairs(Generator.ConnectedEntities) do
			if not IsValid(ent) then continue end
			val = val + ent:GetPowerNeed()
		end
	end
	return val
end

/*
	Returns if the generator is full of fuel
*/
function zgo2.Generator.FuelLimitReached(Generator)
	return Generator:GetFuel() >= zgo2.Generator.GetFuelCapacity(Generator)
end

function zgo2.Generator.GetName(UniqueID)
	local dat = zgo2.Generator.GetData(UniqueID)
	if not dat then return "Unkown" end
	return dat.name
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/generic/cl_csent_cleanup.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*
	Quick system to cleanup client models out of distance
*/
zgo2.ClientModels = zgo2.ClientModels or {}
zclib.Timer.Remove("zgo2_clientmodel_cleanup")

zclib.Timer.Create("zgo2_clientmodel_cleanup", 10, 0, function()
	if zgo2.ClientModels then
		// SUNSET PERF 22/12/2026 : les modeles retires sortent aussi de la liste (elle grossissait toute la session)
		for k, ent in pairs(zgo2.ClientModels) do
			if not IsValid(ent) then zgo2.ClientModels[k] = nil continue end

			if not IsValid(ent:GetParent()) then
				ent:Remove()
				zgo2.ClientModels[k] = nil
				continue
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

			if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), 1000) == false then
				ent:Remove()
				zgo2.ClientModels[k] = nil
			end
		end
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])

