-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert/sh_menu.lua
FeuVert = FeuVert or {}

local RESEAU = "feu_vert/outil"
local PORTEE = 170

FeuVert.NomsOutils = {
    feu_vert_telecommande = "Commande du treuil",
    feu_vert_crochet = "Crochet du treuil",
    feu_vert_caisse = "Caisse à outils",
    feu_vert_roue = "Roue de secours",
}

local function Proche( ply, veh )
    return IsValid( veh ) and veh:NearestPoint( ply:GetPos() ):Distance( ply:GetPos() ) <= PORTEE
        or IsValid( veh ) and veh:NearestPoint( ply:EyePos() ):Distance( ply:EyePos() ) <= PORTEE
end

local function OutilsDe( veh )
    local liste = {}
    for i, zone in ipairs( veh.FeuVertOutils or {} ) do
        for _, cls in ipairs( zone.outils ) do liste[#liste + 1] = { cls = cls, zone = i } end
    end
    return liste
end

if SERVER then
    util.AddNetworkString( RESEAU )

    net.Receive( RESEAU, function( _, ply )
        if not IsValid( ply ) or not ply:Alive() or ply:InVehicle() then return end
        if ( ply.FeuVertPauseMenu or 0 ) > CurTime() then return end
        ply.FeuVertPauseMenu = CurTime() + 0.5

        local veh = net.ReadEntity()
        local cls = net.ReadString()
        if not IsValid( veh ) or not FeuVert.EstVehiculeDepannage( veh ) then return end
        if not Proche( ply, veh ) then
            FeuVert.Refuser( ply, "Rapprochez-vous du véhicule." )
            return
        end
        if cls == "" then
            if FeuVert.RangerOutil( ply ) then FeuVert.Notifier( ply, "Matériel rangé.", "outil" ) end
            return
        end

        local zone
        for _, o in ipairs( OutilsDe( veh ) ) do
            if o.cls == cls then zone = o.zone end
        end
        if not zone then return end
        FeuVert.PrendreOutil( ply, veh, zone, cls )
    end )
    return
end

local THEME = {
    Liste = Color( 11, 20, 40, 238 ),
    ListeTitre = Color( 0, 0, 0, 110 ),
    Trait = Color( 255, 255, 255, 16 ),
    Survol = Color( 255, 255, 255, 14 ),
    Accent = Color( 46, 170, 82 ),
    Texte = Color( 243, 239, 227 ),
    Clair = Color( 208, 212, 218 ),
    Doux = Color( 155, 164, 185 ),
    Eteint = Color( 92, 98, 107 ),
}

local echelle = 1
local function S( v ) return math.Round( v * echelle ) end

local function CreerPolices()
    echelle = math.Clamp( math.min( ScrW() / 1920, ScrH() / 1080 ) * 1.1, 0.6, 2.2 )
    surface.CreateFont( "FeuVertListeTexte", { font = "Roboto", size = S( 16 ), weight = 500, extended = true } )
    surface.CreateFont( "FeuVertListePetit", { font = "Roboto", size = S( 14 ), weight = 500, extended = true } )
    surface.CreateFont( "FeuVertListeTitre", { font = "Roboto", size = S( 12 ), weight = 800, extended = true } )
end
CreerPolices()
hook.Add( "OnScreenSizeChanged", "FeuVert_Polices", CreerPolices )

local ICONES = {
    feu_vert_telecommande = "commande",
    feu_vert_crochet = "crochet",
    feu_vert_caisse = "caisse",
    feu_vert_roue = "roue",
}
local materiaux = {}
local function DessinerIcone( nom, x, y, taille, couleur )
    materiaux[nom] = materiaux[nom] or Material( "feu_vert/icones/" .. nom .. ".png", "smooth mips" )
    surface.SetDrawColor( couleur )
    surface.SetMaterial( materiaux[nom] )
    surface.DrawTexturedRect( x, y, taille, taille )
end

local HAUTEUR_TITRE, HAUTEUR_LIGNE, LARGEUR_MIN = 26, 30, 190

local curseurActif = false
local survol
local menu

local function Fermer()
    if IsValid( menu ) then menu:Remove() end
    menu = nil
end

local function Cible()
    local ply = LocalPlayer()
    local x, y = input.GetCursorPos()
    local dir = gui.ScreenToVector( x, y )
    local oeil = ply:EyePos()
    local tr = util.TraceLine( { start = oeil, endpos = oeil + dir * 450, filter = ply } )
    local ent = tr.Entity
    while IsValid( ent ) and not ent.FeuVertOutils do ent = ent:GetParent() end
    if IsValid( ent ) and ent.FeuVertOutils then return ent end
end

local function Envoyer( veh, cls )
    return function()
        net.Start( RESEAU )
        net.WriteEntity( veh )
        net.WriteString( cls )
        net.SendToServer()
    end
end

local function OutilTenu()
    local ply = LocalPlayer()
    for cls in pairs( FeuVert.NomsOutils ) do
        if ply:HasWeapon( cls ) then return cls end
    end
end

local function Choix( veh )
    local liste, tenu, deCeVehicule = {}, OutilTenu(), false
    for _, o in ipairs( OutilsDe( veh ) ) do
        local nom = FeuVert.NomsOutils[o.cls] or o.cls
        if o.cls == tenu then
            deCeVehicule = true
            liste[#liste + 1] = { texte = "Ranger : " .. string.lower( nom ), icone = "ranger", detail = "en main", clic = Envoyer( veh, "" ) }
        else
            liste[#liste + 1] = {
                texte = nom, icone = ICONES[o.cls],
                detail = tenu and "échange" or nil,
                clic = Envoyer( veh, o.cls ),
            }
        end
    end
    if tenu and not deCeVehicule then

        for _, c in ipairs( liste ) do c.bloque, c.detail = true, "mains prises" end
    end
    return liste
end

local function Ouvrir( veh )
    Fermer()
    local titre, liste = veh.PrintName or "Véhicule", Choix( veh )
    if #liste == 0 then return end

    local largeur = S( LARGEUR_MIN )
    for _, c in ipairs( liste ) do
        surface.SetFont( "FeuVertListeTexte" )
        local w = surface.GetTextSize( c.texte ) + S( 36 )
        surface.SetFont( "FeuVertListePetit" )
        w = w + surface.GetTextSize( c.detail or "" ) + S( 34 )
        largeur = math.max( largeur, w )
    end

    local haut = S( HAUTEUR_TITRE )
    local m = vgui.Create( "EditablePanel" )
    m:SetSize( math.ceil( largeur ), haut + #liste * S( HAUTEUR_LIGNE ) + 1 )
    m:MakePopup()
    m:SetKeyboardInputEnabled( false )
    local cx, cy = input.GetCursorPos()
    m:SetPos( math.Clamp( cx + S( 4 ), 0, ScrW() - m:GetWide() ), math.Clamp( cy + S( 4 ), 0, ScrH() - m:GetTall() ) )

    function m:Paint( w, h )
        surface.SetDrawColor( THEME.Liste )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( THEME.ListeTitre )
        surface.DrawRect( 0, 0, w, haut )
        surface.SetDrawColor( THEME.Accent )
        surface.DrawRect( 0, 0, w, S( 2 ) )
        draw.SimpleText( string.upper( titre ), "FeuVertListeTitre", S( 12 ), haut / 2 + S( 1 ), THEME.Doux, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        surface.SetDrawColor( THEME.Trait )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end

    function m:Think()
        local ply = LocalPlayer()
        if not IsValid( veh ) or not ply:Alive() or not Proche( ply, veh ) or input.IsKeyDown( KEY_ESCAPE ) then Fermer() end
    end

    for i, c in ipairs( liste ) do
        local b = vgui.Create( "DButton", m )
        b:SetPos( 1, haut + ( i - 1 ) * S( HAUTEUR_LIGNE ) )
        b:SetSize( m:GetWide() - 2, S( HAUTEUR_LIGNE ) )
        b:SetText( "" )
        b:SetCursor( c.bloque and "arrow" or "hand" )
        function b:Paint( w, h )
            local actif = not c.bloque and self:IsHovered()
            local couleur = c.bloque and THEME.Eteint or actif and THEME.Texte or THEME.Clair
            if actif then
                surface.SetDrawColor( THEME.Survol )
                surface.DrawRect( 0, 0, w, h )
                surface.SetDrawColor( THEME.Accent )
                surface.DrawRect( 0, 0, S( 2 ), h )
            end
            if c.icone then DessinerIcone( c.icone, S( 11 ), ( h - S( 16 ) ) / 2, S( 16 ), couleur ) end
            draw.SimpleText( c.texte, "FeuVertListeTexte", S( 36 ), h / 2, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            if c.detail then
                draw.SimpleText( c.detail, "FeuVertListePetit", w - S( 11 ), h / 2, c.bloque and THEME.Eteint or THEME.Doux, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
            end
        end
        function b:DoClick()
            if c.bloque then return end
            surface.PlaySound( "ui/buttonclick.wav" )
            c.clic()
            Fermer()
        end
    end
    menu = m
end

local function PeutAvoirCurseur( ply )
    if not ply:Alive() or ply:InVehicle() then return false end
    if gui.IsGameUIVisible() or ply:IsTyping() then return false end
    return input.IsKeyDown( KEY_LALT ) or input.IsKeyDown( KEY_RALT )
end

hook.Add( "Think", "FeuVert_Curseur", function()
    local ply = LocalPlayer()
    if not IsValid( ply ) then return end

    local pres = false
    if PeutAvoirCurseur( ply ) or curseurActif then
        for _, e in ipairs( ents.FindInSphere( ply:GetPos(), 600 ) ) do
            if e.FeuVertOutils then pres = true break end
        end
    end
    local actif = pres and PeutAvoirCurseur( ply ) or ( curseurActif and IsValid( menu ) )
    if actif ~= curseurActif then
        curseurActif = actif
        gui.EnableScreenClicker( actif )
        if not actif then Fermer() end
    end
    survol = curseurActif and not IsValid( menu ) and Cible() or nil
end )

hook.Add( "GUIMousePressed", "FeuVert_Clic", function( bouton )
    if IsValid( menu ) then
        Fermer()
        if bouton ~= MOUSE_RIGHT then return end
    end
    if not curseurActif or bouton ~= MOUSE_RIGHT then return end
    local veh = Cible()
    if not veh then return end
    if not Proche( LocalPlayer(), veh ) then
        surface.PlaySound( "buttons/button10.wav" )
        return
    end
    Ouvrir( veh )
end )

hook.Add( "HUDPaint", "FeuVert_Survol", function()
    if not curseurActif then
        if IsValid( menu ) then Fermer() end
        return
    end
    if not IsValid( survol ) then return end
    local proche = Proche( LocalPlayer(), survol )
    local titre = ( survol.PrintName or "Véhicule" ) .. ( proche and "" or "  (trop loin)" )
    surface.SetFont( "FeuVertListeTexte" )
    local largeur, hauteur = surface.GetTextSize( titre ) + S( 22 ), S( 24 )
    local x, y = input.GetCursorPos()
    x, y = x + S( 18 ), y + S( 14 )
    surface.SetDrawColor( THEME.Liste )
    surface.DrawRect( x, y, largeur, hauteur )
    surface.SetDrawColor( proche and THEME.Accent or THEME.Eteint )
    surface.DrawRect( x, y, S( 2 ), hauteur )
    draw.SimpleText( titre, "FeuVertListeTexte", x + S( 12 ), y + hauteur / 2, THEME.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end )

