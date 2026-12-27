-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d7cf41a9b992.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/rack/sh_rack.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Rack = zgo2.Rack or {}

/*

	Players can place pots on the rack, just so the pots just stand randomly in a room. Idk looks better
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

*/

/*
	Get the UniqueID
*/
function zgo2.Rack.GetID(ListID)
    return zgo2.Rack.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Rack.GetListID(UniqueID)
    return zgo2.config.Racks_ListID[UniqueID] or 0
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*
	Get the Rack config data
*/
function zgo2.Rack.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Racks[UniqueID] then return zgo2.config.Racks[UniqueID] end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Rack.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Racks[id] then
        return zgo2.config.Racks[id]
    end
end

/*
	Returns the name
*/
function zgo2.Rack.GetName(UniqueID)
	local dat = zgo2.Rack.GetData(UniqueID)
	if not dat then return "Unkown" end
	return dat.name
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
]=])
A("addons/gms_zero_weed/lua/","zgo2/seed/cl_seed.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Seed = zgo2.Seed or {}
zgo2.Seed.List = zgo2.Seed.List or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	The player can grow plants in Seeds if the bot has soil in it

*/
function zgo2.Seed.Initialize(Seed)
	timer.Simple(0.25,function()
		if IsValid(Seed) then
			Seed.Initialized = true
		end
	end)
end

function zgo2.Seed.OnThink(Seed)
	if zgo2.Seed.List[Seed] == nil then
		zgo2.Seed.List[Seed] = true
	end
end

function zgo2.Seed.Draw(Seed)
	zgo2.HUD.Draw(Seed,function()
		draw.SimpleText(zgo2.Plant.GetName(Seed:GetPlantID()), zclib.GetFont("zclib_world_font_medium"), 0, -50, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(Seed:GetCount() .. " / " .. zgo2.config.Seedbox.Count, zclib.GetFont("zclib_world_font_medium"), 0, 0, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)
end

net.Receive("zgo2.Seed.Place", function(len)
    zclib.Debug_Net("zgo2.Seed.Place", len)
	local Seed = net.ReadEntity()

	zclib.PointerSystem.Start(Seed, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName = zgo2.language[ "Plant" ]
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		-- OnLeftClick
		net.Start("zgo2.Seed.Place")
		net.WriteEntity(Seed)
		net.SendToServer()
		zclib.PointerSystem.Stop()
	end, function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		local pot = zclib.PointerSystem.Data.HitEntity
		if IsValid(pot) and pot:GetClass() == "zgo2_pot" and pot:GetHasSoil() and not IsValid(pot:GetPlant()) then
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		else
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
		end

		-- Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then

			local ent = pot
			if IsValid(ent) then
				zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
				zclib.PointerSystem.Data.PreviewModel:SetModelScale(ent:GetModelScale() or 1)
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
			else
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
			end

		end
	end, nil, function()

	end)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
]=])
A("addons/gms_zero_weed/lua/","zgo2/seed/cl_seed_material.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Seed = zgo2.Seed or {}
zgo2.Seed.List = zgo2.Seed.List or {}

/*
	Rebuilds / Updates all materials which are used for this plant
*/

function zgo2.Seed.RebuildMaterial(PlantData,IsEditor)
	zgo2.Seed.GetMaterial("zgo2_seedbox_" .. (IsEditor and "editor" or PlantData.uniqueid), PlantData)
end

-- SUNSET PERF 24/09/2026 : SkipRebuild (optionnel) evite de regenerer une texture deja faite (voir zgo2.Seed.PreDraw)
function zgo2.Seed.UpdateMaterial(SeedBox,PlantData,IsEditor,SkipRebuild)
	if not IsValid(SeedBox) then return end
	if not PlantData then return end
	if not SkipRebuild then zgo2.Seed.RebuildMaterial(PlantData,IsEditor) end

	SeedBox:SetSubMaterial(0, "!zgo2_seedbox_" .. (IsEditor and "editor" or PlantData.uniqueid))

	local bud_mat
	if IsEditor then
		bud_mat = "!zgo2_plant_bud_editor"
	else
		bud_mat = "!zgo2_plant_bud_dried_" .. PlantData.uniqueid
	end
	SeedBox:SetSubMaterial(2, bud_mat)
end

zgo2.Seed.CachedMaterials = {}
function zgo2.Seed.GetMaterial(MatID,PlantData)
	local m_material

	// Create / Cache the material
	if zgo2.Seed.CachedMaterials[MatID] == nil then

		local matData = {
			[ "$basetexture" ] = "",
			[ "$halflambert" ] = 1,
			[ "$model" ] = 1,
			[ "$nodecal" ] = 1,
			[ "$detail" ] = "zerochain/zgo2/noise02",
			[ "$detailscale" ] = 10,
			[ "$detailblendfactor" ] = 0.5,
			[ "$detailblendmode" ] = 0,
			//[ "$vertexcolor" ] = 1,

			["$bumpmap"] = "zerochain/props_growop2/seedbox/zgo2_seeds_nrm",
			["$normalmapalphaenvmapmask"] = 1,

			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[1 1 1]",
			["$envmapfresnel"] = 1,

			["$phong"] = 1,
			["$phongexponent"] = 3,
			["$phongboost"] = 0.5,
			["$phongfresnelranges"] = "[1 1 1]",
			["$phongtint"] = "[1 1 1]",
		}

		zgo2.Seed.CachedMaterials[MatID] = CreateMaterial(MatID, "VertexLitGeneric", matData)
	end

	m_material = zgo2.Seed.CachedMaterials[MatID]

	local ImgurMat
	if PlantData.style.seedbox.imgur_url then
		zclib.Imgur.GetMaterial(tostring(PlantData.style.seedbox.imgur_url), function(result)
			if result then
				ImgurMat = result
			end
		end)
	end

	local base_target = zgo2.util.PushTexture(0,0,0,255,MatID,function()
		zgo2.Seed.DrawTexture(ScrW(), ScrH(), PlantData,ImgurMat)
	end)
	m_material:SetTexture("$basetexture", base_target)

	m_material:SetInt("$halflambert", 1)
	m_material:SetInt("$model", 1)

	m_material:SetTexture("$bumpmap", "zerochain/props_growop2/seedbox/zgo2_seeds_nrm")
	m_material:SetInt("$normalmapalphaenvmapmask", 1)

	/////////////////
	local v_spec_color = zclib.util.ColorToVector(PlantData.style.seedbox.phongtint)
	v_spec_color = Vector(v_spec_color.x * PlantData.style.seedbox.fresnel,v_spec_color.y * PlantData.style.seedbox.fresnel,v_spec_color.z * PlantData.style.seedbox.fresnel)

	m_material:SetInt("$phong", 1)
	m_material:SetFloat("$phongexponent", PlantData.style.seedbox.phongexponent)
	m_material:SetFloat("$phongboost", PlantData.style.seedbox.phongboost)
	m_material:SetVector("$phongfresnelranges", Vector(1 * PlantData.style.seedbox.fresnel, 4 * PlantData.style.seedbox.fresnel, 6 * PlantData.style.seedbox.fresnel))
	m_material:SetVector("$phongtint", v_spec_color)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	m_material:SetFloat("$alphatestreference",0.01)

	m_material:SetVector("$envmaptint", v_spec_color)
	m_material:SetFloat("$envmapfresnel", PlantData.style.seedbox.fresnel)
	m_material:SetFloat("$fresnelreflection", PlantData.style.seedbox.fresnel)
	m_material:SetVector("$envmapfresnelminmaxexp", Vector(1 * PlantData.style.seedbox.fresnel, 4 * PlantData.style.seedbox.fresnel, 6 * PlantData.style.seedbox.fresnel))

	/////////////////

	m_material:SetInt("$flags", 2048 + 4194304 + 16777216)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	// Refresh the material
	m_material:Recompute()

	return m_material
end

function zgo2.Seed.DrawImgur( w, h,PlantData, ImgurMat)
	local x, y = PlantData.style.seedbox.imgur_pos_x, PlantData.style.seedbox.imgur_pos_y
	local u0, v0 = 0 * PlantData.style.seedbox.imgur_scale + x, 0 * PlantData.style.seedbox.imgur_scale + y
	local u1, v1 = 1 * PlantData.style.seedbox.imgur_scale + x, 1 * PlantData.style.seedbox.imgur_scale + y
	surface.SetDrawColor(PlantData.style.seedbox.imgur_color)
	surface.SetMaterial(ImgurMat)
	surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)
end

/*
	Draws the final texture using multiply blend modes and gradients
*/
local BaseMat = Material("zerochain/props_growop2/seedbox/zgo2_seedbox_design.png","smooth")
function zgo2.Seed.DrawTexture(w, h, PlantData,ImgurMat)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	// BASE
	surface.SetDrawColor(PlantData.style.seedbox.main_color)
	surface.SetMaterial(BaseMat)
	surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	if ImgurMat then

		if PlantData.style.seedbox.imgur_blendmode == 0 then
			// Dont blend
			zgo2.Seed.DrawImgur(w, h, PlantData, ImgurMat)
		else
			// Blend according to mode
			zclib.Blendmodes.Blend(PlantData.style.seedbox.imgur_blendmode,false,function()
				zgo2.Seed.DrawImgur(w, h, PlantData, ImgurMat)
			end)
		end
	end

	if PlantData.style.seedbox.title_enabled then
		draw.SimpleText(PlantData.name, zclib.GetFont("zclib_world_font_medium"), w * PlantData.style.seedbox.title_pos_x, h * PlantData.style.seedbox.title_pos_y, PlantData.style.seedbox.title_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

-- SUNSET PERF 24/09/2026 : la texture d'une variete est commune a toutes ses boites,
-- on ne la regenere pas pour chaque boite entrant dans le champ de vision
-- SUNSET PERF 22/12/2026 : 10 passages par seconde au lieu d'un par image (ne fait que poser une texture)
local fNextScan = 0
function zgo2.Seed.PreDraw()
	local fNow = RealTime()
	if fNow < fNextScan then return end
	if not LocalPlayer().zgo2_Initialized then return end
	fNextScan = fNow + 0.1
    for ent,_ in pairs(zgo2.Seed.List) do
        if not IsValid(ent) then
			-- SUNSET PERF 24/09/2026 : retire les boites supprimees (la liste n'etait jamais videe)
			zgo2.Seed.List[ent] = nil
			continue
		end

		-- SUNSET PERF 24/09/2026 : boite hors PVS retiree de la liste, zgo2.Seed.OnThink la remet a son retour
		if ent:IsDormant() then
			ent.UpdatedSeed_material = nil
			zgo2.Seed.List[ent] = nil
			continue
		end

		if not ent.Initialized then continue end

        // If we cant see the Seed then skip
        if zclib.util.IsInsideViewCone(ent:GetPos(),EyePos(),EyeAngles(),1000,2000) == false then
			ent.UpdatedSeed_material = nil
            continue
        end

		if ent.UpdatedSeed_material == nil then

			// Get the weed entities weed id
			local PlantData = zgo2.Plant.GetData(ent:GetPlantID())
			if not PlantData then continue end

			// Creates / Updates the plants lua materials
			-- SUNSET PERF 22/12/2026 : une regeneration par variete et par 30 s au plus (zgo2/util/sh_util.lua)
			-- Cle = style.seedbox : PlantData sert deja de cle a l'effet d'ecran
			local seedbox = PlantData.style.seedbox
			local skipRebuild = not zgo2.util.NeedMaterialBuild(seedbox)
			if not skipRebuild then zgo2.util.MaterialBuilt(seedbox, seedbox.imgur_url) end
			zgo2.Seed.UpdateMaterial(ent,PlantData,false,skipRebuild)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			ent.UpdatedSeed_material = true
		end
    end
end
zclib.Hook.Remove("PreDrawHUD", "zgo2_Seed_draw")
zclib.Hook.Add("PreDrawHUD", "zgo2_Seed_draw", function() zgo2.Seed.PreDraw() end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/seedlibary/cl_seedlibary_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.SeedLibary = zgo2.SeedLibary or {}

/*

	The seedlibary stores the players seeds

*/

local SeedList = {}
local SeedLibary
net.Receive("zgo2.SeedLibary.Open", function(len, ply)
	zclib.Debug_Net("zgo2.SeedLibary.Open", len)

	SeedLibary = net.ReadEntity()

	SeedList = {}
	local count = net.ReadUInt(32)
	for i = 1, count do
		SeedList[ net.ReadUInt(32) ] = {
			id = net.ReadString(),
			count = net.ReadUInt(32),
		}
	end

	zgo2.SeedLibary.Open()
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

net.Receive("zgo2.SeedLibary.ResetInactivity", function(len)
	zclib.Debug_Net("zgo2.SeedLibary.ResetInactivity", len)
	zgo2.SeedLibary.Open()
end)

function zgo2.SeedLibary.Open()
	zclib.vgui.Page(zgo2.language[ "SeedLibary" ], function(main, top)
		main:SetSize(1000 * zclib.wM, 700 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors[ "red01" ], function()
			main:Close()
		end, function() return false end, zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		if zgo2.config.SeedLibary.InactivityReset then
			zgo2.vgui.ImageButton(top, zclib.Materials.Get("refresh"), zclib.colors[ "blue02" ], function()
				// Send net message to reset any spliced weed seed in the players libary
				net.Start("zgo2.SeedLibary.ResetInactivity")
				net.SendToServer()
			end, function() return false end, zgo2.language["seedlibary_reset_tooltip"])
		end

		local content = vgui.Create("DPanel", main)
		content:Dock(FILL)
		content:DockMargin(50 * zclib.wM, 0 * zclib.hM, 50 * zclib.wM, 10 * zclib.hM)
		content.Paint = function(s, w, h) end
		content:InvalidateLayout(true)
		content:InvalidateParent(true)


		local list, scroll = zclib.vgui.List(content)
		list:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll:DockMargin(0 * zclib.wM, 5 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll.Paint = function(s, w, h) end
		list.Paint = function(s, w, h) end

		for i = 1, 10 do
			local itm = list:Add("DPanel")
			itm:SetSize(171 * zclib.wM, 265 * zclib.hM)
			itm.Paint = function(s, w, h)
				draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])
			end

			local SlotData = SeedList[i]
			if not SlotData then continue end

			local PlantData = zgo2.Plant.GetData(SlotData.id)
			if not PlantData then
				continue
			end

			local imgpnl = vgui.Create("DImageButton", itm)
			imgpnl:SetTall(166 * zclib.wM)
			imgpnl:Dock(TOP)
			local img = zclib.Snapshoter.Get({
				class = "zgo2_seed",
				model = "models/zerochain/props_growop2/zgo2_weedseeds.mdl",
				PlantID = SlotData.id,
			}, imgpnl)
			imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")

			imgpnl.PaintOver = function(s, w, h)
				surface.SetDrawColor(zclib.colors[ "black_a200" ])
				surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
				surface.DrawTexturedRectRotated(w / 2, h / 2, h, w, -90)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

				draw.SimpleText("x"..SlotData.count, zclib.GetFont("zclib_font_mediumsmall"), w - (10 * zclib.wM), 0 * zclib.hM, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

				if s:IsHovered() then draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a15" ]) end
			end
			imgpnl.DoClick = function()
				zclib.vgui.PlaySound("UI/buttonclick.wav")

				// Call net message to drop this seed entity from the libary
				net.Start("zgo2.SeedLibary.Drop")
				net.WriteEntity(SeedLibary)
				net.WriteUInt(i,32)
				net.SendToServer()

				imgpnl:SetDisabled(true)

				timer.Simple(1.5,function()
					if IsValid(imgpnl) then
						imgpnl:SetDisabled(false)
					end
				end)
			end

			if PlantData.SplicedConfig then

				local function AddLabel(txt,font,color)
					local lbl = vgui.Create("DLabel", itm)
					lbl:SetSize(500, 30 * zclib.hM)
					lbl:Dock(TOP)
					//lbl:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM,5 * zclib.hM)
					lbl:SetFont(font)
					lbl:SetTextColor(color)
					lbl:SetText(txt)
					lbl:SetContentAlignment(5)
					lbl.Paint = function(s, w, h)
						draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a100" ])
					end
				end

				AddLabel(tostring(PlantData.name),zclib.GetFont("zclib_font_small"),color_white)

				AddLabel(tostring(PlantData.creator_name),zclib.GetFont("zclib_font_small"),zclib.colors[ "text01" ])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

				local Activity = PlantData.Activity

				local lbl = vgui.Create("DLabel", itm)
				lbl:SetSize(500, 30 * zclib.hM)
				lbl:Dock(FILL)
				lbl:SetFont(zclib.GetFont("zclib_font_small"))
				lbl:SetTextColor(zclib.colors[ "text01" ])
				lbl:SetText("")
				lbl:SetContentAlignment(5)
				lbl.Paint = function(s, w, h) draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a100" ]) end
				lbl.PaintOver = function(s, w, h)

					local SecondsLeft = (Activity + zgo2.Plant.GetLifeTime(SlotData.id)) - os.time()
					SecondsLeft = string.FormattedTime( SecondsLeft )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

					local hours,minutes,seconds = SecondsLeft.h,SecondsLeft.m,SecondsLeft.s
					if hours < 10 then hours = "0"..hours end
					if minutes < 10 then minutes = "0"..minutes end
					if seconds < 10 then seconds = "0"..seconds end

					lbl:SetText(hours .. ":" .. minutes .. ":" .. seconds)
				end
			else
				local lbl = vgui.Create("DLabel", itm)
				lbl:Dock(FILL)
				lbl:SetFont(zclib.GetFont("zclib_font_small"))
				lbl:SetTextColor(color_white)
				lbl:SetText("-")
				lbl:SetContentAlignment(5)
				lbl.Paint = function(s, w, h) draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a100" ]) end
			end
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/seedlibary/sh_seedlibary.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.SeedLibary = zgo2.SeedLibary or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
]=])
A("addons/gms_zero_weed/lua/","zgo2/shop/cl_shop.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Shop = zgo2.Shop or {}

/*
	Called from the server to tell the client what category and itemid this entity is bound to
*/
net.Receive("zgo2.Shop.Update", function(len,ply)
    zclib.Debug_Net("zgo2.Shop.Update", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	local ent = net.ReadEntity()
	if not IsValid(ent) then return end
	if not ent:IsValid() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	local price = net.ReadUInt(32)
	if not price then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	ent.zgo2_shop_price = price
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
]=])
A("addons/gms_zero_weed/lua/","zgo2/shop/sh_shop.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Shop = zgo2.Shop or {}
zgo2.Shop.List = zgo2.Shop.List or {}
zgo2.Shop.IsItem = {}

/*
	Returns the spawn limit
*/
local function GetLimit(class,fallback)
	if not zgo2.config.ShopSpawnLimit then return fallback end
	return zgo2.config.ShopSpawnLimit[class] or fallback
end

/*
	Adds a new item to the Multitool Job
*/
local function AddItem(category,data)
	table.insert(zgo2.Shop.List[ category ].items,data)
	if data.class then
		zgo2.Shop.IsItem[data.class] = true
	else
		print()
		print("Added Shop Item has no class!")
		PrintTable(data)
		print()
	end
	zclib.CacheModel(data.mdl)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

/*
	Returns how many entities of that class the player owns
*/
local function GetEntityCount(ply,class)
	local count = 0
	local entities = ents.FindByClass(class)
	for k,v in pairs(entities) do
		if IsValid(v) and zclib.Player.IsOwner(ply, v) then
			count = count + 1
		end
	end
	return count
end

/*
	Checks if the player reached the entity limit before buying another entity from the shop
*/
function zgo2.Shop.ReachedLimit(ply,category,itemid)
	if not zgo2.Shop.List[category] then return false end
	local data = zgo2.Shop.List[category].items[itemid]
	if not data then return false end

	local max = data.max or 1

	if data.class == "zgo2_pot" and zgo2.config.Pot.SpawnLimitOverwrite and zgo2.config.Pot.SpawnLimitOverwrite[zclib.Player.GetRank(ply)] then
		max = zgo2.config.Pot.SpawnLimitOverwrite[zclib.Player.GetRank(ply)]
	end

	local result = hook.Run("zgo2.Shop.OverwriteSpawnLimit",ply,data,data.max)
	if result ~= nil then max = result end

	// How many entities are currently on the map and owned by the player
	local ent_count = GetEntityCount(ply,data.class)

	return ent_count >= max
end

/*
	Checks if the player is allowed to buy this item
*/
function zgo2.Shop.CanBuy(ply,category,itemid)
	if not zgo2.Shop.List[category] then return false end
	local data = zgo2.Shop.List[category].items[itemid]
	if not data then return false end

	local canbuy
	if data.canbuy then canbuy = data.canbuy(ply) end
	if canbuy ~= nil then return canbuy end

	local result = hook.Run("zgo2.Shop.CanBuy",ply,data)
	if result ~= nil then return result end

	return zgo2.Player.CanUse(ply,data)
end

/*
	Returns how much money the player would get as a refund when selling the equipment
*/
function zgo2.Shop.GetItemRefund(price)
	if not price then return end
	return (price / 100) * zgo2.config.Shop.Refund
end

function zgo2.Shop.Rebuild()

	zgo2.Shop.List = {
		["Water"] = {
			icon = "zgo2_icon_water",
			items = {}
		},
		["Pots"] = {
			icon = "zgo2_icon_pot",
			items = {}
		},
		["Lamps"] = {
			icon = "zgo2_icon_power",
			items = {}
		},
		["Tents"] = {
			icon = "zgo2_icon_tent",
			items = {}
		},
		["Seeds"] = {
			icon = "zgo2_icon_seed",
			items = {}
		},
		["Processing"] = {
			icon = "zgo2_icon_scissor",
			items = {}
		},
		["Production"] = {
			icon = "zgo2_icon_weed",
			items = {}
		}
	}

	// Can the player refund entities?
	if zgo2.config.Shop.Refund > 0 then
		zgo2.Shop.List["Sell"]  = {
			icon = "money",
			func = function()
				// Open PointerSystem for selling
				zgo2.Multitool.SellItem()
			end
		}
	end

	AddItem("Seeds", {
		name = zgo2.language["SeedLibary"],
		class = "zgo2_seedlibary",
		max = GetLimit("zgo2_seedlibary",1),
		mdl = "models/zerochain/props_growop2/zgo2_seedlibary.mdl",
		price = 1000,
		/*
		NOTE This can be used to add some custom check for the added shop item
		For a more generic way use the custom hook > zgo2.Shop.CanBuy
		canbuy = function(ply)
			return ply:Nick() == "Peter"
		end
		*/
	})
	/*
		Add all the default plant seeds
	*/
	for k, v in pairs(zgo2.Plant.GetAll()) do

		// If the plant config is a spliced data one then ignore it
		if zgo2.Plant.IsSplice(k) then continue end

		AddItem("Seeds", {
			name = v.name .. " [" .. zgo2.language[ "Seeds" ] .. "]",
			class = "zgo2_seed",
			id = k,
			mdl = "models/zerochain/props_growop2/zgo2_weedseeds.mdl",
			price = zgo2.Plant.GetTotalMoney(k) * ((1 / 100) * zgo2.config.Seedbox.Cost),
			jobs = v.jobs,
			ranks = v.ranks,
			max = GetLimit("zgo2_seed",5),
		})
	end

	for k, v in pairs(zgo2.config.Pots) do
		AddItem("Pots",{
			name = v.name,
			class = "zgo2_pot",
			mdl = zgo2.Pot.GetModel(k),
			id = k,
			price = v.price,
			jobs = v.jobs,
			ranks = v.ranks,
			canbuy = v.canbuy,
			max = GetLimit("zgo2_pot",12),
		})
	end

	for k,v in pairs(zgo2.config.Racks) do
		AddItem("Pots",{
			name = v.name,
			class = v.class,
			mdl = v.mdl,
			id = k,
			price = v.price,
			jobs = v.jobs,
			ranks = v.ranks,
			canbuy = v.canbuy,
			max = GetLimit("zgo2_rack",6),
		})
	end

	for k, v in pairs(zgo2.config.Watertanks) do
		AddItem("Water",{
			name = v.name,
			class = v.class,
			id = k,
			mdl = v.mdl,
			price = v.price,
			jobs = v.jobs,
			ranks = v.ranks,
			canbuy = v.canbuy,
			max = GetLimit("zgo2_watertank",6),
		})
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	for k, v in pairs(zgo2.config.Lamps) do

		if v.tent then
			AddItem("Tents",{
				name = v.name,
				class = v.class,
				id = k,
				mdl = v.mdl,
				price = v.price,
				jobs = v.jobs,
				ranks = v.ranks,
				canbuy = v.canbuy,
				max = GetLimit("zgo2_lamp",6),
			})
		else
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			AddItem("Lamps",{
				name = v.name,
				class = v.class,
				id = k,
				mdl = v.mdl,
				price = v.price,
				jobs = v.jobs,
				ranks = v.ranks,
				canbuy = v.canbuy,
				max = GetLimit("zgo2_lamp",6),
			})
		end
	end

	for k, v in pairs(zgo2.config.Tents) do
		AddItem("Tents",{
			name = v.name,
			class = v.class,
			mdl = v.mdl,
			id = k,
			price = v.price,
			jobs = v.jobs,
			ranks = v.ranks,
			canbuy = v.canbuy,
			max = GetLimit("zgo2_tent",4),
		})
	end

	for k, v in pairs(zgo2.config.Generators) do
		AddItem("Lamps",{
			name = v.name,
			class = v.class,
			id = k,
			mdl = v.mdl,
			price = v.price,
			jobs = v.jobs,
			ranks = v.ranks,
			canbuy = v.canbuy,
			max = GetLimit("zgo2_generator",2),
		})
	end

	local NextLevelJobs = {}
	table.Merge(NextLevelJobs,zgo2.config.Jobs.Pro)
	table.Merge(NextLevelJobs,zgo2.config.Jobs.Basic)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	AddItem("Pots",{
		name = zgo2.language[ "Soil" ],
		class = "zgo2_soil",
		max = GetLimit("zgo2_soil",3),
		mdl = "models/zerochain/props_growop2/zgo2_soil.mdl",
		price = 100,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	AddItem("Processing",{
		name = zgo2.language[ "Jar Crate" ],
		class = "zgo2_jarcrate",
		max = GetLimit("zgo2_jarcrate",3),
		mdl = "models/zerochain/props_growop2/zgo2_jarcrate.mdl",
		price = 1000,
	})


	AddItem("Processing", {
		name = zgo2.language[ "Drying Line" ],
		class = "zgo2_dryline",
		max = GetLimit("zgo2_dryline",2),
		mdl = "models/zerochain/props_growop2/zgo2_dryline.mdl",
		price = 1000
	})

	AddItem("Processing", {
		name = zgo2.language[ "Weed Clipper" ],
		class = "zgo2_clipper",
		max = GetLimit("zgo2_clipper",2),
		mdl = "models/zerochain/props_growop2/zgo2_weedcruncher.mdl",
		price = 5000,
		jobs = NextLevelJobs,
	})

	AddItem("Processing", {
		name = zgo2.language[ "Weed Packer" ],
		class = "zgo2_packer",
		max = GetLimit("zgo2_packer",2),
		mdl = "models/zerochain/props_growop2/zgo2_weedpacker.mdl",
		price = 5000,
		jobs = zgo2.config.Jobs.Pro,
	})

	AddItem("Processing", {
		name = zgo2.language[ "Palette" ],
		class = "zgo2_palette",
		max = GetLimit("zgo2_palette",6),
		mdl = "models/zerochain/props_growop2/zgo2_palette.mdl",
		price = 100,
		jobs = zgo2.config.Jobs.Pro,
	})


	AddItem("Processing", {
		name = zgo2.language[ "Weed Clipper - Motor" ],
		class = "zgo2_motor",
		max = GetLimit("zgo2_motor",2),
		mdl = "models/zerochain/props_growop2/zgo2_motor.mdl",
		price = 1000,
		jobs = zgo2.config.Jobs.Pro,
	})

	AddItem("Processing", {
		name = zgo2.language[ "Jar" ],
		class = "zgo2_jar",
		max = GetLimit("zgo2_jar",12),
		mdl = "models/zerochain/props_growop2/zgo2_jar.mdl",
		price = 500,
		jobs = NextLevelJobs,
	})

	AddItem("Processing", {
		name = zgo2.language[ "Transport Crate" ],
		class = "zgo2_crate",
		max = GetLimit("zgo2_crate",6),
		mdl = "models/zerochain/props_growop2/zgo2_crate.mdl",
		price = 1000,
	})

	AddItem("Processing", {
		name = zgo2.language[ "Log Book" ],
		class = "zgo2_logbook",
		max = GetLimit("zgo2_logbook",1),
		mdl = "models/props_lab/binderblue.mdl",
		price = 1000
	})

	AddItem("Water",{
		name = zgo2.language[ "Water Pump" ],
		class = "zgo2_pump",
		max = GetLimit("zgo2_pump",2),
		mdl = "models/zerochain/props_growop2/zgo2_pump.mdl",
		price = 3000,
		jobs = zgo2.config.Jobs.Pro,
	})

	AddItem("Lamps",{
		name = zgo2.language[ "Battery" ],
		class = "zgo2_battery",
		max = GetLimit("zgo2_battery",3),
		mdl = "models/zerochain/props_growop2/zgo2_battery.mdl",
		price = 500
	})

	AddItem("Lamps",{
		name = zgo2.language[ "Fuel" ],
		class = "zgo2_fuel",
		max = GetLimit("zgo2_fuel",3),
		mdl = "models/zerochain/props_growop2/zgo2_fuel.mdl",
		price = 500,
		jobs = NextLevelJobs,
	})

	AddItem("Lamps",{
		name = zgo2.language[ "Sodium Bulb" ],
		class = "zgo2_bulb",
		max = GetLimit("zgo2_bulb",3),
		mdl = "models/zerochain/props_growop2/zgo2_bulb.mdl",
		price = 500
	})

	AddItem("Processing", {
		name = zgo2.language["Splicer"],
		class = "zgo2_splicer",
		max = GetLimit("zgo2_splicer",1),
		mdl = "models/zerochain/props_growop2/zgo2_lab.mdl",
		price = 1000,
		jobs = zgo2.config.Jobs.Pro,
	})

	AddItem("Production", {
		name = zgo2.language[ "DoobyTable" ],
		class = "zgo2_doobytable",
		max = GetLimit("zgo2_doobytable",1),
		mdl = "models/zerochain/props_growop2/zgo2_doobytable.mdl",
		price = 1000
	})

	AddItem("Production", {
		name = zgo2.language["Mixer"],
		class = "zgo2_mixer",
		max = GetLimit("zgo2_mixer",5),
		mdl = "models/zerochain/props_growop2/zgo2_mixer.mdl",
		price = 1000
	})

	AddItem("Production", {
		name = zgo2.language["Oven"],
		class = "zgo2_oven",
		max = GetLimit("zgo2_oven",5),
		mdl = "models/zerochain/props_growop2/zgo2_oven.mdl",
		price = 1000
	})

	for k, v in pairs(zgo2.config.Edibles) do
		AddItem("Production",{
			name = v.name,
			class = "zgo2_backmix",
			id = k,
			mdl = v.backmix_model,
			price = v.backmix_price,
			jobs = v.jobs,
			ranks = v.ranks,
			max = GetLimit("zgo2_backmix",8),
		})
	end
end

/*
	Rebuild the shop list if the plant config got edited
*/
zclib.Hook.Add("zgo2_OnPlantConfigLoaded", "zgo2_OnPlantConfigLoaded_Shop", function()
	zgo2.Shop.Rebuild()
end)

zclib.Hook.Add("zgo2_OnPotConfigLoaded", "zgo2_OnPotConfigLoaded_Shop", function()
	zgo2.Shop.Rebuild()
end)

zgo2.Shop.Rebuild()
]=])
A("addons/gms_zero_weed/lua/","zgo2/sniffer/cl_sniffer.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

if SERVER then return end
zgo2 = zgo2 or {}
zgo2.Sniffer = zgo2.Sniffer or {}
local effect_duration = 0
local IllegalItems = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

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

net.Receive("zgo2_sniffer_check", function(len)
	IllegalItems = {}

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	local ply = LocalPlayer()

	if not IsValid(ply) then
		zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")

		return
	end

	if not ply:Alive() then
		zclib.Hook.Remove("RenderScreenspaceEffects", "zgo2_Sniffer")

		return
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	local strength = math.Clamp((1 / 500) * effect_duration, 0, 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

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

	local ply = LocalPlayer()

	if not IsValid(ply) then
		zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")

		return
	end

	if not ply:Alive() then
		zclib.Hook.Remove("HUDPaint", "zgo2_Sniffer")

		return
	end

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
]=])
A("addons/gms_zero_weed/lua/","zgo2/sniffer/sh_sniffer.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Sniffer = zgo2.Sniffer or {}
zgo2.Sniffer.Items = zgo2.Sniffer.Items or {}

local function AddItem(class,data) zgo2.Sniffer.Items[class] = data end

/*

	Zeros GrowOP - 2

*/
AddItem("zgo2_crate", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent.WeedBranches and table.Count(ent.WeedBranches) > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_doobytable", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetWeedAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_dryline", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent.WeedBranches and table.Count(ent.WeedBranches) > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_jar", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetWeedAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_baggy", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetWeedAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_joint_ent", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})
AddItem("zgo2_packer", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetWeedAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_plant", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if zgo2.Plant.HarvestReady(ent) then
			return true
		else
			return false
		end
	end
})
AddItem("zgo2_weedblock", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})
AddItem("zgo2_weedbranch", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})

/*

	Zeros GrowOP - 1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

*/
AddItem("zwf_pot", {
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetSeed() ~= 1 and ent:GetHarvestReady() then
			return true
		else
			return false
		end
	end
})
AddItem("zwf_jar",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetPlantID() ~= 1 then
			return true
		else
			return false
		end
	end
})
AddItem("zwf_pot_hydro",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetSeed() ~= 1 and ent:GetHarvestReady() then
			return true
		else
			return false
		end
	end
})
AddItem("zwf_joint_ent",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})
AddItem("zwf_palette",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetBlockCount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zwf_weedblock",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})
AddItem("zwf_weedstick",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})

/*

	Zeros Methlab - 1

*/
AddItem("zmlab_collectcrate",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetMethAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zmlab_meth",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetMethAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zmlab_meth_baggy",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetMethAmount() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zmlab_palette",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetMethAmount() > 0 then
			return true
		else
			return false
		end
	end
})

/*

	Zeros Crackermaker
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

*/
AddItem("zcm_firecracker",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})
AddItem("zcm_box",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetFireworkCount() > 0 then
			return true
		else
			return false
		end
	end
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*

	Zeros Yeastbeast
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

*/
AddItem("zyb_jar",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetMoonShine() > 0 then
			return true
		else
			return false
		end
	end
})
AddItem("zyb_jarcrate",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		if ent:GetJarCount() > 0 then
			return true
		else
			return false
		end
	end
})


/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	Zeros Methlab 2

*/
AddItem("zmlab2_item_meth",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})

AddItem("zmlab2_item_crate",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return ent:GetMethAmount() > 0
	end
})

AddItem("zmlab2_item_palette",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})

AddItem("zmlab2_item_methylamine",{
	icon = zclib.Materials.Get("zgo2_icon_illegal"),
	color = Color(233, 48, 48),
	check = function(ent)
		return true
	end
})
]=])
A("addons/gms_zero_weed/lua/","zgo2/soil/cl_soil.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Soil = zgo2.Soil or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

net.Receive("zgo2.Soil.Place", function(len)
    zclib.Debug_Net("zgo2.Soil.Place", len)
	local Soil = net.ReadEntity()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	zclib.PointerSystem.Start(Soil, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Place" ]
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		-- OnLeftClick
		net.Start("zgo2.Soil.Place")
		net.WriteEntity(Soil)
		net.SendToServer()
		zclib.PointerSystem.Stop()
	end, function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		if IsValid(zclib.PointerSystem.Data.HitEntity) and zclib.PointerSystem.Data.HitEntity:GetClass() == "zgo2_pot" then
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		else
			zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
		end

		-- Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			local ent = zclib.PointerSystem.Data.HitEntity
			if IsValid(ent) then
				zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
				zclib.PointerSystem.Data.PreviewModel:SetModelScale(ent:GetModelScale() or 1)
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
			else
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
			end

		end
	end, nil, function()

	end)
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/splicer/cl_splicer.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Splicer = zgo2.Splicer or {}
zgo2.Splicer.List = zgo2.Splicer.List or {}

/*

	Splicers are used to create new weedseeds from existing one
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

*/

function zgo2.Splicer.Initialize(Splicer)
	Splicer:DrawShadow(false)
	Splicer:DestroyShadow()

	timer.Simple(0.2, function()
		if IsValid(Splicer) then
			Splicer.m_Initialized = true
		end
	end)

	Splicer.DataSets = {}

	Splicer.ClientModels = {}
end

function zgo2.Splicer.OnRemove(Splicer)
	zgo2.Splicer.RemoveClientModels(Splicer)
	Splicer:StopSound("zgo2_Splicer_loop")

	// SUNSET PERF 22/12/2026 : la boite de graines affichee n'etait jamais supprimee avec la machine
	if IsValid(Splicer.SplicedWeedStick) then Splicer.SplicedWeedStick:Remove() end
	Splicer.SplicedWeedStick = nil
	zgo2.Splicer.List[Splicer] = nil
end

local vec01,ang01 = Vector(0,19.7,35.2),Angle(0,180,90)
function zgo2.Splicer.OnDraw(Splicer)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Splicer:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
	if Splicer:GetSpliceStart() <= 0 then return end
	if Splicer.CapSmooth > -89 then return end
	cam.Start3D2D(Splicer:LocalToWorld(vec01), Splicer:LocalToWorldAngles(ang01), 0.05)
		zgo2.util.DrawBar(400,80,zclib.Materials.Get("zgo2_icon_splice"), zgo2.colors[ "violett01" ],0, -40, (1 / zgo2.config.Splicer.SpliceTime) * (CurTime() - Splicer:GetSpliceStart()))
		draw.SimpleText(zgo2.language["Splicing"] .. (Splicer.PointText or ""), zclib.GetFont("zclib_world_font_medium"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()

	if not Splicer.NextPointChange or CurTime() > Splicer.NextPointChange then
		Splicer.NextPointChange = CurTime() + 0.5

		Splicer.PointCount = (Splicer.PointCount or 0) + 1
		if Splicer.PointCount == 3 then
			Splicer.PointCount = 0
			Splicer.PointText = ""
		end

		zclib.Effect.ParticleEffect("zgo2_scan", Splicer:LocalToWorld(Vector(0, 1.8, 33.5)), Splicer:GetAngles(), Splicer)

		Splicer.PointText = (Splicer.PointText or "") .. "."
	end
end

local function AddWeedStick(PlantData)
	if not PlantData then return end
	local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
	if not IsValid(ent) then return end
	ent:Spawn()

	// Disable normal leafs
	ent:SetBodygroup(4,1)

	// Enable shrunk leafs
	ent:SetBodygroup(6,1)
	ent:SetBodygroup(7,1)
	ent:SetBodygroup(8,1)

	// Creates / Updates the plants lua materials
	zgo2.Plant.UpdateMaterial(ent,PlantData,false,true)

	ent:SetModelScale(0.35)

	return ent
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

local function GetBonePos(ent, id)
	local pos, ang = ent:GetBonePosition(id)
	if pos == ent:GetPos() then
		local mat = ent:GetBoneMatrix(id)
		if mat then
			pos = mat:GetTranslation()
			ang = mat:GetAngles()
		end
	end

	pos = pos + ang:Up() * 2

	return pos, ang
end

function zgo2.Splicer.OnThink(Splicer)
	if not Splicer.m_Initialized then return end

	zgo2.Splicer.List[Splicer] = true

	local IsSplicing = Splicer:GetSpliceStart() > 0

	zclib.util.LoopedSound(Splicer, "zgo2_Splicer_loop", IsSplicing)

	if zclib.util.InDistance(Splicer:GetPos(), LocalPlayer():GetPos(), 300) then

		if IsSplicing then Splicer:ManipulateBoneAngles(Splicer:LookupBone("plate_jnt"),Angle(0,CurTime() * 5,0)) end

		Splicer.CapSmooth = Lerp(FrameTime() * 2,Splicer.CapSmooth or 0,IsSplicing and -90 or 0)
		Splicer:ManipulateBoneAngles(Splicer:LookupBone("door_jnt"),Angle(Splicer.CapSmooth,0,0))

		Splicer.ScannerSmooth = Lerp(FrameTime(),Splicer.ScannerSmooth or 0,IsSplicing and 0 or -19)
		Splicer:ManipulateBonePosition(Splicer:LookupBone("scanner_sticks_jnt"),Vector(0,0,Splicer.ScannerSmooth))

		// Close the chambers if we are splicing
		if not Splicer.ChamberSmoothPos then Splicer.ChamberSmoothPos = {} end
		for i = 1, 5 do

			if IsSplicing then
				Splicer.ChamberSmoothPos[i] =  Lerp(FrameTime(),Splicer.ChamberSmoothPos[i] or 0,8)
			else
				Splicer.ChamberSmoothPos[i] =  Lerp(FrameTime(),Splicer.ChamberSmoothPos[i] or 0,Splicer.DataSets[i] and 0 or 8)
			end
			Splicer:ManipulateBonePosition(Splicer:LookupBone("chamber0" .. i .. "_jnt"), Vector(Splicer.ChamberSmoothPos[i], 0, 0))
		end

		// Close the chambers doors if we got some weed dataq
		if not Splicer.ChamberSmoothAng then Splicer.ChamberSmoothAng = {} end
		for i = 1, 5 do
			if IsSplicing then
				Splicer.ChamberSmoothAng[i] =  Lerp(FrameTime(),Splicer.ChamberSmoothAng[i] or 0,0)
			else
				Splicer.ChamberSmoothAng[i] =  Lerp(FrameTime(),Splicer.ChamberSmoothAng[i] or 0,180)
			end
			Splicer:ManipulateBoneAngles(Splicer:LookupBone("chamber0" .. i .. "_door_rotate"), Angle(0, 0, Splicer.ChamberSmoothAng[ i ]))
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		if Splicer.ReceiveSplicerData then

			if not Splicer.ClientModels then Splicer.ClientModels = {} end

			for i = 1,zgo2.Splicer.ItemLimit do

				if Splicer.DataSets[i] then

					if not IsValid(Splicer.ClientModels[i]) then
						Splicer.ClientModels[i] = AddWeedStick(zgo2.Plant.GetData(Splicer.DataSets[i]))
					else
						local pos, ang = GetBonePos(Splicer, Splicer:LookupBone("chamber0" .. i .. "_jnt"))

						local ent = Splicer.ClientModels[i]
						ent:SetPos(pos)
						ent:SetAngles(ang)
					end
				else
					if IsValid(Splicer.ClientModels[i]) then
						Splicer.ClientModels[i]:Remove()
					end
				end
			end
		else

			// Ask the server about the current connected entities from this Splicer
			if (Splicer.NextDataRequest == nil or CurTime() > Splicer.NextDataRequest) then
				net.Start("zgo2.Splicer.Update")
				net.WriteEntity(Splicer)
				net.SendToServer()
				Splicer.NextDataRequest = CurTime() + 3
			end

			zgo2.Splicer.RemoveClientModels(Splicer)
		end

		Splicer:SetupBones()

		if Splicer:GetSpliceID() > 0 then
			local data = zgo2.Plant.GetData(Splicer:GetSpliceID())
			if data then
				if not Splicer.SplicedWeedStick then
					Splicer.SplicedWeedStick = ClientsideModel("models/zerochain/props_growop2/zgo2_weedseeds.mdl")
					Splicer.SplicedWeedStick:SetNoDraw(true)
					zgo2.Seed.UpdateMaterial(Splicer.SplicedWeedStick, data, false)
					zclib.Effect.ParticleEffect("zgo2_scan", Splicer:LocalToWorld(Vector(0, 1.8, 33.5)), Splicer:GetAngles(), Splicer)
				else
					local pos, ang = GetBonePos(Splicer, Splicer:LookupBone("plate_jnt"))
					if pos and ang then
						pos = pos + ang:Up() * 9
						Splicer.SplicedWeedStick:SetPos(pos)
					end
					if ang then
						ang:RotateAroundAxis(ang:Up(),-90)
						ang:RotateAroundAxis(ang:Forward(),-90)
						Splicer.SplicedWeedStick:SetAngles(ang)
					end
				end
			else
				if Splicer.SplicedWeedStick then
					Splicer.SplicedWeedStick:Remove()
					Splicer.SplicedWeedStick = nil
				end
			end
		else
			if Splicer.SplicedWeedStick then
				Splicer.SplicedWeedStick:Remove()
				Splicer.SplicedWeedStick = nil
			end
		end
	else
		Splicer.ReceiveSplicerData = nil
		zgo2.Splicer.RemoveClientModels(Splicer)

		if Splicer.SplicedWeedStick then
			Splicer.SplicedWeedStick:Remove()
			Splicer.SplicedWeedStick = nil
		end
	end
end

function zgo2.Splicer.RemoveClientModels(Splicer)
	if not Splicer.ClientModels then return end
	for i,v in pairs(Splicer.ClientModels) do
		if IsValid(v) then
			v:Remove()
		end
	end
	Splicer.ClientModels = nil
end

/*
	Gets called when the server sends the datasets to the player , either by itself or because of his request
*/
net.Receive("zgo2.Splicer.Update", function(len)
	zclib.Debug_Net("zgo2.Splicer.Update", len)

	local Splicer = net.ReadEntity()
	if not IsValid(Splicer) then return end
	if not Splicer:IsValid() then return end
	if Splicer:GetClass() ~= "zgo2_splicer" then return end

	Splicer.DataSets = {}
	local count = net.ReadUInt(8)
	for i = 1, count do Splicer.DataSets[ net.ReadUInt(8) ] = net.ReadString() end

	Splicer.ReceiveSplicerData = true

	zgo2.Splicer.RemoveClientModels(Splicer)
end)

function zgo2.Splicer.PostDraw()
	for Splicer,_ in pairs(zgo2.Splicer.List) do

        if not IsValid(Splicer) then
			continue
		end

		if not Splicer.m_Initialized then continue end

		if zclib.util.InDistance(Splicer:GetPos(), LocalPlayer():GetPos(), 300) == false then
			continue
		end

		if not Splicer.SplicedWeedStick then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		//if Splicer.CapSmooth > -89 then continue end

		local progress = (1 / zgo2.config.Splicer.SpliceTime) * (CurTime() - Splicer:GetSpliceStart())

		// Everything "behind" this normal will be clipped
		local normal = Splicer:GetUp()
		local position = normal:Dot(Splicer:LocalToWorld(Vector(0, 0, Lerp(progress, 34, 48))))

		local oldEC = render.EnableClipping( true )
		render.PushCustomClipPlane( normal, position )

		local col = zgo2.colors[ "violett01" ]
		render.MaterialOverride(zclib.Materials.Get("highlight"))
		render.SetColorModulation(1 / 255 * col.r, 1 / 255 * col.g, 1 / 255 * col.b)
		Splicer.SplicedWeedStick:DrawModel()
		render.MaterialOverride()
		render.SetColorModulation(1, 1, 1)

		render.PopCustomClipPlane()
		render.EnableClipping( oldEC )
    end
end
zclib.Hook.Remove("PostDrawTranslucentRenderables", "zgo2_Splicer_postdraw")
zclib.Hook.Add("PostDrawTranslucentRenderables", "zgo2_Splicer_postdraw", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
	if not isDraw3DSkybox then
		zgo2.Splicer.PostDraw()
	end
end)

function zgo2.Splicer.PreDraw()
	for Splicer,_ in pairs(zgo2.Splicer.List) do

        if not IsValid(Splicer) then
			continue
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		if not Splicer.m_Initialized then continue end

		if zclib.util.InDistance(Splicer:GetPos(), LocalPlayer():GetPos(), 300) == false then
			continue
		end

		if not Splicer.SplicedWeedStick then continue end

		//if Splicer.CapSmooth > -89 then continue end

		local progress = (1 / zgo2.config.Splicer.SpliceTime) * (CurTime() - Splicer:GetSpliceStart())

		local normal = -Splicer:GetUp()
		local position = normal:Dot(Splicer:LocalToWorld(Vector(0, 0, Lerp(progress, 34, 48))))
		local oldEC = render.EnableClipping( true )
		render.PushCustomClipPlane( normal, position )
		Splicer.SplicedWeedStick:DrawModel()
		render.PopCustomClipPlane()
		render.EnableClipping( oldEC )
    end
end
zclib.Hook.Remove("PreDrawTranslucentRenderables", "zgo2_Splicer_predraw")
zclib.Hook.Add("PreDrawTranslucentRenderables", "zgo2_Splicer_predraw", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
	if not isDraw3DSkybox then
		zgo2.Splicer.PreDraw()
	end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/splicer/cl_splicer_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Splicer = zgo2.Splicer or {}
zgo2.Splicer.List = zgo2.Splicer.List or {}

/*

	Splicers are used to create new weedseeds from existing one

*/

net.Receive("zgo2.Splicer.Open", function(len,ply)
    zclib.Debug_Net("zgo2SplicerNPC.Open", len)

    local Splicer = net.ReadEntity()
	if not IsValid(Splicer) then return end

	zgo2.Splicer.Open(Splicer)
end)

function zgo2.Splicer.Open(Splicer)
	zclib.vgui.Page(zgo2.language["Splicer"], function(main, top)
        main:SetSize(1100 * zclib.wM, 400 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		local Machines_content = vgui.Create("DPanel", main)
        Machines_content:Dock(FILL)
        Machines_content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        Machines_content.Paint = function(s, w, h) end

		for i = 1, zgo2.Splicer.ItemLimit do

			local PlantData = zgo2.Plant.GetData(Splicer.DataSets[ i ])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

			local itm = vgui.Create("DButton", Machines_content)
			itm:SetWide((700 / zgo2.Splicer.ItemLimit) * zclib.wM)
			itm:Dock(LEFT)
			itm:DockMargin(0,0,5 * zclib.wM,0)
			itm:SetText("")
			itm.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a50" ])
				if PlantData then
					draw.SimpleTextOutlined(PlantData.name, zclib.GetFont("zclib_font_small"), w / 2, 25 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
				else
					surface.SetDrawColor(zclib.colors[ "black_a50" ])
					surface.SetMaterial(zclib.Materials.Get("zgo2_icon_weed"))
					surface.DrawTexturedRectRotated(w / 2, h / 2, w, w, 0)
				end
			end
			itm.DoClick = function()
				zclib.vgui.PlaySound("UI/buttonclick.wav")

				if not Splicer.DataSets[ i ] then return end

				net.Start("zgo2.Splicer.Clear")
				net.WriteEntity(Splicer)
				net.WriteUInt(i,8)
				net.SendToServer()

				timer.Simple(0.35,function() if IsValid(main) then zgo2.Splicer.Open(Splicer) end end)
			end

			local CanSplice , WrongJob, WrongRank = zgo2.Splicer.CanSplice(Splicer,LocalPlayer(),i)
			if not CanSplice then
				if WrongJob then
					itm:SetTooltip(zgo2.language[ "WrongJob" ])
				elseif WrongRank then
					itm:SetTooltip(zgo2.language[ "WrongRank" ])
				end
			else
				itm:SetTooltip(zgo2.language[ "confirm_delete" ])
			end

			itm.PaintOver = function(s,w,h)

				if not CanSplice then
					zclib.util.DrawBlur(s, 1, 5)
					draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a200" ])

					local size = w * 0.7
					surface.SetDrawColor(zclib.colors[ "white_a50" ])
					surface.SetMaterial(zclib.Materials.Get("icon_locked"))
					surface.DrawTexturedRectRotated(w / 2, h / 2, size, size, 0)
				end

				if PlantData and s:IsHovered() then
					draw.RoundedBox(0, 0, (h / 2) - 20 * zclib.hM, w, 40 * zclib.hM , zclib.colors[ "black_a200" ])
					draw.SimpleTextOutlined(zgo2.language[ "Delete" ], zclib.GetFont("zclib_font_small"), w / 2, h / 2, zclib.colors[ "red01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
				end

				zclib.util.DrawOutlinedBox(0,0,w,h, 7, zclib.colors["ui04"])
			end

			if PlantData then

				local imgpnl = vgui.Create("DImage", itm)
				imgpnl:SetSize(300 * zclib.wM, 300 * zclib.hM)

				timer.Simple(0.15,function() if IsValid(imgpnl) then imgpnl:Center() end end)

				local img = zclib.Snapshoter.Get({
					class = "zgo2_plant",
					model = "models/zerochain/props_growop2/zgo2_plant_root.mdl",
					PlantID = PlantData.uniqueid,
				}, imgpnl)
				imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
			end
		end

		local Info = vgui.Create("DPanel", Machines_content)
		Info:Dock(FILL)
		Info.Paint = function(s, w, h)
			draw.RoundedBox(5, 45 * zclib.wM, 0, w - 45 * zclib.wM, h, zclib.colors[ "black_a50" ])
			draw.SimpleText(">", zclib.GetFont("zclib_font_giant"), 20 * zclib.wM,h/2, zclib.colors["black_a50"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		local btn = zgo2.vgui.Button(Info,zgo2.language["Splice"],zclib.GetFont("zclib_font_mediumsmall"),zclib.colors["green01"],function()

			if not zgo2.Splicer.CanUse(Splicer) then
				zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "ToomanyPlants" ] .. " " .. table.Count(zgo2.config.Plants), 1)

				timer.Simple(1.5, function()
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "Tryagainlater" ], 1)
				end)

				return
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

			if not zgo2.Splicer.HasEnoughSpliceData(Splicer,LocalPlayer()) then
				zclib.PanelNotify.Create(LocalPlayer(), zgo2.language["SplicerNotEnoughData"], 1)
				return
			end

			local cost = zgo2.Splicer.GetCost(Splicer)
			if not zclib.Money.Has(LocalPlayer(), cost) then
				zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "NotEnoughMoney" ], 1)
				return
			end

			zgo2.vgui.TextInput(zgo2.language["EnterPlantName"], function(name)

				if not name then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language["InvalidName"], 1)
					return
				end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

				if string.len(name) < 3 then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language["NameToShort"], 1)
					return
				end

				if string.len(name) > 20 then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language["NameToLong"], 1)
					return
				end

				if not zgo2.Splicer.CanUse(Splicer) then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "ToomanyPlants" ] .. " " .. table.Count(zgo2.config.Plants), 1)

					timer.Simple(1.5, function()
						zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "Tryagainlater" ], 1)
					end)

					return
				end

				if not zgo2.Splicer.HasEnoughSpliceData(Splicer,LocalPlayer()) then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language["SplicerNotEnoughData"], 1)
					return
				end

				local cost = zgo2.Splicer.GetCost(Splicer)
				if not zclib.Money.Has(LocalPlayer(), cost) then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "NotEnoughMoney" ], 1)
					return
				end

				net.Start("zgo2.Splicer.Start")
				net.WriteEntity(Splicer)
				net.WriteString(name)
				net.SendToServer()

				main:Close()
			end, function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			end,zgo2.language[ "Plant" ])
		end)
		btn:Dock(BOTTOM)
		btn:DockMargin(50 * zclib.wM, 5 * zclib.hM, 5 * zclib.wM, 5 * zclib.hM)
		btn:SetTall(40 * zclib.hM)

		local cost = zgo2.Splicer.GetCost(Splicer)

		local extraInfo = vgui.Create("DPanel", Info)
		extraInfo:Dock(FILL)
		extraInfo:DockMargin(45 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		extraInfo.Paint = function(s, w, h)
			draw.SimpleText("?", zclib.GetFont("zclib_font_giant"), w / 2, h / 2.2, zclib.colors[ "black_a50" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			zclib.util.DrawOutlinedBox(5 * zclib.wM, 5 * zclib.hM, w - (10 * zclib.wM), h - (50 * zclib.hM), 2, zclib.colors["black_a50"])
			zclib.util.DrawOutlinedBox(5 * zclib.wM, h - 40 * zclib.hM, w - (10 * zclib.wM), 40 * zclib.hM, 2, zclib.colors["black_a50"])
			draw.SimpleText(zclib.Money.Display(cost,true), zclib.GetFont("zclib_font_medium"), w / 2, h - 20 * zclib.hM, zclib.colors[ "red01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/splicer/sh_splicer.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Splicer = zgo2.Splicer or {}

/*

	Splicers are used to create new weedseeds from existing one
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

*/

// How many items can fit in to the splicer, this should not be touched which is why i dont add it to the main config
zgo2.Splicer.ItemLimit = 5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962


/*
	Can we create new plants
*/
function zgo2.Splicer.CanUse(Splicer)
	return table.Count(zgo2.config.Plants) < 390
end

/*
	Can we use the weedbranch at the specified slot for splicing?
*/
function zgo2.Splicer.CanSplice(Splicer,ply,Slot)
	local Data = Splicer.DataSets[Slot]
	if not Data then return true end
	Data = zgo2.Plant.GetData(Data)
	if not Data then return true end
	return zgo2.Player.CanUse(ply,Data)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*
	Returns how much it would cost to splice the current weedplants together
*/
function zgo2.Splicer.GetCost(Splicer)
	local cost = 0

	for k, v in pairs(Splicer.DataSets) do
		local val = (zgo2.Plant.GetTotalMoney(v) / 100) * zgo2.config.Splicer.SplicingCostPerPlant
		cost = cost + val
	end

	return cost
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*
	Tells us if the splicer has enough splice data sets to create a new spliced weed config
*/
function zgo2.Splicer.HasEnoughSpliceData(Splicer,ply)
	if not Splicer.DataSets then return false end
	if table.Count(Splicer.DataSets) <= 1 then return end

	local ValidSets = 0
	for slot,WeedID in pairs(Splicer.DataSets) do
		local dat = zgo2.Plant.GetData(WeedID)
		if not dat then continue end

		if zgo2.Player.CanUse(ply,dat) then
			ValidSets = ValidSets + 1
		end
	end
	return ValidSets >= 2
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
]=])
A("addons/gms_zero_weed/lua/","zgo2/tent/cl_tent.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Tent = zgo2.Tent or {}
zgo2.Tent.List = zgo2.Tent.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*

	Growboxes are used for small scale grow operations

*/
function zgo2.Tent.Initialize(Tent)
	Tent:DrawShadow(false)
	Tent:DestroyShadow()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	timer.Simple(0.2, function()
		if IsValid(Tent) then
			Tent.m_Initialized = true
		end
	end)
end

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
]=])
A("addons/gms_zero_weed/lua/","zgo2/tent/sh_tent.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Tent = zgo2.Tent or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*

	Tents are used to provide the Tents with light, depending on the Tent it can have diffrent colors, muliply bulbs and a wider light cone
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*
	Get the UniqueID
*/
function zgo2.Tent.GetID(ListID)
    return zgo2.Tent.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Tent.GetListID(UniqueID)
    return zgo2.config.Tents_ListID[UniqueID] or 0
end

/*
	Get the Tent config data
*/
function zgo2.Tent.GetData(UniqueID)
    if UniqueID == nil then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

    // If its a list id then lets return its data
    if zgo2.config.Tents[UniqueID] then return zgo2.config.Tents[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Tent.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Tents[id] then
        return zgo2.config.Tents[id]
    end
end

/*
	Returns true if the provided position is inside the model bounds (Inside the tent itself)
*/
function zgo2.Tent.IsInside(Tent,Pos)
	local min,max = Tent:GetModelBounds()

	local lPos = Tent:WorldToLocal(Pos)
	if lPos.x < max.x and lPos.x > min.x and lPos.y < max.y and lPos.y > min.y and lPos.z < max.z and lPos.z > min.z then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*
	Returns the height of the tent
*/
function zgo2.Tent.GetHeight(Tent)
	local _,max = Tent:GetModelBounds()
	return max.z
end

/*
	Returns the plant name
*/
function zgo2.Tent.GetName(UniqueID)
    local dat = zgo2.Tent.GetData(UniqueID)
	if not dat then return "Unknown" end
	return dat.name or "Unknown"
end
]=])

