-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert_atelier/sh_commun.lua
local C = FVA.Config

FVA.Net = {
    Menu = "fva/menu",
    Action = "fva/action",
    Couleur = "fva/couleur",
}

FVA.Outils = {
    fva_trousse = { nom = "Mallette de mécano", article = "la mallette de mécano" },
}

if SERVER then
    function FVA.Donner( ply, cls )
        ply.FVA_Don = cls
        local arme = ply:Give( cls, true )
        ply.FVA_Don = nil
        if IsValid( arme ) or ply:HasWeapon( cls ) then return arme end
        FVA.Refuser( ply, "Un autre addon du serveur bloque cet outil." )
    end

    hook.Add( "PlayerCanPickupWeapon", "FVA_Outils", function( ply, arme )
        if ply.FVA_Don and IsValid( arme ) and arme:GetClass() == ply.FVA_Don then return true end
    end )

    hook.Add( "canDropWeapon", "FVA_Outils", function( _, arme )
        if IsValid( arme ) and string.StartWith( arme:GetClass(), "fva_" ) then return false end
    end )
end

function FVA.Racine( ent )
    for _ = 1, 3 do
        if not IsValid( ent ) or ent.IsGlideVehicle then break end
        ent = ent:GetParent()
    end
    if IsValid( ent ) and ent.IsGlideVehicle then return ent end
end

function FVA.PeutUtiliser( ply )
    if not IsValid( ply ) or not ply:Alive() then return false end
    if not C.Metiers then return true end
    return C.Metiers[team.GetName( ply:Team() )] == true
end

function FVA.EstVoiture( ent )
    return IsValid( ent ) and ent.IsGlideVehicle == true and Glide ~= nil and ent.VehicleType == Glide.VEHICLE_TYPE.CAR
end

function FVA.EstMoto( ent )
    return IsValid( ent ) and ent.IsGlideVehicle == true and Glide ~= nil and ent.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE
end

function FVA.EstReparable( ent )
    return FVA.EstVoiture( ent ) or FVA.EstMoto( ent )
end

function FVA.EstVehicule( ent )
    return IsValid( ent ) and ent.IsGlideVehicle == true
end

function FVA.Equipement( ent )
    if not IsValid( ent ) then return nil end
    if ent.FVA_Piece then ent = ent:GetNWEntity( "FVA_Maitre" ) end
    if IsValid( ent ) and ent.FVA_Equipement then return ent end
end

function FVA.VoitureDans( equip, mins, maxs )
    local meilleure, dist
    for _, e in ipairs( ents.FindInSphere( equip:GetPos(), maxs:Length() + 150 ) ) do
        if FVA.EstVoiture( e ) then
            local p = equip:WorldToLocal( e:LocalToWorld( e:OBBCenter() ) )
            if p:WithinAABox( mins, maxs ) then
                local d = p:Length2DSqr()
                if not dist or d < dist then meilleure, dist = e, d end
            end
        end
    end
    return meilleure
end

function FVA.Tourner( v, k, a )
    local c, s = math.cos( a ), math.sin( a )
    return v * c + k:Cross( v ) * s + k * ( k:Dot( v ) * ( 1 - c ) )
end

