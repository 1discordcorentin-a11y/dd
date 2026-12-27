-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_1da1eb7f7bd6.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/marketplace/cl_marketplace_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Marketplace = zgo2.Marketplace or {}

/*

	The Marketplace manages which players has what weed in which Marketplace in the world
	Players can sell large amounts of weed from here and also other registered entities

*/

// Create the mask for the sun fade
zclib.BMASKS.CreateMask("zgo2_sun_mask", "materials/zerochain/zgo2/sun_mask.png", "smooth noclamp")
zclib.BMASKS.CreateMask("zgo2_cloud_mask", "materials/zerochain/zgo2/map_clouds.png", "smooth noclamp")

-- SUNSET PERF 17/12/2026 : l'image d'un lieu ou d'un livreur est chargee la premiere fois qu'on l'affiche
local function SunsetImage(t)
	local m = t.img
	if istable(m) and m.bDiffere then
		m = Material(m[1], m[2])
		t.img = m
	end
	return m
end

local WorldMapWindow

// The window of the marketplace thats currently open
local MarketplaceWindow

local MarketplaceID

// A list of items which are currently selected
local CargoList = {}

/*
	Build a 2d map of the world with some locations to click on
*/
local function BuildMap(parent,OnLocationSelect,OnLocationDraw,OnDraw)
	local map = vgui.Create( "DPanel" ,parent)
	map:Dock(FILL)
	map:DockMargin(50 * zclib.wM, 0 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
	map:NoClipping(true)

	map.OnRemove = function()
		//LocalPlayer():StopSound("zgo2_map_background_ambient")
		zclib.util.LoopedSound(LocalPlayer(), "zgo2_map_background_ambient",false)
		zclib.util.LoopedSound(LocalPlayer(), "zgo2_map_marketplace_ambient",false)
	end

	map.Paint = function(s, w, h)

		// Play ambient music
		zclib.util.LoopedSound(LocalPlayer(), "zgo2_map_background_ambient", not IsValid(MarketplaceWindow))
		zclib.util.LoopedSound(LocalPlayer(), "zgo2_map_marketplace_ambient", IsValid(MarketplaceWindow))

		surface.SetDrawColor(color_white)
		surface.SetMaterial(zclib.Materials.Get("zgo2_map"))
		surface.DrawTexturedRect(0, 0, w, h)

		// Why the fuck do i even add that, just because it looks nice?
		zclib.BMASKS.BeginMask("zgo2_sun_mask")

			zclib.Blendmodes.Blend("Additive",false,function()
				surface.SetDrawColor(color_white)
				surface.SetMaterial(zclib.Materials.Get("zgo2_map_night"))
				surface.DrawTexturedRect(0, 0, w, h)
			end)
		zclib.BMASKS.EndMask("zgo2_sun_mask",-CurTime() / zgo2.config.Marketplace.Sell.Interval, 0, w, h, 240, 0 , false,true)

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		zclib.BMASKS.BeginMask("zgo2_cloud_mask")

			zclib.Blendmodes.Blend("Additive",false,function()
				surface.SetDrawColor(color_white)
				surface.SetMaterial(zclib.Materials.Get("zgo2_sun_mask"))
				local move = -CurTime() / (zgo2.config.Marketplace.Sell.Interval / 2)
				move = move * 10
				local u0, v0 = 0 + move, 0
				local u1, v1 = 1 + move, 1
				surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)
			end)
		zclib.BMASKS.EndMask("zgo2_cloud_mask",CurTime() / zgo2.config.Marketplace.Sell.Interval, 0, w, h, 50, 0 , false,true)

		if OnDraw then pcall(OnDraw,s,w,h) end

		if IsValid(MarketplaceWindow) then
			return
		end

		// Display your Transfer Limit and how many are currently active (Planes)
		surface.SetDrawColor(color_white)
		surface.SetMaterial(zclib.Materials.Get("zgo2_icon_plane"))
		surface.DrawTexturedRectRotated(w - 35 * zclib.wM,35 * zclib.hM, 60 * zclib.wM, 60 * zclib.hM, 45)

		draw.SimpleText(zgo2.Marketplace.GetFlightCount(LocalPlayer()) .. "/" .. zgo2.Marketplace.GetTransferLimit(LocalPlayer()), zclib.GetFont("zclib_font_big"), w - 60 * zclib.wM, 37 * zclib.hM, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)


		//NOTE Used for debugging to find the correct cordinates
		local x, y = input.GetCursorPos()
		x, y = s:ScreenToLocal(x, y)
		x = math.Clamp(x, 0, w)
		y = math.Clamp(y, 0, h)
		draw.SimpleText("X: " .. math.Round(x / zclib.wM), zclib.GetFont("zclib_font_small"), 9 * zclib.wM, 5 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Y: " .. math.Round(y / zclib.hM), zclib.GetFont("zclib_font_small"), 9 * zclib.wM, 25 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	map.PaintOver = function(s, w, h)
		if IsValid(MarketplaceWindow) then
			return
		end

		zclib.util.DrawOutlinedBox(0, 0, w , h , 4, zclib.colors[ "ui01" ])

		// Draw all the out going cargo transfers
		if zgo2.Marketplace.Transfers then
			for transfer_id,data in pairs(zgo2.Marketplace.Transfers) do

				// Draw the travel path
				zgo2.Marketplace.DrawPath(zclib.colors[ "text01" ],data.StartID,data.DestinationID)

				// Draw the travel plane
				zgo2.Marketplace.DrawPlane(transfer_id, data, s)

				if CurTime() > (data.TravelStart + data.TravelDuration) then
					zgo2.Marketplace.Transfers[transfer_id] = nil
				end
			end
		end
	end


	local function AddButton(name,pos,id)

		local x = pos.x * zclib.wM
		local y = pos.y * zclib.hM

		local btn = vgui.Create("DButton", map)
		btn:SetText("")
		btn:NoClipping(true)
		btn:SetWide(10 * zclib.wM)
		btn:SetTall(10 * zclib.hM)
		btn:SetPos(x - (5 * zclib.wM),y - (5 * zclib.hM))
		btn.Paint = function(s, w, h)

			if IsValid(MarketplaceWindow) then return end

			if s:IsHovered() then

				surface.SetDrawColor(color_black)
				surface.SetMaterial(zclib.Materials.Get("radial_shadow"))
				surface.DrawTexturedRectRotated(w/2, h/2, 200 * zclib.wM,200 * zclib.hM, 0)

				surface.SetDrawColor(zclib.colors["blue02"])
				surface.SetMaterial(zclib.Materials.Get("circle_48"))
				surface.DrawTexturedRectRotated(w/2, h/2, w, h,0)

				draw.RoundedBox(0, w / 2 - 1 * zclib.wM, -20 * zclib.hM, 2 * zclib.wM, 16 * zclib.hM, color_white)
				draw.SimpleTextOutlined(name, zclib.GetFont("zclib_font_small"), w / 2, -20 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)

				if zgo2.config.Marketplace.Sell.Enabled then
					// Display how much the buy % is currently on this marketplace
					local NiceRate, NiceColor = zgo2.Marketplace.GetNiceRate(id)
					draw.SimpleTextOutlined(NiceRate, zclib.GetFont("zclib_font_medium"), w / 2, -40 * zclib.hM, NiceColor , TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
				end
			else
				surface.SetDrawColor(color_white)
				surface.SetMaterial(zclib.Materials.Get("circle_48"))
				surface.DrawTexturedRectRotated(w/2, h/2, w, h,0)
			end

			if OnLocationDraw then pcall(OnLocationDraw,id,s,w,h) end
		end
		btn.DoClick = function(s)
			zclib.vgui.PlaySound("UI/buttonclick.wav")
			pcall(OnLocationSelect,id,map)
		end
	end
	for k, v in pairs(zgo2.Marketplace.List) do
		AddButton(v.name,v.pos,k)
	end

	return map
end

/*
	Creates the Mule Selection window
*/
local function SelectMule(pnl,OnSelect)

	pnl:Remove()

	local pnl = vgui.Create("DPanel", MarketplaceWindow)
	pnl:SetSize(700 * zclib.wM, 600 * zclib.hM)
	pnl:NoClipping(true)
	pnl:Center()
	pnl:DockPadding(0, 40 * zclib.hM, 0, 0)
	pnl.Paint = function(s, w, h)

		local x,y = s:LocalToScreen(0,0)
		BSHADOWS.BeginShadow()
		surface.SetDrawColor(255, 255,255)
		surface.DrawRect(x, y, w, h)
		BSHADOWS.EndShadow(1,15,1,255,0,0,true)

		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["ui02"])
		draw.SimpleText(zgo2.language[ "Choose Mule" ], zclib.GetFont("zclib_font_medium"), 10 * zclib.wM, 10 * zclib.hM, zclib.colors["text01"], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	pnl:InvalidateLayout(true)
	pnl:InvalidateParent(true)

	local SelectedMule = 1

	local Muleimage = vgui.Create( "DPanel" ,pnl)
	Muleimage:SetWide(300 * zclib.wM)
	Muleimage:Dock(LEFT)
	Muleimage:DockMargin(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
	Muleimage.Paint = function(s, w, h)
		local MuleData = zgo2.config.Mules[SelectedMule]
		if MuleData.img then
			surface.SetDrawColor(color_white)
			surface.SetMaterial(SunsetImage(MuleData))
			surface.DrawTexturedRect(0, 0, w, h)
		else
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a50" ])
		end
	end

	local Mulelist = vgui.Create( "DPanel" ,pnl)
	Mulelist:Dock(FILL)
	Mulelist:DockMargin(0 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
	Mulelist.Paint = function(s, w, h) end
	Mulelist:InvalidateLayout(true)
	Mulelist:InvalidateParent(true)

	// Build a list of all the available Mule provider
	local list, scroll = zclib.vgui.List(Mulelist)
	list:DockMargin(10 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	scroll:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	scroll.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
	end
	scroll.PaintOver = function(s,w,h)
		surface.SetDrawColor(zclib.colors["black_a100"])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w/2, h - 30 * zclib.hM, 60 * zclib.hM, w,-90)

		surface.SetDrawColor(zclib.colors["black_a100"])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w/2,30 * zclib.hM, 60 * zclib.hM, w,90)
	end

	local FreightWeight = zgo2.Marketplace.GetShippingCost(zgo2.Marketplace.List[MarketplaceID].Cargo,CargoList)

	for k,data in pairs(zgo2.config.Mules) do

		// Multiply by the mules transport cost
		local cost = zclib.Money.Display(data.cost * FreightWeight)

		local itm = list:Add("DButton")
		itm:SetText("")
		itm:SetSize(Mulelist:GetWide() - 20 * zclib.wM,80 * zclib.hM)
		itm.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, k == SelectedMule and zclib.colors[ "ui_highlight" ] or zclib.colors[ "ui00" ])
			draw.SimpleText(data.name, zclib.GetFont("zclib_font_medium"),10 * zclib.wM,5 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			draw.SimpleText(zgo2.language[ "Speed" ] .. ": " .. data.speed, zclib.GetFont("zclib_font_tiny"), 10 * zclib.wM, h - 9 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			draw.SimpleText(zgo2.language[ "Spillage" ] .. ": " .. data.spillage .. "%", zclib.GetFont("zclib_font_tiny"), w / 2, h - 9 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			draw.SimpleText(cost, zclib.GetFont("zclib_font_mediumsmall"), w - 10 * zclib.wM, h - 5 * zclib.hM, zclib.colors[ "red01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

			if data.ranks and table.Count(data.ranks) > 0 then
				surface.SetDrawColor(zclib.colors["orange01"])
				surface.SetMaterial(zclib.Materials.Get("rank"))
				surface.DrawTexturedRect(w - 30 * zclib.wM,5 * zclib.hM,25 * zclib.wM,25 * zclib.hM)
			end

			if data.jobs and table.Count(data.jobs) > 0 then
				surface.SetDrawColor(zclib.colors["blue02"])
				surface.SetMaterial(zclib.Materials.Get("job"))
				surface.DrawTexturedRect(w - 60 * zclib.wM,5 * zclib.hM,25 * zclib.wM,25 * zclib.hM)
			end

			if s:IsHovered() then
				draw.RoundedBox(5, 0, 0, w, h,zclib.colors[ "white_a15" ])
			end
		end
		itm.DoClick = function(s)
			zclib.vgui.PlaySound("UI/buttonclick.wav")
			SelectedMule = k
		end
		itm:InvalidateLayout(true)
		itm:InvalidateParent(true)
	end

	local send = zgo2.vgui.Button(Mulelist,zgo2.language[ "Choose" ],zclib.GetFont("zclib_font_mediumsmall"),zclib.colors[ "orange01" ],function()
		if not zgo2.Mule.CanUse(SelectedMule,LocalPlayer()) then
			return
		end

		// Check if the player has money
		local ShippingCost =  FreightWeight * zgo2.Mule.GetCost(SelectedMule)

		if not zclib.Money.Has(LocalPlayer(), ShippingCost) then
			zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "NotEnoughMoney" ], 1)
			return
		end

		pcall(OnSelect,SelectedMule)
	end)
	send:Dock(BOTTOM)
	send:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	send:SetTall(40 * zclib.hM)
	send:SetTooltip(zgo2.language[ "Export_tooltip" ])
end

/*
	Creates the Destination Selection window
*/
local function SelectDestination(StartID,MuleID,OnSelect,OnCancel)
	zclib.vgui.Page(zgo2.language[ "Select Destination" ], function(main, top)
		main:SetSize(1600 * zclib.wM, 800 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
			main:Close()
		end,function() return false end,zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		// Build the world map
		local Map = BuildMap(main,OnSelect,function(LocationID,s,w,h)
			if LocationID == StartID then
				local Size = w * 3
				zclib.util.DrawOutlinedBox(w / 2 - Size / 2, h / 2 - Size / 2, Size, Size, 3, zclib.colors[ "blue02" ])

				draw.SimpleTextOutlined(zgo2.language[ "Start" ], zclib.GetFont("zclib_font_medium"), w / 2, 60 * zclib.hM, zclib.colors[ "blue02" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
			end
		end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		local RightClicked
		Map.PaintOver = function(s,w,h)

			if input.IsMouseDown(MOUSE_RIGHT) then
				if not RightClicked then
					RightClicked = true
					pcall(OnCancel)
				end
				return
			end

			local x, y = input.GetCursorPos()
			x, y = s:ScreenToLocal(x, y)
			x = math.Clamp(x, 0, w)
			y = math.Clamp(y, 0, h)

			local CurPos = Vector(x,y,0)
			local DestinationID
			local LastDist = 9999999999
			for k,v in pairs(zgo2.Marketplace.List) do
				local pos = Vector(v.pos.x * zclib.wM,v.pos.y * zclib.hM,0)

				local dist = pos:Distance(CurPos)
				if dist < LastDist then
					DestinationID = k
					LastDist = dist
				end
			end
			if not DestinationID then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			// Draw a line between start and your nearest destination
			zgo2.Marketplace.DrawPath(zclib.colors[ "blue02" ],StartID,DestinationID)

			draw.RoundedBox(5, x + 10 * zclib.wM, y - 60 * zclib.hM,130 * zclib.wM, 50 * zclib.hM, zclib.colors["black_a200"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			surface.SetDrawColor(color_white)
			surface.SetMaterial(zclib.Materials.Get("zgo2_icon_plane"))
			surface.DrawTexturedRectRotated(x + 35 * zclib.wM, y - 35 * zclib.hM, 60 * zclib.wM, 60 * zclib.hM, 0)

			draw.SimpleTextOutlined(math.Round(zgo2.Marketplace.GetRealTravelDistance(StartID,DestinationID)) .. zgo2.language[ "km" ], zclib.GetFont("zclib_font_small"), x + 65 * zclib.wM, y + -15 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)
			draw.SimpleTextOutlined(string.FormattedTime( math.Round(zgo2.Marketplace.GetTravelDuration(MuleID,StartID,DestinationID)), "%02i:%02i" ), zclib.GetFont("zclib_font_small"), x + 65 * zclib.wM, y - 35 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)
		end
	end)
end

/*
	Build a small window that represents the specified marketplace which shows the players cargo that he currently can sell
*/
local contract_orange = Color(209, 185, 102,15)
local function BuildMarketplace(map,id)
	if IsValid(MarketplaceWindow) then MarketplaceWindow:Remove() end

	MarketplaceWindow = vgui.Create("DButton", map)
	MarketplaceWindow:Dock(FILL)
	MarketplaceWindow:SetText("")
	MarketplaceWindow.Paint = function(s, w, h)
		zclib.util.DrawBlur(s, 1, 5)
		zclib.util.DrawOutlinedBox(0, 0, w , h , 4, zclib.colors[ "ui01" ])
	end
	MarketplaceWindow.DoClick = function(s)
		zclib.vgui.PlaySound("UI/buttonclick.wav")
		MarketplaceWindow:Remove()
	end
	MarketplaceWindow:InvalidateLayout(true)
	MarketplaceWindow:InvalidateParent(true)

	local MarketData = zgo2.Marketplace.List[id]

	local pnl = vgui.Create("DPanel", MarketplaceWindow)
	pnl:SetSize(700 * zclib.wM, 600 * zclib.hM)
	pnl:NoClipping(true)
	pnl:Center()
	pnl:DockPadding(0, 40 * zclib.hM, 0, 0)
	pnl.Paint = function(s, w, h)

		local x,y = s:LocalToScreen(0,0)
		BSHADOWS.BeginShadow()
		surface.SetDrawColor(255, 255,255)
		surface.DrawRect(x, y, w, h)
		BSHADOWS.EndShadow(1,15,1,255,0,0,true)

		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["ui02"])
		draw.SimpleText(MarketData.name, zclib.GetFont("zclib_font_medium"), 10 * zclib.wM, 10 * zclib.hM, zclib.colors["text01"], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	pnl:InvalidateLayout(true)
	pnl:InvalidateParent(true)


	// Check if we got contracts
	local OpenContracts = zgo2.Contracts.GetAll(LocalPlayer(),id)
	if OpenContracts and table.Count(OpenContracts) > 0 then


		local contracts_pnl = vgui.Create("DPanel", MarketplaceWindow)
		contracts_pnl:SetSize(400 * zclib.wM, 600 * zclib.hM)

		local pnlX, pnlY = pnl:GetPos()
		pnl:SetPos(pnlX - 200 * zclib.wM,pnlY)

		local pnlX, pnlY = pnl:GetPos()
		contracts_pnl:SetPos(pnlX + pnl:GetWide() + 10 * zclib.wM, pnlY)

		contracts_pnl:DockPadding(0, 40 * zclib.hM, 0, 0)
		contracts_pnl.Paint = function(s, w, h)

			local x,y = s:LocalToScreen(0,0)
			BSHADOWS.BeginShadow()
			surface.SetDrawColor(255, 255,255)
			surface.DrawRect(x, y, w, h)
			BSHADOWS.EndShadow(1,15,1,255,0,0,true)

			draw.RoundedBox(5, 0, 0, w, h, zclib.colors["ui02"])
			draw.SimpleText(zgo2.language[ "Contracts" ], zclib.GetFont("zclib_font_medium"), 10 * zclib.wM, 10 * zclib.hM, zclib.colors["text01"], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
		contracts_pnl:InvalidateLayout(true)
		contracts_pnl:InvalidateParent(true)


		// Build a list of all the weed that you currently have in this marketplace stored
		local list, scroll = zclib.vgui.List(contracts_pnl)
		list:DockMargin(10 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll:DockMargin(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
		scroll.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
		end
		scroll.PaintOver = function(s,w,h)
			surface.SetDrawColor(zclib.colors["black_a100"])
			surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
			surface.DrawTexturedRectRotated(w/2, h - 30 * zclib.hM, 60 * zclib.hM, w,-90)

			surface.SetDrawColor(zclib.colors["black_a100"])
			surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
			surface.DrawTexturedRectRotated(w/2,30 * zclib.hM, 60 * zclib.hM, w,90)
		end

		local steamID64 = LocalPlayer():SteamID64()

		// Here we display all the weed the player has in this marketplace
		for contract_id,contract_data in pairs(OpenContracts) do

			if contract_data.Players == nil then contract_data.Players = {} end

			local itm = list:Add("DPanel")
			itm:SetSize(contracts_pnl:GetWide() - 55 * zclib.wM,100 * zclib.hM)
			itm.Paint = function(s, w, h)
				draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui00" ])

				if contract_data.Players[ steamID64 ] then
					draw.RoundedBox(5, 0, 0, w, h, contract_orange)
				end

				local bar = (w / contract_data.time) * (CurTime() - contract_data.start)
				bar = w - math.Clamp(bar,0,w)

				draw.RoundedBox(5, 0, h - 16 * zclib.hM, w, 16 * zclib.hM, zclib.colors[ "black_a100" ])
				draw.RoundedBox(5, 0, h - 16 * zclib.hM, bar, 16 * zclib.hM, zclib.colors[ "ui_highlight" ])

				local time = math.Clamp(contract_data.time - (CurTime() - contract_data.start),0,contract_data.time)

				draw.SimpleText(string.FormattedTime( math.Round(time), "%02i:%02i" ), zclib.GetFont("zclib_font_tiny"), 3 * zclib.wM, h, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

				if time <= 0 then s:Remove() end
			end
			itm:InvalidateLayout(true)
			itm:InvalidateParent(true)

			local CargoConfig = zgo2.Cargo.Get(contract_data.cargo[1])
			if not CargoConfig then continue end

			local Thumbnail = CargoConfig.GetThumbnailData(contract_data.cargo)
			if Thumbnail then

				local imgpnl = vgui.Create("DImage", itm)
				imgpnl:SetSize(90 * zclib.wM,90 * zclib.hM)
				local img = zclib.Snapshoter.Get(Thumbnail, imgpnl)
				imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
				imgpnl:Dock(LEFT)
				imgpnl:DockMargin(0,0,0,10 * zclib.hM)
			else

				// Check if some icon was provided so we use that instead
				if CargoConfig.GetIcon then
					local imgpnl = vgui.Create("DPanel", itm)
					imgpnl:SetSize(90 * zclib.wM,90 * zclib.hM)
					imgpnl:Dock(LEFT)
					imgpnl:DockMargin(0,0,0,10 * zclib.hM)
					imgpnl.Paint = function(s, w, h)
						surface.SetDrawColor(color_white)
						surface.SetMaterial(CargoConfig.GetIcon)
						surface.DrawTexturedRect(0,0,w,h)
					end
				end
			end

			local cargo_name = CargoConfig.GetFullName(contract_data.cargo)
			local cargo_amount = CargoConfig.GetAmount(contract_data.cargo)
			local cargo_niceamount = CargoConfig.DisplayAmount(cargo_amount)

			local contract_earnings = zgo2.Contracts.GetEarnings(contract_id,LocalPlayer())

			// Make the player pay first the signing fee
			local SigningFee = (contract_earnings / 100) * zgo2.config.Marketplace.Contracts.SigningFee

			print("6")
			local infopnl = vgui.Create("DPanel", itm)
			infopnl:SetSize(130 * zclib.wM,80 * zclib.hM)
			infopnl.Paint = function(s, w, h)
				draw.SimpleText(cargo_name, zclib.GetFont("zclib_font_medium"), 0 * zclib.wM, 7 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(cargo_niceamount, zclib.GetFont("zclib_font_mediumsmall"), 0 * zclib.wM, 60 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

				draw.SimpleText(zgo2.language[ "Fee" ] .. ": " .. zclib.Money.Display(SigningFee), zclib.GetFont("zclib_font_small"), w - 8 * zclib.wM, h - 20 * zclib.hM, zclib.colors[ "red01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
				draw.SimpleText(zclib.Money.Display(contract_earnings), zclib.GetFont("zclib_font_mediumsmall"), w - 8 * zclib.wM, 60 * zclib.hM, zclib.colors[ "green01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
			end
			infopnl:Dock(FILL)

			local selectbtn = vgui.Create("DButton", itm)
			selectbtn:SetText("")
			selectbtn.Paint = function(s, w, h)
				if s:IsHovered() and not contract_data.Players[ steamID64 ] then draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a50" ]) end
			end
			selectbtn:SetWide(itm:GetWide())
			selectbtn:SetTall(itm:GetTall())
			selectbtn.DoClick = function(s)

				// Once the player signed the contract he cant cancel it
				if contract_data.Players[ steamID64 ] then return end

				// Change this sound to a signing sound effect
				zclib.vgui.PlaySound("zgo2/sign_contract.wav")

				// Send net message to the SERVER telling him that you are doing this contract
				zgo2.Contracts.Request(contract_id)
			end
		end
	end

	/*
		Gets called when the currently open marketplace got an update on its contracts
	*/
	zclib.Hook.Remove("zgo2.Contracts.OnAdded","zgo2.Contracts.OnAdded.Marketplace")
	zclib.Hook.Add("zgo2.Contracts.OnAdded","zgo2.Contracts.OnAdded.Marketplace", function(market_id,contract_data,contract_id)
		if IsValid(WorldMapWindow) and IsValid(MarketplaceWindow) and MarketplaceID == market_id then
			// Update the marketplace window
			BuildMarketplace(map,MarketplaceID)
		end
	end)

	zclib.Hook.Remove("zgo2.Contracts.OnRemoved","zgo2.Contracts.OnRemoved.Marketplace")
	zclib.Hook.Add("zgo2.Contracts.OnRemoved","zgo2.Contracts.OnRemoved.Marketplace", function(market_id,contract_data,contract_id)
		if IsValid(WorldMapWindow) and IsValid(MarketplaceWindow) and MarketplaceID == market_id then
			// Update the marketplace window
			BuildMarketplace(map,MarketplaceID)
		end
	end)

	local marketimage = vgui.Create( "DPanel" ,pnl)
	marketimage:SetWide(300 * zclib.wM)
	marketimage:Dock(LEFT)
	marketimage:DockMargin(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
	marketimage.Paint = function(s, w, h)
		if MarketData.img then
			surface.SetDrawColor(color_white)
			surface.SetMaterial(SunsetImage(MarketData))
			surface.DrawTexturedRect(0, 0, w, h)
		else
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a50" ])
		end

		draw.RoundedBox(0, 0, h - 48 * zclib.hM, w, 50 * zclib.hM, zclib.colors[ "black_a200" ])

		// Display how much the buy % is currently on this marketplace
		local NiceRate, NiceColor = zgo2.Marketplace.GetNiceRate(id)
		draw.SimpleTextOutlined(NiceRate, zclib.GetFont("zclib_font_big"), w / 2, h-1 * zclib.hM, NiceColor , TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
	end

	local marketlist = vgui.Create( "DPanel" ,pnl)
	marketlist:Dock(FILL)
	marketlist:DockMargin(0 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
	marketlist.Paint = function(s, w, h) end
	marketlist:InvalidateLayout(true)
	marketlist:InvalidateParent(true)

	if MarketData.Cargo and table.Count(MarketData.Cargo) > 0 then

		local send = zgo2.vgui.Button(marketlist,zgo2.language[ "Export" ],zclib.GetFont("zclib_font_mediumsmall"),zclib.colors[ "orange01" ],function()

			if zgo2.Marketplace.GetFlightCount(LocalPlayer()) >= zgo2.Marketplace.GetTransferLimit(LocalPlayer()) then
				zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "transfer_limit" ], 1)
				return
			end

			if table.Count(CargoList) <= 0 then
				zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "no_selection" ], 1)
				return
			end

			if zgo2.config.Marketplace.DisableMules then

				local MuleID = 6666

				// Close the marketplace window
				MarketplaceWindow:Remove()

				// Let the player selected a destination marketplace
				SelectDestination(id,MuleID,function(DestinationID)

					// We cant send the cargo to the start marketplace
					if id == DestinationID then
						zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "invalid_cargo_destination" ], 1)
						return
					end

					// Tell server that we want to ship the selected items
					net.Start("zgo2.Marketplace.SendCargo")
					net.WriteUInt(id,10)
					net.WriteUInt(DestinationID,10)
					net.WriteUInt(table.Count(CargoList),10)
					for k,v in pairs(CargoList) do
						net.WriteUInt(k,10)
						net.WriteUInt(v,32)
					end
					net.WriteUInt(MuleID,32)
					net.SendToServer()

					// Back to the main menu
					zgo2.Marketplace.OpenMap()
				end,function()

					zgo2.Marketplace.OpenMap(id)
				end)

				return
			end

			// Ask the player which mule he wants to use
			SelectMule(pnl,function(MuleID)

				// Close the marketplace window
				MarketplaceWindow:Remove()

				// Let the player selected a destination marketplace
				SelectDestination(id,MuleID,function(DestinationID)

					// We cant send the cargo to the start marketplace
					if id == DestinationID then
						zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "invalid_cargo_destination" ], 1)
						return
					end

					// Tell server that we want to ship the selected items
					net.Start("zgo2.Marketplace.SendCargo")
					net.WriteUInt(id,10)
					net.WriteUInt(DestinationID,10)
					net.WriteUInt(table.Count(CargoList),10)
					for k,v in pairs(CargoList) do
						net.WriteUInt(k,10)
						net.WriteUInt(v,32)
					end
					net.WriteUInt(MuleID,32)
					net.SendToServer()

					// Back to the main menu
					zgo2.Marketplace.OpenMap()
				end,function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

					zgo2.Marketplace.OpenMap(id)
				end)
			end)
		end)
		send:Dock(BOTTOM)
		send:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		send:SetTall(40 * zclib.hM)
		send:SetTooltip(zgo2.language[ "cargo_export_tooltip" ])

		if zgo2.config.Marketplace.Sell.Enabled then
			local sell = zgo2.vgui.Button(marketlist,zgo2.language[ "Sell" ],zclib.GetFont("zclib_font_mediumsmall"),zclib.colors[ "green01" ],function()

				if table.Count(CargoList) <= 0 then
					zclib.PanelNotify.Create(LocalPlayer(), zgo2.language[ "no_selection" ], 1)
					return
				end

				// Tell server that we want to sell the selected items
				net.Start("zgo2.Marketplace.SellCargo")
				net.WriteUInt(id,10)
				net.WriteUInt(table.Count(CargoList),10)
				for k,v in pairs(CargoList) do
					net.WriteUInt(k,10)
					net.WriteUInt(v,32)
				end
				net.SendToServer()

				CargoList = {}
			end)
			sell:Dock(BOTTOM)
			sell:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
			sell:SetTall(40 * zclib.hM)
			sell:SetTooltip(zgo2.language[ "cargo_sell_tooltip" ])
		end
	end

	// Build a list of all the weed that you currently have in this marketplace stored
	local list, scroll = zclib.vgui.List(marketlist)
	list:DockMargin(10 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	scroll:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	scroll.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
	end
	scroll.PaintOver = function(s,w,h)
		surface.SetDrawColor(zclib.colors["black_a100"])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w/2, h - 30 * zclib.hM, 60 * zclib.hM, w,-90)

		surface.SetDrawColor(zclib.colors["black_a100"])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w/2,30 * zclib.hM, 60 * zclib.hM, w,90)

		if MarketData.Cargo == nil or table.Count(MarketData.Cargo) <= 0 then
			draw.SimpleText(zgo2.language[ "NoCargo" ], zclib.GetFont("zclib_font_big"), w / 2, h / 2, zclib.colors["white_a50"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	// Here we display all the weed the player has in this marketplace
	for cargo_id,cargo_data in pairs(MarketData.Cargo) do

		local itm = list:Add("DPanel")
		itm:SetSize(marketlist:GetWide() - 35 * zclib.wM,80 * zclib.hM)
		itm.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, CargoList[cargo_id] and zclib.colors[ "ui_highlight" ] or zclib.colors[ "ui00" ])
		end
		itm:InvalidateLayout(true)
		itm:InvalidateParent(true)

		local CargoConfig = zgo2.Cargo.Get(cargo_data[1])
		if not CargoConfig then continue end

		local Thumbnail = CargoConfig.GetThumbnailData(cargo_data)
		if Thumbnail then
			local imgpnl = vgui.Create("DImage", itm)
			imgpnl:SetSize(80 * zclib.wM,80 * zclib.hM)
			local img = zclib.Snapshoter.Get(Thumbnail, imgpnl)
			imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
			imgpnl:Dock(LEFT)
		else
			// Check if some icon was provided so we use that instead
			if CargoConfig.GetIcon then
				local imgpnl = vgui.Create("DPanel", itm)
				imgpnl:SetSize(80 * zclib.wM,80 * zclib.hM)
				imgpnl:Dock(LEFT)
				imgpnl.Paint = function(s, w, h)
					surface.SetDrawColor(color_white)
					surface.SetMaterial(CargoConfig.GetIcon)
					surface.DrawTexturedRect(0,0,w,h)
				end
			end
		end

		local cargo_name = CargoConfig.GetFullName(cargo_data)
		local cargo_amount = CargoConfig.GetAmount(cargo_data)
		local cargo_niceamount = CargoConfig.DisplayAmount(cargo_amount)
		local cargo_sellvalue = CargoConfig.GetSellValue(cargo_data)


		local infopnl = vgui.Create("DPanel", itm)
		infopnl:SetSize(130 * zclib.wM,80 * zclib.hM)
		infopnl.Paint = function(s, w, h)

			draw.SimpleText(cargo_name, zclib.util.FontSwitch(cargo_name,w / 2,zclib.GetFont("zclib_font_medium"),zclib.GetFont("zclib_font_small")), 0 * zclib.wM, 15 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

			if CargoList[cargo_id] then
				draw.SimpleText(cargo_niceamount, zclib.GetFont("zclib_font_small"), 0 * zclib.wM, h - 15 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
				draw.SimpleText(">  " .. CargoConfig.DisplayAmount(CargoList[cargo_id]), zclib.GetFont("zclib_font_small"), w - 15 * zclib.wM, 15 * zclib.hM, zclib.colors[ "blue02" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			else
				draw.SimpleText(cargo_niceamount, zclib.GetFont("zclib_font_small"), 0 * zclib.wM, h - 15 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			end

			local BuyRate = (1 / 100) * (MarketData.buy_rate or 100)
			local TotalValue = zclib.Money.Display((cargo_sellvalue * cargo_amount) * BuyRate)

			draw.SimpleText(TotalValue, zclib.GetFont("zclib_font_mediumsmall"),w - 8 * zclib.wM,h - 5 * zclib.hM, zclib.colors[ "green01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		end
		infopnl:Dock(FILL)

		local selectbtn = vgui.Create("DButton", itm)
		selectbtn:SetText("")
		selectbtn.Paint = function(s, w, h)
			if s:IsHovered() then draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a50" ]) end
		end
		selectbtn:SetWide(itm:GetWide())
		selectbtn:SetTall(itm:GetTall())
		selectbtn.DoClick = function(s)
			zclib.vgui.PlaySound("UI/buttonclick.wav")

			if CargoList[cargo_id] then
				CargoList[cargo_id] = nil
			else
				// Open amount slider
				zgo2.vgui.AmountSelector(zgo2.language[ "Select Amount" ],cargo_amount, function(amount)
					CargoList[cargo_id] = math.Round(amount)
				end, nil,cargo_amount)
			end
		end
	end
end

/*
	Opens the Marketplace map
*/
function zgo2.Marketplace.OpenMap(AutoSelectMarketplace,NPC)
	WorldMapWindow = zclib.vgui.Page(zgo2.language[ "Export Manager" ], function(main, top)
		main:SetSize(1600 * zclib.wM, 800 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
			main:Close()
		end,function() return false end,zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("back"), zclib.colors["orange01"], function()
			zgo2.NPC.Open(NPC)
		end,function() return false end,zgo2.language[ "Back" ])

		// TODO Add some extra drawing function to display active contracts at the top right corner under the transfer limit

		// Build the world map
		local map = BuildMap(main,function(id,map)

			CargoList = {}

			MarketplaceID = id

			// Open window to show how much weed the player has currently in this marketplace
			BuildMarketplace(map,id)
		end,function(id,s,w,h)
			// OnLocationDraw

			// Draw a crate icon near this location if you got cargo in there
			if zgo2.Marketplace.List[id].Cargo and table.Count(zgo2.Marketplace.List[id].Cargo) > 0 then
				surface.SetDrawColor(color_white)
				surface.SetMaterial(zclib.Materials.Get("zgo2_icon_cargo"))
				surface.DrawTexturedRectRotated(w + 25 * zclib.wM, h - 10 * zclib.hM, 40 * zclib.wM, 40 * zclib.hM, 0)
			end

			// If this marketplace has a contract then show a contract symbol
			local contracts = zgo2.Contracts.GetAll(LocalPlayer(),id)
			if contracts and table.Count(contracts) > 0 then

				local HasSignedOne = false
				local steamID64 = LocalPlayer():SteamID64()
				for k,v in pairs(contracts) do
					if v and v.Players and v.Players[steamID64] then
						HasSignedOne = true
						break
					end
				end

				// If the LocalPlayer accepted one of the contracts then the symbols color will change
				surface.SetDrawColor(HasSignedOne and zclib.colors["yellow01"] or zclib.colors["blue02"])
				surface.SetMaterial(zclib.Materials.Get("contract"))
				surface.DrawTexturedRectRotated(6 * zclib.wM, h + 20 * zclib.hM, 40 * zclib.wM, 40 * zclib.hM, 0)
			end
		end)

		/*
			Gets called when the players marketcargo gets updated
		*/
		zclib.Hook.Remove("zgo2.Marketplace.OnCargoUpdate","zgo2.Marketplace.OnCargoUpdate.Marketplace")
		zclib.Hook.Add("zgo2.Marketplace.OnCargoUpdate","zgo2.Marketplace.OnCargoUpdate.Marketplace", function( id )
			if IsValid(WorldMapWindow) and IsValid(MarketplaceWindow) and id == MarketplaceID then
				// Update the marketplace window
				BuildMarketplace(map,MarketplaceID)
			end
		end)

		/*
			Once the server confirms the transfer we rebuild the window
		*/
		zclib.Hook.Remove("zgo2.Marketplace.OnTransferCreated","zgo2.Marketplace.OnTransferCreated.Marketplace")
		zclib.Hook.Add("zgo2.Marketplace.OnTransferCreated","zgo2.Marketplace.OnTransferCreated.Marketplace", function( TransferID )
			if IsValid(WorldMapWindow) then
				zgo2.Marketplace.OpenMap()
			end
		end)

		if AutoSelectMarketplace then
			timer.Simple(0,function()
				if IsValid(map) then
					BuildMarketplace(map,AutoSelectMarketplace)
				end
			end)
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/sh_cargo.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Cargo = zgo2.Cargo or {}
zgo2.Cargo.List = zgo2.Cargo.List or {}

/*

	To make the marketplace more usable im gonna add a config for what kind of stuff can be added as cargo.
	By default its just the weed but we maybe wonna smuggle / sell something else.
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

*/

function zgo2.Cargo.Add(class,data)
	zgo2.Cargo.List[class] = data
end

function zgo2.Cargo.Get(class)
	return zgo2.Cargo.List[class]
end

// Returns if the player can sell this cargo
function zgo2.Cargo.CanSell(data,ply)
	local Config = zgo2.Cargo.Get(data[1])
	return Config.CanSell(data,ply)
end

// Returns a list of all the cargo ids the player is allowed to sell
function zgo2.Cargo.GetAllowed(ply)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local AllowedList = {}

	// Go through all the diffrent cargo types
	for cargo_type,cargo_config in pairs(zgo2.Cargo.List) do

		// Go through all the different cargo type variations
		for _,cargo_data in pairs(cargo_config.GetAll()) do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

			// Is the player allowed to sell this cargo type?
			if cargo_config.CanSell(cargo_data,ply) then
				table.insert(AllowedList,cargo_data)
			end
		end
	end

	return AllowedList
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*
zgo2.Cargo.Add("prop_vehicle_jeep",{
	HasSpillage = false,
	GetData = function(ent) return {"prop_vehicle_jeep",1} end,
	CanMerge = function(data01,data02) return data01[1] == data02[1] end,
	Merge = function(data01,data02) return {"prop_vehicle_jeep",data01[2] + data02[2]} end,
	GetThumbnailData = function(cargo_data) return { class = "prop_vehicle_jeep", model = "models/buggy.mdl"} end,
	GetName = function(cargo_data) return "Jeep" end,
	SetAmount = function(cargo_data,val) cargo_data[2] = val end,
	GetAmount = function(cargo_data) return cargo_data[2] end,
	DisplayAmount = function(val) return val .. "x" end,
	GetSellValue = function(cargo_data) return 2000 end,
	GetShippingCost = function(cargo_data) return 400 end,
	GetRandom = function() return {"prop_vehicle_jeep",math.random(10)} end,
})
*/
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/sh_contracts.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Contracts = zgo2.Contracts or {}
zgo2.Contracts.List = zgo2.Contracts.List or {}

/*

	This system will create global contracts for products in the marketplaces
	The player which delivers the goods the fastest will get the money
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

*/

if SERVER then

	concommand.Add("zgo2_spawn_contract", function(ply, cmd, args)
		if zclib.Player.IsAdmin(ply) then
			zgo2.Contracts.AddRandom()
			zclib.Notify(ply, "Random contract spawned!", 0)
		end
	end)

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	/*
		Creates a new random global contract
	*/
	function zgo2.Contracts.AddRandom()
		// Get a random cargo class
		local _,class = table.Random(zgo2.Cargo.List)
		local CargoConfig = zgo2.Cargo.Get(class)

		// How much more money will the player get in %
		local profit = math.random(zgo2.config.Marketplace.Contracts.Profit.min,zgo2.config.Marketplace.Contracts.Profit.max)

		// Get a random cargo data set
		local CargoData = CargoConfig.GetRandom()

		// Where do we want the cargo to be delivered?
		local market = math.random(#zgo2.Marketplace.List)

		// How long do we have time?
		local time = math.random(zgo2.config.Marketplace.Contracts.Time.min,zgo2.config.Marketplace.Contracts.Time.max)

		zgo2.Contracts.Add(CargoData,profit,market,time)
	end

	/*
		Creates a new global contract
	*/
	util.AddNetworkString("zgo2.Contracts.Added")
	local NextID = 0
	function zgo2.Contracts.Add(CargoData, profit, market, time)
		NextID = NextID + 1
		local data = {
			cargo = CargoData,
			profit = profit,
			market = market,
			time = time,
			start = CurTime(),
			// All the players who will accept this contract
			Players = {}
		}
		zgo2.Contracts.List[NextID] = data

		local e_String = util.TableToJSON(data)
		local e_Compressed = util.Compress(e_String)

		net.Start("zgo2.Contracts.Added")
		net.WriteUInt(NextID,10)
		net.WriteUInt(#e_Compressed,16)
	    net.WriteData(e_Compressed,#e_Compressed)
		net.Broadcast()
	end

	/*
		Removes a contract
	*/
	util.AddNetworkString("zgo2.Contracts.Removed")
	function zgo2.Contracts.Remove(id)

		local data = zgo2.Contracts.List[id]

		local MarketID = data.market
		local MarketData = zgo2.Marketplace.List[MarketID]

		local RequestedCargo = data.cargo
		local CargoConfig = zgo2.Cargo.Get(RequestedCargo[1])
		local RequieredAmount = CargoConfig.GetAmount(RequestedCargo)

		//local Profit = data.profit

		// Before you remove it make sure you payout any player who has opt in for it and check if he delivered the cargo
		if data.Players == nil then data.Players = {} end
		for steamid64,OptIn in pairs(data.Players) do
			if not OptIn then continue end

			// This player does not have any cargo in this marketplace
			if not MarketData.Cargo[steamid64] then continue end

			local ply = player.GetBySteamID64( steamid64 )
			if not IsValid(ply) then continue end

			// Get the id of the cargo we want to sell
			local FoundID
			for cargo_id,cargo_data in pairs(MarketData.Cargo[steamid64]) do

				// Is this the requested cargo and does this player have enough?
				if CargoConfig.CanMerge(RequestedCargo,cargo_data) and CargoConfig.GetAmount(cargo_data) >= RequieredAmount then
					FoundID = cargo_id
					break
				end
			end

			if FoundID then
				// 67552322
				local cargo_data = MarketData.Cargo[steamid64][FoundID]
				local cargo_name = CargoConfig.GetFullName(cargo_data)

				local cargo_value = zgo2.Contracts.GetEarnings(id,ply)

				// Give him the cash
				zclib.Money.Give(ply,cargo_value)
				zclib.Notify(ply, "+" .. zclib.Money.Display(cargo_value), 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

				hook.Run("zgo2.Marketplace.OnCargoSold",ply,MarketID,cargo_name,RequieredAmount,cargo_value,cargo_data)

				// Remove the amount
				CargoConfig.SetAmount(cargo_data,CargoConfig.GetAmount(cargo_data) - RequieredAmount)

				// Remove the cargo if its amount is equal or smaller then 0
				if CargoConfig.GetAmount(cargo_data) <= 0 then
					MarketData.Cargo[steamid64][FoundID] = nil
				end

				zgo2.Marketplace.UpdateCargo(ply,MarketID)
			end
		end

		zgo2.Contracts.List[id] = nil

		net.Start("zgo2.Contracts.Removed")
		net.WriteUInt(id,10)
		net.Broadcast()
	end

	/*
		Informs all players or a specific one about all the open contracts
	*/
	util.AddNetworkString("zgo2.Contracts.Update")
	function zgo2.Contracts.Update(ply)
		local e_String = util.TableToJSON(zgo2.Contracts.List)
		local e_Compressed = util.Compress(e_String)
		net.Start("zgo2.Contracts.Update")
		net.WriteUInt(#e_Compressed,16)
	    net.WriteData(e_Compressed,#e_Compressed)
		if ply then net.Send(ply) else net.Broadcast() end
	end

	/*
		Updates the buy rate for all the marketplaces at once
	*/
	local LastAdded = CurTime()
	zclib.Timer.Remove("zgo2.Contracts.Update")
	zclib.Timer.Create("zgo2.Contracts.Update",1, 0, function()

		if not zgo2.config.Marketplace.Contracts.Enabled then
			zclib.Timer.Remove("zgo2.Contracts.Update")
			return
		end

		for k, v in pairs(zgo2.Contracts.List) do
			if v and CurTime() >= (v.start + v.time) then
				zgo2.Contracts.Remove(k)
			end
		end

		if CurTime() > (LastAdded + zgo2.config.Marketplace.Contracts.Interval) and table.Count(zgo2.Contracts.List) < zgo2.config.Marketplace.Contracts.Limit then
			LastAdded = CurTime()
			zgo2.Contracts.AddRandom()
		end
	end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	/*
		Called from the client to OptIn / OptOut of the contract
	*/
	util.AddNetworkString("zgo2.Contracts.Request")
	net.Receive("zgo2.Contracts.Request", function(len,ply)
	    zclib.Debug_Net("zgo2.Contracts.Request", len)
	    if zclib.Player.Timeout(nil,ply) == true then return end

		local ContractID = net.ReadUInt(32)

		if not ContractID then return end

		local ContractData = zgo2.Contracts.List[ContractID]
		if not ContractData then return end

		if zgo2.Contracts.List[ContractID].Players == nil then zgo2.Contracts.List[ContractID].Players = {} end

		if not zgo2.Contracts.CanAccept(ContractID,ply) then return end

		local steamID64 = ply:SteamID64()

		// Does the player already have signed this contract?
		if zgo2.Contracts.List[ContractID].Players[steamID64] then return end

		// Make the player pay first the signing fee
		local SigningFee = (zgo2.Contracts.GetEarnings(ContractID,ply) / 100) * zgo2.config.Marketplace.Contracts.SigningFee

		if not zclib.Money.Has(ply,SigningFee) then
			zclib.PanelNotify.Create(ply,zgo2.language[ "NotEnoughMoney" ], 1)
			return
		end

		zclib.Money.Take(ply, SigningFee)
		zclib.PanelNotify.Create(ply,"-" .. zclib.Money.Display(SigningFee), 0)

		zgo2.Contracts.List[ContractID].Players[steamID64] = true

		local Result = zgo2.Contracts.List[ContractID].Players[steamID64] == true

		// Confirmation
		net.Start("zgo2.Contracts.Request")
		net.WriteUInt(ContractID,32)
		net.WriteBool(Result)
		net.Send(ply)
	end)
else

	net.Receive("zgo2.Contracts.Update", function(len,ply)
	    zclib.Debug_Net("zgo2.Contracts.Update", len)
		local dataLength = net.ReadUInt(16)
	    local dataDecompressed = util.Decompress(net.ReadData(dataLength))
	    local list = util.JSONToTable(dataDecompressed)
		zgo2.Contracts.List = list or {}
	end)

	net.Receive("zgo2.Contracts.Added", function(len,ply)
	    zclib.Debug_Net("zgo2.Contracts.Added", len)

		local id = net.ReadUInt(10)
		local dataLength = net.ReadUInt(16)
	    local dataDecompressed = util.Decompress(net.ReadData(dataLength))
	    local data = util.JSONToTable(dataDecompressed)

		zgo2.Contracts.List[id] = data

		hook.Run("zgo2.Contracts.OnAdded",data.market,data,id)
	end)

	net.Receive("zgo2.Contracts.Removed", function(len,ply)
	    zclib.Debug_Net("zgo2.Contracts.Removed", len)

		local id = net.ReadUInt(10)
		local data = zgo2.Contracts.List[id]

		if data then hook.Run("zgo2.Contracts.OnRemoved",data.market,data,id) end

		zgo2.Contracts.List[id] = nil
	end)

	function zgo2.Contracts.Request(contract_id)
		net.Start("zgo2.Contracts.Request")
		net.WriteUInt(contract_id,32)
		net.SendToServer()
	end

	net.Receive("zgo2.Contracts.Request", function(len, ply)
		local ContractID = net.ReadUInt(32)
		local result = net.ReadBool()

		if zgo2.Contracts.List[ ContractID ].Players == nil then
			zgo2.Contracts.List[ ContractID ].Players = {}
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		zgo2.Contracts.List[ ContractID ].Players[ LocalPlayer():SteamID64() ] = result
	end)
end

/*
	Returns how much money the player would be getting
*/
function zgo2.Contracts.GetEarnings(contract_id,ply)

	local ContractData = zgo2.Contracts.List[contract_id]
	if not ContractData then return 0 end

	local CargoConfig = zgo2.Cargo.Get(ContractData.cargo[ 1 ])
	if not CargoConfig then return 0 end

	local RequestedCargo = ContractData.cargo

	local RequieredAmount = CargoConfig.GetAmount(RequestedCargo)

	local cargo_data = RequestedCargo
	local cargo_sellvalue = CargoConfig.GetSellValue(cargo_data)

	local BuyRate = (1 / 100) * (100 + ContractData.profit)

	local cargo_value = cargo_sellvalue * RequieredAmount * BuyRate

	return cargo_value
end

/*
	Returns if the player is allowed to take on this contract
*/
function zgo2.Contracts.CanAccept(contract_id,ply)

	local ContractData = zgo2.Contracts.List[contract_id]
	if not ContractData then return false end

	local CargoConfig = zgo2.Cargo.Get(ContractData.cargo[ 1 ])
	if not CargoConfig then return false end

	// Is the player even allowed to sell this cargo?
	if not zgo2.Cargo.CanSell(ContractData.cargo,ply) then return false end

	// Is the player even allowed todo this contract?
	if CargoConfig.ContractCheck and not CargoConfig.ContractCheck(contract_id,ContractData,ContractData.cargo,ply) then return false end

	return true
end

/*
	Get all the active contracts for the specified marketplace id
*/
function zgo2.Contracts.GetAll(ply,MarketID)
	local list = {}
	for k, v in pairs(zgo2.Contracts.List) do

		if v.market ~= MarketID then continue end

		if not zgo2.Contracts.CanAccept(k,ply) then continue end

		list[ k ] = v
	end
	return list
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/sh_marketplace.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Marketplace = zgo2.Marketplace or {}

/*

	The Marketplace manages which players has what weed in which Marketplace in the world
	Players can sell large amounts of weed from here

*/

-- SUNSET PERF 17/12/2026 : image chargee a l'ouverture du menu (cl_marketplace_vgui.lua) et plus
-- pendant l'ecran de connexion.
local Material = Material
if CLIENT then Material = function(sChemin, sOptions) return { bDiffere = true, sChemin, sOptions } end end

zgo2.Marketplace.List = {}
local function AddMarketplace(data)
	// This keeps track which player owns which cargo
	data.Cargo = {
		// [SteamID64] = {[cargo_id] = cargo_data}
	}
	return table.insert(zgo2.Marketplace.List,data)
end


AddMarketplace({
	// Name of the Marketplace
	name = zgo2.language[ "California" ],

	// Location of the Marketplace in the map
	pos = Vector(250,200,0),

	// The image of the marketplace / location
	img = Material("materials/zerochain/zgo2/marketplaces/California.png", "noclamp smooth"),

	// TODO Add custom sounds per marketplace
	sound = "zgo2_map_marketplace_ambient",
})

AddMarketplace({
	name = zgo2.language[ "Jamaica" ],
	pos = Vector(428,268,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Jamaica.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Amsterdam" ],
	pos = Vector(772,137,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Amsterdam.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Tokyo" ],
	pos = Vector(1333,197,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Tokyo.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Sydney" ],
	pos = Vector(1380,455,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Sydney.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Taiwan" ],
	pos = Vector(1254,243,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Taiwan.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Tansania" ],
	pos = Vector(908,352,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Tansania.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Chile" ],
	pos = Vector(459,421,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Chile.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Paris" ],
	pos = Vector(760,160,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Paris.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Kiev" ],
	pos = Vector(864,144,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Kiev.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Moscow" ],
	pos = Vector(898,127,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Moscow.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "New York" ],
	pos = Vector(434,188,0),
	img = Material("materials/zerochain/zgo2/marketplaces/NewYork.png", "noclamp smooth")
})

AddMarketplace({
	name = zgo2.language[ "Beijing" ],
	pos = Vector(1248,217,0),
	img = Material("materials/zerochain/zgo2/marketplaces/Beijing.png", "noclamp smooth")
})


function zgo2.Marketplace.Get(id)
	return zgo2.Marketplace.List[id]
end

function zgo2.Marketplace.GetRate(id)
	return zgo2.Marketplace.List[id].buy_rate or 100
end

function zgo2.Marketplace.GetName(id)
	return zgo2.Marketplace.List[id].name or "Unkown"
end

function zgo2.Marketplace.GetNiceRate(id)
	local rate = zgo2.Marketplace.GetRate(id)
	rate = rate - 100
	local NiceRate = rate
	local NiceColor = zclib.colors[ "red01" ]

	if NiceRate > 0 then
		NiceRate = "+" .. NiceRate
		NiceColor = zclib.colors[ "green01" ]
	elseif NiceRate == 0 then
		NiceRate = 0
		NiceColor = zclib.colors[ "text01" ]
	end

	NiceRate = NiceRate .. "%"

	return NiceRate, NiceColor
end

/*
	I aint gonna calculate the shortest path between two points on a spherical map, the map is only 2d and it doesent need to be super realistic
	NOTE If i would be better at math then all of that would be only 5 lines of code :I
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

local MapW = 1500

/*
	Returns the distance from the direct path between point A and B
*/
function zgo2.Marketplace.GetDirectDistance(MarketplaceA,MarketplaceB)
	local StartCity = zgo2.Marketplace.List[MarketplaceA].pos
	local DestinationCity = zgo2.Marketplace.List[MarketplaceB].pos

	return StartCity:Distance(DestinationCity)
end

/*
	Returns the distance and Intersecting Points using the path which goes all around the globe
*/
function zgo2.Marketplace.GetAroundData(MarketplaceA,MarketplaceB)
	local StartCity = zgo2.Marketplace.List[MarketplaceA].pos
	local DestinationCity = zgo2.Marketplace.List[MarketplaceB].pos

	local AroundDist = 0
	local AroundA
	local AroundB

	local CenterHeight = Lerp(0.5,StartCity.y,DestinationCity.y)

	// On which side on the map are we, LEFT or RIGHT?
	if StartCity.x < (MapW / 2) then
		// Start Position is on the left side

		// From start to total left
		local TotalLeft = Vector(0,CenterHeight,0)
		AroundA = TotalLeft
		AroundDist = AroundDist + StartCity:Distance(TotalLeft)

		// From RIGHT to destination
		local TotalRight = Vector(MapW,CenterHeight,0)
		AroundB = TotalRight
		AroundDist = AroundDist + TotalRight:Distance(DestinationCity)
	else
		// Start Position is on the Right side

		// From start to total RIGHT
		local TotalRight = Vector(MapW,CenterHeight,0)
		AroundA = TotalRight
		AroundDist = AroundDist + StartCity:Distance(TotalRight)

		// From LEFT to destination
		local TotalLeft = Vector(0,CenterHeight,0)
		AroundB = TotalLeft
		AroundDist = AroundDist + TotalLeft:Distance(DestinationCity)
	end
	return AroundDist , AroundA , AroundB
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*
	Builds a list of points which we can use to draw the path
*/
local function GetSegments(dist) return 40/*(20 / 100) * dist*/ end
function zgo2.Marketplace.BuildLine(seg,PosA,PosB)
	local PathPoints = {}
	local height = math.abs(Lerp(0.5,PosA.y,PosB.y)) / 10
	for i = 0, seg do
		local bend
		local fract = (1 / seg) * i

		if fract < 0.5 then
			bend = Lerp(math.ease.InOutQuad((1 / 0.5) * fract), 0, height)
		else
			bend = Lerp(math.ease.InOutQuad((1 / 0.5) * (fract - 0.5)), height, 0)
		end

		table.insert(PathPoints, Lerp(fract, PosA, PosB) + Vector(0, bend, 0))
	end
	return PathPoints
end
// SUNSET PERF 22/12/2026 : les villes ne bougent pas : trajet garde par couple de villes (recalcule avant 2 fois par avion
// et par image, ~80 Vector). Les points sont en lecture seule.
local PathCache = {}
function zgo2.Marketplace.BuildPaths(MarketplaceA,MarketplaceB)
	local FromA = PathCache[MarketplaceA]
	if FromA == nil then
		FromA = {}
		PathCache[MarketplaceA] = FromA
	end
	local c = FromA[MarketplaceB]
	if c then return c[1] , c[2] , c[3] , c[4] , c[5] , c[6] end

	local StartCity = zgo2.Marketplace.List[MarketplaceA].pos
	local DestinationCity = zgo2.Marketplace.List[MarketplaceB].pos

	local DirectDist = zgo2.Marketplace.GetDirectDistance(MarketplaceA,MarketplaceB)

	local AroundDist , AroundA , AroundB = zgo2.Marketplace.GetAroundData(MarketplaceA,MarketplaceB)

	// Now which path is shorter
	local PathA
	local SegmentA

	local PathB
	local SegmentB

	if DirectDist < AroundDist then
		PathA = zgo2.Marketplace.BuildLine(GetSegments(DirectDist),StartCity,DestinationCity)
	else
		local DistA = StartCity:Distance(AroundA)
		SegmentA = math.Round((GetSegments(AroundDist) / AroundDist) * DistA)
		PathA = zgo2.Marketplace.BuildLine(SegmentA,StartCity,AroundA)

		local DistB = AroundB:Distance(DestinationCity)
		SegmentB = math.Round((GetSegments(AroundDist) / AroundDist) * DistB)
		PathB = zgo2.Marketplace.BuildLine(SegmentB,AroundB,DestinationCity)
	end
	FromA[MarketplaceB] = {PathA , PathB , AroundA , AroundB , SegmentA , SegmentB}
	return PathA , PathB , AroundA , AroundB , SegmentA , SegmentB
end

/*
	Draws a line on the map between the two Marketplaces, using the shortest path
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

local function DrawIndicator(pos,color)
	local width = 25 * zclib.hM
	local height = 25 * zclib.hM
	surface.SetDrawColor(color)
	surface.SetMaterial(zclib.Materials.Get("close"))
	surface.DrawTexturedRectRotated(pos.x * zclib.wM, pos.y * zclib.wM, width, height, 0)
end

local function DrawLine(color,points)
	local LastPoint
	for k,v in pairs(points) do
		if LastPoint then
			surface.SetDrawColor(color)
			surface.DrawLine(LastPoint.x * zclib.wM, LastPoint.y * zclib.hM, v.x * zclib.wM, v.y * zclib.hM)
		end
		LastPoint = v
	end
end

function zgo2.Marketplace.DrawPath(color,MarketplaceA,MarketplaceB)

	local PathA , PathB , AroundA , AroundB = zgo2.Marketplace.BuildPaths(MarketplaceA,MarketplaceB)

	if PathA then DrawLine(color,PathA) end

	if PathB then
		DrawLine(color,PathB)

		// Draw the intersection markers if we use the path around the map
		DrawIndicator(AroundA,color)
		DrawIndicator(AroundB,color)
	end
end

/*
	Returns the position on a line according to a value between 0-1
*/
function zgo2.Marketplace.GetPositionOnPath(TransferID,MarketplaceA,MarketplaceB,Progress)
	local DirectDist = zgo2.Marketplace.GetDirectDistance(MarketplaceA,MarketplaceB)
	local AroundDist = zgo2.Marketplace.GetAroundData(MarketplaceA,MarketplaceB)

	local PathA , PathB , AroundA , AroundB , SegmentA , SegmentB = zgo2.Marketplace.BuildPaths(MarketplaceA,MarketplaceB)

	local Point
	local Pos

	if DirectDist < AroundDist then
		Point = math.Round(GetSegments(DirectDist) * Progress)
		Pos = PathA[ Point ]

	else
		local TransferData = zgo2.Marketplace.Transfers[TransferID]

		if Progress > 0.5 then
			Progress = (1 / 0.5) * (Progress - 0.5)
			Point = math.Round(SegmentB * Progress)
			Pos = PathB[Point]

			if not TransferData.HitBorder and Pos then
				TransferData.HitBorder = true
				TransferData.PlanePos = Pos
			end
		else
			Progress = (1 / 0.5) * Progress
			Point = math.Round(SegmentA * Progress)
			Pos = PathA[Point]

			if TransferData.HitBorder and Pos then
				TransferData.HitBorder = nil
				TransferData.PlanePos = Pos
			end
		end
	end

	return Pos
end

/*
	Draws a plane on the map along the path according to travel time
*/
function zgo2.Marketplace.DrawPlane(TransferID,data,pnl)

	local MarketplaceA = data.StartID
	local MarketplaceB = data.DestinationID
	local TravelTime = data.TravelDuration
	local DepatureTime = data.TravelStart
	local MuleID = data.MuleID
	if data.RequestPlayer then data.RequestPlayer() end
	local PlayerAvatar = data.PlayerAvatar
	local PlayerName = data.PlayerName

	// How much time till arival
	local Remain = math.Clamp(CurTime() - DepatureTime,0,TravelTime)

	// Convert value to 0 - 1
	local Progress = math.Clamp((1 / TravelTime) * Remain, 0, 1)

	// Get the path point that corresponds to this value
	local Pos = zgo2.Marketplace.GetPositionOnPath(TransferID,MarketplaceA,MarketplaceB,Progress)

	local TransferData = zgo2.Marketplace.Transfers[TransferID]

	// Start smoothing
	if TransferData.PlanePos == nil then TransferData.PlanePos = Pos end
	if TransferData.PlanePos and Pos then
		local MuleData = zgo2.config.Mules[MuleID]
		TransferData.PlanePos = Lerp(FrameTime() * MuleData.speed,TransferData.PlanePos,Pos)
	end

	local rot = 0
	if Pos and TransferData.PlanePos then
		rot = Pos.x > TransferData.PlanePos.x and -90 or 90
	end

	if TransferData.PlanePos then
		surface.SetDrawColor(color_white)
		surface.SetMaterial(zclib.Materials.Get("zgo2_icon_plane"))
		surface.DrawTexturedRectRotated(TransferData.PlanePos.x * zclib.wM, TransferData.PlanePos.y * zclib.hM, 40 * zclib.wM, 40 * zclib.hM, rot)

		if PlayerAvatar and PlayerName then

			local x,y = pnl:CursorPos()
			local range = 50

			local PlaneX,PlaneY = TransferData.PlanePos.x * zclib.wM, TransferData.PlanePos.y * zclib.hM

			if x > (PlaneX - range) and x < (PlaneX + range) and y > (PlaneY - range) and y < (PlaneY + range) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				surface.SetDrawColor(color_black)
				surface.SetMaterial(zclib.Materials.Get("radial_shadow"))
				surface.DrawTexturedRectRotated(PlaneX,PlaneY, 200 * zclib.wM,200 * zclib.hM, 0)

				draw.SimpleTextOutlined(PlayerName, zclib.GetFont("zclib_font_small"), PlaneX, PlaneY - 30 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)

				zclib.BMASKS.BeginMask("zclib_Circle")
				surface.SetDrawColor(color_white)
				surface.SetMaterial(PlayerAvatar)
				surface.DrawTexturedRectRotated(PlaneX, PlaneY, 60 * zclib.wM, 60 * zclib.hM, 0)
				zclib.BMASKS.EndMask("zclib_Circle", PlaneX, PlaneY, 60 * zclib.wM, 60 * zclib.hM, 255, 0)
			end
		end
	end
end

/*
	Returns the travel distance between the start and destination marketplace
*/
function zgo2.Marketplace.GetTravelDistance(MarketplaceA,MarketplaceB)
	local DirectDist = zgo2.Marketplace.GetDirectDistance(MarketplaceA,MarketplaceB)
	local AroundDist = zgo2.Marketplace.GetAroundData(MarketplaceA,MarketplaceB)
	if DirectDist < AroundDist then
		return DirectDist
	else
		return AroundDist
	end
end

/*
	Returs the real world distance , or atleast a close enough distance
*/
function zgo2.Marketplace.GetRealTravelDistance(MarketplaceA,MarketplaceB)
	// 67552322
	return zgo2.Marketplace.GetTravelDistance(MarketplaceA, MarketplaceB) * 23
end

/*
	Returns the travel duration
*/
function zgo2.Marketplace.GetTravelDuration(MuleID, MarketplaceA, MarketplaceB)
	// Get the speed of the used mule
	local MuleData = zgo2.config.Mules[ MuleID ]

	return (zgo2.Marketplace.GetTravelDistance(MarketplaceA, MarketplaceB) / MuleData.speed) * zgo2.config.Marketplace.TravelDuration
end

/*
	Returns how many transfer the player can do at once
*/
function zgo2.Marketplace.GetTransferLimit(ply)

	local limit = zgo2.config.Marketplace.TransferLimit[zclib.Player.GetRank(ply)]
	if not limit then limit = zgo2.config.Marketplace.TransferLimit["Default"] end
	if not limit then limit = 3 end

	return limit
end

/*
	Returns the amount of active transfers initiated by the specified player
*/
function zgo2.Marketplace.GetFlightCount(ply)
	local id64 = ply:SteamID64()
	local count = 0
	for k,v in pairs(zgo2.Marketplace.Transfers) do
		if v and v.Player64 == id64 then
			count = count + 1
		end
	end
	return count
end

/*
	Returns the weight of the whole cargo tahts being shipped
*/
function zgo2.Marketplace.GetFreightWeight(CargoList,OnlySpillage)

	if not CargoList then return 0 end

	// Keep track which cargo_id has spillage
	local SpillageList = {}

	local FreightWeight = 0
	for cargo_id,move_amount in pairs(CargoList) do

		local cargo_data = CargoList[cargo_id]
		if not cargo_data then continue end

		// Can the entity class even be sold?
		local CargoConfig = zgo2.Cargo.Get(cargo_data[1])
		if not CargoConfig then continue end

		// Should we only count cargo that has spillage?
		if OnlySpillage and not CargoConfig.HasSpillage then continue end

		// Write down which items have spillage
		SpillageList[cargo_id] = true

		FreightWeight = FreightWeight + CargoConfig.GetAmount(cargo_data)
	end
	return FreightWeight , SpillageList
end

/*
	Returns the shipping cost according to weight
*/
function zgo2.Marketplace.GetShippingCost(StoredCargo,CargoList)
	if not StoredCargo then return 0 end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	local ShippingCost = 0
	for k,v in pairs(CargoList) do

		local cargo_data = StoredCargo[k]
		if not cargo_data then continue end

		// Can the entity class even be sold?
		local CargoConfig = zgo2.Cargo.Get(cargo_data[1])
		if not CargoConfig then continue end

		ShippingCost = ShippingCost + (CargoConfig.GetAmount(cargo_data) * CargoConfig.GetShippingCost(cargo_data))
	end
	return math.Round(ShippingCost)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/sh_mule.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Mule = zgo2.Mule or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function zgo2.Mule.GetData(MuleID)
	return zgo2.config.Mules[MuleID]
end

function zgo2.Mule.GetCost(MuleID)
	return zgo2.config.Mules[MuleID].cost
end

function zgo2.Mule.CanUse(MuleID,ply)
	local MuleData = zgo2.Mule.GetData(MuleID)
	if not MuleData then return false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	// Does the player have the correct job to use this mule?
	if MuleData.jobs and table.Count(MuleData.jobs) > 0 and not MuleData.jobs[zclib.Player.GetJob(ply)] then
		zclib.PanelNotify.Create(ply,zgo2.language[ "WrongJob" ], 1)
		zclib.Notify(ply, zclib.table.JobToString(MuleData.jobs), 1)
		return false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	// Does the player have the correct rank to use this mule?
	if MuleData.ranks and table.Count(MuleData.ranks) > 0 and not zclib.Player.RankCheck(ply, MuleData.ranks) then
		zclib.PanelNotify.Create(ply,zgo2.language[ "WrongRank" ], 1)
		zclib.Notify(ply, zclib.table.ToString(MuleData.ranks), 1)
		return false
	end

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
]=])
A("addons/gms_zero_weed/lua/","zgo2/multitool/cl_multitool.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Multitool = zgo2.Multitool or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function zgo2.Multitool.SecondaryAttack(Multitool)
	if LocalPlayer().zgo2_LockSwep and LocalPlayer().zgo2_LockSwep > CurTime() then return end

	zgo2.Multitool.OpenMenu(nil, zgo2.Shop.List)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function zgo2.Multitool.Holster(Multitool)
	if not IsFirstTimePredicted() then return end
	zclib.PointerSystem.Stop()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
]=])
A("addons/gms_zero_weed/lua/","zgo2/multitool/cl_multitool_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Multitool = zgo2.Multitool or {}

zclib.BMASKS.CreateMask("zgo2_hexagon_mask", "materials/zerochain/zgo2/hexagon_mask.png", "smooth")

local SelectionWindow
local WindowSize = 600

function zgo2.Multitool.OpenMenu(CurrentKey,current_path)

	if IsValid(SelectionWindow) then SelectionWindow:Remove() end

	WindowSize = ScrH() * 0.75

	local Size = WindowSize * 0.2

	SelectionWindow = vgui.Create("Panel")
	SelectionWindow:SetSize(WindowSize,WindowSize)
	SelectionWindow:MakePopup()
	SelectionWindow:Center()
	SelectionWindow:NoClipping(true)
	SelectionWindow.CreationTime = CurTime()
	SelectionWindow.Paint = function(s, w, h)
		zclib.util.DrawBlur(s, 0.1,10)

		if s:IsVisible() and (input.IsMouseDown(MOUSE_RIGHT) or input.IsKeyDown(KEY_ESCAPE)) and s.CreationTime and CurTime() > (s.CreationTime + 0.5) then
			s:Remove()
		end
	end

	local InfoPanel

	// Lets remove any data that the player is not allowed to buy
	local cPath = current_path.items or current_path

	local clean = table.Copy(cPath)
	cPath = {}
	for k,v in pairs(clean) do
		if CurrentKey and not zgo2.Shop.CanBuy(LocalPlayer(),CurrentKey,k) then continue end
		cPath[k] = v
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if not CurrentKey then
		local test = table.Copy(cPath)
		cPath = {}
		for cat_name,data in pairs(test) do

			if data.func then
				cPath[cat_name] = data
				continue
			end

			if not data.items then continue end
			local dat = table.Copy(data.items)
			data.items = {}
			for k,v in pairs(dat) do
				if not zgo2.Shop.CanBuy(LocalPlayer(),cat_name,k) then continue end
				data.items[k] = v
			end
			if data.items and table.Count(data.items) <= 0 then continue end
			cPath[cat_name] = data
		end
	end

	local itmCount = math.Clamp(table.Count(cPath),3,50)
	if itmCount > 12 then Size = WindowSize * 0.15 end

	local function AddButton(btn_id,ListID,ListData,OnClick)

		local rad = math.rad((360 / itmCount) * btn_id)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		local half = Size / 2
		local winHalf = WindowSize / 2
		local x = winHalf + (math.cos(rad) * (winHalf - half)) - half
		local y = winHalf + (math.sin(rad) * (winHalf - half)) - half

		local btn

		local CanBuy = zgo2.Shop.CanBuy(LocalPlayer(),CurrentKey,ListID)

		local StartX,StartY = (SelectionWindow:GetWide() / 2) - Size/2 , (SelectionWindow:GetTall() / 2) - Size/2

		local main = vgui.Create("DPanel", SelectionWindow)
		main:SetSize(Size,Size)
		main:SetAutoDelete(true)
		main:NoClipping(true)
		main:SetPos(StartX,StartY)
		main:MoveTo(x,y,0.3,0,0.5,function() end)

		main:SetAlpha(0)
		main:AlphaTo(255,0.5,0,function() end)

		main:SetAutoDelete(true)
		main.Paint = function(s, w, h)

			local aSize = btn:IsHovered() and Size * 1.25 or Size
			s.SmoothSize = Lerp(FrameTime() * 15,s.SmoothSize or aSize,aSize)

			if btn:IsHovered() then
				if not s.PlayedSound then
					s.PlayedSound = true
					surface.PlaySound("UI/buttonrollover.wav")
				end
			else
				s.PlayedSound = nil
			end

			surface.SetDrawColor((CanBuy and btn:IsHovered()) and zclib.colors["ui03"] or zclib.colors["ui02"])
			surface.SetMaterial(zclib.Materials.Get("zgo2_hexagon"))
			surface.DrawTexturedRectRotated(w / 2, h / 2, w,h, 0)

			main:SetSize(s.SmoothSize, s.SmoothSize)

			local half = s.SmoothSize / 2
			local winHalf = WindowSize / 2
			local x = winHalf + (math.cos(rad) * (winHalf - half)) - half
			local y = winHalf + (math.sin(rad) * (winHalf - half)) - half

			main:SetPos(x,y)
		end

		local name = ListID
		if ListData then

			if ListData.class == "zgo2_seed" then
				name = nil
				local PlantData = zgo2.Plant.GetData(ListData.id)
				local imgpnl = vgui.Create("DImage", main)
				imgpnl:Dock(FILL)
				imgpnl:DockMargin(30 * zclib.wM, 30 * zclib.hM, 30 * zclib.wM, 30 * zclib.hM)
				local img = zclib.Snapshoter.Get({
					class = "zgo2_plant",
					model = "models/zerochain/props_growop2/zgo2_plant_root.mdl",
					PlantID = PlantData.uniqueid,
				}, imgpnl)

				imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
			elseif ListData.class == "zgo2_pot" then
				name = nil
				local PotData = zgo2.Pot.GetData(ListData.id)
				local imgpnl = vgui.Create("DImage", main)

				local img = zclib.Snapshoter.Get({
					class = "zgo2_pot",
					model = zgo2.Pot.GetModel(ListData.id),
					PotID = PotData.uniqueid,
				}, imgpnl)

				imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
				imgpnl:Dock(FILL)
				imgpnl:DockMargin(30 * zclib.wM, 30 * zclib.hM, 30 * zclib.wM, 30 * zclib.hM)
			elseif ListData.mdl then
				name = nil
				local imgpnl = vgui.Create("DImage", main)
				imgpnl:Dock(FILL)
				imgpnl:DockMargin(30 * zclib.wM, 30 * zclib.hM, 30 * zclib.wM, 30 * zclib.hM)
				local img = zclib.Snapshoter.Get({
					class = ListData.class,
					model = ListData.mdl,
				}, imgpnl)

				imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
			end
		end

		btn = vgui.Create("DButton", main)
		btn:Dock(FILL)
		btn:SetAutoDelete(true)
		btn:SetFont(zclib.GetFont("zclib_font_medium"))
		btn:SetText("")
		btn.Paint = function(s, w, h)
			zclib.BMASKS.BeginMask("zgo2_hexagon_mask")

				if ListData and ListData.icon then

					if ListData.icon == "back" or ListData.icon == "close" then
						surface.SetDrawColor(zclib.colors["red01"])
						surface.SetMaterial(zclib.Materials.Get(ListData.icon))
						surface.DrawTexturedRect(w * 0.1, h * 0.1, w * 0.8, h * 0.8)
					elseif ListData.icon == "money" then
						surface.SetDrawColor(zclib.colors["green01"])
						surface.SetMaterial(zclib.Materials.Get(ListData.icon))
						surface.DrawTexturedRect(w * 0.1, h * 0.1, w * 0.8, h * 0.8)
					else
						surface.SetDrawColor((s:IsHovered() and s:IsEnabled()) and color_white or zclib.colors[ "white_a100" ])
						surface.SetMaterial(zclib.Materials.Get(ListData.icon))
						surface.DrawTexturedRect(w * 0.1, h * 0.1, w * 0.8, h * 0.8)
					end

					if s:IsHovered() and s:IsEnabled() then
						surface.SetDrawColor(zclib.colors[ "white_a15" ])
						surface.SetMaterial(zclib.Materials.Get(ListData.icon))
						surface.DrawTexturedRect(w * 0.1, h * 0.1, w * 0.8, h * 0.8)
					else
						surface.SetDrawColor(zclib.colors[ "black_a150" ])
						surface.SetMaterial(zclib.Materials.Get(ListData.icon))
						surface.DrawTexturedRect(w * 0.1, h * 0.1, w * 0.8, h * 0.8)
					end
				else
					if name then
						draw.SimpleText(name, zclib.GetFont("zclib_font_medium"), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end

				if ListData.price and not CanBuy then
					local size = w * 0.7
					surface.SetDrawColor(color_white)
					surface.SetMaterial(zclib.Materials.Get("icon_locked"))
					surface.DrawTexturedRectRotated(w / 2, h / 2, size, size, 0)
				end

				if ListData and ListData.price and s:IsHovered() then
					draw.RoundedBox(0, 0, (h / 2) - 18 * zclib.hM, w, 40 * zclib.hM, zclib.colors[ "black_a150" ])
					draw.SimpleText("> " .. zgo2.language[ "Purchase" ] .. " <", itmCount > 12 and zclib.GetFont("zclib_font_small") or zclib.GetFont("zclib_font_medium"), w / 2, h / 2, zclib.colors[ "green01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

			zclib.BMASKS.EndMask("zgo2_hexagon_mask", 0, 0, w, h)
		end
		if ListData.icon == "back" then
			btn:SetTooltip(zgo2.language[ "Back" ])
		elseif ListData.icon == "close" then
			btn:SetTooltip(zgo2.language[ "Close" ])
		elseif ListData.icon == "money" then
			btn:SetTooltip(zgo2.language[ "Sell" ])
		end
		btn.DoClick = function(s)
			zclib.vgui.PlaySound("UI/buttonclick.wav")
			if ListData.price and not CanBuy then return end
			pcall(OnClick, s)
		end

		btn.ListData = ListData
		btn.ListID = ListID
	end

	local id = 1

	if CurrentKey then
		cPath[99] = {
			icon = "back",
			func = function()
				zgo2.Multitool.OpenMenu(nil,zgo2.Shop.List)
			end
		}
	else
		cPath[99] = {
			icon = "close",
			func = function()
				SelectionWindow:Remove()
			end
		}
	end

	itmCount = math.Clamp(table.Count(cPath),3,50)

	local LastHoverPanel
	local function SelectItem(ItemData)
		if IsValid(InfoPanel) then InfoPanel:Remove() end

		local ValidItem = ItemData and ItemData.price
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

		InfoPanel = vgui.Create("DPanel", SelectionWindow)
		InfoPanel:SetSize(400 * zclib.wM, 400 * zclib.hM)
		InfoPanel:Center()

		InfoPanel.Paint = function(s, w, h)
			surface.SetDrawColor(ValidItem and zclib.colors["ui03"] or zclib.colors["ui02"])
			surface.SetMaterial(zclib.Materials.Get("zgo2_hexagon"))
			surface.DrawTexturedRect(0, 0, w, h)

			surface.SetDrawColor(zclib.colors["black_a50"])
			surface.SetMaterial(zclib.Materials.Get("zgo2_icon_weed"))
			surface.DrawTexturedRect(0, 0, w, h)
		end
		InfoPanel.IsPreviewPanel = true

		InfoPanel.Think = function(s)
			local pnl = vgui.GetHoveredPanel()

			if pnl == s then return end

			if pnl ~= LastHoverPanel then
				LastHoverPanel = pnl

				if IsValid(pnl) and pnl.ListData and pnl.ListData.mdl then
					SelectItem(pnl.ListData)
				else

					SelectItem()
				end
			end
		end

		if not ValidItem then return end

		local TitleFont = zclib.util.FontSwitch(ItemData.name,350 * zclib.wM,zclib.GetFont("zclib_font_medium"),zclib.GetFont("zclib_font_mediumsmoll_thin"))

		local function DrawCustomText(txt,y,color,w)
			draw.SimpleText(txt, zclib.util.FontSwitch(txt,350 * zclib.wM,zclib.GetFont("zclib_font_small"),zclib.GetFont("zclib_font_tiny")), w / 2, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end

		InfoPanel.PaintOver = function(s, w, h)

			zclib.BMASKS.BeginMask("zgo2_hexagon_mask")
			draw.RoundedBox(0, 0, h / 1.5, w, h, zclib.colors[ "black_a150" ])

			if ItemData.price then
				draw.SimpleText(zclib.Money.Display(ItemData.price), zclib.GetFont("zclib_font_big"), w / 2, h - 50 * zclib.hM, zclib.colors[ "green01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			end

			if ItemData.name then
				draw.SimpleText(ItemData.name, TitleFont, w / 2, h - 130 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end

			if ItemData.class == "zgo2_seed" then
				local PlantData = zgo2.Plant.GetData(ItemData.id)
				if PlantData.grow.pref_lightcolor_req then
					draw.RoundedBox(0, 0, 50 * zclib.hM, w, 75 * zclib.hM, zclib.colors[ "black_a200" ])
					// 67552322
					DrawCustomText(zgo2.language[ "Light Color" ], 100 * zclib.hM, PlantData.grow.pref_lightcolor_color,w)
				else
					draw.RoundedBox(0, 0, 50 * zclib.hM, w, 55 * zclib.hM, zclib.colors[ "black_a200" ])
				end

				DrawCustomText(zgo2.language[ "Grow Time" ] .. ": " .. PlantData.grow.time .. "s", 60 * zclib.hM, color_white,w)
				DrawCustomText(zgo2.language[ "Harvest Amount" ] .. ": " .. PlantData.weed.amount .. zgo2.config.UoM, 80 * zclib.hM, color_white,w)
			end

			if ItemData.class == "zgo2_pot" then
				draw.RoundedBox(0, 0, 50 * zclib.hM, w, 57 * zclib.hM, zclib.colors[ "black_a200" ])
				DrawCustomText(zgo2.language[ "Speed Boost" ] .. ": " .. zgo2.Pot.GetNiceTimeBoost(ItemData.id), 60 * zclib.hM, color_white,w)
				DrawCustomText(zgo2.language[ "Harvest Boost" ] .. ": " .. zgo2.Pot.GetNiceAmountBoost(ItemData.id), 80 * zclib.hM, color_white,w)
			end

			if ItemData.class == "zgo2_watertank" then
				local dat = zgo2.Watertank.GetData(ItemData.id)
				draw.RoundedBox(0, 0, 50 * zclib.hM, w, 57 * zclib.hM, zclib.colors[ "black_a200" ])

				DrawCustomText(zgo2.language[ "Capacity" ] .. ": " .. dat.Capacity, 60 * zclib.hM, color_white,w)
				DrawCustomText(zgo2.language[ "RefillRate" ] .. ": " .. dat.RefillRate, 80 * zclib.hM, color_white,w)
			end

			if ItemData.class == "zgo2_generator" then
				local dat = zgo2.Generator.GetData(ItemData.id)
				draw.RoundedBox(0, 0, 50 * zclib.hM, w, 57 * zclib.hM, zclib.colors[ "black_a200" ])

				DrawCustomText(zgo2.language[ "Fuel Capacity" ] .. ": " .. dat.Capacity, 60 * zclib.hM, color_white,w)
				DrawCustomText(zgo2.language[ "PowerRate" ] .. ": " .. dat.PowerRate, 80 * zclib.hM, color_white,w)
			end

			zclib.BMASKS.EndMask("zgo2_hexagon_mask", 0, 0, w, h)
		end

		local imgpnl = vgui.Create("DImage", InfoPanel)
		local img
		imgpnl:Dock(FILL)
		imgpnl:DockMargin(60 * zclib.wM, 60 * zclib.hM, 60 * zclib.wM, 60 * zclib.hM)
		if ItemData.class == "zgo2_seed" then
			local PlantData = zgo2.Plant.GetData(ItemData.id)

			img = zclib.Snapshoter.Get({
				class = "zgo2_plant",
				model = "models/zerochain/props_growop2/zgo2_plant_root.mdl",
				PlantID = PlantData.uniqueid,
			}, imgpnl)
		elseif ItemData.class == "zgo2_pot" then
			local PotData = zgo2.Pot.GetData(ItemData.id)

			img = zclib.Snapshoter.Get({
				class = "zgo2_pot",
				model = zgo2.Pot.GetModel(ItemData.id),
				PotID = PotData.uniqueid,
			}, imgpnl)
		elseif ItemData.mdl then
			img = zclib.Snapshoter.Get({
				class = ItemData.class,
				model = ItemData.mdl,
			}, imgpnl)
		end
		imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	end

	for k,v in pairs(cPath) do
		AddButton(id,k,v,function()
			if v.mdl then

				SelectionWindow:Remove()

				zgo2.Multitool.BuyItem(CurrentKey,k,v,function()

					// Reopen the last page
					zgo2.Multitool.OpenMenu(CurrentKey,current_path)
				end)
				return
			end

			// If it has a function then we call it
			if v.func then
				pcall(v.func)
			else
				// Otherwhise its probably a list
				zgo2.Multitool.OpenMenu(k,cPath[k])
			end
		end)
		id = id + 1
	end

	SelectItem()
end

function zgo2.Multitool.BuyItem(category,itemid,ItemData,OnClose)

	local ply = LocalPlayer()

	local ItemScale = 1
	if ItemData.class == "zgo2_pot" then
		local dat = zgo2.Pot.GetData(ItemData.id)
		ItemScale =  dat.scale or 1
	end

	zclib.PointerSystem.Start(ply, function()
		// OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Purchase" ] .. " - " .. zclib.Money.Display(ItemData.price or 25)
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		// OnLeftClick
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		net.Start("zgo2.Shop.Purchase")
		net.WriteString(category)
		net.WriteUInt(itemid,32)
		net.SendToServer()
	end, function()
		// MainLogic
		local IsPlaceTarget,SnapToEntity = zgo2.Multitool.IsPlaceTarget(ply,ItemData.class,zclib.PointerSystem.Data.Pos,zclib.PointerSystem.Data.HitEntity,category,itemid)

		zclib.PointerSystem.Data.MainColor = IsPlaceTarget and zclib.colors[ "green01" ] or zclib.colors[ "red01" ]

		ply.zgo2_LockSwep = CurTime() + 1

		// Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then

			local ent = zclib.PointerSystem.Data.HitEntity

			if zgo2.Multitool.IsHitTarget(ent) and IsPlaceTarget then
				if SnapToEntity then
					zclib.PointerSystem.Data.PreviewModel:SetModel(ItemData.mdl)
					zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)

					local ang = (ply:GetPos() - zclib.PointerSystem.Data.Pos):Angle()
					ang = Angle(0, 180 + ang.y + zgo2.Multitool.GetOffset(zclib.PointerSystem.Data.PreviewModel:GetModel()), 0)

					zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
					zclib.PointerSystem.Data.PreviewModel:SetAngles(ang)
					zclib.PointerSystem.Data.PreviewModel:SetModelScale(1)
				else
					zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
					zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
					zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
					zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
					zclib.PointerSystem.Data.PreviewModel:SetModelScale(ent:GetModelScale() or 1)
				end

			else
				zclib.PointerSystem.Data.PreviewModel:SetModel(ItemData.mdl)
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)

				local ang,pos
				if ItemData.class == "zgo2_dryline" then
					ang = zclib.PointerSystem.Data.Ang
					pos = zclib.PointerSystem.Data.Pos
				else
					ang = (ply:GetPos() - zclib.PointerSystem.Data.Pos):Angle()
					ang = Angle(0, 180 + ang.y + zgo2.Multitool.GetOffset(zclib.PointerSystem.Data.PreviewModel:GetModel()), 0)
					pos = zclib.PointerSystem.Data.Pos //+ ang:Up() * 25
				end

				local min,max = zclib.PointerSystem.Data.PreviewModel:GetCollisionBounds()
				local height = math.abs(min.z) + math.abs(max.z)

				zclib.PointerSystem.Data.PreviewModel:SetPos(pos + Vector(0,0,height - math.abs(max.z)))
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ang)
				zclib.PointerSystem.Data.PreviewModel:SetModelScale(ItemScale)
			end
		end
	end, nil, function()
		// Reopen last window
		pcall(OnClose)
	end,nil,function()
		// OnClose
	end)
end

function zgo2.Multitool.SellItem()

	if IsValid(SelectionWindow) then SelectionWindow:Remove() end

	local ply = LocalPlayer()

	local function GetNearestEnt()
		local ent
		for k,v in ipairs(ents.FindInSphere(zclib.PointerSystem.Data.Pos,5)) do
			if IsValid(v) and v.zgo2_shop_price then
				ent = v
				break
			end
		end
		return ent
	end

	zclib.PointerSystem.Start(ply, function()
		// OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "green01" ]
		zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Sell" ] .. " - " .. zclib.Money.Display(0)
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
	end, function()
		// OnLeftClick
		local ent = GetNearestEnt()
		if not IsValid(ent) then return end

		net.Start("zgo2.Shop.Sell")
		net.WriteEntity(ent)
		net.SendToServer()
	end, function()

		// Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then

			local ent = GetNearestEnt()

			local IsSellTarget = IsValid(ent) and zgo2.Shop.IsItem[ent:GetClass()]
			zclib.PointerSystem.Data.MainColor = IsSellTarget and zclib.colors[ "green01" ] or zclib.colors[ "red01" ]

			if IsSellTarget then

				if ent.zgo2_shop_price then
					zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Sell" ] .. " - " .. zclib.Money.Display(zgo2.Shop.GetItemRefund(ent.zgo2_shop_price))
				else
					zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Sell" ] .. " - " .. zclib.Money.Display(0)
				end

				zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
				zclib.PointerSystem.Data.PreviewModel:SetModelScale(ent:GetModelScale() or 1)
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
			else
				zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Sell" ] .. " - " .. zclib.Money.Display(0)
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
			end
		end
	end, nil, function()
		// Reopen last window
		zgo2.Multitool.OpenMenu(nil,zgo2.Shop.List)
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/multitool/sh_multitool.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Multitool = zgo2.Multitool or {}

/*
	Checks if the area is free
	TODO Integrate this somehow so the tent when we place it doesent glitch through the world mesh
*/
local vec01 = Vector(0, 0, -5)
local vec02 = Vector(0, 0, 5)
function zgo2.Multitool.PostionCheck(ent)

	//if IsValid(HitEntity) then return false end

    local function AddTrace(l_pos,l_dir)
        local s_pos = ent:LocalToWorld(l_pos)
        local e_pos = ent:LocalToWorld(l_pos + l_dir)
        local c_trace = zclib.util.TraceLine({
            start = s_pos,
            endpos = e_pos,
            mask = MASK_SOLID_BRUSHONLY,
        }, "zgo2_PositionCheck")

        //debugoverlay.Line(s_pos,e_pos, 5, (c_trace and c_trace.Hit) and Color( 255, 255, 255 ) or Color( 255, 0, 0 ), false )

        return c_trace and c_trace.Hit
    end

    local min, max = ent:GetCollisionBounds()

    // Check if the bottom of the crate is near the ground
    local HasGround = true
    HasGround = AddTrace(Vector(min.x, min.y, min.z + 2), vec01)
    HasGround = AddTrace(Vector(max.x, min.y, min.z + 2), vec01)
    HasGround = AddTrace(Vector(max.x, max.y, min.z + 2), vec01)
    HasGround = AddTrace(Vector(min.x, max.y, min.z + 2), vec01)

    // Check if the area above is free
    local AreaFree = true
    AreaFree = not AddTrace(Vector(min.x, min.y, max.z - 2), vec02)
    AreaFree = not AddTrace(Vector(max.x, min.y, max.z - 2), vec02)
    AreaFree = not AddTrace(Vector(max.x, max.y, max.z - 2), vec02)
    AreaFree = not AddTrace(Vector(min.x, max.y, max.z - 2), vec02)

    return HasGround and AreaFree
end

local function CanPlace(HitEntity)
	if zgo2.config.Shop.PlaceOnEntity then
		return true
	else
		if IsValid(HitEntity) then
			return false
		else
			return true
		end
	end
end

function zgo2.Multitool.IsPlaceTarget(ply,class,HitPos,HitEntity,category,ItemID)
	if not zclib.util.InDistance(HitPos, ply:GetPos(), 500) then return false end

	if not zgo2.Shop.List[category] then return end
	local data = zgo2.Shop.List[category].items[ItemID]
	if not data then return end

	if class == "zgo2_soil" and IsValid(HitEntity) and HitEntity:GetClass() == "zgo2_pot" then
		if HitEntity:GetHasSoil() then
			return false
		else
			return true
		end
	end

	if class == "zgo2_jar" and IsValid(HitEntity) and HitEntity:GetClass() == "zgo2_clipper" then return true end

	if class == "zgo2_seed" then
		if not IsValid(HitEntity) then return true end
		if HitEntity:GetClass() ~= "zgo2_pot" then return false end
		if not HitEntity:GetHasSoil() then return false end
		if IsValid(HitEntity:GetPlant()) then return false end

		if SERVER and not zgo2.Pot.GotPlaced(HitEntity) then
			zclib.Notify(ply,zgo2.language[ "PotsToRackRequierment" ], 1)
			return
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		return true
	end

	if class == "zgo2_battery" then
		if not IsValid(HitEntity) then
			if SERVER then zclib.Notify(ply,zgo2.language[ "BatteryToMachine" ], 1) end
			return false
		end

		if HitEntity:GetClass() ~= "zgo2_lamp" and HitEntity:GetClass() ~= "zgo2_clipper" then
			if SERVER then zclib.Notify(ply,zgo2.language[ "BatteryToMachine" ], 1) end
			return false
		end

		if HitEntity:GetPower() >= zgo2.config.Battery.Power then

			return false
		end

		if HitEntity:GetClass() == "zgo2_clipper" and not HitEntity:GetHasMotor() then
			if SERVER then zclib.Notify(ply,zgo2.language[ "ClipperNeedsMotor" ], 1) end
			return false
		end

		return true
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	if class == "zgo2_bulb" then
		if not IsValid(HitEntity) then
			if SERVER then zclib.Notify(ply,zgo2.language[ "BulbToSodiumLamp" ], 1) end
			return false
		end
		if HitEntity:GetClass() ~= "zgo2_lamp" then
			if SERVER then zclib.Notify(ply,zgo2.language[ "BulbToSodiumLamp" ], 1) end
			return false
		end
		return zgo2.Lamp.UsesBulbs(HitEntity)
	end

	if class == "zgo2_motor" then
		if not IsValid(HitEntity) then
			if SERVER then zclib.Notify(ply,zgo2.language[ "MotorToClipper" ], 1) end
			return false
		end
		if HitEntity:GetClass() ~= "zgo2_clipper" then
			if SERVER then zclib.Notify(ply,zgo2.language[ "MotorToClipper" ], 1) end
			return false
		end
		return not HitEntity:GetHasMotor()
	end

	if class == "zgo2_fuel" then
		if not IsValid(HitEntity) then return false end
		if HitEntity:GetClass() ~= "zgo2_generator" then return false end
		if zgo2.Generator.FuelLimitReached(HitEntity) then return false end
		return true
	end

	if class == "zgo2_pot" then
		if zgo2.config.Pot.RequiereRack then

			if not IsValid(HitEntity) then
				if SERVER then zclib.Notify(ply,zgo2.language[ "PotsToRackRequierment" ], 1) end
				return false
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

			if HitEntity:GetClass() ~= "zgo2_rack" and HitEntity:GetClass() ~= "zgo2_tent" then
				if SERVER then zclib.Notify(ply,zgo2.language[ "PotsToRackRequierment" ], 1) end
				return false
			end

			if SERVER then
				if HitEntity:GetClass() == "zgo2_tent" and not zgo2.Tent.GetPotSpot(HitEntity) then return false end
				if HitEntity:GetClass() == "zgo2_rack" and not zgo2.Rack.GetPotSpot(HitEntity) then return false end
			end
		end
		return true
	end

	if class == "zgo2_lamp" then
		if zgo2.Lamp.TentOnly(data.id) then

			if not IsValid(HitEntity) then
				if SERVER then zclib.Notify(ply,zgo2.language[ "LampsToTentRequierment" ], 1) end
				return false
			end

			if HitEntity:GetClass() ~= "zgo2_tent" then
				if SERVER then zclib.Notify(ply,zgo2.language[ "LampsToTentRequierment" ], 1) end
				return false
			end

			if SERVER and not zgo2.Tent.GetLampSpot(HitEntity) then return false end

			return true
		else
			return CanPlace(HitEntity) , true
		end
	end

	if class == "zgo2_dryline" then
		if zgo2.config.Dryline.WorldOnly and (HitEntity and not HitEntity:IsWorld()) then
			return false
		else
			return true
		end
	end

	return CanPlace(HitEntity) , true
end

/*
	Defines which entity we should ignore
*/
function zgo2.Multitool.IsHitTarget(ent)
	if not IsValid(ent) then return false end

	local class = ent:GetClass()
	if class == "zgo2_plant" then return false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	return true
end


/*
	Specifies a rotational offset
*/
local offsets = {
	["models/zerochain/props_growop2/zgo2_tent01.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_tent02.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_generator.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_watertank.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_watertank_small.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_rack.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_rack01.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_weedseeds.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_weedpacker.mdl"] = 180,
	["models/zerochain/props_growop2/zgo2_generator01.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_pump.mdl"] = 180,
	["models/zerochain/props_growop2/zgo2_led_lamp01.mdl"] = 180,
	["models/zerochain/props_growop2/zgo2_led_lamp02.mdl"] = 180,
	["models/zerochain/props_growop2/zgo2_led_lamp03.mdl"] = 180,

	["models/zerochain/props_growop2/zgo2_sodium_lamp01.mdl"] = 180,
	["models/zerochain/props_growop2/zgo2_sodium_lamp02.mdl"] = 180,
	["models/zerochain/props_growop2/zgo2_sodium_lamp03.mdl"] = 180,

	["models/zerochain/props_growop2/zgo2_lab.mdl"] = 90,

	["models/zerochain/props_growop2/zgo2_mixer.mdl"] = 90,
	["models/zerochain/props_growop2/zgo2_oven.mdl"] = 90,
}

function zgo2.Multitool.GetOffset(mdl)
	return offsets[mdl] or 0
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/npc/cl_npc.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.NPC = zgo2.NPC or {}
zgo2.NPC.List = zgo2.NPC.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*

	Players can buy bongs and sell weed at the npc
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function zgo2.NPC.Initialize(NPC)

end

// SUNSET PERF 22/12/2026 : le nom n'est plus dessine qu'une fois par image (DrawTranslucent) au lieu de deux.
// Fond : opacite des deux passages reunis, 1 - (1 - 100/255)^2 = 161/255, pour garder le meme aspect.
local NameBackground = Color(0, 0, 0, 161)
function zgo2.NPC.Draw(NPC)

	local name = NPC:GetClass() == "zgo2_npc" and zgo2.language[ "Weed Dealer" ] or zgo2.language[ "Export Manager" ]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	zgo2.HUD.Draw(NPC,function()
		local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_big")) * 1.2
		draw.RoundedBox(0, -boxSize / 2, -35, boxSize, 70, NameBackground)
		draw.SimpleText(name, zclib.GetFont("zclib_world_font_big"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		zclib.util.DrawOutlinedBox(-boxSize / 2, -35, boxSize, 70, 4, color_white)
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
]=])
A("addons/gms_zero_weed/lua/","zgo2/npc/cl_npc_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.NPC = zgo2.NPC or {}
zgo2.NPC.List = zgo2.NPC.List or {}

/*

	Players can buy bongs and sell weed at the npc

*/

local function Button(main,txt,tooltip,color,func)
	local btn = zgo2.vgui.Button(main,txt,zclib.GetFont("zclib_font_mediumsmall"),color,func)
	btn:DockMargin(50 * zclib.wM, 10 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
	btn:SetTall(50 * zclib.hM)
	btn:SetTooltip(tooltip)
end
net.Receive("zgo2.NPC.Open", function(len,ply)
    zclib.Debug_Net("zgo2.NPC.Open", len)

    local NPC = net.ReadEntity()
	if not IsValid(NPC) then return end
	NPC.NextQuickSell = net.ReadUInt(32) or 0
	zgo2.NPC.Open(NPC)
end)

local NPCWindow
function zgo2.NPC.Open(NPC)
	NPCWindow = zclib.vgui.Page(NPC:GetClass() == "zgo2_npc" and zgo2.language[ "Weed Dealer" ] or zgo2.language[ "Export Manager" ], function(main, top)
        main:SetSize(600 * zclib.wM, 600 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		if NPC:GetClass() == "zgo2_npc_export" then

			Button(main,zgo2.language[ "Cargo Info" ],zgo2.language[ "Cargo Info Tooltip" ],zclib.colors["orange01"],function()
				// Display a list of all the cargo the player can sell
				zgo2.NPC.CargoInfo(NPC)
			end)

			local CargoList = zgo2.Cargo.GetAllowed(LocalPlayer())
			if CargoList and table.Count(CargoList) > 0 then
				Button(main,zgo2.language[ "Request Pickup" ],zgo2.language[ "Request Pickup Tooltip" ],zclib.colors["orange01"],function()
					// Send net message to ask for a free dropzone
					net.Start("zgo2.NPC.RequestDropZone")
					net.WriteEntity(NPC)
					net.SendToServer()
				end)
			end

			Button(main,zgo2.language[ "Marketplace" ],zgo2.language[ "Marketplace Tooltip" ],zclib.colors["orange01"],function()
				zgo2.Marketplace.OpenMap(nil,NPC)
			end)
			return
		end

		Button(main,zgo2.language[ "Buy Bongs" ],zgo2.language[ "Buy Bongs Tooltip" ],zclib.colors["orange01"],function()
			zgo2.NPC.Bongs(NPC)
		end)

		if not zgo2.NPC.IsCustomer(LocalPlayer()) then return end

		Button(main,zgo2.language[ "Quick Sell" ],zgo2.language[ "Quick Sell Tooltip" ],zclib.colors["orange01"],function()
			zgo2.NPC.QuickSell(NPC)
		end)
    end)
end

function zgo2.NPC.Bongs(NPC)
	zclib.vgui.Page(zgo2.language[ "Bongs" ], function(main, top)
        main:SetSize(500 * zclib.wM, 600 * zclib.hM)

		top.Title_font = zclib.util.FontSwitch(zgo2.language[ "Bongs" ],400 * zclib.wM,zclib.GetFont("zclib_font_big"),zclib.GetFont("zclib_font_medium"))

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("back"), zclib.colors["orange01"], function()
			zgo2.NPC.Open(NPC)
		end,function() return false end,"back")

		local Machines_content = vgui.Create("DPanel", main)
        Machines_content:Dock(FILL)
        Machines_content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        Machines_content.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
        end

		local BongID = 1
		local BongPreview
		local function Rebuild(id)
			if IsValid(BongPreview) then
				BongPreview:Remove()
			end

			local BongData = zgo2.config.Bongs[ id ]
			local BongType = zgo2.Bong.Types[ BongData.type ]

			local CanBuy = zgo2.NPC.CanBuyBong(LocalPlayer(),BongID)

			BongPreview = vgui.Create("DPanel", Machines_content)
	        BongPreview:Dock(FILL)
	        BongPreview.Paint = function(s, w, h)
				if CanBuy then
					draw.SimpleTextOutlined(BongData.name, zclib.GetFont("zclib_font_big"), w / 2, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)

					draw.RoundedBox(0, 0, h * 0.75, w, 40 * zclib.hM, zclib.colors["black_a50"])
					draw.SimpleTextOutlined(zclib.Money.Display(BongData.price or 0), zclib.GetFont("zclib_font_medium"), w / 2, h * 0.76, zclib.colors["green01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
				end
		    end
			BongPreview.PaintOver = function(s,w,h)
				if not CanBuy then
					draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a150"])
					zclib.util.DrawBlur(s, 1, 6)

					surface.SetDrawColor(zclib.colors["white_a100"])
					surface.SetMaterial(zclib.Materials.Get("icon_locked"))
					surface.DrawTexturedRectRotated(w / 2, h / 2, w * 0.5, w * 0.5, 0)
				end
			end

			local function AddButton(txt,dock,func)
				local btn = vgui.Create("DButton", BongPreview)
				btn:SetText("")
				btn:SetWide(60 * zclib.wM)
				btn:Dock(dock)
				btn.Paint = function(s, w, h)
					draw.SimpleTextOutlined(txt, zclib.GetFont("zclib_font_giant"), w / 2, h / 2, s:IsHovered() and zclib.colors["orange01"] or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
				end
				btn.DoClick = function(s)
					zclib.vgui.PlaySound("UI/buttonclick.wav")
					pcall(func)
					Rebuild(BongID)
				end
			end

			AddButton("<",LEFT,function()
				BongID = BongID - 1
				if not zgo2.config.Bongs[ BongID ] then BongID = #zgo2.config.Bongs end
			end)

			AddButton(">",RIGHT,function()
				BongID = BongID + 1
				if not zgo2.config.Bongs[ BongID ] then BongID = 1 end
			end)

			if CanBuy then
				local purchaseBtn = zgo2.vgui.Button(BongPreview,zgo2.language[ "Purchase" ],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["green01"],function()

					if not zgo2.NPC.CanBuyBong(LocalPlayer(),BongID) then return end

					// Send net message to purchase this bong
					net.Start("zgo2.NPC.PurchaseBong")
					net.WriteUInt(BongID,32)
					net.SendToServer()
				end)
				purchaseBtn:Dock(BOTTOM)
				purchaseBtn:SetTall(50 * zclib.hM)
				purchaseBtn:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
			end

			local img_pnl = vgui.Create("DImage", BongPreview)
			img_pnl:DockMargin(0 * zclib.wM, 20 * zclib.hM, 0 * zclib.wM, 50 * zclib.hM)
			local img = zclib.Snapshoter.Get({
				class = "zgo2_bong",
				model = BongType.wm,
				BongID = BongData.uniqueid,
			}, img_pnl)
			img_pnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
			img_pnl:Dock(FILL)
		end

		Rebuild(BongID)
	end)
end

net.Receive("zgo2.NPC.QuickSell", function(len,ply)
    zclib.Debug_Net("zgo2.NPC.QuickSell", len)

    local NPC = net.ReadEntity()
	if not IsValid(NPC) then return end
	NPC.NextQuickSell = net.ReadUInt(32) or 0

	zgo2.NPC.QuickSell(NPC)
end)
function zgo2.NPC.QuickSell(NPC)
	zclib.vgui.Page(zgo2.language[ "Quick Sell" ], function(main, top)
		main:SetSize(600 * zclib.wM, 600 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
			main:Close()
		end,function() return false end,zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("back"), zclib.colors["orange01"], function()
            zgo2.NPC.Open(NPC)
        end,function() return false end,zgo2.language[ "Back" ])

		local function GetNearWeedValue()

			local WeedJarList = {}
			for k,v in ipairs(ents.FindInSphere(NPC:GetPos(),200)) do
				if not IsValid(v) then continue end
				if v:GetClass() ~= "zgo2_jar" then continue end

				local id = v:GetWeedID()
				if id <= 0 then continue end

				table.insert(WeedJarList,{id = id,amount = v:GetWeedAmount()})
			end

			local Added = 0
			local SoldList = {}
			for _,data in pairs(WeedJarList) do

				if Added >= zgo2.config.NPC.QuickSell.Amount then break end

				if data.amount <= 0 then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

				local add = 0
				if data.amount >= zgo2.config.NPC.QuickSell.Amount then
					add = zgo2.config.NPC.QuickSell.Amount
				else
					add = data.amount
				end

				Added = Added + add
				SoldList[ data.id ] = (SoldList[ data.id ] or 0) + add
			end

			// Add the weed jars from the backpack
			local backpack = LocalPlayer():GetWeapon("zgo2_backpack")
			if backpack and IsValid(backpack) and backpack.Inventory then
				for k, v in pairs(backpack.Inventory) do
					if v and v.class == "zgo2_jar" and v.weed_id and v.weed_amount then
						SoldList[ v.weed_id ] = (SoldList[ v.weed_id ] or 0) + v.weed_amount
					end
				end
			end

			local Value = 0
			local Amount = 0
			for weed_id,weed_amount in pairs(SoldList) do

				local WeedData = zgo2.Plant.GetData(weed_id)
				if not WeedData then continue end

				local WeedValue = ((zgo2.Plant.GetSellValue(weed_id) * weed_amount) / 100) * zgo2.config.NPC.QuickSell.Rate

				Amount = Amount + weed_amount
				Value = Value + WeedValue
			end

			return Value , Amount
		end

		local value,amount = GetNearWeedValue()
		local nextValue = 0

		local lbl = vgui.Create("DLabel", main)
		lbl:SetTall(80 * zclib.hM)
		lbl:Dock(TOP)
		lbl:SetFont(zclib.GetFont("zclib_font_large"))
		lbl:SetTextColor(zclib.colors[ "text01" ])
		lbl:SetText(amount .. zgo2.config.UoM)
		lbl:SetContentAlignment(5)

		local lbl_money = vgui.Create("DLabel", main)
		lbl_money:SetTall(50 * zclib.hM)
		lbl_money:Dock(TOP)
		lbl_money:SetFont(zclib.GetFont("zclib_font_big"))
		lbl_money:SetTextColor(zclib.colors[ "green01" ])
		lbl_money:SetText(zclib.Money.Display(value))
		lbl_money:SetContentAlignment(5)


		local btn = vgui.Create("DButton", main)
		btn:Dock(TOP)
		btn:DockMargin(50 * zclib.wM, 10 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
		btn:SetTall(50 * zclib.hM)

		btn:SetTooltip(zgo2.language[ "Quick Sell Tooltip" ])
		btn:SetFont(zclib.GetFont("zclib_font_mediumsmall"))
		btn:SetText(zgo2.language[ "Sell" ])
		btn:SetTextColor(zclib.colors[ "green01" ])
		btn:SizeToContentsX(30 * zclib.wM)

		btn.Paint = function(s, w, h)

			local diff = math.Clamp(NPC.NextQuickSell - CurTime(), 0, zgo2.config.NPC.QuickSell.Cooldown)
			if diff > 0 then
				s:SetText(string.FormattedTime(math.Round(diff), "%02i:%02i"))
				s:SetTextColor(zclib.colors[ "text01" ])
				draw.RoundedBox(0, 0, 0, w / zgo2.config.NPC.QuickSell.Cooldown * diff, h, zclib.colors[ "black_a100" ])
				zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, zclib.colors[ "text01" ])
			else
				zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, zclib.colors[ "green01" ])
				s:SetText(zgo2.language[ "Sell" ])
				s:SetTextColor(zclib.colors[ "green01" ])

				// SUNSET PERF 22/12/2026 : bocaux proches relus 4 fois par seconde au lieu de chaque image
				if RealTime() >= nextValue then
					nextValue = RealTime() + 0.25
					value,amount = GetNearWeedValue()
					lbl:SetText(amount .. zgo2.config.UoM)
					lbl_money:SetText(zclib.Money.Display(value))
				end

				if s:IsHovered() then
					draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "white_a15" ])
				end
			end
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		btn.DoClick = function(s)
			if math.Clamp(NPC.NextQuickSell - CurTime(), 0, zgo2.config.NPC.QuickSell.Cooldown) > 0 then
				zclib.Notify(LocalPlayer(), zgo2.language[ "Quick Sell Cooldown" ], 1)

				return
			end
			zclib.vgui.PlaySound("UI/buttonclick.wav")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			net.Start("zgo2.NPC.QuickSell")
			net.WriteEntity(NPC)
			net.SendToServer()

			main:Close()
		end

		btn.OnRemove = function() zclib.Hook.Remove("PostDrawOpaqueRenderables", "zgo2.NPC.QuickSell") end

		zclib.Hook.Remove("PostDrawOpaqueRenderables", "zgo2.NPC.QuickSell")
		local nearEnts, nextNear = {}, 0
		zclib.Hook.Add("PostDrawOpaqueRenderables", "zgo2.NPC.QuickSell", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
			if isDraw3DSkybox then return end
			if RealTime() >= nextNear then
				nextNear = RealTime() + 0.25
				nearEnts = ents.FindInSphere(NPC:GetPos(), 200)
			end
			for k, v in ipairs(nearEnts) do
				if not IsValid(v) then continue end
				if v:GetClass() ~= "zgo2_jar" then continue end
				local id = v:GetWeedID()
				if id <= 0 then continue end
				zgo2.HUD.Draw(v,function()
					draw.SimpleText(zclib.config.Currency, zclib.GetFont("zclib_world_font_giant"), 0, -70, zclib.colors[ "green01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText("▼", zclib.GetFont("zclib_world_font_medium"), 0, 0, zclib.colors[ "green01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
			end
		end)
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zgo2.NPC.CargoInfo(NPC)
	zclib.vgui.Page(zgo2.language[ "Cargo Info" ], function(main, top)
		main:SetSize(600 * zclib.wM, 700 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
			main:Close()
		end,function() return false end,zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("back"), zclib.colors["orange01"], function()
            zgo2.NPC.Open(NPC)
        end,function() return false end,zgo2.language[ "Back" ])

		local mainPanel = vgui.Create( "DPanel" ,main)
		mainPanel:Dock(FILL)
		mainPanel:DockMargin(50 * zclib.wM, 10 * zclib.hM, 50 * zclib.wM, 10 * zclib.hM)
		mainPanel.Paint = function(s, w, h) end
		mainPanel:InvalidateLayout(true)
		mainPanel:InvalidateParent(true)

		// Get a list of all the cargo types the player is allowed to sell
		local CargoList = zgo2.Cargo.GetAllowed(LocalPlayer())

		local list, scroll = zclib.vgui.List(mainPanel)
		list:DockMargin(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 0 * zclib.hM)
		list:SetSpaceY(5 * zclib.hM)
		scroll:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
		end
		scroll.PaintOver = function(s,w,h)
			surface.SetDrawColor(zclib.colors["black_a100"])
			surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
			surface.DrawTexturedRectRotated(w/2, h - 30 * zclib.hM, 60 * zclib.hM, w,-90)

			surface.SetDrawColor(zclib.colors["black_a100"])
			surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
			surface.DrawTexturedRectRotated(w/2,30 * zclib.hM, 60 * zclib.hM, w,90)

			if CargoList == nil or table.Count(CargoList) <= 0 then
				draw.SimpleText(zgo2.language[ "NoCargoToSell" ], zclib.GetFont("zclib_font_big"), w / 2, h / 2, zclib.colors["white_a50"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		local Size = 50

		for _, cargo_data in pairs(CargoList) do
			local itm = list:Add("DPanel")
			itm:SetSize(mainPanel:GetWide() - 35 * zclib.wM, Size * zclib.hM)
			itm.Paint = function(s, w, h) draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui00" ]) end
			itm:InvalidateLayout(true)
			itm:InvalidateParent(true)
			local CargoConfig = zgo2.Cargo.Get(cargo_data[ 1 ])
			if not CargoConfig then continue end

			local Thumbnail = CargoConfig.GetThumbnailData(cargo_data)

			local imgpnl
			if Thumbnail then

				imgpnl = vgui.Create("DImage", itm)
				local img = zclib.Snapshoter.Get(Thumbnail, imgpnl)
				imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
			else
				// Check if some icon was provided so we use that instead
				if CargoConfig.GetIcon then

					imgpnl = vgui.Create("DPanel", itm)
					imgpnl.Paint = function(s, w, h)
						surface.SetDrawColor(color_white)
						surface.SetMaterial(CargoConfig.GetIcon)
						surface.DrawTexturedRect(0, 0, w, h)
					end
				end
			end
			imgpnl:SetSize(Size * zclib.wM, Size * zclib.hM)
			imgpnl:Dock(LEFT)

			local cargo_name = CargoConfig.GetName(cargo_data)
			local infopnl = vgui.Create("DPanel", itm)
			infopnl:SetSize(130 * zclib.wM, 80 * zclib.hM)
			infopnl:Dock(FILL)
			infopnl.Paint = function(s, w, h) draw.SimpleText(cargo_name, zclib.GetFont("zclib_font_medium"), 5 * zclib.wM, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end
	end)
end
net.Receive("zgo2.NPC.RequestDropZone", function(len,ply)
    zclib.Debug_Net("zgo2.NPC.RequestDropZone", len)

    local NPC = net.ReadEntity()
	if not IsValid(NPC) then return end
	local ZoneID = net.ReadUInt(32) or 0
	local time = net.ReadUInt(32)

	local entry = zclib.Zone.GetEntry("zgo2_drop_zone")
    if entry == nil then return end

    local zonelist = entry.GetData()
    if zonelist == nil then return end

    local zoneData = zonelist[ZoneID]
    if zoneData == nil then return end

	LocalPlayer():EmitSound("ambient/alarms/warningbell1.wav")

	local RemovalTime = CurTime() + time
	zclib.Hook.Remove("HUDPaint", "zgo2.NPC.RequestDropZone")
	zclib.Hook.Add("HUDPaint", "zgo2.NPC.RequestDropZone", function()

		local asize = Vector(zoneData.size.x,zoneData.size.y,entry.BaseHeight + (entry.ExtraHeight or 200))
		cam.Start3D()
			render.DrawWireframeBox(zoneData.pos +  Vector(0,0,entry.BaseHeight), angle_zero, vector_origin, asize, zclib.colors["green01"], false)
		cam.End3D()

		local pos2d = (zoneData.pos + (zoneData.size / 2) + Vector(0, 0, entry.BaseHeight or 200)):ToScreen()
		draw.SimpleText(string.FormattedTime(RemovalTime - CurTime(), "%02i:%02i"), zclib.GetFont("zclib_font_medium"), pos2d.x, pos2d.y + 30, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if CurTime() > RemovalTime then
			zclib.Hook.Remove("HUDPaint", "zgo2.NPC.RequestDropZone")
		end
	end)

	if IsValid(NPCWindow) then NPCWindow:Remove() end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/npc/sh_dropzone.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.DropZone = zgo2.DropZone or {}
zgo2.DropZone.List = zgo2.DropZone.List or {}

// Package Drop System
/*

	The player need to deliver the weed to the specified location and the Package need to idle at the location for 60 seconds or so

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if SERVER then
    file.CreateDir("zgo2")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

    concommand.Add("zgo2_DropZone_remove", function(ply, cmd, args)
        if zclib.Player.IsAdmin(ply) then
            zclib.Zone.Remove("zgo2_drop_zone")
			zclib.Notify(ply, "Removed all dropzones for " .. string.lower(game.GetMap()) .. "!", 0)
        end
    end)
end

zclib.Zone.Setup("zgo2_drop_zone",{
    script = "Zero´s GrowOP 2",

    // The path of the save file
    path =  "zgo2/" .. string.lower(game.GetMap()) .. "_dropzones" .. ".txt",

    // Return the var we store the data in
    GetData = function() return zgo2.DropZone.List end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

    // Gets called when the zone data loads
    Load = function(data)
        zgo2.DropZone.List = data
        zgo2.Print("Updated DropZones!")
    end,

    // Gets called when the zone data gets removed
    Remove = function()
        zgo2.DropZone.List = {}
    end,

    // The name of the toolgun lua file
    ToolName = "zgo2_dropzone",
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

    // Draw the name of the zone in the pewview
    DrawZone = function(zoneID, zoneData)
        draw.SimpleText("DropZone", zclib.GetFont("zclib_font_medium"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end,

    // Gets called when a zone is about to get removed
    //OnZoneRemoved = function(zone_id, zone_data) end,

    // If set then the zones will snap
    //SnapSize = 10,

    // The default height of the zone
    BaseHeight = 50,

    // Overwrites how much extra height will be added when drawing the Zone Box
    ExtraHeight = 25,

    // If set then the drawn zones will be filled
    FillZone = true,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	// Makes the zones visible through the map
	WriteZ = false,
})

// If the provided position is inside one of the zones then we return true
function zgo2.DropZone.Overlap(pos)
    return zclib.Zone.CheckAll("zgo2_drop_zone",pos)
end

if CLIENT then
    // Highlights the problem zone
    function zgo2.DropZone.HighlightZone(zoneid)
        zclib.Zone.DrawSingle("zgo2_drop_zone",zoneid)
    end
end

/*
	Returns the first zone which is not in use currently by a player
*/
function zgo2.DropZone.GetFree()
	local list = {}
	for k,v in pairs(zgo2.DropZone.List) do
		if not IsValid(v.User) then
			table.insert(list,k)
		end
	end
	return list[math.random(#list)]
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/npc/sh_npc.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.NPC = zgo2.NPC or {}
zgo2.NPC.List = zgo2.NPC.List or {}

/*
	Check if the player is allowed to buy this bong
*/
function zgo2.NPC.CanBuyBong(ply,id)
	local BongData = zgo2.Bong.GetData(id)
	if not BongData then return end

	local CanBuy = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// Does the player have the correct job to buy this item?
	if BongData.jobs and table.Count(BongData.jobs) > 0 and not BongData.jobs[zclib.Player.GetJob(ply)] then
		CanBuy = false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// Does the player have the correct rank to buy this item?
	if BongData.ranks and table.Count(BongData.ranks) > 0 and not zclib.Player.RankCheck(ply, BongData.ranks) then
		CanBuy = false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	return CanBuy
end

/*
	Checks if the players is customer
*/
function zgo2.NPC.IsCustomer(ply)
	local job = zclib.Player.GetJob(ply)
	local CorrectJob = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if zgo2.config.NPC.jobs and table.Count(zgo2.config.NPC.jobs) > 0 and zgo2.config.NPC.jobs[ job ] ~= true then
		CorrectJob = false
	end

	return CorrectJob
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
]=])
A("addons/gms_zero_weed/lua/","zgo2/packer/cl_packer.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Packer = zgo2.Packer or {}
zgo2.Packer.List = zgo2.Packer.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*

	Packers are used to clip dried weedbranches in to single flowers

*/

function zgo2.Packer.Initialize(Packer)

	timer.Simple(1, function()
		if IsValid(Packer) then
			Packer.m_Initialized = true
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zgo2.Packer.OnRemove(Packer)
	Packer:StopSound("zgo2_grind_empty")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if IsValid(Packer.ActiveWeedBranch) then
		Packer.ActiveWeedBranch:Remove()
	end
end

/*
	Draw ui stuff
*/
local vec,ang = Vector(17.2,0,24.8),Angle(0,90,90)
function zgo2.Packer.OnDraw(Packer)
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Packer:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	if Packer:GetPoseParameter("p_fill") >= 0.8 then
		cam.Start3D2D(Packer:LocalToWorld(vec), Packer:LocalToWorldAngles(ang), 0.1)
			local PlantData = zgo2.Plant.GetData(Packer:GetWeedID())
			if PlantData then
				zgo2.util.DrawBar(300,30,zclib.Materials.Get("zgo2_icon_weed"), zgo2.colors[ "green01" ],0, -45, math.Clamp((1 / zgo2.config.Packer.Capacity) * Packer:GetWeedAmount(),0,1))
				draw.SimpleText(PlantData.name, zclib.GetFont("zclib_world_font_mediumsmall"), 0,  -31,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

			if Packer:GetProgress() <= 0 then
				local hover = Packer:OnDrop(LocalPlayer()) and zclib.colors[ "orange01" ] or color_white
				draw.RoundedBox(0, -100, 10, 200, 60, zclib.colors[ "black_a200" ])
				zclib.util.DrawOutlinedBox(-100, 10, 200, 60, 4, hover)
				draw.SimpleText(zgo2.language[ "Drop" ], zclib.GetFont("zclib_world_font_medium"), 0, 40, hover, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		cam.End3D2D()
	end
end

/*
	Adds the Packer to the list
*/
function zgo2.Packer.OnThink(Packer)
	if zgo2.Packer.List[Packer] == nil then
		zgo2.Packer.List[Packer] = true
	end

	if zgo2.Plant.UpdateMaterials[ Packer ] == nil then
		zgo2.Plant.UpdateMaterials[ Packer ] = true
	end

	Packer.SmoothFill = Lerp(FrameTime() * 15,Packer.SmoothFill or 0,Packer:GetWeedAmount() > 0 and 1 or 0)
	Packer:SetPoseParameter("p_fill",Packer.SmoothFill)

	Packer.SmoothClose = Lerp(FrameTime() * 2,Packer.SmoothClose or 0,Packer:GetWeedAmount() >= zgo2.config.Packer.Capacity and 1 or 0)
	Packer:SetPoseParameter("p_close",math.Clamp(Packer.SmoothClose,0,1))

	local prog = (1 / 100) * Packer:GetProgress()
	Packer.SmoothProg = Lerp(FrameTime() * 2,Packer.SmoothProg or 0,prog)
	Packer:SetPoseParameter("p_press",math.Clamp(Packer.SmoothProg,0,1))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	local LastProg = Packer.LastProg or 0
	local DiffProg = math.abs(Packer.SmoothProg - LastProg)

	zclib.util.LoopedSound(Packer, "zgo2_press_weed", DiffProg > 0.0001 and Packer:GetWeedAmount() > 0)

	if not Packer.NextProgCheck or (Packer.NextProgCheck > CurTime()) then
		Packer.LastProg = Packer.SmoothProg
		Packer.NextProgCheck = CurTime() + 0.2
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/palette/cl_palette.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

if not CLIENT then return end
zgo2 = zgo2 or {}
zgo2.Palette = zgo2.Palette or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

net.Receive("zgo2_Palette_Update", function(len)
    zclib.Debug_Net("zgo2_Palette_Update", len)
    local Palette = net.ReadEntity()
	local Count = net.ReadUInt(32)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	if Palette and IsValid(Palette) and Palette:IsValid() then
		Palette.WeedList = {}
		for i=1,Count do
			Palette.WeedList[i] = net.ReadUInt(32)
		end

	    Palette.UpdateClientProps = true
	end
end)

function zgo2.Palette.Initialize(Palette)
    Palette.WeedList = {}

    Palette.Count_Y = 0
    Palette.Count_X = 0
    Palette.Count_Z = 0

    Palette.UpdateClientProps = false

    Palette.Money = zclib.Money.Display(0)
end

function zgo2.Palette.OnRemove(Palette)
    zgo2.Palette.RemoveClientModels(Palette)
end

function zgo2.Palette.Think(Palette)
    if zclib.util.InDistance(LocalPlayer():GetPos(), Palette:GetPos(), 1500) then
        if Palette.UpdateClientProps == true then
            zgo2.Palette.UpdateClientProps(Palette)
            Palette.UpdateClientProps = false
        end

		// TODO Ask the server about the current connected entities from this Palette
		// Verify first if this issue even exist where you dont get the palette info just because you are on a diffrent part of the map or joined on a later time
    else
        zgo2.Palette.RemoveClientModels(Palette)
        Palette.UpdateClientProps = true
    end
end

function zgo2.Palette.UpdateClientProps(Palette)
    zgo2.Palette.RemoveClientModels(Palette)

    Palette.ClientProps = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

    for k, weedid in pairs(Palette.WeedList) do
        if not IsValid(Palette) then continue end
        if k == nil then continue end
        if weedid == nil then continue end
        zgo2.Palette.CreateClientProp(Palette, k, weedid)
    end
end

function zgo2.Palette.CreateClientProp(Palette, id, WeedID)

	local WeedData = zgo2.Plant.GetData(WeedID)

	if not WeedData then return end

    local pos = Palette:GetPos() - Palette:GetRight() * 16 - Palette:GetForward() * 51 + Palette:GetUp() * 18
    local ang = Palette:GetAngles()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if Palette.Count_X >= 3 then
        Palette.Count_X = 1
        Palette.Count_Y = Palette.Count_Y + 1
    else
        Palette.Count_X = Palette.Count_X + 1
    end

    if Palette.Count_Y >= 2 then
        Palette.Count_Y = 0
        Palette.Count_Z = Palette.Count_Z + 1
    end

    pos = pos + Palette:GetForward() * 25 * Palette.Count_X
    pos = pos + Palette:GetRight() * 34 * Palette.Count_Y
    pos = pos + Palette:GetUp() * 12 * Palette.Count_Z

	local Weedblock = ClientsideModel("models/zerochain/props_growop2/zgo2_weedblock.mdl")
	if not IsValid(Weedblock) then return end
	Weedblock:Spawn()
    Weedblock:SetAngles(ang)
    Weedblock:SetPos(pos)
	//Weedblock:SetModelScale(0.9,0.001)
    Weedblock:SetParent(Palette)

	Weedblock.WeedID = WeedID

	// Creates / Updates the plants lua materials
	zgo2.Plant.UpdateMaterial(Weedblock,WeedData,nil,true)

    Palette.ClientProps[id] = Weedblock
end

function zgo2.Palette.RemoveClientModels(Palette)
    Palette.Count_Y = 0
    Palette.Count_X = 0
    Palette.Count_Z = 0

    // SUNSET PERF 22/12/2026 : rien a retirer = pas de table neuve
    if Palette.ClientProps and next(Palette.ClientProps) == nil then return end

    if Palette.ClientProps then
        for k, v in pairs(Palette.ClientProps) do
            if IsValid(v) then
                v:Remove()
            end
        end
    end

    Palette.ClientProps = {}
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/cl_plant.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

// Stores  all the plants
zgo2.Plant.List = zgo2.Plant.List or {}

// Stores a list of all objects which weed material should be updated
zgo2.Plant.UpdateMaterials = zgo2.Plant.UpdateMaterials or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	The Weed plant is the core element of the game and it can have a lot of diffrent stats

*/
function zgo2.Plant.Initialize(Plant)
	Plant:DestroyShadow()

	timer.Simple(0.5, function()
		if IsValid(Plant) then
			Plant.m_Initialized = true
		end
	end)
end

function zgo2.Plant.OnDraw(Plant)
	if not Plant.m_Initialized then return end
	Plant:DrawModel()

	if not LocalPlayer().zgo2_Initialized then return end
	// SUNSET PERF 22/12/2026 : reglage teste avant la distance (2 Vector par plante et par image pour rien quand il est coupe)
	if not zclib.Convar.GetBool("zgo2_cl_smoothgrow") then return end
	if zclib.util.InDistance(Plant:GetPos(), LocalPlayer():GetPos(), 1000) == false then return end

	Plant.LastProgress = Lerp(FrameTime() * 0.5,Plant.LastProgress or 0,Plant:GetGrowProgress())
	zgo2.Plant.UpdateModel(Plant)
end

function zgo2.Plant.OnThink(Plant)

	if not LocalPlayer().zgo2_Initialized then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	if zgo2.Plant.List[Plant] == nil then
		zgo2.Plant.List[Plant] = true
	end

	if zgo2.Plant.UpdateMaterials[Plant] == nil then
		zgo2.Plant.UpdateMaterials[Plant] = true
	end

	if not zclib.Convar.GetBool("zgo2_cl_smoothgrow") then
		local g_progress = Plant:GetGrowProgress()
		if g_progress ~= Plant.LastProgress then
			Plant.LastProgress = g_progress
			zgo2.Plant.UpdateModel(Plant)
		end
	end
end

function zgo2.Plant.OnRemove(Plant)
	if Plant.SmokeEmitter and Plant.SmokeEmitter:IsValid() then
		Plant.SmokeEmitter:Finish()
		Plant.SmokeEmitter = nil
	end
end

local DriedMDLs = {
	[ "models/zerochain/props_growop2/zgo2_jar.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_weedseeds.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_weedcruncher.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_weedpacker.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_weedblock.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_doobytable.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_baggy.mdl" ] = true,

	[ "models/zerochain/props_growop2/zgo2_mixerbowl.mdl" ] = true,
	[ "models/zerochain/props_growop2/zgo2_mixer.mdl" ] = true,
}
for k,v in pairs(zgo2.config.Edibles) do DriedMDLs[v.edible_model] = true end
function zgo2.Plant.IsDried(ent)
	if ent.Dried then return ent.Dried end
	if ent.GetIsDried then return ent:GetIsDried() end
	return DriedMDLs[ent:GetModel()] == true
end

function zgo2.Plant.GetWeedID(ent)
	if ent.GetPlantID then return ent:GetPlantID() end
	if ent.GetWeedID then return ent:GetWeedID() end
	if IsValid(ent.Plant) then return ent.Plant:GetPlantID() end
	if ent.WeedID then return ent.WeedID end
	return 0
end

-- SUNSET PERF 29/10/2026 : capture du 28/10 (~90 joueurs) : zgo2_plant_draw 268 Ko/s, zgo2_plant_logic 265 Ko/s.
-- zclib.util.IsInsideViewCone cree 5 Vector par appel, plus EyePos/EyeAngles a chaque plante.
-- Meme calcul ici avec les memes operations du moteur (Set/Sub/Dot/Mul/Length, en float) sur des
-- Vector reutilises, et l'oeil lu une fois par image (il ne bouge pas pendant la boucle).
local vConeA, vConeB = Vector(), Vector()
local function InsideViewCone(pos, eyepos, dir, view_distance, cone_rad)
	vConeA:Set(pos)
	vConeA:Sub(eyepos)
	local cone_dist = vConeA:Dot(dir)
	local cone_radius = (cone_dist / view_distance) * cone_rad
	vConeB:Set(dir)
	vConeB:Mul(cone_dist)
	vConeA:Sub(vConeB)
	return vConeA:Length() < cone_radius
end

-- SUNSET PERF 22/12/2026 : 10 passages par seconde au lieu d'un par image (ne fait que poser des textures)
local fNextScan = 0
function zgo2.Plant.PreDraw()
	local fNow = RealTime()
	if fNow < fNextScan then return end
	if not LocalPlayer().zgo2_Initialized then return end
	fNextScan = fNow + 0.1
	local vEye, vDir
    for ent,_ in pairs(zgo2.Plant.UpdateMaterials) do
        if not IsValid(ent) then
			-- SUNSET PERF 24/09/2026 : retire les entites supprimees (la liste n'etait jamais videe)
			zgo2.Plant.UpdateMaterials[ent] = nil
			continue
		end

		-- SUNSET PERF 24/09/2026 : entite hors PVS retiree de la liste, son ENT:Think la remet a son retour
		if ent:IsDormant() then
			ent.UpdatedPlant_material = nil
			zgo2.Plant.UpdateMaterials[ent] = nil
			continue
		end

		if not ent.m_Initialized then continue end

        // If we cant see the Plant then skip
		if not vEye then vEye, vDir = EyePos(), EyeAngles():Forward() end
        if InsideViewCone(ent:GetPos(),vEye,vDir,1000,2000) == false then
			ent.UpdatedPlant_material = nil
            continue
        end

		if ent.UpdatedPlant_material == nil then

			// Check if the weed entity is dried
			local IsDried = zgo2.Plant.IsDried(ent)

			// Get the weed entities weed id
			local PlantData = zgo2.Plant.GetData(zgo2.Plant.GetWeedID(ent))
			if not PlantData then continue end

			// Creates / Updates the plants lua materials
			zgo2.Plant.UpdateMaterial(ent,PlantData,nil,IsDried)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

			ent.UpdatedPlant_material = true
		end
    end
end
zclib.Hook.Remove("PreDrawHUD", "zgo2_plant_draw")
zclib.Hook.Add("PreDrawHUD", "zgo2_plant_draw", zgo2.Plant.PreDraw)

/*
	Handels the jiggle logic
*/
function zgo2.Plant.Jiggle(ent)
	ent.JiggleStrength = math.Clamp((ent.JiggleStrength or 0) - (0.6 * FrameTime()),0,9999)

	local stre = ent.JiggleStrength

	-- SUNSET PERF 24/09/2026 : au repos l'angle nul est deja applique, pas de ManipulateBoneAngles a chaque frame
	if stre == 0 then
		if ent.zgo2_JiggleAtRest then return end
		ent.zgo2_JiggleAtRest = true
	else
		ent.zgo2_JiggleAtRest = nil
	end

	local limit = 2

	local deg = limit * stre
	local speed = math.sin(20 * stre)

	/*
	TODO This would try to get the direction from the object that collided with the plant and calculates how the plant needs to jiggle
	if ent.JiggleDirection == nil then ent.JiggleDirection = Vector(0,0,0) end
	local ang = ent.JiggleDirection:Angle()
	ang = ent:WorldToLocalAngles(ang)
	ang = Angle(math.Clamp(ang.p * stre,-limit,limit),math.Clamp(ang.y * stre,-limit,limit),math.Clamp(ang.r * stre,-limit,limit))

	ent:ManipulateBoneAngles( 0, ang * speed )
	*/

	ent:ManipulateBoneAngles(0, Angle(deg * speed, deg * speed, deg * speed))
end

function zgo2.Plant.Logic()
	local vEye, vDir, vLP
    for ent,_ in pairs(zgo2.Plant.List) do
        if not IsValid(ent) then
			-- SUNSET PERF 24/09/2026 : retire les plantes supprimees (la liste n'etait jamais videe)
			zgo2.Plant.List[ent] = nil
			continue
		end

		-- SUNSET PERF 24/09/2026 : plante hors PVS retiree (comme au-dela de 1000 u : fumee arretee), zgo2.Plant.OnThink la remet a son retour
		if ent:IsDormant() then
			if ent.SmokeEmitter and ent.SmokeEmitter:IsValid() then
				ent.SmokeEmitter:Finish()
				ent.SmokeEmitter = nil
			end
			ent.UpdatedPlant_model = nil
			zgo2.Plant.List[ent] = nil
			continue
		end

		if not ent.m_Initialized then continue end

		-- SUNSET PERF 29/10/2026 : position de la plante lue une fois (fumee + champ de vision), joueur et oeil une fois par image
		local vPos = ent:GetPos()
		if not vEye then vEye, vDir, vLP = EyePos(), EyeAngles():Forward(), LocalPlayer():GetPos() end

		// Handels the skank effect
		zgo2.Plant.Skank(ent, vPos, vLP)

        // If we cant see the Plant then skip
        if InsideViewCone(vPos,vEye,vDir,1000,2000) == false then
			ent.UpdatedPlant_model = nil
            continue
        end

		if ent.UpdatedPlant_model == nil then

			// Creates / Updates the plants model
			zgo2.Plant.UpdateModel(ent)

			ent.UpdatedPlant_model = true
		end

		// Handels the jiggle logic
		zgo2.Plant.Jiggle(ent)
    end
end
zclib.Hook.Remove("Think", "zgo2_plant_logic")
zclib.Hook.Add("Think", "zgo2_plant_logic", zgo2.Plant.Logic)

local vec01 = Vector(0, 0, 25)
local vec02  = Vector(0, 0, 5)
-- SUNSET PERF 29/10/2026 : vPos / vLP fournis par zgo2.Plant.Logic, sinon lus ici comme avant
function zgo2.Plant.Skank(Plant, vPos, vLP)

	if zclib.util.InDistance(vPos or Plant:GetPos(), vLP or LocalPlayer():GetPos(), 1000) == false or not zclib.Convar.GetBool("zgo2_cl_drawskank") then
		if Plant.SmokeEmitter and Plant.SmokeEmitter:IsValid() then
			Plant.SmokeEmitter:Finish()
			Plant.SmokeEmitter = nil
		end
		return
	end

	local WeedID = Plant:GetPlantID()
	local PlantData = zgo2.Plant.GetData(WeedID)
	if not PlantData then return end

	-- SUNSET PERF 29/10/2026 : croissance et delai testes avant la position (4 Vector), qui ne servait qu'a l'emission
	local GrowProgress = Plant:GetGrowProgress()
	if GrowProgress < zgo2.Plant.GetGrowTime(WeedID,Plant) then return end

	if Plant.NextSmokeEmit and CurTime() < Plant.NextSmokeEmit then return end

	local _,height = zgo2.Plant.GetFinalSize(Plant,PlantData)

	local pos = Plant:LocalToWorld((Plant:OBBCenter() - vec01) * height)

	Plant.NextSmokeEmit = CurTime() + math.Rand(0.7,1)

	if not Plant.SmokeEmitter or not Plant.SmokeEmitter:IsValid() then Plant.SmokeEmitter = ParticleEmitter( pos , false ) end

	local col = zgo2.Plant.GetColor(WeedID)

	local h = ColorToHSV(col)
	col = HSVToColor(h,0.5,1)

	local PotScale = 1
	if IsValid(Plant:GetParent()) then PotScale = Plant:GetParent():GetModelScale() end
	local scale = (PlantData.style.scale * PotScale)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local particle = Plant.SmokeEmitter:Add("zerochain/zgo2/particle/skankcloud", pos)
	particle:SetVelocity(Plant:GetUp() * 15)
	particle:SetAngles(Angle(math.random(0, 360), math.random(0, 360), math.random(0, 360)))
	particle:SetDieTime(math.random(2, 9))
	particle:SetStartAlpha(50)
	particle:SetEndAlpha(0)
	particle:SetStartSize(math.random(15, 25) * scale)
	particle:SetEndSize(math.random(45, 50) * scale)
	particle:SetColor(col.r, col.g, col.b)
	particle:SetGravity(vec02)
	particle:SetAirResistance(55)
end
]=])

