-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_base.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Équipement Feu Vert"
ENT.Spawnable = false
ENT.FVA_Equipement = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.Modele = "models/feu_vert_atelier/ciseaux_socle.mdl"
ENT.Rendu = nil

function ENT:Mouvement( cle, vitesse )
    local v0 = self:GetNW2Float( cle .. "0", 0 )
    local cible = self:GetNW2Float( cle .. "C", v0 )
    return math.Approach( v0, cible, math.max( CurTime() - self:GetNW2Float( cle .. "T", 0 ), 0 ) * vitesse )
end

function ENT:EnMouvement( cle, vitesse )
    return self:Mouvement( cle, vitesse ) ~= self:GetNW2Float( cle .. "C", self:GetNW2Float( cle .. "0", 0 ) )
end

function ENT:Etat() return nil end

if SERVER then
    function ENT:Lancer( cle, cible, vitesse )
        self:SetNW2Float( cle .. "0", self:Mouvement( cle, vitesse ) )
        self:SetNW2Float( cle .. "C", cible )
        self:SetNW2Float( cle .. "T", CurTime() )
        self:NextThink( CurTime() )
    end

    function ENT:Initialize()
        self:SetModel( self:ModeleServeur() )
        self:PhysicsInit( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:SetSolid( SOLID_VPHYSICS )
        self:SetUseType( SIMPLE_USE )
        local phys = self:GetPhysicsObject()
        if IsValid( phys ) then phys:EnableMotion( false ) end
        self.Pieces = {}
        self:Creer()
        timer.Simple( 0, function()
            if IsValid( self ) then self:ReplacerPieces() end
        end )
    end

    function ENT:SpawnFunction( ply, tr, classe )
        if not tr.Hit then return end
        return FVA.CreerEquipement( ply, classe, tr.HitPos, ply:EyeAngles().y )
    end

    function ENT:ModeleServeur() return self.Modele end
    function ENT:Creer() end

    function ENT:Piece( role, modele, pos, ang )
        local p = ents.Create( "fva_piece" )
        p:SetModel( modele )
        p:SetPos( self:LocalToWorld( pos ) )
        p:SetAngles( self:LocalToWorldAngles( ang or angle_zero ) )
        p:SetNWEntity( "FVA_Maitre", self )
        p:SetNWString( "FVA_Role", role )
        p:Spawn()
        p:Activate()
        local proprio = self.CPPIGetOwner and self:CPPIGetOwner()
        if IsValid( proprio ) and p.CPPISetOwner then p:CPPISetOwner( proprio ) end
        p.FVA_LPos, p.FVA_LAng = pos, ang or angle_zero
        self.Pieces[role] = p
        self:DeleteOnRemove( p )
        return p
    end

    function ENT:PlacerPiece( role, pos, ang )
        local p = self.Pieces[role]
        if not IsValid( p ) then return end
        p.FVA_LPos = pos
        if ang then p.FVA_LAng = ang end
        p:SetPos( self:LocalToWorld( pos ) )
        p:SetAngles( self:LocalToWorldAngles( p.FVA_LAng ) )
    end

    function ENT:ReplacerPieces()
        for _, p in pairs( self.Pieces or {} ) do
            if IsValid( p ) and p.FVA_LPos then
                p:SetPos( self:LocalToWorld( p.FVA_LPos ) )
                p:SetAngles( self:LocalToWorldAngles( p.FVA_LAng ) )
            end
        end
    end

    function ENT:Use( ply )
        if IsValid( ply ) and ply:IsPlayer() then FVA.OuvrirMenu( ply, self ) end
    end

    function ENT:Actions( ply, liste ) end
    function ENT:Action( ply, id ) end

    function ENT:ListeActions( ply )
        local liste = {}
        self:Actions( ply, liste )
        return liste
    end

    function ENT:Tenir( voiture )
        if not FVA.Saisir( voiture, self ) then return false end
        self.Voiture = voiture
        self.VoiturePos = self:WorldToLocal( voiture:GetPos() )
        self.VoitureAng = self:WorldToLocalAngles( voiture:GetAngles() )
        self:SetNW2Entity( "Voiture", voiture )
        return true
    end

    function ENT:Lacher()
        if IsValid( self.Voiture ) then FVA.Relacher( self.Voiture ) end
        self.Voiture = nil
        self:SetNW2Entity( "Voiture", NULL )
    end

    function ENT:VoitureTenue()
        local v = self.Voiture
        if IsValid( v ) and v.FVA_Equip == self then
            v.hasSleepingPhysics = true
            return v
        end
        if v ~= nil then self:Lacher() end
    end

    function ENT:EstOccupe() return IsValid( self.Voiture ) end

    function ENT:OnRemove()
        self:Lacher()
    end

    function ENT:Son( chemin, niveau, hauteur )
        self:EmitSound( chemin, niveau or 70, hauteur or 100, 0.7 )
    end
    return
end

function ENT:Initialize()
    if self.Rendu then self:SetRenderBounds( self.Rendu[1], self.Rendu[2] ) end
    self.Parties = {}
end

function ENT:Partie( nom, modele )
    self.Parties = self.Parties or {}
    local p = self.Parties[nom]
    if not IsValid( p ) then
        p = ClientsideModel( modele, RENDERGROUP_OPAQUE )
        if not IsValid( p ) then return nil end
        p:SetNoDraw( true )
        self.Parties[nom] = p
    end
    return p
end

function ENT:DessinerPartie( nom, modele, pos, ang )
    local p = self:Partie( nom, modele )
    if not p then return end
    p:SetPos( self:LocalToWorld( pos ) )
    p:SetAngles( self:LocalToWorldAngles( ang ) )
    p:SetupBones()
    p:DrawModel()
    return p
end

function ENT:Animer() end

function ENT:Draw()
    self:DrawModel()
    self:Animer()
end

function ENT:SonBoucle( nom, chemin, actif, hauteur, volume )
    self.Boucles = self.Boucles or {}
    local s = self.Boucles[nom]
    if actif then
        if not s then
            s = CreateSound( self, chemin )
            self.Boucles[nom] = s
        end
        if not s:IsPlaying() then s:PlayEx( volume or 0.5, hauteur or 100 ) end
        if hauteur then s:ChangePitch( hauteur, 0.1 ) end
    elseif s and s:IsPlaying() then
        s:FadeOut( 0.25 )
    end
end

function ENT:OnRemove()
    for _, p in pairs( self.Parties or {} ) do
        if IsValid( p ) then p:Remove() end
    end
    self.Parties = {}
    for _, s in pairs( self.Boucles or {} ) do s:Stop() end
    self.Boucles = {}
end

