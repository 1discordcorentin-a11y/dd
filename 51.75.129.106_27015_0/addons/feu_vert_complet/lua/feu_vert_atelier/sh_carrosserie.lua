-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/sh_carrosserie.lua
local NET = "fva/carrosserie"
local BEQUILLE, LAMPE, VITRE, GYRO = 0, 1, 2, 3

local function Extra()
    return Glide and Glide.ExtraDetails
end

function FVA.EtatVitres( veh )
    local ed = Extra()
    return ed and ed.Glass and ed.Glass.GetState and ed.Glass.GetState( veh ) or 0
end

function FVA.PhareCasses( veh )
    return veh:GetNW2Int( "glide_ed_lights", 0 ), veh:GetNW2Int( "glide_ed_sirens", 0 )
end

function FVA.EstCasse( veh )
    if not FVA.EstVehicule( veh ) then return false end
    local phares, gyros = FVA.PhareCasses( veh )
    return phares ~= 0 or gyros ~= 0 or FVA.EtatVitres( veh ) > 0
end

if SERVER then
    util.AddNetworkString( NET )

    local motos = {}

    function FVA.Bequille( veh )
        if not FVA.EstMoto( veh ) then return false end
        if veh.FVA_Equip == veh then
            motos[veh] = CurTime()
            return true
        end
        if IsValid( veh.FVA_Equip ) or IsValid( veh:GetDriver() ) or veh:GetVelocity():Length() > 60 then return false end
        local bas
        for _, w in pairs( veh.wheels or {} ) do
            if IsValid( w ) then
                local z = veh:WorldToLocal( w:GetPos() ).z - ( w.GetRadius and w:GetRadius() or 12 )
                bas = bas and math.min( bas, z ) or z
            end
        end
        local centre = veh:WorldSpaceCenter()
        local sol = util.TraceLine( { start = centre + Vector( 0, 0, 10 ), endpos = centre - Vector( 0, 0, 120 ), mask = MASK_SOLID_BRUSHONLY } )
        if not sol.Hit then return false end
        veh:SetAngles( Angle( 0, veh:GetAngles().y, 0 ) )
        veh:SetPos( Vector( centre.x, centre.y, sol.HitPos.z - ( bas or veh:OBBMins().z ) ) )
        if not FVA.Saisir( veh, veh ) then return false end
        motos[veh] = CurTime()
        veh:EmitSound( "physics/metal/metal_box_impact_soft2.wav", 65, 110, 0.6 )
        return true
    end

    local function EnTravaux( veh )
        if veh:GetNW2Bool( "FVA_Capot", false ) then return true end
        for _, w in pairs( veh.wheels or {} ) do
            if IsValid( w ) and w:GetNW2Int( "FVA_E", 0 ) > 0 then return true end
        end
        return false
    end

    timer.Create( "FVA_Bequilles", 0.5, 0, function()
        for veh, t in pairs( motos ) do
            if not IsValid( veh ) then
                motos[veh] = nil
            elseif IsValid( veh:GetDriver() ) or CurTime() - t > ( EnTravaux( veh ) and 120 or 15 ) then
                motos[veh] = nil
                if veh.FVA_Equip == veh then FVA.Relacher( veh ) end
            end
        end
    end )

    local function Remettre( veh, id, etat )
        local ed = Extra()
        local g = ed and ed.dupeHandlers and ed.dupeHandlers.lights
        if g and g.restore then
            g.restore( veh, etat )
        elseif ed and ed.repairCallbacks and ed.repairCallbacks.lights then
            ed.repairCallbacks.lights( veh, true )
        else
            veh:SetNW2Int( id, 0 )
        end
    end

    net.Receive( NET, function( _, ply )
        if ( ply.FVA_Geste or 0 ) > CurTime() then return end
        ply.FVA_Geste = CurTime() + 0.45
        local veh, quoi, i = net.ReadEntity(), net.ReadUInt( 2 ), net.ReadUInt( 5 )
        if not FVA.EstVehicule( veh ) or not ply:Alive() or ply:InVehicle() then return end
        local arme = ply:GetActiveWeapon()
        if not IsValid( arme ) or arme:GetClass() ~= ( quoi == BEQUILLE and "fva_cle_roue" or "fva_trousse" ) then return end
        local oeil = ply:EyePos()
        if oeil:DistToSqr( veh:NearestPoint( oeil ) ) > 190 * 190 then return end
        if IsValid( veh:GetDriver() ) then
            FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
            return
        end
        if quoi == BEQUILLE then
            if not FVA.Bequille( veh ) then FVA.Refuser( ply, "Impossible de mettre la moto sur béquille ici." ) end
            return
        end
        local phares, gyros = FVA.PhareCasses( veh )
        if quoi == LAMPE then
            local b = i >= 1 and bit.lshift( 1, i - 1 ) or 0
            if bit.band( phares, b ) == 0 then return end
            Remettre( veh, "glide_ed_lights", { lights = bit.band( phares, bit.bnot( b ) ) } )
            FVA.Notifier( ply, "Feu remplacé." )
        elseif quoi == GYRO then
            if gyros == 0 then return end
            Remettre( veh, "glide_ed_sirens", { sirens = 0 } )
            FVA.Notifier( ply, "Gyrophares remplacés." )
        elseif quoi == VITRE then
            if FVA.EtatVitres( veh ) == 0 then return end
            Extra().Glass.SetDamage( veh, 0 )
            FVA.Notifier( ply, "Vitres remplacées." )
        end
        veh:EmitSound( "buttons/lever7.wav", 65, 110, 0.6 )
    end )
    return
end

local PORTEE = 160
local JAUNE = Color( 245, 200, 40 )

function FVA.EnvoyerCarrosserie( veh, acte )
    net.Start( NET )
    net.WriteEntity( veh )
    net.WriteUInt( acte[1], 2 )
    net.WriteUInt( acte[2], 5 )
    net.SendToServer()
end

function FVA.CibleBequille( veh )
    return { veh = veh, pos = veh:WorldSpaceCenter(), k = "B", duree = 1, acte = { BEQUILLE, 0 }, texte = "Maintenez : mettre la moto sur béquille" }
end

local function NomFeu( types )
    types = types or 0
    if bit.band( types, 1 ) ~= 0 then return "changer le phare" end
    if bit.band( types, 6 ) ~= 0 then return "changer le feu arrière" end
    if bit.band( types, 48 ) ~= 0 then return "changer le clignotant" end
    return "changer le feu"
end

local function Vehicule( ply, tr )
    local veh = FVA.Racine( tr.Entity )
    if FVA.EstVehicule( veh ) then return FVA.EstCasse( veh ) and veh or nil end
    local oeil, meilleur, dist = ply:EyePos(), nil, math.huge
    for _, v in ipairs( ents.FindInSphere( oeil, PORTEE ) ) do
        if FVA.EstCasse( v ) then
            local d = v:GetPos():DistToSqr( oeil )
            if d < dist then meilleur, dist = v, d end
        end
    end
    return meilleur
end

function FVA.CibleCarrosserie()
    local ed = Extra()
    if not ed then return end
    local ply = LocalPlayer()
    local oeil, dir, tr = ply:EyePos(), ply:GetAimVector(), ply:GetEyeTrace()
    local veh = Vehicule( ply, tr )
    if not veh then return end
    local limite = PORTEE
    if FVA.Racine( tr.Entity ) == veh then limite = math.min( limite, oeil:Distance( tr.HitPos ) + 25 ) end

    local centre = veh:WorldSpaceCenter()
    local points, res, ecart = {}, nil, math.huge
    local function Chercher( liste, masque, quoi )
        for i, l in ipairs( liste or {} ) do
            if bit.band( masque, bit.lshift( 1, i - 1 ) ) ~= 0 then
                local p = veh:LocalToWorld( l.center )
                local v = p - oeil
                if v:LengthSqr() < 260 * 260 and ( quoi == GYRO or ( oeil - p ):Dot( p - centre ) > 0 ) then
                    points[#points + 1] = p
                    local t = v:Dot( dir )
                    local d = ( v - dir * t ):Length()
                    if t > 0 and t < limite and d < ecart and d <= math.min( l.radius, 12 ) + 6 then
                        ecart = d
                        res = {
                            veh = veh, pos = p, duree = 2,
                            k = ( quoi == GYRO and "G" or "L" ) .. ( quoi == GYRO and 0 or i ),
                            acte = { quoi, quoi == GYRO and 0 or i },
                            texte = "Maintenez : " .. ( quoi == GYRO and "changer les gyrophares" or NomFeu( l.types ) ),
                        }
                    end
                end
            end
        end
    end

    local phares, gyros = FVA.PhareCasses( veh )
    local classe = veh:GetClass()
    if ed.Lights then
        if phares ~= 0 then Chercher( ed.Lights.layouts and ed.Lights.layouts[classe], phares, LAMPE ) end
        if gyros ~= 0 then Chercher( ed.Lights.sirenLayouts and ed.Lights.sirenLayouts[classe], gyros, GYRO ) end
    end

    if not res and FVA.EtatVitres( veh ) > 0 then
        local p
        if ed.GlassMesh and ed.GlassMesh.unavailable then
            if FVA.Racine( tr.Entity ) == veh and oeil:Distance( tr.HitPos ) < PORTEE and veh:WorldToLocal( tr.HitPos ).z > veh:OBBCenter().z + 5 then p = tr.HitPos end
        else
            local _, touche = ed.Glass.Trace( veh, oeil, oeil + dir * limite )
            p = touche
        end
        if p then res = { veh = veh, pos = p, k = "V", duree = 3, acte = { VITRE, 0 }, texte = "Maintenez : remplacer les vitres" } end
    end
    return res, points
end

function FVA.DessinerFeuxCasses( points )
    local oeil = EyePos()
    render.SetColorMaterial()
    for _, p in ipairs( points ) do
        local r = 1.2 + math.sin( CurTime() * 5 ) * 0.3
        render.DrawSphere( p + ( oeil - p ):GetNormalized() * 4, r, 10, 10, JAUNE )
    end
end

