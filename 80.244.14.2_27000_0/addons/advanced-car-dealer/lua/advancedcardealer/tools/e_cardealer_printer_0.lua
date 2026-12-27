-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/advancedcardealer/tools/e_cardealer_printer.lua
local TOOL = {}
local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Name = "INVOICE PRINTER"
TOOL.Class = "cardealer_printer"
TOOL.Model = "models/stim/venatuss/car_dealer/ticket_printer.mdl"

-- CLIENT
function TOOL:OnSelect( tEntities )
    if SERVER then return end

    local Preview = ents.CreateClientProp()
	Preview:SetModel( self.Model )
	Preview:SetRenderMode( RENDERMODE_TRANSALPHA )
	Preview:SetColor( Color( 0, 255, 0, 150 ) )
	Preview.FollowTool = true
	Preview:Spawn()
	tEntities.Preview = Preview
end

-- SHARED
function TOOL:OnLeftClick( tEntities )
	if SERVER then return end

    if not IsValid( tEntities.Preview ) then return end

    self:NetMessage( "PlaceEntity",
        {
            vPos = tEntities.Preview:GetPos(),
            aAng = tEntities.Preview:GetAngles()
        }
    )
end

-- This replace the right click because the rightclick isn't called on NPC
function TOOL:Think()
	if SERVER then return end

	local LastMouse
	local this = self

	if vgui.CursorVisible() then return end

	if not input.IsMouseDown( MOUSE_RIGHT ) then return end

    if CurTime() < ( LastMouse or CurTime() ) then return end
    LastMouse = CurTime() + 1
    
    local eEnt = LocalPlayer():GetEyeTrace().Entity
    if not IsValid( eEnt ) then return end
    if eEnt:GetClass() ~= self.Class then return end

    local dPopup = vgui.Create( 'KVS.Popup' )
        :SetTitle( "Confirmation" )
        :SetContent( "Do you want to remove this entity?" )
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
        this:NetMessage( "RemoveEntity", { eEntity = eEnt } )
    end
end

function TOOL:DrawHUD()
	local eEnt = LocalPlayer():GetEyeTrace().Entity
	if not IsValid( eEnt ) then return end
	if eEnt:GetClass() ~= self.Class then return end

	draw.SimpleText( "- Right clic to remove", font( "Montserrat Bold", 18 ), ScrW() / 2, ScrH() / 2 + 12.5, AdvCarDealer.UIColors.light_orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

-- SHARED
function TOOL:OnNetReceived( sName, tData )
	if CLIENT then return end

	if sName == "PlaceEntity" then
        local sClass = self.Class
		local vPos, aAngle = tData.vPos, tData.aAng

		CFG().EntitiesSpawns = CFG().EntitiesSpawns or {}
		CFG().EntitiesSpawns[ game.GetMap() ] = CFG().EntitiesSpawns[ game.GetMap() ] or {}
		CFG().EntitiesSpawns[ game.GetMap() ][ sClass ] = CFG().EntitiesSpawns[ game.GetMap() ][ sClass ] or {}
		local iID = table.insert( CFG().EntitiesSpawns[ game.GetMap() ][ sClass ], { pos = vPos, ang = aAngle } )

		AdvCarDealer:SaveConfiguration()

		local eEntity = ents.Create( sClass )
		if not IsValid( eEntity ) then return end
		eEntity:SetPos( vPos )
		eEntity:SetAngles( aAngle )
		eEntity:Spawn()
        eEntity.iID = iID
		
		local phys = eEntity:GetPhysicsObject()
		if phys:IsValid() then
			phys:EnableMotion( false )
		end
		
		AdvCarDealer.EntitiesSpawned = AdvCarDealer.EntitiesSpawned or {}
		AdvCarDealer.EntitiesSpawned[ sClass ] = AdvCarDealer.EntitiesSpawned[ sClass ] or {}
		table.insert( AdvCarDealer.EntitiesSpawned[ sClass ], eEntity )
    elseif sName == "RemoveEntity" then
        if not tData.eEntity or not IsValid( tData.eEntity ) then return end

        local sClass = self.Class
        local eEnt = tData.eEntity
        local iID = eEnt.iID

        if not iID then return end

		CFG().EntitiesSpawns = CFG().EntitiesSpawns or {}
		CFG().EntitiesSpawns[ game.GetMap() ] = CFG().EntitiesSpawns[ game.GetMap() ] or {}
		CFG().EntitiesSpawns[ game.GetMap() ][ sClass ] = CFG().EntitiesSpawns[ game.GetMap() ][ sClass ] or {}

        if not CFG().EntitiesSpawns[ game.GetMap() ][ sClass ][ iID ] then return end
        
        CFG().EntitiesSpawns[ game.GetMap() ][ sClass ][ iID ] = nil
        eEnt:Remove()
	end 

	AdvCarDealer:SaveConfiguration()
end

return TOOL
