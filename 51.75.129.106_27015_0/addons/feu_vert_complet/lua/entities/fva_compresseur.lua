-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_compresseur.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Kit de peinture"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_compresseur.png"
ENT.Modele = "models/feu_vert_atelier/compresseur.mdl"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Rendu = { Vector( -500, -500, -80 ), Vector( 500, 500, 160 ) }

local C = FVA.Config

function ENT:Etat()
    local peintre = self:GetNW2Entity( "Peintre" )
    local t = self:GetNW2Bool( "Marche" ) and "En marche" or "Arrêté"
    if IsValid( peintre ) then t = t .. " · pistolet : " .. peintre:Nick() end
    return t
end

function ENT:Sortie()
    local mins, maxs = self:OBBMins(), self:OBBMaxs()
    return self:LocalToWorld( Vector( maxs.x * 0.6, maxs.y * 0.55, mins.z + ( maxs.z - mins.z ) * 0.45 ) )
end

if SERVER then
    function ENT:ModeleServeur()
        return util.IsValidModel( C.CompresseurGTA ) and C.CompresseurGTA or self.Modele
    end

    function ENT:Actions( ply, liste )
        liste[#liste + 1] = { id = "marche", texte = self:GetNW2Bool( "Marche" ) and "Arrêter le compresseur" or "Démarrer le compresseur" }
        liste[#liste + 1] = { id = "cl_couleur", texte = "Choisir la couleur" }
        local peintre = self:GetNW2Entity( "Peintre" )
        if peintre == ply then
            liste[#liste + 1] = { id = "ranger", texte = "Ranger le pistolet" }
        elseif IsValid( peintre ) then
            liste[#liste + 1] = { id = "pris", texte = "Pistolet utilisé", detail = peintre:Nick(), bloque = true }
        else
            local autre = ply:HasWeapon( "fva_pistolet" )
            liste[#liste + 1] = { id = "prendre", texte = "Prendre le pistolet", detail = autre and "déjà en main" or nil, bloque = autre }
        end
    end

    function ENT:Action( ply, id )
        if id == "marche" then
            self:SetNW2Bool( "Marche", not self:GetNW2Bool( "Marche" ) )
            self:Son( self:GetNW2Bool( "Marche" ) and "buttons/lever7.wav" or "buttons/lever8.wav", 65 )
        elseif id == "prendre" and not IsValid( self:GetNW2Entity( "Peintre" ) ) and not ply:HasWeapon( "fva_pistolet" ) then
            local arme = FVA.Donner( ply, "fva_pistolet" )
            if not IsValid( arme ) then return end
            arme:SetNW2Entity( "Compresseur", self )
            self:SetNW2Entity( "Peintre", ply )
            ply:SelectWeapon( "fva_pistolet" )
            if not self:GetNW2Bool( "Marche" ) then FVA.Notifier( ply, "Démarrez le compresseur pour peindre." ) end
        elseif id == "ranger" and self:GetNW2Entity( "Peintre" ) == ply then
            ply:StripWeapon( "fva_pistolet" )
            self:SetNW2Entity( "Peintre", NULL )
        end
    end

    function ENT:Think()
        local peintre = self:GetNW2Entity( "Peintre" )
        if IsValid( peintre ) then
            local arme = peintre:GetWeapon( "fva_pistolet" )
            if not peintre:Alive() or not IsValid( arme ) or arme:GetNW2Entity( "Compresseur" ) ~= self then
                self:SetNW2Entity( "Peintre", NULL )
            elseif peintre:GetPos():Distance( self:GetPos() ) > C.Peinture.Tuyau * 1.3 then
                peintre:StripWeapon( "fva_pistolet" )
                self:SetNW2Entity( "Peintre", NULL )
                FVA.Refuser( peintre, "Le tuyau s'est décroché : revenez au compresseur." )
            end
        elseif self:GetNW2Entity( "Peintre" ) ~= NULL then
            self:SetNW2Entity( "Peintre", NULL )
        end
        self:NextThink( CurTime() + 0.25 )
        return true
    end

    function ENT:OnRemove()
        local peintre = self:GetNW2Entity( "Peintre" )
        if IsValid( peintre ) then peintre:StripWeapon( "fva_pistolet" ) end
        baseclass.Get( "fva_base" ).OnRemove( self )
    end
    return
end

function ENT:Animer()
    local marche = self:GetNW2Bool( "Marche" )
    self:SonBoucle( "moteur", "vehicles/airboat/fan_motor_idle_loop1.wav", marche, 150, 0.3 )
end

function ENT:Draw()
    if self:GetNW2Bool( "Marche" ) then
        local t = CurTime() * 60
        self:SetRenderOrigin( self:GetPos() + Vector( math.sin( t ) * 0.06, math.cos( t * 1.3 ) * 0.06, 0 ) )
    else
        self:SetRenderOrigin( nil )
    end
    self:DrawModel()
    self:Animer()
end

local tuyau = Material( "cable/cable2" )

function FVA.BusePistolet( ply )
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
        local a = ply:EyeAngles()
        return ply:EyePos() + a:Forward() * 18 + a:Right() * 6 - a:Up() * 9
    end
    local os = ply:LookupBone( "ValveBiped.Bip01_R_Hand" )
    local p = os and ply:GetBonePosition( os ) or ply:GetPos() + Vector( 0, 0, 40 )
    return p
end

local SEGMENTS, DIST_TUYAU = 16, 2500 * 2500
local HAUT, BAS, BUSE = Vector( 0, 0, 30 ), Vector( 0, 0, 4 ), Vector( 0, 0, 3 )
local trace = { mask = MASK_SOLID_BRUSHONLY }

function ENT:DrawTranslucent()
    local peintre = self:GetNW2Entity( "Peintre" )
    if not IsValid( peintre ) then return end
    local a = self:Sortie()
    if EyePos():DistToSqr( a ) > DIST_TUYAU then return end
    local b = FVA.BusePistolet( peintre ) - BUSE
    local d = a:Distance( b )
    local fleche = math.max( C.Peinture.Tuyau - d, 0 ) * 0.25 + 6
    local plancher = math.min( a.z, b.z ) - 60
    render.SetMaterial( tuyau )
    render.StartBeam( SEGMENTS + 1 )
    for i = 0, SEGMENTS do
        local f = i / SEGMENTS
        local p = LerpVector( f, a, b )
        p.z = math.max( p.z - math.sin( f * math.pi ) * fleche, plancher )
        trace.start, trace.endpos = p + HAUT, p - BAS
        local sol = util.TraceLine( trace )
        if sol.Hit then p.z = math.max( p.z, sol.HitPos.z + 0.6 ) end
        render.AddBeam( p, 1.2, f * d / 24, color_white )
    end
    render.EndBeam()
end

