-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/advancedcardealer/tools/usermanagement.lua
local TOOL = {}

local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Name = "USER MANAGEMENT"

local OpenAdminMenu

if CLIENT then

	local dAdminMainFrame
	function OpenAdminMenu()
		dAdminMainFrame = vgui.Create( "KVS.Frame" )
		dAdminMainFrame:SetDraggable( false )
		dAdminMainFrame:SetSize( 500, 330 )
		dAdminMainFrame:Center()
		dAdminMainFrame:SetFont("Montserrat")
		dAdminMainFrame:SetTitle( "Administration" )
		dAdminMainFrame:SetSubTitle( "User management" )
		dAdminMainFrame:SetFrameIcon( font("FAS", 15, "extended"), 0xf494, color_white )
		dAdminMainFrame:MakePopup()
		
		local dContentPanel = vgui.Create( "KVS.ScrollPanel", dAdminMainFrame )
		dContentPanel:Dock( FILL )

		dAdminMainFrame.dContentPanel = dContentPanel

		local dSteamIDLabel = vgui.Create( "DLabel", dContentPanel )
		dSteamIDLabel:Dock( TOP )
		dSteamIDLabel:DockMargin( 5, 0, 5, 0 )
		dSteamIDLabel:SetContentAlignment( 4 )
		dSteamIDLabel:SetFont( font( "Montserrat", 25 ) )
		dSteamIDLabel:SetText( "SteamID of the player :" )
		dSteamIDLabel:SetTall( 30 )
		dSteamIDLabel:SetWrap( true )
		dSteamIDLabel:SetTextColor( color_white )
		
		local dSteamIDEntry = vgui.Create( "KVS.Input", dContentPanel )
		dSteamIDEntry:Dock( TOP )
		dSteamIDEntry:DockMargin( 5, 5, 5, 0 )
		dSteamIDEntry:SetTall( 25 )
		dSteamIDEntry:SetNumeric( false )
		dSteamIDEntry:SetPlaceholderText( "SteamID..." )
		function dSteamIDEntry:OnEnter( sValue )
			net.Start( "AdvCarDealer.AskPlayerInformations" )
				net.WriteString( sValue )
			net.SendToServer()
		end

		local dButtonGeneral = vgui.Create( "KVS.Button", dContentPanel )
		dButtonGeneral:Dock( TOP )
		dButtonGeneral:DockMargin( 5, 5, 5, 0 )
		dButtonGeneral:SetFont( font( "Montserrat Bold", 20 ) )
		dButtonGeneral:SetTall( 25 )
		dButtonGeneral:SetText( "Search" )
		function dButtonGeneral:DoClick()
			net.Start( "AdvCarDealer.AskPlayerInformations" )
				net.WriteString( dSteamIDEntry:GetValue() )
			net.SendToServer()
		end
	end

	net.Receive( "AdvCarDealer.ReceivePlayerInformations", function()
		local tListInfos = net.ReadTable()
		local SteamID = net.ReadString()

		if IsValid( dAdminMainFrame ) and IsValid( dAdminMainFrame.dContentPanel ) then
			if IsValid( dAdminMainFrame.List ) then dAdminMainFrame.List:Remove() end

			local dCollapsibleVehicles = vgui.Create( "DCollapsibleCategory", dAdminMainFrame.dContentPanel )
			dCollapsibleVehicles:Dock( TOP )
			dCollapsibleVehicles:DockMargin( 5, 5, 5, 5 )
			dCollapsibleVehicles:SetExpanded( 1 )
			dCollapsibleVehicles:SetLabel( "List of vehicles" )

			local dListVehicles = vgui.Create( "DListView", dCollapsibleVehicles )
			dListVehicles:Dock( FILL )
			dListVehicles:SetMultiSelect( false )
			dListVehicles:AddColumn( "ID" )
			dListVehicles:AddColumn( "Name" )
			dListVehicles:AddColumn( "Class" )
			dListVehicles:AddColumn( "Color" )
			dListVehicles:AddColumn( "Underglow" )


			for _, tInfos in pairs( tListInfos ) do
				dListVehicles:AddLine( tInfos.id, ( AdvCarDealer.GetCarInformations( tInfos.vehicle ) and AdvCarDealer.GetCarInformations( tInfos.vehicle ).name ) or "Not available", tInfos.vehicle, tInfos.color, tInfos.underglow or "" )
			end

			dCollapsibleVehicles:SetContents( dListVehicles )

			function dListVehicles:OnRowRightClick( lineID, line )
				local menu = DermaMenu()
				menu:AddOption( "Remove", function() 
					dListVehicles:RemoveLine( lineID )
					net.Start( "AdvCarDealer.AdminRemoveVehicle" )
						net.WriteString( SteamID )
						net.WriteInt( tonumber( line:GetColumnText( 1 ) ), 32 )
					net.SendToServer()
				end )
				menu:Open()
			end

			dAdminMainFrame.List = dCollapsibleVehicles
		end
	end )

end

function TOOL:OnLeftClick( tEntities )
	if SERVER then return end
	
	OpenAdminMenu()
end


return TOOL
