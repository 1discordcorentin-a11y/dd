-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/sh_mallette.lua
local NET = "fva/mallette"

FVA.Mallette = {
    { cls = "fva_cle_roue", nom = "Clé à choc", article = "la clé à choc", info = "Démonter et remonter les roues", mdl = "models/feu_vert_atelier/cle_choc.mdl" },
    { cls = "fva_cric_portable", nom = "Cric rouleur", article = "le cric rouleur", info = "Lever la voiture au bas de caisse", mdl = "models/feu_vert_atelier/cric_corps.mdl" },
}

if SERVER then
    util.AddNetworkString( NET )

    local SON_SORTIR = "items/ammocrate_open.wav"
    local SON_RANGER = "items/ammocrate_close.wav"

    function FVA.Contenu( cls )
        for _, o in ipairs( FVA.Mallette ) do
            if o.cls == cls then return o end
        end
    end

    function FVA.RangerDansMallette( ply, arme )
        if not IsValid( ply ) or not IsValid( arme ) then return end
        if ( ply.FVA_Rangement or 0 ) > CurTime() then return end
        ply.FVA_Rangement = CurTime() + 0.5
        local cls = arme:GetClass()
        if ply:HasWeapon( "fva_trousse" ) then ply:SelectWeapon( "fva_trousse" ) end
        ply:StripWeapon( cls )
        ply:EmitSound( SON_RANGER, 60, 110, 0.5 )
    end

    net.Receive( NET, function( _, ply )
        if ( ply.FVA_Rangement or 0 ) > CurTime() then return end
        local o = FVA.Mallette[net.ReadUInt( 3 )]
        if not o or not ply:Alive() or not ply:HasWeapon( "fva_trousse" ) then return end
        ply.FVA_Rangement = CurTime() + 0.5
        for _, autre in ipairs( FVA.Mallette ) do
            if autre.cls ~= o.cls and ply:HasWeapon( autre.cls ) then ply:StripWeapon( autre.cls ) end
        end
        if not ply:HasWeapon( o.cls ) and not IsValid( FVA.Donner( ply, o.cls ) ) then return end
        ply:SelectWeapon( o.cls )
        ply:EmitSound( SON_SORTIR, 60, 110, 0.5 )
        FVA.Notifier( ply, "Vous sortez " .. o.article .. " de la mallette. R pour ranger." )
    end )

    timer.Create( "FVA_Mallette", 1, 0, function()
        for _, ply in ipairs( player.GetAll() ) do
            if not ply:HasWeapon( "fva_trousse" ) then
                for _, o in ipairs( FVA.Mallette ) do
                    if ply:HasWeapon( o.cls ) then ply:StripWeapon( o.cls ) end
                end
            end
        end
    end )
    return
end

net.Receive( NET, function() FVA.OuvrirMallette() end )

local bloque = 0

function FVA.Echap( panneau )
    if not input.IsKeyDown( KEY_ESCAPE ) and not gui.IsGameUIVisible() then return false end
    bloque = RealTime() + 0.6
    gui.HideGameUI()
    panneau:Remove()
    return true
end

hook.Add( "Think", "FVA_Echap", function()
    if RealTime() < bloque and gui.IsGameUIVisible() then gui.HideGameUI() end
end )

hook.Add( "OnPauseMenuShow", "FVA_Mallette", function()
    if RealTime() < bloque then return false end
    if IsValid( FVA.FenetreMallette ) then
        bloque = RealTime() + 0.6
        FVA.FenetreMallette:Remove()
        return false
    end
end )

local T = FVA.Theme
local S = FVA.S
local fenetre

function FVA.OuvrirMallette()
    if IsValid( fenetre ) then fenetre:Remove() return end
    local n = #FVA.Mallette
    local cw, ch, m = S( 190 ), S( 200 ), S( 14 )
    local W, H = m + n * ( cw + m ), S( 52 ) + ch + m + S( 30 )
    local f = vgui.Create( "EditablePanel" )
    f:SetSize( W, H )
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled( true )
    fenetre = f
    FVA.FenetreMallette = f

    function f:OnMousePressed( b )
        if b == MOUSE_RIGHT then self:Remove() end
    end

    function f:OnKeyCodePressed( k )
        if k == KEY_ESCAPE or k == KEY_E or k == KEY_TAB then self:Remove() end
    end

    function f:Think()
        if FVA.Echap( self ) then return end
        local arme = LocalPlayer():GetActiveWeapon()
        if not IsValid( arme ) or arme:GetClass() ~= "fva_trousse" then self:Remove() return end
    end

    function f:Paint( w, h )
        draw.RoundedBox( S( 8 ), 0, 0, w, h, T.Fond )
        draw.RoundedBoxEx( S( 8 ), 0, 0, w, S( 44 ), T.Carte, true, true, false, false )
        local lw = FVA.Logo( S( 8 ), S( 6 ), S( 32 ) )
        draw.SimpleText( "MALLETTE DE MÉCANO", "FVA_Texte", S( 22 ) + lw, S( 22 ), T.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.SimpleText( "Choisis un outil  ·  R pour ranger  ·  Échap pour fermer", "FVA_Petit", w / 2, h - S( 16 ), T.Doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    for i, o in ipairs( FVA.Mallette ) do
        local c = vgui.Create( "DButton", f )
        c:SetText( "" )
        c:SetPos( m + ( i - 1 ) * ( cw + m ), S( 52 ) )
        c:SetSize( cw, ch )
        local vue = vgui.Create( "DModelPanel", c )
        vue:SetPos( S( 8 ), S( 8 ) )
        vue:SetSize( cw - S( 16 ), ch - S( 64 ) )
        vue:SetModel( o.mdl )
        vue:SetMouseInputEnabled( false )
        vue:SetFOV( 32 )
        vue:SetAmbientLight( Color( 90, 90, 95 ) )
        vue:SetDirectionalLight( BOX_TOP, Color( 255, 255, 255 ) )
        vue:SetDirectionalLight( BOX_FRONT, Color( 170, 170, 170 ) )
        local ent = vue:GetEntity()
        if IsValid( ent ) then
            local mi, ma = ent:GetRenderBounds()
            local centre = ( mi + ma ) * 0.5
            local r = ( ma - mi ):Length()
            vue:SetLookAt( centre )
            vue:SetCamPos( centre + Vector( r * 0.9, r * 1.1, r * 0.55 ) )
        end
        function vue:LayoutEntity( e )
            e:SetAngles( Angle( 0, ( RealTime() * 30 ) % 360, 0 ) )
        end
        local possede = LocalPlayer():HasWeapon( o.cls )
        function c:Paint( w, h )
            draw.RoundedBox( S( 6 ), 0, 0, w, h, self:IsHovered() and T.CarteSurvol or T.Carte )
            if self:IsHovered() then
                surface.SetDrawColor( T.Accent )
                surface.DrawOutlinedRect( 0, 0, w, h, S( 2 ) )
            end
            draw.SimpleText( o.nom, "FVA_Texte", w / 2, h - S( 40 ), T.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            draw.SimpleText( possede and "En main" or o.info, "FVA_Petit", w / 2, h - S( 19 ), possede and T.AccentClair or T.Doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        function c:DoClick()
            net.Start( NET )
            net.WriteUInt( i, 3 )
            net.SendToServer()
            f:Remove()
        end
    end
end

