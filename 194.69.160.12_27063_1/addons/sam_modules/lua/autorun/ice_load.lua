-- oink.industries
-- lua source: addons/sam_modules/lua/autorun/ice_load.lua
if SERVER then	
        chat = { }
        function chat.AddText( ... )
            local args = { ... }
            local ply = table.remove( args, 1 )
            local rf = RecipientFilter()
            if ply then
                if type(ply) == "Player" then
                    rf:AddPlayer(ply)
                elseif type(ply) == "table" then
                    for k, v in pairs(ply) do
                        rf:AddPlayer(v)
                    end
                end
            else
                rf:AddAllPlayers()
            end
            
            umsg.Start( "AddText", rf )
                umsg.Char( #args -128 )
                for _, v in pairs( args ) do
                    if ( type( v ) == "string" ) then
                        umsg.Char( 0 - 128 )
                        umsg.String( v )
                    elseif ( type ( v ) == "table" ) then
                        umsg.Char( 1 - 128 )
                        umsg.Char( v.r - 128 )
                        umsg.Char( v.g - 128 )
                        umsg.Char( v.b - 128 )
                    elseif ( type ( v ) == "Player" ) then
                        umsg.Char( 2 - 128 )
                        umsg.Char( v:EntIndex() - 129 )
                    elseif ( type ( v ) == "number" ) then
                        if ( math.floor(v) != v ) then
                            umsg.Char( 3 - 128 )
                            umsg.Float(v)
                        else
                            umsg.Char( 4 - 128 )
                            umsg.Long(v)
                        end
                    end
                end
            umsg.End( )
        end
else
    usermessage.Hook( "AddText", function( um )                 
        local argc = um:ReadChar( ) + 128
        local args = { }
        for i = 1, argc, 1 do
            local t = um:ReadChar( ) + 128
            if ( t == 0 ) then
                table.insert( args, um:ReadString( ) )
            elseif (t == 1) then
                table.insert( args, Color( um:ReadChar( ) + 128, um:ReadChar( ) + 128, um:ReadChar( ) + 128 ) )
            elseif (t == 2) then
                table.insert( args, Entity( um:ReadChar( ) + 129 ):Nick( ) )
            elseif (t == 3) then
                table.insert( args, tostring( um:ReadFloat( ) ) )
            elseif (t == 4) then
                table.insert( args, tostring( um:ReadLong( ) ) )
            end
        end 
         
        chat.AddText( unpack( args ) )
    end )     
end
