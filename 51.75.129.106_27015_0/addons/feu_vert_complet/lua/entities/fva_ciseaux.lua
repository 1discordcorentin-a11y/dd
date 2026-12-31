-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_ciseaux.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Pont à ciseaux"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_ciseaux.png"
ENT.Modele = "models/feu_vert_atelier/ciseaux_socle.mdl"
ENT.Rendu = { Vector( -110, -60, -5 ), Vector( 110, 60, 90 ) }

local C = FVA.Config.Ciseaux
local PISTE_Y, PLATEAU_BAS, BRAS = 31, 4.6, 55
local MDL = "models/feu_vert_atelier/"
local PUPITRE_POS, PUPITRE_ANG = Vector( 95, -PISTE_Y - 62, 0 ), Angle( 0, -90, 0 )
local ZONE_MIN, ZONE_MAX = Vector( -95, -45, -10 ), Vector( 95, 45, 120 )

function ENT:Hauteur() return self:Mouvement( "H", C.Vitesse ) end

function ENT:Etat()
    local h = self:Hauteur()
    if h < 0.5 then return "Abaissé" end
    return string.format( "Hauteur : %d cm", math.Round( h * 2.54 ) )
end

if SERVER then
    function ENT:Creer()
        for _, s in ipairs( { -1, 1 } ) do
            self:Piece( "plateau" .. s, MDL .. "ciseaux_plateau.mdl", Vector( 0, s * PISTE_Y, PLATEAU_BAS ) )
        end
        self:Piece( "pupitre", MDL .. "ciseaux_pupitre.mdl", PUPITRE_POS, PUPITRE_ANG )
    end

    function ENT:Actions( ply, liste )
        local h, cible = self:Hauteur(), self:GetNW2Float( "HC", 0 )
        local bouge = h ~= cible
        if h < C.Hauteur - 0.5 then liste[#liste + 1] = { id = "monter", texte = "Monter le véhicule", detail = bouge and cible > h and "en cours" or nil } end
        if h > 0.5 then liste[#liste + 1] = { id = "descendre", texte = "Descendre", detail = bouge and cible < h and "en cours" or nil } end
        if bouge then liste[#liste + 1] = { id = "stop", texte = "Arrêt" } end
    end

    function ENT:Action( ply, id )
        local h = self:Hauteur()
        if id == "monter" then
            local v = not IsValid( self.Voiture ) and h < 0.5 and FVA.VoitureDans( self, ZONE_MIN, ZONE_MAX )
            if v then
                if IsValid( v:GetDriver() ) then
                    FVA.Refuser( ply, "Le conducteur doit sortir du véhicule." )
                    return
                end
                if not self:Tenir( v ) then return end
            end
            self:Lancer( "H", C.Hauteur, C.Vitesse )
        elseif id == "descendre" then
            self:Lancer( "H", 0, C.Vitesse )
        elseif id == "stop" then
            self:Lancer( "H", h, C.Vitesse )
            self:Son( "vehicles/crane/crane_extend_stop.wav" )
        end
    end

    function ENT:Think()
        local h = self:Hauteur()
        if h == self.DerniereH then
            self:NextThink( CurTime() + 0.25 )
            return true
        end
        self.DerniereH = h
        self:PlacerPiece( "plateau-1", Vector( 0, -PISTE_Y, PLATEAU_BAS + h ) )
        self:PlacerPiece( "plateau1", Vector( 0, PISTE_Y, PLATEAU_BAS + h ) )
        local v = self:VoitureTenue()
        if v then
            v:SetPos( self:LocalToWorld( self.VoiturePos + Vector( 0, 0, h ) ) )
            if h <= 0 then
                self:Lacher()
                self:Son( "vehicles/crane/crane_extend_stop.wav" )
            end
        end
        self:NextThink( CurTime() )
        return true
    end
    return
end

local function Ciseau( self, s, h )
    local zb, zt = 2.1, PLATEAU_BAS + h + 0.6
    local a = math.asin( math.Clamp( ( zt - zb ) / ( 2 * BRAS ), 0, 0.95 ) )
    local zc, deg = ( zb + zt ) / 2, math.deg( a )
    local y = s * PISTE_Y
    self:DessinerPartie( "brasA" .. s, MDL .. "ciseaux_bras.mdl", Vector( 0, y - 4.8, zc ), Angle( -deg, 0, 0 ) )
    self:DessinerPartie( "brasB" .. s, MDL .. "ciseaux_bras.mdl", Vector( 0, y + 4.8, zc ), Angle( deg, 0, 0 ) )
    local pied = Vector( -20, y, 3 )
    local attache = Vector( 5 * math.cos( a ), y, zc + 5 * math.sin( a ) )
    local dir = ( attache - pied ):GetNormalized()
    local ang = dir:Angle()
    self:DessinerPartie( "verin" .. s, MDL .. "ciseaux_verin.mdl", pied, ang )
    self:DessinerPartie( "tige" .. s, MDL .. "ciseaux_tige.mdl", attache - dir * 24, ang )
end

function ENT:Animer()
    local h = self:Hauteur()
    Ciseau( self, -1, h )
    Ciseau( self, 1, h )
    self:SonBoucle( "verin", "vehicles/crane/crane_extend_loop1.wav", self:EnMouvement( "H", C.Vitesse ), 90, 0.45 )
end

