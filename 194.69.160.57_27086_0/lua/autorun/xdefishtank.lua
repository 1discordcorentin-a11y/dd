-- oink.industries
-- lua source: lua/autorun/xdefishtank.lua
--[[
	Fish Tank Mod by LemonCola3424(XDE)
	All thirdparty content belongs to their respective owners
--]]

if istable( xdeft ) and xdeft.menu then
    xdeft.menu:Remove()
end
xdeft = {}

if true then

    xdeft.fishes = {}

    function xdeft.addfish( cls, inp ) -- 添加鱼
        local dat   = {}

        dat.Class   = cls
        dat.Name    = isstring( inp.Name ) and inp.Name or ""
        dat.Model   = isstring( inp.Model ) and inp.Model or ""

        if !util.IsValidModel( dat.Model ) or !file.Exists( dat.Model, "GAME" ) then
            return
        end

        dat.Scale   = isnumber( inp.Scale ) and math.max( 0.01, inp.Scale ) or 1
        dat.Size    = isnumber( inp.Size ) and math.max( 0.01, inp.Size ) or 1
        dat.FixAng  = isangle( inp.FixAng ) and inp.FixAng or nil

        if dat.Name == "" then
            local mds = string.Explode( "/", dat.Model )
            mds = mds[ #mds ]
            dat.Name = string.upper( string.Left( mds, 1 ) )
            dat.Name = dat.Name..string.lower( string.Right( mds, string.len( mds )-1 ) )
            dat.Name = string.Left( dat.Name, string.len( dat.Name ) -4 )
        end

        xdeft.fishes[ cls ] = dat
    end

    function xdeft.getfish( cls ) -- 得到鱼
        return xdeft.fishes[ cls ] or nil
    end

    for i=1, 5 do
        xdeft.addfish( "fish"..i, {
            Name    = "Fish "..i,
            Model   = "models/fishtank/fish"..i..".mdl",
            Size    = 0.75,
        } )
    end

    for i=1, 2 do
        local mdl = i == 1 and "models/props/cs_militia/fishriver01.mdl" or "models/props/de_inferno/goldfish.mdl"
        local siz = i == 1 and 0.2 or 0.15
        xdeft.addfish( "fish"..( i+5 ), {
            Model   = mdl,
            Size    = 0.75,
            Scale   = siz,
        } )
    end

end

if SERVER then

    util.AddNetworkString( "xdeft_use" ) -- 打开互动菜单
    util.AddNetworkString( "xdeft_edit" ) -- 打开编辑菜单
    util.AddNetworkString( "xdeft_act" ) -- 操作
    util.AddNetworkString( "xdeft_close" ) -- 关闭菜单
    util.AddNetworkString( "xdeft_fish" ) -- 编辑
    util.AddNetworkString( "xdeft_info" ) -- 获取信息
    util.AddNetworkString( "xdeft_broken" ) -- 破坏

    net.Receive( "xdeft_edit", function( len, ply )
        if len > 64 or !IsValid( ply ) or !IsValid( ply.xdeft_use ) then return end

        local use = ply.xdeft_use
        if use:GetClass() != "sent_xdeft" or use:GetUser() != ply then return end
        
        net.Start( "xdeft_edit" )
        net.WriteFloat( use:EntIndex() )
        net.WriteString( util.TableToJSON( use.FishData ) )
        net.Send( ply )
    end )

    net.Receive( "xdeft_act", function( len, ply )
        if len > 64 or !IsValid( ply ) or !IsValid( ply.xdeft_use ) then return end
        if ply.xdeft_cool and ply.xdeft_cool > CurTime() then return end
        ply.xdeft_cool = CurTime() +0.1

        local use = ply.xdeft_use
        if use:GetClass() != "sent_xdeft" or use:GetUser() != ply then return end
        
        local act = math.Round( net.ReadFloat() )
        if act != 1 and act != 2 and act != 3 then return end
        use:DoAction( act )
    end )

    net.Receive( "xdeft_close", function( len, ply )
        if len > 128 or !IsValid( ply ) or !IsValid( ply.xdeft_use ) then return end
        local name = net.ReadString()
        local use = ply.xdeft_use
        if use:GetClass() != "sent_xdeft" or use:GetUser() != ply then return end
        if name != "" then
            use:SetTag( string.Left( name, math.min( 32, string.len( name ) ) ) )
        end
        use:SetUser( nil )
    end )

    net.Receive( "xdeft_fish", function( len, ply )
        if len > 65535 or !IsValid( ply ) or !IsValid( ply.xdeft_use ) then return end
        if ply.xdeft_cool and ply.xdeft_cool > CurTime() then return end
        ply.xdeft_cool = CurTime() +0.1

        local use = ply.xdeft_use
        if use:GetClass() != "sent_xdeft" or use:GetUser() != ply then return end
        
        local dat = util.JSONToTable( net.ReadString() )
        if !istable( dat ) or !isnumber( dat.act ) then return end
        use:EditFish( dat.act, dat, ply )
    end )

    net.Receive( "xdeft_info", function( len, ply )
        if !IsValid( ply ) then return end
        local ent = Entity( math.Round( net.ReadFloat() ) )
        if !IsValid( ent ) or ent:GetClass() != "sent_xdeft" then return end

        net.Start( "xdeft_info" )
        net.WriteFloat( ent:EntIndex() )
        net.WriteString( util.TableToJSON( ent.FishData ) )
        net.Send( ply )
    end )

end

if CLIENT then

    xdeft.langs = {}
    xdeft.langs[ "en" ] = {
        [ "Title" ] = "Aquarium", [ "Feed" ] = "Feed", [ "Knock" ] = "Knock",
        [ "Edit" ] = "Edit", [ "Carry" ] = "Carry", [ "RenameMe" ] = "Rename Aquarium...",
        [ "Space" ] = "Space: %s", [ "Rename" ] = "Rename", [ "Color" ] = "Color",
        [ "Remove" ] = "Remove", [ "RenameIt" ] = "Rename %s", [ "ColorIt" ] = "Color %s",
        [ "Save" ] = "Save", [ "Cancel" ] = "Cancel", [ "NameFish" ] = "Enter New Name...",
    }
    xdeft.langs[ "zh-cn" ] = {
        [ "Title" ] = "水族箱", [ "Feed" ] = "喂食", [ "Knock" ] = "敲击",
        [ "Edit" ] = "编辑", [ "Carry" ] = "捡起", [ "RenameMe" ] = "命名水族箱...",
        [ "Space" ] = "容量: %s", [ "Rename" ] = "改名", [ "Color" ] = "染色",
        [ "Remove" ] = "删除", [ "RenameIt" ] = "改名 %s", [ "ColorIt" ] = "染色 %s",
        [ "Save" ] = "保存", [ "Cancel" ] = "取消", [ "NameFish" ] = "输入新名称...",
    }

	local ln, lg = string.lower( GetConVar( "gmod_language" ):GetString() ), "en"
	if ln != nil and istable( xdeft.langs[ ln ] ) and istable( xdeft.langs[ ln ] ) then lg = ln end
	for holder, text in pairs( xdeft.langs[ lg ] ) do language.Add( "xdeft."..holder, text ) end
    language.Add( "sent_xdeft", xdeft.langs[ lg ][ "Title" ] )

    surface.CreateFont( "xdeft_Font1", { font = "terminal", size = 32, weight = 100, antialias = true, extended = true } )
    surface.CreateFont( "xdeft_Font2", { font = "terminal", size = 28, weight = 100, antialias = true, extended = true } )
    surface.CreateFont( "xdeft_Font3", { font = "terminal", size = 24, weight = 100, antialias = true, extended = true } )
    surface.CreateFont( "xdeft_Font4", { font = "terminal", size = 16, weight = 100, antialias = true, extended = true } )
    surface.CreateFont( "xdeft_Font5", { font = "terminal", size = 96, weight = 500, antialias = true, extended = true } )

    function xdeft.binddown( bind ) -- 按键判定
        local key = input.LookupBinding( bind )
        if key then key = input.GetKeyCode( key )
            if key and ( input.IsKeyDown( key ) or input.IsButtonDown( key ) ) then return true end
        end
        return false
    end

	function xdeft.circle( x, y, radius, seg, per ) -- 画圆
		per = isnumber( per ) and per or 1
		local cir = {}
		table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
		for i = 0, seg do
			if i > math.ceil( seg*per ) then break end
			local a = math.rad( ( i/seg )*-360 +180 )
			table.insert( cir, { x = x +math.sin( a )*radius, y = y +math.cos( a )*radius, u = math.sin( a )/2 +0.5, v = math.cos( a )/2 +0.5 } )
		end
		table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
		local a = math.rad( 0 )
		surface.DrawPoly( cir )
	end

    xdeft.mats, xdeft.matv = {}, {}
    function xdeft.material( path, view ) -- 获取材质
        if xdeft.mats[ path ] == nil then
            local Mat = Material( path, string.EndsWith( path, ".png" ) and "smooth mips" or "" )
            xdeft.mats[ path ] = Mat
        elseif xdeft.mats[ path ]:IsError() then
            xdeft.mats[ path ] = Material( "gui/cross.png" )
        end
        if view then
            if xdeft.matv[ path ] == nil then
                local tex = xdeft.mats[ path ]:GetTexture( "$basetexture" )
                if tex then
                    tex = tex:GetName()
                    local Mat = CreateMaterial( "xdecm_p_"..string.Replace( path, "/", "_" ), "UnlitGeneric", {
                        [ "$basetexture" ] = tex,
                    } )
                    xdeft.matv[ path ] = Mat
                end
            end
            if xdeft.matv[ path ] != nil then
                return xdeft.matv[ path ]
            end
        end

        return xdeft.mats[ path ]
    end

    function xdeft.menu_main( ent, fre ) -- 打开互动界面
        if xdeft.menu then xdeft.menu:Remove() end
        local pan = vgui.Create( "DFrame" )
        xdeft.menu = pan

        pan:SetSize( 500, 500 )
        pan:SetTitle( "" )
        pan:ShowCloseButton( false )
        pan:SetDraggable( false )

        pan:MakePopup()
        pan:SetAlpha( 0 )
        pan:AlphaTo( 255, 0.2 )

        pan.S_Name = ""
        pan.C_Color = Color( 255, 255, 255 )
        if IsValid( ent ) then
            local pos = ent:WorldSpaceCenter():ToScreen()
            local xx, yy = math.Round( pos.x ), math.Round( pos.y )
            xx = math.Clamp( xx, 250, ScrW() -250 )
            yy = math.Clamp( yy, 250, ScrH() -250 )
            pan:SetPos( xx -250, yy -250 )

            pan.S_Name = ent:GetTag()
            pan.C_Color = ent:GetColor()
        else pan:Center() end

        pan.S_Act       = ""
        pan.T_Acts      = {
            { "Knock", "use64", 1 }, { "Feed", "feed64", 2 },
            { "Edit", "add64", 4 },
        }
        if fre then
            table.insert( pan.T_Acts, { "Carry", "take64", 3 } )
        end

        pan.T_Anims     = {}
        pan.N_Init      = SysTime() +0.1
        pan.N_Select    = 0
        for k, v in ipairs( pan.T_Acts ) do
            pan.T_Anims[ v[ 3 ] ] = { false, 0, 0 }
        end

        local tnk = pan.Think
        function pan:Think()
            if isfunction( tnk ) then tnk( pan ) end
            if pan.N_Init <= SysTime() and !xdeft.binddown( "+use" ) then
                net.Start( "xdeft_close" )
                net.WriteString( "" )
                net.SendToServer()
                pan:Remove()
                return
            end

            if IsValid( ent ) then
                local pos = ent:WorldSpaceCenter():ToScreen()
                local xx, yy = math.Round( pos.x ), math.Round( pos.y )
                xx = math.Clamp( xx, 250, ScrW() -250 )
                yy = math.Clamp( yy, 250, ScrH() -250 )

                local xf, yf = pan:GetPos()
                xf, yf = Lerp( 0.2, xf, xx -250 ), Lerp( 0.2, yf, yy -250 )
                pan:SetPos( xf, yf )
            end
        end

        function pan:Paint( w, h )
            for k, v in ipairs( pan.T_Acts ) do
                local ini = 1 -math.max( ( pan.N_Init-SysTime() )/0.1, 0 )
                local xx, yy = 250, 250
                xx = xx +math.sin( math.rad( ( 360/#pan.T_Acts )*k ) )*128*ini
                yy = yy +math.cos( math.rad( ( 360/#pan.T_Acts )*k ) )*128*ini

                local ani = pan.T_Anims[ v[ 3 ] ]
                local an1 = math.max( 0, ( ani[ 2 ]-SysTime() )/0.1 )
                if ani[ 1 ] then an1 = 1-an1 end
                local an2 = math.max( 0, ( ani[ 3 ]-SysTime() )/0.2 )

                draw.NoTexture()
                surface.SetDrawColor( 0, 0, 0, 192 )
                xdeft.circle( xx, yy, 48, 64 )

                surface.SetDrawColor( 255, 255, 255 )
                surface.SetMaterial( xdeft.material( "xdeft/"..v[ 2 ]..".png" ) )
                surface.DrawTexturedRectRotated( xx, yy, 64 -16*an2, 64 -16*an2, 9*an1 )

                draw.NoTexture()
                surface.SetDrawColor( 255, 255, 255, 128*an2 )
                xdeft.circle( xx, yy, 48*( 1-an2 ), 64 )
            end

            local nam = pan.S_Name == "" and language.GetPhrase( "xdeft.Title" ) or pan.S_Name
            draw.SimpleTextOutlined( nam, "xdeft_Font1", w/2, h/2 -16, Color( 255, 255, 255 ),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, 192 ) )

            if pan.N_Select != 0 then
                draw.SimpleTextOutlined( pan.S_Act, "xdeft_Font2", w/2, h/2 +16, Color( 192, 192, 192 ),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, 192 ) )
            end
        end

        for k, v in ipairs( pan.T_Acts ) do
            local xx, yy = 202, 202
            xx = xx +math.sin( math.rad( ( 360/#pan.T_Acts )*k ) )*128
            yy = yy +math.cos( math.rad( ( 360/#pan.T_Acts )*k ) )*128

            local act = pan:Add( "DButton" )
            act:SetPos( xx, yy )
            act:SetText( "" )
            act:SetSize( 96, 96 )
            act.N_ID = v[ 3 ]
            act.N_Act = k
            function act:Paint( w, h ) end

            function act:OnCursorEntered()
                if pan.N_Select != act.N_ID then
                    if pan.N_Select != 0 then
                        pan.T_Anims[ pan.N_Select ][ 1 ] = false
                        pan.T_Anims[ pan.N_Select ][ 2 ] = SysTime() +0.1
                    end
                    
                    pan.N_Select = act.N_ID
                    pan.T_Anims[ act.N_ID ][ 1 ] = true
                    pan.T_Anims[ act.N_ID ][ 2 ] = SysTime() +0.1
                    pan.S_Act = language.GetPhrase( "xdeft."..( pan.T_Acts[ act.N_Act ][ 1 ] ) )
                    
                    surface.PlaySound( "garrysmod/ui_hover.wav" )
                end
            end

            function act:OnCursorExited()
                if pan.N_Select == act.N_ID then
                    pan.N_Select = 0
                    pan.S_Act = ""
                    pan.T_Anims[ act.N_ID ][ 1 ] = false
                    pan.T_Anims[ act.N_ID ][ 2 ] = SysTime() +0.1
                end
            end

            function act:DoClick()
                if pan.N_Select != act.N_ID then return end
                if pan.T_Anims[ act.N_ID ][ 3 ] > SysTime() then return end
                surface.PlaySound( "garrysmod/ui_click.wav" )
                pan.T_Anims[ act.N_ID ][ 3 ] = SysTime() +0.2
                pan:DoAction( act.N_ID )
            end
        end

        function pan:DoAction( act )
            if act != 4 then
                net.Start( "xdeft_act" )
                net.WriteFloat( act )
                net.SendToServer()
            else
                net.Start( "xdeft_edit" )
                net.SendToServer()
            end
        end

        return pan
    end

    function xdeft.menu_edit( ent, dat ) -- 打开编辑界面
        if xdeft.menu then xdeft.menu:Remove() end
        local pan = vgui.Create( "DFrame" )
        xdeft.menu = pan

        pan:SetSize( 500, 400 )
        pan:SetTitle( "" )
        pan:ShowCloseButton( false )
        pan:SetDraggable( true )
        pan:SetScreenLock( true )

        pan:MakePopup()
        pan:SetAlpha( 0 )
        pan:AlphaTo( 255, 0.2 )

        pan.B_Editor = true
        pan.T_Fishes = dat or {}
        pan.N_Total = 0

        if IsValid( ent ) then
            local pos = ent:WorldSpaceCenter():ToScreen()
            local xx, yy = math.Round( pos.x ), math.Round( pos.y )
            xx = math.Clamp( xx, 0, ScrW() -500 -125 )
            yy = math.Clamp( yy, 200, ScrH() -200 )
            pan:SetPos( xx +125, yy -200 )

            pan.S_Name = ent:GetTag()
        else
            pan.S_Name = ""
            pan:Center()
        end

        function pan:Paint( w, h )
            surface.SetDrawColor( 0, 0, 0, 192 )

            local function DrawBlock( x, y, w, h )
                surface.SetDrawColor( 0, 0, 0, 192 )
                surface.DrawRect( x, y, w, h )
                surface.SetDrawColor( 0, 0, 0 )
                surface.DrawOutlinedRect( x, y, w, h )
            end

            DrawBlock( 0, 0, 464, 32 ) -- 命名条
            DrawBlock( 468, 0, 32, 32 ) -- 关闭按钮
            DrawBlock( 0, 36, 192, 326 ) -- 鱼缸内容
            DrawBlock( 0, 366, 192, 34 ) -- 容量条
            DrawBlock( 196, 36, 304, 364 ) -- 鱼列表
        end

        if true then -- 命名条
            local txt = pan:Add( "DTextEntry" )
            txt:SetPos( 2, 2 )
            txt:SetSize( 460, 28 )
            txt:SetPaintBackground( false )
            txt:SetUpdateOnType( true )
            txt:SetTextColor( Color( 255, 255, 255 ) )
            txt:SetPlaceholderColor( Color( 162, 162, 162 ) )
            txt:SetHighlightColor( Color( 128, 128, 128 ) )
            txt:SetCursorColor( Color( 255, 255, 255 ) )
            txt:SetFont( "xdeft_Font2" )
            txt:SetText( pan.S_Name )

            txt:SetPlaceholderText( language.GetPhrase( "xdeft.RenameMe" ) )

            function txt:OnValueChange( val )
                if string.len( val ) > 32 then
                    val = string.Left( val, 32 )
                    txt:SetText( val )
                    surface.PlaySound( "resource/warning.wav" )
                end
                pan.S_Name = val
            end
        end

        if true then -- 关闭按钮
            local but = pan:Add( "DButton" )
            but:SetPos( 468, 0 )
            but:SetSize( 32, 32 )
            but:SetText( "" )
            but.B_Hover = false
            but.N_Hover = 0
            but.N_Click = 0

            function but:Paint( w, h )
                local ler = math.max( 0, ( but.N_Hover -SysTime() )/0.1 )
                if but.B_Hover then ler = 1-ler end
                local clk = math.max( 0, ( but.N_Click -SysTime() )/0.1 )

                surface.SetDrawColor( 255, 0, 0, 32*( 1-clk )*ler )
                surface.DrawRect( 0, 0, w, h )
                surface.SetDrawColor( 0, 0, 0 )
                surface.DrawOutlinedRect( 0, 0, w, h, 1 +clk*2 )

                draw.SimpleText( "X", "xdeft_Font2", w/2, h/2, Color( 255, 255 -clk*255, 255 -clk*255 ),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end

            function but:OnCursorEntered()
                if but.B_Hover then return end
                but.B_Hover, but.N_Hover = true, SysTime() +0.1
                surface.PlaySound( "garrysmod/ui_hover.wav" )
            end

            function but:OnCursorExited()
                if !but.B_Hover then return end
                but.B_Hover, but.N_Hover = false, SysTime() +0.1
            end

            function but:DoClick()
                if !but.B_Hover or but.N_Click > SysTime() then return end
                but.N_Click = SysTime() +0.2
                surface.PlaySound( "garrysmod/ui_click.wav" )
                net.Start( "xdeft_close" )
                net.WriteString( pan.S_Name )
                net.SendToServer()
                pan:Remove()
            end
        end

        if true then -- 鱼缸内容
            local scr = pan:Add( "DScrollPanel" )
            scr:SetPos( 2, 38 )
            scr:SetSize( 188, 322 )
            function scr:Paint( w, h ) end
            scr:Receiver( "xdeft_fishout", function( self, tars, drop )
                if drop then
                    for k, v in pairs( tars ) do
                        if !IsValid( v ) or !v.S_Class then continue end
                        pan:AddFish( v.S_Class )
                    end
                end
            end )

            local vba = scr:GetVBar()
            vba:SetHideButtons( true )
            vba:SetSize( 0, 0 )

            local hol = scr:Add( "DIconLayout" )
            hol:SetSize( 188, 322 )
            hol:SetSpaceX( 2 )
            hol:SetSpaceY( 2 )
            pan.P_ListT = hol
        end

        if true then -- 容量条
            local cap = pan:Add( "DPanel" )
            cap:SetPos( 2, 368 )
            cap:SetSize( 188, 30 )
            function cap:Paint( w, h )
                local ler = math.Clamp( pan.N_Total/32, 0, 1 )

                surface.SetDrawColor( 0, 162, 255, 64 )
                surface.DrawRect( w*ler, 0, w*( 1-ler ), h )

                surface.SetDrawColor( 255, 0, 0, 64 )
                surface.DrawRect( 0, 0, w*ler, h )

                draw.SimpleTextOutlined( string.format( language.GetPhrase( "xdeft.Space" ), pan.N_Total.."/32" ), "xdeft_Font3", 8, h/2, Color( 255, 255, 255 ),
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, 128 ) )
            end
        end

        if true then -- 鱼列表
            local scr = pan:Add( "DScrollPanel" )
            scr:SetPos( 197, 37 )
            scr:SetSize( 302, 361 )
            function scr:Paint( w, h ) end

            scr:Receiver( "xdeft_fishin", function( self, tars, drop )
                if drop then
                    for k, v in pairs( tars ) do
                        if !IsValid( v ) or !v.N_ID then continue end
                        pan:KillFish( v.N_UID )
                    end
                end
            end )


            local vba = scr:GetVBar()
            vba:SetHideButtons( true )
            vba:SetSize( 0, 0 )

            local hol = scr:Add( "DIconLayout" )
            hol:Dock( FILL )
            hol:SetSpaceX( 2 )
            hol:SetSpaceY( 2 )
            pan.P_ListF = hol

            for k, v in SortedPairs( xdeft.fishes ) do
                local item = hol:Add( "DButton" )
                item:SetSize( 74, 74 )
                item:SetText( "" )
                item.B_Hover = false
                item.N_Hover = 0
                item.N_Click = 0
                item.S_Class = v.Class
                item.S_Name = v.Name

                item:Droppable( "xdeft_fishout" )

                function item:Paint( w, h )
                    local ler = math.max( 0, ( item.N_Hover -SysTime() )/0.1 )
                    if item.B_Hover then ler = 1-ler end
                    local clk = math.max( 0, ( item.N_Click -SysTime() )/0.1 )

                    surface.SetDrawColor( 255 -255*ler, 255 -93*ler, 255, 32*( 1-clk ) )
                    surface.DrawRect( 0, 0, w, h )
                    surface.SetDrawColor( 0, 0, 0 )
                    surface.DrawOutlinedRect( 0, 0, w, h, 1 +clk*2 )
                end

                local mdl = item:Add( "ModelImage" )
                mdl:SetMouseInputEnabled( false )
                mdl:SetPos( 4, 4 )
                mdl:SetSize( 64, 64 )
                mdl:SetModel( v.Model )

                local tag = item:Add( "DPanel" )
                tag:SetMouseInputEnabled( false )
                tag:SetPos( 0, 0 )
                tag:SetSize( 72, 72 )
                function tag:Paint( w, h )
                    local ler = math.max( 0, ( item.N_Hover -SysTime() )/0.1 )
                    if !item.B_Hover then ler = 1-ler end

                    surface.SetDrawColor( 0, 0, 0, 192*ler )
                    surface.DrawRect( 2, h -20, w -2, 20 )
                    draw.SimpleText( item.S_Name, "xdeft_Font4", w/2, h -10, Color( 255, 255, 255, 255*ler ),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                function item:OnCursorEntered()
                    if item.B_Hover then return end
                    item.B_Hover, item.N_Hover = true, SysTime() +0.1
                    surface.PlaySound( "garrysmod/ui_hover.wav" )
                end

                function item:OnCursorExited()
                    if !item.B_Hover then return end
                    item.B_Hover, item.N_Hover = false, SysTime() +0.1
                end

                function item:DoClick()
                    if !item.B_Hover or item.N_Click > SysTime() then return end
                    item.N_Click = SysTime() +0.2
                    surface.PlaySound( "garrysmod/ui_click.wav" )
                    pan:AddFish( item.S_Class )
                end

            end
        end

        function pan:UpdateEdit()
            local hol = pan.P_ListT  hol:Clear()
            for k, v in ipairs( pan.T_Fishes ) do
                local dat = xdeft.getfish( v.T )
                if !istable( dat ) then continue end

                local item = hol:Add( "DButton" )
                item:SetSize( 0, 40 )
                item:Dock( TOP )
                item:SetText( "" )
                item.B_Hover = false
                item.N_Hover = 0
                item.N_Click = 0
                item:Droppable( "xdeft_fishin" )

                item.N_ID = k
                item.S_Name = v.N == "" and dat.Name or v.N
                item.C_Color = Color( v.C.x*255, v.C.y*255, v.C.z*255 )
                item.N_UID = v.U

                function item:Paint( w, h )
                    local ler = math.max( 0, ( item.N_Hover -SysTime() )/0.1 )
                    if item.B_Hover then ler = 1-ler end
                    local clk = math.max( 0, ( item.N_Click -SysTime() )/0.1 )
                    if ( IsValid( pan.P_DMenu ) and pan.P_DMenu.N_ID == item.N_ID ) then
                        ler = 1
                    end

                    surface.SetDrawColor( 255 -255*ler, 255 -93*ler, 255, 32*( 1-clk ) )
                    surface.DrawRect( 0, 0, w, h )
                    surface.SetDrawColor( 0, 0, 0 )
                    surface.DrawOutlinedRect( 0, 0, w, h, 1 +clk*2 )

                    surface.SetDrawColor( 0, 0, 0, 192 )
                    surface.DrawRect( 4, 4, 32, 32 )
                    surface.DrawRect( 38, 4, 146, 32 )

                    draw.SimpleText( item.S_Name, "xdeft_Font3", 42, h/2, item.C_Color,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                end

                function item:OnCursorEntered()
                    if item.B_Hover then return end
                    item.B_Hover, item.N_Hover = true, SysTime() +0.1
                    surface.PlaySound( "garrysmod/ui_hover.wav" )
                end

                function item:OnCursorExited()
                    if !item.B_Hover then return end
                    item.B_Hover, item.N_Hover = false, SysTime() +0.1
                end

                function item:DoClick()
                    if !item.B_Hover or item.N_Click > SysTime() then return end
                    item.N_Click = SysTime() +0.2
                    surface.PlaySound( "garrysmod/ui_click.wav" )

                    local opt = DermaMenu()
                    opt.N_ID = item.N_ID

                    opt:AddOption( language.GetPhrase( "xdeft.Rename" ), function()
                        if IsValid( pan ) and IsValid( item ) then
                            xdeft.menu_rename( pan, item.N_ID, item.S_Name, item.S_Name )
                        end
                    end ):SetIcon( "icon16/pencil.png" )

                    opt:AddOption( language.GetPhrase( "xdeft.Color" ), function()
                        if IsValid( pan ) and IsValid( item ) then
                            xdeft.menu_color( pan, item.N_ID, item.S_Name, item.C_Color )
                        end
                    end ):SetIcon( "icon16/color_wheel.png" )

                    opt:AddOption( language.GetPhrase( "xdeft.Remove" ), function()
                        if IsValid( pan ) and IsValid( item ) then
                            pan:KillFish( item.N_UID )
                        end
                    end ):SetIcon( "icon16/bin_closed.png" )

                    opt:Open()
                    pan.P_DMenu = opt
                end

                local mdl = item:Add( "ModelImage" )
                mdl:SetMouseInputEnabled( false )
                mdl:SetPos( 4, 4 )
                mdl:SetSize( 32, 32 )
                mdl:SetModel( dat.Model )
            end
            pan.N_Total = #pan.T_Fishes
        end
        pan:UpdateEdit()

        function pan:AddFish( cls )
            local dat = { [ "act" ] = 0, [ "class" ] = cls }
            net.Start( "xdeft_fish" )
            net.WriteString( util.TableToJSON( dat ) )
            net.SendToServer()
        end

        function pan:KillFish( id )
            local dat = { [ "act" ] = 4, [ "id" ] = id }
            net.Start( "xdeft_fish" )
            net.WriteString( util.TableToJSON( dat ) )
            net.SendToServer()
        end

        function pan:Feedback( dat )
            local act = dat.act

            if act == 0 then -- 添加
                local new = { T = dat.class, N = "", C = Vector( 1, 1, 1 ), U = dat.new }
                table.insert( self.T_Fishes, new )
            elseif act == 2 then -- 命名鱼
                if self.T_Fishes[ dat.id ] then
                    self.T_Fishes[ dat.id ].N = dat.name
                end
            elseif act == 3 then -- 染色鱼
                if self.T_Fishes[ dat.id ] then
                    self.T_Fishes[ dat.id ].C = dat.color
                end
            elseif act == 4 then -- 删除鱼
                for k, v in ipairs( self.T_Fishes ) do
                    if v.U == dat.id then
                        table.remove( self.T_Fishes, k )
                        break
                    end
                end
            end
            
            pan:UpdateEdit()
        end

        return pan
    end

    function xdeft.menu_rename( own, id, name, def ) -- 打开重命名
        if !IsValid( own ) then return end
        if IsValid( own.part ) then own.part:Remove() end
        local pan = vgui.Create( "DFrame" )
        own.part = pan

        pan:SetSize( 300, 150 )
        pan:SetTitle( "" )
        pan:ShowCloseButton( false )
        pan:SetDraggable( true )
        pan:SetScreenLock( true )
        pan:Center()
        pan:MakePopup()
        pan:SetAlpha( 0 )
        pan:AlphaTo( 255, 0.2 )

        pan.B_Fin = false
        pan.P_Own = own
        pan.N_ID = id
        pan.S_Name = name
        pan.S_Value = def or ""

        local tnk = pan.Think
        function pan:Think()
            if isfunction( tnk ) then tnk( pan ) end
            if !IsValid( own ) then pan:Remove() end
        end

        function pan:Paint( w, h )
            local function DrawBlock( x, y, w, h )
                surface.SetDrawColor( 0, 0, 0, 192 )
                surface.DrawRect( x, y, w, h )
                surface.SetDrawColor( 0, 0, 0 )
                surface.DrawOutlinedRect( x, y, w, h )
            end

            DrawBlock( 0, 0, w, 32 )
            DrawBlock( 0, 36, w, 32 )
            DrawBlock( 200, 72, 96, 32 )
            DrawBlock( 100, 72, 96, 32 )

            draw.SimpleText( string.format( language.GetPhrase( "xdeft.RenameIt" ), pan.S_Name ), "xdeft_Font2", 4, 16, Color( 255, 255, 255 ),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end

        if true then -- 命名条
            local txt = pan:Add( "DTextEntry" )
            txt:SetPos( 0, 36 )
            txt:SetSize( 300, 32 )
            txt:SetPaintBackground( false )
            txt:SetTextColor( Color( 255, 255, 255 ) )
            txt:SetPlaceholderColor( Color( 162, 162, 162 ) )
            txt:SetHighlightColor( Color( 128, 128, 128 ) )
            txt:SetCursorColor( Color( 255, 255, 255 ) )
            txt:SetFont( "xdeft_Font2" )
            txt:SetText( pan.S_Value )
            txt:SetUpdateOnType( true )
            txt:SetPlaceholderText( language.GetPhrase( "xdeft.NameFish" ) )
            pan.P_Input = txt

            function txt:OnValueChange( val )
                if string.len( val ) > 32 then
                    val = string.Left( val, 32 )
                    txt:SetText( val )
                    surface.PlaySound( "resource/warning.wav" )
                end
                pan.S_Value = val
            end
        end

        for i=1, 2 do -- 按钮
            if true then
                local but = pan:Add( "DButton" )
                but:SetPos( 200 -( i-1 )*100, 72 )
                but:SetSize( 96, 32 )
                but:SetText( "" )
                but.B_Hover = false
                but.N_Hover = 0

                function but:Paint( w, h )
                    local ler = math.max( 0, ( but.N_Hover -SysTime() )/0.1 )
                    if but.B_Hover then ler = 1-ler end
                    local col = i == 1 and Color( 255, 0, 0 ) or Color( 0, 162, 255 )
                    local str = language.GetPhrase( "xdeft."..( i == 1 and "Cancel" or "Save" ) )

                    surface.SetDrawColor( col.r, col.g, col.b, 32*ler )
                    surface.DrawRect( 0, 0, w, h )
                    surface.SetDrawColor( 0, 0, 0 )
                    surface.DrawOutlinedRect( 0, 0, w, h, 1 )

                    draw.SimpleText( str, "xdeft_Font3", w/2, h/2, Color( 255, 255, 255 ),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                function but:OnCursorEntered()
                    if but.B_Hover then return end
                    but.B_Hover, but.N_Hover = true, SysTime() +0.1
                    surface.PlaySound( "garrysmod/ui_hover.wav" )
                end

                function but:OnCursorExited()
                    if !but.B_Hover then return end
                    but.B_Hover, but.N_Hover = false, SysTime() +0.1
                end

                function but:DoClick()
                    if pan.B_Fin then return end pan.B_Fin = true
                    surface.PlaySound( "garrysmod/ui_click.wav" )
                    pan:Remove()

                    if i == 1 or !IsValid( own ) then return end
                    local dat = { [ "act" ] = 2, [ "id" ] = pan.N_ID, [ "name" ] = pan.S_Value }
                    net.Start( "xdeft_fish" )
                    net.WriteString( util.TableToJSON( dat ) )
                    net.SendToServer()
                end
            end
        end
        
        return pan
    end

    function xdeft.menu_color( own, id, name, def ) -- 打开染色
        if !IsValid( own ) then return end
        if IsValid( own.part ) then own.part:Remove() end
        local pan = vgui.Create( "DFrame" )
        own.part = pan

        pan:SetSize( 300, 300 )
        pan:SetTitle( "" )
        pan:ShowCloseButton( false )
        pan:SetDraggable( true )
        pan:SetScreenLock( true )
        pan:Center()
        pan:MakePopup()
        pan:SetAlpha( 0 )
        pan:AlphaTo( 255, 0.2 )

        pan.B_Fin = false
        pan.P_Own = own
        pan.N_ID = id
        pan.S_Name = name
        pan.C_Value = def or Color( 255, 255, 255 )

        local tnk = pan.Think
        function pan:Think()
            if isfunction( tnk ) then tnk( pan ) end
            if !IsValid( own ) then pan:Remove() end
        end

        function pan:Paint( w, h )
            local function DrawBlock( x, y, w, h )
                surface.SetDrawColor( 0, 0, 0, 192 )
                surface.DrawRect( x, y, w, h )
                surface.SetDrawColor( 0, 0, 0 )
                surface.DrawOutlinedRect( x, y, w, h )
            end

            DrawBlock( 0, 0, w, 32 )
            DrawBlock( 0, 36, w, 200 )
            DrawBlock( 200, 240, 96, 32 )
            DrawBlock( 100, 240, 96, 32 )

            draw.SimpleText( string.format( language.GetPhrase( "xdeft.ColorIt" ), pan.S_Name ), "xdeft_Font2", 4, 16, pan.C_Value,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end

        if true then -- 染色框
            local col = pan:Add( "DColorMixer" )
            col:SetPos( 0, 36 )
            col:SetSize( 300, 200 )
            col:SetPalette( true )
            col:SetAlphaBar( false )
            col:SetWangs( true )
            col:SetColor( pan.C_Value )
            pan.P_Input = col

            function col:ValueChanged( val )
                pan.C_Value = Color( val.r, val.g, val.b )
            end
        end

        for i=1, 2 do -- 按钮
            if true then
                local but = pan:Add( "DButton" )
                but:SetPos( 200 -( i-1 )*100, 240 )
                but:SetSize( 96, 32 )
                but:SetText( "" )
                but.B_Hover = false
                but.N_Hover = 0

                function but:Paint( w, h )
                    local ler = math.max( 0, ( but.N_Hover -SysTime() )/0.1 )
                    if but.B_Hover then ler = 1-ler end
                    local col = i == 1 and Color( 255, 0, 0 ) or Color( 0, 162, 255 )
                    local str = language.GetPhrase( "xdeft."..( i == 1 and "Cancel" or "Save" ) )

                    surface.SetDrawColor( col.r, col.g, col.b, 32*ler )
                    surface.DrawRect( 0, 0, w, h )
                    surface.SetDrawColor( 0, 0, 0 )
                    surface.DrawOutlinedRect( 0, 0, w, h, 1 )

                    draw.SimpleText( str, "xdeft_Font3", w/2, h/2, Color( 255, 255, 255 ),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end

                function but:OnCursorEntered()
                    if but.B_Hover then return end
                    but.B_Hover, but.N_Hover = true, SysTime() +0.1
                    surface.PlaySound( "garrysmod/ui_hover.wav" )
                end

                function but:OnCursorExited()
                    if !but.B_Hover then return end
                    but.B_Hover, but.N_Hover = false, SysTime() +0.1
                end

                function but:DoClick()
                    if pan.B_Fin then return end pan.B_Fin = true
                    surface.PlaySound( "garrysmod/ui_click.wav" )
                    pan:Remove()

                    if i == 1 or !IsValid( own ) then return end
                    local col = Vector( math.Round( pan.C_Value.r/255, 3 ), math.Round( pan.C_Value.g/255, 3 ), math.Round( pan.C_Value.b/255, 3 ) )
                    local dat = { [ "act" ] = 3, [ "id" ] = pan.N_ID, [ "color" ] = col }
                    net.Start( "xdeft_fish" )
                    net.WriteString( util.TableToJSON( dat ) )
                    net.SendToServer()
                end
            end
        end
        
        return pan
    end

    net.Receive( "xdeft_broken", function()
        local ent = Entity( math.Round( net.ReadFloat() ) )
        if !IsValid( ent ) or ent:GetClass() != "sent_xdeft" then return end

        local eff = EffectData()
        eff:SetEntity( ent )
        util.Effect( "xdeft_broken", eff )
    end )

    net.Receive( "xdeft_edit", function()
        local ent = Entity( math.Round( net.ReadFloat() ) )
        if !IsValid( ent ) or ent:GetClass() != "sent_xdeft" then return end

        local dat = util.JSONToTable( net.ReadString() )
        xdeft.menu_edit( ent, dat )
    end )

    net.Receive( "xdeft_use", function()
        local fre = net.ReadBool()
        local ent = Entity( math.Round( net.ReadFloat() ) )
        if !IsValid( ent ) or ent:GetClass() != "sent_xdeft" or !xdeft.binddown( "+use" ) then
            return
        end
        xdeft.menu_main( ent, fre )
    end )

    net.Receive( "xdeft_close", function()
        if IsValid( xdeft.menu ) then
            xdeft.menu:Remove()
        end
    end )

    net.Receive( "xdeft_act", function()
        local dat = util.JSONToTable( net.ReadString() )
        if !istable( dat ) then return end

        local use = Entity( dat.id )
        if !IsValid( use ) or use:GetClass() != "sent_xdeft" then return end

        use:DoAction( dat.act, dat )
    end )

    net.Receive( "xdeft_fish", function()
        if !IsValid( xdeft.menu ) or !xdeft.menu.B_Editor then return end
        local dat = util.JSONToTable( net.ReadString() )
        xdeft.menu:Feedback( dat )
    end )

    net.Receive( "xdeft_info", function()
        local ent = Entity( math.Round( net.ReadFloat() ) )
        if !IsValid( ent ) or ent:GetClass() != "sent_xdeft" then return end

        local dat = util.JSONToTable( net.ReadString() )
        ent:UpdateTank( dat )
    end )

end

if SERVER then return end -- 以下为特效环节

if true then local cls = "xdeft_broken"
	local EFFECT = {}

	function EFFECT:Init( data )
        local ent = data:GetEntity()
        if !IsValid( ent ) then return end

        self:SetPos( ent:GetPos() )
        self:SetRenderBounds( ent:GetRenderBounds() )
        sound.Play( "Physics.WaterSplash", ent:WorldSpaceCenter() )
        
        local Ori = ent:GetPos()
        local Emi = ParticleEmitter( Ori )
        local Min, Max = ent:OBBMins(), ent:OBBMaxs()

        if !IsValid( Emi ) then return end

        for i=1, 32 do
            local Pos = ent:LocalToWorld( Vector( math.random( Min.x, Max.x ), math.random( Min.y, Max.y ), math.random( Min.z, Max.z ) )*0.75 )
            local particle = Emi:Add( "effects/fleck_glass"..math.random( 1, 3 ), Pos )

            particle:SetVelocity( VectorRand():GetNormalized()*64 +Vector( 0, 0, 32 ) )
            particle:SetDieTime( math.Rand( 4, 6 ) )
            particle:SetStartAlpha( 255 )
            particle:SetEndAlpha( 0 )

            local Size = math.Rand( 1, 4 )
            particle:SetStartSize( Size )
            particle:SetEndSize( Size )

            particle:SetAirResistance( 8 )
            particle:SetGravity( Vector( 0, 0, -256 ) )
            particle:SetRollDelta( math.Rand( -3, 3 ) )
            particle:SetRoll( math.Rand( 0, 360 ) )
            particle:SetColor( 128, 128, 128 )
            particle:SetCollide( true )
            particle:SetBounce( 0.5 )
            particle:SetLighting( false )
        end

        for i=1, 32 do
            local Pos = ent:LocalToWorld( Vector( math.random( Min.x, Max.x ), math.random( Min.y, Max.y ), math.random( Min.z, Max.z ) )*0.75 )
            local particle = Emi:Add( "effects/splash2", Pos +VectorRand():GetNormalized() )

            particle:SetVelocity( VectorRand():GetNormalized()*16 +Vector( 0, 0, 16 ) )
            particle:SetDieTime( math.Rand( 0.75, 1.5 ) )
            particle:SetStartAlpha( math.random( 128, 192 ) )
            particle:SetEndAlpha( 0 )

            local Size = math.Rand( 6, 8 )
            particle:SetStartSize( Size )
            particle:SetEndSize( Size*2 )

            particle:SetAirResistance( 16 )
            particle:SetGravity( Vector( 0, 0, -64 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetRoll( math.Rand( 0, 360 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetCollide( true )
            particle:SetBounce( 1 )
            particle:SetLighting( false )
        end

        for i=1, 32 do
            local Pos = ent:LocalToWorld( Vector( math.random( Min.x, Max.x ), math.random( Min.y, Max.y ), math.random( Min.z, Max.z ) )*0.75 )
            local particle = Emi:Add( "effects/splash4", Pos +VectorRand():GetNormalized() )

            particle:SetVelocity( VectorRand():GetNormalized()*64 +Vector( 0, 0, 32 ) )
            particle:SetDieTime( math.Rand( 0.5, 1 ) )
            particle:SetStartAlpha( math.random( 128, 192 ) )
            particle:SetEndAlpha( 0 )

            local Size = math.Rand( 4, 6 )
            particle:SetStartSize( Size )
            particle:SetEndSize( 0 )

            particle:SetAirResistance( 4 )
            particle:SetGravity( Vector( 0, 0, -128 ) )
            particle:SetRollDelta( math.Rand( -1, 1 ) )
            particle:SetRoll( math.Rand( 0, 360 ) )
            particle:SetColor( 255, 255, 255 )
            particle:SetCollide( true )
            particle:SetBounce( 1 )
            particle:SetLighting( false )
        end

        if istable( ent.Fishes ) and !table.IsEmpty( ent.Fishes ) then
            for k, v in ipairs( ent.Fishes ) do
                local eff = EffectData()
                eff:SetEntity( ent )
                eff:SetMagnitude( k )
                util.Effect( "xdeft_fish", eff )
            end
        end

	end

	function EFFECT:Think() return false end
	function EFFECT:Render() end

	effects.Register( EFFECT, cls )
end

if true then local nam = "xdeft_fish"
	local EFFECT = {}
	function EFFECT:Init( data )
        local Ent = data:GetEntity()
        local ID = data:GetMagnitude()
        if !IsValid( Ent ) or !istable( Ent.Fishes ) or !IsValid( Ent.Fishes[ ID ] ) then return end

        local Tar = Ent.Fishes[ ID ]

		self.Entity:SetPos( Ent:LocalToWorld( Tar.xdeft_pos ) )
        self.Entity:SetAngles( Ent:LocalToWorldAngles( Tar.xdeft_ang ) )

		self.Entity:SetModel( Tar:GetModel() )
        self.Entity:SetColor( Tar:GetColor() )
        self.Entity:SetModelScale( Tar:GetModelScale() )

		self.Entity:PhysicsInit( SOLID_VPHYSICS )
		self.Entity:SetRenderMode( RENDERMODE_TRANSALPHA )
		self.Entity:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER )

        self.Entity.TagName = Tar.xdeft_name or ""

        local phys = self.Entity:GetPhysicsObject()
		if IsValid( phys ) then
			phys:SetMass( 5 )
			phys:Wake()
			phys:EnableMotion( true )
            phys:SetVelocity( VectorRand():GetNormalized()*64 +Vector( 0, 0, 128 ) )
		end

		self.LifeTime = CurTime() +math.Rand( 4, 6 )
        self.FadeTime = CurTime() +math.Rand( 8, 12 )
        self.LifeAlp = 255
		self.ImValid = true
    end

	function EFFECT:PhysicsCollide( data )
        if self.LifeTime <= CurTime() then return end

		local phys = self.Entity:GetPhysicsObject()
        local vel = phys:GetVelocity() +Vector( 0, 0, 32 ) +VectorRand():GetNormalized()*16

		timer.Simple( 0, function()
			if IsValid( self ) and IsValid( phys ) then
				phys:SetVelocity( vel )
			end
		end )
	end

	function EFFECT:Think()
		if !self.ImValid then return false end

        local own = self.Entity
		if self.FadeTime <= CurTime() then
			self.LifeAlp = Lerp( 0.05, self.LifeAlp, 0 )
			self.Entity:SetColor( Color( own:GetColor().r, own:GetColor().g, own:GetColor().b, self.LifeAlp ) )
			return self.LifeAlp > 0.01
		elseif self:WaterLevel() > 0 then
            self.FadeTime = 0
            local phys = self.Entity:GetPhysicsObject()
            if IsValid( phys ) then
                phys:EnableMotion( false )
            end
        end

		return true
	end

	function EFFECT:Render()
		if !self.ImValid then return end
        self.Entity:DrawModel()
        if self.TagName == "" then return end

        local alp = math.Clamp( 1 -( EyePos():DistToSqr( self:GetPos() ) )/16384, 0, 1 )
        alp = math.min( alp, self.LifeAlp/255 )
        if alp <= 0 then return end

		local p1 = self:WorldSpaceCenter()
		local yy = ( p1 -EyePos() ):Angle().yaw
		local p2, a2 = LocalToWorld( Vector( 0, 0, 38 ), Angle( 0, yy -90, 90 ), p1, Angle( 0, 0, 0 ) )
		local col = self:GetColor()
		local zz = 60*( self:OBBMaxs().z -self:OBBMins().z )

		cam.Start3D2D( p2, a2, 0.01 )
			draw.SimpleTextOutlined( self.TagName, "xdeft_Font5", 0, 3800 -zz,
			Color( col.r, col.g, col.b, 255*alp ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, 128*alp ) )
		cam.End3D2D()

	end

	effects.Register( EFFECT, nam )
end
