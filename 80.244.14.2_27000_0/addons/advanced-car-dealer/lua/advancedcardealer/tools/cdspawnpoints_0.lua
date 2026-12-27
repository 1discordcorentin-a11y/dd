-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/advancedcardealer/tools/cdspawnpoints.lua
local TOOL = {}
local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Name = "CARDEALER SPAWN POINTS"

-- CLIENT
function TOOL:OnSelect( tEntities )
    if SERVER then return end

    local Preview = ents.CreateClientProp()
	Preview:SetModel( "models/hunter/plates/plate3x7.mdl" )
	Preview:SetRenderMode( RENDERMODE_TRANSALPHA )
	Preview:SetColor( Color( 0, 255, 0, 150 ) )
	Preview.FollowTool = true
	Preview:Spawn()
	tEntities.Preview = Preview

    if not CFG().CarDealerSpawns or not CFG().CarDealerSpawns[ game.GetMap() ] then return end

    local ePreview = ents.CreateClientProp()
    ePreview:SetModel( "models/hunter/plates/plate3x7.mdl" )
    ePreview:SetColor( Color( 0, 255, 0, 255 ) )
    ePreview:SetPos( CFG().CarDealerSpawns[ game.GetMap() ].pos )
    ePreview:SetAngles( CFG().CarDealerSpawns[ game.GetMap() ].ang )
    ePreview:Spawn()

    tEntities.CurrentPreview = ePreview
end

-- SHARED
function TOOL:OnLeftClick( tEntities )
    if CLIENT then
        if not IsValid( tEntities.Preview ) then return end

        self:NetMessage( "CDSpawnPoint", {
            vPos = tEntities.Preview:GetPos(),
            aAng = tEntities.Preview:GetAngles() 
        } )

        if IsValid( tEntities.CurrentPreview ) then
            tEntities.CurrentPreview:Remove()
        end 

        local ePreview = ents.CreateClientProp()
        ePreview:SetModel( "models/hunter/plates/plate3x7.mdl" )
        ePreview:SetColor( Color( 0, 255, 0, 255 ) )
        ePreview:SetPos( tEntities.Preview:GetPos() )
        ePreview:SetAngles( tEntities.Preview:GetAngles()  )
        ePreview:Spawn()

        tEntities.CurrentPreview = ePreview
    end
end

-- SHARED
function TOOL:OnRightClick( tEntities )
	if SERVER then return end

    local this = self 
    
    local dPopup = vgui.Create( 'KVS.Popup' )
        :SetTitle( "Confirmation" )
        :SetContent( "Are you sure you want to do this? You will remove the spawn point you've placed before." )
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
        this:NetMessage( "CDSpawnPointRemove" )
        
        for _, eProp in pairs( tEntities or {} ) do
            if IsValid( eProp ) then eProp:Remove() end
        end
    end
end

-- SHARED
function TOOL:OnNetReceived( sName, tData )
	if CLIENT then return end

	if sName == "CDSpawnPoint" then
        local vPos, aAngle = tData.vPos, tData.aAng 

		CFG().CarDealerSpawns = CFG().CarDealerSpawns or {}
		CFG().CarDealerSpawns[ game.GetMap() ] = {
			pos = vPos,
			ang = aAngle
		}
    elseif sName == "CDSpawnPointRemove" then
		CFG().CarDealerSpawns = CFG().CarDealerSpawns or {}
		CFG().CarDealerSpawns[ game.GetMap() ] = nil
	end 

	AdvCarDealer:SaveConfiguration()
end

return TOOL
