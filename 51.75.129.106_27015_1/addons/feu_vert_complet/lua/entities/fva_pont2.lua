-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_pont2.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Pont deux colonnes"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_pont2.png"
ENT.Modele = "models/feu_vert_atelier/pont2_base.mdl"
ENT.Rendu = { Vector( -80, -75, -5 ), Vector( 80, 75, 150 ) }

local C = FVA.Config.Pont2
local MDL = "models/feu_vert_atelier/"
local CHARIOT_Y, PIVOT_X, PIVOT_Y, BRAS_Z, TAMPON = 53.5, 8.5, 48.3, 8.6, 13.1
local ZONE_MIN, ZONE_MAX = Vector( -110, -42, -10 ), Vector( 110, 42, 120 )

function ENT:Hauteur() return self:Mouvement( "H", C.Vitesse ) end
function ENT:Bras() return self:Mouvement( "B", 1 / C.DureeBras ) end

function ENT:Etat()
    local e = self:GetNW2Int( "Etape", 0 )
    if e == 1 then return "Centrage du véhicule…" end
    if e == 2 then return "Mise en place des bras…" end
    if e == 4 then return "Rangement des bras…" end
    local h = self:Hauteur()
    if e == 3 then return h < 0.5 and "Bras en place" or string.format( "Hauteur : %d cm", math.Round( h * 2.54 ) ) end
    return "Bras rangés"
end

if SERVER then
    function ENT:Actions( ply, liste )
        local e = self:GetNW2Int( "Etape", 0 )
        if e == 0 then
            liste[#liste + 1] = { id = "placer", texte = "Centrer le véhicule et placer les bras" }
        elseif e == 3 then
            local h, cible = self:Hauteur(), self:GetNW2Float( "HC", 0 )
            if h < C.Hauteur - 0.5 then liste[#liste + 1] = { id = "monter", texte = "Monter le véhicule", detail = cible > h and "en cours" or nil } end
            if h > 0.5 then liste[#liste + 1] = { id = "descendre", texte = "Descendre", detail = cible < h and "en cours" or nil } end
            if h ~= cible then liste[#liste + 1] = { id = "stop", texte = "Arrêt" } end
            if h < 0.5 and cible < 0.5 then liste[#liste + 1] = { id = "ranger", texte = "Retirer les bras" } end
        else
            liste[#liste + 1] = { id = "attente", texte = self:Etat(), bloque = true }
        end
    end

    local function BasDeCaisse( self, v, x, y )
        local depart = self:LocalToWorld( Vector( x, y, 1 ) )
        local tr = util.TraceLine( { start = depart, endpos = depart + self:GetUp() * 80, filter = function( e ) return e == v end, ignoreworld = true } )
        return tr.Hit and self:WorldToLocal( tr.HitPos ).z or 14
    end

    function ENT:Placer( ply )
        local v = FVA.VoitureDans( self, ZONE_MIN, ZONE_MAX )
        if not v then
            FVA.Refuser( ply, "Amenez un véhicule entre les colonnes." )
            return
        end
        if IsValid( v:GetDriver() ) then
            FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
            return
        end
        if not self:Tenir( v ) then return end

        local angL = self:WorldToLocalAngles( v:GetAngles() )
        local lacet = math.abs( math.AngleDifference( angL.y, 0 ) ) <= 90 and 0 or 180
        local angFin = Angle( angL.p, angL.y + math.AngleDifference( lacet, angL.y ), angL.r )
        local centre = self:WorldToLocal( v:LocalToWorld( v:OBBCenter() ) )
        local decal = Vector( v:OBBCenter() )
        decal:Rotate( angFin )
        self.CentreDe = { pos = self.VoiturePos, ang = self.VoitureAng }
        self.CentreA = { pos = Vector( 0, 0, centre.z ) - decal, ang = angFin }
        self.CentreT0 = CurTime()

        local mins, maxs = v:OBBMins(), v:OBBMaxs()
        local demiL, demiW = ( maxs.x - mins.x ) / 2, ( maxs.y - mins.y ) / 2
        self.Points = {}
        for i, s in ipairs( { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } ) do
            local p = Vector( s[1] * demiL * 0.32, s[2] * math.max( demiW - 7, 10 ), 0 )
            self:SetNW2Vector( "P" .. i, p )
            self.Points[i] = p
        end
        self:SetNW2Int( "Etape", 1 )
    end

    function ENT:Action( ply, id )
        local e = self:GetNW2Int( "Etape", 0 )
        if id == "placer" and e == 0 then
            self:Placer( ply )
        elseif e == 3 then
            local h = self:Hauteur()
            if id == "monter" then
                self:Lancer( "H", C.Hauteur, C.Vitesse )
            elseif id == "descendre" then
                self:Lancer( "H", 0, C.Vitesse )
            elseif id == "stop" then
                self:Lancer( "H", h, C.Vitesse )
                self:Son( "vehicles/crane/crane_extend_stop.wav" )
            elseif id == "ranger" and h < 0.5 then
                self:SetNW2Int( "Etape", 4 )
                self:Lancer( "B", 0, 1 / C.DureeBras )
            end
        end
    end

    function ENT:Think()
        local e = self:GetNW2Int( "Etape", 0 )
        local v = self:VoitureTenue()
        if e ~= 0 and not v and e ~= 4 then
            self:SetNW2Int( "Etape", 4 )
            self:Lancer( "H", 0, C.Vitesse )
            self:Lancer( "B", 0, 1 / C.DureeBras )
            e = 4
        end

        if e == 1 then
            local f = math.Clamp( ( CurTime() - self.CentreT0 ) / C.DureeCentrage, 0, 1 )
            local k = f * f * ( 3 - 2 * f )
            local pos = LerpVector( k, self.CentreDe.pos, self.CentreA.pos )
            local ang = LerpAngle( k, self.CentreDe.ang, self.CentreA.ang )
            v:SetPos( self:LocalToWorld( pos ) )
            v:SetAngles( self:LocalToWorldAngles( ang ) )
            if f >= 1 then
                self.VoiturePos, self.VoitureAng = self.CentreA.pos, self.CentreA.ang
                local z = 99
                for _, p in ipairs( self.Points ) do z = math.min( z, BasDeCaisse( self, v, p.x, p.y ) ) end
                self:SetNW2Float( "Z0", math.Clamp( z - TAMPON, 0, 40 ) )
                self:SetNW2Int( "Etape", 2 )
                self:Lancer( "B", 1, 1 / C.DureeBras )
                self:Son( "doors/door_metal_medium_open1.wav", 65, 80 )
            end
        elseif e == 2 then
            if self:Bras() >= 1 then
                self:SetNW2Int( "Etape", 3 )
                self:Son( "doors/door_metal_medium_close1.wav", 65, 90 )
            end
        elseif e == 3 and v then
            local h = self:Hauteur()
            if h ~= self.DerniereH then
                self.DerniereH = h
                v:SetPos( self:LocalToWorld( self.VoiturePos + Vector( 0, 0, h ) ) )
            end
        elseif e == 4 then
            if v and self:Hauteur() <= 0 then
                v:SetPos( self:LocalToWorld( self.VoiturePos ) )
            end
            if self:Bras() <= 0 and self:Hauteur() <= 0 then
                self:Lacher()
                self:SetNW2Int( "Etape", 0 )
                self.DerniereH = nil
            end
        end
        local rapide = e == 1 or e == 2 or e == 4 or self:EnMouvement( "H", C.Vitesse )
        self:NextThink( CurTime() + ( rapide and 0 or 0.25 ) )
        return true
    end
    return
end

local PIVOTS = {
    { PIVOT_X, PIVOT_Y }, { PIVOT_X, -PIVOT_Y }, { -PIVOT_X, PIVOT_Y }, { -PIVOT_X, -PIVOT_Y },
}

function ENT:Animer()
    local b = self:Bras()
    local k = b * b * ( 3 - 2 * b )
    local zc = self:GetNW2Float( "Z0", 0 ) * k + self:Hauteur()
    self:DessinerPartie( "chariotG", MDL .. "pont2_chariot.mdl", Vector( 0, -CHARIOT_Y, zc ), Angle( 0, 0, 0 ) )
    self:DessinerPartie( "chariotD", MDL .. "pont2_chariot.mdl", Vector( 0, CHARIOT_Y, zc ), Angle( 0, 180, 0 ) )

    for i, pv in ipairs( PIVOTS ) do
        local pivot = Vector( pv[1], pv[2], zc + BRAS_Z )
        local lacet0 = pv[1] > 0 and 0 or 180
        local lacet, t = lacet0, 2
        local cible = self:GetNW2Vector( "P" .. i, nil )
        if cible and k > 0 then
            local d = Vector( cible.x - pv[1], cible.y - pv[2], 0 )
            local lacet1 = d:Angle().y
            lacet = lacet0 + math.AngleDifference( lacet1, lacet0 ) * k
            t = Lerp( k, 2, math.Clamp( d:Length() - 24, 2, 26 ) )
        end
        local ang = Angle( 0, lacet, 0 )
        self:DessinerPartie( "bras" .. i, MDL .. "pont2_bras.mdl", pivot, ang )
        self:DessinerPartie( "tige" .. i, MDL .. "pont2_tige.mdl", pivot + ang:Forward() * t, ang )
    end
    self:SonBoucle( "moteur", "vehicles/crane/crane_extend_loop1.wav", self:EnMouvement( "H", C.Vitesse ), 85, 0.45 )
end

