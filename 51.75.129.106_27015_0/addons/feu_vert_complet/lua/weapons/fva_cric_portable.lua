-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/fva_cric_portable.lua
AddCSLuaFile()

SWEP.Base = "fva_outil_base"
SWEP.DansMallette = true
SWEP.PrintName = "Cric rouleur"
SWEP.Instructions = "Clic gauche sur le bas de caisse : poser le cric · E sur le cric : lever / baisser · Clic droit sur le cric : le reprendre · R : ranger dans la mallette"
SWEP.WorldModel = "models/feu_vert_atelier/cric_corps.mdl"
SWEP.HoldType = "duel"
SWEP.Echelle = 0.55
SWEP.VuePos = Vector( 24, -10, -16 )
SWEP.VueAng = Angle( 0, 160, 0 )
SWEP.MainPos = Vector( 6, -2, -4 )
SWEP.MainAng = Angle( 90, 0, 0 )
SWEP.Portee = 150

if CLIENT then return end

local function CricDe( ply )
    for _, c in ipairs( ents.FindByClass( "fva_cric" ) ) do
        if c.Portable and c.Proprio == ply then return c end
    end
end

function SWEP:Action( ply, tr )
    self.Cric = IsValid( self.Cric ) and self.Cric or CricDe( ply )
    if IsValid( self.Cric ) then
        FVA.Refuser( ply, "Le cric est déjà posé : clic droit dessus pour le reprendre." )
        return
    end
    local veh = FVA.Racine( tr.Entity )
    if FVA.EstMoto( veh ) then
        FVA.Refuser( ply, "Pas besoin de cric pour une moto : prenez la clé à choc." )
        return
    end
    if not FVA.EstVoiture( veh ) then
        FVA.Refuser( ply, "Visez le bas de caisse d'une voiture." )
        return
    end
    if IsValid( veh:GetDriver() ) then
        FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
        return
    end
    local l = veh:WorldToLocal( tr.HitPos )
    local ymax, rayon = 0, 14
    for _, w in pairs( veh.wheels or {} ) do
        if IsValid( w ) then
            local p = veh:WorldToLocal( w:GetPos() )
            ymax = math.max( ymax, math.abs( p.y ) )
            rayon = w.state and w.state.radius or rayon
        end
    end
    for _, w in pairs( veh.wheels or {} ) do
        if IsValid( w ) then
            local p = veh:WorldToLocal( w:GetPos() )
            if math.abs( l.x - p.x ) < rayon + 10 then l.x = p.x + ( p.x > 0 and -1 or 1 ) * ( rayon + 12 ) end
        end
    end
    local cote = veh:WorldToLocal( ply:GetPos() ).y >= 0 and 1 or -1
    local selle = veh:LocalToWorld( Vector( l.x, cote * math.max( ymax * 0.75, 12 ), 0 ) )
    local av = veh:GetRight() * cote
    av.z = 0
    av:Normalize()
    local base = selle - av * 14
    local sol = util.TraceLine( { start = base + Vector( 0, 0, 4 ), endpos = base - Vector( 0, 0, 150 ), mask = MASK_SOLID_BRUSHONLY } )
    if not sol.Hit then
        FVA.Refuser( ply, "Il faut un sol sous le véhicule." )
        return
    end
    local cric = FVA.CreerEquipement( ply, "fva_cric", sol.HitPos, av:Angle().y )
    if not IsValid( cric ) then return end
    cric.Portable, cric.Proprio = true, ply
    self.Cric = cric
    FVA.Notifier( ply, "Cric posé : E dessus pour lever le véhicule." )
end

function SWEP:Action2( ply, tr )
    local cric = tr.Entity
    if not IsValid( cric ) or cric:GetClass() ~= "fva_cric" or not cric.Portable then
        if IsValid( self.Cric ) then FVA.Refuser( ply, "Visez le cric pour le reprendre." ) end
        return
    end
    if cric.Proprio ~= ply then
        FVA.Refuser( ply, "Ce cric n'est pas le vôtre." )
        return
    end
    if IsValid( cric.Voiture ) then
        FVA.Refuser( ply, "Baissez d'abord le véhicule." )
        return
    end
    cric:EmitSound( "physics/metal/metal_box_impact_soft2.wav", 65, 90, 0.6 )
    cric:Remove()
    self.Cric = nil
end

