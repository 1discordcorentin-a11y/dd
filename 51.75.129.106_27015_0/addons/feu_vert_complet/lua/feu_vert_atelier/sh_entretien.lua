-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/sh_entretien.lua
local NET = "fva/geste"
if SERVER then util.AddNetworkString( NET ) end
local ETOILE = { 1, 3, 5, 2, 4 }
local DUREE = { ecrou = 0.7, depose = 1.2, pose = 1.5, capot = 1, piece = 2, gonfler = 3.5 }

function FVA.PosValve( o, a, r )
    local t = math.rad( 50 )
    return o + a:Forward() * ( math.cos( t ) * r * 0.62 ) + a:Right() * ( math.sin( t ) * r * 0.62 )
end

FVA.PiecesMoteur = {
    { nom = "Bobines d'allumage", mdl = "models/feu_vert_atelier/moteur_bobines.mdl", mi = Vector( -9, -2.5, 23 ), ma = Vector( 9, 2.5, 25.6 ) },
    { nom = "Batterie", mdl = "models/feu_vert_atelier/moteur_batterie.mdl", mi = Vector( -11, 14.8, 7 ), ma = Vector( 1, 23.2, 17 ) },
    { nom = "Filtre à air", mdl = "models/feu_vert_atelier/moteur_filtre.mdl", mi = Vector( 1.3, 13, 16.5 ), ma = Vector( 19.5, 21.8, 22.3 ) },
    { nom = "Alternateur", mdl = "models/feu_vert_atelier/moteur_alternateur.mdl", mi = Vector( 7, -12.6, 5.6 ), ma = Vector( 16, -6, 12.4 ) },
    { nom = "Courroie", mdl = "models/feu_vert_atelier/moteur_courroie.mdl", mi = Vector( 14.3, -11.2, 2.4 ), ma = Vector( 15.4, 4, 16.5 ) },
    { nom = "Radiateur", mdl = "models/feu_vert_atelier/moteur_radiateur.mdl", mi = Vector( 19.5, -14.8, 5 ), ma = Vector( 22.2, 14.8, 21 ) },
}
local PIECES = FVA.PiecesMoteur

local function Rayon( w )
    return w.GetRadius and w:GetRadius() or 15
end

function FVA.RepereRoue( w )
    local veh = w:GetParent()
    if not IsValid( veh ) then return end
    local r = Rayon( w )
    local gauche = veh:WorldToLocal( w:GetPos() ).y >= 0
    local moto = FVA.EstMoto( veh )
    if moto and CLIENT then
        local etat = w:GetNW2Int( "FVA_E", 0 )
        if w.FVA_Cote == nil or etat == 0 or w.FVA_CoteE ~= etat then
            w.FVA_Cote, w.FVA_CoteE = veh:WorldToLocal( LocalPlayer():EyePos() ).y >= 0, etat
        end
        gauche = w.FVA_Cote
    end
    local n = gauche and -veh:GetRight() or veh:GetRight()
    local a = n:Angle()
    a:RotateAroundAxis( a:Up(), 90 )
    a:RotateAroundAxis( a:Forward(), 90 )
    return w:GetPos() + n * ( r * ( moto and 0.24 or 0.32 ) ), a, n, r, veh
end

function FVA.PosEcrou( o, a, r, i )
    local t = math.rad( -90 + ( i - 1 ) * 72 )
    return o + a:Forward() * ( math.cos( t ) * r * 0.3 ) + a:Right() * ( math.sin( t ) * r * 0.3 )
end

function FVA.RepereMoteur( veh )
    local r = veh.FVA_Moteur
    if r then return r[1], r[2], r[3] end
    if FVA.EstMoto( veh ) then
        veh.FVA_Moteur = { veh:OBBCenter(), 30, 20 }
        return veh:OBBCenter(), 30, 20
    end
    local f = veh.EngineFireOffsets and veh.EngineFireOffsets[1] or veh.EngineSmokeStrips and veh.EngineSmokeStrips[1]
    local base
    if f and f.offset then
        local z = f.offset.z
        for _, h in ipairs( veh.Headlights or {} ) do if h.offset then z = math.max( z, h.offset.z ) end end
        base = Vector( f.offset.x - 30, 0, z + 9 )
    else
        local mi, ma = veh:OBBMins(), veh:OBBMaxs()
        base = Vector( ma.x - ( ma.x - mi.x ) * 0.2, 0, mi.z + ( ma.z - mi.z ) * 0.45 )
    end
    local y = 0
    for _, e in ipairs( veh:GetChildren() ) do
        if e:GetClass() == "glide_wheel" then y = math.max( y, math.abs( veh:WorldToLocal( e:GetPos() ).y ) ) end
    end
    if y == 0 then y = 32 end
    veh.FVA_Moteur = { base, 46, y * 1.5 }
    return base, 46, y * 1.5
end

if SERVER then
    local capots = {}

    local function FermerCapot( veh )
        if not IsValid( veh ) then return end
        veh:SetNW2Bool( "FVA_Capot", false )
        veh:SetNW2Int( "FVA_Pannes", 0 )
        capots[veh] = nil
    end

    timer.Create( "FVA_Leve", 0.5, 0, function()
        for _, v in ents.Iterator() do
            if v.IsGlideVehicle then
                local leve = IsValid( v.FVA_Equip )
                if v:GetNW2Bool( "FVA_Leve", false ) ~= leve then v:SetNW2Bool( "FVA_Leve", leve ) end
            end
        end
    end )

    timer.Create( "FVA_Capots", 5, 0, function()
        for veh, t in pairs( capots ) do
            if not IsValid( veh ) then capots[veh] = nil
            elseif CurTime() - t > 120 or IsValid( veh:GetDriver() ) then FermerCapot( veh ) end
        end
    end )

    local function Roue( ply, w, k )
        local veh = w:GetParent()
        if not IsValid( veh ) or not veh.IsGlideVehicle then return end
        local arme = ply:GetActiveWeapon()
        if not IsValid( arme ) or arme:GetClass() ~= "fva_cle_roue" then return end
        if ply:EyePos():DistToSqr( w:GetPos() ) > 170 * 170 then return end
        if not IsValid( veh.FVA_Equip ) then
            FVA.Refuser( ply, "Levez d'abord le véhicule (cric rouleur ou pont)." )
            return
        end
        if IsValid( veh:GetDriver() ) then
            FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
            return
        end
        if FVA.EstMoto( veh ) then FVA.Bequille( veh ) end
        local e, m = w:GetNW2Int( "FVA_E", 0 ), w:GetNW2Int( "FVA_N", 31 )
        if e == 0 then
            if not ( w.IsBlown and w:IsBlown() ) or k < 1 then return end
            e, m = 1, 31
            w:SetNW2Int( "FVA_E", 1 )
        end
        if e == 1 then
            if k >= 1 and k <= 5 and bit.band( m, bit.lshift( 1, k - 1 ) ) ~= 0 then
                w:SetNW2Int( "FVA_N", bit.band( m, bit.bnot( bit.lshift( 1, k - 1 ) ) ) )
                w:EmitSound( "physics/metal/metal_solid_impact_bullet" .. math.random( 1, 4 ) .. ".wav", 65, 110, 0.6 )
            elseif k == 0 and m == 0 then
                w:SetNW2Int( "FVA_E", 2 )
                if not w.GlideIsHidden then w:SetNoDraw( true ) end
                w:EmitSound( "physics/rubber/rubber_tire_impact_hard" .. math.random( 1, 3 ) .. ".wav", 70, 100, 0.8 )
            end
        elseif e == 2 and k == 0 then
            if not w.GlideIsHidden then w:SetNoDraw( false ) end
            w:SetNW2Int( "FVA_E", 3 )
            w:SetNW2Int( "FVA_N", 0 )
            w:SetNW2Int( "FVA_O", 1 )
            w:EmitSound( "physics/rubber/rubber_tire_impact_soft" .. math.random( 1, 3 ) .. ".wav", 70, 100, 0.8 )
        elseif e == 3 and k >= 1 and k <= 5 then
            local o = w:GetNW2Int( "FVA_O", 1 )
            if bit.band( m, bit.lshift( 1, k - 1 ) ) ~= 0 then return end
            if ETOILE[o] ~= k then
                FVA.Refuser( ply, "Serrez en étoile : suivez les numéros." )
                return
            end
            w:SetNW2Int( "FVA_N", bit.bor( m, bit.lshift( 1, k - 1 ) ) )
            w:EmitSound( "physics/metal/metal_solid_impact_bullet" .. math.random( 1, 4 ) .. ".wav", 65, 95, 0.6 )
            if o >= 5 then
                w:SetNW2Int( "FVA_E", 4 )
                FVA.Notifier( ply, "Roue serrée : gonflez-la à la valve." )
            else
                w:SetNW2Int( "FVA_O", o + 1 )
            end
        elseif e == 4 and k == 6 then
            w:Repair()
            w:SetNW2Int( "FVA_E", 0 )
            w:SetNW2Int( "FVA_N", 31 )
            w:EmitSound( "physics/rubber/rubber_tire_impact_hard" .. math.random( 1, 3 ) .. ".wav", 65, 120, 0.6 )
            FVA.Notifier( ply, "Roue changée et gonflée à 2,3 bar." )
        end
    end

    local function Moteur( ply, veh, k )
        if not FVA.EstReparable( veh ) or not veh.GetEngineHealth then return end
        local arme = ply:GetActiveWeapon()
        if not IsValid( arme ) or arme:GetClass() ~= "fva_trousse" then return end
        if ply:EyePos():DistToSqr( veh:LocalToWorld( FVA.RepereMoteur( veh ) ) ) > 180 * 180 then return end
        if IsValid( veh:GetDriver() ) then
            FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
            return
        end
        if FVA.EstMoto( veh ) then FVA.Bequille( veh ) end
        local ouvert = veh:GetNW2Bool( "FVA_Capot", false )
        if k == 0 then
            if ouvert then return end
            local sante = veh:GetEngineHealth()
            if sante >= 0.99 then
                FVA.Refuser( ply, "Le moteur est en bon état." )
                return
            end
            local n = sante < 0.35 and 3 or sante < 0.7 and 2 or 1
            local liste = {}
            for i = 1, #PIECES do liste[i] = i end
            table.Shuffle( liste )
            local m = 0
            for i = 1, n do m = bit.bor( m, bit.lshift( 1, liste[i] - 1 ) ) end
            veh:SetNW2Int( "FVA_Pannes", m )
            veh:SetNW2Bool( "FVA_Capot", true )
            veh:EmitSound( "items/ammocrate_open.wav", 60, 100, 0.6 )
            capots[veh] = CurTime()
            return
        end
        if not ouvert or k > #PIECES then return end
        local m = veh:GetNW2Int( "FVA_Pannes", 0 )
        if bit.band( m, bit.lshift( 1, k - 1 ) ) == 0 then return end
        m = bit.band( m, bit.bnot( bit.lshift( 1, k - 1 ) ) )
        veh:SetNW2Int( "FVA_Pannes", m )
        veh:EmitSound( "buttons/lever7.wav", 65, 100, 0.6 )
        capots[veh] = CurTime()
        if m == 0 then
            if veh.SetIsEngineOnFire then veh:SetIsEngineOnFire( false ) end
            veh:SetEngineHealth( 1 )
            if veh.UpdateHealthOutputs then veh:UpdateHealthOutputs() end
            FVA.Notifier( ply, "Moteur réparé." )
            timer.Simple( 1.5, function() FermerCapot( veh ) end )
        end
    end

    net.Receive( NET, function( _, ply )
        if ( ply.FVA_Geste or 0 ) > CurTime() then return end
        ply.FVA_Geste = CurTime() + 0.45
        local ent, k = net.ReadEntity(), net.ReadUInt( 3 )
        if not IsValid( ent ) or not ply:Alive() then return end
        if ent:GetClass() == "glide_wheel" then Roue( ply, ent, k ) else Moteur( ply, ent, k ) end
    end )
    return
end

local JAUNE = Color( 245, 200, 40 )
local VERT = Color( 70, 200, 108 )
local ACIER = Color( 200, 204, 210 )
local SOMBRE = Color( 30, 31, 34 )
local DISQUE = Color( 120, 124, 130 )
local ROUGE = Color( 230, 60, 50 )
local FOND = Color( 11, 20, 40, 220 )

surface.CreateFont( "FVA_Monde", { font = "Roboto", size = 46, weight = 800, extended = true } )
surface.CreateFont( "FVA_MondeN", { font = "Roboto", size = 30, weight = 900, extended = true } )

local polys = {}
local function Poly( x, y, r, n, c, rot )
    local base = polys[n]
    if not base then
        base = {}
        for i = 0, n - 1 do
            local t = i / n * math.pi * 2
            base[i + 1] = { math.cos( t ), math.sin( t ) }
        end
        polys[n] = base
    end
    local p = {}
    for i, b in ipairs( base ) do p[i] = { x = x + b[1] * r, y = y + b[2] * r } end
    draw.NoTexture()
    surface.SetDrawColor( c )
    surface.DrawPoly( p )
end

local function Arc( x, y, r, f, c )
    local seg = math.max( 2, math.floor( 40 * f ) )
    surface.SetDrawColor( c )
    for i = 0, seg - 1 do
        local t1 = -math.pi / 2 + i / 40 * math.pi * 2
        local t2 = -math.pi / 2 + ( i + 1 ) / 40 * math.pi * 2
        for e = 0, 3 do
            surface.DrawLine( x + math.cos( t1 ) * ( r + e ), y + math.sin( t1 ) * ( r + e ), x + math.cos( t2 ) * ( r + e ), y + math.sin( t2 ) * ( r + e ) )
        end
    end
end

local function Etiquette( texte, x, y, c )
    surface.SetFont( "FVA_Monde" )
    local w, h = surface.GetTextSize( texte )
    draw.RoundedBox( 8, x - w / 2 - 16, y - h / 2 - 6, w + 32, h + 12, FOND )
    draw.SimpleText( texte, "FVA_Monde", x, y, c or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

local maintien = { ent = nil, k = nil, t = 0, f = 0 }
local attendre = false
local cible
local feux

local function Rayon2D( o, a, n )
    local ply = LocalPlayer()
    local hit = util.IntersectRayWithPlane( ply:EyePos(), ply:GetAimVector(), o, n )
    if not hit then return end
    local d = hit - o
    return d:Dot( a:Forward() ), d:Dot( a:Right() ), hit
end

local function CibleRoue()
    local ply = LocalPlayer()
    local meilleur, dist = nil, 170 * 170
    for _, w in ipairs( ents.FindInSphere( ply:EyePos(), 170 ) ) do
        if w:GetClass() == "glide_wheel" and ( w:GetNW2Int( "FVA_E", 0 ) > 0 or ( w.IsBlown and w:IsBlown() ) ) then
            local d = w:GetPos():DistToSqr( ply:EyePos() )
            if d < dist then meilleur, dist = w, d end
        end
    end
    if not meilleur then return end
    local o, a, n, r, veh = FVA.RepereRoue( meilleur )
    if not o then return end
    if FVA.EstMoto( veh ) and not veh:GetNW2Bool( "FVA_Leve", false ) then return FVA.CibleBequille( veh ) end
    local x, y = Rayon2D( o, a, n )
    local res = { w = meilleur, veh = veh, o = o, a = a, n = n, r = r }
    if not x or x * x + y * y > ( r * 1.15 ) ^ 2 then return res end
    local e, m = meilleur:GetNW2Int( "FVA_E", 0 ), meilleur:GetNW2Int( "FVA_N", 31 )
    if not veh:GetNW2Bool( "FVA_Leve", false ) then return res end
    if e <= 1 then
        if e == 1 and m == 0 then
            res.k, res.duree = 0, DUREE.depose
            return res
        end
        for i = 1, 5 do
            if bit.band( m, bit.lshift( 1, i - 1 ) ) ~= 0 then
                local p = FVA.PosEcrou( o, a, r, i ) - o
                local px, py = p:Dot( a:Forward() ), p:Dot( a:Right() )
                if ( x - px ) ^ 2 + ( y - py ) ^ 2 <= ( r * 0.16 ) ^ 2 then
                    res.k, res.duree = i, DUREE.ecrou
                    return res
                end
            end
        end
    elseif e == 2 then
        res.k, res.duree = 0, DUREE.pose
    elseif e == 3 then
        for i = 1, 5 do
            if bit.band( m, bit.lshift( 1, i - 1 ) ) == 0 then
                local p = FVA.PosEcrou( o, a, r, i ) - o
                local px, py = p:Dot( a:Forward() ), p:Dot( a:Right() )
                if ( x - px ) ^ 2 + ( y - py ) ^ 2 <= ( r * 0.16 ) ^ 2 then
                    res.k, res.duree = i, DUREE.ecrou
                    return res
                end
            end
        end
    elseif e == 4 then
        local p = FVA.PosValve( o, a, r ) - o
        local px, py = p:Dot( a:Forward() ), p:Dot( a:Right() )
        if ( x - px ) ^ 2 + ( y - py ) ^ 2 <= ( r * 0.18 ) ^ 2 then res.k, res.duree = 6, DUREE.gonfler end
    end
    return res
end

local function CibleMoteur()
    local ply = LocalPlayer()
    local tr = ply:GetEyeTrace()
    local veh = FVA.Racine( tr.Entity )
    if not FVA.EstReparable( veh ) then
        for _, v in ipairs( ents.FindInSphere( ply:EyePos(), 160 ) ) do
            if v:GetNW2Bool( "FVA_Capot", false ) then veh = v break end
        end
    end
    if not FVA.EstReparable( veh ) then return end
    local base = FVA.RepereMoteur( veh )
    if ply:EyePos():DistToSqr( veh:LocalToWorld( base ) ) > 170 * 170 then return end
    local res = { veh = veh }
    if veh:GetNW2Bool( "FVA_Capot", false ) then
        res.k, res.duree, res.pos = 7, 0.15, veh:LocalToWorld( base )
        return res
    end
    if tr.Entity ~= veh and FVA.Racine( tr.Entity ) ~= veh then return end
    if not FVA.EstMoto( veh ) and veh:WorldToLocal( tr.HitPos ).x < base.x - 30 then return end
    if veh.GetEngineHealth and veh:GetEngineHealth() < 0.99 then
        res.k, res.duree, res.pos = 0, DUREE.capot, tr.HitPos
    end
    return res
end

local SON_AIR = "ambient/gas/steam2.wav"

local function CouperAir()
    if FVA.SonAir then FVA.SonAir:Stop() end
    FVA.SonAir = nil
end

CouperAir()
if IsValid( LocalPlayer() ) then LocalPlayer():StopSound( SON_AIR ) end

hook.Add( "Think", "FVA_SonGonflage", function()
    local actif = IsValid( maintien.ent ) and maintien.k == 6 and input.IsMouseDown( MOUSE_LEFT )
    if not actif then
        if FVA.SonAir then CouperAir() end
        return
    end
    if FVA.SonAir then return end
    FVA.SonAir = CreateSound( LocalPlayer(), SON_AIR )
    FVA.SonAir:SetSoundLevel( 50 )
    FVA.SonAir:PlayEx( 0.15, 140 )
end )

local cliquetis = 0
hook.Add( "Think", "FVA_Entretien", function()
    local ply = LocalPlayer()
    if not IsValid( ply ) then return end
    local arme = ply:GetActiveWeapon()
    local cls = IsValid( arme ) and arme:GetClass()
    if cls ~= "fva_cle_roue" and cls ~= "fva_trousse" then
        cible, feux, maintien.ent = nil, nil, nil
        return
    end
    if cls == "fva_cle_roue" then
        cible, feux = CibleRoue(), nil
    else
        cible, feux = FVA.CibleCarrosserie()
        cible = cible or CibleMoteur()
    end
    if FVA.AttenteMoteur then
        local v = FVA.AttenteMoteur
        if not IsValid( v ) or CurTime() > ( FVA.AttenteMoteurT or 0 ) then
            FVA.AttenteMoteur = nil
        elseif v:GetNW2Bool( "FVA_Capot", false ) then
            FVA.AttenteMoteur = nil
            FVA.OuvrirMoteur( v )
        end
    end
    local bas = input.IsMouseDown( MOUSE_LEFT ) and not vgui.CursorVisible() and not ply:InVehicle()
    if not bas then attendre = false end
    local ent = cible and ( cible.w or cible.veh )
    if not bas or attendre or not cible or not cible.k or maintien.ent ~= ent or maintien.k ~= cible.k then
        maintien.ent, maintien.k, maintien.t, maintien.f = ent, cible and cible.k, CurTime(), 0
        if not bas or attendre or not cible or not cible.k then maintien.ent = nil end
        return
    end
    maintien.f = math.Clamp( ( CurTime() - maintien.t ) / cible.duree, 0, 1 )
    if cible.k ~= 6 and CurTime() > cliquetis then
        cliquetis = CurTime() + ( cls == "fva_cle_roue" and 0.07 or 0.3 )
        ply:EmitSound( cls == "fva_cle_roue" and "physics/metal/weapon_impact_soft" .. math.random( 1, 3 ) .. ".wav" or "physics/metal/metal_solid_impact_soft" .. math.random( 1, 3 ) .. ".wav", 55, math.random( 120, 140 ), 0.35 )
    end
    if maintien.f >= 1 and cible.k == 7 then
        attendre, maintien.ent = true, nil
        FVA.OuvrirMoteur( ent )
        return
    end
    if maintien.f >= 1 and cible.acte then
        FVA.EnvoyerCarrosserie( ent, cible.acte )
        attendre, maintien.ent = true, nil
        return
    end
    if maintien.f >= 1 then
        if cls == "fva_trousse" and cible.k == 0 then FVA.AttenteMoteur, FVA.AttenteMoteurT = ent, CurTime() + 3 end
        net.Start( NET )
        net.WriteEntity( ent )
        net.WriteUInt( cible.k, 3 )
        net.SendToServer()
        attendre, maintien.ent = true, nil
    end
end )

local function DessinerRoue( c )
    local w, o, a, r = c.w, c.o, c.a, c.r
    if not IsValid( w ) or not IsValid( c.veh ) then return end
    local e, m = w:GetNW2Int( "FVA_E", 0 ), w:GetNW2Int( "FVA_N", 31 )
    local leve = c.veh:GetNW2Bool( "FVA_Leve", false )
    local S = 10
    cam.Start3D2D( o, a, 1 / S )
    if e == 2 then
        Poly( 0, 0, r * 0.62 * S, 40, DISQUE )
        Poly( 0, 0, r * 0.4 * S, 40, SOMBRE )
        Poly( 0, 0, r * 0.22 * S, 40, DISQUE )
    end
    local o2 = w:GetNW2Int( "FVA_O", 1 )
    for i = 1, 5 do
        local p = FVA.PosEcrou( o, a, r, i ) - o
        local x, y = p:Dot( a:Forward() ) * S, p:Dot( a:Right() ) * S
        local present = bit.band( m, bit.lshift( 1, i - 1 ) ) ~= 0
        local vise = c.k == i
        if e <= 1 and present then
            if vise then Poly( x, y, r * 0.1 * S, 6, JAUNE ) end
            Poly( x, y, r * 0.075 * S, 6, ACIER )
            Poly( x, y, r * 0.03 * S, 12, SOMBRE )
        elseif e == 2 then
            Poly( x, y, r * 0.035 * S, 12, ACIER )
        elseif e == 3 then
            local suivant = ETOILE[o2] == i
            if vise or suivant then Poly( x, y, r * 0.1 * S, 6, vise and JAUNE or Color( 245, 200, 40, 90 ) ) end
            Poly( x, y, r * 0.075 * S, 6, present and VERT or ACIER )
            Poly( x, y, r * 0.03 * S, 12, SOMBRE )
            local n = table.KeyFromValue( ETOILE, i )
            draw.SimpleTextOutlined( n, "FVA_MondeN", x * 1.75, y * 1.75, present and VERT or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
        elseif e == 4 then
            Poly( x, y, r * 0.075 * S, 6, VERT )
            Poly( x, y, r * 0.03 * S, 12, SOMBRE )
        end
        if vise and maintien.ent == w and maintien.k == i then Arc( x, y, r * 0.12 * S, maintien.f, VERT ) end
    end
    if c.k == 0 and maintien.ent == w and maintien.k == 0 then Arc( 0, 0, r * 0.7 * S, maintien.f, VERT ) end
    if e == 4 then
        local p = FVA.PosValve( o, a, r ) - o
        local vx, vy = p:Dot( a:Forward() ) * S, p:Dot( a:Right() ) * S
        if c.k == 6 then Poly( vx, vy, r * 0.09 * S, 16, JAUNE ) end
        Poly( vx, vy, r * 0.06 * S, 16, SOMBRE )
        Poly( vx, vy, r * 0.03 * S, 12, ACIER )
        local gonfle = ( maintien.ent == w and maintien.k == 6 ) and maintien.f or 0
        local gx, gy, gr = vx + r * 0.75 * S, vy - r * 0.55 * S, r * 0.3 * S
        Poly( gx, gy, gr + 6, 40, SOMBRE )
        Poly( gx, gy, gr, 40, Color( 235, 236, 238 ) )
        for i = 0, 6 do
            local t = math.rad( 135 + i * 45 )
            surface.SetDrawColor( i >= 5 and ROUGE or SOMBRE )
            surface.DrawLine( gx + math.cos( t ) * gr * 0.75, gy + math.sin( t ) * gr * 0.75, gx + math.cos( t ) * gr * 0.95, gy + math.sin( t ) * gr * 0.95 )
        end
        local t = math.rad( 135 + gonfle * 2.3 / 3 * 270 )
        surface.SetDrawColor( ROUGE )
        for d = -2, 2 do surface.DrawLine( gx + d, gy, gx + math.cos( t ) * gr * 0.85 + d, gy + math.sin( t ) * gr * 0.85 ) end
        Poly( gx, gy, gr * 0.1, 12, SOMBRE )
        draw.SimpleTextOutlined( string.format( "%.1f bar", gonfle * 2.3 ), "FVA_MondeN", gx, gy + gr + 22, gonfle >= 1 and VERT or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
    end
    local texte
    if not leve then texte = "Levez le véhicule au cric"
    elseif e <= 1 and m ~= 0 then texte = "Dévissez les écrous"
    elseif e == 1 then texte = "Maintenez : déposer la roue"
    elseif e == 2 then texte = "Maintenez : monter la roue de secours"
    elseif e == 3 then texte = "Serrez en étoile : écrou " .. o2 .. " / 5"
    elseif e == 4 then texte = "Maintenez sur la valve : gonfler à 2,3 bar" end
    if texte then
        local n = 0
        for i = 1, 5 do if bit.band( m, bit.lshift( 1, i - 1 ) ) ~= 0 then n = n + 1 end end
        if e <= 1 and m ~= 0 and leve then texte = "Dévissez les écrous : " .. ( 5 - n ) .. " / 5" end
        Etiquette( texte, 0, -r * 1.35 * S, leve and color_white or JAUNE )
    end
    cam.End3D2D()
end

hook.Add( "PostDrawTranslucentRenderables", "FVA_Entretien", function( profondeur, ciel )
    if profondeur or ciel then return end
    local ply = LocalPlayer()
    if feux and #feux > 0 then
        cam.IgnoreZ( true )
        FVA.DessinerFeuxCasses( feux )
        cam.IgnoreZ( false )
    end
    if not cible or ( cible.w and not IsValid( cible.w ) ) or ( cible.veh and not IsValid( cible.veh ) ) then return end
    cam.IgnoreZ( true )
    if cible.w then
        DessinerRoue( cible )
    elseif cible.acte then
        local a = ( ply:EyePos() - cible.pos ):Angle()
        a:RotateAroundAxis( a:Up(), 90 )
        a:RotateAroundAxis( a:Forward(), 90 )
        cam.Start3D2D( cible.pos + Vector( 0, 0, 12 ), a, 0.06 )
        Etiquette( cible.texte, 0, 0 )
        if maintien.ent == cible.veh and maintien.k == cible.k then Arc( 0, 80, 34, maintien.f, VERT ) end
        cam.End3D2D()
    elseif cible.veh and cible.veh:GetNW2Bool( "FVA_Capot", false ) then
        if not IsValid( FVA.FenetreMoteur ) then
            local a = ( ply:EyePos() - cible.pos ):Angle()
            a:RotateAroundAxis( a:Up(), 90 )
            a:RotateAroundAxis( a:Forward(), 90 )
            cam.Start3D2D( cible.pos + Vector( 0, 0, 22 ), a, 0.07 )
            Etiquette( "Maintenez : ouvrir le moteur", 0, 0 )
            cam.End3D2D()
        end
    elseif cible.k == 0 then
        local a = ( ply:EyePos() - cible.pos ):Angle()
        a:RotateAroundAxis( a:Up(), 90 )
        a:RotateAroundAxis( a:Forward(), 90 )
        cam.Start3D2D( cible.pos + Vector( 0, 0, 14 ), a, 0.07 )
        Etiquette( "Maintenez : diagnostiquer le moteur", 0, 0 )
        if maintien.ent == cible.veh and maintien.k == 0 then Arc( 0, 70, 30, maintien.f, VERT ) end
        cam.End3D2D()
    end
    cam.IgnoreZ( false )
end )

if CLIENT then
    local CABLE = Material( "cable/cable2" )
    local JAUNE_T = Color( 235, 185, 25 )
    local compresseurs = {}

    local function Compresseur( w )
        local m = compresseurs[w]
        if IsValid( m ) then return m end
        local mdl = FVA.Config.CompresseurGTA
        if not file.Exists( mdl, "GAME" ) then mdl = "models/feu_vert_atelier/compresseur.mdl" end
        m = ClientsideModel( mdl, RENDERGROUP_OPAQUE )
        if not IsValid( m ) then return end
        m:SetNoDraw( true )
        local mi, ma = m:GetModelBounds()
        m.FVA_Haut = ma.z - mi.z
        m.FVA_Bas = mi.z
        compresseurs[w] = m
        return m
    end

    local function Sol( pos, veh )
        local tr = util.TraceLine( { start = pos + Vector( 0, 0, 30 ), endpos = pos - Vector( 0, 0, 120 ), filter = function( e ) return e:IsWorld() or not ( e == veh or e:GetParent() == veh or e:IsPlayer() ) end } )
        return tr.HitPos
    end

    hook.Add( "PostDrawOpaqueRenderables", "FVA_Compresseur", function( profondeur, ciel )
        if profondeur or ciel then return end
        local oeil = EyePos()
        local vus = {}
        for _, w in ipairs( ents.FindByClass( "glide_wheel" ) ) do
            if w:GetNW2Int( "FVA_E", 0 ) == 4 and w:GetPos():DistToSqr( oeil ) < 1500 * 1500 then
                local o, a, n, r, veh = FVA.RepereRoue( w )
                local m = o and Compresseur( w )
                if IsValid( m ) and IsValid( veh ) then
                    vus[w] = true
                    local sens = veh:WorldToLocal( w:GetPos() ).x >= 0 and 1 or -1
                    local av = veh:GetForward() * sens
                    av.z = 0
                    av:Normalize()
                    local n2 = Vector( n.x, n.y, 0 ):GetNormalized()
                    local sol = Sol( w:GetPos() + n2 * ( r + 14 ) + av * ( r + 34 ), veh )
                    local ang = ( -n2 ):Angle()
                    ang.y = ang.y + 90
                    m:SetPos( sol - Vector( 0, 0, m.FVA_Bas ) )
                    m:SetAngles( ang )
                    m:SetupBones()
                    m:DrawModel()
                    local depart = sol + Vector( 0, 0, m.FVA_Haut * 0.75 ) - n2 * 4
                    local valve = FVA.PosValve( o, a, r ) + n * 1.5
                    local bas = Sol( ( depart + valve ) * 0.5, veh ) + Vector( 0, 0, 1 )
                    local pas = 20
                    render.SetMaterial( CABLE )
                    render.StartBeam( pas + 1 )
                    for i = 0, pas do
                        local t = i / pas
                        local p = depart * ( ( 1 - t ) ^ 2 ) + bas * ( 2 * ( 1 - t ) * t ) + valve * ( t * t )
                        render.AddBeam( p, 1.1, t * 6, JAUNE_T )
                    end
                    render.EndBeam()
                    render.SetColorMaterial()
                    render.DrawSphere( valve, 0.9, 10, 10, Color( 160, 160, 165 ) )
                end
            end
        end
        for w, m in pairs( compresseurs ) do
            if not vus[w] then
                if IsValid( m ) then m:Remove() end
                compresseurs[w] = nil
            end
        end
    end )
end

timer.Create( "FVA_RouesMoto", 0.25, 0, function()
    for _, w in ipairs( ents.FindByClass( "glide_wheel" ) ) do
        local cacher = w:GetNW2Int( "FVA_E", 0 ) == 2
        if cacher ~= ( w.FVA_Os ~= nil ) then
            local veh = w:GetParent()
            if not cacher then
                if IsValid( veh ) then veh:ManipulateBoneScale( w.FVA_Os, Vector( 1, 1, 1 ) ) end
                w.FVA_Os = nil
            elseif FVA.EstMoto( veh ) and w:GetColor().a == 0 then
                local os, dist = nil, 30 * 30
                for i = 0, veh:GetBoneCount() - 1 do
                    if string.find( string.lower( veh:GetBoneName( i ) or "" ), "wheel", 1, true ) then
                        local p = veh:GetBonePosition( i )
                        local d = p and p:DistToSqr( w:GetPos() )
                        if d and d < dist then os, dist = i, d end
                    end
                end
                if os then
                    veh:ManipulateBoneScale( os, Vector( 0.01, 0.01, 0.01 ) )
                    w.FVA_Os = os
                end
            end
        end
    end
end )

