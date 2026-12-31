-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_cric.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Cric rouleur"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_cric.png"
ENT.Modele = "models/feu_vert_atelier/cric_corps.mdl"
ENT.Rendu = { Vector( -50, -10, -2 ), Vector( 40, 10, 40 ) }

local C = FVA.Config.Cric
local MDL = "models/feu_vert_atelier/"
local PIVOT = Vector( -9, 0, 6.2 )
local BRAS, SELLE = 23, 2.6
local R_SELLE, D_SELLE = math.sqrt( BRAS * BRAS + SELLE * SELLE ), math.atan2( SELLE, BRAS )
local REPOS = -4

local function AngleBras( z )
    return math.Clamp( math.deg( math.asin( math.Clamp( ( z - PIVOT.z ) / R_SELLE, -1, 1 ) ) - D_SELLE ), REPOS, 70 )
end

function ENT:Levee() return self:Mouvement( "L", C.Vitesse ) end

function ENT:Etat()
    local l = self:Levee()
    if l <= 0 and not IsValid( self:GetNW2Entity( "Voiture" ) ) then return "Abaissé" end
    return string.format( "Levée : %d %%", math.Round( l / C.AngleMax * 100 ) )
end

if SERVER then
    function ENT:Creer()
        self:SetNW2Float( "Bras", REPOS )
    end

    function ENT:Actions( ply, liste )
        local l, cible = self:Levee(), self:GetNW2Float( "LC", 0 )
        if l < C.AngleMax then liste[#liste + 1] = { id = "lever", texte = "Lever le véhicule", detail = cible > l and "en cours" or nil } end
        if l > 0 or IsValid( self.Voiture ) then liste[#liste + 1] = { id = "baisser", texte = "Baisser", detail = cible < l and "en cours" or nil } end
        if l ~= cible then liste[#liste + 1] = { id = "stop", texte = "Arrêt" } end
    end

    function ENT:Accrocher( ply )
        local selle = self:LocalToWorld( Vector( PIVOT.x + BRAS, 0, 8 ) )
        local tr = util.TraceLine( { start = selle, endpos = selle + self:GetUp() * 60, filter = function( e ) return FVA.EstVoiture( FVA.Racine( e ) ) end, ignoreworld = true } )
        local v = FVA.Racine( tr.Entity )
        if not FVA.EstVoiture( v ) then
            for _, e in ipairs( ents.FindInSphere( selle, 50 ) ) do
                if FVA.EstVoiture( FVA.Racine( e ) ) then v = FVA.Racine( e ) break end
            end
            if FVA.EstVoiture( v ) then
                local bas = v:WorldToLocal( selle )
                bas.z = v:OBBMins().z + 4
                tr = { HitPos = v:LocalToWorld( bas ) }
            end
        end
        if not FVA.EstVoiture( v ) then
            FVA.Refuser( ply, "Glissez la selle sous le bas de caisse." )
            return false
        end
        if IsValid( v:GetDriver() ) then
            FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
            return false
        end

        local s = v:WorldToLocal( tr.HitPos )
        local roues = {}
        local yMax, xMin, xMax = 1, math.huge, -math.huge
        for _, w in pairs( v.wheels or {} ) do
            if IsValid( w ) then
                local p = v:WorldToLocal( w:GetPos() ) - Vector( 0, 0, w.state and w.state.radius or 14 )
                roues[#roues + 1] = p
                yMax = math.max( yMax, math.abs( p.y ) )
                xMin, xMax = math.min( xMin, p.x ), math.max( xMax, p.x )
            end
        end
        if #roues < 3 then
            FVA.Refuser( ply, "Ce véhicule ne peut pas être levé au cric." )
            return false
        end
        local xMil, demiEmp = ( xMin + xMax ) / 2, math.max( ( xMax - xMin ) / 2, 1 )
        local cote = math.abs( s.y ) / yMax >= math.abs( s.x - xMil ) / demiEmp

        local somme, n = Vector(), 0
        for _, p in ipairs( roues ) do
            local oppose = cote and ( p.y * s.y < 0 ) or ( not cote and ( p.x - xMil ) * ( s.x - xMil ) < 0 )
            if oppose then somme, n = somme + p, n + 1 end
        end
        if n == 0 then return false end
        local axeL = cote and Vector( 1, 0, 0 ) or Vector( 0, 1, 0 )
        local P = v:LocalToWorld( somme / n )
        local k = ( v:LocalToWorld( axeL ) - v:GetPos() ):GetNormalized()
        local S = tr.HitPos
        if FVA.Tourner( S - P, k, 0.01 ).z < ( S - P ).z then k = -k end

        if not self:Tenir( v ) then return false end
        self.Bascule = { P = P, k = k, S = S, pos = v:GetPos(), av = v:GetForward(), haut = v:GetUp() }
        self:SetNW2Float( "Bras", AngleBras( self:WorldToLocal( S ).z ) )
        return true
    end

    function ENT:Action( ply, id )
        local l = self:Levee()
        if id == "lever" then
            if not IsValid( self.Voiture ) then
                if not self:Accrocher( ply ) then return end
                self.LeverA = CurTime() + 0.6
                return
            end
            self:Lancer( "L", C.AngleMax, C.Vitesse )
        elseif id == "baisser" then
            self.LeverA = nil
            self:Lancer( "L", 0, C.Vitesse )
        elseif id == "stop" then
            self.LeverA = nil
            self:Lancer( "L", l, C.Vitesse )
        end
    end

    function ENT:Think()
        if self.Portable and not IsValid( self.Voiture ) then
            local p = self.Proprio
            if not IsValid( p ) or not p:Alive() or not p:HasWeapon( "fva_cric_portable" ) or p:GetPos():DistToSqr( self:GetPos() ) > 1500 * 1500 then
                self:Remove()
                return
            end
        end
        if self.LeverA and CurTime() >= self.LeverA then
            self.LeverA = nil
            self:Lancer( "L", C.AngleMax, C.Vitesse )
        end
        local v = self:VoitureTenue()
        local b = self.Bascule
        if v and b then
            local l = self:Levee()
            if l ~= self.DerniereL then
                self.DerniereL = l
                local a = math.rad( l )
                v:SetPos( b.P + FVA.Tourner( b.pos - b.P, b.k, a ) )
                v:SetAngles( FVA.Tourner( b.av, b.k, a ):AngleEx( FVA.Tourner( b.haut, b.k, a ) ) )
                self:SetNW2Float( "Bras", AngleBras( self:WorldToLocal( b.P + FVA.Tourner( b.S - b.P, b.k, a ) ).z ) )
            end
            if l <= 0 and not self.LeverA and self:GetNW2Float( "LC", 0 ) <= 0 then
                self:Lacher()
                self.Bascule, self.DerniereL = nil, nil
                self:SetNW2Float( "Bras", REPOS )
            end
        elseif not v and b then
            self.Bascule, self.DerniereL, self.LeverA = nil, nil, nil
            self:SetNW2Float( "L0", 0 )
            self:SetNW2Float( "LC", 0 )
            self:SetNW2Float( "LT", CurTime() )
            self:SetNW2Float( "Bras", REPOS )
        end
        local rapide = self.LeverA or self:EnMouvement( "L", C.Vitesse )
        self:NextThink( CurTime() + ( rapide and 0 or 0.25 ) )
        return true
    end
    return
end

function ENT:Animer()
    self.BrasAff = math.Approach( self.BrasAff or REPOS, self:GetNW2Float( "Bras", REPOS ), FrameTime() * 30 )
    self:DessinerPartie( "bras", MDL .. "cric_bras.mdl", PIVOT, Angle( -self.BrasAff, 0, 0 ) )
    local pompe = self:EnMouvement( "L", C.Vitesse ) or math.abs( self.BrasAff - self:GetNW2Float( "Bras", REPOS ) ) > 0.5
    self.Pompe = ( self.Pompe or 0 ) + ( pompe and FrameTime() * 7 or 0 )
    self:DessinerPartie( "manche", MDL .. "cric_manche.mdl", Vector( -16, 0, 7.6 ), Angle( math.sin( self.Pompe ) * 9, 0, 0 ) )
    if pompe and math.sin( self.Pompe ) > 0.95 and ( self.SonPompe or 0 ) < CurTime() then
        self.SonPompe = CurTime() + 0.4
        self:EmitSound( "physics/metal/metal_solid_impact_soft" .. math.random( 1, 3 ) .. ".wav", 60, 140, 0.4 )
    end
end

