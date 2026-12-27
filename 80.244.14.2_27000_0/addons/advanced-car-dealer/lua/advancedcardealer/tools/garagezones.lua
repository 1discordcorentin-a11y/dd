-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/advancedcardealer/tools/garagezones.lua
local TOOL = {}
local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Name = "GARAGE ZONES"

local tCubes = {}

--[[ 
	DRAW A CUBE
]]
local function CalculateCorners( max, min )
	local size = max - min 
	local x, y, z = size.x, size.y, size.z 
	return {
		max, 
		max - Vector(0,0,z),
		max - Vector(0,y,0),
		max - Vector(x,0,0),
		min + Vector(0,0,z),
		min + Vector(0,y,0),
		min + Vector(x,0,0),
		min
	}
end 

local function b_tonumber( bool )
	return (bool == true) and 1 or -1
end 

local function DrawCube( min, max )
	if not min or not max then return end

	local corners = CalculateCorners( max, min )
	local color = Color( 0, 255, 0 )

	cam.Start3D2D( max, Angle( 0, 0, 0 ), 1 ) 
		local x = ( b_tonumber( max.x < corners[4].x) * max:Distance(corners[4]) )
		local y = ( b_tonumber( max.y > corners[3].y) * max:Distance(corners[3]) )

		surface.SetDrawColor( Color(color.r, color.g, color.b, 100) )
		surface.DrawRect( 0, 0, x, y )
		surface.SetDrawColor( Color(color.r, color.g, color.b, 255) )
		surface.DrawOutlinedRect( 0, 0, x, y )
	cam.End3D2D()

	cam.Start3D2D( max, Angle( 0, 0, 90 ), 1 )
		local x = ( b_tonumber( max.x < corners[4].x ) * max:Distance(corners[4]) )
		local y = ( b_tonumber( max.z > corners[2].z ) * max:Distance(corners[2]) )

		surface.SetDrawColor( Color(color.r, color.g, color.b, 100) )
		surface.DrawRect( 0, 0, x, y )
		surface.SetDrawColor( Color(color.r, color.g, color.b, 255) )
		surface.DrawOutlinedRect( 0, 0, x, y )
	cam.End3D2D()

	cam.Start3D2D( max, Angle(90,0,0), 1 )
		local x = ( b_tonumber( max.z > corners[2].z) * max:Distance(corners[2]) )
		local y = ( b_tonumber( max.y > corners[3].y) * max:Distance(corners[3]) )

		surface.SetDrawColor( Color(color.r, color.g, color.b, 100) )
		surface.DrawRect( 0, 0, x, y )
		surface.SetDrawColor( Color(color.r, color.g, color.b, 255) )
		surface.DrawOutlinedRect( 0, 0, x, y )
	cam.End3D2D()

	cam.Start3D2D( min, Angle(0,0,0), 1 ) 
		local x = ( b_tonumber( min.x < corners[7].x) * min:Distance(corners[7]) )
		local y = ( b_tonumber( min.y > corners[6].y) * min:Distance(corners[6]) )

		surface.SetDrawColor( Color(color.r, color.g, color.b, 100) )
		surface.DrawRect( 0, 0, x, y )
		surface.SetDrawColor( Color(color.r, color.g, color.b, 255) )
		surface.DrawOutlinedRect( 0, 0, x, y )
	cam.End3D2D()

	cam.Start3D2D( min, Angle( 0, 0, 90 ), 1 ) 
		local x = ( b_tonumber( min.x < corners[7].x) * min:Distance(corners[7]) )
		local y = ( b_tonumber( min.z > corners[5].z) * min:Distance(corners[5]) )

		surface.SetDrawColor( Color(color.r, color.g, color.b, 100) )
		surface.DrawRect( 0, 0, x, y )
		surface.SetDrawColor( Color(color.r, color.g, color.b, 255) )
		surface.DrawOutlinedRect( 0, 0, x, y )
	cam.End3D2D()

	cam.Start3D2D( min, Angle(90,0,0), 1 ) 
		local x = ( b_tonumber( min.z > corners[5].z) * min:Distance(corners[5]) )
		local y = ( b_tonumber( min.y > corners[6].y) * min:Distance(corners[6]) )

		surface.SetDrawColor( Color(color.r, color.g, color.b, 100) )
		surface.DrawRect( 0, 0, x, y )
		surface.SetDrawColor( Color(color.r, color.g, color.b, 255) )
		surface.DrawOutlinedRect( 0, 0, x, y )
	cam.End3D2D()
end 

if CLIENT then
	hook.Add( "PostDrawOpaqueRenderables", "PostDrawOpaqueRenderables.ACD.Admintool", function()
		for _, tData in pairs( tCubes or {} ) do
			DrawCube( tData[1] or Vector(), tData[2] or Vector() )
		end
	end )
end 


-- CLIENT
function TOOL:OnSelect( tEntities )
    if SERVER then return end

    local Preview = ents.CreateClientProp()
	Preview:SetModel( "models/hunter/blocks/cube025x025x025.mdl" )
	Preview:SetRenderMode( RENDERMODE_TRANSALPHA )
	Preview:SetColor( Color( 0, 255, 0, 150 ) )
	-- Do not FollowTool because the second cube should always be 200 units above the normal, see TOOL:Think()
	Preview:Spawn()
	tEntities.Preview = Preview

    -- Draw current zones
    if not CFG().GarageZones or not CFG().GarageZones[ game.GetMap() ] then return end
    for _, tData in pairs( CFG().GarageZones[ game.GetMap() ] or {} ) do
        table.insert( tCubes, { tData.pointA, tData.pointB } )
    end
end

-- CLIENT
function TOOL:OnDeselect( tEntities )
    tCubes = {}
end

-- SHARED
function TOOL:OnLeftClick( tEntities )
	if SERVER then return end

    local tTrace = LocalPlayer():GetEyeTrace()

    if not self.ZoneA then
        self.ZoneA = tTrace.HitPos
    else
        local vPointA = self.ZoneA or Vector()
        local vPointB = tTrace.HitPos + tTrace.HitNormal * 200 or Vector()
        self:NetMessage( "AddGarageZone", {
            vPointA = vPointA,
            vPointB = vPointB
        })

        tCubes[ 0 ] = nil
        table.insert( tCubes, { vPointA, vPointB } )
        self.ZoneA = nil
    end 
end

-- SHARED
function TOOL:OnRightClick( tEntities )
	if SERVER then return end

    local this = self

    if self.ZoneA then
        self.ZoneA = nil
        tCubes[ 0 ] = nil
    else
        local dPopup = vgui.Create( 'KVS.Popup' )
            :SetTitle( "Confirmation" )
            :SetContent( "Are you sure you want to do this? You will remove EVERY zones you've placed before." )
            :SetMainColor( config('vgui.color.dark_red') )
            :SetIcon( font( 'FAS', 50, 'extended' ), 0xf05a )
            :SetSize( 400, 200 )
            :SetBlur( true )
            :SetAcceptText( "Yes" )
            :SetDenyText( "No" )
            :MakePopup()
            :Center()
            :SetAnimation( true )
            :SetAnimationDelay( 0.2 )
        function dPopup:OnAccept()
            this:NetMessage( "RemoveAllZones" )

            tCubes = {}
        end
    end
end

-- SHARED
function TOOL:Think( tEntities )
	if SERVER then return end

    if IsValid( tEntities.Preview ) then
        local tTrace = LocalPlayer():GetEyeTrace()

        if self.ZoneA then
            tCubes[0] = { self.ZoneA, tTrace.HitPos + tTrace.HitNormal * 200 }
            tEntities.Preview:SetPos( tTrace.HitPos + tTrace.HitNormal * 200 )
        else
            tEntities.Preview:SetPos( tTrace.HitPos )
        end
    end
end

-- SHARED
function TOOL:OnNetReceived( sName, tData )
	if CLIENT then return end

	if sName == "AddGarageZone" then
        local vPointA, vPointB = tData.vPointA or Vector(), tData.vPointB or Vector()

		CFG().GarageZones = CFG().GarageZones or {}
		CFG().GarageZones[ game.GetMap() ] = CFG().GarageZones[ game.GetMap() ] or {}
		
		table.insert( CFG().GarageZones[ game.GetMap() ], {
			pointA = vPointA,
			pointB = vPointB
		} )
    elseif sName == "RemoveAllZones" then
        CFG().GarageZones = CFG().GarageZones or {}
		CFG().GarageZones[ game.GetMap() ] = {}
	end 

	AdvCarDealer:SaveConfiguration()
end

return TOOL
