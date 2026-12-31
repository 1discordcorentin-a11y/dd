-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/cl_couleur.lua
local C = FVA.Config
local T = FVA.Theme
local S = FVA.S

local fenetre

local function Hex( c ) return string.format( "#%02X%02X%02X", c.r, c.g, c.b ) end

local function LireHex( t )
    t = string.gsub( string.Trim( t ), "^#", "" )
    if #t == 3 then t = string.gsub( t, ".", "%0%0" ) end
    if not string.match( t, "^%x%x%x%x%x%x$" ) then return nil end
    return Color( tonumber( string.sub( t, 1, 2 ), 16 ), tonumber( string.sub( t, 3, 4 ), 16 ), tonumber( string.sub( t, 5, 6 ), 16 ) )
end

function FVA.OuvrirCouleur()
    if IsValid( fenetre ) then fenetre:Remove() end
    local v = LocalPlayer():GetNWVector( "FVA_Couleur", Vector( 255, 255, 255 ) )
    local choix = Color( v.x, v.y, v.z )

    local W, H = S( 440 ), S( 520 )
    local f = vgui.Create( "EditablePanel" )
    f:SetSize( W, H )
    f:Center()
    f:MakePopup()
    fenetre = f
    function f:Paint( w, h )
        surface.SetDrawColor( T.Fond )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( T.Accent )
        surface.DrawRect( 0, 0, w, S( 44 ) )
        local lw = FVA.Logo( S( 8 ), S( 6 ), S( 32 ) )
        draw.SimpleText( "COULEUR DE PEINTURE", "FVA_Texte", S( 30 ) + lw, S( 22 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        surface.SetDrawColor( T.Trait )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end
    function f:OnKeyCodePressed( k )
        if k == KEY_ESCAPE then self:Remove() end
    end

    local mixer, hex
    local function Choisir( c, depuis )
        choix = Color( c.r, c.g, c.b )
        if depuis ~= mixer and IsValid( mixer ) then mixer:SetColor( choix ) end
        if depuis ~= hex and IsValid( hex ) then hex:SetText( Hex( choix ) ) end
    end

    local cols, taille, ecart = 8, S( 42 ), S( 8 )
    for i, c in ipairs( C.Palette ) do
        local b = vgui.Create( "DButton", f )
        b:SetText( "" )
        b:SetSize( taille, taille )
        b:SetPos( S( 16 ) + ( ( i - 1 ) % cols ) * ( taille + ecart ), S( 58 ) + math.floor( ( i - 1 ) / cols ) * ( taille + ecart ) )
        function b:Paint( w, h )
            draw.RoundedBox( S( 4 ), 0, 0, w, h, ( self:IsHovered() or choix == c ) and color_white or Color( 0, 0, 0, 0 ) )
            draw.RoundedBox( S( 3 ), S( 2 ), S( 2 ), w - S( 4 ), h - S( 4 ), c )
        end
        function b:DoClick()
            surface.PlaySound( "ui/buttonclick.wav" )
            Choisir( c )
        end
    end

    mixer = vgui.Create( "DColorMixer", f )
    mixer:SetPos( S( 16 ), S( 166 ) )
    mixer:SetSize( W - S( 32 ), S( 230 ) )
    mixer:SetPalette( false )
    mixer:SetAlphaBar( false )
    mixer:SetWangs( true )
    mixer:SetColor( choix )
    function mixer:ValueChanged( c ) Choisir( c, mixer ) end

    hex = vgui.Create( "DTextEntry", f )
    hex:SetPos( S( 16 ), S( 410 ) )
    hex:SetSize( S( 150 ), S( 34 ) )
    hex:SetFont( "FVA_Texte" )
    hex:SetText( Hex( choix ) )
    hex:SetUpdateOnType( true )
    function hex:OnValueChange( t )
        local c = LireHex( t )
        if c then Choisir( c, hex ) end
    end

    local apercu = vgui.Create( "DPanel", f )
    apercu:SetPos( S( 178 ), S( 410 ) )
    apercu:SetSize( W - S( 194 ), S( 34 ) )
    function apercu:Paint( w, h )
        draw.RoundedBox( S( 4 ), 0, 0, w, h, choix )
        local clair = ( choix.r * 0.3 + choix.g * 0.59 + choix.b * 0.11 ) > 140
        draw.SimpleText( Hex( choix ), "FVA_Petit", w / 2, h / 2, clair and Color( 20, 20, 20 ) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    local annuler = FVA.Bouton( f, "Fermer", function() f:Remove() end )
    annuler:SetPos( S( 16 ), H - S( 58 ) )
    annuler:SetSize( W / 2 - S( 24 ), S( 40 ) )

    local valider = FVA.Bouton( f, "Charger le pistolet", function()
        net.Start( FVA.Net.Couleur )
        net.WriteUInt( math.Clamp( math.Round( choix.r ), 0, 255 ), 8 )
        net.WriteUInt( math.Clamp( math.Round( choix.g ), 0, 255 ), 8 )
        net.WriteUInt( math.Clamp( math.Round( choix.b ), 0, 255 ), 8 )
        net.SendToServer()
        chat.AddText( T.Accent, "[Feu Vert] ", T.Texte, "Couleur chargée : ", choix, Hex( choix ) )
        f:Remove()
    end, true )
    valider:SetPos( W / 2 + S( 8 ), H - S( 58 ) )
    valider:SetSize( W / 2 - S( 24 ), S( 40 ) )
end

