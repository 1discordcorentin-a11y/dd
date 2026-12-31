-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/cl_menu.lua
local C = FVA.Config
local N = FVA.Net

FVA.Theme = {
    Fond = Color( 11, 20, 40, 240 ),
    Bande = Color( 0, 0, 0, 110 ),
    Carte = Color( 19, 30, 54, 255 ),
    CarteSurvol = Color( 27, 41, 66, 255 ),
    Trait = Color( 255, 255, 255, 16 ),
    Survol = Color( 255, 255, 255, 14 ),
    Accent = Color( 46, 170, 82 ),
    Or = Color( 198, 163, 94 ),
    AccentClair = Color( 70, 200, 108 ),
    Texte = Color( 243, 239, 227 ),
    Clair = Color( 208, 212, 218 ),
    Doux = Color( 155, 164, 185 ),
    Eteint = Color( 92, 98, 107 ),
}
local T = FVA.Theme

local LOGO = FVA.LogoMat

function FVA.Logo( x, y, h, alpha )
    local w = h * 512 / 192
    surface.SetMaterial( LOGO )
    surface.SetDrawColor( 255, 255, 255, alpha or 255 )
    surface.DrawTexturedRect( x, y, w, h )
    return w
end

local echelle = 1
local function S( v ) return math.Round( v * echelle ) end
FVA.S = S

local function Polices()
    echelle = math.Clamp( math.min( ScrW() / 1920, ScrH() / 1080 ) * 1.1, 0.6, 2.2 )
    surface.CreateFont( "FVA_Texte", { font = "Roboto", size = S( 16 ), weight = 500, extended = true } )
    surface.CreateFont( "FVA_Petit", { font = "Roboto", size = S( 14 ), weight = 500, extended = true } )
    surface.CreateFont( "FVA_Titre", { font = "Roboto", size = S( 12 ), weight = 800, extended = true } )
    surface.CreateFont( "FVA_Grand", { font = "Roboto", size = S( 22 ), weight = 800, extended = true } )
    surface.CreateFont( "FVA_Touche", { font = "Roboto", size = S( 15 ), weight = 900, extended = true } )
end
Polices()
hook.Add( "OnScreenSizeChanged", "FVA_Polices", Polices )

local function Texte( t )
    if string.sub( t, 1, 1 ) == "#" then return language.GetPhrase( string.sub( t, 2 ) ) end
    return t
end

function FVA.Bouton( parent, texte, clic, principal )
    local b = vgui.Create( "DButton", parent )
    b:SetText( "" )
    b:SetCursor( "hand" )
    function b:Paint( w, h )
        local survol = self:IsHovered() and self:IsEnabled()
        local fond = principal and ( survol and T.Texte or T.Or ) or ( survol and T.CarteSurvol or T.Carte )
        if not self:IsEnabled() then fond = T.Carte end
        draw.RoundedBox( S( 4 ), 0, 0, w, h, fond )
        draw.SimpleText( texte, "FVA_Texte", w / 2, h / 2, self:IsEnabled() and ( principal and T.Fond or T.Texte ) or T.Eteint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    function b:DoClick()
        surface.PlaySound( "ui/buttonclick.wav" )
        clic()
    end
    return b
end

local menu

local function FermerMenu()
    if IsValid( menu ) then menu:Remove() end
    menu = nil
end

local ACTIONS_CLIENT = {
    cl_couleur = function() FVA.OuvrirCouleur() end,
    cl_ombres = function()
        local cv = GetConVar( "fva_lampe_ombres" )
        if not cv then return end
        RunConsoleCommand( "fva_lampe_ombres", cv:GetBool() and "0" or "1" )
        chat.AddText( T.Accent, "[Feu Vert] ", T.Texte, "Ombres des projecteurs : " .. ( cv:GetBool() and "désactivées" or "activées" ) )
    end,
}

local function OuvrirMenu( equip, liste )
    FermerMenu()
    local titre = equip.PrintName or "Équipement"
    surface.SetFont( "FVA_Titre" )
    local largeur = math.max( S( 230 ), surface.GetTextSize( string.upper( titre ) ) + S( 22 ) * 512 / 192 + S( 40 ) )
    for _, c in ipairs( liste ) do
        surface.SetFont( "FVA_Texte" )
        local w = surface.GetTextSize( c.texte ) + S( 30 )
        surface.SetFont( "FVA_Petit" )
        largeur = math.max( largeur, w + surface.GetTextSize( c.detail ) + S( 30 ) )
    end
    local haut, ligne = S( 30 ), S( 32 )
    local m = vgui.Create( "EditablePanel" )
    m:SetSize( math.ceil( largeur ), haut + #liste * ligne + 1 )
    m:Center()
    m:SetX( ScrW() / 2 + S( 40 ) )
    m:MakePopup()
    m:SetKeyboardInputEnabled( false )

    function m:Paint( w, h )
        surface.SetDrawColor( T.Fond )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( T.Bande )
        surface.DrawRect( 0, 0, w, haut )
        surface.SetDrawColor( T.Accent )
        surface.DrawRect( 0, 0, w, S( 2 ) )
        local lw = FVA.Logo( S( 8 ), haut / 2 - S( 11 ) + S( 1 ), S( 22 ) )
        draw.SimpleText( string.upper( titre ), "FVA_Titre", S( 22 ) + lw, haut / 2 + S( 1 ), T.Doux, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        surface.SetDrawColor( T.Trait )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end

    function m:Think()
        local ply = LocalPlayer()
        if not IsValid( equip ) or not ply:Alive() or input.IsKeyDown( KEY_ESCAPE )
            or equip:NearestPoint( ply:EyePos() ):Distance( ply:EyePos() ) > C.DistanceAction + 30 then
            FermerMenu()
        end
    end

    for i, c in ipairs( liste ) do
        local b = vgui.Create( "DButton", m )
        b:SetPos( 1, haut + ( i - 1 ) * ligne )
        b:SetSize( m:GetWide() - 2, ligne )
        b:SetText( "" )
        b:SetCursor( c.bloque and "arrow" or "hand" )
        function b:Paint( w, h )
            local actif = not c.bloque and self:IsHovered()
            if actif then
                surface.SetDrawColor( T.Survol )
                surface.DrawRect( 0, 0, w, h )
                surface.SetDrawColor( T.Accent )
                surface.DrawRect( 0, 0, S( 2 ), h )
            end
            local couleur = c.bloque and T.Eteint or actif and T.Texte or T.Clair
            draw.SimpleText( c.texte, "FVA_Texte", S( 14 ), h / 2, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            if c.detail ~= "" then
                draw.SimpleText( c.detail, "FVA_Petit", w - S( 12 ), h / 2, T.Doux, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
            end
        end
        function b:DoClick()
            if c.bloque then return end
            surface.PlaySound( "ui/buttonclick.wav" )
            FermerMenu()
            if ACTIONS_CLIENT[c.id] then
                ACTIONS_CLIENT[c.id]()
                return
            end
            net.Start( N.Action )
            net.WriteEntity( equip )
            net.WriteString( c.id )
            net.SendToServer()
        end
    end
    menu = m
end

net.Receive( N.Menu, function()
    local equip = net.ReadEntity()
    local liste = {}
    for i = 1, net.ReadUInt( 6 ) do
        liste[i] = { id = net.ReadString(), texte = Texte( net.ReadString() ), detail = net.ReadString(), bloque = net.ReadBool() }
    end
    if IsValid( equip ) and #liste > 0 then OuvrirMenu( equip, liste ) end
end )

local function Vise()
    local ply = LocalPlayer()
    local tr = ply:GetEyeTrace()
    if tr.HitPos:Distance( ply:EyePos() ) > C.DistanceAction then return end
    return FVA.Equipement( tr.Entity )
end

local touche, toucheT = "E", 0

hook.Add( "HUDPaint", "FVA_Invite", function()
    if IsValid( menu ) then return end
    local ply = LocalPlayer()
    if not IsValid( ply ) or ply:InVehicle() or not ply:Alive() then return end
    local equip = Vise()
    if not equip then return end

    local nom = equip.PrintName or "Équipement"
    local etat = equip.Etat and equip:Etat() or nil
    if RealTime() > toucheT then
        toucheT = RealTime() + 2
        touche = string.upper( input.LookupBinding( "+use" ) or "E" )
    end
    surface.SetFont( "FVA_Texte" )
    local w1 = surface.GetTextSize( nom )
    surface.SetFont( "FVA_Petit" )
    local w2 = etat and surface.GetTextSize( etat ) or 0
    local largeur = math.max( w1, w2 ) + S( 66 )
    local hauteur = etat and S( 50 ) or S( 34 )
    local x, y = ScrW() / 2 - largeur / 2, ScrH() * 0.62

    surface.SetDrawColor( T.Fond )
    surface.DrawRect( x, y, largeur, hauteur )
    surface.SetDrawColor( T.Accent )
    surface.DrawRect( x, y, S( 2 ), hauteur )
    draw.RoundedBox( S( 4 ), x + S( 12 ), y + hauteur / 2 - S( 12 ), S( 24 ), S( 24 ), T.Accent )
    draw.SimpleText( touche, "FVA_Touche", x + S( 24 ), y + hauteur / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    if etat then
        draw.SimpleText( nom, "FVA_Texte", x + S( 46 ), y + S( 8 ), T.Texte )
        draw.SimpleText( etat, "FVA_Petit", x + S( 46 ), y + S( 28 ), T.Doux )
    else
        draw.SimpleText( nom, "FVA_Texte", x + S( 46 ), y + hauteur / 2, T.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
end )

