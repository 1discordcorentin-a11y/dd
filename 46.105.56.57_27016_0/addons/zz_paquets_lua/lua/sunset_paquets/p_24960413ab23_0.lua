-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_24960413ab23.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_drawing.lua",[=[
local ownerMat = Material( "bricks_server/crown.png" )
function BRICKS_SERVER.Func.GangCreateMemberSlot( parent, width, height, steamID, name, groupID, gangTable, actions )
    local playerEnt = player.GetBySteamID( steamID )
    local playerName = name

    if( IsValid( playerEnt ) ) then
        playerName = playerEnt:Nick()
    end

    local avatarBackSize = height-12
    local textStartPos = height+5

    local onlineSize = 22
    
    local playerBack = parent:Add( "DPanel" )
    playerBack:SetSize( width, height )
    local alpha = 0
    local playerButton
    local clickColor = Color( BRICKS_SERVER.Func.GetTheme( 0 ).r, BRICKS_SERVER.Func.GetTheme( 0 ).g, BRICKS_SERVER.Func.GetTheme( 0 ).b, 50 )
    playerBack.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        
        if( IsValid( playerButton ) ) then
            if( not playerButton:IsDown() and playerButton:IsHovered() ) then
                alpha = math.Clamp( alpha+3, 0, 50 )
            else
                alpha = math.Clamp( alpha-3, 0, 50 )
            end
    
            draw.RoundedBox( 5, 0, 0, w, h, Color( BRICKS_SERVER.Func.GetTheme( 1 ).r, BRICKS_SERVER.Func.GetTheme( 1 ).g, BRICKS_SERVER.Func.GetTheme( 1 ).b, alpha ) )

            BRICKS_SERVER.Func.DrawClickCircle( playerButton, w, h, clickColor )
        end

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        draw.NoTexture()
        BRICKS_SERVER.Func.DrawCircle( (h-avatarBackSize)/2+(avatarBackSize/2), h/2, avatarBackSize/2, 45 )

        draw.SimpleText( playerName, "BRICKS_SERVER_Font30", textStartPos, h/2+2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( gangTable.Roles[groupID][1], "BRICKS_SERVER_Font20", textStartPos+1, h/2-2, (gangTable.Roles[groupID][2] or BRICKS_SERVER.Func.GetTheme( 6 )), 0, 0 )

        draw.NoTexture()
        if( IsValid( playerEnt ) ) then
            surface.SetDrawColor( BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )
        else
            surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
        end
        BRICKS_SERVER.Func.DrawArc( width-(height-onlineSize)/2-(onlineSize/2), height/2, onlineSize/2, 1, 0, 360, (IsValid( playerEnt ) and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green) or BRICKS_SERVER.Func.GetTheme( 2 ) )
        BRICKS_SERVER.Func.DrawCircle( width-(height-onlineSize)/2-(onlineSize/2), height/2, (onlineSize-6)/2, 45 )
    end

    if( (gangTable.Owner or "") == steamID ) then
        surface.SetFont( "BRICKS_SERVER_Font30" )
        local nameX, nameY = surface.GetTextSize( playerName )

        local iconSize = 16

        local playerOwner = vgui.Create( "DPanel", playerBack )
        playerOwner:SetSize( iconSize, iconSize )
        playerOwner:SetPos( textStartPos+nameX+5, (height/2+2-(nameY/2))-(iconSize/2) )
        playerOwner.Paint = function( self2, w, h )
            surface.SetDrawColor( 243, 156, 18 )
            surface.SetMaterial( ownerMat )
            surface.DrawTexturedRect( 0, 0, w, h )
        end
    end

    local distance = 2

    local playerIcon = vgui.Create( "bricks_server_circle_avatar" , playerBack )
    playerIcon:SetPos( (height-avatarBackSize)/2+distance, (height-avatarBackSize)/2+distance )
    playerIcon:SetSize( avatarBackSize-(2*distance), avatarBackSize-(2*distance) )
    if( IsValid( playerEnt ) ) then
        playerIcon:SetPlayer( playerEnt, 64 )
    else
        playerIcon:SetSteamID( util.SteamIDTo64( steamID ), 64 )
    end

    playerButton = vgui.Create( "DButton" , playerBack )
    playerButton:SetSize( width, height )
    playerButton:SetText( "" )
    local x, y, w, h = 0, 0, playerButton:GetWide(), playerButton:GetTall()
    playerButton.Paint = function( self2, w, h )
        local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )
        if( x != toScreenX or y != toScreenY ) then
            x, y = toScreenX, toScreenY
        end
    end
    playerButton.DoClick = function( self2 )
        self2.Menu = vgui.Create( "bricks_server_dmenu" )

        if( not actions ) then
            if( LocalPlayer():GangHasPermission( "ChangePlayerRoles" ) ) then
                self2.Menu:AddOption( "Set rank", function()
                    local options = {}
                    for k, v in pairs( gangTable.Roles or {} ) do
                        options[k] = v[1]
                    end

                    BRICKS_SERVER.Func.ComboRequest( "Gang", BRICKS_SERVER.Func.L( "gangRankQuery" ), groupID, options, function( value, data ) 
                        if( (gangTable.Roles or {})[data] ) then
                            if( groupID != data ) then
                                net.Start( "BRS.Net.GangSetRank" )
                                    net.WriteString( steamID )
                                    net.WriteUInt( data, 16 )
                                net.SendToServer()
                            else
                                notification.AddLegacy( BRICKS_SERVER.Func.L( "gangPlayerAlreadyRank" ), 1, 3 )
                            end
                        else
                            notification.AddLegacy( BRICKS_SERVER.Func.L( "gangInvalidRank" ), 1, 3 )
                        end
                    end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                end )
            end

            if( LocalPlayer():GangHasPermission( "KickPlayers" ) ) then
                self2.Menu:AddOption( BRICKS_SERVER.Func.L( "gangKick" ), function()
                    BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangKickConfirm" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                        net.Start( "BRS.Net.GangKick" )
                            net.WriteString( steamID )
                        net.SendToServer()
                    end )
                end )
            end
        else
            for k, v in pairs( actions ) do
                self2.Menu:AddOption( v[1], v[2] )
            end
        end

        self2.Menu:Open()
        self2.Menu:SetPos( x+w+5, y+(h/2)-(self2.Menu:GetTall()/2) )
    end

    return playerBack
end

function BRICKS_SERVER.Func.GangGenerateInbox()
    local sortedInbox = {}
    for k, v in pairs( BRS_GANG_INBOXES or {} ) do
        if( k != LocalPlayer():SteamID() and k != LocalPlayer():GetGangID() ) then continue end

        for key, val in pairs( v ) do
            local notificationTable = val
            notificationTable.Key = key
            notificationTable.ReceiverKey = k

            table.insert( sortedInbox, notificationTable )
        end
    end

    return sortedInbox
end

function BRICKS_SERVER.Func.GangCreateInbox( buttonParent, button, showRight, extraY, buttonX, buttonY )
    button.DoClick = function()
        if( IsValid( button.InboxPanel ) ) then 
            button.InboxPanel:Remove()
            return
        end

        button.InboxPanel = vgui.Create( "DPanel", buttonParent )
        button.InboxPanel:SetSize( ScrW()*0.15, ScrH()*0.25 )
        if( not showRight ) then
            button.InboxPanel:SetPos( buttonX-button.InboxPanel:GetWide()+button:GetWide(), buttonY+button:GetTall()+5+extraY )
        else
            button.InboxPanel:SetPos( buttonX, buttonY+button:GetTall()+5+extraY )
        end
        local inboxCount = 0
        button.InboxPanel.Paint = function( self2, w, h )
            local x, y = self2:LocalToScreen( 0, 0 )

            BRICKS_SERVER.BSHADOWS.BeginShadow()
            draw.RoundedBox( 5, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )			
            BRICKS_SERVER.BSHADOWS.EndShadow( 1, 2, 2, 255, 0, 0, false )

            draw.RoundedBoxEx( 5, 0, 0, w, 40, BRICKS_SERVER.Func.GetTheme( 3 ), true, true, false, false )
        
            draw.SimpleText( BRICKS_SERVER.Func.L( "gangInbox" ) .. " - " .. ((inboxCount != 1 and BRICKS_SERVER.Func.L( "gangXMessages", inboxCount )) or BRICKS_SERVER.Func.L( "gangXMessage", inboxCount )), "BRICKS_SERVER_Font25", 10, 40/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
        end
        button.InboxPanel.Think = function( self2 )
            if( not IsValid( button ) ) then 
                self2:Remove()
            end
        end

        local inboxScroll = vgui.Create( "bricks_server_scrollpanel", button.InboxPanel )
        inboxScroll:Dock( FILL )
        inboxScroll:DockMargin( 0, 40, 0, 0 )


        function button.RefreshGangInbox()
            if( not IsValid( inboxScroll ) ) then return end

            inboxScroll:Clear()

            local sortedInbox = BRICKS_SERVER.Func.GangGenerateInbox()

            inboxCount = #sortedInbox

            table.SortByMember( sortedInbox, "Time", false )

            for k, v in pairs( sortedInbox ) do
                local devConfigTable = BRICKS_SERVER.DEVCONFIG.GangNotifications[v.Type]

                if( not devConfigTable ) then continue end

                local header = string.upper( devConfigTable.Name )
                if( devConfigTable.FormatHeader ) then
                    header = string.upper( devConfigTable.FormatHeader( v.ReqInfo ) )
                end

                surface.SetFont( "BRICKS_SERVER_Font23" )
                local headerX, headerY = surface.GetTextSize( header )

                local inboxEntry = vgui.Create( "DPanel", inboxScroll )
                inboxEntry:Dock( TOP )
                inboxEntry:SetTall( 120 )
                inboxEntry.Paint = function( self2, w, h )
                    draw.SimpleText( header, "BRICKS_SERVER_Font23", 10, 5, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 150 ), 0, 0 )

                    local timeSince = math.max( 0, math.floor( os.time()-v.Time ) )

                    draw.SimpleText( string.upper( BRICKS_SERVER.Func.L( "gangTimeAgo", BRICKS_SERVER.Func.FormatWordTime( timeSince ) ) ), "BRICKS_SERVER_Font17", w-10, 5+headerY, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
                end
                local buttonCount = 0
                inboxEntry.AddButton = function( icon, func, color, clickColor )
                    buttonCount = buttonCount+1

                    local inboxEntryButton = vgui.Create( "DButton", inboxEntry )
                    inboxEntryButton:SetSize( BRICKS_SERVER.Func.ScreenScale( 24 ), BRICKS_SERVER.Func.ScreenScale( 24 ) )
                    inboxEntryButton:SetPos( button.InboxPanel:GetWide()-(buttonCount*(8+inboxEntryButton:GetWide())), inboxEntry:GetTall()-inboxEntryButton:GetTall()-8 )
                    inboxEntryButton:SetText( "" )
                    local Alpha = 0
                    local inboxMat = Material( icon )
                    inboxEntryButton.Paint = function( self2, w, h )
                        if( self2:IsDown() ) then
                            Alpha = 0
                        elseif( self2:IsHovered() ) then
                            Alpha = math.Clamp( Alpha+5, 0, 75 )
                        else
                            Alpha = math.Clamp( Alpha-5, 0, 75 )
                        end
                    
                        draw.RoundedBox( 6, 0, 0, w, h, color )
                        surface.SetAlphaMultiplier( Alpha/255 )
                        draw.RoundedBox( 6, 0, 0, w, h, clickColor )
                        surface.SetAlphaMultiplier( 1 )
                    
                        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
                        surface.SetMaterial( inboxMat )
                        local iconSize = BRICKS_SERVER.Func.ScreenScale( 16 )
                        surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
                    end
                    inboxEntryButton.DoClick = func
                end

                if( (v.ReceiverKey or "") == LocalPlayer():SteamID() or LocalPlayer():GangHasPermission( "EditInbox" ) ) then
                    inboxEntry.AddButton( "bricks_server/decline_16.png", function()
                        net.Start( "BRS.Net.DeleteGangInboxEntry" )
                            net.WriteString( v.ReceiverKey )
                            net.WriteUInt( v.Key, 16 )
                        net.SendToServer()
                    end, Color( 207, 72, 72 ), Color( 167, 32, 32 ) )

                    if( devConfigTable.AcceptFunc ) then
                        inboxEntry.AddButton( "bricks_server/accept_16.png", function()
                            devConfigTable.AcceptFunc( v.ReqInfo, v.Key )
                        end, Color( 60, 174, 101 ), Color( 20, 134, 61 ) )
                    end
                end

                local inboxDescription = vgui.Create( "DPanel", inboxEntry )
                inboxDescription:Dock( FILL )
                inboxDescription:DockMargin( 10, 30, 10, 29 )
                inboxDescription.Paint = function( self2, w, h )
                    local description = BRICKS_SERVER.Func.TextWrap( (devConfigTable.FormatDescription( v.ReqInfo ) or BRICKS_SERVER.Func.L( "noDescription" )), "BRICKS_SERVER_Font19", w )

                    BRICKS_SERVER.Func.DrawNonParsedText( description, "BRICKS_SERVER_Font19", 0, 0, BRICKS_SERVER.Func.GetTheme( 6 ), 0 )
                end
            end

            button.InboxPanel:SetTall( 40+(math.Clamp( inboxCount, 1, 3 )*120) )
        end
        button.RefreshGangInbox()
    end

    local function RefreshGangInboxNotification()
        if( IsValid( button.inboxNotification ) ) then
            button.inboxNotification:Remove()
        end

        local inboxCount = table.Count( BRICKS_SERVER.Func.GangGenerateInbox() or {} )
        if( inboxCount > 0 ) then
            local extraDistance = 4

            button.inboxNotification = vgui.Create( "DPanel", buttonParent )
            button.inboxNotification:SetSize( BRICKS_SERVER.Func.ScreenScale( 14 ), BRICKS_SERVER.Func.ScreenScale( 14 ) )
            button.inboxNotification:SetPos( buttonX+button:GetWide()-(button.inboxNotification:GetWide()/2)-extraDistance, buttonY+button:GetTall()-(button.inboxNotification:GetTall()/2)-extraDistance+extraY )
            button.inboxNotification.Paint = function( self2, w, h )
                surface.SetDrawColor( 207, 72, 72 )
                draw.NoTexture()
                BRICKS_SERVER.Func.DrawCircle( w/2, h/2, w/2, 45 )		
            end
        end
    end
    RefreshGangInboxNotification()

    hook.Add( "BRS.Hooks.RefreshGangInbox", "BricksServerHooks_BRS_RefreshGangInbox_Dashboard_" .. tostring( button ), function()
        if( IsValid( button ) ) then
            if( button.RefreshGangInbox ) then button.RefreshGangInbox() end

            RefreshGangInboxNotification()
        else
            hook.Remove( "BRS.Hooks.RefreshGangInbox", "BricksServerHooks_BRS_RefreshGangInbox_Dashboard_" .. tostring( button ) )
        end
    end )
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_entitydisplay.lua",[=[
local circleSize = 50
-- SUNSET PERF 24/09/2026 : l'anneau etait recalcule a chaque image et pour chaque joueur
-- (DrawArc = 722 triangles et ~1450 tables par appel). Meme centre, rayon et epaisseur
-- qu'avant, mais calcule une seule fois avec 36 segments (roughness 10 degres).
local ringArc
-- SUNSET PERF 21/12/2026 : "meme gang ou gang allie ?" cherche une fois par seconde et par joueur, plus a chaque image
-- (0,14 ms par image pour 18 joueurs, presque toujours pour ne rien dessiner).
local tCouleurs = setmetatable( {}, { __mode = "k" } ) -- [joueur] = couleur de l'anneau, ou false
local tRelire = setmetatable( {}, { __mode = "k" } )   -- [joueur] = quand la rechercher
local function CouleurAnneau( ply )
    local moi = LocalPlayer()
    if( not moi:HasGang() or not IsValid( ply ) or ply == moi ) then return false end

    if( ply:HasGang() and ply:GetGangID() == moi:GetGangID() ) then 
        return BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen
    elseif( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
        local associationType = moi:GetGangAssociationWith( ply )
        if( associationType ) then 
            return (BRICKS_SERVER.DEVCONFIG.GangAssociationTypes[associationType] or {}).Color
        end
    end
    return false
end

hook.Add( "PostPlayerDraw", "BricksServerHooks_PostPlayerDraw_DrawGangEntityDisplay", function( ply )
    local fNow = RealTime()
    if( (tRelire[ply] or 0) <= fNow ) then
        tRelire[ply] = fNow+1
        tCouleurs[ply] = CouleurAnneau( ply ) or false
    end

    local drawColor = tCouleurs[ply]
    if( not drawColor or not IsValid( ply ) or not ply:Alive() ) then return end
    
    local Distance = LocalPlayer():GetPos():DistToSqr( ply:GetPos() )
    if( Distance > BRICKS_SERVER.CONFIG.GENERAL["3D2D Display Distance"] ) then return end

    cam.Start3D2D( ply:GetPos() + Vector(0, 0, 0.5), ply:GetAngles(), 0.5 )
        local AlphaMulti = 1-(Distance/BRICKS_SERVER.CONFIG.GENERAL["3D2D Display Distance"])
        surface.SetAlphaMultiplier( AlphaMulti )
            -- SUNSET PERF 24/09/2026 : geometrie en cache au lieu de DrawArc (voir en haut du fichier)
            if( not ringArc ) then
                ringArc = BRICKS_SERVER.Func.PrecachedArc( 0, 0, circleSize/1.5, 4, 0, 360, 10 )
            end
            BRICKS_SERVER.Func.DrawCachedArc( ringArc, drawColor )
        surface.SetAlphaMultiplier( 1 )
    cam.End3D2D()
end )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_garage.lua",[=[
-- Popup du PNJ Garage : liste des voitures débloquées par la famille + apparition (paie la banque famille).
-- Ouvert par le serveur (BRS.Net.OpenGangGarage) quand un membre autorisé fait E sur bricks_server_garagenpc.

local GARAGE = BRICKS_SERVER.SGARAGE or {}
BRICKS_SERVER.SGARAGE = GARAGE

local tSounds = { click = "garrysmod/ui_click.wav" }

local GARAGE_HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Segoe UI',Tahoma,sans-serif;-webkit-user-select:none;user-select:none}
:root{--bg:#0e1230;--card:#171c3a;--card2:#1e244a;--stroke:rgba(255,255,255,.08);--txt:#eef0ff;--muted:#a6acd6;--muted2:#7a80ab;--green:#2ee6a8;--gold:#ffc24b;--grad:linear-gradient(135deg,#ffb155,#ff7a48 55%,#ff4d6d)}
html,body{width:100vw;height:100vh;background:transparent;overflow:hidden;color:var(--txt)}
#wrap{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center;background:rgba(6,8,22,.72);opacity:0;transition:opacity .18s ease}
#wrap.on{opacity:1}
#win{width:min(860px,92vw);max-height:86vh;background:var(--bg);border:1px solid var(--stroke);border-radius:1.2rem;box-shadow:0 1rem 2rem rgba(0,0,0,.5);display:flex;flex-direction:column;transform:translateY(12px);transition:transform .18s ease}
#wrap.on #win{transform:none}
.hd{display:flex;align-items:center;gap:.9rem;padding:1.1rem 1.3rem;border-bottom:1px solid var(--stroke)}
.hdIco{width:2.8rem;height:2.8rem;border-radius:.8rem;background:var(--grad);display:flex;align-items:center;justify-content:center;color:#fff;flex-shrink:0}
.hdIco svg{width:1.5rem;height:1.5rem}
.hdTx b{display:block;font-size:1.15rem;font-weight:800}
.hdTx span{display:block;font-size:.78rem;color:var(--muted);font-weight:500}
.bank{margin-left:auto;text-align:right}
.bank span{display:block;font-size:.62rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2)}
.bank b{display:block;font-size:1.25rem;font-weight:800;color:var(--green)}
.close{margin-left:.6rem;width:2.4rem;height:2.4rem;border-radius:.7rem;background:var(--card2);border:none;color:var(--muted);cursor:pointer;display:flex;align-items:center;justify-content:center;flex-shrink:0}
.close:hover{color:#fff;background:#ff4d6d}
.close svg{width:1.1rem;height:1.1rem}
#body{padding:1.1rem 1.3rem;overflow-y:auto}
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:.7rem}
.tile{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:.9rem;display:flex;flex-direction:column;gap:.6rem}
.tHead{display:flex;align-items:center;gap:.55rem}
.tHead .ico{width:2.1rem;height:2.1rem;border-radius:.6rem;background:var(--card2);color:var(--gold);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.tHead .ico svg{width:1.15rem;height:1.15rem}
.tHead .nm{font-weight:800;font-size:.9rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.cat{font-size:.64rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--muted2)}
.price{display:flex;justify-content:space-between;align-items:center;font-size:.78rem}
.price span{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:var(--muted2)}
.price b{font-weight:800}
.btn{border:none;border-radius:.7rem;padding:.55rem;font-family:inherit;font-weight:800;font-size:.78rem;cursor:pointer;color:#fff;background:linear-gradient(135deg,#2ee6a8,#1a9e72);margin-top:auto;transition:filter .15s}
.btn:hover{filter:brightness(1.08)}
.btn.dis{opacity:.45;cursor:not-allowed;filter:grayscale(.4)}
.hasCar{display:flex;align-items:center;gap:.8rem;background:rgba(255,77,109,.1);border:1px solid rgba(255,77,109,.3);border-radius:.8rem;padding:.7rem .9rem;margin-bottom:.9rem}
.hasCar .hcTx{flex:1;min-width:0}
.hasCar .hcTx b{display:block;font-size:.9rem;color:#ff8095;font-weight:800}
.hasCar .hcTx span{display:block;font-size:.76rem;color:var(--muted);margin-top:.1rem}
.btnDel{border:none;border-radius:.6rem;padding:.6rem .9rem;font-family:inherit;font-weight:800;font-size:.8rem;cursor:pointer;color:#fff;background:linear-gradient(135deg,#ff5d6c,#c0392b);flex-shrink:0}
.btnDel:hover{filter:brightness(1.08)}
.empty{text-align:center;padding:3rem 1rem;color:var(--muted2)}
.empty b{display:block;font-size:1rem;color:var(--muted);margin-bottom:.3rem}
#toast{position:fixed;left:50%;bottom:2rem;transform:translateX(-50%) translateY(1rem);background:var(--card2);border:1px solid var(--stroke);color:var(--txt);padding:.7rem 1.1rem;border-radius:.7rem;font-size:.82rem;font-weight:700;opacity:0;transition:all .2s;pointer-events:none}
#toast.on{opacity:1;transform:translateX(-50%)}
</style></head><body>
<div id="wrap"><div id="win">
<div class="hd"><div class="hdIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13"/><path d="M4 13h16a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1H9v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1z"/><path d="M7 16h.01M17 16h.01"/></svg></div>
<div class="hdTx"><b>Garage de la famille</b><span>Choisis une voiture débloquée à faire apparaître</span></div>
<div class="bank"><span>Banque</span><b id="bank">-</b></div>
<button class="close" id="close"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg></button></div>
<div id="body"></div>
</div></div>
<div id="toast"></div>
<script>
var DATA=__PAYLOAD__;
function esc(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;')}
function snd(){try{gmod.PlaySound('click')}catch(e){}}
var CAR='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13"/><path d="M4 13h16a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1H9v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1z"/><path d="M7 16h.01M17 16h.01"/></svg>';
function toast(t){var e=document.getElementById('toast');e.textContent=t;e.classList.add('on');clearTimeout(window._tt);window._tt=setTimeout(function(){e.classList.remove('on')},2200)}
function bindDel(){
    var d=document.getElementById('delCar');
    if(d)d.onclick=function(){snd();try{gmod.RemoveCar()}catch(e){}};
}
function render(){
    document.getElementById('bank').textContent=DATA.bankFmt||'-';
    var list=DATA.cars||[];
    var b=document.getElementById('body');
    var h='';
    if(DATA.hasCar){
        h+='<div class="hasCar"><div class="hcTx"><b>Tu as déjà une voiture sortie</b><span>Supprime-la pour en faire apparaître une autre (1 par personne).</span></div>'
            +'<button class="btnDel" id="delCar">Supprimer ma voiture</button></div>';
    }
    if(!list.length){b.innerHTML=h+'<div class="empty"><b>Aucune voiture débloquée</b><span>Débloque des voitures dans le menu Famille (onglet Voitures).</span></div>';bindDel();return}
    h+='<div class="grid">';
    list.forEach(function(c,i){
        var dis=DATA.hasCar||!c.canAfford;
        h+='<div class="tile"><div class="tHead"><div class="ico">'+CAR+'</div><div class="nm">'+esc(c.name)+'</div></div>'
            +(c.category?'<div class="cat">'+esc(c.category)+'</div>':'')
            +'<div class="price"><span>Apparition</span><b>'+esc(c.priceFmt)+'</b></div>'
            +'<button class="btn'+(dis?' dis':'')+'" data-i="'+i+'">Faire apparaître</button></div>';
    });
    h+='</div>';b.innerHTML=h;
    b.querySelectorAll('[data-i]').forEach(function(el){el.onclick=function(){
        snd();
        if(DATA.hasCar){toast('Supprime d’abord ta voiture actuelle');return}
        var c=list[parseInt(el.dataset.i,10)];if(!c)return;
        if(!c.canAfford){toast('Banque de la famille insuffisante');return}
        gmod.Spawn(c.class);
    }});
    bindDel();
}
document.getElementById('close').onclick=function(){snd();gmod.Close()};
document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.Close()});
window.GARAGE_Close=function(){document.getElementById('wrap').classList.remove('on')};
render();
requestAnimationFrame(function(){document.getElementById('wrap').classList.add('on');try{gmod.Ready()}catch(e){}});
</script></body></html>
]==]

function GARAGE:Close()
    local f = self.vFrame
    if( not IsValid( f ) or f.bClosing ) then return end
    f.bClosing = true
    if( IsValid( f.vHTML ) ) then f.vHTML:QueueJavascript( "window.GARAGE_Close && GARAGE_Close();" ) end
    timer.Simple( 0.2, function() if( IsValid( f ) ) then f:Remove() end end )
end

--[[ ---------------------------------------------------------------- version Lua (clients 32 bits) ]]--
-- Même popup sans DHTML (kit SunsetUI) : un navigateur Chromium par
-- ouverture épuise la mémoire du jeu en 32 bits -> crash.

local cHasCarBg, cHasCarLine, cHasCarTxt = Color( 52, 27, 50 ), Color( 98, 40, 62 ), Color( 255, 128, 149 )

function GARAGE:OpenLua( npc, payloadTbl )
    local SUI = SunsetUI
    local C = SUI.Col
    local DATA = payloadTbl or {}
    local tCars = DATA.cars or {}
    local bHasCar = DATA.hasCar == true

    local vMenu = SUI.CreateMenu( { bNoWindow = true, bKeyboard = false } )
    self.vFrame = vMenu

    local iW = math.min( SUI.S( 860 ), math.floor( ScrW() * 0.92 ) )
    local iPad = SUI.R( 1.1 )
    local iHeadH = SUI.R( 4.6 )
    local iTileH = SUI.R( 8.4 )
    local iRows = math.max( 1, math.ceil( #tCars / 3 ) )
    local iBodyH = ( bHasCar and SUI.R( 4.4 ) or 0 ) + ( #tCars > 0 and ( iRows * iTileH + ( iRows - 1 ) * SUI.R( 0.7 ) ) or SUI.R( 9 ) )
    local iH = math.min( iHeadH + iPad * 2 + iBodyH, math.floor( ScrH() * 0.86 ) )

    local vWin = vMenu:Add( "SUI.Window" )
    vWin:SetSize( iW, iH )
    vWin:Center()

    -- En-tête : icône, titre, banque, fermer
    local vHead = vWin:Add( "DPanel" )
    vHead:Dock( TOP )
    vHead:SetTall( iHeadH )
    vHead:DockPadding( SUI.R( 1.3 ), SUI.R( 1.1 ), SUI.R( 1.3 ), SUI.R( 1.1 ) )
    local sBank = DATA.bankFmt or "-"
    function vHead:Paint( w, h )
        surface.SetDrawColor( C.StrokeO )
        surface.DrawRect( 1, h - 1, w - 2, 1 )
        local iBox = SUI.R( 2.8 )
        local x = SUI.R( 1.3 )
        SUI.Accent( SUI.R( 0.8 ), x, ( h - iBox ) / 2, iBox, iBox )
        local iI = SUI.R( 1.5 )
        SUI.DrawIcon( "car", x + ( iBox - iI ) / 2, ( h - iI ) / 2, iI, C.White )
        local tx = x + iBox + SUI.R( 0.9 )
        draw.SimpleText( "Garage de la famille", SUI.Font( "Bold", 1.1 ), tx, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( "Choisis une voiture débloquée à faire apparaître", SUI.Font( "Medium", 0.78 ), tx, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

        local bx = w - SUI.R( 1.3 ) - SUI.R( 2.4 ) - SUI.R( 0.8 )
        draw.SimpleText( "BANQUE", SUI.Font( "Bold", 0.64 ), bx, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( sBank, SUI.Font( "Bold", 1.1 ), bx, h / 2, C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP )
    end

    local vClose = vHead:Add( "SUI.Button" )
    vClose:Dock( RIGHT )
    vClose:SetWide( SUI.R( 2.4 ) )
    vClose:SetStyle( "close" )
    vClose:SetIcon( "x" )
    function vClose:DoClick() vMenu:Close() end

    local vBody = vWin:Add( "SUI.Scroll" )
    vBody:Dock( FILL )
    vBody:DockMargin( iPad, iPad, iPad, iPad )

    local function Toast( s ) SUI.Toast( vWin, s, 2.2 ) end

    if bHasCar then
        local vHas = vBody:Add( "DPanel" )
        vHas:Dock( TOP )
        vHas:SetTall( SUI.R( 3.7 ) )
        vHas:DockMargin( 0, 0, 0, SUI.R( 0.7 ) )
        vHas:DockPadding( SUI.R( 0.9 ), SUI.R( 0.6 ), SUI.R( 0.9 ), SUI.R( 0.6 ) )
        function vHas:Paint( w, h )
            SUI.BoxStroke( SUI.R( 0.8 ), 0, 0, w, h, cHasCarBg, cHasCarLine )
            draw.SimpleText( "Tu as déjà une voiture sortie", SUI.Font( "Bold", 0.84 ), SUI.R( 0.9 ), h / 2, cHasCarTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
            draw.SimpleText( "Supprime-la pour en faire apparaître une autre (1 par personne).", SUI.Font( "Medium", 0.74 ), SUI.R( 0.9 ), h / 2 + SUI.R( 0.1 ), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
        local vDel = vHas:Add( "SUI.Button" )
        vDel:Dock( RIGHT )
        vDel:SetStyle( "danger" )
        vDel:SetLabel( "Supprimer ma voiture" )
        vDel:SetFontSize( 0.8 )
        vDel:SizeToLabel()
        -- Le serveur rouvre le garage rafraîchi
        function vDel:DoClick()
            net.Start( "BRS.Net.GangCarRemoveMine" )
                net.WriteEntity( IsValid( npc ) and npc or NULL )
            net.SendToServer()
        end
    end

    if #tCars == 0 then
        local vEmpty = SUI.EmptyPanel( vBody, "car", "Aucune voiture débloquée", "Débloque des voitures dans le menu Famille (onglet Voitures)." )
        vEmpty:Dock( TOP )
        vEmpty:SetTall( SUI.R( 9 ) )
        return
    end

    local vGrid = vBody:Add( "SUI.Grid" )
    vGrid:Dock( TOP )
    vGrid:SetColumns( 3 )
    vGrid:SetGap( SUI.R( 0.7 ) )
    vGrid:SetItemHeight( iTileH )

    for _, c in ipairs( tCars ) do
        local vTile = vGrid:Add( "DPanel" )
        vTile:DockPadding( SUI.R( 0.9 ), SUI.R( 0.9 ), SUI.R( 0.9 ), SUI.R( 0.9 ) )
        local sName, sCat, sPrice = tostring( c.name or c.class or "?" ), SUI.Upper( c.category or "" ), tostring( c.priceFmt or "" )
        function vTile:Paint( w, h )
            SUI.BoxStroke( SUI.R( 1 ), 0, 0, w, h, C.CardO, C.StrokeO )
            local x, y = SUI.R( 0.9 ), SUI.R( 0.9 )
            local iBox = SUI.R( 2.1 )
            draw.RoundedBox( SUI.R( 0.6 ), x, y, iBox, iBox, C.Card2O )
            local iI = SUI.R( 1.15 )
            SUI.DrawIcon( "car", x + ( iBox - iI ) / 2, y + ( iBox - iI ) / 2, iI, C.Gold )
            draw.SimpleText( SUI.Ellipsis( sName, SUI.Font( "Bold", 0.9 ), w - x * 2 - iBox - SUI.R( 0.55 ) ), SUI.Font( "Bold", 0.9 ), x + iBox + SUI.R( 0.55 ), y + iBox / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            y = y + iBox + SUI.R( 0.6 )
            if sCat ~= "" then
                draw.SimpleText( sCat, SUI.Font( "Bold", 0.64 ), x, y, C.Muted2 )
            end
            y = y + SUI.R( 1.3 )
            draw.SimpleText( "APPARITION", SUI.Font( "Bold", 0.64 ), x, y, C.Muted2 )
            draw.SimpleText( sPrice, SUI.Font( "Bold", 0.78 ), w - x, y, C.Txt, TEXT_ALIGN_RIGHT )
        end

        local vBtn = vTile:Add( "SUI.Button" )
        vBtn:Dock( BOTTOM )
        vBtn:SetTall( SUI.R( 2.1 ) )
        vBtn:SetStyle( "success" )
        vBtn:SetLabel( "Faire apparaître" )
        vBtn:SetFontSize( 0.78 )
        local bDisabled = bHasCar or not c.canAfford
        if bDisabled then vBtn:SetAlpha( 115 ) end
        function vBtn:DoClick()
            if bHasCar then Toast( "Supprime d'abord ta voiture actuelle" ) return end
            if not c.canAfford then Toast( "Banque de la famille insuffisante" ) return end
            if not isstring( c.class ) or c.class == "" then return end
            if not IsValid( npc ) then vMenu:Close() return end

            net.Start( "BRS.Net.GangCarSpawn" )
                net.WriteEntity( npc )
                net.WriteString( c.class )
            net.SendToServer()

            vMenu:Close()
        end
    end
end

function GARAGE:Open( npc, payloadTbl )
    if( IsValid( self.vFrame ) ) then self.vFrame:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein écran épuise la mémoire)
    if( SunsetUI and SunsetUI.UseLua() ) then
        return self:OpenLua( npc, payloadTbl )
    end

    local vFrame = vgui.Create( "DPanel" )
    vFrame:SetSize( ScrW(), ScrH() )
    vFrame:SetPos( 0, 0 )
    vFrame:MakePopup()
    function vFrame:Paint() end

    local vHTML = vgui.Create( "DHTML", vFrame )
    vHTML:Dock( FILL )
    vHTML:SetMouseInputEnabled( true )
    vHTML:SetKeyBoardInputEnabled( true )
    vFrame.vHTML = vHTML

    vHTML:AddFunction( "gmod", "PlaySound", function( k ) if( tSounds[k] ) then surface.PlaySound( tSounds[k] ) end end )
    vHTML:AddFunction( "gmod", "Ready", function() if( IsValid( vHTML ) ) then vHTML:RequestFocus() end end )
    vHTML:AddFunction( "gmod", "Close", function() GARAGE:Close() end )

    vHTML:AddFunction( "gmod", "Spawn", function( sClass )
        if( not isstring( sClass ) or sClass == "" ) then return end
        if( not IsValid( npc ) ) then GARAGE:Close() return end

        net.Start( "BRS.Net.GangCarSpawn" )
            net.WriteEntity( npc )
            net.WriteString( sClass )
        net.SendToServer()

        GARAGE:Close()
    end )

    -- Supprime la voiture actuelle du joueur (le serveur réouvre le garage rafraîchi).
    vHTML:AddFunction( "gmod", "RemoveCar", function()
        net.Start( "BRS.Net.GangCarRemoveMine" )
            net.WriteEntity( IsValid( npc ) and npc or NULL )
        net.SendToServer()
    end )

    local sJson = util.TableToJSON( payloadTbl or {} ) or "{}"
    sJson = sJson:gsub( "</", "<\\/" )

    local sHtml = GARAGE_HTML:gsub( "__PAYLOAD__", function() return sJson end, 1 )
    vHTML:SetHTML( sHtml )
    vHTML:MakePopup()

    self.vFrame = vFrame
    surface.PlaySound( tSounds.click )
end

net.Receive( "BRS.Net.OpenGangGarage", function()
    local npc = net.ReadEntity()
    local len = net.ReadUInt( 32 )
    local data = net.ReadData( len )

    local json = util.Decompress( data )
    local tbl = (json and util.JSONToTable( json )) or {}

    GARAGE:Open( npc, tbl )
end )
]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_garage_markers.lua",[=[
-- Marqueurs 3D des garages (PNJ + point d'apparition), visibles SEULEMENT en tenant le SWEP « weapon_bricks_garage ».
-- Aide l'admin à voir où la voiture apparaît et son orientation.

BRS_GANG_GARAGES = BRS_GANG_GARAGES or {}   -- [gid] = { npcPos, spawnPos, spawnAng }

net.Receive( "BRS.Net.SendGangGarages", function()
    BRS_GANG_GARAGES = net.ReadTable() or {}
end )

local carMin = Vector( -95, -42, 0 )
local carMax = Vector( 95, 42, 55 )

local cSpawn = Color( 46, 230, 168, 230 )
local cArrow = Color( 255, 194, 75, 255 )
local cLink  = Color( 255, 255, 255, 60 )

local function tableToAng( a )
    if( isangle( a ) ) then return a end
    if( istable( a ) ) then return Angle( a.p or a[1] or 0, a.y or a[2] or 0, a.r or a[3] or 0 ) end
    return Angle( 0, 0, 0 )
end

hook.Add( "PostDrawTranslucentRenderables", "BRS_GangGarageMarkers", function( bDepth, bSkybox )
    if( bSkybox ) then return end

    local ply = LocalPlayer()
    if( not IsValid( ply ) ) then return end

    local wep = ply:GetActiveWeapon()
    if( not IsValid( wep ) or wep:GetClass() ~= "weapon_bricks_garage" ) then return end

    for gid, g in pairs( BRS_GANG_GARAGES ) do
        if( not isvector( g.spawnPos ) ) then continue end

        local ang = tableToAng( g.spawnAng )

        -- Empreinte de la voiture (position + orientation d'apparition)
        render.DrawWireframeBox( g.spawnPos, ang, carMin, carMax, cSpawn, true )

        -- Flèche = sens dans lequel la voiture sort
        local fwd = ang:Forward()
        local tip = g.spawnPos + fwd * 150 + Vector( 0, 0, 5 )
        local base = g.spawnPos + Vector( 0, 0, 5 )
        render.DrawLine( base, tip, cArrow, true )
        local right = ang:Right()
        render.DrawLine( tip, tip - fwd * 35 + right * 22, cArrow, true )
        render.DrawLine( tip, tip - fwd * 35 - right * 22, cArrow, true )

        -- Lien PNJ -> point d'apparition
        if( isvector( g.npcPos ) ) then
            render.DrawLine( g.npcPos + Vector( 0, 0, 20 ), base, cLink, true )
        end
    end
end )
]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_inbox.lua",[=[
net.Receive( "BRS.Net.SendGangInbox", function()
	BRS_GANG_INBOXES = net.ReadTable() or {}
end )

net.Receive( "BRS.Net.SendGangInboxEntry", function()
	local receiverKey = net.ReadString()
	local inboxKey = net.ReadUInt( 16 )
	local inboxEntryTable = net.ReadTable()

	if( not BRS_GANG_INBOXES ) then
		BRS_GANG_INBOXES = {}
	end

	if( isnumber( tonumber( receiverKey ) ) ) then
		receiverKey = tonumber( receiverKey )
	end

	if( not BRS_GANG_INBOXES[receiverKey] ) then
		BRS_GANG_INBOXES[receiverKey] = {}
	end

	BRS_GANG_INBOXES[receiverKey][inboxKey] = inboxEntryTable

	hook.Run( "BRS.Hooks.RefreshGangInbox" )
end )

net.Receive( "BRS.Net.RemoveGangInboxEntry", function()
	local receiverKey = net.ReadString()
	local inboxKey = net.ReadUInt( 16 )

	if( isnumber( tonumber( receiverKey ) ) ) then
		receiverKey = tonumber( receiverKey )
	end

	if( not BRS_GANG_INBOXES or not BRS_GANG_INBOXES[receiverKey] or not BRS_GANG_INBOXES[receiverKey][inboxKey] ) then return end

	BRS_GANG_INBOXES[receiverKey][inboxKey] = nil

	hook.Run( "BRS.Hooks.RefreshGangInbox" )
end )

BRICKS_SERVER.Func.AddAdminPlayerFunc( BRICKS_SERVER.Func.L( "gangNotification" ), BRICKS_SERVER.Func.L( "add" ), function( ply ) 
	BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "gangNotificationHeader" ), BRICKS_SERVER.Func.L( "gangAdminNotification" ), function( header ) 
		BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "admin" ), BRICKS_SERVER.Func.L( "gangNotificationBody" ), "", function( body ) 
			net.Start( "BRS.Net.AddGangAdminMail" )
				net.WriteString( ply:SteamID() )
				net.WriteString( header )
				net.WriteString( body )
			net.SendToServer()
		end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
	end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
end )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_system.lua",[=[
BRICKS_SERVER.Func.AddConfigPage( BRICKS_SERVER.Func.L( "gangVariables" ), "bricks_server_config_gangs", "gangs" )

net.Receive( "BRS.Net.OpenGangMenu", function()
    if( not IsValid( BRICKS_SERVER_GANGMENU ) ) then
		BRICKS_SERVER_GANGMENU = vgui.Create( "bricks_server_gangmenu" )
	elseif( not BRICKS_SERVER_GANGMENU:IsVisible() ) then
		BRICKS_SERVER_GANGMENU:SetVisible( true )
    end
end )

hook.Add( "PlayerButtonDown", "BricksServerHooks_PlayerButtonDown_OpenGangMenu", function( ply, button )
	local bindText, bindButton = BRICKS_SERVER.Func.GetClientBind( "GangMenuBind" )
	if( button == bindButton and CurTime() >= (BRS_GANGMENUCOOLDOWN or 0) ) then
		BRS_GANGMENUCOOLDOWN = CurTime()+1
		RunConsoleCommand( "gang" )
	end
end )

net.Receive( "BRS.Net.GangNetworkMessage", function()
	local gangID = LocalPlayer():GetGangID()

	if( not BRS_GANG_CHATS ) then
		BRS_GANG_CHATS = {}
	end

	if( not BRS_GANG_CHATS[gangID] ) then
		BRS_GANG_CHATS[gangID] = {}
	end

	local messageKey = table.insert( BRS_GANG_CHATS[gangID], { (net.ReadInt( 32 ) or 0), net.ReadString(), net.ReadString() } )

	hook.Run( "BRS.Hooks.InsertGangChat", messageKey )
end )

function BRICKS_SERVER.Func.RequestPlyGangInfo( plySteamID )
    if( CurTime() < (BRS_REQUEST_PLYGANGINFO_COOLDOWN or 0) ) then return end

    BRS_REQUEST_PLYGANGINFO_COOLDOWN = CurTime()+1

	net.Start( "BRS.Net.RequestPlyGangInfo" )
		net.WriteString( plySteamID )
    net.SendToServer()
end

net.Receive( "BRS.Net.SendPlyGangInfo", function()
    if( not BRS_PLYGANGINFO ) then
        BRS_PLYGANGINFO = {}
    end

	local plySteamID = net.ReadString()

	if( not plySteamID ) then return end

	local hasGang = net.ReadBool()
	if( hasGang ) then
		local gangName, gangIcon, groupName, groupColor = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadColor()

		BRS_PLYGANGINFO[plySteamID] = {
			Name = gangName,
			GroupName = groupName,
			GroupColor = groupColor
		}

		if( gangIcon ) then
			BRICKS_SERVER.Func.GetImage( gangIcon, function( mat ) 
				BRS_PLYGANGINFO[plySteamID].Icon  = mat 
			end )
		end
	else
		BRS_PLYGANGINFO[plySteamID] = {}
	end

	timer.Simple( 10, function () 
		BRS_PLYGANGINFO[plySteamID] = nil
	end )
end )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/client/cl_gang_ui_html.lua",[=[
-- Sunset Famille UI - template DHTML (HTML/CSS/JS)
-- Le payload JSON est injecte a la place de __PAYLOAD__ par cl_gang_ui_menu.lua

BRICKS_SERVER.SGANG_HTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --blue:#378add; --gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 54, 100vw / 86))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
input,textarea{font-family:inherit;-webkit-user-select:text;user-select:text}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
body.closing #dim{animation:dimOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}

#window{position:absolute;left:50%;top:50%;width:78rem;height:48rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 .8rem 2rem rgba(0,0,0,.55);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-48%) scale(.95)}}
#window:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}

/* ---------- SIDEBAR ---------- */
#side{width:17rem;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.1rem;position:relative;z-index:3}
#brand{display:flex;flex-direction:column;gap:.55rem;padding:.4rem .2rem .1rem}
#brandLogo{width:100%;height:4rem;overflow:hidden}
#brandLogo img{width:100%;height:100%;object-fit:cover}
#brandLogo.fallback{width:3.2rem;height:3.2rem;align-self:center;overflow:visible;border-radius:.9rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:1.35rem;color:#fff}
#brandTx{min-width:0;text-align:center}
#gName{font-weight:800;font-size:1.02rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#gSub{font-size:.7rem;color:var(--muted);font-weight:700;letter-spacing:.14em;text-transform:uppercase}
#lvlBox{margin-top:1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.8rem;padding:.7rem .8rem}
#lvlTop{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:.45rem}
#lvlTop b{font-size:.8rem;letter-spacing:.08em}
#lvlTop span{font-size:.68rem;color:var(--muted2);font-weight:700}
#lvlBar{height:.55rem;border-radius:.4rem;background:rgba(255,255,255,.06);overflow:hidden}
#lvlFill{height:100%;border-radius:.4rem;background:var(--grad);width:0%;transition:width .4s ease}
#tabs{margin-top:1rem;display:flex;flex-direction:column;gap:.3rem;overflow-y:auto;min-height:0;flex:1}
.tab{display:flex;align-items:center;gap:.75rem;padding:.72rem .85rem;border-radius:.7rem;color:var(--muted);font-weight:700;font-size:.9rem;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.tab.admin{color:var(--gold)}
.tab.admin.on{color:#fff}
.tab .cnt{margin-left:auto;background:var(--red);color:#fff;font-size:.62rem;font-weight:800;padding:.1rem .42rem;border-radius:.5rem}
#sideFoot{margin-top:.8rem;border-top:1px solid var(--stroke);padding-top:.8rem;display:flex;align-items:center;gap:.6rem}
#pAva{width:2.2rem;height:2.2rem;border-radius:50%;background:var(--card2);border:1px solid var(--stroke2);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.9rem;color:var(--acc1);flex-shrink:0}
#pTx{min-width:0;flex:1}
#pName{font-size:.8rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#pMoney{font-size:.72rem;color:var(--green);font-weight:800}

/* ---------- MAIN ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:2}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:.9rem;padding:0 1.3rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#topTitles{flex:1;min-width:0}
#tabTitle{font-size:1.25rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{font-size:.76rem;color:var(--muted);font-weight:500}
.searchWrap{display:none;align-items:center;gap:.5rem;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.5rem .8rem;width:15rem;transition:border-color .15s}
.searchWrap.show{display:flex}
.searchWrap:focus-within{border-color:var(--stroke2)}
#search{background:transparent;border:none;outline:none;color:var(--txt);font-size:.85rem;width:100%;font-weight:600}
#search::placeholder{color:var(--muted2)}
.iconBtn{width:2.5rem;height:2.5rem;border-radius:.65rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);cursor:pointer;display:flex;align-items:center;justify-content:center;transition:all .15s;position:relative;flex-shrink:0}
.iconBtn:hover{color:var(--txt);background:var(--card2);border-color:var(--stroke2)}
.iconBtn .bdgN{position:absolute;top:-.35rem;right:-.35rem;background:var(--red);color:#fff;font-size:.6rem;font-weight:800;min-width:1.1rem;height:1.1rem;border-radius:.55rem;display:flex;align-items:center;justify-content:center;padding:0 .25rem}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.2rem 1.3rem;position:relative}
::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-track{background:transparent}

/* ---------- COMPOSANTS ---------- */
.stats{display:grid;grid-template-columns:repeat(4,1fr);gap:.8rem;margin-bottom:1rem}
.stats.c3{grid-template-columns:repeat(3,1fr)}
.stat{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:.9rem 1rem;position:relative;overflow:hidden}
.stat:before{content:'';position:absolute;left:0;top:0;right:0;height:.22rem;background:var(--grad)}
.stat.g:before{background:linear-gradient(90deg,#2ee6a8,#1fb489)}
.stat.b:before{background:linear-gradient(90deg,#57a8ff,#378add)}
.stat.v:before{background:linear-gradient(90deg,#b06cff,#7850ff)}
.stat .lab{font-size:.68rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2)}
.stat .val{font-size:1.35rem;font-weight:800;margin:.15rem 0 .1rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.stat .sub{font-size:.72rem;color:var(--muted);font-weight:600}
.stat .sub b{color:var(--green)}
.miniBar{height:.45rem;border-radius:.35rem;background:rgba(255,255,255,.07);overflow:hidden;margin-top:.45rem}
.miniBar i{display:block;height:100%;border-radius:.35rem;background:var(--grad)}

.card{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;display:flex;flex-direction:column;min-height:0;overflow:hidden}
.cardHead{display:flex;align-items:center;gap:.6rem;padding:.8rem 1rem;border-bottom:1px solid var(--stroke);font-weight:800;font-size:.88rem;flex-shrink:0}
.cardHead .chip{margin-left:auto}
.list{flex:1;min-height:0;overflow-y:auto;padding:.7rem;display:flex;flex-direction:column;gap:.45rem}
.chip{font-size:.66rem;font-weight:800;padding:.18rem .55rem;border-radius:.5rem;background:var(--card2);color:var(--muted);white-space:nowrap}
.chip.green{background:rgba(46,230,168,.13);color:var(--green)}
.chip.red{background:rgba(255,93,108,.13);color:var(--red)}
.chip.gold{background:rgba(255,194,75,.13);color:var(--gold)}
.chip.blue{background:rgba(55,138,221,.15);color:#7cb8f2}

.row{display:flex;align-items:center;gap:.7rem;padding:.55rem .7rem;border-radius:.7rem;background:rgba(255,255,255,.03);border:1px solid transparent;transition:all .12s}
.row.click{cursor:pointer}
.row.click:hover{background:var(--card2);border-color:var(--stroke)}
.ava{width:2.4rem;height:2.4rem;border-radius:50%;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:1rem;color:#fff;background:var(--card2);flex-shrink:0;position:relative}
.ava .dot{position:absolute;right:-.1rem;bottom:-.1rem;width:.75rem;height:.75rem;border-radius:50%;border:.18rem solid #12162e;background:var(--muted2)}
.ava .dot.on{background:var(--green)}
.row .tx{flex:1;min-width:0}
.row .tx b{display:block;font-size:.85rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row .tx b .crown{color:var(--gold);font-size:.75rem;margin-left:.25rem}
.row .tx span{display:block;font-size:.68rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}

.btn{border:none;border-radius:.7rem;padding:.7rem 1.1rem;font-family:inherit;font-weight:800;font-size:.85rem;cursor:pointer;transition:all .15s;display:flex;align-items:center;justify-content:center;gap:.5rem;color:#fff;background:var(--card2)}
.btn:hover{filter:brightness(1.15)}
.btn:active{transform:scale(.97)}
.btn.go{background:var(--grad);box-shadow:0 .35rem 1.2rem rgba(255,99,79,.3)}
.btn.green{background:linear-gradient(135deg,#2ee6a8,#1a9e72)}
.btn.red{background:linear-gradient(135deg,#ff5d6c,#d33246)}
.btn.blue{background:linear-gradient(135deg,#57a8ff,#2f6fd0)}
.btn.ghost{background:var(--card);border:1px solid var(--stroke);color:var(--muted)}
.btn.ghost:hover{color:var(--txt);border-color:var(--stroke2)}
.btn.sm{padding:.45rem .8rem;font-size:.75rem;border-radius:.55rem}
.btn.dis{opacity:.45;cursor:not-allowed}

.cols{display:grid;gap:.9rem;min-height:0}
.field{margin-bottom:1rem}
.field label{display:block;font-size:.7rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--muted2);margin-bottom:.4rem}
.tIn{width:100%;background:rgba(255,255,255,.05);border:1px solid var(--stroke);border-radius:.65rem;padding:.7rem .9rem;color:var(--txt);font-size:.9rem;font-weight:600;outline:none;transition:border-color .15s}
.tIn:focus{border-color:var(--acc2)}
.reqs{display:flex;gap:.4rem;flex-wrap:wrap;margin-top:.5rem}
.req{display:flex;align-items:center;gap:.35rem;font-size:.68rem;font-weight:800;padding:.3rem .6rem;border-radius:.5rem;background:rgba(255,93,108,.1);color:var(--red)}
.req.ok{background:rgba(46,230,168,.1);color:var(--green)}

.empty{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6rem;padding:3rem 1rem;color:var(--muted2);text-align:center}
.empty b{font-size:1rem;color:var(--muted)}
.empty span{font-size:.8rem}

/* places de membres : libre (pointillé) + achat (verrouillé, cadenas) */
.slotEmpty{display:flex;align-items:center;gap:.7rem;padding:.55rem .7rem;border-radius:.7rem;background:rgba(255,255,255,.012);border:1px dashed var(--stroke2)}
.slotEmpty .sIco{width:2.4rem;height:2.4rem;border-radius:50%;border:1px dashed var(--stroke2);display:flex;align-items:center;justify-content:center;color:var(--muted2);flex-shrink:0}
.slotEmpty .sIco svg{width:1.15rem;height:1.15rem}
.slotEmpty .tx b{display:block;font-size:.82rem;font-weight:700;color:var(--muted)}
.slotEmpty .tx span{display:block;font-size:.66rem;font-weight:600;color:var(--muted2)}
.slotBuy{display:flex;align-items:center;gap:.7rem;padding:.55rem .7rem;border-radius:.7rem;background:rgba(255,194,75,.05);border:1px dashed rgba(255,194,75,.35);cursor:pointer;transition:transform .15s ease,background .15s ease,border-color .15s ease}
.slotBuy:hover{transform:translateY(-2px);background:rgba(255,194,75,.1);border-color:rgba(255,194,75,.55)}
.slotBuy.dis{opacity:.5;cursor:not-allowed;filter:grayscale(.4)}
.slotBuy.dis:hover{transform:none;background:rgba(255,194,75,.05);border-color:rgba(255,194,75,.35)}
.slotBuy .sIco{width:2.4rem;height:2.4rem;border-radius:50%;background:rgba(255,194,75,.12);color:var(--gold);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.slotBuy .sIco svg{width:1.15rem;height:1.15rem}
.slotBuy .tx b{display:block;font-size:.79rem;font-weight:800;color:var(--gold);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.slotBuy .tx span{display:block;font-size:.66rem;font-weight:600;color:var(--muted)}

/* améliorations */
.upgList{display:grid;grid-template-columns:repeat(3,1fr);gap:.7rem;align-items:stretch}
/* variante 4 colonnes (craft d'armes) : minmax(0,1fr) évite le débordement, tuiles compactées */
.upgList.cols4{grid-template-columns:repeat(4,minmax(0,1fr));gap:.6rem}
.upgList.cols4 .upgTile{padding:.7rem;gap:.5rem}
.upgList.cols4 .upgIco{width:2.1rem;height:2.1rem}
.upgList.cols4 .upgIco.ph svg{width:1.1rem;height:1.1rem}
.upgList.cols4 .upgHead .nm{font-size:.84rem;white-space:normal;overflow:visible;line-height:1.15}
.upgList.cols4 .upgHead .chip{font-size:.6rem;padding:.15rem .4rem}
.upgList.cols4 .upgStats{padding:.5rem .55rem}
.upgList.cols4 .upgStats .r{flex-direction:column;align-items:flex-start;gap:.02rem}
.upgTile{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:.9rem;display:flex;flex-direction:column;gap:.65rem;transition:transform .15s ease,border-color .15s ease}
.upgTile:not(.maxed):hover{transform:translateY(-2px);border-color:var(--stroke2)}
.upgTile.maxed{border-color:rgba(46,230,168,.28)}
.upgHead{display:flex;align-items:center;gap:.65rem}
.upgIco{width:2.5rem;height:2.5rem;border-radius:.7rem;object-fit:contain;background:var(--card2);padding:.3rem;flex-shrink:0}
.upgIco.ph{display:flex;align-items:center;justify-content:center;color:var(--acc1);padding:0}
.upgIco.ph svg{width:1.3rem;height:1.3rem}
.upgHead .nm{flex:1;min-width:0;font-size:.92rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.upgHead .chip{flex-shrink:0}
.upgDesc{font-size:.72rem;color:var(--muted);font-weight:500;line-height:1.35;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;min-height:2rem}
.upgStats{display:flex;flex-direction:column;gap:.25rem;background:rgba(255,255,255,.025);border:1px solid var(--stroke);border-radius:.65rem;padding:.55rem .7rem}
.upgStats .r{display:flex;align-items:baseline;justify-content:space-between;gap:.5rem}
.upgStats .r span{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:var(--muted2)}
.upgStats .r b{font-size:.82rem;font-weight:800;white-space:nowrap}
.upgStats .r b.gold{color:var(--gold)}
.upgStats .r b.green{color:var(--green)}
.upgBuy{display:flex;flex-wrap:wrap;gap:.4rem;margin-top:auto}
.upgBuy .btn{flex:1 1 auto;min-width:0;padding:.5rem .4rem;font-size:.74rem;white-space:nowrap}
.upgBuy .chip{width:100%;text-align:center;padding:.5rem}
/* bannière marketing améliorations */
.upgHero{display:flex;align-items:center;gap:1rem;background:linear-gradient(120deg,rgba(255,177,85,.16),rgba(255,77,109,.08) 60%,transparent);border:1px solid var(--stroke);border-radius:1rem;padding:1.1rem 1.2rem;margin-bottom:1rem;position:relative;overflow:hidden}
.upgHero:after{content:'';position:absolute;right:-3rem;top:-3rem;width:12rem;height:12rem;background:radial-gradient(circle,rgba(255,122,72,.2),transparent 65%);pointer-events:none}
.upgHeroIco{width:3rem;height:3rem;border-radius:.85rem;background:var(--grad);display:flex;align-items:center;justify-content:center;color:#fff;flex-shrink:0;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
.upgHeroIco svg{width:1.6rem;height:1.6rem}
.upgHeroTx b{display:block;font-size:1.15rem;font-weight:800}
.upgHeroTx span{display:block;font-size:.8rem;color:var(--muted);font-weight:500;margin-top:.15rem;max-width:38rem;line-height:1.45}
/* carte boost de famille (onglet Améliorations) */
.boostCard{display:flex;align-items:center;gap:.9rem;background:linear-gradient(120deg,rgba(255,194,75,.16),rgba(255,122,72,.06) 60%,transparent);border:1px solid rgba(255,194,75,.3);border-radius:1rem;padding:.85rem 1rem;margin-bottom:1rem}
.boostCard.on{background:linear-gradient(120deg,rgba(46,230,168,.16),rgba(46,230,168,.04) 60%,transparent);border-color:rgba(46,230,168,.35)}
.boostCard .bcIco{font-size:1.5rem;width:2.6rem;height:2.6rem;display:flex;align-items:center;justify-content:center;background:rgba(255,194,75,.14);border-radius:.7rem;flex-shrink:0}
.boostCard.on .bcIco{background:rgba(46,230,168,.14)}
.boostCard .bcTx{flex:1;min-width:0}
.boostCard .bcTx b{display:block;font-size:.92rem;font-weight:800}
.boostCard .bcTx span{display:block;font-size:.77rem;color:var(--muted);margin-top:.1rem}
.boostCard .btn{flex-shrink:0}
/* banque affichée dans le hero du craft d'armes */
.craftBank{margin-left:auto;text-align:right;flex-shrink:0;padding-left:1rem}
.craftBank span{display:block;font-size:.66rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2)}
.craftBank b{display:block;font-size:1.35rem;font-weight:800;margin-top:.1rem}
.craftBank b.green{color:var(--green)}
.craftWarn{display:flex;align-items:center;gap:.6rem;background:rgba(255,77,109,.1);border:1px solid rgba(255,77,109,.3);border-radius:.8rem;padding:.7rem .9rem;margin-bottom:1rem;color:var(--muted);font-size:.82rem;font-weight:600}
.craftWarn svg{width:1.1rem;height:1.1rem;color:#ff4d6d;flex-shrink:0}
.craftNotice{display:flex;align-items:center;gap:.6rem;background:rgba(255,194,75,.09);border:1px solid rgba(255,194,75,.28);border-radius:.8rem;padding:.65rem .9rem;margin-bottom:1rem;color:var(--muted);font-size:.82rem;font-weight:500;line-height:1.4}
.craftNotice b{color:var(--gold);font-weight:800}
.craftNotice svg{width:1.1rem;height:1.1rem;color:var(--gold);flex-shrink:0}
.craftCat{font-size:.68rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--muted2);margin-top:-.2rem}
.upgTile.locked{border-style:dashed;border-color:rgba(255,194,75,.35)}
.upgBuy .btn svg{width:.9rem;height:.9rem;flex-shrink:0}
/* territoires en tuiles */
.terrWho{display:flex;align-items:center;gap:.6rem;min-width:0}
.terrRew{display:flex;flex-wrap:wrap;gap:.35rem;margin-top:auto}
/* voitures : indice "au garage" sur une tuile débloquée */
.chip.garageHint{width:100%;justify-content:center;display:flex;align-items:center;gap:.35rem;padding:.5rem;background:rgba(46,230,168,.1);color:var(--green)}
.chip.garageHint svg{width:.95rem;height:.95rem}
/* carte promo "débloque un rang" (onglet Rangs) */
.rkSideHead{display:flex;align-items:center;justify-content:space-between;font-size:.68rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);padding:.2rem .3rem .5rem}
.rkSideHead span{color:var(--acc1);letter-spacing:.06em}
.rkCap{font-size:.66rem;font-weight:700;color:var(--muted2);text-align:center;margin-top:.55rem}
.rkCapMax{font-size:.7rem;font-weight:700;color:var(--green);text-align:center;margin-top:.6rem;padding:.5rem;background:rgba(46,230,168,.08);border-radius:.6rem}
.rkPromo{margin-top:.6rem;display:flex;gap:.6rem;background:linear-gradient(135deg,rgba(255,194,75,.14),rgba(255,122,72,.06));border:1px dashed rgba(255,194,75,.4);border-radius:.85rem;padding:.75rem;cursor:pointer;transition:transform .15s ease,border-color .15s ease,background .15s ease}
.rkPromo:hover{transform:translateY(-2px);border-color:rgba(255,194,75,.65);background:linear-gradient(135deg,rgba(255,194,75,.2),rgba(255,122,72,.1))}
.rkPromo.dis{opacity:.55;cursor:not-allowed;filter:grayscale(.35)}
.rkPromo.dis:hover{transform:none}
.rkPromoIco{width:2.2rem;height:2.2rem;border-radius:.6rem;background:rgba(255,194,75,.16);color:var(--gold);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.rkPromoIco svg{width:1.1rem;height:1.1rem}
.rkPromoTx{min-width:0}
.rkPromoTx b{display:block;font-size:.86rem;font-weight:800;color:var(--gold)}
.rkPromoTx span{display:block;font-size:.68rem;font-weight:500;color:var(--muted);line-height:1.35;margin-top:.1rem}
.rkPromoPrice{display:flex!important;align-items:center;gap:.25rem;font-size:.74rem!important;font-weight:800!important;color:var(--gold)!important;margin-top:.4rem!important}
.rkPromoPrice svg{width:.9rem;height:.9rem}

/* chat */
#chatList{display:flex;flex-direction:column;gap:.5rem;padding:.7rem;overflow-y:auto;flex:1;min-height:0}
.cMsg{background:rgba(255,255,255,.04);border-radius:.7rem;padding:.5rem .7rem;max-width:92%;align-self:flex-start}
.cMsg .cTop{display:flex;align-items:baseline;gap:.5rem}
.cMsg .cTop b{font-size:.75rem}
.cMsg .cTop span{font-size:.62rem;color:var(--muted2);font-weight:600}
.cMsg p{font-size:.82rem;color:var(--txt);font-weight:500;word-wrap:break-word;-webkit-user-select:text;user-select:text}
#chatIn{display:flex;gap:.5rem;padding:.7rem;border-top:1px solid var(--stroke);flex-shrink:0}
#chatIn input{flex:1;background:rgba(255,255,255,.05);border:1px solid var(--stroke);border-radius:.6rem;padding:.55rem .8rem;color:var(--txt);font-size:.82rem;outline:none;font-weight:600}
#chatIn input:focus{border-color:var(--stroke2)}

/* menu contextuel */
#ctx{position:absolute;background:#1b2142;border:1px solid var(--stroke2);border-radius:.7rem;box-shadow:0 .6rem 1.4rem rgba(0,0,0,.55);z-index:60;min-width:11rem;overflow:hidden;display:none}
#ctx .ci{padding:.65rem .9rem;font-size:.82rem;font-weight:700;cursor:pointer;color:var(--txt)}
#ctx .ci:hover{background:var(--card2)}
#ctx .ci.red{color:var(--red)}

/* modal generique */
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,8,18,.62);display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .18s ease;z-index:80}
#modal.open{opacity:1;pointer-events:auto}
#mCard{width:30rem;max-width:92%;max-height:85%;overflow-y:auto;background:linear-gradient(165deg,#1d2348,#131734);border:1px solid var(--stroke2);border-radius:1rem;box-shadow:0 .9rem 2rem rgba(0,0,0,.55);padding:1.3rem;transform:scale(.93) translateY(.6rem);transition:transform .22s cubic-bezier(.2,.85,.3,1.12)}
#modal.open #mCard{transform:scale(1) translateY(0)}
#mCard h2{font-size:1.05rem;font-weight:800;margin-bottom:.4rem}
#mCard .mDesc{font-size:.82rem;color:var(--muted);font-weight:500;margin-bottom:1rem;line-height:1.45}
#mCard .cta{display:flex;gap:.6rem;justify-content:flex-end;margin-top:1.1rem}
#mCard .scTop{display:flex;align-items:center;gap:.85rem;margin-bottom:.9rem}
#mCard .scIco{width:3rem;height:3rem;border-radius:.9rem;background:var(--grad);color:#fff;display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#mCard .scIco svg{width:1.7rem;height:1.7rem}
#mCard .scLead{font-size:.78rem;color:var(--muted);font-weight:600;margin-top:.1rem}
#mCard .scUrl{display:block;margin-top:.7rem;padding:.5rem .7rem;background:rgba(255,194,75,.1);border:1px solid rgba(255,194,75,.28);border-radius:.55rem;color:var(--gold);font-weight:800;font-size:.82rem;text-align:center;letter-spacing:.02em}
.selList{display:flex;flex-direction:column;gap:.4rem;max-height:16rem;overflow-y:auto;margin-top:.4rem}
.logList{display:flex;flex-direction:column;gap:.3rem;max-height:22rem;overflow-y:auto;margin:.2rem -.2rem 0;padding:0 .2rem}
.logRow{display:flex;gap:.7rem;align-items:baseline;padding:.5rem .6rem;background:var(--card);border:1px solid var(--stroke);border-radius:.6rem}
.logTime{flex-shrink:0;font-size:.66rem;font-weight:800;letter-spacing:.03em;text-transform:uppercase;color:var(--muted2);min-width:5.5rem}
.logTx{font-size:.82rem;color:var(--muted);line-height:1.4}
.logTx b{color:var(--txt);font-weight:700}

/* inbox */
#inboxPop{position:absolute;top:4.9rem;right:4.6rem;width:24rem;max-height:26rem;background:#181e3e;border:1px solid var(--stroke2);border-radius:1rem;box-shadow:0 .8rem 1.8rem rgba(0,0,0,.6);z-index:70;display:none;flex-direction:column;overflow:hidden}
#inboxPop.open{display:flex}
#inboxPop .ih{padding:.8rem 1rem;border-bottom:1px solid var(--stroke);font-weight:800;font-size:.85rem;flex-shrink:0}
#inboxList{overflow-y:auto;padding:.6rem;display:flex;flex-direction:column;gap:.5rem}
.inb{background:rgba(255,255,255,.04);border:1px solid var(--stroke);border-radius:.7rem;padding:.6rem .8rem}
.inb .it{display:flex;align-items:baseline;gap:.5rem}
.inb .it b{font-size:.72rem;letter-spacing:.08em;text-transform:uppercase;color:var(--acc1)}
.inb .it span{margin-left:auto;font-size:.62rem;color:var(--muted2);font-weight:600;white-space:nowrap}
.inb p{font-size:.78rem;color:var(--txt);font-weight:500;margin:.3rem 0 .5rem;line-height:1.4}
.inb .ib{display:flex;gap:.4rem;justify-content:flex-end}

/* succes (tuiles, affichage progressif par chaîne) */
.achGrid{display:grid;grid-template-columns:repeat(3,1fr);gap:.7rem;align-items:stretch}
.achTile{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:.9rem;display:flex;flex-direction:column;gap:.6rem;transition:transform .15s ease,border-color .15s ease}
.achTile:not(.done):hover{transform:translateY(-2px);border-color:var(--stroke2)}
.achTile.done{border-color:rgba(46,230,168,.28);background:linear-gradient(160deg,rgba(46,230,168,.06),transparent 60%)}
.achHead{display:flex;align-items:center;gap:.65rem}
.achIco{width:2.5rem;height:2.5rem;object-fit:contain;border-radius:.7rem;background:var(--card2);padding:.3rem;flex-shrink:0}
.achIco.ph{display:flex;align-items:center;justify-content:center;color:var(--gold);padding:0}
.achIco.ph svg{width:1.3rem;height:1.3rem}
.achNm{flex:1;min-width:0;font-size:.92rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.achNm .achTier{display:block;font-size:.66rem;font-weight:700;color:var(--muted2);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.achHead .chip{flex-shrink:0}
.achDesc{font-size:.74rem;color:var(--muted);font-weight:500;line-height:1.4;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;min-height:2.05rem}
.achRewards{display:flex;align-items:center;gap:.35rem;flex-wrap:wrap;margin-top:.1rem}
.achRewLbl{font-size:.66rem;font-weight:800;color:var(--muted2);letter-spacing:.04em;text-transform:uppercase}
.aBar{height:1rem;border-radius:.45rem;background:rgba(255,255,255,.06);overflow:hidden;position:relative;margin-top:auto}
.aBar i{display:block;height:100%;border-radius:.45rem;background:var(--grad)}
.aBar.full i{background:linear-gradient(90deg,#2ee6a8,#1fb489)}
.aBar em{position:absolute;left:.55rem;top:0;bottom:0;display:flex;align-items:center;font-style:normal;font-size:.64rem;font-weight:800;color:#fff;text-shadow:0 1px 2px rgba(0,0,0,.6)}
.aBar u{position:absolute;right:.55rem;top:0;bottom:0;display:flex;align-items:center;text-decoration:none;font-size:.64rem;font-weight:800;color:#fff;text-shadow:0 1px 2px rgba(0,0,0,.6)}

/* rangs */
#ranksWrap{display:flex;gap:.9rem;height:100%;min-height:0}
#rkSide{width:14rem;flex-shrink:0;display:flex;flex-direction:column;gap:.4rem;overflow-y:auto}
.rk{display:flex;align-items:center;gap:.6rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:.6rem .7rem;cursor:pointer;transition:all .12s}
.rk:hover{border-color:var(--stroke2)}
.rk.on{background:var(--card2);border-color:var(--acc2)}
.rk .sw{width:.9rem;height:.9rem;border-radius:.3rem;flex-shrink:0}
.rk b{flex:1;min-width:0;font-size:.82rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rk .mv{display:flex;flex-direction:column;gap:.1rem}
.rk .mv i{width:1.15rem;height:.95rem;border-radius:.3rem;background:var(--card2);color:var(--muted);display:flex;align-items:center;justify-content:center;font-style:normal;font-size:.6rem;cursor:pointer}
.rk .mv i:hover{color:var(--txt);background:var(--stroke2)}
#rkEdit{flex:1;min-width:0;overflow-y:auto;background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:1.1rem}
.permCat{margin-bottom:1rem}
.permCat h4{font-size:.68rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2);margin-bottom:.45rem}
.perm{display:flex;align-items:center;justify-content:space-between;padding:.5rem .7rem;border-radius:.6rem;background:rgba(255,255,255,.03);margin-bottom:.3rem}
.perm span{font-size:.82rem;font-weight:600}
.tgl{width:2.6rem;height:1.35rem;border-radius:.7rem;background:rgba(255,255,255,.1);position:relative;cursor:pointer;transition:background .15s;flex-shrink:0}
.tgl:after{content:'';position:absolute;left:.18rem;top:.18rem;width:1rem;height:1rem;border-radius:50%;background:#fff;transition:left .15s}
.tgl.on{background:var(--acc2)}
.tgl.on:after{left:1.42rem}
.palette{display:flex;flex-wrap:wrap;gap:.45rem}
.palette i{width:1.7rem;height:1.7rem;border-radius:50%;cursor:pointer;border:.18rem solid transparent;transition:transform .12s}
.palette i:hover{transform:scale(1.12)}
.palette i.on{border-color:#fff}
#saveBar{position:absolute;left:50%;bottom:1.1rem;transform:translateX(-50%) translateY(5rem);background:rgba(24,30,62,.97);border:1px solid var(--stroke2);border-radius:.9rem;box-shadow:0 .6rem 1.4rem rgba(0,0,0,.55);padding:.7rem 1rem;display:flex;align-items:center;gap:.9rem;z-index:40;transition:transform .25s ease}
#saveBar.show{transform:translateX(-50%) translateY(0)}
#saveBar span{font-size:.82rem;font-weight:700;color:var(--gold)}

/* territoires / classements / alliances */
.tRow{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;margin-bottom:.6rem;overflow:hidden}
.tRow .tTop{display:flex;align-items:center;gap:.7rem;padding:.7rem .9rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.02)}
.tRow .tTop .bar{width:.28rem;height:1.3rem;border-radius:.2rem;flex-shrink:0}
.tRow .tTop b{font-size:.9rem}
.tRow .tTop .rgt{margin-left:auto;font-size:.7rem;color:var(--muted2);font-weight:600;white-space:nowrap}
.tRow .tBody{display:flex;align-items:center;gap:.9rem;padding:.8rem .9rem}
.tRow .tBody .who{flex:1;min-width:0;display:flex;align-items:center;gap:.7rem}
.gAva{width:2.6rem;height:2.6rem;border-radius:.8rem;background:var(--card2);display:flex;align-items:center;justify-content:center;font-weight:800;color:var(--acc1);overflow:hidden;flex-shrink:0}
.gAva img{width:100%;height:100%;object-fit:cover}
.who .wtx{min-width:0}
.who .wtx b{display:block;font-size:.85rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.who .wtx span{display:block;font-size:.68rem;color:var(--muted2);font-weight:700}
.rewards{display:flex;gap:.35rem;flex-wrap:wrap;justify-content:flex-end;align-items:center}

/* classements (top 10 en colonnes) */
.lbGrid{display:grid;gap:.9rem;align-items:start}
.lbCol{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;overflow:hidden;display:flex;flex-direction:column}
.lbHead{display:flex;align-items:center;gap:.6rem;padding:.85rem 1rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.02);flex-shrink:0}
.lbHead .bar{width:.28rem;height:1.3rem;border-radius:.2rem;flex-shrink:0}
.lbHead b{font-size:.9rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.lbList{padding:.55rem;display:flex;flex-direction:column;gap:.35rem}
.lbRow{display:flex;align-items:center;gap:.55rem;padding:.45rem .55rem;border-radius:.6rem;background:rgba(255,255,255,.03);border:1px solid transparent}
.lbRow .lbRank{width:1.4rem;text-align:center;font-weight:800;font-size:.82rem;color:var(--muted2);flex-shrink:0}
.lbRow.m1{background:linear-gradient(90deg,rgba(255,194,75,.18),rgba(255,194,75,.03));border-color:rgba(255,194,75,.32)}
.lbRow.m1 .lbRank{color:var(--gold)}
.lbRow.m2{background:linear-gradient(90deg,rgba(201,212,239,.15),transparent)}
.lbRow.m2 .lbRank{color:#c9d4ef}
.lbRow.m3{background:linear-gradient(90deg,rgba(226,154,99,.15),transparent)}
.lbRow.m3 .lbRank{color:#e29a63}
.lbRow.mine{outline:1px solid var(--acc2);outline-offset:-1px}
.gAva.sm{width:1.9rem;height:1.9rem;border-radius:.5rem;font-size:.8rem}
.lbTx{flex:1;min-width:0}
.lbTx b{font-size:.8rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;display:block}
.lbVal{font-size:.76rem;font-weight:800;white-space:nowrap;flex-shrink:0}

/* toast */
#toast{position:absolute;bottom:1.2rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:90;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}

/* admin */
.admStats{display:grid;grid-template-columns:repeat(4,1fr);gap:.7rem;margin-bottom:1rem}
.admAct{display:grid;grid-template-columns:repeat(5,1fr);gap:.6rem}
.admAct .btn{flex-direction:column;padding:.9rem .5rem;font-size:.72rem;gap:.35rem}
.backBtn{display:inline-flex;align-items:center;gap:.4rem;color:var(--muted);font-size:.8rem;font-weight:800;cursor:pointer;margin-bottom:.9rem;padding:.4rem .7rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke)}
.backBtn:hover{color:var(--txt);border-color:var(--stroke2)}

/* create */
.createWrap{display:flex;flex-direction:column;align-items:center;text-align:center;justify-content:center;min-height:100%;padding:1.5rem 1rem;gap:.25rem}
.createIco{width:4rem;height:4rem;border-radius:1.1rem;background:var(--grad);display:flex;align-items:center;justify-content:center;color:#fff;margin-bottom:.7rem;box-shadow:0 .5rem 1.4rem rgba(255,99,79,.35)}
.createIco svg{width:2rem;height:2rem}
.createTitle{font-size:1.7rem;font-weight:800}
.createDesc{font-size:.88rem;color:var(--muted);font-weight:500;max-width:32rem;line-height:1.55;margin:.4rem 0 1.5rem}
.payGrid{display:grid;grid-template-columns:1fr 1fr;gap:1rem;width:100%;max-width:34rem}
.payCard{background:var(--card);border:1px solid var(--stroke);border-radius:1.1rem;padding:1.5rem 1.1rem;display:flex;flex-direction:column;align-items:center;text-align:center;gap:.45rem}
.payCard.clk{cursor:pointer;transition:transform .15s ease,border-color .15s ease,background .15s ease}
.payCard.clk:hover{transform:translateY(-3px);border-color:var(--stroke2);background:var(--card2)}
.payCard.sun{border-color:rgba(255,194,75,.28)}
.payCard.off{opacity:.5;cursor:not-allowed}
.payIco{width:3.2rem;height:3.2rem;border-radius:.85rem;display:flex;align-items:center;justify-content:center;background:var(--card2);margin-bottom:.25rem}
.payIco svg{width:1.7rem;height:1.7rem}
.payIco.money{color:var(--green);background:rgba(46,230,168,.12)}
.payIco.sun{color:var(--gold);background:rgba(255,194,75,.12)}
.payName{font-size:.9rem;font-weight:800}
.payBig{font-size:1.5rem;font-weight:800;line-height:1.1}
.payBig.green{color:var(--green)}
.payBig.gold{color:var(--gold)}
.paySub{font-size:.74rem;color:var(--muted);font-weight:600}
.payCard.off .paySub{color:var(--red)}
.btn.gold{background:linear-gradient(135deg,#ffc24b,#ff9a2b);color:#2a1a05;box-shadow:0 .35rem 1.2rem rgba(255,170,60,.28)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <aside id="side">
        <div id="brand">
            <div id="brandLogo"></div>
            <div id="brandTx"><div id="gName"></div><div id="gSub"></div></div>
        </div>
        <div id="lvlBox">
            <div id="lvlTop"><b id="lvlTxt"></b><span id="xpTxt"></span></div>
            <div id="lvlBar"><div id="lvlFill"></div></div>
        </div>
        <nav id="tabs"></nav>
        <div id="sideFoot">
            <div id="pAva"></div>
            <div id="pTx"><div id="pName"></div><div id="pMoney"></div></div>
        </div>
    </aside>
    <main id="main">
        <header id="top">
            <div id="topTitles"><h1 id="tabTitle"></h1><p id="tabSub"></p></div>
            <div class="searchWrap" id="searchWrap"><span id="searchIco"></span><input id="search" placeholder="Rechercher..."></div>
            <button class="iconBtn" id="inboxBtn"></button>
            <button class="iconBtn" id="closeBtn"></button>
        </header>
        <section id="content"></section>
        <div id="saveBar"><span id="saveTxt"></span><button class="btn ghost sm" id="saveReset">Annuler</button><button class="btn green sm" id="saveGo">Enregistrer</button></div>
    </main>
    <div id="inboxPop"><div class="ih" id="inboxHead"></div><div id="inboxList"></div></div>
    <div id="ctx"></div>
    <div id="modal"><div id="mCard"></div></div>
    <div id="toast"></div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- utils ---------- */
function esc(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;')}
function $(id){return document.getElementById(id)}
function snd(){try{gmod.PlaySound('click')}catch(e){}}
function bridge(fn){return function(){snd();try{fn.apply(null,arguments)}catch(e){}}}
var ICONS = {
    home:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9.5 12 3l9 6.5V21a1 1 0 0 1-1 1h-5v-7h-6v7H4a1 1 0 0 1-1-1z"/></svg>',
    users:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>',
    box:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>',
    trophy:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 21h8"/><path d="M12 17v4"/><path d="M7 4h10v6a5 5 0 0 1-10 0z"/><path d="M17 5h3a1 1 0 0 1 1 1 5 5 0 0 1-4 4.9"/><path d="M7 5H4a1 1 0 0 0-1 1 5 5 0 0 0 4 4.9"/></svg>',
    hands:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 17a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2v-5l4-8h8"/><path d="M13 7a2 2 0 0 1 2-2h5a2 2 0 0 1 2 2v5l-4 8h-8"/></svg>',
    chart:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="20" x2="12" y2="10"/><line x1="18" y1="20" x2="18" y2="4"/><line x1="6" y1="20" x2="6" y2="16"/></svg>',
    flag:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg>',
    gear:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82v.08a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>',
    shield:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>',
    star:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>',
    wallet:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12V7H5a2 2 0 0 1 0-4h14v4"/><path d="M3 5v14a2 2 0 0 0 2 2h16v-5"/><path d="M18 12a2 2 0 0 0 0 4h4v-4z"/></svg>',
    coin:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M14.8 9.3a3 3 0 0 0-2.8-1.8c-1.5 0-2.7.9-2.7 2s1.2 2 2.7 2 2.7.9 2.7 2-1.2 2-2.7 2a3 3 0 0 1-2.8-1.8"/><path d="M12 6v1.5M12 16.5V18"/></svg>',
    lock:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>',
    userPlus:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M15 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/></svg>',
    upgrade:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 19V6"/><path d="M5 12l7-7 7 7"/><path d="M5 20h14"/></svg>',
    arrowR:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><line x1="5" y1="12" x2="19" y2="12"/><polyline points="13 6 19 12 13 18"/></svg>',
    plus:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>',
    x:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>',
    bell:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>',
    search:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>',
    send:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/></svg>',
    back:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>',
    crown:'<svg viewBox="0 0 24 24" fill="currentColor"><path d="M2 8l4.5 3L12 4l5.5 7L22 8l-2 11H4z"/></svg>',
    weapon:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 8h13l3 3v2h-5l-2 3H8l-1-3H3z"/><path d="M7 13v4"/><path d="M19 11l2-2"/></svg>',
    car:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13"/><path d="M4 13h16a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1H9v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1z"/><path d="M7 16h.01M17 16h.01"/></svg>',
    swords:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M14.5 17.5 3 6V3h3l11.5 11.5"/><path d="m13 19 6-6"/><path d="m16 16 4 4"/><path d="m19 21 2-2"/><path d="M14.5 6.5 18 3h3v3l-3.5 3.5"/><path d="m5 14 4 4"/><path d="m7 17-4 4"/><path d="m3 19 2 2"/></svg>'
};
var TABICONS = {home:'home',members:'users',upgrades:'upgrade',craft:'weapon',cars:'car',achievements:'trophy',associations:'swords',leaderboards:'chart',territories:'flag',ranks:'shield',create:'star',admin:'shield'};
var PALETTE = ['#f44336','#e91e63','#9c27b0','#673ab7','#3f51b5','#2196f3','#03a9f4','#00bcd4','#009688','#4caf50','#8bc34a','#cddc39','#ffeb3b','#ffc107','#ff9800','#ff5722','#bdc3c7','#ffffff'];

var state = {tab:null, search:'', sort:'asc', roles:null, rolesDirty:false, rkSel:0, settingsName:null, admView:'list', admGang:null, createName:'', createColor:null, _members:[], _assocs:[], _admGangs:[]};

function toast(t){var el=$('toast');el.textContent=t;el.classList.add('show');clearTimeout(state._tt);state._tt=setTimeout(function(){el.classList.remove('show')},2400)}
window.SG_Toast = toast;

/* ---------- modal generique ---------- */
function closeModal(){$('modal').classList.remove('open')}
function modal(html){var c=$('mCard');c.innerHTML=html;$('modal').classList.add('open');return c}
/* modal marketing : pas assez de Suncoins -> boutique */
function suncoinModal(){
    var url=(DATA.config&&DATA.config.shopURL)||'';
    var c=modal('<div class="scTop"><div class="scIco">'+ICONS.coin+'</div><div><h2 style="margin:0">Pas assez de Suncoins</h2><div class="scLead">Recharge et reviens plus fort</div></div></div>'
        +'<div class="mDesc">Il te manque des <b style="color:var(--gold)">Suncoins</b> pour débloquer ça. Procure-t’en sur notre boutique — <b>livraison instantanée en jeu</b>, puis reviens dominer la carte !'
        +(url?'<div class="scUrl">'+esc(url)+'</div>':'')+'</div>'
        +'<div class="cta"><button class="btn ghost" id="mNo">Plus tard</button>'+(url?'<button class="btn gold" id="scBuy">'+ICONS.coin+' Acheter des Suncoins</button>':'')+'</div>');
    c.querySelector('#mNo').onclick=function(){snd();closeModal()};
    if(c.querySelector('#scBuy'))c.querySelector('#scBuy').onclick=function(){snd();try{gmod.OpenSuncoinShop()}catch(e){}};
}
$('modal').onclick=function(e){if(e.target===this)closeModal()};
function mConfirm(title,desc,okLabel,okClass,cb){
    var c=modal('<h2>'+esc(title)+'</h2><div class="mDesc">'+esc(desc)+'</div><div class="cta"><button class="btn ghost" id="mNo">Annuler</button><button class="btn '+(okClass||'go')+'" id="mOk">'+esc(okLabel||'Confirmer')+'</button></div>');
    c.querySelector('#mNo').onclick=function(){snd();closeModal()};
    c.querySelector('#mOk').onclick=function(){snd();closeModal();cb()};
}
function mPrompt(title,desc,placeholder,numeric,cb){
    var c=modal('<h2>'+esc(title)+'</h2><div class="mDesc">'+esc(desc)+'</div><input class="tIn" id="mIn" placeholder="'+esc(placeholder||'')+'"><div class="cta"><button class="btn ghost" id="mNo">Annuler</button><button class="btn go" id="mOk">Valider</button></div>');
    var inp=c.querySelector('#mIn');inp.focus();
    var go=function(){
        var v=inp.value;
        if(numeric){v=parseInt(String(v).replace(/[^0-9]/g,''),10);if(!v||v<=0){toast('Montant invalide');return}}
        else{v=String(v).trim();if(v==''){toast('Champ vide');return}}
        snd();closeModal();cb(v);
    };
    inp.onkeydown=function(e){if(e.key==='Enter')go()};
    c.querySelector('#mNo').onclick=function(){snd();closeModal()};
    c.querySelector('#mOk').onclick=go;
}
function mSelect(title,desc,items,cb){
    var html='<h2>'+esc(title)+'</h2><div class="mDesc">'+esc(desc)+'</div><div class="selList">';
    items.forEach(function(it,i){
        html+='<div class="row click" data-i="'+i+'"><div class="ava" style="color:'+(it.color||'var(--acc1)')+'">'+esc(String(it.label||'?').charAt(0).toUpperCase())+'</div><div class="tx"><b>'+esc(it.label)+'</b>'+(it.sub?'<span style="color:var(--muted2)">'+esc(it.sub)+'</span>':'')+'</div></div>';
    });
    html+='</div><div class="cta"><button class="btn ghost" id="mNo">Annuler</button></div>';
    var c=modal(html);
    c.querySelector('#mNo').onclick=function(){snd();closeModal()};
    c.querySelectorAll('[data-i]').forEach(function(el){
        el.onclick=function(){snd();closeModal();cb(items[parseInt(el.dataset.i,10)])};
    });
}

/* ---------- menu contextuel ---------- */
function ctx(x,y,items){
    var el=$('ctx');el.innerHTML='';
    items.forEach(function(it){
        var d=document.createElement('div');d.className='ci'+(it.red?' red':'');d.textContent=it.label;
        d.onclick=function(e){e.stopPropagation();el.style.display='none';snd();it.fn()};
        el.appendChild(d);
    });
    el.style.display='block';
    var r=$('window').getBoundingClientRect();
    var mw=el.offsetWidth,mh=el.offsetHeight;
    el.style.left=Math.min(x-r.left,r.width-mw-10)+'px';
    el.style.top=Math.min(y-r.top,r.height-mh-10)+'px';
}
document.addEventListener('click',function(){$('ctx').style.display='none'});

/* ---------- sidebar ---------- */
function renderSidebar(){
    var g=DATA.gang;
    var lg=$('brandLogo');
    var initial=g?String(g.name||'?').charAt(0).toUpperCase():'+';
    if(DATA.menuLogo){
        lg.className='';
        lg.innerHTML='<img src="'+esc(DATA.menuLogo)+'">';
        var im=lg.querySelector('img');
        im.onerror=function(){lg.className='fallback';lg.textContent=initial};
    }else{
        lg.className='fallback';
        lg.textContent=initial;
    }
    $('gName').textContent = g?g.name:'Aucune famille';
    $('gSub').textContent = g?('Famille · ID '+DATA.gangId):'Rejoins ou crée la tienne';
    if(g){
        $('lvlBox').style.display='block';
        $('lvlTxt').textContent='NIVEAU '+g.level;
        $('xpTxt').textContent=g.xp.curFmt+' / '+g.xp.goalFmt+' XP';
        $('lvlFill').style.width=g.xp.pct+'%';
    }else{$('lvlBox').style.display='none'}
    $('pAva').textContent=String(DATA.me.name||'?').charAt(0).toUpperCase();
    $('pName').textContent=DATA.me.name;
    $('pMoney').textContent=DATA.me.moneyFmt;
    var nav=$('tabs');nav.innerHTML='';
    DATA.tabs.forEach(function(t){
        var d=document.createElement('div');
        d.className='tab'+(t.id===state.tab?' on':'')+(t.id==='admin'?' admin':'');
        d.innerHTML=(ICONS[TABICONS[t.id]]||ICONS.home)+'<span>'+esc(t.name)+'</span>';
        d.onclick=function(){snd();openTab(t.id)};
        nav.appendChild(d);
    });
    var n=(DATA.inbox||[]).length;
    $('inboxBtn').innerHTML=ICONS.bell+(n>0?'<span class="bdgN">'+n+'</span>':'');
}

/* ---------- inbox ---------- */
function renderInbox(){
    var list=$('inboxList');var entries=DATA.inbox||[];
    $('inboxHead').textContent='Boîte de réception · '+entries.length+' message'+(entries.length>1?'s':'');
    if(!entries.length){list.innerHTML='<div class="empty"><b>Aucune notification</b><span>Tout est calme pour le moment.</span></div>';return}
    var html='';
    entries.forEach(function(e,i){
        html+='<div class="inb"><div class="it"><b>'+esc(e.header)+'</b><span>'+esc(e.timeAgo)+'</span></div><p>'+esc(e.desc)+'</p><div class="ib">';
        if(e.canDecline)html+='<button class="btn red sm" data-dec="'+i+'">Refuser</button>';
        if(e.canAccept)html+='<button class="btn green sm" data-acc="'+i+'">Accepter</button>';
        html+='</div></div>';
    });
    list.innerHTML=html;
    list.querySelectorAll('[data-acc]').forEach(function(b){b.onclick=bridge(function(){var e=entries[parseInt(b.dataset.acc,10)];gmod.InboxAccept(String(e.rk),e.key)})});
    list.querySelectorAll('[data-dec]').forEach(function(b){b.onclick=bridge(function(){var e=entries[parseInt(b.dataset.dec,10)];gmod.InboxDecline(String(e.rk),e.key)})});
}
$('inboxBtn').onclick=function(e){e.stopPropagation();snd();var p=$('inboxPop');p.classList.toggle('open');if(p.classList.contains('open'))renderInbox()};
document.addEventListener('click',function(e){var p=$('inboxPop');if(p.classList.contains('open')&&!p.contains(e.target)&&e.target.id!=='inboxBtn')p.classList.remove('open')});

/* ---------- tabs ---------- */
var TABMETA = {
    home:{t:'Accueil',s:'Vue d’ensemble de ta famille',search:false},
    members:{t:'Membres',s:'Gestion des membres de la famille',search:true},
    upgrades:{t:'Améliorations',s:'Boostez votre famille',search:false},
    craft:{t:'Craft d’armes',s:'Fabrique des armes avec la banque de la famille',search:false},
    cars:{t:'Voitures',s:'Débloque des voitures, fais-les apparaître au garage',search:false},
    achievements:{t:'Succès',s:'Objectifs et récompenses de famille',search:false},
    associations:{t:'Guerres',s:'Déclare la guerre aux familles rivales',search:true},
    leaderboards:{t:'Classements',s:'Les meilleures familles du serveur',search:false},
    territories:{t:'Territoires',s:'Zones de contrôle sur la carte',search:false},
    ranks:{t:'Rangs',s:'Rôles, couleurs et permissions',search:false},
    create:{t:'Créer une famille',s:'Fonde ta propre famille',search:false},
    admin:{t:'Administration',s:'Gestion des familles du serveur',search:true}
};
function openTab(id){
    state.tab=id;state.search='';$('search').value='';
    if(id==='admin'){state.admView='list';try{gmod.AdminSearch('')}catch(e){}}
    if(id==='associations'){try{gmod.AssocSearch('')}catch(e){}}
    if(id==='leaderboards'){try{gmod.RefreshLeaderboards()}catch(e){}}
    renderSidebar();renderContent();
}
function renderContent(){
    var meta=TABMETA[state.tab]||{t:'',s:''};
    $('tabTitle').textContent=meta.t;$('tabSub').textContent=meta.s;
    $('searchWrap').className='searchWrap'+(meta.search?' show':'');
    $('saveBar').classList.remove('show');
    var r={home:rHome,members:rMembers,upgrades:rUpgrades,craft:rCraft,cars:rCars,achievements:rAch,associations:rAssoc,leaderboards:rBoards,territories:rTerr,ranks:rRanks,create:rCreate,admin:rAdmin}[state.tab];
    $('content').innerHTML=r?r():'';
    var b={home:bHome,members:bMembers,upgrades:bUpgrades,craft:bCraft,cars:bCars,associations:bAssoc,ranks:bRanks,create:bCreate,admin:bAdmin}[state.tab];
    if(b)b();
}
$('search').oninput=function(){state.search=this.value;if(state.tab==='members')renderContent()};
$('search').onkeydown=function(e){
    if(e.key!=='Enter')return;
    if(state.tab==='associations'){try{gmod.AssocSearch(state.search)}catch(x){}toast('Recherche...')}
    if(state.tab==='admin'){state.admView='list';try{gmod.AdminSearch(state.search)}catch(x){}toast('Recherche...')}
};

/* ---------- helpers rendu ---------- */
function memberRow(m,extraCls){
    return '<div class="row click '+(extraCls||'')+'" data-sid="'+esc(m.sid)+'">'
        +'<div class="ava" style="background:linear-gradient(135deg,'+m.rankCss+'33,rgba(255,255,255,.06));color:#fff">'+esc(String(m.name||'?').charAt(0).toUpperCase())+'<span class="dot'+(m.online?' on':'')+'"></span></div>'
        +'<div class="tx"><b>'+esc(m.name)+(m.isOwner?'<span class="crown">'+ICONS.crown+'</span>':'')+'</b><span style="color:'+m.rankCss+'">'+esc(m.rankName)+'</span></div>'
        +(m.online?'<span class="chip green">En ligne</span>':'<span class="chip">Hors ligne</span>')
        +'</div>';
}
function sortedMembers(){
    var ms=(DATA.gang?DATA.gang.members:[]).slice();
    ms.sort(function(a,b){
        var av=a.rankId+(a.online?0:100),bv=b.rankId+(b.online?0:100);
        return state.sort==='desc'?(bv-av):(av-bv);
    });
    if(state.search){var q=state.search.toLowerCase();ms=ms.filter(function(m){return String(m.name).toLowerCase().indexOf(q)>=0})}
    return ms;
}
function memberCtx(m,x,y){
    var items=[];
    if(DATA.me.perms.ChangePlayerRoles){
        items.push({label:'Modifier le rang',fn:function(){
            mSelect('Modifier le rang','Nouveau rang pour '+m.name+' :',DATA.gang.roles.map(function(r){return {label:r.name,color:r.css,id:r.id}}),function(it){
                if(it.id===m.rankId){toast('Le joueur est déjà de ce rang');return}
                try{gmod.SetRank(m.sid,it.id)}catch(e){}
            });
        }});
    }
    if(DATA.me.perms.KickPlayers&&!m.isOwner){
        items.push({label:'Expulser',red:true,fn:function(){
            mConfirm('Expulser','Êtes-vous sûr de vouloir virer '+m.name+' de la famille ?','Expulser','red',function(){try{gmod.Kick(m.sid)}catch(e){}});
        }});
    }
    if(items.length)ctx(x,y,items);
}
function bindMemberRows(root,list){
    root.querySelectorAll('[data-sid]').forEach(function(el){
        el.onclick=function(e){
            e.stopPropagation();snd();
            var m=list.filter(function(x){return x.sid===el.dataset.sid})[0];
            if(m)memberCtx(m,e.clientX,e.clientY);
        };
    });
}
function inviteFlow(){
    var opts=(DATA.playersOnline||[]).map(function(p){return {label:p.name,sub:p.sid,sid:p.sid}});
    if(!opts.length){toast('Aucun joueur invitable en ligne');return}
    mSelect('Inviter un joueur','Quel joueur souhaitez-vous inviter ?',opts,function(it){
        try{gmod.Invite(it.sid)}catch(e){}
        toast('Invitation envoyée à '+it.label);
    });
}

/* ---------- ACCUEIL ---------- */
function rHome(){
    var g=DATA.gang;if(!g)return '';
    var online=g.members.filter(function(m){return m.online}).length;
    var html='<div class="stats c3">'
        +'<div class="stat"><div class="lab">Membres</div><div class="val">'+g.members.length+' / '+g.maxMembers+'</div><div class="sub"><b>'+online+'</b> en ligne</div></div>'
        +'<div class="stat g"><div class="lab">Banque</div><div class="val">'+esc(g.moneyFmt)+'</div><div class="sub">Plafond : '+esc(g.maxBalanceFmt)+'</div></div>'
        +'<div class="stat v"><div class="lab">Niveau '+g.level+(DATA.boost&&DATA.boost.active?' <span class="chip green" style="padding:.05rem .35rem">⚡ x'+DATA.boost.xpMult+'</span>':'')+'</div><div class="val">'+esc(g.xp.curFmt)+' XP</div><div class="miniBar"><i style="width:'+g.xp.pct+'%"></i></div><div class="sub">'+esc(g.xp.goalFmt)+' XP pour le niveau '+(g.level+1)+'</div></div>'
        +'</div>';
    html+='<div class="cols" style="grid-template-columns:1.15fr 1.5fr 1fr;height:calc(100% - 8.2rem)">';
    /* membres */
    html+='<div class="card"><div class="cardHead">'+ICONS.users+'Membres<span class="chip">'+g.members.length+'</span></div><div class="list" id="homeMembers">';
    sortedMembers().forEach(function(m){html+=memberRow(m)});
    html+='</div></div>';
    /* chat */
    html+='<div class="card"><div class="cardHead">'+ICONS.send+'Chat de la famille</div><div id="chatList"></div>';
    if(DATA.me.perms.SendMessages)html+='<div id="chatIn"><input id="chatMsg" maxlength="450" placeholder="Message de la famille..."><button class="btn go sm" id="chatSend">'+ICONS.send+'</button></div>';
    html+='</div>';
    /* actions */
    html+='<div class="card"><div class="cardHead">'+ICONS.gear+'Actions</div><div class="list" id="homeActions">';
    if(DATA.me.perms.DepositMoney)html+='<button class="btn green" id="aDep">Déposer de l’argent</button>';
    if(DATA.me.perms.WithdrawMoney)html+='<button class="btn blue" id="aWit">Retirer de l’argent</button>';
    if(DATA.me.perms.InvitePlayers)html+='<button class="btn go" id="aInv">Inviter un joueur</button>';
    if(DATA.me.perms.SendAnnouncements)html+='<button class="btn go" id="aAnn">Faire une annonce</button>';
    if(DATA.me.perms.EditSettings)html+='<button class="btn ghost" id="aRename">Renommer la famille</button>';
    html+='<button class="btn ghost" id="aLogs">Journal des actions</button>';
    if(DATA.me.isOwner){
        html+='<button class="btn red" id="aDis">Dissoudre la famille</button>';
    }else{
        html+='<button class="btn red" id="aLea">Quitter la famille</button>';
    }
    html+='</div></div></div>';
    return html;
}
function chatMsgHtml(c){
    return '<div class="cMsg"><div class="cTop"><b style="color:'+c.color+'">'+esc(c.name)+'</b><span>'+esc(c.timeAgo)+'</span></div><p>'+esc(c.msg)+'</p></div>';
}
function bHome(){
    var g=DATA.gang;if(!g)return;
    bindMemberRows($('homeMembers'),g.members);
    var cl=$('chatList');
    if(cl){
        cl.innerHTML=(DATA.chat||[]).map(chatMsgHtml).join('')||'<div class="empty"><b>Aucun message</b><span>Lance la conversation !</span></div>';
        cl.scrollTop=cl.scrollHeight;
    }
    var send=function(){
        var inp=$('chatMsg');var v=String(inp.value).trim();
        if(!v)return;
        if(DATA.config.chatDisabled){toast('Le chat de famille est désactivé');return}
        try{gmod.SendChat(v)}catch(e){}
        inp.value='';
    };
    if($('chatSend')){$('chatSend').onclick=function(){snd();send()};$('chatMsg').onkeydown=function(e){if(e.key==='Enter')send()}}
    if($('aDep'))$('aDep').onclick=bridge(function(){
        mPrompt('Déposer de l’argent','Quel montant souhaitez-vous déposer ? (minimum '+DATA.config.minDepositFmt+')',DATA.config.minDeposit,true,function(n){
            if(n<DATA.config.minDeposit){toast('Minimum : '+DATA.config.minDepositFmt);return}
            if(g.money+n>g.maxBalance){toast('La banque de la famille ne peut pas contenir autant !');return}
            gmod.Deposit(n);
        });
    });
    if($('aWit'))$('aWit').onclick=bridge(function(){
        mPrompt('Retirer de l’argent','Quel montant souhaitez-vous retirer ? (minimum '+DATA.config.minWithdrawFmt+')',DATA.config.minWithdraw,true,function(n){
            if(n<DATA.config.minWithdraw){toast('Minimum : '+DATA.config.minWithdrawFmt);return}
            if(n>g.money){toast('La famille n’a pas assez de fonds !');return}
            gmod.Withdraw(n);
        });
    });
    if($('aInv'))$('aInv').onclick=bridge(inviteFlow);
    if($('aRename'))$('aRename').onclick=bridge(function(){
        nameModal({title:'Renommer la famille',desc:'Choisis un nouveau nom pour ta famille (5 à '+DATA.config.nameMax+' caractères, lettres et chiffres).',okLabel:'Renommer',okClass:'go',initial:g.name,cb:function(v){
            if(v===g.name){toast('C’est déjà le nom actuel');return}
            gmod.SaveSettings(v);
            toast('Nom mis à jour');
        }});
    });
    if($('aDis'))$('aDis').onclick=bridge(function(){
        mPrompt('Dissoudre la famille','La suppression est définitive. Tapez '+g.name.toUpperCase()+' pour confirmer.','',false,function(t){
            if(String(t).toUpperCase()!==g.name.toUpperCase()){toast('Nom incorrect, dissolution annulée');return}
            try{gmod.Disband()}catch(e){}
        });
    });
    if($('aLea'))$('aLea').onclick=bridge(function(){
        mConfirm('Quitter la famille','Êtes-vous sûr de vouloir quitter '+g.name+' ?','Quitter','red',function(){try{gmod.Leave()}catch(e){}});
    });
    if($('aLogs'))$('aLogs').onclick=bridge(function(){
        modal('<h2>Journal des actions</h2><div class="mDesc">Chargement…</div>');
        try{gmod.RequestGangLogs()}catch(e){}
    });
    if($('aAnn'))$('aAnn').onclick=bridge(function(){
        mPrompt('Faire une annonce','Ton message sera affiché à tous les membres en ligne pendant quelques secondes.','Ton annonce…',false,function(v){
            v=String(v).trim();
            if(!v){toast('Annonce vide');return}
            gmod.GangAnnounce(v);
            toast('Annonce envoyée');
        });
    });
}
function relTime(t){
    var s=Math.floor(Date.now()/1000)-t;
    if(s<0)s=0;
    if(s<60)return 'à l’instant';
    var m=Math.floor(s/60);if(m<60)return 'il y a '+m+' min';
    var h=Math.floor(m/60);if(h<24)return 'il y a '+h+' h';
    var d=Math.floor(h/24);return 'il y a '+d+' j';
}
window.SG_Logs=function(list){
    var days=(DATA.config&&DATA.config.logDays)||15;
    var html='<h2>Journal des actions</h2><div class="mDesc">Actions de la famille, conservées '+days+' jours.</div>';
    if(!list||!list.length){
        html+='<div class="empty"><b>Aucune action enregistrée</b><span>Les actions apparaîtront ici.</span></div>';
    }else{
        html+='<div class="logList">';
        list.forEach(function(l){
            html+='<div class="logRow"><span class="logTime">'+esc(relTime(l.t))+'</span><div class="logTx"><b>'+esc(l.name)+'</b> '+esc(l.msg)+'</div></div>';
        });
        html+='</div>';
    }
    html+='<div class="cta"><button class="btn ghost" id="mNo">Fermer</button></div>';
    var c=modal(html);
    c.querySelector('#mNo').onclick=function(){snd();closeModal()};
};
window.SG_ChatMsg=function(c){
    if(!DATA.chat)DATA.chat=[];
    DATA.chat.push(c);
    var cl=$('chatList');
    if(cl){var e=cl.querySelector('.empty');if(e)e.remove();cl.insertAdjacentHTML('beforeend',chatMsgHtml(c));cl.scrollTop=cl.scrollHeight}
};

/* ---------- MEMBRES ---------- */
function rMembers(){
    var g=DATA.gang;if(!g)return '';
    var free=Math.max(0,g.memberCap-g.maxMembers);
    var html='<div style="display:flex;gap:.6rem;margin-bottom:.9rem;align-items:center;flex-wrap:wrap">'
        +'<button class="btn ghost sm" id="mSort">Tri : '+(state.sort==='desc'?'rang le plus bas':'rang le plus élevé')+'</button>'
        +'<span class="chip">'+g.members.length+' / '+g.maxMembers+' membres</span>'
        +(g.maxMembers<g.memberCap?'<span class="chip gold">'+free+' place'+(free>1?'s':'')+' débloquable'+(free>1?'s':'')+'</span>':'<span class="chip green">Famille au maximum ('+g.memberCap+')</span>')
        +(DATA.me.perms.InvitePlayers?'<button class="btn go sm" id="mInv" style="margin-left:auto">'+ICONS.plus+'Inviter un joueur</button>':'')
        +'</div>';
    html+='<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:.55rem" id="memberGrid">';
    var ms=sortedMembers();
    if(state.search){
        /* en recherche : uniquement les membres correspondants, sans les places */
        if(!ms.length)html+='</div><div class="empty"><b>Aucun membre trouvé</b><span>Essayez une autre recherche.</span></div>';
        else{ms.forEach(function(m){html+=memberRow(m)});html+='</div>'}
        return html;
    }
    /* membres */
    ms.forEach(function(m){html+=memberRow(m)});
    /* places libres (débloquées mais vides) = cases grises pointillées */
    var empty=Math.max(0,g.maxMembers-g.members.length);
    for(var i=0;i<empty;i++){
        html+='<div class="slotEmpty"><div class="sIco">'+ICONS.userPlus+'</div><div class="tx"><b>Place libre</b><span>En attente d’un membre</span></div></div>';
    }
    /* bouton d’achat d’une place (verrouillé, cadenas) */
    if(g.maxMembers<g.memberCap){
        var sub=g.canAffordSlot?('Agrandis ta famille · max '+g.memberCap)
            :(!DATA.me.perms.PurchaseUpgrades?'Réservé aux membres autorisés':'Suncoins insuffisants');
        html+='<div class="slotBuy'+(g.canAffordSlot?'':' dis')+'" id="mBuySlot"><div class="sIco">'+ICONS.lock+'</div>'
            +'<div class="tx"><b>Acheter une place · '+esc(g.slotPriceFmt)+' Suncoins</b><span>'+esc(sub)+'</span></div></div>';
    }
    html+='</div>';
    return html;
}
function bMembers(){
    var g=DATA.gang;if(!g)return;
    if($('memberGrid'))bindMemberRows($('memberGrid'),g.members);
    if($('mSort'))$('mSort').onclick=function(){snd();state.sort=state.sort==='desc'?'asc':'desc';renderContent()};
    if($('mInv'))$('mInv').onclick=bridge(inviteFlow);
    if($('mBuySlot'))$('mBuySlot').onclick=bridge(function(){
        if(!DATA.me.perms.PurchaseUpgrades){toast('Tu n’as pas la permission d’acheter des places');return}
        if(g.maxMembers>=g.memberCap){toast('Famille déjà au maximum');return}
        if(!g.canAffordSlot){suncoinModal();return}
        mConfirm('Acheter une place','Débloquer une place de membre supplémentaire pour '+g.slotPriceFmt+' Suncoins ? (max '+g.memberCap+' membres)','Acheter','gold',function(){gmod.BuyMemberSlot()});
    });
}

/* ---------- AMÉLIORATIONS ---------- */
function upgByKey(k){var r=null;(DATA.upgrades||[]).forEach(function(u){if(u.key===k)r=u});return r}
function fmtDur(s){
    s=Math.max(0,Math.floor(s));
    var d=Math.floor(s/86400);s-=d*86400;
    var h=Math.floor(s/3600);s-=h*3600;
    var m=Math.floor(s/60);
    if(d>0)return d+'j '+h+'h';
    if(h>0)return h+'h '+m+'min';
    return m+'min';
}
function boostCardHtml(){
    var b=DATA.boost;if(!b)return '';
    var btn='';
    if(b.canBuy){
        var label=(b.active?('Prolonger '+b.durationH+'h'):'Activer')+' · '+esc(b.priceFmt)+' Suncoins';
        btn='<button class="btn gold sm'+(b.canAfford?'':' dis')+'" id="aBoost">'+label+'</button>';
    }
    if(b.active){
        return '<div class="boostCard on"><div class="bcIco">⚡</div><div class="bcTx"><b>Boost actif · x'+b.xpMult+' XP · x'+b.terrMult+' territoires</b><span>Se termine dans '+esc(fmtDur(b.remaining))+'</span></div>'+btn+'</div>';
    }
    return '<div class="boostCard"><div class="bcIco">⚡</div><div class="bcTx"><b>Boost de famille</b><span>x'+b.xpMult+' XP et x'+b.terrMult+' récompenses de territoire pendant '+b.durationH+'h.</span></div>'+btn+'</div>';
}
function rUpgrades(){
    var list=DATA.upgrades||[];
    var html=boostCardHtml();
    html+='<div class="upgHero"><div class="upgHeroIco">'+ICONS.upgrade+'</div>'
        +'<div class="upgHeroTx"><b>Boutique de la famille</b><span>Investis pour faire grandir ta famille : plus de banque, plus de membres, plus de rangs. Débloque tout son potentiel.</span></div></div>';
    if(!list.length)return html+'<div class="empty"><b>Aucune amélioration disponible</b><span>Reviens plus tard !</span></div>';
    html+='<div class="upgList">';
    list.forEach(function(u){
        html+='<div class="upgTile'+(u.isMax?' maxed':'')+'"><div class="upgHead">'
            +(u.icon?'<img class="upgIco" src="'+esc(u.icon)+'" onerror="this.onerror=null;this.replaceWith(Object.assign(document.createElement(\'div\'),{className:\'upgIco ph\',innerHTML:\''+ICONS.upgrade.replace(/'/g,"\\'").replace(/"/g,'&quot;')+'\'}))">':'<div class="upgIco ph">'+ICONS.upgrade+'</div>')
            +'<div class="nm">'+esc(u.name)+'</div>'
            +'<span class="chip'+(u.isMax?' green':' gold')+'">Niv. '+u.level+'</span></div>';
        html+='<div class="upgDesc">'+esc(u.desc)+'</div>';
        /* valeurs empilées */
        html+='<div class="upgStats"><div class="r"><span>Actuel</span><b>'+esc(u.curFmt)+'</b></div>';
        if(!u.isMax)html+='<div class="r"><span>Prochain</span><b class="gold">'+esc(u.nextFmt)+'</b></div>';
        html+='<div class="r"><span>Maximum</span><b>'+esc(u.maxFmt)+'</b></div></div>';
        /* achat */
        if(u.isMax){
            html+='<div class="upgBuy"><span class="chip green">Au maximum</span></div>';
        }else{
            html+='<div class="upgBuy">'
                +(u.moneyEnabled?'<button class="btn green'+(u.canAffordMoney?'':' dis')+'" data-upgm="'+esc(u.key)+'">'+esc(u.priceMoneyFmt)+'</button>':'')
                +(u.sunEnabled?'<button class="btn gold'+(u.canAffordSun?'':' dis')+'" data-upgs="'+esc(u.key)+'">'+esc(u.priceSunFmt)+' Suncoins</button>':'')
                +'</div>';
        }
        html+='</div>';
    });
    html+='</div>';
    return html;
}
function bUpgrades(){
    if($('aBoost'))$('aBoost').onclick=bridge(function(){
        var b=DATA.boost;if(!b)return;
        if(!DATA.me.perms.PurchaseUpgrades){toast('Tu n’as pas la permission d’acheter');return}
        if(!b.canAfford){suncoinModal();return}
        mConfirm('Boost de famille',(b.active?'Prolonger':'Activer')+' le boost x'+b.xpMult+' XP / x'+b.terrMult+' récompenses de territoire pendant '+b.durationH+'h pour '+esc(b.priceFmt)+' Suncoins ?','Confirmer','gold',function(){gmod.BuyBoost()});
    });
    document.querySelectorAll('[data-upgm]').forEach(function(b){b.onclick=bridge(function(){
        var u=upgByKey(b.dataset.upgm);if(!u)return;
        if(!DATA.me.perms.PurchaseUpgrades){toast('Tu n’as pas la permission d’acheter des améliorations');return}
        if(!u.canAffordMoney){toast('Argent insuffisant');return}
        mConfirm('Améliorer : '+u.name,'Acheter cette amélioration pour '+u.priceMoneyFmt+' ?','Acheter','green',function(){gmod.BuyShopUpgrade(u.key,0)});
    })});
    document.querySelectorAll('[data-upgs]').forEach(function(b){b.onclick=bridge(function(){
        var u=upgByKey(b.dataset.upgs);if(!u)return;
        if(!DATA.me.perms.PurchaseUpgrades){toast('Tu n’as pas la permission d’acheter des améliorations');return}
        if(!u.canAffordSun){suncoinModal();return}
        mConfirm('Améliorer : '+u.name,'Acheter cette amélioration pour '+u.priceSunFmt+' Suncoins ?','Acheter','gold',function(){gmod.BuyShopUpgrade(u.key,1)});
    })});
}

/* ---------- CRAFT D'ARMES ---------- */
function craftByClass(cls){var l=DATA.craft||[];for(var i=0;i<l.length;i++){if(l[i].class===cls)return l[i]}return null}
function rCraft(){
    var g=DATA.gang;if(!g)return '<div class="empty"><b>Aucune famille</b></div>';
    var list=DATA.craft||[];
    var canCraft=DATA.me.perms.CraftWeapons?true:false;
    var nUnlocked=0;list.forEach(function(w){if(w.unlocked)nUnlocked++});
    var html='<div class="upgHero"><div class="upgHeroIco">'+ICONS.weapon+'</div>'
        +'<div class="upgHeroTx"><b>Armurerie de la famille</b><span>Débloque une arme pour toute la famille avec des Suncoins, puis fabrique-la autant de fois que tu veux en dépensant la banque de la famille.</span></div>'
        +'<div class="craftBank"><span>Banque</span><b class="green">'+esc(g.moneyFmt)+'</b></div></div>';
    html+='<div class="craftNotice">'+ICONS.bell+'<span>Ces armes ne sont <b>pas</b> celles de la boutique permanente : ce sont des <b>versions différentes</b>, avec leurs propres statistiques (voir les dégâts ci-dessous).</span></div>';
    if(!canCraft)html+='<div class="craftWarn">'+ICONS.lock+'<span>Ton rang n’a pas la permission de débloquer ni fabriquer des armes.</span></div>';
    if(!list.length)return html+'<div class="empty"><b>Aucune arme disponible</b><span>Reviens plus tard !</span></div>';
    html+='<div class="upgList cols4">';
    list.forEach(function(w){
        var locked=!w.unlocked;
        html+='<div class="upgTile'+(locked?' locked':'')+(w.canAfford||w.canAffordUnlock?'':' maxed')+'"><div class="upgHead">'
            +'<div class="upgIco ph">'+ICONS.weapon+'</div>'
            +'<div class="nm">'+esc(w.name)+'</div>'
            +'<span class="chip'+(locked?'':' green')+'">'+(locked?'Verrouillée':'✓ Débloquée')+'</span></div>';
        if(w.category)html+='<div class="craftCat">'+esc(w.category)+'</div>';
        /* dégâts (info) + coût selon l'état */
        var stats='';
        if(w.damage!=null)stats+='<div class="r"><span>Dégâts</span><b>'+esc(String(w.damage))+'</b></div>';
        if(locked)stats+='<div class="r"><span>Déblocage</span><b class="gold">'+esc(w.unlockCostFmt)+' Suncoins</b></div>';
        else stats+='<div class="r"><span>Fabrication</span><b class="green">'+esc(w.priceFmt)+'</b></div>';
        html+='<div class="upgStats">'+stats+'</div>';
        /* action selon l'état */
        if(locked){
            html+='<div class="upgBuy"><button class="btn gold'+(w.canAffordUnlock&&canCraft?'':' dis')+'" data-craftunlock="'+esc(w.class)+'">'+ICONS.lock+'<span>Débloquer</span></button></div>';
        }else{
            html+='<div class="upgBuy"><button class="btn green'+(w.canAfford&&canCraft?'':' dis')+'" data-craft="'+esc(w.class)+'">Fabriquer</button></div>';
        }
        html+='</div>';
    });
    html+='</div>';
    return html;
}
function bCraft(){
    document.querySelectorAll('[data-craftunlock]').forEach(function(b){b.onclick=bridge(function(){
        var w=craftByClass(b.dataset.craftunlock);if(!w)return;
        if(!DATA.me.perms.CraftWeapons){toast('Tu n’as pas la permission de débloquer des armes');return}
        if(!w.canAffordUnlock){suncoinModal();return}
        mConfirm('Débloquer : '+w.name,'Débloquer cette arme pour toute la famille pour '+w.unlockCostFmt+' Suncoins ? Ensuite, chaque membre pourra la fabriquer pour '+w.priceFmt+'.','Débloquer','gold',function(){gmod.CraftUnlock(w.class)});
    })});
    document.querySelectorAll('[data-craft]').forEach(function(b){b.onclick=bridge(function(){
        var w=craftByClass(b.dataset.craft);if(!w)return;
        if(!DATA.me.perms.CraftWeapons){toast('Tu n’as pas la permission de fabriquer des armes');return}
        if(!w.canAfford){toast('La banque de la famille est insuffisante');return}
        mConfirm('Fabriquer : '+w.name,'Payer '+w.priceFmt+' depuis la banque de la famille pour recevoir cette arme ?','Fabriquer','green',function(){gmod.CraftWeapon(w.class)});
    })});
}

/* ---------- VOITURES ---------- */
function carByClass(cls){var l=DATA.cars||[];for(var i=0;i<l.length;i++){if(l[i].class===cls)return l[i]}return null}
function rCars(){
    var g=DATA.gang;if(!g)return '<div class="empty"><b>Aucune famille</b></div>';
    var list=DATA.cars||[];
    var canSpawn=DATA.me.perms.SpawnCars?true:false;
    var html='<div class="upgHero"><div class="upgHeroIco">'+ICONS.car+'</div>'
        +'<div class="upgHeroTx"><b>Garage de la famille</b><span>Débloque une voiture pour toute la famille avec des Suncoins. Ensuite, rends-toi au <b>PNJ Garage</b> pour la faire apparaître en payant la banque de la famille.</span></div>'
        +'<div class="craftBank"><span>Banque</span><b class="green">'+esc(g.moneyFmt)+'</b></div></div>';
    if(!canSpawn)html+='<div class="craftWarn">'+ICONS.lock+'<span>Ton rang n’a pas la permission de débloquer ni faire apparaître de voitures.</span></div>';
    if(!list.length)return html+'<div class="empty"><b>Aucune voiture disponible</b><span>Reviens plus tard !</span></div>';
    html+='<div class="upgList cols4">';
    list.forEach(function(c){
        var locked=!c.unlocked;
        html+='<div class="upgTile'+(locked?' locked':' maxed')+'"><div class="upgHead">'
            +'<div class="upgIco ph">'+ICONS.car+'</div>'
            +'<div class="nm">'+esc(c.name)+'</div>'
            +'<span class="chip'+(locked?'':' green')+'">'+(locked?'Verrouillée':'✓ Débloquée')+'</span></div>';
        if(c.category)html+='<div class="craftCat">'+esc(c.category)+'</div>';
        if(locked){
            html+='<div class="upgStats"><div class="r"><span>Déblocage</span><b class="gold">'+esc(c.unlockCostFmt)+' Suncoins</b></div></div>';
            html+='<div class="upgBuy"><button class="btn gold'+(c.canAffordUnlock&&canSpawn?'':' dis')+'" data-carunlock="'+esc(c.class)+'">'+ICONS.lock+'<span>Débloquer</span></button></div>';
        }else{
            html+='<div class="upgStats"><div class="r"><span>Apparition</span><b class="green">'+esc(c.spawnPriceFmt)+'</b></div></div>';
            html+='<div class="upgBuy"><span class="chip garageHint">'+ICONS.car+' Au PNJ Garage</span></div>';
        }
        html+='</div>';
    });
    html+='</div>';
    return html;
}
function bCars(){
    document.querySelectorAll('[data-carunlock]').forEach(function(b){b.onclick=bridge(function(){
        var c=carByClass(b.dataset.carunlock);if(!c)return;
        if(!DATA.me.perms.SpawnCars){toast('Tu n’as pas la permission de débloquer des voitures');return}
        if(!c.canAffordUnlock){suncoinModal();return}
        mConfirm('Débloquer : '+c.name,'Débloquer cette voiture pour toute la famille pour '+c.unlockCostFmt+' Suncoins ? Ensuite, elle sera disponible au PNJ Garage pour '+c.spawnPriceFmt+' l’apparition.','Débloquer','gold',function(){gmod.CarUnlock(c.class)});
    })});
}

/* ---------- SUCCES ---------- */
function rAch(){
    var list=DATA.achievements||[];
    if(!list.length)return '<div class="empty"><b>Aucun succès configuré</b></div>';
    var html='<div class="achGrid">';
    list.forEach(function(a){
        html+='<div class="achTile'+(a.allDone?' done':'')+'"><div class="achHead">'
            +(a.icon?'<img class="achIco" src="'+esc(a.icon)+'" onerror="this.onerror=null;this.replaceWith(Object.assign(document.createElement(\'div\'),{className:\'achIco ph\',innerHTML:\''+ICONS.trophy.replace(/'/g,"\\'").replace(/"/g,'&quot;')+'\'}))">':'<div class="achIco ph">'+ICONS.trophy+'</div>')
            +'<div class="achNm">'+esc(a.name)+(a.allDone?'':'<span class="achTier">'+esc(a.tierName)+'</span>')+'</div>'
            +'<span class="chip'+(a.allDone?' green':' gold')+'">'+(a.allDone?'✓ Terminé':(a.done+' / '+a.total))+'</span></div>';
        html+='<div class="achDesc">'+esc(a.desc)+'</div>';
        if(a.allDone){
            html+='<div class="aBar full"><i style="width:100%"></i><em>Chaîne complétée</em></div>';
        }else{
            html+='<div class="aBar"><i style="width:'+a.pct+'%"></i><em>'+esc(a.progressText)+'</em><u>'+a.pct+'%</u></div>';
            if(a.rewards&&a.rewards.length)html+='<div class="achRewards"><span class="achRewLbl">Récompense :</span>'+a.rewards.map(function(r){return '<span class="chip" style="background:'+r.color+'26;color:'+r.color+'">'+esc(r.text)+'</span>'}).join('')+'</div>';
        }
        html+='</div>';
    });
    html+='</div>';
    return html;
}

/* ---------- ALLIANCES ---------- */
function rAssoc(){
    var a=DATA.assoc;
    var html='<div style="margin-bottom:.8rem;display:flex;gap:.5rem;align-items:center"><span class="chip">Recherche : tapez Entrée dans la barre du haut</span></div>';
    var gangs=state._assocs.length?state._assocs:(a.gangs||[]);
    if(!gangs.length)return html+'<div class="empty"><b>Aucune famille trouvée</b><span>Essayez une autre recherche.</span></div>';
    gangs.forEach(function(gg,i){
        var st=gg.status;
        var stChip = st==='War'?'<span class="chip red">En guerre</span>':'<span class="chip">Neutre</span>';
        html+='<div class="tRow"><div class="tBody"><div class="who">'
            +'<div class="gAva">'+(gg.icon?'<img src="'+esc(gg.icon)+'" onerror="this.remove()">':esc(String(gg.name||'?').charAt(0).toUpperCase()))+'</div>'
            +'<div class="wtx"><b>'+esc(gg.name)+'</b><span>ID '+gg.id+'</span></div></div>'
            +stChip;
        if(a.canRequest){
            if(st==='War'){
                html+='<button class="btn ghost sm" data-diss="'+i+'">Cesser la guerre</button>';
            }else{
                html+='<button class="btn red sm" data-war="'+i+'">Déclarer la guerre</button>';
            }
        }
        html+='</div></div>';
    });
    return html;
}
function bAssoc(){
    var gangs=state._assocs.length?state._assocs:(DATA.assoc.gangs||[]);
    document.querySelectorAll('[data-war]').forEach(function(b){b.onclick=bridge(function(){
        var gg=gangs[parseInt(b.dataset.war,10)];
        mConfirm('Déclaration de guerre','Êtes-vous sûr de vouloir déclarer la guerre à '+gg.name+' ?','Déclarer','red',function(){gmod.AssocRequest('War',gg.id)});
    })});
    document.querySelectorAll('[data-diss]').forEach(function(b){b.onclick=bridge(function(){
        var gg=gangs[parseInt(b.dataset.diss,10)];
        mConfirm('Cesser la guerre','Souhaitez-vous mettre fin à la guerre avec '+gg.name+' ?','Cesser','red',function(){gmod.AssocDissolve(gg.id)});
    })});
}
window.SG_AssocGangs=function(list){state._assocs=list||[];if(state.tab==='associations'){renderContent()}};

/* ---------- CLASSEMENTS ---------- */
function rBoards(){
    var list=DATA.leaderboards||[];
    if(!list.length)return '<div class="empty"><b>Aucun classement configuré</b></div>';
    var cols=Math.min(list.length,3);
    var html='<div class="lbGrid" style="grid-template-columns:repeat('+cols+',1fr)">';
    list.forEach(function(b){
        html+='<div class="lbCol"><div class="lbHead"><span class="bar" style="background:'+b.color+'"></span><b>'+esc(b.name)+'</b></div><div class="lbList">';
        if(!b.rows||!b.rows.length){
            html+='<div class="empty" style="padding:2.2rem 1rem"><span>Aucune famille classée</span></div>';
        }else{
            b.rows.forEach(function(r){
                var cls='lbRow'+(r.rank<=3?' m'+r.rank:'')+(r.isMine?' mine':'');
                html+='<div class="'+cls+'"><span class="lbRank">'+r.rank+'</span>'
                    +'<div class="gAva sm">'+(r.gangIcon?'<img src="'+esc(r.gangIcon)+'" onerror="this.remove()">':(r.gangName?esc(String(r.gangName).charAt(0).toUpperCase()):'?'))+'</div>'
                    +'<div class="lbTx"><b>'+esc(r.gangName||('Famille '+r.gangId))+'</b></div>'
                    +'<span class="lbVal" style="color:'+b.color+'">'+esc(r.valueText)+'</span></div>';
            });
        }
        html+='</div></div>';
    });
    html+='</div>';
    return html;
}

/* ---------- TERRITOIRES ---------- */
function rTerr(){
    var list=DATA.territories||[];
    if(!list.length)return '<div class="empty"><b>Aucune zone définie</b><span>Un admin doit délimiter les zones avec l’outil Territory Placer.</span></div>';
    var html='<div class="upgList">';
    list.forEach(function(t){
        html+='<div class="upgTile'+(t.claimed?' maxed':'')+'"><div class="upgHead">'
            +'<div class="upgIco ph" style="color:'+t.color+'">'+ICONS.flag+'</div>'
            +'<div class="nm">'+esc(t.name)+'</div>'
            +(t.claimed?'<span class="chip green">Capturé</span>':'<span class="chip red">Libre</span>')+'</div>';
        /* famille qui contrôle */
        html+='<div class="who terrWho"><div class="gAva">'+(t.gangIcon?'<img src="'+esc(t.gangIcon)+'" onerror="this.remove()">':(t.gangName?esc(String(t.gangName).charAt(0).toUpperCase()):'-'))+'</div>'
            +'<div class="wtx"><b>'+esc(t.gangName||'Aucune famille')+'</b><span>'+(t.claimed?('Contrôle · '+esc(t.claimedAgo)):'Zone non contrôlée')+'</span></div></div>';
        /* récompenses */
        html+='<div class="terrRew">'+(t.rewards||[]).map(function(r){return '<span class="chip" style="background:'+r.color+'26;color:'+r.color+'">'+esc(r.text)+'</span>'}).join('')
            +(t.rewardEvery?'<span class="chip">/ '+esc(t.rewardEvery)+'</span>':'')+'</div>';
        html+='</div>';
    });
    html+='</div>';
    return html;
}

/* ---------- PARAMETRES ---------- */
function rSettings(){
    var g=DATA.gang;if(!g)return '';
    if(state.settingsName===null)state.settingsName=g.name;
    return '<div class="card" style="padding:1.2rem;max-width:34rem">'
        +'<div class="field"><label>Nom de la famille</label><input class="tIn" id="setName" maxlength="'+DATA.config.nameMax+'" value="'+esc(state.settingsName)+'">'
        +'<div class="reqs" id="setReqs"></div></div>'
        +'</div>';
}
function nameChecks(v){
    return [
        {ok:v.length>=DATA.config.nameMin,label:'Au moins '+DATA.config.nameMin+' caractères'},
        {ok:v.length<=DATA.config.nameMax,label:'Au plus '+DATA.config.nameMax+' caractères'},
        {ok:!/[^A-Za-z0-9 ]/.test(v),label:'Lettres et chiffres uniquement'}
    ];
}
function renderReqs(el,checks){
    el.innerHTML=checks.map(function(c){return '<span class="req'+(c.ok?' ok':'')+'">'+(c.ok?'&#10003;':'&#10007;')+' '+esc(c.label)+'</span>'}).join('');
}
function bSettings(){
    var g=DATA.gang;if(!g)return;
    var inp=$('setName');
    var upd=function(){
        state.settingsName=inp.value;
        var v=String(inp.value).trim();
        var checks=nameChecks(v);
        renderReqs($('setReqs'),checks);
        var dirty=v!==g.name;
        var valid=checks.every(function(c){return c.ok});
        if(dirty){$('saveTxt').textContent='Modifications non sauvegardées';$('saveBar').classList.add('show');$('saveGo').classList.toggle('dis',!valid)}
        else $('saveBar').classList.remove('show');
    };
    inp.oninput=upd;upd();
    $('saveReset').onclick=function(){snd();state.settingsName=g.name;renderContent()};
    $('saveGo').onclick=bridge(function(){
        var v=String($('setName').value).trim();
        gmod.SaveSettings(v);
        $('saveBar').classList.remove('show');
        toast('Paramètres sauvegardés');
    });
}

/* ---------- RANGS ---------- */
/* perms doit TOUJOURS etre un objet {clef:true}. Cote Lua une table de perms vide devient [] en JSON
   (util.TableToJSON), et JSON.stringify ignore les clefs nommees d'un tableau -> les perms cochees sur un
   rang initialement vide seraient perdues a la sauvegarde. On force donc un objet propre ici. */
function normPerms(p){var o={};if(p&&typeof p==='object'){for(var k in p){if(p[k])o[k]=true}}return o}
function initRoles(){
    if(state.roles)return;
    state.roles=(DATA.gang.roles||[]).map(function(r){return {name:r.name,color:{r:r.color.r,g:r.color.g,b:r.color.b},perms:normPerms(r.perms)}});
    state.rolesDirty=false;state.rkSel=0;
}
function cssOf(c){return 'rgb('+c.r+','+c.g+','+c.b+')'}
function hexOf(c){function h(x){x=x.toString(16);return x.length<2?'0'+x:x}return '#'+h(c.r)+h(c.g)+h(c.b)}
function rRanks(){
    var g=DATA.gang;if(!g)return '';
    initRoles();
    var html='<div id="ranksWrap"><div id="rkSide">';
    html+='<div class="rkSideHead">Rangs <span>'+state.roles.length+' / '+g.maxRanks+'</span></div>';
    state.roles.forEach(function(r,i){
        html+='<div class="rk'+(i===state.rkSel?' on':'')+'" data-rk="'+i+'"><span class="sw" style="background:'+cssOf(r.color)+'"></span><b>'+esc(r.name)+'</b>'
            +'<span class="mv">'+(i>0?'<i data-up="'+i+'">&#9650;</i>':'')+(i<state.roles.length-1?'<i data-dn="'+i+'">&#9660;</i>':'')+'</span></div>';
    });
    /* pied : ajout tant qu'il reste des rangs débloqués, sinon carte promo (marketing) */
    var canAdd=state.roles.length<g.maxRanks;
    if(canAdd)html+='<button class="btn ghost sm" id="rkAdd" style="margin-top:.4rem">'+ICONS.plus+'Nouveau rang</button>';
    if(!canAdd && g.maxRanks<g.rankCap){
        html+='<div class="rkPromo'+(g.canAffordRank?'':' dis')+'" id="rkBuy"><div class="rkPromoIco">'+ICONS.lock+'</div>'
            +'<div class="rkPromoTx"><b>Débloque un rang</b><span>Crée des rôles sur-mesure et hiérarchise ta famille.</span>'
            +'<span class="rkPromoPrice">'+ICONS.coin+esc(g.rankPriceFmt)+' Suncoins</span></div></div>';
    }else if(g.maxRanks>=g.rankCap){
        html+='<div class="rkCapMax">Maximum de '+g.rankCap+' rangs atteint</div>';
    }
    html+='</div>';
    var r=state.roles[state.rkSel];
    if(r){
        html+='<div id="rkEdit">';
        html+='<div class="field"><label>Nom du rang</label><input class="tIn" id="rkName" maxlength="30" value="'+esc(r.name)+'"></div>';
        html+='<div class="field"><label>Couleur</label><div class="palette" id="rkPal">'
            +PALETTE.map(function(p){return '<i style="background:'+p+'"'+(hexOf(r.color).toLowerCase()===p.toLowerCase()?' class="on"':'')+' data-c="'+p+'"></i>'}).join('')
            +'</div></div>';
        var cats={},order=[];
        (DATA.permDefs||[]).forEach(function(p){if(!cats[p.cat]){cats[p.cat]=[];order.push(p.cat)}cats[p.cat].push(p)});
        order.forEach(function(cat){
            html+='<div class="permCat"><h4>Permissions · '+esc(cat)+'</h4>';
            cats[cat].forEach(function(p){
                html+='<div class="perm"><span>'+esc(p.label)+'</span><div class="tgl'+(r.perms[p.key]?' on':'')+'" data-perm="'+esc(p.key)+'"></div></div>';
            });
            html+='</div>';
        });
        html+='<div style="display:flex;gap:.6rem;margin-top:1rem"><button class="btn ghost sm" id="rkClear">Nettoyer les permissions</button><button class="btn red sm" id="rkDel">Supprimer le rang</button></div>';
        html+='</div>';
    }
    html+='</div>';
    return html;
}
function ranksDirty(){
    state.rolesDirty=true;
    $('saveTxt').textContent='Modifications non sauvegardées';
    $('saveBar').classList.add('show');
    $('saveGo').classList.remove('dis');
}
function bRanks(){
    if(!DATA.gang)return;
    if(state.rolesDirty){$('saveTxt').textContent='Modifications non sauvegardées';$('saveBar').classList.add('show')}
    document.querySelectorAll('[data-rk]').forEach(function(el){el.onclick=function(){snd();state.rkSel=parseInt(el.dataset.rk,10);renderContent()}});
    document.querySelectorAll('[data-up]').forEach(function(el){el.onclick=function(e){e.stopPropagation();snd();var i=parseInt(el.dataset.up,10);var t=state.roles[i-1];state.roles[i-1]=state.roles[i];state.roles[i]=t;if(state.rkSel===i)state.rkSel=i-1;else if(state.rkSel===i-1)state.rkSel=i;ranksDirty();renderContent()}});
    document.querySelectorAll('[data-dn]').forEach(function(el){el.onclick=function(e){e.stopPropagation();snd();var i=parseInt(el.dataset.dn,10);var t=state.roles[i+1];state.roles[i+1]=state.roles[i];state.roles[i]=t;if(state.rkSel===i)state.rkSel=i+1;else if(state.rkSel===i+1)state.rkSel=i;ranksDirty();renderContent()}});
    if($('rkAdd'))$('rkAdd').onclick=function(){
        snd();
        if(state.roles.length>=DATA.gang.maxRanks){toast('Débloque un rang supplémentaire pour en créer plus');return}
        state.roles.push({name:'Nouveau rang',color:{r:189,g:195,b:199},perms:{}});
        state.rkSel=state.roles.length-1;ranksDirty();renderContent();
    };
    if($('rkBuy'))$('rkBuy').onclick=bridge(function(){
        var g=DATA.gang;
        if(!DATA.me.perms.PurchaseUpgrades){toast('Tu n’as pas la permission d’acheter des rangs');return}
        if(g.maxRanks>=g.rankCap){toast('Nombre de rangs maximum atteint');return}
        if(!g.canAffordRank){suncoinModal();return}
        mConfirm('Débloquer un rang','Débloquer un rang personnalisé supplémentaire pour '+g.rankPriceFmt+' Suncoins ?','Débloquer','gold',function(){gmod.BuyShopUpgrade('Ranks',1)});
    });
    var r=state.roles[state.rkSel];if(!r)return;
    if($('rkName'))$('rkName').oninput=function(){r.name=this.value;ranksDirty();
        var side=document.querySelectorAll('#rkSide .rk b');if(side[state.rkSel])side[state.rkSel].textContent=this.value;
    };
    document.querySelectorAll('#rkPal i').forEach(function(el){el.onclick=function(){
        snd();var hex=el.dataset.c;
        r.color={r:parseInt(hex.substr(1,2),16),g:parseInt(hex.substr(3,2),16),b:parseInt(hex.substr(5,2),16)};
        ranksDirty();renderContent();
    }});
    document.querySelectorAll('[data-perm]').forEach(function(el){el.onclick=function(){
        snd();var k=el.dataset.perm;
        if(r.perms[k])delete r.perms[k];else r.perms[k]=true;
        el.classList.toggle('on');ranksDirty();
    }});
    if($('rkClear'))$('rkClear').onclick=function(){snd();r.perms={};ranksDirty();renderContent()};
    if($('rkDel'))$('rkDel').onclick=function(){
        snd();
        if(state.roles.length<=1){toast('Impossible de supprimer le dernier rang');return}
        mConfirm('Supprimer le rang','Êtes-vous sûr de vouloir supprimer le rang '+r.name+' ?','Supprimer','red',function(){
            state.roles.splice(state.rkSel,1);state.rkSel=Math.max(0,state.rkSel-1);ranksDirty();renderContent();
        });
    };
    $('saveReset').onclick=function(){snd();state.roles=null;state.rolesDirty=false;$('saveBar').classList.remove('show');renderContent()};
    $('saveGo').onclick=bridge(function(){
        gmod.SaveRoles(JSON.stringify(state.roles));
        state.rolesDirty=false;$('saveBar').classList.remove('show');
        toast('Rangs sauvegardés');
    });
}

/* ---------- CREATION ---------- */
function rCreate(){
    var c=DATA.create;
    var html='<div class="createWrap"><div class="createIco">'+ICONS.star+'</div>'
        +'<h2 class="createTitle">Fonde ta propre famille</h2>'
        +'<p class="createDesc">Crée ta famille, invite tes ami(e)s, capture des territoires et grimpe dans les classements. Choisis simplement ton mode de paiement — tu choisiras le nom juste après.</p>'
        +'<div class="payGrid">';
    /* option argent */
    html+='<div class="payCard clk'+(c.canAfford?'':' off')+'" id="crMoney"><div class="payIco money">'+ICONS.wallet+'</div>'
        +'<b class="payName">Payer en argent</b>'
        +'<div class="payBig green">'+esc(c.feeFmt)+'</div>'
        +'<span class="paySub">'+(c.canAfford?'Argent DarkRP':'Fonds insuffisants')+'</span></div>';
    /* option suncoins */
    if(c.sunCoinsEnabled){
        html+='<div class="payCard sun clk'+(c.canAffordSunCoins?'':' off')+'" id="crSun"><div class="payIco sun">'+ICONS.coin+'</div>'
            +'<b class="payName">Payer en Suncoins</b>'
            +'<div class="payBig gold">'+esc(c.sunCoinsFmt)+' Suncoins</div>'
            +'<span class="paySub">'+(c.canAffordSunCoins?'Solde : '+esc(c.mySunCoinsFmt)+' Suncoins':'Suncoins insuffisants')+'</span></div>';
    }
    html+='</div></div>';
    return html;
}
function nameModal(o){
    var c=modal('<h2>'+esc(o.title||'Nom de la famille')+'</h2><div class="mDesc">'+esc(o.desc||'')+'</div>'
        +'<input class="tIn" id="nmIn" maxlength="'+DATA.config.nameMax+'" value="'+esc(o.initial||'')+'" placeholder="Un nom stylé pour ta famille...">'
        +'<div class="reqs" id="nmReqs"></div>'
        +'<div class="cta"><button class="btn ghost" id="nmNo">Annuler</button><button class="btn '+(o.okClass||'go')+' dis" id="nmOk">'+esc(o.okLabel||'Valider')+'</button></div>');
    var inp=c.querySelector('#nmIn');inp.focus();
    var okBtn=c.querySelector('#nmOk');
    var upd=function(){
        var checks=nameChecks(String(inp.value).trim());
        renderReqs(c.querySelector('#nmReqs'),checks);
        okBtn.classList.toggle('dis',!checks.every(function(x){return x.ok}));
    };
    inp.oninput=upd;upd();
    var go=function(){
        var v=String(inp.value).trim();
        if(!nameChecks(v).every(function(x){return x.ok})){toast('Nom invalide');return}
        snd();closeModal();o.cb(v);
    };
    inp.onkeydown=function(e){if(e.key==='Enter')go()};
    c.querySelector('#nmNo').onclick=function(){snd();closeModal()};
    okBtn.onclick=go;
}
function bCreate(){
    var c=DATA.create;
    if($('crMoney'))$('crMoney').onclick=bridge(function(){
        if(!c.canAfford){toast('Fonds insuffisants');return}
        nameModal({title:'Nom de la famille',desc:'Choisis le nom de ta famille. Paiement : '+c.feeFmt+'.',okLabel:'Créer ma famille',okClass:'green',cb:function(v){gmod.CreateGang(v)}});
    });
    if($('crSun'))$('crSun').onclick=bridge(function(){
        if(!c.canAffordSunCoins){suncoinModal();return}
        nameModal({title:'Nom de la famille',desc:'Choisis le nom de ta famille. Paiement : '+c.sunCoinsFmt+' Suncoins.',okLabel:'Créer ma famille',okClass:'gold',cb:function(v){gmod.CreateGangSunCoins(v)}});
    });
}

/* ---------- ADMIN ---------- */
function rAdmin(){
    if(state.admView==='detail'&&state.admGang)return rAdminDetail();
    var gangs=state._admGangs||[];
    var html='<div style="margin-bottom:.8rem"><span class="chip">Recherche : tapez Entrée dans la barre du haut · '+gangs.length+' résultat(s)</span></div>';
    if(!gangs.length)return html+'<div class="empty"><b>Aucune famille trouvée</b><span>Essayez une autre recherche.</span></div>';
    gangs.forEach(function(gg,i){
        html+='<div class="tRow"><div class="tBody" style="cursor:pointer" data-adm="'+i+'"><div class="who">'
            +'<div class="gAva">'+(gg.icon?'<img src="'+esc(gg.icon)+'" onerror="this.remove()">':esc(String(gg.name||'?').charAt(0).toUpperCase()))+'</div>'
            +'<div class="wtx"><b>'+esc(gg.name)+'</b><span>ID '+gg.id+'</span></div></div>'
            +'<span class="chip">'+gg.memberCount+' / '+gg.memberMax+' membres</span>'
            +'</div></div>';
    });
    return html;
}
function rAdminDetail(){
    var d=state.admGang;
    var html='<div class="backBtn" id="admBack">'+ICONS.back+'Retour à la liste</div>';
    if(!d.loaded)return html+'<div class="empty"><b>Chargement...</b><span>Récupération des données de la famille.</span></div>';
    html+='<div style="display:flex;align-items:center;gap:.8rem;margin-bottom:1rem">'
        +'<div class="gAva" style="width:3.2rem;height:3.2rem">'+(d.icon?'<img src="'+esc(d.icon)+'" onerror="this.remove()">':esc(String(d.name||'?').charAt(0).toUpperCase()))+'</div>'
        +'<div><div style="font-size:1.15rem;font-weight:800">'+esc(d.name)+'</div><div style="font-size:.72rem;color:var(--muted2);font-weight:700">ID '+d.id+'</div></div></div>';
    html+='<div class="admStats">'
        +'<div class="stat"><div class="lab">Membres</div><div class="val">'+d.memberCount+' / '+d.memberMax+'</div></div>'
        +'<div class="stat g"><div class="lab">Banque</div><div class="val">'+esc(d.moneyFmt)+'</div></div>'
        +'<div class="stat v"><div class="lab">Niveau</div><div class="val">'+d.level+'</div><div class="miniBar"><i style="width:'+d.xpPct+'%"></i></div></div>'
        +'<div class="stat b"><div class="lab">Expérience</div><div class="val">'+esc(d.xpFmt)+'</div></div>'
        +'</div>';
    html+='<div class="admAct">'
        +'<button class="btn ghost" id="admLvl">'+ICONS.star+'Set niveau</button>'
        +'<button class="btn ghost" id="admXp">'+ICONS.chart+'Ajouter XP</button>'
        +'<button class="btn ghost" id="admSetBal">'+ICONS.box+'Set banque</button>'
        +'<button class="btn ghost" id="admAddBal">'+ICONS.plus+'Ajouter argent</button>'
        +'<button class="btn red" id="admDel">'+ICONS.x+'Supprimer</button>'
        +'</div>';
    html+='<div class="card" style="margin-top:1rem"><div class="cardHead">'+ICONS.users+'Membres<span class="chip">'+d.memberCount+'</span></div><div class="list" id="admMembers">';
    (d.members||[]).forEach(function(m){html+=memberRow(m,'adm')});
    html+='</div></div>';
    return html;
}
function bAdmin(){
    document.querySelectorAll('[data-adm]').forEach(function(el){el.onclick=function(){
        snd();
        var gg=state._admGangs[parseInt(el.dataset.adm,10)];
        state.admView='detail';
        state.admGang={id:gg.id,name:gg.name,icon:gg.icon,loaded:false};
        try{gmod.AdminOpenGang(gg.id)}catch(e){}
        renderContent();
    }});
    if($('admBack'))$('admBack').onclick=function(){snd();state.admView='list';state.admGang=null;renderContent()};
    var d=state.admGang;
    if(!d||!d.loaded)return;
    var cmd=function(c,req){try{gmod.AdminCmd(c,d.id,JSON.stringify(req||[]))}catch(e){}};
    if($('admLvl'))$('admLvl').onclick=bridge(function(){mPrompt('Set niveau','Quel devrait être le nouveau niveau de la famille ?','',true,function(n){cmd(1,[n])})});
    if($('admXp'))$('admXp').onclick=bridge(function(){mPrompt('Ajouter de l’expérience','Combien d’expérience souhaitez-vous ajouter ?','',true,function(n){cmd(2,[n])})});
    if($('admSetBal'))$('admSetBal').onclick=bridge(function(){mPrompt('Set banque','Quel devrait être le nouveau solde de la famille ?','',true,function(n){cmd(3,[n])})});
    if($('admAddBal'))$('admAddBal').onclick=bridge(function(){mPrompt('Ajouter de l’argent','Combien d’argent souhaitez-vous ajouter au solde ?','',true,function(n){cmd(4,[n])})});
    if($('admDel'))$('admDel').onclick=bridge(function(){
        mPrompt('Supprimer la famille','La suppression est définitive. Tapez '+String(d.name).toUpperCase()+' pour confirmer.','',false,function(t){
            if(String(t).toUpperCase()!==String(d.name).toUpperCase()){toast('Nom incorrect, suppression annulée');return}
            cmd(9,[]);state.admView='list';state.admGang=null;renderContent();
        });
    });
    if($('admMembers'))document.querySelectorAll('#admMembers [data-sid]').forEach(function(el){
        el.onclick=function(e){
            e.stopPropagation();snd();
            var m=(d.members||[]).filter(function(x){return x.sid===el.dataset.sid})[0];
            if(!m)return;
            var items=[{label:'Modifier le rang',fn:function(){
                mSelect('Modifier le rang','Nouveau rang pour '+m.name+' :',(d.roles||[]).map(function(r){return {label:r.name,color:r.css,id:r.id}}),function(it){
                    if(it.id===m.rankId){toast('Le joueur est déjà de ce rang');return}
                    cmd(7,[m.sid,it.id]);
                });
            }}];
            if(!m.isOwner){
                items.push({label:'Mettre chef',fn:function(){mConfirm('Transfert','Donner la famille à '+m.name+' ?','Transférer','red',function(){cmd(8,[m.sid])})}});
                items.push({label:'Expulser',red:true,fn:function(){mConfirm('Expulser','Virer '+m.name+' de la famille ?','Expulser','red',function(){cmd(6,[m.sid])})}});
            }
            ctx(e.clientX,e.clientY,items);
        };
    });
}
window.SG_AdminGangs=function(list){state._admGangs=list||[];if(state.tab==='admin'&&state.admView==='list')renderContent()};
window.SG_AdminGangData=function(d){
    if(state.tab!=='admin'||!state.admGang||state.admGang.id!==d.id)return;
    d.loaded=true;state.admGang=d;renderContent();
};

/* ---------- refresh global ---------- */
window.SG_Update=function(d){
    if(!d)return;
    DATA=d;
    if(!DATA.tabs.some(function(t){return t.id===state.tab})){state.tab=DATA.tabs.length?DATA.tabs[0].id:null}
    if(state.tab!=='ranks'){state.roles=null}
    if(state.tab!=='settings'){state.settingsName=null}
    renderSidebar();
    if($('inboxPop').classList.contains('open'))renderInbox();
    if(state.tab)renderContent();
};

/* ---------- fermeture ---------- */
function doClose(){try{gmod.Close()}catch(e){}}
window.SG_Close=function(){document.body.classList.add('closing')};
$('closeBtn').innerHTML=ICONS.x;
$('closeBtn').onclick=function(){snd();doClose()};
$('dim').onclick=function(){doClose()};
$('searchIco').innerHTML=ICONS.search;
document.addEventListener('keydown',function(e){
    if(e.key==='Escape'){
        if($('modal').classList.contains('open')){closeModal();return}
        if($('inboxPop').classList.contains('open')){$('inboxPop').classList.remove('open');return}
        doClose();
    }
});

/* ---------- init ---------- */
renderSidebar();
if(DATA.tabs.length)openTab(DATA.tabs[0].id);
try{gmod.Ready()}catch(e){}
</script>
</body>
</html>]==]
]=])

