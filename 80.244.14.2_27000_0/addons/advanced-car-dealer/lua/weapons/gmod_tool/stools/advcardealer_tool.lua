-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/weapons/gmod_tool/stools/advcardealer_tool.lua
local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Category = "Advanced Car Dealer"
TOOL.Name = "Advanced Car Dealer Tool"

if CLIENT then
	TOOL.Information = {
		{ name = "left" },
		{ name = "right" },
		{ name = "reload" },
		{ name = "reload_use", icon2 = "gui/e.png" },
		{ name = "use" }
	}
	language.Add( "tool.advcardealer_tool.name", "Advanced Car Dealer" )
	language.Add( "tool.advcardealer_tool.desc", "Configuration tool" )

	language.Add( "tool.advcardealer_tool.left", "Left click to place entity" )
	language.Add( "tool.advcardealer_tool.right", "Right click to remove entity" )
	language.Add( "tool.advcardealer_tool.use", "Rotate" )
	language.Add( "tool.advcardealer_tool.reload", "Next tool" )
	language.Add( "tool.advcardealer_tool.reload_use", "Previous tool" )
end

--[[---------------------------------------------------------
	CREATE THE DATATABLES
-----------------------------------------------------------]]
function SWEP:SetupDataTables()
	self:NetworkVar( "Int", 0, "SelectedTool" )
end

--[[---------------------------------------------------------
	CHECK IF THE PLAYER IS ALLOWED TO USE THE TOOLGUN
-----------------------------------------------------------]]
local function CheckAdmin( ply )
	if SERVER and not CFG().AdminUserGroups[ ply:GetUserGroup() ] then
		AdvCarDealer:ChatMessage( "You're not admin.", ply )
	end
	return CFG().AdminUserGroups[ ply:GetUserGroup() ]
end

--[[---------------------------------------------------------
	LOAD IN tTools EVERY TOOL OF THE SCRIPT
-----------------------------------------------------------]]
local tTools = {}
local function LoadTools()
	local directories = {
		"advancedcardealer/tools/",
		"acd-dlc-a/tools/",
	}

	for _, dir in pairs( directories or {} ) do
		local tFiles = file.Find( dir .. "*.lua", "LUA" )

		for _, sFile in pairs( tFiles ) do
			if not file.Exists( dir .. sFile, "LUA" ) then continue end

			if SERVER then
				AddCSLuaFile( dir .. sFile )
			end
			
			local iIndex = table.insert( tTools, 1, include( dir .. sFile ) )
			local tTableResult = tTools[ iIndex ]
			function tTableResult:NetMessage( sName, tTable )
				net.Start( "AdvCarDealer.EditConfig" )
					net.WriteString( sName )
					if tTable and istable( tTable ) then
						net.WriteTable( tTable )
					end
				net.SendToServer()
			end
		end
	end 
end

LoadTools()

if SERVER then 
	hook.Add( "PlayerInitialSpawn", "PlayerInitialSpawn.AdvCarDealer.Tool", LoadTools ) 
elseif CLIENT then 
	hook.Add( "Initialize", "Initialize.AdvCarDealer.Tool", LoadTools ) 
end 
--[[---------------------------------------------------------
	RELOAD THE TOOLS BY CALLING THIS HOOK
-----------------------------------------------------------]]
hook.Add( "AdvancedCarDealer.ReloadToolgun", "AdvancedCarDealer.ReloadToolgun.Toolgun", function()
	tTools = {}
	LoadTools()
end )

--[[---------------------------------------------------------
	HOOKS AND FUNCTIONS THAT CAN BE CALLED BY
	EACH TOOL
-----------------------------------------------------------]]
-- Call OnNetReceived once a net EditConfig is received with the tool.
if SERVER then
	util.AddNetworkString( "AdvCarDealer.EditConfig" )
end

net.Receive( "AdvCarDealer.EditConfig", function( len, pPlayer )
	if not CheckAdmin( pPlayer ) then return end
	if not IsValid( pPlayer:GetActiveWeapon() ) or not pPlayer:GetActiveWeapon().GetSelectedTool or not isnumber( pPlayer:GetActiveWeapon():GetSelectedTool() ) then return end

	local iTool = pPlayer:GetActiveWeapon():GetSelectedTool()
	local tTool = tTools[ iTool or -1 ] or {}
	if istable( tTool ) and tTool.OnNetReceived and isfunction( tTool.OnNetReceived ) then
		tTool:OnNetReceived( net.ReadString(), net.ReadTable() )
	end
end )

-- In this table will be saved every clientside entities spawned by each tool.
local tEntities = {}

function TOOL:LeftClick()
	if not CheckAdmin( self:GetOwner() ) then return end
	
	if ( self.nextLeftClick or 0 ) >= CurTime() then return end
	self.nextLeftClick = CurTime() + 0.5 

	local iTool = self:GetSelectedTool()
	local tTool = tTools[ iTool or -1 ] or {}
	if istable( tTool ) and tTool.OnLeftClick and isfunction( tTool.OnLeftClick ) then
		tTool:OnLeftClick( tEntities )
	end
end

function TOOL:RightClick()
	if not CheckAdmin( self:GetOwner() ) then return end

	if ( self.nextRightClick or 0 ) >= CurTime() then return end
	self.nextRightClick = CurTime() + 0.5

	local iTool = self:GetSelectedTool()
	local tTool = tTools[ iTool or -1 ] or {}
	if istable( tTool ) and tTool.OnRightClick and isfunction( tTool.OnRightClick ) then
		tTool:OnRightClick( tEntities )
	end
end

function TOOL:NextToolFunction( iAdd )
	if not CheckAdmin( self:GetOwner() ) then return end

	-- Remove old entities
	for _, eEntity in pairs( tEntities or {} ) do 
		if IsValid( eEntity ) then
			eEntity:Remove()
		end
	end 

	local fCurrentTool = self:GetSelectedTool() or 0

	local tTool = tTools[ fCurrentTool or -1 ] or {}
	if istable( tTool ) and tTool.OnDeselect and isfunction( tTool.OnDeselect ) then
		tTool:OnDeselect( tEntities )
	end

	if ( fCurrentTool + iAdd > #tTools ) then 
		fCurrentTool = 1 
	elseif 
		( fCurrentTool + iAdd < 1 ) then fCurrentTool = #tTools 
	else
		fCurrentTool = fCurrentTool + iAdd
	end
	
	if SERVER then
		self:SetSelectedTool( fCurrentTool )
	end

	local tTool = tTools[ fCurrentTool or -1 ] or {}
	if istable( tTool ) and tTool.OnSelect and isfunction( tTool.OnSelect ) then
		tTool:OnSelect( tEntities )
	end
end

function TOOL:Reload( tr )
	if not CheckAdmin( self:GetOwner() ) then return end

	if ( self.nextReloadClick or 0 ) >= CurTime() then return end
	self.nextReloadClick = CurTime() + 0.1 

	if ( self:GetOwner():KeyDown( IN_USE ) ) then 
		self:NextToolFunction( -1 ) 
	else
		self:NextToolFunction( 1 )
	end

	self:GetWeapon():EmitSound( "weapons/pistol/pistol_empty.wav", 100, math.random( 50, 150 ) )
	return false
end

function TOOL:Deploy()
	if SERVER then 
		self:SetSelectedTool( 0 )
	end
end

function TOOL:Holster()
	if not CheckAdmin( self:GetOwner() ) then return end

	-- Remove old entities
	for _, eEntity in pairs( tEntities or {} ) do 
		if IsValid( eEntity ) then
			eEntity:Remove()
		end
	end 

	local iTool = self:GetSelectedTool()
	local tTool = tTools[ iTool or -1 ] or {}
	if istable( tTool ) and tTool.OnDeselect and isfunction( tTool.OnDeselect ) then
		tTool:OnDeselect( tEntities )
	end
end

function TOOL:GetSelectedTool()
	return self:GetWeapon():GetSelectedTool()
end

function TOOL:SetSelectedTool( xArg )
	return self:GetWeapon():SetSelectedTool( xArg )
end

function TOOL:Think()
	for _, eEntity in pairs( tEntities or {} ) do 
		if eEntity.FollowTool then
			if input.IsKeyDown( KEY_E ) then
				eEntity.AngleAdded = ( eEntity.AngleAdded or 0 ) + 1
			end 

			local tTrace = LocalPlayer():GetEyeTrace()

			eEntity:SetPos( tTrace.HitPos )
			eEntity:SetAngles( tTrace.HitNormal:Angle() + Angle( 90, 0, 0 ) + Angle( 0, eEntity.AngleAdded or 0, 0 ) )
		end
	end 

	local iTool = self:GetSelectedTool()
	local tTool = tTools[ iTool or -1 ] or {}
	if istable( tTool ) and tTool.Think and isfunction( tTool.Think ) then
		tTool:Think( tEntities )
	end
end

if SERVER then return end

function TOOL:DrawHUD()
	local iTool = self:GetSelectedTool()
	local tTool = tTools[ iTool or -1 ] or {}
	if istable( tTool ) and tTool.DrawHUD and isfunction( tTool.DrawHUD ) then
		tTool:DrawHUD( tEntities )
	end
end

local mGradient = Material( "vgui/gradient-d" )

function TOOL:DrawToolScreen( iWide, iHeight )
	draw.RoundedBox( 0, 0, 0, iWide, iHeight, config( "vgui.color.black_rhard" ) )

	surface.SetDrawColor( ColorAlpha( config( "vgui.color.primary" ), 50 ) )
	surface.SetMaterial( mGradient )
	surface.DrawTexturedRect( 0, iHeight / 2, iWide, iHeight )

	local sText = ( (self:GetSelectedTool() or 0) == 0 and "Press +R to start" ) or ( tTools[ self:GetSelectedTool() ] and tTools[ self:GetSelectedTool() ].Name ) or "Unknown"
	local iTextSize = 80 

	local iTextWide = iWide - 10

	surface.SetFont( font( "Rajdhani Bold", iTextSize ) )
    local text_x, text_y = surface.GetTextSize( sText )
    while iTextWide < text_x do
        iTextSize = iTextSize - 1

        surface.SetFont( font( "Rajdhani Bold", iTextSize ) )
        text_x, text_y = surface.GetTextSize( sText )
    end

	draw.SimpleText( sText, font( "Rajdhani Bold", iTextSize ), iWide / 2 , iHeight / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

