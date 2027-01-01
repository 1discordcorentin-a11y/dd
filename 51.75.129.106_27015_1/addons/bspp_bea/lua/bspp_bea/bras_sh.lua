-- oink.industries
-- lua source: addons/bspp_bea/lua/bspp_bea/bras_sh.lua
if not ENT then return end

BSPP_BEA = BSPP_BEA or {}

local BEA = BSPP_BEA
local METRE = 39.37

local function Point( x, y, z )
    return Vector( y * METRE, -x * METRE, z * METRE )
end

BEA.TOURELLE = Point( 0.255, -2.625, 0.290 )
BEA.FLECHE = Point( 0.253, -3.321, 2.174 )
BEA.JIB = Point( -0.287, 3.761, 2.126 )
BEA.NACELLE = Point( -0.340, -0.850, 1.800 )
BEA.VERIN_PIED = Point( 0.250, -2.411, 1.064 )
BEA.VERIN_TETE = Point( 0.250, -0.608, 1.840 )

BEA.PLANCHER = Point( 0.14, -0.10, 0.694 )
BEA.POSTE = Point( -0.6125, -3.480, 0.86 )
BEA.POSTE_YEUX = Point( -0.6125, -3.42, 1.72 )

BEA.PLACES = {
    [4] = Point( -0.17, 0.13, 0.694 ),
    [5] = Point( 0.45, 0.13, 0.694 ),
    [6] = Point( -0.17, -0.33, 0.694 ),
    [7] = Point( 0.45, -0.33, 0.694 )
}

BEA.PLACE_OPERATEUR = 3
BEA.PLACE_PILOTE = 4
BEA.NB_PLACES = 7

BEA.TELESCOPES = { 5.5 * METRE, 5.5 * METRE, 4.5 * METRE }

BEA.MAX = { rot = 0, levage = 84, tele = 15.5 * METRE, jib = 170 }
BEA.VITESSE = { rot = 8, levage = 4, tele = 0.6 * METRE, jib = 8 }
BEA.LEVAGE_REPOS = 10

BEA.STABS = {
    { nom = "avg", cote = 1, pos = Point( -1.0158, 1.3792, 0 ) },
    { nom = "arg", cote = 1, pos = Point( -1.0158, -4.2392, 0 ) },
    { nom = "avd", cote = -1, pos = Point( 1.0047, 1.1855, 0 ) },
    { nom = "ard", cote = -1, pos = Point( 1.0047, -4.4329, 0 ) }
}

BEA.POUTRE = 0.85 * METRE
BEA.VERIN_MAX = 1.70 * METRE
BEA.PATIN = -1.118 * METRE
BEA.VITESSE_STAB = 0.25 * METRE

BEA.RENTRE = 0
BEA.SORTIE_POUTRES = 1
BEA.DESCENTE = 2
BEA.CALE = 3
BEA.REMONTEE = 4
BEA.RENTREE_POUTRES = 5

BEA.TOUCHE_STABS = KEY_O

BEA.PHASES = {
    [0] = "Stabilisateurs rentrés",
    [1] = "Sortie des poutres",
    [2] = "Descente des vérins",
    [3] = "Camion calé",
    [4] = "Remontée des vérins",
    [5] = "Rentrée des poutres"
}

BEA.ALERTES = {
    [1] = "Obstacle : mouvement arrêté",
    [2] = "Levez d'abord la flèche à 10°",
    [3] = "Repliez tout avant de coucher la flèche"
}

BEA.PIECES = {
    { nom = "fleche", mins = Vector( -10, -21, -16 ), maxs = Vector( 284, 15, 15 ) },
    { nom = "fleche", section = 1, mins = Vector( 20, -12, -13 ), maxs = Vector( 279, 12, 13 ) },
    { nom = "fleche", section = 2, mins = Vector( 20, -12, -13 ), maxs = Vector( 280, 12, 13 ) },
    { nom = "fleche", section = 3, mins = Vector( 20, -11, -16 ), maxs = Vector( 288, 38, 15 ) },
    { nom = "jib", mins = Vector( -186, -9, -21 ), maxs = Vector( 5, 14, 10 ) },
    { nom = "nacelle", mins = Vector( -4, -44, -51 ), maxs = Vector( 60, 14, 3 ) }
}

function BEA.Telescopes( course )
    local t = {}

    for i, max in ipairs( BEA.TELESCOPES ) do
        t[i] = math.Clamp( course, 0, max )
        course = course - t[i]
    end

    return t
end

function BEA.Pose( rot, levage, tele, jib )
    local pose = {}
    local m = Matrix()

    m:Translate( BEA.TOURELLE )
    m:Rotate( Angle( 0, rot, 0 ) )
    pose.tourelle = Matrix( m )

    m:Translate( BEA.FLECHE - BEA.TOURELLE )
    m:Rotate( Angle( -levage, 0, 0 ) )
    pose.fleche = Matrix( m )

    m:Translate( BEA.JIB - BEA.FLECHE + Vector( tele, 0, 0 ) )
    m:Rotate( Angle( -jib, 0, 0 ) )
    pose.jib = Matrix( m )

    m:Translate( BEA.NACELLE - BEA.JIB )
    m:Rotate( Angle( levage + jib, 0, 0 ) )
    pose.nacelle = m

    return pose
end

function BEA.EstCouche( levage, jib )
    return levage + jib < 60
end

function ENT:SetupDataTables()
    baseclass.Get( "base_glide_car" ).SetupDataTables( self )

    self:NetworkVar( "Int", "Calage" )
    self:NetworkVar( "Int", "AlerteBras" )
    self:NetworkVar( "Bool", "RetourBras" )
    self:NetworkVar( "Vector", "BrasA" )
    self:NetworkVar( "Vector", "BrasB" )
    self:NetworkVar( "Vector", "VerinsG" )
    self:NetworkVar( "Vector", "VerinsD" )
end

function ENT:GetPlayerSitSequence( place )
    if place == 1 then return "drive_jeep" end
    if place < BEA.PLACE_PILOTE or not self.GetBrasA then return "sit" end

    return BEA.EstCouche( self:GetBrasA()[2], self:GetBrasB()[1] ) and "cidle_all" or "idle_all_01"
end

