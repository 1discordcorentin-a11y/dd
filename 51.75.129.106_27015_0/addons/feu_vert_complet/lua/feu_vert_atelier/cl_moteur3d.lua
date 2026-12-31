-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/cl_moteur3d.lua
local T = FVA.Theme
local S = FVA.S
local NET = "fva/geste"
local DUREE = 2

local SCENE = { { mdl = "models/feu_vert_atelier/moteur_bloc.mdl" } }
for i, p in ipairs( FVA.PiecesMoteur ) do SCENE[#SCENE + 1] = { piece = i, mdl = p.mdl, mi = p.mi, ma = p.ma, centre = ( p.mi + p.ma ) * 0.5 } end

local CENTRE = Vector( -3, 2, 13 )
local FUMEE = Material( "particle/smokesprites_0001" )
local fenetre

local function Modeles()
    local liste = {}
    for i, s in ipairs( SCENE ) do
        local m = ClientsideModel( s.mdl, RENDERGROUP_OPAQUE )
        if IsValid( m ) then
            m:SetNoDraw( true )
            m:SetPos( vector_origin )
            m:SetAngles( angle_zero )
            m:SetupBones()
        end
        liste[i] = m
    end
    return liste
end

local function Panne( veh, i )
    return bit.band( veh:GetNW2Int( "FVA_Pannes", 0 ), bit.lshift( 1, i - 1 ) ) ~= 0
end

function FVA.OuvrirMoteur( veh )
    if IsValid( fenetre ) then return end
    if not IsValid( veh ) or not veh:GetNW2Bool( "FVA_Capot", false ) then return end
    local modeles = Modeles()
    local W, H = math.floor( ScrW() * 0.62 ), math.floor( ScrH() * 0.7 )
    local f = vgui.Create( "EditablePanel" )
    f:SetSize( W, H )
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled( true )
    fenetre = f
    FVA.FenetreMoteur = f

    local lacet, tangage, dist = 230, 40, 100
    local tourne, sx, sy
    local survol, tenu, debut, attente = nil, nil, 0, false
    local fini
    local ecrans = {}
    local nom = veh.PrintName or "Véhicule"

    function f:OnRemove()
        for _, m in pairs( modeles ) do if IsValid( m ) then m:Remove() end end
        FVA.FenetreMoteur = nil
    end

    function f:Think()
        FVA.Echap( self )
    end

    function f:OnKeyCodePressed( k )
        if k == KEY_ESCAPE then self:Remove() end
    end

    function f:Paint( w, h )
        surface.SetDrawColor( T.Fond )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( T.Accent )
        surface.DrawRect( 0, 0, w, S( 44 ) )
        local lw = FVA.Logo( S( 8 ), S( 6 ), S( 32 ) )
        draw.SimpleText( "MOTEUR  ·  " .. string.upper( nom ), "FVA_Texte", S( 30 ) + lw, S( 22 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.SimpleText( "Échap : fermer", "FVA_Petit", w - S( 16 ), S( 22 ), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        draw.SimpleText( "Clic gauche maintenu : réparer une pièce qui fume   ·   Clic droit + glisser : tourner   ·   Molette : zoom", "FVA_Petit", w / 2, h - S( 18 ), T.Doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        surface.SetDrawColor( T.Trait )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end

    local vue = vgui.Create( "Panel", f )
    vue:SetPos( S( 12 ), S( 56 ) )
    vue:SetSize( W - S( 24 ), H - S( 96 ) )

    local function Camera()
        local a = Angle( tangage, lacet, 0 )
        return CENTRE - a:Forward() * dist, a
    end

    local function Viser()
        local mx, my = vue:CursorPos()
        local w, h = vue:GetSize()
        if mx < 0 or my < 0 or mx > w or my > h then return end
        local pos, a = Camera()
        local dir = ( a:Forward() * ( w / ( 2 * math.tan( math.rad( 25 ) ) ) ) + a:Right() * ( mx - w / 2 ) - a:Up() * ( my - h / 2 ) ):GetNormalized()
        local meilleur, tmin
        for i, s in ipairs( SCENE ) do
            if s.piece and s.mi and Panne( veh, s.piece ) then
                local _, _, t = util.IntersectRayWithOBB( pos, dir * 1000, vector_origin, angle_zero, s.mi - Vector( 0.5, 0.5, 0.5 ), s.ma + Vector( 0.5, 0.5, 0.5 ) )
                if t and ( not tmin or t < tmin ) then meilleur, tmin = i, t end
            end
        end
        return meilleur
    end

    function vue:OnMousePressed( b )
        if b == MOUSE_RIGHT then
            tourne = true
            sx, sy = input.GetCursorPos()
            self:MouseCapture( true )
        end
    end

    function vue:OnMouseReleased( b )
        if b == MOUSE_RIGHT then
            tourne = false
            self:MouseCapture( false )
        end
    end

    function vue:OnMouseWheeled( d )
        dist = math.Clamp( dist - d * 8, 45, 170 )
    end

    function vue:Think()
        if tourne then
            local x, y = input.GetCursorPos()
            lacet = lacet - ( x - sx ) * 0.4
            tangage = math.Clamp( tangage + ( y - sy ) * 0.3, 5, 85 )
            sx, sy = x, y
        end
        local ply = LocalPlayer()
        local arme = ply:GetActiveWeapon()
        if not IsValid( veh ) or not ply:Alive() or ply:GetPos():DistToSqr( veh:GetPos() ) > 300 * 300 or not IsValid( arme ) or arme:GetClass() ~= "fva_trousse" then
            f:Remove()
            return
        end
        if fini then
            if CurTime() > fini then f:Remove() end
            return
        end
        if veh:GetNW2Int( "FVA_Pannes", 0 ) == 0 then
            fini = CurTime() + 1.6
            surface.PlaySound( "buttons/button14.wav" )
            return
        end
        survol = Viser()
        local bas = input.IsMouseDown( MOUSE_LEFT ) and self:IsHovered()
        if not bas then attente = false end
        if not bas or attente or not survol then
            tenu = nil
            return
        end
        if tenu ~= survol then tenu, debut = survol, CurTime() end
        if ( self.Son or 0 ) < CurTime() then
            self.Son = CurTime() + 0.3
            surface.PlaySound( "physics/metal/metal_solid_impact_soft" .. math.random( 1, 3 ) .. ".wav" )
        end
        if CurTime() - debut >= DUREE then
            net.Start( NET )
            net.WriteEntity( veh )
            net.WriteUInt( SCENE[tenu].piece, 3 )
            net.SendToServer()
            surface.PlaySound( "buttons/lever7.wav" )
            tenu, attente = nil, true
        end
    end

    function vue:Paint( w, h )
        draw.RoundedBox( S( 6 ), 0, 0, w, h, Color( 20, 21, 24 ) )
        if not IsValid( veh ) then return end
        local x, y = self:LocalToScreen( 0, 0 )
        local pos, a = Camera()
        cam.Start3D( pos, a, 50, x, y, w, h, 5, 2000 )
        render.SuppressEngineLighting( true )
        render.ResetModelLighting( 0.3, 0.3, 0.33 )
        render.SetModelLighting( BOX_TOP, 0.85, 0.85, 0.85 )
        render.SetModelLighting( BOX_FRONT, 0.55, 0.55, 0.55 )
        render.SetModelLighting( BOX_LEFT, 0.5, 0.5, 0.52 )
        render.SetModelLighting( BOX_RIGHT, 0.45, 0.45, 0.48 )
        render.SetColorMaterial()
        render.DrawQuad( Vector( 40, 34, -0.5 ), Vector( 40, -30, -0.5 ), Vector( -44, -30, -0.5 ), Vector( -44, 34, -0.5 ), Color( 30, 31, 34 ) )
        local pulse = 0.55 + math.sin( CurTime() * 6 ) * 0.25
        for i, s in ipairs( SCENE ) do
            local m = modeles[i]
            if IsValid( m ) then
                local panne = s.piece and Panne( veh, s.piece )
                if panne then
                    if survol == i then render.SetColorModulation( 1, 0.9, 0.3 ) else render.SetColorModulation( 1, pulse * 0.6, pulse * 0.5 ) end
                end
                m:DrawModel()
                render.SetColorModulation( 1, 1, 1 )
                if s.piece and s.centre then
                    ecrans[i] = Vector( s.centre.x, s.centre.y, s.piece == 5 and s.mi.z - 3 or s.ma.z + 3 )
                    if panne then
                        render.SetMaterial( FUMEE )
                        for k = 0, 3 do
                            local t = ( CurTime() * 0.6 + k / 4 + i * 0.3 ) % 1
                            render.DrawSprite( Vector( s.centre.x + math.sin( t * 5 + k ) * 2, s.centre.y, s.ma.z + t * 18 ), 4 + t * 12, 4 + t * 12, Color( 120, 120, 125, 150 * ( 1 - t ) ) )
                        end
                    end
                end
            end
        end
        render.SuppressEngineLighting( false )
        cam.End3D()
        for i, s in ipairs( SCENE ) do
            local e = ecrans[i]
            local d = e and ( e - pos )
            local av = d and d:Dot( a:Forward() )
            if s.piece and av and av > 1 then
                local k = w / ( 2 * math.tan( math.rad( 25 ) ) ) / av
                local panne = Panne( veh, s.piece )
                local px, py = w / 2 + d:Dot( a:Right() ) * k, h / 2 - d:Dot( a:Up() ) * k
                local texte = FVA.PiecesMoteur[s.piece].nom
                surface.SetFont( "FVA_Petit" )
                local tw, th = surface.GetTextSize( texte )
                draw.RoundedBox( S( 4 ), px - tw / 2 - S( 8 ), py - th / 2 - S( 4 ), tw + S( 16 ), th + S( 8 ), Color( 11, 20, 40, 220 ) )
                draw.SimpleText( texte, "FVA_Petit", px, py, panne and ( survol == i and Color( 245, 200, 40 ) or Color( 230, 70, 60 ) ) or T.AccentClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                if tenu == i then
                    local f2 = math.Clamp( ( CurTime() - debut ) / DUREE, 0, 1 )
                    draw.RoundedBox( S( 3 ), px - S( 50 ), py + th / 2 + S( 8 ), S( 100 ), S( 8 ), T.Carte )
                    draw.RoundedBox( S( 3 ), px - S( 50 ), py + th / 2 + S( 8 ), S( 100 ) * f2, S( 8 ), T.Accent )
                end
            end
        end
        local n = 0
        for i = 1, #FVA.PiecesMoteur do if Panne( veh, i ) then n = n + 1 end end
        local titre = fini and "Moteur réparé !" or ( "Pièces à réparer : " .. n )
        draw.SimpleText( titre, "FVA_Grand", S( 16 ), S( 14 ), fini and T.AccentClair or T.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
    end
end

